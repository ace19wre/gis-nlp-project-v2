#import "@preview/fletcher:0.5.8" as fletcher: node, edge
#import "/content/flowcharts.typ": fc-query-flow, fc-etl, fc-competition, fc-cost
// Layout only: long tables and listings may split across pages (rows stay whole), so a big block
// no longer jumps to the next page and leaves a gap.
#show figure: set block(breakable: true)
#set table.cell(breakable: false)

= Proposed System

== System Overview

The system has three layers (@fig:sys-overview). The presentation layer is a React web application that draws a full-screen vector-tile map with MapLibre GL. The layer panel, the natural-language query bar and the panels used to evaluate, compare and cost a location all sit on top of this map. The application layer is a FastAPI backend: it takes a question or a location request, calls the LLM (always through one client module), runs its own queries on the database and sends back JSON or GeoJSON. At the bottom is the data layer. PostgreSQL with the PostGIS extension holds every spatial table, and the Martin tile server reads those same tables and publishes them as vector tiles.

#figure(
  placement: none,
  fletcher.diagram(
    node-stroke: 0.8pt,
    node-shape: rect,
    node-inset: 7pt,
    node-corner-radius: 3pt,
    spacing: (22mm, 16mm),
    node((0, 0), align(center)[*Web application*\ #text(size: 9pt)[React, MapLibre GL,\ Zustand]], name: <ui>),
    node((1, 0), align(center)[*FastAPI backend*\ #text(size: 9pt)[NL query and\ decision endpoints]], name: <api>),
    node((2, 0), align(center)[*LLM (Groq API)*\ #text(size: 9pt)[intent, SQL,\ explanation]], name: <llm>),
    node((0, 1), align(center)[*Martin*\ #text(size: 9pt)[vector tiles]], name: <tiles>),
    node((1, 1), align(center)[*PostgreSQL + PostGIS*\ #text(size: 9pt)[spatial data,\ read-only role]], name: <db>),
    edge(<ui>, <api>, "<->", label: text(size: 8pt)[JSON, GeoJSON]),
    edge(<api>, <llm>, "<->", label: text(size: 8pt)[prompts]),
    edge(<api>, <db>, "->"),
    edge(<db>, <tiles>, "->"),
    edge(<tiles>, <ui>, "->", label: text(size: 8pt)[MVT tiles], label-side: left),
  ),
  caption: [Architecture of the system],
) <sys-overview>

Section @qe-method follows a question through these layers. The decision tools reuse the same database through their own endpoints.

== Requirements

#block(sticky: true)[Functional requirements. The system shall:]

+ accept a spatial question in plain English and return an answer layer on the map, a short explanation and the SQL that was executed;
+ ask a short follow-up question when the target of a question cannot be determined;
+ display the base layers (boundaries, roads, transit stops, businesses, real-estate listings, safety score) with a legend and an opacity control for each;
+ produce a site report for a clicked location, a competition and catchment analysis for a business type, a cost-to-open and break-even estimate, and a side-by-side comparison of up to three locations;
+ load a new city from OpenStreetMap and the other sources without changes to the code.

Non-functional requirements. Answers must be verifiable (no place or number is invented by the model); generated SQL must never be able to modify data; the application must start and report errors cleanly when the database or the LLM is unavailable; and the whole stack must be reproducible on a standard computer with open-source software.

== Methodology of the Query Engine <qe-method>

The query engine is a pipeline of focused steps (@fig:qe-pipeline). Each LLM call has a narrow job and a fixed output format.

#figure(
  placement: auto,
  fletcher.diagram(
    node-stroke: 0.8pt,
    node-shape: rect,
    node-inset: 6pt,
    node-corner-radius: 3pt,
    spacing: (20mm, 20mm),
    node((0, 0), [Question], name: <q>),
    node((1, 0), [Intent check], name: <intent>),
    node((2, 0), [SQL generation], name: <gen>),
    node((3, 0), [Validation], name: <val>),
    node((2, 1), [Execution\ (read-only role)], name: <exe>),
    node((1, 1), [GeoJSON layer\ and explanation], name: <res>),
    node((0, 1), [Map and\ answer panel], name: <map>, fill: rgb("#e8f5e9"), stroke: 0.8pt + rgb("#2e7d32")),
    edge(<q>, <intent>, "->"),
    edge(<intent>, <gen>, "->"),
    edge(<gen>, <val>, "->"),
    edge(<val>, <exe>, "->"),
    edge(<exe>, <res>, "->"),
    edge(<res>, <map>, "->"),
    edge(<exe>, <gen>, "-->", label: text(size: 8pt)[error or 0 rows], label-side: left),
  ),
  caption: [Pipeline of the natural-language query engine],
) <qe-pipeline>

+ User input. The user types a spatial question, either exploratory ("hospitals within 1 km of a metro station") or decision-oriented.
+ Intent check. A first LLM call decides whether the question is a clear spatial query and labels its task type (filter, proximity, ranking, aggregation, site selection or other). If the target is genuinely unknowable, for example "best place?", the system returns a short follow-up question instead of running a query.
+ Schema grounding and SQL generation. The second call gets a compact description of the queryable schema and has to write one PostGIS query against it. The query can only use the tables and columns in that description, so every place in the answer is a row that already exists in the database.
+ Validation and execution. The query is checked and then executed on the database under a read-only role.
+ Repair. When the query fails, the database error goes back to the model; when it returns no rows, a hint to loosen it goes back instead. The number of retries is capped (Section @qe-design).
+ Result generation. The rows are converted into a GeoJSON answer layer, and a third call writes a short explanation based on the rows that were actually returned.

The design follows the multi-agent spatial text-to-SQL approach of Kazazi et al. @spatialt2s in a simplified form: it uses the intent, grounding, generation and execution-review stages, but keeps the stages in one service and uses a fixed schema description instead of retrieval.

@fig:qe-flow shows the control flow of one question, including the validation checks and the limits on retries.

#figure(
  placement: auto,
  fc-query-flow(),
  caption: [Flowchart of one question in the query engine, with the validation, retry and fallback rules],
) <qe-flow>

== Database Design

One PostgreSQL 16 database, with PostGIS 3.4, holds all the spatial data. It has ten schemas, one for each group of layers (@tbl:schemas). Geometry is stored in EPSG:4326 throughout; a query that needs metres casts to the `geography` type when it runs. Every feature table has a `city_id` column that refers to `core.city`, so one database can hold several cities and every query is scoped to one of them.

#figure(
  table(
    columns: (2.7cm, 3.6cm, 1fr),
    align: (left + horizon, left + horizon, left + horizon),
    stroke: 0.5pt,
    inset: 4pt,
    table.header([*Schema*], [*Table*], [*Main columns*]),
    [`core`], [`city`], [name, country, centroid, bounding box, status],
    [`admin`], [`boundary`], [name, admin level, kind (city, ward), multipolygon],
    [`roads`], [`segment`], [name, highway class, maximum speed, one-way flag, line],
    [`transport`], [`stop`, `line`], [name, mode (bus, metro, rail, tram), point or line],
    [`poi`], [`place`], [name, category, tags (JSON), point],
    [`realestate`], [`listing`], [locality, BHK, type, area in sqft, price, price unit, status, age, point],
    [`demo`], [`cell`], [population, density, median age, income index, polygon],
    [`crime`], [`area`, `incident_agg`], [name, zone, safety score (0 to 100), risk level, breakdown; aggregated incidents],
    [`env`], [`measurement`], [kind (air quality, flood risk), value, timestamp, geometry],
    [`meta`], [`schema_catalog`], [table and column names, data type, geometry flag, description, vector embedding],
  ),
  caption: [Schemas and tables of the spatial database],
) <schemas>

The geometry columns of the feature tables have GiST spatial indexes and their `city_id` columns have B-tree indexes; the category column of `poi.place` is indexed for category filters and the locality column of `realestate.listing` has a trigram index for fuzzy name matching. The `demo` and `env` schemas are defined for population and environmental data but are empty in the current instance. Two points in the design deserve mention:

- Neighbourhood gazetteer. OpenStreetMap ward names are administrative codes such as "K/W Ward" and do not contain neighbourhood names like "Bandra". The `crime.area` table has about 40 named neighbourhood points, so the engine uses it to resolve a colloquial area name to a location.
- Schema catalog. The `meta.schema_catalog` table documents every table and column (34 rows in the current instance) and has a vector column for embedding-based retrieval. The query engine does not read this table at query time; instead the same description is written into the prompt (next section).

Two database roles are used. The owner role is used by the ETL pipeline and by the decision endpoints. The `geo_readonly` role, which has `SELECT` rights on the data schemas and nothing else, is the only role that executes LLM-generated SQL.

== Query Engine Design <qe-design>

Intent agent. `_agent_interpret` sends the first prompt. It tells the model what data exists and asks for strict JSON with four fields: is the question clear, what task type it is, a one-sentence confirmation or follow-up question, and the entities it mentions. The model is told to lean towards "clear" and to ask back only when the target cannot be known at all.

SQL agent. The second prompt, sent by `_agent_generate`, holds a compact schema description followed by a list of rules. For each table the description gives the geometry type and the allowed values of the key categorical columns (the transit `mode` values and the `poi.place` categories, for example). The rules are:

- filter every table by `city_id`;
- businesses and amenities live only in `poi.place`, and transit stops are never amenities;
- resolve neighbourhood names through the `crime.area` gazetteer with an `ILIKE` match and a distance buffer;
- return exactly one read-only `SELECT`, with its geometry column named `geom`;
- use `geography` casts for distances in metres and `ILIKE` for names, and when ranking, use `ORDER BY` with a `LIMIT` no higher than 500;
- never reference a table or column that is not listed.

Validation. Any markdown fence around the model's text is stripped first (`_strip_sql`), and then `validate_select` checks what is left (@lst:validate). Only a single statement beginning with `SELECT` or `WITH` gets through, and only if it has no data-modifying or definition keyword. This check is kept simple on purpose. The stronger barrier is the read-only role behind it.

#figure(
  ```python
  _FORBIDDEN = re.compile(
      r"\b(insert|update|delete|drop|alter|create|truncate|grant|"
      r"revoke|copy|vacuum|call|merge|do)\b", re.IGNORECASE)

  def validate_select(sql: str) -> str:
      s = _strip_sql(sql).rstrip(";").strip()
      if ";" in s:
          raise ValueError("multiple statements are not allowed")
      low = s.lower()
      if not (low.startswith("select") or low.startswith("with")):
          raise ValueError("query must be a SELECT")
      if _FORBIDDEN.search(s):
          raise ValueError("query contains a forbidden keyword")
      return s
  ```,
  caption: [Validation of generated SQL before execution],
) <validate>

Execution. The validated query is wrapped so that the database itself builds a GeoJSON `FeatureCollection` with `ST_AsGeoJSON`, limited to 5,000 features. It runs as `geo_readonly` with a 15 second statement timeout.

Repair. If validation or execution fails, the first line of the error text (at most 400 characters) is sent back to the model with a request for a corrected query. If a valid query returns zero rows, the model is asked once to loosen the query, for example by using `ILIKE` instead of equality, resolving area names through the gazetteer, or widening the buffer. In total there are at most four attempts, of which at most one is such a loosening attempt. The best successful attempt is kept, preferring one that returned rows, and every attempt is returned to the client so that the interface can show what was tried.

Explanation agent. `_agent_explain` sends the third prompt with the question, the row count and the properties of at most 15 of the returned features, and the model replies with two to four sentences on what was found. When this call fails, the engine returns a plain count in its place.

== Decision Support Models

Each decision tool has its own endpoint but reads the same database. Counts, distances and median prices are computed from the data and are called measured here. Rent, revenue and payback come from models, and the interface marks these as estimates.

=== Site evaluation

The site report takes a clicked point and a radius. From the listings nearby it gives the median price per square foot, a typical price band, how that median compares with the city's, and a split by size band. It then adds the nearest metro, rail and bus stops, amenity counts in five groups (healthcare, education, food, banking and shopping), the safety score and risk level of the nearest `crime.area` point, and the best locality name available. Everything in this report is measured.

=== Competition and catchment analysis

A competitor is any `poi.place` point inside the radius $r$ whose category matches the business type; for a cafe that category is `cafe`. The report lists how many there are ($n$), which one is closest, and the density

$ rho = n / (pi r^2) $ <density>

in competitors per square kilometre. The saturation label comes from fixed bands: under 5 is low, 5 to 15 moderate, 15 to 30 high and over 30 saturated.

For the catchment demand index, the points of interest inside the radius are counted in five groups and the transit stops are counted as a sixth. Each count $c_k$ is capped at a saturation value $C_k$ (40 for healthcare, 25 for education, 40 for food, 15 for banking, 30 for shopping and 12 for transit stops), so that very dense areas do not dominate, and the capped counts are combined with business-specific weights $w_k$:

$ D = "round"(100 (sum_k w_k min(c_k / C_k, 1)) / (sum_k w_k)) $ <demand>

For a cafe the weights are 0.25 for education, 0.20 for shopping, 0.10 each for banking and food, 0.05 for healthcare and 0.30 for transit; other business types have their own weights, and a default set is used for unknown types.

To suggest gaps, a $5 times 5$ grid of candidate spots is laid over the radius. For each spot the same index $D$ is computed within 500 m, and the opportunity score is

$ O = D / (1 + n_(500)) $ <opportunity>

where $n_(500)$ is the number of competitors within 500 m of the spot. Up to three spots with $D >= 15$ and an opportunity score at least 15% higher than that of the evaluated spot are suggested. The saturation bands and the demand weights are heuristics set by judgement; they have not been calibrated against business outcomes.

@fig:comp-flow shows the steps of the analysis.

#figure(
  placement: none,
  fc-competition(),
  caption: [Flowchart of the competition and catchment analysis],
) <comp-flow>

=== Cost-to-open and break-even

The estimator takes the business type, a store area $A$ in square feet and a tier (economy, standard or premium). Because the dataset has no rental listings, the monthly rent is derived from sale prices:

$ R = p_"med" dot 0.005 dot 1.15 dot A $ <rent>

where $p_"med"$ is the median sale price per square foot of listings within 2.5 km, 0.005 converts value to monthly rent and 1.15 is the premium for commercial space. With no listing nearby, the rent falls back to a city default of 120 rupees per square foot per month. Six months of rent go to the security deposit, and three months of the total monthly cost to working capital. The LLM writes the other line items (interior, furniture, equipment, initial stock, licences, branding, utilities, marketing and staff), with the rent fixed in its prompt. If the LLM cannot be reached, `_fallback_line_items` estimates them from the floor area and the estimate is still returned.

The number of customers per day, $N$, is estimated as

$ N = A / 100 dot beta dot f dot g $ <customers>

where $beta$ is a benchmark rate of customers per day per 100 square feet for the business type (@tbl:bench), $f$ is a footfall multiplier and $g$ a competition factor:

$ f = 0.6 + 0.8 min(1, a / 120) + 0.1 b, quad g = max(0.6, 1 / (1 + 0.04 n)) $ <factors>

Here $a$ is the number of amenities within 1 km, $b$ is 1 if a metro or rail stop lies within 800 m and 0 otherwise, and $n$ is the number of competitors of the same type within 1 km. The footfall multiplier therefore ranges from 0.6 in a quiet pocket to 1.5 in a dense, transit-served one. Monthly revenue for a scenario with customer multiplier $m$ (0.7 for conservative, 1.0 for base and 1.3 for optimistic) is

$ V = m N t dot 30 $ <revenue>

where $t$ is the average ticket, scaled by 0.8, 1.0 or 1.3 for the economy, standard and premium tiers. With cost of goods $c$ as a fixed share of revenue and fixed monthly costs $F$ (the monthly total without the restock line, which $c$ replaces), the profit, the payback in months and the break-even revenue are

$ P = V (1 - c) - F, quad T = U / P, quad V^* = F / (1 - c) $ <profit>

where $U$ is the one-time setup cost. The per-type benchmarks are modelling assumptions set by the authors and are not measured values (@tbl:bench).

#figure(
  table(
    columns: (3.4cm, 1fr, 1fr, 1fr),
    align: (left + horizon, center + horizon, center + horizon, center + horizon),
    stroke: 0.5pt,
    inset: 4pt,
    table.header([*Business type*], [*Customers per day per 100 sqft ($beta$)*], [*Average ticket $t$ (rupees)*], [*Cost of goods $c$*]),
    [Cafe], [18], [300], [30%],
    [Restaurant], [9], [650], [33%],
    [Pharmacy], [30], [450], [72%],
    [Clinic], [5], [700], [10%],
    [Grocery store], [22], [400], [78%],
    [Gym], [1.5], [1,800], [5%],
  ),
  caption: [Revenue benchmarks for six of the business types supported (modelled assumptions)],
) <bench>

@fig:cost-flow shows how the estimate is assembled.

#figure(
  placement: auto,
  fc-cost(),
  caption: [Flowchart of the cost-to-open and break-even estimate],
) <cost-flow>

=== Location comparison

Up to three pinned spots (A, B and C) are shown side by side across price, access, safety, number of competitors, rent, start-up cost, revenue, profit and payback. The best value in each row is marked. The site rows are measured within 1.5 km; the business rows are the modelled estimates described above.

=== Weighted ranking of areas (legacy dashboard)

The original dashboard ranks areas with a standard weighted-sum multi-criteria model @malczewski. For area $i$ with criteria $m_(i k)$ (footfall, youth, access, rent and competition, each scored from 0 to 10) the score is

$ S_i = sum_(k=1)^K w_k thin m'_(i k), quad sum_(k=1)^K w_k = 1 $ <mcda>

where $m'_(i k) = m_(i k)$ for benefit criteria (footfall, youth, access) and $m'_(i k) = 10 - m_(i k)$ for criteria where lower is better (rent and competition). The hand-picked weights are 0.30, 0.25, 0.20, 0.15 and 0.10 in that order. In the POC the metrics were synthetic, which is why the new decision tools do not use this ranking; Chapter 5 studies how sensitive it is to the choice of weights.

== Data Sources and ETL Design

The ETL pipeline loads one city per run, and every layer is loaded on its own, so one layer failing does not stop the rest. Once the core layers are in, the city is marked ready. Running the pipeline again for the same city is safe because a layer deletes that city's rows before inserting them again.

- OpenStreetMap. The city polygon is resolved first. Administrative boundaries, the road network (major road classes), transit stops and points of interest are then extracted inside that polygon with OSMnx @osmnx and stored with the city identifier.
- Real estate. The house-price dataset has about 76,000 rows and no coordinates. Each distinct region in it (228 in the current instance) is geocoded once through Nominatim and the result is cached in `etl/cache/geocode.json`. A listing is then placed at its region's centre, shifted by a small deterministic offset of up to about 0.006 degrees (roughly 700 m) so that a region's listings spread into a cloud on the map and do not all sit on one point. The position of a listing therefore only identifies its region.
- Crime and safety. An area-level dataset gives each of about 40 Mumbai neighbourhoods a safety score from 0 to 100, a risk level and a breakdown by category. It is stored as points and doubles as the neighbourhood gazetteer.
- Schema catalog. A final step writes the schema description into `meta.schema_catalog`.

@fig:etl-flow shows the loading process for one city.

#figure(
  placement: auto,
  fc-etl(),
  caption: [Flowchart of loading a city into the database],
) <etl-flow>

== User Interface Design

The main workspace is a full-screen vector-tile map. Its layers are grouped as administrative boundaries; the road network and the transit stops, coloured by mode; businesses and points of interest, coloured by category; real-estate listings; and the area-level safety score, drawn red, amber or green from lower to higher safety. Every layer has its own on/off switch, opacity control and legend.

The query bar sits on top of the map. An answered question adds its layer above the base layers and opens a side panel with the explanation and the generated SQL. After pressing a button, the user can click any point to open the evaluation panel, with the site report and two more tabs, Competition and Cost-to-open. Competitors show up as red dots and suggested spots as numbered green markers. Pinned locations go into a comparison panel. Clicking any feature on the map shows its attributes.

== Security and Safety Design

Nothing the model writes is trusted. The generated SQL meets four barriers in order: the prompt forbids anything but one `SELECT`; the validation function rejects multiple statements and definition or modification keywords; the query runs as the `geo_readonly` role, which can only read; and the statement timeout (15 seconds) and the feature cap (5,000) limit the cost of a bad query. The backend's own queries pass their values as bound parameters. The two checks in front of the database are simple and are not a full SQL parser, which is listed as a limitation in Chapter 6.

The backend is written so that it starts when the database or the LLM is unavailable. Endpoints then report the failure instead of crashing, and each LLM-backed feature has a deterministic fallback (the cost estimator's is the floor-area heuristic above). The Groq API key and other secrets live in `.env` files, which are kept out of the repository.
