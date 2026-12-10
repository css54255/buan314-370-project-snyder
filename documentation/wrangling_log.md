# Wrangling log

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Stacked the five season files (49,922 + 49,434 + 49,665 + 49,492 + 48,771 rows) | One set of rules applied once to all seasons | 247,284 | 247,284 plays | scripts/03_clean_data.R |
| 2 | Dropped 11,351 postseason rows | The problem statements cover regular seasons only | 247,284 | 235,933 plays | scripts/03_clean_data.R |
| 3 | Used `fixed_drive` to identify drives (29,569 drives) | Never missing, and mixes two teams' plays less often than `drive` | 235,933 | 235,933 plays | scripts/03_clean_data.R |
| 4 | Split drive 8 of 2023_12_PIT_CIN where the team changes (29,569 drives become 29,570) and numbered the drives in order | One drive number held a Cincinnati drive and a Pittsburgh drive | 235,933 | 235,933 plays | scripts/03_clean_data.R |
| 5 | Dropped 341 rows in 228 drives with no offensive play | The offense never ran a play, so there is no first snap, starting position or play call | 235,933 | 235,592 plays | scripts/03_clean_data.R |
| 6 | Combined the plays into one row per drive (235,592 plays in 29,342 drives; no drive removed) | The unit of analysis is a drive | 235,592 | 29,342 drives | scripts/03_clean_data.R |
| 7 | Dropped 939 drives where the offense only kneels | The team is running out the clock, not trying to score | 29,342 | 28,403 drives | scripts/03_clean_data.R |
| 8 | Corrected the start label of 2 drives: 2021_02_DEN_JAX drive 3 (PUNT to KICKOFF) and 2025_10_NO_CAR drive 16 (FUMBLE to DOWNS) | The play before each drive contradicts the label | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 9 | Created `after_takeaway` and the takeaway group of `start_type`: labels INTERCEPTION, FUMBLE, MUFFED_PUNT, MUFFED_KICKOFF and MUFFED_FG (2,922 drives) | A takeaway is an interception or lost fumble, including on special teams | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 10 | Created the other two groups of `start_type`: label DOWNS is turnover_on_downs (1,426 drives); all other labels are other (24,055 drives) | A blocked kick is a different event from a failed fourth-down try | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 11 | Took start-of-drive values from the first offensive row, before any penalty, and created `field_band` | This is where the drive really started | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 12 | Created `points`: the offense's own touchdown (with its extra point or two-point try) or field goal; 2 drives where the defense or kicking team scored get 0 | Points must be scored by the offense | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 13 | Created `touchdown` (yes on 6,462 drives) and `any_score` (yes on 11,018 drives) from the plays | Avoids `fixed_drive_result`, which is undocumented and missing on 2 drives | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 14 | Created `turnover`: any interception or lost fumble by the offense, including those returned for a touchdown, except 1 drive the offense still scored on (yes on 3,260 drives) | The offense lost the ball, whatever the defense did with it | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 15 | Created `first_play_deep` from the first play that counted (yes on 1,461 drives); 3 drives with only penalties get no | Records the play actually run | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 16 | Counted 698 first plays that were sacks, which have no air yards, as no deep pass thrown | Keeps every drive; the variable means deep passes thrown, not called | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 17 | Created `spread_offense`: flipped the sign of `spread_line` when the offense is the away team (14,218 drives) | Positive always means the offense is favored | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 18 | Created `home_offense`; kept the listed home team at neutral sites (529 drives) | Few drives, and no drive is lost | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 19 | Kept the 207 overtime drives; `quarter` is 5 for them | They are real regular season drives; seconds left refers to the overtime period | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 20 | Dropped 103 raw columns with names, player IDs, jersey numbers, coaches or play descriptions | Project rule: none of these go on GitHub | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 21 | Kept the 21 variables in the plan and left out the other raw columns (269 raw columns were left after step 20) | The analysis does not use the others; the raw files keep them | 28,403 | 28,403 drives | scripts/03_clean_data.R |
| 22 | Renamed the columns in plain English; stored yes/no variables as 0 and 1 and groups as categories | Readable names; the linear probability model needs 0 and 1 | 28,403 | 28,403 drives | scripts/03_clean_data.R |
