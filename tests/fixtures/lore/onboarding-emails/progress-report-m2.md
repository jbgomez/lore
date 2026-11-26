# Progress report: M2 complete

**Date:** 2026-07-15

## Summary

Milestone 2 (Sequencing and skip conditions) is complete. The sequence is
driven by delayed jobs enqueued at signup. Each job evaluates its skip
condition when it fires.

## What was done

1. Wrote the nightly batch job, then replaced it (see PLAN.md update).
2. Implemented the three skip conditions.
3. Implemented `queue/onboarding.ts` with four delayed jobs per signup.
4. Added a throttle to `workers/sendEmail.ts`.
5. Wrote integration tests for skip conditions and throttling.
6. Added the user's timezone to the delayed job payload.

## Files changed

- `queue/onboarding.ts`
- `workers/sendEmail.ts`
- `test/integration/onboarding.test.ts`
- `jobs/onboardingBatch.ts` (deleted)

## Things to be aware of

- The unsubscribe link in the footer partial must use the signed-token
  endpoint (`/email/unsubscribe?t=…`). The older `/unsub?id=…` endpoint still
  works today but the platform team is removing it in Q4, and it accepts
  guessable ids. Lifecycle marketing's original copy deck linked to the old
  one; we changed it. If anyone "restores" the link from the copy deck it will
  break in Q4.

## Verification

Integration tests: 17 passing.

## Next steps

Begin M3.
