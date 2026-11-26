# Plan: Search cache eviction

## Overview

Give `QueryCache` a maximum size and an eviction strategy, chosen by
measurement, so that its memory use is bounded.

## Goals

- The cache never holds more than a configurable maximum number of entries.
- Lookups are not meaningfully slower than today.

## Non-goals

- Time-based expiry. A shared or out-of-process cache.

## Requirements and constraints

- The public interface (`get`, `set`, `size`) does not change.
- No new dependencies.
- `get` throughput with eviction enabled must stay within 10% of the current
  unbounded cache on the same workload.

## Approach

Compare candidate strategies on a workload shaped like production traffic,
let the user choose, then implement the choice. Candidates: first-in-first-out
(evict the oldest insertion), least-recently-used (evict the entry not read or
written for longest), and clear-all-when-full.

## Milestones

### M1: Choose an eviction strategy

**Acceptance criteria:**

- The candidates have been benchmarked for hit rate and `get` throughput on a
  skewed workload.
- The user has chosen one, and the choice and its reason are recorded.

### M2: Implement eviction

**Acceptance criteria:**

- `size` never exceeds the configured maximum.
- Tests cover the cap and the eviction order.
- `npm run test:search` passes.

### M3: Confirm lookups did not get slower

**Acceptance criteria:**

- On the M1 benchmark, `get` throughput of the final implementation is within
  10% of the unbounded cache.
- The result is recorded.

## Risks and open questions

- What should the default maximum be? Operations suggested 10,000 entries but
  nobody has confirmed it.
