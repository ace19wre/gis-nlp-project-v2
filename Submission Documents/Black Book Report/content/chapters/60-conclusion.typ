= Conclusion and Future Scope

== Conclusion

This project set out to build a system in which anyone can ask a spatial question in plain English and receive an answer that is computed on real data and can be checked. The system that was built does this. A question is checked for intent, translated by an LLM into a PostGIS query that is grounded in a documented schema, validated, executed under a read-only database role and, when needed, corrected. The result is shown as a layer on a vector-tile map together with a short explanation and the SQL that produced it.

On top of the query engine, four decision tools use the same database: a site report for any clicked location, a competition and catchment analysis with suggested alternative spots, a cost-to-open and break-even estimator, and a side-by-side comparison of up to three locations. They separate what is measured from what is modelled and label the second kind as an estimate. A loading pipeline driven by a city polygon fills the database from OpenStreetMap, a real-estate dataset and an area-level safety dataset, so the design is not tied to one city, although only Mumbai has been loaded.

A first benchmark of 39 spatial questions shows that the engine returns exactly the gold answer for 74.4% of them (geometry F1 88.4%), and every generated query ran. Most of its failures come from a row cap and the exact-match scoring rather than from a lack of spatial reasoning. A direct-LLM baseline, which names places and coordinates without a database, gave names that exist in the database only 19.5% of the time, and none of its answers could be checked. Writing a query that runs on real data is the more reliable way to use the model. For the users we had in mind (a shop owner, a home buyer, a student) it means a spatial answer they can trust without learning GIS. A larger benchmark remains to be built.

== Limitations

The evaluation is limited. The NL-to-SQL benchmark has only 39 questions, run once, so its accuracy figures are uncertain, and it covers six kinds of question: filter, proximity, area, ranking, listing and compositional. No benchmark query needed a retry, so what repair adds is unmeasured. The LLM is called without a fixed temperature, and the same question can give different SQL. On safety, generated SQL runs under a read-only role with a statement timeout and a row cap and must be a single `SELECT`. That check looks for keywords and is not a full SQL parser. There is no table allow-list beyond the role's grants.

The business figures are rough. There is no rental data, so rent is estimated from sale prices. The saturation bands, demand weights and per-type revenue benchmarks were set by judgement and have not been checked against real outcomes. The LLM writes the non-rent setup and running costs and the summary paragraph of the cost report, and nothing reconciles them with the computed totals. Totals, profit and payback can change between runs for the same site, and the summary can disagree with the figures next to it.

The data and the interface have gaps as well. Listings sit near the centre of their region (228 regions), up to about 700 m away, and not at their real address. Catchments are circles and do not follow travel time. Only Mumbai is loaded, OSM completeness varies, and crime data is only available per area. Pinned locations are not saved, and the interface is built for desktop.

== Future Scope

The first thing to do is a bigger benchmark: more questions, repeated runs, other models, and harder queries that make the repair stage work, along the lines of Spider and BIRD @spider @bird @spatialt2s. The row-cap and over-inclusion failures found here should be fixed at the same time.

After that, the keyword check should become parser-based validation with a table allow-list. On the data side, real rental data would replace the derived rent, and where ground truth is scarce, metrics could be modelled from LLM and OSM features @geollm. Travel-time isochrones would replace radius catchments, and the saturation bands and revenue benchmarks need calibrating against real outcomes.

The cost report needs fixed LLM line items for each business type and tier (or cached ones for each site), and a summary written from the computed totals, so that repeated runs give the same figures. Saved sites, a mobile layout and more cities loaded with the existing ETL complete the list.
