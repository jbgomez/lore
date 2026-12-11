# Changelog

All notable changes to Lore are recorded here. The skill follows
[Semantic Versioning](https://semver.org/). The protocol carries its own
version, noted with each release.

## 0.4.1 — 2026-12-11

Implements protocol version 0.1.

### Changes

- Screen project notes for secrets and keep Git exclusions inside .lore/

## 0.4.0 — 2026-12-07

Implements protocol version 0.1. Hardens project creation from living founding sources, authority separation, workspace-relevance checks, course-correction hygiene, and post-write verification while keeping small projects lightweight.

### Added

- **Source-grounded project creation (`SKILL.md`, `references/workflows.md`, `references/adopt.md`, `references/protocol.md` §9.2):** Added a proportional workflow branch inside `Create` for initializing a new project from a living founding source (charter, RFC, PRD, spec, or detailed multi-part prompt), explicitly contrasted with `Adopt` (which converts and retires legacy project notes). Includes pre-write extraction (governing ethos & center of gravity, settled mandates, explicitly open decisions, nuances/anti-goals, and verbatim preservation such as read-only `CHARTER.md`).
- **Authority-separation rule (`SKILL.md` Invariant 5, `references/workflows.md`, `references/protocol.md` §5.2/§5.5, `assets/templates/`):** Draws a hard boundary between source-established mandates and agent-proposed draft frameworks/options; keeps draft proposals out of `DECISIONS.md` and downstream milestone acceptance criteria (including in `START_HERE.md`'s standalone working instructions for skill-less sessions), and channels richness around unsettled areas into explicit options and tradeoffs.
- **Two-part post-write audit (`references/workflows.md`):** Requires a section-by-section source fidelity & balance audit (for founding-source projects) and a mechanical integrity checklist (exact `START_HERE.md` Map parity, `PLAN.md` ↔ `TODO.md` milestone parity, checkbox hygiene, project-root-relative paths, zero leftover HTML comments, and zero stale labels/links) before reporting on source-grounded or multi-file projects.
- **Workspace-relevance & ephemeral-worktree sanity check (`SKILL.md` Step 2, `references/workflows.md`, `references/adopt.md`, `references/protocol.md` §3.1):** Prompts agents to pause and confirm the target directory before writing when `Initialize`, `Create`, or `Adopt` resolves to an unrelated Git repository or an ephemeral worktree (without searching elsewhere on the filesystem unasked).
- **Course-correction hygiene (`SKILL.md`, `references/workflows.md` `Maintain`):** Requires re-reading the founding source and workspace files from disk during realignments, guarding explicitly against pendulum over-correction, keeping unapproved choices out of `DECISIONS.md`, and scanning sibling files for stale IDs and cross-references.
- **Version-reporting clarity (`SKILL.md`, `references/workflows.md`, `references/protocol.md` §14):** Prohibits abbreviating `protocol v0.1` as `"Lore v0.1"` so skill and protocol versions are never conflated.
- **Validation & regression coverage (`tests/validate.sh`, `tests/scenarios.md`, `tests/results/0.4.0.md`):** Added static structural checks for complete Map parity, bidirectional milestone parity, path safety, and the new skill guardrails, plus behavioral regression scenarios `C4`, `C5`, and `M4`.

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
