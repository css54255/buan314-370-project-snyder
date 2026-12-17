# compare_publisher_update.R
# Compares the raw files used in this project (data/raw) with newer versions
# that the publisher (nflverse) released later. Written on 2026-12-17, when
# nflverse replaced all five play-by-play files.
#
# It only reads. It never changes data/raw. The newer files must be in a folder
# OUTSIDE the project (they contain player names), given as the argument.
# It writes counts and column names only, never values, so no player names or
# IDs reach the output:
#   output/tables/publisher_update_summary.csv   one row per season: rows,
#                                                 columns, versions, changes
#   output/tables/publisher_update_columns.csv   one row per season and changed
#                                                 column: how many values changed
#
# run_all.R does not run it: it needs both versions of the files, and nflverse
# keeps only the newest.
# Usage (project folder as working directory):
#   Rscript compare_publisher_update.R <folder with the newer .rds files>
# Package used: none (base R).

new_dir <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(new_dir) || !dir.exists(new_dir)) stop("Give the folder that holds the newer files.")
if (startsWith(normalizePath(new_dir, winslash = "/"), normalizePath(getwd(), winslash = "/"))) {
  stop("The newer files must be outside the project folder (they contain player names).")
}

# Columns the cleaning script names (a word in scripts/03_clean_data.R)
cleaning_code <- paste(readLines("scripts/03_clean_data.R", warn = FALSE), collapse = " ")
used_in_cleaning <- function(v) grepl(paste0("\\b", v, "\\b"), cleaning_code, perl = TRUE)

summary_rows <- list(); column_rows <- list()
for (y in 2021:2025) {
  f <- sprintf("play_by_play_%d.rds", y)
  o_raw <- readRDS(file.path("data/raw", f)); n_raw <- readRDS(file.path(new_dir, f))
  o <- as.data.frame(o_raw); n <- as.data.frame(n_raw)
  key_o <- paste(o$game_id, o$play_id); key_n <- paste(n$game_id, n$play_id)
  n <- n[match(key_o, key_n), ]                       # same play on the same row
  common <- intersect(names(o), names(n))
  changed <- lapply(common, function(v) {
    a <- o[[v]]; b <- n[[v]]
    na_changed <- sum(xor(is.na(a), is.na(b)))
    both <- !is.na(a) & !is.na(b)
    if (is.numeric(a) && is.numeric(b)) {
      k <- both & a != b
      largest <- if (any(k)) max(abs(a[k] - b[k])) else NA
    } else {
      k <- both & as.character(a) != as.character(b); largest <- NA
    }
    if (sum(k) + na_changed == 0) return(NULL)
    data.frame(season = y, column = v, values_changed = sum(k), missing_status_changed = na_changed,
               largest_numeric_change = largest, used_by_cleaning_script = used_in_cleaning(v))
  })
  changed <- do.call(rbind, changed)
  column_rows[[length(column_rows) + 1]] <- changed
  summary_rows[[length(summary_rows) + 1]] <- data.frame(
    season = y, rows_ours = nrow(o_raw), rows_newer = nrow(n_raw),
    columns_ours = ncol(o_raw), columns_newer = ncol(n_raw),
    same_column_names = identical(names(o_raw), names(n_raw)),
    plays_only_in_ours = sum(!key_o %in% key_n), plays_only_in_newer = sum(!key_n %in% key_o),
    nflfastR_version_ours = attr(o_raw, "nflfastR_version"), nflfastR_version_newer = attr(n_raw, "nflfastR_version"),
    built_ours = attr(o_raw, "nflverse_timestamp"), built_newer = attr(n_raw, "nflverse_timestamp"),
    columns_with_changes = if (is.null(changed)) 0 else nrow(changed),
    changed_columns_used_by_cleaning = if (is.null(changed)) 0 else sum(changed$used_by_cleaning_script))
}
summary_tab <- do.call(rbind, summary_rows)
column_tab  <- do.call(rbind, column_rows)

write.csv(summary_tab, "output/tables/publisher_update_summary.csv", row.names = FALSE)
write.csv(column_tab, "output/tables/publisher_update_columns.csv", row.names = FALSE, na = "")

print(summary_tab[, c("season", "rows_ours", "rows_newer", "columns_ours", "columns_newer", "plays_only_in_ours",
                      "plays_only_in_newer", "columns_with_changes", "changed_columns_used_by_cleaning")], row.names = FALSE)
cat("\nChanged columns (all seasons):\n")
agg <- aggregate(cbind(values_changed, missing_status_changed) ~ column + used_by_cleaning_script, column_tab, sum)
big <- tapply(column_tab$largest_numeric_change, column_tab$column, function(x) if (all(is.na(x))) NA else max(x, na.rm = TRUE))
agg$largest_numeric_change <- big[agg$column]
print(agg[order(-agg$values_changed - agg$missing_status_changed), ], row.names = FALSE)
cat("\nSaved output/tables/publisher_update_summary.csv and output/tables/publisher_update_columns.csv\n")
