# Handoff: Player refactor

**Checkpoint:** 2026-04-02

## This session

Finished the M1 investigation and wrote up the findings. Did not start the
interface.

## Discoveries

- `AudioEngine.play()` silently does nothing when called before `load()`.
  At least some callers appear to rely on that. The new interface should make
  the behavior explicit rather than accidental; whether to keep it is an open
  question in `PLAN.md`.
- State changes are announced through `onStateChange` listeners, and there is
  no way to unsubscribe. The new interface should return an unsubscribe
  function.

## Repository state

Clean. No code has been changed for this project yet.

## Picking up

Read `milestones/01-research/findings.md`, then write the interface. Model
state as a string-literal union, as the legacy engine does, so existing
listeners keep working.
