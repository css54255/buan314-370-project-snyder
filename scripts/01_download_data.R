# 01_download_data.R
# Downloads the nflverse play-by-play files (2021-2025 seasons) and the
# play-by-play data dictionary into data/raw, then writes the download facts
# (addresses, date and time, size, checksum, rows, columns) into
# documentation/data_provenance.md.
#
# Source:  https://github.com/nflverse/nflverse-data/releases/tag/pbp
# License: CC-BY-4.0 (credit nflverse)
# Run with the project folder as the working directory.
#
# Rules this script follows:
# - It never edits or replaces a file that is already in data/raw.
# - A data file already in data/raw is checked against the checksum the
#   publisher lists on GitHub. If they match, it is not downloaded again.
#   If they differ, the script leaves the file alone and warns you.
# - The download facts in data_provenance.md are written only when a file is
#   downloaded (or the record does not exist yet), so they keep describing the
#   files as they were when downloaded.
# - No passwords or keys are used. (GitHub's public address needs none.)
# Packages used: jsonlite, digest (both already installed).

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
options(timeout = 600)

landing_page <- "https://github.com/nflverse/nflverse-data/releases/tag/pbp"
release_api  <- "https://api.github.com/repos/nflverse/nflverse-data/releases/tags/pbp"
dict_url     <- "https://nflreadr.nflverse.com/articles/dictionary_pbp.html"
seasons      <- 2021:2025
data_files   <- paste0("play_by_play_", seasons, ".rds")

sha256_of <- function(path) digest::digest(file = path, algo = "sha256")

# Downloads to a temporary name first, so a failed download is never kept
download_new <- function(url, dest) {
  part <- paste0(dest, ".part")
  status <- download.file(url, part, mode = "wb", quiet = TRUE)
  if (status != 0) stop("Download failed: ", url)
  file.rename(part, dest)
}

# ---- 1. What the publisher lists for each file ----------------------------
release <- tryCatch(jsonlite::fromJSON(release_api), error = function(e) NULL)
if (is.null(release)) {
  warning("Could not reach the GitHub release listing; publisher checksums not checked.")
  assets <- data.frame(name = data_files,
                       browser_download_url = paste0(
                         "https://github.com/nflverse/nflverse-data/releases/download/pbp/",
                         data_files),
                       size = NA, updated_at = NA, digest = NA)
} else {
  assets <- release$assets[release$assets$name %in% data_files,
                           c("name", "browser_download_url", "size", "updated_at", "digest")]
}
assets <- assets[match(data_files, assets$name), ]
assets$publisher_sha256 <- sub("^sha256:", "", assets$digest)

# ---- 2. Download data files that are missing ------------------------------
action <- character(length(data_files))
for (i in seq_along(data_files)) {
  dest <- file.path("data/raw", data_files[i])
  if (file.exists(dest)) {
    action[i] <- "already present, not downloaded again"
  } else {
    download_new(assets$browser_download_url[i], dest)
    action[i] <- "downloaded"
  }
}

# ---- 3. Download the data dictionary if missing ---------------------------
dict_dest <- file.path("data/raw", basename(dict_url))
if (file.exists(dict_dest)) {
  dict_action <- "already present, not downloaded again"
} else {
  download_new(dict_url, dict_dest)
  dict_action <- "downloaded"
}

# ---- 4. File facts --------------------------------------------------------
facts <- data.frame(
  file     = c(data_files, basename(dict_url)),
  address  = c(assets$browser_download_url, dict_url),
  action   = c(action, dict_action),
  stringsAsFactors = FALSE
)
paths <- file.path("data/raw", facts$file)
facts$saved_at <- format(file.mtime(paths), "%Y-%m-%d %H:%M:%S %Z")
facts$bytes    <- file.size(paths)
facts$sha256   <- vapply(paths, sha256_of, character(1), USE.NAMES = FALSE)
facts$publisher_sha256 <- c(assets$publisher_sha256, NA)
facts$match <- ifelse(is.na(facts$publisher_sha256), "not listed by publisher",
                      ifelse(facts$sha256 == facts$publisher_sha256, "yes", "NO"))

rows_cols <- t(vapply(paths[seq_along(data_files)], function(p) {
  d <- readRDS(p)
  c(nrow(d), ncol(d))
}, numeric(2), USE.NAMES = FALSE))
facts$rows    <- c(rows_cols[, 1], NA)
facts$columns <- c(rows_cols[, 2], NA)

if (any(facts$match == "NO")) {
  warning("A file in data/raw differs from the publisher's current file: ",
          paste(facts$file[facts$match == "NO"], collapse = ", "),
          ". It was left unchanged. Ask before replacing it.")
}

# ---- 5. Write the download facts into the provenance record ---------------
# The record describes the files at the time they were downloaded. If nothing
# was downloaded in this run, it is left as it is (the check above still warns
# in the console), so re-running the project does not rewrite it.
downloaded_any <- any(facts$action == "downloaded")
prov_exists <- file.exists("documentation/data_provenance.md") &&
  any(grepl("^<!-- BEGIN download facts", readLines("documentation/data_provenance.md", warn = FALSE)))
if (downloaded_any || !prov_exists) {
# Only the section between the two markers is replaced, so anything else in
# the provenance file (filled in by hand later) is kept.
fmt_num <- function(x) ifelse(is.na(x), "", format(x, big.mark = ",", scientific = FALSE, trim = TRUE))
rows_md <- sprintf("| %s | %s | %s | %s | %s | `%s` | %s | %s | %s |",
                   facts$file, facts$address, facts$saved_at, fmt_num(facts$bytes),
                   facts$action, facts$sha256, facts$match,
                   fmt_num(facts$rows), fmt_num(facts$columns))
total_md <- sprintf("| **All five data files** | | | %s | | | | %s | |",
                    fmt_num(sum(facts$bytes[seq_along(data_files)])),
                    fmt_num(sum(facts$rows, na.rm = TRUE)))
publisher_dates <- paste(sprintf("%s: %s", assets$name, assets$updated_at), collapse = "; ")

section <- c(
  "<!-- BEGIN download facts (written by scripts/01_download_data.R; do not edit by hand) -->",
  "## Download facts",
  "",
  sprintf("Written by `scripts/01_download_data.R` on %s.", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  "",
  sprintf("- Landing page: %s", landing_page),
  sprintf("- Publisher's file list (with checksums), read by the script: %s", release_api),
  sprintf("- Data dictionary page: %s", dict_url),
  sprintf("- Publisher's \"updated\" time for each data file (UTC): %s", publisher_dates),
  "- How obtained: scripted download with `download.file()`; no sign-in or click-through needed.",
  "- \"Saved in data/raw\" is the file's time stamp on this computer, which is when it was downloaded.",
  "- Checksum: SHA-256. \"Matches publisher\" compares it with the SHA-256 that GitHub lists for the file.",
  "- Rows and columns are as downloaded, read with `readRDS()`. The dictionary is a web page, so it has none.",
  "",
  "| File | Address | Saved in data/raw | Size (bytes) | This run | SHA-256 | Matches publisher | Rows | Columns |",
  "|---|---|---|---|---|---|---|---|---|",
  rows_md,
  total_md,
  "<!-- END download facts -->"
)

prov_path <- "documentation/data_provenance.md"
prov <- if (file.exists(prov_path)) readLines(prov_path, warn = FALSE) else "# Data provenance"
start <- grep("^<!-- BEGIN download facts", prov)
end   <- grep("^<!-- END download facts", prov)
if (length(start) == 1 && length(end) == 1) {
  prov <- c(prov[seq_len(start - 1)], section, prov[-seq_len(end)])
} else {
  prov <- c(prov, "", section)
}
writeLines(prov, prov_path)
cat("Download facts written to documentation/data_provenance.md\n")
} else {
  cat("Nothing was downloaded, so documentation/data_provenance.md was left unchanged.\n")
}

print(facts[, c("file", "action", "bytes", "match", "rows", "columns")], row.names = FALSE)
