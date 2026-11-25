# Plan: Player refactor

## Overview

Replace `AudioEngine` with a new player behind a `PlayerController` interface.
Behavior that listeners can observe must not change.

## Goals

- A typed interface that names every lifecycle state and command explicitly.
- A new implementation with unit tests for every state transition.
- The legacy engine deleted.

## Non-goals

- Video support. New playback features of any kind.

## Milestones

### M1: Investigate the existing player architecture

**Acceptance criteria:** lifecycle states, commands, and known quirks written
up in `milestones/01-research/findings.md`.

### M2: Design the replacement architecture

**Acceptance criteria:**

- `src/player/PlayerController.ts` declares a `PlayerController` interface
  that covers every state and every command listed in the M1 findings.
- Migration risks are written up in `milestones/02-design/risks.md`.

### M3: Implement the new player

**Acceptance criteria:** an implementation of `PlayerController` with a unit
test per state transition.

### M4: Integrate and remove the legacy engine

**Acceptance criteria:** all call sites use `PlayerController`;
`src/player/legacy/` is deleted.

## Risks and open questions

- Open question: do any callers depend on `play()` silently doing nothing
  before `load()`? The findings note the behavior but not who relies on it.
