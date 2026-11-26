# Onboarding email sequence

Replace the single welcome email with a four-email onboarding sequence whose timing depends on what each new user has done so far.

## Orientation

New accounts currently get one welcome email and nothing else. Lifecycle
marketing wants a sequence — welcome, first-project nudge, collaboration tip,
upgrade prompt — where each email is skipped if the user has already done the
thing it nudges towards.

## How to work in this workspace

This is a Lore project workspace. Read `TODO.md` first for progress and the
next action, and `PLAN.md` for goals and milestones. `HANDOFF.md` has notes
from previous sessions. Keep `TODO.md` up to date as you work.

## Project-specific instructions

- Never send to real addresses from a development machine. Use the provider's
  sandbox key.
- Email copy is owned by lifecycle marketing. Do not edit the wording in
  `templates/onboarding/`; raise changes with them.

## Map

| Path | Contents | Read when |
|---|---|---|
| `TODO.md` | Milestones, tasks, blockers, next action | Always, first |
| `PLAN.md` | Goals, approach, milestones | Before choosing work |
| `HANDOFF.md` | Session notes | When resuming |
| `DECISIONS.md` | Decision log | When needed |
| `progress-report-m1.md` | M1 completion report | For history |
| `progress-report-m2.md` | M2 completion report | For history |
| `drafts/email-3-v1.md` | First draft of the collaboration email | When editing copy |
| `research/send-time-literature.md` | What is known about send-time effects | Before designing the M3 experiment |

## Session log

- 2026-06-24: Project set up. Created plan and TODO.
- 2026-07-01: Finished M1. All four templates render. See progress report.
- 2026-07-08: Most of M2 done. Switched from cron to events, see PLAN update.
- 2026-07-15: Finished M2, started M3. Wrote bucketing helper. Experiment
  config half done.
