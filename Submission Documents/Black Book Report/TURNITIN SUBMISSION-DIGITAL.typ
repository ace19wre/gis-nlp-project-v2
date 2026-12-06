// ▶ Compile THIS file for the Turnitin AI + plagiarism check.
// Same text as DIGITAL.typ, but the front matter is cut down to the title page
// and the abstract: no cover, blank pages, certificate, approval, declaration,
// acknowledgement, CO-PO mapping, contents or lists.
#import "/config.typ": Title, dataset

#set document(
  title: Title,
  author: dataset.map(student => student.first()),
  date: auto,
)

#set page(paper:"a4", margin: 25mm)

#include "template/front-matter/title-page.typ"
#include "template/front-matter/abstract.typ"

#state("turnitin", false).update(true)
#include "template/body.typ"
