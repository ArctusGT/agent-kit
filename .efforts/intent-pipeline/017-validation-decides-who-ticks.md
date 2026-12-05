## Validation decides who ticks

**Category:** enhancement
**Summary:** a criterion's `(validated by: …)` field gains a `maintainer` value and becomes the one place that says both how it is checked and who ticks it, replacing the `**Maintainer:**` mark
**Status:** ready-for-agent

**Current behavior:**
A criterion carries two signals. The `(validated by: test | tooling)` suffix
at its end says how it is checked, for rungs 1–2. The `**Maintainer:**` mark
at its front says who ticks it, and also stands in as rung 4. Each reader of
the mark restates the who-ticks rule: `effort-tracker.md` (ticking, Status,
closing), `implement` (leave it unticked, `ready-for-human`) and
`SLICE-TEMPLATE.md`. A criterion waiting on proposed tooling needs a form of
its own: the mark plus a trailing "until `<effort>/<NNN>` lands".

**Desired behavior:**
Every criterion ends with one field, `(validated by: <rung>)`, where the rung
is `test`, `tooling` or `maintainer`. `proposed` stays a rung climbed past
while drafting and is never written. While a proposal is pending, the field
reads `(validated by: <rung>, until <effort>/<NNN> lands)` for any rung.

Who ticks follows from the field and is stated once, in `SLICE-TEMPLATE.md`:
`test` and `tooling` are the Agent's to tick, and `maintainer` is the
Maintainer's. The other readers point there instead of restating it.

Raised slices still carry the mark, in this kit and in every project linking
it, and are not rewritten. A criterion marked `**Maintainer:**` is read as
`(validated by: maintainer)`, so both forms work side by side until the old
ones close.

**Key interfaces:**
- `docs/agents/SLICE-TEMPLATE.md`: the "Criteria name their validation"
  section, the who-ticks rule, the good-slice example criterion
- `templates/slice.md`: the example criteria
- `skills/to-slices/SKILL.md` step 3: the rung list
- `skills/implement/SKILL.md`: sub-agent step 3, Landing step 1
- `docs/agents/effort-tracker.md`: Staying on track, Closing slices

**Acceptance criteria:**
- [x] `SLICE-TEMPLATE.md` gives every criterion the one field, with `maintainer` as rung 4, and states who ticks each rung (validated by: test)
- [x] The blank slice's Maintainer example reads `(validated by: maintainer)`, and no example carries the mark (validated by: test)
- [x] `to-slices`, `implement` and `effort-tracker.md` read who ticks from the field and point to `SLICE-TEMPLATE.md` rather than restating the rule (validated by: test)
- [x] The kit says once, in `SLICE-TEMPLATE.md`, that a `**Maintainer:**` mark is read as `(validated by: maintainer)` (validated by: test)
- [x] `grep -rn 'Maintainer:\*\*' skills docs templates` finds only that compatibility line; the good-slice example is moved to the field too (validated by: test)
- [ ] The next `implement` run on a slice with a `(validated by: maintainer)` criterion leaves it unticked and sets `ready-for-human` (validated by: maintainer)

**Out of scope:**
- Rewriting raised slices, here or in projects linking the kit
- Removing the old mark's compatibility reading
- Any tooling that parses the field
- The wording of 012's Desired behavior (its own open comment)
