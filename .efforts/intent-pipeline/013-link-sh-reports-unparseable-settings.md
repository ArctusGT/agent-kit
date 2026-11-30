## link.sh reports unparseable settings

**Category:** bug
**Summary:** With a `.claude/settings.json` that does not parse, `link.sh` says so in one line instead of printing raw jq errors and wrong hook states
**Status:** ready-for-agent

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
- [ ] With an unparseable settings file, `--list` prints one line about it, no jq error, and shows hook wiring as unknown
- [ ] `--prune` prunes dangling links, prints one line saying hook entries were skipped, and no jq error
- [ ] Wiring a hook prints one line, leaves the file byte-for-byte unchanged, and exits non-zero
- [ ] With a valid settings file, and with none, every command behaves as before
- [ ] `--help` mentions the unparseable case

**Out of scope:**
- Repairing or reformatting the settings file
- jq being absent
