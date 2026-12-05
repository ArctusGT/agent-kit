---
name: code-review
description: "Review the changes since a fixed point (commit, branch, tag, or merge-base) or an effort (`.efforts/<effort>/`, from its first landing) along two axes: Standards (does the code follow this repo's documented coding standards?) and Spec (does the code match what the originating slice/spec asked for?). The session runs each axis as its own sub-agent and reports them side by side. Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to \"review since X\"."
---

Two-axis review of the diff between `HEAD` and a fixed point the user supplies:

- **Standards**: does the code conform to this repo's documented coding standards?
- **Spec**: does the code faithfully implement the originating slice / spec?

Each axis runs as its own **sub-agent** so they don't pollute each other's context, then the session aggregates their findings. Only the session the Maintainer talks to starts those sub-agents, because a sub-agent's own sub-agents run in the background and cannot be waited on. A sub-agent following this skill, given one axis, runs that axis alone: it starts no sub-agent, does steps 1–3 for its axis, answers with the axis's brief in step 4, and stops. It does not aggregate or draft slices. A sub-agent given this skill with no axis starts no sub-agent either: it runs both axes itself, one after the other, then aggregates as step 5 says, drafting included where an effort was given.

The effort tracker should have been provided to you.

## Process

### 1. Pin the fixed point

Whatever the user said is the fixed point (a commit SHA, branch name, tag, `main`, `HEAD~5`, etc.). If they named an effort, the fixed point is the one `Reviewing an effort` finds below. If they specified neither, ask for it.

Capture the diff command once: `git diff <fixed-point>...HEAD` (three-dot, so the comparison is against the merge-base). Also note the list of commits via `git log <fixed-point>..HEAD --oneline`.

Before going further, confirm the fixed point resolves (`git rev-parse <fixed-point>`) and the diff is non-empty. A bad ref or empty diff should fail here, not inside two parallel sub-agents.

**The kit's range.** Where the work lives in `.agents`, the project's diff is a submodule pointer and nothing of the work. `.agents/bin/kit-range <fixed-point>` prints the pointer at each end, `kit_old kit_new`, fetching the kit once where either is missing:

1. It prints nothing: there is no kit range; review the project alone.
2. It exits 1: a pointer is not in the kit even after the fetch. Note it for the final report in step 5 and go on with the project's diff alone.
3. It prints both: capture the kit's range beside the project's own, `git -C .agents diff $kit_old...$kit_new`, with commits from `git -C .agents log $kit_old..$kit_new --oneline`.

**Reviewing an effort.** Given an effort, the fixed point is the parent a slice of the effort first landed on, so two runs find the same range. `land` merges each slice's branch into main, naming `worktree-<effort>/` in the merge's message. Run anywhere in the project, as it reads `main`:

```sh
git log main --first-parent --merges --topo-order --reverse --format='%P' -F --grep="worktree-<effort>/" | awk 'NR==1{print $1}'
```

It prints the first parent of the effort's oldest such merge, which is the commit before the effort's first slice landed. It prints nothing where no slice of the effort has landed; stop there, as there is no range. The range runs from that commit to `main`, not `HEAD`, so a run from a worktree finds the same range: read `git diff <fixed-point>...main` and `git log <fixed-point>..main` in place of the `HEAD` forms above, and the kit's comes from `kit-range <fixed-point> main`.

### 2. Identify the spec source

Look for the originating spec, in this order:

1. Given an effort (`<effort>`, or its `.efforts/<effort>/` directory), `.efforts/<effort>/spec.md`, ahead of every other source.
2. Slice references in the commit messages (`storage/003`, `findings/039`, etc.), fetched via the workflow in `docs/agents/effort-tracker.md`.
3. A path the user passed as an argument.
4. A spec file under `docs/`, `specs/`, or `.scratch/` matching the branch name or feature.
5. If nothing is found, ask the user where the spec is. If they say there isn't one, the **Spec** sub-agent will skip and report "no spec available".

### 3. Identify the standards sources

Anything in the repo that documents how code should be written, such as `CODING_STANDARDS.md` or `CONTRIBUTING.md`. In a project that uses the agent kit, every file in `.agents/docs/standards/` is a standards source: how READMEs, dates and measurements are written, and where an explanation belongs.

Code structure, method clarity, naming and comments are out of scope here. The structural-review, method-review and hierarchical-documentation skills cover them.

### 4. Start the axis sub-agents

The session starts one sub-agent per axis, both at once, and gives each the prompt below. The prompt names the axis and says to start no sub-agent. A sub-agent given an axis answers its brief and nothing else.

**Standards sub-agent prompt** should include:

- The full diff command and commit list, and the kit's where there is one (paths in it are relative to `.agents`).
- The list of standards-source files you found in step 3.
- The brief: "Report, per file/hunk where relevant, (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) for every README in or above a directory the diff touches, each claim that no longer holds at `HEAD`: quote the line and what the code does instead. A README one branch wrote goes stale when a branch merged beside it changes the behaviour it describes. Distinguish hard violations from judgement calls. Skip anything tooling enforces. Under 400 words."

**Spec sub-agent prompt** should include:

- The diff command and commit list, and the kit's where there is one.
- The path or fetched contents of the spec.
- The brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding. Under 400 words."

Given an effort, add to the brief: "The spec is `spec.md`, and the diff is everything on main since the effort's first slice landed, which can include other work; judge only against `spec.md`. Report each objective as met or not met, with evidence from the diff or a command you ran; each unwanted as respected or not; and each out-of-scope item as respected or not. Name every item of those three lists, none left out; those items are exempt from the 400 words, so keep them as short as the items allow, and the rest stays under 400."

If the spec is missing, skip the Spec sub-agent and note this in the final report.

Each axis sub-agent's report arrives as a separate message, not as the result of the call that started it. The session waits until every axis it started has reported before step 5. Where the session runs this skill directly, outside `implement`, it behaves the same.

### 5. Aggregate

The session aggregates. A sub-agent given an axis skips this step. Drafting belongs to an effort review, run once the effort's queue empties; a run on a slice's commits, as `implement` has it, never drafts.

Present the two reports under `## Standards` and `## Spec` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings, because the two axes are deliberately separate (see _Why two axes_).

For an effort, draft every finding of both axes as a slice. Work in the worktree `<main checkout>/.claude/worktrees/<effort>/spec-review`, so the main checkout stays clean for the next landing: reuse it where `[ -d <main checkout>/.claude/worktrees/<effort>/spec-review ]` holds, so the new drafts join any still unraised there, and make it, from the main checkout only, with `.agents/bin/new-worktree <effort>/spec-review` where it is absent. The name is deliberately not a slice's, as the worktree holds drafts, not one slice's work. Run `.agents/bin/new-slice <effort> <slug>` in it for each finding. The worktree and its uncommitted drafts are left for the Maintainer to read and raise; none is committed, and no finding is fixed in place.

End with a one-line summary: total findings per axis, and the worst finding _within each axis_ (if any). Don't pick a single winner across axes: that's the reranking the separation exists to prevent.

## Why two axes

A change can pass one axis and fail the other:

- Code that follows every standard but implements the wrong thing → **Standards pass, Spec fail.**
- Code that does exactly what the slice asked but breaks the project's conventions → **Spec pass, Standards fail.**

Reporting them separately stops one axis from masking the other.
