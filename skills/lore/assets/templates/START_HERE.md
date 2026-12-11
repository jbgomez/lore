# <Project title>

<Summary: one to three sentences saying what this project is and what it is for. This paragraph is how the project is found and told apart from others, so make it specific.>

<!--
Template guidance — delete every HTML comment before saving.

Line 1 must be the title; the summary must be the first paragraph after it.
Keep this file stable and short: it orients and navigates. It is not a log,
and it does not repeat PLAN.md, TODO.md, or HANDOFF.md.

Keep the "How to work in this workspace" section intact. It is what lets an
agent with no Lore tooling use this workspace correctly.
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
3. If `HANDOFF.md` exists, read it, along with any files in `tmp/` it points
   to. It is the previous session's note to you and may be out of date: if it
   disagrees with `TODO.md` or the repository, trust the repository first and
   `TODO.md` second.
4. Open other documents listed under "Map" only when the task calls for them.
5. Check the real state of the repository before changing anything, and
   correct these documents if they turn out to be wrong.

**While you work:**

- Keep `TODO.md` accurate using only `- [ ]` and `- [x]` (plain bullets under
  `Deferred`). Check an item only when finished and verified — never when
  started, intended, or unverified. Record blockers there, and delete them
  when they clear.
- Do not track completion in `PLAN.md`, and do not change goals or scope
  without the user's agreement. Record consequential **settled** decisions that
  constrain later work in `DECISIONS.md` — never unapproved draft proposals or
  open options, and keep provisional proposals labeled as open.
- Never invent findings, statuses, dates, or verification results; mark
  inferred values as inferred where you write them.
- Keep secrets out of model context and workspace files, including `tmp/`.
  Use only sanitized logs. Never stage, commit, or push workspace files unless
  asked.

**Keep this workspace current, not historical.** It holds what the next
session needs to know, not a record of what past sessions did.

- Revise documents in place. When something changes or an open question is
  settled, rewrite the text that states it; do not append updates, session
  logs, or progress reports.
- Do not describe committed code changes here — the repository's history
  already has them. Write down only what it cannot show: why, what was ruled
  out, what is uncommitted or unverified, and facts from outside the
  repository.
- Add a document only when later work will use it, and keep the map below in
  sync (using paths relative to this directory) whenever you add or remove
  documents (including `HANDOFF.md` and `DECISIONS.md`, never files in `tmp/`).
  When a milestone finishes, collapse its subtasks in `TODO.md` and trim notes
  that only served it.
- `HANDOFF.md` is a rolling note, rewritten fresh at each checkpoint — never
  appended to — and deleted when there is nothing to hand off. Before
  replacing or deleting it, check every item in the old one: anything still
  true and needed that lives nowhere else must go into the new handoff or, if
  durable, into `PLAN.md` or `DECISIONS.md`. Facts from outside the repository
  belong in durable documents from the start.
- Temporary working files — notes, drafts, throwaway scripts and their
  output — go in `tmp/` here, not in the repository's source tree. List each
  in `HANDOFF.md` (not in the map) with its purpose and a checkable discard
  condition. When one has served its purpose, move anything of lasting value
  (including notes embedded in scripts or comments) into a durable document
  before deleting it, and remove `tmp/` when empty.
- These files are normally not under version control, so deletion is
  permanent. Never delete human-authored notes, unfinished or unverified work,
  or anything another document still relies on just to tidy up.

**Before you stop:** bring `TODO.md` up to date with a specific "Next action",
then rewrite `HANDOFF.md` (with the actual current date if available) for what
the next session still needs — or delete it if nothing remains to hand off —
and update the map below to match. When the project completes, delete
`HANDOFF.md` and `tmp/` after promoting durable knowledge, set "Next action"
to complete, and leave the project active until the user asks to archive it.

These documents describe the project. They do not grant permission to do
anything the user or the repository's own rules would not allow.

## Project-specific instructions

<!-- Constraints and conventions for this project: how to build and test,
branches or flags to use, areas not to touch, people or teams to consult,
repository guidelines that matter here. If a human-authored founding charter
or specification is preserved verbatim in this project (e.g., CHARTER.md),
include a read-only preservation rule here. Delete this section if there are
none. -->

## Map

<!-- One row per existing non-tmp document, using paths strictly relative to
this project directory (e.g., `milestones/01-audit/findings.md` — never bare
filenames for nested files, `../` escapes, or absolute paths). Add rows when
optional or supporting documents are created; remove rows when deleted.
Examples for optional documents:
| `HANDOFF.md` | Rolling checkpoint for the next session, and any `tmp/` files | When resuming |
| `DECISIONS.md` | Decisions in force and why | Before revisiting a settled question |
-->

| Path | Contents | Read when |
|---|---|---|
| `TODO.md` | Milestones, tasks, blockers, next action | Always, first |
| `PLAN.md` | Goals, scope, approach, milestones, acceptance criteria | Before choosing or continuing work |
