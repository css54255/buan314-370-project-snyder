# 03_clean_data.R
# Carries out documentation/cleaning_plan.md (Prompt 5.3). Cole approved
# option A for all 22 steps on 2026-12-10.
#
# Reads:  data/raw/play_by_play_2021.rds ... play_by_play_2025.rds
# Writes: data/processed/drives.csv          (one row per drive)
#         documentation/wrangling_log.md     (one row per step)
#
# Every step is compared with the number the plan predicted. If a number is
# different, the script stops and neither file is written.
# data/raw is only read. Run with the project folder as the working directory.
# Packages used: none (base R).

script_name <- "scripts/03_clean_data.R"
num    <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
n_true <- function(x) sum(x, na.rm = TRUE)

# Stops if a count is not what the plan predicted
check <- function(step, what, found, planned) {
  if (!identical(as.numeric(found), as.numeric(planned))) {
    stop(sprintf("STEP %s does not match the plan. %s: planned %s, found %s. Nothing was saved.",
                 step, what, paste(num(planned), collapse = "/"), paste(num(found), collapse = "/")),
         call. = FALSE)
  }
}

# Reports a step and keeps it for the wrangling log
log_rows <- list()
report <- function(step, changed, why, before, after, unit) {
  cat(sprintf("Step %2d: %s -> %s %s | %s\n", step, num(before), num(after), unit, changed))
  log_rows[[length(log_rows) + 1]] <<- sprintf("| %d | %s | %s | %s | %s %s | %s |",
                                               step, changed, why, num(before), num(after), unit, script_name)
}

# ===== PART A. ROWS ==========================================================

# ---- Step 1. Stack the five season files ------------------------------------
files <- file.path("data/raw", paste0("play_by_play_", 2021:2025, ".rds"))
parts <- lapply(files, function(f) as.data.frame(readRDS(f)))
file_rows <- vapply(parts, nrow, integer(1))
if (!all(vapply(parts, function(p) identical(names(p), names(parts[[1]])), logical(1)))) {
  stop("The five files do not have the same columns in the same order.")
}
plays <- do.call(rbind, parts)
rm(parts)
raw_columns <- names(plays)
check(1, "rows after stacking", nrow(plays), 247284)
check(1, "repeated game_id + play_id", sum(duplicated(plays[c("game_id", "play_id")])), 0)
report(1, sprintf("Stacked the five season files (%s rows)", paste(num(file_rows), collapse = " + ")),
       "One set of rules applied once to all seasons", sum(file_rows), nrow(plays), "plays")

# ---- Step 2. Keep the regular season ----------------------------------------
before <- nrow(plays)
post <- plays$season_type == "POST"
check(2, "postseason rows", sum(post), 11351)
plays <- plays[!post, ]
check(2, "rows left", nrow(plays), 235933)
report(2, sprintf("Dropped %s postseason rows", num(sum(post))),
       "The problem statements cover regular seasons only", before, nrow(plays), "plays")

# ---- Step 3. Use fixed_drive as the drive number ----------------------------
drive_key <- paste(plays$game_id, plays$fixed_drive)
check(3, "rows where drive and fixed_drive differ", n_true(plays$drive != plays$fixed_drive), 4497)
check(3, "drives", length(unique(drive_key)), 29569)
report(3, "Used `fixed_drive` to identify drives (29,569 drives)",
       "Never missing, and mixes two teams' plays less often than `drive`", nrow(plays), nrow(plays), "plays")

# ---- Step 4. Split a drive number that holds two teams' drives --------------
# A counted play is an offensive play, punt or field goal try that stood.
# Two-point tries are not counted plays.
counted <- plays$play_type %in% c("pass", "run", "field_goal", "punt", "qb_kneel", "qb_spike") &
           !plays$two_point_attempt %in% 1
penalty <- plays$play_type %in% "no_play" & !is.na(plays$down) & !is.na(plays$posteam)
offense_row <- counted | penalty

first_team <- plays$posteam[offense_row][match(drive_key, drive_key[offense_row])]
changed    <- which(offense_row & plays$posteam != first_team)
check(4, "drives with two teams", length(unique(drive_key[changed])), 1)
split_at   <- tapply(changed, drive_key[changed], min)[drive_key]
second     <- !is.na(split_at) & seq_along(drive_key) >= split_at
drive_key[second] <- paste(drive_key[second], "second team")
check(4, "drives after the split", length(unique(drive_key)), 29570)

# Number the drives of each game in order
key_list <- unique(drive_key)
key_game <- plays$game_id[match(key_list, drive_key)]
drive_no <- ave(seq_along(key_list), key_game, FUN = seq_along)
plays$drive_number <- as.integer(drive_no[match(drive_key, key_list)])
report(4, "Split drive 8 of 2023_12_PIT_CIN where the team changes (29,569 drives become 29,570) and numbered the drives in order",
       "One drive number held a Cincinnati drive and a Pittsburgh drive", nrow(plays), nrow(plays), "plays")

# ---- Step 5. Drop drives with no offensive play -----------------------------
before <- nrow(plays)
has_offense <- drive_key %in% drive_key[offense_row]
check(5, "drives with no offensive play", length(unique(drive_key[!has_offense])), 228)
check(5, "rows in those drives", sum(!has_offense), 341)
plays       <- plays[has_offense, ]
drive_key   <- drive_key[has_offense]
counted     <- counted[has_offense]
offense_row <- offense_row[has_offense]
report(5, "Dropped 341 rows in 228 drives with no offensive play",
       "The offense never ran a play, so there is no first snap, starting position or play call",
       before, nrow(plays), "plays")

# ---- Step 6. One row per drive ----------------------------------------------
# Start-of-drive values come from the first offensive row (step 11, option A).
before <- nrow(plays)
first  <- which(offense_row)[!duplicated(drive_key[offense_row])]
drives <- plays[first, ]
key    <- drive_key[first]
offense_of_row <- drives$posteam[match(drive_key, key)]

any_row <- function(x) as.logical(tapply(x, drive_key, any)[key])

# What happened on the drive, gathered from its plays
drives$made_td <- any_row(counted & plays$touchdown %in% 1 &
                          (plays$td_team == offense_of_row) %in% TRUE)
drives$made_fg <- any_row(plays$field_goal_result %in% "made")
drives$lost_ball <- any_row(plays$play_type %in% c("pass", "run", "qb_kneel", "qb_spike") &
                            !plays$two_point_attempt %in% 1 &
                            (plays$interception %in% 1 | plays$fumble_lost %in% 1))
own_score <- ifelse(offense_of_row == plays$home_team, plays$total_home_score, plays$total_away_score)
drives$score_change <- as.numeric(tapply(own_score, drive_key, max)[key]) - drives$posteam_score

# The first counted play of the drive (missing if the drive had only penalties)
fc <- as.integer(tapply(which(counted), drive_key[counted], min)[key])
drives$fc_type      <- plays$play_type[fc]
drives$fc_air_yards <- plays$air_yards[fc]
drives$fc_sack      <- plays$sack[fc]
drives$fc_yardline  <- plays$yardline_100[fc]

# Were all counted plays kneel-downs?
all_kneel <- as.logical(tapply(plays$play_type[counted] == "qb_kneel", drive_key[counted], all)[key])
drives$kneel_only <- all_kneel %in% TRUE

rownames(drives) <- NULL
check(6, "drives", nrow(drives), 29342)
report(6, sprintf("Combined the plays into one row per drive (%s plays in %s drives; no drive removed)",
                  num(before), num(nrow(drives))),
       "The unit of analysis is a drive", before, nrow(drives), "drives")

# ---- Step 7. Drop drives where the offense only kneels ----------------------
before <- nrow(drives)
check(7, "kneel-only drives", sum(drives$kneel_only), 939)
kneel  <- drives[drives$kneel_only, ]    # kept aside only to check the plan's counts below
drives <- drives[!drives$kneel_only, ]
check(7, "drives left", nrow(drives), 28403)
report(7, "Dropped 939 drives where the offense only kneels",
       "The team is running out the clock, not trying to score", before, nrow(drives), "drives")

# ===== PART B. VARIABLES =====================================================
# The plan's counts for steps 8 to 19 are for the 29,342 drives before step 7.
# Each step is therefore applied to the kept drives and to the dropped
# kneel-only drives, and the two counts together are compared with the plan.
# Only the kept drives go into the result.
both <- function(f) {
  drives <<- f(drives)
  kneel  <<- f(kneel)
}
total  <- function(f) n_true(f(drives)) + n_true(f(kneel))
n_kept <- nrow(drives)
step   <- function(i, changed, why) {
  check(i, "drives left", nrow(drives), n_kept)
  report(i, changed, why, n_kept, nrow(drives), "drives")
}

# ---- Step 8. Correct two start labels ---------------------------------------
corrections <- data.frame(game_id = c("2021_02_DEN_JAX", "2025_10_NO_CAR"), fixed_drive = c(3, 16),
                          old = c("PUNT", "FUMBLE"), new = c("KICKOFF", "DOWNS"))
for (i in seq_len(nrow(corrections))) {
  hit <- which(drives$game_id == corrections$game_id[i] & drives$fixed_drive == corrections$fixed_drive[i] &
               drives$drive_start_transition == corrections$old[i])
  check(8, paste("drives to correct in", corrections$game_id[i]), length(hit), 1)
  drives$drive_start_transition[hit] <- corrections$new[i]
}
step(8, "Corrected the start label of 2 drives: 2021_02_DEN_JAX drive 3 (PUNT to KICKOFF) and 2025_10_NO_CAR drive 16 (FUMBLE to DOWNS)",
     "The play before each drive contradicts the label")

# ---- Steps 9 and 10. How the drive started ----------------------------------
takeaway_labels <- c("INTERCEPTION", "FUMBLE", "MUFFED_PUNT", "MUFFED_KICKOFF", "MUFFED_FG")
both(function(t) {
  t$start_type <- ifelse(t$drive_start_transition %in% takeaway_labels, "takeaway",
                  ifelse(t$drive_start_transition == "DOWNS", "turnover_on_downs", "other"))
  t$after_takeaway <- as.integer(t$start_type == "takeaway")
  t
})
groups <- c("takeaway", "turnover_on_downs", "other")
check(9, "takeaway drives", total(function(t) t$start_type == "takeaway"), 3083)
check(9, "muffed kicks among them", total(function(t) grepl("MUFFED", t$drive_start_transition)), 84)
check(7, "kneel-only drives by group", vapply(groups, function(g) sum(kneel$start_type == g), 1), c(161, 208, 570))
step(9, sprintf("Created `after_takeaway` and the takeaway group of `start_type`: labels INTERCEPTION, FUMBLE, MUFFED_PUNT, MUFFED_KICKOFF and MUFFED_FG (%s drives)",
                num(sum(drives$after_takeaway))),
     "A takeaway is an interception or lost fumble, including on special teams")
check(10, "turnover on downs drives", total(function(t) t$start_type == "turnover_on_downs"), 1634)
check(10, "other drives", total(function(t) t$start_type == "other"), 24625)
step(10, sprintf("Created the other two groups of `start_type`: label DOWNS is turnover_on_downs (%s drives); all other labels are other (%s drives)",
                 num(sum(drives$start_type == "turnover_on_downs")), num(sum(drives$start_type == "other"))),
     "A blocked kick is a different event from a failed fourth-down try")

# ---- Step 11. Where the drive starts ----------------------------------------
check(11, "drives that open with a penalty", total(function(t) t$play_type == "no_play"), 1390)
check(11, "drives whose position changes before the first counted play",
      total(function(t) t$yardline_100 != t$fc_yardline), 1340)
both(function(t) {
  t$field_band <- cut(t$yardline_100, c(0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 99),
                      labels = c("1 to 10", "11 to 20", "21 to 30", "31 to 40", "41 to 50", "51 to 60",
                                 "61 to 70", "71 to 80", "81 to 90", "91 to 99"))
  t
})
step(11, "Took start-of-drive values from the first offensive row, before any penalty, and created `field_band`",
     "This is where the drive really started")

# ---- Step 12. Points --------------------------------------------------------
check(12, "drives where the defense or kicking team scored for the offense's side",
      total(function(t) t$score_change > 0 & !t$made_td & !t$made_fg), 2)
both(function(t) {
  t$points <- as.integer(ifelse(t$made_td | t$made_fg, t$score_change, 0))
  t
})
check(12, "drives with 3, 6, 7 and 8 points",
      vapply(c(3, 6, 7, 8), function(p) total(function(t) t$points == p), 1), c(4556, 639, 5524, 299))
check(12, "drives with any other number of points", total(function(t) !t$points %in% c(0, 3, 6, 7, 8)), 0)
step(12, "Created `points`: the offense's own touchdown (with its extra point or two-point try) or field goal; 2 drives where the defense or kicking team scored get 0",
     "Points must be scored by the offense")

# ---- Step 13. Touchdown and any score ---------------------------------------
both(function(t) {
  t$td <- as.integer(t$made_td)
  t$any_score <- as.integer(t$made_td | t$made_fg)
  t
})
check(13, "touchdown drives", total(function(t) t$td == 1), 6462)
check(13, "scoring drives", total(function(t) t$any_score == 1), 11018)
step(13, sprintf("Created `touchdown` (yes on %s drives) and `any_score` (yes on %s drives) from the plays",
                 num(sum(drives$td)), num(sum(drives$any_score))),
     "Avoids `fixed_drive_result`, which is undocumented and missing on 2 drives")

# ---- Step 14. Turnover ------------------------------------------------------
check(14, "drives with an interception or lost fumble", total(function(t) t$lost_ball), 3261)
both(function(t) {
  t$turnover <- as.integer(t$lost_ball & !t$made_td)
  t
})
check(14, "drives that ended in a turnover", total(function(t) t$turnover == 1), 3260)
step(14, sprintf("Created `turnover`: any interception or lost fumble by the offense, including those returned for a touchdown, except 1 drive the offense still scored on (yes on %s drives)",
                 num(sum(drives$turnover))),
     "The offense lost the ball, whatever the defense did with it")

# ---- Steps 15 and 16. Deep pass on the first play ---------------------------
check(15, "drives with no counted play", total(function(t) is.na(t$fc_type)), 3)
no_air <- function(t) t$fc_type %in% "pass" & is.na(t$fc_air_yards)
check(16, "first plays that are passes with no air yards", total(no_air), 698)
check(16, "of which sacks", total(function(t) no_air(t) & t$fc_sack %in% 1), 698)
both(function(t) {
  t$first_play_deep <- as.integer(t$fc_type %in% "pass" & !is.na(t$fc_air_yards) & t$fc_air_yards >= 20)
  t
})
check(15, "deep first passes", total(function(t) t$first_play_deep == 1), 1461)
check(15, "deep first passes after a takeaway",
      total(function(t) t$first_play_deep == 1 & t$after_takeaway == 1), 126)
step(15, sprintf("Created `first_play_deep` from the first play that counted (yes on %s drives); 3 drives with only penalties get no",
                 num(sum(drives$first_play_deep))),
     "Records the play actually run")
step(16, "Counted 698 first plays that were sacks, which have no air yards, as no deep pass thrown",
     "Keeps every drive; the variable means deep passes thrown, not called")

# ---- Step 17. Point spread from the offense's side --------------------------
check(17, "drives by the away team", total(function(t) t$posteam_type == "away"), 14683)
both(function(t) {
  t$spread_offense <- ifelse(t$posteam_type == "home", t$spread_line, -t$spread_line)
  t
})
step(17, sprintf("Created `spread_offense`: flipped the sign of `spread_line` when the offense is the away team (%s drives)",
                 num(sum(drives$posteam_type == "away"))),
     "Positive always means the offense is favored")

# ---- Step 18. Home team at neutral sites ------------------------------------
check(18, "drives at neutral sites", total(function(t) t$location == "Neutral"), 551)
both(function(t) {
  t$home_offense <- as.integer(t$posteam_type == "home")
  t
})
step(18, sprintf("Created `home_offense`; kept the listed home team at neutral sites (%s drives)",
                 num(sum(drives$location == "Neutral"))),
     "Few drives, and no drive is lost")

# ---- Step 19. Overtime ------------------------------------------------------
check(19, "overtime drives", total(function(t) t$qtr == 5), 207)
step(19, sprintf("Kept the %s overtime drives; `quarter` is 5 for them", num(sum(drives$qtr == 5))),
     "They are real regular season drives; seconds left refers to the overtime period")

# ===== PART C. COLUMNS =======================================================

# ---- Step 20. Drop names, IDs, jersey numbers and play descriptions ---------
withheld <- grep(paste0("player_(name|id)$|jersey_number$|",
                        "^(desc|name|id|passer|rusher|receiver|fantasy|passer_id|rusher_id|",
                        "receiver_id|fantasy_id|home_coach|away_coach)$"), raw_columns, value = TRUE)
check(20, "columns to drop", length(withheld), 103)
drives <- drives[setdiff(names(drives), withheld)]
step(20, "Dropped 103 raw columns with names, player IDs, jersey numbers, coaches or play descriptions",
     "Project rule: none of these go on GitHub")

# ---- Steps 21 and 22. Keep 21 variables, with clear names and types ---------
new_names <- c(game_id = "game_id", drive_number = "drive_number", season = "season", week = "week",
               offense = "posteam", defense = "defteam", start_type = "start_type",
               start_detail = "drive_start_transition", after_takeaway = "after_takeaway",
               yards_to_end_zone = "yardline_100", field_band = "field_band",
               score_margin = "score_differential", half_seconds_left = "half_seconds_remaining",
               quarter = "qtr", home_offense = "home_offense", spread_offense = "spread_offense",
               points = "points", touchdown = "td", any_score = "any_score", turnover = "turnover",
               first_play_deep = "first_play_deep")
raw_left <- length(setdiff(raw_columns, withheld))
result <- drives[unname(new_names)]
check(21, "variables kept", ncol(result), 21)
step(21, sprintf("Kept the 21 variables in the plan and left out the other raw columns (%s raw columns were left after step 20)",
                 raw_left),
     "The analysis does not use the others; the raw files keep them")

names(result) <- names(new_names)
for (v in c("season", "week", "yards_to_end_zone", "score_margin", "half_seconds_left", "quarter")) {
  if (any(result[[v]] != round(result[[v]]), na.rm = TRUE)) stop("Not a whole number: ", v)
  result[[v]] <- as.integer(result[[v]])
}
step(22, "Renamed the columns in plain English; stored yes/no variables as 0 and 1 and groups as categories",
     "Readable names; the linear probability model needs 0 and 1")

# ===== FINAL CHECKS, THEN SAVE ===============================================
check("final", "drives", nrow(result), 28403)
check("final", "drives by group", vapply(groups, function(g) sum(result$start_type == g), 1), c(2922, 1426, 24055))
check("final", "repeated game_id + drive_number", sum(duplicated(result[c("game_id", "drive_number")])), 0)

out <- "data/processed/drives.csv"
write.csv(result, out, row.names = FALSE, na = "", fileEncoding = "UTF-8")

# Replace this script's own rows in the log, so running it again adds no duplicates
log_path <- "documentation/wrangling_log.md"
old <- readLines(log_path, warn = FALSE)
old <- old[!grepl(script_name, old, fixed = TRUE)]
while (length(old) && old[length(old)] == "") old <- old[-length(old)]
# Keep the steps in order: steps from later scripts stay below the cleaning steps
new <- c(old, unlist(log_rows))
is_step <- grepl("^\\| [0-9]+ \\|", new)
steps <- new[is_step]
steps <- steps[order(as.integer(sub("^\\| ([0-9]+) .*", "\\1", steps)))]
writeLines(c(new[!is_step], steps), log_path)

cat("\nROW ACCOUNTING\n")
cat(sprintf("  %9s  plays in the five raw files\n", num(sum(file_rows))))
cat(sprintf("- %9s  postseason plays (step 2)\n", num(11351)))
cat(sprintf("- %9s  plays in 228 drives with no offensive play (step 5)\n", num(341)))
cat(sprintf("= %9s  plays, combined into 29,342 drives (step 6; combined, not removed)\n", num(sum(file_rows) - 11351 - 341)))
cat(sprintf("- %9s  kneel-only drives (step 7)\n", num(nrow(kneel))))
cat(sprintf("= %9s  drives in %s\n", num(nrow(result)), out))

cat("\nDRIVES BY GROUP\n"); print(table(result$start_type))
cat("\nMISSING VALUES\n"); print(colSums(is.na(result)))
