# Decisions: Onboarding email sequence

## D1: Send the sequence from a nightly batch job

**Date:** 2026-06-24

**Context:** We need to send emails on day 2, 5, and 12 after signup.

**Decision:** A nightly cron job selects users by account age and sends the
batch.

**Alternatives considered:** Delayed jobs per user. Rejected as more moving
parts.

**Consequences:** One place to look when something goes wrong.

## D2: Delayed jobs per user instead of the nightly batch

**Date:** 2026-07-08

**Context:** The nightly batch sends everyone at one UTC hour, which rules out
per-user local send times (needed for M3), and a large signup day produces a
batch that exceeds the provider's rate limit.

**Decision:** Signup enqueues four delayed jobs; each checks its skip
condition when it fires. This supersedes D1.

**Alternatives considered:** Keep the batch and run it hourly. Rejected: still
cannot target a local hour precisely, and adds 24 runs to monitor.

**Consequences:** Skip conditions are evaluated at send time, so a user who
upgrades on day 11 correctly does not get the day-12 upgrade prompt.

## D3: Name the queue module `queue/onboarding.ts`

**Date:** 2026-07-08

**Context:** Needed a file for the delayed jobs.

**Decision:** Put it at `queue/onboarding.ts`, next to the other queue
definitions.

**Consequences:** Consistent with existing layout.

## D4: Throttle sends to 10 per second

**Date:** 2026-07-08

**Context:** The email provider enforces a rate limit on our plan.

**Decision:** The send worker throttles to 10 sends per second.

**Consequences:** A signup spike drains more slowly; acceptable for onboarding
email.
