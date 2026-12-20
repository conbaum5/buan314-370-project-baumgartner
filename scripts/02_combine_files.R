# 02_combine_files.R
# Stacks the three raw Get It Done files (closed 2025, closed 2026, open) into
# one table and saves it to data/processed/get_it_done_combined.rds.
#
# Rules followed:
# - The raw files are only read, never changed.
# - Every row is kept. Nothing is dropped, filled in or recoded, and every
#   original column stays as text, exactly as downloaded.
# - Two columns are added:
#     source_file          the raw file the row came from
#     id_in_multiple_files TRUE if the row's service_request_id is in more than
#                          one of the three files, otherwise FALSE
# - The script stops if the columns differ between files, or if the number of
#   rows after stacking is not the sum of the rows before.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)
library(dplyr)

raw_dir  <- file.path("data", "raw")
out_path <- file.path("data", "processed", "get_it_done_combined.rds")

files <- c("get_it_done_requests_closed_2025_datasd.csv",
           "get_it_done_requests_closed_2026_datasd.csv",
           "get_it_done_requests_open_datasd.csv")

# ---- Read each file with every column as text -----------------------------
read_raw <- function(f) {
  path <- file.path(raw_dir, f)
  if (!file.exists(path)) stop(path, " is missing. Run scripts/01_download_data.R first.")
  d <- read_csv(path, col_types = cols(.default = col_character()),
                trim_ws = FALSE, progress = FALSE)
  if (nrow(problems(d)) > 0) stop("Problems reading ", path)
  d
}
tables <- lapply(files, read_raw)
names(tables) <- files

# ---- Check that the columns are the same, in the same order ---------------
for (f in files[-1]) {
  if (!identical(names(tables[[f]]), names(tables[[1]]))) {
    stop("The columns of ", f, " differ from those of ", files[1])
  }
}

# ---- Stack the files and add the two new columns --------------------------
rows_before <- vapply(tables, nrow, integer(1))
expected    <- sum(rows_before)

combined <- bind_rows(tables, .id = "source_file") |>
  relocate(source_file, .after = last_col())

ids_per_file <- lapply(tables, function(d) unique(d$service_request_id))
id_counts    <- table(unlist(ids_per_file, use.names = FALSE))
shared_ids   <- names(id_counts)[id_counts > 1]
combined$id_in_multiple_files <- combined$service_request_id %in% shared_ids

if (nrow(combined) != expected) {
  stop("Rows after stacking (", nrow(combined), ") is not the expected ", expected)
}

# ---- Save and report ------------------------------------------------------
dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
saveRDS(combined, out_path)

fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
message("\nRows before and after:")
print(data.frame(
  item = c(files, "Expected (sum of the three)", "Rows after stacking"),
  rows = fmt(c(rows_before, expected, nrow(combined)))
), row.names = FALSE)
message("Rows after match expected: ", nrow(combined) == expected)
message("Columns: ", ncol(combined), " (", ncol(tables[[1]]), " original + 2 new)")
message("Rows with id_in_multiple_files TRUE: ", sum(combined$id_in_multiple_files),
        " (", length(shared_ids), " request IDs)")
message("Saved ", out_path, " (", fmt(file.size(out_path)), " bytes)")
