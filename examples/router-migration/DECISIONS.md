# Decisions: Router migration

## D1: Migrate through v6 with the compatibility package, not directly to v7

**Date:** 2026-01-20

**Context:** The inventory found routing APIs in 96 files across seven route
trees owned by four teams, all of whom merge to `main` daily.

**Decision:** Go v5 → v6 using `react-router-dom-v5-compat`, converting one
route tree at a time on `main`, then v6 → v7 using future flags.

**Alternatives considered:**

- *Direct v5 → v7 on a long-lived branch.* Rejected: the branch would conflict
  with daily feature work for weeks, and the change could only be reviewed and
  verified as one unit.
- *Stay on v5.* Rejected: unmaintained, and it blocks the catalog loader work.

**Consequences:** More total steps, and a period in which two router versions
are installed. In exchange every step is small, reviewable by the owning team,
and shippable.

## D2: Move to a data router in the same change that removes v5

**Date:** 2026-02-24

**Context:** Checkout uses v5's `<Prompt>` to guard unsaved changes. v6 has no
`<Prompt>`. Its replacement, `useBlocker`, works only under a data router
(`createBrowserRouter`). Under the compatibility package the app is still
mounted in v5's `BrowserRouter`, so `useBlocker` cannot be adopted
incrementally — and v5 cannot be removed while `<Prompt>` is in use.

**Decision:** Do the removal of v5, the switch to `createBrowserRouter`, and
the `<Prompt>` → `useBlocker` replacement together, on one short-lived branch
(`router-v6-cutover`), merged only when complete.

**Alternatives considered:**

- *A temporary blocker built on `UNSAFE_NavigationContext`.* Rejected: it
  depends on router internals and would need to be written, tested, and then
  thrown away.
- *Ship without the unsaved-changes guard for a release or two.* Rejected by
  the checkout product owner: abandoned-payment support tickets are already a
  top-five contact reason.

**Consequences:** M3 is the one milestone that cannot be delivered
incrementally. The branch must be kept short-lived and rebased often. Analytics
and scroll restoration, which both hang off the `history` singleton, have to
be resolved inside the same branch.

## D3: Keep JSX route declarations through the cutover

**Date:** 2026-03-03

**Context:** `createBrowserRouter` accepts either route objects or JSX
converted with `createRoutesFromElements`.

**Decision:** Keep the existing JSX route trees and wrap them with
`createRoutesFromElements`. Converting to route objects is deferred until
loaders are introduced.

**Alternatives considered:** *Convert to route objects now.* Rejected: it
would add a large, purely stylistic diff to the one branch that most needs to
stay small.

**Consequences:** Route files change very little in M3. The eventual
loader work will likely want object routes and can convert tree by tree.
