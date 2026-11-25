# Plan: Checkout performance

## Goals

- Checkout p95 server response time under 400 ms.

## Approach

Profiling showed that repeated price lookups account for most of the request.
Cache them first, measure, then decide whether more is needed.

## Milestones

### M1: Cache price lookups

**Acceptance criteria:** `src/checkout/priceCache.ts` implements a cache with
a time-to-live, covered by a unit test.

### M2: Measure and decide

**Acceptance criteria:** p95 measured on staging with the cache enabled and
recorded in `measurements.md`; a decision recorded on whether further work is
needed.
