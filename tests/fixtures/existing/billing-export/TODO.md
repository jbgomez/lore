# Billing export — TODO

- [x] 1. Streaming query
- [x] 2. Streaming CSV writer
- [ ] 3. Byte-for-byte comparison on staging snapshot
  - [x] small customers match
  - [ ] large customers: 3 of 5 match; two differ in the tax column rounding
- [ ] 4. Switch the nightly job over

NEXT: figure out the tax rounding difference for the two mismatching customers
(see notes.md, "rounding").
