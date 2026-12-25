# Safety and recovery

What `mdoctor clean` can delete, how to protect a path from it, and what to do when it deleted something you need.

> **Deleted items don't go to the Trash, and mdoctor can't bring them back.** Look at the preview before you add `--force`.

This page is about this program, not about the original mdoctor, which cleans more and has other rules. Both are called `mdoctor`. `mdoctor version` must end with `(Blood)`. If you built this one yourself, use its path, such as `./mdoctor`.

`mdoctor clean --force` is the only command that deletes files mdoctor didn't make itself, or lets another tool do it. `mdoctor fix` only prints commands, and the checks and the whitelist below don't cover those when you run them. The exception is `mdoctor clean` itself, which `mdoctor fix disk` prints with `--force`. `mdoctor fix disk` exists on a Mac only.

## What can be deleted

`mdoctor clean` covers all of these modules, `mdoctor clean -m logs` only one.

| Module | macOS | Linux | Default age limit |
|---|---|---|---|
| `trash` | Everything in `~/.Trash` | Everything in `~/.local/share/Trash/files` and `info` | None |
| `caches` | Everything in `~/Library/Caches`, with [exceptions](#what-is-never-deleted) | Everything in `~/.cache`, with the same exceptions | None |
| `browser` | Caches of Chrome, Safari and Firefox | Caches of Chrome, Chromium and Firefox | None |
| `dev_caches` | Package caches, unused images and build cache of [Docker](#docker), and what [Homebrew](#homebrew) has no use for, see below | The same | None |
| `dev_caches` | [Old `node_modules`](#old-node_modules) in your project folders | The same | 30 days, see below |
| `reclaim` | Stopped containers and unused images of [Docker](#docker) | The same | None |
| `apt` | – | On Debian and Ubuntu: every file in `/var/cache/apt/archives`. Unused packages are [only listed](#why-packages-are-only-listed) | None |
| `pacman` | – | On Arch: [old versions](#system-package-caches) in `/var/cache/pacman/pkg`. Unused packages are only listed | None |
| `logs` | Files in `~/Library/Logs`, except in `DiagnosticReports` | Files in `~/.local/share/mdoctor`, the logs of the original mdoctor | 7 days |
| `crash_reports` | `.crash`, `.ips` and `.diag` files in `~/Library/Logs/DiagnosticReports` | The same kinds of files in `~/.local/share/apport` | 30 days |
| `xcode` | `DerivedData` and simulator caches | – | None |
| `xcode` | `~/Library/Developer/Xcode/Archives` | – | 30 days |
| `xcode` | [Simulators](#simulators) that Xcode can't run. Those on an older runtime only with `MDOCTOR_ALLOW_SIMULATOR_PRUNE=true` | – | None |
| `ios_backups` | `~/Library/Application Support/MobileSync/Backup` | – | 90 days |
| `large_items` | [Large items](#large-items): only lists them, and deletes those that you name with `--items`. Never an AI model | The same, without simulators and `~/.cache` | None |
| `downloads` | Never deletes. Lists files over 500 MB in `~/Downloads` | The same | 7 days |

With an age limit, an item is deleted when its last change was more days ago. Without one, it is deleted however new it is.

> **`--days N` replaces every limit in the table at once**, except that for `node_modules`, and so does `DAYS_OLD_OVERRIDE`. `mdoctor clean --force --days 1` also deletes iOS backups that are a few days old. Use `--days` together with `-m`. It changes nothing for simulators and `large_items`. The limit for `node_modules` can only get longer with it.

### Risk levels

`mdoctor list` and the help show a level beside each module. It says how much the module can change:

| Level | Meaning |
|---|---|
| `SAFE` | only shows information; writes nothing but mdoctor's own files |
| `LOW` | a small step, such as clearing a cache or restarting a service |
| `MED` | a bigger step, such as emptying the Trash or rebuilding an index |
| `HIGH` | can delete things that can't be made again |

No level promises that a deleted file comes back. `trash` and `logs`, for example, are `MED`, but what they delete comes back only from a backup. See [what comes back and what doesn't](#what-comes-back-and-what-doesnt).

### Caches that their own tool cleans

`dev_caches` runs these commands, and those for [Docker](#docker) and [Homebrew](#homebrew). The preview shows each one in full, with its folder and size:

| Tool | Command | What it deletes |
|---|---|---|
| pip | `pip3 cache purge` | Downloads and built packages in `~/.cache/pip`, on a Mac also in `~/Library/Caches/pip` |
| uv | `uv cache clean` | All of `~/.cache/uv` |
| pre-commit | `pre-commit clean` | All of `~/.cache/pre-commit`, and `~/.pre-commit` of old versions |
| Go | `go clean -modcache` | All of `~/go/pkg/mod`: the downloads, and the modules unpacked from them |
| Yarn 1 | `yarn cache clean` | All of `~/.cache/yarn`, on a Mac also of `~/Library/Caches/Yarn` |
| CocoaPods | `pod cache clean --all` | `Pods` in `~/Library/Caches/CocoaPods`, on a Mac |
| yay | `yay -Scc --aur --noconfirm --builddir FOLDER` | The build folders of AUR packages in `~/.cache/yay`. yay keeps the files directly in it |

If you moved a cache with `PIP_CACHE_DIR`, `UV_CACHE_DIR`, `PRE_COMMIT_HOME`, `GOMODCACHE`, `GOPATH`, `YARN_CACHE_FOLDER`, `CP_CACHE_DIR` or `XDG_CACHE_HOME`, that folder gets a command too. It must be in one of the known folders, such as `~/.cache`.

- **The command names the folder**, for example `env PIP_CACHE_DIR=/home/ada/.cache/pip pip3 cache purge`. This wins over the settings of the tool, so the command can't clean another folder than the one in the preview. It runs in `/`, where no project changes what the tool does.
- **The tool's own checks stay on.** No option such as `--force` is passed. uv, for example, waits when another uv uses the cache. mdoctor stops a command after 10 minutes.
- **No `sudo`.** None of these commands needs it. Only those for the [package caches](#system-package-caches) of apt and pacman do.
- **yay must not be at work.** While `yay` or `makepkg` runs, or if mdoctor can't list the running programs, the folder of yay is left alone. `--aur` keeps yay away from the cache of pacman, for which it would start `sudo`.
- **There is no second way.** If the tool isn't on your `PATH`, fails, or removes nothing, mdoctor reports that and leaves the files alone. No module deletes these folders itself, also when a variable puts one in a folder that mdoctor empties, such as `~/.npm`: they are left to the command.

These caches mdoctor leaves alone, because their command can't be held to the folder:

| Folder | Why | What you can run |
|---|---|---|
| `~/.local/share/pnpm/store`, on a Mac `~/Library/pnpm/store` | The command also deletes in pnpm's other folders, such as that of your global packages | `pnpm store prune` |
| `~/miniconda3/pkgs`, `~/anaconda3/pkgs` and those in `CONDA_PKGS_DIRS` | conda always adds the package folders from its settings files | `conda clean --all` |

**paru has no command here either.** `paru -Scc --aur --noconfirm` keeps the build folders and still deletes the diffs you saved, whatever folder it is given. `paru -Scd` leaves out the folders of installed packages, and nothing tells beforehand which. So it can be held neither to one folder nor to a preview. The module `caches` deletes `~/.cache/paru` like any other folder in `~/.cache`. [Protect it](#protect-a-path) if you don't want that.

mdoctor doesn't know a folder that you set only in a settings file of the tool, such as `pip.conf` or `uv.toml`. If it is in `~/.cache`, on a Mac `~/Library/Caches`, `caches` deletes it like any other folder there. [Protect it](#protect-a-path) if you don't want that.

### Caches that mdoctor deletes itself

`dev_caches` empties these folders in your home directory:

| Folder | Why not the tool's own command |
|---|---|
| `.npm`, on a Mac also `Library/Caches/npm` | `npm cache clean` refuses to work without `--force` |
| `.yarn/cache` | The command of Yarn 2 and later cleans the cache of the current project or the one in `~/.yarn/berry`, not this folder |
| `.m2/repository`, `.gradle/caches`, `.cargo/registry/cache` | Maven, Gradle and Cargo have no command that empties it |
| `.cache/puppeteer` | Its command comes through `npx`, which can download it first |

### Old node_modules

> **"Old" doesn't mean unused.** What counts is when packages were last installed or removed: the newest date of the `node_modules` folder, of the folders in it whose name starts with `@`, and of the files and folders in it whose name starts with a dot. A project that you use every day is listed too if its packages stayed the same for more than 30 days.

`dev_caches` deletes the folders called `node_modules` in your projects that were not changed for more than 30 days. `DAYS_OLD_NODE_MODULES=60` changes that number. `npm install`, or the same command of your package manager, brings the packages back. It can install newer versions if the project has no lock file, and it needs a network. What you changed by hand in `node_modules` is gone for good.

mdoctor looks in `~/Projects`, `~/projects`, `~/code`, `~/workspace`, `~/dev` and `~/src`, up to 5 levels deep, so that `~/code/a/b/c/d/node_modules` is the deepest one.

- **Only the folder `node_modules` goes.** The folder that holds it stays, with everything else in it.
- **One inside another is not looked at.** It goes together with the outer one or stays with it.
- **It need not belong to a project.** A Node that you unpacked in `~/dev/node-v22` has npm itself in `lib/node_modules`, and `npm install` doesn't bring that back. Keep such a folder with your whitelist or [`EXCLUDE_GLOB`](#the-scope-file).
- **Nothing goes in `.git`,** where a branch can have such a name.
- **Links are not followed.** A `node_modules` that is a link is not listed. A project folder that is a link itself is not searched, and the preview says so unless it leads to a place that is searched anyway.
- **mdoctor looks at the date again** right before it deletes each one. If you installed something in the meantime, it stays.
- **It doesn't notice a program that runs from the folder.** Stop your development servers first.
- **Your [whitelist](#protect-a-path) protects** a project, its `node_modules` or something in it.

#### The scope file

`~/.config/mdoctor/cleanup_scope.conf` says where mdoctor looks and what it keeps. The original mdoctor reads the same file. `MDOCTOR_CLEANUP_SCOPE_FILE` names another one.

```text
# Look here instead of in the usual folders
INCLUDE_PATH=~/work
INCLUDE_PATH=~/code
# Keep these
EXCLUDE_GLOB=*important*/node_modules*
```

- **`INCLUDE_PATH` replaces the usual folders.** Give each folder a line of its own. It must be in your home folder. One that is missing, is elsewhere or is a link is not searched, and the preview gives the reason.
- **`EXCLUDE_GLOB` is compared with the full path,** such as `/home/ada/work/app/node_modules`. `*` stands for any text, also with a `/`, `?` for one character, and `[a-z]` for one of these. A `\` makes the character behind it an ordinary one. A pattern that matches a folder keeps everything in it, and the letters A to Z are the same in upper and lower case. A pattern that names something behind `node_modules/` keeps the whole folder, so `*node_modules/.cache*` keeps all of them. Links in front of the first `*`, `?` or `[` are followed, and a folder that you name with `INCLUDE_PATH` through a link is compared under that name too. The original does none of this: it compares only the path of `node_modules` itself. The preview shows what is kept with "kept by your scope file".
- **Start a path with `/` or `~/`,** and a pattern with one of these or with `*`. Don't use quotes or `$HOME`. A pattern with a class such as `[[:digit:]]` stops the cleanup, unlike in the original: write `[0-9]`.
- **Lines that start with `#` are comments.** Behind a path or a pattern, a comment becomes part of it.
- **A file that mdoctor can't read or understand stops every cleanup,** with status 1 and the line that is wrong. The same goes if `MDOCTOR_CLEANUP_SCOPE_FILE` names a file that doesn't exist. Without the usual file, the usual folders are searched.
- **Name your project folders, not your whole home folder.** With `INCLUDE_PATH=~`, mdoctor leaves out `~/Library` and the folders directly in your home folder whose name starts with a dot, where programs keep their own `node_modules`. It can't know all such places: Conda, for example, has one in `~/miniconda3/lib`.

### Docker

> **A full `mdoctor clean --force` also removes your stopped containers**, with the files that were written in them. Look for `reclaim` in the preview.

| Module | What goes | Command, after `docker --host ADDRESS` |
|---|---|---|
| `reclaim` | Each container that has exited or was never started | `container rm ID` |
| `reclaim` | Then each image that no other container uses, also one with a tag | `image rm --no-prune ID` |
| `dev_caches` | The build cache | `builder prune --all --force` |
| `dev_caches` | Each image that no container uses at all. When the cleanup also covers `reclaim`, that lists the images | `image rm --no-prune ID` |
| `dev_caches` | Each volume that no container uses, only with `MDOCTOR_ALLOW_DOCKER_PRUNE=true` | `volume rm NAME` |

The preview shows each thing with its size and its command, also without `--verbose`. In each module, containers come first, then the build cache, volumes and images, the largest of each kind first. Images whose size is `shared` or `unknown` are the last. A full preview shows `dev_caches` before `reclaim`.

- **What stays:** every container that is running, paused, restarting or in any other state, and its image. Volumes stay without the variable, unless you [name one](#large-items), and a volume whose driver isn't `local` stays also with it, because its data can be on another machine.
- **Only what you saw goes.** Each command names one thing, and removes nothing else. After you confirm, mdoctor asks Docker again, and leaves out what changed. The build cache is the exception: it goes as a whole, as it is at that moment.
- **A container uses the image it was made from and each image that it mounts.** Such an image stays with a container that runs, waits for one that is stopped, and is not in `dev_caches`.
- **The base of an image in use can go.** If your container runs `app:1`, and you built that on `base:1`, only `app:1` counts as in use. `app:1` and the container keep working without `base:1`, because Docker keeps the layers that they share. But before you can build on `base:1` again, you have to pull it, or build it if it was your own. The preview says so when it offers an image, but not which images are a base, because Docker doesn't tell.
- **Some bases go last.** Docker names a parent for images of its older builder and of `docker commit`. As long as such an image is there, Docker usually refuses to remove its parent, or only takes the parent's names away. So mdoctor offers a parent only if every image that names it goes too, and removes it after them.
- **Images without a name between two others get their own line.** Docker's older builder leaves one for each step, and `docker image ls` shows them only with `--all`. On its own, `docker image rm` also deletes those that the image was built on, without asking and even if a container mounts one. mdoctor prevents that with `--no-prune`. It removes such an image only with a command of its own, under the same rules as every other parent. Its size is part of theirs, so the preview says `shared` and the total doesn't count it.
- **All images stay if mdoctor can't tell every image that a container uses,** also a stopped container. The preview gives the reason, and the name of the container if it is known:
  - It mounts an image by its name, or by a shortened ID, which Docker takes as a name first. The name can belong to a newer image by now, and Docker doesn't say which image the container uses. With the full ID, only that image counts as in use.
  - It got an image mount from another container with `--volumes-from`. Docker gives at most the name that was written for the other container, so mdoctor can't tell which image it is. The other container can also be gone. Mounts of volumes and folders don't matter here.
  - It uses an image that Docker doesn't list, for example because someone removed it with `--force`.
  - Docker counts more containers than it lists. Docker Desktop, for example, can hide those of its Kubernetes. Here the preview gives the two numbers.
- **Nothing is removed by force,** so Docker refuses a container that runs again, or a volume that is in use. If a container could not be removed, mdoctor leaves its images too. The `--force` for the build cache only skips Docker's question.
- **Docker doesn't refuse every image that is in use,** for example one that a container only mounts. So mdoctor asks right before each image, and leaves it alone if a container uses it by then, Docker names it as the parent of another image, or its names changed. A very short time remains between that answer and the removal. If a container starts in it, the image can still go or lose names.
- **An image with names in several repositories, or with several tags,** is removed by those names instead of its ID. If Docker keeps the image although its names are gone, mdoctor reports a failure.
- **Only a Docker on this machine.** mdoctor uses the address that your Docker context, `DOCKER_CONTEXT` or `DOCKER_HOST` gives, but only if it starts with `unix://`. For the build cache it adds `env BUILDX_BUILDER=default`, so a builder that you chose with `docker buildx use` keeps its cache.
- **When in doubt, nothing goes.** If Docker is not running, or an answer fails, takes too long or can't be understood, the preview gives the reason, and the rest of the cleanup goes on.

**Your whitelist doesn't protect anything in Docker**, because it holds paths. To keep all of it, set `MDOCTOR_DOCKER_SAFE_PRUNE=false`, which wins over the other variable. To keep one container, start it. To keep one image, keep a running container of it, or clean only the modules you want with `-m`.

### Homebrew

If `brew` is on your `PATH`, `dev_caches` runs these two commands last, in this order. In front of each, it adds `env HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1`, so that Homebrew neither updates its package data nor sends usage data. For the first one it also adds `HOMEBREW_NO_AUTOREMOVE=1`.

| Command | What goes |
|---|---|
| `brew cleanup -s` | Old versions of installed packages. Downloads that are older than 120 days by default, or belong to a package or version that isn't installed. Logs older than 30 days. In its cache, whatever the age: what package managers such as Go, pip and npm saved there while packages were built, and saved data about single packages or for other systems. In Homebrew's own folders, also broken links, empty folders, unused compiled Python files, leftovers of builds, and an old Ruby of Homebrew |
| `brew autoremove` | Packages that came only because another one needed them, and that none needs any more |

- **Homebrew chooses, and the preview shows its answer.** mdoctor asks both commands with `--dry-run`, and shows everything they list, with the sizes that Homebrew gives. It gives none for packages, so their size is `unknown` and not in the total.
- **Homebrew doesn't list everything.** `brew cleanup` also removes downloads in its cache that nothing refers to, lock files, `.DS_Store` files in its folders, small databases in its cache, and empty folders there. It also removes links and folders that break or become empty only through the cleanup. The preview reminds you of the first three. If the list is empty, mdoctor doesn't run the command, so these files stay too.
- **A changed list stops the command.** mdoctor asks again after you confirm, and once more right before each command. If the list differs by then, that command isn't run. Another size alone doesn't matter. A very short time remains between the last answer and the run, and Homebrew decides again when it runs.
- **Your whitelist protects Homebrew as a whole.** One entry for its prefix, its Cellar or its repository, for a folder above them or for anything in them, stops both commands. You see these folders with `brew --prefix`, `brew --cellar` and `brew --repository`. For `brew cleanup`, its cache and every path in the list count too. On a Mac with an Intel processor the prefix is `/usr/local`, so any entry in there stops both, also one that has nothing to do with Homebrew.
- **To keep one package,** name it in `HOMEBREW_NO_CLEANUP_FORMULAE`, which both commands of Homebrew follow. If you use a package yourself that came for another one, `brew tab --installed-on-request NAME` tells Homebrew so, and `brew autoremove` keeps it.
- **When in doubt, nothing goes.** If an answer fails, takes too long or has a line that mdoctor doesn't know, the preview gives the reason, and the rest of the cleanup goes on. The same goes if your Homebrew settings make `brew cleanup` remove packages too.
- **The preview can make Homebrew download something.** If it has no package data or no matching Ruby yet, it gets them first, also for a dry run. No setting prevents that.
- **No module deletes Homebrew's cache itself** as long as Homebrew is installed, also if you moved it with `HOMEBREW_CACHE`. mdoctor asks `brew --cache` where it is. If that gives no answer, only the folder called `Homebrew` among your caches is left alone.

### Simulators

> **A simulator goes with the apps and data in it, for good.** `mdoctor clean --force` also deletes the simulators that Xcode calls unavailable. Look for `Simulator` in the preview.

On a Mac with Xcode, `xcode` asks Xcode's `simctl` for your simulators, of iPhones, iPads and Apple's other devices.

| What goes | When |
|---|---|
| Each simulator that Xcode calls unavailable | Always |
| Each simulator on an older runtime | Only with `MDOCTOR_ALLOW_SIMULATOR_PRUNE=true`. Without it, the preview lists them with their size and leaves them out of the total |

The command for each is `xcrun simctl delete UDID`. The UDID is the ID of that one simulator. The preview shows each one with its name, its system, its size and its command, also without `--verbose`.

- **Unavailable doesn't always mean useless.** Xcode also calls a simulator unavailable when its runtime is only missing or not loaded. If you still need it, install the runtime in Xcode, or [protect the simulator](#protect-a-path).
- **Older** means older than the newest runtime of the same platform for which you have a simulator that works. With simulators on iOS 17.5 and iOS 18.2, the one on 17.5 is on an older runtime. A beta counts like any other version: once you have a simulator on a beta that works, those on the released runtime are older, and go with the variable. A runtime whose name mdoctor can't compare is never older. The runtimes themselves stay.
- **What stays:** every simulator that isn't shut down, whatever its state is called. Also every simulator that isn't in the home folder of the user who runs mdoctor: its folder must be in `~/Library/Developer/CoreSimulator/Devices`, and its data in that folder.
- **Only what you saw goes.** After you confirm, mdoctor asks for the list again, and once more right before each command. A simulator that runs by then, is gone, or is no longer unavailable or on an older runtime is left out. After each command that ends without an error, a new list says whether the simulator is really gone. After one that failed, look at the preview again. Each list can take several seconds.
- **When in doubt, nothing goes.** If `simctl` fails, takes more than 60 seconds, or gives an answer in which one simulator can't be understood, all simulators stay. The preview gives the reason, and the rest of the cleanup goes on. If that happens during a forced run, or a command is stopped after 10 minutes, mdoctor starts no other command for simulators in that run.
- **Without Xcode, nothing is asked.** If `xcode-select -p` names no Xcode, `xcrun` would open a dialog to install one, so mdoctor doesn't start it. It says so only if you have simulators.
- **The size** is the one that `simctl` gives, or what `du` measures if it gives none. If both fail, it is `unknown` and not in the total.

**Your whitelist protects a simulator by its folder,** such as `~/Library/Developer/CoreSimulator/Devices/UDID`. An entry for something in that folder or for a folder above it does the same. The preview then shows the folder with "protected by your whitelist". `--days` doesn't matter here: a simulator has no age limit.

No Mac was available to try this, so two things are not known:

- What `simctl` does with a simulator that starts in the moment after the last list. mdoctor doesn't rely on `simctl` to refuse, so such a simulator can be deleted. Close Xcode and the Simulator app first.
- Whether the simulators that the list marks as not available are exactly those that `simctl delete unavailable` takes.

### Large items

> **`large_items` only lists. It deletes nothing without `--items`,** also in a full `mdoctor clean --force`. What you name there goes for good.

`mdoctor clean -m large_items` lists large things that only you can judge, the largest first:

| What | Key | What deletes it |
|---|---|---|
| Models, datasets and spaces of Hugging Face in `~/.cache/huggingface/hub`, and models of Ollama in `~/.ollama/models` | None | [Only you](#ai-models-are-only-listed) |
| Android emulators in `~/.android/avd` | `avd:NAME` | mdoctor deletes the folder `NAME.avd`, then the file `NAME.ini` |
| Docker volumes that no container uses, also no stopped one | `volume:NAME` | `docker volume rm NAME`, as [above](#docker) |
| [Simulators](#simulators) of Xcode, also those on the newest runtime, on a Mac | `sim:UDID` | `xcrun simctl delete UDID` |
| Folders in `~/.cache` on a Mac, except those that a [tool](#caches-that-their-own-tool-cleans) or another module cleans | `cache:NAME` | mdoctor deletes the folder |

To delete some, copy their keys. This shows what would go, and `--force` deletes it after asking:

```sh
mdoctor clean -m large_items --items avd:Pixel_7,volume:old-data
```

- **You have to name each item.** `--items` works only together with `-m large_items`, so no other cleanup can delete one.
- **A wrong key stops the run.** If one of the keys is not in the list, mdoctor deletes nothing at all, also none of the others, and ends with status 2.
- **An item in use has no key in the list.** It is under "Left alone" with the reason. If you name it, it stays, and the others go. mdoctor looks again after you confirm and right before it deletes an emulator, a simulator or a cache folder. A very short time remains between that look and the deletion.
  - An emulator is in use when a running process has locked it, has its name behind `-avd` or `@`, or has its folder among its arguments.
  - A cache folder is in use when a program with its name runs, a program has a file in it open, or something in it changed within the last hour. mdoctor asks `lsof` for the open files, which sees only the programs of your own user.
  - A simulator is in use when it isn't shut down.
  - A volume that a container uses, also a stopped one, is not in the list at all, so its key stops the run like a wrong one. Docker itself refuses a volume that a container uses again after the preview.
- **When in doubt, an item stays.** That is so when a program doesn't answer, or when the path of a cache folder or emulator has a character that isn't plain ASCII, because `lsof` and `ps` may show it differently.
- **An emulator must be the only one with its folder.** A renamed emulator can keep its old folder, so that `New.ini` names `Old.avd`. mdoctor deletes `NAME.avd` only if `NAME.ini` names it and no other `.ini` file there does.
- **Names with other characters than letters, digits and `-_./:+@%=` get no key.** You can only delete these yourself.
- **On Linux, folders in `~/.cache` are not listed here.** `caches` deletes them there without a key.
- **Your whitelist protects emulators, simulators and cache folders,** by the item itself, a folder above it or something in it. It can't protect a Docker volume. `MDOCTOR_DOCKER_SAFE_PRUNE=false` leaves all volumes alone.
- **`xcode` and `dev_caches` keep their own rules.** A full cleanup still deletes the simulators that Xcode can't run, and with `MDOCTOR_ALLOW_DOCKER_PRUNE=true` the unused volumes. What they delete is not listed here again.

Android has a command to delete an emulator, `avdmanager delete avd`. mdoctor doesn't use it, because it can't be held to one folder: it deletes the folder that the `.ini` file names, wherever that is.

#### AI models are only listed

No module deletes `~/.cache/huggingface`, `~/.ollama` or anything in them, also not with the command of a tool that a variable points there. mdoctor can't tell reliably where models are kept or whether a program uses one. The list shows the command for you, with the names to put in:

| | Command | What to know |
|---|---|---|
| Hugging Face | `hf cache rm NAME --cache-dir ~/.cache/huggingface/hub` | It asks before it deletes. It looks for the revision of the model, so if you have a renamed copy with the same revision, the other one can go. Read what it says before you confirm |
| Ollama | `ollama rm NAME` | It deletes at once, without a question. It asks the Ollama that runs, which can use another folder than the one that mdoctor lists |

Other files in `~/.cache/huggingface`, such as those in `xet`, are neither listed nor deleted.

**mdoctor doesn't recognise models that are kept in another folder.** It doesn't list them, and a cleanup can delete them if they are in a folder that it cleans, such as `~/.cache` on Linux or `~/Library/Caches` on a Mac. Examples are models of other programs, and those that you moved with `HF_HOME` or `OLLAMA_MODELS`:

- **[Protect the folder](#protect-a-path) with your whitelist.** This is the only sure way.
- mdoctor also leaves alone the folders that `HF_HOME`, `HF_HUB_CACHE`, `HUGGINGFACE_HUB_CACHE` and `OLLAMA_MODELS` name, and `huggingface` in the one of `XDG_CACHE_HOME`. But it sees these variables only if they are set where you run it, and a value that isn't a full path or starts with something else than `~/` is ignored. If one of them names a whole folder of caches, all of that stays.
- On Linux, Ollama as a service keeps its models in `/usr/share/ollama`, where other users can't look. mdoctor never deletes there. `ollama list` shows them.
- A Docker volume can hold models too. mdoctor doesn't know what is in a volume, so look before you name one.
- The same goes for Android emulators that you moved with `ANDROID_AVD_HOME`: they are not listed, and only your whitelist protects them.

### System package caches

> **These are the only commands that mdoctor runs with `sudo`.** Look for `sudo -n` in the preview.

| Module | Command, after `sudo -n` | What goes |
|---|---|---|
| `apt` | `/usr/bin/apt-get`, with options that name the folder, and `clean` | Every file in `/var/cache/apt/archives`, also one that is no package, and the unfinished downloads in its folder `partial` |
| `pacman` | `/usr/bin/paccache -r -k 3 -c /var/cache/pacman/pkg`, behind `timeout` and `env -i` | The versions of each package before the three newest, with their signatures |

The preview shows each command in full, with the size of what goes. For `pacman` it lists each file, and says how large the whole cache is.

- **`sudo` only after your yes.** A preview never starts it, not even to ask whether it would work. In a forced run it starts after you confirmed, or at once with `--yes`.
- **No password question.** `sudo -n` fails instead of asking. If your `sudo` needs a password, run `sudo -v` in the same terminal right before the cleanup. If `sudo` refuses, mdoctor reports a failure of this module, the others go on, and the exit status is 1. So an unattended full cleanup without the right to use `sudo` ends with 1 when there is something to clean here. A rule in `sudoers` that allows only `apt-get clean` refuses the longer command.
- **The command names the folder,** in a way that wins over the settings of apt and pacman that belong to root. The options for apt also name a folder for its package lists that can't exist, because `apt-get clean` would otherwise empty `partial` there too. If your cache is somewhere else, mdoctor doesn't clean it.
- **A folder that isn't what it seems is left alone.** That is one with a link in its place or above it, for apt also a `partial` that is a link. mdoctor looks before the preview, after your yes and right before the command.
- **For `pacman`, a list that has changed stops the command.** mdoctor asks `paccache` again right before. A very short time remains, in which a package that is downloaded can make one more old version go. An unfinished download, whose name ends with `.part`, counts as a version.
- **`apt` empties the folder as it is at that moment,** also what came after the preview.
- **Unfinished downloads of apt** can be seen only by root, so they are not in the size.
- **A command that is stopped** after 10 minutes or with Ctrl-C gets 5 seconds to end. mdoctor can't kill what `sudo` started. If it hasn't ended by then, mdoctor says that it may still run as root.
- **When in doubt, nothing goes.** `pacman` needs `paccache` from the package `pacman-contrib`. If a program is missing or gives an answer that mdoctor doesn't understand, the preview gives the reason and the size.
- **Why not `pacman -Sc`:** it adds the folder that you give it to those in its settings instead of using only that one, and also deletes the databases of repositories that you no longer use.

**Your whitelist protects the cache as a whole.** One entry for the folder, for something in it or for a folder above it stops the command.

#### Why packages are only listed

`apt` and `pacman` list the packages that came only for others and that nothing needs any more, with the command to remove them. mdoctor never runs it, also with `--force`:

- The list can hold a program that you use yourself, and even `sudo`. Without that, you may not be able to install it again.
- Configuration files can go too. pacman keeps only those that you changed, as `.pacsave`, and none with `-Rns`. apt deletes them when its settings say so.
- What goes can differ from the preview, because the package manager decides again when it runs.

So read the list, and run the command yourself. It shows once more what it would remove, and asks. To keep a package that you use, run `sudo apt-mark manual NAME` or `sudo pacman -D --asexplicit NAME`.

To get the list, mdoctor runs `apt-get -s autoremove`, which only simulates, or `pacman -Qtdq`, with your rights. apt also starts programs that its settings name under `AptCli::Hooks::Install`, even for a simulation. `mdoctor check -m apt` does the same.

### What comes back and what doesn't

| | What | Comes back |
|---|---|---|
| **Gone for good** | The Trash, iOS backups, Xcode archives, logs and crash reports | Only from a backup |
| **Gone for good** | Packages that you put in `~/.m2/repository` with `mvn install` | When you build them again |
| **Gone for good** | Files that a program or you keep in a cache folder although they are no cache | Only from a backup |
| **Gone for good** | Files that were written in a stopped container, and Docker volumes | Only from a backup |
| **Gone for good** | Docker images that you built, also if they are the base of one in use | When you build them again, if you still have what they were made from |
| **Gone for good** | Old versions of Homebrew packages | Homebrew usually installs only the current version |
| **Gone for good** | Old versions in the cache of pacman, and packages in the cache of apt that no repository has any more | You can't go back to such a version from the cache. The [Arch Linux Archive](https://archive.archlinux.org/) keeps old versions for Arch itself |
| **Gone for good** | Simulators with the apps and data in them | You can make a new, empty one in Xcode if you have its runtime |
| **Gone for good** | Android emulators with the apps and data in them, if you named them | You can make a new, empty one in Android Studio |
| **Gone for good** | What you changed by hand in `node_modules` | Only from a backup |
| **Slow** | `node_modules` | With `npm install` in the project. Until then it doesn't run |
| **Slow** | Large downloads, such as Docker images and AI models in a [folder that mdoctor doesn't recognise](#ai-models-are-only-listed), and package caches | When they are downloaded again. Until then you can't work offline |
| **Easy** | Other caches, `DerivedData` and Docker's build cache | When the program needs them |

## What is never deleted

A path is deleted only if it passes every check in [`src/safety.blood`](../src/safety.blood), once for the preview and again right before the deletion. The folder of a [tool's command](#caches-that-their-own-tool-cleans) is checked there too, both times. This leaves alone:

- everything outside 15 known cache, log and trash folders, the caches of the tools above, the emulators in `~/.android/avd` and the [`node_modules` in your projects](#old-node_modules), all in your home directory. The folders themselves stay too
- the [AI models](#ai-models-are-only-listed) in `~/.cache/huggingface` and `~/.ollama`
- system folders, and standard folders such as `Documents`, `Desktop` and `.ssh`
- a tool's cache that is a symbolic link, or has one directly in it
- otherwise what a symbolic link leads to. A link directly in one of the folders stays too. One deeper inside goes with its folder, but is never followed
- what your [whitelist](#protect-a-path) protects, and the `node_modules` that your [scope file](#the-scope-file) keeps

What Docker keeps is in no folder that these checks know. It has [its own rules](#docker). So has [Homebrew](#homebrew), whose commands also delete in its own folders outside your home directory, so have [simulators](#simulators), which only Xcode deletes, and the [package caches](#system-package-caches) of apt and pacman. mdoctor itself never deletes anything in `/var`.

If your home directory is itself in a system folder, such as `/root` or `/var/home/ada`, nothing is deleted at all.

Some modules leave more alone:

- `caches` and `browser` skip the cache of a program that is running, if they recognize it by its name. If mdoctor can't list the running programs, it skips all of them. The other modules don't look at running programs, except `dev_caches` for yay. So `dev_caches` can empty the cache of another package manager that is working.
- No module removes an installed package of your system. `apt` and `pacman` [only list](#why-packages-are-only-listed) those that nothing needs.
- No module deletes the cache of [Homebrew](#homebrew) when Homebrew is installed. `caches` also skips a folder called `Homebrew` that isn't the cache in use.
- `large_items` only [lists](#large-items). It deletes an item only if you name its key.
- `crash_reports` only lists core dumps, and everything in `/var/crash` and `/var/lib/systemd/coredump`.

mdoctor uses `sudo` only for the two commands of the [package caches](#system-package-caches), and only in a forced run after you confirmed.

## Protect a path

Add it to `~/.config/mdoctor/cleanup_whitelist`, one path per line. Create the file if it isn't there. The original mdoctor reads the same file.

```text
# AI models of Whisper: slow to download again
~/.cache/whisper
# Packages from mvn install
~/.m2/repository
```

Then look at a preview of the module that cleans it, here `caches` for the first path and `dev_caches` for the second. You know that a path is protected when it, the folder that holds it, or what is in it is listed with "protected by your whitelist":

```console
$ mdoctor clean -m caches
== Cleanup preview: nothing will be deleted ==
Whitelist: ~/.config/mdoctor/cleanup_whitelist (2 entries)

caches — 1 item(s), 8 KB
         8 KB  ~/.cache/fontconfig

Left alone
  ~/.cache/whisper — protected by your whitelist

Total: 1 item(s), about 8 KB.
Nothing was deleted. Run again with --force to delete these items.
```

Another reason, such as "is running", tells you nothing about your whitelist. Close the program and look again. An item that isn't old enough to delete is not listed at all.

These mistakes give no message, and nothing is protected:

- **A comment behind a path.** In `~/.cache/whisper # models` the comment becomes part of the path. Give it a line of its own.
- **A typing mistake.** A path that doesn't exist still counts as an entry.
- **A missing file.** This also goes for one that `MDOCTOR_CLEANUP_WHITELIST_FILE` names, which is then used instead of the usual file.

The other rules:

- Start a path with `/` or `~/`. mdoctor doesn't understand `$HOME`, and cleans nothing until such a line is fixed. The same goes for a file that it can't read, or one behind a link that leads nowhere.
- A path protects itself and everything in it. mdoctor deletes a listed item as a whole or not at all, and runs a tool's command only if nothing in its folder is protected, so `~/.cache/whisper/base.pt` protects all of `~/.cache/whisper`.
- A `*` protects the whole folder that holds it: `~/.cache/whis*` protects all of `~/.cache`.
- Upper and lower case are the same.

## Before you use `--force`

1. Check that `mdoctor version` ends with `(Blood)`, and that `DAYS_OLD_OVERRIDE` isn't set: `echo "$DAYS_OLD_OVERRIDE"` prints an empty line.
2. Close your browsers, editors, builds and package managers.
3. Read the whole preview, and save it: `mdoctor clean --verbose > cleanup-preview.txt`. Without `--verbose`, each module shows only the 10 largest of the files and folders that mdoctor deletes itself, also with `--force`. The commands of other tools are always all shown.
4. Protect what you want to keep, and look at the preview again.
5. Clean one module at a time, such as `mdoctor clean -m caches --verbose --force`, or choose some with `mdoctor clean --interactive --verbose --force`.
6. Read the list again before you answer `y` or `yes`: it is a new one, and can have items that the preview didn't have. Any other answer deletes nothing.

`--yes` and `MDOCTOR_ASSUME_YES=true` skip the question. Such a run deletes what it finds at that moment, not what an earlier preview showed.

## If something you need was deleted

mdoctor can't restore anything. What you can do is find out what is gone, and get it from a backup, a download or a new build.

1. **Don't run another forced cleanup.** Turn off scheduled ones.

2. **Find out what was deleted.** Forced runs write a log:

   ```sh
   grep -E '"outcome":"(deleted|cleaned|failed)"' ~/.mdoctor-blood/cleanup.jsonl
   ```

   Each line has the time, the module and the path. The README describes [the format](../README.md#cleanup-log). When you read it, keep in mind:

   - A deleted folder is one line. The files that were in it are not named.
   - `cleaned` means that a tool removed files in that folder or package cache, or that thing in Docker, or deleted that simulator, or that Homebrew's command ended well, with the `command` in the line.
   - The log doesn't name what Homebrew or `paccache` removed. The list that the run showed before its question does. For apt there is no list.
   - `failed` can mean that a part of a folder is gone.
   - Older lines are in `cleanup.jsonl.1`. Lines older than those are lost, because each file holds at most 1 MiB.
   - The log can have gaps. mdoctor said so during the cleanup if it could not write it. If the cleanup was interrupted, for example with Ctrl-C, a part of the item it was working on can be gone without a line. Compare the log with your saved preview.

3. **Get it back.**

   | Module | What to do |
   |---|---|
   | `caches`, `browser` | Start the program again. It makes or downloads its cache again. For anything else, use a backup |
   | `dev_caches` | Install or build your project again: `npm install` brings back `node_modules`. For your own Maven packages, run `mvn install` in their projects |
   | `reclaim`, and Docker in `dev_caches` | Pull or build the image again, and start a new container from it. The log has the name of each. For files in a container or volume, use a backup |
   | Homebrew in `dev_caches` | Run `brew install NAME` for a package. It installs the current version |
   | `apt`, `pacman` | Nothing to do for installed packages: they stay as they are. apt and pacman download a package again when they need it |
   | yay in `dev_caches` | Nothing to do: yay downloads and builds the package again with the next update |
   | `xcode` | `DerivedData` comes back with the next build, an archive only from a backup. Make a new simulator in Xcode. For the data in the old one, use a backup |
   | `large_items` | Make a new emulator in Android Studio, or a new simulator in Xcode. For the data in the old one or in a volume, use a backup |
   | `trash`, `ios_backups`, `logs`, `crash_reports` | Use a backup |

   Look in your backups soon, because old ones are often removed over time. Many backup programs leave out caches and the Trash.

4. **Protect the path** before the next cleanup, as [above](#protect-a-path).

If a program has problems after its cache could be deleted only in part, close it, delete the rest of that cache yourself and start it again.

If mdoctor deleted something that this page says is left alone, please [report it privately](../SECURITY.md).

## Limits

- There is no undo.
- On macOS, `clean --force` has been tested only with an in-memory file system, not on real files yet. See the [status](../README.md#status).
- CocoaPods could not be tried. Its command follows from its source code.
- A pip older than 23.3 doesn't know the downloads of newer versions and leaves them there.
- A running program is recognized by its name. One that keeps its cache under another name isn't noticed.
- You can get back less space than the sizes say, for example when files are shared by hard links. The size of a Docker image includes the layers that it shares with others, so the total for images is the most you can get back.
- Removing things from Docker is tested only with a made-up Docker. With a real one, only the preview has been run.
- The same goes for Homebrew, whose preview has been run only on Linux.
- The commands for apt, pacman and yay were tried only in containers: apt on Debian 12 and 13 and Ubuntu 24.04 and 26.04, pacman and yay on an emulated Arch.
- The package caches are looked for only in their default folders.
- Xcode's `simctl` was never run on a real Mac by this project, also not for a preview. What mdoctor expects from it comes from public sources, and [some things are not known](#simulators).
- `large_items` was tried on Linux only, with made-up emulators. That goes for `lsof` and `ps` on a Mac too, which mdoctor asks whether an item is in use.
