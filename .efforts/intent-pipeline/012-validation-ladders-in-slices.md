## Validation ladders in slices

**Category:** enhancement
**Summary:** `to-slices` gives every acceptance criterion the cheapest validation that settles it: a test, then existing tooling, then proposed kit tooling, then the Maintainer
**Status:** ready-for-agent

**Current behavior:**
A slice's criteria say what must hold, not how it will be shown to hold. The
implementing Agent picks its proof afterwards, and a criterion that only the
Maintainer can see is marked `**Maintainer:**` with no lower rung tried first.

**Desired behavior:**
When `to-slices` drafts a criterion, it names how the criterion is validated,
taking the first rung that fits:
1. A deterministic check: a test, or a script whose output settles it
2. Tooling the project already runs: its standard linters, type checker, CI.
   Standard tools only, no custom lint rules.
3. Kit tooling that does not exist yet, named as a proposal. The proposal is
   drafted as its own slice and does not block this one; until it exists the
   criterion falls to the next rung.
4. The Maintainer, marked `**Maintainer:**` as now

The slice template shows where the validation goes on a criterion, and the
template's guidance says what each rung is.

**Key interfaces:**
- `to-slices` step 3 (drafting)
- The blank slice template and its guidance document

**Acceptance criteria:**
- [ ] `to-slices` describes the four rungs and says to take the first that fits
- [ ] The blank slice shows a criterion carrying its validation
- [ ] The template guidance explains the rungs and that rung 2 means standard tools only
- [ ] A proposed-tooling rung is drafted as a separate slice and never blocks the slice that named it
- [ ] **Maintainer:** the next `to-slices` run produces criteria that each name their validation

**Out of scope:**
- Building any proposed kit tooling
- Custom lint rules derived from a spec
- Rewriting slices already raised
