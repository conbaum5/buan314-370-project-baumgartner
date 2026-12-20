# HTML report plan

The plan for the figures in the interactive report, `docs/index.html`. Nothing has been built yet. Each figure is rebuilt in the page's own CSS and JavaScript, with no image files and no outside libraries.

| Figure | What it shows | Interaction | Reason | Status |
|---|---|---|---|---|
| 3 | Days to close by request type | A button splits graffiti into its three services (Code Enforcement, Private, Public). Hovering over a box shows the request count, the median, the middle half, the share open more than 30 days and the share still open | Answers sub-question 3, "How do median days and the share over 30 days differ by request type?", within graffiti, which the static figure cannot. Also deals with problem 3.3 in `documentation/figure_review.md` | Chosen 2026-12-20, not built |
| 8 | Slowest communities within each request type | A control ranks the communities by median days or by share open more than 30 days. Hovering over a dot shows the community, its median days, its request count and its share open more than 30 days | Answers sub-question 8, "Within each request type, which communities wait longest?", by either measure. The static figure shows only the ranking by median | Chosen 2026-12-20, not built |
| 9 | Share open more than 30 days by month and request type | A switch between the share open more than 30 days and the number of requests submitted, one at a time on the axis. Hovering over a point shows the type, the month, the share and the counts behind it. No clicking on a legend: the lines are named at their ends | Shows how many requests came in each month, which the static figure does not. Also deals with problem 9.1 in `documentation/figure_review.md` | Chosen 2026-12-20, not built |
| 11 | Headline numbers by which requests are included | The report's explorer. A menu picks the request type (All, Pothole, Graffiti, Streetlight), and three checkboxes leave out referred, duplicate or crew-logged requests. Two panels (median days and share open more than 30 days) and a summary line with n update together. The crew-logged checkbox is grayed out for potholes and streetlights, because all 12,076 crew-logged requests are graffiti | Answers sub-question 11, "How much do referred, duplicate and crew-logged requests change the headline numbers?", for one request type and for any combination of the three groups, which the static figure cannot | Chosen 2026-12-20, not built |
| 12 | Late requests still open or closed, by community | To decide | To decide | To decide |
| Heat map | Correlations between the numeric variables | To decide | To decide | To decide |

## Notes

- The plotly trials in the scratch folder are not used in the report. They are only for deciding on the interactions.
- When Figure 8 is switched to the share, it picks a new top 10 for each request type from all communities with at least 30 requests of that type. Ties for 10th place are kept, as in the static figure.
