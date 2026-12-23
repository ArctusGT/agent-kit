# Effort tracker

Efforts and specs for this repo live as markdown files in `.efforts/`. An
effort is a directory; each file in it is one slice of that effort.

An effort is not an issue. An issue is correspondence with someone outside the
repo, held by the forge and never cloned with it. A slice may name the issue it
answers, in one header line under `**Status:**`, as
`**ticket:** <group>/<project>#<n>`; the issue never lives in `.efforts/`.

## When a skill says "publish to the effort tracker"

For a slice, run `.agents/bin/new-slice <effort> <slug>` and fill in the file it
prints.

Work on the kit itself is tracked in the kit's own `.efforts/`, so other
projects linking it see it, and is worked in a standalone clone of the kit
(see the kit README), not in a project's `.agents`. `new-slice --help` says
where to run it from.

## When a skill says "fetch the relevant slice"

Read the file at the referenced path. The user will normally pass the path or the slice number directly.

## Reference docs

- [SLICE-TEMPLATE.md](SLICE-TEMPLATE.md): what the slices should look like
- [triage-labels.md](triage-labels.md): what labels we use for state roles 

## Effort Tracker Principles

### Use with skills

`to-slices` turns a plan or the conversation into slices, and `implement` works them. `intent` applies throughout: where a request comes with its reason, the method is weighed against that reason before a slice is drafted.

`implement` owns how a slice is worked: who implements it, the review passes and rounds, setting the Status, and landing. This document covers making, raising and closing slices.

## Layout

- One effort per directory: `.efforts/<effort>/`
- Slices are one file per slice at `.efforts/<effort>/<NNN>-<slug>.md`
  - where `NNN` is append-only, non repeating number from `001`
  - never multiple slices combined into one file
- Name a worktree working a slice after it, `<effort>/<NNN-slug>`: its path under the worktrees directory mirrors the slice's under `.efforts`, and its branch is `worktree-<effort>/<NNN-slug>`. This is the link between a slice and the worktree working it. Nothing enforces it; a worktree with any other name is made as before.

## Creating specs

One spec per effort, `.efforts/<effort>/spec.md`. The `to-spec` skill holds its shape, and the template's Baseline statement says how it changes. The Maintainer invokes the skill once `intent` is accepted, and the Agent follows it.

## Creating slices

### Drafting

Said skill should contain the method of drafting the slice itself, but it *MUST* conform to the template shapes described in [SLICE-TEMPLATE.md](SLICE-TEMPLATE.md)

- Agents draft slices, always using a skill. The Maintainer edits a slice only to show how something should read, as a baseline for the Agent to revise from.
- Agents do not waste time asking for permission when they think a slice should be drafted
- Slices **MUST** not duplicate acceptance criteria vaguely pre-existing in adjacent slices/efforts
  - Pre-existing slices may be enhanced, merged or contributed to after their initial creation with new requirements.
  - A rework of a raised slice, any change to its scope or criteria, is left uncommitted like a draft and holds only once the Maintainer says to raise it. Ticking a criterion or setting a Status is not a rework.
- A drafted slice is a file left uncommitted in whichever checkout the Agent is working in, a worktree included, for the Maintainer to read.
- A worktree a slice is drafted in branches from the local default branch, not the remote's, so it sees every slice already raised.

### Committing

- Work on a slice starts only once it is raised, through `implement`.
  - An uncommitted draft, or the uncommitted part of a rework, is not implemented.
- A slice is raised when the Maintainer says so in the conversation.
  - The Agent commits the draft as written, and the commit message names the instruction.
  - Raising accepts the Status the draft carries. A slice drafted through `to-slices` carries the state role its breakdown proposed; `needs-triage` is for one raised without a breakdown behind it, such as a bug noticed mid-task, which still wants triage's redundancy check and reproduction.
- A committed slice lands on the default branch straight away.
  - A slice left uncommitted is undecided or forgotten, not rejected. It is not the Agent's to revise or delete on its own; the Agent reminds the Maintainer it exists and suggests an action.
- The Agent cherry-picks that one commit onto it in the main checkout, never the whole branch, so unreviewed work on the branch stays behind. A session isolated to a worktree cannot reach the main checkout, so the Agent leaves the worktree, keeping it, to commit the slice there.

### Staying on track

- The agent may present or maintain a scratchpad of acceptance criteria or specific human tasks it thinks the Maintainer is yet to address during the course of an individual chat. This is ephemeral, discarded at the end of a chat or the beginning of a new chat.
- Agents tick the criteria that [SLICE-TEMPLATE.md](SLICE-TEMPLATE.md) makes theirs, whilst informing the Maintainer.
- Agents may question the Maintainer if it believes acceptance criteria is unfulfilled or accidentally marked "done".

## Closing slices

Closed slices are retained only in git. The code base is representative of work done.

- The Status is `ready-for-human` while a `maintainer` criterion is unticked (see [SLICE-TEMPLATE.md](SLICE-TEMPLATE.md)), and `ready-for-closure` once every criterion is ticked. `implement` says how the slice is reviewed before either is set, and when the branch lands.
- When the Maintainer reports a `maintainer` criterion met, the Agent ticks it on main and, once every criterion is ticked, sets `ready-for-closure`.
- **The Maintainer's word to close a `ready-for-closure` slice is the confirmation to close it**
  - Agents remind the Maintainer which slices are waiting.
  - The Agent deletes the file and commits the deletion, with the commit message naming the instruction.
  - The closing commit is the record, since git is the only place the slice survives: what the slice delivered, and anything named in it for the Maintainer that is still open.
- A worktree's branch has already landed by then, so the slice is closed on main.
- The effort directory and spec may remain unless the maintainer instructs the agent to remove it

## Comments

Comments append to the bottom of the slice under a `## Comments` heading

- Each comment is committed on its own, so the commit dates it; the comment itself carries no date.
- Comments should be separated by a horizontal rule. Permission granted in advance to agents to fix comments with missing horizontal rules
