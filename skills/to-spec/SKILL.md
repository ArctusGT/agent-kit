---
name: to-spec
description: Write the accepted intent into an effort's spec, the baseline a build follows.
disable-model-invocation: true
---

Write the intent the Maintainer accepted in `intent` into one spec for the effort, `.efforts/<effort>/spec.md`. This skill synthesizes what the conversation settled and asks nothing new: where the intent is not accepted, or a premise has neither confirmation nor proof, run `intent` first.

1. **Gather.** Take the sorted intent from the conversation: objectives, nice-to-haves, unspoken wants, unwanteds, each marked solicited or unsolicited, and the premises with their proof. Leave out every unsolicited item the Maintainer has not confirmed. Read the glossary and ADRs where the effort touches their terms, and use their vocabulary. The completion criterion is every accepted item placed or deliberately dropped.
2. **Make the file.** Run `.agents/bin/new-spec <effort>` and fill in the file it prints. Where a spec already exists the effort is being realigned: edit that file in place, and change only what the new `intent` run changed.
3. **Fill the template** (`.agents/templates/spec.md`) section by section:
   - **Objectives**: each stated so it can be checked, by a command, a test or an observation.
   - **Unwanteds** and **Out of scope**: what must not happen, and what the effort leaves alone.
   - **Premises**: each accepted premise beside its proof, or `unproven` with the cheapest check that would settle it.
   - **Nice-to-haves**: kept apart, marked as such.
   - **Behaviour to build**: what the system does once built, from the user's side. Interfaces and decisions that the intent fixed belong here; file paths, code and the order of work belong to the slices.
   - Keep the **Baseline** statement as the template words it.
4. **Promote findings.** A `.research/` finding enters the spec only where the Maintainer asked for it, as `.agents/rules/research-is-opt-in.md` says. Check its claim against the running system as it moves, put the claim and its method into the spec, then delete the finding from `.research/`. The completion criterion is that no promoted finding remains in `.research/`.
5. **Hand over.** Leave the spec uncommitted for the Maintainer to read. Commit it when the Maintainer says so, naming the instruction in the message. Offer `to-slices` in one line.

The spec holds no history and no log of what changed: git keeps earlier versions.
