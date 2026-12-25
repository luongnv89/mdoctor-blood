# Security policy

## Supported versions

There is no release yet, so fixes go to the `main` branch. Once there are releases, only the latest one gets security fixes.

## Report a vulnerability

Please don't open a public issue. Write to **luongnv89@gmail.com** with:

- the output of `mdoctor version`, the commit if you built it yourself, and your operating system
- the steps that show the problem
- what was deleted, or what an attacker could do

Remove private details from [reports](README.md#report) and [cleanup logs](README.md#cleanup-log) first. They can hold your user name, folders and installed packages.

## What is a vulnerability

- **Deleting too much.** `mdoctor clean` deletes something without `--force`, or something that [the safety guide](docs/safety.md#what-is-never-deleted) says is left alone. `Guard` in [`src/safety.blood`](src/safety.blood) has to prevent this, also for the [commands of other tools](docs/safety.md#caches-that-their-own-tool-cleans) that `clean --force` runs: each may only delete in the folder, or the thing in Docker or the simulator, that the preview shows. `clean` also may not delete a [large item](docs/safety.md#large-items) that you didn't name with `--items`, or anything in `~/.cache/huggingface` or `~/.ollama`. The two commands with `sudo` may only delete in the [package cache](docs/safety.md#system-package-caches) that the preview shows, whatever root's settings say. Homebrew chooses itself what it removes, but its commands may only run under [these rules](docs/safety.md#homebrew).
- **Using root too much.** `mdoctor` starts `sudo` without `--force` or before you confirmed, for another command than the [two for package caches](docs/safety.md#system-package-caches), or removes an installed package of your system.
- **Touching other files.** A benchmark or an update removes or overwrites a file that mdoctor didn't make, other than the program it updates.
- **Installing or removing the wrong program.** `install.sh` or `mdoctor update` installs a file whose SHA-256 checksum isn't the one in the release. Or `install.sh` or `uninstall.sh` replaces or removes a file that isn't mdoctor-blood.
- **Trusting text from outside.** A file name, a setting or the output of another program makes mdoctor run a command, changes a command that `mdoctor fix` or `mdoctor diagnose` prints for you to copy, or controls your terminal.
- **Showing private data.** Another user can read the report or the cleanup log, or a check shows the value of a proxy variable.

## What is not

- **What someone can do who already controls your account or is root.** They can change your `PATH`, your whitelist and mdoctor itself. This includes a program of yours that swaps folders at the very moment mdoctor deletes something.
- **Programs from your `PATH`.** mdoctor runs the `df`, `git` or `brew` it finds there, and with `clean --force` also tools such as `pip3` and `uv`, with your rights. It also takes `sudo` from there. What `sudo` starts is always named by its full path, such as `/usr/bin/apt-get`.
- **A checksum that doesn't prove who made a release.** It comes from the same place as the program, as the [README](README.md#install) says.
- **The normal effect of a command that mdoctor prints** and you run.

A wrong finding or other bug is welcome as an [issue](https://github.com/luongnv89/mdoctor-blood/issues).
