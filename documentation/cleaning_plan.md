# Cleaning plan (approved and carried out)

Written 2026-12-10 for Prompt 5.2 and carried out the same day by `scripts/03_clean_data.R` (Prompt 5.3); see `documentation/wrangling_log.md`. Problem numbers refer to `documentation/data_audit.md`.

**Decisions:** given by Cole on 2026-12-10. Option A was chosen for all 22 steps.

**How to fill this in:** write the letter of your choice (A, B or C) in "My decision" for every step. If you choose something other than the recommendation, add your reason in a few words; it will go into the wrangling log.

**About the counts:** they come from read-only checks of the raw files. Counts for steps 3 to 17 are regular season only, so some are smaller than in the audit, which includes the postseason. Counts for a step assume the recommended option was chosen in the steps before it.

## Part A. Steps that decide which rows are in the data

| Step | Problem | Evidence | Options and how many rows each affects | Recommended, and why | My decision |
|---|---|---|---|---|---|
| 1 | The data are in five season files | Same 372 columns in the same order; no repeated `game_id` + `play_id` | **A.** Stack them into one table: 247,284 rows. **B.** Clean each season separately and stack at the end: same rows, five times the steps. | **A.** One set of rules applied once. | A |
| 2 | The files include the postseason | 11,351 postseason rows in 65 games | **A.** Drop them: 235,933 rows stay. **B.** Keep them and add a regular season/postseason column: 0 rows dropped. | **A.** Your problem statements cover regular seasons only. | A |
| 3 | There are two drive numbers, and they disagree (problem 10) | They differ on 4,497 rows in 47 games. With `fixed_drive`, 1 drive has plays by both teams; with `drive`, 5 do | **A.** Use `fixed_drive`: 29,569 drives. **B.** Use `drive`: 29,493 drives; rows with no drive number (2,706) belong to none. | **A.** Never missing, and mixes two teams' plays less often. | A |
| 4 | One `fixed_drive` holds two teams' drives (problem 11) | 2023_12_PIT_CIN, drive 8: Cincinnati punts, then Pittsburgh runs 6 plays under the same number. The audit's other cases are two-point tries by the defense, not drives | **A.** Split it where the team changes: 1 drive becomes 2 (29,570 drives). **B.** Leave it: Pittsburgh's drive is lost inside Cincinnati's. **C.** Drop it: 1 drive. | **A.** Each team's drive gets its own row. | A |
| 5 | Some drives have no offensive play (problem 12) | 228 drives (341 rows) hold only kickoffs, two-point tries or end-of-period rows. Recorded results: End of half 190, Touchdown 33, Turnover 4, Opp touchdown 1 | **A.** Drop them: 29,342 drives stay. **B.** Keep them with starting position, first play and the other start-of-drive values marked missing: 228 drives. | **A.** The offense never ran a play, so there is no first snap, starting position or play call. Points on these drives did not come from the offense. | A |
| 6 | One row is a play, but you need one row per drive | 235,592 rows left after step 5 | **A.** Collapse to one row per drive, taking start-of-drive values from the first offensive row: 29,342 rows. **B.** Keep one row per play and repeat the drive's values on each: 235,592 rows, so long drives would count more. | **A.** Matches the unit in your proposal. Timeouts and end-of-period rows (problems 28, 29, 31) drop out here. | A |
| 7 | Drives where the offense only kneels | 939 drives: 161 after a takeaway, 208 after a turnover on downs, 570 other. 937 ended with the half or game. Share of each group: 5.2% of 3,083, 12.7% of 1,634, 2.3% of 24,625 | **A.** Drop them: 28,403 drives stay. **B.** Keep them as they are: 29,342 drives, 939 with 0 points. **C.** Keep them and add a yes/no column `kneel_only`, so results can be checked both ways: 29,342 drives. | **A.** The team is running out the clock, not trying to score, and the groups have very different shares of these drives. The play caller knows this at the first snap. **This choice is one of the most likely to change your results.** | A |

## Part B. Steps that define your variables

Counts in this part are for the 29,342 drives before step 7, unless stated otherwise.

| Step | Problem | Evidence | Options and how many drives each affects | Recommended, and why | My decision |
|---|---|---|---|---|---|
| 8 | Two drives have a start label that the play before contradicts | 2021_02_DEN_JAX drive 3 says PUNT but follows a kickoff. 2025_10_NO_CAR drive 16 says FUMBLE but follows a failed fourth down | **A.** Correct both labels to KICKOFF and DOWNS: 2 drives. **B.** Keep the drives and mark the label missing: 2. **C.** Drop the drives: 2. | **A.** The play before shows what happened. The second one would otherwise be counted as a takeaway. | A |
| 9 | What counts as a takeaway | `drive_start_transition` has 15 labels, and the data dictionary does not define them (UNDOCUMENTED, problem 23). After step 8: INTERCEPTION 1,822; FUMBLE 1,177; MUFFED_PUNT 81, MUFFED_KICKOFF 2, MUFFED_FG 1. The play before each of the 84 muffs is recorded as a lost fumble | **A.** INTERCEPTION + FUMBLE + the three MUFFED labels: 3,083 drives. **B.** INTERCEPTION + FUMBLE only: 2,999; the 84 muffs count as "other". **C.** INTERCEPTION + FUMBLE only where the play before was an offensive play: 2,926; also leaves out 73 fumbles lost on kick and punt returns. | **A.** Your proposal defines a takeaway as "interception or lost fumble", and the data record the muffs as lost fumbles. Choose **C** if you want only takeaways made by the defense, which is how your statement ends. | A. Includes special teams, because these turnovers still provide a huge momentum swing. |
| 10 | What counts as a turnover on downs | DOWNS 1,634 (after step 8). Another 23 are labeled as blocked kicks on downs (BLOCKED_FG,_DOWNS 13; BLOCKED_PUNT,_DOWNS 10). UNDOCUMENTED | **A.** DOWNS only: 1,634 drives. **B.** Add the blocked kicks: 1,657 drives. | **A.** A blocked kick is a different event from a failed fourth-down try. All other labels become "other": 24,625 drives. | A |
| 11 | Where a drive starts if its first row is a penalty | The first row is a penalty on 1,390 drives. Field position changes before the first counted play on 1,340 | **A.** Use the first row, before any penalty: 0 drives changed. **B.** Use the first counted play: 1,340 drives changed, 909 of them into a different 10-yard band. | **A.** This is where the drive really started and what is known when the offense takes the field. | A |
| 12 | Points on a drive must be built | Change in the offense's score from start to end of drive: 0, 2, 3, 6, 7 or 8. The 2 drives with 2 points are a safety and a returned two-point try, both scored by the defense or kicking team | **A.** Actual points from the offense's own touchdown (with its extra point or two-point try) or field goal: 0, 3, 6, 7 or 8. The 2 odd drives get 0. **B.** Full score change: those 2 drives keep 2 points. **C.** Fixed values, 7 for a touchdown and 3 for a field goal: changes 938 touchdown drives (639 with 6 points, 299 with 8). | **A.** Real points, scored by the offense, within the 0 to 8 in your proposal. Points scored by the opponent are not subtracted. | A |
| 13 | Touchdown and any score must be built | Offensive touchdowns 6,462; made field goals 4,556 | **A.** Yes/no from the plays: `touchdown` yes on 6,462, `any_score` yes on 11,018. **B.** Read them from `fixed_drive_result`: same counts, but that column is UNDOCUMENTED and missing on 2 drives (2022_08_LV_NO drive 5; 2022_14_PHI_NYG drive 5). | **A.** Same answer without relying on an undocumented column. | A |
| 14 | Whether the drive ended in a turnover must be built | Interception or lost fumble on an offensive play: 3,261 drives. `fixed_drive_result` says Turnover on only 2,994, because 266 returned for a touchdown are labeled "Opp touchdown". On 1 drive (2025_05_TEN_ARI) the interception was fumbled back and the offense scored | **A.** Any interception or lost fumble, except the 1 drive that ended in the offense's touchdown: 3,260 drives. **B.** The same, counting that drive too: 3,261. **C.** Only drives labeled Turnover: 2,994. | **A.** Includes turnovers returned for touchdowns, and the 1 exception did not end in a turnover. | A |
| 15 | What the "first play" is when there was a penalty | 1,390 drives open with a penalty row; 3 drives have only penalties and no counted play | **A.** The first play that counted: 1,461 deep passes. **B.** The first row, even if a penalty wiped it out: 1,385 deep passes; the 1,390 penalty rows count as "no". | **A.** Records the play actually run. The 3 drives with no counted play get "no". | A |
| 16 | Some first plays are passes with no air yards (problem 30) | 698 first plays, all sacks; 61 after a takeaway. The dictionary measures `air_yards` only to a targeted receiver | **A.** Count as "no deep pass thrown": 698 drives kept. **B.** Keep the drives and mark the value missing: 698 drives, which R leaves out of any regression using this variable. **C.** Drop the drives: 698. | **A.** Keeps every drive in the model. The variable then means deep passes **thrown**, not called, which is the limit already noted in your proposal. Of 3,083 takeaway drives, 126 have a deep first pass. | A |
| 17 | The point spread is written from the home team's side | `spread_line` is positive when the home team is favored | **A.** Flip the sign when the offense is the away team, so positive always means the offense is favored: 14,683 drives changed. **B.** Leave it: 0 changed, but the number means opposite things for home and away offenses. | **A.** One meaning on every row. | A |
| 18 | "Home" at neutral sites | 551 drives in 26 games at neutral sites still list a home team | **A.** Keep the listed home team: 0 changed. **B.** Keep the drives and mark home/away missing: 551. **C.** Drop the drives: 551. | **A.** Few drives, and no drive is lost. State it in the codebook. | A |
| 19 | Overtime has its own clock | 207 overtime drives, 19 after a takeaway. Seconds left runs from 8 to 600 and refers to the overtime period, not a half | **A.** Keep them, with a `quarter` column to identify them: 0 changed. **B.** Keep them and mark seconds left missing: 207. **C.** Drop them: 207. | **A.** They are real regular season drives. | A |

## Part C. Steps for columns

| Step | Problem | Evidence | Options and how many values each affects | Recommended, and why | My decision |
|---|---|---|---|---|---|
| 20 | Names, player IDs and play descriptions cannot go on GitHub | 103 withheld columns (players, IDs, jersey numbers, coaches, descriptions) | **A.** Drop all 103. **B.** Replace names and IDs with codes: 103 columns recoded, and the play descriptions would still name players. | **A.** Project rule, and no analysis variable needs them. | A |
| 21 | Most other columns are not used | 372 columns; your three statements need the variables listed below | **A.** Keep only the 21 variables below. **B.** Also carry over other game columns (weather, stadium and so on); these would first need the fixes for problems 9 and 15 to 19. | **A.** A short file that the codebook can fully explain. The raw files keep everything else. | A |
| 22 | Column names are unclear and types need setting | For example `posteam`, `yardline_100`, `score_differential` | **A.** Rename as below; store yes/no variables as 0 and 1 and groups as categories. **B.** Keep the raw names and store yes/no variables as text. | **A.** Names read in plain English, and 0/1 is what the linear probability model needs (problem 22). | A |

### Variables in the processed file if every recommendation is accepted

| New name | Meaning | From the raw column(s) | Type |
|---|---|---|---|
| `game_id` | Game; with `drive_number`, identifies the row | `game_id` | Text |
| `drive_number` | Drive within the game, numbered in order after step 4 | `fixed_drive`, `posteam` | Whole number |
| `season` | Season | `season` | Whole number |
| `week` | Week | `week` | Whole number |
| `offense` | Team with the ball | `posteam` | Category |
| `defense` | Other team | `defteam` | Category |
| `start_type` | takeaway, turnover_on_downs or other | `drive_start_transition` | Category |
| `start_detail` | The publisher's label after step 8 | `drive_start_transition` | Category |
| `after_takeaway` | Drive started after a takeaway | `drive_start_transition` | 0/1 |
| `yards_to_end_zone` | Yards to the end zone at the start | `yardline_100` | Whole number, 1 to 99 |
| `field_band` | 10-yard band of the start: 1-10, 11-20, ... 91-99 | `yardline_100` | Ordered category |
| `score_margin` | Offense's score minus defense's at the start | `score_differential` | Whole number |
| `half_seconds_left` | Seconds left in the half at the start | `half_seconds_remaining` | Whole number |
| `quarter` | Quarter at the start; 5 is overtime | `qtr` | Whole number |
| `home_offense` | Offense is the home team | `posteam_type` | 0/1 |
| `spread_offense` | Pregame point spread; positive means the offense is favored | `spread_line`, `posteam_type` | Number |
| `points` | Points the offense scored on the drive | `total_home_score`, `total_away_score`, `touchdown`, `td_team`, `field_goal_result` | Whole number |
| `touchdown` and `any_score` | Drive ended in the offense's touchdown; in a touchdown or field goal (two variables) | `touchdown`, `td_team`, `field_goal_result` | 0/1 |
| `turnover` | Drive ended in an interception or lost fumble | `interception`, `fumble_lost` | 0/1 |
| `first_play_deep` | First counted play was a pass thrown 20 or more air yards | `play_type`, `air_yards` | 0/1 |

None of the raw values behind the start-of-drive variables is missing on any of the 29,342 drives. The product of `after_takeaway` and `first_play_deep` is made inside the regression in Part 8, not stored.

## Problems that need no action

Your analysis does not use these columns, or the problem does not change the values it uses. They would be left as they are in the raw files.

| Problem numbers | Why no action is needed |
|---|---|
| 1, 2, 3, 5, 7, 8, 13 | `order_sequence`, timeouts, kick distance, passing yards, win probability and `drive_play_count` are not used |
| 4 | `yards_gained` on two-point tries is not used |
| 6 | The one clock jump is inside a drive, not at its start |
| 9, 15, 16, 17, 18, 19, 32 | Roof, temperature, wind, surface, stadium and weather are not used |
| 14 | The 2 rows are comments, not plays |
| 20, 21, 24, 25, 33 | Date, clock and time-of-day text columns are not used; the game clock is taken from the number column |
| 26, 27 | Empty and constant columns are not used |

Problems 10, 11, 12, 22, 23, 28, 29, 30 and 31 are handled in the steps above.

## Expected rows if you accept every recommendation

| After step | Rows before | Change | Rows after | One row is |
|---|---|---|---|---|
| 1. Stack the files | 0 | +247,284 | 247,284 | a play |
| 2. Regular season only | 247,284 | -11,351 | 235,933 | a play |
| 3. Use `fixed_drive` | 235,933 | 0 | 235,933 | a play |
| 4. Split one drive | 235,933 | 0 (29,569 drives become 29,570) | 235,933 | a play |
| 5. Drop drives with no offensive play | 235,933 | -341 (228 drives) | 235,592 | a play |
| 6. One row per drive | 235,592 | -206,250 (combined, not deleted) | 29,342 | a drive |
| 7. Drop kneel-only drives | 29,342 | -939 | 28,403 | a drive |
| 8 to 22. Variables and columns | 28,403 | 0 | 28,403 | a drive |

Final groups: 2,922 drives after a takeaway, 1,426 after a turnover on downs and 24,055 other, which add up to 28,403. Deep first passes: 126, 69 and 1,266. Option B or C in step 7 would keep all 29,342 drives.

The 29,341 drives in the proposal are these 29,342 before the split in step 4.
