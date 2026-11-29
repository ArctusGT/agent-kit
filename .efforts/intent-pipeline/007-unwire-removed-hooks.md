## Unwire removed hooks

**Category:** bug
**Summary:** `link.sh --prune` also removes hook entries whose kit hook no longer exists
**Status:** ready-for-closure

**Current behavior:**
`link.sh` wires a kit hook by merging its "Wire it up" entry into the
project's `.claude/settings.json`. `--prune` removes dangling links but leaves
settings alone. When the kit deletes a hook, every project that wired it keeps
an entry whose command points at a missing script, and the provider runs it,
and fails, on every matching event.

**Desired behavior:**
`--prune` also removes each hook entry in `.claude/settings.json` whose command
runs a script under the kit's `hooks/` that no longer exists. It prints each
removal. Entries pointing anywhere else, and every other key in the file, are
left exactly as they were. An event left with no entries is removed, and the
`hooks` key goes too if nothing is left under it. `--list` shows such an entry
in its "gone" section.

`sync-kit` already runs `--prune` and commits the paths it removed, so it
should commit `.claude/settings.json` along with them when the prune changed it.

**Key interfaces:**
- `link.sh --prune` and `--list`: hook entries as well as links
- `sync-kit`: the bump commit's paths include `.claude/settings.json` when the prune changed it and it is in HEAD

**Acceptance criteria:**
- [x] In a throwaway project with two kit hooks wired, removing one from the kit and running `--prune` removes only its entry, prints it, and leaves the other entry and every other settings key unchanged
- [x] An event left with no entries is removed; a non-kit hook in the same event survives
- [x] A second `--prune` changes nothing and says so
- [x] `--list` shows the dangling hook entry in the "gone" section
- [x] After a sync that removed a wired kit hook, the bump commit carries `.claude/settings.json`, and the tree is clean
- [x] `link.sh --help` and `sync-kit --help` describe the change

**Out of scope:**
- Wiring new kit hooks automatically
- Changing a hook entry whose script still exists but whose "Wire it up" block changed
