# Slice Template

A slice brief is the authoritative specification that an AFK or HITL workload will work from.

## Principles

### Durability over precision

The slice may sit for days or weeks. The codebase will change in the meantime. Write the brief so it stays useful even as files are renamed, moved, or refactored.

- **Do** describe interfaces, types, and behavioral contracts
- **Do** name specific types, function signatures, or config shapes that the agent should look for or modify
- **Don't** reference file paths: they go stale
- **Don't** reference line numbers
- **Don't** name a real host, account or address in a project that will be published: name its role (AGENTS.md, Projects that will be published)
- **Don't** assume the current implementation structure will remain the same

### Behavioral, not procedural

Describe **what** the system should do, not **how** to implement it. The agent will explore the codebase fresh and make its own implementation decisions.

- **Good:** "The `SkillConfig` type should accept an optional `schedule` field of type `CronExpression`"
- **Bad:** "Open src/types/skill.ts and add a schedule field on line 42"
- **Good:** "When a user runs `/triage` with no arguments, they should see a summary of slices needing attention"
- **Bad:** "Add a switch statement in the main handler function"

### Complete acceptance criteria

The agent needs to know when it's done. Every agent brief must have concrete, testable acceptance criteria. Each criterion should be independently verifiable.

- **Good:** "Running `gh issue list --label needs-triage` returns issues that have been through initial classification"
- **Bad:** "Triage should work correctly"

### Criteria name their validation

Every criterion ends with `(validated by: <rung>)`, the cheapest rung that settles it. Take the first rung that
fits:

1. `test`: a deterministic check, a test or a script whose output settles it,
   committed with the slice where the project keeps its tests (`tests/` where
   it has none), so the tick stays checkable.
2. `tooling`: what the project already runs, its standard linters, type
   checker or continuous integration (CI). Standard tools only, no custom lint rules: a custom lint
   rule is new tooling, which is rung 3.
3. `proposed`: kit tooling that does not exist yet. The proposal is drafted
   as its own slice, which never blocks this one. Nothing can check the
   criterion yet, so it is never written as this rung (see below).
4. `maintainer`: for what no lower rung can show, such as a converge or a
   live observation.

The field also says who ticks. `test` and `tooling` are the Agent's to tick.
`maintainer` is the Maintainer's: the Agent never ticks it until the
Maintainer reports it met, then ticks it on that report. The Agent reads who
ticks from the field, never from the criterion's wording.

A criterion carrying the `**Maintainer:**` mark is read as
`(validated by: maintainer)`.

Until a proposal's tooling exists, the criterion falls to the first rung that
fits without it, and names the proposal slice:
`(validated by: <rung>, until <effort>/<NNN> lands)`, for any rung but `proposed`.

### Explicit scope boundaries

State what is out of scope. This prevents the agent from *gold-plating* or making assumptions about adjacent features, or proposing unsolicited work.

## Template

The blank slice is `.agents/templates/slice.md`. Create a slice with
`.agents/bin/new-slice <effort> <slug>`, which copies it into place under the
next free number, then fill it in.

## Examples

### Good slice (bug)

```markdown
## Broken skill descriptions

**Category:** bug
**Summary:** Skill description truncation drops mid-word, producing broken output
**Status:** ready-for-agent
**blocked-by:** [example/042-example-slice]

**Current behavior:**
When a skill description exceeds 1024 characters, it is truncated at exactly
1024 characters regardless of word boundaries. This produces descriptions
that end mid-word (e.g. "Use when the user wants to confi").

**Desired behavior:**
Truncation should break at the last word boundary before 1024 characters
and append "..." to indicate truncation.

**Key interfaces:**
- The `SkillMetadata` type's `description` field: no type change needed,
  but the validation/processing logic that populates it needs to respect
  word boundaries
- Any function that reads SKILL.md frontmatter and extracts the description

**Acceptance criteria:**
- [ ] Descriptions under 1024 chars are unchanged (validated by: test)
- [ ] Descriptions over 1024 chars are truncated at the last word boundary
      before 1024 chars (validated by: test)
- [ ] Truncated descriptions end with "..." (validated by: test)
- [ ] The total length including "..." does not exceed 1024 chars
      (validated by: test)

**Out of scope:**
- Changing the 1024 char limit itself
- Multi-line description support
```

### Good slice (enhancement)

```markdown
## Track rejected features

**Category:** enhancement
**Summary:** Add `.out-of-scope/` directory support for tracking rejected feature requests
**Status:** ready-for-agent

**Current behavior:**
When a feature request is rejected, the issue is closed with a `wontfix` label
and a comment. There is no persistent record of the decision or reasoning.
Future similar requests require the maintainer to recall or search for the
prior discussion.

**Desired behavior:**
Rejected feature requests should be documented in `.out-of-scope/<concept>.md`
files that capture the decision, reasoning, and links to all issues that
requested the feature. When triaging new issues, these files should be
checked for matches.

**Key interfaces:**
- Markdown file format in `.out-of-scope/`: each file should have a
  `# Concept Name` heading, a `**Decision:**` line, a `**Reason:**` line,
  and a `**Prior requests:**` list with issue links
- The triage workflow should read all `.out-of-scope/*.md` files early
  and match incoming issues against them by concept similarity

**Acceptance criteria:**
- [ ] Closing a feature as wontfix creates/updates a file in
      `.out-of-scope/` (validated by: test)
- [ ] The file includes the decision, reasoning, and link to the closed
      issue (validated by: test)
- [ ] If a matching `.out-of-scope/` file already exists, the new issue is
      appended to its "Prior requests" list rather than creating a
      duplicate (validated by: test)
- [ ] During triage, existing `.out-of-scope/` files are checked and surfaced
      when a new issue matches a prior rejection (validated by: test)
- [ ] In a real triage session, a request matching a prior rejection is
      surfaced without being asked for (validated by: maintainer)

**Out of scope:**
- Automated matching (human confirms the match)
- Reopening previously rejected features
- Bug reports (only enhancement rejections go to `.out-of-scope/`)
```

### Bad slice

```markdown
## Triage?

**Summary:** Fix the triage bug

**What to do:**
The triage thing is broken. Look at the main file and fix it.
The function around line 150 has the bug.

**Files to change:**
- src/triage/handler.ts (line 150)
- src/types.ts (line 42)
```

This is bad because:
- No category
- No status
- Vague description ("the triage thing is broken")
- References file paths and line numbers that will go stale
- No acceptance criteria
- No scope boundaries
- No description of current vs desired behavior
