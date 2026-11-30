// Flowcharts of the methodology (Chapter 3). Each function returns one diagram.
// Shapes: rounded box = start/end, rectangle = step, diamond = decision.
#import "@preview/fletcher:0.5.8" as fletcher: node, edge

#let fs = 10pt           // text size inside the flowcharts
#let ok-fill = rgb("#e8f5e9")
#let ok-stroke = 0.8pt + rgb("#2e7d32")

// Node text: not justified, no hyphenation, single-spaced (the chapter's body style is not
// meant for short labels inside shapes).
#let lbl(body) = {
  set par(justify: false, leading: 0.45em, first-line-indent: 0pt)
  set text(size: fs, hyphenate: false)
  body
}

#let step(pos, body, name, w: 52mm) = node(pos, block(width: w, align(center, lbl(body))), name: name)
#let stop(pos, body, name, w: 44mm, good: false) = node(pos, block(width: w, align(center, lbl(body))), name: name,
  shape: fletcher.shapes.pill, ..(if good { (fill: ok-fill, stroke: ok-stroke) } else { (:) }))
#let ask(pos, body, name) = node(pos, align(center, lbl(body)), name: name, shape: fletcher.shapes.diamond, fill: luma(243), inset: 7pt)
#let tag(t) = { set par(justify: false, leading: 0.45em); text(size: 9pt, hyphenate: false, t) }

#let _base = (
  node-stroke: 0.8pt,
  node-inset: 5pt,
  node-corner-radius: 3pt,
  edge-stroke: 0.8pt,
)

// ---------------------------------------------------------------- query engine, control flow of one question
#let fc-query-flow() = fletcher.diagram(
  .._base,
  spacing: (16mm, 8mm),
  stop((0, 0), [Question received], <q>),
  step((0, 1), [Intent check (LLM)], <intent>, w: 34mm),
  stop((1, 1), [Could not interpret the question], <nointent>, w: 40mm),
  ask((0, 2), [Clear spatial\ query?], <clear>),
  stop((1, 2), [Return a follow-up question], <follow>, w: 40mm),
  step((0, 3), [Generate SQL (LLM): schema description, plus the error text or a loosening hint after a failed attempt], <gen>, w: 50mm),
  step((0, 4), [Validate (single SELECT, no forbidden keyword), then execute as the read-only role], <exe>, w: 50mm),
  ask((0, 5), [Rows\ returned?], <rows>),
  ask((-1, 5), [First empty\ result?], <first>),
  ask((1, 5), [Attempts left?\ (at most 4)], <left>),
  ask((1, 6), [Any attempt\ ran?], <ran>),
  step((0, 6), [Keep the best attempt (the one with most rows)], <keep>, w: 44mm),
  stop((1, 7), [Ask the user to rephrase], <rephrase>, w: 40mm),
  step((0, 7), [Explain the result (LLM); fall back to a row count], <expl>, w: 44mm),
  stop((0, 8), [Return layer, explanation, SQL and attempts], <done>, w: 50mm, good: true),
  edge(<q>, <intent>, "-|>"),
  edge(<intent>, <nointent>, "-|>", label: tag[LLM call\ fails], label-side: left, label-pos: 0.5),
  edge(<intent>, <clear>, "-|>"),
  edge(<clear>, <follow>, "-|>", label: tag[No], label-side: left),
  edge(<clear>, <gen>, "-|>", label: tag[Yes], label-side: right),
  edge(<gen>, <exe>, "-|>"),
  edge(<exe>, <rows>, "-|>"),
  edge(<rows>, <keep>, "-|>", label: tag[Yes], label-side: right),
  edge(<rows>, <first>, "-|>", label: tag[No: empty], label-side: right),
  edge(<rows>, <left>, "-|>", label: tag[No: DB error], label-side: left),
  edge(<first>, (-1, 3), <gen>, "-|>", label: tag[Yes: retry once\ with a loosening\ hint], label-side: left, label-pos: 0.35),
  edge(<first>, (-1, 6), <keep>, "-|>", label: tag[No: keep\ best attempt], label-side: right, label-pos: 0.25),
  edge(<left>, (1, 3), <gen>, "-|>", label: tag[Yes: retry with\ the error text], label-side: right, label-pos: 0.35),
  edge(<left>, <ran>, "-|>", label: tag[No], label-side: right),
  edge(<ran>, <keep>, "-|>", label: tag[Yes], label-side: left),
  edge(<ran>, <rephrase>, "-|>", label: tag[No], label-side: right),
  edge(<keep>, <expl>, "-|>"),
  edge(<expl>, <done>, "-|>"),
)

// ---------------------------------------------------------------- loading a city (ETL)
#let fc-etl() = fletcher.diagram(
  .._base,
  spacing: (12mm, 6mm),
  stop((0, 0), [Start: city name (for example "Mumbai, India")], <start>, w: 80mm),
  step((0, 1), [Create or find the city record; resolve the city polygon from OpenStreetMap], <city>, w: 84mm),
  step((0, 2), [OpenStreetMap layers, each clipped to the polygon: boundaries, wards, roads, transit stops, points of interest], <osm>, w: 84mm),
  step((0, 3), [Real estate: geocode each region once (Nominatim, cached); place listings near the region centre], <re>, w: 84mm),
  step((0, 4), [Crime and safety: load the area scores], <crime>, w: 84mm),
  step((0, 5), [Write the schema catalog], <cat>, w: 84mm),
  ask((0, 6), [Boundaries loaded, and\ roads or POIs loaded?], <core>),
  stop((0, 7), [City status: ready], <ready>, w: 44mm, good: true),
  stop((1, 6), [City status: error], <err>, w: 44mm),
  node((1, 3), block(width: 44mm, align(center, text(size: 9pt)[Note: each layer loads on its own, so if one fails the rest still continue.])), stroke: (paint: luma(120), thickness: 0.6pt, dash: "dashed"), name: <note>),
  edge(<start>, <city>, "-|>"),
  edge(<city>, <osm>, "-|>"),
  edge(<osm>, <re>, "-|>"),
  edge(<re>, <crime>, "-|>"),
  edge(<crime>, <cat>, "-|>"),
  edge(<cat>, <core>, "-|>"),
  edge(<core>, <ready>, "-|>", label: tag[Yes], label-side: right),
  edge(<core>, <err>, "-|>", label: tag[No], label-side: right),
)

// ---------------------------------------------------------------- competition and catchment analysis
#let fc-competition() = fletcher.diagram(
  .._base,
  spacing: (10mm, 6mm),
  stop((0, 0), [Location, business type and radius (default 1500 m)], <in>, w: 80mm),
  step((0, 1), [Fetch points of interest and transit stops within 1.5 times the radius], <fetch>, w: 82mm),
  step((0, 2), [Competitors: places of the business category inside the radius; density per km#super[2] and saturation label], <comp>, w: 82mm),
  step((0, 3), [Demand index D (0 to 100): count five amenity groups and transit stops, cap each count, weight by business type], <dem>, w: 82mm),
  step((0, 4), [5 by 5 grid of candidate spots covering ±0.9 × the radius around the point: demand and competitors within 500 m of each spot], <grid>, w: 82mm),
  step((0, 5), [Opportunity of each spot = D / (1 + competitors)], <opp>, w: 82mm),
  ask((0, 6), [A spot with D ≥ 15 and an\ opportunity ≥ 15% higher?], <thr>),
  step((0, 7), [Suggest up to three best spots], <sug>, w: 60mm),
  step((1, 7), [No better spot to suggest], <none>, w: 48mm),
  stop((0, 8), [Return the report], <out>, w: 44mm, good: true),
  edge(<in>, <fetch>, "-|>"),
  edge(<fetch>, <comp>, "-|>"),
  edge(<comp>, <dem>, "-|>"),
  edge(<dem>, <grid>, "-|>"),
  edge(<grid>, <opp>, "-|>"),
  edge(<opp>, <thr>, "-|>"),
  edge(<thr>, <sug>, "-|>", label: tag[Yes], label-side: right),
  edge(<thr>, (1, 6), <none>, "-|>", label: tag[No], label-side: left, label-pos: 0.3),
  edge(<sug>, <out>, "-|>"),
  edge(<none>, (1, 8), <out>, "-|>"),
)

// ---------------------------------------------------------------- cost to open and break-even
#let fc-cost() = fletcher.diagram(
  .._base,
  spacing: (7mm, 6mm),
  stop((1, 0), [Business type, location, store area and tier], <in>, w: 52mm),
  step((1, 1), [Median sale price per sq ft of listings within 2.5 km], <med>, w: 52mm),
  ask((1, 2), [Listings\ found?], <found>),
  step((0, 3), [Rent = median price × 0.5% × 1.15 × area], <rent>, w: 36mm),
  step((2, 3), [Rent = 120 rupees per sq ft per month × area], <dflt>, w: 36mm),
  ask((1, 4), [LLM\ available?], <llm>),
  step((0, 5), [LLM writes the other line items], <li>, w: 36mm),
  step((2, 5), [Heuristic line items from the floor area], <heur>, w: 36mm),
  step((1, 6), [Totals: one-time cost (with a 6-month deposit), monthly cost, working capital (3 months)], <tot>, w: 52mm),
  step((1, 7), [Customers/day = (area/100) × benchmark per 100 sq ft × footfall × competition factor; revenue = customers × average ticket × 30], <rev>, w: 52mm),
  step((1, 8), [Three scenarios (×0.7, ×1.0, ×1.3): daily customers, revenue, profit and payback. Break-even revenue and break-even customers/day are computed once.], <scen>, w: 52mm),
  stop((1, 9), [Return the cost report], <out>, w: 36mm, good: true),
  edge(<in>, <med>, "-|>"),
  edge(<med>, <found>, "-|>"),
  edge(<found>, <rent>, "-|>", label: tag[Yes], label-side: left),
  edge(<found>, <dflt>, "-|>", label: tag[No], label-side: right),
  edge(<rent>, <llm>, "-|>"),
  edge(<dflt>, <llm>, "-|>"),
  edge(<llm>, <li>, "-|>", label: tag[Yes], label-side: left),
  edge(<llm>, <heur>, "-|>", label: tag[No], label-side: right),
  edge(<li>, <tot>, "-|>"),
  edge(<heur>, <tot>, "-|>"),
  edge(<tot>, <rev>, "-|>"),
  edge(<rev>, <scen>, "-|>"),
  edge(<scen>, <out>, "-|>"),
)
