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

for ref in references/protocol.md references/workflows.md; do
  check "$ref exists" test -f "$skill_dir/$ref"
  if grep -q "($ref)" "$skill_md"; then ok "SKILL.md links to $ref"
  else bad "SKILL.md links to $ref"; fi
done

for doc in START_HERE PLAN TODO HANDOFF DECISIONS; do
  check "template assets/templates/$doc.md is bundled" test -s "$skill_dir/assets/templates/$doc.md"
done

if [ -z "$(find "$skill_dir" -type f ! -name '*.md')" ]; then
  ok "skill contains only Markdown (no scripts, no runtime dependencies)"
else bad "skill contains only Markdown (no scripts, no runtime dependencies)"; fi

if find "$skill_dir" -type l | grep -q .; then bad "skill contains no symlinks"
else ok "skill contains no symlinks"; fi

# --- 3. Templates ------------------------------------------------------------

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

# --- 4. Workspaces -----------------------------------------------------------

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
    local missing=""
    while IFS= read -r path; do
      [ -z "$path" ] && continue
      [ "$path" = "PLAN.md" ] && [ -n "$incomplete" ] && continue
      [ -e "$dir/$path" ] || missing="$missing $path"
    done < <(grep -E '^\| *`[^`]+` *\|' "$start" | sed -E 's/^\| *`([^`]+)`.*/\1/')
    if [ -z "$missing" ]; then ok "$dir: every document in the map exists"
    else bad "$dir: every document in the map exists (missing:$missing)"; fi
  fi

  local todo="$dir/TODO.md"
  if [ -f "$todo" ]; then
    check "$dir: TODO.md uses Markdown checkboxes" grep -q -E '^\s*- \[[ x]\] ' "$todo"
    if grep -q -E '^\s*- \[[^ x]\]' "$todo"; then
      bad "$dir: TODO.md uses only '[ ]' and '[x]'"
    else ok "$dir: TODO.md uses only '[ ]' and '[x]'"; fi
    check "$dir: TODO.md states a next action" grep -q -i '^## Next action' "$todo"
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
  fi

  if [ -f "$dir/HANDOFF.md" ]; then
    check "$dir: HANDOFF.md carries an ISO checkpoint date" \
      grep -q -E 'Checkpoint:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}' "$dir/HANDOFF.md"
  fi

  # No leftover template placeholders or guidance comments; no absolute paths.
  if grep -r -n -E '<!--|<(Project title|Summary|Task|Next action|Milestone name)' "$dir" >/dev/null 2>&1; then
    bad "$dir: no leftover template placeholders or guidance comments"
  else ok "$dir: no leftover template placeholders or guidance comments"; fi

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

section "Fixture workspaces"
for dir in tests/fixtures/lore/*/; do
  dir="${dir%/}"
  case "$(basename "$dir")" in
    archive) continue ;;
    search-indexing) validate_project "$dir" incomplete ;;
    *) validate_project "$dir" ;;
  esac
done
for dir in tests/fixtures/lore/archive/*/; do
  validate_project "${dir%/}"
done

# --- 5. Repository -----------------------------------------------------------

section "Repository"

skill_version="$(fm_meta "$skill_md" version)"
skill_protocol="$(fm_meta "$skill_md" lore-protocol)"
changelog_version="$(grep -m 1 -E '^## [0-9]+\.[0-9]+\.[0-9]+' CHANGELOG.md | sed -E 's/^## ([0-9.]+).*/\1/')"
protocol_version="$(grep -m 1 -E '^\*\*Protocol version:\*\*' "$skill_dir/references/protocol.md" | sed -E 's/.*\*\* *//')"

if [ -n "$skill_version" ] && [ "$skill_version" = "$changelog_version" ]; then
  ok "skill version ($skill_version) matches the latest CHANGELOG entry"
else bad "skill version ($skill_version) matches the latest CHANGELOG entry ($changelog_version)"; fi
if [ -n "$skill_protocol" ] && [ "$skill_protocol" = "$protocol_version" ]; then
  ok "skill's protocol version ($skill_protocol) matches the specification"
else bad "skill's protocol version ($skill_protocol) matches the specification ($protocol_version)"; fi

protocol_copies="$(find . -name protocol.md -not -path './.git/*' | wc -l | tr -d ' ')"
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
  --exclude-dir=.git --exclude-dir=.lore . | grep -v 'tests/validate.sh' || true)"
if [ -z "$machine_paths" ]; then ok "no machine-specific paths"
else bad "no machine-specific paths"; printf '%s\n' "$machine_paths" | sed 's/^/        /'; fi

if [ -e LICENSE ] || [ -e LICENSE.md ] || [ -n "$(fm_value "$skill_md" license)" ]; then
  bad "no license applied yet (deliberate for the private pre-release)"
else ok "no license applied yet (deliberate for the private pre-release)"; fi

check "trigger-queries.json exists" test -s tests/trigger-queries.json
check "behavioral scenarios exist" test -s tests/scenarios.md

# --- summary -----------------------------------------------------------------

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
