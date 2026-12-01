## A repo turns its forge tickets into proposed slices, and pushes questions back up

**Category:** enhancement
**Summary:** An agent in a repo reads the forge tickets triaged to that repo and proposes slices from them, and raises a slice's Maintainer criterion or open question as a ticket for a human.
**Status:** ready-for-agent
**blocked-by:** []

**Current behavior:**
Tickets on the forge and slices in `.efforts/` do not meet. A ticket triaged to
a repo waits until someone reads it and drafts a slice by hand, and a question a
slice needs answered by a human lives only in the conversation or the slice.

**Desired behavior:**
Tickets are the human side: correspondence from or for a human. Slices are
the agent side: work a repo does with agents and the Maintainer. An agent in a
project reads that project's open forge tickets and, for each that describes
work the repo does, proposes a slice in the project's tracker, naming the
ticket in the slice's `**ticket:**` header. A proposal is a draft and is raised
only on the Maintainer's word. Going the other way, a slice's `**Maintainer:**`
criterion or an open question can be raised as a ticket in the project, labelled
`timesheet` and one `code:` so the human's time on it is logged through timelab,
and the slice names it.

**Key interfaces:**
- The tracker's `**ticket:** <group>/<project>#<n>` header line
- The forge's issues API, read and create
- The `timesheet` and `code:` labels timelab selects by

**Acceptance criteria:**
- [ ] Run in a project with open tickets, the agent drafts one slice per
      ticket describing repo work, each naming its ticket, and commits nothing
- [ ] A ticket that is correspondence rather than repo work is reported, not
      turned into a slice
- [ ] A slice's question raised upward lands as a ticket carrying `timesheet`
      and one `code:`, and the slice names it
- [ ] **Maintainer:** run in one real project, the proposed slices are ones the
      Maintainer would have raised

**Out of scope:**
- Mirroring slices into issues, or issues into slices, continuously
- Triage between repos: the helpdesk's
