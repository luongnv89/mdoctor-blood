# AGENTS.md

mdoctor rewritten in Blood. `package.blood` pins the compiler. Run `blood guide` for the language and
`blood guide std` for signatures.

## Commands

- Test: `blood test`
- Before a commit: `blood check && blood lint && blood test`
- Build: `blood build mdoctor.main -o ./mdoctor`

## Layout

| File | Holds |
|---|---|
| `src/main.blood` | Arguments and commands |
| `src/registry.blood` | Every module: name, category, risk |
| `src/probe.blood` | Runs commands in one parallel batch, or one alone to measure it |
| `src/checks/` | The health checks; `dispatch.blood` finds them by name |
| `src/clean.blood` | Plans a cleanup; only reads |
| `src/benchmark.blood` | The speed tests |
| `src/safety.blood` | Decides whether a path may be deleted, and deletes it |
| `src/view.blood` | Text and JSON output |

## Rules

- Only `Guard.remove` in `src/safety.blood` may call `remove_tree`. CI checks this.
- Never run `mdoctor clean --force` on a real home directory to test it. Use `std.sys.MemFs` in a test, or a container.
- A change to `src/safety.blood` needs a test for what it refuses.
- Checks only read. They must not change the machine, use `sudo` or start a process themselves.
- Sample output in tests is made up: no real host names, addresses or user names.

## Add a check

1. Add it to `src/registry.blood`.
2. In `src/checks/`, write `NAME_probes` (the commands) and `NAME` (the report made from `Answers`).
3. Add both to `src/checks/dispatch.blood`.
4. Test the report with sample output: `a.say("command line", "its output")`.
