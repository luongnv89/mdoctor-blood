# AGENTS.md

mdoctor rewritten in Blood. `package.blood` pins the compiler. Run `blood guide` for the language and
`blood guide std` for signatures.

## Commands

- Test: `blood test`
- Before a commit: `blood check && blood lint && blood test`
- Build: `blood build mdoctor.main -o ./mdoctor`
- After a change to `install.sh`, `uninstall.sh` or `src/update.blood`, with a new build: `shellcheck install.sh uninstall.sh tests/install_test.sh && sh tests/install_test.sh ./mdoctor`

## Layout

| File | Holds |
|---|---|
| `src/main.blood` | Arguments and commands |
| `src/registry.blood` | Every command and every module, with its risk |
| `src/probe.blood` | Runs commands in one parallel batch, or one alone to measure it, and notes each for `--debug` |
| `src/checks/` | The health checks; `dispatch.blood` finds them by name |
| `src/markdown.blood` | Writes the Markdown report of a full check, and saves it |
| `src/scope.blood` | Reads the scope file: where projects are looked for, and what is kept there |
| `src/clean.blood` | Plans a cleanup; only reads |
| `src/tools.blood` | The commands of tools that clean their own cache, and the rules for them |
| `src/docker.blood` | Finds the containers, images, build cache and volumes of Docker that nothing uses, and their commands |
| `src/homebrew.blood` | Asks Homebrew what it would remove, and holds its two commands |
| `src/packages.blood` | Looks at the package caches of apt and pacman, lists unused packages, and holds the only two commands with `sudo` |
| `src/simulators.blood` | Finds the simulators of Xcode that can go, and their commands |
| `src/large_items.blood` | Lists AI models, emulators, simulators, volumes and caches, and plans those that the user names |
| `src/cleanup_log.blood` | Records what a forced cleanup did, in a file of limited size |
| `src/benchmark.blood` | The speed tests |
| `src/info.blood` | The user, shell, CPU and tool versions in `mdoctor info` |
| `src/update.blood` | Replaces the program with the latest release |
| `src/safety.blood` | Decides whether a path may be deleted, or cleaned by a tool, and deletes it |
| `src/view.blood` | Text and JSON output: the plain text for pipes and the styled one for terminals |
| `src/layout.blood` | Boxes, tables, meters and line breaks of the styled output |
| `docs/safety.md`, `docs/guidebook.md` | What a cleanup deletes and how to recover; which command fits which problem |
| `skills/mdoctor-blood/` | The skill that teaches AI agents to use the program |
| `install.sh`, `uninstall.sh` | Install the latest release, and remove it |
| `.github/workflows/release.yml` | Builds, checks and publishes a release |

## Rules

- Only `Guard.remove` in `src/safety.blood` may call `remove_tree`. CI checks this.
- Clean through the tool's own command where it has one. Add it to `src/tools.blood` under the rules at the top of that file. `docs/safety.md` says why a cache has no command.
- A test never starts a tool. Put a layer in place of `mdoctor.probe.Solo`, such as `Recorder` in `src/main_tests.blood`, and in place of `mdoctor.probe.Batch`, which asks Docker, Homebrew, simctl and the package managers. Try a command by hand only with `env -i HOME=…` and a throw-away folder.
- AI models are only listed. Nothing may delete in `~/.cache/huggingface` or `~/.ollama`, and no command for a model may get into a plan.
- Root gets only the exact words in `src/packages.blood`. No command removes a package of the system. Try package managers and `sudo` only in a container.
- Never run `mdoctor clean --force` on a real home directory to test it. Use `std.sys.MemFs` in a test, or a container.
- A change to `src/safety.blood` needs a test for what it refuses.
- In the projects of the user, only a folder with a name in `PROJECT_FOLDERS` of `src/safety.blood` may go, never the one that holds it. The scope file gives the projects, through `Guard.allow_projects`.
- Checks only read. They must not change the machine, use `sudo` or start a process themselves.
- `install.sh` and `uninstall.sh` know the program by the text `/.mdoctor-blood/history.jsonl` in it. Keep that path in the program.
- A change to a command, a module, an age limit or a path also goes into the README, `docs/` and the skill. Run the commands you write there.
- Sample output in tests is made up: no real host names, addresses or user names.

## Add a check

1. Add it to `src/registry.blood`.
2. In `src/checks/`, write `NAME_probes` (the commands) and `NAME` (the report made from `Answers`).
3. Add both to `src/checks/dispatch.blood`. Commands that depend on the first answers go into `NAME_follow_up`, also there. Add the answers that every branch of it needs to `busy` in `src/checks/checks_tests.blood`.
4. Test the report with sample output: `a.say("command line", "its output")`.

## Release

Only the owner releases.

1. Set the same version in `package.blood` and in `VERSION` in `src/main.blood`, and give it its date in `CHANGELOG.md`. For the first release, also remove "There is no release yet" from `README.md` and `SECURITY.md`. Merge that.
2. Start the Release workflow by hand. It builds and checks all three programs and publishes nothing.
3. Push the tag, such as `v0.1.0`. The release becomes public only when all three programs are ready. If a job got no runner, run it again.

Keep the names of the release files: `mdoctor-macos-arm64`, `mdoctor-linux-x86_64`, `mdoctor-linux-arm64` and `SHA256SUMS`. Installers and programs that are already out there ask for them.
