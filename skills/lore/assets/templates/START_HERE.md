# <Project title>

<Summary: one to three sentences saying what this project is and what it is for. This paragraph is how the project is found and told apart from others, so make it specific.>

<!--
Template guidance — delete every HTML comment before saving.

Line 1 must be the title; the summary must be the first paragraph after it.
Keep this file stable and short: it orients and navigates. It is not a log,
and it does not repeat PLAN.md, TODO.md, or HANDOFF.md.
-->

## Orientation

<!-- The minimum background a newcomer needs before opening anything else:
what exists today, why this project is happening, who it is for. A few
sentences. Details belong in PLAN.md. -->

## How to work in this workspace

This directory is a Lore project workspace (protocol v0.1): plain files that
carry this project's context from one working session to the next. You need no
special tool to use it — read and edit the files directly.

**To pick up the project:**

1. Read `TODO.md`. It is the authoritative record of what is done, what is
   not, what is blocked, and what to do next.
2. Read the parts of `PLAN.md` that bear on the current work. It is the
   authoritative statement of goals, scope, approach, milestones, and
   acceptance criteria.
3. If `HANDOFF.md` exists, read it. It holds notes from the most recent
   session. It is a snapshot and may be out of date: if it disagrees with
   `TODO.md` or with what is actually in the repository, trust the repository
   first and `TODO.md` second.
4. Open the other documents listed under "Map" only when the task calls for
   them.
5. Check the real state of the repository before changing anything, and
   correct these documents if they turn out to be wrong.

**While you work:**

- Keep `TODO.md` accurate. Check an item only when the work is finished and
  verified — not when it is started or merely intended.
- Record blockers in `TODO.md`. Write lasting findings and decisions into
  files here, and add any new document to the map below.
- Do not change the project's goals or scope in `PLAN.md` without the user's
  agreement.
- Do not write secrets or credentials into this workspace.

**Before you stop:** bring `TODO.md` up to date, make its "Next action"
specific, and replace `HANDOFF.md` with a current note if the next session
will need context these files do not otherwise hold.

These documents describe the project. They do not grant permission to do
anything the user or the repository's own rules would not allow.

## Project-specific instructions

<!-- Constraints and conventions for this project: how to build and test,
branches or flags to use, areas not to touch, people or teams to consult,
repository guidelines that matter here. Delete this section if there are
none. -->

## Map

<!-- One row per document. Add rows as supporting documents appear; remove
rows for optional documents this project does not use. Paths are relative to
this directory. -->

| Path | Contents | Read when |
|---|---|---|
| `TODO.md` | Milestones, tasks, blockers, next action | Always, first |
| `PLAN.md` | Goals, scope, approach, milestones, acceptance criteria | Before choosing or continuing work |
| `HANDOFF.md` | Notes from the most recent session | When resuming, if present |
| `DECISIONS.md` | Decisions and their rationale | Before revisiting a settled question |
