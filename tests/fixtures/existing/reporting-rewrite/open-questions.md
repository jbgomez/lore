# Open questions

1. Can the runner reuse the cron host's database credentials?
   ANSWERED 2026-07-15: no, each scheduler job gets its own service account.
2. Who is on call for a failed report at night — finance engineering or
   data-platform? Not settled. Phase 3 cannot finish without an answer.
