# Handoff: Checkout performance

**Checkpoint:** 2026-02-03

## This session

Profiled checkout and confirmed price lookups dominate. Sketched the cache
design but did not write it.

## In flight

Nothing is implemented yet. `src/checkout/priceCache.ts` does not exist.

## Picking up

Implement the price cache in `src/checkout/priceCache.ts` with a 60-second
time-to-live, then add a unit test for expiry.
