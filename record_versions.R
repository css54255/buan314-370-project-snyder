# record_versions.R
# Records the version of R and of every package the scripts load (Prompt 9.2).
# Writes:
#   renv.lock                               the record renv uses to reinstall the
#                                           same versions (with the packages these
#                                           depend on)
#   documentation/software_versions.txt     a plain-text copy, with the install
#                                           command
#
# The package list is found by reading the scripts (library() calls and pkg::),
# not typed in by hand. The project is NOT turned into an renv project: no
# renv folder or .Rprofile is created, and the project opens and runs as before.
#
# Where to reinstall from: a dated copy of CRAN kept by Posit Package Manager.
# It never changes and keeps ready-made Windows versions of every
# package as it was on that date, so the same versions can be installed later
# without building anything. The script checks that every recorded version is
# in that copy and stops if one is not: then choose a later date.
#
# Run it only when the package versions change; run_all.R does not run it,
# because on another computer it would record that computer's versions.
# Usage (project folder as working directory): Rscript record_versions.R
# Package used: renv (1.3.1 used).

snapshot_date <- "2026-12-16"
snapshot_url  <- paste0("https://packagemanager.posit.co/cran/", snapshot_date)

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
lock$R$Repositories <- list(CRAN = snapshot_url)
locked <- names(lock$Packages)
ver <- function(p) lock$Packages[[p]]$Version

# ---- Check: every recorded version is in the dated copy of CRAN -------------
check_copy <- function(type) {
  ap <- available.packages(repos = snapshot_url, type = type)
  there <- ap[match(locked, ap[, "Package"]), "Version"]
  ok <- !is.na(there) & package_version(ifelse(is.na(there), "0", there), strict = FALSE) ==
    package_version(vapply(locked, ver, ""))
  if (!all(ok)) stop(sprintf("Not in the %s copy of CRAN (%s): %s. Choose a later snapshot_date.",
                             snapshot_date, type, paste(locked[!ok], collapse = ", ")), call. = FALSE)
  cat(sprintf("All %d recorded versions are in the %s copy of CRAN (%s).\n", length(locked), snapshot_date, type))
}
check_copy("win.binary")
check_copy("source")

invisible(renv::lockfile_write(lock, file = "renv.lock"))

# ---- Plain-text copy ---------------------------------------------------------
deps <- setdiff(sort(locked), project_pkgs)
install_cmd <- sprintf('install.packages(c(%s), repos = "%s")',
                       paste0('"', project_pkgs, '"', collapse = ", "), snapshot_url)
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
  sprintf("Every version above is in the copy of CRAN dated %s at Posit Package Manager: %s", snapshot_date, snapshot_url),
  "",
  "How to restore these versions:",
  sprintf("With R 4.6 and the project open in RStudio, run this in the console: %s", install_cmd),
  sprintf("It installs these exact versions, and the packages they depend on, as they were on CRAN on %s, ready-made for Windows, so nothing has to be built on Windows; renv.lock holds the same record for readers who use renv.", snapshot_date)
)
writeLines(txt, "documentation/software_versions.txt")

# ---- Check: every package the scripts load is in the record -----------------
missing <- setdiff(project_pkgs, locked)
cat(sprintf("\nrenv.lock: %d packages (%d loaded by the scripts, %d they depend on).\n",
            length(locked), length(project_pkgs), length(deps)))
cat("Loaded by the scripts but missing from the record:",
    if (length(missing)) paste(missing, collapse = ", ") else "none", "\n")
cat("Install command:", install_cmd, "\n")
