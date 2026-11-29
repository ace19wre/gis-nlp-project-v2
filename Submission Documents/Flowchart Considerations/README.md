# 🚨🚨🚨 STOP. READ THIS FIRST. 🚨🚨🚨

# ⛔ DO NOT INVENT ANYTHING. ⛔

# ✏️ EDIT ONLY `flowcharts.typ` IN THIS FOLDER ✏️

---

# 👋 What this folder is

These are the **4 flowcharts of Chapter 3 (Methodology)** of our college Black Book, drawn in code (Typst + the `fletcher` package).
They are **vector diagrams**, not images. Change the code, rebuild, get a new PDF.

| Figure | Function in `flowcharts.typ` | What it shows |
|---|---|---|
| 3.3 | `fc-query-flow` | one question in the query engine: validate, run, retry |
| 3.4 | `fc-competition` | competition and catchment analysis |
| 3.5 | `fc-cost` | cost-to-open and break-even estimate |
| 3.6 | `fc-etl` | loading a city into the database |

**Files**

| File | Purpose |
|---|---|
| `flowcharts.typ` | ⭐ **the drawings. This is the only file you edit.** |
| `flowcharts-pdf.typ` | puts the 4 drawings on 4 pages (you almost never edit this) |
| `Chapter3_flowcharts.pdf` | the current result, to look at |

---

# 🔨 How to rebuild

Needs the [Typst](https://typst.app) command (`winget install --id Typst.Typst`). Times New Roman must be installed (Windows and macOS have it). First run downloads `fletcher 0.5.8`, so you need internet.

```bash
typst compile flowcharts-pdf.typ Chapter3_flowcharts.pdf
```

Then open the PDF and **look at every page**. Do not say "done" without looking.

---

# ❌ HARD RULES (these have already caused problems once)

1. **Edit only `flowcharts.typ`.** Do not touch anything outside this folder.
2. **Do not rename the 4 functions** (`fc-query-flow`, `fc-etl`, `fc-competition`, `fc-cost`). The Black Book imports them by name. Rename one and the whole book stops compiling.
3. **Keep every chart narrower than 150 mm.** That is the text width of the printed book. Wider charts get cut off. Check after every change: open the PDF, a page is exactly as wide as its chart (plus a small margin).
4. **Keep every chart under about 190 mm tall**, so the chart, its caption and a sentence fit on one page.
5. **The project is called GeoQuery.** Never use any older or other name for it, in the charts or anywhere else. If you see one in the repo, ask Arpit.
6. **No bold text for emphasis** inside the charts. Our guide dislikes it.
7. **Do not invent behaviour.** Every box must be true of the real code (see the table below). If you are not sure, **ask Arpit**, do not guess.
8. **Vector only.** No screenshots, no image files.

---

# 🎨 Style (keep the charts looking like a set)

- Rounded pill = **start / end**. Rectangle = **step**. Diamond = **decision**. **Green pill** = successful end.
- Text size 10 pt inside boxes, 9 pt on arrow labels (`Yes` / `No`).
- Each box has a fixed width `w:`. If you lengthen the text, raise `w:`; if the chart gets too wide, shorten the text instead.
- Typst `spacing` in `fletcher` is the **gap between** boxes, not the distance between centres.

---

# ✅ What each chart must stay true to

The real code lives in the repo, **read-only for you**, in the folders `app/` and `etl/` at the top level of the repo.

| Chart | Source of truth | Facts the chart relies on |
|---|---|---|
| 3.3 query flow | `app/services/geo_engine.py` (`run_nl_query`) | intent check first; SQL must be one `SELECT`/`WITH` with no forbidden keyword; runs as the read-only role; at most **4** attempts (2 repairs after errors + 1 loosening after an empty result + the first); best attempt kept = the one with most rows; explanation falls back to a plain row count |
| 3.4 competition | `app/services/competitor_analysis.py` | fetches within **1.5 x radius**; 5 x 5 grid; each spot scored demand / (1 + competitors within 500 m); suggest spots with demand **at least 15** and score **15% above** the clicked spot; **up to 3** spots |
| 3.5 cost | `app/services/business_estimator.py` | median sale price within **2.5 km**; rent = median x **0.5%** x **1.15** x area; default **120 rupees** per sq ft per month if no listings; deposit **6 months**; working capital **3 months**; scenarios **x0.7 / x1.0 / x1.3**; LLM writes other line items with a fallback if it is unavailable |
| 3.6 loading a city | `etl/run.py` | boundaries, wards, roads, transit, points of interest, real estate, crime, then the catalog; city is **ready** only if boundaries loaded **and** (roads or points of interest) loaded |

## ⚠️ Known simplifications (you may improve these)

- Figure 3.5 does not show the per-business-type benchmarks (customers per day, average ticket).

---

# 🤝 When you are done

1. Rebuild and **look at all 4 pages**.
2. Send Arpit **only `flowcharts.typ`** (and the new PDF), plus **a list of what you changed and why**.
3. Arpit copies it to `Submission Documents/Black Book Report/content/flowcharts.typ` and recompiles the book. **Do not do that step yourself.**

## 📝 Change log (add a line for every change)

| Date | Who | What changed | Why |
|---|---|---|---|
| 2026-11-05 | Riddhesh (review) | 3.3: split the "No" branch of "Rows returned?" into DB error (retry with the error text, at most 4 attempts) and empty (retry once with a loosening hint, else keep best attempt); added "Could not interpret the question" exit after the intent check | Matches `run_nl_query`: errors and empty results are handled separately; intent-LLM failure returns early |
| 2026-11-05 | Riddhesh (review) | 3.4: default radius 1500 m; grid covers ±0.9 × radius | `competitor_analysis.py` (`radius_m=1500`, `span = r_km * 0.9`) |
| 2026-11-05 | Riddhesh (review) | 3.5: exact customers/revenue formula; break-even computed once, not per scenario | `business_estimator._revenue_model` |
| 2026-11-05 | Riddhesh (review) | 3.6: note that each layer loads on its own | `etl/run.py` `_run` catches each layer's failure |
