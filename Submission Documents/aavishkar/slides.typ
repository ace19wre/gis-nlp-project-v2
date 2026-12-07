// Aavishkar podium presentation (max 7 min, bell at 6). 16:9, same look as the poster.
// Rules: first slide per Annexure 2; minimum text; no participant / college identity anywhere.
#import "@preview/fletcher:0.5.8" as fletcher: node, edge
#import "@preview/lilaq:0.5.0" as lq

#let ink = rgb("#1d1d1f")
#let blue = rgb("#2878d8")
#let orange = rgb("#ee6a35")
#let tile-bg = luma(242)
#let muted = luma(85)

#set page(width: 338.67mm, height: 190.5mm, margin: (x: 16mm, top: 14mm, bottom: 12mm))
#set text(font: "Fira Sans", size: 24pt, fill: ink)
#set par(justify: false, leading: 0.55em)
#set list(spacing: 0.7em, indent: 0.3em)

// Fill these in
#let category = "Engineering and Technology"
#let level = "UG"

#let total = 11
#let slide(num, title, body) = {
  pagebreak(weak: true)
  block(width: 100%, stroke: (bottom: 2pt + ink), inset: (bottom: 6pt), below: 12pt)[
    #text(size: 36pt, weight: "bold")[#text(fill: blue)[#num /] #title]
  ]
  body
  place(bottom + right, dy: 6mm, text(size: 13pt, fill: muted, context [#counter(page).display() / #total]))
}

#let tile(big, small, col: ink) = block(fill: tile-bg, inset: 14pt, width: 100%, height: 100%)[
  #set par(leading: 0.35em)
  #text(size: 50pt, weight: "bold", fill: col)[#big] \
  #v(2pt)
  #text(size: 21pt, fill: muted)[#small]
]

#let bar(body) = block(fill: ink, inset: 14pt, width: 100%)[
  #text(fill: white, weight: "bold", size: 30pt)[#body]
]

#let caption(body) = text(size: 17pt, fill: muted, body)

// ---------------------------------------------------------------- 1. first slide (Annexure 2)
#page(margin: (x: 16mm, top: 10mm, bottom: 12mm))[
  #align(center)[
    #text(size: 44pt, weight: "bold")[Aavishkar] \
    #v(1mm)
    #text(size: 22pt, weight: "bold")[Inter-Collegiate / Institute / Department Research Convention]
  ]
  #v(6mm)
  #grid(
    columns: (1fr, 1fr),
    text(size: 20pt, weight: "bold")[Category: #text(weight: "regular")[#category]],
    align(right, text(size: 20pt, weight: "bold")[Level: #text(weight: "regular")[#level]]),
  )
  #v(1fr)
  #align(center, text(size: 46pt, weight: "bold")[GeoQuery: Ask a Map in Plain English,\ Get Answers Computed on Real Data])
  #v(1fr)
  #align(center, text(size: 30pt, weight: "bold")[Slot No.: #box(width: 70mm, stroke: (bottom: 2pt), height: 1em)])
]

// ---------------------------------------------------------------- 2. problem
#slide("01", "The Problem")[
  #v(1fr)
  #text(size: 30pt)[Where should I open my shop? Today that means *weeks of surveys* across maps, listings and reports.]
  #v(10pt)
  #grid(
    columns: (1fr, 1fr, 1fr), rows: 175pt, gutter: 16pt,
    tile("Weeks", [of manual survey before choosing a site]),
    tile("SQL + GIS", [skills needed to use today's map tools]),
    tile("19.5%", [of place names from an LLM alone actually exist], col: orange),
  )
  #v(1fr)
  #text(size: 28pt)[Asking an AI chatbot is easy, but it *makes up places* and shows no source. A wrong answer commits months of rent.]
  #v(1fr)
]

// ---------------------------------------------------------------- 3. gap
#slide("02", "What Exists, and the Gap")[
  #set text(size: 24pt)
  #v(1fr)
  #table(
    columns: (1.5fr, 1fr, 1fr, 1fr),
    stroke: 1pt + luma(200),
    inset: 15pt,
    align: (left + horizon, center + horizon, center + horizon, center + horizon),
    fill: (x, y) => if y == 0 { tile-bg } else if y == 4 { rgb("#e7f0fb") },
    [*Approach*], [*No GIS skills*], [*Answers verifiable*], [*Decision tools*],
    [GIS desktop (ArcGIS, QGIS)], [✗], [✓], [partly],
    [Cloud maps (Felt, Mapbox)], [partly], [✓], [✗],
    [LLM answers directly], [✓], [✗], [✗],
    [*GeoQuery (ours)*], [*✓*], [*✓*], [*✓*],
  )
  #v(1fr)
  Recent research turns questions into spatial SQL [1], [2], but stops at the query. Nothing joins plain-English questions, real data and business decisions in one tool.
  #v(1fr)
]

// ---------------------------------------------------------------- 4. aim
#slide("03", "Aim & Objectives")[
  #v(1fr)
  #bar[The LLM writes the query. The database gives the answer.]
  #v(1fr)
  #grid(
    columns: (1fr, 1fr), column-gutter: 24pt,
    [
      *Objectives*
      - Ask in plain English, no GIS skills
      - Every answer computed on real city data
      - Show the SQL behind every answer
      - Evaluate, cost and compare business sites
    ],
    [
      *Research design*
      - One open-data PostGIS database
      - LLM grounded in the documented schema
      - Benchmark: 39 spatial questions with hand-written gold answers
      - Baseline: the same LLM answering alone
    ],
  )
  #v(1fr)
]

// ---------------------------------------------------------------- 5. method
#let pipeline = {
  set text(size: 22pt)
  let sub(t) = text(size: 17pt, fill: muted, t)
  fletcher.diagram(
    spacing: (9mm, 22mm),
    node-stroke: 1.5pt + ink,
    node-fill: white,
    node-inset: 9pt,
    node-corner-radius: 4pt,
    edge-stroke: 2pt + ink,
    node((0, 0), align(center)[*Question*\ #sub[plain English]], width: 70mm, height: 27mm),
    edge("->"),
    node((1, 0), align(center)[*LLM + schema*\ #sub[writes one SELECT]], width: 70mm, height: 27mm, name: <llm>),
    edge("->"),
    node((2, 0), align(center)[*Validate*\ #sub[SELECT only, no DDL]], width: 70mm, height: 27mm),
    edge("->"),
    node((2, 1), align(center)[*Run on PostGIS*\ #sub[read-only, 15 s limit]], width: 70mm, height: 27mm, name: <run>),
    edge(<run.north-west>, <llm.south-east>, "-->", label: sub[repair], label-side: left, label-pos: 0.5),
    edge((2, 1), (1, 1), "->"),
    node((1, 1), align(center)[*GeoJSON*\ #sub[\+ explanation]], width: 70mm, height: 27mm),
    edge("->"),
    node((0, 1), align(center)[*Answer layer*\ #sub[map + the SQL]], width: 70mm, height: 27mm, fill: rgb("#e7f0fb"), stroke: 1.5pt + blue),
  )
}

#slide("04", "Innovation: Grounded Query Engine")[
  #v(1fr)
  #align(center, pipeline)
  #v(1fr)
  #grid(
    columns: (1fr, 1fr), column-gutter: 24pt,
    [
      The model only sees tables that exist, so *every place is a real row* in the database.
    ],
    [
      - Read-only role, 15 s timeout, 5,000-row cap
      - Up to 2 automatic repairs; SQL shown, re-runnable
    ],
  )
  #v(1fr)
]

// ---------------------------------------------------------------- 6. data
#slide("05", "Real Data Foundation")[
  #grid(
    columns: (1fr, 1fr, 1fr), rows: 150pt, gutter: 16pt,
    tile("76,000", [real-estate listings, 228 localities]),
    tile("16.8k", [road segments]),
    tile("10.8k", [businesses and points of interest]),
    tile("2.2k", [bus, metro and rail stops]),
    tile("48", [boundaries + area-level crime]),
    tile("Any city", [same pipeline from OpenStreetMap], col: blue),
  )
  #v(1fr)
  Mumbai is pre-loaded. Open data and open-source software; the hosted LLM is the only paid service.
  #v(1fr)
]

// ---------------------------------------------------------------- 7. demo: competition
#slide("06", "Demo: Is There Room for My Cafe?")[
  #grid(
    columns: (auto, 1fr), column-gutter: 18pt, align: top,
    image("figs/app_competition.jpg", height: 138mm),
    [
      #set text(size: 24pt)
      #v(8mm)
      Click a spot in Vikhroli, ask for *cafe*:
      - *4* cafes within 1.5 km (red dots)
      - Nearest is 1.3 km away
      - Catchment demand *78/100*
      - *2* better spots suggested (green)
    ],
  )
]

// ---------------------------------------------------------------- 8. demo: compare + plan
#slide("07", "Demo: Compare Sites, Cost to Open")[
  #grid(
    columns: (1.374fr, 1.277fr), column-gutter: 14pt, align: top,
    image("figs/app_compare.jpg", width: 100%),
    image("figs/app_plan.jpg", width: 100%),
  )
  #v(6pt)
  #caption[Left: Kanjurmarg vs Vikhroli side by side. Right: setup and running costs for an 800 sq ft cafe. Business figures are model estimates.]
]

// ---------------------------------------------------------------- 9. results
#let chart-look(body) = {
  set text(size: 16pt, fill: muted)
  show: lq.set-spine(stroke: 1.2pt + luma(130))
  show: lq.set-grid(stroke: 0.8pt + luma(225))
  show: lq.cond-set(lq.grid.with(kind: "x"), stroke: none)
  body
}
#let axes = (mirror: false, subticks: none)

#let chart-category = chart-look({
  let d = csv("data/bench_by_category.csv").slice(1)
  let names = d.map(r => if r.at(0) == "compositional" { "Multi-step" } else { upper(r.at(0).at(0)) + r.at(0).slice(1) })
  let vals = d.map(r => float(r.at(2)))
  let xs = range(names.len())
  lq.diagram(
    width: 140mm, height: 72mm,
    ylim: (0, 118),
    ylabel: [Exact match (%)],
    yaxis: (..axes, ticks: range(0, 101, step: 25).map(v => (v, str(v)))),
    xaxis: (..axes, ticks: xs.map(i => (i, names.at(i)))),
    lq.bar(xs, vals, width: 0.62, fill: blue),
    ..xs.map(i => lq.place(i, vals.at(i) + 3, text(fill: ink, weight: "bold")[#calc.round(vals.at(i))%], align: bottom)),
  )
})

#let chart-baseline = chart-look({
  let rows = csv("data/bench_summary.csv")
  let col(name) = rows.first().position(c => c == name)
  let get(cfg, name) = float(rows.slice(1).find(r => r.at(0) == cfg).at(col(name)))
  let vals = (get("direct_llm", "name_grounded"), get("direct_llm", "precision_gold"), get("full", "f1")).map(v => v * 100)
  let labels = ([LLM alone:\ names real], [LLM alone:\ near right answer], [GeoQuery:\ geometry F1])
  let xs = range(3)
  lq.diagram(
    width: 125mm, height: 72mm,
    ylim: (0, 112),
    ylabel: [%],
    yaxis: (..axes, ticks: range(0, 101, step: 25).map(v => (v, str(v)))),
    xaxis: (..axes, ticks: xs.map(i => (i, labels.at(i)))),
    lq.bar(xs, vals, width: 0.6, fill: (orange, orange, blue)),
    ..xs.map(i => lq.place(i, vals.at(i) + 3, text(fill: ink, weight: "bold")[#calc.round(vals.at(i), digits: 1)%], align: bottom)),
  )
})

#slide("08", "Results")[
  #grid(
    columns: (auto, 1fr, 1fr, 1fr), column-gutter: 14pt, rows: 118pt, align: horizon,
    text(size: 76pt, weight: "bold", fill: blue)[74.4%],
    tile("29 / 39", [questions answered exactly]),
    tile("88.4%", [geometry F1]),
    tile("4.5 s", [median response]),
  )
  #v(1fr)
  #grid(
    columns: (1fr, 1fr), column-gutter: 16pt,
    align(center, chart-category),
    align(center, chart-baseline),
  )
  #v(1fr)
  #caption[8 of the 10 misses hit a 500-row limit, not a wrong query. Benchmark: 39 questions, one run.]
]

// ---------------------------------------------------------------- 10. relevance
#slide("09", "Economic Efficiency & Social Relevance")[
  #grid(
    columns: (1fr, 1fr, 1fr), gutter: 14pt,
    ..(
      ([Small business], [A first-time owner checks rent, footfall, safety and rivals in *minutes*, before signing a lease.]),
      ([Cost effective], [Open data, open-source stack; the hosted LLM is the *only paid service*.]),
      ([Wider application], [Same pipeline loads *any city*; useful for clinics, shops, planners and NGOs.]),
    ).map(((h, b)) => block(fill: tile-bg, inset: 18pt, width: 100%, height: 95mm)[
      #text(size: 30pt, weight: "bold")[#h]
      #v(8pt)
      #text(size: 25pt)[#b]
    ]),
  )
  #v(1fr)
  One modelled run: a Vikhroli cafe needs about *₹51.2 lakh* to set up, with a *12.8-month* payback.
]

// ---------------------------------------------------------------- 11. conclusion
#slide("10", "Conclusion & Future Scope")[
  #v(1fr)
  #bar[Grounding the LLM in a real database turns guesses into answers you can check.]
  #v(1fr)
  #grid(
    columns: (1fr, 1fr), column-gutter: 24pt,
    [
      *Achieved*
      - Plain-English questions to verified spatial SQL
      - 74.4% exact vs 19.5% real names for an LLM alone
      - Site, competition, cost and comparison tools
    ],
    [
      *Next*
      - Larger benchmark, repeated runs
      - Real rental data
      - Travel-time catchments
      - More cities, mobile layout
    ],
  )
  #v(1fr)
  #text(size: 15pt, fill: muted)[[1] Kazazi et al., Spatial Text-to-SQL, 2025. [2] Mansourian & Oucheikh, ChatGeoAI, 2024. Data: OpenStreetMap; Mumbai house-price and crime datasets.]
]
