# Safety and recovery

What `mdoctor clean` can delete, how to protect a path from it, and what to do when it deleted something you need.

> **Deleted items don't go to the Trash, and mdoctor can't bring them back.** Look at the preview before you add `--force`.

This page is about this program, not about the original mdoctor, which cleans more and has other rules. Both are called `mdoctor`. `mdoctor version` must end with `(Blood)`. If you built this one yourself, use its path, such as `./mdoctor`.

`mdoctor clean --force` is the only command that deletes files mdoctor didn't make itself. `mdoctor fix` only prints commands, and the checks and the whitelist below don't cover those when you run them. The exception is `mdoctor clean` itself, which `mdoctor fix disk` prints with `--force`.

## What can be deleted

`mdoctor clean` covers all of these modules, `mdoctor clean -m logs` only one.

| Module | macOS | Linux | Default age limit |
|---|---|---|---|
| `trash` | Everything in `~/.Trash` | Everything in `~/.local/share/Trash/files` and `info` | None |
| `caches` | Everything in `~/Library/Caches`, with [exceptions](#what-is-never-deleted) | Everything in `~/.cache`, with the same exceptions | None |
| `browser` | Caches of Chrome, Safari and Firefox | Caches of Chrome, Chromium and Firefox | None |
| `dev_caches` | Package caches, see below | Package caches, see below | None |
| `logs` | Files in `~/Library/Logs`, except in `DiagnosticReports` | Files in `~/.local/share/mdoctor`, the logs of the original mdoctor | 7 days |
| `crash_reports` | `.crash`, `.ips` and `.diag` files in `~/Library/Logs/DiagnosticReports` | The same kinds of files in `~/.local/share/apport` | 30 days |
| `xcode` | `DerivedData` and simulator caches | – | None |
| `xcode` | `~/Library/Developer/Xcode/Archives` | – | 30 days |
| `ios_backups` | `~/Library/Application Support/MobileSync/Backup` | – | 90 days |
| `downloads` | Never deletes. Lists files over 500 MB in `~/Downloads` | The same | 7 days |

With an age limit, an item is deleted when its last change was more days ago. Without one, it is deleted however new it is.

> **`--days N` replaces every limit in the table at once**, and so does `DAYS_OLD_OVERRIDE`. `mdoctor clean --force --days 1` also deletes iOS backups that are a few days old. Use `--days` together with `-m`.

`dev_caches` empties these folders in your home directory:

- npm, Yarn, pnpm: `.npm`, `.yarn/cache`, `.cache/yarn`, `.local/share/pnpm/store`
- Python: `.cache/pip`, `.cache/uv`, `.cache/pre-commit`, `miniconda3/pkgs`, `anaconda3/pkgs`
- Java: `.m2/repository`, `.gradle/caches`
- Go, Rust, Puppeteer: `go/pkg/mod/cache`, `.cargo/registry/cache`, `.cache/puppeteer`
- on a Mac also `Library/pnpm/store` and the folders `npm`, `Yarn`, `pip` and `CocoaPods` in `Library/Caches`

### What comes back and what doesn't

| | What | Comes back |
|---|---|---|
| **Gone for good** | The Trash, iOS backups, Xcode archives, logs and crash reports | Only from a backup |
| **Gone for good** | Packages that you put in `~/.m2/repository` with `mvn install` | When you build them again |
| **Gone for good** | Files that a program or you keep in a cache folder although they are no cache | Only from a backup |
| **Slow** | Large downloads, such as AI models in `~/.cache/huggingface`, and package caches | When they are downloaded again. Until then you can't work offline |
| **Easy** | Other caches and `DerivedData` | When the program needs them |

## What is never deleted

A path is deleted only if it passes every check in [`src/safety.blood`](../src/safety.blood), once for the preview and again right before the deletion. This leaves alone:

- everything outside 20 known cache, log and trash folders in your home directory, and those folders themselves
- system folders, and standard folders such as `Documents`, `Desktop` and `.ssh`
- what a symbolic link leads to. A link directly in one of the folders stays too. One deeper inside goes with its folder, but is never followed
- what your [whitelist](#protect-a-path) protects

If your home directory is itself in a system folder, such as `/root` or `/var/home/ada`, nothing is deleted at all.

Some modules leave more alone:

- `caches` and `browser` skip the cache of a program that is running, if they recognize it by its name. If mdoctor can't list the running programs, it skips all of them. The other modules don't look at running programs, so `dev_caches` can empty the cache of a package manager that is working.
- `caches` skips Homebrew's folder when Homebrew is installed. `brew cleanup` is for that.
- `crash_reports` only lists core dumps, and everything in `/var/crash` and `/var/lib/systemd/coredump`.

mdoctor never uses `sudo`.

## Protect a path

Add it to `~/.config/mdoctor/cleanup_whitelist`, one path per line. Create the file if it isn't there. The original mdoctor reads the same file.

```text
# AI models: slow to download again
~/.cache/huggingface
# Packages from mvn install
~/.m2/repository
```

Then look at a preview of the module that cleans it, here `caches` for the first path and `dev_caches` for the second. You know that a path is protected when it, the folder that holds it, or what is in it is listed with "protected by your whitelist":

```console
$ mdoctor clean -m caches
== Cleanup preview: nothing will be deleted ==
Whitelist: ~/.config/mdoctor/cleanup_whitelist (2 entries)

caches — 1 item(s), 8 KB
         8 KB  ~/.cache/pip

Left alone
  ~/.cache/huggingface — protected by your whitelist

Total: 1 item(s), about 8 KB.
Nothing was deleted. Run again with --force to delete these items.
```

Another reason, such as "is running", tells you nothing about your whitelist. Close the program and look again. An item that isn't old enough to delete is not listed at all.

These mistakes give no message, and nothing is protected:

- **A comment behind a path.** In `~/.cache/huggingface # models` the comment becomes part of the path. Give it a line of its own.
- **A typing mistake.** A path that doesn't exist still counts as an entry.
- **A missing file.** This also goes for one that `MDOCTOR_CLEANUP_WHITELIST_FILE` names, which is then used instead of the usual file.

The other rules:

- Start a path with `/` or `~/`. mdoctor doesn't understand `$HOME`, and cleans nothing until such a line is fixed. The same goes for a file that it can't read.
- A path protects itself and everything in it. mdoctor deletes a listed item as a whole or not at all, so `~/.cache/huggingface/hub` protects all of `~/.cache/huggingface`.
- A `*` protects the whole folder that holds it: `~/.cache/hug*` protects all of `~/.cache`.
- Upper and lower case are the same.

## Before you use `--force`

1. Check that `mdoctor version` ends with `(Blood)`, and that `DAYS_OLD_OVERRIDE` isn't set: `echo "$DAYS_OLD_OVERRIDE"` prints an empty line.
2. Close your browsers, editors, builds and package managers.
3. Read the whole preview, and save it: `mdoctor clean --verbose > cleanup-preview.txt`. Without `--verbose`, each module shows only its 10 largest items, also with `--force`.
4. Protect what you want to keep, and look at the preview again.
5. Clean one module at a time, such as `mdoctor clean -m caches --verbose --force`, or choose some with `mdoctor clean --interactive --verbose --force`.
6. Read the list again before you answer `y` or `yes`: it is a new one, and can have items that the preview didn't have. Any other answer deletes nothing.

`--yes` and `MDOCTOR_ASSUME_YES=true` skip the question. Such a run deletes what it finds at that moment, not what an earlier preview showed.

## If something you need was deleted

mdoctor can't restore anything. What you can do is find out what is gone, and get it from a backup, a download or a new build.

1. **Don't run another forced cleanup.** Turn off scheduled ones.

2. **Find out what was deleted.** Forced runs write a log:

   ```sh
   grep -E '"outcome":"(deleted|failed)"' ~/.mdoctor-blood/cleanup.jsonl
   ```

   Each line has the time, the module and the path. The README describes [the format](../README.md#cleanup-log). When you read it, keep in mind:

   - A deleted folder is one line. The files that were in it are not named.
   - `failed` can mean that a part of a folder is gone.
   - Older lines are in `cleanup.jsonl.1`. Lines older than those are lost, because each file holds at most 1 MiB.
   - The log can have gaps. mdoctor said so during the cleanup if it could not write it. If the cleanup was interrupted, for example with Ctrl-C, a part of the item it was working on can be gone without a line. Compare the log with your saved preview.

3. **Get it back.**

   | Module | What to do |
   |---|---|
   | `caches`, `browser` | Start the program again. It makes or downloads its cache again. For anything else, use a backup |
   | `dev_caches` | Install or build your project again. For your own Maven packages, run `mvn install` in their projects |
   | `xcode` | `DerivedData` comes back with the next build, an archive only from a backup |
   | `trash`, `ios_backups`, `logs`, `crash_reports` | Use a backup |

   Look in your backups soon, because old ones are often removed over time. Many backup programs leave out caches and the Trash.

4. **Protect the path** before the next cleanup, as [above](#protect-a-path).

If a program has problems after its cache could be deleted only in part, close it, delete the rest of that cache yourself and start it again.

If mdoctor deleted something that this page says is left alone, please [report it privately](../SECURITY.md).

## Limits

- There is no undo.
- On macOS, `clean --force` has been tested only with an in-memory file system, not on real files yet. See the [status](../README.md#status).
- A running program is recognized by its name. One that keeps its cache under another name isn't noticed.
- You can get back less space than the sizes say, for example when files are shared by hard links.
