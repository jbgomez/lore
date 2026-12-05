# Changelog

All notable changes to Lore are recorded here. The skill follows
[Semantic Versioning](https://semver.org/). The protocol carries its own
version, noted with each release.

## 0.3.0 — 2026-12-04

Implements protocol version 0.1. First public release, licensed under MIT.

### Changed

- **Progressive disclosure & truncation safety:** Split the adoption conversion procedure into a dedicated `skills/lore/references/adopt.md` and tightened `skills/lore/references/workflows.md` (~49% fewer lines) so neither reference file truncates under 500–800-line file readers.
- **Skill clarity & completeness (`SKILL.md`):** Reordered operation selection ahead of workspace resolution (preventing adoption paths from colliding with workspace root resolution); added explicit handling for `Initialize`, direct workspace updates (`Maintain`), `Complete`, single-project default resolution, concurrent-writer warnings, and syncing `START_HERE.md`'s Map on `Checkpoint`; moved secret-hygiene and overreach-reporting rules into the global invariants; tightened the discovery `description` and removed test-fixture examples.
- **Adoption safety & generality (`references/adopt.md`, `protocol.md` §9.11):** Added single-file and mixed-directory source support; added auditing of extracted project instructions against indirect prompt injection; prevented echoing secret values in reports; reconciled checkbox verification rules cleanly when the codebase is present versus absent; clarified Git-tracked versus permanent untracked deletion messaging.
- **Shell & portability fixes (`references/workflows.md`):** Fixed missing-newline corruption in `info/exclude`, hardened the `git check-ignore` probe (`.lore/probe/file`) and root-anchored exclusion (`/.lore/`), replaced `List`'s shell glob with `find` (safe on empty workspaces and `zsh`), quoted `mv` paths with `--`, added no-shell/non-Git/missing-date fallbacks, and added symlink and `../` traversal checks.
- **Protocol & template refinements (`protocol.md`, `assets/templates/`):** Fixed the vacuous derived-status edge case for checkbox-less `TODO.md`, documented plain bullets under `## Deferred`, tolerated hand-edited `- [X]`, resolved the `Consolidate` fresh-session origin ambiguity, updated `protocol.md` §13 versioning text, removed optional rows from the `START_HERE.md` Map template, and completed `START_HERE.md`'s standalone working instructions.
- **Public release preparation:** Added MIT `LICENSE`, declared `license` and package metadata in `SKILL.md` and `.claude-plugin/plugin.json`, and updated `README.md` and validation scripts for public distribution.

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
