# Plan: Webpack to Vite

## Goals

- `packages/web` builds with Vite; Webpack and its loaders are removed.

## Milestones

### M1: Vite build at parity

**Acceptance criteria:** production build output is equivalent; environment
variables resolve the same way.

### M2: Remove Webpack

**Acceptance criteria:** Webpack configuration and dependencies deleted; CI
uses the Vite build.
