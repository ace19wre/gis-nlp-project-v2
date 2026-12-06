// Printed copy only (included from PRINT.typ, after the Publications page):
// the Microsoft CMT confirmation email as evidence of the submission,
// then the paper as submitted to IEEE ICRCICN 2027. The digital copy leaves
// these out.

#set text(font: "Times New Roman", size: 12pt)
#set par(justify: true)

// 1. Submission confirmation (text of the CMT email, cmt-submission-4665.eml).
#pagebreak(weak: true)
== Submission Confirmation

The email below was sent by Microsoft CMT when the paper was submitted. It stands as evidence of the submission until the acceptance decision (due 1 February 2027).

#v(0.5em)
#block(
  width: 100%,
  inset: 12pt,
  stroke: 0.6pt + gray,
  radius: 2pt,
)[
  #set par(justify: false, leading: 0.6em, spacing: 0.9em)
  #set text(size: 10pt)
  #grid(
    columns: (auto, 1fr),
    column-gutter: 10pt,
    row-gutter: 6pt,
    [*From:*], [Microsoft CMT \<noreply\@msr-cmt.org\>],
    [*To:*], [riddhesh.c\@somaiya.edu],
    [*Date:*], [Sun, 06 Dec 2026 05:21:33 +0000 (10:51 IST)],
    [*Subject:*], [2027 Eighth International Conference on Research in Computational Intelligence and Communication Networks : Submission (4665) has been created.],
  )
  #line(length: 100%, stroke: 0.4pt + gray)

  Hello,

  The following submission has been created.

  *Track Name:* ICRCICN2027

  *Paper ID:* 4665

  *Paper Title:* A Natural-Language Geospatial Query and Site-Evaluation System on PostGIS

  *Abstract:* Geospatial analysis supports urban planning, retail strategy and infrastructure decisions, yet traditional GIS platforms demand expertise in spatial query languages and specialised software. Large language models (LLMs) can lower this barrier, but systems that let the model answer directly tend to hallucinate place names and coordinates, which makes their output unverifiable. This paper presents GeoQuery, a Felt-style layered web map driven by a natural-language to PostGIS query engine grounded in open data. An LLM writes a PostGIS query against a documented schema, the query is executed on real data, and the system returns a GeoJSON answer layer, a grounded explanation and the SQL itself. Anyone can read that SQL and run it again. On top of the engine we build intelligent decision tools: a site report, a competition and catchment analysis, a cost-to-open and break-even estimator, and a side-by-side comparison of up to three candidate locations. The system runs on PostgreSQL 16 with PostGIS 3.4, Martin vector tiles and MapLibre GL, and is loaded with Mumbai data from OpenStreetMap, a 76,000-row house-price dataset and area-level crime data; its ETL is designed to generalise to other cities. We describe the architecture, the decision models and their limitations, and report a first benchmark on 39 spatial questions: the engine returns the exact gold answer for 74.4% of them, while a direct-LLM baseline names real places only 19.5% of the time.

  *Created on:* Sun, 06 Dec 2026 05:21:20 GMT

  *Last Modified:* Sun, 06 Dec 2026 05:21:20 GMT

  *Authors:*
  - vwadhe\@somaiya.edu
  - riddhesh.c\@somaiya.edu (Primary)
  - arpit.b\@somaiya.edu
  - chirayu.vyas\@somaiya.edu

  *Primary Subject Area:* Remote Sensing and Geographical Information Systems

  *Secondary Subject Areas:* Natural Language Processing and Large Language Models (LLMs); Smart Cities

  *Submission Files:* main.pdf (461 Kb, Sun, 06 Dec 2026 05:20:41 GMT)

  Thanks,\
  CMT team.
]

// 2. The submitted paper (US Letter pages). The paper's own white margins are
//    cropped off (its content sits inside x 17.6-199.9 mm, y 18.4-257.4 mm),
//    and the content block is scaled to fit between the 35 mm binding margin
//    and a narrow 10 mm right margin, so nothing disappears into the binding.
#let crop = (x: 16mm, y: 16mm, w: 185.5mm, h: 244mm)
#let target-w = 210mm - 35mm - 10mm
#let s = target-w / crop.w
#for p in range(1, 7) {
  // The cropped copy (icrcicn-2027-paper-4665-cropped.pdf) is the original
  // paper with each page cut to the crop box above, still vector.
  // The top margin centres it vertically on the A4 page.
  page(margin: (left: 35mm, right: 10mm, top: (297mm - crop.h * s) / 2, bottom: 0mm), header: none, footer: none)[
    #image("/content/attachments/icrcicn-2027-paper-4665-cropped.pdf", page: p, width: target-w)
  ]
}
