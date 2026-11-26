# Plan v2 (CURRENT)

## Goal

Run the five nightly finance reports on the company job scheduler instead of
the cron host, with retries and alerting, without changing any report's
output.

## Not in scope

- Changing what any report calculates.
- The ad-hoc analyst queries that also run on the cron host.

## Approach

Each report becomes a scheduler job that calls the existing SQL through a thin
runner (`reports/runner.py`). Old and new run side by side and their outputs
are diffed before cron is switched off.

## Phases

- Phase 1 — Runner and one pilot report (`orders_daily`). Done when the pilot
  runs on the scheduler for five nights with output identical to cron.
- Phase 2 — Port the remaining four reports (`revenue_monthly`,
  `refunds_daily`, `inventory_weekly`, `tax_quarterly`). Done when each has
  matched cron for its own cycle.
- Phase 3 — Alerting: page on failure, warn on a run longer than twice its
  median. Done when a forced failure pages the on-call.
- Phase 4 — Cut over and remove the cron entries (ops makes the change). Done
  when cron is off and two month-end closes have completed on the scheduler.
