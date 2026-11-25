# Plan: CDN migration

## Goals

- All static assets served by the new CDN.
- Zero downtime; asset URLs unchanged.

## Milestones

### M1: Configure the new CDN

**Acceptance criteria:** the new CDN serves every asset path correctly when
requested through its test hostname, with matching cache headers.

### M2: Cut over DNS

**Acceptance criteria:** `assets.example.com` resolves to the new CDN; error
rate unchanged for 48 hours.

### M3: Decommission the old CDN

**Acceptance criteria:** old distribution disabled; contract cancelled.
