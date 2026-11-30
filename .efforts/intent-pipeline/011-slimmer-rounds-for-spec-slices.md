## Slimmer rounds for spec slices

**Category:** enhancement
**Summary:** A slice under a spec gets fewer `code-review` rounds, because the spec-wide review catches what is left
**Status:** needs-info
**blocked-by:** [intent-pipeline/010-spec-wide-code-review]

**Current behavior:**
Every slice gets passes 1–3 and up to 3 `code-review` rounds, 5 while a
security or data-loss finding stays open, whether or not a spec-wide review
will follow. In the intent-pipeline builds, later rounds mostly closed
nitpicks and wording.

**Desired behavior:**
Proposed by the Agent, for the Maintainer to settle before this is raised: a
slice in an effort with a `spec.md` gets passes 1–3 and **one** `code-review`
round. A finding about security, permissions, auth, data loss, or state and
concurrency still earns further rounds, up to the current cap of 5. Other
findings left open after round 1 are named in the slice, and the spec-wide
review (intent-pipeline/010) picks them up. A slice with no spec keeps the
current rounds.

**Open question for the Maintainer:**
Which slims: the `code-review` rounds (as proposed), passes 1–3 as well, or
both? And is one round the right floor?

**Key interfaces:**
- `implement`'s `Rounds` section

**Acceptance criteria:**
- [ ] `Rounds` gives a spec slice the agreed number of rounds and keeps the security and data-loss exception
- [ ] A slice without a spec is reviewed exactly as before
- [ ] Findings left open on a spec slice are named in it for the spec-wide review

**Out of scope:**
- The spec-wide review itself (intent-pipeline/010)
