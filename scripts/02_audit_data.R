# 02_audit_data.R
# Audits the raw nflverse play-by-play files (2021-2025 seasons) and writes the
# result to documentation/data_audit.md.
#
# REPORT ONLY. This script reads data/raw and writes one report. It fixes
# nothing, drops nothing and saves no data file. The five season files are
# stacked in memory only.
#
# Privacy: data_audit.md goes on GitHub. For columns holding names of people,
# player IDs, jersey numbers or play descriptions, the report gives only type,
# share missing and number of distinct values. The script stops if an example
# table asks for one of those columns, and it checks the finished report for
# player IDs and names before saving it.
#
# Run with the project folder as the working directory.
# Package used: jsonlite (already installed).

seasons  <- 2021:2025
files    <- file.path("data/raw", paste0("play_by_play_", seasons, ".rds"))
out_path <- "documentation/data_audit.md"
expected_rows <- 247284

# ---- 1. Read and stack the files in memory ---------------------------------
parts <- lapply(files, function(f) as.data.frame(readRDS(f)))
same_columns <- all(vapply(parts, function(p) identical(names(p), names(parts[[1]])), logical(1)))
if (!same_columns) stop("The five files do not have the same columns in the same order.")
d <- do.call(rbind, parts)
rm(parts)
if (nrow(d) != expected_rows) stop("Expected ", expected_rows, " rows, found ", nrow(d))

# ---- 2. Read the publisher's data dictionary (a table inside the web page) --
html <- paste(readLines("data/raw/dictionary_pbp.html", warn = FALSE, encoding = "UTF-8"),
              collapse = "\n")
json <- sub('.*<script type="application/json" data-for="htmlwidget-[^"]*">', "", html)
json <- sub("</script>.*", "", json)
dict <- as.data.frame(t(jsonlite::fromJSON(json)$x$data), stringsAsFactors = FALSE)
names(dict) <- c("column", "definition", "type")
for (p in list(c("&gt;", ">"), c("&lt;", "<"), c("&amp;", "&"))) {
  dict$definition <- gsub(p[1], p[2], dict$definition, fixed = TRUE)
}
def <- function(col) dict$definition[match(col, dict$column)]

# ---- 3. Columns whose contents are never shown ------------------------------
withheld <- grep(paste0("player_(name|id)$|player_[12]_player_(name|id)$|jersey_number$|",
                        "^(desc|name|id|passer|rusher|receiver|fantasy|passer_id|rusher_id|",
                        "receiver_id|fantasy_id|home_coach|away_coach)$"),
                 names(d), value = TRUE)

# ---- 4. Helpers -------------------------------------------------------------
n_true <- function(x) sum(x, na.rm = TRUE)
num    <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
pct    <- function(x) {
  p <- 100 * mean(is.na(x))
  if (p == 0) "0%" else if (p < 0.1) "<0.1%" else if (p > 99.9 && p < 100) ">99.9%" else sprintf("%.1f%%", p)
}
sig <- function(x) format(signif(x, 4), big.mark = ",", scientific = FALSE, trim = TRUE, drop0trailing = TRUE)

# Makes a value safe for a Markdown table, and makes blanks and stray spaces visible
show_value <- function(x) {
  x <- as.character(x)
  y <- gsub("|", "/", x, fixed = TRUE)
  y <- ifelse(!is.na(x) & x != trimws(x), paste0('"', y, '"'), y)
  y[!is.na(x) & x == ""] <- "(blank text)"
  y[is.na(x)] <- "(missing)"
  y
}

md_table <- function(df) {
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", strrep("---|", ncol(df))),
    apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}

# Three example rows: game_id, play_id and only the columns involved
examples <- function(rows, cols, n = 3) {
  bad <- intersect(cols, withheld)
  if (length(bad)) stop("Withheld column requested for examples: ", paste(bad, collapse = ", "))
  rows <- if (is.logical(rows)) which(rows) else rows
  e <- d[head(rows, n), unique(c("game_id", "play_id", cols)), drop = FALSE]
  e[] <- lapply(e, function(v) show_value(if (is.numeric(v)) round(v, 3) else v))
  md_table(e)
}

# "1 rows" becomes "1 row"
counted <- function(n, unit) paste(num(n), if (n == 1) sub("s$", "", unit) else unit)

# Collects the problems: a summary row plus a detail section with examples
problems <- list()
add <- function(group, title, count, unit = "rows", note = NULL, ex = NULL, columns) {
  problems[[length(problems) + 1]] <<- list(group = group, title = title, count = count,
                                            unit = unit, note = note, ex = ex, columns = columns)
}

# ---- 5. Profile every column ------------------------------------------------
profile_column <- function(col) {
  x <- d[[col]]
  v <- x[!is.na(x)]
  yes_no <- is.numeric(x) && length(v) > 0 && all(v %in% c(0, 1))
  type <- if (is.character(x)) "text" else if (is.integer(x)) "whole number" else "number"
  if (yes_no) type <- paste0(type, " (only 0 and/or 1)")
  stats <- rep("", 4)
  common <- ""
  if (col %in% withheld) {
    common <- "(withheld)"
  } else if (length(v) == 0) {
    common <- "(all missing)"
  } else {
    if (is.numeric(x)) stats <- sig(c(min(v), median(v), mean(v), max(v)))
    if (!is.numeric(x) || yes_no) {
      t <- sort(table(v), decreasing = TRUE)
      t <- head(t, 5)
      common <- paste(sprintf("%s (%s)", show_value(names(t)), num(as.integer(t))), collapse = "; ")
    }
  }
  data.frame(Column = paste0("`", col, "`"), Type = type, `Share missing` = pct(x),
             `Distinct values` = num(length(unique(v))), Minimum = stats[1], Median = stats[2],
             Mean = stats[3], Maximum = stats[4], `Most common values (counts)` = common,
             check.names = FALSE, stringsAsFactors = FALSE)
}
profile <- do.call(rbind, lapply(names(d), profile_column))

# ---- 6. Shortcuts used by the checks ----------------------------------------
game       <- d$game_id
first_row  <- !duplicated(game)                     # one row per game
drive_key  <- paste(d$game_id, d$fixed_drive)
snap_types <- c("pass", "run", "field_goal", "punt", "qb_kneel", "qb_spike")
is_snap    <- d$play_type %in% snap_types
n_games    <- function(rows) length(unique(game[which(rows)]))

# ---- 7. Duplicated identifiers ----------------------------------------------
g <- "Duplicated identifiers"
dup_id   <- duplicated(d[c("game_id", "play_id")])
dup_rows <- duplicated(d[setdiff(names(d), c("play_id", "order_sequence"))])
seq_key  <- paste(game, d$order_sequence)
dup_seq  <- seq_key %in% seq_key[duplicated(seq_key)]
if (any(dup_id)) add(g, "Repeated game_id + play_id", sum(dup_id), ex = examples(dup_id, character()),
                     columns = "game_id, play_id")
add(g, "`order_sequence` repeated within a game", sum(dup_seq), columns = "order_sequence",
    note = paste0("The count includes every row that shares its number with another row of the same game. ",
                  "`play_id` is still different on these rows, so the identifier is not affected."),
    ex = examples(which(dup_seq), c("order_sequence", "play_type", "play_type_nfl")))

# ---- 8. Impossible or implausible values ------------------------------------
g <- "Impossible or implausible values"
x <- d$away_timeouts_remaining < 0 | d$home_timeouts_remaining < 0 |
     d$posteam_timeouts_remaining < 0 | d$defteam_timeouts_remaining < 0
add(g, "Timeouts remaining below 0", n_true(x), columns = "away_timeouts_remaining, defteam_timeouts_remaining",
    note = sprintf("All in %s game(s).", n_games(x)),
    ex = examples(x, c("play_type", "away_timeouts_remaining", "defteam_timeouts_remaining")))

x <- d$kick_distance < 0
add(g, "Negative kick distance", n_true(x), columns = "kick_distance",
    note = "There is only one such row, so only one example can be shown.",
    ex = examples(x, c("play_type", "yardline_100", "kick_distance")))

x <- d$yards_gained > d$yardline_100
add(g, "More yards gained than yards left to the end zone", n_true(x), columns = "yards_gained, yardline_100",
    note = sprintf("%s of the %s are successful two-point tries.",
                   num(n_true(x & d$two_point_conv_result == "success")), num(n_true(x))),
    ex = examples(x, c("play_type", "yardline_100", "yards_gained", "two_point_attempt", "two_point_conv_result")))

x <- d$passing_yards != d$yards_gained
add(g, "Passing yards differ from yards gained", n_true(x), columns = "passing_yards, yards_gained",
    ex = examples(x, c("play_type", "yards_gained", "passing_yards", "fumble", "lateral_reception")))

clock_change <- ave(d$game_seconds_remaining, game, FUN = function(v) c(0, diff(v)))
x <- clock_change > 0 & d$qtr < 5
w <- which(x)
add(g, "Game clock goes up from one row to the next", n_true(x), columns = "game_seconds_remaining, time",
    note = "Overtime is left out because the clock restarts there. Shown with the row before and the row after it.",
    ex = examples(sort(c(w - 1, w, w + 1)), c("qtr", "time", "game_seconds_remaining", "play_type")))

x <- d$yac_wpa == -1
add(g, "`yac_wpa` exactly -1", n_true(x), columns = "yac_wpa",
    note = "This would mean one play's yards after the catch moved the chance of winning by a full 100 percentage points.",
    ex = examples(x, c("qtr", "time", "play_type", "wpa", "air_wpa", "yac_wpa")))

wpa_totals <- c("total_home_raw_air_wpa", "total_home_raw_yac_wpa", "total_home_pass_wpa", "total_home_rush_wpa",
                "total_home_comp_air_wpa", "total_home_comp_yac_wpa")
x <- rowSums(abs(d[wpa_totals]) > 1, na.rm = TRUE) > 0
add(g, "Running totals of win probability added beyond -1 to 1", n_true(x),
    columns = paste(wpa_totals, collapse = ", "),
    note = paste("Flagged for information: the dictionary calls these cumulative totals,",
                 "and a running total can pass 1. The matching away-team columns mirror these."),
    ex = examples(x, c("total_home_raw_air_wpa", "total_home_raw_yac_wpa", "total_home_pass_wpa")))

x <- d$roof == "closed" & !is.na(d$temp)
add(g, "Temperature given for a game under a closed roof", n_true(x), columns = "temp, roof",
    note = sprintf("%s game(s). The dictionary says `temp` is only for outdoor or open-roof games.", n_games(x)),
    ex = examples(x, c("stadium", "roof", "temp", "wind")))

# ---- 9. Columns that disagree with each other (drives and possession) -------
g <- "Columns that disagree with each other"
x <- d$drive != d$fixed_drive
add(g, "`drive` and `fixed_drive` give different drive numbers", n_true(x), columns = "drive, fixed_drive",
    note = sprintf("In %s games.", num(n_games(x))),
    ex = examples(x, c("drive", "fixed_drive", "posteam", "play_type")))

snap_teams <- tapply(d$posteam[is_snap], drive_key[is_snap], function(v) length(unique(v[!is.na(v)])))
two <- names(snap_teams)[snap_teams > 1]
lead_team <- d$posteam[is_snap][match(drive_key, drive_key[is_snap])]
x <- is_snap & drive_key %in% two & d$posteam != lead_team
add(g, "Drives (`fixed_drive`) with plays run by both teams", length(two), unit = "drives",
    columns = "fixed_drive, posteam",
    note = sprintf(paste("%s plays in these drives belong to a different team from the drive's first play;",
                         "%s of them are two-point tries. The examples are those plays."),
                   num(n_true(x)), num(n_true(x & d$two_point_attempt == 1))),
    ex = examples(x, c("fixed_drive", "fixed_drive_result", "posteam", "play_type", "two_point_attempt")))

all_drives <- unique(drive_key)
no_snap <- setdiff(all_drives, names(snap_teams))
x <- drive_key %in% no_snap & !duplicated(drive_key)
reg_first <- x & d$season_type == "REG"
results <- sort(table(d$fixed_drive_result[x]), decreasing = TRUE)
add(g, "Drives (`fixed_drive`) with no offensive play, punt or field goal try", length(no_snap), unit = "drives",
    columns = "fixed_drive, play_type",
    note = sprintf(paste("%s of these are regular season drives. Recorded results: %s.",
                         "The examples show the first row of each drive."),
                   num(n_true(reg_first)),
                   paste(sprintf("%s (%s)", names(results), num(as.integer(results))), collapse = "; ")),
    ex = examples(x, c("fixed_drive", "fixed_drive_result", "play_type", "qtr", "time")))

x <- d$drive_play_count == 0 & is_snap
add(g, "`drive_play_count` is 0 on a row that is a play", n_true(x), columns = "drive_play_count",
    note = sprintf("In total %s rows have a count of 0.", num(n_true(d$drive_play_count == 0))),
    ex = examples(x, c("drive", "fixed_drive", "play_type", "drive_play_count")))

x <- is.na(d$posteam) != is.na(d$posteam_type)
add(g, "Only one of `posteam` and `posteam_type` is filled in", n_true(x), columns = "posteam, posteam_type",
    note = if (n_true(x) < 3) sprintf("Only %s such rows exist.", n_true(x)),
    ex = examples(x, c("posteam", "posteam_type", "play_type", "play_type_nfl")))

# ---- 10. Categories spelled more than one way -------------------------------
g <- "Categories spelled more than one way"
text_cols <- setdiff(names(d)[vapply(d, is.character, logical(1))], withheld)
stray <- vapply(d[text_cols], function(v) n_true(v != trimws(v)), numeric(1))
blank <- vapply(d[text_cols], function(v) n_true(v == ""), numeric(1))
x <- d$surface != trimws(d$surface)
add(g, "`surface` has both \"grass\" and \"grass \" (with a space at the end)", n_true(x), columns = "surface",
    note = sprintf("%s games. The other spelling, \"grass\", is on %s rows. Text columns with stray spaces: %s.",
                   num(n_games(x)), num(n_true(d$surface == "grass")),
                   paste(names(stray)[stray > 0], collapse = ", ")),
    ex = examples(which(x & first_row), c("stadium", "surface")))
x <- d$surface == ""
add(g, "`surface` is blank text instead of missing", n_true(x), columns = "surface",
    note = sprintf("%s games. These rows do not count as missing in the profile. Text columns with blank text: %s.",
                   num(n_games(x)), paste(names(blank)[blank > 0], collapse = ", ")),
    ex = examples(which(x & first_row), c("stadium", "surface")))

x <- d$stadium != d$game_stadium
pairs <- unique(d[which(x), c("stadium", "game_stadium")])
add(g, "`stadium` and `game_stadium` name the stadium differently", n_true(x), columns = "stadium, game_stadium",
    note = sprintf(paste("%s games, %s different pairs of names. Some pairs are two names for one stadium;",
                         "others are different places (for example, a game played abroad)."),
                   num(n_games(x)), nrow(pairs)),
    ex = examples(which(x & !duplicated(d[c("stadium", "game_stadium")])), c("stadium_id", "stadium", "game_stadium")))

ids <- tapply(d$stadium[first_row], d$stadium_id[first_row], function(v) length(unique(v)))
multi <- names(ids)[ids > 1]
usual <- tapply(d$stadium[first_row], d$stadium_id[first_row], function(v) names(which.max(table(v))))
x <- d$stadium_id %in% multi & d$stadium != usual[d$stadium_id]
add(g, "One `stadium_id` used for more than one stadium", length(multi), unit = "stadium IDs",
    columns = "stadium_id, stadium",
    note = sprintf("%s rows in %s games carry an ID whose other games were at a different stadium.",
                   num(n_true(x)), num(n_games(x))),
    ex = examples(which(x & first_row), c("stadium_id", "stadium", "game_stadium", "location")))

# Same category once capitals, spaces and punctuation are ignored
key_of <- function(v) tolower(gsub("[^A-Za-z0-9]", "", v))
date_like <- c("start_time", "time_of_day", "end_clock_time", "drive_real_start_time")
variant_cols <- Filter(function(col) {
  u <- unique(d[[col]][!is.na(d[[col]])])
  any(duplicated(key_of(u)))
}, setdiff(text_cols, date_like))
# weather is free text; the words before "Temp:" describe the conditions
cond <- trimws(sub("Temp:.*", "", d$weather))
cond[!is.na(cond) & cond == ""] <- NA
cond_key <- key_of(cond)
common_spelling <- tapply(cond[!is.na(cond)], cond_key[!is.na(cond)], function(v) names(which.max(table(v))))
x <- !is.na(cond) & cond != common_spelling[cond_key]
new_spelling <- which(x & !duplicated(cond))
add(g, "`weather` writes the same conditions in different ways", n_true(x), columns = "weather",
    note = sprintf(paste("The column is free text. The count is rows whose conditions differ from a more common",
                         "spelling only in capitals, spaces or punctuation (%s games, %s extra spellings), such as",
                         "\"Mostly sunny\" and \"Mostly Sunny\". Other wordings, such as \"Indoors\" and \"N/A (Indoors)\",",
                         "are not counted. Each example is a different spelling. Columns where two whole values match once",
                         "capitals, spaces and punctuation are ignored: %s."),
                   num(n_games(x)), length(new_spelling), paste(variant_cols, collapse = ", ")),
    ex = examples(new_spelling, c("roof", "weather")))

# ---- 11. Dates outside the stated period ------------------------------------
game_date <- as.Date(d$game_date)
bad_date  <- is.na(game_date) | game_date < as.Date(paste0(d$season, "-09-01")) |
             game_date > as.Date(paste0(d$season + 1, "-02-28"))
start_day <- as.Date(sub(",.*", "", d$start_time), format = "%m/%d/%y")
bad_start <- is.na(start_day) | start_day != game_date
g <- "Dates outside the stated period"
if (any(bad_date))  add(g, "Game date outside its season", sum(bad_date), columns = "game_date, season",
                        ex = examples(bad_date, c("season", "game_date")))
if (any(bad_start)) add(g, "`start_time` falls on a different day from `game_date`", sum(bad_start),
                        columns = "start_time, game_date", note = sprintf("%s games.", n_games(bad_start)),
                        ex = examples(which(bad_start & first_row), c("game_date", "start_time")))

# ---- 12. Columns stored as the wrong type -----------------------------------
g <- "Columns stored as the wrong type"
date_cols  <- c("game_date", "start_time", "time_of_day", "end_clock_time", "drive_real_start_time")
clock_cols <- c("time", "drive_time_of_possession", "drive_game_clock_start", "drive_game_clock_end")
add(g, "Dates and times stored as text", length(date_cols), unit = "columns", columns = paste(date_cols, collapse = ", "),
    note = "`start_time` also writes the date differently (month/day/2-digit year) from the other columns.",
    ex = examples(complete.cases(d[date_cols]), date_cols))
add(g, "Clock times (minutes:seconds) stored as text", length(clock_cols), unit = "columns",
    columns = paste(clock_cols, collapse = ", "),
    note = "The game clock is also available as a number in `quarter_seconds_remaining`, `half_seconds_remaining` and `game_seconds_remaining`.",
    ex = examples(complete.cases(d[clock_cols]), clock_cols))
yes_no <- names(d)[vapply(d, function(v) is.numeric(v) && any(!is.na(v)) && all(v %in% c(0, 1, NA)), logical(1))]
add(g, "Yes/no columns stored as the numbers 0 and 1", length(yes_no), unit = "columns",
    columns = "marked \"only 0 and/or 1\" in the profile",
    note = "Only a problem if they should be labeled categories. Three of them are shown.",
    ex = examples(1:3 + 1, c("shotgun", "touchdown", "interception")))

# ---- 13. What the data dictionary does not explain --------------------------
g <- "Columns the data dictionary does not explain"
not_listed <- setdiff(names(d), dict$column)
no_text    <- dict$column[is.na(dict$definition) | trimws(dict$definition) == ""]
is_num     <- vapply(d, is.numeric, logical(1))
type_gap   <- names(d)[(dict$type[match(names(d), dict$column)] == "numeric") != is_num]

# Text columns with a short list of categories: are the categories in the definition?
cats <- Filter(function(col) {
  k <- length(unique(d[[col]][!is.na(d[[col]])]))
  k >= 2 && k <= 65
}, setdiff(text_cols, c("stadium", "game_stadium", "stadium_id")))
team_codes <- unique(d$home_team)
unexplained <- do.call(rbind, lapply(cats, function(col) {
  u <- unique(trimws(d[[col]][!is.na(d[[col]]) & d[[col]] != ""]))
  if (all(u %in% c(team_codes, "50"))) return(NULL)
  text <- tolower(gsub("[^A-Za-z0-9]", "", def(col)))
  miss <- u[!vapply(key_of(u), function(k) grepl(k, text, fixed = TRUE), logical(1))]
  if (!length(miss)) return(NULL)
  data.frame(Column = paste0("`", col, "`"), `Publisher's definition` = gsub("|", "/", def(col), fixed = TRUE),
             `Categories in the data` = length(u), `Not named in the definition` = length(miss),
             `Examples of those` = paste(head(show_value(miss), 3), collapse = "; "), check.names = FALSE)
}))
add(g, "Category columns whose definition does not name all their categories", nrow(unexplained), unit = "columns",
    columns = "listed in the table",
    note = "The column has a definition, but at least one category in the data is not named in it. Three example categories are given per column instead of example rows.",
    ex = md_table(unexplained))

x <- !is.na(d$drive_real_start_time)
add(g, "`drive_real_start_time` does not match its definition", n_true(x), columns = "drive_real_start_time",
    note = sprintf("Definition: \"%s\" In the files it is filled in on %s rows and the values end in Z, the usual mark for UTC, not local time.",
                   def("drive_real_start_time"), num(n_true(x))),
    ex = examples(x, c("game_date", "start_time", "drive_real_start_time")))
x <- !is.na(d$time_of_day)
add(g, "`time_of_day` does not match its definition", n_true(x), columns = "time_of_day",
    note = sprintf("Definition: \"%s\" The values hold the date as well as the time.", def("time_of_day")),
    ex = examples(x, c("game_date", "time_of_day")))

# ---- 14. Missing and empty columns ------------------------------------------
g <- "Missing values and empty columns"
distinct <- vapply(d, function(v) length(unique(v[!is.na(v)])), integer(1))
empty    <- names(distinct)[distinct == 0]
constant <- names(distinct)[distinct == 1]
show_cols <- setdiff(c(empty, constant), withheld)
add(g, "Columns that are entirely missing", length(empty), unit = "columns", columns = paste(empty, collapse = ", "),
    note = "Player columns are left out of the examples.", ex = examples(1:3, setdiff(empty, withheld)))
rare <- which(!is.na(d$tackle_with_assist_2_team))
add(g, "Columns with the same value on every filled row", length(constant), unit = "columns",
    columns = paste(constant, collapse = ", "),
    note = sprintf("The `tackle_with_assist_2_...` columns are filled on only %s row(s), shown first. Player columns are left out of the examples.",
                   length(rare)),
    ex = examples(c(rare, 2:3), setdiff(constant, withheld)))

x <- is.na(d$posteam)
t <- sort(table(d$play_type_nfl[x]), decreasing = TRUE)
add(g, "No team in possession", n_true(x), columns = "posteam, defteam, score_differential",
    note = sprintf("Row types (`play_type_nfl`): %s.", paste(sprintf("%s (%s)", names(t), num(as.integer(t))), collapse = "; ")),
    ex = examples(x, c("posteam", "play_type", "play_type_nfl", "score_differential")))

x <- is.na(d$play_type)
t <- sort(table(d$play_type_nfl[x]), decreasing = TRUE)
add(g, "No play type", n_true(x), columns = "play_type",
    note = sprintf("Row types (`play_type_nfl`): %s.", paste(sprintf("%s (%s)", names(t), num(as.integer(t))), collapse = "; ")),
    ex = examples(x, c("play_type", "play_type_nfl", "posteam", "fixed_drive")))

x <- d$play_type %in% "pass" & is.na(d$air_yards)
add(g, "Pass plays with no air yards", n_true(x), columns = "air_yards",
    note = sprintf("%s of %s pass plays; %s of them are sacks.", num(n_true(x)), num(n_true(d$play_type == "pass")),
                   num(n_true(x & d$sack == 1))),
    ex = examples(x, c("play_type", "sack", "air_yards", "yards_gained")))

x <- is.na(d$drive_start_transition)
add(g, "No record of how the drive started", n_true(x), columns = "drive_start_transition and the other `drive_...` columns",
    note = sprintf("%s of these rows are plays (%s).", num(n_true(x & is_snap)), paste(snap_types, collapse = ", ")),
    ex = examples(x, c("drive", "fixed_drive", "play_type", "play_type_nfl", "drive_start_transition")))

x <- d$roof %in% c("outdoors", "open") & is.na(d$temp)
by_season <- tapply(x & first_row, d$season, sum)
add(g, "No temperature or wind for an outdoor or open-roof game", n_true(x), columns = "temp, wind",
    note = sprintf("%s games; by season: %s.", num(n_games(x)),
                   paste(sprintf("%s (%s)", names(by_season), by_season), collapse = "; ")),
    ex = examples(which(x & first_row), c("season", "roof", "temp", "wind")))

x <- is.na(d$end_clock_time) & d$season == 2021
add(g, "`end_clock_time` is missing for the whole 2021 season", n_true(x), columns = "end_clock_time",
    note = sprintf("%s rows of %s in 2021.", num(n_true(x)), num(sum(d$season == 2021))),
    ex = examples(x, c("season", "end_clock_time")))

# ---- 15. Checks that found nothing ------------------------------------------
final <- function(v) ave(v, game, FUN = function(z) max(z, na.rm = TRUE))
clean <- c(
  sprintf("Repeated `game_id` + `play_id`: %s rows.", num(sum(dup_id))),
  sprintf("Rows identical in every column other than `play_id` and `order_sequence`: %s.", num(sum(dup_rows))),
  sprintf("Game dates outside their own season (September to the following February): %s rows. First date %s, last date %s.",
          num(sum(bad_date)), min(game_date), max(game_date)),
  sprintf("`start_time` on a different day from `game_date`: %s rows.", num(sum(bad_start))),
  sprintf("Columns missing from the data dictionary: %s of %s. Columns with an empty definition: %s. Columns stored as a different type (text or number) from the dictionary: %s.",
          length(not_listed), ncol(d), length(no_text), length(type_gap)),
  sprintf("Last running score different from the final score: %s rows.",
          num(n_true(final(d$total_home_score) != d$home_score | final(d$total_away_score) != d$away_score))),
  sprintf("`result` not equal to home score minus away score: %s rows. `score_differential` not equal to the two teams' scores: %s rows.",
          num(n_true(d$result != d$home_score - d$away_score)),
          num(n_true(d$score_differential != d$posteam_score - d$defteam_score))),
  sprintf("Possession team not one of the two teams in the game: %s rows. `posteam_type` (home/away) wrong for the team: %s rows.",
          num(n_true(d$posteam != d$home_team & d$posteam != d$away_team)),
          num(n_true((d$posteam_type == "home") != (d$posteam == d$home_team)))),
  sprintf("Yards to the end zone outside 1-99: %s rows. Down outside 1-4: %s rows. Seconds left in the half outside 0-1,800: %s rows.",
          num(n_true(d$yardline_100 < 1 | d$yardline_100 > 99)), num(n_true(!d$down %in% c(1:4, NA))),
          num(n_true(d$half_seconds_remaining < 0 | d$half_seconds_remaining > 1800))),
  sprintf("Missing point spread (`spread_line`): %s rows. Games with more than one spread: %s.",
          num(sum(is.na(d$spread_line))),
          sum(tapply(d$spread_line, game, function(v) length(unique(v))) > 1)),
  sprintf("Drives with more than one `fixed_drive_result`: %s.",
          sum(tapply(d$fixed_drive_result, drive_key, function(v) length(unique(v))) > 1))
)

# ---- 16. Regular season and postseason --------------------------------------
drive_first <- !duplicated(drive_key)
scope <- do.call(rbind, lapply(c(as.list(seasons), list(seasons)), function(s) {
  in_s <- d$season %in% s
  reg <- in_s & d$season_type == "REG"; post <- in_s & d$season_type == "POST"
  data.frame(Season = if (length(s) > 1) "**All**" else s,
             `Regular season rows` = num(sum(reg)), `Postseason rows` = num(sum(post)), `All rows` = num(sum(in_s)),
             `Regular season games` = num(sum(reg & first_row)), `Postseason games` = num(sum(post & first_row)),
             `Regular season drives (fixed_drive)` = num(sum(reg & drive_first)),
             `Postseason drives (fixed_drive)` = num(sum(post & drive_first)), check.names = FALSE)
}))

# ---- 17. Write the report ---------------------------------------------------
summary_table <- do.call(rbind, lapply(seq_along(problems), function(i) {
  p <- problems[[i]]
  data.frame(No. = as.character(i), Group = p$group, Problem = p$title, Count = counted(p$count, p$unit), check.names = FALSE)
}))
details <- unlist(lapply(seq_along(problems), function(i) {
  p <- problems[[i]]
  header <- if (i == 1 || problems[[i - 1]]$group != p$group) c(paste("###", p$group), "")
  c(header, sprintf("**%d. %s: %s**", i, p$title, counted(p$count, p$unit)), "",
    sprintf("Columns: %s.%s", p$columns, if (is.null(p$note)) "" else paste0(" ", p$note)), "", p$ex, "")
}))

report <- c(
  "# Data audit", "",
  "Written by `scripts/02_audit_data.R` (Prompt 5.1). Do not edit by hand: running the script again replaces this file.",
  "",
  sprintf("- **Data:** nflverse play-by-play, 2021-2025 seasons, five files stacked in memory: %s rows and %s columns.",
          num(nrow(d)), ncol(d)),
  "- **One row:** one play (some rows are not plays, such as timeouts and the end of a quarter), identified by `game_id` and `play_id` together.",
  "- **Report only:** nothing was fixed or dropped and no data file was saved.",
  sprintf("- **Withheld:** %s columns hold names of people (players and head coaches), player IDs, jersey numbers or play descriptions. Only their type, share missing and number of distinct values are shown.",
          length(withheld)),
  "- **Example rows** are the first three affected rows in file order, unless stated otherwise.",
  "", "## Regular season and postseason", "", md_table(scope),
  "", "## Problems found", "", md_table(summary_table),
  "", "## Details and example rows", "", details,
  "## Checks that found no problem", "", paste("-", clean),
  "", "## Profile of every column", "",
  "Distinct values do not count missing values. Numbers are rounded to four significant digits. For text columns and 0/1 columns, up to five of the most common values are shown.",
  "", md_table(profile)
)

# Privacy check on the finished report: no player ID and no name of a person
if (any(grepl("00-00[0-9]{5}", report))) stop("A player ID is in the report. Not saved.")
name_cols <- grep("number$|^desc$", withheld, invert = TRUE, value = TRUE)
people <- unique(unlist(lapply(d[name_cols], unique)))
people <- people[!is.na(people) & nchar(people) > 3]
all_text <- paste(report, collapse = "\n")
found <- people[vapply(people, function(p) grepl(p, all_text, fixed = TRUE), logical(1))]
if (length(found)) stop("The report contains ", length(found), " name(s) or ID(s) of people. Not saved.")

con <- file(out_path, open = "w", encoding = "UTF-8")
writeLines(report, con)
close(con)

cat("Rows:", num(nrow(d)), " Columns:", ncol(d), " Columns profiled:", nrow(profile), "\n")
cat("Problems listed:", length(problems), "\n")
cat("Withheld columns:", length(withheld), " Names and IDs checked against the report:", num(length(people)), " Found: 0\n\n")
print(summary_table[, c("No.", "Problem", "Count")], row.names = FALSE, right = FALSE)
