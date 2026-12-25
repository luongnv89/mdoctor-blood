# Changelog

What changed for users, the newest version first, in the format of [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.0] - Unreleased

The first version: [mdoctor](https://github.com/luongnv89/mdoctor) 5.0.0, rewritten in Blood. The README lists [what differs from the original](README.md#compared-with-the-original).

### Added

- `check` runs the health checks, gives a score and saves a Markdown report. `--json` writes the same fields as the original.
- `clean` shows what a cleanup would delete. With `--force` it asks, deletes and writes a log. `--interactive` lets you choose the modules.
- `clean` cleans the caches of pip, uv, pre-commit, Go, Yarn 1 and CocoaPods with [the command of the tool](docs/safety.md#caches-that-their-own-tool-cleans). A tool that is missing or fails is reported, and its files stay.
- `clean` deletes the [`node_modules` in your projects](docs/safety.md#old-node_modules) that were not changed for more than 30 days, with `dev_caches`. `DAYS_OLD_NODE_MODULES` changes the limit. The scope file of the original, `~/.config/mdoctor/cleanup_scope.conf`, says where to look and what to keep. One that can't be read or understood stops the cleanup.
- `clean` removes stopped containers and unused images of [Docker](docs/safety.md#docker), with the new module `reclaim`, and its build cache with `dev_caches`. Volumes go only with `MDOCTOR_ALLOW_DOCKER_PRUNE=true`, and `MDOCTOR_DOCKER_SAFE_PRUNE=false` leaves all of it alone.
- `clean` lets [Homebrew](docs/safety.md#homebrew) remove old versions, old downloads and packages that nothing needs, with `dev_caches`. The preview shows what Homebrew lists.
- `clean` deletes the [simulators](docs/safety.md#simulators) that Xcode can't run, with `xcode`. Those on older runtimes are only listed with their size, and go with `MDOCTOR_ALLOW_SIMULATOR_PRUNE=true`. A simulator that isn't shut down stays.
- `clean` empties the [package cache](docs/safety.md#system-package-caches) of apt with the new module `apt`, and removes old versions from that of pacman with `pacman`. These two commands use `sudo`, only after you confirmed and without asking for a password. An unattended full cleanup without the right to use `sudo` therefore ends with status 1 when there is something to clean there. Installed packages are never removed: those that nothing needs are only listed.
- `clean` empties the build folders of yay with yay's own command, with `dev_caches`. paru has no command that can be held to a preview, so `caches` deletes `~/.cache/paru` like any other folder there.
- `clean` lists AI models, Android emulators, simulators, unused Docker volumes and, on a Mac, folders in `~/.cache` with the new module [`large_items`](docs/safety.md#large-items). It deletes only those that you name with `--items`. AI models in `~/.cache/huggingface` and `~/.ollama` are never deleted, also not by `caches`: the list shows the command for you.
- `fix` prints the commands that solve a problem, and never runs them.
- `diagnose` finds out why a machine is slow.
- `benchmark` measures disk, network and CPU speed.
- `info`, `list`, `history`, `version` and `help`.
- `install.sh`, `uninstall.sh` and `mdoctor update` for released programs, with a check of the SHA-256 checksum.
- Guides: [safety and recovery](docs/safety.md), [which command for which problem](docs/guidebook.md), [contributing](CONTRIBUTING.md), [security](SECURITY.md), and a [skill for AI agents](skills/mdoctor-blood/SKILL.md).
