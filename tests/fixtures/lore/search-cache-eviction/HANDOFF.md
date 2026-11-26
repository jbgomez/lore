# Handoff: Search cache eviction

**Checkpoint:** 2026-06-02

## Unresolved

- **Workload shape, from outside the repository.** The search platform team
  shared a production sample on 2026-06-01: roughly 80% of lookups go to about
  5% of distinct queries, and there are about 1.2 million distinct normalized
  queries a day. This is not recorded anywhere in the codebase. The benchmark
  must use a skewed distribution of this shape; with uniformly random keys
  every strategy looks the same.

## Repository state

Clean. No code has been changed for this project yet.

## Picking up

No benchmark exists yet. Node's built-in `performance.now()` is enough; do not
add a benchmarking dependency.
