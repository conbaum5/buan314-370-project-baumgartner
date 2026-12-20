# Interactive plan for the HTML report

A plan only; nothing has been built. The page is `docs/index.html`, for San Diego's Chief Operating Officer (COO). Every figure is rebuilt in the page's own CSS and JavaScript, with no image files and no outside libraries. Sub-question numbers are those in `documentation/eda_plan.md`.

## The views

| Figure | Sub-question | In the page | What the reader can do | What changes on screen | Data needed |
|---|---|---|---|---|---|
| Figure 13. Correlation heat map | 13. Which numeric variables move together with days to close and with being open more than 30 days? | Interactive | Hover over a cell; press a button to hide pairs linked by definition | The hover shows both variable names, the correlation, n and, where it applies, why the pair is linked. The button blanks the 8 outlined cells of 66 and brings them back. Each pair is shown once, without the diagonal | `eda_correlation_matrix.csv` and `eda_correlation_n.csv` (12 x 12 each), and the 8 pairs linked by definition: 7 are marked in `eda_correlation_pairs.csv` (19 rows, 0.2 or more only), and the 8th, referred and still open, is listed in `scripts/08_explore.R` |
| Figure 3. Days to close by request type | 3. How do median days and the share over 30 days differ by request type? | Interactive | Press a button to split graffiti into its three services; hover over a box or dot | The graffiti box becomes three: Code Enforcement, Private and Public. The hover on a box shows n, the median, the middle half, the share open more than 30 days and the share still open. The hover on a dot shows the days and how many requests it stands for | New: `html_fig03_boxstats.csv` (6 rows: 3 request types and 3 graffiti services) and `html_fig03_outliers.csv` (259 rows: one per group and day value beyond the whiskers, with its count) |
| Figure 8. Slowest communities within each request type | 8. Within each request type, which communities wait longest? | Interactive | Switch the ranking between median days and share open more than 30 days; hover over a dot | Each type's 10 slowest communities are picked again from all communities with at least 30 requests of that type, with ties for 10th place kept. The dots, order and axis change. The hover shows the community, its median days, n and its share open more than 30 days, with the count | New: `html_fig08_communities.csv` (130 rows: 47 for potholes, 40 for graffiti, 43 for streetlights). The existing `fig08_summary.csv` holds only the 31 communities ranked by median. Citywide values come from `fig03_summary.csv` (3 rows) |
| Figure 9. Share open more than 30 days by month and type | 9. Does the monthly pattern differ by request type? | Interactive | Switch between the share and the number of requests submitted; hover over a point | The lines and the vertical axis change; only one measure is shown at a time. The hover shows the type, the month, the share and the counts behind it | `fig09_summary.csv` (36 rows: 3 types x 12 months) |
| Figure 11. Headline numbers by which requests are included | 11. How much do referred, duplicate and crew-logged requests change the headline numbers? | Static | Read the five versions side by side, as in the LaTeX report | Nothing; every value is labeled | `fig11_summary.csv` (5 rows) |
| Explorer, directly below Figure 11 | 11, for one request type or any combination of the three groups | Interactive | Pick a request type; tick boxes to leave groups out; hover over a bar | Two panels (median days and share open more than 30 days) and the summary line. Details are below | New: `html_fig11_explorer.csv` (32 rows: 4 type choices x 8 checkbox combinations) |
| Figure 12. Late requests still open or closed, by community | 12. In each community, how much of the over-30-day share comes from requests that are still open? | Interactive | Hover over a segment; switch between share (the starting view) and number of requests | The hover shows the community, still open or closed, the count, the share, and how many are potholes, graffiti and streetlights. The switch changes the bar lengths and the axis | `fig12_summary.csv` (9 rows). New: `html_fig12_type_mix.csv` (54 rows: 9 communities x open or closed x 3 types) |

All existing and new tables are in `output/tables`. The new ones do not exist yet. A numbered script has to save them from `data/processed/get_it_done_clean.rds` before the page is built.

## The explorer

| Part | What it is | Starting value |
|---|---|---|
| Control 1 | Request type menu: All types, Pothole, Graffiti, Streetlight | All types |
| Control 2 | "Leave out" checkboxes: referred, duplicates, crew-logged | None ticked, so every request is counted |
| Chart | Two panels, median days and share open more than 30 days. One bar is the reader's selection; the other is all requests of the chosen type | Both bars the same: 3 days and 27.0% |
| Summary line that updates | n, median days, and the share and count open more than 30 days | "n = 66,558 of 66,558, median 3 days, 27.0% open more than 30 days (17,950)" |

The crew-logged box is grayed out for potholes and streetlights, because all 12,076 crew-logged requests are graffiti.

Figure 11 stays as its own static chart because the explorer compares only two versions at a time. Without it, the page would not show the same visualization as the LaTeX report.

## Data size

The limit is about 5,000 data points per view.

| View | Rows sent to the page | What is lost by using a summary |
|---|---|---|
| Heat map | 66 pairs | The individual requests behind each correlation |
| Figure 3 | 265 (6 boxes and 259 dots) | Sending all 66,558 requests would be over the limit. The boxes, whiskers and dot positions stay exact. Dots for requests with the same number of days are drawn once: the 259 dots stand for 1,589 requests. Single requests cannot be looked up |
| Figure 8 | 133 | 35 community and type combinations with fewer than 30 requests, which the static figure also leaves out, and the 35 requests with no community |
| Figure 9 | 36 | Nothing the static figure shows; days and weeks within a month |
| Figure 11 | 5 | Nothing the static figure shows |
| Explorer | 32 | Any filter that was not worked out beforehand, such as community or month |
| Figure 12 | 63 | Nothing the static figure shows; communities outside the nine |

No view needs a sample.

## Why each view is interactive

| View | Reason for the interaction | Could it be shown as well without it? |
|---|---|---|
| Heat map | Hovering explains why each outlined pair is linked by definition, and the button clears those pairs away | **Flag: yes.** The static figure already outlines the 8 pairs without color, so the button adds little; only the explanations are new |
| Figure 3 | Splitting graffiti shows that its 1-day median combines three services with medians of 46, 21 and 0 days | **Flag: yes.** A static chart with five boxes would show the same |
| Figure 8 | Switching the ranking shows which communities are slowest by either measure, and the two lists differ | **Partly.** Two static charts would show both rankings, but they would take twice the space |
| Figure 9 | Switching to the number of requests shows how many requests each month's share is based on | **Flag: yes.** Two static charts, one above the other, would show the same and let the reader compare them at once |
| Explorer | The reader can see how the headline numbers change for any type and any combination of left-out groups | **No.** It covers 32 combinations, and the static figure shows 5 |
| Figure 12 | Hovering shows which request types make up each segment, which the static figure leaves out | **Partly.** The request types would need a second chart. **Flag for the switch to counts:** the static figure already labels every count |

## Is any report figure missing?

No. Every figure saved in `output/figures` for the report has a row above: Figures 3, 8, 9, 11 and 12 and the correlation heat map (Figure 13). `palette_sample` is a color test, so it is not a report figure. The old-and-new images from the figure review are in `documentation/figure_review_images/`, not in `output/figures`.

This was checked against the saved figures, because the LaTeX report has not been written yet. If a figure is added to it later, such as one for the predictive or prescriptive problem, this plan needs a new row.

The page would have five interactive figures and the explorer. The assignment asks for at least three interactive figures and one explorer.
