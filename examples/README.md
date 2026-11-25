# Examples

These are illustrative Lore project workspaces. They are fictitious: the
application, teams, numbers, and dates they describe do not exist. In real use
a workspace like this lives at `.lore/<project>/` in your own repository and
is normally not committed.

## `router-migration/`

A migration of a web app from React Router v5 to v7, caught partway through
its third milestone. It shows:

- a `START_HERE.md` with the discovery header, working instructions,
  project-specific rules, and a map of the other documents;
- a `PLAN.md` with labeled milestones and acceptance criteria and no
  completion tracking;
- a `TODO.md` with finished and unfinished milestones, one blocker, and a next
  action that is not the blocked item;
- a `HANDOFF.md` describing half-finished, uncommitted work, what was
  verified, and what was not;
- a `DECISIONS.md` with three decisions and the alternatives they beat;
- supporting documents that emerged from the work, under `milestones/`.

To see what resuming feels like, read the files in the order an agent would:
`START_HERE.md`, `TODO.md`, the M3 section of `PLAN.md`, then `HANDOFF.md`.
