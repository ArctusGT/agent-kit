## code-review runs its axes without waiting on sub-agents

**Category:** bug
**Summary:** `code-review`'s Standards and Spec axes are started by the session the Maintainer talks to, never by a sub-agent, because a sub-agent cannot wait on sub-agents of its own
**Status:** ready-for-closure
**blocked-by:** []

**Current behavior:**
`code-review` has whoever runs it start the Standards and Spec reviewers as
parallel sub-agents and wait for both reports before aggregating. Under
`implement`, and in the spec-wide review, the runner is itself a sub-agent:
its reviewers run in the background, and it cannot wait on them. This is the
defect intent-pipeline/008 fixed for review passes, one level down, and 008
named it for the Maintainer.

Observed:
- Per-slice `code-review` rounds on the Haiku default ran both axes inline
  instead, against the skill's text, and said so in their reports.
- A dry run of a spec-wide review, a sub-agent following `code-review` for
  an effort in a throwaway clone, started both reviewers, then handed back
  with no Spec or Standards report, no drafted slices and the reviewers still
  running.

**Desired behavior:**
The session starts each axis as its own sub-agent and aggregates their
reports, as `implement` already has it start each review pass. A sub-agent
following `code-review` starts no sub-agent. `implement`'s round step and its
spec-wide review say the session starts the axes. Where `code-review` is run
directly by the session, outside `implement`, it behaves as now.

**Key interfaces:**
- `code-review`'s step that starts the Standards and Spec reviewers, and its aggregate step
- `implement`'s session section: the `code-review` round and the spec-wide review

**Acceptance criteria:**
- [x] `code-review` says only the session starts the axis sub-agents, and a sub-agent following it starts none
- [x] `implement`'s round and spec-wide review have the session start both axes and aggregate them, noting each axis sub-agent's model
- [x] Nothing in the kit still tells a sub-agent to start or wait on reviewers (grep across skills, docs, rules and READMEs)
- [x] The dry run of the spec-wide review, repeated in a throwaway clone with a retroactive spec, returns a Spec report naming every objective, unwanted and out-of-scope item, and leaves drafts in the effort's `spec-review` worktree; a second run reuses that worktree

**Out of scope:**
- Changing how many rounds a slice gets (intent-pipeline/011)
- The order or content of passes 1–3
