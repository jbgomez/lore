# TODO: Onboarding email sequence

## Milestones

- [x] M1: Templates
- [x] M2: Sequencing and skip conditions
- [ ] M3: Send-time experiment
- [ ] M4: Roll out

## M1: Templates (done)

- [x] Set up template directory `templates/onboarding/`
- [x] Welcome email template
- [x] First-project nudge template
- [x] Collaboration tip template
- [x] Upgrade prompt template
- [x] Shared header and footer partials
- [x] Add unsubscribe link to footer partial
- [x] Render all four in provider preview with a real user fixture
- [x] Fix missing `firstName` fallback in welcome template

## M2: Sequencing and skip conditions (done)

- [x] Write nightly batch job
- [x] Add skip condition: has created a project
- [x] Add skip condition: has invited a collaborator
- [x] Add skip condition: is already on a paid plan
- [x] Discover batch job cannot do local send times
- [x] Replace batch job with delayed jobs enqueued at signup
- [x] Delete `jobs/onboardingBatch.ts`
- [x] Add throttle to the send worker
- [x] Integration test: skip conditions
- [x] Integration test: throttle
- [x] Carry user timezone on the delayed job

## Current milestone: M3

- [x] Read up on send-time effects (see research/)
- [x] Write the local-hour bucketing helper
- [ ] Finish the experiment config (`config/experiments/onboardingSendTime.ts`)
- [ ] Write the analysis plan and agree it with lifecycle marketing
- [ ] Turn the experiment on in production

## Blockers

- ~~Waiting on legal to approve the unsubscribe footer copy.~~ RESOLVED
  2026-07-03 — legal approved the copy as written.
- **Turn the experiment on in production** — the data team has to add the
  `onboarding_send_hour` dimension to the email events table before the
  experiment starts, or results cannot be segmented. Requested 2026-07-14; they
  have it scheduled but not done. Unblocks when the column exists in
  production.

## Deferred

- Re-engagement email for users who never open any of the four. Out of scope
  for this project by agreement with lifecycle marketing; they may ask for it
  as a follow-up.

## Next action

Write the analysis plan for the send-time experiment in
`research/send-time-experiment-plan.md`, using `research/send-time-literature.md` and the
bucket sizes in `tmp/send-time-buckets.csv`, then send it to lifecycle
marketing. This does not depend on the blocker.
