# Plan: Authentication redesign

## Goals

- Passkey sign-in for end users, with password as a fallback.
- Sessions that expire in 15 minutes and refresh silently.

## Milestones

### M1: Session model

**Acceptance criteria:** short-lived session and refresh tokens specified in
`session-model.md` and reviewed by the security team.

### M2: Passkey enrollment and sign-in

**Acceptance criteria:** a user can enroll a passkey and sign in with it on
staging.

### M3: Roll out

**Acceptance criteria:** enabled for all users; legacy cookie code removed.

## Risks and open questions

- Open question: how long must legacy cookies be honored after rollout?
