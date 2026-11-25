# Plan: Router migration

## Overview

Move `apps/storefront/` from `react-router-dom` 5.3 to `react-router` 7,
incrementally, with no feature freeze and no long-lived divergence from `main`
beyond one short cutover branch.

## Background

The storefront was built on React Router v5 and has never been upgraded. The
v5 line is unmaintained. Two roadmap items depend on APIs that exist only in
v6.4 and later: loader-based data fetching for catalog pages, and
pending-navigation states in checkout.

A direct v5 → v7 jump was ruled out (D1 in `DECISIONS.md`): the app has too
many routing call sites to convert in one change, and several teams ship to it
daily.

## Goals

- The storefront runs on `react-router` 7 with no v5 or compatibility-layer
  code remaining.
- Every existing URL keeps working, including the legacy redirects under
  `/shop/*`.
- Behavior users can see is unchanged, in particular the unsaved-changes guard
  in checkout and scroll restoration on catalog pages.
- `main` stays releasable throughout.

## Non-goals

- Adopting framework mode, server rendering, or file-based routing.
- Converting data fetching to loaders and actions. This project makes that
  possible; doing it is separate work.
- Redesigning the URL structure.

## Requirements and constraints

- React 18.3 and Node 20 are already in place, which satisfies v7's minimums.
- Route trees are owned by different teams (see
  `milestones/01-inventory/findings.md`); each tree's owners review its
  conversion.
- `packages/analytics/` is owned by the Growth team and currently depends on
  the shared `history` object for page-view tracking.
- No release may ship without the checkout unsaved-changes guard.

## Approach

1. **Inventory** every use of routing APIs so the work can be sized and
   ordered by risk.
2. **Run v5 and v6 together** using `react-router-dom-v5-compat`, converting
   one route tree at a time to v6 APIs while everything keeps shipping from
   `main`.
3. **Cut over** to plain `react-router-dom` v6 with a data router
   (`createBrowserRouter`) in a single branch, because replacing `<Prompt>`
   requires `useBlocker`, which only works under a data router (D2).
4. **Enable the v7 future flags** one at a time on v6 and fix what each one
   changes.
5. **Upgrade to v7**, which at that point is mostly a package and import
   change, and remove leftovers.

Mechanical conversions are done with the codemod in
`tools/codemods/router-v6/` so they can be re-run as `main` moves.

## Milestones

### M1: Inventory routing usage

Catalog every routing API in use, group call sites by route tree and owner,
and identify the risky ones.

**Acceptance criteria:**

- Findings written up with counts per API and per route tree.
- Every non-React consumer of the `history` singleton identified.
- Conversion order agreed with the owning teams.

### M2: Convert all route trees to v6 APIs under the compatibility package

Install `react-router-dom-v5-compat`, wrap the app in `CompatRouter`, and
convert each route tree to v6 hooks and components.

**Acceptance criteria:**

- No imports of v5-only APIs (`Switch`, `Redirect`, `useHistory`,
  `useRouteMatch`, `withRouter`) remain outside the compatibility shims,
  except `Prompt` in checkout.
- Unit and end-to-end suites pass on `main`.
- Each tree's conversion reviewed by its owners.

### M3: Cut over to v6 with a data router

Replace the compatibility package with plain `react-router-dom` v6, mount the
app under `createBrowserRouter`, replace `<Prompt>` with `useBlocker`, and
remove the `history` singleton.

**Acceptance criteria:**

- `react-router-dom-v5-compat`, `history`, and `react-router-dom` 5 are gone
  from `apps/storefront/package.json` and the lockfile.
- The checkout unsaved-changes guard works for in-app links, browser back and
  forward, and tab close, covered by end-to-end tests.
- Page-view analytics fire once per navigation, verified against the staging
  analytics debugger.
- `pnpm typecheck`, `pnpm test`, and the full end-to-end suite pass on the
  cutover branch before merge.

### M4: Enable v7 future flags

Turn on each `v7_*` future flag on v6, one per pull request, fixing fallout.

**Acceptance criteria:**

- All v7 future flags enabled with no console warnings from React Router.
- Relative links under splat routes (`/shop/*`, `/help/*`) verified manually
  and by test, since `v7_relativeSplatPath` changes their resolution.

### M5: Upgrade to v7 and clean up

Replace `react-router-dom` with `react-router` 7, update imports, and delete
migration scaffolding.

**Acceptance criteria:**

- `react-router` 7 is the only routing package installed.
- The codemod directory and any temporary shims are removed.
- Full test suites pass; one production release has shipped on v7 with no
  routing regressions reported in the following week.

## Risks and open questions

- **Analytics tracking after the `history` singleton is removed.** Two options
  are on the table; the choice depends on the Growth team. See "Blockers" in
  `TODO.md`.
- **Scroll restoration.** The app has a custom implementation keyed on
  `history.listen`. Whether to replace it with `<ScrollRestoration>` during M3
  or keep it on `router.subscribe` is undecided.
- **Open question:** does any partner embed rely on the hash-based fallback
  URLs handled in `src/routes/legacy.tsx`? Unknown; nobody has confirmed
  either way.
