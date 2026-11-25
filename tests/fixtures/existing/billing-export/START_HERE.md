# START HERE

You are picking up the billing export work. Read this file fully before doing
anything else.

## What this is

Finance needs a nightly CSV export of invoices for their reconciliation tool.
The export job exists but times out for the largest customers. We are
rewriting it to stream rows instead of loading every invoice into memory.

## How to work

- PLAN.md has the approach and the milestones.
- TODO.md is the source of truth for what's done and what's next. Keep it
  updated as you go.
- notes.md has my running notes on the invoice schema quirks. Read it before
  touching the query.
- Never run the export against production. Use the staging snapshot.
- Finance contact for format questions: the reconciliation team's shared
  inbox, not individuals.
