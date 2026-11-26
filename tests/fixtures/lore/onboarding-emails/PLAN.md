# Plan: Onboarding email sequence

## Overview

Send new users a sequence of four onboarding emails, each conditional on what
the user has not yet done.

## Goals

- Four emails: welcome (immediately), first-project nudge (day 2), collaboration
  tip (day 5), upgrade prompt (day 12).
- Each email after the first is skipped if the user has already taken the
  action it promotes.
- Every email has a working one-click unsubscribe.
- Find the best local send time for the day-2, day-5, and day-12 emails.

## Non-goals

- Redesigning the email templates' look.
- Changing transactional emails (receipts, password resets).

## Constraints

- The email provider limits us to a send rate; see DECISIONS.
- Copy is owned by lifecycle marketing.

## Approach

A nightly cron job (`jobs/onboardingBatch.ts`) selects every user whose
account age matches one of the send days, checks the skip conditions, and
sends the batch. Simple, and easy to reason about.

**UPDATE 2026-07-08:** The nightly batch is no longer the approach. See below.
We found that the batch sends everyone at the same UTC hour, which makes
per-user local send times impossible, and that a single batch for a large
signup day blows through the provider's rate limit. We are now event-driven:
signup enqueues four delayed jobs (`queue/onboarding.ts`), and each job checks
its skip condition when it fires. The cron job file was deleted.

**UPDATE 2026-07-15:** Delayed jobs now carry the user's timezone so that M3
can schedule by local hour.

## Milestones

### M1: Templates — DONE ✅ (2026-07-01)

Four templates rendering with real user data.

**Acceptance criteria:** each template renders in the provider's preview with
no missing variables; unsubscribe link present in all four.

### M2: Sequencing and skip conditions — DONE ✅ (2026-07-15)

The right email goes to the right user on the right day, or is skipped.

**Acceptance criteria:** integration tests cover each skip condition; sends
are throttled below the provider's limit.

### M3: Send-time experiment — IN PROGRESS

Find the best local hour to send the day-2, day-5, and day-12 emails.

**Acceptance criteria:** an experiment assigning users to local-hour buckets
is running in production; an analysis plan is written and agreed with
lifecycle marketing before any results are read.

### M4: Roll out

**Acceptance criteria:** sequence enabled for 100% of new signups; the old
welcome-only path removed.

## Risks and open questions

- Does the provider's sandbox reproduce the rate limit? (Answered 2026-07-06:
  no, it does not. Only production enforces it.)
- Should users who signed up through an invitation get the collaboration tip
  at all?
