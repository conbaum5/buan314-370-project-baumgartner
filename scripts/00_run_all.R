# 00_run_all.R
# Runs every numbered script in scripts/ in order. Run from the project folder.

if (!file.exists("CLAUDE.md")) {
  stop("Run this script from the project folder (the one that holds CLAUDE.md).")
}

scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
scripts <- scripts[basename(scripts) != "00_run_all.R"]

for (s in scripts) {
  message("==== Running ", s, " ====")
  source(s, echo = FALSE, local = new.env())
}
message("All scripts finished.")
