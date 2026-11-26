# Lore

**Projects remember. Agents change.**

Lore is a small convention — and an [Agent Skill](https://agentskills.io) that
teaches it — for keeping a long-running project's context in plain files, so
that any AI agent session can pick the project up where the last one stopped.

A project that takes weeks outlives every agent session that works on it.
Sessions end: the context window fills, the day ends, you switch machines, you
try a different model. What each session learned — why this approach, what
already failed, what is half-done, what to do next — usually goes with it.

Lore puts that knowledge where it survives: in a `.lore/` directory in your
repository, as Markdown files that both people and agents can read and edit.
There is no service, no database, no runtime, and no dependency on any
particular agent. The filesystem remembers what the agent does not.

A Lore workspace is a living description of where a project stands, not a
diary of the work done on it. It remembers what the next agent needs to know —
not everything the previous agent did — and it is meant to get more useful as
a project progresses, not merely larger.

> **Status:** an early release of an evolving protocol; the current version is
> the newest entry in [`CHANGELOG.md`](CHANGELOG.md). This repository is
> currently private and unlicensed; see [License](#license).

## Contents

- [What it looks like](#what-it-looks-like)
- [Quick start](#quick-start)
- [How it works](#how-it-works)
- [Installation](#installation)
- [Using Lore](#using-lore)
- [Git and privacy](#git-and-privacy)
- [What Lore is not](#what-lore-is-not)
- [Known limitations](#known-limitations)
- [Repository layout](#repository-layout)
- [Validation](#validation)
- [Releases](#releases)
- [Related work](#related-work)
- [License](#license)

## What it looks like

```text
my-application/
├── .lore/                         private, Git-ignored by default
│   ├── router-migration/          one project
│   │   ├── START_HERE.md          entry point: orientation, instructions, map
│   │   ├── PLAN.md                intent: goals, scope, approach, milestones
│   │   ├── TODO.md                execution state: done, not done, next
│   │   ├── HANDOFF.md             optional: rolling note for the next session
│   │   ├── DECISIONS.md           optional: decisions still in force, and why
│   │   ├── tmp/                   optional: temporary working files
│   │   └── milestones/ …          supporting documents the project still needs
│   ├── checkout-performance/      another, independent project
│   └── archive/                   shelved projects
├── src/
└── package.json
```

Three files are required. Everything else appears only when a project needs
it. A complete, realistic workspace is in
[`examples/router-migration/`](examples/router-migration/).

## Quick start

Install the skill ([Installation](#installation)), open an agent in any
repository, and talk to it.

**1. Create a project.**

```text
Create a Lore project for migrating our app from React Router v5 to v7.
We can't do a feature freeze, and checkout has to keep its
unsaved-changes guard the whole way through.
```

The agent creates `.lore/router-migration/` with a plan, a milestone tracker,
and an entry point, and excludes `.lore/` from Git locally.

**2. Do real work.**

```text
Start on the first milestone.
```

As it works, the agent checks off what is finished and verified, writes
findings into the project directory, and records decisions that involved real
tradeoffs.

**3. Save progress.**

```text
Checkpoint this project before we stop.
```

The tracker is reconciled with what actually happened, and the handoff note
is rewritten to say what is in flight, what is still unverified, and what
state the repository is in. It replaces the previous handoff; it does not add
to it.

**4. End the session.** Close the terminal. Nothing depends on it.

**5. Start a different session** — tomorrow, on another model, in another
agent harness.

**6. Resume.**

```text
Resume the project about migrating our router.
```

The agent finds the project, reads its entry point, tracker, and handoff,
checks them against the repository, tells you where things stand, and carries
on with the next action.

If the skill is not installed in that harness, this works too:

```text
Read .lore/router-migration/START_HERE.md and continue the project.
```

## How it works

Lore has three layers, and only the first is essential.

1. **A filesystem protocol.** Where workspaces live, what the documents are,
   what each one is authoritative for, and how a project moves through its
   life. It is specified in
   [`skills/lore/references/protocol.md`](skills/lore/references/protocol.md),
   which is the single authoritative specification.
2. **An Agent Skill** that teaches agents the protocol:
   [`skills/lore/`](skills/lore/). It is instructions and templates only — no
   scripts, no runtime.
3. **Optional tooling**, which does not exist yet. The protocol is designed so
   that a CLI or other tools could be added later without changing existing
   workspaces.

### The documents

| Document | Authoritative for |
|---|---|
| `START_HERE.md` | Orientation, how to work in the workspace, project-specific instructions, and a map of everything else. Begins with a title and a short summary, which is how projects are found. |
| `PLAN.md` | Intent: goals, non-goals, constraints, approach, milestones, and acceptance criteria. No completion tracking. |
| `TODO.md` | Execution state: milestones and tasks as Markdown checkboxes, blockers, and the next action. A checked box means done *and verified*. |
| `HANDOFF.md` *(optional)* | The rolling checkpoint: what is unfinished, what is unresolved or unverified, what state the repository is in, and which temporary files to consult. Rewritten each time, never appended; deleted when there is nothing to hand off. |
| `DECISIONS.md` *(optional)* | The decisions still in force whose reasons cannot be read off the code. Terse; superseded entries are rewritten or removed. |
| `tmp/` *(optional)* | Temporary working files, each listed in `HANDOFF.md` with its purpose and when to discard it. |

Each concern has one home, so documents do not drift apart. When they disagree
with reality anyway, the rule is: trust the repository first, `TODO.md` second,
`HANDOFF.md` third — and fix the documents.

### What a workspace keeps, and what it does not

Left alone, agents append: a progress report after each task, a summary after
each session, every finished subtask kept forever. A workspace maintained that
way gets worse as it grows, because the next reader has to dig through what
used to matter. Lore treats this as a design problem, not a cleanup chore.

Everything in a workspace is one of three kinds, each maintained differently:

| Kind | Examples | How it is maintained |
|---|---|---|
| **Current state** | goals, scope, approach, milestones, open tasks, blockers | Revised in place. When something changes, the text changes; the old version is not kept beside it. |
| **Durable knowledge** | decisions that constrain later work, non-obvious discoveries, rejected approaches worth not retrying | Kept while it is still useful, as a concise synthesis; trimmed when it stops mattering. |
| **Temporary context** | work in flight, open hypotheses, debugging notes, intermediate results | Captured when unfinished work needs it, used, then promoted to durable knowledge or deleted. |

Three rules follow:

- **Git is the implementation history.** Agents do not write prose about
  committed changes — no changelogs, lists of files touched, or step-by-step
  accounts. A checked box is the record. What gets written down is what the
  code and its history cannot show: why, what was ruled out, what is
  uncommitted or unverified, and facts from outside the repository.
- **Temporary things are marked as temporary.** Working files go in a
  project's `tmp/` directory and are listed in `HANDOFF.md` with what they are
  for and a checkable condition for discarding them. Whoever inherits them
  decides their fate at the next checkpoint: still needed, worth promoting, or
  done. Nothing becomes permanent just because nobody looked at it again.
- **Cleanup must not lose anything that matters.** Workspaces are normally
  untracked, so deletion is permanent. Agents write a synthesis before
  deleting its source, and do not remove your own notes, unresolved work, or
  anything another document still depends on.

This upkeep happens as part of ordinary work — on resume, at a checkpoint,
when a milestone or the project completes — not as a separate chore, and never
during a read-only question. The aim is relevance and density, not brevity:
a complex project is entitled to detailed documents that get used.

### Design principles

- **The filesystem is the source of truth.** No hidden state.
- **Markdown first.** Files are for people and agents, not parsers.
- **Progressive disclosure.** An agent reads the entry point, then only what
  the task requires.
- **Agent and vendor independence.** Nothing depends on a harness, a model, or
  a session ID.
- **Convention over configuration.** There is no configuration file.
- **Methodology independence.** Lore says where a plan lives, not what kind of
  plan to write. It works for migrations, investigations, refactors, and
  debugging alike.
- **Current, not chronological.** Documents are revised, not appended to. A
  workspace can get smaller as a project progresses.
- **Minimalism.** Upkeep must stay small next to the real work.
- **The workspace belongs to you.** Edit it by hand whenever you like.

## Installation

The skill is the directory [`skills/lore/`](skills/lore/). It is
self-contained: installing it means placing that directory where your agent
looks for skills. It has no runtime dependencies.

The paths and commands below were checked against each tool's documentation in
November 2026. Skill discovery from these locations was also exercised for
real in Codex, OpenCode, and Claude Code, and the Skills CLI was run against
both a local clone and the private repository; ZIP upload and plugin
installation were not tested.
[`tests/results/0.1.0.md`](tests/results/0.1.0.md) says exactly what was
and was not run. Harnesses change; consult their documentation if something
does not match.

### Option 1: the Skills CLI

The open-source [Skills CLI](https://github.com/vercel-labs/skills) installs
skills from Git repositories and local directories into the right location for
many agents. It is a convenience, not a requirement; it needs Node.js 22.20 or
later.

From a private GitHub repository — the same command as for a public one; the
CLI uses the Git authentication you already have (credential helper, then the
GitHub CLI, then SSH):

```sh
npx skills add <owner>/lore
# or, explicitly over SSH:
npx skills add git@github.com:<owner>/lore.git
```

From a local clone:

```sh
npx skills add /path/to/lore
```

Useful options:

| Option | Effect |
|---|---|
| *(none)* | Install into the current project |
| `-g`, `--global` | Install for your user, across all projects |
| `-a`, `--agent <name>` | Target specific agents: `claude-code`, `codex`, `opencode`, … |
| `--copy` | Copy files instead of symlinking to a shared copy |
| `-l`, `--list` | Show what the source contains without installing |
| `-y`, `--yes` | Skip prompts |

For example, a global install for Claude Code and Codex:

```sh
npx skills add <owner>/lore -g -a claude-code -a codex
```

A project install places the skill in `.agents/skills/lore/` (read by Codex
and OpenCode) and `.claude/skills/lore/` (Claude Code), and writes a
`skills-lock.json` file at the project root. Commit those to share the skill
with your team, or exclude them to keep it to yourself.

The CLI collects anonymous usage telemetry unless `DISABLE_TELEMETRY=1` or
`DO_NOT_TRACK=1` is set.

### Option 2: copy the directory

Copy `skills/lore/` to the location for your agent. The directory must keep
the name `lore`.

| Agent | For your user (all projects) | For one repository |
|---|---|---|
| Claude Code | `~/.claude/skills/lore/` | `<repo>/.claude/skills/lore/` |
| Codex | `~/.agents/skills/lore/` | `<repo>/.agents/skills/lore/` |
| OpenCode | `~/.config/opencode/skills/lore/` | `<repo>/.opencode/skills/lore/` |

```sh
# Example: user-wide for Claude Code
mkdir -p ~/.claude/skills
cp -R /path/to/lore/skills/lore ~/.claude/skills/lore
```

Notes:

- OpenCode also reads `.claude/skills/` and `.agents/skills/` (project) and
  `~/.claude/skills/` and `~/.agents/skills/` (user), so one copy in
  `~/.agents/skills/lore/` serves both Codex and OpenCode.
- A symlink to your clone works in place of a copy and makes updating a
  `git pull`.
- A repository-level install adds files to that repository. Commit them to
  share the skill with your team, or exclude them (for example in
  `.git/info/exclude`) to keep it to yourself.
- Other tools that implement the Agent Skills format should work the same way;
  only the three above have been checked.

### Option 3: ZIP upload (Claude apps)

Claude's apps accept custom skills as ZIP files. The archive must contain the
`lore/` folder itself at its root:

```sh
cd /path/to/lore/skills
zip -r lore.zip lore
```

Upload it in Claude under **Customize → Skills → + → Create skill → Upload a
skill**, then enable it. Skills require code execution to be enabled in your
settings.

Three things to understand before you do:

- **Uploading sends the skill's files to Anthropic.** That is true even though
  this repository is private. The skill contains no project data — only
  Lore's instructions and templates — but it is a decision to make knowingly.
- **Installing the skill does not give Claude access to your files.** Lore
  works on files in your repository. In a hosted chat there is no repository
  to work on. Lore is useful there only in a mode that can read and write a
  local folder you have explicitly connected — for example Cowork through the
  Claude Desktop app.
- **This path has not been tested.** Claude's help center describes a
  200-character limit for a custom skill's description; the open standard
  allows 1,024, and Lore's description is longer than 200. If the upload is
  rejected for that reason, shorten the `description` in your copy of
  `SKILL.md` to, for example: *"Manage Lore projects: persistent project
  workspaces in a repo's .lore/ directory. Use to create, list, resume,
  checkpoint, or archive a long-running project across agent sessions."*

### Option 4: as a Claude Code plugin

The repository is also a Claude Code plugin, and its own plugin marketplace:
the manifests are in [`.claude-plugin/`](.claude-plugin/), and the plugin's
one component is the skill in `skills/lore/`. Nothing about the skill changes.

```sh
claude plugin marketplace add <owner>/lore
claude plugin install lore@lore-marketplace
```

For a private repository, Claude Code clones with the Git credentials already
on the machine (a credential helper such as the GitHub CLI's, or an SSH key)
and does not prompt. To try the plugin from a local clone without installing
it, start a session with `claude --plugin-dir /path/to/lore`.

Installed this way the skill is namespaced: its explicit invocation is
`/lore:lore`. It still activates on its own from a plain-language request.

An installed copy stays on the version it was installed at until it is
updated: `claude plugin update lore@lore-marketplace`. Background updates are
off by default for a marketplace like this one and can be turned on for it
under `/plugin`, **Marketplaces**. See [Releases](#releases) for how versions
are made.

The manifests are checked for consistency by `tests/validate.sh`. Installing
through this route has **not** been tested; the commands are from Claude
Code's documentation.

### Invoking the skill

Agents that support skills activate them automatically when a request matches
the skill's description, so asking in plain language is normally enough. Each
harness also has its own way to invoke a skill explicitly:

| Agent | Explicit invocation |
|---|---|
| Claude Code | `/lore` (`/lore:lore` when installed as a plugin) |
| Codex | type `$` and pick `lore`, or use `/skills` |
| OpenCode | `@lore` |

Automatic activation is a judgment made by the model and is not identical
across harnesses. If a request does not trigger the skill, invoke it
explicitly or mention Lore by name.

### Without the skill

No installation is needed to *use* an existing workspace. Tell any capable
coding agent:

```text
Read .lore/<project>/START_HERE.md and continue the project.
```

Every `START_HERE.md` carries its own working instructions. The skill makes
Lore convenient; the protocol does not depend on it.

## Using Lore

You talk to the agent normally. You should never need a project's exact
identifier, its path, or any knowledge of its internal layout.

| You say | What happens |
|---|---|
| "Create a Lore project for what we've been discussing." | A project is created from the conversation so far: plan, tracker, entry point. Nothing is implemented unless you ask. |
| "What Lore projects do I have?" | Active projects in this repository, with a summary and status for each. |
| "Where did we leave off with authentication?" | A report on that project's state. Nothing is changed and no work is started. |
| "What's blocking the CDN migration?" | The recorded blockers and what would clear them. |
| "Resume the player refactor." | The agent recovers context, reconciles it with the repository, orients you briefly, and continues with the next action. |
| "Checkpoint this project before we stop." | The tracker is brought up to date and a handoff is written. |
| "Review this Lore project and consolidate stale or redundant context." | Duplicates are merged, superseded text rewritten, finished work collapsed, spent temporary files removed — without changing scope or losing anything still needed. The agent reports what it removed and what it kept. |
| "Archive the completed migration." | The project directory moves to `.lore/archive/`, intact. |
| "Restore the archived router migration." | It moves back. |

### Finding projects

The agent resolves a loose description in stages: directory names first, then
every project's title and summary, then — for a description like "the
completed migration" — the trackers of the candidates, and deeper only if
needed. If one project is
clearly meant, it proceeds. If several are plausible, it shows you the
candidates and asks. If none matches, it says so; it will not create a project
because you asked to resume one. Archived projects are left out unless you ask
about them.

Discovery is confined to the current repository's `.lore/` directory. A
globally installed skill does not scan your filesystem.

### Inspecting versus resuming

"Where did we leave off?" gets a status report. "Resume" gets a short
orientation and then the work. Lore never treats a status question as
permission to start changing things, and creating a project is not permission
to implement it.

### Adopting existing project material

If you already keep a project somewhere — a plan and a task list in a docs
folder, a working directory kept under some convention of its own, a folder of
notes that many people have added to over months — you do not have to start
over, and you do not have to explain to the agent what a Lore project is.
Point at it:

```text
Convert this project folder into a Lore project: docs/wip/billing-export
```

```text
Migrate my notes for the API redesign in ~/notes/api-redesign into Lore here.
```

Any location works, and any shape. Adopting means converting, not wrapping:

- **The result is a real Lore project.** The agent reads everything, then
  rebuilds it: current intent in the plan, state in the tracker under Lore's
  meaning of "done", decisions still in force, work in flight in a handoff,
  and the supporting material later work still depends on.
- **What a Lore workspace would not hold is left behind:** work logs, status
  reports, history, superseded plans, duplicates.
- **The old folder's own conventions are dropped,** not accommodated — its
  status markers, tracking scheme, naming, sign-off or validation rules.
  Instructions about the project itself (commands, constraints, things not to
  touch) are kept.
- **Nothing the project still needs is lost.** Outstanding work, open
  questions, decisions and their reasons, and facts that exist in only one
  place are carried over. Gaps and contradictions are raised with you, not
  papered over.
- **Your original is not touched.** The project is built in `.lore/`, and the
  old folder stays exactly as it was until you say to remove it. Conversion
  leaves material behind on purpose, so the original is your way back.
- It happens only when you ask, and only for the path you name. The agent
  does not search for things to adopt.

## Git and privacy

Lore workspaces are private by default.

When the agent creates `.lore/` in a Git repository, it adds `.lore/` to that
repository's local exclude file (`info/exclude`, located through Git so that
worktrees and submodules are handled correctly). No tracked file changes, and
nothing about Lore appears in your commits. If `.lore/` is already ignored it
adds nothing; if files under `.lore/` are already tracked, it leaves tracking
alone and tells you.

You can choose otherwise. Adding `.lore/` to the tracked `.gitignore` makes the
convention explicit for a team; committing `.lore/` shares the workspaces
themselves. Either way, the agent does not stage, commit, or push workspace
files unless you ask.

Understand the tradeoff:

- **Ignored means not backed up.** A private workspace is not pushed, not
  cloned, and not present in a new worktree. If it matters, back it up.
- **Ignored does not mean secret.** These are plain text files on disk.
  Secrets do not belong in them, and the skill instructs agents not to write
  any.

Lore has no telemetry, no synchronization, and no network access of its own.

## What Lore is not

- Not a task manager or issue tracker. `TODO.md` tracks one project's
  milestones, not your team's backlog.
- Not a knowledge base, a codebase index, or a vector store.
- Not an agent orchestrator. It does not launch, schedule, or coordinate
  agents.
- Not a conversation-history or memory system. It stores conclusions, not
  transcripts.
- Not a changelog or an activity log. Git already records what was
  implemented; Lore records what Git cannot.
- Not a development methodology. It does not require specifications, phases,
  or reviews.
- Not a CLI, an application, or a service. Version 0.1 is a protocol and a
  skill.

## Known limitations

- **One writer at a time.** Agents can work on a project in sequence. Two
  sessions writing to the same project simultaneously are not coordinated and
  can overwrite each other.
- **Persistence is not automatic.** State is saved when the agent writes it.
  The skill instructs agents to checkpoint at meaningful boundaries, but
  without harness-specific lifecycle hooks nothing can guarantee a save when a
  session is cut off abruptly.
- **Quality depends on the agent.** Lore is instructions. A capable agent
  follows them well; nothing enforces them. The safeguard is reconciliation
  against the repository on resume.
- **Deletion is permanent.** A private workspace is not in version control,
  so what an agent removes while keeping it current cannot be recovered. The
  skill's removal rules are conservative for that reason, but they are rules,
  not a safety net. Back up a workspace you could not afford to lose.
- **Workspaces do not travel.** Each clone and each Git worktree has its own
  `.lore/`. Nothing synchronizes them.
- **No validation tool for workspaces.** There is no `lore validate` yet.
- **Activation varies by harness.** Whether a plain-language request triggers
  the skill is up to each harness's model.
- **Limited cross-harness testing.** Full workflows have been exercised with
  Claude models; Codex and OpenCode have been exercised only on read-only
  requests. See [Validation](#validation).

## Repository layout

```text
.
├── README.md
├── CHANGELOG.md
├── .claude-plugin/                manifests for installing as a Claude Code plugin
│   ├── plugin.json
│   └── marketplace.json
├── .github/
│   ├── workflows/
│   │   ├── validate.yml           runs the structural checks on every push
│   │   └── release.yml            versions, tags, and records a release
│   └── scripts/
│       └── release.sh             chooses the version and edits the files
├── skills/
│   └── lore/                      the installable skill (self-contained)
│       ├── SKILL.md
│       ├── references/
│       │   ├── protocol.md        the protocol specification
│       │   └── workflows.md       step-by-step procedures and edge cases
│       └── assets/
│           └── templates/         START_HERE, PLAN, TODO, HANDOFF, DECISIONS
├── examples/
│   └── router-migration/          a realistic mid-project workspace
└── tests/
    ├── README.md                  how Lore is validated
    ├── validate.sh                structural checks
    ├── test-release.sh            tests for the release script
    ├── scenarios.md               behavioral evaluation scenarios
    ├── trigger-queries.json       activation test queries
    ├── make-fixture.sh            builds a disposable test repository
    ├── fixtures/                  fixture content
    └── results/                   recorded evaluation runs
```

## Validation

Lore is instructions rather than code, so it is validated in three ways, kept
clearly apart: static structural checks, behavioral scenarios run by fresh
agent sessions against disposable repositories, and an end-to-end
create–work–checkpoint–resume run. [`tests/README.md`](tests/README.md)
explains the approach, and [`tests/results/`](tests/results/) records what was
actually run for each release and what could not be.

```sh
tests/validate.sh
```

The same script runs in GitHub Actions on every push and pull request
([`.github/workflows/validate.yml`](.github/workflows/validate.yml)).

## Releases

A push to `main` that changed anything under `skills/` or `.claude-plugin/`
since the last release tag produces a new version, through
[`.github/workflows/release.yml`](.github/workflows/release.yml). A push that
changed only documentation or tests releases nothing.

- **Choosing the level.** The bump is a patch unless a commit since the last
  release says otherwise with a line of its own in its message:
  `Release: minor` or `Release: major`. The highest level named wins. The
  workflow can also be started by hand from the Actions tab with the level
  chosen there, which overrides the commit messages.
- **What is updated.** `metadata.version` in
  [`skills/lore/SKILL.md`](skills/lore/SKILL.md), `version` in
  [`.claude-plugin/plugin.json`](.claude-plugin/plugin.json), and
  [`CHANGELOG.md`](CHANGELOG.md), which gains a dated section at the top
  listing the subject of every commit since the last release. The workflow
  then runs `tests/validate.sh`, commits the three files as `Release X.Y.Z`,
  tags the commit `vX.Y.Z`, and creates a GitHub Release with that changelog
  section as its notes.
- **Writing a release by hand.** Set the new version in `SKILL.md` and write
  its `CHANGELOG.md` section in the same push. A version that has no tag yet
  is released as it stands instead of being bumped; the first automated
  release, of the version already in the repository, works the same way.
- **The protocol version is separate and manual.** `lore-protocol` in
  `SKILL.md` and the `Protocol version` line in the specification change only
  by hand, together, when the protocol itself changes. A release never
  touches them; its changelog section only notes which protocol version it
  implements.
- **Why the plugin manifest carries the version.** Claude Code decides whether
  an installed plugin is out of date by comparing version strings, and a
  version set in `plugin.json` holds installed copies on it until the string
  changes. Every release therefore changes it. The marketplace manifest sets
  no version of its own, because `plugin.json` would override it.

The decision and the edits are made by
[`.github/scripts/release.sh`](.github/scripts/release.sh), which needs only
bash, git, and POSIX tools and commits nothing, so it can be tried locally:

```sh
.github/scripts/release.sh --dry-run    # what would be released, and why
tests/test-release.sh                   # the script's tests, in a throwaway copy
```

## Related work

Lore is one of several projects exploring file-based continuity for agents.
These informed its design, and may suit you better depending on what you need:
[Planning with Files](https://github.com/OthmanAdi/planning-with-files),
[OpenAI's ExecPlans](https://developers.openai.com/cookbook/articles/codex_exec_plans),
[AgentTasks](https://agenttasks.dev),
[GitHub Spec Kit](https://github.com/github/spec-kit),
[OpenSpec](https://github.com/Fission-AI/OpenSpec), and
[Beads](https://github.com/steveyegge/beads).

Lore's particular bet is that the project workspace — not the task, the spec,
or the plan — is the right primary abstraction, and that it should need
nothing but a filesystem.

## License

No license has been chosen yet. Until one is, this repository is private and
all rights are reserved; it is not licensed for redistribution.
