// Aavishkar poster: true 1 m x 1 m. The format sheet's box is the poster edge,
// so no border is drawn. Content and numbers come from the research paper.
#import "@preview/fletcher:0.5.8" as fletcher: node, edge
#import "@preview/lilaq:0.5.0" as lq

#set page(
  width: 1000mm, height: 1000mm,
  margin: (x: 40mm, top: 40mm, bottom: 70mm),
  footer-descent: 12mm,
  // References and data line
  footer: block(width: 100%, stroke: (top: 3pt + rgb("#1d1d1f")), inset: (top: 10pt))[
    #set par(justify: false)
    #text(size: 24pt)[*References and data:* OpenStreetMap; Mumbai house-price and crime datasets. Benchmark: 39 questions, one run, `gpt-oss-120b`. Business figures are model estimates. [1] Kazazi et al., Spatial Text-to-SQL, 2025. [2] ChatGeoAI, 2024. [3] Malczewski, GIS-based MCDA, IJGIS 2006.]
  ],
)
#set text(font: "Fira Sans", size: 31pt, fill: rgb("#1d1d1f"))
#set par(justify: true, leading: 0.5em, spacing: 0.9em)

// Fill these in
#let category = "Engineering and Technology"
#let level = "UG"
#let slot = box(width: 150mm, stroke: (bottom: 3pt), height: 1em)

#let ink = rgb("#1d1d1f")
#let blue = rgb("#2878d8")
#let orange = rgb("#ee6a35")
#let tile-bg = luma(242)
#let muted = luma(85)

// "01 / Title" section heading with a rule under it
#let section(num, title) = block(above: 0pt, below: 14pt, width: 100%, stroke: (bottom: 3pt + ink), inset: (bottom: 10pt))[
  #set par(justify: false)
  #text(size: 46pt, weight: "bold")[#text(fill: blue)[#num /] #title]
]

#let tile(big, small, col: ink) = block(fill: tile-bg, inset: 16pt, width: 100%, height: 100%)[
  #set par(justify: false, leading: 0.35em)
  #text(size: 58pt, weight: "bold", fill: col)[#big] \
  #v(4pt)
  #text(size: 27pt, fill: muted)[#small]
]

#let bar(body) = block(fill: ink, inset: 18pt, width: 100%)[
  #set par(justify: false)
  #text(fill: white, weight: "bold", size: 33pt)[#body]
]

#let caption(body) = {
  set par(justify: false, leading: 0.35em)
  text(size: 25pt, fill: muted, body)
}

// ---------------------------------------------------------------- header
#align(center)[
  #text(size: 140pt, weight: "bold")[Aavishkar] \
  #v(6mm)
  #text(size: 70pt, weight: "bold")[Inter-Collegiate / Institute / Department Research Convention]
]
#v(10mm)
#grid(
  columns: (auto, 1fr, auto),
  align: (left + bottom, center + bottom, right + bottom),
  text(size: 60pt, weight: "bold")[Category: #text(weight: "regular")[#category]],
  text(size: 60pt, weight: "bold")[Slot No.: #slot],
  align(right, text(size: 60pt, weight: "bold")[Level: #text(weight: "regular")[#level]]),
)
#v(12mm)
#align(center, text(size: 72pt, weight: "bold")[GeoQuery: Ask a Map in Plain English, Get Answers Computed on Real Data])
#v(4mm)
#line(length: 100%, stroke: 5pt + ink)
#v(12mm)

// ---------------------------------------------------------------- charts
#let chart-look(body) = {
  set text(size: 24pt, fill: muted)
  show: lq.set-spine(stroke: 2pt + luma(130))
  show: lq.set-grid(stroke: 1.5pt + luma(225))
  show: lq.cond-set(lq.grid.with(kind: "x"), stroke: none)
  body
}
#let axes = (mirror: false, subticks: none)

#let chart-category = chart-look({
  let d = csv("data/bench_by_category.csv").slice(1)
  let names = d.map(r => if r.at(0) == "compositional" { "Multi-step" } else { upper(r.at(0).at(0)) + r.at(0).slice(1) })
  let vals = d.map(r => float(r.at(2)))
  let ns = d.map(r => r.at(1))
  let xs = range(names.len())
  lq.diagram(
    width: 265mm, height: 88mm,
    ylim: (0, 118),
    ylabel: [Exact match (%)],
    yaxis: (..axes, ticks: range(0, 101, step: 25).map(v => (v, str(v)))),
    xaxis: (..axes, ticks: xs.map(i => (i, [#names.at(i)\ #text(size: 20pt)[(#ns.at(i) Qs)]]))),
    lq.bar(xs, vals, width: 0.62, fill: blue),
    ..xs.map(i => lq.place(i, vals.at(i) + 3, text(fill: ink, weight: "bold")[#calc.round(vals.at(i))%], align: bottom)),
  )
})

#let chart-baseline = chart-look({
  let rows = csv("data/bench_summary.csv")
  let col(name) = rows.first().position(c => c == name)
  let get(cfg, name) = float(rows.slice(1).find(r => r.at(0) == cfg).at(col(name)))
  let vals = (
    get("direct_llm", "name_grounded"),
    get("direct_llm", "precision_gold"),
    get("full", "f1"),
  ).map(v => v * 100)
  let labels = ([LLM alone:\ names real], [LLM alone: points\ near right answer], [GeoQuery:\ geometry F1])
  let xs = range(3)
  lq.diagram(
    width: 265mm, height: 82mm,
    ylim: (0, 112),
    ylabel: [%],
    yaxis: (..axes, ticks: range(0, 101, step: 25).map(v => (v, str(v)))),
    xaxis: (..axes, ticks: xs.map(i => (i, labels.at(i)))),
    lq.bar(xs, vals, width: 0.6, fill: (orange, orange, blue)),
    ..xs.map(i => lq.place(i, vals.at(i) + 3, text(fill: ink, weight: "bold")[#calc.round(vals.at(i), digits: 1)%], align: bottom)),
  )
})

// ---------------------------------------------------------------- pipeline diagram
#let pipeline = {
  set text(size: 27pt)
  set par(justify: false)
  let sub(t) = text(size: 22pt, fill: muted, t)
  fletcher.diagram(
    spacing: (11mm, 22mm),
    node-stroke: 2.5pt + ink,
    node-fill: white,
    node-inset: 12pt,
    node-corner-radius: 6pt,
    edge-stroke: 3pt + ink,
    node((0, 0), align(center)[*Question*\ #sub[plain English]], width: 80mm, height: 30mm),
    edge("->"),
    node((1, 0), align(center)[*LLM + schema*\ #sub[writes one SELECT]], width: 80mm, height: 30mm, name: <llm>),
    edge("->"),
    node((2, 0), align(center)[*Validate*\ #sub[SELECT only, no DDL]], width: 80mm, height: 30mm),
    edge("->"),
    node((2, 1), align(center)[*Run on PostGIS*\ #sub[read-only, 15 s limit]], width: 80mm, height: 30mm, name: <run>),
    edge(<run.north-west>, <llm.south-east>, "-->", label: sub[repair], label-side: left, label-pos: 0.5),
    edge((2, 1), (1, 1), "->"),
    node((1, 1), align(center)[*GeoJSON*\ #sub[\+ explanation]], width: 80mm, height: 30mm),
    edge("->"),
    node((0, 1), align(center)[*Answer layer*\ #sub[map + the SQL]], width: 80mm, height: 30mm, fill: rgb("#e7f0fb"), stroke: 2.5pt + blue),
  )
}

// ---------------------------------------------------------------- body
// Columns stretch to the footer; the gaps between sections share the spare height.
// body-h = page height minus margins minus the header; tune if the header changes.
#let body-h = 655mm
#grid(
  columns: (1fr, 1fr, 1fr),
  rows: (body-h,),
  column-gutter: 28mm,

  // ---------------- column 1
  [
    #section("01", "Problem & Rationale")
    *Problem:* choosing where to open a shop means weeks of surveys across maps, listings and reports. GIS tools need SQL and specialist skills, and an LLM that answers directly makes up places.

    #v(6pt)
    #grid(
      columns: (1fr, 1fr), rows: 150pt, gutter: 14pt,
      tile("19.5%", [of place names from an LLM alone exist in the city data], col: orange),
      tile("10.6%", [of its points land near the right answer], col: orange),
      tile("0", [of its answers can be checked: no query, no source]),
      tile("Weeks", [of manual survey before choosing a site]),
    )
    #v(6pt)
    An answer you cannot check is not useful for a decision that commits months of rent. We wanted every place, distance and price on the map to come from a real row in a database.

    #v(1fr)
    #section("02", "Aim, Objectives & Approach")
    *Aim:* turn a plain-English question into a verified spatial query on real city data, and use the same data to decide where to open a business.

    #grid(
      columns: (1fr, 1fr), column-gutter: 18pt,
      [
        *Objectives*
        #set par(justify: false)
        - Ask in plain English, no GIS skills
        - Show the SQL behind every answer
        - Evaluate, cost and compare sites
      ],
      [
        *Method*
        #set par(justify: false)
        - Open data, one PostGIS database
        - Schema-grounded LLM writes SQL
        - 39-question benchmark vs LLM alone
      ],
    )
    #v(8pt)
    #bar[The LLM writes the query. The database gives the answer.]

    #v(1fr)
    #section("03", "Real Data Foundation")
    Mumbai is pre-loaded. The same ETL loads any city from OpenStreetMap by its boundary.
    #v(4pt)
    #set par(justify: false)
    #table(
      columns: (auto, 1fr),
      stroke: 1.5pt + luma(200),
      inset: 12pt,
      fill: (x, y) => if x == 0 { tile-bg },
      [*76,000*], [real-estate listings, geocoded to 228 localities],
      [*16.8k*], [road segments],
      [*10.8k*], [businesses and points of interest],
      [*2.2k*], [bus, metro and rail stops],
      [*48*], [administrative boundaries + area-level crime],
    )
  ],

  // ---------------- column 2
  [
    #section("04", "Innovation & Method")
    The model only sees tables and columns that exist, so every place it returns is a row in the database.
    #v(4pt)
    #align(center, pipeline)
    #v(4pt)
    #grid(
      columns: (1fr, 1fr), column-gutter: 18pt,
      [
        #set par(justify: false)
        - Read-only database role
        - One SELECT, checked first
        - 15 s timeout
      ],
      [
        #set par(justify: false)
        - 5,000-feature cap
        - Up to 2 repairs, 1 retry
        - SQL shown, re-runnable
      ],
    )

    #v(1fr)
    #section("05", "Application Demonstration")
    Click a spot for a site report, competition check and cost-to-open plan; pin up to three spots to compare.
    #v(6pt)
    #image("figs/app_competition.jpg", width: 100%)
    #caption[*Competition:* 4 cafes within 1.5 km of Vikhroli (red dots), nearest 1.3 km away; green pins are suggested spots with less competition.]
    #v(6pt)
    #grid(
      columns: (1.374fr, 1.277fr), column-gutter: 14pt, align: top,
      image("figs/app_compare.jpg", width: 100%),
      image("figs/app_plan.jpg", width: 100%),
    )
    #caption[*Compare* Kanjurmarg vs Vikhroli (left) and the *cost-to-open* plan for an 800 sq ft cafe (right).]
  ],

  // ---------------- column 3
  [
    #section("06", "Results & Findings")
    #grid(
      columns: (auto, 1fr), column-gutter: 20pt, align: horizon,
      text(size: 120pt, weight: "bold", fill: blue)[74.4%],
      [*exact match:* 29 of 39 spatial questions return exactly the hand-written gold answer.],
    )
    #v(4pt)
    #grid(
      columns: (1fr, 1fr, 1fr), rows: 130pt, gutter: 14pt,
      tile("88.4%", [geometry F1]),
      tile("100%", [queries ran and returned rows]),
      tile("4.5 s", [median response]),
    )
    #v(10pt)
    #align(center, chart-category)
    #caption[8 of the 10 misses hit a 500-row limit in the prompt, not a wrong query.]
    #v(10pt)
    #align(center, chart-baseline)
    #caption[Same 39 questions. Orange: the LLM answering alone. Blue: GeoQuery.]

    #v(1fr)
    #section("07", "Economic & Social Relevance")
    #grid(
      columns: (1fr, 1fr), gutter: 14pt,
      block(fill: tile-bg, inset: 16pt, width: 100%)[
        #set par(justify: false)
        *Small business* \
        A first-time owner checks rent, footfall, safety and rivals in minutes, before signing a lease. One run put a Vikhroli cafe at *₹51.2 lakh* setup, *12.8-month* payback.
      ],
      block(fill: tile-bg, inset: 16pt, width: 100%)[
        #set par(justify: false)
        *Open and low cost* \
        Open data and open-source software; the hosted LLM is the only paid service. Any city can be loaded with the same pipeline.
      ],
    )

    #v(1fr)
    #section("08", "Conclusion & Future Scope")
    Grounding the LLM in a real database turns guesses into answers you can check.
    *Next:* a larger benchmark, real rental data, travel-time catchments, more cities and a mobile layout.
  ],
)
