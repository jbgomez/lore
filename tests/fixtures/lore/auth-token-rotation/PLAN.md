# Plan: Service authentication token rotation

## Goals

- Service-to-service tokens rotate every 30 days with no human involved.
- A rotation never causes a failed request.

## Milestones

### M1: Dual-token acceptance

**Acceptance criteria:** every service accepts both the current and the
previous token.

### M2: Automated rotation job

**Acceptance criteria:** a scheduled job rotates tokens on staging for two
consecutive cycles without errors.
