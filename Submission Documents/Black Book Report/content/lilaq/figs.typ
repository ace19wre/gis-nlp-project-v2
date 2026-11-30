// Lilaq versions of the four data figures in the paper. Data comes from the CSV
// files in data/, copied from the benchmark and weight-study results (read only).
// No font is set here, so the figures inherit the paper's text font.
#import "@preview/lilaq:0.5.0" as lq

#let c-blue = rgb("#2878d8")
#let c-orange = rgb("#ee6a35")
#let c-light = rgb("#a6c8f2")
#let c-green = rgb("#1aa07a")
#let c-amber = rgb("#f0a30a")
#let c-pink = rgb("#e377a8")
#let c-grid = luma(228)
#let c-ink = luma(70)

// Shared look: small text, light grid, no mirrored top/right axes.
#let _look(body, grid-x: false) = {
  set text(size: 9.5pt, fill: c-ink, hyphenate: false)
  set par(justify: false, leading: 0.45em)
  show: lq.set-spine(stroke: 0.6pt + luma(130))
  show: lq.set-grid(stroke: 0.5pt + c-grid)
  // The rule must sit at this level: inside an `if` block it would end with the block.
  show: if grid-x { it => it } else { lq.cond-set(lq.grid.with(kind: "x"), stroke: none) }
  body
}

#let axes-base = (mirror: false, subticks: none)

// Two decimals, e.g. 0.9 -> "0.90".
#let fmt2(v) = {
  let s = str(calc.round(v, digits: 2))
  if not s.contains(".") { s + ".00" } else if s.len() == 3 { s + "0" } else { s }
}

// One decimal, e.g. 57 -> "57.0".
#let fmt1(v) = {
  let s = str(calc.round(v, digits: 1))
  if s.contains(".") { s } else { s + ".0" }
}

#let swatch(col) = box(width: 7pt, height: 7pt, fill: col, baseline: 1pt)

// Exact-match accuracy per question category, full engine vs first attempt only.
#let fig-category(w: 10cm, h: 5.6cm) = _look({
  let d = csv("data/bench_by_category.csv").slice(1)
  let cats = d.map(r => upper(r.at(0).at(0)) + r.at(0).slice(1))
  let full = d.map(r => float(r.at(2)))
  let xs = range(cats.len())
  align(center, lq.diagram(
    width: w, height: h,
    ylim: (0, 112),
    ylabel: [Exact match (% of questions)],
    yaxis: (..axes-base, ticks: range(0, 101, step: 20).map(v => (v, str(v)))),
    xaxis: (..axes-base, ticks: xs.map(i => (i, rotate(20deg, origin: top + right, reflow: true, cats.at(i))))),
    legend: none,
    lq.bar(xs, full, width: 0.6, fill: c-blue),
    ..xs.map(i => lq.place(i, full.at(i) + 2, [#fmt1(full.at(i))%], align: bottom)),
  ))
})

// Grounding of the direct-LLM baseline next to the engine's geometry F1.
#let fig-baseline(w: 10cm, h: 5.6cm) = _look({
  let rows = csv("data/bench_summary.csv")
  let col(name) = rows.first().position(c => c == name)
  let get(cfg, name) = float(rows.slice(1).find(r => r.at(0) == cfg).at(col(name)))
  let vals = (
    get("direct_llm", "name_grounded"),
    get("direct_llm", "coord_grounded"),
    get("direct_llm", "precision_gold"),
    get("full", "f1"),
  ).map(v => v * 100)
  let labels = ([Names in\ the DB], [Near a real\ feature], [Near a gold\ feature], [Engine\ F1 vs gold])
  let xs = range(4)
  lq.diagram(
    width: w, height: h,
    ylim: (0, 108),
    ylabel: [Share (%)],
    yaxis: (..axes-base, ticks: range(0, 101, step: 20).map(v => (v, str(v)))),
    xaxis: (..axes-base, ticks: xs.map(i => (i, labels.at(i)))),
    lq.bar(xs, vals, width: 0.62, fill: (c-orange, c-orange, c-orange, c-blue)),
    ..xs.map(i => lq.place(i, vals.at(i) + 2, [#fmt1(vals.at(i))%], align: bottom)),
  )
})

// Rank agreement (Kendall tau) of each weighting scheme with the hand-picked weights.
#let fig-tau(w: 8.6cm, h: 6.2cm) = _look(grid-x: true, {
  let d = csv("data/weight_rank_agreement.csv").slice(1).filter(r => r.at(0) != "Baseline (hand-picked)")
  let rename = (
    "Scenario: Student": "Scenario Student",
    "Scenario: Premium": "Scenario Premium",
    "Scenario: Budget": "Scenario Budget",
    "TOPSIS (baseline w)": "TOPSIS",
  )
  let items = d.map(r => (
    name: rename.at(r.at(0), default: r.at(0)),
    top5: int(r.at(1)),
    tau: float(r.at(3)),
  )).sorted(key: it => -it.tau)
  let n = items.len()
  let ys = range(n).map(i => n - 1 - i)
  let kind(it) = if it.tau <= 0 { 2 } else if it.top5 == 5 { 0 } else { 1 }
  let pick(k) = (
    x: items.filter(it => kind(it) == k).map(it => it.tau),
    y: items.enumerate().filter(((i, it)) => kind(it) == k).map(((i, it)) => n - 1 - i),
  )
  let a = pick(0)
  let b = pick(1)
  let c = pick(2)
  lq.diagram(
    width: w, height: h,
    xlim: (-0.2, 1.45), ylim: (-0.6, n - 0.4),
    xlabel: [Kendall's $tau$ vs hand-picked weights (top-5 overlap)],
    xaxis: (..axes-base, ticks: range(-1, 7).map(i => (i * 0.2, if i == 0 { "0" } else { fmt1(i * 0.2).replace("-", "−") }))),
    yaxis: (..axes-base, ticks: items.enumerate().map(((i, it)) => (n - 1 - i, it.name)), subticks: none),
    legend: (position: bottom + right, dy: -2pt, stroke: none, fill: none),
    lq.vlines(0, stroke: 0.6pt + luma(130)),
    lq.hbar(a.x, a.y, width: 0.62, fill: c-blue, label: [Same top 5]),
    lq.hbar(b.x, b.y, width: 0.62, fill: c-light, label: [Top 5 partly differs]),
    lq.hbar(c.x, c.y, width: 0.62, fill: c-orange, label: [No rank agreement]),
    ..items.enumerate().map(((i, it)) => lq.place(
      calc.max(it.tau, 0) + 0.02, n - 1 - i,
      [#calc.round(it.tau, digits: 2) (#it.top5/5)],
      align: left + horizon,
    )),
  )
})

// One-at-a-time sensitivity of the ranking to each criterion's weight.
#let fig-oat(w: 10cm, h: 5.6cm) = _look(grid-x: true, {
  let d = csv("data/weight_oat_sensitivity.csv").slice(1)
  let crits = (
    ("footfall", c-blue), ("youth", c-orange), ("access", c-green),
    ("rent", c-amber), ("competition", c-pink),
  )
  lq.diagram(
    width: w, height: h,
    xlim: (-32, 32), ylim: (0.9, 1.006),
    xlabel: [Change in one criterion's weight (%)],
    ylabel: [Kendall's $tau$ vs hand-picked ranking],
    xaxis: (..axes-base, ticks: range(-30, 31, step: 10).map(v => (v, [#v]))),
    yaxis: (..axes-base, ticks: (0.90, 0.92, 0.94, 0.96, 0.98, 1.00).map(v => (v, fmt2(v)))),
    legend: (position: bottom + center, dx: 20pt, dy: -2pt, stroke: none, fill: none),
    ..crits.map(((name, col)) => {
      // At 0% change the ranking is the hand-picked one, so tau = 1 by definition.
      let pts = (d.filter(r => r.at(0) == name).map(r => (float(r.at(1)), float(r.at(2)))) + ((0.0, 1.0),)).sorted(key: p => p.at(0))
      lq.plot(
        pts.map(p => p.at(0)), pts.map(p => p.at(1)),
        color: col, stroke: 1pt + col, mark: "o", mark-size: 3.2pt, label: name,
      )
    }),
  )
})
