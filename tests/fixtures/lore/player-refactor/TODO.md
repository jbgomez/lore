# TODO: Player refactor

## Milestones

- [x] M1: Investigate the existing player architecture
- [ ] M2: Design the replacement architecture
- [ ] M3: Implement the new player
- [ ] M4: Integrate and remove the legacy engine

## Current milestone: M2

- [x] Document the existing playback lifecycle
- [ ] Define the `PlayerController` interface in `src/player/PlayerController.ts`
- [ ] Write up migration risks in `milestones/02-design/risks.md`

## Blockers

None.

## Next action

Define the `PlayerController` interface in `src/player/PlayerController.ts`,
covering every state and command listed in
`milestones/01-research/findings.md`.
