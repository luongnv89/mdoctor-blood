# Contributing

Bug reports, fixes and ideas are welcome. Before a larger change, open an [issue](https://github.com/luongnv89/mdoctor-blood/issues). Report security problems [in private](SECURITY.md).

A bug report should have the output of `mdoctor version`, `mdoctor info` and the command that went wrong, with `--debug`. Remove private details first.

## Set up

You need what [building from source](README.md#build-from-source) needs. Use the version of Blood that [`package.blood`](package.blood) pins, because Blood changes often:

```sh
curl -fsSL https://raw.githubusercontent.com/anomalyco/blood/v0.0.21/tools/install/install.sh | sh -s -- --version 0.0.21
export PATH="$HOME/.blood/bin:$PATH"
git clone https://github.com/luongnv89/mdoctor-blood && cd mdoctor-blood
blood build mdoctor.main -o ./mdoctor
./mdoctor check -m system
```

`blood guide` explains the language, and `blood guide std` lists the library.

## Make a change

[AGENTS.md](AGENTS.md) is for people too: what each file holds, how to add a check, and all the rules. The most important ones:

- Only `Guard.remove` in `src/safety.blood` deletes the user's files. A change to that file needs a test for what it refuses.
- **Never try `mdoctor clean --force` in your own home directory.** Use the in-memory file system `std.sys.MemFs` in a test, or a container. In a container, set `HOME` to a folder such as `/home/ada`: with `/root` nothing is deleted, so the test proves nothing.
- Checks only read. They don't start a process themselves and never use `sudo`.
- Sample output in tests is made up: no real host names, addresses or user names.

Add a test for what you change. When a command, an option or a path changes, also update the [README](README.md), the guides in [`docs`](docs/guidebook.md) and the [agent skill](skills/mdoctor-blood/SKILL.md), and run the commands you write there.

## Before you commit

```sh
blood check && blood lint && blood test
```

After a change to `install.sh`, `uninstall.sh` or `src/update.blood`, also run these. They need [ShellCheck](https://www.shellcheck.net), and the test works in a temporary folder:

```sh
blood build mdoctor.main -o ./mdoctor
shellcheck install.sh uninstall.sh tests/install_test.sh
sh tests/install_test.sh ./mdoctor
```

## Open a pull request

- Keep to one topic, on a branch of its own.
- Titles and commit messages follow [Conventional Commits](https://www.conventionalcommits.org), such as `fix(clean): keep the cache of a running browser`.
- Say what changes for the user and on which systems you tried it. The checks for a pull request run only on Ubuntu.
- Add a line to [CHANGELOG.md](CHANGELOG.md) if users will notice the change.

Only the owner makes releases. The project has the [MIT license](LICENSE).
