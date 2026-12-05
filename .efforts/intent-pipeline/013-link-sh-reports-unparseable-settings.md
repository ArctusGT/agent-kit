## link.sh reports unparseable settings

**Category:** bug
**Summary:** With a `.claude/settings.json` that does not parse, `link.sh` says so in one line instead of printing raw jq errors and wrong hook states
**Status:** ready-for-closure

**Current behavior:**
Measured with a settings file holding `{bad`:
- `--list` prints `jq: parse error: …` once for every kit hook, and shows
  every hook as not wired, which nobody can tell from a real "not wired".
- `--prune` prints "nothing to prune", though it never read the hook entries.
- Wiring a hook prints the jq error twice and exits 5. The settings file is
  left as it was.

**Desired behavior:**
When the settings file exists and does not parse, each command prints one
line naming the file and saying it does not parse, and no raw jq output:
- `--list` shows the hooks' wiring as unknown rather than as not wired.
- `--prune` still prunes dangling links and says the hook entries were
  skipped.
- Wiring a hook changes nothing in the file and exits non-zero.
`sync-kit` passes the prune's line through as it does any prune output. A
missing settings file behaves as now.

**Key interfaces:**
- `link.sh` `--list`, `--prune`, and wiring a hook

**Acceptance criteria:**
- [x] With an unparseable settings file, `--list` prints one line about it, no jq error, and shows hook wiring as unknown
- [x] `--prune` prunes dangling links, prints one line saying hook entries were skipped, and no jq error
- [x] Wiring a hook prints one line, leaves the file byte-for-byte unchanged, and exits non-zero
- [x] With a valid settings file, and with none, every command behaves as before
- [x] `--help` mentions the unparseable case

**Out of scope:**
- Repairing or reformatting the settings file
- jq being absent

## Comments

Two cases this slice leaves as they were on main, both candidates for a follow-up slice if the Maintainer wants one:
- A settings file that is valid JSON but not an object (e.g. `false`) still prints a raw jq error per hook on `--list`.
- A 0-byte settings file is read as valid, and wiring a hook prints `->  .claude/settings.json — <hook>` while leaving the file empty (measured: 0 bytes after wiring `sync-kit`).
