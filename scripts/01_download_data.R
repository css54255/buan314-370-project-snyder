# Download nflverse play-by-play data, 2021-2025 seasons
# Source:  https://github.com/nflverse/nflverse-data/releases/tag/pbp
# License: CC-BY-4.0 (credit nflverse)
# Run with the project folder as the working directory.
# Files that are already in data/raw are not downloaded again.

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
options(timeout = 600)

base_url <- "https://github.com/nflverse/nflverse-data/releases/download/pbp/"

for (yr in 2021:2025) {
  file <- paste0("play_by_play_", yr, ".rds")
  dest <- file.path("data/raw", file)
  if (!file.exists(dest)) {
    # Download to a temporary name so a failed download is never kept
    part <- paste0(dest, ".part")
    status <- download.file(paste0(base_url, file), part, mode = "wb")
    if (status != 0) stop("Download failed: ", file)
    file.rename(part, dest)
  }
}
