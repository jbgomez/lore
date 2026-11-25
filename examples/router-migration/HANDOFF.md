# Handoff: Router migration

**Checkpoint:** 2026-03-12

## This session

Set out to replace both checkout `<Prompt>` usages with `useBlocker`. Finished
and verified the address form. Started the payment form and stopped partway.

## In flight

`apps/storefront/src/checkout/PaymentForm.tsx` is half converted and
uncommitted. `<Prompt>` is removed and `useBlocker` is wired to the form's
dirty state, but the confirmation dialog is not yet rendered from
`blocker.state`, so a blocked navigation currently just does nothing. The form
is not usable in this state.

## Discoveries

- The payment form sets itself "dirty" from a third-party card-field iframe
  callback, which fires once on mount with empty values. With `<Prompt>` this
  was harmless; with `useBlocker` it blocks the very first navigation away.
  The dirty check needs to ignore that initial callback. Not yet fixed.
- After a successful submit the form navigates to the confirmation page while
  still dirty. The address form handles this by clearing dirty state before
  calling `navigate`; the payment form needs the same.
- Details of `useBlocker` behavior are written up in
  `milestones/03-cutover/navigation-blocking.md`.

## Verification

- `pnpm typecheck`: passes on the branch, including the uncommitted changes.
- `pnpm test`: passes (1,204 tests).
- `pnpm e2e --grep checkout`: 31 pass, 2 fail. Both failures are in
  `e2e/checkout/payment.spec.ts` — "warns before leaving with unsaved card
  details" and "browser back from payment asks for confirmation" — and both
  are expected until the dialog is rendered.
- Not yet verified anywhere: tab close and reload behavior (the `beforeunload`
  guard is not written), and analytics page views on the branch.

## Repository state

- Branch `router-v6-cutover`, 14 commits ahead of `main`, last rebased on
  `main` on 2026-03-11.
- Uncommitted: `apps/storefront/src/checkout/PaymentForm.tsx` only.
- `src/lib/history.ts` still exists on the branch and is still passed to
  `initAnalytics()`. Under the data router it no longer receives navigations,
  so page-view tracking is silently broken on this branch until the analytics
  blocker is resolved. Do not merge.

## Picking up

Open `AddressForm.tsx` next to `PaymentForm.tsx` and mirror its
`UnsavedChangesDialog` usage. Then fix the initial-callback dirty flag, then
clear dirty state before the post-submit `navigate`. Re-run
`pnpm e2e --grep checkout`; both failing tests should pass without changes to
the tests themselves.
