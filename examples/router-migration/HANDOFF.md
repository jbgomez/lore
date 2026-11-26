# Handoff: Router migration

**Checkpoint:** 2026-03-12

## Unfinished

`apps/storefront/src/checkout/PaymentForm.tsx` is half converted and
uncommitted. `<Prompt>` is removed and `useBlocker` is wired to the form's
dirty state, but the confirmation dialog is not yet rendered from
`blocker.state`, so a blocked navigation currently just does nothing. The form
is not usable in this state.

## Unresolved

- **Hypothesis, not yet confirmed by a fix:** the payment form is marked dirty
  by the third-party card-field iframe, whose change callback fires once on
  mount with empty values. Under `<Prompt>` that was harmless; under
  `useBlocker` it would block the very first navigation away. The trace in
  `tmp/card-field-callbacks.txt` shows the callback firing before any input,
  but the dirty check has not been changed yet, so this is still a theory
  about the cause of what will be seen once the dialog renders.
- After a successful submit the payment form navigates onward while still
  dirty. The address form already handles this case; see "Submit, then
  navigate" in `milestones/03-cutover/navigation-blocking.md`.

## Verification outstanding

- `pnpm e2e --grep checkout` currently fails two tests in
  `e2e/checkout/payment.spec.ts` ("warns before leaving with unsaved card
  details", "browser back from payment asks for confirmation"). Both are
  expected to fail until the dialog is rendered, and should pass afterwards
  without changes to the tests.
- Typecheck and unit tests pass with the uncommitted change in place; no need
  to re-establish that baseline.
- Not verified anywhere yet: tab close and reload behavior, and analytics page
  views on the branch.

## Repository state

- Branch `router-v6-cutover`, last rebased on `main` on 2026-03-11.
- Uncommitted: `apps/storefront/src/checkout/PaymentForm.tsx` only.
- `src/lib/history.ts` is still passed to `initAnalytics()` but no longer
  receives navigations under the data router, so page-view tracking is
  silently broken on this branch until the analytics blocker in `TODO.md` is
  resolved. Do not merge.

## Temporary files

| Path | What it is for | Discard when |
|---|---|---|
| `tmp/card-field-callbacks.txt` | Console trace of the card-field iframe's callbacks on mount; the evidence for the dirty-flag hypothesis above | The payment form's dirty check ignores the initial callback and both failing e2e tests pass |

## Picking up

Open `AddressForm.tsx` next to `PaymentForm.tsx` and mirror its
`UnsavedChangesDialog` usage. Then fix the initial-callback dirty flag, then
clear dirty state before the post-submit `navigate`. Re-run
`pnpm e2e --grep checkout`.
