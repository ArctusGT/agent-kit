# agent-kit

Rules, skills and effort-tracker conventions shared across the Maintainer's
projects. It is consumed as a git submodule at `.agents/`, and each project
picks which entries it wants.

## Adding it to a project

On the workstation, from the project root. Replace `<you>` with the GitHub
account.

    git submodule add git@github.com:<you>/agent-kit.git .agents
    .agents/bin/link.sh --list
    .agents/bin/link.sh --all
    cp .agents/AGENTS.md.template AGENTS.md
    ln -s AGENTS.md CLAUDE.md
    git add .gitmodules .agents AGENTS.md CLAUDE.md .claude docs/agents

`--list` prints every entry and whether the project has it. `--all` links the
generic rules, all skills, all commands and the effort-tracker docs, and wires
every hook; the Ansible rules are left out and asked for by name:

    .agents/bin/link.sh --group ansible

Then edit `AGENTS.md` — the first line imports the shared preferences, the rest
is this project's.

The hooks in `.agents/hooks/` are not symlinked. `link.sh` merges the entry from
each hook's "Wire it up" header into the project's `.claude/settings.json`,
leaving the file's other settings and hooks alone, and skips a hook whose
command is already there. Wiring needs `jq`, which the hooks need anyway.

Some skills, `pentest` and `retro` among them, set `disable-model-invocation`.
They run when typed as a slash command (`/retro`), or when another skill names
their file (`codebase-design`, `domain-modeling`), and an agent asked which
skills it has will not list them. A slash command needs the skill linked; a
call by path needs only the kit.

## Cloning a project that already uses it

    git clone --recurse-submodules git@github.com:<you>/<project>.git
    git -C .agents checkout main

Without `--recurse-submodules` the symlinks dangle and no rule or skill loads.
A clone leaves the submodule on no branch, so `checkout main` is what makes a
later kit change pushable from here.

On an existing clone:

    git submodule update --init .agents
    git -C .agents checkout main

## Where port 22 is blocked

Both `git@github.com:` forms above need outbound SSH on port 22, which campus
egress drops. GitHub answers on 443 as well. Either form below reaches it.

Inline, needing no configuration, which is why a machine that cannot be
configured uses it:

    git clone ssh://git@ssh.github.com:443/OWNER/REPO.git

The `ssh://` scheme is required. `git@ssh.github.com:443/OWNER/REPO.git` looks
equivalent and is not: in that form a colon starts a path, so `443/OWNER/REPO`
is read as a directory name.

A `~/.ssh/config` alias instead, which sets the port and key once and keeps
every remote short:

    Host github-<name>
        HostName ssh.github.com
        Port 443
        User git
        IdentityFile ~/.ssh/github-<name>
        IdentitiesOnly yes

Then `github-<name>:OWNER/REPO.git` is the whole URL, wherever one of the
commands above says `git@github.com:OWNER/REPO.git`.

`IdentitiesOnly yes` earns its place as soon as a second GitHub key exists.
Without it ssh offers every key the agent holds, in the agent's order, and
GitHub authenticates as whichever it recognises first — so a push can land as
the wrong identity and succeed.

Check a key before wiring anything to it:

    ssh -T -p 443 git@ssh.github.com

`Hi USERNAME!` is an account key and reaches every repository that account can
read. `Hi OWNER/REPO!` is a deploy key and reaches exactly one.

## Pulling kit changes into a project

    git -C .agents fetch origin
    git -C .agents merge --ff-only origin/main
    .agents/bin/link.sh --list

`--list` after the update shows anything new the kit gained. Nothing links
itself; a new skill reaches the project only when named.

`git submodule update --remote` fetches the same commits but leaves the
submodule on no branch, and a commit made there afterwards lands on nothing.
The two commands above keep it on `main`, so pushing a kit change from this
project works with no cleanup step.

A skill is live as soon as it is linked. Claude Code picks it up through the
symlink without restarting the session, so there is nothing to reload after
`link.sh`.

## Pushing a kit change from inside a project

Edits made in `.agents/` are edits to this repository.

    cd .agents
    git add <path>
    git commit
    git push
    cd ..
    git add .agents

The last line records the new kit commit in the project. Other projects pick it
up by pulling, above.

## Working on the kit in its own clone

Kit changes are worked in a standalone clone, so none touches a project.

    git clone <origin> ~/Work/agent-kit
    cd ~/Work/agent-kit
    bin/link.sh --all

Run in the kit's own root, `link.sh` treats the kit as its own project: it
makes the gitignored `.agents` symlink to `.` (so the `.agents/...` paths in the
skills resolve), a `CLAUDE.md` importing `AGENTS.md`, and the `.claude/` links
and hooks. Sessions opened there load the kit's own rules and skills.
`.agents/bin/new-worktree` and `.agents/bin/land` work as in any repo with no
kit submodule. Projects take the change in through `sync-kit`.

None of those files is tracked, because a project holds the kit at `.agents`,
where a tracked symlink to `.` would loop `find -L` and a tracked `CLAUDE.md`
or `.claude/` would dangle or load twice.

## Shared or project-specific

A **symlink** under `.claude/` points into the kit and is shared. A **real
file** at the same path is this project's own and `link.sh` leaves it alone —
it reports `local override` and moves on. That is the whole mechanism: to stop
sharing a rule, replace the symlink with a copy.

`git status` distinguishes them, so what is shared is visible without reading
anything.

## Why the entries are linked one at a time

`.claude/skills` stays a real directory holding a mix of symlinks and real
directories. Symlinking the whole of `.claude/skills` at the kit would leave a
project-specific skill nowhere to live.

## Why `.claude/` still exists

Claude Code discovers skills, commands and rules under `.claude/` only. `.agents/`
is where the files live; `.claude/` is how the agent finds them.

`AGENTS.md` at the project root is a real file, because every project extends
it. `CLAUDE.md` beside it is a symlink to it, because Claude Code reads
`CLAUDE.md` and does not read `AGENTS.md` — measured on 2.1.238, where a root
`AGENTS.md` alone loaded nothing at all. The `@` import inside it is followed,
so the kit's preferences arrive through the symlink.

## Two files the linker will not touch

`AGENTS.md` is never linked into `.claude/`. It reaches an agent through the
`@.agents/AGENTS.md` line at the top of the project's own root `AGENTS.md`,
so the kit's preferences arrive by reference rather than by symlink.

`AGENTS.md.template` is a starting point for a project's own `AGENTS.md`, and
is copied rather than linked — a project edits its copy.

Neither appears in `link.sh`'s table, so `--all` skips both. Everything else
the kit holds is listed by `.agents/bin/link.sh --list`, which reads the
directories rather than a list written here.

`docs/agents/triage-labels.md` is written to be overridden: the right-hand
column is per-tracker. Replace the symlink with a real file to change it.

## When something does not load

Three files are in play: the project's root `AGENTS.md`, the `CLAUDE.md` symlink
beside it, and the kit's `.agents/AGENTS.md` that the first one imports. Nothing
loads if the `CLAUDE.md` symlink is missing, and it fails silently.

Check it from the project root. A run that quotes the line under "Make it work"
has the whole chain working:

    claude -p "Quote the line under 'Make it work' from your loaded instructions."

An agent that ignores a rule or cannot see a skill is almost always a dangling
symlink — the submodule is not checked out. `.agents/bin/link.sh --list` and
`ls -l .claude/rules` both show it.

Still stuck: ask the Maintainer rather than guessing at the layout.

## Licence

MIT. See `LICENSE`, which names the two upstream sources this kit adapts.
