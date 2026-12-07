#!/usr/bin/env bash
# Structural validation for the Lore repository.
#
# Checks that the skill conforms to the Agent Skills format, that it is
# self-contained, and that the example and fixture workspaces conform to the
# Lore protocol. Uses only bash, git-free POSIX tools (grep, sed, awk, wc).
#
# Usage: tests/validate.sh
# Exit status: 0 if every check passes, 1 otherwise.
#
# This is a development aid. Using Lore requires no scripts.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$root" || exit 1

skill_dir="skills/lore"
skill_md="$skill_dir/SKILL.md"

passed=0
failed=0

ok()   { passed=$((passed + 1)); printf '  ok    %s\n' "$1"; }
bad()  { failed=$((failed + 1)); printf '  FAIL  %s\n' "$1"; }
check() { # check "<description>" <command...>
  local description="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$description"; else bad "$description"; fi
}
section() { printf '\n%s\n' "$1"; }

# --- helpers ---------------------------------------------------------------

# Print the YAML frontmatter of a file (between the first two '---' lines).
frontmatter() {
  awk 'NR==1 && $0!="---" {exit} NR==1 {next} $0=="---" {exit} {print}' "$1"
}

# Print the value of a top-level frontmatter scalar, with continuation lines
# folded into one line.
fm_value() { # fm_value <file> <key>
  frontmatter "$1" | awk -v key="$2" '
    $0 ~ "^" key ":" { found=1; sub("^" key ":[ \t]*", ""); value=$0; next }
    found && /^[^ \t]/ { exit }
    found { sub(/^[ \t]+/, ""); value = value " " $0 }
    END { gsub(/[ \t]+/, " ", value); sub(/^ /, "", value); sub(/ $/, "", value); print value }'
}

# Print a nested metadata value: fm_meta <file> <key>
fm_meta() {
  frontmatter "$1" | awk -v key="$2" '
    /^metadata:/ { inside=1; next }
    inside && /^[^ \t]/ { exit }
    inside && $0 ~ "^[ \t]+" key ":" {
      sub("^[ \t]+" key ":[ \t]*", ""); gsub(/"/, ""); print; exit }'
}

# Print relative Markdown link targets found in a file, one per line,
# ignoring fenced code blocks, URLs, mail links, and pure anchors.
link_targets() {
  awk '/^```/ {fence = !fence; next} !fence {print}' "$1" |
    grep -o '\]([^)]*)' |
    sed -e 's/^](//' -e 's/)$//' -e 's/#.*$//' -e 's/[[:space:]].*$//' |
    grep -v -E '^(https?:|mailto:|$)' || true
}

# Resolve an existing path to a physical absolute path.
physical() {
  if [ -d "$1" ]; then (cd "$1" && pwd -P)
  else printf '%s/%s\n' "$(cd "$(dirname "$1")" && pwd -P)" "$(basename "$1")"
  fi
}

# Print in-file anchor links ("](#slug)") of a Markdown file whose slug does
# not match any heading in that file, using GitHub's slug rules (ignoring fenced code blocks).
unresolved_anchors() {
  local file="$1" slugs
  slugs="$(awk '/^```/ {fence = !fence; next} !fence {print}' "$file" |
    grep -E '^#{1,6} ' | sed -E 's/^#{1,6} //' |
    tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9 -]//g; s/ /-/g')"
  awk '/^```/ {fence = !fence; next} !fence {print}' "$file" |
    grep -o '](#[^)]*)' | sed -e 's/^](#//' -e 's/)$//' | sort -u |
    while IFS= read -r anchor; do
      printf '%s\n' "$slugs" | grep -q -x -F -- "$anchor" || printf '%s\n' "$anchor"
    done
}

id_pattern='^[a-z0-9]+(-[a-z0-9]+)*$'

# --- 1. Agent Skills format --------------------------------------------------

section "Agent Skills format ($skill_md)"

check "SKILL.md exists" test -f "$skill_md"
check "SKILL.md begins with YAML frontmatter" \
  bash -c "[ \"\$(head -n 1 '$skill_md')\" = '---' ] && [ -n \"\$(awk 'NR>1 && \$0==\"---\" {print NR; exit}' '$skill_md')\" ]"

name="$(fm_value "$skill_md" name)"
description="$(fm_value "$skill_md" description)"
compatibility="$(fm_value "$skill_md" compatibility)"

if [ "$name" = "lore" ]; then ok "name is 'lore'"; else bad "name is 'lore' (found '$name')"; fi
if [ "$name" = "$(basename "$skill_dir")" ]; then ok "name matches the skill directory name"
else bad "name matches the skill directory name"; fi
if printf '%s' "$name" | grep -q -E "$id_pattern" && [ "${#name}" -le 64 ]; then
  ok "name uses lowercase letters, digits, single hyphens; at most 64 characters"
else bad "name uses lowercase letters, digits, single hyphens; at most 64 characters"; fi

if [ -n "$description" ] && [ "${#description}" -le 1024 ]; then
  ok "description is 1-1024 characters (${#description})"
else bad "description is 1-1024 characters (${#description})"; fi
if printf '%s' "$description" | grep -q -i 'use '; then
  ok "description says when to use the skill"
else bad "description says when to use the skill"; fi
if [ -z "$compatibility" ] || [ "${#compatibility}" -le 500 ]; then
  ok "compatibility is at most 500 characters (${#compatibility})"
else bad "compatibility is at most 500 characters (${#compatibility})"; fi

unknown_keys="$(frontmatter "$skill_md" | grep -o -E '^[A-Za-z_-]+:' | tr -d ':' |
  grep -v -x -E 'name|description|license|compatibility|metadata|allowed-tools' || true)"
if [ -z "$unknown_keys" ]; then ok "frontmatter uses only fields defined by the specification"
else bad "frontmatter uses only fields defined by the specification (found: $unknown_keys)"; fi

lines="$(wc -l < "$skill_md" | tr -d ' ')"
if [ "$lines" -le 500 ]; then ok "SKILL.md is at most 500 lines ($lines)"
else bad "SKILL.md is at most 500 lines ($lines)"; fi

words="$(awk 'f>=2 {print} $0=="---" {f++}' "$skill_md" | wc -w | tr -d ' ')"
# The specification recommends under 5,000 tokens for the body. Words are a
# conservative proxy: English prose averages roughly 1.3 tokens per word.
if [ "$words" -le 3500 ]; then ok "SKILL.md body is within the recommended size ($words words)"
else bad "SKILL.md body is within the recommended size ($words words)"; fi

# --- 2. Self-containment -----------------------------------------------------

section "Skill is self-contained"

skill_abs="$(physical "$skill_dir")"
link_failures=0
while IFS= read -r file; do
  dir="$(dirname "$file")"
  while IFS= read -r target; do
    [ -z "$target" ] && continue
    case "$target" in
      /*) bad "$file: absolute link '$target'"; link_failures=1; continue ;;
    esac
    if [ ! -e "$dir/$target" ]; then
      bad "$file: link target does not exist: $target"; link_failures=1; continue
    fi
    resolved="$(physical "$dir/$target")"
    case "$resolved/" in
      "$skill_abs"/*) ;;
      *) bad "$file: link leaves the skill directory: $target"; link_failures=1 ;;
    esac
  done < <(link_targets "$file")
done < <(find "$skill_dir" -name '*.md' | sort)
[ "$link_failures" -eq 0 ] && ok "every relative link in the skill resolves inside the skill directory"

# A '../' followed by a name is a path that climbs out of its directory.
# (Prose that merely mentions '../' as a notation is fine.)
if grep -r -n -E '\.\./[A-Za-z0-9_.]' "$skill_dir" >/dev/null 2>&1; then
  bad "no parent-directory path references in the skill"
else ok "no parent-directory path references in the skill"; fi

for ref in references/protocol.md references/workflows.md references/adopt.md; do
  check "$ref exists" test -f "$skill_dir/$ref"
  if grep -q "($ref)" "$skill_md"; then ok "SKILL.md links to $ref"
  else bad "SKILL.md links to $ref"; fi
done

for ref in references/workflows.md references/adopt.md; do
  ref_lines="$(wc -l < "$skill_dir/$ref" | tr -d ' ')"
  if [ "$ref_lines" -le 500 ]; then ok "$ref fits within 500 lines ($ref_lines)"
  else bad "$ref fits within 500 lines ($ref_lines)"; fi
done

for doc in START_HERE PLAN TODO HANDOFF DECISIONS; do
  check "template assets/templates/$doc.md is bundled" test -s "$skill_dir/assets/templates/$doc.md"
done

for doc in SKILL.md references/protocol.md references/workflows.md references/adopt.md; do
  dangling="$(unresolved_anchors "$skill_dir/$doc" | tr '\n' ' ')"
  if [ -z "$dangling" ]; then ok "$doc: in-file anchors resolve"
  else bad "$doc: in-file anchors resolve (dangling: $dangling)"; fi
done

if [ -z "$(find "$skill_dir" -type f ! -name '*.md')" ]; then
  ok "skill contains only Markdown (no scripts, no runtime dependencies)"
else bad "skill contains only Markdown (no scripts, no runtime dependencies)"; fi

if find "$skill_dir" -type l | grep -q .; then bad "skill contains no symlinks"
else ok "skill contains no symlinks"; fi

# --- 3. Information lifecycle is specified once and taught ----------------------

section "Information lifecycle"

proto="$skill_dir/references/protocol.md"
check "protocol has an Information lifecycle section" grep -q -E '^## [0-9]+\. Information lifecycle' "$proto"
check "protocol distinguishes current state, durable knowledge, temporary context" \
  bash -c "grep -q 'Current state' '$proto' && grep -q 'Durable knowledge' '$proto' && grep -q 'Temporary context' '$proto'"
check "protocol defines the tmp/ convention and its lifecycle" \
  bash -c "grep -q 'tmp/' '$proto' && grep -q 'Capture' '$proto' && grep -q 'Discard' '$proto'"
check "protocol defines safe removal" grep -q -E '^### [0-9.]+ Removing information' "$proto"
check "protocol defines a Consolidate operation" grep -q -E '^### [0-9.]+ Consolidate' "$proto"
check "SKILL.md states the current-not-chronological invariant" grep -q -i 'current, not chronological' "$skill_md"
check "SKILL.md treats Git as the implementation history" grep -q -i 'Git is the implementation history' "$skill_md"
check "SKILL.md covers Consolidate and safe removal" \
  bash -c "grep -q '^### Consolidate' '$skill_md' && grep -q '^### Removing things safely' '$skill_md'"
check "workflows.md has Temporary files and Consolidate procedures" \
  bash -c "grep -q '^## Temporary files' '$skill_dir/references/workflows.md' && grep -q '^## Consolidate' '$skill_dir/references/workflows.md'"

section "Source-grounded creation and guardrails"

wf="$skill_dir/references/workflows.md"
adopt_ref="$skill_dir/references/adopt.md"
check "SKILL.md enforces authority separation (mandates vs candidate proposals)" \
  bash -c "grep -q -i 'source-established mandates' '$skill_md' && grep -q -i 'candidate options' '$skill_md'"
check "SKILL.md has the workspace-relevance sanity check" \
  bash -c "grep -q -i 'Workspace-relevance sanity check' '$skill_md' && grep -q -i 'ephemeral' '$skill_md'"
check "SKILL.md includes course-correction hygiene" \
  bash -c "grep -q -i 'Course-corrections' '$skill_md' && grep -q -i 'pendulum over-correction' '$skill_md'"
check "SKILL.md clarifies skill vs protocol version reporting" \
  bash -c "grep -q '^## Version reporting' '$skill_md' && grep -q 'Lore protocol v0.1' '$skill_md'"
check "workflows.md has Creating from a founding source procedure" \
  bash -c "grep -q '^### Creating from a founding source' '$wf' && grep -q -i 'Authority separation' '$wf'"
check "workflows.md has the two-part post-write audit" \
  bash -c "grep -q -i 'Source fidelity' '$wf' && grep -q -i 'Mechanical integrity' '$wf'"
check "workflows.md covers course-correction hygiene under Maintain" \
  bash -c "grep -q -i 'Course-corrections and charter realignments' '$wf' && grep -q -i 'pendulum over-correction' '$wf'"
check "adopt.md contrasts Adopt with creating from a founding source" \
  grep -q -i 'Adopt vs\. Create from a founding source' "$adopt_ref"
check "protocol.md does not abbreviate protocol v0.1 as 'Lore v0.1'" \
  bash -c "! grep -q 'Lore v0\.1' '$proto'"

# --- 4. Templates ------------------------------------------------------------

section "Templates"

tpl="$skill_dir/assets/templates"
check "START_HERE template begins with a level-one title" \
  bash -c "head -n 1 '$tpl/START_HERE.md' | grep -q '^# '"
check "START_HERE template has a blank line, then a summary on line 3" \
  bash -c "[ -z \"\$(sed -n 2p '$tpl/START_HERE.md')\" ] && sed -n 3p '$tpl/START_HERE.md' | grep -q '^[^#<!-]\\|^<Summary'"
check "START_HERE template directs the reader to TODO.md and PLAN.md" \
  bash -c "grep -q 'TODO.md' '$tpl/START_HERE.md' && grep -q 'PLAN.md' '$tpl/START_HERE.md'"
check "START_HERE template explains HANDOFF.md" grep -q 'HANDOFF.md' "$tpl/START_HERE.md"
check "TODO template uses Markdown checkboxes" grep -q -E '^- \[ \] ' "$tpl/TODO.md"
if awk '/<!--/ {c=1} !c {print} /-->/ {c=0}' "$tpl/PLAN.md" | grep -q -E '^\s*- \[[ xX]\]'; then
  bad "PLAN template has no checkboxes (completion is tracked in TODO.md only)"
else ok "PLAN template has no checkboxes (completion is tracked in TODO.md only)"; fi
check "HANDOFF template carries a checkpoint date" grep -q 'Checkpoint' "$tpl/HANDOFF.md"
check "HANDOFF template has a Temporary files table" \
  bash -c "grep -q '^## Temporary files' '$tpl/HANDOFF.md' && grep -q 'Discard when' '$tpl/HANDOFF.md'"
check "HANDOFF template has no section for summarizing completed work" \
  bash -c "! grep -q -i -E '^## (This session|Accomplished|Completed|Summary|Progress)' '$tpl/HANDOFF.md'"
check "START_HERE template carries the context-hygiene rules" \
  bash -c "grep -q 'current, not historical' '$tpl/START_HERE.md' && grep -q 'tmp/' '$tpl/START_HERE.md' && grep -q -i 'never.*appended\|not append' '$tpl/START_HERE.md'"
check "START_HERE template warns that deletion is permanent" grep -q -i 'deletion is.*permanent\|permanent' "$tpl/START_HERE.md"
check "TODO template says finished milestones are collapsed" grep -q -i 'not a ledger' "$tpl/TODO.md"
check "DECISIONS template is terse (Why / Implications)" \
  bash -c "grep -q '^\*\*Why:\*\*' '$tpl/DECISIONS.md' && grep -q '^\*\*Implications:\*\*' '$tpl/DECISIONS.md'"
check "DECISIONS template restricts entries to settled decisions only" \
  bash -c "grep -q -i 'settled decisions' '$tpl/DECISIONS.md' && grep -q -i 'candidate options' '$tpl/DECISIONS.md'"
check "PLAN template separates settled mandates from provisional drafts" \
  bash -c "grep -q -i 'provisional' '$tpl/PLAN.md' && grep -q -i 'silently settle' '$tpl/PLAN.md'"
check "START_HERE template notes verbatim charter rule and relative Map paths" \
  bash -c "grep -q -i 'founding charter' '$tpl/START_HERE.md' && grep -q -i 'strictly relative to' '$tpl/START_HERE.md'"
check "START_HERE template carries standalone settled-decisions and relative-path rules" \
  bash -c "grep -q -i 'unapproved draft proposals' '$tpl/START_HERE.md' && grep -q -i 'paths relative to this directory' '$tpl/START_HERE.md'"

# --- 5. Workspaces -----------------------------------------------------------

# validate_project <dir> [allow-missing-plan]
validate_project() {
  local dir="$1" incomplete="${2:-}" id
  id="$(basename "$dir")"

  if printf '%s' "$id" | grep -q -E "$id_pattern" && [ "$id" != "archive" ] && [ "${#id}" -le 64 ]; then
    ok "$dir: identifier is valid"
  else bad "$dir: identifier is valid"; fi

  for doc in START_HERE.md PLAN.md TODO.md; do
    if [ "$doc" = "PLAN.md" ] && [ -n "$incomplete" ]; then
      if [ ! -e "$dir/$doc" ]; then ok "$dir: PLAN.md intentionally absent (incomplete-project fixture)"
      else bad "$dir: PLAN.md intentionally absent (incomplete-project fixture)"; fi
      continue
    fi
    check "$dir: $doc exists" test -s "$dir/$doc"
  done

  local start="$dir/START_HERE.md"
  if [ -f "$start" ]; then
    if sed -n 1p "$start" | grep -q '^# [^ ]' &&
       [ -z "$(sed -n 2p "$start")" ] &&
       sed -n 3p "$start" | grep -q '^[A-Za-z]'; then
      ok "$dir: START_HERE.md opens with title, blank line, summary"
    else bad "$dir: START_HERE.md opens with title, blank line, summary"; fi
    if grep -q 'TODO.md' "$start" && grep -q 'PLAN.md' "$start"; then
      ok "$dir: START_HERE.md directs the reader to TODO.md and PLAN.md"
    else bad "$dir: START_HERE.md directs the reader to TODO.md and PLAN.md"; fi

    # Every path in the map's first column must exist, except that PLAN.md
    # may be absent in the incomplete-project fixture.
    local map_paths missing="" unlisted_docs="" f rel
    map_paths="$(grep -E '^\| *`[^`]+` *\|' "$start" | sed -E 's/^\| *`([^`]+)`.*/\1/')"
    while IFS= read -r path; do
      [ -z "$path" ] && continue
      [ "$path" = "PLAN.md" ] && [ -n "$incomplete" ] && continue
      [ -e "$dir/$path" ] || missing="$missing $path"
    done <<< "$map_paths"
    if [ -z "$missing" ]; then ok "$dir: every document in the map exists"
    else bad "$dir: every document in the map exists (missing:$missing)"; fi

    # Every non-tmp document (except START_HERE.md) must be listed in the map.
    while IFS= read -r f; do
      rel="${f#"$dir"/}"
      [ "$rel" = "START_HERE.md" ] && continue
      case "$rel" in tmp/*) continue ;; esac
      printf '%s\n' "$map_paths" | grep -q -x -F -- "$rel" || unlisted_docs="$unlisted_docs $rel"
    done < <(find "$dir" -type f | sort)
    if [ -z "$unlisted_docs" ]; then ok "$dir: every non-tmp document is listed in the map"
    else bad "$dir: every non-tmp document is listed in the map (unlisted:$unlisted_docs)"; fi
  fi

  local todo="$dir/TODO.md"
  if [ -f "$todo" ]; then
    check "$dir: TODO.md uses Markdown checkboxes" grep -q -E '^\s*- \[[ x]\] ' "$todo"
    if grep -q -E '^\s*- \[[^ x]\]' "$todo"; then
      bad "$dir: TODO.md uses only '[ ]' and '[x]'"
    else ok "$dir: TODO.md uses only '[ ]' and '[x]'"; fi
    check "$dir: TODO.md states a next action" grep -q -i '^## Next action' "$todo"
    if awk '/^## Deferred/{on=1;next} /^## /{on=0} on' "$todo" | grep -q -E '^\s*- \[[ xX]\]'; then
      bad "$dir: TODO.md uses plain bullets (no checkboxes) under Deferred"
    else ok "$dir: TODO.md uses plain bullets (no checkboxes) under Deferred"; fi
  fi

  if [ -f "$dir/PLAN.md" ]; then
    if grep -q -E '^\s*- \[[ xX]\]' "$dir/PLAN.md"; then
      bad "$dir: PLAN.md does not track completion"
    else ok "$dir: PLAN.md does not track completion"; fi
    # Milestone labels used in TODO.md must be defined in PLAN.md.
    local undefined=""
    for label in $(grep -o -E '\bM[0-9]+\b' "$todo" 2>/dev/null | sort -u); do
      grep -q -E "\b$label\b" "$dir/PLAN.md" || undefined="$undefined $label"
    done
    if [ -z "$undefined" ]; then ok "$dir: milestone labels in TODO.md are defined in PLAN.md"
    else bad "$dir: milestone labels in TODO.md are defined in PLAN.md (undefined:$undefined)"; fi
    local untracked=""
    for label in $(grep -o -E '^### M[0-9]+\b' "$dir/PLAN.md" | awk '{print $2}' | sort -u); do
      grep -q -E "\b$label\b" "$todo" || untracked="$untracked $label"
    done
    if [ -z "$untracked" ]; then ok "$dir: every PLAN.md milestone appears in TODO.md"
    else bad "$dir: every PLAN.md milestone appears in TODO.md (missing:$untracked)"; fi
  fi

  if [ -f "$dir/HANDOFF.md" ]; then
    check "$dir: HANDOFF.md carries an ISO checkpoint date" \
      grep -q -E 'Checkpoint:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}' "$dir/HANDOFF.md"
  fi

  # --- information lifecycle ---
  if [ -f "$dir/HANDOFF.md" ]; then
    local checkpoints
    checkpoints="$(grep -c -E '^\*\*Checkpoint:\*\*' "$dir/HANDOFF.md")"
    if [ "$checkpoints" -eq 1 ] && ! grep -q -i -E '^#{1,3} +Session' "$dir/HANDOFF.md"; then
      ok "$dir: HANDOFF.md is a single checkpoint, not stacked sessions"
    else bad "$dir: HANDOFF.md is a single checkpoint, not stacked sessions"; fi
  fi
  if [ -d "$dir/tmp" ]; then
    local unlisted="" f rel
    while IFS= read -r f; do
      rel="tmp/${f#"$dir"/tmp/}"
      grep -q -F -- "$rel" "$dir/HANDOFF.md" 2>/dev/null || unlisted="$unlisted $rel"
    done < <(find "$dir/tmp" -type f | sort)
    if [ -n "$(find "$dir/tmp" -type f)" ] && [ -z "$unlisted" ]; then
      ok "$dir: every file in tmp/ is listed in HANDOFF.md"
    else bad "$dir: every file in tmp/ is listed in HANDOFF.md (unlisted or empty tmp/:$unlisted)"; fi
  fi
  if [ -f "$dir/HANDOFF.md" ]; then
    local dangling_tmp="" t
    for t in $(grep -o -E 'tmp/[A-Za-z0-9._/-]+' "$dir/HANDOFF.md" | sed 's/[.,;:]$//' | sort -u); do
      [ -e "$dir/$t" ] || dangling_tmp="$dangling_tmp $t"
    done
    if [ -z "$dangling_tmp" ]; then ok "$dir: temporary files named in HANDOFF.md exist"
    else bad "$dir: temporary files named in HANDOFF.md exist (missing:$dangling_tmp)"; fi
  fi
  if grep -q -E '~~|RESOLVED' "$dir/TODO.md" 2>/dev/null; then
    bad "$dir: TODO.md keeps no struck-through or 'resolved' entries"
  else ok "$dir: TODO.md keeps no struck-through or 'resolved' entries"; fi
  if grep -q -i -E '^\*\*(update|edit|revision)\b|^(update|edit) [0-9]{4}-' "$dir/PLAN.md" 2>/dev/null; then
    bad "$dir: PLAN.md is revised in place (no dated update notes)"
  else ok "$dir: PLAN.md is revised in place (no dated update notes)"; fi
  if find "$dir" -type f | grep -q -i -E '/(progress[-_ ]?report|session[-_ ]?(log|notes|summary)|changelog|worklog|journal)[^/]*$' ||
     grep -q -i -E '^#{1,3} +(session log|changelog|progress log|work log)' "$dir"/*.md; then
    bad "$dir: no session logs, progress reports, or changelogs"
  else ok "$dir: no session logs, progress reports, or changelogs"; fi

  # No leftover template placeholders or guidance comments; no absolute or parent-traversal paths.
  if grep -r -n -E '<!--|<(Project title|Summary|Task|Next action|Milestone name)' "$dir" >/dev/null 2>&1; then
    bad "$dir: no leftover template placeholders or guidance comments"
  else ok "$dir: no leftover template placeholders or guidance comments"; fi
  if grep -r -n -E '\.\./[A-Za-z0-9_.]|(/home/|/Users/)[A-Za-z0-9_.-]+/|[A-Z]:\\\\Users' "$dir" >/dev/null 2>&1; then
    bad "$dir: no parent-traversal or machine-specific paths"
  else ok "$dir: no parent-traversal or machine-specific paths"; fi

  local broken=""
  while IFS= read -r file; do
    while IFS= read -r target; do
      [ -z "$target" ] && continue
      [ -e "$(dirname "$file")/$target" ] || broken="$broken $file:$target"
    done < <(link_targets "$file")
  done < <(find "$dir" -name '*.md' | sort)
  if [ -z "$broken" ]; then ok "$dir: relative links resolve"
  else bad "$dir: relative links resolve (broken:$broken)"; fi
}

section "Example workspaces"
for dir in examples/*/; do
  validate_project "${dir%/}"
done

# The example, and the fixture used for the skill-less lifecycle scenario,
# carry the template's working instructions verbatim.
how_section() { awk '/^## How to work in this workspace/ {on=1} /^## Project-specific instructions/ {on=0} on' "$1"; }
for copy in examples/router-migration/START_HERE.md tests/fixtures/lore/search-cache-eviction/START_HERE.md; do
  if [ "$(how_section "$copy")" = "$(how_section "$tpl/START_HERE.md")" ]; then
    ok "$copy: working instructions match the template"
  else bad "$copy: working instructions match the template"; fi
done

section "Fixture workspaces"
for dir in tests/fixtures/lore/*/; do
  dir="${dir%/}"
  case "$(basename "$dir")" in
    archive) continue ;;
    search-indexing) validate_project "$dir" incomplete ;;
    onboarding-emails)
      # Deliberately append-only and cluttered: the input for the
      # consolidation scenarios. It must exist and must still be bloated.
      check "$dir: core documents exist" \
        bash -c "test -s '$dir/START_HERE.md' && test -s '$dir/PLAN.md' && test -s '$dir/TODO.md'"
      if [ "$(grep -c -i -E '^## Session' "$dir/HANDOFF.md")" -ge 3 ] &&
         ls "$dir"/progress-report-*.md >/dev/null 2>&1 && grep -q '~~' "$dir/TODO.md"; then
        ok "$dir: is intentionally bloated (consolidation fixture)"
      else bad "$dir: is intentionally bloated (consolidation fixture)"; fi
      check "$dir: user-authored notes are present" test -s "$dir/stakeholder-notes.md" ;;
    *) validate_project "$dir" ;;
  esac
done
for dir in tests/fixtures/lore/archive/*/; do
  validate_project "${dir%/}"
done

# --- 6. Repository -----------------------------------------------------------

section "Repository"

skill_version="$(fm_meta "$skill_md" version)"
skill_protocol="$(fm_meta "$skill_md" lore-protocol)"
changelog_version="$(grep -m 1 -E '^## [0-9]+\.[0-9]+\.[0-9]+' CHANGELOG.md | sed -E 's/^## ([0-9.]+).*/\1/')"
protocol_version="$(grep -m 1 -E '^\*\*Protocol version:\*\*' "$skill_dir/references/protocol.md" | sed -E 's/.*\*\* *//')"

if [ -n "$skill_version" ] && [ "$skill_version" = "$changelog_version" ]; then
  ok "skill version ($skill_version) matches the latest CHANGELOG entry"
else bad "skill version ($skill_version) matches the latest CHANGELOG entry ($changelog_version)"; fi
if printf '%s' "$skill_version" | grep -q -E '^[0-9]+\.[0-9]+\.[0-9]+$'; then
  ok "skill version is MAJOR.MINOR.PATCH"
else bad "skill version is MAJOR.MINOR.PATCH (found '$skill_version')"; fi
if [ -n "$skill_protocol" ] && [ "$skill_protocol" = "$protocol_version" ]; then
  ok "skill's protocol version ($skill_protocol) matches the specification"
else bad "skill's protocol version ($skill_protocol) matches the specification ($protocol_version)"; fi

# Another checkout nested inside this one (a linked worktree or a clone, each
# marked by its own .git entry) is not part of this repository. The two
# repository-wide scans below skip any that are present.
nested="$(find . -mindepth 2 -name .git -not -path './.git/*' -prune 2>/dev/null | sed 's|/\.git$|/|')"
outside_nested() { # drop lines that begin with a path inside a nested checkout
  awk -v list="$nested" 'BEGIN { n = split(list, dirs, "\n") }
    { for (i = 1; i <= n; i++) if (dirs[i] != "" && index($0, dirs[i]) == 1) next; print }'
}

protocol_copies="$(find . -name protocol.md -not -path './.git/*' | outside_nested | wc -l | tr -d ' ')"
if [ "$protocol_copies" -eq 1 ]; then ok "exactly one copy of the protocol specification exists"
else bad "exactly one copy of the protocol specification exists (found $protocol_copies)"; fi

broken=""
for file in README.md CHANGELOG.md examples/README.md tests/README.md tests/scenarios.md; do
  [ -f "$file" ] || { broken="$broken $file(missing)"; continue; }
  while IFS= read -r target; do
    [ -z "$target" ] && continue
    [ -e "$(dirname "$file")/$target" ] || broken="$broken $file:$target"
  done < <(link_targets "$file")
done
if [ -z "$broken" ]; then ok "relative links in repository documentation resolve"
else bad "relative links in repository documentation resolve (broken:$broken)"; fi

# Machine-specific paths: a home directory followed by a user name.
machine_paths="$(grep -r -n -I -E '(/home/|/Users/)[A-Za-z0-9_.-]+/|[A-Z]:\\\\Users' \
  --exclude-dir=.git --exclude=.git --exclude-dir=.lore . | outside_nested |
  grep -v '^\./tests/validate\.sh:' || true)"
if [ -z "$machine_paths" ]; then ok "no machine-specific paths"
else bad "no machine-specific paths"; printf '%s\n' "$machine_paths" | sed 's/^/        /'; fi

skill_license="$(fm_value "$skill_md" license)"
check "LICENSE file exists" test -s LICENSE
if [ -n "$skill_license" ]; then ok "SKILL.md declares license ($skill_license)"
else bad "SKILL.md declares license"; fi

# Claude Code plugin manifests: present, and consistent with the skill.
plugin_json=".claude-plugin/plugin.json"
market_json=".claude-plugin/marketplace.json"
json_string() { # json_string <file> <key>: first string value of "key"
  grep -o "\"$2\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$1" | head -n 1 |
    sed -E 's/^[^:]*:[[:space:]]*"//; s/"$//'
}
check "plugin manifest exists" test -s "$plugin_json"
check "marketplace manifest exists" test -s "$market_json"
if [ "$(json_string "$plugin_json" name)" = "$name" ]; then
  ok "plugin name matches the skill name ($name)"
else bad "plugin name matches the skill name ($name)"; fi
if grep -q '"source"[[:space:]]*:[[:space:]]*"\./"' "$market_json" &&
   [ "$(grep -c "\"name\"[[:space:]]*:[[:space:]]*\"$name\"" "$market_json")" -eq 1 ]; then
  ok "marketplace lists the plugin once, sourced from the repository root"
else bad "marketplace lists the plugin once, sourced from the repository root"; fi
if [ -z "$(find .claude-plugin -type f ! -name plugin.json ! -name marketplace.json)" ]; then
  ok ".claude-plugin/ holds only the two manifests"
else bad ".claude-plugin/ holds only the two manifests"; fi
plugin_license="$(json_string "$plugin_json" license)"
if [ -n "$plugin_license" ] && [ "$plugin_license" = "$skill_license" ]; then
  ok "plugin license ($plugin_license) matches SKILL.md"
else bad "plugin license ($plugin_license) matches SKILL.md ($skill_license)"; fi

# Claude Code detects an update by comparing version strings, and a version in
# plugin.json holds installed copies on it until it changes. So once the
# plugin declares a version, it has to be the skill's. Until the first release
# it declares none, and installed copies follow commits.
plugin_version="$(json_string "$plugin_json" version)"
if [ -z "$plugin_version" ] && ! grep -q '"version"' "$plugin_json"; then
  ok "plugin manifest declares no version yet (added by the first release)"
elif [ -n "$plugin_version" ] && [ "$plugin_version" = "$skill_version" ] &&
     [ "$plugin_version" = "$changelog_version" ]; then
  ok "plugin version ($plugin_version) matches the skill version and the latest CHANGELOG entry"
else
  bad "plugin version ($plugin_version) matches the skill version ($skill_version) and the latest CHANGELOG entry ($changelog_version)"
fi
# plugin.json wins when both set a version, so a second one could only mislead.
if grep -q '"version"' "$market_json"; then
  bad "marketplace manifest sets no version (plugin.json is the only place)"
else ok "marketplace manifest sets no version (plugin.json is the only place)"; fi

check "release script exists and is executable" test -x .github/scripts/release.sh

check "trigger-queries.json exists" test -s tests/trigger-queries.json
check "behavioral scenarios exist" test -s tests/scenarios.md

# --- summary -----------------------------------------------------------------

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
