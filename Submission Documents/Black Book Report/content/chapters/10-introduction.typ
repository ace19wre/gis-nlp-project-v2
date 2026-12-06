= Introduction

== Background

Almost every decision about land and buildings starts with a question about a place. Where should a clinic be built so that people can reach it? A family looking for a flat wants to know which neighbourhood is safe and close to a metro. Someone opening a cafe wants to know how many cafes are already nearby. To answer either, you need spatial data (roads, transit stops, buildings, businesses, property prices) and some way to put it together.

Desktop GIS such as ArcGIS and QGIS can do buffering, proximity analysis and spatial queries. They also expect the user to know spatial data formats, coordinate systems and a query language like SQL, which a shop owner or a home buyer usually does not. Felt @felt made maps much easier to build and share, and it was the starting point for this project. Felt is built for people who already work with GIS and collaborate on maps, though, and a user still has to turn their question into steps on layers and filters by hand. We wanted the same kind of layered map for the end user who just has a question.

Large language models (LLMs) let that user type the question in plain English. LLMs have been shown to write executable queries over structured data and even to drive geospatial software @chatgeoai @spatialt2s. Whether its answer can be trusted depends on how the model is used. Asked to answer the question itself, it may make up place names and coordinates, and there is no data to check them against.

== Motivation

Our first proof of concept (POC) did exactly that: the LLM answered directly. Looking back at it, three things were wrong. The area names and coordinates came from the model. The 40 or so areas were ranked by a fixed formula with hand-picked weights, over 1 to 10 scores that were synthetic. And the markers on the Leaflet raster map were placed with random coordinate jitter, so no spatial computation was happening at all. The assistant answered with familiar area names, but none of its output could be verified.

This motivated the central idea of the project: replace "the LLM hallucinates the answer" with "the LLM writes a structured spatial query that is executed on real data". The answer then comes from the database, it is reproducible, and the SQL that produced it can be shown to the user as evidence.

The second reason was the users we had in mind: a small business owner, someone buying or renting a home, and students who want to explore city data without writing SQL. Take a person choosing where to open a cafe. They have to look at property prices nearby, transit access, safety, competition and the cost of starting up. These sit in different places (maps, property sites, reports), and putting them together by hand can take weeks of survey. We wanted one system for this. The question is asked in plain English, the evidence appears on a map, and the site report, competition analysis, cost estimate and side-by-side comparison all work on the same data.

== Societal and Environmental Context

The data in the system describes how people live in the city, so some of its uses go beyond business. The database holds hospitals, clinics, doctors and pharmacies from OpenStreetMap, and a question like "hospitals within 1 km of a metro station" shows how far healthcare is from public transport. The site report puts an area's safety score next to price, transit and amenities; that score is area-level only. The transit layer and the amenity counts show how well a place is served on foot and by public transport. Access to public transport is one of the targets of United Nations Sustainable Development Goal 11 (sustainable cities). The system does not measure any environmental outcome itself.

On responsible use: the data is open or aggregated and the system collects no personal data. The database, tile server and map libraries are open source, and the only outside service at run time is the hosted LLM. Cost and revenue figures are modelled and labelled as estimates, and the report says they are planning aids and not financial advice. Every answer comes with its SQL.

== Problem Statement

Existing GIS tools can answer location questions, but only for users who know spatial data and query languages, and they leave the user to read patterns off the map by hand. No easy tool brings together the factors a location decision depends on. An LLM interface lowers the barrier. If the model gives the answer itself, however, it can make up places and coordinates, and nobody can check them. The problem is to build a system that takes a question in natural language, computes the answer on real spatial data, shows how that answer was obtained, and helps with an actual location decision.

== Objectives

The aim is a natural-language geospatial query and decision-support system that computes its answers from real data. In detail, the objectives are:

+ To let users ask spatial questions in plain English, with no SQL or GIS knowledge needed.
+ To translate questions into PostGIS queries using an LLM grounded in a documented schema, and to return the result as a map layer, an explanation and the SQL.
+ To build a spatial data foundation on PostgreSQL and PostGIS from OpenStreetMap, real-estate listings and crime data, with an ETL pipeline that generalises to other cities.
+ To serve and render layers efficiently using vector tiles, with a toggleable layer panel and click-to-inspect interaction.
+ To support location decisions through a site evaluation report, competition and catchment analysis, a cost-to-open and break-even estimator, and a side-by-side comparison of candidate locations.
+ To explain every result in plain English and show the SQL that was executed.
+ To keep the cost low by using open-source tools and open data.

== Scope of the Work

Only Mumbai is loaded at present. Its data is administrative boundaries, roads, transit stops, businesses and points of interest from OpenStreetMap, a house-price dataset of 76,000 rows, and an area-level crime and safety dataset. Each table has a city identifier and the loader works from a city polygon, so another city can be added, but none has been loaded or tested yet.

The interface is a desktop web application and questions are asked in English. For each question the query engine runs one read-only query, and it never changes data. The decision tools are planning aids. Counts, distances and median prices are measured from the database; rent, revenue and payback are modelled and shown as estimates. Travel-time catchments and saved sites are left for future work (Chapter 6).

== Contributions

The main contributions of this work are:

+ A natural-language to PostGIS query engine that grounds the LLM in a documented schema and returns a GeoJSON layer, an explanation and the executed SQL.
+ An ETL pipeline that loads OpenStreetMap, real-estate listings and crime data for a city into one spatial database. It is written for any city; Mumbai is the one loaded.
+ Four decision tools that use the same data: site evaluation, competition analysis, cost-to-open and location comparison.
+ A first evaluation: a query-accuracy benchmark of 39 spatial questions, a sensitivity study of the legacy ranking, and a list of what has not been measured yet.

== Organisation of the Report

Chapter 2 reviews related work: GIS tools, natural-language interfaces to databases, LLMs used for geospatial tasks, and spatial decision support. Chapter 3 covers the design (architecture, database, query engine and decision models) and Chapter 4 the implementation, with the hardware and software used. Chapter 5 has the results. It shows the working system, walks through example questions, and reports the query-accuracy benchmark and the weight-sensitivity study. Chapter 6 gives the conclusions, the limitations and the future scope.
