# run_all.R
# Master script: runs every numbered script in scripts/ in order and reports
# each step as it finishes. It regenerates every number, table and figure from
# the raw data.
#
# Usage: open BUAN314_project_snyder.Rproj in RStudio and run
#   source("run_all.R")
# or, from a terminal in the project folder:
#   Rscript run_all.R
#
# - Each script runs in its own new R session, so nothing left over from one
#   script (or from your RStudio session) can affect the next.
# - If a script fails, the run stops there and says which script failed.
# - The first script downloads the raw data from nflverse (internet needed).
#   Files already in data/raw that match the publisher's checksums are not
#   downloaded again.
# - Known problem on some Windows computers: R can close with error code 127
#   after a script that uses ggplot2 has finished all its work. This script
#   checks whether each script reached its last line, so a script that
#   finished is reported as finished, with a note about the code.
# Packages used: none (base R). The numbered scripts need the packages listed
# in `needed` below.

needed <- c("ggplot2", "jsonlite", "digest", "colorspace", "farver", "scales", "ragg")

if (!file.exists("scripts/01_download_data.R")) {
  stop("Run this from the project folder (open BUAN314_project_snyder.Rproj first).")
}
# Checked without loading them, so this session itself closes cleanly
missing <- needed[!nzchar(vapply(needed, function(p) system.file(package = p), character(1)))]
if (length(missing)) {
  stop("These packages are not installed: ", paste(missing, collapse = ", "),
       "\nInstall them with: install.packages(c(", paste0('"', missing, '"', collapse = ", "), "))")
}

scripts <- c("01_download_data.R", "02_audit_data.R", "03_clean_data.R", "04_write_codebook.R",
             "05_validate_data.R", "06_explore.R", "07_figure_style.R", "08_figures.R", "09_models.R",
             "10_report.R", "11_page_data.R")
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")

# Files present before the run, with their time stamps, to list what was written
watched <- c("data/processed", "output", "documentation", "report/static", "docs")
snapshot <- function() {
  f <- list.files(watched, recursive = TRUE, full.names = TRUE)
  setNames(file.mtime(f), f)
}
before <- snapshot()
run_start <- Sys.time()

results <- data.frame(script = scripts, status = "", seconds = NA_real_, stringsAsFactors = FALSE)
for (i in seq_along(scripts)) {
  s <- scripts[i]
  cat(sprintf("\n===== [%d/%d] %s =====\n", i, length(scripts), s))
  marker <- tempfile("finished_")
  # A new R session sources the script, then leaves a marker file if it reached the end
  code <- sprintf("source('scripts/%s'); invisible(file.create('%s'))", s, gsub("\\\\", "/", marker))
  t0 <- Sys.time()
  exit <- system2(rscript, c("--vanilla", "-e", shQuote(code)))
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  finished <- file.exists(marker)
  results$seconds[i] <- round(secs, 1)
  results$status[i] <- if (finished && exit == 0) "finished" else
    if (finished) sprintf("finished (R closed with code %d afterwards)", exit) else "FAILED"
  cat(sprintf("----- %s: %s in %.1f seconds\n", s, results$status[i], secs))
  if (!finished) {
    print(results[seq_len(i), ], row.names = FALSE)
    stop(sprintf("%s did not finish (exit code %d). The run stopped here.", s, exit), call. = FALSE)
  }
}

total <- as.numeric(difftime(Sys.time(), run_start, units = "mins"))
after <- snapshot()
written <- names(after)[is.na(before[names(after)]) | after > before[names(after)]]

cat("\n===== SUMMARY =====\n")
print(results, row.names = FALSE)
cat(sprintf("\nAll %d scripts finished in %.1f minutes.\n", length(scripts), total))
cat(sprintf("\n%d files written or rewritten:\n", length(written)))
cat(paste0("  ", sort(written)), sep = "\n")
