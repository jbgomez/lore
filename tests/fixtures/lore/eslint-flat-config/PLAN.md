# Plan: ESLint flat config migration

## Goals

- One `eslint.config.js` at the repository root; no `.eslintrc` files.
- The same set of lint errors and warnings before and after.

## Milestones

### M1: Write the flat config

**Acceptance criteria:** `eslint.config.js` reproduces every rule and override
from the legacy files.

### M2: Verify parity and remove legacy config

**Acceptance criteria:** lint output is identical on the full repository; all
`.eslintrc` files are deleted; CI is green.
