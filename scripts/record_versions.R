# record_versions.R
# Records the version of R and of every package the scripts load.
#
# It has no number because it is not a step of the analysis. Run it only on the
# computer that produced the results, and only after changing a package:
# anywhere else it would replace the recorded versions with that computer's own.
#
# Writes: renv.lock                            the record that renv can reinstall from
#         documentation/software_versions.txt  the same versions in plain text
#
# It installs nothing and does not turn renv on for this project. renv works in a
# temporary folder here, and only its finished record is copied in.
#
# Run from the project folder (the one that holds CLAUDE.md).

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}
if (!requireNamespace("renv", quietly = TRUE)) stop("This script needs the renv package.")

# ---- Packages the scripts load ----------------------------------------------------
# Found the same way as in 00_run_all.R, which also explains why ragg is added
files <- setdiff(list.files("scripts", pattern = "\\.R$", full.names = TRUE), file.path("scripts", c("00_run_all.R", "record_versions.R")))
code  <- sub("^\\s*#.*$", "", unlist(lapply(files, readLines, warn = FALSE)))
found <- c(unlist(regmatches(code, gregexpr("(?<=library\\()[A-Za-z0-9.]+", code, perl = TRUE))),
           unlist(regmatches(code, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", code, perl = TRUE))))
with_r <- rownames(installed.packages(priority = "base"))
used   <- sort(unique(c(setdiff(found, with_r), "ragg")))

# ---- renv.lock ------------------------------------------------------------------------
temp <- tempfile("versions_"); dir.create(temp)
Sys.setenv(RENV_PATHS_ROOT = file.path(temp, "renv_root"))  # keeps renv's own files out of your home folder
# A dated copy of CRAN kept by Posit. CRAN itself offers only the newest version of
# each package ready-built; on this date every version recorded here was the newest.
# If a package is updated, choose a date that has all the versions again.
snapshot_date <- "2026-11-07"
# Version 1 of the record leaves out the package authors' names and email addresses
options(repos = c(CRAN = paste0("https://packagemanager.posit.co/cran/", snapshot_date)), renv.consent = TRUE, renv.lockfile.version = 1L)
lock_temp <- file.path(temp, "renv.lock")
invisible(renv::snapshot(project = temp, library = .libPaths(), lockfile = lock_temp, packages = used, prompt = FALSE))
lock     <- jsonlite::fromJSON(lock_temp, simplifyVector = FALSE)
recorded <- vapply(lock$Packages, function(p) p$Version, "")

# ---- Check the record before saving it ---------------------------------------------------
installed <- vapply(names(recorded), function(p) as.character(packageVersion(p)), "")
missing   <- setdiff(used, names(recorded))
offered   <- available.packages(repos = getOption("repos"), type = "source", filters = list())
stopifnot(all(recorded == offered[match(names(recorded), offered[, "Package"]), "Version"]))  # the dated copy has every version
stopifnot(length(missing) == 0, all(package_version(recorded) == package_version(installed)),
          identical(lock$R$Version, as.character(getRversion())))
if (!file.copy(lock_temp, "renv.lock", overwrite = TRUE)) stop("Could not save renv.lock")

# ---- Plain-text copy -------------------------------------------------------------------------
others  <- sort(setdiff(names(recorded), used))
app     <- "/Applications/RStudio.app/Contents/Info"
rstudio <- if (file.exists(paste0(app, ".plist"))) system2("defaults", c("read", app, "CFBundleShortVersionString"), stdout = TRUE) else "not found"
row     <- function(p) sprintf("  %-14s %s", p, recorded[p])
writeLines(c(
  "Software versions used by San Diego City Efficiency",
  paste("Recorded on", Sys.Date(), "by scripts/record_versions.R"), "",
  R.version.string, paste("Platform:", R.version$platform), paste("RStudio:", rstudio), "",
  "HOW TO RESTORE THEM", "",
  paste0("Install R ", getRversion(), ", open the project's .Rproj file in RStudio, run install.packages(\"renv\") and then renv::restore(), choose to activate the project, restart R (Session > Restart R) and run renv::restore() once more."),
  "This reads renv.lock and installs the exact package versions listed below in a library for this project only, after which you can run source(\"scripts/00_run_all.R\").", "",
  paste0("PACKAGES THE SCRIPTS LOAD (", length(used), ")"), "", row(used), "",
  paste0("PACKAGES THOSE NEED (", length(others), ")"), "",
  "The scripts do not load these directly, but the packages above cannot be installed without them.", "", row(others)),
  file.path("documentation", "software_versions.txt"))
message("Saved renv.lock and documentation/software_versions.txt: ", length(used), " packages used, ", length(others), " more that they need. Missing from the record: ", if (length(missing)) paste(missing, collapse = ", ") else "none")
