---
name: to-slices
description: Break a plan, spec, or the current conversation into a set of tracer-bullet slices, each declaring its blocking edges, published to the configured tracker (edges as text in one file per slice locally, or native blocking links on a real tracker).
# disable-model-invocation: true
---

# To Slices

Break a plan, spec, or conversation into a set of **slices**: tracer-bullet vertical slices, each declaring the slices that **block** it.

The effort tracker and triage label vocabulary should have been provided to you.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, a slice number) as an argument, fetch it and read its full body and comments.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Slice titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** slices.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each acceptance criterion its **validation**: the cheapest rung that settles it, taking the first that fits. Each ends with `(validated by: <rung>)`, which also says who ticks it. The rungs, detailed in `docs/agents/SLICE-TEMPLATE.md`:

1. `test`: a deterministic check, a test or a script whose output settles it,
   committed with the slice where the project keeps its tests (`tests/` where
   it has none), so the tick stays checkable.
2. `tooling`: what the project already runs. Standard tools only, no custom lint rules.
3. `proposed`: kit tooling that does not exist yet, drafted as its own slice, which never blocks this one. The criterion is written as the rung it falls to, naming that slice, in the fallback form `docs/agents/SLICE-TEMPLATE.md` shows: `(validated by: tooling, until <effort>/<NNN> lands)`; any rung takes the same "until".
4. `maintainer`: for what no lower rung can show.

Give each slice its **blocking edges**: the other slices that must complete before it can start. A slice with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own slice blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a slice blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify slice; green is promised only there.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each slice, show:

- **Title**: short descriptive name
- **Blocked by**: which other slices (if any) must complete first
- **What it delivers**: the end-to-end behaviour this slice makes work
- **Status**: the state role it is drafted with: `ready-for-agent`, or `ready-for-human` or `needs-info` with the reason. Never `needs-triage`: the breakdown is the triage, and raising the slice accepts the Status shown

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each slice only depend on slices that genuinely gate it?
- Should any slices be merged or split further?

Iterate until the user approves the breakdown.

### 5. Publish the slices to the configured tracker

See this repo's `docs/agents/effort-tracker.md` for what to do to publish a slice

