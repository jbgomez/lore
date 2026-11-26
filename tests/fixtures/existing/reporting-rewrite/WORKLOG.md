# WORKLOG (append only)

## 2026-07-22
Started runner.py. Files changed: reports/runner.py (new).

## 2026-08-04
Ported orders_daily. Files changed: reports/jobs/orders_daily.py (new),
reports/runner.py. Commit: "add orders_daily job".

## 2026-08-14
Comparison nights 1-3 match. Updated STATUS to 10%.

## 2026-08-19
Night 4 matches. Found a real problem while checking: the `orders_daily`
view double-counts refunds when the run window crosses a daylight-saving
change, because it joins on local date. Not caused by us — cron has the same
bug — so outputs still match. Needs fixing separately or at least knowing
about; do NOT "fix" it inside this project or the comparison will stop
matching.

## 2026-08-28
Ported refunds_daily. Files changed: reports/jobs/refunds_daily.py (new).
STATUS to 20%.

## 2026-09-11
Talked to the finance lead. Hard requirement we did not have written down:
revenue_monthly has to be finished by 06:00 UTC on the first of the month,
because the close starts at 07:00. Cron currently finishes around 04:30.
STATUS to 35%.

## 2026-09-18
Started revenue_monthly on branch reporting/revenue-monthly. The job file
exists but the month-boundary parameters are hardcoded to September for now
and it has not been run once. Not pushed. STATUS to 40%. Files changed:
reports/jobs/revenue_monthly.py (new, incomplete).
