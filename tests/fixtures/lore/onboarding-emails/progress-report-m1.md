# Progress report: M1 complete

**Date:** 2026-07-01

## Summary

Milestone 1 (Templates) is complete. All four onboarding email templates have
been implemented and render correctly in the provider's preview tool.

## What was done

1. Created the template directory structure under `templates/onboarding/`.
2. Implemented the welcome email template (`welcome.mjml`).
3. Implemented the first-project nudge template (`first-project.mjml`).
4. Implemented the collaboration tip template (`collaboration.mjml`).
5. Implemented the upgrade prompt template (`upgrade.mjml`).
6. Extracted shared header and footer partials.
7. Added the unsubscribe link to the footer partial.
8. Rendered all four with the `user-fixture-basic.json` fixture.
9. Fixed a missing `firstName` fallback for SSO users.

## Files created

- `templates/onboarding/welcome.mjml`
- `templates/onboarding/first-project.mjml`
- `templates/onboarding/collaboration.mjml`
- `templates/onboarding/upgrade.mjml`
- `templates/onboarding/partials/header.mjml`
- `templates/onboarding/partials/footer.mjml`

## Verification

All four templates rendered in the provider preview with no missing-variable
warnings.

## Next steps

Begin M2.
