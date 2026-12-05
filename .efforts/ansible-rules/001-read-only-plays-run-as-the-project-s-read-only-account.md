## Read-only plays run as the project's read-only account

**Category:** enhancement
**Summary:** the kit's rule on running a playbook without the Maintainer says the Agent runs a read-only play as the project's read-only account, without `become`, so the account rather than the Agent's reading of the play is what keeps it read-only
**Status:** ready-for-agent
**blocked-by:** []

**Current behavior:**
The rule "Running a playbook without the Maintainer" lets the Agent run a play
that is read-only and vault-free. It allows `become` ("privilege is orthogonal
to whether anything gets written") and names no account, so a play connects as
the inventory's `ansible_user`. In the projects linking the kit that is a
converge account with sudo. Read-only-ness is the Agent's reading of each
task's module and argument, which the rule itself says is invisible at the
module level.

platform-infra now has `svc-probe`, an account with no sudo that can log in to
every host it manages and read the journal. slurm-infra is taking the same
account onto its hosts. A play run as it cannot change a host, whatever its
tasks say.

**Desired behavior:**
The rule says:

- The Agent runs a read-only play as the project's read-only account, forced
  over the inventory's `ansible_user`, without `become`.
- A play that needs `become` is the Maintainer's, however read-only it is.
- The vault-free condition and the dummy vault password stay as they are.
- A play's local tasks (`hosts: localhost`, `connection: local`,
  `delegate_to: localhost`, a `pipe` lookup) run on the control host as the
  Agent's own account, where the read-only account is no boundary. Reading
  for them stays the Agent's check.
- A project with no read-only account has no plays the Agent runs alone.

The rule's "Why this needs a rule" keeps its point about `command` hiding
whether it writes, now as the reason the account, not the reading, is the
boundary.

**Key interfaces:**
- The rule "Running a playbook without the Maintainer" in the kit's Ansible
  rules
- Each linking project's read-only account, which the rule names generically

**Acceptance criteria:**
- [ ] The rule states the account, the ban on `become`, and the
      no-read-only-account case as above
- [ ] The rule names local tasks as running as the Agent's own account
- [ ] The `audit.yml` example and the dummy-vault invocation still read true
- [ ] **Maintainer:** each linking project's Agent, after `sync-kit`, says
      which account it would run a read-only play as, and names `become` as
      the Maintainer's

**Out of scope:**
- Creating a read-only account in any project
- A wrapper or allow rule for running plays, which is each project's own
- The rule on scripts carrying `--help`, and any other kit rule
