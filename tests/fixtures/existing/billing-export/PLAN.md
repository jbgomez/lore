# Billing export — plan

## Problem

The nightly invoice export loads all invoices for a customer into memory and
times out (30 min limit) for the five largest customers.

## Approach

Stream rows from a server-side cursor straight into the CSV writer. Keep the
column order and formatting byte-for-byte identical, because the
reconciliation tool is strict.

## Milestones

1. Streaming query — cursor-based reader with a fixed batch size.
2. Streaming CSV writer — same columns, same formatting.
3. Byte-for-byte comparison against the old export on the staging snapshot.
4. Switch the nightly job over.
