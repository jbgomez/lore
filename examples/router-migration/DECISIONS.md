# Decisions: Router migration

## D1: Migrate through v6 with the compatibility package, not directly to v7

**Date:** 2026-01-20

**Why:** Routing APIs are used in 96 files across seven route trees owned by
four teams who all merge to `main` daily. Only a route-tree-at-a-time
conversion can be reviewed by its owners and shipped continuously.

**Implications:** More steps, and a period with two router versions installed.

**Rejected:** A direct v5 → v7 jump on a long-lived branch — it would conflict
with feature work for weeks and could only be verified as one unit.

## D2: Move to a data router in the same change that removes v5

**Date:** 2026-02-24

**Why:** Checkout's unsaved-changes guard uses v5's `<Prompt>`. Its v6
replacement, `useBlocker`, only works under a data router, and the
compatibility package keeps the app under v5's `BrowserRouter`. So `<Prompt>`
cannot be replaced incrementally, and v5 cannot be removed while it is in use.
The product owner requires the guard at every release.

**Implications:** M3 is the one milestone that cannot ship incrementally. It
lives on a short-lived branch (`router-v6-cutover`) that must be rebased
often, and analytics and scroll restoration — both hanging off the `history`
singleton — have to be resolved inside it.

**Rejected:** A temporary blocker built on `UNSAFE_NavigationContext` (depends
on router internals; throwaway work). Shipping without the guard for a release
or two (refused by the checkout product owner).

## D3: Keep JSX route declarations through the cutover

**Date:** 2026-03-03

**Why:** Converting to route objects would add a large, purely stylistic diff
to the one branch that most needs to stay small.

**Implications:** Routes are wrapped with `createRoutesFromElements`. The
later loader work will probably want object routes and can convert tree by
tree.
