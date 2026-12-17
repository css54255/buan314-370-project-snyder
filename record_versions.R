# record_versions.R
# Records the version of R and of every package the scripts load (Prompt 9.2).
# Writes:
#   renv.lock                               the record renv uses to reinstall the
#                                           same versions (with the packages these
#                                           depend on)
#   documentation/software_versions.txt     a plain-text copy
#
# The package list is found by reading the scripts (library() calls and pkg::),
# not typed in by hand. The project is NOT turned into an renv project: no
# renv folder or .Rprofile is created, and the project opens and runs as before.
#
# Run it only when the package versions change; run_all.R does not run it,
# because on another computer it would record that computer's versions.
# Usage (project folder as working directory): Rscript record_versions.R
# Package used: renv (1.3.1 used).

files <- c("run_all.R", list.files("scripts", pattern = "\\.R$", full.names = TRUE))
code  <- unlist(lapply(files, readLines, warn = FALSE))
code  <- sub("#.*$", "", code)                       # ignore comments
loaded <- c(unlist(regmatches(code, gregexpr("[A-Za-z][A-Za-z0-9.]*(?=::)", code, perl = TRUE))),
            sub("^.*library\\(([A-Za-z0-9.]+)\\).*$", "\\1", grep("library\\(", code, value = TRUE)))
loaded <- sort(unique(loaded))

base_pkgs <- rownames(installed.packages(priority = "base"))
project_pkgs <- setdiff(loaded, base_pkgs)
cat("Packages the scripts load:", paste(loaded, collapse = ", "), "\n")
cat("Of these, part of R itself:", paste(intersect(loaded, base_pkgs), collapse = ", "), "\n")

# ---- renv.lock: the project packages and everything they depend on ---------
lock <- renv::lockfile_create(type = "custom", packages = project_pkgs, prompt = FALSE,
                              project = getwd())
invisible(renv::lockfile_write(lock, file = "renv.lock"))
locked <- names(lock$Packages)

# ---- Plain-text copy ---------------------------------------------------------
ver <- function(p) lock$Packages[[p]]$Version
deps <- setdiff(sort(locked), project_pkgs)
txt <- c(
  "Software versions used for this project",
  sprintf("Recorded by record_versions.R on %s.", format(Sys.Date())),
  "",
  sprintf("R: %s", R.version.string),
  sprintf("Platform: %s", R.version$platform),
  sprintf("Operating system: %s", utils::sessionInfo()$running),
  "",
  "Packages the scripts load:",
  sprintf("  %-12s %s", project_pkgs, vapply(project_pkgs, ver, "")),
  "",
  sprintf("Packages that are part of R itself (come with R %s): %s, and R's other built-in packages, such as stats and utils",
          getRversion(), paste(intersect(loaded, base_pkgs), collapse = ", ")),
  "",
  sprintf("Packages those depend on (%d), needed to reinstall the same versions:", length(deps)),
  sprintf("  %-12s %s", deps, vapply(deps, ver, "")),
  "",
  "How to restore these versions:",
  "The file renv.lock in the project folder lists every package above with its exact version and where it came from.",
  "To install those versions, run install.packages(\"renv\") once and then renv::restore(lockfile = \"renv.lock\", library = .libPaths()[1]) in the RStudio console with the project open; renv then installs the listed versions into your usual R package library."
)
writeLines(txt, "documentation/software_versions.txt")

# ---- Check: every package the scripts load is in the record -----------------
missing <- setdiff(project_pkgs, locked)
cat(sprintf("\nrenv.lock: %d packages (%d loaded by the scripts, %d they depend on).\n",
            length(locked), length(project_pkgs), length(deps)))
cat("Loaded by the scripts but missing from the record:",
    if (length(missing)) paste(missing, collapse = ", ") else "none", "\n")
