# Beyond Field Position: Testing for Momentum After NFL Turnovers

Cole Snyder

BUAN 314 course project, University of San Diego, Fall 2026

## Problem statements

**Descriptive.** An NFL play caller, whether it be the head coach or offensive coordinator, needs to know how many points per drive as well as the touchdown rate for drives that start after a takeaway, turnover on downs, or any other way, compared over the 2021-2025 regular seasons for drives within the same 10-yard band of starting field position. The goal is to determine whether drives that start with a takeaway produce more points than what field position explains on its own, so the play caller can decide how aggressively he should call plays after the team's defense or special teams produces a takeaway.

**Predictive.** At the first snap of the drive, the NFL play caller wants to predict the points his offense will score on a drive (0-8) and whether it results in a score (touchdown or field goal) using drives from the 2021-2025 NFL regular seasons based on how the drive started, his offense's starting field position, the score margin, how much time is left in the half, whether his team is at home or away, and the pregame point spread so he can determine how aggressively he should call plays after the team's defense or special teams produces a takeaway.

**Prescriptive.** With these predictions based on drives from the 2021-2025 NFL regular seasons, the play caller must decide how often he should call a deep pass of 20+ air yards on the first play of post-takeaway drives to maximize his offense's expected points per drive, while keeping the chance of the drive ending in a turnover under 10%. This would allow him to determine a 20+ air yard pass rate in his game plan before the game starts.

## Deliverables

| Item | Link |
|---|---|
| Static report (PDF) | [static_report.pdf](https://css54255.github.io/buan314-370-project-snyder/static_report.pdf) |
| Interactive report | [css54255.github.io/buan314-370-project-snyder](https://css54255.github.io/buan314-370-project-snyder/) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## Data

- **Source:** NFL play-by-play data for the 2021-2025 seasons, published by [nflverse](https://github.com/nflverse/nflverse-data/releases/tag/pbp). Data dictionary: <https://nflreadr.nflverse.com/articles/dictionary_pbp.html>.
- **License:** CC-BY-4.0. Credit: nflverse.
- **How to obtain it:** the raw files are not in this repository because they contain player names. `scripts/01_download_data.R` downloads them into `data/raw` (about 85 MB; no account or password needed). The master script runs it for you.
- **Which version:** nflverse rebuilds these files from time to time and keeps only the newest. The files used here were downloaded on 2026-12-07; their sizes and SHA-256 checksums are in [documentation/data_provenance.md](documentation/data_provenance.md). The download script compares any file in `data/raw` with the publisher's current checksum and warns if they differ; it never replaces a file that is already there.
- **Publisher update on 2026-12-17:** nflverse replaced all five files with a rebuilt version, so a download made after that date gets the newer files. They were compared with the files used here: same plays and columns; the only changes are a cleaned-up `surface` column and rounding noise (at most 0.000000000000007) in some of nflverse's own probability and EPA columns. None of these columns is used by the cleaning script. A test copy run with the newer files gave the same processed data, tables, figures, codebook, wrangling log and validation results. Two documentation files will differ in such a copy: the download facts in `documentation/data_provenance.md` (new date and checksums) and `documentation/data_audit.md` (findings 15 and 16, both about `surface`, drop to 0 rows). Details: section "Publisher update after download" in [documentation/data_provenance.md](documentation/data_provenance.md); evidence in `output/tables/publisher_update_summary.csv` and `output/tables/publisher_update_columns.csv`.

## Software

- R 4.6 (4.6.1 was used) and RStudio.
- R packages: ggplot2, jsonlite, digest, colorspace, farver, scales, ragg. The exact versions used, with the 18 packages these depend on, are recorded in `renv.lock`; a plain-text copy is in [documentation/software_versions.txt](documentation/software_versions.txt).
- Step 3 below installs the packages from CRAN. On 2026-12-17 CRAN served exactly the versions used, as ready-made Windows files. CRAN keeps only the newest version of each package, so after a package is updated it installs the newer version.
- Backup for the exact versions later: replace the address in step 3 with `https://packagemanager.posit.co/cran/2026-12-16`, a copy of CRAN frozen on 2026-12-16 (Posit Package Manager). It has every recorded version, but its Windows files are different builds, and Windows 11's Smart App Control blocked two of them on the author's laptop (`textshaping` and `cli`); if R reports "An Application Control policy has blocked this file", use CRAN instead.
- On Linux, the packages are built from source, and ragg and textshaping need system libraries (freetype, harfbuzz, fribidi, libpng, libtiff, libjpeg, libwebp) installed first. On Windows and Mac, CRAN provides ready-made versions (tested on Windows only).
- An internet connection for the first script.

## How to run

1. Download this repository: on GitHub, click **Code**, then **Download ZIP**, and unzip it.
2. Double-click `BUAN314_project_snyder.Rproj` to open the project in RStudio.
3. In the RStudio console, install the packages once:
   `install.packages(c("ggplot2", "jsonlite", "digest", "colorspace", "farver", "scales", "ragg"), repos = "https://cloud.r-project.org")`
4. In the console, run `source("run_all.R")`. It runs the eleven numbered scripts in order, each in a new R session, and reports each one as it finishes.
5. When it ends, it prints a summary of each script and the list of files it wrote. The tables are in `output/tables`, the figures in `output/figures` and the processed data in `data/processed/drives.csv`.

**How these steps were tested:** on 2026-12-17 the author downloaded this repository from GitHub as a ZIP into a new folder outside the project, followed steps 2, 4 and 5 in RStudio on Windows 11 (step 3 was skipped because the same package versions were already installed), and compared the outputs with the originals: the processed data, all 44 tables, all 11 PNG figures, the codebook and the wrangling log were identical (58 of 58 files). The same test, run without RStudio and with the packages installed into an empty library, also matched every output, with the PDF figures differing only in their stored creation date; the only other differences were the provenance record and the audit, which reflect nflverse's update of the raw files on 2026-12-17 (see Data above). No classmate has followed these steps.

**Expected run time:** about 3 to 6 minutes once the raw files are downloaded, plus the time to download about 85 MB the first time. On the author's laptop, full runs took 3.2 to 3.4 minutes when R was started on its own, and 5.4 minutes (6.5 with the download) inside RStudio, where every script was slower. The audit script (02) takes the longest: about 2 minutes on its own, 3.6 minutes inside RStudio.

**Known problems:**

- On some Windows computers, R closes with an error code (127 or 255) after a script that uses ggplot2 has finished all its work. `run_all.R` checks whether each script reached its last line, so such a script is reported as "finished (R closed with code ... afterwards)" and the run continues. A script that really fails stops the run with its name.
- With R 4.6.1, the scripts that use ggplot2 print "package 'ggplot2' was built under R version 4.6.2". This is only a notice: versions within R 4.6 work with each other.
- The PDF figures store the date they were made, so each run gives PDFs that differ from the committed ones in that date only. The PNG figures and all tables are identical from run to run.
- If the project folder is synced by OneDrive (or a similar service), a figure file can be busy for a moment while it is being uploaded. Scripts 08 and 09 then try again, up to 10 times, and print a note such as "... was busy; written on try 2"; the run continues. If a file is open in another program, close it before running.

## Folders

| Folder or file | Contents |
|---|---|
| `run_all.R` | Master script: runs every numbered script in order |
| `renv.lock` | The R and package versions used, for reinstalling them with renv |
| `record_versions.R` | Writes `renv.lock` and `documentation/software_versions.txt`; run only when package versions change |
| `compare_publisher_update.R` | Compares the raw files used here with a newer release from nflverse (counts and column names only); not part of the run, because it needs both versions |
| `scripts` | The eleven numbered R scripts |
| `data/raw` | Files as downloaded; created by `01_download_data.R`, not on GitHub |
| `data/processed` | `drives.csv`, the analysis-ready data: one row per drive |
| `output/tables` | Summary tables and model results (CSV) |
| `output/figures` | Figures, as PNG and PDF |
| `output/figure_colors.json` | The figure colors, for the interactive report |
| `output/page_data.json` | The data the interactive report draws, also written inside `docs/index.html` |
| `documentation` | Proposal, data provenance, audit, cleaning plan, codebook, wrangling log, exploration plan, interactive report plan, report draft, prompt log, postmortem |
| `report` | The compiled static report (`static_report.pdf`, compiled in Overleaf). If GitHub does not display the PDF, [open it here](https://css54255.github.io/buan314-370-project-snyder/static_report.pdf) |
| `report/static` | LaTeX source of the static report, written by `scripts/10_report.R` |
| `docs` | Interactive report (`index.html`) and the copy of the static report that its links open (`static_report.pdf`, same file as in `report`) |

## Script table

Run order is the number at the start of each name. `run_all.R` runs them all; each can also be run on its own with the project folder as the working directory.

| Order | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 1 | `01_download_data.R` | Downloads the five season files and the data dictionary if they are missing; checks each file against the publisher's checksum; never replaces a file already in `data/raw` | Publisher's file list on GitHub (internet); `data/raw` | `data/raw/play_by_play_2021.rds` to `_2025.rds`, `data/raw/dictionary_pbp.html`; the download facts section of `documentation/data_provenance.md` (only when it downloads a file) | jsonlite, digest |
| 2 | `02_audit_data.R` | Audits the raw files (types, missing values, odd values) and reports only; fixes and saves no data | `data/raw` (five season files and the dictionary) | `documentation/data_audit.md` | jsonlite |
| 3 | `03_clean_data.R` | Carries out the 22 approved cleaning steps, turning plays into one row per drive; stops if any count differs from the plan | `data/raw` (five season files) | `data/processed/drives.csv`; its rows in `documentation/wrangling_log.md` | none (base R) |
| 4 | `04_write_codebook.R` | Writes the codebook, with definitions quoted from the publisher's dictionary or the cleaning plan, and checks every variable against its allowed values | `data/processed/drives.csv`, `data/raw/dictionary_pbp.html` | `documentation/codebook.md` | jsonlite |
| 5 | `05_validate_data.R` | Runs 29 tests on the processed data, with the rules read from the codebook, wrangling log and provenance record; stops if any test fails | `data/processed/drives.csv`, `documentation/codebook.md`, `documentation/wrangling_log.md`, `documentation/data_provenance.md`, `data/raw` | nothing (prints the test results) | digest |
| 6 | `06_explore.R` | Computes the summary tables for the 12 sub-questions, the three checks on sub-question 9 and the correlation matrix | `data/processed/drives.csv`, `documentation/codebook.md` | 30 tables in `output/tables` (`01a_...` to `12b_...`, `correlation_matrix.csv`, `correlation_pairs.csv`); `output/figures/correlation_heatmap.png` | ggplot2, ragg |
| 7 | `07_figure_style.R` | Defines the one style and the fixed colors used by every figure, and the function scripts 08 and 09 use to save figures; checks the colors for color-vision deficiency | `data/processed/drives.csv` | `output/figure_colors.json`, `output/figures/style_sample.png` | ggplot2, jsonlite, colorspace, farver, scales, ragg |
| 8 | `08_figures.R` | Makes the six report figures and checks each figure's numbers against the tables from script 6 | `data/processed/drives.csv`, `documentation/codebook.md`, tables from script 6, `scripts/07_figure_style.R` | `fig05_...`, `fig06_...`, `fig07_...`, `fig09_...`, `fig09a_...`, `fig_correlation_heatmap` in `output/figures` (PNG and PDF) | ggplot2, ragg |
| 9 | `09_models.R` | Plans and fits the two linear regressions (points, and the linear probability model for scoring) on all rows, checks predictions by hand, predicts three cases and computes turnover rates | `data/processed/drives.csv`, `documentation/codebook.md`, `output/tables/correlation_matrix.csv`, `scripts/07_figure_style.R` | 14 tables in `output/tables` (`model_...csv`); `fig_points_predicted_actual`, `fig_points_errors`, `fig_score_probability` in `output/figures` (PNG and PDF) | ggplot2, ragg |
| 10 | `10_report.R` | Typesets the static report: turns the report draft into a LaTeX project for Overleaf, with the tables built from the output files and copies of the figures | `documentation/report_draft.md`, `documentation/codebook.md`, `documentation/wrangling_log.md`, `output/tables` (`model_...csv`), `output/figures` (PDF) | `report/static` (`main.tex`, `sections`, `tables`, `references.bib`, `figures`) | none |
| 11 | `11_page_data.R` | Builds the data for the interactive report, checks them against the output tables, and writes them into the page; the rest of the page is not touched | `data/processed/drives.csv`, `documentation/codebook.md`, `output/tables`, `scripts/07_figure_style.R`, `docs/index.html` | `output/page_data.json`; the data block of `docs/index.html` | ggplot2, jsonlite |

Random elements use a fixed seed (314), so every run gives the same numbers and figures.

## AI-use statement

I used Claude Code (Anthropic's Claude, model Claude Opus 5.5) as an AI assistant on this project. I made the decisions: the research questions, the data source, every cleaning step, the variables in the models, and the figure titles. Claude wrote and ran all of the R code, wrote the HTML, CSS and JavaScript for the interactive report, drafted the documentation, and drafted prompts that I reviewed before sending. I checked its work by approving each cleaning step and model before it ran, comparing reported numbers with the saved tables, relying on scripts that stop when a number does not match the plan and on 29 automatic data tests, and re-running everything from the raw data with one master script. Every prompt and its result is recorded in documentation/prompt_log.md.
