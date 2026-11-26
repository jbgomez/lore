# Tasks

## Phase 1
- [x] Write reports/runner.py
- [x] Port orders_daily
- [r] Five-night comparison for orders_daily — DONE (pending sign-off), four
      nights matched, fifth night not yet compared

## Phase 2
- [x] Port refunds_daily
- [~] Port revenue_monthly
- [!] Port inventory_weekly — BLOCKED: needs a scheduler namespace with access
      to the warehouse schema; requested from data-platform, no answer yet
- [ ] Port tax_quarterly

## Phase 3
- [ ] Page on failure
- [ ] Warn on slow runs

## Phase 4
- [ ] Ops removes cron entries
- [ ] Two month-end closes on the scheduler
