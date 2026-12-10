# Data audit

Written by `scripts/02_audit_data.R` (Prompt 5.1). Do not edit by hand: running the script again replaces this file.

- **Data:** nflverse play-by-play, 2021-2025 seasons, five files stacked in memory: 247,284 rows and 372 columns.
- **One row:** one play (some rows are not plays, such as timeouts and the end of a quarter), identified by `game_id` and `play_id` together.
- **Report only:** nothing was fixed or dropped and no data file was saved.
- **Withheld:** 103 columns hold names of people (players and head coaches), player IDs, jersey numbers or play descriptions. Only their type, share missing and number of distinct values are shown.
- **Example rows** are the first three affected rows in file order, unless stated otherwise.

## Regular season and postseason

| Season | Regular season rows | Postseason rows | All rows | Regular season games | Postseason games | Regular season drives (fixed_drive) | Postseason drives (fixed_drive) |
|---|---|---|---|---|---|---|---|
| 2021 | 47,651 | 2,271 | 49,922 | 272 | 13 | 5,937 | 291 |
| 2022 | 47,157 | 2,277 | 49,434 | 271 | 13 | 5,955 | 268 |
| 2023 | 47,399 | 2,266 | 49,665 | 272 | 13 | 6,058 | 272 |
| 2024 | 47,274 | 2,218 | 49,492 | 272 | 13 | 5,875 | 271 |
| 2025 | 46,452 | 2,319 | 48,771 | 272 | 13 | 5,744 | 301 |
| **All** | 235,933 | 11,351 | 247,284 | 1,359 | 65 | 29,569 | 1,403 |

## Problems found

| No. | Group | Problem | Count |
|---|---|---|---|
| 1 | Duplicated identifiers | `order_sequence` repeated within a game | 12 rows |
| 2 | Impossible or implausible values | Timeouts remaining below 0 | 3 rows |
| 3 | Impossible or implausible values | Negative kick distance | 1 row |
| 4 | Impossible or implausible values | More yards gained than yards left to the end zone | 48 rows |
| 5 | Impossible or implausible values | Passing yards differ from yards gained | 3 rows |
| 6 | Impossible or implausible values | Game clock goes up from one row to the next | 1 row |
| 7 | Impossible or implausible values | `yac_wpa` exactly -1 | 11 rows |
| 8 | Impossible or implausible values | Running totals of win probability added beyond -1 to 1 | 3,453 rows |
| 9 | Impossible or implausible values | Temperature given for a game under a closed roof | 180 rows |
| 10 | Columns that disagree with each other | `drive` and `fixed_drive` give different drive numbers | 4,893 rows |
| 11 | Columns that disagree with each other | Drives (`fixed_drive`) with plays run by both teams | 30 drives |
| 12 | Columns that disagree with each other | Drives (`fixed_drive`) with no offensive play, punt or field goal try | 240 drives |
| 13 | Columns that disagree with each other | `drive_play_count` is 0 on a row that is a play | 4 rows |
| 14 | Columns that disagree with each other | Only one of `posteam` and `posteam_type` is filled in | 2 rows |
| 15 | Categories spelled more than one way | `surface` has both "grass" and "grass " (with a space at the end) | 16,231 rows |
| 16 | Categories spelled more than one way | `surface` is blank text instead of missing | 7,774 rows |
| 17 | Categories spelled more than one way | `stadium` and `game_stadium` name the stadium differently | 51,572 rows |
| 18 | Categories spelled more than one way | One `stadium_id` used for more than one stadium | 8 stadium IDs |
| 19 | Categories spelled more than one way | `weather` writes the same conditions in different ways | 8,297 rows |
| 20 | Columns stored as the wrong type | Dates and times stored as text | 5 columns |
| 21 | Columns stored as the wrong type | Clock times (minutes:seconds) stored as text | 4 columns |
| 22 | Columns stored as the wrong type | Yes/no columns stored as the numbers 0 and 1 | 82 columns |
| 23 | Columns the data dictionary does not explain | Category columns whose definition does not name all their categories | 7 columns |
| 24 | Columns the data dictionary does not explain | `drive_real_start_time` does not match its definition | 244,450 rows |
| 25 | Columns the data dictionary does not explain | `time_of_day` does not match its definition | 239,964 rows |
| 26 | Missing values and empty columns | Columns that are entirely missing | 6 columns |
| 27 | Missing values and empty columns | Columns with the same value on every filled row | 7 columns |
| 28 | Missing values and empty columns | No team in possession | 13,538 rows |
| 29 | Missing values and empty columns | No play type | 7,226 rows |
| 30 | Missing values and empty columns | Pass plays with no air yards | 7,380 rows |
| 31 | Missing values and empty columns | No record of how the drive started | 2,832 rows |
| 32 | Missing values and empty columns | No temperature or wind for an outdoor or open-roof game | 26,625 rows |
| 33 | Missing values and empty columns | `end_clock_time` is missing for the whole 2021 season | 49,922 rows |

## Details and example rows

### Duplicated identifiers

**1. `order_sequence` repeated within a game: 12 rows**

Columns: order_sequence. The count includes every row that shares its number with another row of the same game. `play_id` is still different on these rows, so the identifier is not affected.

| game_id | play_id | order_sequence | play_type | play_type_nfl |
|---|---|---|---|---|
| 2021_08_NE_LAC | 3642 | 3449 | no_play | TIMEOUT |
| 2021_08_NE_LAC | 3671 | 3449 | pass | PASS |
| 2021_08_NE_LAC | 3737 | 3449 | run | RUSH |

### Impossible or implausible values

**2. Timeouts remaining below 0: 3 rows**

Columns: away_timeouts_remaining, defteam_timeouts_remaining. All in 1 game(s).

| game_id | play_id | play_type | away_timeouts_remaining | defteam_timeouts_remaining |
|---|---|---|---|---|
| 2025_20_BUF_DEN | 4977 | no_play | -1 | (missing) |
| 2025_20_BUF_DEN | 4921 | field_goal | -1 | -1 |
| 2025_20_BUF_DEN | 4986 | (missing) | -1 | -1 |

**3. Negative kick distance: 1 row**

Columns: kick_distance. There is only one such row, so only one example can be shown.

| game_id | play_id | play_type | yardline_100 | kick_distance |
|---|---|---|---|---|
| 2022_03_BUF_MIA | 3846 | punt | 99 | -1 |

**4. More yards gained than yards left to the end zone: 48 rows**

Columns: yards_gained, yardline_100. 48 of the 48 are successful two-point tries.

| game_id | play_id | play_type | yardline_100 | yards_gained | two_point_attempt | two_point_conv_result |
|---|---|---|---|---|---|---|
| 2021_01_CLE_KC | 376 | run | 1 | 2 | 1 | success |
| 2021_01_PHI_ATL | 2486 | run | 1 | 2 | 1 | success |
| 2021_04_CLE_MIN | 1748 | pass | 1 | 2 | 1 | success |

**5. Passing yards differ from yards gained: 3 rows**

Columns: passing_yards, yards_gained.

| game_id | play_id | play_type | yards_gained | passing_yards | fumble | lateral_reception |
|---|---|---|---|---|---|---|
| 2023_16_BUF_LAC | 4111 | pass | 5 | 8 | 0 | 1 |
| 2024_04_NE_SF | 3004 | pass | 4 | 7 | 0 | 1 |
| 2025_04_NYJ_MIA | 4180 | pass | 11 | 28 | 0 | 1 |

**6. Game clock goes up from one row to the next: 1 row**

Columns: game_seconds_remaining, time. Overtime is left out because the clock restarts there. Shown with the row before and the row after it.

| game_id | play_id | qtr | time | game_seconds_remaining | play_type |
|---|---|---|---|---|---|
| 2025_03_NYJ_TB | 4761 | 4 | 01:31 | 91 | pass |
| 2025_03_NYJ_TB | 4808 | 4 | 01:41 | 101 | no_play |
| 2025_03_NYJ_TB | 4796 | 4 | 01:41 | 101 | pass |

**7. `yac_wpa` exactly -1: 11 rows**

Columns: yac_wpa. This would mean one play's yards after the catch moved the chance of winning by a full 100 percentage points.

| game_id | play_id | qtr | time | play_type | wpa | air_wpa | yac_wpa |
|---|---|---|---|---|---|---|---|
| 2021_04_WAS_ATL | 4539 | 4 | 00:01 | pass | -0.202 | 0.798 | -1 |
| 2022_02_MIA_BAL | 4105 | 4 | 00:04 | pass | -0.155 | 0.845 | -1 |
| 2022_16_HOU_TEN | 3856 | 4 | 00:05 | pass | -0.163 | 0.837 | -1 |

**8. Running totals of win probability added beyond -1 to 1: 3,453 rows**

Columns: total_home_raw_air_wpa, total_home_raw_yac_wpa, total_home_pass_wpa, total_home_rush_wpa, total_home_comp_air_wpa, total_home_comp_yac_wpa. Flagged for information: the dictionary calls these cumulative totals, and a running total can pass 1. The matching away-team columns mirror these.

| game_id | play_id | total_home_raw_air_wpa | total_home_raw_yac_wpa | total_home_pass_wpa |
|---|---|---|---|---|
| 2021_02_KC_BAL | 3770 | 0.455 | -1.023 | -0.707 |
| 2021_02_KC_BAL | 3794 | 0.455 | -1.023 | -0.707 |
| 2021_02_KC_BAL | 3831 | 0.455 | -1.023 | -0.707 |

**9. Temperature given for a game under a closed roof: 180 rows**

Columns: temp, roof. 1 game(s). The dictionary says `temp` is only for outdoor or open-roof games.

| game_id | play_id | stadium | roof | temp | wind |
|---|---|---|---|---|---|
| 2025_10_ATL_IND | 1 | Olympic Stadium | closed | 46 | 2 |
| 2025_10_ATL_IND | 39 | Olympic Stadium | closed | 46 | 2 |
| 2025_10_ATL_IND | 62 | Olympic Stadium | closed | 46 | 2 |

### Columns that disagree with each other

**10. `drive` and `fixed_drive` give different drive numbers: 4,893 rows**

Columns: drive, fixed_drive. In 50 games.

| game_id | play_id | drive | fixed_drive | posteam | play_type |
|---|---|---|---|---|---|
| 2021_02_DEN_JAX | 725 | 4 | 3 | JAX | kickoff |
| 2021_02_DEN_JAX | 740 | 4 | 3 | JAX | pass |
| 2021_02_DEN_JAX | 764 | 4 | 3 | JAX | (missing) |

**11. Drives (`fixed_drive`) with plays run by both teams: 30 drives**

Columns: fixed_drive, posteam. 35 plays in these drives belong to a different team from the drive's first play; 29 of them are two-point tries. The examples are those plays.

| game_id | play_id | fixed_drive | fixed_drive_result | posteam | play_type | two_point_attempt |
|---|---|---|---|---|---|---|
| 2021_06_DAL_NE | 3834 | 19 | Opp touchdown | DAL | pass | 1 |
| 2021_08_NE_LAC | 3279 | 19 | Opp touchdown | NE | pass | 1 |
| 2021_10_ATL_DAL | 2007 | 10 | Opp touchdown | DAL | run | 1 |

**12. Drives (`fixed_drive`) with no offensive play, punt or field goal try: 240 drives**

Columns: fixed_drive, play_type. 227 of these are regular season drives. Recorded results: End of half (203); Touchdown (30); Turnover (4); Safety (2); Opp touchdown (1). The examples show the first row of each drive.

| game_id | play_id | fixed_drive | fixed_drive_result | play_type | qtr | time |
|---|---|---|---|---|---|---|
| 2021_01_PHI_ATL | 2500 | 9 | End of half | kickoff | 2 | 00:02 |
| 2021_01_SF_DET | 2085 | 12 | End of half | kickoff | 2 | 00:03 |
| 2021_02_DAL_LAC | 4166 | 16 | End of half | (missing) | 4 | 00:00 |

**13. `drive_play_count` is 0 on a row that is a play: 4 rows**

Columns: drive_play_count. In total 273 rows have a count of 0.

| game_id | play_id | drive | fixed_drive | play_type | drive_play_count |
|---|---|---|---|---|---|
| 2021_02_DEN_JAX | 3616 | 20 | 20 | pass | 0 |
| 2021_12_LV_DAL | 2854 | 16 | 16 | run | 0 |
| 2021_12_MIN_SF | 2706 | 17 | 17 | pass | 0 |

**14. Only one of `posteam` and `posteam_type` is filled in: 2 rows**

Columns: posteam, posteam_type. Only 2 such rows exist.

| game_id | play_id | posteam | posteam_type | play_type | play_type_nfl |
|---|---|---|---|---|---|
| 2025_01_CAR_JAX | 1282 | (missing) | home | (missing) | COMMENT |
| 2025_01_CAR_JAX | 1303 | (missing) | away | (missing) | COMMENT |

### Categories spelled more than one way

**15. `surface` has both "grass" and "grass " (with a space at the end): 16,231 rows**

Columns: surface. 93 games. The other spelling, "grass", is on 112,614 rows. Text columns with stray spaces: surface.

| game_id | play_id | stadium | surface |
|---|---|---|---|
| 2021_01_ARI_TEN | 1 | Nissan Stadium | "grass " |
| 2021_01_CLE_KC | 1 | GEHA Field at Arrowhead Stadium | "grass " |
| 2021_01_DAL_TB | 1 | Raymond James Stadium | "grass " |

**16. `surface` is blank text instead of missing: 7,774 rows**

Columns: surface. 44 games. These rows do not count as missing in the profile. Text columns with blank text: surface.

| game_id | play_id | stadium | surface |
|---|---|---|---|
| 2022_04_MIN_NO | 1 | Tottenham Hotspur Stadium | (blank text) |
| 2022_05_NYG_GB | 1 | Tottenham Hotspur Stadium | (blank text) |
| 2022_07_KC_SF | 1 | Levi's® Stadium | (blank text) |

**17. `stadium` and `game_stadium` name the stadium differently: 51,572 rows**

Columns: stadium, game_stadium. 299 games, 19 different pairs of names. Some pairs are two names for one stadium; others are different places (for example, a game played abroad).

| game_id | play_id | stadium_id | stadium | game_stadium |
|---|---|---|---|---|
| 2021_01_GB_NO | 1 | JAX00 | EverBank Stadium | TIAA Bank Stadium |
| 2021_01_LAC_WAS | 1 | WAS00 | Northwest Stadium | FedExField |
| 2021_01_MIN_CIN | 1 | CIN00 | Paycor Stadium | Paul Brown Stadium |

**18. One `stadium_id` used for more than one stadium: 8 stadium IDs**

Columns: stadium_id, stadium. 1,406 rows in 8 games carry an ID whose other games were at a different stadium.

| game_id | play_id | stadium_id | stadium | game_stadium | location |
|---|---|---|---|---|---|
| 2024_10_NYG_CAR | 1 | GER00 | FC Bayern Munich Stadium | Allianz Arena | Neutral |
| 2025_01_KC_LAC | 1 | LAX01 | Arena Corinthians | SoFi Stadium | Neutral |
| 2025_04_MIN_PIT | 1 | PIT00 | Croke Park | Acrisure Stadium | Neutral |

**19. `weather` writes the same conditions in different ways: 8,297 rows**

Columns: weather. The column is free text. The count is rows whose conditions differ from a more common spelling only in capitals, spaces or punctuation (48 games, 11 extra spellings), such as "Mostly sunny" and "Mostly Sunny". Other wordings, such as "Indoors" and "N/A (Indoors)", are not counted. Each example is a different spelling. Columns where two whole values match once capitals, spaces and punctuation are ignored: weather, surface.

| game_id | play_id | roof | weather |
|---|---|---|---|
| 2021_03_LAC_KC | 1 | outdoors | clear Temp: 81° F, Humidity: 35%, Wind: 20 S mph |
| 2021_05_GB_CIN | 1 | outdoors | Partly sunny Temp: 80° F, Humidity: 57%, Wind: S 8 mph, gusts to 12 mph |
| 2021_05_NYJ_ATL | 1 | outdoors | Mostly cloudy Temp: 63° F, Humidity: 79%, Wind: NNW 7 mph |

### Columns stored as the wrong type

**20. Dates and times stored as text: 5 columns**

Columns: game_date, start_time, time_of_day, end_clock_time, drive_real_start_time. `start_time` also writes the date differently (month/day/2-digit year) from the other columns.

| game_id | play_id | game_date | start_time | time_of_day | end_clock_time | drive_real_start_time |
|---|---|---|---|---|---|---|
| 2022_01_BAL_NYJ | 43 | 2022-09-11 | 9/11/22, 13:05:56 | 2022-09-11T17:05:56.987Z | 2022-09-11T17:06:05.433Z | 2022-09-11T17:05:56.987Z |
| 2022_01_BAL_NYJ | 68 | 2022-09-11 | 9/11/22, 13:05:56 | 2022-09-11T17:06:37.827Z | 2022-09-11T17:06:44.890Z | 2022-09-11T17:05:56.987Z |
| 2022_01_BAL_NYJ | 89 | 2022-09-11 | 9/11/22, 13:05:56 | 2022-09-11T17:07:04.757Z | 2022-09-11T17:07:08.393Z | 2022-09-11T17:05:56.987Z |

**21. Clock times (minutes:seconds) stored as text: 4 columns**

Columns: time, drive_time_of_possession, drive_game_clock_start, drive_game_clock_end. The game clock is also available as a number in `quarter_seconds_remaining`, `half_seconds_remaining` and `game_seconds_remaining`.

| game_id | play_id | time | drive_time_of_possession | drive_game_clock_start | drive_game_clock_end |
|---|---|---|---|---|---|
| 2021_01_ARI_TEN | 40 | 15:00 | 1:33 | 15:00 | 13:27 |
| 2021_01_ARI_TEN | 55 | 15:00 | 1:33 | 15:00 | 13:27 |
| 2021_01_ARI_TEN | 76 | 14:23 | 1:33 | 15:00 | 13:27 |

**22. Yes/no columns stored as the numbers 0 and 1: 82 columns**

Columns: marked "only 0 and/or 1" in the profile. Only a problem if they should be labeled categories. Three of them are shown.

| game_id | play_id | shotgun | touchdown | interception |
|---|---|---|---|---|
| 2021_01_ARI_TEN | 40 | 0 | 0 | 0 |
| 2021_01_ARI_TEN | 55 | 0 | 0 | 0 |
| 2021_01_ARI_TEN | 76 | 1 | 0 | 0 |

### Columns the data dictionary does not explain

**23. Category columns whose definition does not name all their categories: 7 columns**

Columns: listed in the table. The column has a definition, but at least one category in the data is not named in it. Three example categories are given per column instead of example rows.

| Column | Publisher's definition | Categories in the data | Not named in the definition | Examples of those |
|---|---|---|---|---|
| `replay_or_challenge_result` | String indicating the result of the replay or challenge. |  2 |  2 | reversed; upheld |
| `penalty_type` | String indicating the penalty type of the first penalty in the given play. Will be `NA` if `desc` is missing the type. | 58 | 58 | Offensive Holding; False Start; Unnecessary Roughness |
| `play_type_nfl` | Play type as listed in the NFL source. Slightly different to the regular play_type variable. | 18 | 18 | GAME_START; KICK_OFF; RUSH |
| `fixed_drive_result` | Manually created drive result. |  9 |  9 | Punt; Field goal; Turnover |
| `drive_start_transition` | String indicating how the offense got the ball. | 15 | 15 | KICKOFF; PUNT; FUMBLE |
| `drive_end_transition` | String indicating how the offense lost the ball. | 15 | 15 | PUNT; FIELD_GOAL; FUMBLE |
| `surface` | What type of ground the game was played on. (Source: Pro-Football-Reference) |  6 |  6 | grass; matrixturf; fieldturf |

**24. `drive_real_start_time` does not match its definition: 244,450 rows**

Columns: drive_real_start_time. Definition: "Local day time when the drive started (currently not used by the NFL and therefore mostly 'NA')." In the files it is filled in on 244,450 rows and the values end in Z, the usual mark for UTC, not local time.

| game_id | play_id | game_date | start_time | drive_real_start_time |
|---|---|---|---|---|
| 2021_01_ARI_TEN | 40 | 2021-09-12 | 9/12/21, 13:05:55 | 2021-09-12T17:05:55Z |
| 2021_01_ARI_TEN | 55 | 2021-09-12 | 9/12/21, 13:05:55 | 2021-09-12T17:05:55Z |
| 2021_01_ARI_TEN | 76 | 2021-09-12 | 9/12/21, 13:05:55 | 2021-09-12T17:05:55Z |

**25. `time_of_day` does not match its definition: 239,964 rows**

Columns: time_of_day. Definition: "Time of day of play in UTC "HH:MM:SS" format. Available 2011 and beyond with source "nfl"." The values hold the date as well as the time.

| game_id | play_id | game_date | time_of_day |
|---|---|---|---|
| 2021_01_ARI_TEN | 40 | 2021-09-12 | 2021-09-12T17:05:55Z |
| 2021_01_ARI_TEN | 55 | 2021-09-12 | 2021-09-12T17:06:37Z |
| 2021_01_ARI_TEN | 76 | 2021-09-12 | 2021-09-12T17:07:14Z |

### Missing values and empty columns

**26. Columns that are entirely missing: 6 columns**

Columns: lateral_sack_player_id, lateral_sack_player_name, tackle_for_loss_2_player_id, tackle_for_loss_2_player_name, st_play_type, end_yard_line. Player columns are left out of the examples.

| game_id | play_id | st_play_type | end_yard_line |
|---|---|---|---|
| 2021_01_ARI_TEN | 1 | (missing) | (missing) |
| 2021_01_ARI_TEN | 40 | (missing) | (missing) |
| 2021_01_ARI_TEN | 55 | (missing) | (missing) |

**27. Columns with the same value on every filled row: 7 columns**

Columns: tackle_with_assist_2_player_id, tackle_with_assist_2_player_name, tackle_with_assist_2_team, defensive_extra_point_attempt, defensive_extra_point_conv, play_clock, play_deleted. The `tackle_with_assist_2_...` columns are filled on only 1 row(s), shown first. Player columns are left out of the examples.

| game_id | play_id | tackle_with_assist_2_team | defensive_extra_point_attempt | defensive_extra_point_conv | play_clock | play_deleted |
|---|---|---|---|---|---|---|
| 2022_09_LAC_ATL | 2183 | ATL | 0 | 0 | 0 | 0 |
| 2021_01_ARI_TEN | 40 | (missing) | 0 | 0 | 0 | 0 |
| 2021_01_ARI_TEN | 55 | (missing) | 0 | 0 | 0 | 0 |

**28. No team in possession: 13,538 rows**

Columns: posteam, defteam, score_differential. Row types (`play_type_nfl`): TIMEOUT (10,596); END_QUARTER (1,516); GAME_START (1,424); COMMENT (2).

| game_id | play_id | posteam | play_type | play_type_nfl | score_differential |
|---|---|---|---|---|---|
| 2021_01_ARI_TEN | 1 | (missing) | (missing) | GAME_START | (missing) |
| 2021_01_ARI_TEN | 326 | (missing) | no_play | TIMEOUT | (missing) |
| 2021_01_ARI_TEN | 582 | (missing) | no_play | TIMEOUT | (missing) |

**29. No play type: 7,226 rows**

Columns: play_type. Row types (`play_type_nfl`): END_QUARTER (4,361); END_GAME (1,424); GAME_START (1,424); COMMENT (17).

| game_id | play_id | play_type | play_type_nfl | posteam | fixed_drive |
|---|---|---|---|---|---|
| 2021_01_ARI_TEN | 1 | (missing) | GAME_START | (missing) | 1 |
| 2021_01_ARI_TEN | 1109 | (missing) | END_QUARTER | ARI | 8 |
| 2021_01_ARI_TEN | 2391 | (missing) | END_QUARTER | (missing) | 12 |

**30. Pass plays with no air yards: 7,380 rows**

Columns: air_yards. 7,380 of 101,879 pass plays; 6,874 of them are sacks.

| game_id | play_id | play_type | sack | air_yards | yards_gained |
|---|---|---|---|---|---|
| 2021_01_ARI_TEN | 494 | pass | 1 | (missing) | -14 |
| 2021_01_ARI_TEN | 911 | pass | 1 | (missing) | -6 |
| 2021_01_ARI_TEN | 1053 | pass | 1 | (missing) | -8 |

**31. No record of how the drive started: 2,832 rows**

Columns: drive_start_transition and the other `drive_...` columns. 29 of these rows are plays (pass, run, field_goal, punt, qb_kneel, qb_spike).

| game_id | play_id | drive | fixed_drive | play_type | play_type_nfl | drive_start_transition |
|---|---|---|---|---|---|---|
| 2021_01_ARI_TEN | 1 | (missing) | 1 | (missing) | GAME_START | (missing) |
| 2021_01_BAL_LV | 1 | (missing) | 1 | (missing) | GAME_START | (missing) |
| 2021_01_BAL_LV | 2124 | (missing) | 11 | (missing) | END_QUARTER | (missing) |

**32. No temperature or wind for an outdoor or open-roof game: 26,625 rows**

Columns: temp, wind. 152 games; by season: 2021 (11); 2022 (91); 2023 (41); 2024 (5); 2025 (4).

| game_id | play_id | season | roof | temp | wind |
|---|---|---|---|---|---|
| 2021_01_PHI_ATL | 1 | 2021 | open | (missing) | (missing) |
| 2021_03_PHI_DAL | 1 | 2021 | open | (missing) | (missing) |
| 2021_04_WAS_ATL | 1 | 2021 | open | (missing) | (missing) |

**33. `end_clock_time` is missing for the whole 2021 season: 49,922 rows**

Columns: end_clock_time. 49,922 rows of 49,922 in 2021.

| game_id | play_id | season | end_clock_time |
|---|---|---|---|
| 2021_01_ARI_TEN | 1 | 2021 | (missing) |
| 2021_01_ARI_TEN | 40 | 2021 | (missing) |
| 2021_01_ARI_TEN | 55 | 2021 | (missing) |

## Checks that found no problem

- Repeated `game_id` + `play_id`: 0 rows.
- Rows identical in every column other than `play_id` and `order_sequence`: 0.
- Game dates outside their own season (September to the following February): 0 rows. First date 2021-09-09, last date 2026-02-08.
- `start_time` on a different day from `game_date`: 0 rows.
- Columns missing from the data dictionary: 0 of 372. Columns with an empty definition: 0. Columns stored as a different type (text or number) from the dictionary: 0.
- Last running score different from the final score: 0 rows.
- `result` not equal to home score minus away score: 0 rows. `score_differential` not equal to the two teams' scores: 0 rows.
- Possession team not one of the two teams in the game: 0 rows. `posteam_type` (home/away) wrong for the team: 0 rows.
- Yards to the end zone outside 1-99: 0 rows. Down outside 1-4: 0 rows. Seconds left in the half outside 0-1,800: 0 rows.
- Missing point spread (`spread_line`): 0 rows. Games with more than one spread: 0.
- Drives with more than one `fixed_drive_result`: 0.

## Profile of every column

Distinct values do not count missing values. Numbers are rounded to four significant digits. For text columns and 0/1 columns, up to five of the most common values are shown.

| Column | Type | Share missing | Distinct values | Minimum | Median | Mean | Maximum | Most common values (counts) |
|---|---|---|---|---|---|---|---|---|
| `play_id` | number | 0% | 5,125 | 1 | 2,125 | 2,143 | 5,523 |  |
| `game_id` | text | 0% | 1,424 |  |  |  |  | 2022_15_IND_MIN (240); 2021_18_LAC_LV (225); 2021_03_MIA_LV (224); 2021_12_LV_DAL (222); 2025_02_NYG_DAL (221) |
| `old_game_id` | text | 0% | 1,424 |  |  |  |  | 2022121700 (240); 2022010915 (225); 2021092610 (224); 2021112501 (222); 2025091402 (221) |
| `home_team` | text | 0% | 32 |  |  |  |  | KC (9,028); PHI (8,703); BUF (8,554); TB (8,248); BAL (7,997) |
| `away_team` | text | 0% | 32 |  |  |  |  | LA (8,766); SF (8,548); GB (8,089); CIN (8,045); NYG (8,019) |
| `season_type` | text | 0% | 2 |  |  |  |  | REG (235,933); POST (11,351) |
| `week` | whole number | 0% | 22 | 1 | 10 | 9.937 | 22 |  |
| `posteam` | text | 5.5% | 32 |  |  |  |  | KC (8,110); PHI (7,917); BUF (7,900); DAL (7,737); LA (7,708) |
| `posteam_type` | text | 5.5% | 2 |  |  |  |  | home (117,782); away (115,966) |
| `defteam` | text | 5.5% | 32 |  |  |  |  | KC (7,942); LA (7,832); PHI (7,733); SF (7,699); SEA (7,619) |
| `side_of_field` | text | 7.2% | 33 |  |  |  |  | KC (7,517); PHI (7,382); NYG (7,349); TB (7,327); LA (7,320) |
| `yardline_100` | number | 7.1% | 99 | 1 | 49 | 48.07 | 99 |  |
| `game_date` | text | 0% | 315 |  |  |  |  | 2022-09-11 (2,528); 2022-01-02 (2,521); 2021-10-03 (2,512); 2021-10-10 (2,487); 2023-10-29 (2,477) |
| `quarter_seconds_remaining` | number | <0.1% | 901 | 0 | 389 | 409.2 | 900 |  |
| `half_seconds_remaining` | number | <0.1% | 1,801 | 0 | 784 | 803.7 | 1,800 |  |
| `game_seconds_remaining` | number | <0.1% | 3,600 | 0 | 1,800 | 1,702 | 3,600 |  |
| `game_half` | text | 0% | 3 |  |  |  |  | Half1 (123,394); Half2 (122,094); Overtime (1,796) |
| `quarter_end` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.01764 | 1 | 0 (242,923); 1 (4,361) |
| `drive` | number | 1.1% | 35 | 1 | 11 | 11.36 | 35 |  |
| `sp` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.07472 | 1 | 0 (228,807); 1 (18,477) |
| `qtr` | number | 0% | 5 | 1 | 3 | 2.571 | 5 |  |
| `down` | number | 16.0% | 4 | 1 | 2 | 2.001 | 4 |  |
| `goal_to_go` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.05094 | 1 | 0 (234,687); 1 (12,597) |
| `time` | text | <0.1% | 901 |  |  |  |  | 15:00 (8,760); 00:00 (5,778); 02:00 (2,567); 14:55 (717); 01:55 (652) |
| `yrdln` | text | 0.7% | 1,569 |  |  |  |  | MID 50 (2,987); SF 35 (853); BUF 35 (843); DAL 35 (841); KC 35 (831) |
| `ydstogo` | number | 0% | 42 | 0 | 9 | 7.114 | 43 |  |
| `ydsnet` | number | 1.1% | 127 | -35 | 43 | 41.3 | 99 |  |
| `desc` | text | 0% | 225,361 |  |  |  |  | (withheld) |
| `play_type` | text | 2.9% | 9 |  |  |  |  | pass (101,879); run (74,605); no_play (23,495); kickoff (14,475); punt (10,994) |
| `yards_gained` | number | 3.0% | 122 | -34 | 1 | 3.999 | 98 |  |
| `shotgun` | number (only 0 and/or 1) | 0% | 2 | 0 | 1 | 0.524 | 1 | 1 (129,587); 0 (117,697) |
| `no_huddle` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.08172 | 1 | 0 (227,077); 1 (20,207) |
| `qb_dropback` | number (only 0 and/or 1) | 2.9% | 2 | 0 | 0 | 0.4464 | 1 | 0 (132,893); 1 (107,165) |
| `qb_kneel` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.00888 | 1 | 0 (245,088); 1 (2,196) |
| `qb_spike` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.0015 | 1 | 0 (246,913); 1 (371) |
| `qb_scramble` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.02287 | 1 | 0 (241,629); 1 (5,655) |
| `pass_length` | text | 61.8% | 2 |  |  |  |  | short (77,476); deep (17,021) |
| `pass_location` | text | 61.8% | 3 |  |  |  |  | right (38,799); left (35,621); middle (20,077) |
| `air_yards` | number | 61.6% | 85 | -20 | 5 | 7.746 | 65 |  |
| `yards_after_catch` | number | 75.2% | 91 | -11 | 3 | 5.203 | 87 |  |
| `run_location` | text | 70.1% | 3 |  |  |  |  | left (27,659); right (26,987); middle (19,206) |
| `run_gap` | text | 77.9% | 3 |  |  |  |  | end (19,149); guard (18,320); tackle (17,174) |
| `field_goal_result` | text | 97.7% | 3 |  |  |  |  | made (4,770); missed (718); blocked (106) |
| `kick_distance` | number | 84.8% | 86 | -1 | 51 | 49.26 | 84 |  |
| `extra_point_result` | text | 97.4% | 3 |  |  |  |  | good (6,118); failed (272); blocked (48) |
| `two_point_conv_result` | text | 99.7% | 2 |  |  |  |  | failure (364); success (334) |
| `home_timeouts_remaining` | number | 0% | 4 | 0 | 3 | 2.561 | 3 |  |
| `away_timeouts_remaining` | number | 0% | 5 | -1 | 3 | 2.547 | 3 |  |
| `timeout` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.04583 | 1 | 0 (228,785); 1 (10,988) |
| `timeout_team` | text | 95.6% | 32 |  |  |  |  | GB (420); CIN (398); DEN (388); LA (386); BUF (385) |
| `td_team` | text | 97.1% | 32 |  |  |  |  | BUF (331); PHI (293); DET (289); KC (279); SF (278) |
| `td_player_name` | text | 97.1% | 964 |  |  |  |  | (withheld) |
| `td_player_id` | text | 97.1% | 994 |  |  |  |  | (withheld) |
| `posteam_timeouts_remaining` | number | 5.5% | 4 | 0 | 3 | 2.597 | 3 |  |
| `defteam_timeouts_remaining` | number | 5.5% | 5 | -1 | 3 | 2.608 | 3 |  |
| `total_home_score` | number | 0% | 59 | 0 | 10 | 11.87 | 70 |  |
| `total_away_score` | number | 0% | 49 | 0 | 10 | 10.79 | 51 |  |
| `posteam_score` | number | 5.5% | 59 | 0 | 9 | 10.47 | 70 |  |
| `defteam_score` | number | 5.5% | 55 | 0 | 10 | 11.77 | 70 |  |
| `score_differential` | number | 5.5% | 101 | -56 | 0 | -1.308 | 55 |  |
| `posteam_score_post` | number | 5.5% | 59 | 0 | 9 | 10.73 | 70 |  |
| `defteam_score_post` | number | 5.5% | 56 | 0 | 10 | 11.78 | 70 |  |
| `score_differential_post` | number | 5.5% | 104 | -56 | 0 | -1.052 | 56 |  |
| `no_score_prob` | number | <0.1% | 206,506 | 0 | 0.02427 | 0.1144 | 1 |  |
| `opp_fg_prob` | number | <0.1% | 206,331 | 0 | 0.08931 | 0.08835 | 0.374 |  |
| `opp_safety_prob` | number | <0.1% | 206,331 | 0 | 0.001092 | 0.001893 | 0.1698 |  |
| `opp_td_prob` | number | <0.1% | 206,331 | 0 | 0.1168 | 0.1276 | 0.5466 |  |
| `fg_prob` | number | <0.1% | 206,505 | 0 | 0.2352 | 0.2499 | 0.9945 |  |
| `safety_prob` | number | <0.1% | 206,331 | 0 | 0.002584 | 0.002699 | 0.02345 |  |
| `td_prob` | number | <0.1% | 206,331 | 0 | 0.3399 | 0.3135 | 0.9196 |  |
| `extra_point_prob` | number | 0% | 23 | 0 | 0 | 0.02464 | 0.9882 |  |
| `two_point_conversion_prob` | number | 0% | 4 | 0 | 0 | 0.001387 | 0.58 |  |
| `ep` | number | 1.2% | 209,017 | -3.33 | 1.373 | 1.598 | 6.222 |  |
| `epa` | number | 1.2% | 213,235 | -11.14 | 0 | -0.007549 | 7.217 |  |
| `total_home_epa` | number | 0% | 220,763 | -44.03 | -0.1002 | -0.005349 | 52.73 |  |
| `total_away_epa` | number | 0% | 220,763 | -52.73 | 0.1002 | 0.005349 | 44.03 |  |
| `total_home_rush_epa` | number | 0% | 74,587 | -28.24 | 0 | -0.03556 | 20.75 |  |
| `total_away_rush_epa` | number | 0% | 74,587 | -20.75 | 0 | 0.03556 | 28.24 |  |
| `total_home_pass_epa` | number | 0% | 101,856 | -38.41 | -0.1491 | -0.1795 | 41.13 |  |
| `total_away_pass_epa` | number | 0% | 101,856 | -41.13 | 0.1491 | 0.1795 | 38.41 |  |
| `air_epa` | number | 61.8% | 94,319 | -7.815 | 0.1369 | 0.3736 | 6.828 |  |
| `yac_epa` | number | 61.8% | 79,912 | -12.23 | 0.04184 | -0.259 | 7.738 |  |
| `comp_air_epa` | number | 3.0% | 61,148 | -7.815 | 0 | 0.0336 | 6.771 |  |
| `comp_yac_epa` | number | 3.0% | 46,797 | -8.233 | 0 | 0.1385 | 7.738 |  |
| `total_home_comp_air_epa` | number | 0% | 61,213 | -24.45 | 0 | -0.1654 | 23.23 |  |
| `total_away_comp_air_epa` | number | 0% | 61,213 | -23.23 | 0 | 0.1654 | 24.45 |  |
| `total_home_comp_yac_epa` | number | 0% | 46,800 | -29.04 | -0.05792 | -0.2209 | 30.1 |  |
| `total_away_comp_yac_epa` | number | 0% | 46,800 | -30.1 | 0.05792 | 0.2209 | 29.04 |  |
| `total_home_raw_air_epa` | number | 0% | 94,435 | -42.18 | -0.2463 | -0.5117 | 49.22 |  |
| `total_away_raw_air_epa` | number | 0% | 94,435 | -49.22 | 0.2463 | 0.5117 | 42.18 |  |
| `total_home_raw_yac_epa` | number | 0% | 79,964 | -55.85 | 0 | 0.2326 | 58 |  |
| `total_away_raw_yac_epa` | number | 0% | 79,964 | -58 | 0 | -0.2326 | 55.85 |  |
| `wp` | number | 0.6% | 155,399 | 0.00003032 | 0.5209 | 0.5098 | 1 |  |
| `def_wp` | number | 0.6% | 155,399 | 0.00002825 | 0.4791 | 0.4902 | 1 |  |
| `home_wp` | number | 0% | 155,702 | 0 | 0.5668 | 0.5524 | 1 |  |
| `away_wp` | number | 0% | 155,702 | 0 | 0.4332 | 0.4476 | 1 |  |
| `wpa` | number | 1.5% | 194,788 | -0.773 | 0 | 0.0005446 | 0.8267 |  |
| `vegas_wpa` | number | 1.5% | 219,611 | -0.9322 | 0 | 0.0007004 | 0.9449 |  |
| `vegas_home_wpa` | number | 0.6% | 221,109 | -0.8375 | 0 | 0.00005379 | 0.9449 |  |
| `home_wp_post` | number | 7.0% | 153,977 | 0 | 0.5709 | 0.5528 | 1 |  |
| `away_wp_post` | number | 7.0% | 153,977 | 0 | 0.4291 | 0.4472 | 1 |  |
| `vegas_wp` | number | 0.6% | 219,660 | 0.0000001862 | 0.5191 | 0.5106 | 1 |  |
| `vegas_home_wp` | number | 0% | 219,623 | 0 | 0.5629 | 0.5416 | 1 |  |
| `total_home_rush_wpa` | number | 0% | 73,621 | -1.074 | -0.003235 | -0.01085 | 0.9767 |  |
| `total_away_rush_wpa` | number | 0% | 73,621 | -0.9767 | 0.003235 | 0.01085 | 1.074 |  |
| `total_home_pass_wpa` | number | 0% | 100,826 | -1.58 | 0 | -0.01613 | 1.031 |  |
| `total_away_pass_wpa` | number | 0% | 100,826 | -1.031 | 0 | 0.01613 | 1.58 |  |
| `air_wpa` | number | 61.8% | 89,504 | -0.773 | 0.0008071 | 0.0117 | 0.894 |  |
| `yac_wpa` | number | 61.8% | 72,142 | -1 | 0 | -0.007774 | 0.4696 |  |
| `comp_air_wpa` | number | 3.0% | 58,406 | -0.773 | 0 | 0.001001 | 0.8267 |  |
| `comp_yac_wpa` | number | 3.0% | 41,668 | -0.3676 | 0 | 0.004372 | 0.4696 |  |
| `total_home_comp_air_wpa` | number | 0% | 60,737 | -1.043 | -0.002379 | -0.01019 | 1.125 |  |
| `total_away_comp_air_wpa` | number | 0% | 60,737 | -1.125 | 0.002379 | 0.01019 | 1.043 |  |
| `total_home_comp_yac_wpa` | number | 0% | 43,019 | -1.418 | 0 | -0.003371 | 1.109 |  |
| `total_away_comp_yac_wpa` | number | 0% | 43,019 | -1.109 | 0 | 0.003371 | 1.418 |  |
| `total_home_raw_air_wpa` | number | 0% | 93,813 | -2.001 | -0.009977 | -0.02004 | 3.865 |  |
| `total_away_raw_air_wpa` | number | 0% | 93,813 | -3.865 | 0.009977 | 0.02004 | 2.001 |  |
| `total_home_raw_yac_wpa` | number | 0% | 74,221 | -4.028 | 0.001779 | 0.002432 | 2.204 |  |
| `total_away_raw_yac_wpa` | number | 0% | 74,221 | -2.204 | -0.001779 | -0.002432 | 4.028 |  |
| `punt_blocked` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.000221 | 1 | 0 (239,720); 1 (53) |
| `first_down_rush` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.07948 | 1 | 0 (220,717); 1 (19,056) |
| `first_down_pass` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.134 | 1 | 0 (207,651); 1 (32,122) |
| `first_down_penalty` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.02052 | 1 | 0 (234,853); 1 (4,920) |
| `third_down_converted` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.06049 | 1 | 0 (225,270); 1 (14,503) |
| `third_down_failed` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.09199 | 1 | 0 (217,717); 1 (22,056) |
| `fourth_down_converted` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.009384 | 1 | 0 (237,523); 1 (2,250) |
| `fourth_down_failed` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.008087 | 1 | 0 (237,834); 1 (1,939) |
| `incomplete_pass` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.1312 | 1 | 0 (208,312); 1 (31,461) |
| `touchback` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.03623 | 1 | 0 (238,325); 1 (8,959) |
| `interception` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.008979 | 1 | 0 (237,620); 1 (2,153) |
| `punt_inside_twenty` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0175 | 1 | 0 (235,578); 1 (4,195) |
| `punt_in_endzone` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.00002502 | 1 | 0 (239,767); 1 (6) |
| `punt_out_of_bounds` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.004634 | 1 | 0 (238,662); 1 (1,111) |
| `punt_downed` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.005559 | 1 | 0 (238,440); 1 (1,333) |
| `punt_fair_catch` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.01258 | 1 | 0 (236,756); 1 (3,017) |
| `kickoff_inside_twenty` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.003057 | 1 | 0 (239,040); 1 (733) |
| `kickoff_in_endzone` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.007157 | 1 | 0 (238,057); 1 (1,716) |
| `kickoff_out_of_bounds` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0005172 | 1 | 0 (239,649); 1 (124) |
| `kickoff_downed` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.00001668 | 1 | 0 (239,769); 1 (4) |
| `kickoff_fair_catch` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0004171 | 1 | 0 (239,673); 1 (100) |
| `fumble_forced` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.009084 | 1 | 0 (237,595); 1 (2,178) |
| `fumble_not_forced` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.00455 | 1 | 0 (238,682); 1 (1,091) |
| `fumble_out_of_bounds` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.001205 | 1 | 0 (239,484); 1 (289) |
| `solo_tackle` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.4288 | 1 | 0 (136,961); 1 (102,812) |
| `safety` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0002836 | 1 | 0 (239,705); 1 (68) |
| `penalty` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.07056 | 1 | 0 (222,855); 1 (16,918) |
| `tackled_for_loss` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0268 | 1 | 0 (233,346); 1 (6,427) |
| `fumble_lost` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.006014 | 1 | 0 (238,331); 1 (1,442) |
| `own_kickoff_recovery` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0001001 | 1 | 0 (239,749); 1 (24) |
| `own_kickoff_recovery_td` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.000004171 | 1 | 0 (239,772); 1 (1) |
| `qb_hit` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0637 | 1 | 0 (224,499); 1 (15,274) |
| `rush_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.3203 | 1 | 0 (162,970); 1 (76,803) |
| `pass_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.4264 | 1 | 0 (137,531); 1 (102,242) |
| `sack` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.02867 | 1 | 0 (232,899); 1 (6,874) |
| `touchdown` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.02995 | 1 | 0 (232,592); 1 (7,181) |
| `pass_touchdown` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.01743 | 1 | 0 (235,593); 1 (4,180) |
| `rush_touchdown` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.01087 | 1 | 0 (237,166); 1 (2,607) |
| `return_touchdown` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.001472 | 1 | 0 (239,420); 1 (353) |
| `extra_point_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.02685 | 1 | 0 (233,335); 1 (6,438) |
| `two_point_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.002911 | 1 | 0 (239,075); 1 (698) |
| `field_goal_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.02333 | 1 | 0 (234,179); 1 (5,594) |
| `kickoff_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.06027 | 1 | 0 (225,321); 1 (14,452) |
| `punt_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.04585 | 1 | 0 (228,779); 1 (10,994) |
| `fumble` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.01355 | 1 | 0 (236,525); 1 (3,248) |
| `complete_pass` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.2555 | 1 | 0 (178,521); 1 (61,252) |
| `assist_tackle` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.1793 | 1 | 0 (196,786); 1 (42,987) |
| `lateral_reception` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.000317 | 1 | 0 (239,697); 1 (76) |
| `lateral_rush` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.00005839 | 1 | 0 (239,759); 1 (14) |
| `lateral_return` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.00007924 | 1 | 0 (239,754); 1 (19) |
| `lateral_recovery` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.001747 | 1 | 0 (239,354); 1 (419) |
| `passer_player_id` | text | 58.7% | 261 |  |  |  |  | (withheld) |
| `passer_player_name` | text | 58.7% | 262 |  |  |  |  | (withheld) |
| `passing_yards` | number | 75.2% | 109 | -24 | 8 | 10.94 | 98 |  |
| `receiver_player_id` | text | 63.1% | 1,029 |  |  |  |  | (withheld) |
| `receiver_player_name` | text | 63.1% | 985 |  |  |  |  | (withheld) |
| `receiving_yards` | number | 75.2% | 107 | -13 | 8 | 10.93 | 98 |  |
| `rusher_player_id` | text | 68.9% | 758 |  |  |  |  | (withheld) |
| `rusher_player_name` | text | 68.9% | 736 |  |  |  |  | (withheld) |
| `rushing_yards` | number | 69.0% | 105 | -34 | 3 | 4.354 | 93 |  |
| `lateral_receiver_player_id` | text | >99.9% | 64 |  |  |  |  | (withheld) |
| `lateral_receiver_player_name` | text | >99.9% | 65 |  |  |  |  | (withheld) |
| `lateral_receiving_yards` | number | >99.9% | 34 | -23 | 7 | 7.842 | 41 |  |
| `lateral_rusher_player_id` | text | >99.9% | 13 |  |  |  |  | (withheld) |
| `lateral_rusher_player_name` | text | >99.9% | 13 |  |  |  |  | (withheld) |
| `lateral_rushing_yards` | number | >99.9% | 10 | -20 | 3.5 | 4 | 15 |  |
| `lateral_sack_player_id` | text | 100.0% | 0 |  |  |  |  | (withheld) |
| `lateral_sack_player_name` | text | 100.0% | 0 |  |  |  |  | (withheld) |
| `interception_player_id` | text | 99.1% | 611 |  |  |  |  | (withheld) |
| `interception_player_name` | text | 99.1% | 601 |  |  |  |  | (withheld) |
| `lateral_interception_player_id` | text | >99.9% | 7 |  |  |  |  | (withheld) |
| `lateral_interception_player_name` | text | >99.9% | 7 |  |  |  |  | (withheld) |
| `punt_returner_player_id` | text | 96.9% | 243 |  |  |  |  | (withheld) |
| `punt_returner_player_name` | text | 96.9% | 245 |  |  |  |  | (withheld) |
| `lateral_punt_returner_player_id` | text | >99.9% | 2 |  |  |  |  | (withheld) |
| `lateral_punt_returner_player_name` | text | >99.9% | 2 |  |  |  |  | (withheld) |
| `kickoff_returner_player_name` | text | 97.5% | 415 |  |  |  |  | (withheld) |
| `kickoff_returner_player_id` | text | 97.5% | 427 |  |  |  |  | (withheld) |
| `lateral_kickoff_returner_player_id` | text | >99.9% | 10 |  |  |  |  | (withheld) |
| `lateral_kickoff_returner_player_name` | text | >99.9% | 10 |  |  |  |  | (withheld) |
| `punter_player_id` | text | 95.6% | 74 |  |  |  |  | (withheld) |
| `punter_player_name` | text | 95.6% | 74 |  |  |  |  | (withheld) |
| `kicker_player_name` | text | 89.3% | 125 |  |  |  |  | (withheld) |
| `kicker_player_id` | text | 89.3% | 125 |  |  |  |  | (withheld) |
| `own_kickoff_recovery_player_id` | text | >99.9% | 24 |  |  |  |  | (withheld) |
| `own_kickoff_recovery_player_name` | text | >99.9% | 24 |  |  |  |  | (withheld) |
| `blocked_player_id` | text | >99.9% | 147 |  |  |  |  | (withheld) |
| `blocked_player_name` | text | >99.9% | 144 |  |  |  |  | (withheld) |
| `tackle_for_loss_1_player_id` | text | 94.6% | 1,268 |  |  |  |  | (withheld) |
| `tackle_for_loss_1_player_name` | text | 94.6% | 1,194 |  |  |  |  | (withheld) |
| `tackle_for_loss_2_player_id` | text | 100.0% | 0 |  |  |  |  | (withheld) |
| `tackle_for_loss_2_player_name` | text | 100.0% | 0 |  |  |  |  | (withheld) |
| `qb_hit_1_player_id` | text | 93.8% | 1,114 |  |  |  |  | (withheld) |
| `qb_hit_1_player_name` | text | 93.8% | 1,068 |  |  |  |  | (withheld) |
| `qb_hit_2_player_id` | text | 99.7% | 376 |  |  |  |  | (withheld) |
| `qb_hit_2_player_name` | text | 99.7% | 369 |  |  |  |  | (withheld) |
| `forced_fumble_player_1_team` | text | 99.1% | 32 |  |  |  |  | PHI (90); PIT (87); SF (81); KC (80); DAL (79) |
| `forced_fumble_player_1_player_id` | text | 99.1% | 879 |  |  |  |  | (withheld) |
| `forced_fumble_player_1_player_name` | text | 99.1% | 836 |  |  |  |  | (withheld) |
| `forced_fumble_player_2_team` | text | >99.9% | 17 |  |  |  |  | CHI (2); NO (2); ATL (1); BUF (1); CIN (1) |
| `forced_fumble_player_2_player_id` | text | >99.9% | 19 |  |  |  |  | (withheld) |
| `forced_fumble_player_2_player_name` | text | >99.9% | 19 |  |  |  |  | (withheld) |
| `solo_tackle_1_team` | text | 58.4% | 32 |  |  |  |  | KC (3,612); PHI (3,497); SF (3,455); SEA (3,407); TB (3,394) |
| `solo_tackle_2_team` | text | 99.9% | 32 |  |  |  |  | NE (16); NYG (16); BUF (13); LAC (13); CAR (12) |
| `solo_tackle_1_player_id` | text | 58.4% | 2,808 |  |  |  |  | (withheld) |
| `solo_tackle_2_player_id` | text | 99.9% | 283 |  |  |  |  | (withheld) |
| `solo_tackle_1_player_name` | text | 58.4% | 2,535 |  |  |  |  | (withheld) |
| `solo_tackle_2_player_name` | text | 99.9% | 278 |  |  |  |  | (withheld) |
| `assist_tackle_1_player_id` | text | 82.6% | 2,114 |  |  |  |  | (withheld) |
| `assist_tackle_1_player_name` | text | 82.6% | 1,939 |  |  |  |  | (withheld) |
| `assist_tackle_1_team` | text | 82.6% | 32 |  |  |  |  | LA (1,514); SEA (1,474); NE (1,446); CIN (1,416); HOU (1,415) |
| `assist_tackle_2_player_id` | text | 88.1% | 2,009 |  |  |  |  | (withheld) |
| `assist_tackle_2_player_name` | text | 88.1% | 1,845 |  |  |  |  | (withheld) |
| `assist_tackle_2_team` | text | 88.1% | 32 |  |  |  |  | CAR (1,033); LA (1,021); PHI (1,014); CIN (995); KC (995) |
| `assist_tackle_3_player_id` | text | >99.9% | 5 |  |  |  |  | (withheld) |
| `assist_tackle_3_player_name` | text | >99.9% | 5 |  |  |  |  | (withheld) |
| `assist_tackle_3_team` | text | >99.9% | 4 |  |  |  |  | MIA (2); SEA (1); TEN (1); WAS (1) |
| `assist_tackle_4_player_id` | text | >99.9% | 5 |  |  |  |  | (withheld) |
| `assist_tackle_4_player_name` | text | >99.9% | 5 |  |  |  |  | (withheld) |
| `assist_tackle_4_team` | text | >99.9% | 4 |  |  |  |  | MIA (2); SEA (1); TEN (1); WAS (1) |
| `tackle_with_assist` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.05701 | 1 | 0 (226,103); 1 (13,670) |
| `tackle_with_assist_1_player_id` | text | 94.5% | 1,501 |  |  |  |  | (withheld) |
| `tackle_with_assist_1_player_name` | text | 94.5% | 1,409 |  |  |  |  | (withheld) |
| `tackle_with_assist_1_team` | text | 94.5% | 32 |  |  |  |  | BUF (523); IND (522); TEN (518); NE (517); HOU (513) |
| `tackle_with_assist_2_player_id` | text | >99.9% | 1 |  |  |  |  | (withheld) |
| `tackle_with_assist_2_player_name` | text | >99.9% | 1 |  |  |  |  | (withheld) |
| `tackle_with_assist_2_team` | text | >99.9% | 1 |  |  |  |  | ATL (1) |
| `pass_defense_1_player_id` | text | 95.3% | 1,201 |  |  |  |  | (withheld) |
| `pass_defense_1_player_name` | text | 95.3% | 1,137 |  |  |  |  | (withheld) |
| `pass_defense_2_player_id` | text | 99.8% | 322 |  |  |  |  | (withheld) |
| `pass_defense_2_player_name` | text | 99.8% | 316 |  |  |  |  | (withheld) |
| `fumbled_1_team` | text | 98.7% | 32 |  |  |  |  | NE (119); IND (118); CHI (116); KC (115); BUF (114) |
| `fumbled_1_player_id` | text | 98.7% | 752 |  |  |  |  | (withheld) |
| `fumbled_1_player_name` | text | 98.7% | 729 |  |  |  |  | (withheld) |
| `fumbled_2_player_id` | text | >99.9% | 35 |  |  |  |  | (withheld) |
| `fumbled_2_player_name` | text | >99.9% | 35 |  |  |  |  | (withheld) |
| `fumbled_2_team` | text | >99.9% | 23 |  |  |  |  | CAR (4); JAX (3); ATL (2); BAL (2); CLE (2) |
| `fumble_recovery_1_team` | text | 98.8% | 32 |  |  |  |  | KC (114); BUF (113); CHI (111); MIA (111); ARI (110) |
| `fumble_recovery_1_yards` | number | 98.8% | 71 | -9 | 0 | 1.933 | 102 |  |
| `fumble_recovery_1_player_id` | text | 98.8% | 1,393 |  |  |  |  | (withheld) |
| `fumble_recovery_1_player_name` | text | 98.8% | 1,305 |  |  |  |  | (withheld) |
| `fumble_recovery_2_team` | text | >99.9% | 21 |  |  |  |  | PIT (4); CAR (3); TEN (3); IND (2); LAC (2) |
| `fumble_recovery_2_yards` | number | >99.9% | 9 | -6 | 0 | 2.818 | 28 |  |
| `fumble_recovery_2_player_id` | text | >99.9% | 31 |  |  |  |  | (withheld) |
| `fumble_recovery_2_player_name` | text | >99.9% | 31 |  |  |  |  | (withheld) |
| `sack_player_id` | text | 97.6% | 862 |  |  |  |  | (withheld) |
| `sack_player_name` | text | 97.6% | 835 |  |  |  |  | (withheld) |
| `half_sack_1_player_id` | text | 99.7% | 394 |  |  |  |  | (withheld) |
| `half_sack_1_player_name` | text | 99.7% | 385 |  |  |  |  | (withheld) |
| `half_sack_2_player_id` | text | 99.7% | 387 |  |  |  |  | (withheld) |
| `half_sack_2_player_name` | text | 99.7% | 381 |  |  |  |  | (withheld) |
| `return_team` | text | 89.0% | 32 |  |  |  |  | HOU (932); CLE (897); LA (886); CIN (882); KC (876) |
| `return_yards` | number | 3.0% | 112 | -17 | 0 | 0.9106 | 105 |  |
| `penalty_team` | text | 93.2% | 32 |  |  |  |  | DAL (636); HOU (593); TEN (585); BUF (573); PHI (566) |
| `penalty_player_id` | text | 93.7% | 2,702 |  |  |  |  | (withheld) |
| `penalty_player_name` | text | 93.7% | 2,463 |  |  |  |  | (withheld) |
| `penalty_yards` | number | 93.2% | 52 | 0 | 5 | 8.227 | 52 |  |
| `replay_or_challenge` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.006563 | 1 | 0 (245,661); 1 (1,623) |
| `replay_or_challenge_result` | text | 99.3% | 2 |  |  |  |  | reversed (980); upheld (643) |
| `penalty_type` | text | 93.2% | 58 |  |  |  |  | Offensive Holding (3,256); False Start (3,229); Defensive Pass Interference (1,423); Defensive Holding (936); Unnecessary Roughness (869) |
| `defensive_two_point_attempt` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.0001168 | 1 | 0 (239,745); 1 (28) |
| `defensive_two_point_conv` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.00002502 | 1 | 0 (239,767); 1 (6) |
| `defensive_extra_point_attempt` | number (only 0 and/or 1) | 3.0% | 1 | 0 | 0 | 0 | 0 | 0 (239,773) |
| `defensive_extra_point_conv` | number (only 0 and/or 1) | 3.0% | 1 | 0 | 0 | 0 | 0 | 0 (239,773) |
| `safety_player_name` | text | >99.9% | 40 |  |  |  |  | (withheld) |
| `safety_player_id` | text | >99.9% | 40 |  |  |  |  | (withheld) |
| `season` | whole number | 0% | 5 | 2,021 | 2,023 | 2,023 | 2,025 |  |
| `cp` | number | 63.3% | 60,766 | 0.1494 | 0.7248 | 0.672 | 0.9259 |  |
| `cpoe` | number | 63.3% | 66,543 | -92.34 | 18.43 | 0.2761 | 82.89 |  |
| `series` | number | 0% | 80 | 1 | 28 | 28.76 | 80 |  |
| `series_success` | number (only 0 and/or 1) | 0% | 2 | 0 | 1 | 0.5824 | 1 | 1 (144,023); 0 (103,261) |
| `series_result` | text | <0.1% | 11 |  |  |  |  | First down (121,283); Punt (52,906); Touchdown (22,740); Field goal (22,294); Turnover on downs (8,371) |
| `order_sequence` | number | 0% | 5,117 | 1 | 2,123 | 2,142 | 5,519 |  |
| `start_time` | text | 0% | 1,360 |  |  |  |  | 10/15/23, 13:03:19 (547); 12/26/21, 13:02:39 (513); 9/11/22, 13:04:14 (415); 10/17/21, 13:02:25 (398); 9/24/23, 13:02:39 (389) |
| `time_of_day` | text | 3.0% | 238,198 |  |  |  |  | 2021-09-19T17:43:18Z (4); 2021-09-12T17:21:37Z (3); 2021-09-12T20:00:36Z (3); 2021-09-19T17:03:53Z (3); 2021-09-19T17:27:06Z (3) |
| `stadium` | text | 0% | 40 |  |  |  |  | SoFi Stadium (15,107); MetLife Stadium (14,560); GEHA Field at Arrowhead Stadium (8,658); Highmark Stadium (8,176); Lincoln Financial Field (8,155) |
| `weather` | text | 4.5% | 1,314 |  |  |  |  | Controlled Climate Temp: 68° F, Humidity: 70%, Wind: mph (6,378); N/A Temp: Humidity: Wind: mph (1,378); Temp: 68° F, Humidity: 70%, Wind: mph (719); Indoors Temp: 72° F, Humidity: 25%, Wind: N/A 0 mph (382); N/A Indoors Temp: Humidity: Wind: mph (367) |
| `nfl_api_id` | text | 0% | 1,424 |  |  |  |  | ba10604a-d24c-11ec-b23d-d15a91047884 (240); c596f997-b37c-11eb-9f27-33818e4d796d (225); c59eb239-b37c-11eb-a7ee-a216e0da7aac (224); c598cdcc-b37c-11eb-b396-d1345dd16473 (222); f61e0476-311e-11f0-b670-ae1250fadad1 (221) |
| `play_clock` | text | 0% | 1 |  |  |  |  | 0 (247,284) |
| `play_deleted` | number (only 0 and/or 1) | 0% | 1 | 0 | 0 | 0 | 0 | 0 (247,284) |
| `play_type_nfl` | text | 0% | 18 |  |  |  |  | PASS (92,543); RUSH (76,533); KICK_OFF (14,472); PENALTY (12,215); PUNT (10,990) |
| `special_teams_play` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.1291 | 1 | 0 (215,360); 1 (31,924) |
| `st_play_type` | text | 100.0% | 0 |  |  |  |  | (all missing) |
| `end_clock_time` | text | 35.0% | 160,781 |  |  |  |  | 2022-09-11T19:21:18.573Z (2); 2022-09-18T23:23:05.650Z (2); 2022-10-02T18:28:40.287Z (2); 2022-10-02T19:13:25.757Z (2); 2022-10-02T19:42:55.390Z (2) |
| `end_yard_line` | text | 100.0% | 0 |  |  |  |  | (all missing) |
| `fixed_drive` | number | 0% | 35 | 1 | 11 | 11.3 | 35 |  |
| `fixed_drive_result` | text | <0.1% | 9 |  |  |  |  | Touchdown (70,233); Punt (69,491); Field goal (52,140); Turnover (18,143); Turnover on downs (15,957) |
| `drive_real_start_time` | text | 1.1% | 30,857 |  |  |  |  | 2021-09-12T17:05:51Z (29); 2021-10-31T17:02:25Z (29); 2021-12-19T20:47:29Z (29); 2024-12-16T00:01:48Z (28); 2021-12-05T18:38:52Z (27) |
| `drive_play_count` | number | 1.1% | 22 | 0 | 7 | 7.641 | 21 |  |
| `drive_time_of_possession` | text | 1.1% | 620 |  |  |  |  | 1:35 (1,119); 1:32 (1,118); 1:37 (1,118); 1:30 (1,091); 1:34 (1,081) |
| `drive_first_downs` | number | 1.1% | 10 | 0 | 2 | 2.579 | 9 |  |
| `drive_inside20` | number (only 0 and/or 1) | 1.1% | 2 | 0 | 0 | 0.4219 | 1 | 0 (141,324); 1 (103,128) |
| `drive_ended_with_score` | number (only 0 and/or 1) | 1.1% | 2 | 0 | 1 | 0.5036 | 1 | 1 (123,115); 0 (121,337) |
| `drive_quarter_start` | number | 1.1% | 5 | 1 | 3 | 2.521 | 5 |  |
| `drive_quarter_end` | number | 1.1% | 5 | 1 | 3 | 2.645 | 5 |  |
| `drive_yards_penalized` | number | 1.1% | 94 | -50 | 0 | 0.07406 | 67 |  |
| `drive_start_transition` | text | 1.1% | 15 |  |  |  |  | KICKOFF (123,384); PUNT (82,966); INTERCEPTION (12,555); DOWNS (11,448); FUMBLE (8,270) |
| `drive_end_transition` | text | 1.1% | 15 |  |  |  |  | TOUCHDOWN (69,657); PUNT (68,777); FIELD_GOAL (51,471); DOWNS (15,842); INTERCEPTION (12,415) |
| `drive_game_clock_start` | text | 1.1% | 900 |  |  |  |  | 15:00 (25,215); 10:00 (970); 01:51 (736); 01:56 (712); 01:47 (687) |
| `drive_game_clock_end` | text | 1.1% | 899 |  |  |  |  | 00:00 (18,225); 01:56 (855); 00:02 (851); 14:55 (732); 00:19 (725) |
| `drive_start_yard_line` | text | 1.3% | 1,569 |  |  |  |  | KC 25 (1,965); NYG 25 (1,948); DET 25 (1,914); ARI 25 (1,856); LAC 25 (1,837) |
| `drive_end_yard_line` | text | 1.3% | 1,569 |  |  |  |  | 50 (2,363); DET 1 (666); PHI 1 (625); CIN 1 (593); ARI 1 (564) |
| `drive_play_id_started` | number | 1.1% | 4,578 | 38 | 2,036 | 2,041 | 5,409 |  |
| `drive_play_id_ended` | number | 1.1% | 4,726 | 39 | 2,229 | 2,260 | 5,485 |  |
| `away_score` | whole number | 0% | 45 | 0 | 21 | 21.73 | 51 |  |
| `home_score` | whole number | 0% | 54 | 0 | 24 | 23.85 | 70 |  |
| `location` | text | 0% | 2 |  |  |  |  | Home (241,675); Neutral (5,609) |
| `result` | whole number | 0% | 82 | -40 | 2 | 2.119 | 50 |  |
| `total` | whole number | 0% | 77 | 3 | 44 | 45.58 | 93 |  |
| `spread_line` | number | 0% | 66 | -17 | 2.5 | 1.676 | 20.5 |  |
| `total_line` | number | 0% | 54 | 28.5 | 44.5 | 44.68 | 57.5 |  |
| `div_game` | whole number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.3443 | 1 | 0 (162,137); 1 (85,147) |
| `roof` | text | 0% | 4 |  |  |  |  | outdoors (163,740); dome (45,630); closed (32,183); open (5,731) |
| `surface` | text | 0% | 8 |  |  |  |  | grass (112,614); fieldturf (58,356); matrixturf (22,532); "grass " (16,231); sportturf (14,118) |
| `temp` | whole number | 42.2% | 85 | -4 | 56 | 56.04 | 93 |  |
| `wind` | whole number | 42.2% | 27 | 0 | 8 | 8.369 | 44 |  |
| `home_coach` | text | 0% | 65 |  |  |  |  | (withheld) |
| `away_coach` | text | 0% | 65 |  |  |  |  | (withheld) |
| `stadium_id` | text | 0% | 36 |  |  |  |  | LAX01 (15,276); NYC01 (14,724); KAN00 (8,658); BUF00 (8,176); PHI00 (8,155) |
| `game_stadium` | text | 0% | 38 |  |  |  |  | SoFi Stadium (15,276); MetLife Stadium (14,724); GEHA Field at Arrowhead Stadium (8,658); New Era Field (8,176); Lincoln Financial Field (8,155) |
| `aborted_play` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.002123 | 1 | 0 (246,759); 1 (525) |
| `success` | number (only 0 and/or 1) | 1.2% | 2 | 0 | 0 | 0.4156 | 1 | 0 (142,858); 1 (101,578) |
| `passer` | text | 54.3% | 258 |  |  |  |  | (withheld) |
| `passer_jersey_number` | whole number | 54.3% | 42 |  |  |  |  | (withheld) |
| `rusher` | text | 70.4% | 774 |  |  |  |  | (withheld) |
| `rusher_jersey_number` | whole number | 69.0% | 84 |  |  |  |  | (withheld) |
| `receiver` | text | 61.1% | 983 |  |  |  |  | (withheld) |
| `receiver_jersey_number` | whole number | 60.8% | 86 |  |  |  |  | (withheld) |
| `pass` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.4574 | 1 | 0 (134,175); 1 (113,109) |
| `rush` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.2871 | 1 | 0 (176,281); 1 (71,003) |
| `first_down` | number (only 0 and/or 1) | 3.0% | 2 | 0 | 0 | 0.2317 | 1 | 0 (184,208); 1 (55,565) |
| `special` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.1517 | 1 | 0 (209,759); 1 (37,525) |
| `play` | number (only 0 and/or 1) | 0% | 2 | 0 | 1 | 0.7659 | 1 | 1 (189,383); 0 (57,901) |
| `passer_id` | text | 54.3% | 260 |  |  |  |  | (withheld) |
| `rusher_id` | text | 70.4% | 801 |  |  |  |  | (withheld) |
| `receiver_id` | text | 61.1% | 1,029 |  |  |  |  | (withheld) |
| `name` | text | 24.7% | 814 |  |  |  |  | (withheld) |
| `jersey_number` | whole number | 25.6% | 84 |  |  |  |  | (withheld) |
| `id` | text | 24.7% | 841 |  |  |  |  | (withheld) |
| `fantasy_player_name` | text | 32.0% | 1,145 |  |  |  |  | (withheld) |
| `fantasy_player_id` | text | 32.0% | 1,198 |  |  |  |  | (withheld) |
| `fantasy` | text | 29.3% | 1,182 |  |  |  |  | (withheld) |
| `fantasy_id` | text | 29.3% | 1,242 |  |  |  |  | (withheld) |
| `out_of_bounds` | number (only 0 and/or 1) | 0% | 2 | 0 | 0 | 0.08674 | 1 | 0 (225,834); 1 (21,450) |
| `home_opening_kickoff` | number (only 0 and/or 1) | 0% | 2 | 0 | 1 | 0.5251 | 1 | 1 (129,851); 0 (117,433) |
| `qb_epa` | number | 1.2% | 213,235 | -11.14 | 0 | -0.002122 | 7.217 |  |
| `xyac_epa` | number | 65.7% | 84,732 | -2.183 | 0.5069 | 0.6021 | 8.114 |  |
| `xyac_mean_yardage` | number | 65.7% | 65,381 | 0.3032 | 4.621 | 5.502 | 23.95 |  |
| `xyac_median_yardage` | number | 65.7% | 30 | 0 | 3 | 3.677 | 36 |  |
| `xyac_success` | number | 65.7% | 46,683 | 0.01725 | 0.9841 | 0.7832 | 1 |  |
| `xyac_fd` | number | 65.7% | 48,375 | 0.00422 | 0.4764 | 0.5784 | 1 |  |
| `xpass` | number | 23.8% | 172,895 | 0.003367 | 0.5848 | 0.6185 | 0.9987 |  |
| `pass_oe` | number | 25.8% | 172,516 | -99.66 | 4.544 | -0.3424 | 99.27 |  |
