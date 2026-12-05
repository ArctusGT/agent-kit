---
name: implement
description: "Implement, commit and review a slice or spec. Use when the Maintainer asks for a slice or spec to be implemented."
---

A slice is implemented by two kinds of agent: the session the Maintainer talks to, and its sub-agents. The session hands the slice off and checks the work; a sub-agent implements it, a new sub-agent runs each review pass, and each of `code-review`'s axes runs in its own sub-agent. The *sub-agent* that wrote the code never runs `code-review` on it, and the session reads reports, never the diff or a review's working material.

### The workflow
```txt
Implement with a sub-agent -> Review passes, each in a new sub-agent -> Repeat in rounds -> Set the Status -> Land -> Close on the Maintainer's word
```

## The session handing a slice off

When the Maintainer says to implement a `ready-for-agent` slice:

1. Make the worktree named after the slice, `<effort>/<NNN-slug>`, by running the project's WorktreeCreate hook with the name (it reads `{"name": "<effort>/<NNN-slug>"}` on stdin), or else, from the main checkout, `.agents/bin/new-worktree <effort>/<NNN-slug>`, which, where the project has a kit submodule, seeds the worktree's kit from the main checkout's kit and leaves it on the slice's branch, and start a sub-agent that runs the sub-agent section of this skill, giving it the worktree's absolute path.
2. When the implementing sub-agent reports the work committed, start the passes, as `Passes` says. Run 1–3, one at a time, each in a new sub-agent that reads the pass's skill file and follows it on the slice's commits. Then run `code-review` yourself: start its Standards and Spec axes at once, each in its own sub-agent that reads the skill file and follows it for that axis only, wait for both reports, and aggregate them as the skill says. A round runs on the slice's commits, never as an effort review, and drafts no slices; drafting belongs to the spec-wide review. Start both axes on the same model (the `model` you pass, else the harness's default sub-agent model) and note it; the Status commit's `Reviewed in <N> rounds, by <model>` line names it. Never read the diff or review it yourself. Record every pass's findings in the ledger (see `Passes`).
3. After each pass, if the report has findings, send them to the implementing sub-agent with SendMessage. SendMessage resumes that sub-agent with its context. Wait for its report that the fixes are committed. If pass 3 left uncommitted edits, tell the implementing sub-agent to commit them, as `Passes` says. Then start the next pass, or, after `code-review`, run the next round or end the rounds, as `Rounds` says.
4. When the rounds end, tell the implementing sub-agent to set the Status, naming the model noted in step 2, and wait for its report that it is committed.
5. Land the slice's branch, as `Landing` says.
6. Report to the Maintainer: what was committed and landed, each round's findings, and what waits on the Maintainer. Closing waits on the Maintainer's word.
7. Name any other `ready-for-agent` slices the Maintainer could have implemented next: beside this one where they touch different files, after it where they touch the same ones.
8. After each landing, if it emptied the effort's queue of raised `ready-for-agent` slices and the effort has a `spec.md`, review the effort as a whole, as `The spec-wide review` says.

When the implementing sub-agent hands up a question, put it to the Maintainer as `Ask the Maintainer` says, and send the answer back with SendMessage.

## The sub-agent working a slice

Implement the work described in the spec or slice, then report back. Start no sub-agent. The session runs every review pass, as `Passes` says.

1. **Implement.** Work in the worktree named after the slice (`<effort>/<NNN-slug>`, branch `worktree-<effort>/<NNN-slug>`), so the worktree and the slice name each other. Where the project has a kit submodule, after each commit in the worktree's `.agents`, commit the pointer in the worktree (`git add .agents`, then `git commit -- .agents`): `land` refuses a worktree with an uncommitted pointer, and both trees must be clean when the session lands. Kit slices are worked in the standalone clone of the kit, which has no submodule and no pointer. Where possible, follow `.agents/skills/tdd/SKILL.md`, at pre-agreed seams. Run typechecking and single test files regularly.
2. **Prove it.** Get proof for every change you made. See `Proof`.
3. **Commit once per acceptance criterion.** Do the work for every criterion. A criterion marked `**Maintainer:**` (`docs/agents/SLICE-TEMPLATE.md`) is checked by the Maintainer, not you: leave it unticked, whatever its wording. When a criterion is confirmed, tick it in the slice and commit the tick with the work that met it, with a message written as `.agents/skills/commit-messages/SKILL.md` says. Run the full test suite before the last commit.
4. **Report.** Tell the session what was committed and proven, and stop, with no Status set.
5. **Fix what the session sends.** The session runs passes 1–3 and `code-review`, and sends each one's findings. Fix them, as `Review` says, commit, and report again. When told that pass 3 left uncommitted edits, read them, then commit them, as `Passes` says.
6. **Set the Status** when the session says the rounds have ended, as `Landing` says, and report that it is committed.

Where you cannot continue alone, hand the question to the session in your report and stop until it answers. See `Ask the Maintainer`.

## Review

Fix what each finding names, and nothing more. A finding that reaches past the slice is handled as `Rounds` says.

### Passes

Each pass reads the code the previous pass's fixes left, so the session runs them in this order, never in parallel. Each of 1–3 runs in a new sub-agent on this slice's commits, which reads the pass's skill file and follows it. Pass 4 is run by the session, which starts an axis sub-agent for each of its two axes. The implementing sub-agent starts none, and neither does an axis sub-agent, because a sub-agent's own sub-agents run in the background and cannot be waited on:

1. `.agents/skills/structural-review/SKILL.md`: does the code's shape match the domain?
2. `.agents/skills/method-review/SKILL.md`: is each method as clear as it could be?
3. `.agents/skills/hierarchical-documentation/SKILL.md`: names and comments. It edits in place, and the pass's sub-agent leaves the edits uncommitted. The session sends the commit-message notes from the pass's report with the request to commit. The implementing sub-agent reads the edits and commits them using those notes. The ledger records pass 3's edits, and the notes go with the commit request rather than as findings.
4. `.agents/skills/code-review/SKILL.md`, its axes started by the session: the spec, the repo's standards, and stale READMEs.

The session keeps a ledger of the findings in its `.scratch/<session-id>/`: id, pass, round, outcome, and usage where a report gives it. It records what the reports say, never a guess.

### Rounds

A round is one `code-review` run; passes 1–3 run once, before round 1. Round 1 reads the slice's whole diff; later rounds read only the code changed since and the findings still open.

- **Fix within the slice.** Fix each finding inside the slice's scope and commit the fix. A finding beyond it, such as a reframing that reaches past what the slice asked for, is named in the slice for the Maintainer instead. A round is done when every finding is one or the other.
- Another round runs only when the last one fixed more than nitpicks. A nitpick is a wording, comment, doc or format fix that changes no behaviour; declined nitpicks need no round either.
- Stop at 3 rounds. Go to 5 only while a finding about security, permissions, auth, data loss, or state and concurrency stays open with evidence.
- The Maintainer can ask for another round at any time, past either cap.
- A finding still open when the rounds stop is named in the slice for the Maintainer.

## Landing

1. **Set the Status.** The implementing sub-agent sets the slice's Status for what it waits on, in the last commit, whose message ends `Reviewed in <N> rounds, by <model>`, naming the model the session noted for `code-review`:
   - Any criterion marked `**Maintainer:**` is unticked: `ready-for-human`, as the tracker's Closing slices says. The rounds have already run; the tracker's Closing slices says who ticks it afterwards, on the Maintainer's report, with no second review.
   - **Every criterion is ticked**: `ready-for-closure`. Closing it waits on the Maintainer's word in the conversation.
2. **Land.** The session lands the slice's branch with `.agents/bin/land` from the project's main checkout, without asking. A branch at `ready-for-human` lands too, so the Maintainer's check runs on main.

## The spec-wide review

A raised slice is one committed on main, so the check reads the effort's directory there (`git ls-tree --name-only main .efforts/<effort>/`, then each slice's Status from `git show main:<path>`); an uncommitted draft, the review's own included, does not count. The review runs at each landing that empties the queue: after it no raised slice in the effort is `ready-for-agent`, and the slice just landed was `ready-for-agent` on main before it landed (read from the landing merge's first parent, `git show <merge>^1:<path>`). A landing that leaves a slice `ready-for-agent` does not run it; a later wave of slices that empties the queue again runs it again, over the whole range. If `.efforts/<effort>/spec.md` exists on main, the session then runs `.agents/skills/code-review/SKILL.md` for the effort, `<effort>`: it starts the Standards and Spec axes at once, each in its own sub-agent, and aggregates them, on one model, noted as step 2 above does. An effort without a `spec.md` has no spec-wide review, and the session starts none. It reviews the effort's whole range against `spec.md`, found as `code-review` says.

Findings are never fixed in place: no raised slice covers them. The session drafts them as `code-review` says, in a worktree and never the main checkout, left uncommitted for the Maintainer to read and raise, as the tracker's Drafting says. The session reports the review's report, the worktree and the drafted slices to the Maintainer.

## Proof

Proof is evidence you observed yourself in this session: command output, a reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same reproduction pass.
- Run any checks the repo's CI runs.
- Add one focused test that fails without the fix, where no test covers the behaviour yet and the repo has a test setup.
- For UI and runtime behaviour, run the app, code or service and look at the change. Green mocked tests do not prove the user experience works. Put screenshots in `.scratch/<session-id>/`.

## Ask the Maintainer

A question in a normal message goes unseen, and the thread looks done, so the session asks it with the harness's question tool, `AskUserQuestion` in Claude Code, and the thread shows that it is waiting.

- Put all the context in the question: what blocks the work, and the options with the recommendation first.

Ask only when the work cannot continue alone:
- A change cannot be proven.
- `.agents/bin/land` refuses, for a cause outside the slice.
- The next step deletes data, touches production, or changes things outside the repo.
- The goal is ambiguous in a way that changes the result.
- Another slice makes this one obsolete.

Decide everything else with sensible defaults, and list those decisions in the report.
