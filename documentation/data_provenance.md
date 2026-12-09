# Data provenance

| Field | Record | Supporting source |
|---|---|---|

<!-- BEGIN download facts (written by scripts/01_download_data.R; do not edit by hand) -->
## Download facts

Written by `scripts/01_download_data.R` on 2026-12-09 15:02:23 PST.

- Landing page: https://github.com/nflverse/nflverse-data/releases/tag/pbp
- Publisher's file list (with checksums), read by the script: https://api.github.com/repos/nflverse/nflverse-data/releases/tags/pbp
- Data dictionary page: https://nflreadr.nflverse.com/articles/dictionary_pbp.html
- Publisher's "updated" time for each data file (UTC): play_by_play_2021.rds: 2026-11-28T19:11:14Z; play_by_play_2022.rds: 2026-11-28T19:11:33Z; play_by_play_2023.rds: 2026-11-28T19:11:28Z; play_by_play_2024.rds: 2026-11-28T19:11:40Z; play_by_play_2025.rds: 2026-11-28T19:12:15Z
- How obtained: scripted download with `download.file()`; no sign-in or click-through needed.
- "Saved in data/raw" is the file's time stamp on this computer, which is when it was downloaded.
- Checksum: SHA-256. "Matches publisher" compares it with the SHA-256 that GitHub lists for the file.
- Rows and columns are as downloaded, read with `readRDS()`. The dictionary is a web page, so it has none.

| File | Address | Saved in data/raw | Size (bytes) | This run | SHA-256 | Matches publisher | Rows | Columns |
|---|---|---|---|---|---|---|---|---|
| play_by_play_2021.rds | https://github.com/nflverse/nflverse-data/releases/download/pbp/play_by_play_2021.rds | 2026-12-07 17:13:50 PST | 16,841,410 | already present, not downloaded again | `3d4e8cbb59c8d7d4a153f68f1f00c95cd567d323aa805030a73976e534b5acb1` | yes | 49,922 | 372 |
| play_by_play_2022.rds | https://github.com/nflverse/nflverse-data/releases/download/pbp/play_by_play_2022.rds | 2026-12-07 17:13:02 PST | 16,922,656 | already present, not downloaded again | `611ba2e738bc2bc2676b8029f6794045ab2fb8895f164d922ba19e3798ee987b` | yes | 49,434 | 372 |
| play_by_play_2023.rds | https://github.com/nflverse/nflverse-data/releases/download/pbp/play_by_play_2023.rds | 2026-12-07 17:12:37 PST | 16,972,135 | already present, not downloaded again | `b584069b50bba3e8e88cfb5cb13708ffed56edf3ca51b520f0677c8003427001` | yes | 49,665 | 372 |
| play_by_play_2024.rds | https://github.com/nflverse/nflverse-data/releases/download/pbp/play_by_play_2024.rds | 2026-12-07 17:12:14 PST | 16,872,250 | already present, not downloaded again | `edf2ddb2aa650025a552aeba4ae44c75bf19846a164db6496e591c96b75aba6f` | yes | 49,492 | 372 |
| play_by_play_2025.rds | https://github.com/nflverse/nflverse-data/releases/download/pbp/play_by_play_2025.rds | 2026-12-07 17:11:54 PST | 16,874,347 | already present, not downloaded again | `2dce669d03918bae355a87d383ea9945e32ffca9ebdd9bb594218f1bebb09b04` | yes | 48,771 | 372 |
| dictionary_pbp.html | https://nflreadr.nflverse.com/articles/dictionary_pbp.html | 2026-12-09 15:01:49 PST | 47,600 | already present, not downloaded again | `fc570bf783bd89b2fbb2303da1bb9c200c2c33148a7511a8ef645a6672409c2d` | not listed by publisher |  |  |
| **All five data files** | | | 84,482,798 | | | | 247,284 | |
<!-- END download facts -->
