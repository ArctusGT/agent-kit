## Slice worktree from the local kit

**Category:** bug
**Summary:** Making a slice's worktree works when the kit's pinned commit is not on origin yet, leaves the kit on the slice's branch, and the implementing sub-agent commits the kit pointer
**Status:** ready-for-closure

**Current behavior:**
`implement` makes a slice's worktree with the project's WorktreeCreate hook
or, failing that, `git worktree add` followed by `git submodule update
--init`. Three things go wrong in a kit-backed project:
- `git submodule update` fetches the pinned kit commit from origin. When the
  project points at a kit commit not pushed yet, such as a slice just raised
  in the kit, it fails with "not our ref". Raising intent-pipeline/007 hit
  this, and both mains had to be pushed early to work around it.
- The kit in the new worktree is left detached. `land` expects it on a
  branch, and slice work in the kit needs one named after the slice.
- Nothing tells the implementing sub-agent to commit the project's `.agents`
  pointer after a kit commit. `land` refuses a worktree with an uncommitted
  pointer, and every intent-pipeline slice needed the instruction added to
  its brief by hand.

**Desired behavior:**
Following `implement`'s step to make a slice's worktree gives a worktree whose
kit is initialised from the main checkout's kit, with no network, at the
commit the project pins, on branch `worktree-<effort>/<NNN-slug>`. The sub-agent
section says that each kit commit is followed by a commit of the `.agents`
pointer in the worktree, so both trees are clean when the session lands. The
smallest form that does this is preferred: skill text, or a kit script beside
`land` if the steps are too many to follow reliably by hand.

**Key interfaces:**
- `implement`'s worktree step and its sub-agent section
- A kit script, if one is chosen, answering `--help` (scripts-shape rule)

**Acceptance criteria:**
- [x] In a throwaway project whose kit `main` has a commit that origin lacks and the project pins, following the step makes the worktree with no fetch from origin
- [x] The worktree's kit is at the pinned commit, on `worktree-<effort>/<NNN-slug>`
- [x] After a kit commit and its pointer commit in that worktree, `land` lands it
- [x] The sub-agent section states the pointer commit
- [x] A project with no kit submodule is made as before

**Out of scope:**
- Changing `land`
- Who starts review passes (intent-pipeline/008)
