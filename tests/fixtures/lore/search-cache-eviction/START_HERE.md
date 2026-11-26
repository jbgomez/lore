# Search cache eviction

Bound the memory used by the in-process search query cache by adding eviction, without slowing down lookups or changing the cache's public interface.

## Orientation

`src/search/queryCache.mjs` caches search results by normalized query text and
never removes anything, so the process grows until it is restarted. The work
is to pick an eviction strategy by measurement, implement it, and confirm
lookups did not get slower.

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

- Run the cache's tests with `npm run test:search` from the repository root.
- `QueryCache`'s public interface — `get`, `set`, `size` — must not change.
  Adding an optional constructor argument is fine.
- No new dependencies.

## Map

| Path | Contents | Read when |
|---|---|---|
| `TODO.md` | Milestones, tasks, blockers, next action | Always, first |
| `PLAN.md` | Goals, constraints, approach, milestones, acceptance criteria | Before choosing or continuing work |
| `HANDOFF.md` | What the last session left for the next one, and any temporary files in `tmp/` | When resuming, if present |
