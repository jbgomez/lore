# TODO: CDN migration

## Milestones

- [x] M1: Configure the new CDN
- [ ] M2: Cut over DNS
- [ ] M3: Decommission the old CDN

## Current milestone: M2

- [x] Prepare the DNS change and rollback plan
- [ ] Platform team applies the DNS change
- [ ] Watch error rate for 48 hours

## Blockers

- **Platform team applies the DNS change** — the security team has not yet
  approved the new CDN's TLS certificate, which was issued by a certificate
  authority that is not on the approved list. The platform team will not
  schedule the cutover without that approval. Approval was requested on
  2026-05-06; the request is still open. Unblocks when security approves the
  certificate or the certificate is reissued by an approved authority.

## Next action

Nothing in M2 can proceed until the blocker clears. Follow up on the security
approval request; if it is declined, reissue the certificate through an
approved authority.
