# Handoff: Onboarding email sequence

## Session 2026-07-01

Finished M1. Created the following files:

- `templates/onboarding/welcome.mjml`
- `templates/onboarding/first-project.mjml`
- `templates/onboarding/collaboration.mjml`
- `templates/onboarding/upgrade.mjml`
- `templates/onboarding/partials/header.mjml`
- `templates/onboarding/partials/footer.mjml`

All four render in the provider preview. Fixed a bug where `firstName` was
undefined for users who signed up with SSO; added a fallback to "there".
Committed as "Add onboarding email templates".

Next: start M2, write the nightly batch job.

## Session 2026-07-08

Worked on M2. Wrote `jobs/onboardingBatch.ts` and the three skip conditions,
then discovered the batch approach cannot work (see PLAN update) and replaced
it with delayed jobs. Files changed:

- `jobs/onboardingBatch.ts` (created, then deleted)
- `queue/onboarding.ts` (created)
- `workers/sendEmail.ts` (added throttle)
- `test/integration/onboarding.test.ts` (created)

Ran the integration tests: 14 passing. Committed as "Onboarding: delayed jobs
instead of nightly batch" and "Throttle send worker".

Learned that the provider silently drops sends above 14 per second instead of
returning an error. Throttle is set to 10 per second.

Next: timezone on the delayed job, then M3.

## Session 2026-07-15

Finished M2 (timezone now carried on the job; committed). Started M3.

Files changed:

- `queue/onboarding.ts` (timezone field)
- `lib/sendTimeBucket.ts` (created)
- `lib/sendTimeBucket.test.ts` (created)
- `config/experiments/onboardingSendTime.ts` (created, NOT finished)

State of the experiment config: the three variants (09:00, 13:00, 18:00 local)
are defined but the allocation is still a placeholder 100/0/0 split, and the
exposure event is not wired up. It is uncommitted. Do not turn the experiment
on from this file as it stands.

Unverified hunch: `sendTimeBucket` uses the timezone captured at signup. Users
who travel or who signed up through a VPN will be bucketed by the wrong local
hour. I have not checked how many users that affects; the bucket counts in
`tmp/send-time-buckets.csv` might show it as an oversized UTC bucket. Worth a
look before the analysis plan fixes the methodology.

Next: finish the experiment config, write the analysis plan.
