## Spec-wide code review

**Category:** enhancement
**Summary:** Once every slice of a spec has landed, `code-review` runs once over the effort's whole range against `spec.md`
**Status:** ready-for-closure

**Current behavior:**
`code-review` reviews one slice's commits against that slice. A spec's slices
each pass their own review, and nothing checks the effort's landed work as a
whole against the spec: its objectives, its unwanteds and its out-of-scope
list, which no single slice holds. `code-review` looks for a spec under
`docs/`, `specs/` or `.scratch/`, not at `.efforts/<effort>/spec.md`.

**Desired behavior:**
When the last slice of an effort that has a `spec.md` lands, meaning no slice
in the effort is waiting on an agent, `implement`'s session runs `code-review`
once over the effort's whole range, with `spec.md` as the Spec axis. The range
starts at the commit before the effort's first slice landed; the kit's side
comes from `kit-range` as now. The Spec axis reports each objective as met or
not, with evidence, and each unwanted and out-of-scope item as respected or
not.

Findings are not fixed in place. Each is drafted as a slice in the effort for
the Maintainer to raise, since no raised slice covers it. The review's report
goes to the Maintainer with the drafted slices.

**Key interfaces:**
- `code-review`'s spec lookup: `.efforts/<effort>/spec.md` first when reviewing an effort
- `implement`'s session section: the trigger after the last landing
- The effort tracker: how the effort's range is found from its slices' commits

**Acceptance criteria:**
- [x] `code-review` finds `.efforts/<effort>/spec.md` as the spec when given an effort
- [x] `implement` runs the spec-wide review after landing the last slice of an effort with a spec, and not for an effort without one
- [x] The effort's range is stated in the skill so that two runs find the same range
- [x] The Spec axis reports each objective, unwanted and out-of-scope item of the spec
- [x] Each finding becomes a drafted, uncommitted slice in the effort
- [x] **Maintainer:** on the next effort with a spec, the review runs after the last landing and its report names each objective

**Out of scope:**
- Changing per-slice rounds (intent-pipeline/011)
- Fixing findings without a raised slice
