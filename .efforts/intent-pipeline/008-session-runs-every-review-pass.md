## Session runs every review pass

**Category:** bug
**Summary:** `implement`'s session starts review passes 1–3 as it already starts `code-review`, because the implementing sub-agent cannot wait on sub-agents of its own
**Status:** ready-for-closure

**Current behavior:**
`implement`'s sub-agent section has the implementing sub-agent run passes 1–3,
each in a new sub-agent, before reporting. A sub-agent's own sub-agents run in
the background and the implementing sub-agent cannot wait on them. Every pass
in the intent-pipeline builds handed back an interim "pass N still running"
report, and the session resumed the implementer once or twice per pass to
collect a result that had arrived in the meantime.

**Desired behavior:**
The session starts every pass, 1–3 and `code-review`, each in a new sub-agent
on the slice's commits, in order. After each pass it sends the findings to the
implementing sub-agent, waits for the report that the fixes are committed, and
starts the next pass. The implementing sub-agent never starts a sub-agent. The
passes keep their order and are never parallel. Pass 3 edits in place: its
sub-agent leaves the edits uncommitted, and the implementing sub-agent reads
and commits them with the pass's commit-message notes. The ledger records
every pass, as now.

**Key interfaces:**
- `implement`'s "The session handing a slice off" and "The sub-agent working a slice" sections, and its `Passes` section

**Acceptance criteria:**
- [x] The session section starts passes 1–3 (`implement` step 2 starts them, step 3 relays findings) and `code-review`, one at a time, each in a new sub-agent, and relays each pass's findings to the implementing sub-agent
- [x] The sub-agent section implements, proves, commits, and fixes what the session sends; it starts no sub-agent (`implement` sub-agent steps 4-5 and its intro)
- [x] Who commits pass 3's in-place edits is stated, and it is the implementing sub-agent (`implement` `Passes`, item 3)
- [x] Nothing in the kit still tells an implementing sub-agent to run a pass itself (grep across skills, docs, rules and READMEs finds only the session-runs wording)
- [x] **Maintainer:** on the next `implement` run, the implementing sub-agent sends no "still waiting on a pass" report

**Out of scope:**
- Changing what a pass checks, or the round caps
- How a worktree is made (intent-pipeline/009)

**For the Maintainer:**
- Found in code-review round 1, beyond this slice: `skills/code-review/SKILL.md` step 4 (~L46–62) has its runner start the Standards and Spec reviewers in parallel sub-agents and wait for them. Under `implement` the runner is itself a sub-agent and cannot wait on its own sub-agents, so this is the same defect one level down. Possible fixes: the runner runs both axes inline, or the session starts the two axes as separate sub-agents.
