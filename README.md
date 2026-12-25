# mdoctor-blood

[mdoctor](https://github.com/luongnv89/mdoctor), rewritten in [Blood](https://github.com/anomalyco/blood): one small native program that checks the health of a Mac or Linux machine and cleans up caches safely.

> **Early version.** Blood is pre-alpha and changes without notice, so this project pins compiler 0.0.21. For everyday use, prefer the original mdoctor.

```console
$ mdoctor check -m disk
╭─ [1/1] Disk health & free space ─────────────────────────────────────╮
│ • info  Root filesystem usage: 84%                                   │
│         ████████████████░░░░ 84%                                     │
│ • info  78.09 GB free of 494.37 GB                                   │
│ • info  df: /dev/disk3s5, size 494.37 GB, used 409.98 GB, available  │
│         78.09 GB, 84%, mounted on /System/Volumes/Data               │
│ ! warn  Disk is getting full (>= 80%).                               │
╰──────────────────────────────────────────────────────────────────────╯
╭─ Health ─────────────────────────────────────────────────────────────╮
│ Score     ███████████████████░ 96/100 (Excellent)                    │
│ Warnings  1                                                          │
│ Failures  0                                                          │
╰──────────────────────────────────────────────────────────────────────╯
╭─ Next steps ─────────────────────────────────────────────────────────╮
│ 1.  Plan to free space on / soon (currently 84% used).               │
╰──────────────────────────────────────────────────────────────────────╯
```

## Install

> **There is no release yet**, so the installer and `mdoctor update` can't install anything and say so. Until the first release, [build it from source](#build-from-source).

This installs the latest release as `~/.local/bin/mdoctor`:

```sh
curl -fsSL https://raw.githubusercontent.com/luongnv89/mdoctor-blood/main/install.sh | sh
```

You need macOS 15+ on Apple Silicon, or Linux on x86-64 or arm64 with glibc 2.34+ (Ubuntu 22.04, Debian 12 or newer). Later, `mdoctor update` gets a newer release.

The program is called `mdoctor`, like the original. If you use both, choose another name or folder:

```sh
curl -fsSL https://raw.githubusercontent.com/luongnv89/mdoctor-blood/main/install.sh | sh -s -- --name mdoctor-blood --dir ~/bin
```

`MDOCTOR_BINARY_NAME` and `MDOCTOR_BIN_DIR` do the same. The installer never uses `sudo` and never replaces a file that is not this program.

It installs a file only if its SHA-256 checksum is the one in the release. That shows the download is intact, not who made it: the checksum comes from the same place. You can also download the program and `SHA256SUMS` yourself from the [releases](https://github.com/luongnv89/mdoctor-blood/releases).

### Update

```sh
mdoctor update --check   # only says whether there is a newer release
mdoctor update           # installs it
```

This replaces the program you run with the latest release, wherever it is and whatever its name. A program you built from source is replaced too when it is older than the release. It is not replaced when it is up to date or newer.

The new program is downloaded with `curl` into a private folder beside the installed one. It takes its place only if its SHA-256 checksum is the one in the release and it runs on your machine. If anything fails, or you press Ctrl-C, the installed version stays as it was. Only `kill -9` or a crash can leave a `.mdoctor-update.*` folder behind; you can delete it.

`update` never uses `sudo`, so it needs write access to the folder of the program.

### Uninstall

```sh
curl -fsSL https://raw.githubusercontent.com/luongnv89/mdoctor-blood/main/uninstall.sh | sh
```

Add the same `--name` and `--dir` if you chose them. This removes the program and nothing else. Your scores, the [reports](#report) and the cleanup log in `~/.mdoctor-blood` and your whitelist and scope file in `~/.config/mdoctor`, which the original also uses, are kept.

### Build from source

You need macOS 15+ on Apple Silicon with the Xcode Command Line Tools, or Linux with glibc 2.27+ and Clang 16+.

1. [Install Blood](https://github.com/anomalyco/blood#get-started).
2. Build the program:

   ```sh
   git clone https://github.com/luongnv89/mdoctor-blood && cd mdoctor-blood
   blood build mdoctor.main -o ./mdoctor
   ./mdoctor check
   ```

If you also use the original, give this one another name with `-o`.

## Use

The [guidebook](docs/guidebook.md) says which command fits which problem.

| Command | What it does |
|---|---|
| `mdoctor` | Lists the commands with their risk. |
| `mdoctor check` | Runs every health check and gives a score. Saves the score and a [report](#report), and changes nothing else. |
| `mdoctor check -m disk` | Runs one check. |
| `mdoctor check --json` | Writes JSON with the same fields as the original. |
| `mdoctor clean` | Lists what a cleanup would delete. Deletes nothing. |
| `mdoctor clean --force` | Deletes those items, after asking. `--yes` skips the question. Ends with the counts for each module and writes a [log](#cleanup-log). |
| `mdoctor clean --interactive` | Shows a numbered list of the cleanup modules first and covers only those you choose, such as `1,3` or `all`. An empty answer cancels. With `--force` it still asks before deleting. |
| `mdoctor clean -m large_items` | Lists AI models, Android emulators, simulators and unused Docker volumes with their size, on a Mac also folders in `~/.cache`. Deletes only those whose keys you name, such as `--items avd:Pixel_7,volume:old-data`, and only with `--force`. AI models have no key: mdoctor never deletes them. [Large items](docs/safety.md#large-items). |
| `mdoctor fix dns` | Prints the commands that fix a problem. Never runs them. |
| `mdoctor fix all` | Prints the commands of every target except `timemachine`. |
| `mdoctor diagnose` | Finds out why a machine is slow: CPU, memory, swap, disk, zombies, open files and connections. Prints remedies, critical ones first. Never runs them. |
| `mdoctor benchmark` | Measures disk write and read, DNS lookup, HTTPS fetch and gzip speed. Writes a 256 MB file and removes it. |
| `mdoctor update` | Installs the latest release after verifying it. `--check` only says whether there is a newer one. |
| `mdoctor info` | Shows the user, the shell, the CPU, the system, memory and disk, and the versions of installed tools such as Git, pip and Java. |
| `mdoctor list` | Lists all modules. |
| `mdoctor history` | Shows the last 10 scores, `mdoctor history 30` the last 30: how each differs from the run before, its rating (left out on a narrow terminal), and whether the newest one dropped. |
| `mdoctor help` | Shows the commands with their options, the risk of each cleanup module and fix target, and what the [risk levels](#risk-levels) mean. |
| `mdoctor help clean` | Shows the help for one command, like `mdoctor clean --help`. |

`--debug` works with every command. It writes a line to stderr for each program mdoctor ran, so `--json` output stays valid:

```console
$ mdoctor check -m disk --json --debug > report.json
[DEBUG] duration_ms=2 result=exit:0 command=df -Pk /
```

`result` is `exit:` with the exit status, `timed-out`, `not-started` or `stopped` (by a signal to mdoctor). Programs that run together are listed when all of them have ended.

A full check pings 1.1.1.1 and github.com, looks up google.com, and asks your package managers for updates. It saves the score in `~/.mdoctor-blood/history.jsonl` and a [report](#report). If the score can't be saved, mdoctor says why and what to do on stderr. The earlier scores and the exit status don't change.

### Risk levels

The level beside a command or module says how much it can change:

| Level | Meaning |
|---|---|
| `SAFE` | only shows information; writes nothing but mdoctor's own files |
| `LOW` | a small step, such as clearing a cache or restarting a service |
| `MED` | a bigger step, such as emptying the Trash or rebuilding an index |
| `HIGH` | can delete things that can't be made again |

No level promises that a deleted file comes back. The [safety guide](docs/safety.md#risk-levels) says more.

### Report

A full check, also with `--json`, saves a Markdown report as `~/.mdoctor-blood/report.md`. `check -m` saves none. The report has the score, the next steps and every finding. When a package manager reports something, such as problems found by `brew doctor` or a list of outdated packages, its complete output is in the report too, so you don't have to run it again.

- The report before it is kept as `report.1.md`. There are never more than two.
- Tool output can hold private details, such as your user name, folders and installed packages, so only you can read the files. Read a report before you share it.
- Without `--json`, the last line of the output says where the report is.
- If the report can't be saved, mdoctor says why on stderr. The exit status doesn't change.

### Storage

`mdoctor check -m storage` measures these folders with `du` and names the large ones:

- caches, app data, `~/.local` and the other folders in your home directory whose name starts with a dot, and `~/go`
- on a Mac also `~/Library/Developer`, `~/Library/CloudStorage` and the applications in `/Applications` and in the folders directly in it
- the environments of Miniconda and Anaconda
- `node_modules`, `venv`, `.venv` and build output in `~/Projects`, `~/projects`, `~/code`, `~/workspace`, `~/dev` and `~/src`, up to 6 levels deep. A folder such as `target` or `build` is build output only when the file of its project, such as `Cargo.toml`, is beside it
- the scratch files of Claude Code in `/tmp`

The total has each of these folders once, also those too small for a line of their own. Links are left out, and so are single files directly in `~/.cache`, `~/.local` and the like.

A file that several folders share by a hard link counts once in the total. For this, one more `du` measures all the folders together. The line of each folder can still include the file, so the lines can add up to more than the total. If that `du` doesn't finish within 2 minutes or misses a folder, the total is the sum of the separate sizes, and the output says that a shared file can be in it more than once.

What Docker uses is shown when Docker is running. It is not in the total, because the same bytes can be in one of the folders.

A folder that can't be measured within 2 minutes is named and is not in the total. A next step names an `mdoctor clean` module only when that module cleans the folder, and says so when it cleans only a part of it.

### Output on a terminal and in a pipe

On a terminal, `check`, `clean`, `list`, `history`, `info`, `fix`, `diagnose` and `benchmark` draw boxes, tables and meters that fit its width. Below 30 columns there are no frames. When the table of `history` doesn't fit, it leaves out the rating, then also the warnings and failures, so that the other values stay under their headings. If even that doesn't fit, each run takes several lines with all its values. The commands that `fix` prints are never framed or wrapped, so you can copy them.

In a pipe or a file the output is plain text: no boxes, no colors unless `FORCE_COLOR` is on, and the same lines whatever the width. `list` and `history` are then separated by tabs. `--json` is never styled.

`history` writes one line per run, the oldest first: time, score, `up`, `down`, `same` or `-`, rating, warnings and failures. `-` is only for the oldest run that was kept. A drop of the newest score, or that there is no history yet, is reported on stderr:

```console
$ mdoctor history 2 2> /dev/null | cut -f 2,3
81	up
74	down
```

If the history can't be read, mdoctor says why on stderr, with the path of the file. It then writes nothing to stdout, also on a terminal, and ends with status 1.

### Environment variables

These work as in the original. An option wins over its variable, and an empty value is the same as none.

| Variable | Meaning |
|---|---|
| `MDOCTOR_ASSUME_YES` | `true` skips the question of `clean --force`, like `--yes`. Without `--force` it changes nothing |
| `DAYS_OLD_OVERRIDE` | Age limit in whole days for `clean`, like `--days` |
| `DAYS_OLD_NODE_MODULES` | Age limit in whole days for [`node_modules` in your projects](docs/safety.md#old-node_modules), 30 without it. It wins over `--days` and the one above, which can only make this limit longer |
| `MDOCTOR_DOCKER_SAFE_PRUNE` | `false` makes `clean` leave everything of [Docker](docs/safety.md#docker) alone. Without it, `clean` can remove containers, images and build cache |
| `MDOCTOR_ALLOW_DOCKER_PRUNE` | `true` makes `dev_caches` also delete the Docker volumes that no container uses. Without it, `clean` only lists them. It has no effect when the one above is `false` |
| `MDOCTOR_ALLOW_SIMULATOR_PRUNE` | `true` makes `xcode` also delete the [simulators](docs/safety.md#simulators) on older runtimes. Without it, `clean` only lists them |
| `MDOCTOR_CLEANUP_WHITELIST_FILE` | Whitelist to use instead of `~/.config/mdoctor/cleanup_whitelist` |
| `MDOCTOR_CLEANUP_SCOPE_FILE` | [Scope file](docs/safety.md#the-scope-file) to use instead of `~/.config/mdoctor/cleanup_scope.conf`. It must exist |
| `MDOCTOR_DEBUG` | `true` does the same as `--debug` |
| `NO_COLOR`, `MDOCTOR_NO_COLOR` | Any value turns colors off, like `--no-color`. The boxes stay, and every status is also a word |
| `FORCE_COLOR` | Any value but `0`, `false`, `no` and `off` writes colors also to a pipe or with `TERM=dumb`. The two above win over it. A pipe still gets no boxes |
| `TERM` | `dumb` gives a terminal the plain text without colors, unless `FORCE_COLOR` is on |
| `COLUMNS` | Width of the boxes instead of that of the terminal, from 20 to 1000. A value that is not a whole number above 0 is ignored |
| `LC_ALL`, `LC_CTYPE`, `LANG` | The first one that isn't empty must name UTF-8, or a terminal gets only ASCII characters. Names of your own files are shown as they are |

For on and off, `true`, `1`, `yes` and `y` mean on, and `false`, `0`, `no` and `n` mean off, in any case.

A value of the first six that can't be understood stops `clean` with status 2, also in a preview. In `MDOCTOR_DEBUG` it is reported and ignored.

`MDOCTOR_PREFLIGHT_ONLY` stops the original before it deletes. This version has no such step, so `clean --force` is refused while it is on.

[Benchmark](#benchmark) has two variables of its own.

### Exit status

| Status | Meaning |
|---|---|
| 0 | Done. Also a preview, a cancelled menu, a "no" to the question whether to delete, and `check`, `diagnose` or `benchmark` whatever they find, also when a benchmark test failed or was skipped |
| 1 | Something failed: a file could not be read or deleted, `history` could not read the saved scores, a tool could not clean its cache, `sudo` refused, Docker, Homebrew or Xcode could not remove something, the whitelist or the scope file can't be used, a benchmark could not remove its test files, or an update failed. Also `clean --force` when nobody answered the question or there was no terminal to ask it |
| 2 | Wrong command line, unknown command or module, wrong answer to the menu, a key for `--items` that is not in the list, or a variable that `clean` can't understand. Nothing was done |
| 129, 130, 131, 143 | A HUP, INT (Ctrl-C), QUIT or TERM signal stopped `benchmark` or `update`, or `clean --force` while a tool cleaned its cache |

### Benchmark

`mdoctor benchmark` uses `dd`, `nslookup`, `curl` and `gzip`, one after another. Two variables change what it measures:

| Variable | Meaning | Default |
|---|---|---|
| `MDOCTOR_BENCH_HOST` | Host to look up and to fetch over HTTPS. It can't start with `-` | `example.com` |
| `MDOCTOR_BENCH_DIR` | Existing, writable folder for the test files | `~/.cache/mdoctor`, on a Mac `~/Library/Caches/mdoctor` |

A disk test that would measure memory is skipped with the reason: the folder is on a file system in memory, or `dd` can't flush the file or read it past the page cache. For an overlay, the file system that holds its upper folder counts. On ZFS the read test is always skipped, because ZFS can answer reads from its own cache in memory.

Two cases can't be told apart from a disk:

- An overlay whose upper folder is not in the mount table of this system, as in a container or on some live systems, is measured, even if that folder is in memory or on ZFS.
- On a file system that compresses, such as ZFS or Btrfs, the write can look faster than the disk, because the test file is only zeros.

The test files are in a private folder of their own. They are removed at the end, and also when you press Ctrl-C or the run gets a HUP, TERM or QUIT signal. Only `kill -9` or a crash can leave a `mdoctor-bench.*` folder behind; you can delete it.

`MDOCTOR_BENCH_DIR` can't be a system folder, your home folder itself, one of its standard folders such as `Documents`, or anything in `/tmp`. Then the disk and gzip tests are skipped; no other folder is used instead.

## How deleting is kept safe

Where a tool has a command that cleans its own cache, and that command can be held to one folder, mdoctor runs it, such as `pip3 cache purge` for pip. It deletes files itself only for the rest. When a tool is missing or fails, mdoctor says so and never deletes the files instead.

mdoctor's own deleting is all in [`src/safety.blood`](src/safety.blood). A benchmark and an update remove only the files they made. For everything else there is one function, and it removes a path only if:

- it is strictly inside one of 15 known cache, log or trash folders in your home directory, or an Android emulator that you named, or a folder called `node_modules` in one of your project folders, after links in its parent folders are resolved
- it is not a protected folder, not a symbolic link, not in a cache that only its tool may clean, and not in `~/.cache/huggingface` or `~/.ollama`
- your whitelist covers neither it nor anything inside it, and your scope file doesn't keep it if it is in a project
- you passed `--force` and confirmed

A command of a tool follows the same rules, in [`src/tools.blood`](src/tools.blood):

- The preview shows the whole command, the folders it cleans and their size.
- The command names its folder itself, so it cleans the folder in the preview and no other, whatever the settings of the tool say.
- It is not run if your whitelist covers the folder or anything inside it, or if the folder is outside the known ones.
- It gets no option such as `--force` that turns off a check of the tool.
- Only the two for the [package caches](docs/safety.md#system-package-caches) of apt and pacman use `sudo`. They start as `sudo -n`, which fails instead of asking for a password.
- If it fails, takes more than 10 minutes or removes nothing, that is a failure.

Docker's containers, images, build cache and volumes are in no folder of yours, so other checks take the place of the whitelist. mdoctor offers only what no running container uses, which can include the base of an image in use. It names each thing in a command of its own, keeps Docker from removing more than that, and never forces it. It talks only to a Docker on this machine. [What goes and what stays](docs/safety.md#docker).

Homebrew's commands can't be held to one folder either. The preview shows what Homebrew itself says that it would remove. mdoctor runs a command only if that list is still the same right before, and if your whitelist protects nothing in Homebrew's folders. Homebrew also removes a few kinds of files that it doesn't list. [What goes and how to keep it](docs/safety.md#homebrew).

Xcode's simulators are deleted by Xcode's own `simctl`, on a Mac only. mdoctor names each one in a command of its own. It leaves alone every simulator that isn't shut down, isn't in your home folder or is protected by your whitelist, and looks again right before each command. Those on an older runtime are only listed, unless you set `MDOCTOR_ALLOW_SIMULATOR_PRUNE=true`. [What goes and what stays](docs/safety.md#simulators).

**mdoctor never deletes AI models in `~/.cache/huggingface` or `~/.ollama`**, also with `--force`. `large_items` lists them with the command for you to run. It also lists emulators, simulators, Docker volumes and, on a Mac, folders in `~/.cache`, and deletes only those that you name with `--items` and that nothing uses. mdoctor doesn't recognise models that you keep in another folder: [protect that folder](docs/safety.md#ai-models-are-only-listed).

The package caches of apt and pacman belong to root. `apt` empties `/var/cache/apt/archives`, and `pacman` lets `paccache` remove old versions from `/var/cache/pacman/pkg`. Each command names its folder, so it leaves another one alone, also when root's settings name that. mdoctor uses `sudo` only in a forced run and after you confirmed, and never asks for your password: run `sudo -v` in the same terminal right before. If `sudo` refuses, that is a failure of this one module, and the others go on. [What goes and what can go wrong](docs/safety.md#system-package-caches).

**mdoctor never removes an installed package of your system**, also with `--force`. `apt` and `pacman` list those that nothing needs, with the command for you to run. [Why it doesn't remove them](docs/safety.md#why-packages-are-only-listed).

The [safety guide](docs/safety.md#caches-that-their-own-tool-cleans) lists the commands, and why npm, pnpm, conda and others have none here.

On Linux, crash reports and core dumps in `/var/crash` and `/var/lib/systemd/coredump` are list-only: `clean` shows the ones older than 30 days with their size and never deletes them, also with `--force`. Core dumps in `~/.local/share/apport` are only listed too; old crash reports there are deleted. A folder that can't be read is reported, and `sudo` is not used.

After you confirm, mdoctor plans again and deletes only what is in both plans, and runs only the commands that are in both. An app you opened in the meantime keeps its cache.

To protect a path, add it to `~/.config/mdoctor/cleanup_whitelist`, one per line. This is the same file the original uses. Then look for "protected by your whitelist" in a [preview](docs/safety.md#protect-a-path): a comment behind a path or a typing mistake gives no message, and the path isn't protected. If a line is not a full path, mdoctor refuses to clean anything.

`dev_caches` also deletes the `node_modules` in your project folders that were not changed for more than 30 days, also when you still use the project. `npm install` brings them back. `~/.config/mdoctor/cleanup_scope.conf`, which the original uses too, says where mdoctor looks for them and which it keeps. [How that works](docs/safety.md#old-node_modules).

If something can't be deleted, mdoctor shows the reason and what to look at next, and goes on with the rest. A folder that could not be deleted may still have lost part of its contents.

Deleted items don't go to the Trash and can't be restored. Most caches are made or downloaded again when needed, but these are not, so look for them in the preview:

- iOS device backups older than 90 days
- Xcode archives older than 30 days
- old logs and crash reports, and whatever is in the Trash
- your own packages that `mvn install` put in `~/.m2/repository`
- stopped Docker containers with the files that were written in them, images that you built yourself, and Docker volumes if you allowed them
- old versions of Homebrew packages
- old versions of packages in the cache of pacman, and packages in the cache of apt that no repository has any more
- simulators, with the apps and data in them
- Android emulators and Docker volumes that you named with `--items`

The [safety and recovery guide](docs/safety.md) says what each module deletes, how to protect a path, and what to do when something you need is gone.

### Cleanup log

A forced run adds one JSON object per line to `~/.mdoctor-blood/cleanup.jsonl`, right after each deletion or command:

```json
{"timestamp":"2026-01-02T03:04:05Z","module":"trash","path":"/home/ada/.local/share/Trash/files/old","outcome":"deleted","reason":"","command":""}
{"timestamp":"2026-01-02T03:04:06Z","module":"dev_caches","path":"/home/ada/.cache/pip","outcome":"cleaned","reason":"","command":"env PIP_CACHE_DIR=/home/ada/.cache/pip pip3 cache purge"}
```

`outcome` is `deleted`, `cleaned`, `failed` or `skipped`. For the last two, `reason` says why. `cleaned` means that the tool's own `command` removed files in the folder, which can still be there, or that Docker, Homebrew, Xcode or a command with `sudo` removed something. A command has one line for each folder it cleans, and counts as one item. For something in Docker, `path` is its name, such as `Docker container web (0123456789ab)`. For Homebrew it is `Homebrew cleanup` or `Homebrew packages that nothing needs`. For a simulator it is its name, such as `Simulator Test Phone (iOS 17.5, 0A1B2C3D)`. For a package cache it is `Everything in /var/cache/apt/archives` or `Old packages in /var/cache/pacman/pkg`. Skipped is what mdoctor left alone, such as the cache of a running app, and what changed after the preview.

- A file holds at most 1 MiB. Then it becomes `cleanup.jsonl.1`, which replaces the one before, so there are never more than two.
- The paths are private, so only you can read the files.
- If the log can't be written, mdoctor says so once and goes on without it. It deletes the same items either way, and the exit status doesn't change.

## Compared with the original

| | Original (Bash) | This version |
|---|---|---|
| `check` | 20 modules on macOS, 18 on Debian and Arch | The same modules, with a few findings left out (see below) |
| `clean` | 14 modules on macOS | 11: trash, caches, logs, downloads (lists only), crash_reports (lists only in the Linux system folders), ios_backups, browser, xcode, dev_caches, reclaim (Docker only), large_items. On Debian also apt and on Arch also pacman (the cache only) |
| `fix` | 9 targets on macOS | The same targets. `wifi` says when it finds no Wi-Fi interface instead of assuming `en0`, and `pacman` doesn't list unmerged configuration files |
| `diagnose` | Yes | The same default limits. A signal that can't be read is shown as unavailable, never as healthy |
| `benchmark` | Yes | The same tests and sizes. `/tmp` is refused also when `MDOCTOR_BENCH_DIR` names it, and a failed `dd` is shown as failed, not as a speed |
| `update` | From the channel `stable` or `main` | Only to the latest release. There is no `--channel`: the `main` branch has no built programs to download |
| `clean --interactive` | Yes | Yes, with the cleanup modules this version has |
| Skill for AI agents | Yes, with a script that installs mdoctor | [Yes](skills/mdoctor-blood/SKILL.md), without a script. It leaves deleting to you |

Other differences:

- **Caches are cleaned by their own tool where that is safe.** The original deletes the folders of pip, uv and others itself. This version runs [the command of the tool](docs/safety.md#caches-that-their-own-tool-cleans), and leaves the caches of pnpm and conda alone.
- **Docker is cleaned one thing at a time.** With `MDOCTOR_ALLOW_DOCKER_PRUNE=true` the original runs `docker system prune`, which can also delete what no preview showed. This version removes each unused volume by its name, and leaves a Docker on another machine alone.
- **Homebrew's list comes first.** The preview shows what `brew cleanup -s` and `brew autoremove` would remove, and a list that changes after it stops the command.
- **Simulators are deleted one at a time.** The original runs `simctl delete unavailable`, which chooses itself what goes. This version names each simulator, and shows it first.
- **AI models are only listed.** The original deletes the models of Hugging Face and Ollama that you name with `--items`. This version leaves that to you, with [the command](docs/safety.md#ai-models-are-only-listed).
- **Unused system packages are only listed.** The original removes them with `apt` or `pacman`. This version only cleans the caches, and [says why](docs/safety.md#why-packages-are-only-listed). It never asks for your password, so an unattended `clean --force --yes` without the right to use `sudo` ends with status 1 when there is something in the package cache to clean.
- **Some cleanups are left out.** Git worktrees and build output.
- **The scope file is read more strictly.** The original ignores a line that it doesn't know, and uses its defaults when it can't read the file. This version then cleans nothing, because that line can be the one that keeps a folder. It also doesn't make the file for you, and an `EXCLUDE_GLOB` keeps [a little more](docs/safety.md#the-scope-file).
- **Exit status 2 for a wrong command line.** The original mostly uses 1.
- **An answer from a pipe doesn't count.** `echo y | mdoctor clean --force` is refused with status 1. Use `--yes` or `MDOCTOR_ASSUME_YES=true`.
- **An unclear `MDOCTOR_ASSUME_YES` stops the run.** The original warns and asks.
- **`history 2` compares its first line too.** The original writes `-` there, also when there was an earlier run.
- **`FORCE_COLOR` draws no boxes in a pipe.** The original draws them there too. This version only adds colors to the plain text.
- **Scores can differ.** The formula is the same, but a large folder counts once instead of once more for each large folder inside it, and the applications over 1 GB are one warning that names them all. Docker that is installed but can't be reached is a warning in both `devtools` and `containers`, as in the original, so it costs 8 points in a full check. Pending updates on Arch are a warning only in `updates`; `pacman` just gives their number, where the original warns a second time.
- **The network check tells a little more.** Dropped packets are also counted on Linux, and proxies set in environment variables are also reported on macOS: the names of the variables, never their values.
- **Less is collected.** Public IP address and Wi-Fi signal are not looked up, and no check uses `sudo`. So firewall rules that only root can read are not counted.

### Speed

One benchmark on one Mac, over the modules both versions have (medians):

| | Original (Bash) | This version |
|---|---|---|
| `version` (startup) | 47 ms | 3 ms |
| `check -m disk` | 79 ms | 6 ms |
| `check -m security` | 351 ms | 108 ms |
| `check -m homebrew` | 8.71 s | 7.55 s |
| `clean -m logs` (preview) | 179 ms | 50 ms |

Checks that mostly wait for other programs gain little: `updates` takes about 20 s in both. For some modules, such as `storage`, the two versions do different work, so their times can't be compared directly. [All results, method and caveats](docs/benchmark.md).

## Status

| | macOS (Apple Silicon) | Ubuntu 24.04 (arm64) | Arch |
|---|---|---|---|
| Tests, build, `check`, `clean` preview | Run | Run | Only the preview of `pacman`, in an emulated container |
| `clean --force` on real files | **Not run yet** | Run in a container | Only `pacman`, in an emulated container |
| `benchmark` | **Not run yet** | Run | Not run |
| Install and uninstall scripts, `update` | **Not run yet** | Run with a made-up release | Not run |

On macOS, deleting is tested only against an in-memory file system. Xcode's `simctl` was never run on a real Mac by this project, also not for a preview: simulators are tested only with made-up answers. The Arch reports are tested only with made-up sample output.

## Work on it

```sh
blood test                  # all tests; none of them touches your files
blood check && blood lint   # before you commit
sh tests/install_test.sh ./mdoctor   # install, update and uninstall, in a temporary folder
```

A check never starts a process itself. It lists the commands it needs, they all run in one parallel batch, and the report is made from their answers. That is why the Linux reports can be tested on a Mac. [AGENTS.md](AGENTS.md) shows how to add a check, and [CONTRIBUTING.md](CONTRIBUTING.md) how to set up and open a pull request.

[Changelog](CHANGELOG.md) · [Report a security problem](SECURITY.md)

[MIT license](LICENSE)
