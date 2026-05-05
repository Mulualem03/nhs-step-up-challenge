# Project Retrospective. NHS Step Up Career Challenge

*Following Gibbs' Reflective Cycle*

## 1. Description

Over the course of this challenge I worked on **all three paths** of the NHS DigData Step Up Career Challenge: an Excel-based snapshot analysis (Challenge A), an R-based longitudinal analysis (Challenge B), and a Python-based longitudinal analysis (Challenge C). Each path used real NHSBSA Open Data Portal data on antidepressant prescribing in England. I then built a single web prototype, PrescribeIQ, that combines insights from all three paths into one interactive dashboard for a public health officer audience.

The core question was: what is happening to mental health prescribing in England, both in the most recent month (December 2024) and over the previous four years (Jan 2021 to Oct 2024)?

## 2. Feelings

I started with the GSK challenge already completed, so the workflow felt familiar: clean data, find the headline number, build the visual, write the deck. The NHS dataset was different in three ways that shaped the experience.

First, the data was much smaller per record (six columns, all quantitative or categorical) but spanned many more time points (46 months). That meant the analytical opportunity was in trends rather than in subgroup modelling, which was a refreshing change.

Second, the outcome was about money and access, not clinical efficacy. I had to switch from "does this drug work" to "is the system delivering" thinking, which made the audience for my outputs feel very different.

Third, the headline finding (volume up 19%, cost down 37%) was genuinely counterintuitive. Most data stories in healthcare show costs rising. Discovering this through the data, rather than knowing it before I started, was the most satisfying part of the project.

## 3. Evaluation

**What went well.** Doing all three challenges produced compounding value rather than triple the work. The Excel pivot tables in Challenge A produced exact answers to the four required questions and validated the longitudinal model: the December 2024 forecast from the Python model came within 1.3% of the actual number from the Excel file. That cross-check would not have been possible doing only one challenge. The web app turned out particularly well because it had two genuinely different views to combine, the snapshot and the trend, rather than being a single-purpose tool.

The forecast model achieved an R squared of 0.82 for items, which is a strong fit for a model with only 13 parameters (intercept, time, eleven monthly dummies). The visual output looks like the output of something more sophisticated, but the simplicity is a feature, not a bug, because it makes the model easy to explain to a non-technical audience.

**What did not go as well.** I did not normalise prescribing by population, so the regional comparisons are absolute rather than relative. The Midlands prescribes the most antidepressants by volume, but the Midlands also has the largest population of any NHS region, so this is not necessarily a finding of higher per-capita demand. A proper version would join in ONS regional population estimates to get rates per 100,000 people. I flagged this as a limitation on the About tab but did not have time to fix it.

The cost forecast has an R squared of only 0.34 because cost is driven by patent-expiry events that look like step-changes, not smooth trends. A linear-trend-plus-seasonality model is the wrong shape for this, and a more honest cost forecast would model the structural breaks explicitly.

I also did not build region-specific drug breakdowns. The longitudinal dataset has region by drug detail (9,455 rows), but I aggregated this away in most charts. A second iteration could let the user drill down to "Sertraline in the Midlands" over time.

## 4. Analysis

The dominant lesson is that **headline figures change radically depending on which question you ask of the same data**. December 2024 alone tells a story of dominance: Sertraline accounts for 27% of all items prescribed. The four-year longitudinal data tells a story of structural shift: Sertraline is the only drug that has nearly doubled its volume share. Same drug, very different stories, both true.

This matters for stakeholders because cross-sectional and longitudinal views answer different questions. Commissioners deciding whether to renegotiate a Sertraline supply contract need the snapshot. Public health planners deciding whether to expand mental health services need the trend. PrescribeIQ tries to support both audiences by giving each a dedicated tab.

What helped me most was **deciding the headline first, then choosing the visualisation**. For the trend tab, the headline ("up 19%, down 37%") came before any chart was drawn. That meant I knew I needed a dual-axis chart with two contrasting colours, and the chart fell out naturally. When I tried to make charts first and write conclusions later, the slides became ten charts looking for a story.

What slowed me down was the temptation to keep adding data layers. Once I had monthly data, drug data, and regional data, I started prototyping a region-by-drug-by-month view. This would have been technically interesting but added almost no insight a stakeholder would act on. I cut it.

## 5. Conclusion

If I were doing this again, I would (a) write the executive summary slide before doing any analysis at all, as a forcing function for what the analysis needs to support, (b) decide whether the deliverable needs per-capita normalisation up front, before anyone ever sees an absolute regional comparison, and (c) build the web prototype and the slide deck off the same JSON data file, so that updating a number in the data automatically updates both. This time I had to keep the two in sync manually.

The bigger lesson is that doing all three paths was the right call, but not because I needed three deliverables. It was the right call because each path forced me to look at the same data from a different angle, and the points of disagreement between the views were where the genuine insights came from.

## 6. Action plan

For my next data project I will:

- Spend the first 30 minutes writing the **single sentence I want a stakeholder to leave with**, before opening any data file.
- Treat **per-capita normalisation as a default**, not an optional extra, for any geographic comparison.
- Build a single **canonical data file** (CSV or JSON) used by every downstream artefact (notebook, slide deck, web app), so they cannot drift apart.
- Force myself to **delete one chart from every deck** as the last step before sending it. The slides I am most proud of are the ones with one big idea, not three.
- For longitudinal questions, **plot residuals** of any model alongside its fit. The places where the model fails are usually the most interesting parts of the data, and I missed checking this for the cost model.
- **Separate the "what" from the "why"** in slide titles. "Volume keeps rising" is a what; "Demand for mental health treatment is rising structurally" is a why. Stakeholders want both, and getting confused between them is what makes data slides feel preachy.

The most important takeaway from doing both the GSK and NHS challenges back to back: the technical work is largely transferable, but the audience changes everything. GSK was about a clinical decision for a single patient. NHS was about a system decision for a whole region. The same Python script can serve both, but the slide deck and the web app cannot.
