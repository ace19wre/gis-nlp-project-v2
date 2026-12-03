// Layout only: long tables and listings may split across pages (rows stay whole), so a big block
// no longer jumps to the next page and leaves a gap.
#show figure: set block(breakable: true)
#set table.cell(breakable: false)

= Implementation

== Hardware Requirements

An ordinary desktop or laptop is enough to run the system:

- Processor: Intel i5 or equivalent.
- Memory: 8 GB of RAM at minimum; 16 GB is better for large datasets.
- Storage: about 1.5 GB free. Of this, the Docker images use about 1.2 GB and the loaded Mumbai database about 0.2 GB.
- Network: needed for the LLM API calls and for geocoding during the ETL.

== Software Requirements

The stack is primarily open source (@tbl:software). The only external service at run time is the hosted LLM; the ETL also calls the public Nominatim geocoder.

#figure(
  {
  set par(justify: false)
  table(
    columns: (auto, 4.2cm, 1fr),
    inset: 4pt,
    align: (center + horizon, left + horizon, left + horizon),
    stroke: 0.5pt,
    table.header([*Sr. No.*], [*Software or tool*], [*Use in the project*]),
    [1], [PostgreSQL 16 with PostGIS 3.4], [Spatial database with GiST indexing; the `pgvector` and `pg_trgm` extensions are also installed],
    [2], [Martin 0.14], [Serves Mapbox Vector Tiles directly from PostGIS],
    [3], [Python 3.12, FastAPI and Uvicorn], [REST backend for the query engine and the decision tools],
    [4], [SQLAlchemy 2, asyncpg, GeoAlchemy2, Pydantic 2], [Asynchronous database access and request validation],
    [5], [Groq API, model `openai/gpt-oss-120b`], [LLM for intent checking, SQL generation, explanations and cost line items],
    [6], [React 19 and Vite 8], [Web interface and its build tool],
    [7], [MapLibre GL 4], [Vector-tile map rendering in the main workspace],
    [8], [Zustand 5, axios, React Router 7], [Shared map state, HTTP calls and page routing],
    [9], [Leaflet], [Map in the legacy dashboard only],
    [10], [OSMnx and GeoPandas], [Polygon-based OpenStreetMap extraction and spatial data handling in the ETL],
    [11], [Nominatim], [Geocoding of the real-estate regions],
    [12], [MongoDB], [Chat history of the legacy dashboard only],
    [13], [Docker Compose], [Runs the database and the tile server],
  )
  },
  caption: [Software used in the project],
) <software>

== Implementation of the Data Layer

Database container. The database runs in Docker. The image is built from the official `postgis/postgis:16-3.4` image, which bundles PostGIS 3.4 on PostgreSQL 16, with the `pgvector` package added. On the first start with an empty volume the container runs four initialisation scripts in order: the extensions (`postgis`, `postgis_raster`, `vector`, `pg_trgm`), the schema with all tables and indexes, the roles (including the read-only role), and a seed record for Mumbai. The database is published on host port 5433 so that it does not clash with a native PostgreSQL installation.

Vector tiles. Martin runs in a second container and connects to the same database. It is configured to publish every table of the data schemas automatically under the name `schema.table`, which is also the identifier that the web interface uses for each layer. The tile server is available on host port 3001.

ETL pipeline. The loader is run from the command line for one city at a time:

```
python -m etl.run --city "Mumbai, India"
```

It resolves the city polygon and then loads the administrative boundaries, ward polygons, roads, transit stops and points of interest from OpenStreetMap, geocodes and loads the real-estate dataset, loads the crime and safety dataset, and finally writes the schema catalog. Each layer runs independently, so one failing layer does not abort the others, and individual layers can be skipped with an option. Because extraction is driven by the city polygon, the same command loads any other city.

== Implementation of the Backend

The backend is a FastAPI application. Its entry point registers one router per feature, and each router is a thin module that defines the request model and calls a service, so that the logic can be tested without the web layer. @tbl:endpoints lists the current endpoints.

#figure(
  {
  set par(justify: false)
  table(
    columns: (4.2cm, 1fr, 4.5cm),
    inset: 4pt,
    align: (left + horizon, left + horizon, left + horizon),
    stroke: 0.5pt,
    table.header([*Endpoint*], [*Purpose and main inputs*], [*Service*]),
    [`POST /nlquery`], [Natural-language question and city; returns the GeoJSON answer layer, explanation, SQL and the list of attempts], [`geo_engine`],
    [`POST /site-eval`], [Point and radius; returns the site report], [`site_evaluator`],
    [`POST /competitor-analysis`], [Point, business type and radius; returns competitors, saturation, demand index and suggested spots], [`competitor_analysis`],
    [`POST /business-estimate`], [Business type, point, area and tier; returns the cost and break-even estimate], [`business_estimator`],
    [`GET /health`], [Reports whether the application can reach the database], [],
  )
  },
  caption: [Endpoints of the backend],
) <endpoints>

The original dashboard additionally uses the earlier endpoints for analysis, generation, explanation, chat queries, location insight and property lookup. They are kept as the baseline and are not used by the new workspace.

Two database engines. `app/db_spatial.py` provides two engines. `get_engine()` returns the owner engine, which the decision endpoints use. `get_engine_readonly()` logs in as `geo_readonly` with a 15 second statement timeout; the query engine may use no other engine, and it only calls this one after the generated SQL has passed validation. Both engines are created lazily, so importing the application never fails when the database is down.

LLM client. Every LLM call goes through `app/services/groq_client.py`, which also has `parse_json_safely` for reading the model's JSON replies. With one client, the model can be swapped by editing one file, and the prompts and parsing code stay together. Each LLM-dependent feature has a fallback. The intent and SQL stages return a clear error, the explanation is replaced by a row count, and the cost estimator switches to a heuristic based on store size.

Decision services. The three decision services described in Chapter 3 (the location comparison is assembled in the interface from the site and cost endpoints) run their queries with bound parameters and compute the models in Python. The site report queries the nearby listings, the transit stops, the amenities and the nearest safety record. The competition service fetches the points of interest and transit stops around the point once and then computes the competitor list, the demand index and the $5 times 5$ grid scan in memory. The cost estimator combines a median-price query, an LLM call and the revenue model; the revenue part is additive, so a failure there never prevents the cost estimate from being returned.

== Implementation of the Web Interface

The web interface is one React single-page application, bundled by Vite. Its main page, the Studio (`Studio.jsx`), holds the map and its panels:

- Map canvas and layers. MapLibre GL draws the base map and the vector-tile layers from Martin. The layers are described in one registry file (`config/layers.js`), in which each entry gives the source, the paint rules (for example, transit stops coloured by mode and points of interest coloured by category), the legend and whether it is on when the page loads. `LayerPanel.jsx` builds its toggles and opacity sliders from the same registry.
- Query bar. `NLQueryBar.jsx` posts the question to `/nlquery` and adds the GeoJSON that comes back as a new map layer. If the engine replies with a follow-up question, the bar shows that instead.
- Evaluation panel. `SiteEvalPanel.jsx` calls the site, competition and cost endpoints for the picked point, with a radius the user can change.
- Comparison panel. `ComparePanel.jsx` keeps up to three pinned locations and calls the site and cost endpoints once for each.

Map state shared between components sits in one Zustand store (`mapStore.js`) and is not passed down as props. Every HTTP call is written in one module, `services/api.js`. The proof-of-concept pages (home, dashboard, crime map and chat query) are still in the application and serve as the baseline.

== Running the System

Three things have to be started. `docker compose up -d` brings up the database and the tile server, Uvicorn serves the backend on port 8000, and the Vite development server serves the frontend on port 3000. On Windows, `start.bat` starts all three. Settings such as the database connection strings, the tile server address and the LLM API key are read from environment files, and a template file lists every setting. After the first start the ETL command above loads a city; the tile server is then restarted so that it picks up newly created tables.

== Verification

The project has no automated unit-test suite. Verification was done in the following ways:

- Benchmark script. The query-accuracy benchmark in the evaluation folder has a lint mode that checks the question set without a database or an LLM, and a gold-validation mode that executes every hand-written gold query on the database without an LLM. The full benchmark then compares the engine with its ablations and with the direct-LLM baseline (Chapter 5).
- Manual testing. We first checked `/health`, then used each endpoint and the interface by hand on the loaded Mumbai data. The screenshots in Chapter 5 were taken during these runs.
