#import "/content/lilaq/figs.typ": fig-category, fig-baseline, fig-tau, fig-oat
// Layout only: long tables and listings may split across pages (rows stay whole), so a big block
// no longer jumps to the next page and leaves a gap.
#show figure: set block(breakable: true)
#set table.cell(breakable: false)

= Results and Discussion

== Implemented System

The system is implemented end to end: the database and tile server, the query engine, the decision tools and the web workspace. @tbl:data lists the Mumbai data that the current instance holds.

#figure(
  table(
    columns: (1fr, auto),
    inset: 5pt,
    align: (left + horizon, right + horizon),
    stroke: 0.5pt,
    table.header([*Dataset*], [*Size*]),
    [Administrative boundaries], [48],
    [Road segments], [16.8 thousand],
    [Transit stops], [2.2 thousand],
    [Businesses and points of interest], [10.8 thousand],
    [Real-estate listings (CSV rows)], [76,000],
    [Geocoded real-estate regions], [228],
    [Neighbourhoods with a safety score], [40],
    [Schema catalog entries], [34],
  ),
  caption: [Mumbai data loaded in the current instance],
) <data>

Compared with the proof of concept, the new workspace replaces invented coordinates with coordinates from the database, replaces random marker jitter with real geometries, replaces raster Leaflet maps with vector tiles, and replaces fixed synthetic metrics with metrics computed from nearby listings, transit and amenities. One exception should be noted: the real-estate listings have no coordinates of their own, so each is placed near the centre of its region (Chapter 3), and values computed from listings are therefore valid at the scale of a neighbourhood, not of a building.

== Qualitative Demonstration

A question such as "hospitals within 1 km of a metro station" is turned into a spatial SQL query, executed on the database and drawn as an answer layer, with the explanation and the SQL available in the side panel. Clicking a location opens a site report with price, access, amenity and safety information, and the Competition and Cost-to-open tabs extend it to a business decision.

@fig:nlquery shows the first of these questions in the workspace. The engine wrote one query on its first attempt, with no repair: it joins health facilities to metro stops within 1 km. The answer layer has 500 rows, which is exactly the row cap. A facility close to two stations appears twice, so those 500 rows are only 421 distinct places; with the cap removed, the same query returns 882 facilities. The schema notes tell the model to read "hospital" as hospitals, clinics and doctors, and the explanation says so itself and suggests a stricter filter. Most of the benchmark failures below come from this same row cap.

#figure(
  placement: auto,
  {
    set text(size: 10pt)
    grid(
      columns: 1, row-gutter: 6pt, align: center,
      image("/content/images/fig_nlquery.jpg", width: 80%),
      [(a) The workspace: the answer layer in yellow over Mumbai],
      image("/content/images/fig_nlquery_panel.jpg", width: 100%),
      [(b) The answer panel from (a), enlarged: explanation and generated SQL],
    )
  },
  caption: [Answer to "hospitals within 1 km of a metro station"],
) <nlquery>

@fig:competition-tab is the Competition tab for a cafe at Vikhroli. Four cafes lie within 1.5 km and the nearest is 1.3 km away, so there is no competitor within 1 km and the saturation label is low. Demand comes out at 78 out of 100. Two lower-competition spots are suggested (green markers): one 1.4 km away with demand 54, and one 675 m away with demand 35, each without a competitor inside 500 m. In the comparison panel (@fig:compare-tab) this Vikhroli spot is B and Kanjurmarg is A. The nearest metro or rail stop is 719 m from B and 929 m from A. B has 172 amenities within 1.5 km to A's 46, while A scores higher on safety (82 to 74). The median price per square foot is about 19,000 rupees at both sites, and neither has a competitor within 1 km.

#figure(
  placement: auto,
  image("/content/images/fig_competition.jpg", width: 100%),
  caption: [Competition tab, cafe at Vikhroli (B), 1.5 km radius. Red dots are competitors and green markers are suggested spots; the side panel lists the demand index and the nearest competitors.],
) <competition-tab>

#figure(
  placement: auto,
  image("/content/images/fig_compare.jpg", width: 85%),
  caption: [Comparison of Kanjurmarg (A) and Vikhroli (B) for a standard-tier cafe. The site rows are measured within 1.5 km. Rent, start-up cost, revenue, profit and payback are modelled estimates from a single run.],
) <compare-tab>

@fig:business-plan and @fig:business-plan-2 show the report from the Cost-to-open tab for an 800 square foot standard-tier cafe at Vikhroli. It has the one-time costs, the monthly costs, the capital needed to start, three revenue scenarios and the assumptions behind them. This run put the one-time setup at about 51.2 lakh rupees and the monthly running cost at about 4.8 lakh, with a payback of 12.8 months in the base scenario. Rent comes from the sale prices of 3,410 listings nearby, and the report labels it as a derived value.

#figure(
  placement: auto,
  image("/content/images/fig_plan_1.jpg", width: 82%),
  caption: [Cost-to-open report for a cafe at Vikhroli: headline figures, one-time costs and the start of the monthly costs.],
) <business-plan>

#figure(
  placement: auto,
  image("/content/images/fig_plan_2.jpg", width: 82%),
  caption: [Cost-to-open report, second part: start-up capital, the three revenue scenarios (modelled) and the assumptions.],
) <business-plan-2>

This report has a problem, listed among the limitations in Chapter 6. The summary paragraph under the headline figures is written by the LLM, and in this run it quotes an upfront capital and a monthly expense that do not match the itemised totals below it. The itemised lines are the ones that are summed by the program; the text is not reconciled with them. This cost report comes from a different run from the comparison in @fig:compare-tab, so its start-up cost, profit and payback differ from the Vikhroli column there. The size of that difference, with a similar rent in both runs, is consistent with the run-to-run variability of the LLM-produced line items.

== Benchmark of the Query Engine

=== Method

The benchmark contains 39 spatial questions in six categories: filters (10), proximity (9), named areas (7), rankings (3), listings (4) and compositional queries (6). Each question has a hand-written gold SQL query. The expected answer is the executed result of the gold query, and a predicted layer is scored by comparing geometry sets with it (exact match and F1), so column names do not matter.

Three configurations are compared. The full engine is the system as shipped. The first attempt only configuration is the same engine restricted to its first generation attempt; it is obtained by re-executing the first SQL of each full run, which makes it a paired comparison. The direct-LLM baseline models the proof of concept: the model names places and coordinates without a database. The baseline returns no SQL, so it is scored on grounding instead: the share of returned names that exist in the database and the share of returned points that lie near a real feature.

The results are from a single run on 7 October 2026 with `openai/gpt-oss-120b` and default sampling. The benchmark skipped the intent-check and explanation calls; neither affects the SQL that is generated.

=== Accuracy of the engine

On 29 of the 39 questions the full engine returns exactly the gold layer (74.4%; geometry F1 88.4%). All generated queries executed and returned rows (@tbl:bench-results). Repair therefore never ran. Since all 39 first attempts already succeeded, the first-attempt-only configuration gets the same scores, and this benchmark cannot show what repair adds.

#figure(
  table(
    columns: (1fr, auto, auto, auto),
    inset: 5pt,
    align: (left + horizon, center + horizon, center + horizon, center + horizon),
    stroke: 0.5pt,
    table.header([*Configuration*], [*Exact match*], [*Geometry F1*], [*Executed*]),
    [Full engine], [74.4%], [88.4%], [100%],
    [First attempt only (no repair)], [74.4%], [88.4%], [100%],
  ),
  caption: [Benchmark results on 39 questions, single run],
) <bench-results>

Accuracy by category is shown in @fig:bench-category. Named-area and ranking questions score 100%; listings score lowest, at 25% (one question of four). Of the ten failed questions, eight failed because of the row cap while the query itself was right. The schema notes ask for `LIMIT 500`, which truncates any gold answer above 500 rows, and a join without `DISTINCT` spends part of that limit on duplicates. C04 (schools in Bandra near a bus stop) shows both. Each school joins to the two Bandra gazetteer points and to every bus stop within 500 m, giving 693 rows for 35 schools. The cut at 500 rows is alphabetical and drops seven schools; without the limit the query returns exactly the gold answer. The two remaining failures picked too broad a category: colleges came back along with universities, and the motorway pattern matched more than the gold road class. All ten are counted as failures here, though most of them come from the prompt rules and from exact-match scoring and say little about the model's spatial reasoning.

#figure(
  placement: auto,
  fig-category(),
  caption: [Exact-match accuracy of the full engine by question category (the first-attempt-only configuration is identical).],
) <bench-category>

=== The direct-LLM baseline

@fig:bench-baseline shows the direct-LLM baseline. Of the place names it returned, 19.5% exist in the database. 57.0% of its coordinates fall within 150 m of some real feature, but only 10.6% fall within 200 m of a feature in the gold answer. The coordinate figure is generous, because Mumbai is dense and a random point is often near some point of interest, so the other two figures are more informative. The baseline also returns no SQL, so none of its answers can be checked.

#figure(
  placement: auto,
  fig-baseline(),
  caption: [Grounding of the direct-LLM baseline (three left bars) next to the engine's geometry F1 against the gold answer (right bar). The metrics differ: the baseline bars show how much of its output is real, the engine bar its agreement with the gold layer.],
) <bench-baseline>

=== Latency

For the full configuration in the benchmark, which includes one LLM call and the database but not the intent-check and explanation stages that the shipped engine adds, the median latency was 4.5 s and the 95th percentile 13.8 s. The direct-LLM baseline took a median of 13.2 s and a 95th percentile of 27.1 s. With 39 questions and one run, differences of a few questions should not be over-interpreted. A further ablation, in which the schema description lists only table names, is implemented in the benchmark code but was not run.

== Sensitivity of the Weighted Ranking

The legacy dashboard ranked areas with the weighted sum of @eqt:mcda and hand-picked weights. To test how much its ranking depends on those weights, we ran a sensitivity study on the 40 scored areas. We compared the hand-picked weights with equal weights, rank-order centroid (ROC) weights @roc, AHP weights @saaty (consistency ratio 0.011), entropy weights based on Shannon's measure @shannon, CRITIC weights @critic and three scenario weight sets (budget, student and premium). TOPSIS @hwangyoon was also run with the baseline weights as an alternative to the weighted sum. Kendall's $tau$ @kendall and the overlap of the top five areas measured agreement with the baseline ranking. Separately, each weight was changed by up to 30% one at a time, and 1,000 random weight vectors were drawn from a uniform Dirichlet distribution (seed 42) to count how often each area stays in the top five.

Stable under small changes to one weight. The worst-case $tau$ for a 30% change in any single weight is 0.90 or higher, lowest for the access weight (@fig:weight-oat).

Not stable under a change of weighting scheme. AHP, ROC and the premium scenario keep the same top five as the baseline ($tau$ of 0.92, 0.81 and 0.83). Equal weights, entropy weights, the student scenario, the budget scenario, TOPSIS and CRITIC share only 2, 2, 2, 1, 1 and 0 of the baseline's top five areas ($tau$ of 0.41, 0.58, 0.87, -0.11, 0.36 and -0.01), as shown in @fig:weight-tau. Across random weight vectors the median $tau$ against the baseline is 0.33 (5th to 95th percentile: -0.49 to 0.84), and no area stays in the top five in more than 45% of draws (Andheri West is highest at 44.5%).

#figure(
  placement: auto,
  fig-tau(),
  caption: [Rank agreement (Kendall's $tau$) of each weighting scheme with the hand-picked weights, and the overlap of the top-five areas.],
) <weight-tau>

#figure(
  placement: none,
  fig-oat(),
  caption: [One-at-a-time sensitivity: Kendall's $tau$ against the hand-picked ranking when one criterion's weight is changed by up to 30%, the others being renormalised.],
) <weight-oat>

The choice of weights is therefore a preference built into the ranking. This is one reason the new workspace answers with measured spatial queries and drops the fixed ranking. The study used the 40-area scored dataset, and its results say nothing about how good these sites are in reality.

== Evaluation Status

@tbl:status summarises what has and has not been measured.

#figure(
  table(
    columns: (1fr, 1fr),
    inset: 5pt,
    align: (left + horizon, left + horizon),
    stroke: 0.5pt,
    table.header([*Measurement*], [*Status*]),
    [NL-to-SQL execution accuracy on a labelled benchmark of spatial questions], [39 questions, single run: 74.4% exact match, 88.4% geometry F1],
    [Effect of the execution-based repair stage], [Repair never triggered on the benchmark (0 of 39 questions), so no measurable effect],
    [Latency of the query endpoint and the decision endpoints], [Query generation step: median 4.5 s, 95th percentile 13.8 s; decision endpoints not measured],
    [Weight sensitivity of the area ranking], [Done on the 40-area dataset],
    [Accuracy of the rent estimate against real rents], [Not possible: there is no rental data],
  ),
  caption: [What has and has not been measured],
) <status>

== Discussion

The main result is that a person with no GIS training can now get answers that used to need it. A shop owner can type a question, see the answer on the map, and open a site report, a competition analysis, a cost estimate and a comparison of up to three locations, without writing a query or setting up a layer. The SQL is shown next to each answer, so anyone can see where an answer came from and run it again. The benchmark supports this. When the model had to name places itself, fewer than one in five of its names were in the database; the engine returned the gold layer for about three questions in four, and each of its failures has a known cause.

Evaluation is the weakest part of the work. The benchmark is small, was run once and never used the repair stage, so we cannot say how much repair helps or how the engine does on harder questions. The safeguards (a read-only role, a statement timeout, a row cap and a single-statement check) limit the damage a malformed query can do, but they have not been tested against adversarial input.

Cost and revenue estimates inherit the approximations in the rent model, the per-type benchmarks and the LLM-produced line items, and should be treated as planning aids. Because those line items are regenerated on each run, the same site can receive different start-up and payback figures. The measured site attributes (counts, distances, median prices and safety scores) are therefore more reliable than the modelled business figures, and the interface and the report both label which is which.
