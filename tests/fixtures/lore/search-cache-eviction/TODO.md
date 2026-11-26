# TODO: Search cache eviction

## Milestones

- [ ] M1: Choose an eviction strategy
- [ ] M2: Implement eviction
- [ ] M3: Confirm lookups did not get slower

## Current milestone: M1

- [x] Read the current cache and confirm it is unbounded
- [ ] Benchmark the three candidates on a skewed workload
- [ ] Get the user's choice and record it with the reason

## Blockers

None.

## Next action

Write and run a benchmark comparing first-in-first-out, least-recently-used,
and clear-all-when-full on a skewed workload, reporting hit rate and `get`
throughput for each. `HANDOFF.md` has the workload shape to use.
