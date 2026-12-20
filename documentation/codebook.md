# Codebook

| Variable | Description | Type | Units or allowed values | Source variable | Created in (script) | Notes |
|---|---|---|---|---|---|---|
| source_file | Name of the raw file the row came from | Character | `get_it_done_requests_closed_2025_datasd.csv`, `get_it_done_requests_closed_2026_datasd.csv`, `get_it_done_requests_open_datasd.csv` | None (created) | 02_combine_files.R | |
| id_in_multiple_files | Whether the row's `service_request_id` appears in more than one of the three raw files | Logical | TRUE, FALSE | service_request_id (created) | 02_combine_files.R | TRUE for 82 rows (41 requests, two rows each) |
