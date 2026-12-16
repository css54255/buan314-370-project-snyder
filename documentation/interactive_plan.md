# Plan for the HTML versions of the figures (Prompt 7.5)

Written 2026-12-16. This is a plan only; nothing here has been built yet.

The HTML report shows the same six figures as the LaTeX report, rebuilt in the page's own CSS and JavaScript, plus one explorer. The decision-maker is an NFL playcaller (offensive coordinator or head coach). Every figure keeps the title, layout and colors it has in `output/figures`, including the two panels in figure 7.

Three views are interactive: figure 6, figure 7 and the explorer. The other four are static.

## The figures and the explorer

| View | Sub-question | Static or interactive | What the reader can do | What changes on screen | Data it needs | Data points |
|---|---|---|---|---|---|---|
| **Figure 5**, box plots | 5 | Static | Read it | Nothing | Quartiles, median and counts from table `05a`. Whisker ends and the dots beyond them come from `start_type` and `yards_to_end_zone` in `drives.csv` | 3 boxes; 1,674 dots, stored as 55 yard lines with a count each |
| **Figure 6**, scatter plot | 6 | Interactive | Hover over, tap or tab to a dot | A label shows the yard line, the mean points and the number of drives; the dot is highlighted | Table `06c` (one row per yard line), the two band means from table `06b`, and the smooth line calculated in R | 99 dots, 99 points on the line, 2 band means |
| **Figure 9**, dumbbell | 9 | Static | Read it | Nothing | Table `09_overall_and_same_band_gap`, the two rows for points | 4 gaps |
| **Figure 7**, two panels | 7 | Interactive | Hover over, tap or tab to a band | A label shows both means, the gap, and the number of drives in each group; the band is highlighted | Tables `07a` (means and counts) and `07b` (gaps) | 30 means, 20 gaps |
| **Figure 9a**, dot plot | 9 (check A) | Static | Read it | Nothing | Table `09_check_a_score_and_clock`, three rows: points, compared with turnover on downs, for all drives, the fourth quarter and the rest of the game | 3 gaps |
| **Correlation heat map** | 6, and the models in Part 8 | Static | Read it | Nothing | Table `correlation_matrix` | 105 pairs of 15 variables |
| **Explorer** | 10, using the chart from 7 | Interactive | Choose a season and a comparison group | The chart, the summary and the number of drives (details below) | Chart: mean points and number of drives by season, start group and band, summarized by script from `drives.csv` (`season`, `start_type`, `field_band`, `points`); the all-seasons rows equal table `07a`. Summary: table `10_same_band_gap_by_season` and, for all seasons, table `09_overall_and_same_band_gap`, rows for points | 180 means and counts (6 season choices x 3 groups x 10 bands), 12 summary rows |

Figures are listed in the order the figures script makes them. All rows come from the 28,403 drives in `data/processed/drives.csv`.

## The titles

These are the final titles, used word for word.

- **Figure 5:** Drives after a takeaway typically start 50 yards from the end zone, compared with 62 after a turnover on downs and 75 for other drives
- **Figure 6:** Drives starting in the 10-yard band closest to the end zone average 5.60 points, compared with 1.34 points for drives starting 91 or more yards away
- **Figure 9:** Compared within the same 10-yard bands, the gap in average points after a takeaway shrinks from 0.94 to 0.47 vs turnover on downs drives, and from 0.99 to -0.10 vs other drives
- **Figure 7:** Within the same 10-yard band, drives after a takeaway average more points in 7 of 10 bands compared with turnover on downs drives, but in only 3 of 10 compared with other drives
- **Figure 9a:** Within the same 10-yard bands, drives after a takeaway average 0.36 more points than drives after a turnover on downs in the 4th quarter, compared with 0.05 more in the rest of the game
- **Correlation heat map:** Of all the variables in the study known at the start of a drive, yards from the end zone has the strongest correlation with points (-0.22)
- **Explorer:** title still to be written.

## The explorer

**Question it answers:** In a given season, did drives after a takeaway average more points than the chosen group when they started in the same 10-yard band?

| Part | Plan |
|---|---|
| Control 1 | Season: All seasons, 2021, 2022, 2023, 2024, 2025. Starts at **All seasons** |
| Control 2 | Compare takeaway drives with: Turnover on downs, Other. Starts at **Turnover on downs** |
| Chart | Mean points in each 10-yard band, with two lines: takeaway and the chosen group. The vertical axis stays the same for every choice, so seasons can be compared |
| Summary that updates | The same-band gap in points for the choice made, beside the all-seasons gap; the number of takeaway drives and comparison drives; the number of bands compared |
| Small groups | Dots with fewer than 30 drives are open, as in figure 7. A band with no drives has no dot, and a note says so |

With the starting values, the summary shows a gap of 0.47 points (2,922 takeaway and 1,426 turnover on downs drives, 10 bands).

## Why each interaction is there

- **Figure 6:** the reader can find the exact yard line, mean and number of drives for any of 99 dots, which are too many to label.
- **Figure 7:** the reader can see the gap and the number of drives behind each band, which would clutter the chart if printed.
- **Explorer:** the reader can check whether the all-seasons pattern holds in a single season, which no report figure shows.

## Views that would work as well without interaction

- **None of the three is fully replaceable by its static figure**, but two points are worth knowing.
- **Figure 6** has the weakest case. Its main message is clear without hovering; the hover only adds detail.
- **Explorer:** a plain line chart of the five yearly gaps would answer sub-question 10 faster than changing the season five times. The explorer adds the pattern across bands behind each gap.
- The four static figures stay static because their key numbers are already printed on them.

## Size and what is lost

Every view is far below the limit of about 5,000 data points, so no sampling is needed.

- **Figure 5** draws 1,674 dots from counts by yard line. Nothing is lost: drives on the same yard line are identical in this chart, and their up-and-down position is random anyway.
- **Figures 6, 7 and the explorer** show means, so the spread of points among single drives is not visible. The same is true of the static figures.
- **Single seasons are small.** Of the 150 single-season dots, 43 have 1 to 29 drives and 2 have none (turnover on downs, 1 to 10 yards away, in 2021 and 2025).

## Checks

- **No figure is missing:** all six report figures are in the table (5, 6, 9, 7, 9a and the correlation heat map), plus the explorer.
- **No player names or IDs** are needed by any view.
- **Tried so far:** season choice, group switches and hover on a one-panel trial of figure 7 (Prompt 7.4). The hover on figure 6 and the comparison-group choice have not been tried.
- **To watch on a phone:** the heat map has 15 columns, so it may need to scroll sideways.
