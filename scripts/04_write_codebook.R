# 04_write_codebook.R
# Writes documentation/codebook.md (Prompt 5.4): one row per variable in
# data/processed/drives.csv.
#
# - Definitions are quoted from the publisher's data dictionary
#   (data/raw/dictionary_pbp.html) or, for variables made during cleaning,
#   taken from the approved plan (documentation/cleaning_plan.md) and the
#   step in documentation/wrangling_log.md.
# - Allowed values come from those definitions or the rules of football,
#   never from the data. Missing shares are computed from the processed file.
# - The script then checks every variable against its allowed values.
#
# It only reads data. It writes nothing but the codebook.
# Run with the project folder as the working directory.
# Package used: jsonlite (already installed).

drives <- read.csv("data/processed/drives.csv", stringsAsFactors = FALSE)
num <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
range_num <- function(x) if (abs(x) >= 10000) num(x) else as.character(x)  # no comma in years

# ---- Publisher's dictionary -------------------------------------------------
dict_url <- "https://nflreadr.nflverse.com/articles/dictionary_pbp.html"
html <- paste(readLines("data/raw/dictionary_pbp.html", warn = FALSE, encoding = "UTF-8"), collapse = "\n")
json <- sub('.*<script type="application/json" data-for="htmlwidget-[^"]*">', "", html)
json <- sub("</script>.*", "", json)
dict <- as.data.frame(t(jsonlite::fromJSON(json)$x$data), stringsAsFactors = FALSE)
names(dict) <- c("column", "definition", "type")
quote_dict <- function(col) {
  def <- trimws(dict$definition[dict$column == col])
  if (length(def) != 1) stop("Not in the dictionary: ", col)
  sprintf('Dictionary, `%s`: "%s"', col, gsub("|", "/", def, fixed = TRUE))
}

# ---- Allowed values ---------------------------------------------------------
teams <- c("ARI", "ATL", "BAL", "BUF", "CAR", "CHI", "CIN", "CLE", "DAL", "DEN", "DET", "GB", "HOU", "IND",
           "JAX", "KC", "LA", "LAC", "LV", "MIA", "MIN", "NE", "NO", "NYG", "NYJ", "PHI", "PIT", "SEA",
           "SF", "TB", "TEN", "WAS")
start_labels <- c("BLOCKED_FG", "BLOCKED_FG,_DOWNS", "BLOCKED_PUNT", "BLOCKED_PUNT,_DOWNS", "DOWNS", "FUMBLE",
                  "INTERCEPTION", "KICKOFF", "MISSED_FG", "MUFFED_FG", "MUFFED_KICKOFF", "MUFFED_PUNT",
                  "ONSIDE_KICK", "OWN_KICKOFF", "PUNT")
takeaway_labels <- c("INTERCEPTION", "FUMBLE", "MUFFED_PUNT", "MUFFED_KICKOFF", "MUFFED_FG")

# Meanings of the start labels, written and approved by Cole on 2026-12-14
# ("this team" = the offense on the drive; "the other team" = the team that had the ball before).
# The publisher's dictionary does not define them. The two "_DOWNS" meanings were checked against the play text.
start_meanings <- c(
  "BLOCKED_FG"          = "The other team's field goal try was blocked and this team recovered it",
  "BLOCKED_FG,_DOWNS"   = "The other team's field goal try was blocked; they recovered it short of a first down, so this team got the ball on downs",
  "BLOCKED_PUNT"        = "The other team's punt was blocked and this team recovered it",
  "BLOCKED_PUNT,_DOWNS" = "The other team's punt was blocked; they recovered it short of a first down, so this team got the ball on downs",
  "DOWNS"               = "The other team ran a fourth-down play that did not gain a first down or score, so this team got the ball where the play ended",
  "FUMBLE"              = "A player on the other team lost a fumble and this team recovered it, including fumbles on kick, punt and interception returns",
  "INTERCEPTION"        = "A pass by the other team was caught by a player on this team",
  "KICKOFF"             = "The other team kicked off to this team at the start of a half or overtime, or after a touchdown, field goal or safety",
  "MISSED_FG"           = "The other team's field goal try missed and this team took over",
  "MUFFED_FG"           = "This team tried a field goal; the other team touched or fumbled the loose ball and this team recovered it",
  "MUFFED_KICKOFF"      = "This team kicked off; the other team muffed the kick and this team recovered it",
  "MUFFED_PUNT"         = "This team punted; the other team muffed the punt and this team recovered it",
  "ONSIDE_KICK"         = "This team kicked an onside kick and recovered it",
  "OWN_KICKOFF"         = "This team kicked off normally and recovered the ball after the other team failed to take possession",
  "PUNT"                = "The other team punted and this team received the ball"
)
if (!setequal(names(start_meanings), start_labels)) stop("Every start label needs exactly one meaning.")
bands <- paste(c(1, 11, 21, 31, 41, 51, 61, 71, 81, 91), "to", c(10, 20, 30, 40, 50, 60, 70, 80, 90, 99))
whole <- function(x) !is.na(x) & x == round(x)
yes_no <- function(x) x %in% c(0, 1)

# One entry per variable, in file order.
#   ok: TRUE for each row whose value is allowed
v <- list(
  list(name = "game_id", label = "Game", type = "Text", units = "none",
       allowed = "Season_week_away team_home team, e.g. 2021_01_ARI_TEN", allowed_from = "Format of the values in the raw files",
       from = "`game_id`", how = "None",
       def = paste(quote_dict("game_id"), "The values are not ten digits; they follow the format in Allowed values. With `drive_number`, identifies the row."),
       ok = function(x) grepl("^20(2[1-5])_(0[1-9]|1[0-8])_[A-Z]{2,3}_[A-Z]{2,3}$", x)),
  list(name = "drive_number", label = "Drive number within the game", type = "Whole number", units = "none",
       allowed = "1 or more", allowed_from = "Cleaning plan, step 4",
       from = "`fixed_drive`, `posteam`", how = "Drives numbered in order within each game after one drive was split (step 4)",
       def = paste(quote_dict("fixed_drive"), "Numbers skip drives dropped in steps 5 and 7."),
       ok = function(x) whole(x) & x >= 1),
  list(name = "season", label = "NFL season", type = "Whole number", units = "Year the season began", allowed = "2021 to 2025",
       allowed_from = "Project scope (proposal)", from = "`season`", how = "None",
       def = quote_dict("season"), ok = function(x) x %in% 2021:2025),
  list(name = "week", label = "Week of the regular season", type = "Whole number", units = "Weeks", allowed = "1 to 18",
       allowed_from = "NFL regular season has 18 weeks since 2021", from = "`week`", how = "None",
       def = quote_dict("week"), ok = function(x) x %in% 1:18),
  list(name = "offense", label = "Team with the ball", type = "Category", units = "none",
       allowed = "The 32 team abbreviations used in the raw files", allowed_from = "Raw files (`home_team`, `away_team`)",
       from = "`posteam`", how = "Renamed", def = quote_dict("posteam"), ok = function(x) x %in% teams),
  list(name = "defense", label = "Team on defense", type = "Category", units = "none",
       allowed = "The 32 team abbreviations; never the same as `offense`", allowed_from = "Raw files (`home_team`, `away_team`)",
       from = "`defteam`", how = "Renamed", def = quote_dict("defteam"),
       ok = function(x) x %in% teams & x != drives$offense),
  list(name = "start_type", label = "How the drive started, in three groups", type = "Category", units = "none",
       allowed = "takeaway; turnover_on_downs; other", allowed_from = "Cleaning plan, steps 9 and 10",
       from = "`drive_start_transition`", how = "Labels grouped (steps 9 and 10): takeaway = INTERCEPTION, FUMBLE, MUFFED_PUNT, MUFFED_KICKOFF, MUFFED_FG; turnover_on_downs = DOWNS; other = all other labels",
       def = "Defined in the cleaning plan, steps 9 and 10. Takeaways include special teams.",
       ok = function(x) x == ifelse(drives$start_detail %in% takeaway_labels, "takeaway",
                                    ifelse(drives$start_detail == "DOWNS", "turnover_on_downs", "other"))),
  list(name = "start_detail", label = "How the offense got the ball (publisher's label)", type = "Category", units = "none",
       allowed = paste(start_labels, collapse = "; "), allowed_from = "Labels in the raw files; meanings written by Cole, see the table below",
       from = "`drive_start_transition`", how = "2 labels corrected (step 8)",
       def = paste(quote_dict("drive_start_transition"), "The dictionary does not define the individual labels; their meanings are in the table below the codebook."),
       ok = function(x) x %in% start_labels),
  list(name = "after_takeaway", label = "Drive started after a takeaway", type = "Yes/no", units = "none",
       allowed = "0 = no, 1 = yes", allowed_from = "Cleaning plan, step 9", from = "`drive_start_transition`",
       how = "1 when `start_type` is takeaway (step 9)", def = "Defined in the cleaning plan, step 9.",
       ok = function(x) yes_no(x) & x == (drives$start_type == "takeaway")),
  list(name = "yards_to_end_zone", label = "Yards to the opponent's end zone at the start of the drive", type = "Whole number",
       units = "Yards", allowed = "1 to 99", allowed_from = "Rules: the ball is between the goal lines",
       from = "`yardline_100`", how = "Value on the first offensive row, before any penalty (step 11)",
       def = quote_dict("yardline_100"), ok = function(x) whole(x) & x >= 1 & x <= 99),
  list(name = "field_band", label = "10-yard band of the starting position", type = "Ordered category", units = "Yards to the end zone",
       allowed = paste(bands, collapse = "; "), allowed_from = "Cleaning plan, step 11 (written \"1 to 10\" so Excel does not read it as a date)",
       from = "`yardline_100`", how = "`yards_to_end_zone` grouped in tens (step 11)",
       def = "Defined in the cleaning plan, step 11. The CSV stores it as text, so set the order when reading it.",
       ok = function(x) {
         i <- ceiling(drives$yards_to_end_zone / 10)
         x == ifelse(i >= 1 & i <= 10, bands[pmin(pmax(i, 1), 10)], NA)
       }),
  list(name = "score_margin", label = "Offense's score minus defense's score at the start of the drive", type = "Whole number",
       units = "Points", allowed = "Any whole number", allowed_from = "Rules: no limit on scores",
       from = "`score_differential`", how = "Value on the first offensive row", def = quote_dict("score_differential"),
       ok = function(x) whole(x)),
  list(name = "half_seconds_left", label = "Seconds left in the half at the start of the drive", type = "Whole number",
       units = "Seconds", allowed = "0 to 1,800; in overtime 0 to 600", allowed_from = "Rules: two 15-minute quarters per half, 10-minute regular season overtime",
       from = "`half_seconds_remaining`", how = "Value on the first offensive row",
       def = paste(quote_dict("half_seconds_remaining"), "In overtime it counts down the overtime period."),
       ok = function(x) whole(x) & x >= 0 & x <= ifelse(drives$quarter == 5, 600, 1800)),
  list(name = "quarter", label = "Quarter at the start of the drive", type = "Whole number", units = "none",
       allowed = "1 to 4; 5 = overtime", allowed_from = "Dictionary, `qtr`", from = "`qtr`", how = "Value on the first offensive row",
       def = quote_dict("qtr"), ok = function(x) x %in% 1:5),
  list(name = "home_offense", label = "Offense is the home team", type = "Yes/no", units = "none",
       allowed = "0 = no, 1 = yes", allowed_from = "Cleaning plan, step 18", from = "`posteam_type`",
       how = "1 when home (step 18); listed home team kept at neutral sites",
       def = paste(quote_dict("posteam_type"), "At 26 neutral-site games (529 drives) the listed home team is kept."),
       ok = function(x) yes_no(x)),
  list(name = "spread_offense", label = "Pregame point spread from the offense's side", type = "Number", units = "Points",
       allowed = "Multiples of 0.5; positive means the offense was favored", allowed_from = "Point spreads are quoted in half points",
       from = "`spread_line`, `posteam_type`", how = "Sign flipped when the offense is the away team (step 17)",
       def = quote_dict("spread_line"), ok = function(x) !is.na(x) & x * 2 == round(x * 2)),
  list(name = "points", label = "Points the offense scored on the drive", type = "Whole number", units = "Points",
       allowed = "0, 3, 6, 7, 8", allowed_from = "Rules: field goal 3; touchdown 6 plus 0, 1 or 2 on the try",
       from = "`total_home_score`, `total_away_score`, `posteam_score`, `touchdown`, `td_team`, `field_goal_result`",
       how = "Offense's touchdown (with its try) or field goal, built from the plays (step 12)",
       def = paste("Defined in the cleaning plan, step 12. Opponent points are not subtracted.",
                   "The dictionary says `total_home_score` and `total_away_score` are the score \"at the start of the play\", but in the files they already include the play's points (true on all 4,556 made field goals)."),
       ok = function(x) x %in% c(0, 3, 6, 7, 8)),
  list(name = "touchdown", label = "Drive ended in the offense's touchdown", type = "Yes/no", units = "none",
       allowed = "0 = no, 1 = yes; 1 only with 6 to 8 points", allowed_from = "Cleaning plan, step 13",
       from = "`touchdown`, `td_team`", how = "Built from the plays (step 13)", def = "Defined in the cleaning plan, step 13.",
       ok = function(x) yes_no(x) & x == (drives$points >= 6)),
  list(name = "any_score", label = "Drive ended in a touchdown or field goal by the offense", type = "Yes/no", units = "none",
       allowed = "0 = no, 1 = yes; 1 exactly when points are above 0", allowed_from = "Cleaning plan, step 13",
       from = "`touchdown`, `td_team`, `field_goal_result`", how = "Built from the plays (step 13)",
       def = "Defined in the cleaning plan, step 13. Yes-or-no target of the classification problem.",
       ok = function(x) yes_no(x) & x == (drives$points > 0)),
  list(name = "turnover", label = "Drive ended with the offense losing the ball on an interception or fumble", type = "Yes/no", units = "none",
       allowed = "0 = no, 1 = yes; never 1 together with `touchdown`", allowed_from = "Cleaning plan, step 14",
       from = "`interception`, `fumble_lost`, `touchdown`, `td_team`", how = "Built from the plays (step 14)",
       def = "Defined in the cleaning plan, step 14. Includes turnovers returned for a touchdown; turnovers on downs are not included.",
       ok = function(x) yes_no(x) & !(x == 1 & drives$touchdown == 1)),
  list(name = "first_play_deep", label = "First counted play was a pass thrown 20 or more air yards", type = "Yes/no", units = "none",
       allowed = "0 = no, 1 = yes", allowed_from = "Cleaning plan, steps 15 and 16", from = "`play_type`, `air_yards`",
       how = "Built from the first play that counted (steps 15 and 16)",
       def = paste("Defined in the cleaning plan, steps 15 and 16. Means thrown, not called: first-play sacks have no air yards and are 0.",
                   quote_dict("air_yards")),
       ok = function(x) yes_no(x))
)

# How each yes/no variable is coded (Prompt 6.4); added to its notes
coding <- c(
  after_takeaway  = "1 = the drive started after a takeaway, 0 = it started any other way, including after a turnover on downs",
  home_offense    = "1 = the offense is the home team, 0 = the offense is the away team",
  touchdown       = "1 = the drive ended in a touchdown by the offense, 0 = it did not",
  any_score       = "1 = the drive ended in a touchdown or field goal by the offense, 0 = it did not",
  turnover        = "1 = the drive ended with an interception or lost fumble by the offense, 0 = it did not",
  first_play_deep = "1 = the first counted play was a pass thrown 20 or more air yards, 0 = it was not"
)
is_yes_no <- vapply(v, function(e) e$type == "Yes/no", TRUE)
if (!setequal(names(coding), vapply(v[is_yes_no], `[[`, "", "name"))) stop("Every yes/no variable needs its coding.")
v[is_yes_no] <- lapply(v[is_yes_no], function(e) { e$def <- paste0("Coding: ", coding[[e$name]], ". ", e$def); e })

# ---- Check every variable against its allowed values ------------------------
if (!identical(vapply(v, `[[`, "", "name"), names(drives))) stop("The variable list does not match the file's columns.")
check <- do.call(rbind, lapply(v, function(e) {
  x <- drives[[e$name]]
  bad <- !(e$ok(x) %in% TRUE)
  data.frame(name = e$name, missing = mean(is.na(x) | x == ""), outside = sum(bad),
             observed = if (is.numeric(x)) paste(range_num(min(x, na.rm = TRUE)), "to", range_num(max(x, na.rm = TRUE)))
                        else paste(num(length(unique(x))), "distinct values"),
             stringsAsFactors = FALSE)
}))
pct <- function(p) if (p == 0) "0%" else if (p < 0.001) "<0.1%" else sprintf("%.1f%%", 100 * p)

rows <- vapply(seq_along(v), function(i) {
  e <- v[[i]]
  paste0("| ", paste(c(paste0("`", e$name, "`"), e$label, e$type, e$units,
                       paste0(e$allowed, " (", e$allowed_from, ")"), pct(check$missing[i]), e$from, e$how,
                       paste0(e$def, " Observed: ", check$observed[i], ".")), collapse = " | "), " |")
}, "")

counts <- table(factor(drives$start_detail, levels = start_labels))
label_rows <- sprintf("| %s | %s | %s | %s |", start_labels, num(as.integer(counts)),
                      ifelse(start_labels %in% takeaway_labels, "takeaway",
                             ifelse(start_labels == "DOWNS", "turnover_on_downs", "other")),
                      start_meanings[start_labels])

out <- c(
  "# Codebook", "",
  sprintf("One row per variable in `data/processed/drives.csv` (%s drives, %d variables), made by `scripts/03_clean_data.R`. Written by `scripts/04_write_codebook.R` (Prompt 5.4); running it again replaces this file.",
          num(nrow(drives)), ncol(drives)), "",
  sprintf("- **Definitions:** quoted from the publisher's data dictionary (%s, saved in `data/raw/dictionary_pbp.html`), or, for variables made during cleaning, from the approved plan in `documentation/cleaning_plan.md`. Step numbers refer to `documentation/wrangling_log.md`.", dict_url),
  "- **Allowed values:** from the definitions or the rules of football, never from the data; the source is in brackets.",
  "- **Missing and Observed:** computed from the processed file.", "",
  "| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |",
  "|---|---|---|---|---|---|---|---|---|", rows, "",
  "## Meanings of the `start_detail` labels", "",
  "The dictionary defines the column (\"String indicating how the offense got the ball.\") but none of its labels, so Cole wrote the meanings below (approved 2026-12-14) after they were checked against the play before each drive. \"This team\" is the offense on the drive; \"the other team\" had the ball before.", "",
  "| Label | Drives | Group in `start_type` | Meaning |", "|---|---|---|---|", label_rows
)
con <- file("documentation/codebook.md", open = "w", encoding = "UTF-8")
writeLines(out, con)
close(con)

cat(sprintf("Codebook rows: %d   Columns in drives.csv: %d   Equal: %s\n\n", length(rows), ncol(drives), length(rows) == ncol(drives)))
print(check[c("name", "observed", "missing", "outside")], row.names = FALSE)
cat("\nVariables with values outside their allowed values:",
    if (any(check$outside > 0)) paste(check$name[check$outside > 0], collapse = ", ") else "none", "\n")
