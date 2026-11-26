# Reporting rewrite — project folder

Working folder for moving the nightly finance reports off the cron host.

## HOW WE WORK IN THIS FOLDER (read before touching anything)

1. Files are numbered. New documents get the next number: `NN-topic.md`.
2. Status uses the legend: 🟢 done · 🟡 in progress · 🔴 blocked · ⚪ not started.
   Update `STATUS.md` percentages at the end of every session.
3. In `tasks.md` use `[x]` done, `[~]` in progress, `[r]` in review, `[!]` blocked.
4. A task is only DONE when two reviewers have signed in `SIGNOFF.md`.
5. EVERY session appends an entry to `WORKLOG.md`. List the files you changed.
6. Never delete anything from this folder. Supersede it with a new file instead.

## Working on the reports themselves

- Dry-run any report with `make report-dry-run REPORT=<name>` before changing it.
- Never run backfills against the production replica between 01:00 and 05:00
  UTC. The nightly reports read from it then and a backfill starves them.
- The old cron entries live in `ops/cron/reports.crontab`. Do not edit them;
  ops owns that file.
