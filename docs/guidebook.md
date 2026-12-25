# Guidebook

Find your problem, run the command. No command on this page deletes your files or changes a setting: `check`, `diagnose` and `clean` without `--force` only look, and `fix` prints commands for you to copy.

The commands are for this program. The original mdoctor has the same name but other modules, so check that `mdoctor version` ends with `(Blood)`. If you built this one yourself, use its path, such as `./mdoctor`.

**System** says where a command works: *all*, *Mac*, *Debian* (also Ubuntu) or *Arch*. Elsewhere mdoctor answers `unknown module`. `mdoctor list` shows what your machine has.

## Start here

```sh
mdoctor check       # every health check, with a score
mdoctor diagnose    # why the machine is slow right now
mdoctor clean       # what a cleanup would delete
```

A full `check` uses the network, and saves its score and a [report](../README.md#report).

## Disk space

| Problem | Command | System |
|---|---|---|
| The disk is almost full | `mdoctor check -m disk` | all |
| What takes the space? | `mdoctor check -m storage` | all |
| Large old files in Downloads | `mdoctor clean -m downloads` | all |
| How much is in the Trash? | `mdoctor clean -m trash` | all |
| Caches of apps | `mdoctor clean -m caches` | all |
| Caches of browsers | `mdoctor clean -m browser` | all |
| Caches of npm, pip, Gradle, Cargo and others | `mdoctor clean -m dev_caches` | all |
| Stopped Docker containers and unused images | `mdoctor clean -m reclaim` | all |
| `node_modules` of projects that didn't change for a month | `mdoctor clean -m dev_caches` | all |
| Docker's build cache | `mdoctor clean -m dev_caches` | all |
| Old versions and downloads of Homebrew packages | `mdoctor clean -m dev_caches` | all |
| Packages that APT downloaded | `mdoctor clean -m apt` | Debian |
| Old versions in the cache of pacman | `mdoctor clean -m pacman` | Arch |
| Build folders of yay | `mdoctor clean -m dev_caches` | Arch |
| Old log files | `mdoctor clean -m logs` | all |
| Old crash reports | `mdoctor clean -m crash_reports` | all |
| Xcode builds and archives | `mdoctor clean -m xcode` | Mac |
| Simulators that Xcode can't run, or on older runtimes | `mdoctor clean -m xcode` | Mac |
| AI models of Hugging Face and Ollama | `mdoctor clean -m large_items` | all |
| Android emulators, unused Docker volumes | `mdoctor clean -m large_items` | all |
| Simulators that you no longer need, folders in `~/.cache` | `mdoctor clean -m large_items` | Mac |
| Old iPhone and iPad backups | `mdoctor clean -m ios_backups` | Mac |

These are previews. Before you add `--force` to one, read [what it deletes and how to protect a path](safety.md). `downloads` never deletes. `large_items` deletes only what you name with [`--items`](safety.md#large-items), and never an AI model. `apt` and `pacman` only clean the cache and need [`sudo`](safety.md#system-package-caches) for that. They never remove an installed package.

## Speed and startup

| Problem | Command | System |
|---|---|---|
| The machine is slow | `mdoctor diagnose` | all |
| High CPU use or little free memory | `mdoctor check -m performance` | all |
| It is hot or loud: what is busy? | `mdoctor check -m performance` | all |
| Processor and memory, and on Linux the temperature | `mdoctor check -m hardware` | all |
| Many programs start with the system | `mdoctor check -m startup` | all |
| How fast are the disk and the network? | `mdoctor benchmark` | all |
| Spotlight doesn't find files | `mdoctor fix spotlight` | Mac |

`benchmark` writes a 256 MB file and removes it at the end.

## Network, sound and devices

| Problem | Command | System |
|---|---|---|
| No internet | `mdoctor check -m network` | all |
| Names of websites aren't found | `mdoctor fix dns` | all |
| Wi-Fi drops | `mdoctor fix wifi` | Mac |
| Is Bluetooth on, and what is connected? | `mdoctor check -m bluetooth` | Mac |
| A Bluetooth device doesn't connect | `mdoctor fix bluetooth` | Mac |
| No sound | `mdoctor fix audio` | Mac |
| Is a USB device seen? | `mdoctor check -m usb` | Mac |
| Is the battery worn out? | `mdoctor check -m battery` | all |

## Security, updates and backups

| Problem | Command | System |
|---|---|---|
| Are the firewall and disk encryption on? | `mdoctor check -m security` | all |
| Are system updates waiting? | `mdoctor check -m updates` | all |
| Is the Time Machine backup intact? | `mdoctor fix timemachine` | Mac |

## Apps and developer tools

| Problem | Command | System |
|---|---|---|
| An app keeps crashing | `mdoctor check -m apps` | all |
| Node.js or npm | `mdoctor check -m node` | all |
| Python or pip | `mdoctor check -m python` | all |
| Git or SSH settings | `mdoctor check -m git_config` | all |
| Missing developer tools | `mdoctor check -m devtools` | all |
| Docker | `mdoctor check -m containers` | all |
| An error in a shell file such as `.zshrc` | `mdoctor check -m shell` | all |
| Homebrew: find problems | `mdoctor check -m homebrew` | Mac |
| Homebrew: update and clean up | `mdoctor fix homebrew` | Mac |
| Homebrew can't write to its folders | `mdoctor fix permissions` | Mac |
| APT: find problems | `mdoctor check -m apt` | Debian |
| APT: repair and upgrade packages | `mdoctor fix apt` | Debian |
| APT: which packages does nothing need? | `mdoctor clean -m apt` | Debian |
| pacman: find problems | `mdoctor check -m pacman` | Arch |
| pacman: upgrade packages | `mdoctor fix pacman` | Arch |
| pacman: which packages does nothing need? | `mdoctor clean -m pacman` | Arch |

## For scripts and bug reports

| Need | Command |
|---|---|
| One check as JSON | `mdoctor check -m disk --json` |
| Has the score dropped? | `mdoctor history` |
| Versions of the system and tools | `mdoctor info` |
| Which programs did mdoctor run? | `mdoctor check -m disk --debug` |
| Every option of a command | `mdoctor help clean` |

The README lists the [exit statuses](../README.md#exit-status) and the [environment variables](../README.md#environment-variables).
