## Land ignores untracked kit files

**Category:** bug
**Summary:** `land` lands from a main checkout whose kit holds untracked files, such as slice drafts, as it already does for the project's own untracked files
**Status:** ready-for-agent

**Current behavior:**
`land` checks the main checkout with `git status --untracked-files=no
--ignore-submodules=none`. The first flag leaves the project's untracked
files alone, but the second reports the `.agents` submodule as modified when
the kit holds any untracked file. `land` then refuses with "the main checkout
has uncommitted changes", although its own comment says the main checkout's
untracked files are not touched by a merge.

Measured in timelab, with five untracked slice drafts in the kit's
`.efforts/` and the kit's HEAD equal to the pinned commit:
- `git status --porcelain --untracked-files=no --ignore-submodules=none`
  prints ` M .agents`
- the same with `--ignore-submodules=untracked` prints nothing

Landing intent-pipeline/009 needed the drafts moved out of the kit and back.

**Desired behavior:**
Untracked files in the main checkout's kit do not stop `land`, the same as
untracked files in the project. A tracked change in the kit, or a kit HEAD
that differs from the pin, still refuses. A worktree's check is unchanged: its
untracked files, its kit's included, are lost with it, so they still refuse.

**Key interfaces:**
- `bin/land`: the main checkout's dirty check

**Acceptance criteria:**
- [ ] In a throwaway project whose main checkout's kit holds an untracked file, `land` lands a slice branch, and the untracked file is still there afterwards
- [ ] A modified tracked file in the main checkout's kit still refuses
- [ ] A main checkout kit at a commit other than the pin still refuses
- [ ] An untracked file in a worktree's kit still refuses that worktree

**Out of scope:**
- `new-worktree`, and how slice drafts are kept
