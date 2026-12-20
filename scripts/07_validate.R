# 07_validate.R
# Checks data/processed/get_it_done_clean.rds. It changes nothing and writes no
# file. It runs every test, prints PASS, FAIL or SKIP beside each one, and then
# stops with a clear message if any test failed.
#
# Tests:
#  A. request_id is unique and never missing
#  B. the row count is the one in the approved cleaning plan
#  C. every numeric and date variable is inside its codebook range
#  D. every category and 0/1 variable takes only its codebook values
#  E. the row accounting in documentation/wrangling_log.md adds up
#
# The ranges and values for C and D are read from the "Allowed values or range
# (stated)" column of documentation/codebook.md. A stated range this script
# cannot read counts as a failure. Missing values are counted beside each test
# but are not failures, because the codebook reports them separately.
#
# If a test fails, find out why. Do not change the test to make it pass.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

clean_path    <- file.path("data", "processed", "get_it_done_clean.rds")
combined_path <- file.path("data", "processed", "get_it_done_combined.rds")
book_path     <- file.path("documentation", "codebook.md")
log_path      <- file.path("documentation", "wrangling_log.md")
for (p in c(clean_path, combined_path, book_path, log_path)) if (!file.exists(p)) stop(p, " is missing.")
source(file.path("scripts", "functions_city_boundary.R"), local = TRUE)

d <- readRDS(clean_path)
combined_rows <- nrow(readRDS(combined_path))
expected_rows <- 66558  # documentation/cleaning_plan.md, "Row count"
num <- function(x) format(x, big.mark = ",", trim = TRUE, scientific = FALSE)

# ---- Keeping the results --------------------------------------------------
results <- list()
record <- function(test, outcome, detail) {
  results[[length(results) + 1]] <<- data.frame(test = test, outcome = outcome, detail = detail)
}
# bad: TRUE for each row that breaks the rule
check_rows <- function(test, bad, rule, missing = 0) {
  bad <- bad %in% TRUE
  detail <- paste0("rule: ", rule, "; rows failing: ", num(sum(bad)),
                   if (any(bad)) paste0(", e.g. request_id ", paste(head(d$request_id[bad], 3), collapse = ", ")) else "",
                   if (missing > 0) paste0("; missing: ", num(missing)) else "")
  record(test, if (any(bad)) "FAIL" else "PASS", detail)
}
check_true <- function(test, ok, detail) record(test, if (isTRUE(ok)) "PASS" else "FAIL", detail)

# Reads the rows of a Markdown table whose first heading is `first`
read_table <- function(path, first) {
  lines <- readLines(path, encoding = "UTF-8", warn = FALSE)
  start <- grep(paste0("^\\| ", first, " \\|"), lines)[1]
  if (is.na(start)) stop("No table starting with ", first, " in ", path)
  end <- start + 1
  while (end < length(lines) && startsWith(lines[end + 1], "|")) end <- end + 1
  split_row <- function(l) {
    l <- gsub("\\|", "\001", l, fixed = TRUE)
    cells <- strsplit(sub("\\|\\s*$", "", sub("^\\|", "", l)), "|", fixed = TRUE)[[1]]
    trimws(gsub("\001", "|", cells, fixed = TRUE))
  }
  head_row <- split_row(lines[start])
  rows <- lapply(lines[(start + 2):end], split_row)
  if (any(lengths(rows) != length(head_row))) stop("A row of the table in ", path, " has the wrong number of cells.")
  setNames(as.data.frame(do.call(rbind, rows)), head_row)
}

# ---- A. Identifier --------------------------------------------------------
check_rows("A1. request_id is unique", duplicated(d$request_id) | duplicated(d$request_id, fromLast = TRUE), "no repeats")
check_rows("A2. request_id is never missing", is.na(d$request_id) | trimws(d$request_id) == "", "always filled in")

# ---- B. Row count ---------------------------------------------------------
check_true("B1. Row count", nrow(d) == expected_rows, paste0("expected ", num(expected_rows), ", found ", num(nrow(d))))

# ---- C and D. Codebook ranges and values ----------------------------------
book <- read_table(book_path, "Variable")
book$name   <- gsub("`", "", book$Variable)
book$stated <- book[["Allowed values or range (stated)"]]
check_true("C0. Codebook and clean file have the same variables", setequal(book$name, names(d)) && !anyDuplicated(book$name),
           paste0(nrow(book), " codebook rows, ", ncol(d), " columns"))

ymd <- "[0-9]{4}-[0-9]{2}-[0-9]{2}"
dates_in <- function(s) as.Date(regmatches(s, gregexpr(ymd, s))[[1]])

# Numbers and dates: TRUE for each value that breaks the stated range, or NULL
# if the stated range cannot be read
outside_range <- function(v, s) {
  x <- d[[v]]
  # The stated range was first "inside the boundary", which did not allow for the
  # 12 outside requests that cleaning step 11 kept and marked. On 2026-12-19 the
  # owner decided to correct the codebook range. An outside location that is not
  # marked still fails.
  if (grepl("^Inside the City of San Diego boundary, or marked in `outside_city`", s)) {
    has <- !is.na(d$latitude) & !is.na(d$longitude)
    bad <- rep(FALSE, nrow(d))
    bad[has] <- !inside_city(d$longitude[has], d$latitude[has]) & !d$outside_city[has] %in% 1
    return(bad)
  }
  if (inherits(x, "POSIXct")) x <- as.Date(format(x, "%Y-%m-%d"))
  if (inherits(x, "Date")) {
    limits <- dates_in(sub(" \\(.*$", "", s))
    if (grepl("^From the submission date to ", s) && length(limits) == 1) {
      return(x < as.Date(format(d$date_submitted, "%Y-%m-%d")) | x > limits)
    }
    if (length(limits) != 2) return(NULL)
    bad <- x < limits[1] | x > limits[2]
    if (grepl("^Mondays from ", s)) return(bad | format(x, "%u") != "1")
    if (grepl(paste0("^", ymd, " to ", ymd), s)) return(bad)
    return(NULL)
  }
  if (grepl("^Whole number, [0-9]+ to [0-9]+", s)) {
    limits <- as.numeric(strsplit(sub("^Whole number, ([0-9]+) to ([0-9]+).*$", "\\1 \\2", s), " ")[[1]])
    return(x < limits[1] | x > limits[2] | x != round(x))
  }
  if (grepl("^Whole number, [0-9]+ or more", s)) {
    return(x < as.numeric(sub("^Whole number, ([0-9]+) or more.*$", "\\1", s)) | x != round(x))
  }
  NULL
}

# Categories: the allowed values, or NULL if they cannot be read
allowed_values <- function(s) {
  s <- sub(" \\([^()]*\\)$", "", s)  # leave out the source at the end
  if (s == "0 or 1") return(c("0", "1"))
  if (s == "January to December") return(month.name)
  if (s == "Monday to Sunday") return(c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"))
  if (grepl("^[0-9]+ to [0-9]+$", s)) {
    limits <- as.integer(strsplit(s, " to ")[[1]])
    return(as.character(limits[1]:limits[2]))
  }
  if (s == "The three raw file names") {
    found <- list.files(file.path("data", "raw"), pattern = "^get_it_done_requests_(closed_[0-9]{4}|open)_datasd\\.csv$")
    return(if (length(found) == 3) found else NULL)
  }
  if (grepl("^The five types kept: ", s)) {
    types <- strsplit(sub("^The five types kept: ", "", s), "; ", fixed = TRUE)[[1]]
    return(if (length(types) == 5) types else NULL)
  }
  if (grepl(", ", s, fixed = TRUE)) return(strsplit(s, ", ", fixed = TRUE)[[1]])
  NULL
}

is_flag  <- vapply(book$name, function(v) v %in% names(d) && grepl("^0 or 1", book$stated[book$name == v]), TRUE)
is_group <- vapply(book$name, function(v) is.factor(d[[v]]), TRUE) | is_flag
is_text  <- vapply(book$name, function(v) is.character(d[[v]]), TRUE)

k <- 0
for (i in which(!is_group & !is_text)) {
  k <- k + 1
  v <- book$name[i]
  test <- paste0("C", k, ". ", v, " is inside its codebook range")
  bad <- if (v %in% names(d)) outside_range(v, book$stated[i])
  if (is.null(bad)) record(test, "FAIL", paste0("cannot check this stated range: ", book$stated[i]))
  else check_rows(test, bad, book$stated[i], sum(is.na(d[[v]])))
}
k <- 0
for (i in which(is_group)) {
  k <- k + 1
  v <- book$name[i]
  test <- paste0("D", k, ". ", v, " takes only its codebook values")
  if (book$stated[i] == "Not stated") {
    record(test, "SKIP", "the codebook states no list of allowed values, because no source gives one")
    next
  }
  values <- allowed_values(book$stated[i])
  if (is.null(values)) record(test, "FAIL", paste0("cannot check these stated values: ", book$stated[i]))
  else check_rows(test, !is.na(d[[v]]) & !as.character(d[[v]]) %in% values, book$stated[i], sum(is.na(d[[v]])))
}

# ---- E. Row accounting in the wrangling log -------------------------------
steps  <- read_table(log_path, "Step")
number <- function(x) as.numeric(gsub(",", "", x))
before_text <- steps[["Rows before"]]
before <- number(sub("^.*= *", "", before_text))  # step 1 is written as a sum
after  <- number(steps[["Rows after"]])
files  <- number(strsplit(sub(" *=.*$", "", before_text[1]), " + ", fixed = TRUE)[[1]])
said   <- regmatches(steps[["What was done"]], regexpr("[0-9,]+ rows removed", steps[["What was done"]]))
has    <- grepl("[0-9,]+ rows removed", steps[["What was done"]])
stated_removed <- rep(0, nrow(steps))             # a step that names no removal should remove none
stated_removed[has] <- number(sub(" rows removed", "", said))
removed <- before - after

check_true("E1. The three raw files add up to the first row count",
           length(files) == 3 && sum(files) == before[1] && before[1] == combined_rows,
           paste0(paste(num(files), collapse = " + "), " = ", num(sum(files)), "; log says ", num(before[1]),
                  "; combined file has ", num(combined_rows)))
gaps <- which(before[-1] != after[-length(after)]) + 1
check_true("E2. Each step starts with the rows the last one ended with",
           !anyNA(c(before, after)) && identical(as.integer(steps$Step), seq_len(nrow(steps))) && length(gaps) == 0,
           paste0(nrow(steps), " steps; breaks at step: ", if (length(gaps)) paste(gaps, collapse = ", ") else "none"))
wrong <- which(removed != stated_removed)
check_true("E3. Rows removed match what each step says",
           !anyNA(removed) && length(wrong) == 0,
           paste0("steps that do not match: ", if (length(wrong)) paste(wrong, collapse = ", ") else "none"))
check_true("E4. Raw rows minus rows removed equals the clean file",
           before[1] - sum(stated_removed) == nrow(d),
           paste0(num(before[1]), paste0(" - ", num(stated_removed[stated_removed > 0]), collapse = ""), " = ",
                  num(before[1] - sum(stated_removed)), "; clean file has ", num(nrow(d))))

# ---- Show every result, then stop if any test failed ----------------------
# parent_request_id is an ID, so it is neither a number nor a category
results <- do.call(rbind, results)
message(paste0("[", results$outcome, "] ", results$test, " (", results$detail, ")", collapse = "\n"))
tally <- table(factor(results$outcome, levels = c("PASS", "FAIL", "SKIP")))
message("\n", nrow(results), " tests: ", tally[["PASS"]], " passed, ", tally[["FAIL"]], " failed, ", tally[["SKIP"]], " skipped. Nothing was changed.")

failed <- results[results$outcome == "FAIL", ]
if (nrow(failed) > 0) {
  options(warning.length = 8000)
  stop("Validation failed. ", nrow(failed), " of ", nrow(results), " tests did not pass:\n",
       paste0("- ", failed$test, " (", failed$detail, ")", collapse = "\n"), call. = FALSE)
}
message("Validation passed.")
