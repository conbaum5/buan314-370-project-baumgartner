# Key findings

_Claude picked and drafted these six findings at the owner's request on 2026-12-20. Each is written for San Diego's Chief Operating Officer (COO) and will become a figure. Every number comes from the table named beside it, made by `scripts/08_explore.R`._

"Over 30 days" means open more than 30 days, with open requests counted to December 18, 2026. n is the number of requests. These are patterns in the data; they do not show what produced them.

## 1. Request type is the biggest divider

| Request type | n | Median days | Over 30 days |
|---|---|---|---|
| Streetlight | 8,493 | 370 | 7,312 (86.1%) |
| Graffiti - Code Enforcement | 9,493 | 46 | 5,365 (56.5%) |
| Graffiti - Private | 4,782 | 21 | 1,864 (39.0%) |
| Pothole | 18,302 | 5 | 2,901 (15.9%) |
| Graffiti - Public | 25,488 | 0 | 508 (2.0%) |

- **Source:** `output/tables/eda_q03_request_type.csv`
- **Planned figure:** horizontal bars of the share over 30 days by type, with n on each bar

## 2. Pothole requests from February and March waited far longer than the rest of the year

- **Headline:** 42.2% of February potholes (843 of 1,997) and 42.4% of March potholes (1,650 of 3,890) were open over 30 days. From May to November the monthly share was 0.2% to 2.1% (n from 853 to 1,505).
- **Other months:** January 2.0% (n = 976), April 5.7% (n = 2,371), December 14.4% (n = 1,332).
- **Other types:** graffiti ranged from 14.4% to 25.6% by month, and streetlights from 79.2% to 92.0%.
- **Source:** `output/tables/eda_q09_month_by_type.csv`
- **Planned figure:** line chart of the share over 30 days by month, one line per type

## 3. Which communities are slowest depends on the type of request

- **Headline:** the slowest median belongs to San Ysidro for potholes (13 days, n = 168), Clairemont Mesa for graffiti (5 days, n = 1,353) and Black Mountain Ranch for streetlights (672 days, n = 91).
- **Overlap:** La Jolla is among the six slowest for both potholes (11 days, n = 1,201) and streetlights (473 days, n = 137).
- **Small groups:** 35 of the 165 community and type groups have fewer than 30 requests and are left out of the ranking.
- **Use for the COO:** a single ranking of communities would hide these differences. The rule that each council district gets at least one expedited request works by district, not community, so it needs its own district numbers.
- **Source:** `output/tables/eda_q08_community_by_type.csv`
- **Planned figure:** dot plot of community medians within each type, with groups under 30 hidden and noted

## 4. In some slow communities most late requests are still open; in others most were closed late

| Community | n | Over 30 days | Of those, still open |
|---|---|---|---|
| Black Mountain Ranch | 144 | 99 (68.8%) | 66 (66.7%) |
| Sabre Springs | 95 | 56 (58.9%) | 34 (60.7%) |
| Carmel Valley | 407 | 225 (55.3%) | 158 (70.2%) |
| Tierrasanta | 319 | 156 (48.9%) | 60 (38.5%) |
| Miramar Ranch North | 196 | 95 (48.5%) | 28 (29.5%) |
| Balboa Park | 554 | 257 (46.4%) | 211 (82.1%) |
| Mission Beach | 312 | 141 (45.2%) | 105 (74.5%) |
| Scripps Miramar Ranch | 390 | 171 (43.8%) | 46 (26.9%) |
| Downtown | 6,703 | 2,758 (41.1%) | 696 (25.2%) |

These are all the communities with 30 or more requests and over 40% past 30 days.

- **Source:** `output/tables/eda_q12_community_still_open.csv`
- **Planned figure:** stacked horizontal bars by community (closed late, still open)

## 5. Which records count changes the headline

| Requests included | n | Median days | Over 30 days |
|---|---|---|---|
| All requests | 66,558 | 3 | 17,950 (27.0%) |
| Without referred, duplicate and crew-logged requests | 37,562 | 7 | 11,842 (31.5%) |

- **Source:** `output/tables/eda_q11_scope_check.csv`
- **Planned figure:** small side-by-side bars for the two versions

## 6. The backlog of the same type has a modest link to waiting time, when all types are pooled

- **Headline:** the number of open requests of the same type in the same community correlates 0.24 with days to close and 0.25 with being open over 30 days (n = 66,523).
- **Comparison:** counting open requests of all three types gives 0.09 and 0.11 (n = 66,523).
- **Caution:** all three types are pooled here, and request type differs widely in waiting time (finding 1), so this pattern may not hold within a single type. The saved tables do not test that.
- **Source:** `output/tables/eda_correlation_matrix.csv` and `output/tables/eda_correlation_n.csv`
- **Planned figure:** share over 30 days by backlog group, beside the correlation heat map (`output/figures/eda_correlation_heatmap.png`). The backlog groups still need a table from a numbered script.
