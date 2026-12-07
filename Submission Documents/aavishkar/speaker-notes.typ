// Speaker notes + likely judge questions for the Aavishkar podium presentation (slides.pdf).
#let ink = rgb("#1d1d1f")
#let blue = rgb("#2878d8")
#let muted = luma(85)
#let tile-bg = luma(242)

#set document(title: "GeoQuery: speaker notes")
#set page(paper: "a4", margin: (x: 20mm, y: 18mm),
  footer: context align(right, text(size: 9pt, fill: muted)[#counter(page).display() / #counter(page).final().first()]))
#set text(font: "Fira Sans", size: 11.5pt, fill: ink)
#set par(justify: false, leading: 0.6em, spacing: 0.85em)

#let box-note(body) = block(fill: tile-bg, inset: 10pt, width: 100%, radius: 3pt, body)

// One slide's notes: number, title, clock time at the end of the slide.
#let slide(n, title, clock, body) = block(breakable: false, above: 16pt)[
  #grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
    text(size: 14pt, weight: "bold")[#text(fill: blue)[Slide #n] · #title],
    text(size: 10pt, fill: muted)[end by *#clock*])
  #v(-4pt)
  #line(length: 100%, stroke: 1pt + ink)
  #body
]

// One judge question with its answer.
#let qa(q, a) = block(breakable: false, above: 11pt)[
  #text(weight: "bold")[Q. #q] \
  #a
]

#align(center)[
  #text(size: 22pt, weight: "bold")[GeoQuery: Speaker Notes] \
  #text(size: 12pt, fill: muted)[Aavishkar podium presentation · 11 slides · goes with slides.pdf]
]
#v(6pt)

#box-note[
  *Timing:* the limit is 7 min, with a warning bell at 6:00 and 15 s grace. The notes are about 860 spoken words, roughly *6 min 20 s* at a calm 135 words a minute. Each slide shows the clock time to reach by its end.

  *Identity:* introduce yourself *by slot number only*. Never say the college, the department, the guide's name or your own names, during the talk or in the discussion. Revealing identity means disqualification.
]

= Part 1: What to say

#slide(1, "Title", "0:15")[
  Good morning, respected judges. I am the participant from slot number \_\_\_.
  Our project is *GeoQuery: ask a map in plain English, and get answers computed on real data.*
  It sits in the Engineering and Technology category, at the undergraduate level.
]

#slide(2, "The Problem", "0:50")[
  Imagine you want to open a small cafe. The first question is: _where?_
  Today, answering that means weeks of surveys across maps, property listings and reports.
  The professional tools that could help, GIS software, need SQL and specialist training.
  The easy option is to ask an AI chatbot. But when we tested an LLM answering on its own, *only 19.5% of the place names it gave actually exist.* It makes places up, and it shows no source.
  For a decision that commits months of rent, an answer you cannot check is not useful.
]

#slide(3, "What Exists, and the Gap", "1:25")[
  This table compares what exists.
  Desktop GIS is verifiable but needs expertise. Cloud maps are easier but still manual, layer by layer.
  An LLM answering directly needs no skills, but nothing it says can be verified.
  Recent research converts questions into spatial SQL, but it stops at the query.
  *No single tool combines plain English, real data you can verify, and business decisions.* That is the gap we address.
]

#slide(4, "Aim & Objectives", "2:00")[
  Our core idea is one line: *the LLM writes the query; the database gives the answer.*
  Our objectives: anyone can ask in plain English; every answer is computed on real city data; the SQL behind every answer is shown; and the same data supports evaluating, costing and comparing business sites.
  For the research design, we built one open-data spatial database, grounded the LLM in its documented schema, and measured it on 39 spatial questions with hand-written correct answers, against the same LLM answering alone.
]

#slide(5, "Innovation: Grounded Query Engine", "2:45")[
  Here is how a question flows.
  The user types a question. The LLM sees a description of only the tables and columns that exist, and writes one SELECT query.
  We validate it: a single read-only query, nothing that can change data.
  It runs on PostGIS under a read-only role with a 15-second limit. If it fails or returns nothing, the error goes back to the model to repair, at most twice.
  The rows become a map layer with a short explanation, *and the SQL itself*, so anyone can re-run it.
  Because the model can only reference real tables, *every place on the map is a real row in the database.* That is what removes hallucination.
]

#slide(6, "Real Data Foundation", "3:10")[
  The system runs on real open data: 76,000 real-estate listings across 228 localities, 16,800 road segments, nearly 11,000 businesses and points of interest, 2,200 transit stops, and area-level crime data.
  Mumbai is pre-loaded, but the same pipeline loads *any city* from OpenStreetMap.
  Everything is open-source; the hosted LLM is the only paid part.
]

#slide(7, "Demo: Is There Room for My Cafe?", "3:45")[
  Let us use it. I click a spot in Vikhroli and ask about a cafe.
  Within 1.5 km there are *4 cafes*, shown as red dots; the nearest is 1.3 km away. So competition is low.
  Catchment demand, from nearby offices, schools, shops and transit, scores *78 out of 100*.
  It also scans the area and suggests *two better spots*, in green, with high demand and no competitor within 500 metres.
]

#slide(8, "Demo: Compare Sites, Cost to Open", "4:20")[
  Next, I pin two candidates, Kanjurmarg and Vikhroli, and compare them side by side: price, transit distance, amenities, safety, rent and payback. The star marks the better value in each row.
  On the right is the cost-to-open plan for an 800 square-foot cafe: setup, monthly costs and break-even.
  The site figures are measured from the data; the business figures are clearly marked as model estimates.
]

#slide(9, "Results", "5:05")[
  Now the evaluation. On 39 spatial questions, the engine returned *exactly* the correct answer for *29, which is 74.4%*, with a geometry F1 of 88.4%, and a median response of 4.5 seconds.
  On the left, named-area and ranking questions reached 100%. Listings were weakest, and *8 of the 10 misses were caused by a 500-row limit*, not a wrong query.
  On the right is the key comparison: the LLM alone gets real place names 19.5% of the time, and lands near the right answer only 10.6% of the time. *GeoQuery scores 88.4%.*
]

#slide(10, "Economic Efficiency & Social Relevance", "5:40")[
  Why this matters.
  For a *small business*, a first-time owner can check rent, footfall, safety and competition in minutes, _before_ signing a lease, instead of after.
  It is *cost-effective*: open data and open-source software, with the LLM as the only paid service.
  And it has *wide application*: the same pipeline works for clinics, shops, planners and NGOs, in any city.
  In one modelled run, a Vikhroli cafe needed about 51 lakh rupees to set up, with a payback of about 13 months.
]

#slide(11, "Conclusion & Future Scope", "6:15")[
  To conclude: *grounding the LLM in a real database turns guesses into answers you can check.*
  We turn plain English into verified spatial SQL, we reach 74.4% exact accuracy where an LLM alone gets only 19.5% of names right, and we built decision tools on top.
  Next, we plan a larger benchmark with repeated runs, real rental data, travel-time catchments instead of circles, and more cities.
  Thank you. We are happy to take your questions.
]

#v(10pt)
#box-note[
  *If you are running short of time*, cut in this order (about 15–20 s saved each):
  + Slide 6: say only "76,000 listings and 11,000 businesses, any city."
  + Slide 3: skip reading the table row by row; say only the gap sentence.
  + Slide 10: drop the 51 lakh example.
]

#pagebreak()
= Part 2: Likely judge questions

#box-note[
  The discussion lasts at most 3 minutes, and only the judges ask. Keep each answer under about 30 seconds: give the answer first, then one number or reason. *Admit limitations plainly*; judges score honesty higher than a dodge. Grouped by the marking criteria.
]

== Innovation and novelty (30 marks)

#qa("How is this different from just asking ChatGPT?")[
  ChatGPT answers from memory, so it invents places: in our test only 19.5% of its place names existed, and only 10.6% of its points were near the right answer. In GeoQuery the LLM only *writes a query*; the database computes the answer, and we show the SQL so it can be checked. Our geometry F1 is 88.4%.
]

#qa("Isn't this just text-to-SQL, which already exists?")[
  Text-to-SQL research generates the query and stops. We add three things: grounding in a documented *spatial* schema with real city data, safeguards (read-only, validation, repair), and decision tools built on the same data: competition analysis, cost to open and site comparison. The combination is new, not the SQL step alone.
]

#qa("Why not rank areas with a weighted score, like standard site-selection methods?")[
  We tested that. Our earlier version ranked 40 areas with hand-picked weights. A sensitivity study showed the ranking depends heavily on the weighting scheme: across 1,000 random weight sets the median rank agreement (Kendall's tau) was only 0.33, and no area stayed in the top five more than 45% of the time. The weights are an opinion built into the result, so we moved to measured spatial queries.
]

== Rationale (10 marks)

#qa("Who actually needs this?")[
  First-time business owners choosing a shop location, and also clinics, small chains, planners and NGOs: anyone with a location question but no GIS team. They currently survey by hand or guess.
]

#qa("What did the literature lack?")[
  Existing GIS tools need expertise; cloud maps are still manual; LLM systems either answer without data or stop at producing SQL. None return a verifiable answer *and* support a business decision in one place.
]

== Research design and methodology (10 marks)

#qa("How did you measure accuracy?")[
  39 spatial questions in six categories, each with a hand-written correct SQL query. We compare the set of map features the engine returns with the correct set: *exact match* (identical sets) was 74.4%, and *geometry F1*, which gives partial credit, was 88.4%. We compared against the same LLM answering directly without a database.
]

#qa("What were the failures?")[
  10 of 39. Eight were caused by a 500-row limit in our prompt: the correct answer had more rows, so ours was cut off. The other two were over-broad categories, such as including universities when asked for colleges. None were invented places.
]

#qa("39 questions and one run: isn't that small?")[
  Yes, and we say so: it is a first benchmark, so the figures carry real uncertainty. A larger benchmark with repeated runs and other models is our first future step.
]

#qa("What happens if the LLM writes a wrong or dangerous query?")[
  The query must be a single SELECT, with no statements that change data. It runs under a read-only database role with a 15-second timeout and a 5,000-feature cap. If it errors or returns nothing, the error goes back to the model to repair, up to twice. The check is keyword-based, not a full SQL parser, so a parser with a table allow-list is planned.
]

#qa("Did the repair step help?")[
  In this benchmark every first query ran successfully, so repair never triggered. Its benefit is not measured yet; harder questions in a larger benchmark should test it.
]

#qa("Which LLM did you use?")[
  An open-weight 120-billion-parameter model (gpt-oss-120b) through a hosted API. The median response was 4.5 s, against 13.2 s for the LLM answering directly.
]

== Economic efficiency and social relevance (20 marks)

#qa("How reliable are the cost and profit figures?")[
  They are *modelled estimates* and labelled as such. There is no open rental data, so rent is derived from nearby sale prices: median price per sq ft × 0.5% monthly yield × 1.15 for commercial space. Footfall benchmarks and demand weights are our assumptions, not yet calibrated against real outcomes. The other cost lines come from the LLM, so two runs can differ. The *site facts* (prices, distances, counts) are measured from data.
]

#qa("How is catchment demand calculated?")[
  We count nearby healthcare, education, food, banking and shopping places and transit stops, cap each count so dense areas don't dominate, and weight them by business type into a 0–100 index. For better spots, we score a 5×5 grid by demand ÷ (1 + competitors within 500 m) and suggest spots at least 15% better.
]

#qa("What does it cost to run?")[
  The data is open (OpenStreetMap and public datasets) and the software is open-source. The only paid part is the hosted LLM, which is billed per question, so there is no expensive GIS licence or survey team.
]

#qa("Can it work outside Mumbai?")[
  Yes. The data pipeline loads any city from OpenStreetMap by its boundary, and every row carries a city id. Accuracy depends on how complete OpenStreetMap is in that city, which varies.
]

#qa("Any ethical or privacy concerns?")[
  No personal data is used. Crime data is aggregated at area level, never individual records. All answers show their source query, which keeps the system transparent.
]

== Feasibility and overall impact

#qa("What are the main limitations?")[
  A small benchmark; keyword-based SQL checks; modelled rents and revenues; listings located only at locality level; circular catchments instead of travel time; and only Mumbai loaded so far. Each one has a planned fix.
]

#qa("What would you build next?")[
  A larger benchmark, real rental data, travel-time catchments, more cities, saved sites and a mobile layout.
]

#v(10pt)
#box-note[
  *Avoid identity traps.* If asked "Which college are you from?", "Who is your guide?" or "Where did you build this?", reply politely: "As per the rules I can only share my slot number." Answer questions about who did which part of the work without naming anyone.
]
