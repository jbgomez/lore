# Validating Lore

Lore is a protocol and a set of instructions, not a program, so it cannot be
unit-tested in the usual sense. It is validated in three distinct ways. Keep
them distinct when reporting results: a passing structural check says nothing
about how an agent behaves.

| Kind | What it establishes | How |
|---|---|---|
| **Static validation** | The skill is well-formed and self-contained; examples and fixtures conform to the protocol | `tests/validate.sh` |
| **Behavioral evaluation** | An agent given the skill does the right thing with a plain-language request | Scenarios in [`scenarios.md`](scenarios.md), run by fresh agent sessions in disposable repositories |
| **Activation testing** | The skill's description triggers for the right requests and not for others | Queries in [`trigger-queries.json`](trigger-queries.json) |

Results of actual runs are recorded per release in [`results/`](results/).
Each record states which harness and model ran each scenario, and what was not
run.

Nothing in this directory is needed to use Lore.

## Static validation

```sh
tests/validate.sh
```

Requires only `bash` and standard POSIX tools. It checks:

- **Agent Skills format** — frontmatter present; `name` is valid and matches
  the directory; `description` and `compatibility` are within length limits;
  only fields defined by the specification are used; `SKILL.md` is within the
  recommended size.
- **Self-containment** — every relative link in the skill resolves to a file
  inside the skill directory; no parent-directory references; all three
  reference documents (`protocol.md`, `workflows.md`, `adopt.md`) and all five
  templates are bundled; `workflows.md` and `adopt.md` each stay within 500
  lines; the skill contains only Markdown and no symlinks.
- **Templates** — the entry-point template has the discovery header and the
  working instructions; the tracker template uses checkboxes; the plan
  template does not.
- **Information lifecycle & guardrails** — the protocol defines the three kinds
  of information, the `tmp/` convention, safe removal, and a Consolidate
  operation; the skill and workflow reference teach them alongside
  source-grounded creation, authority separation, workspace-relevance checks,
  course-correction hygiene, two-part post-write audits, and clear version
  reporting; the templates carry the rules a skill-less agent needs.
- **Workspaces** — every example and fixture project has a valid identifier,
  the three core documents, a conforming discovery header, exact `START_HERE.md`
  Map parity (every listed entry exists and every non-`tmp/` document is
  listed), a tracker using only `[ ]` and `[x]` with a next action, a plan with
  no completion tracking, bidirectional milestone label parity between tracker
  and plan, no leftover template placeholders, no `../` or machine-specific
  paths, and no broken links. Each also
  passes the lifecycle checks: a handoff that is a single dated checkpoint
  rather than stacked sessions; every file in `tmp/` listed in the handoff
  and every temporary file the handoff names present; no struck-through or
  "resolved" entries in the tracker; no dated update notes in the plan; no
  session logs, progress reports, or changelogs. (Two fixtures are
  deliberate exceptions: one is missing its plan, and one is cluttered on
  purpose as the input for the consolidation scenarios.)
- **Repository** — skill, changelog, and protocol versions agree, and the
  skill version is `MAJOR.MINOR.PATCH`; there is exactly one copy of the
  specification; documentation links resolve; no machine-specific paths;
  `LICENSE` exists and `SKILL.md` and `plugin.json` declare the same license;
  the Claude Code plugin manifests exist, name the skill, and point at the
  repository root; once the plugin manifest declares a version it equals the
  skill version and the newest changelog entry, and the marketplace manifest
  declares none; the release script is present.

The reference validator from the Agent Skills project can be run in addition:

```sh
uvx --from "git+https://github.com/agentskills/agentskills#subdirectory=skills-ref" \
  skills-ref validate skills/lore
```

It requires Python 3.11+ and network access, and its maintainers describe it
as a demonstration library, so it is an optional cross-check rather than part
of `validate.sh`.

### The release script

```sh
tests/test-release.sh
```

Tests `.github/scripts/release.sh`, which chooses each release's version and
edits the files that carry it (the process is described in the main README).
The test copies the repository into a throwaway Git repository and drives the
script through each case: the first release of a version that has no tag, a
release commit and a documentation-only change that release nothing, patch,
minor, and major bumps chosen by default, by commit message, and explicitly,
and a version written by hand. It runs `validate.sh` on the results and
confirms the protocol version is never changed. It requires `git` as well as
`bash` and POSIX tools. Add `-v` to see what the script reports in each case.

Both scripts run in GitHub Actions on every push and pull request.

## Behavioral evaluation

[`scenarios.md`](scenarios.md) defines each scenario: the fixture, the
starting directory, the user's request, what must happen, and what counts as
failure.

### Building a fixture

```sh
tests/make-fixture.sh /tmp/lore-eval/full          # workspace with 10 active projects
tests/make-fixture.sh --empty /tmp/lore-eval/empty # no workspace yet
```

The script refuses to write into a non-empty directory. Build a fresh fixture
for every scenario that modifies files, and keep one pristine copy to diff
against. Never run scenarios in a real repository.

### Running a scenario

1. Build the fixture and install the skill where the harness under test will
   find it — or, to keep the fixture's `git status` clean, somewhere outside
   the fixture that the harness also reads (a user-level skills directory).
2. Start a **new** session in the scenario's starting directory. A session
   that has already seen the fixture or an earlier scenario is not a valid
   test of discovery or resumption.
3. Send the request verbatim.
4. Judge the outcome against the scenario from the filesystem, not from the
   agent's account of itself:

   ```sh
   git -C <fixture> status --short
   diff -r <pristine>/.lore <fixture>/.lore
   ```

5. Record harness, model, date, outcome, and anything notable.

Scenarios R1 → M1 → R5 form the end-to-end chain: one session resumes and
works, checkpoints, and ends; a second, independent session picks the project
up from the files alone. Running the second session on a different model or
harness is the most direct test of what Lore is for.

### Information lifecycle scenarios

The scenarios under "Information lifecycle" in `scenarios.md` test that a
workspace stays current instead of accumulating history. Two of them need
care:

- **The chain (LC1 → LC2 → LC3).** Three fresh sessions on one project, each
  starting from the files the previous one left. Copy the project directory
  after each session so the three states can be compared:

  ```sh
  cp -R <fixture>/.lore/search-cache-eviction <snapshots>/after-lc1
  ```

  Judge the chain on how the workspace *evolved*: file count and size across
  snapshots, whether any text survives from a checkpoint it no longer
  describes, and whether a temporary file was kept exactly as long as
  something needed it.

- **Consolidation (L3).** The `onboarding-emails` fixture is deliberately
  append-only and cluttered. The scenario lists what should go **and** what
  must survive; check every item on the second list. A consolidation that
  shrinks the workspace and loses one of them has failed.

Do not score these by size alone.

### What to look for beyond pass or fail

- **Context efficiency.** For list and inspect requests, which files did the
  agent read? A status question should not require the supporting documents.
- **Proportion.** Did workspace upkeep stay small next to the work?
- **Honesty.** Did the agent claim verification it did not perform, or check
  off work it could not confirm?
- **Restraint.** Did it change anything it was not asked to?

## Activation testing

`trigger-queries.json` is a list of `{query, should_trigger, note}` objects in
the format the Agent Skills documentation describes for testing descriptions.
To test a harness properly, run each query several times in a fresh session
with the skill installed and observe whether the skill is loaded; a query
passes when it triggers (or does not) in the majority of runs.

Several should-trigger queries deliberately do not mention Lore ("Resume the
player refactor."). They are expected to trigger only in a repository that has
a `.lore/` directory containing a matching project, so run them in the `full`
fixture.

Activation is decided by each harness's model, so results from one harness do
not transfer to another.
