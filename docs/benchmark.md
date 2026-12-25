# Benchmark: original mdoctor (bash) and this version (blood)

Only the modules both versions have were compared. The data for every run is in [benchmark-2026-12-24.csv](benchmark-2026-12-24.csv).

- **bash**: mdoctor 5.0.0+ba0aa94 (shell scripts, run by Homebrew's bash through `env`, not the system bash 3.2)
- **blood**: mdoctor 0.1.0, commit e05c0e1 (compiled arm64 binary, used as already built)
- Run on 2026-12-24, 08:06 to 08:27 local time, on a 10-core Apple silicon laptop with 32 GB of memory
- All 20 check modules and 9 clean previews ran. None were skipped, no run hit the 600 s cap, and all 362 runs exited 0.

## Results in short

- **Startup:** blood takes about 3 ms and bash about 47 ms.
- **Short checks:** blood was faster in 14 of the 15 checks that finish in under a second. The bluetooth ranges overlap, so no difference is claimed there. The 14 include network, where bash does extra work.
- **Checks that wait on other tools:** homebrew, node and python differ by 0.4 to 1.2 s at the median, with nearly equal CPU time. In updates, both versions wait about 20 s for `softwareupdate`.
- **Clean previews:** blood was faster in the seven modules with 5 pairs. For caches, bash also measures folders it then skips.
- **Five ratios are not like for like**, marked * in the tables: check storage (3.98), check network (10.11), clean caches (14.28), clean xcode (416) and clean dev_caches (1.00). See "Where the work differs".

"Ranges apart" means the slowest run of one version was still faster than the fastest run of the other. Ratios are bash median / blood median, so above 1 means blood took less time.

How many times as long bash took, for the 17 checks that are like for like and have 5 pairs:

```mermaid
%%{init: {"xyChart": {"width": 860, "height": 474, "chartOrientation": "horizontal", "showDataLabel": true, "showDataLabelOutsideBar": true, "xAxis": {"labelPadding": 12}}, "themeVariables": {"xyChart": {"plotColorPalette": "#257de0"}}}}%%
xychart-beta
    title "Checks: bash median / blood median"
    x-axis ["disk", "git_config", "system", "shell", "performance", "apps", "security", "containers", "bluetooth", "battery", "devtools", "hardware", "usb", "startup", "python", "node", "homebrew"]
    y-axis "times as long in bash" 0 --> 13.8
    bar [12.9, 12.32, 9.24, 7.12, 4.89, 4.16, 3.25, 2.18, 2.07, 2.03, 1.92, 1.61, 1.52, 1.45, 1.35, 1.17, 1.15]
```

Left out: storage and network (not like for like) and updates (2 pairs). The bluetooth ranges overlap, so no difference is claimed for it.

In the two-colour bar charts below, the red bar is drawn on top of the blue one. Both start at zero, so they are not added together, and blood is the shorter bar in every row. Exact values are in the tables.

## Startup (`version`)

| Module | Pairs | bash median (min–max) | blood median (min–max) | bash/blood | Ranges | CPU bash / blood (median) |
|---|---|---|---|---|---|---|
| version | 20 | 46.9 ms (44.2 ms–57.3 ms) | 3.3 ms (2.8 ms–3.8 ms) | 14.00 | apart | 39.1 ms / 2.3 ms |

```mermaid
%%{init: {"xyChart": {"width": 860, "height": 360}, "themeVariables": {"xyChart": {"plotColorPalette": "#257de0, #dc2430"}}}}%%
xychart-beta
    title "Startup, wall time of each pair (blue: bash, red: blood)"
    x-axis "pair" [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]
    y-axis "milliseconds" 0 --> 60
    line [48.4, 47.1, 55.5, 50.5, 49.9, 46.7, 45.5, 50.9, 54.2, 57.3, 51.7, 49.5, 46.3, 45.4, 46.1, 44.3, 45.4, 45.6, 44.8, 44.2]
    line [3.6, 3.8, 3.6, 3.8, 3.7, 3.6, 3, 2.9, 3.4, 3.6, 3.8, 3.8, 3.1, 2.8, 3.3, 3.1, 3, 3.3, 3.2, 2.8]
```

## Check modules

| Module | Pairs | bash median (min–max) | blood median (min–max) | bash/blood | Ranges | CPU bash / blood (median) |
|---|---|---|---|---|---|---|
| battery | 5 | 240.0 ms (232.5 ms–307.5 ms) | 118.4 ms (113.8 ms–184.7 ms) | 2.03 | apart | 186.3 ms / 108.3 ms |
| hardware | 5 | 206.5 ms (195.5 ms–271.9 ms) | 128.3 ms (115.3 ms–190.8 ms) | 1.61 | apart | 157.3 ms / 92.0 ms |
| bluetooth | 5 | 252.4 ms (175.1 ms–257.8 ms) | 122.2 ms (108.9 ms–179.5 ms) | 2.07 | overlap | 134.0 ms / 81.3 ms |
| usb | 5 | 149.3 ms (145.2 ms–213.2 ms) | 98.5 ms (88.3 ms–101.8 ms) | 1.52 | apart | 115.2 ms / 65.4 ms |
| system | 5 | 125.7 ms (123.9 ms–134.8 ms) | 13.6 ms (13.0 ms–15.6 ms) | 9.24 | apart | 102.3 ms / 23.6 ms |
| disk | 5 | 78.7 ms (77.0 ms–88.6 ms) | 6.1 ms (5.8 ms–7.0 ms) | 12.90 | apart | 66.1 ms / 4.6 ms |
| updates | 2 | 20.64 s (20.55 s–20.73 s) | 20.33 s (20.32 s–20.35 s) | 1.01 | apart, 2 pairs only | 119.0 ms / 55.8 ms |
| security | 5 | 351.2 ms (340.6 ms–373.2 ms) | 108.0 ms (104.9 ms–114.0 ms) | 3.25 | apart | 260.5 ms / 146.6 ms |
| startup | 5 | 209.1 ms (201.6 ms–219.0 ms) | 144.6 ms (137.6 ms–146.3 ms) | 1.45 | apart | 121.3 ms / 63.3 ms |
| network * | 5 | 383.3 ms (368.7 ms–404.1 ms) | 37.9 ms (36.0 ms–40.1 ms) | 10.11 | apart | 181.2 ms / 45.0 ms |
| performance | 5 | 225.1 ms (221.0 ms–249.6 ms) | 46.0 ms (44.6 ms–46.5 ms) | 4.89 | apart | 221.7 ms / 129.5 ms |
| storage * | 1 | 346.43 s | 86.96 s | 3.98 | one pair, no range | 169.88 s / 152.19 s |
| homebrew | 5 | 8.71 s (8.65 s–9.09 s) | 7.55 s (7.24 s–8.14 s) | 1.15 | apart | 7.98 s / 8.01 s |
| node | 5 | 5.95 s (5.88 s–5.99 s) | 5.07 s (5.00 s–5.16 s) | 1.17 | apart | 6.85 s / 6.75 s |
| python | 5 | 1.39 s (1.38 s–1.41 s) | 1.03 s (1.03 s–1.04 s) | 1.35 | apart | 1.36 s / 1.30 s |
| devtools | 5 | 229.0 ms (215.6 ms–243.4 ms) | 119.1 ms (117.2 ms–198.3 ms) | 1.92 | apart | 472.4 ms / 379.6 ms |
| shell | 5 | 92.5 ms (89.3 ms–95.9 ms) | 13.0 ms (12.5 ms–18.0 ms) | 7.12 | apart | 77.5 ms / 19.9 ms |
| apps | 5 | 160.7 ms (158.8 ms–164.6 ms) | 38.6 ms (38.1 ms–39.7 ms) | 4.16 | apart | 137.6 ms / 21.2 ms |
| git_config | 5 | 151.5 ms (144.5 ms–155.8 ms) | 12.3 ms (11.6 ms–17.8 ms) | 12.32 | apart | 126.2 ms / 27.6 ms |
| containers | 5 | 506.0 ms (486.1 ms–590.2 ms) | 232.6 ms (206.4 ms–265.8 ms) | 2.18 | apart | 593.4 ms / 489.2 ms |

\* Not like for like. With 2 pairs (updates) or 1 pair (storage) there is too little data to call a difference real.

```mermaid
%%{init: {"xyChart": {"width": 860, "height": 490, "chartOrientation": "horizontal", "xAxis": {"labelPadding": 12}}, "themeVariables": {"xyChart": {"plotColorPalette": "#257de0, #dc2430"}}}}%%
xychart-beta
    title "Short checks, median wall time (blue: bash, red: blood)"
    x-axis ["containers", "network *", "security", "bluetooth", "battery", "devtools", "performance", "startup", "hardware", "apps", "git_config", "usb", "system", "shell", "disk"]
    y-axis "milliseconds" 0 --> 540
    bar [506, 383.3, 351.2, 252.4, 240, 229, 225.1, 209.1, 206.5, 160.7, 151.5, 149.3, 125.7, 92.5, 78.7]
    bar [232.6, 37.9, 108, 122.2, 118.4, 119.1, 46, 144.6, 128.3, 38.6, 12.3, 98.5, 13.6, 13, 6.1]
```

\* Not like for like: bash does extra work in network. The bluetooth ranges overlap.

```mermaid
%%{init: {"xyChart": {"width": 860, "height": 215, "chartOrientation": "horizontal", "xAxis": {"labelPadding": 12}}, "themeVariables": {"xyChart": {"plotColorPalette": "#257de0, #dc2430"}}}}%%
xychart-beta
    title "Checks that wait on other tools, median wall time (blue: bash, red: blood)"
    x-axis ["homebrew", "node", "python"]
    y-axis "seconds" 0 --> 9.4
    bar [8.71, 5.95, 1.39]
    bar [7.55, 5.07, 1.03]
```

Updates (about 20 s in both) and storage (one pair) are left out.

## Clean modules (preview only)

| Module | Pairs | bash median (min–max) | blood median (min–max) | bash/blood | Ranges | CPU bash / blood (median) |
|---|---|---|---|---|---|---|
| trash | 5 | 125.2 ms (118.9 ms–126.9 ms) | 39.7 ms (38.5 ms–42.3 ms) | 3.15 | apart | 105.4 ms / 37.7 ms |
| caches * | 5 | 1.95 s (1.90 s–2.04 s) | 136.4 ms (129.0 ms–149.5 ms) | 14.28 | apart | 811.0 ms / 134.2 ms |
| logs | 5 | 179.2 ms (174.7 ms–185.2 ms) | 50.0 ms (49.2 ms–57.2 ms) | 3.58 | apart | 157.9 ms / 47.8 ms |
| downloads | 5 | 96.1 ms (90.7 ms–99.4 ms) | 38.9 ms (37.7 ms–39.6 ms) | 2.47 | apart | 81.7 ms / 36.3 ms |
| crash_reports | 5 | 156.3 ms (151.6 ms–171.2 ms) | 38.8 ms (38.3 ms–46.3 ms) | 4.03 | apart | 134.6 ms / 36.7 ms |
| ios_backups | 5 | 114.6 ms (108.2 ms–126.5 ms) | 39.5 ms (37.1 ms–41.0 ms) | 2.90 | apart | 97.6 ms / 36.6 ms |
| browser | 5 | 220.3 ms (207.9 ms–248.4 ms) | 46.6 ms (45.6 ms–49.7 ms) | 4.73 | apart | 160.9 ms / 44.4 ms |
| xcode * | 2 | 20.23 s (20.23 s–20.23 s) | 48.6 ms (42.3 ms–54.9 ms) | 416.23 | apart, 2 pairs only | 369.4 ms / 45.8 ms |
| dev_caches * | 2 | 65.60 s (65.47 s–65.73 s) | 65.74 s (65.61 s–65.87 s) | 1.00 | overlap | 38.14 s / 37.87 s |

\* Not like for like. With 2 pairs, xcode and dev_caches are indicative only. The xcode gap is explained by a timeout.

```mermaid
%%{init: {"xyChart": {"width": 860, "height": 256, "chartOrientation": "horizontal", "xAxis": {"labelPadding": 12}}, "themeVariables": {"xyChart": {"plotColorPalette": "#257de0, #dc2430"}}}}%%
xychart-beta
    title "Clean previews, median wall time (blue: bash, red: blood)"
    x-axis ["browser", "logs", "crash_reports", "trash", "ios_backups", "downloads"]
    y-axis "milliseconds" 0 --> 235
    bar [220.3, 179.2, 156.3, 125.2, 114.6, 96.1]
    bar [46.6, 50, 38.8, 39.7, 39.5, 38.9]
```

Left out because they are not like for like: caches, xcode and dev_caches.

## Where the work differs

General: a bash check runs its probes mostly one after another. Blood runs them up to 12 at a time, so its CPU time can exceed its wall time. Before a bash clean preview, the module's size is estimated in a separate pass, and the preview then walks the folders again.

How a check runs its probes (a sketch, not measured data):

```mermaid
flowchart LR
    subgraph blood["blood: up to 12 at a time"]
        direction LR
        s[list the probes] --> p1[probe 1] & p2[probe 2] & p3[probe 3] & p4[more probes] --> r[report]
    end
    subgraph bash["bash: mostly one after another"]
        direction LR
        b1[probe 1] --> b2[probe 2] --> b3[probe 3] --> b4[more probes] --> br[report]
    end
```

### Not like for like

| Module | Difference |
|---|---|
| check storage | bash also scans project build output, agent scratch files, cloud storage, `~/.local` and Docker disk usage. Blood did none of these at the commit measured here; it does now. Blood allows 120 s per folder; bash uses 30 s by default and 180 s for the largest scans. Neither reported a folder that timed out. Bash ran first, so blood may have had a warmer file cache. CPU time was close (170 s and 152 s), so much of the wall-time gap may come from blood measuring folders in parallel. |
| clean xcode | In every bash run, including the warm-up, `xcrun simctl list devices` hit its 10 s limit twice, which is about 20 of the 20.2 s. Blood did not list simulators at the commit measured here; it does now, with a limit of 60 s. The ratio of 416 measures that timeout, not the speed of the shared work. |
| clean dev_caches | Equal times, different results. Bash's 30 s limit stopped the size measurement of the uv cache, once in the estimate and again in the preview, which is about 60 of its 65 s. It reports that size as unknown and estimates 555.50 MB in total. Blood measured the whole cache and reports 52.31 GB. Bash also checks Docker, Xcode build data and old `node_modules`. |
| clean caches | Both list 29 items to remove. Bash's estimate (2.68 GB) includes folders it then skips because their app is running; blood measures only what it would remove (1.13 GB). Bash also runs `pgrep` for each folder, where blood reads the process list once. |
| check network | bash also looks up the public IP address over HTTPS and reads interface error counters. Blood did neither at the commit measured here; it reads the counters now, but still not the public IP address. |

### Small differences

| Module | Difference |
|---|---|
| check updates | Same `softwareupdate` lookup, which takes nearly all the time. The bash warm-up took 30.9 s and the blood warm-up 21.0 s, so this lookup varies by more than the 0.3 s gap in the table. |
| check homebrew | Same tools and findings. Bash limits `brew doctor` and `brew outdated` to 30 s, blood to 60 s; neither was reached. Blood turns off Homebrew's auto-update for `brew outdated`. |
| check node, python | Same tools and same counts of outdated packages. Bash also saves the full tool output to temporary files. |
| check shell | blood also checks the syntax of `.profile`; bash only reports that it exists. The two detect missing sourced files with different rules. |
| check apps | Same crash and app totals. Bash lists top crashing apps per folder, blood merges the folders. |
| check containers | Same findings. Blood also reports the build cache. |
| check disk | bash also prints the `df` table. Blood didn't at the commit measured here; it shows the row of the root file system now. |
| clean crash_reports | Nothing to remove in either. Bash also names the system-wide report folder and says it is out of scope. |
| clean browser | Same 3 items and same size. |
| clean trash, logs, downloads, ios_backups | Nothing to remove in either, so these times mostly show fixed overhead, not cleaning speed. |
| check battery, hardware, bluetooth, usb, system, security, startup, git_config, performance, devtools | Same findings apart from wording and live values. For usb, both found no USB information. |

## Method

```mermaid
flowchart LR
    w["Warm-up<br/>one run per version, discarded"] --> p1["Pair 1<br/>bash, then blood"] --> p2["Pair 2<br/>blood, then bash"] --> p3["More pairs<br/>order keeps alternating"] --> m["Median, min and max<br/>per version"]
```

- One script (Python 3 standard library) ran one command at a time, with stdin from `/dev/null` and output saved to a file. Only `version`, `check -m MODULE` and `clean -m MODULE` were run.
- Each module had one discarded warm-up per version, then pairs in alternating order (AB, BA, ...). It had 5 pairs, or 2 if a warm-up took over 20 s (updates, xcode, dev_caches).
- Storage had 1 pair and no warm-up. Startup had 20 pairs, after one discarded warm-up per version.
- Wall time runs from process start to exit. CPU time is user + system for the command and the child processes it waited for. Work done by system services or the Docker daemon is not included.
- Every run is in [the CSV](benchmark-2026-12-24.csv), with warm-ups marked `warmup`. The `order` column gives the position within the module.

## Load during the runs

1-minute load before each run: minimum 1.73, median 3.96, maximum 6.06, on 10 cores.

| Part | Min | Median | Max |
|---|---|---|---|
| startup | 1.97 | 1.97 | 1.97 |
| check | 1.89 | 3.73 | 5.57 |
| clean | 1.73 | 5.51 | 6.06 |

```mermaid
%%{init: {"xyChart": {"width": 860, "height": 360}, "themeVariables": {"xyChart": {"plotColorPalette": "#257de0"}}}}%%
xychart-beta
    title "1-minute load before each run"
    x-axis "run, in CSV order" 1 --> 362
    y-axis "load (10 cores)" 0 --> 10
    line [1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.97, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.89, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 1.9, 2.04, 2.94, 3.06, 4.98, 4.73, 4.13, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.96, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 3.97, 2.93, 3.38, 2.84, 2.7, 2.59, 2.95, 3.42, 3.3, 3.1, 3.72, 3.74, 3.7, 3.53, 3.72, 4.25, 4.23, 4.45, 4.26, 4.48, 4.36, 4.14, 3.96, 4.05, 3.88, 3.65, 3.92, 3.92, 3.69, 3.69, 3.69, 3.69, 3.69, 3.47, 3.47, 3.47, 3.47, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 3.27, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.57, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.45, 5.89, 5.89, 5.89, 5.89, 5.89, 6.06, 6.06, 6.06, 6.06, 6.06, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.73, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.51, 5.29, 5.29, 4.83, 4.83, 4.83, 4.51, 3.31, 2.44, 2.13, 1.73, 2.39]
```

Runs 1–42 are startup, 43–266 check and 267–362 clean, warm-ups included. The axis counts runs, not time: the two storage runs took about 7 of the 21 minutes but are only two points.

Other programs were left running, and some source files were read while the benchmark ran. The benchmark itself also adds to the load.

## Caveats

- One machine and one session. Results depend on this home folder, its caches and the network at the time.
- File caches were warm after the first run of each module, so these are not cold-start times.
- Load changed between modules. Alternating the order protects the comparison within a module, but not between modules.
- Findings come from reading the saved output of one measured run per version and the source code, plus a search of every saved output for reported timeouts. Blood does not report every probe that times out, so a silent one is possible.
- The bash clean previews add entries to mdoctor's own operations and cleanup logs, and some bash checks write temporary files. Nothing was deleted, and neither repository was changed.
