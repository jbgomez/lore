# TODO: Router migration

## Milestones

- [x] M1: Inventory routing usage
- [x] M2: Convert all route trees to v6 APIs under the compatibility package
  - `<Prompt>` in checkout is the one v5 API deliberately left for M3 (D2).
- [ ] M3: Cut over to v6 with a data router
- [ ] M4: Enable v7 future flags
- [ ] M5: Upgrade to v7 and clean up

## Current milestone: M3

All work is on the `router-v6-cutover` branch.

- [x] Re-point imports from `react-router-dom-v5-compat` to `react-router-dom` v6 (codemod)
- [x] Mount the app under `createBrowserRouter` and `RouterProvider`, keeping JSX route declarations (D3)
- [x] Replace `<Prompt>` with `useBlocker` in the checkout address form
- [ ] Replace `<Prompt>` with `useBlocker` in the checkout payment form
- [ ] Add the `beforeunload` guard for tab close and reload in both forms
- [ ] Move page-view analytics off `history.listen`
- [ ] Decide scroll restoration: `<ScrollRestoration>` or the existing implementation on `router.subscribe`
- [ ] Remove `react-router-dom-v5-compat`, `history`, and `src/lib/history.ts`
- [ ] Full typecheck, unit, and end-to-end pass on the branch; merge

## Blockers

- **Move page-view analytics off `history.listen`** — `packages/analytics/`
  (Growth team) takes a `history` object in `initAnalytics()`. We need either
  their planned v4 release, which accepts a subscribe callback, or their
  agreement that we pass an adapter built on `router.subscribe` in the
  meantime. Asked in the Growth channel on 2026-03-10; no answer yet. This also
  blocks removing `src/lib/history.ts`, and therefore the merge.

## Next action

Finish the payment form's `useBlocker` conversion in
`apps/storefront/src/checkout/PaymentForm.tsx`, following the pattern in
`milestones/03-cutover/navigation-blocking.md`. `HANDOFF.md` says where the
half-finished change stands.
