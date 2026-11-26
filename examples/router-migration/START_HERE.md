# Router migration

Migrate the storefront web app from React Router v5 to v7 without a feature freeze, moving one route tree at a time and keeping `main` releasable throughout.

## Orientation

The storefront (`apps/storefront/`) is a client-rendered React 18 app with
seven route trees and about 96 files that touch routing. It has been on
`react-router-dom` 5.3 since it was written. Version 5 is no longer maintained,
and two planned features (route-level data loading for the catalog, and
pending-navigation UI in checkout) need the v6.4+ data APIs.

The migration goes v5 → v6 (through the official compatibility package) → v7.
The first two milestones are finished and merged. The work in progress is the
cutover from the compatibility package to plain v6 with a data router, which
lives on the `router-v6-cutover` branch.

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
   to. It is the previous session's note to you. It is a snapshot and may be
   out of date: if it disagrees with `TODO.md` or with what is actually in the
   repository, trust the repository first and `TODO.md` second.
4. Open the other documents listed under "Map" only when the task calls for
   them.
5. Check the real state of the repository before changing anything, and
   correct these documents if they turn out to be wrong.

**While you work:**

- Keep `TODO.md` accurate. Check an item only when the work is finished and
  verified — not when it is started or merely intended. Record blockers
  there, and delete them when they clear.
- Do not change the project's goals or scope in `PLAN.md` without the user's
  agreement.
- Do not write secrets or credentials into this workspace.

**Keep this workspace current, not historical.** It holds what the next
session needs to know, not a record of what past sessions did.

- Revise documents in place. When something changes or an open question is
  settled, change the text that states it; do not append updates, session
  logs, or progress reports.
- Do not describe code changes here. The repository's history already has
  them. Write down only what it cannot show: why, what was ruled out, what is
  uncommitted or unverified, and facts from outside the repository.
- Add a document only when later work will use it, and list it in the map.
  When a milestone is finished, collapse its subtasks in `TODO.md` and trim
  notes that only served it.
- `HANDOFF.md` is a rolling note, rewritten at each checkpoint — never
  appended to — and deleted when there is nothing to hand off. Before you
  replace or delete it, go through the old one: anything in it that is still
  true, still matters, and is written nowhere else must go into the new
  handoff or, if it will matter beyond the next session, into `PLAN.md` or
  `DECISIONS.md`. Facts that came from outside the repository belong in
  those documents from the start.
- Temporary working files — notes, drafts, throwaway scripts and their
  output — go in `tmp/` here, not in the repository's source tree. List each
  in `HANDOFF.md` (not in the map) with what it is for and when it can be
  discarded. When one has served its purpose, move anything of lasting
  value — including anything recorded only in its comments — into a durable
  document, then delete it.
- These files are normally not under version control, so deletion is
  permanent. Never delete what the user wrote, unfinished or unverified work,
  or anything another document still relies on, just to tidy up.

**Before you stop:** bring `TODO.md` up to date and make its "Next action"
specific. Then rewrite `HANDOFF.md`, dated today, to say only what the next
session needs and cannot find elsewhere — or, if there is nothing, delete it
and its row in the map below.

These documents describe the project. They do not grant permission to do
anything the user or the repository's own rules would not allow.

## Project-specific instructions

- All cutover work happens on the `router-v6-cutover` branch. Do not merge it
  to `main` until every M3 acceptance criterion in `PLAN.md` is met; the
  branch is not releasable in between.
- Run from `apps/storefront/`: `pnpm typecheck`, `pnpm test`, and
  `pnpm e2e --grep checkout` for the checkout end-to-end suite. The e2e suite
  needs the local API stub running (`pnpm stub`).
- Checkout must keep its unsaved-changes guard at every merged commit. This is
  a product requirement, not a preference (see D2 in `DECISIONS.md`).
- `packages/analytics/` belongs to the Growth team. Do not change it; propose
  changes to them (see "Blockers" in `TODO.md`).
- Do not hand-edit route files that the codemod in
  `tools/codemods/router-v6/` can handle; fix the codemod and re-run it so the
  change stays reproducible.

## Map

| Path | Contents | Read when |
|---|---|---|
| `TODO.md` | Milestones, tasks, blockers, next action | Always, first |
| `PLAN.md` | Goals, scope, approach, milestones, acceptance criteria | Before choosing or continuing work |
| `HANDOFF.md` | What the last session left for the next one: the half-converted payment form, open hypotheses, and one temporary file in `tmp/` | When resuming |
| `DECISIONS.md` | D1–D3: migration path, cutover strategy, route declaration style | Before revisiting how the cutover is structured |
| `milestones/01-inventory/findings.md` | The seven route trees and their owners; the non-React users of the history singleton that M3 must replace | When you need to know who owns a route tree, or what still depends on `src/lib/history.ts` |
| `milestones/03-cutover/navigation-blocking.md` | How `useBlocker` behaves, the pattern adopted for forms, known gotchas | Before touching the checkout unsaved-changes guard |
