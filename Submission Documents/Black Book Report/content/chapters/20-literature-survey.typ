= Literature Survey

== Geospatial Analysis Tools and Web Mapping

ArcGIS and QGIS can do buffering, proximity analysis and spatial queries, but the user has to know spatial concepts, data formats and query languages first. Felt and Mapbox moved mapping into the cloud and made it easier to collaborate on and visualise maps @felt. Even there, the user works the map through layers, filters and controls. The layered, shareable web map is still a good way to show results, so our workspace uses it: toggleable layers with legends on a vector-tile map.

== Natural-Language Interfaces to Databases

A natural-language interface to a database turns a question into a query that can be run. Spider @spider is a large dataset, labelled by people, for complex cross-domain semantic parsing and text-to-SQL; it tests systems on databases they have never seen. BIRD @bird is bigger: 12,751 question and SQL pairs over 95 databases of realistic size (33.4 GB in total) from 37 professional domains. Much of the progress in general text-to-SQL has been driven by these two benchmarks.

Spatial questions are harder. The model must choose the right geometry types, use spatial predicates and distance functions correctly, and keep coordinate reference systems straight. Early geospatial interfaces mapped keywords like "near" and "within" to spatial operations with fixed rules. That is enough for simple queries and breaks on ambiguous or compositional ones.

== Large Language Models for Geospatial Tasks

Spatial text-to-SQL with multiple agents. Kazazi et al. @spatialt2s built a multi-agent framework for spatial text-to-SQL. One of its stages reviews by execution: the generated query is run and the result is used to correct it. On their SpatialQueryQA benchmark this stage took accuracy from 76.7% to 87.7%, about 11 points. We follow the same design idea in a simplified form: our engine runs each generated query and uses a database error or an empty result to ask the model for a corrected query.

Geospatial analysis for non-experts. ChatGeoAI @chatgeoai converts natural-language requests into executable geospatial operations. It is built on a Llama 2 model and produces PyQGIS scripts for QGIS, so that users without programming skills can run analyses. Our system has the same goal of serving non-experts, but it targets a spatial database and returns a map layer together with the query that produced it.

Geospatial knowledge in LLMs. GeoLLM @geollm shows that LLMs hold geospatial knowledge and that combining the model with information from OpenStreetMap can model quantities for which ground truth is scarce. We treat this as relevant to estimating metrics, such as rent, where no direct data exists. In our system such modelled values are always labelled as estimates.

== Spatial Decision Support and Multi-Criteria Analysis

Spatial decision support systems extend GIS with multi-criteria decision analysis (MCDA) for tasks such as site selection @malczewski. They rank candidate locations by combining normalised criteria with weights, but typically need expert configuration and expert interpretation of the result. Our legacy dashboard used a weighted-sum model of this kind. Chapter 5 studies how sensitive that ranking is to the choice of weights, and the decision tools of the new system report measured quantities instead of a single weighted score.

== Open Geospatial Data and Tools

OpenStreetMap (OSM) provides free, globally available data on roads, amenities and land use @osm. It is produced by a community of volunteers in the same peer-production manner as Wikipedia, and its completeness varies from place to place. OSMnx @osmnx is a Python library that makes it easy to download and analyse OSM data, including extracts bounded by a city polygon. We use it to load any city into our database.

PostGIS adds spatial types, GiST indexes and spatial functions to PostgreSQL. A buffer, a distance filter and a join between layers fit in one SQL statement, which is why it suits generated queries. Martin serves Mapbox Vector Tiles directly from PostGIS, so the map is rendered from the same data that the queries use.

== Summary and Research Gap

#figure(
  table(
    columns: (2.3cm, 1fr, 1fr),
    align: (left + horizon, left + horizon, left + horizon),
    stroke: 0.5pt,
    inset: 5pt,
    table.header([*Source*], [*What it contributes*], [*How this project uses it*]),
    [Spider @spider\ BIRD @bird], [Benchmarks for general text-to-SQL], [Design reference for our benchmark of spatial questions],
    [Kazazi et al. @spatialt2s], [Multi-agent spatial text-to-SQL with an execution-based review stage], [Intent check, schema grounding, SQL generation and a bounded repair loop],
    [ChatGeoAI @chatgeoai], [Natural language to executable geospatial operations for non-experts], [Same goal; we generate SQL and show it with the map layer],
    [GeoLLM @geollm], [LLM knowledge combined with OSM features], [Relevant to modelled values such as rent, which we label as estimates],
    [Malczewski @malczewski], [Multi-criteria decision analysis with GIS], [Weighted-sum ranking in the legacy dashboard and its sensitivity study],
    [OSM @osm\ OSMnx @osmnx], [Open map data and tools to acquire it], [Source of roads, transit and businesses; polygon-based city ingest],
    [Felt @felt], [Layered, shareable web mapping with AI features], [Interaction model for the layered workspace],
  ),
  caption: [Related work and how each source is used in this project],
) <related>

Existing systems tend to cover either visualization, query processing or decision support. A system that lets the model answer directly is easy to build, but its output cannot be checked. The gap this project addresses is the combination of the three on one open-data stack, with the emphasis on verifiable query results: a natural-language question is translated into a validated spatial query, executed on real data, shown on a map with the SQL that produced it, and followed by decision tools that use the same data (@tbl:related).
