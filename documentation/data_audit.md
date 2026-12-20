# Data audit

_Written by `scripts/04_audit.R`. Do not edit by hand._

- **Audit date:** 2026-12-19
- **Data:** `data/processed/get_it_done_combined.rds`, the three raw files stacked: 865,037 rows and 25 columns (closed 2025 378,673, closed 2026 400,181, open 86,183).
- **One row:** one service request, identified by `service_request_id`.
- **Report only:** nothing was fixed, dropped or saved as new data.
- **Privacy:** values of `street_address` and `public_description` are not shown. Email addresses are hidden, and example locations are rounded to two decimals.

## Column profile

"R's guess" is the type the `readr` package would choose from the values. "Missing" counts blanks.

| Variable | Type as read | R's guess | Dictionary type | Should be | Missing (n) | Missing (%) | Distinct values |
|---|---|---|---|---|---|---|---|
| `service_request_id` | Text | integer | String | Text (an ID) | 0 | 0.0% | 864,996 |
| `service_request_parent_id` | Text | integer | String | Text (an ID) | 752,589 | 87.0% | 65,687 |
| `sap_notification_number` | Text | character | String | Text (an ID; some start with 0) | 730,065 | 84.4% | 134,967 |
| `date_requested` | Text | datetime | Datetime | Date and time | 0 | 0.0% | 590,316 |
| `case_age_days` | Text | integer | Integer | Whole number | 0 | 0.0% | 3,599 |
| `case_record_type` | Text | character | String | Category | 0 | 0.0% | 12 |
| `service_name` | Text | character | String | Category | 8,932 | 1.0% | 44 |
| `service_name_detail` | Text | character | String | Category | 356,514 | 41.2% | 325 |
| `date_closed` | Text | date | Date | Date | 86,183 | 10.0% | 717 |
| `status` | Text | character | String | Category | 0 | 0.0% | 4 |
| `lat` | Text | double | Float | Decimal number | 5,815 | 0.7% | 688,784 |
| `lng` | Text | double | Float | Decimal number | 5,815 | 0.7% | 687,026 |
| `street_address` | Text | character | String | Text | 7,173 | 0.8% | 383,139 |
| `zipcode` | Text | character | String | Text (a code) | 25,784 | 3.0% | 80 |
| `council_district` | Text | integer | String | Category (a code) | 7,669 | 0.9% | 9 |
| `comm_plan_code` | Text | integer | String | Category (a code) | 7,801 | 0.9% | 57 |
| `comm_plan_name` | Text | character | String | Category | 7,801 | 0.9% | 108 |
| `park_name` | Text | character | String | Category | 825,532 | 95.4% | 403 |
| `case_origin` | Text | character | String | Category | 171 | <0.1% | 26 |
| `referred` | Text | character | String | Text | 808,340 | 93.4% | 27,600 |
| `iamfloc` | Text | character | String | Text (an ID) | 82,125 | 9.5% | 108,776 |
| `floc` | Text | character | String | Text (an ID) | 84,690 | 9.8% | 78,064 |
| `public_description` | Text | character | String | Text | 132,432 | 15.3% | 570,185 |
| `source_file` | Text | character | (added by script 02) | Category | 0 | 0.0% | 3 |
| `id_in_multiple_files` | TRUE/FALSE | logical | (added by script 02) | TRUE/FALSE | 0 | 0.0% | 2 |

### Missing values by file

Columns with no missing values are left out.

| Variable | closed 2025 (378,673 rows) | closed 2026 (400,181 rows) | open (86,183 rows) |
|---|---|---|---|
| `service_request_parent_id` | 336,671 (88.9%) | 351,813 (87.9%) | 64,105 (74.4%) |
| `sap_notification_number` | 331,840 (87.6%) | 353,257 (88.3%) | 44,968 (52.2%) |
| `service_name` | 180 (<0.1%) | 7,624 (1.9%) | 1,128 (1.3%) |
| `service_name_detail` | 138,389 (36.5%) | 197,156 (49.3%) | 20,969 (24.3%) |
| `date_closed` | 0 (0.0%) | 0 (0.0%) | 86,183 (100.0%) |
| `lat` | 399 (0.1%) | 4,480 (1.1%) | 936 (1.1%) |
| `lng` | 399 (0.1%) | 4,480 (1.1%) | 936 (1.1%) |
| `street_address` | 1,100 (0.3%) | 5,228 (1.3%) | 845 (1.0%) |
| `zipcode` | 7,025 (1.9%) | 15,554 (3.9%) | 3,205 (3.7%) |
| `council_district` | 1,233 (0.3%) | 5,390 (1.3%) | 1,046 (1.2%) |
| `comm_plan_code` | 1,296 (0.3%) | 5,450 (1.4%) | 1,055 (1.2%) |
| `comm_plan_name` | 1,296 (0.3%) | 5,450 (1.4%) | 1,055 (1.2%) |
| `park_name` | 362,626 (95.8%) | 382,932 (95.7%) | 79,974 (92.8%) |
| `case_origin` | 84 (<0.1%) | 5 (<0.1%) | 82 (<0.1%) |
| `referred` | 348,680 (92.1%) | 374,833 (93.7%) | 84,827 (98.4%) |
| `iamfloc` | 39,342 (10.4%) | 34,569 (8.6%) | 8,214 (9.5%) |
| `floc` | 41,493 (11.0%) | 33,865 (8.5%) | 9,332 (10.8%) |
| `public_description` | 66,260 (17.5%) | 63,606 (15.9%) | 2,566 (3.0%) |

### Numeric columns

IDs and codes are left out, because an average of them means nothing. `lat` and `lng` include the zero locations.

| Variable | Rows with a number | Failed to convert | Minimum | Median | Mean | Maximum |
|---|---|---|---|---|---|---|
| `case_age_days`, all rows | 865,037 | 0 | -429.0 | 4.0 | 122.0 | 3,862.0 |
| `case_age_days`, closed 2025 | 378,673 | 0 | -429.0 | 2.0 | 46.1 | 3,478.0 |
| `case_age_days`, closed 2026 | 400,181 | 0 | -7.0 | 3.0 | 76.5 | 3,676.0 |
| `case_age_days`, open | 86,183 | 0 | 0.0 | 376.0 | 667.3 | 3,862.0 |
| `lat` | 859,222 | 0 | -32.6510 | 32.7498 | 32.7539 | 59.6426 |
| `lng` | 859,222 | 0 | -151.5416 | -117.1392 | -117.1057 | 151.8977 |

### Most common values of the category columns

Up to 10 values each, out of all rows. Long text is cut off.

| Variable | Most common values (rows) |
|---|---|
| `case_record_type` | ESD Complaint/Report (267,779); TSW (249,484); Parking (176,044); Neighborhood Policing (85,297); TSW ROW (32,231); Parks & Recreation (26,850); DSD (13,680); Traffic Engineering (7,383); Storm Water Code Enforcement (6,279); ESD Abatement (8) |
| `service_name` | Illegal Dumping (136,310); Parking Violation (109,864); Encampment (90,426); Parking - 72-Hours (66,231); Missed Collection (64,883); Graffiti - Public (43,314); Pothole (34,385); Street Light Maintenance (26,587); Sidewalk Repair Issue (24,465); Parks Issue (24,215) |
| `service_name_detail` | Illegal Dumping (133,628); Missed Collection (58,331); 72 Hour Violation (45,769); CONCRETE SIDEWALK REPAIR ISSUE (21,823); STREET LIGHT OUT (21,442); Red Zone (15,512); Commercial Property (10,420); Sidewalk (9,875); Other (7,936); Container Left Out (7,191) |
| `status` | Closed (726,926); In Process (75,327); Referred (51,928); New (10,856) |
| `zipcode` | 92101 (83,082); 92105 (66,865); 92109 (54,643); 92113 (54,443); 92102 (46,454); 92104 (42,455); 92115 (42,282); 92103 (37,870); 92117 (34,804); 92114 (33,922) |
| `council_district` | 3 (193,253); 9 (144,113); 2 (129,385); 8 (92,228); 4 (80,649); 1 (79,291); 7 (60,206); 6 (44,852); 5 (33,391) |
| `comm_plan_code` | 4 (72,940); 56 (71,224); 37 (66,461); 6 (49,735); 42 (47,123); 28 (44,005); 27 (39,307); 11 (31,230); 57 (28,654); 30 (26,721) |
| `comm_plan_name` | DOWNTOWN (72,562); MID-CITY:CITY HEIGHTS (71,123); SOUTHEASTERN SAN DIEGO (66,384); CLAIREMONT MESA (49,633); UPTOWN (46,641); NORTH PARK (43,788); PACIFIC BEACH (39,196); ENCANTO NEIGHBORHOODS (31,163); MID-CITY:EASTERN AREA (28,591); PENINSULA (26,629) |
| `park_name` | MISSION BAY PARK (9,649); BALBOA PARK (4,622); OTAY VALLEY REGIONAL PARK (1,895); MISSION BEACH PARK (1,062); NAVAL TRAINING CENTER PARK (942); CHOLLAS PARKWAY OPEN SPACE (719); WARD CANYON NP (511); PACIFIC BEACH NP (476); PRESIDIO PARK (445); TECOLOTE CANYON NATURAL OS PARK (332) |
| `case_origin` | Mobile (470,808); Web (209,741); Worker App (82,873); Phone (57,571); Crew/Self Generated (18,466); CC Self Generate (12,696); GID Field (5,521); Internal (3,129); Email (2,005); System Generated (1,137) |
| `referred` | The issue reported is handled by a different entity. Issue is located ... (4,266); The issue reported is handled by a different entity. It is in an area ... (3,274); This report has been referred to T-ROW Code Compliance (2,907); Your request has been referred to SDG&E. To contact SDG&E,  please cal... (2,283); The issue reported is handled by a different entity. For some San Dieg... (1,839); This report has been referred to Graffiti ? SDGE Poles and Boxes at [e... (1,583); The issue reported is handled by a different entity. It is in an area ... (1,427); This report has been referred to Caltrans San Diego at null (1,421); This report has been referred to Graffiti ? ATT Telephone Booths / Cab... (1,165); This report has been referred to AT&T Fix It at [email hidden] (760) |
| `source_file` | get_it_done_requests_closed_2026_datasd.csv (400,181); get_it_done_requests_closed_2025_datasd.csv (378,673); get_it_done_requests_open_datasd.csv (86,183) |
| `id_in_multiple_files` | FALSE (864,955); TRUE (82) |

## Problems found

Some rows appear under more than one problem, so the counts should not be added up. A count of 0 means the check was run and found nothing.

| # | Group | Problem | Count |
|---|---|---|---|
| 1 | Duplicated identifiers | The same ID twice within one file | 0 rows |
| 2 | Duplicated identifiers | The same ID in two files | 82 rows |
| 3 | Impossible or implausible values | Closed before it was submitted | 10 rows |
| 4 | Impossible or implausible values | Submitted after the year its file covers | 3 rows |
| 5 | Impossible or implausible values | Open, or took to close, longer than 5 years (`case_age_days` over 1,825) | 14,373 rows |
| 6 | Impossible or implausible values | `case_age_days` does not agree with the dates (more than 1 day apart) | 946 rows |
| 7 | Impossible or implausible values | Location blank | 5,815 rows |
| 8 | Impossible or implausible values | Location zero | 200 rows |
| 9 | Impossible or implausible values | Location outside the City of San Diego | 1,607 rows |
| 10 | Impossible or implausible values | Location far outside San Diego County | 102 rows |
| 11 | Impossible or implausible values | ZIP code that is not 5 digits | 0 rows |
| 12 | Impossible or implausible values | ZIP code that does not start with 919, 920 or 921 | 12 rows |
| 13 | Impossible or implausible values | A request listed as its own parent | 0 rows |
| 14 | Impossible or implausible values | Parent ID not found in the three files | 4,363 rows |
| 15 | Impossible or implausible values | Parent request submitted after its own duplicate | 5,691 rows |
| 16 | Impossible or implausible values | Status Referred, but `referred` is blank | 57 rows |
| 17 | Impossible or implausible values | `referred` filled in, but status is not Referred | 4,826 rows |
| 18 | Impossible or implausible values | SAP number that is not 12 digits | 49 rows |
| 19 | Impossible or implausible values | A sentence where an asset ID should be (`iamfloc` or `floc`) | 151 rows |
| 20 | Categories spelled more than one way | `service_name_detail`: same words, different capitals, spaces or punctuation | 66 rows |
| 21 | Categories spelled more than one way | `comm_plan_name`: same words, different capitals, spaces or punctuation | 3,430 rows |
| 22 | Categories spelled more than one way | `park_name`: same words, different capitals, spaces or punctuation | 23 rows |
| 23 | Categories spelled more than one way | `referred`: same words, different capitals, spaces or punctuation | 2,391 rows |
| 24 | Categories spelled more than one way | `service_name_detail`: extra spaces at the ends or inside | 6,683 rows |
| 25 | Categories spelled more than one way | `park_name`: extra spaces at the ends or inside | 203 rows |
| 26 | Categories spelled more than one way | `case_origin`: labels that look alike (judgment call) | 31,538 rows |
| 27 | Categories spelled more than one way | `referred`: garbled characters | 6,250 rows |
| 28 | Dates outside the stated period | Closing date outside the year in the file name | 0 rows |
| 29 | Dates outside the stated period | Open file: a closing date, or a status that is not open | 0 rows |
| 30 | Dates outside the stated period | Closed files: no closing date, or a status that is not Closed or Referred | 0 rows |
| 31 | Dates outside the stated period | Submitted after the files were downloaded (December 19, 2026) | 0 rows |
| 32 | Dates outside the stated period | Submitted outside 2025, the study period in `documentation/proposal.md` | 475,065 rows |
| 33 | Columns stored as the wrong type | Dates and numbers stored as text: `date_requested`, `date_closed`, `case_age_days`, `lat`, `lng` | 865,037 rows |
| 34 | Not explained by the data dictionary | Columns with no description | 0 columns |
| 35 | Not explained by the data dictionary | Columns with no list of possible values | 23 columns |
| 36 | Not explained by the data dictionary | `case_origin`: labels with no explanation | 864,866 rows |
| 37 | Not explained by the data dictionary | `case_age_days` filled in for open requests | 86,183 rows |
| 38 | Not explained by the data dictionary | `date_closed` has no time | 778,854 rows |

## Details and examples

### Duplicated identifiers

**1. The same ID twice within one file: 0 rows**

Checked each file: closed 2025 0, closed 2026 0, open 0.

**2. The same ID in two files: 82 rows**

41 IDs, two rows each: 15 in closed 2025 and closed 2026, 26 in closed 2025 and open. No pair is identical. Number of IDs whose two rows differ, by column: `case_age_days` 41, `date_closed` 41, `date_requested` 31, `status` 30, `service_name` 18, `service_request_parent_id` 17, `service_name_detail` 16, `iamfloc` 8, `floc` 8, `public_description` 5, `sap_notification_number` 4, `lat` 4, `lng` 4, `case_record_type` 3, `street_address` 1. The examples show both rows of three IDs.

| service_request_id | file | date_requested | date_closed | case_age_days | status | service_name |
|---|---|---|---|---|---|---|
| 5477761 | closed 2025 | 2025-12-04 20:26:00.000 | 2025-12-04 | 0 | Referred | Street Light Maintenance |
| 5477761 | closed 2026 | 2025-12-04 20:26:56.000 | 2026-11-02 | 333 | Closed | Street Light Maintenance |
| 4814585 | closed 2025 | 2024-06-27 07:34:00.000 | 2025-03-21 | 267 | Closed | STRO Violation |
| 4814585 | closed 2026 | 2024-06-27 07:34:00.000 | 2026-08-05 | 769 | Closed | STRO Violation |
| 5458949 | closed 2025 | 2025-11-19 22:34:00.000 | 2025-11-19 | 0 | Closed | Parks Issue |
| 5458949 | open | 2025-11-19 22:34:48.000 | (blank) | 394 | In Process | Parks Issue |

### Impossible or implausible values

**3. Closed before it was submitted: 10 rows**

These are the same rows as the negative `case_age_days` values.

| service_request_id | file | date_requested | date_closed | case_age_days | status |
|---|---|---|---|---|---|
| 5606526 | closed 2025 | 2026-03-01 11:14:00.000 | 2025-10-28 | -124 | Closed |
| 5564848 | closed 2025 | 2026-01-31 08:54:00.000 | 2025-08-18 | -166 | Closed |
| 6227777 | closed 2025 | 2026-12-17 07:42:31.000 | 2025-10-14 | -429 | Closed |

**4. Submitted after the year its file covers: 3 rows**

Part of the problem above.

| service_request_id | file | date_requested | date_closed | case_age_days |
|---|---|---|---|---|
| 5606526 | closed 2025 | 2026-03-01 11:14:00.000 | 2025-10-28 | -124 |
| 5564848 | closed 2025 | 2026-01-31 08:54:00.000 | 2025-08-18 | -166 |
| 6227777 | closed 2025 | 2026-12-17 07:42:31.000 | 2025-10-14 | -429 |

**5. Open, or took to close, longer than 5 years (`case_age_days` over 1,825): 14,373 rows**

Possible, but worth a look. The 5-year cut-off is a judgment call. By file: closed 2025 1,163, closed 2026 5,369, open 7,841.

| service_request_id | file | date_requested | date_closed | case_age_days | status |
|---|---|---|---|---|---|
| 91241 | closed 2025 | 2016-07-02 08:42:00.000 | 2025-12-03 | 3441 | Closed |
| 83413 | closed 2025 | 2016-06-03 12:46:00.000 | 2025-07-02 | 3316 | Closed |
| 86874 | closed 2025 | 2016-06-08 18:45:00.000 | 2025-12-16 | 3478 | Closed |

**6. `case_age_days` does not agree with the dates (more than 1 day apart): 946 rows**

Closed files: compared with closing date minus submission date. Open file: compared with 2026-12-18, the last day in the files, minus submission date. By file: closed 2025 0, closed 2026 0, open 946. Another 747 rows are exactly 1 day apart, which was allowed.

| service_request_id | file | date_requested | date_closed | case_age_days | status | days from the dates |
|---|---|---|---|---|---|---|
| 6178867 | open | 2026-11-05 22:45:19.000 | (blank) | 0 | New | 43 |
| 6179924 | open | 2026-11-06 15:29:11.000 | (blank) | 2 | In Process | 42 |
| 6182296 | open | 2026-11-09 08:52:35.000 | (blank) | 2 | In Process | 39 |

**7. Location blank: 5,815 rows**

| service_request_id | file | lat | lng | council_district | service_name |
|---|---|---|---|---|---|
| 5168538 | closed 2025 | (blank) | (blank) | (blank) | Stormwater Code Enforcement |
| 5170011 | closed 2025 | (blank) | (blank) | (blank) | Stormwater Code Enforcement |
| 5184258 | closed 2025 | (blank) | (blank) | (blank) | Illegal Dumping |

**8. Location zero: 200 rows**

Together with the blank locations, these are the rows with no usable location.

| service_request_id | file | lat | lng | council_district | service_name |
|---|---|---|---|---|---|
| 5062759 | closed 2025 | 0.00 | 0.00 | (blank) | Missed Collection |
| 5070836 | closed 2025 | 0.00 | 0.00 | (blank) | Missed Collection |
| 5056615 | closed 2025 | 0.00 | 0.00 | (blank) | Missed Collection |

**9. Location outside the City of San Diego: 1,607 rows**

Out of 859,022 rows with a usable location, using the same boundary test as `scripts/03_provenance_checks.R`. Example locations are rounded.

| service_request_id | file | lat | lng | zipcode | council_district | service_name |
|---|---|---|---|---|---|---|
| 5153694 | closed 2025 | 32.59 | -117.00 | 91913 | (blank) | Illegal Dumping |
| 5157991 | closed 2025 | 32.59 | -117.03 | 91911 | (blank) | Encampment |
| 5161153 | closed 2025 | 32.58 | -116.95 | 92154 | (blank) | Illegal Dumping |

**10. Location far outside San Diego County: 102 rows**

Part of the problem above: outside the smallest rectangle that holds every area in the SanGIS map. Example locations are rounded.

| service_request_id | file | lat | lng | zipcode | council_district | service_name |
|---|---|---|---|---|---|---|
| 5210048 | closed 2025 | 43.89 | -121.43 | 92131 | (blank) | Environmental Services Code Compliance |
| 5210079 | closed 2025 | 43.89 | -121.43 | 92131 | (blank) | Environmental Services Code Compliance |
| 5200531 | closed 2025 | 41.83 | -87.72 | 92104 | (blank) | Environmental Services Code Compliance |

**11. ZIP code that is not 5 digits: 0 rows**

Every ZIP code that is filled in has 5 digits.

**12. ZIP code that does not start with 919, 920 or 921: 12 rows**

Nearly every ZIP code in the files starts with one of these three. The rule comes from the data, not from the publisher.

| service_request_id | file | zipcode | council_district | comm_plan_name |
|---|---|---|---|---|
| 5235377 | closed 2025 | 94124 | 3 | NORTH PARK |
| 4685472 | closed 2025 | 95765 | 3 | UPTOWN |
| 5389956 | closed 2025 | 94103 | 3 | NORTH PARK |

**13. A request listed as its own parent: 0 rows**

**14. Parent ID not found in the three files: 4,363 rows**

Out of 112,448 rows with a parent ID. The files leave out requests closed before 2025, so this may not be an error.

| service_request_id | file | service_request_parent_id | date_requested | status |
|---|---|---|---|---|
| 5168099 | closed 2025 | 5165088 | 2025-04-01 10:08:00.000 | Closed |
| 5168087 | closed 2025 | 5165088 | 2025-04-01 10:03:00.000 | Closed |
| 5168437 | closed 2025 | 5165088 | 2025-04-01 12:48:00.000 | Closed |

**15. Parent request submitted after its own duplicate: 5,691 rows**

The dictionary says the parent is the original, existing request, so it should be the older one.

| service_request_id | file | date_requested | service_request_parent_id | parent date_requested |
|---|---|---|---|---|
| 5162318 | closed 2025 | 2025-03-27 07:49:00.000 | 5162808 | 2025-03-27 11:08:00.000 |
| 5168307 | closed 2025 | 2025-04-01 11:43:00.000 | 5406821 | 2025-10-10 12:38:00.000 |
| 5168736 | closed 2025 | 2025-04-01 16:00:00.000 | 5198755 | 2025-04-26 18:36:00.000 |

**16. Status Referred, but `referred` is blank: 57 rows**

The dictionary says `referred` shows where a referred request was sent.

| service_request_id | file | status | referred | service_name |
|---|---|---|---|---|
| 5499114 | closed 2025 | Referred | (blank) | Graffiti - Code Enforcement |
| 5146217 | closed 2025 | Referred | (blank) | Encampment |
| 5146023 | closed 2025 | Referred | (blank) | Encampment |

**17. `referred` filled in, but status is not Referred: 4,826 rows**

| service_request_id | file | status | referred |
|---|---|---|---|
| 5168072 | closed 2025 | Closed | This report has been referred to Storm Water |
| 5168167 | closed 2025 | Closed | This report has been referred to T-ROW Code Compliance |
| 5168173 | closed 2025 | Closed | This report has been referred to T-ROW Code Compliance |

**18. SAP number that is not 12 digits: 49 rows**

Out of 134,972 rows with an SAP number.

| service_request_id | file | sap_notification_number | service_name |
|---|---|---|---|
| 5516661 | closed 2026 | 40301071406 | Traffic Engineering |
| 5516684 | closed 2026 | 40301071940 | Traffic Engineering |
| 5516781 | closed 2026 | 40301071946 | Traffic Engineering |

**19. A sentence where an asset ID should be (`iamfloc` or `floc`): 151 rows**

| service_request_id | file | iamfloc | floc | service_name |
|---|---|---|---|---|
| 4136749 | closed 2025 | (blank) | No asset found within 40 meters of location | Vegetation Encroachment |
| 4324135 | closed 2025 | (blank) | No asset found within 40 meters of location | Vegetation Encroachment |
| 4153818 | closed 2025 | (blank) | No asset found within 40 meters of location | Graffiti - Code Enforcement |

### Categories spelled more than one way

**20. `service_name_detail`: same words, different capitals, spaces or punctuation: 66 rows**

3 names have more than one spelling. The count is the rows that use a less common spelling.

| service_request_id | file | service_name_detail | most common spelling |
|---|---|---|---|
| 5168139 | closed 2025 | USPS Mail Box | USPS Mail box |
| 5503166 | closed 2025 | BENT/ LEANING POLE | BENT/LEANING POLE |
| 226636 | closed 2026 | Trim Tree for Peds/Vehicle Clearance | TRIM TREE FOR PEDS/VEHICLE CLEARANCE |

**21. `comm_plan_name`: same words, different capitals, spaces or punctuation: 3,430 rows**

50 names have more than one spelling. The count is the rows that use a less common spelling.

| service_request_id | file | comm_plan_name | most common spelling |
|---|---|---|---|
| 4205947 | closed 2025 | Rancho Bernardo | RANCHO BERNARDO |
| 4608219 | closed 2025 | College Area | COLLEGE AREA |
| 109301 | closed 2026 | Southeastern San Diego | SOUTHEASTERN SAN DIEGO |

**22. `park_name`: same words, different capitals, spaces or punctuation: 23 rows**

1 name has more than one spelling. The count is the rows that use a less common spelling.

| service_request_id | file | park_name | most common spelling |
|---|---|---|---|
| 6214157 | closed 2026 | Otay Valley Regional Park | OTAY VALLEY REGIONAL PARK |
| 5463820 | closed 2026 | Otay Valley Regional Park | OTAY VALLEY REGIONAL PARK |
| 5698135 | closed 2026 | Otay Valley Regional Park | OTAY VALLEY REGIONAL PARK |

**23. `referred`: same words, different capitals, spaces or punctuation: 2,391 rows**

114 names have more than one spelling. The count is the rows that use a less common spelling. This column is free text, so it may not matter.

| service_request_id | file | referred | most common spelling |
|---|---|---|---|
| 5166186 | closed 2025 | This report has been referred to appropriate department or agency at  [email hidden] | This report has been referred to appropriate department or agency at [email hidden] |
| 4989992 | closed 2025 | This report has been referred to appropriate department or agency at  [email hidden] | This report has been referred to appropriate department or agency at [email hidden] |
| 5245000 | closed 2025 | This report has been referred to appropriate department or agency at  [email hidden] | This report has been referred to appropriate department or agency at [email hidden] |

**24. `service_name_detail`: extra spaces at the ends or inside: 6,683 rows**

| service_request_id | file | service_name_detail (in brackets to show the spaces) |
|---|---|---|
| 5168368 | closed 2025 | [ TRAFFIC OPERATIONS CURB DESIGNATION EVALUATIONS] |
| 5168921 | closed 2025 | [ TRAFFIC OPERATIONS TRAFFIC CALMING/SAFETY FEATURES] |
| 5217395 | closed 2025 | [ TRAFFIC OPERATIONS SIGNAGE EVALUATIONS] |

**25. `park_name`: extra spaces at the ends or inside: 203 rows**

| service_request_id | file | park_name (in brackets to show the spaces) |
|---|---|---|
| 5351548 | closed 2025 | [SARATOGA  NP] |
| 5377011 | closed 2025 | [NORTH  MTN VIEW MP] |
| 5350946 | closed 2025 | [SARATOGA  NP] |

**26. `case_origin`: labels that look alike (judgment call): 31,538 rows**

These may be different channels. The publisher does not define them. CC Self Generate 12,696, Crew/Self Generated 18,466, Self-Generated 363, FO Self Generate 2, Referral 4, Referral Notice 7.

| service_request_id | file | case_origin |
|---|---|---|
| 5210048 | closed 2025 | CC Self Generate |
| 5168022 | closed 2025 | Crew/Self Generated |
| 5168538 | closed 2025 | Self-Generated |

**27. `referred`: garbled characters: 6,250 rows**

A dash appears as `?` or as odd symbols, so the same destination is written in different ways.

| service_request_id | file | part of referred |
|---|---|---|
| 5441135 | closed 2025 |  issues, via https://csr.dot.ca.gov or their â��CT Serviceâ�� app. |
| 5162318 | closed 2025 | Referred to TSW Sanitation (Human Excrement) ? [email hidden] |
| 5162808 | closed 2025 | Referred to TSW Sanitation (Human Excrement) ? [email hidden] |

### Dates outside the stated period

**28. Closing date outside the year in the file name: 0 rows**

Checked `date_closed` in both closed files.

**29. Open file: a closing date, or a status that is not open: 0 rows**

Every row has a blank `date_closed` and a status of New or In Process.

**30. Closed files: no closing date, or a status that is not Closed or Referred: 0 rows**

**31. Submitted after the files were downloaded (December 19, 2026): 0 rows**

The latest submission date is 2026-12-18 22:56:46.000.

**32. Submitted outside 2025, the study period in `documentation/proposal.md`: 475,065 rows**

Not an error: the files are grouped by closing year. 389,972 rows were submitted in 2025.

| service_request_id | file | date_requested | date_closed | status |
|---|---|---|---|---|
| 91241 | closed 2025 | 2016-07-02 08:42:00.000 | 2025-12-03 | Closed |
| 83413 | closed 2025 | 2016-06-03 12:46:00.000 | 2025-07-02 | Closed |
| 86874 | closed 2025 | 2016-06-08 18:45:00.000 | 2025-12-16 | Closed |

### Columns stored as the wrong type

**33. Dates and numbers stored as text: `date_requested`, `date_closed`, `case_age_days`, `lat`, `lng`: 865,037 rows**

Script 02 read every column as text on purpose, so nothing changed on the way in. These five need converting before analysis; every filled-in value converts without error. The ID and code columns should stay text. The count is all rows. Example locations are rounded.

| service_request_id | file | date_requested | date_closed | case_age_days | lat | lng |
|---|---|---|---|---|---|---|
| 5153694 | closed 2025 | 2025-03-20 11:44:00.000 | 2025-03-20 | 0 | 32.59 | -117.00 |
| 5157991 | closed 2025 | 2025-03-23 21:02:00.000 | 2025-04-22 | 30 | 32.59 | -117.03 |
| 5161153 | closed 2025 | 2025-03-26 09:00:00.000 | 2025-03-26 | 0 | 32.58 | -116.95 |

### Not explained by the data dictionary

**34. Columns with no description: 0 columns**

All 23 original columns have one. The two columns added by script 02 are in `documentation/codebook.md`.

**35. Columns with no list of possible values: 23 columns**

`possible_values` is blank for 23 of 23 columns. It matters most for the category columns. Three examples:

| Column | Values in the data | Dictionary description |
|---|---|---|
| `case_origin` | 26 | Method by which the requestor submitted the request |
| `case_record_type` | 12 | A higher-level grouping of service names that corresponds to the City staff group responsible for responding to the request |
| `service_name_detail` | 325 | Further detail on the type of service to be performed |

**36. `case_origin`: labels with no explanation: 864,866 rows**

26 labels, none defined by the dictionary. The examples are labels whose meaning is not clear from the name.

| service_request_id | file | case_origin |
|---|---|---|
| 5560744 | closed 2026 | 999 |
| 5181947 | closed 2025 | GID Field |
| 5210048 | closed 2025 | CC Self Generate |

**37. `case_age_days` filled in for open requests: 86,183 rows**

The dictionary defines it as days from submission to closure, which an open request does not have. The values look like days open so far.

| service_request_id | file | date_requested | date_closed | case_age_days | status |
|---|---|---|---|---|---|
| 6178626 | open | 2026-11-05 16:52:30.000 | (blank) | 43 | In Process |
| 6178642 | open | 2026-11-05 17:04:36.000 | (blank) | 43 | In Process |
| 6178804 | open | 2026-11-05 20:10:24.000 | (blank) | 43 | In Process |

**38. `date_closed` has no time: 778,854 rows**

The dictionary lists its type as Date but describes it as a date and time. The files hold only a date. The time zone of `date_requested` is not stated either.

| service_request_id | file | date_requested | date_closed |
|---|---|---|---|
| 5153694 | closed 2025 | 2025-03-20 11:44:00.000 | 2025-03-20 |
| 5157991 | closed 2025 | 2025-03-23 21:02:00.000 | 2025-04-22 |
| 5161153 | closed 2025 | 2025-03-26 09:00:00.000 | 2025-03-26 |

