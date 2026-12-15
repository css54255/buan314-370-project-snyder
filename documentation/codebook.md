# Codebook

One row per variable in `data/processed/drives.csv` (28,403 drives, 21 variables), made by `scripts/03_clean_data.R`. Written by `scripts/04_write_codebook.R` (Prompt 5.4); running it again replaces this file.

- **Definitions:** quoted from the publisher's data dictionary (https://nflreadr.nflverse.com/articles/dictionary_pbp.html, saved in `data/raw/dictionary_pbp.html`), or, for variables made during cleaning, from the approved plan in `documentation/cleaning_plan.md`. Step numbers refer to `documentation/wrangling_log.md`.
- **Allowed values:** from the definitions or the rules of football, never from the data; the source is in brackets.
- **Missing and Observed:** computed from the processed file.

| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |
|---|---|---|---|---|---|---|---|---|
| `game_id` | Game | Text | none | Season_week_away team_home team, e.g. 2021_01_ARI_TEN (Format of the values in the raw files) | 0% | `game_id` | None | Dictionary, `game_id`: "Ten digit identifier for NFL game." The values are not ten digits; they follow the format in Allowed values. With `drive_number`, identifies the row. Observed: 1,359 distinct values. |
| `drive_number` | Drive number within the game | Whole number | none | 1 or more (Cleaning plan, step 4) | 0% | `fixed_drive`, `posteam` | Drives numbered in order within each game after one drive was split (step 4) | Dictionary, `fixed_drive`: "Manually created drive number in a game." Numbers skip drives dropped in steps 5 and 7. Observed: 1 to 35. |
| `season` | NFL season | Whole number | Year the season began | 2021 to 2025 (Project scope (proposal)) | 0% | `season` | None | Dictionary, `season`: "4 digit number indicating to which season the game belongs to." Observed: 2021 to 2025. |
| `week` | Week of the regular season | Whole number | Weeks | 1 to 18 (NFL regular season has 18 weeks since 2021) | 0% | `week` | None | Dictionary, `week`: "Season week." Observed: 1 to 18. |
| `offense` | Team with the ball | Category | none | The 32 team abbreviations used in the raw files (Raw files (`home_team`, `away_team`)) | 0% | `posteam` | Renamed | Dictionary, `posteam`: "String abbreviation for the team with possession." Observed: 32 distinct values. |
| `defense` | Team on defense | Category | none | The 32 team abbreviations; never the same as `offense` (Raw files (`home_team`, `away_team`)) | 0% | `defteam` | Renamed | Dictionary, `defteam`: "String abbreviation for the team on defense." Observed: 32 distinct values. |
| `start_type` | How the drive started, in three groups | Category | none | takeaway; turnover_on_downs; other (Cleaning plan, steps 9 and 10) | 0% | `drive_start_transition` | Labels grouped (steps 9 and 10): takeaway = INTERCEPTION, FUMBLE, MUFFED_PUNT, MUFFED_KICKOFF, MUFFED_FG; turnover_on_downs = DOWNS; other = all other labels | Defined in the cleaning plan, steps 9 and 10. Takeaways include special teams. Observed: 3 distinct values. |
| `start_detail` | How the offense got the ball (publisher's label) | Category | none | BLOCKED_FG; BLOCKED_FG,_DOWNS; BLOCKED_PUNT; BLOCKED_PUNT,_DOWNS; DOWNS; FUMBLE; INTERCEPTION; KICKOFF; MISSED_FG; MUFFED_FG; MUFFED_KICKOFF; MUFFED_PUNT; ONSIDE_KICK; OWN_KICKOFF; PUNT (Labels in the raw files; their meanings are UNDOCUMENTED (see below)) | 0% | `drive_start_transition` | 2 labels corrected (step 8) | Dictionary, `drive_start_transition`: "String indicating how the offense got the ball." The dictionary does not define the individual labels. Observed: 15 distinct values. |
| `after_takeaway` | Drive started after a takeaway | Yes/no | none | 0 = no, 1 = yes (Cleaning plan, step 9) | 0% | `drive_start_transition` | 1 when `start_type` is takeaway (step 9) | Defined in the cleaning plan, step 9. Observed: 0 to 1. |
| `yards_to_end_zone` | Yards to the opponent's end zone at the start of the drive | Whole number | Yards | 1 to 99 (Rules: the ball is between the goal lines) | 0% | `yardline_100` | Value on the first offensive row, before any penalty (step 11) | Dictionary, `yardline_100`: "Numeric distance in the number of yards from the opponent's endzone for the posteam." Observed: 1 to 99. |
| `field_band` | 10-yard band of the starting position | Ordered category | Yards to the end zone | 1 to 10; 11 to 20; 21 to 30; 31 to 40; 41 to 50; 51 to 60; 61 to 70; 71 to 80; 81 to 90; 91 to 99 (Cleaning plan, step 11 (written "1 to 10" so Excel does not read it as a date)) | 0% | `yardline_100` | `yards_to_end_zone` grouped in tens (step 11) | Defined in the cleaning plan, step 11. The CSV stores it as text, so set the order when reading it. Observed: 10 distinct values. |
| `score_margin` | Offense's score minus defense's score at the start of the drive | Whole number | Points | Any whole number (Rules: no limit on scores) | 0% | `score_differential` | Value on the first offensive row | Dictionary, `score_differential`: "Score differential between the posteam and defteam at the start of the play." Observed: -56 to 50. |
| `half_seconds_left` | Seconds left in the half at the start of the drive | Whole number | Seconds | 0 to 1,800; in overtime 0 to 600 (Rules: two 15-minute quarters per half, 10-minute regular season overtime) | 0% | `half_seconds_remaining` | Value on the first offensive row | Dictionary, `half_seconds_remaining`: "Numeric seconds remaining in the half." In overtime it counts down the overtime period. Observed: 0 to 1800. |
| `quarter` | Quarter at the start of the drive | Whole number | none | 1 to 4; 5 = overtime (Dictionary, `qtr`) | 0% | `qtr` | Value on the first offensive row | Dictionary, `qtr`: "Quarter of the game (5 is overtime)." Observed: 1 to 5. |
| `home_offense` | Offense is the home team | Yes/no | none | 0 = no, 1 = yes (Cleaning plan, step 18) | 0% | `posteam_type` | 1 when home (step 18); listed home team kept at neutral sites | Dictionary, `posteam_type`: "String indicating whether the posteam team is home or away." At 26 neutral-site games (529 drives) the listed home team is kept. Observed: 0 to 1. |
| `spread_offense` | Pregame point spread from the offense's side | Number | Points | Multiples of 0.5; positive means the offense was favored (Point spreads are quoted in half points) | 0% | `spread_line`, `posteam_type` | Sign flipped when the offense is the away team (step 17) | Dictionary, `spread_line`: "The closing spread line for the game. A positive number means the home team was favored by that many points, a negative number means the away team was favored by that many points. (Source: Pro-Football-Reference)" Observed: -20.5 to 20.5. |
| `points` | Points the offense scored on the drive | Whole number | Points | 0, 3, 6, 7, 8 (Rules: field goal 3; touchdown 6 plus 0, 1 or 2 on the try) | 0% | `total_home_score`, `total_away_score`, `posteam_score`, `touchdown`, `td_team`, `field_goal_result` | Offense's touchdown (with its try) or field goal, built from the plays (step 12) | Defined in the cleaning plan, step 12. Opponent points are not subtracted. The dictionary says `total_home_score` and `total_away_score` are the score "at the start of the play", but in the files they already include the play's points (true on all 4,556 made field goals). Observed: 0 to 8. |
| `touchdown` | Drive ended in the offense's touchdown | Yes/no | none | 0 = no, 1 = yes; 1 only with 6 to 8 points (Cleaning plan, step 13) | 0% | `touchdown`, `td_team` | Built from the plays (step 13) | Defined in the cleaning plan, step 13. Observed: 0 to 1. |
| `any_score` | Drive ended in a touchdown or field goal by the offense | Yes/no | none | 0 = no, 1 = yes; 1 exactly when points are above 0 (Cleaning plan, step 13) | 0% | `touchdown`, `td_team`, `field_goal_result` | Built from the plays (step 13) | Defined in the cleaning plan, step 13. Yes-or-no target of the classification problem. Observed: 0 to 1. |
| `turnover` | Drive ended with the offense losing the ball on an interception or fumble | Yes/no | none | 0 = no, 1 = yes; never 1 together with `touchdown` (Cleaning plan, step 14) | 0% | `interception`, `fumble_lost`, `touchdown`, `td_team` | Built from the plays (step 14) | Defined in the cleaning plan, step 14. Includes turnovers returned for a touchdown; turnovers on downs are not included. Observed: 0 to 1. |
| `first_play_deep` | First counted play was a pass thrown 20 or more air yards | Yes/no | none | 0 = no, 1 = yes (Cleaning plan, steps 15 and 16) | 0% | `play_type`, `air_yards` | Built from the first play that counted (steps 15 and 16) | Defined in the cleaning plan, steps 15 and 16. Means thrown, not called: first-play sacks have no air yards and are 0. Dictionary, `air_yards`: "Numeric value for distance in yards perpendicular to the line of scrimmage at where the targeted receiver either caught or didn't catch the ball." Observed: 0 to 1. |

## Categories of `start_detail` that the publisher does not define

The dictionary defines the column ("String indicating how the offense got the ball.") but none of its labels. Meanings are UNDOCUMENTED until Cole writes them.

| Label | Drives | Group in `start_type` | Meaning (Cole) |
|---|---|---|---|
| BLOCKED_FG | 25 | other |  |
| BLOCKED_FG,_DOWNS | 13 | other |  |
| BLOCKED_PUNT | 20 | other |  |
| BLOCKED_PUNT,_DOWNS | 10 | other |  |
| DOWNS | 1,426 | turnover_on_downs |  |
| FUMBLE | 1,141 | takeaway |  |
| INTERCEPTION | 1,699 | takeaway |  |
| KICKOFF | 13,195 | other |  |
| MISSED_FG | 602 | other |  |
| MUFFED_FG | 1 | takeaway |  |
| MUFFED_KICKOFF | 2 | takeaway |  |
| MUFFED_PUNT | 79 | takeaway |  |
| ONSIDE_KICK | 22 | other |  |
| OWN_KICKOFF | 1 | other |  |
| PUNT | 10,167 | other |  |
