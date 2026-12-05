## Slice Name

**Category:** bug / enhancement
**Summary:** one-line description of what needs to happen
**Status:** <triage label>
**blocked-by:** [example/042-example-slice]

**Current behavior:**
Describe what happens now. For bugs, this is the broken behavior.
For enhancements, this is the status quo the feature builds on.

**Desired behavior:**
Describe what should happen after the agent's work is complete.
Be specific about edge cases and error conditions.

**Key interfaces:**
- `TypeName`: what needs to change and why
- `functionName()` return type: what it currently returns vs what it should return
- Config shape: any new configuration options needed

**Acceptance criteria:**
- [ ] Specific, testable criterion 1 (validated by: test)
- [ ] Specific, testable criterion 2 (validated by: tooling)
- [ ] Specific criterion whose check is kit tooling not built yet, proposed in its own slice (validated by: tooling, until <effort>/<NNN> lands)
- [ ] Specific criterion only the Maintainer can check, such as a live observation (validated by: maintainer)

**Out of scope:**
- Thing that should NOT be changed or addressed in this slice
- Adjacent feature that might seem related but is separate
