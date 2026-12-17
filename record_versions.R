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
# Where to reinstall from: regular CRAN (cloud.r-project.org), which on the day
# of recording serves exactly these versions, as ready-made Windows files that
# Windows' Smart App Control allowed on the author's laptop (tested 2026-12-17).
# CRAN keeps only the newest version of each package, so the script also checks
# a backup: a dated copy of CRAN kept by Posit Package Manager, which never
# changes. Its Windows files are different builds, and Smart App Control blocked
# two of them on the author's laptop (fresh-copy test, 2026-12-17). The script
# stops if a recorded version is missing from the backup, and warns if CRAN no
# longer serves it.
#
# Run it only when the package versions change; run_all.R does not run it,
# because on another computer it would record that computer's versions.
# Usage (project folder as working directory): Rscript record_versions.R
# Package used: renv (1.3.1 used).

snapshot_date <- "2026-12-16"
snapshot_url  <- paste0("https://packagemanager.posit.co/cran/", snapshot_date)
cran_url      <- "https://cloud.r-project.org"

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
lock$R$Repositories <- list(CRAN = cran_url)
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

# ---- Check: regular CRAN still serves every recorded version -----------------
ap_cran <- available.packages(repos = cran_url, type = "win.binary")
now <- ap_cran[match(locked, ap_cran[, "Package"]), "Version"]
same_now <- !is.na(now) & package_version(ifelse(is.na(now), "0", now), strict = FALSE) ==
  package_version(vapply(locked, ver, ""))
if (all(same_now)) cat(sprintf("Regular CRAN serves all %d recorded versions today.\n", length(locked))) else
  warning("Regular CRAN now serves other versions of: ", paste(locked[!same_now], collapse = ", "), call. = FALSE)

invisible(renv::lockfile_write(lock, file = "renv.lock"))

# ---- Plain-text copy ---------------------------------------------------------
deps <- setdiff(sort(locked), project_pkgs)
install_cmd <- sprintf('install.packages(c(%s), repos = "%s")',
                       paste0('"', project_pkgs, '"', collapse = ", "), cran_url)
backup_cmd <- sprintf('install.packages(c(%s), repos = "%s")',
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
  sprintf("On %s, regular CRAN (%s) %s. Every version above is also in the copy of CRAN dated %s at Posit Package Manager: %s", format(Sys.Date()), cran_url, if (all(same_now)) "served every version above as ready-made Windows files" else paste("served other versions of", paste(locked[!same_now], collapse = ", ")), snapshot_date, snapshot_url),
  "",
  "How to restore these versions:",
  sprintf("With R 4.6 and the project open in RStudio, run this in the console: %s", install_cmd),
  "It installs these versions, and the packages they depend on, for as long as CRAN still serves them (CRAN keeps only the newest version of each package); renv.lock holds the same record for readers who use renv.",
  sprintf("Backup, if CRAN has newer versions by then: %s. It installs exactly these versions, but as different Windows builds, and Windows' Smart App Control blocked two of those builds on the author's laptop (2026-12-17).", backup_cmd)
)
writeLines(txt, "documentation/software_versions.txt")

# ---- Check: every package the scripts load is in the record -----------------
missing <- setdiff(project_pkgs, locked)
cat(sprintf("\nrenv.lock: %d packages (%d loaded by the scripts, %d they depend on).\n",
            length(locked), length(project_pkgs), length(deps)))
cat("Loaded by the scripts but missing from the record:",
    if (length(missing)) paste(missing, collapse = ", ") else "none", "\n")
cat("Install command:", install_cmd, "\n")
