# Codebook

| Variable | Description | Type | Units or allowed values | Source variable | Created in (script) | Notes |
|---|---|---|---|---|---|---|
| source_file | Name of the raw file the row came from | Character | `get_it_done_requests_closed_2025_datasd.csv`, `get_it_done_requests_closed_2026_datasd.csv`, `get_it_done_requests_open_datasd.csv` | None (created) | 02_combine_files.R | |
| id_in_multiple_files | Whether the row's `service_request_id` appears in more than one of the three raw files | Logical | TRUE, FALSE | service_request_id (created) | 02_combine_files.R | TRUE for 82 rows (41 requests, two rows each) |
| case_origin | Method by which the requestor submitted the request | Character | Mobile, Web, Worker App, Phone, Crew/Self Generated, CC Self Generate, GID Field, Internal, Email, System Generated, Self-Generated, Hauler List, Construction Patrol, Residential Patrol, Claim Related, Famosa Patrol, Referral Notice, Irrigation Patrol, Referral, Council, FO Self Generate, Letter, Special Events, 999, Station 38 Incident Reports, Walk-In (meanings UNDOCUMENTED by the publisher) | case_origin | raw | Kept as published. Blank in 171 of 865,037 rows; values listed from most to least common |
