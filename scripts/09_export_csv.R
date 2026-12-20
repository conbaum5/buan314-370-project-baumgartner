# 09_export_csv.R
# Saves a CSV copy of data/processed/get_it_done_clean.rds, so the cleaned data
# can be opened in a spreadsheet to check a number by hand. The .rds file is
# still the one every other script reads.
#
# Reads:  data/processed/get_it_done_clean.rds
# Writes: data/processed/get_it_done_clean.csv (kept off GitHub by .gitignore)
#
# The values are the same as in the .rds file. Missing values are empty cells,
# and dates are written as year-month-day.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)

in_path  <- file.path("data", "processed", "get_it_done_clean.rds")
out_path <- file.path("data", "processed", "get_it_done_clean.csv")
if (!file.exists(in_path)) stop(in_path, " is missing. Run scripts/05_clean.R first.")

d <- readRDS(in_path)
if (any(c("street_address", "public_description") %in% names(d))) stop("The data holds personal information. Nothing was saved.")

out <- d
out$date_submitted <- format(out$date_submitted, "%Y-%m-%d %H:%M:%S")
write_csv(out, out_path, na = "")

# Read the file back and compare every value with the original
back <- as.data.frame(read_csv(out_path, col_types = cols(.default = col_character()), na = ""))
same <- vapply(names(out), function(v) {
  if (is.numeric(out[[v]])) isTRUE(all.equal(as.numeric(back[[v]]), as.numeric(out[[v]]), tolerance = 1e-12))
  else identical(back[[v]], as.character(out[[v]]))
}, TRUE)
if (!identical(names(back), names(d)) || nrow(back) != nrow(d) || !all(same)) {
  stop("The CSV does not match the cleaned data: ", paste(names(same)[!same], collapse = ", "))
}
message("Saved ", out_path, ": ", format(nrow(back), big.mark = ","), " rows, ", ncol(back), " columns, ",
        round(file.size(out_path) / 1e6, 1), " MB. Every value matches the cleaned data.")
