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
  inside the skill directory; no parent-directory references; both reference
  documents and all five templates are bundled; the skill contains only
  Markdown and no symlinks.
- **Templates** — the entry-point template has the discovery header and the
  working instructions; the tracker template uses checkboxes; the plan
  template does not.
- **Workspaces** — every example and fixture project has a valid identifier,
  the three core documents, a conforming discovery header, a map whose entries
  exist, a tracker using only `[ ]` and `[x]` with a next action, a plan with
  no completion tracking, milestone labels that match between tracker and
  plan, dated handoffs, no leftover template placeholders, and no broken
  links. (One fixture is deliberately missing its plan.)
- **Repository** — skill, changelog, and protocol versions agree; there is
  exactly one copy of the specification; documentation links resolve; no
  machine-specific paths; no license has been applied prematurely.

The reference validator from the Agent Skills project can be run in addition:

```sh
uvx --from "git+https://github.com/agentskills/agentskills#subdirectory=skills-ref" \
  skills-ref validate skills/lore
```

It requires Python 3.11+ and network access, and its maintainers describe it
as a demonstration library, so it is an optional cross-check rather than part
of `validate.sh`.

## Behavioral evaluation

[`scenarios.md`](scenarios.md) defines each scenario: the fixture, the
starting directory, the user's request, what must happen, and what counts as
failure.

### Building a fixture

```sh
tests/make-fixture.sh /tmp/lore-eval/full          # workspace with 8 projects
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
