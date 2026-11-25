# Notes

## Schema quirks

- `invoices.total` is stored in minor units; `invoice_lines.amount` is not.
- Voided invoices stay in the table with `status = 'void'` and must be
  exported, with a zero total.

## Rounding

The old export rounds tax per line and then sums. The new streaming writer sums
and then rounds. For most customers the results agree. The two mismatching
customers both have invoices with more than 200 lines, which is where the
difference shows up. The reconciliation tool expects the old behavior.
