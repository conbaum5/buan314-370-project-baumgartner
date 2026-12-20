# Wrangling log

| Step | Date | Script | What was done | Why | Rows before | Rows after | Variables affected |
|---|---|---|---|---|---|---|---|
| 1 | 2026-12-19 | 02_combine_files.R | Stacked the three raw files (closed 2025, closed 2026, open) into one table and added `source_file` and `id_in_multiple_files`; no rows dropped | One table for analysis; the 41 requests that appear in two files (82 rows) are kept and marked so the owner can decide about them in the cleaning step | 378,673 + 400,181 + 86,183 = 865,037 | 865,037 | 2 added: `source_file`, `id_in_multiple_files`; the 23 original columns are unchanged |
