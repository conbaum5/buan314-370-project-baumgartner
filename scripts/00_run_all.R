# 00_run_all.R
# The master script. Runs every numbered script in scripts/ in order, each in a
# new, empty R session, and reports each step as it finishes. Stops at the first
# step that fails and shows what that step printed. It ends with RUN COMPLETE or
# RUN STOPPED, so a stopped run cannot be mistaken for a finished one.
#
# Reads:  the numbered scripts, and the raw files in data/raw
# Writes: output/tables/run_status.txt whether the last run finished, and where it stopped
#         output/tables/run_log.csv    seconds taken by each step
#         output/tables/run_files.csv  every file written, and by which step
#         output/run_all.log           everything the steps printed (not on GitHub)
#
# In RStudio, open the project's .Rproj file, then run:
#   source("scripts/00_run_all.R")

# Everything runs inside local(), so nothing is left behind in your session
local({

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md). In RStudio, open the .Rproj file first.", call. = FALSE)
}
started <- Sys.time()
say     <- function(...) { cat(..., "\n", sep = ""); flush.console() }

scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$"))
scripts <- setdiff(scripts, "00_run_all.R")
n       <- length(scripts)

# ---- Run status -----------------------------------------------------------------
# output/ already holds the author's results from GitHub, and a run replaces them.
# The status file says "stopped" from the start and only says "complete" at the
# very end, so a run that stops, fails or is interrupted is never shown as finished.
status_file <- file.path("output", "tables", "run_status.txt")
when        <- function(t) format(t, "%Y-%m-%d %H:%M:%S %Z")
not_this_run <- paste0("Files in output/ may be from GitHub or an earlier run, not this one: this run started at ", when(started), ".")
set_status  <- function(where) {
  dir.create(dirname(status_file), recursive = TRUE, showWarnings = FALSE)
  writeLines(c(paste("RUN STOPPED", where), paste("Started:", when(started)), not_this_run), status_file)
}
halt <- function(where, ...) {
  set_status(where)
  say("\n", strrep("=", 72), "\nRUN STOPPED ", where, ".\n", not_this_run, "\n", strrep("=", 72))
  stop(..., call. = FALSE)
}
set_status("before step 1 (checking packages)")

# ---- Packages -----------------------------------------------------------------
# Found by reading the scripts: library(name) and name::. ragg is added because
# ggplot2 uses it to save the PNG figures without naming it in a script.
code  <- unlist(lapply(setdiff(list.files("scripts", pattern = "\\.R$", full.names = TRUE), file.path("scripts", c("00_run_all.R", "record_versions.R"))), readLines, warn = FALSE))
code  <- sub("^\\s*#.*$", "", code)
found <- c(unlist(regmatches(code, gregexpr("(?<=library\\()[A-Za-z0-9.]+", code, perl = TRUE))),
           unlist(regmatches(code, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", code, perl = TRUE))))
with_r   <- c("base", "tools", "utils", "stats", "grid", "graphics", "grDevices", "methods")  # these come with R
packages <- sort(unique(c(setdiff(found, with_r), "ragg")))
missing  <- packages[!vapply(packages, requireNamespace, TRUE, quietly = TRUE)]
if (length(missing)) {
  if (file.exists("renv.lock")) {
    # Point to the recorded versions, never to install.packages(), which installs today's versions
    halt("before step 1", "These R packages are not installed for this project: ", paste(missing, collapse = ", "), ".\n",
         if (!requireNamespace("renv", quietly = TRUE)) "First run install.packages(\"renv\"). Then " else "",
         "Run renv::restore() in the console and answer Y. It installs the exact versions recorded in renv.lock.\n",
         "Then restart R (in RStudio: Session > Restart R) and run this script again.")
  }
  halt("before step 1", "These R packages are not installed: ", paste(missing, collapse = ", "), ". Install them with:\n",
       "  install.packages(c(", paste0('"', missing, '"', collapse = ", "), "))")
}
say(R.version.string, "; packages: ", paste(packages, vapply(packages, function(p) as.character(packageVersion(p)), ""), collapse = ", "))

# ---- The exact raw files this project used ----------------------------------------
# From documentation/data_provenance.md. The City replaces its files every day,
# and 05_clean.R checks exact counts, so newer files cannot give these results.
raw_md5 <- c(get_it_done_requests_closed_2025_datasd.csv = "fdb3b60b74a29f8b5b6507b54c9fa18d",
             get_it_done_requests_closed_2026_datasd.csv = "b54e8625338143069f69f31bff0e7847",
             get_it_done_requests_open_datasd.csv        = "bd0ac0ae35acbb187fd4944a15ec87f9")
check_raw <- function() {
  now <- tools::md5sum(file.path("data", "raw", names(raw_md5)))
  bad <- names(raw_md5)[is.na(now) | now != raw_md5]
  if (length(bad)) {
    halt(sprintf("after step 1 of %d (scripts/%s)", n, scripts[1]), "These raw files are not the version this project used: ", paste(bad, collapse = ", "), ".\n",
         "The City replaces its files every day, and the cleaning script checks exact counts, so it would stop.\n",
         "See \"The data\" in README.md for how to get the right version.")
  }
}

# ---- Run each step ------------------------------------------------------------------
folders  <- c("data", "output", "documentation", "docs", "report")
own      <- c("output/run_all.log", status_file, "output/tables/run_log.csv", "output/tables/run_files.csv")  # this script's own files
look     <- function() { f <- setdiff(list.files(folders, recursive = TRUE, full.names = TRUE), own); data.frame(file = f, time = as.numeric(file.mtime(f)), size = file.size(f)) }
before   <- look()
md5_then <- tools::md5sum(before$file)
rscript  <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
old_libs <- Sys.getenv("R_LIBS", unset = NA)
Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))  # so each new session finds the same packages
on.exit(if (is.na(old_libs)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS = old_libs))

log_file <- file.path("output", "run_all.log")
writeLines(paste("Run started", format(started, "%Y-%m-%d %H:%M:%S %Z")), log_file)
seconds  <- numeric()
written  <- data.frame(file = character(), step = character())
last     <- before
for (i in seq_len(n)) {
  step   <- scripts[i]
  begin  <- Sys.time()
  set_status(sprintf("at step %d of %d (scripts/%s)", i, n, step))
  cat(sprintf("[%2d/%d] %-28s ", i, n, step)); flush.console()
  text   <- suppressWarnings(system2(rscript, c("--vanilla", file.path("scripts", step)), stdout = TRUE, stderr = TRUE))
  status <- attr(text, "status")
  cat("", paste("====", step, "===="), text, sep = "\n", file = log_file, append = TRUE)
  seconds[i] <- as.numeric(difftime(Sys.time(), begin, units = "secs"))
  if (!is.null(status) && status != 0) {
    say("FAILED")
    say(paste(tail(text, 25), collapse = "\n"))
    halt(sprintf("at step %d of %d (scripts/%s)", i, n, step), "The message from scripts/", step, " is above, and all output is in ", log_file, ".")
  }
  now     <- look()
  k       <- match(now$file, last$file)
  changed <- now$file[is.na(k) | now$time != last$time[k] | now$size != last$size[k]]
  written <- rbind(written, data.frame(file = changed, step = rep(step, length(changed))))
  last    <- now
  say(sprintf("done in %5.1f s, %2d file%s written", seconds[i], length(changed), if (length(changed) == 1) "" else "s"))
  if (grepl("^01_", step)) check_raw()
}
total <- as.numeric(difftime(Sys.time(), started, units = "secs"))

# ---- What was written -----------------------------------------------------------------
written <- written[!duplicated(written$file, fromLast = TRUE), ]
was     <- md5_then[match(written$file, before$file)]
written$result <- ifelse(is.na(was), "new", ifelse(was == tools::md5sum(written$file), "same as before", "changed"))
write.csv(data.frame(step = c(scripts, "Total"), seconds = round(c(seconds, total), 1)), file.path("output", "tables", "run_log.csv"), row.names = FALSE)
write.csv(written, file.path("output", "tables", "run_files.csv"), row.names = FALSE)

say("\nFiles written (", nrow(written), "):")
for (s in unique(written$step)) {
  w <- written[written$step == s, ]
  say("  ", s)
  say(paste0("    ", w$file, " (", w$result, ")", collapse = "\n"))
}
say("\nAlso written by this script: ", paste(own, collapse = ", "))
took <- sprintf("%d min %d s", round(total) %/% 60, round(total) %% 60)
writeLines(c(sprintf("RUN COMPLETE: all %d steps finished", n), paste("Started:", when(started)), paste("Finished:", when(Sys.time())),
             paste("Time taken:", took), paste0(R.version.string, "; packages: ", paste(packages, vapply(packages, function(p) as.character(packageVersion(p)), ""), collapse = ", ")),
             "Every file this run wrote is listed in output/tables/run_files.csv."), status_file)
say("\n", strrep("=", 72), sprintf("\nRUN COMPLETE: all %d steps finished in %s.", n, took), "\n", strrep("=", 72))

})
