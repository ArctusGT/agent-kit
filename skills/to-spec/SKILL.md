---
name: to-spec
description: Write the accepted intent into an effort's spec, the baseline a build follows.
disable-model-invocation: true
---

Write the intent the Maintainer accepted in `intent` into one spec for the effort, `.efforts/<effort>/spec.md`. This skill synthesizes what the conversation settled and asks nothing new: where the intent is not accepted, or a premise has neither confirmation nor proof, run `intent` first.

1. **Gather.** Take what the conversation settled in `intent`: objectives, nice-to-haves, unspoken wants, unwanteds, each marked solicited or unsolicited, and the premises with their proof. Leave out every unsolicited item the Maintainer has not confirmed; a confirmed unspoken want is an objective. Read the glossary and ADRs (`GLOSSARY.md`, `docs/adr/`) where the effort touches their terms, and use their vocabulary. The completion criterion is every accepted item placed or deliberately dropped.
2. **Make the file.** Where no spec exists, run `new-spec <effort>` (`bin/new-spec` from inside the kit, `.agents/bin/new-spec` from a project) and fill in the file it prints. Where one exists the effort is being realigned: edit that file in place and change only what the new `intent` run changed.
3. **Fill the template** (`.agents/templates/spec.md`), keeping its sections and its Baseline statement. Each objective is stated so a command, a test or an observation checks it. Interfaces and decisions the intent fixed go under Behaviour to build; file paths, code and the order of work belong to the slices.
4. **Promote findings.** A `.research/` finding enters the spec only where the Maintainer asked for that finding, as `.agents/rules/research-is-opt-in.md` says. Check its claim against the running system as it is promoted, put the claim and its method into the spec, then delete the finding from `.research/`. The completion criterion is that no promoted finding remains in `.research/`.
5. **Hand over.** Leave the spec uncommitted for the Maintainer to read. Commit it when the Maintainer says so, naming the instruction in the message. Offer `to-slices` in one line.

How the spec changes is the template's Baseline statement.
