## Kit work in a standalone clone

**Category:** enhancement
**Summary:** Kit slices are raised, implemented and landed in a standalone clone of the kit, so a kit change is one repo's commit, and projects only take it in through `sync-kit`
**Status:** ready-for-closure

**Current behavior:**
Kit slices are worked inside a project's `.agents` submodule. Each one spans
two repos: kit commits plus the project's pointer commits, in a worktree whose
submodule has to be seeded (intent-pipeline/009), landed by `land`, which
merges both and pushes both mains. Every landing bug so far has come from that
pairing: the kit push racing other projects (`f9db850`), the worktree's kit
fetched from origin and left detached (009), and untracked kit drafts blocking
the project's check (014). Kit work also interrupts the project it is done
from, with drafts and bumps in its history.

The kit cannot be worked on its own: it has no `CLAUDE.md` or `.claude/`, so
a session opened in a clone of it loads none of its rules or skills, and the
skills' `.agents/...` paths do not resolve there.

**Desired behavior:**
A session opened in a clone of the kit, at `~/Work/agent-kit`, loads the
kit's own AGENTS.md, rules and skills, and every `.agents/...` path in them
resolves to the clone. Raising, implementing and landing a kit slice there
touches no project:
- a slice's worktree is a plain `git worktree add`, as `new-worktree` already
  makes in a repo with no kit submodule
- landing merges the slice's branch into the kit's main, pushes it, and
  removes the worktree and branch

Projects take the change in at their next session start through `sync-kit`,
as they already do for changes pushed from elsewhere.

The kit's tracker docs say kit slices are worked in the standalone clone.

**Key interfaces:**
- The kit's own `CLAUDE.md` and `.claude/` links, made with `link.sh` with the
  kit as its own project; a `.agents` symlink to `.` at the kit root is the
  candidate for the path resolution
- `bin/land`: today it dies with ".agents is on no branch" in a repo with no
  kit submodule; it lands such a repo's branch with only the project steps
- `implement`'s worktree and landing steps, where they name the kit pointer
- `docs/agents/effort-tracker.md`, where it says where kit work is tracked

**Acceptance criteria:**
- [x] In a clone of the kit, `git status` is clean after the links are made, and `.agents/bin/new-slice --help` runs from the clone's root
- [x] In a clone of the kit, `.agents/bin/new-worktree <effort>/<NNN-slug>` makes a worktree on `worktree-<effort>/<NNN-slug>` with no submodule step
- [x] In a throwaway repo with no kit submodule, `land` merges a worktree's branch into main, pushes main, and removes the worktree and branch
- [x] `land` in a project with a kit submodule behaves as before (009's proof still passes)
- [x] `implement` and the tracker docs say kit slices are worked in the standalone clone, and the pointer commit applies only where a kit submodule exists
- [x] **Maintainer:** a session opened in `~/Work/agent-kit` lists the kit's skills and follows its AGENTS.md

**Out of scope:**
- Making the clone at `~/Work/agent-kit`; the Maintainer clones it
- Moving the kit's untracked slice drafts out of timelab's `.agents`
- Whether 014 is still needed once kit work leaves projects
- Project slices that also change the kit; they keep using `land` as today
