# EDA interpretation

_Written by Claude on 2026-12-20 at the owner's request, from the tables in `output/tables` (made by `scripts/08_explore.R`). These are readings of the numbers, not conclusions; each pattern has three alternative explanations and a check on our data that would tell them apart. None of the checks has been run yet._

n = number of requests. ">30" = open more than 30 days (open requests counted to December 18, 2026).

## Q1. How are days to close spread?

**Pattern:** median 3 days, mean 71.1, third quartile 36, maximum 716 (n = 66,558).
**Interpretation:** most requests are handled within days, but a long tail waits months and pulls the mean far above the median, so the median is the better headline.

| Alternative explanation | Kind | Check that would tell it apart |
|---|---|---|
| The tail is mostly streetlights, not slow service across the board | Third variable (request type) | Recompute the Q1 statistics for each repair_group, and for all requests without streetlights |
| Many zeros are crew-logged records closed when they are created, not fast repairs | How rows came to be in the data | Share of 0-day closes with and without is_crew_reported |
| A few very long waits (e.g. streetlights open over a year) pull the mean up, so the mean overstates a typical wait | A few extreme values | Count requests over 365 days and their share of all days waited; recompute the mean without the top 1% of days_to_close |

## Q2. What share waited more than 30 days, and how many are still open?

**Pattern:** 17,950 of 66,558 (27.0%) over 30 days; 4,807 (7.2%) still open, all past 30 days.
**Interpretation:** about one request in four waits more than a month, and about a quarter of those are still unresolved.

| Alternative explanation | Kind | Check |
|---|---|---|
| Streetlights alone supply 7,312 of the 17,950 over-30s (41%) | Third variable (request type) | Share over 30 for all requests without streetlights |
| Some "still open" requests were fixed but never closed in the system | How the variable was measured | Look at whether still-open requests are concentrated in one type or channel, and how old they are (date_submitted) |
| Duplicate reports inherit their parent's long wait, so slow problems are counted many times | How rows came to be in the data | Share over 30 for duplicates vs. non-duplicates, within each type |

## Q3. Request type

**Pattern:** streetlights median 370 days, 86.1% >30 (n = 8,493); Code Enforcement graffiti 46 days, 56.5% (9,493); private graffiti 21 days, 39.0% (4,782); potholes 5 days, 15.9% (18,302); public graffiti 0 days, 2.0% (25,488).
**Interpretation:** request type is the biggest divider: streetlights wait about a year, code-enforcement and private graffiti wait weeks, potholes and public graffiti days.

| Alternative explanation | Kind | Check |
|---|---|---|
| Public graffiti looks fast because it holds 12,073 of the 12,076 crew-logged records, 12,051 of which closed the same day | Third variable (report channel) | Public graffiti median and share over 30 without crew-logged requests |
| Code Enforcement and private graffiti follow a notice process with waiting periods, so the clock measures a process, not crew speed | How the variable was measured | Histogram of days for those types: clustering at fixed day counts would point to a process |
| Streetlight requests may be closed in batches, so close dates reflect paperwork cycles | How the variable was measured | Count streetlight closures per calendar date; spikes on a few dates point to batch closing |

## Q4. Community

**Pattern:** slowest medians are in northern communities: Black Mountain Ranch 455.5 days (n = 144, 68.8% >30), Sabre Springs 186 (95, 58.9%), Carmel Valley 53 (407, 55.3%), plus several with fewer than 30 requests. Of the 11 communities with 2,000 or more requests, two sit at a median of 1 (Southeastern San Diego, n = 5,353, 15.9% >30; Mid-City: Eastern Area, n = 3,538, 15.1%); the rest range from 2 to 9 days (Downtown 5).
**Interpretation:** on these numbers, outlying northern communities wait longest.

| Alternative explanation | Kind | Check |
|---|---|---|
| These communities have a high share of streetlight requests | Third variable (request type) | Streetlight share per community, and community rankings within each type (Q8) |
| Several top communities have under 30 requests (e.g. Del Mar Mesa 13, Fairbanks Ranch 2), so ranks are unstable | Small groups | Re-rank using only communities with 100 or more requests |
| Dense areas get many crew-logged same-day graffiti records, which pulls their medians down | How rows came to be in the data | Crew-logged share per community, and rankings without crew-logged requests |

## Q5. Map squares

**Pattern:** among squares with 30+ requests, the highest shares over 30 are about 70–79% (e.g. 32.73, -117.15: 130 of 165; 32.83, -117.28: 119 of 160); the lowest are 0–2%. 346 of 715 squares have fewer than 30 requests.
**Interpretation:** slow requests cluster in pockets across the city rather than in one region.

| Alternative explanation | Kind | Check |
|---|---|---|
| The top squares are streetlight-heavy | Third variable (request type) | Streetlight share in the top 15 squares vs. all squares |
| With 30–50 requests a square's share swings a lot | Small groups | Repeat using only squares with 100 or more requests |
| Square edges cut across neighbourhoods, so results depend on where the grid falls | How the variable was measured | Shift the grid by half a square (or use 0.02-degree squares) and see whether the same areas stay on top |

## Q6. Report channel

**Pattern:** crew-logged median 0 days, <0.1% >30 (n = 12,076); web 11 days, 37.7% (9,505); phone 7, 34.5% (1,416); mobile 7, 31.9% (43,542).
**Interpretation:** crew-logged records close immediately; among resident channels, web reports wait longest.

| Alternative explanation | Kind | Check |
|---|---|---|
| Web carries more streetlight requests (2,477 of 9,505, 26%, vs. 5,559 of 43,542, 13%, for mobile) | Third variable (request type) | Compare channels within each type (Q10) |
| Crew records are created when the work is done, so their wait is zero by construction | How rows came to be in the data | Share of crew-logged requests with date_closed equal to date_submitted |
| People using different channels report different kinds of problems (e.g. more visible ones that draw duplicates) | Third variable (problem severity) | Duplicate-report share by channel |

## Q7. Month submitted

**Pattern:** share over 30 highest for February (32.8%), March (33.8%) and December (34.7%); lowest for August (20.8%) and April (21.6%). Each month has 4,126 to 8,382 requests.
**Interpretation:** requests submitted in late winter and December wait longer.

| Alternative explanation | Kind | Check |
|---|---|---|
| Pothole reports surge in February–March (1,997 and 3,890 vs. 853 to 2,371 in other months, the 2,371 being April) and those are often slow | Third variable (request type) | Month pattern within each type (Q9) |
| Higher volume creates backlogs | Third variable (workload) | backlog_at_submission by month, and share over 30 by backlog level within each type |
| December holidays reduce staffing | Third variable (calendar) | Share over 30 by submit_week around late December |

## Q8. Community within each type

**Pattern:** the slowest communities differ by type: potholes San Ysidro 13 days (n = 168) and La Jolla 11 (1,201); graffiti Clairemont Mesa 5 (1,353); streetlights Black Mountain Ranch 672 (91). 35 of 165 groups have fewer than 30 requests.
**Interpretation:** which areas wait longest depends on the type of request; no community is slowest for everything.

| Alternative explanation | Kind | Check |
|---|---|---|
| Many extreme cells are tiny (e.g. potholes in Del Mar Mesa, n = 2) | Small groups | Repeat with cells of 30 or more requests only |
| Graffiti subtypes (public vs. Code Enforcement) differ by community | Third variable (subtype) | Graffiti medians by subtype within each community |
| For streetlights, communities with many still-open requests look slower simply because open requests are counted to Dec 18, 2026 | How the variable was measured | Split each streetlight cell into closed vs. still open (as in Q12) |

## Q9. Month within each type

**Pattern:** potholes over 30 jump to 42.2% (February) and 42.4% (March) but stay at 0.2–2.1% from May to November; graffiti ranges 14.4–25.6%; streetlights 79.2–92.0% every month.
**Interpretation:** potholes fall behind after winter surges, streetlights are slow all year, graffiti is steady.

| Alternative explanation | Kind | Check |
|---|---|---|
| Rain brings more pothole reports, which build a backlog | Third variable (workload) | backlog_at_submission for potholes by month, and share over 30 by backlog level |
| Winter pothole reports include many duplicates of the same potholes, which inherit a long wait | How rows came to be in the data | Duplicate share among February–March potholes, and share over 30 without duplicates |
| Storm-season potholes may be closed in batches later | How the variable was measured | Closures per calendar date for potholes submitted in February–March |

## Q10. Channel within each type

**Pattern:** within potholes, medians are 3–5 days across channels; within graffiti, mobile 4, web 7, phone 8.5 (phone n = 216); within streetlights, phone 211 vs. mobile 365 and web 384 (phone n = 457).
**Interpretation:** how much the channels differ depends on the type. Within potholes the medians are close (3 to 5 days), but gaps remain within graffiti (mobile 4, web 7, phone 8.5) and within streetlights (phone 211, mobile 365, web 384).

| Alternative explanation | Kind | Check |
|---|---|---|
| Phone groups are small, so their medians move easily | Small groups | Compare share over 30 and its count for phone vs. other channels within type |
| Phoned streetlight reports may be a different kind of outage (e.g. whole streets) | Third variable (problem type) | Duplicate share and community mix of phoned streetlight reports |
| Phone reports may fall in different months, with different backlogs | Third variable (time) | Phoned streetlight reports by submit_month |

## Q11. With and without three groups

**Pattern:** all 66,558: median 3, 27.0%; without referred (58,948): 5, 29.3%; without duplicates (56,945): 2, 21.7%; without crew-logged (54,482): 7, 32.9%; without all three (37,562): 7, 31.5%.
**Interpretation:** the headline depends on which records count: crew-logged records pull the median down, and duplicate reports are disproportionately slow.

| Alternative explanation | Kind | Check |
|---|---|---|
| Duplicates are slow because they close when their parent closes | How the variable was measured | Compare each duplicate's date_closed with its parent's, where the parent is in the data |
| Duplicates are concentrated in streetlights, where outages draw many reports | Third variable (request type) | Duplicate share by type, and the with/without comparison within each type |
| Referred requests close fast because the referral closes the ticket, not because the problem was fixed | How the variable was measured | Median days for referred vs. not referred, within each type |

## Q12. Still open vs. closed late

**Pattern:** in several of the slowest communities most over-30s are still open (Black Mountain Ranch 66.7% of 99; Carmel Valley 70.2% of 225; Balboa Park 82.1% of 257; Mission Beach 74.5% of 141), but not in all of them (Tierrasanta 38.5% of 156; Miramar Ranch North 29.5% of 95; Scripps Miramar Ranch 26.9% of 171). In Downtown (25.2% of 2,758) and La Jolla (20.5% of 576) most were closed late.
**Interpretation:** in some of the slowest areas, much of the problem is requests that were never finished rather than finished late; in others it is late closings.

| Alternative explanation | Kind | Check |
|---|---|---|
| The still-open requests there are mostly streetlights | Third variable (request type) | Type of still-open requests per community |
| Some problems were fixed but the tickets were never closed | How the variable was measured | Age of still-open requests, and whether new duplicate reports kept arriving for them (a sign the problem persisted) |
| Several of these communities have few requests | Small groups | Repeat with communities of 100 or more requests |
