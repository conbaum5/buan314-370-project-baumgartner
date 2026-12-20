# 01_download_data.R
# Downloads the Get It Done data files and data dictionary into data/raw
# under their original names, then writes documentation/data_provenance.md.
#
# Rules followed:
# - A raw file is never edited or overwritten.
# - If a file is already in data/raw and its checksum matches the one recorded
#   in documentation/data_provenance.md, it is not downloaded again.
# - If a file is in data/raw but has no recorded checksum, or a different one,
#   the script stops instead of replacing it.
# - No passwords or keys: the files are public and need no sign-in.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

library(readr)

options(timeout = 1800)  # large files: allow up to 30 minutes per download

raw_dir         <- file.path("data", "raw")
provenance_path <- file.path("documentation", "data_provenance.md")
base_url        <- "https://seshat.datasd.org/get_it_done_reports/"
landing_page    <- "https://data.sandiego.gov/datasets/get-it-done-311/"

files <- data.frame(
  file = c("get_it_done_requests_closed_2025_datasd.csv",
           "get_it_done_requests_closed_2026_datasd.csv",
           "get_it_done_requests_open_datasd.csv",
           "get_it_done_requests_dictionary_datasd.csv"),
  role = c("data", "data", "data", "dictionary"),
  stringsAsFactors = FALSE
)
files$url <- paste0(base_url, files$file)

dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)

# ---- Read checksums and download times already recorded, if any ----------
read_recorded <- function(path) {
  empty <- data.frame(file = character(), downloaded = character(),
                      md5 = character(), stringsAsFactors = FALSE)
  if (!file.exists(path)) return(empty)
  lines <- readLines(path, warn = FALSE)
  rows  <- grep("^\\| `get_it_done", lines, value = TRUE)
  if (length(rows) == 0) return(empty)
  cells <- lapply(strsplit(rows, "\\|"), function(x) trimws(x[-1]))
  data.frame(
    file       = gsub("`", "", vapply(cells, `[`, "", 1)),
    downloaded = vapply(cells, `[`, "", 3),
    md5        = gsub("`", "", vapply(cells, `[`, "", 5)),
    stringsAsFactors = FALSE
  )
}
recorded <- read_recorded(provenance_path)

# ---- Download (or skip) each file -----------------------------------------
files$downloaded <- NA_character_
files$action     <- NA_character_

for (i in seq_len(nrow(files))) {
  dest <- file.path(raw_dir, files$file[i])
  rec  <- recorded[recorded$file == files$file[i], ]

  if (file.exists(dest)) {
    current_md5 <- unname(tools::md5sum(dest))
    if (nrow(rec) == 1 && identical(rec$md5, current_md5)) {
      files$downloaded[i] <- rec$downloaded
      files$action[i]     <- "already present, checksum matches; not downloaded again"
      message("Skipping ", files$file[i], ": already present with the recorded checksum.")
      next
    }
    stop(files$file[i], " is already in data/raw but its checksum is not the one ",
         "recorded in ", provenance_path, ". Raw files are never replaced, so ",
         "the script stopped. Ask the owner what to do.")
  }

  message("Downloading ", files$url[i], " ...")
  tmp <- tempfile(fileext = ".csv")
  status <- download.file(files$url[i], tmp, mode = "wb", quiet = TRUE)
  if (status != 0 || !file.exists(tmp) || file.size(tmp) == 0) {
    stop("Download failed for ", files$url[i])
  }
  if (!file.copy(tmp, dest)) stop("Could not save ", dest)
  unlink(tmp)
  files$downloaded[i] <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")
  files$action[i]     <- "downloaded"
}

# ---- Size, checksum, rows and columns -------------------------------------
files$bytes <- file.size(file.path(raw_dir, files$file))
files$md5   <- unname(tools::md5sum(file.path(raw_dir, files$file)))
files$rows  <- NA_integer_
files$cols  <- NA_integer_

for (i in seq_len(nrow(files))) {
  df <- read_csv(file.path(raw_dir, files$file[i]),
                 col_types = cols(.default = col_character()),
                 progress = FALSE, show_col_types = FALSE)
  files$rows[i] <- nrow(df)
  files$cols[i] <- ncol(df)
}

# ---- Write documentation/data_provenance.md -------------------------------
fmt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

table_rows <- sprintf("| `%s` | %s | %s | %s | `%s` | %s | %s | %s |",
                      files$file, files$url, files$downloaded, fmt(files$bytes),
                      files$md5, fmt(files$rows), fmt(files$cols), files$role)

total_data_rows <- sum(files$rows[files$role == "data"])

out <- c(
  "# Data provenance",
  "",
  "_This file is written by `scripts/01_download_data.R`. Do not edit the table by hand._",
  "",
  "- **Dataset:** Get It Done: Reports of non-emergency problems (closed 2025, closed 2026 and open requests)",
  "- **Publisher:** City of San Diego, Performance & Analytics Department",
  paste0("- **Landing page:** ", landing_page),
  "- **License:** Open Data Commons Public Domain Dedication and Licence (ODC PDDL), linked from the landing page; downloading also accepts the City's Terms of Use (https://data.sandiego.gov/help/guides/terms/)",
  "- **Access:** public download, no sign-in or click-through needed",
  "- **Updates:** the publisher refreshes these files regularly, so a new download can differ. Compare the MD5 checksum below to tell whether you have the same file.",
  "",
  "## Files in data/raw",
  "",
  "| File | Source URL | Downloaded (local time) | Size (bytes) | MD5 checksum | Rows | Columns | Role |",
  "|---|---|---|---|---|---|---|---|",
  table_rows,
  "",
  paste0("Total rows across the three data files: ", fmt(total_data_rows), "."),
  "Rows and columns are counted by reading each file with every column as text; the header row is not counted.",
  "",
  "## Not on GitHub",
  "",
  "The three data files are listed in `.gitignore` and are not in the GitHub repository: the two closed-request files are over 50 MB, and all three hold street addresses and free-text descriptions. To get them, run `scripts/01_download_data.R` from the project folder. Because the publisher updates the files, a new download may not match the checksums above."
)
writeLines(out, provenance_path)

message("\nDone. Summary:")
print(files[, c("file", "action", "bytes", "md5", "rows", "cols")], row.names = FALSE)
