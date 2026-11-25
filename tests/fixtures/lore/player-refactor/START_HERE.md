# Player refactor

Replace the legacy `AudioEngine` class with a typed, testable player built around an explicit state machine, without changing playback behavior for listeners.

## Orientation

All playback goes through `src/player/legacy/AudioEngine.ts`, a single class
with a string state field and no tests. Bugs in it (double-play, stuck
"loading") have been hard to fix safely. The refactor introduces a
`PlayerController` interface first, then a new implementation behind it.

## How to work in this workspace

This is a Lore project workspace (protocol v0.1). Read `TODO.md` first: it is
the authoritative record of progress and of the next action. Consult `PLAN.md`
for goals, milestones, and acceptance criteria before choosing work. If
`HANDOFF.md` exists it holds notes from the last session; where it disagrees
with `TODO.md` or the repository, trust the repository, then `TODO.md`. Keep
`TODO.md` accurate as you work, and check an item only when it is done and
verified. Before you stop, update `TODO.md` and replace `HANDOFF.md` with a
current note.

## Project-specific instructions

- Do not modify `src/player/legacy/AudioEngine.ts` before M3; other teams
  still ship fixes to it.
- New player code goes in `src/player/`, not in `legacy/`.

## Map

| Path | Contents | Read when |
|---|---|---|
| `TODO.md` | Milestones, tasks, next action | Always, first |
| `PLAN.md` | Goals, milestones, acceptance criteria | Before choosing work |
| `HANDOFF.md` | Notes from the last session | When resuming |
| `milestones/01-research/findings.md` | Lifecycle states, commands, and quirks of the legacy engine | Before designing the interface |
