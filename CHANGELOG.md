# Changelog

All notable changes to Lore are recorded here. The skill follows
[Semantic Versioning](https://semver.org/). The protocol carries its own
version, noted with each release.

## 0.2.0 — 2026-11-26

Implements protocol version 0.1.

### Changes

- Adoption converts existing material into a real Lore project

## 0.1.0 — 2026-11-25

Initial release. Implements protocol version 0.1.

### Added

- **Protocol specification** (`skills/lore/references/protocol.md`): workspace
  location and discovery, project identity, document semantics, derived
  project status, state reconciliation, lifecycle operations, Git and privacy
  behavior, trust rules, limits, and non-goals.
- **Agent Skill** (`skills/lore/`): `SKILL.md` covering workspace and project
  resolution and the core workflows; a workflow reference with step-by-step
  procedures and edge cases for initialize, create, list, inspect, resume,
  maintain, checkpoint, complete, archive, restore, and adopt.
- **Adoption** of existing project material from any location the user
  names — in the repository, in another repository, or outside any — in any
  shape, with explicit rules for moving versus copying and for tracked
  sources.
- **Information lifecycle** as a foundation of the protocol: a workspace
  describes the project as it stands rather than recording the work done on
  it. Current state is revised in place, durable knowledge is kept only while
  useful, and temporary context — `HANDOFF.md` plus working files in `tmp/`,
  each listed in the handoff with a discard condition — is captured, consumed,
  then promoted or discarded. Git is treated as the implementation history. A
  Consolidate operation and rules for safe removal are defined.
- **Claude Code plugin manifests** (`.claude-plugin/`), so the repository can
  be added as a plugin marketplace and the skill installed from it.
- **Release automation** (`.github/`): GitHub Actions workflows that run the
  structural checks on every push and, on `main`, version, tag, and record a
  release when the skill or the plugin manifests changed.
- **Templates** for `START_HERE.md`, `PLAN.md`, `TODO.md`, `HANDOFF.md`, and
  `DECISIONS.md`.
- **Example workspace** (`examples/router-migration/`): a mid-project React
  Router migration with a handoff, decisions, findings, and a blocker.
- **Validation**: a structural check script, behavioral evaluation scenarios,
  activation test queries, a disposable fixture repository, and the recorded
  results of the 0.1.0 evaluation.
