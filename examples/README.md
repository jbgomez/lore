# Examples

These are illustrative Lore project workspaces. They are fictitious: the
application, teams, numbers, and dates they describe do not exist. In real use
a workspace like this lives at `.lore/<project>/` in your own repository and
is normally not committed.

## `router-migration/`

A migration of a web app from React Router v5 to v7, caught partway through
its third milestone. It shows:

- a `START_HERE.md` with the discovery header, working instructions —
  including the rules for keeping the workspace current — project-specific
  rules, and a map of the other documents;
- a `PLAN.md` with labeled milestones and acceptance criteria, no completion
  tracking, and no change history;
- a `TODO.md` in which two finished milestones have been collapsed to a line
  each (one with a short note about an outcome that still matters), with one
  blocker and a next action that is not the blocked item;
- a `HANDOFF.md` that says only what the next session cannot find elsewhere:
  half-finished uncommitted work, an unconfirmed hypothesis, verification
  still outstanding — and no summary of what was accomplished;
- a temporary file in `tmp/`, listed in the handoff with its purpose and a
  checkable condition for discarding it;
- a `DECISIONS.md` with three terse decisions that still constrain the work;
- supporting documents under `milestones/` that have been trimmed as the
  project moved on: the M1 findings keep only what later milestones depend
  on.

To see what resuming feels like, read the files in the order an agent would:
`START_HERE.md`, `TODO.md`, the M3 section of `PLAN.md`, then `HANDOFF.md`.
