# Beyond Field Position: Testing for Momentum After NFL Turnovers

Part 1
## Descriptive
Decision-maker:NFL playcaller (Offensive Coordinator or Head Coach)
Decision or need: Whether drives that start after a takeaway should be called differently, which depends on whether they produce more than their starting field position explains
Outcome measure (with units): Points scored per drive (0-8 points) and touchdown rate (% of drives ending in a touchdown)
Scope (one row = ___, seasons, regular season only): One row = one offensive drive; 2021-2025 NFL regular seasons; Drives are grouped by how they started: after a takeaway (interception or lost fumble), after a turnover on downs, or any other way. Groups are compared within the same 10-yard bands.
Value: If takeaway drives outperform other drives from the same 10-yard bands, the play caller could reasonably consider calling plays more aggressively after a takeaway. If not, the advantage is only field position, and he can call plays like any other drive.
Statement (1-2 sentences, my words): An NFL play caller, whether it be the head coach or offensive coordinator, needs to know how many points per drive as well as the touchdown rate for drives that start after a takeaway, turnover on downs, or any other way, compared over the 2021-2025 regular seasons for drives within the same 10-yard band of starting field position. The goal is to determine whether drives that start with a takeaway produce more points than what field position explains on its own, so the play caller can decide how aggressively he should call plays after the team's defense or special teams produces a takeaway.

## Predictive
Moment of prediction: The first snap of the drive
Regression target (number): Points scored on the drive (0-8 points)
Classification target (yes/no): Drive ends in a score (1 = yes, 0 = no)
Predictors: How the drive started, yards to the end zone, score margin, seconds left in the half, home/away, pregame point spread
Statement (1-2 sentences, my words): At the first snap of the drive, the NFL play caller wants to predict the points his offense will score on a drive (0-8) and whether it results in a score (touchdown or field goal) using drives from the 2021-2025 NFL regular seasons based on how the drive started, his offense's starting field position, the score margin, how much time is left in the half, whether his team is at home or away, and the pregame point spread so he can determine how aggressively he should call plays after the team's defense or special teams produces a takeaway.

## Prescriptive
Decision the coach controls: How often to call a deep pass (20+ air yards) on the first play after a takeaway
Objective (maximize/minimize what): Maximize expected points per post-takeaway drive
Constraint: Chance of the drive ending in a turnover (lost fumble or interception) stays below 10%
Scope: One row = one offensive drive, any start; 2021-2025 NFL regular seasons. The model includes whether the drive started after a takeaway, whether its first play was a deep pass, and the two multiplied together, so drives that did not start after a takeaway also inform the estimate. (Revised 2026-12-09 because deep passes after takeaways are rare: 123 of 2,836 first plays in Part 2. Original scope: one row = one offensive drive that starts after a takeaway; 2021-2025 NFL regular seasons.)
Statement (1-2 sentences, my words): With these predictions based on drives from the 2021-2025 NFL regular seasons, the play caller must decide how often he should call a deep pass of 20+ air yards on the first play of post-takeaway drives to maximize his offense's expected points per drive, while keeping the chance of the drive ending in a turnover under 10%. This would allow him to determine a 20+ air yard pass rate in his game plan before the game starts.

Part 2
2.1
## Candidate data sources (all links opened)
1. nflverse play-by-play (chosen): https://github.com/nflverse/nflverse-data/releases/tag/pbp
2. Games (games.csv), Lee Sharpe / nflverse: https://github.com/nflverse/nfldata/blob/master/DATASETS.md
3. NFL Big Data Bowl 2025: https://www.kaggle.com/competitions/nfl-big-data-bowl-2025/data
4. nflscrapR-data: https://github.com/ryurko/nflscrapR-data
5. FiveThirtyEight NFL Elo: https://github.com/fivethirtyeight/data/tree/master/nfl-elo

Why I chose nflverse: It covers the 2021-2025 window and has data on how each drive started, its result, and the point spread




2.4
## Viability scorecard: nflverse play-by-play, 2021-2025
Scored 2026-12-07 with Claude Code (Prompt 2.4). Result: 7 pass, 4 concerns, 0 confirmed fails.

| Criterion | Score | Evidence | What would resolve it |
|---|---|---|---|
| Access | Pass | Free with no sign-in. I downloaded all five files on 2026-12-07. | |
| License | Concern | nflverse uses CC-BY-4.0, but says NFL data is governed by its owners' terms of use. | Share the download script, not the raw files; instructor approval |
| Relevance | Pass | Points, touchdowns, any score and all six predictors are in the files or can be calculated from them. | |
| Granularity | Concern | One row is a play, not a drive. | Group plays by game_id and fixed_drive; a test run gave 29,341 drives |
| Size | Pass | 247,284 plays and 29,341 regular season drives (before cleaning). The five files total about 85 MB. | |
| Variable mix | Pass | Numeric: points, yards to the end zone, score margin, seconds left in the half, point spread. Categorical: how the drive started, home/away, scored yes/no. | |
| Correlation | Pass | With yards to the end zone: points -0.21, any score -0.235. Both are weak and only just clear 0.2. | |
| Documentation | Pass | All 372 columns are in the nflreadr data dictionary. | |
| Provenance | Pass | nflverse collects the data by automated scraping and is the original publisher of these files. The data are real, not simulated. | |
| Privacy and ethics | Concern (could be a fail) | The raw files contain player names. NFL.com terms (section 1.3, updated May 16, 2024) prohibit systematic retrieval of data without written consent; whether nflverse has consent is unknown. The NFL's Big Data Bowl 2025 page lists nflverse as a source participants could use. | Drop the player names; instructor approval |
| Room to grow | Concern | Deep passes can be measured with air_yards, but only 123 of 2,836 first plays after a takeaway were thrown 20+ yards. Sacks have no air yards, so deep passes called but not thrown are missed. | State both limits in the report |

Sources:
- License: "Attribution 4.0 International", https://github.com/nflverse/nflverse-data/blob/HEAD/LICENSE.md
- Data ownership: "governed by their terms of use", https://nflreadr.nflverse.com/
- Provenance: "powered/scraped via GitHub Actions", https://github.com/nflverse/nflverse-data
- Data dictionary: https://nflreadr.nflverse.com/articles/dictionary_pbp.html
- NFL.com terms: https://www.nfl.com/legal/terms/
- Big Data Bowl 2025: https://www.kaggle.com/competitions/nfl-big-data-bowl-2025/data

Instructor approval: approved by Dr. Levkoff on 2026-12-08 (the data source, and posting the cleaned drive-level data without player names)
My decision (go, rescope or no-go): go - approved by Dr Levkoff
