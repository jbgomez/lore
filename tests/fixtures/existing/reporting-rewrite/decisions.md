# Decisions

## D-001 Use Airflow (2026-06-10) — SUPERSEDED by D-002
We will run reports on a managed Airflow instance.

## D-002 Use the company job scheduler (2026-07-02)
Platform will not operate Airflow for one team, and the scheduler already has
retries, alerting hooks, and on-call integration. Cost: no DAG view; each
report is an independent job.

## D-003 File naming (2026-07-03)
Report job files are snake_case, matching the SQL file names.

## D-004 Run cron and scheduler in parallel through two month-ends (2026-07-20)
Finance asked for this. Month-end reports feed the close and a wrong number
there is far more expensive than a late cutover. Do not shorten this even if
the daily reports look fine.
