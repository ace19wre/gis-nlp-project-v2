// Builds Chapter3_flowcharts.pdf: the four Chapter 3 flowcharts, one per page.
// Build:  typst compile flowcharts-pdf.typ Chapter3_flowcharts.pdf
// The drawings themselves live in flowcharts.typ. Edit THAT file, not this one.
#import "flowcharts.typ": *

#set page(width: auto, height: auto, margin: 14pt)
#set text(font: "Times New Roman", size: 12pt)

#align(center)[Figure 3.3: Flowchart of one question in the query engine]
#v(6pt)
#fc-query-flow()
#pagebreak()
#align(center)[Figure 3.4: Flowchart of the competition and catchment analysis]
#v(6pt)
#fc-competition()
#pagebreak()
#align(center)[Figure 3.5: Flowchart of the cost-to-open and break-even estimate]
#v(6pt)
#fc-cost()
#pagebreak()
#align(center)[Figure 3.6: Flowchart of loading a city into the database]
#v(6pt)
#fc-etl()
