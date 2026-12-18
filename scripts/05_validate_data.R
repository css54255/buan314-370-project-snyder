# 05_validate_data.R
# Tests that guard the data (Prompt 5.5). It only checks: it changes nothing
# and writes no file.
#
# The rules are read from the project's own documents, not typed in here:
#   - allowed values and ranges from documentation/codebook.md
#   - row counts and group counts from documentation/wrangling_log.md
#   - raw file checksums from documentation/data_provenance.md
# If a rule in the codebook is worded in a way this script cannot read, the
# script stops and says so, rather than skipping the rule.
#
# Every test runs. The script prints PASS or FAIL beside each one, then stops
# with an error if any test failed.
#
# Usage (project folder as working directory):
#   Rscript scripts/05_validate_data.R               tests data/processed/drives.csv
#   Rscript scripts/05_validate_data.R other.csv     tests another copy of the file
# Package used: digest (already installed).

args <- commandArgs(trailingOnly = TRUE)
data_path <- if (length(args)) args[1] else "data/processed/drives.csv"
drives <- read.csv(data_path, stringsAsFactors = FALSE)
to_num <- function(s) as.numeric(gsub(",", "", s))
num <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

results <- data.frame(test = character(), result = character(), detail = character(), stringsAsFactors = FALSE)
record <- function(test, passed, detail = "") {
  results[nrow(results) + 1, ] <<- list(test, if (isTRUE(passed)) "PASS" else "FAIL", detail)
}
# Rows that break a rule, as "n rows (first: game_id drive_number)"
broken <- function(bad) {
  bad <- which(!(bad %in% FALSE))
  if (!length(bad)) return("")
  sprintf("%s %s break it (first: %s drive %s)", num(length(bad)), if (length(bad) == 1) "row" else "rows", drives$game_id[bad[1]], drives$drive_number[bad[1]])
}

# ---- Read the documents -----------------------------------------------------
table_rows <- function(path, pattern) {
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  lines <- lines[grepl(pattern, lines)]
  lapply(strsplit(sub("^\\| ", "", sub(" \\|$", "", lines)), " | ", fixed = TRUE), trimws)
}

# Codebook: one row per variable
cb <- table_rows("documentation/codebook.md", "^\\| `")
codebook <- data.frame(name = gsub("`", "", vapply(cb, `[`, "", 1)), type = vapply(cb, `[`, "", 3),
                       allowed = vapply(cb, `[`, "", 5), stringsAsFactors = FALSE)
# Removes the source in brackets at the end, e.g. "1 to 99 (Rules: ...)" -> "1 to 99"
strip_source <- function(s) {
  if (!grepl("\\)$", s)) return(s)
  depth <- 0
  for (i in nchar(s):1) {
    ch <- substr(s, i, i)
    if (ch == ")") depth <- depth + 1
    if (ch == "(") depth <- depth - 1
    if (depth == 0) return(trimws(substr(s, 1, i - 1)))
  }
  s
}
codebook$rule <- vapply(codebook$allowed, strip_source, "")

# Wrangling log: one row per step. Only the cleaning steps (script 03) are tested here;
# later steps prepare data for the interactive report and do not change drives.csv.
wl <- table_rows("documentation/wrangling_log.md", "^\\| [0-9]+ \\|")
wl <- wl[vapply(wl, function(r) any(grepl("scripts/03_clean_data.R", r, fixed = TRUE)), TRUE)]
if (!length(wl)) stop("No cleaning steps found in documentation/wrangling_log.md")
wlog <- data.frame(step = as.integer(vapply(wl, `[`, "", 1)), changed = vapply(wl, `[`, "", 2),
                   before = to_num(vapply(wl, `[`, "", 4)),
                   after = to_num(sub(" .*", "", vapply(wl, `[`, "", 5))),
                   unit = sub(".* ", "", vapply(wl, `[`, "", 5)), stringsAsFactors = FALSE)

# Provenance: SHA-256 of each raw file
prov <- readLines("documentation/data_provenance.md", warn = FALSE, encoding = "UTF-8")
prov <- prov[grepl("^\\| (play_by_play_[0-9]{4}\\.rds|dictionary_pbp\\.html) \\|", prov)]
recorded_sha <- setNames(regmatches(prov, regexpr("[0-9a-f]{64}", prov)), sub("^\\| ([^ ]+) \\|.*", "\\1", prov))

# ---- Raw files (read only) --------------------------------------------------
raw_files <- file.path("data/raw", paste0("play_by_play_", 2021:2025, ".rds"))
raw <- do.call(rbind, lapply(raw_files, function(f) as.data.frame(readRDS(f))))
teams <- sort(unique(c(raw$home_team, raw$away_team)))

# ===== TESTS =================================================================

# 1. Identifier
dups <- sum(duplicated(drives[c("game_id", "drive_number")]))
record("Identifier (game_id + drive_number) is unique", dups == 0, sprintf("%s repeated", num(dups)))

# 2. Row count
final_rows <- wlog$after[wlog$step == max(wlog$step)]
record(sprintf("Row count equals the wrangling log's final count (%s)", num(final_rows)), nrow(drives) == final_rows,
       sprintf("file has %s rows", num(nrow(drives))))

# 3. Same variables as the codebook, in the same order
record("Columns match the codebook rows", identical(names(drives), codebook$name),
       sprintf("%d columns, %d codebook rows", ncol(drives), nrow(codebook)))

# 4. No missing values
miss <- colSums(is.na(drives) | drives == "", na.rm = TRUE)
record("No missing values", all(miss == 0),
       if (any(miss > 0)) paste(sprintf("%s: %s", names(miss)[miss > 0], miss[miss > 0]), collapse = "; ") else "0 missing")

# 5. Every variable against its codebook rule
cannot_read <- function(v, clause) stop(sprintf("Cannot read the codebook rule for `%s`: \"%s\". Nothing was skipped; fix the wording or the script.", v, clause), call. = FALSE)
for (i in seq_len(nrow(codebook))) {
  v <- codebook$name[i]
  if (!v %in% names(drives)) next
  x <- drives[[v]]
  clauses <- trimws(strsplit(codebook$rule[i], "; ", fixed = TRUE)[[1]])
  numeric_type <- codebook$type[i] %in% c("Whole number", "Number", "Yes/no")
  ok <- rep(FALSE, length(x))        # allowed by at least one value clause
  extra <- rep(TRUE, length(x))      # all conditions also met
  any_value_clause <- FALSE
  if (numeric_type) {
    if (codebook$type[i] == "Whole number") extra <- extra & !is.na(x) & x == round(x)
    for (cl in clauses) {
      if (grepl("^-?[0-9,.]+ to -?[0-9,.]+$", cl)) {
        r <- to_num(strsplit(cl, " to ")[[1]]); ok <- ok | (x >= r[1] & x <= r[2]); any_value_clause <- TRUE
      } else if (grepl("^[0-9]+ or more$", cl)) {
        ok <- ok | x >= to_num(sub(" or more", "", cl)); any_value_clause <- TRUE
      } else if (grepl("^([0-9]+ = [^,]+)(, [0-9]+ = [^,]+)*$", cl)) {
        vals <- to_num(regmatches(cl, gregexpr("[0-9]+(?= =)", cl, perl = TRUE))[[1]])
        ok <- ok | x %in% vals; any_value_clause <- TRUE
      } else if (grepl("^[0-9]+(, [0-9]+)+$", cl)) {
        ok <- ok | x %in% to_num(strsplit(cl, ", ")[[1]]); any_value_clause <- TRUE
      } else if (cl == "Any whole number") {
        ok <- ok | (!is.na(x) & x == round(x)); any_value_clause <- TRUE
      } else if (grepl("^Multiples of [0-9.]+$", cl)) {
        m <- to_num(sub("Multiples of ", "", cl)); ok <- ok | (!is.na(x) & abs(x / m - round(x / m)) < 1e-9); any_value_clause <- TRUE
      } else if (grepl("^in overtime [0-9,]+ to [0-9,]+$", cl)) {
        r <- to_num(strsplit(sub("in overtime ", "", cl), " to ")[[1]])
        ot <- drives$quarter == 5
        extra <- extra & (!ot | (x >= r[1] & x <= r[2]))
      } else if (grepl("^1 only with [0-9]+ to [0-9]+ points$", cl)) {
        r <- to_num(strsplit(sub("^1 only with (.*) points$", "\\1", cl), " to ")[[1]])
        extra <- extra & (x != 1 | (drives$points >= r[1] & drives$points <= r[2]))
      } else if (cl == "1 exactly when points are above 0") {
        extra <- extra & ((x == 1) == (drives$points > 0))
      } else if (grepl("^never 1 together with `[a-z_]+`$", cl)) {
        other <- sub("^never 1 together with `([a-z_]+)`$", "\\1", cl)
        extra <- extra & !(x == 1 & drives[[other]] == 1)
      } else if (grepl("^positive means ", cl)) {
        # explains the sign; nothing to test
      } else cannot_read(v, cl)
    }
  } else {
    for (cl in clauses) {
      if (grepl("^The 32 team abbreviations", cl)) {
        if (length(teams) != 32) stop("The raw files do not have 32 teams.")
        ok <- ok | x %in% teams; any_value_clause <- TRUE
      } else if (grepl("^never the same as `[a-z_]+`$", cl)) {
        extra <- extra & x != drives[[sub("^never the same as `([a-z_]+)`$", "\\1", cl)]]
      } else if (grepl("^Season_week_away team_home team", cl)) {
        parts <- strsplit(x, "_", fixed = TRUE)
        good <- vapply(parts, length, 1) == 4
        p <- function(k) vapply(parts, function(z) if (length(z) == 4) z[k] else NA_character_, "")
        ok <- ok | (good & p(1) == drives$season & as.integer(p(2)) == drives$week & p(3) %in% teams & p(4) %in% teams &
                    (drives$offense == p(3) | drives$offense == p(4)))
        any_value_clause <- TRUE
      } else if (!grepl(" ", cl) || codebook$type[i] == "Ordered category") {
        ok <- ok | x == cl; any_value_clause <- TRUE     # one allowed category
      } else cannot_read(v, cl)
    }
  }
  if (!any_value_clause) cannot_read(v, codebook$rule[i])
  bad <- !(ok & extra)
  record(sprintf("`%s` follows its codebook rule: %s", v, codebook$rule[i]), !any(bad %in% TRUE | is.na(bad)), broken(bad | is.na(bad)))
}

# 6. Group counts in the wrangling log
group_count <- function(step, label) to_num(sub(sprintf(".*%s[^(]*\\(([0-9,]+) drives\\).*", label), "\\1", wlog$changed[wlog$step == step]))
expected <- c(takeaway = group_count(9, "takeaway group"),
              turnover_on_downs = group_count(10, "turnover_on_downs"),
              other = group_count(10, "other"))
found <- vapply(names(expected), function(g) sum(drives$start_type == g), 1)
record(sprintf("Start groups match the wrangling log (%s)", paste(num(expected), collapse = " / ")),
       !anyNA(expected) && all(found == expected), sprintf("file has %s", paste(num(found), collapse = " / ")))

# 7. Row accounting in the wrangling log
raw_rows <- nrow(raw)
step1_parts <- to_num(strsplit(sub(".*\\(([0-9,+ ]+) rows\\).*", "\\1", wlog$changed[wlog$step == 1]), " + ", fixed = TRUE)[[1]])
chain_ok <- all(wlog$before[-1] == wlog$after[-nrow(wlog)])
plays <- wlog[wlog$unit == "plays", ]; drv <- wlog[wlog$unit == "drives", ]
removed_plays  <- sum(plays$before - plays$after)
removed_drives <- sum(drv$before[-1] - drv$after[-1])     # the first drives row is step 6, which combines
detail <- sprintf("raw %s - %s plays removed = %s plays, combined into %s drives - %s drives removed = %s; file has %s",
                  num(raw_rows), num(removed_plays), num(raw_rows - removed_plays), num(drv$after[1]),
                  num(removed_drives), num(drv$after[1] - removed_drives), num(nrow(drives)))
record("Row accounting in the wrangling log adds up",
       chain_ok && sum(step1_parts) == raw_rows && wlog$before[1] == raw_rows &&
         raw_rows - removed_plays == drv$before[1] && drv$after[1] - removed_drives == nrow(drives),
       detail)

# 8. No names, player IDs or play descriptions
withheld <- grep(paste0("player_(name|id)$|jersey_number$|",
                        "^(desc|name|id|passer|rusher|receiver|fantasy|passer_id|rusher_id|",
                        "receiver_id|fantasy_id|home_coach|away_coach)$"), names(raw), value = TRUE)
private <- unique(unlist(lapply(raw[setdiff(withheld, grep("jersey", withheld, value = TRUE))], unique)))
private <- private[!is.na(private) & private != ""]
text_values <- unique(unlist(lapply(drives[vapply(drives, is.character, TRUE)], unique)))
hits <- intersect(text_values, private)
record(sprintf("No value matches a name, player ID or play description (%s checked)", num(length(private))),
       length(hits) == 0, sprintf("%d matches", length(hits)))

# 9. Raw files unchanged since download
files <- names(recorded_sha)
now_sha <- vapply(file.path("data/raw", files), function(f) digest::digest(file = f, algo = "sha256"), "")
record(sprintf("Raw files match the checksums in the provenance record (%d files)", length(files)),
       length(files) == 6 && all(now_sha == recorded_sha),
       if (all(now_sha == recorded_sha)) "all match" else paste("different:", paste(files[now_sha != recorded_sha], collapse = ", ")))

# ===== REPORT ================================================================
cat(sprintf("Validation of %s (%s rows, %d columns)\n\n", data_path, num(nrow(drives)), ncol(drives)))
for (i in seq_len(nrow(results))) {
  cat(sprintf("[%s] %2d. %s\n", results$result[i], i, results$test[i]))
  if (nzchar(results$detail[i])) cat(sprintf("          %s\n", results$detail[i]))
}
failed <- sum(results$result == "FAIL")
cat(sprintf("\n%d tests: %d passed, %d failed\n", nrow(results), nrow(results) - failed, failed))
if (failed > 0) stop(sprintf("%d test(s) failed: %s", failed, paste(which(results$result == "FAIL"), collapse = ", ")), call. = FALSE)
