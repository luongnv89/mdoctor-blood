---
name: mdoctor-blood
description: Check the health of a Mac or Linux machine and find disk space to free with mdoctor-blood, the mdoctor written in Blood. Use when the user asks why their machine is slow, what fills their disk or whether their system is healthy, or wants caches cleaned with it. Not for the original Bash mdoctor, which has other modules and options.
---

# mdoctor-blood

Look first, tell the user what you found, and leave deleting to them.

## Is it this program?

Run `mdoctor version`. It must end with `(Blood)`. If it doesn't, stop: that is the original mdoctor, which cleans other things, such as git worktrees, and has other rules for Docker.

A program built from source may have another name or path, such as `./mdoctor`. Use that in the commands below.

If there is none, ask the user before you [build it from source](https://github.com/luongnv89/mdoctor-blood#build-from-source). The installer works only when there is a [release](https://github.com/luongnv89/mdoctor-blood/releases).

## Look

These write nothing, and `list` shows which modules this machine has. One exception: for `clean`, Homebrew can first download data that it lacks.

```sh
mdoctor list
mdoctor check -m storage --json
mdoctor diagnose
mdoctor clean --verbose
mdoctor info
```

A full check, `mdoctor check --json`, can take minutes. It uses the network, asks the package managers for updates, and saves the score and a report in `~/.mdoctor-blood`. Prefer single modules when the question is narrow.

- `check` and `diagnose` end with status 0 whatever they find, so read their output. Status 1 means that something failed, and 2 that the command line is wrong or this machine doesn't have the module.
- In `list` and the help, `SAFE` only shows information, `LOW` is a small step, `MED` a bigger one, and `HIGH` can delete things that can't be made again. No level promises that a deleted file comes back.
- The output, `report.md` and `cleanup.jsonl` can hold user names, folders and installed packages. Don't put them in an issue, a chat or a commit without asking.

Ask before `mdoctor benchmark`, which writes a 256 MB file, and before `mdoctor update`, which replaces the program.

## Clean

`--force` deletes for good. Nothing goes to the Trash.

1. Run the preview of one module: `mdoctor clean -m caches --verbose`.
2. Show the user the paths, the commands of other tools that `dev_caches`, `reclaim`, `xcode`, `apt` and `pacman` would run, and the total. Name what is slow or impossible to get back: the Trash, iOS backups, Xcode archives, AI models in a folder of `~/.cache` that mdoctor doesn't know, such as `~/.cache/whisper`, their own packages in `~/.m2/repository`, `node_modules` in their projects, which `dev_caches` also deletes when the project is still in use but its packages didn't change for 30 days, files in stopped Docker containers, Docker images they built, also those that are only the base of an image in use, Docker volumes, old versions of packages from Homebrew or in the cache of pacman, and simulators with the apps and data in them. Xcode also calls a simulator unavailable when its runtime is only missing or not loaded, so ask whether they still need it. Read them the packages that `brew autoremove` would remove: they may use one themselves. [The safety guide](https://github.com/luongnv89/mdoctor-blood/blob/main/docs/safety.md) lists what each module deletes.
3. To keep something, the user can add its path to `~/.config/mdoctor/cleanup_whitelist`. Run the preview again: it should now list the path, the folder that holds it, or what is in it with "protected by your whitelist". Another reason, such as "is running", tells nothing about the whitelist. The whitelist holds paths and protects nothing in Docker: `MDOCTOR_DOCKER_SAFE_PRUNE=false` leaves all of that alone. A line such as `EXCLUDE_GLOB=~/code/app/*` in `~/.config/mdoctor/cleanup_scope.conf` also keeps the `node_modules` of a project. One path in Homebrew's prefix, such as `/opt/homebrew`, stops both commands of Homebrew.
4. Give the user the command to run in their own terminal, such as `mdoctor clean -m caches --verbose --force`. It shows a new list and asks. Without `--verbose`, that list has only the 10 largest files and folders, but every command of another tool.

Run it yourself only if the user clearly asks you to, after they saw the preview. You have no terminal to answer in, so it needs `--yes`: `mdoctor clean -m caches --verbose --force --yes`. Before that, tell them that this run makes a new list and deletes it without a question, so it can delete items that were not in the preview. Always give one module with `-m`.

- Never set `MDOCTOR_ASSUME_YES`, `MDOCTOR_ALLOW_DOCKER_PRUNE`, which also deletes Docker volumes, or `MDOCTOR_ALLOW_SIMULATOR_PRUNE`, which also deletes simulators on older runtimes, and never use `--force` only because a task needs space.
- `mdoctor clean -m large_items` only lists AI models, Android emulators, simulators, Docker volumes and, on a Mac, folders in `~/.cache`. Show the user the list. Only they can say which keys go behind `--items`: never choose one yourself. mdoctor never deletes the AI models in `~/.cache/huggingface` and `~/.ollama`. The list has the command for them, which the user runs. `hf` asks first, `ollama rm` doesn't. If the user keeps models in another folder, tell them to add it to the whitelist.
- The commands of `apt` and `pacman` use `sudo` and fail when it needs a password. Then the user has to run `sudo -v` and the cleanup in their own terminal. Never ask for the password.
- `apt` and `pacman` only list the packages that nothing needs. Show the user the list and the command, and don't run it: they may use one of them, and it can even hold `sudo`.
- Never remove a line from the whitelist or an `EXCLUDE_GLOB` line from the scope file, unless the user asks for it.
- Use `--days` only when the user names the number, and only with `-m`. It replaces the age limit of every module, also that of iOS backups. The 30 days for `node_modules` it can only make longer: `DAYS_OLD_NODE_MODULES` sets that limit.

Afterwards, report the counts, every failure, and any deleted path that wasn't in the preview. The log `~/.mdoctor-blood/cleanup.jsonl` names them, with the outcome `deleted`, or `cleaned` when a tool cleaned its own cache, or Docker, Homebrew, Xcode or a command with `sudo` removed something, unless mdoctor said that it could not write it or the run was interrupted. For Homebrew and `pacman` it has only the name of the command: the paths and packages are in the list that the run showed before it deleted anything. If something is missing, follow [the recovery steps](https://github.com/luongnv89/mdoctor-blood/blob/main/docs/safety.md#if-something-you-need-was-deleted).

## Fix

`mdoctor fix dns` and `mdoctor diagnose` print commands and run none. Many of them need `sudo` or change the system, and `mdoctor fix disk`, which exists on a Mac only, prints `mdoctor clean --force`. Explain them and let the user run them.

The [guidebook](https://github.com/luongnv89/mdoctor-blood/blob/main/docs/guidebook.md) says which command fits which problem.
