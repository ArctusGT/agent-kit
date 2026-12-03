# The shape of a README

**Every README in this repository, without exception. Commands first,
explanation after, and never the complete story.**

## What a README is for, before what shape it takes

Two things, and every line earns its place against one of them:

- the commands for using the code and config that directory holds
- the traps the next technician or agent would otherwise fall into

**Ask this of each line before checking any of the shape below: what falsifies
this, and where does it live?** A line describing how the system is arranged,
recording a value the system still holds, or restating a decision already
written beside the code has an owner on another rung —
`documentation-gradient.md` says which. Shape is worth nothing until the
material belongs here at all.

That order matters because a rule about shape invites a review about shape. A
README can pass every check below, and every line in it still be a claim
nothing re-checks.

## The order

1. **Who the document is for.** One or two sentences.
2. **The exact commands, end to end**, from logging in to reading the result,
   each block walked as a step (below).
3. **The explainers**, below the commands, and only for what the commands did
   not make obvious.

**Never open with principles the reader has not arrived at yet.** The Agent
knows the subject and the reader does not, so an explainer placed above the
thing it explains is read by nobody.

## Each block is a step

The reader runs a README one block at a time, having just run the last one. A
block that stands as a step of its own gets its own `###` heading, named for
what it does: `### Check as agent`, `### Check the launcher`. Around each
block, in this order:

1. **Before:** what the reader does next, in a sentence.
2. **The block.**
3. **After:** what the block did, and what its output proves.
4. **Then:** what comes next, and why it comes now. "Next, check the
   launcher, because the converge installs it but never runs it."

**Never pack every line's meaning above the block.** The meaning of a result is
needed when the result is on screen, and nobody holds a paragraph across the
commands it describes.

The sentence after a block is the step's result, not an explainer: it says
what this run showed. Why the system is built that way still goes below all
the commands.

## What to leave out

**If an agent holding this file, or a search, answers it easily, leave it out.**

A gloss on a single command runs two words to one short sentence, and only
where the command is not self-evident. The sentences framing a step are not
glosses; anything longer than them is an explainer and belongs below.

A README never needs to be the whole story. It needs enough to make sense,
enough for an agent to close the gaps, and a line telling the reader to ask when
still lost. Written for someone with no background in the subject, and not a
paste from an agent.

## Say which context is which

Text is the worst form of communication. Anything that can be read two ways will
be, so the context is stated where it changes rather than left to the reader.

- **One word does one job.** A term carrying several meanings is several silent
  changes of context wearing one label. Name the specific thing instead.
- **Plain word first, formal term in quotes after it**, once per file, so the
  reader can look the formal one up and does not need to: prerequisite, or
  "prereq" ("edge"); rewrite ("re-flow").
- **Every acronym and document code is expanded where it is first raised.** This
  one binds every document, not only a README. Expand it in the prose at first
  use: a glossary table alone does not discharge it, because a reader arriving
  mid-document never sees the top. Where a file carries many codes, write both,
  and say in the table that the prose expands them too.
- **Where one short form carries two meanings in the same file, spell the rarer
  one out in full every time.** A table entry saying which meaning is intended
  is not enough; the collision is met at the point of use.

## Why this needs a rule

A README can read as authoritative and be unusable, and the author cannot tell.
The Agent reads all of it happily, having no task to lose track of. The reader
following it has one.

An unexpanded acronym is worse than jargon, because it reads as a citation. The
Agent has just read the source and the reader has not, so a code that is
transparent while drafting is opaque a week later to everyone including the
Agent that wrote it. The cost is asymmetric: expanding is a few words, and
omitting it costs the reader the document.

The collision is the half that survives review. One reference file used a
two-letter short form for a numbered principle throughout, and for intellectual
property in a single paragraph quoted from another source. Both were correct,
neither was signposted, and nothing in the file could reveal the switch.
