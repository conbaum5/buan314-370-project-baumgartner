# Data provenance

_This file is written by `scripts/01_download_data.R`. Do not edit the table by hand._

- **Dataset:** Get It Done: Reports of non-emergency problems (closed 2025, closed 2026 and open requests)
- **Publisher:** City of San Diego, Performance & Analytics Department
- **Landing page:** https://data.sandiego.gov/datasets/get-it-done-311/
- **License:** Open Data Commons Public Domain Dedication and Licence (ODC PDDL), linked from the landing page; downloading also accepts the City's Terms of Use (https://data.sandiego.gov/help/guides/terms/)
- **Access:** public download, no sign-in or click-through needed
- **Updates:** the publisher refreshes these files regularly, so a new download can differ. Compare the MD5 checksum below to tell whether you have the same file.

## Files in data/raw

| File | Source URL | Downloaded (local time) | Size (bytes) | MD5 checksum | Rows | Columns | Role |
|---|---|---|---|---|---|---|---|
| `get_it_done_requests_closed_2025_datasd.csv` | https://seshat.datasd.org/get_it_done_reports/get_it_done_requests_closed_2025_datasd.csv | 2026-12-19 22:02:58 PST | 128,231,492 | `fdb3b60b74a29f8b5b6507b54c9fa18d` | 378,673 | 23 | data |
| `get_it_done_requests_closed_2026_datasd.csv` | https://seshat.datasd.org/get_it_done_reports/get_it_done_requests_closed_2026_datasd.csv | 2026-12-19 22:03:11 PST | 137,386,531 | `b54e8625338143069f69f31bff0e7847` | 400,181 | 23 | data |
| `get_it_done_requests_open_datasd.csv` | https://seshat.datasd.org/get_it_done_reports/get_it_done_requests_open_datasd.csv | 2026-12-19 22:03:14 PST | 31,816,482 | `bd0ac0ae35acbb187fd4944a15ec87f9` | 86,183 | 23 | data |
| `get_it_done_requests_dictionary_datasd.csv` | https://seshat.datasd.org/get_it_done_reports/get_it_done_requests_dictionary_datasd.csv | 2026-12-19 22:03:14 PST | 2,365 | `1d25d31ea32355bf20db1cb9a15eb363` | 23 | 4 | dictionary |

Total rows across the three data files: 865,037.
Rows and columns are counted by reading each file with every column as text; the header row is not counted.

## Not on GitHub

The three data files are listed in `.gitignore` and are not in the GitHub repository: the two closed-request files are over 50 MB, and all three hold street addresses and free-text descriptions. To get them, run `scripts/01_download_data.R` from the project folder. Because the publisher updates the files, a new download may not match the checksums above.
