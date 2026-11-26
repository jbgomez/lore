#!/usr/bin/env bash
# Tests for .github/scripts/release.sh.
#
# Copies the repository's files into a throwaway Git repository and drives the
# release script through each case, committing and tagging the way the release
# workflow does. Nothing in the real repository is changed, and nothing is
# pushed anywhere.
#
# Usage: tests/test-release.sh [-v]     (-v prints the script's output)
# Exit status: 0 if every check passes, 1 otherwise.
#
# Needs bash, git, and POSIX tools.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
verbose=""; [ "${1:-}" = "-v" ] && verbose=1

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
repo="$work/repo"
mkdir "$repo"

export GIT_AUTHOR_NAME="Release Test" GIT_AUTHOR_EMAIL="release-test@example.invalid"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
unset GITHUB_OUTPUT

passed=0
failed=0
ok()  { passed=$((passed + 1)); printf '  ok    %s\n' "$1"; }
bad() { failed=$((failed + 1)); printf '  FAIL  %s\n' "$1"; }
is()  { # is "<description>" <actual> <expected>
  if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (got '$2', expected '$3')"; fi
}
section() { printf '\n%s\n' "$1"; }

# Copy tracked and new files as they are in the working tree.
(cd "$root" && git ls-files -z --cached --others --exclude-standard) |
  while IFS= read -r -d '' file; do
    [ -e "$root/$file" ] || continue
    mkdir -p "$repo/$(dirname "$file")"
    cp -p "$root/$file" "$repo/$file"
  done

cd "$repo" || exit 1
git init -q -b main .
# The copy starts from a known state whatever the real repository is at.
sed -E 's/^([[:space:]]+version:).*/\1 "0.1.0"/' skills/lore/SKILL.md > "$work/skill" &&
  cat "$work/skill" > skills/lore/SKILL.md
grep -v '"version"' .claude-plugin/plugin.json > "$work/plugin" &&
  cat "$work/plugin" > .claude-plugin/plugin.json
awk '/^## [0-9]+\.[0-9]+\.[0-9]+/ { if ($2 == "0.1.0") keep=1; else keep=0 }
     !/^## [0-9]/ && !seen { print; next } { seen=1 } keep { print }' CHANGELOG.md > "$work/changelog" &&
  cat "$work/changelog" > CHANGELOG.md
git add -A && git commit -q -m "Baseline"

protocol_before="$(grep -E 'lore-protocol:|^\*\*Protocol version:\*\*' \
  skills/lore/SKILL.md skills/lore/references/protocol.md)"

run() { # run <args...>: sets $out and one variable per reported key
  out="$(.github/scripts/release.sh "$@" 2>&1)"; status=$?
  [ -n "$verbose" ] && printf '%s\n' "$out" | sed 's/^/        | /'
  r_release="$(printf '%s\n' "$out" | sed -n 's/^release=//p')"
  r_version="$(printf '%s\n' "$out" | sed -n 's/^version=//p')"
  r_level="$(printf '%s\n' "$out" | sed -n 's/^level=//p')"
  r_reason="$(printf '%s\n' "$out" | sed -n 's/^reason=//p')"
}
skill_version()     { sed -n -E 's/^[[:space:]]+version:[[:space:]]*"([^"]*)".*/\1/p' skills/lore/SKILL.md | head -n 1; }
plugin_version()    { sed -n -E 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' .claude-plugin/plugin.json; }
changelog_heading() { grep -m 1 -E '^## [0-9]' CHANGELOG.md; }
validates() { # validates "<description>"
  if tests/validate.sh >/dev/null 2>&1; then ok "$1"
  else bad "$1"; tests/validate.sh | grep FAIL | sed 's/^/        /'; fi
}
finish_release() { # commit and tag as the workflow does
  git add -A
  git diff --cached --quiet || git commit -q -m "Release $r_version" -m "Made by the test. [skip ci]"
  git tag -a "v$r_version" -m "Lore $r_version"
}
change() { # change <file> <subject> [<body>]: edit the file and commit
  case "$1" in
    *.json) sed 's/"description": "/&Changed. /' "$1" > "$work/json" && cat "$work/json" > "$1" ;;
    *) printf '\n<!-- %s -->\n' "$2" >> "$1" ;;
  esac
  git add -A
  if [ -n "${3:-}" ]; then git commit -q -m "$2" -m "$3"; else git commit -q -m "$2"; fi
}

section "First release: the current version has no tag"
run --dry-run --date 2026-01-02
is "dry run reports a release of the version as it stands" "$r_release $r_version $r_level" "true 0.1.0 none"
is "dry run changes no file" "$(git status --porcelain)" ""
run --date 2026-01-02
is "releases 0.1.0 without bumping" "$r_release $r_version" "true 0.1.0"
is "plugin.json gains the version" "$(plugin_version)" "0.1.0"
is "only plugin.json changed" "$(git status --porcelain)" " M .claude-plugin/plugin.json"
if grep -q '"name": "lore",' .claude-plugin/plugin.json &&
   grep -q '"description": "' .claude-plugin/plugin.json; then ok "plugin.json keeps its other keys"
else bad "plugin.json keeps its other keys"; fi
validates "validate.sh passes on the result"
finish_release

section "Nothing to release"
run
is "a release commit at HEAD is left alone" "$r_release|$r_reason" "false|HEAD is a release commit"
change README.md "Reword the introduction"
run
is "a change outside skills/ and .claude-plugin/ does not release" \
  "$r_release|$r_reason" "false|nothing under skills/ or .claude-plugin/ changed since v0.1.0"
is "and no file is touched" "$(git status --porcelain)" ""
run --level major
is "nor does it with an explicit level" "$r_release $r_version" "false 0.1.0"

section "Patch (the default)"
change skills/lore/references/workflows.md "Clarify the checkpoint procedure"
run --date 2026-01-03
is "bumps 0.1.0 to 0.1.1" "$r_release $r_version $r_level" "true 0.1.1 patch"
is "SKILL.md carries 0.1.1" "$(skill_version)" "0.1.1"
is "plugin.json carries 0.1.1" "$(plugin_version)" "0.1.1"
is "CHANGELOG.md opens with the dated section" "$(changelog_heading)" "## 0.1.1 — 2026-01-03"
notes="$(.github/scripts/release.sh --notes 0.1.1)"
is "the section lists every commit since the tag, oldest first" \
  "$(printf '%s\n' "$notes" | grep '^- ' | tr '\n' '|')" \
  "- Reword the introduction|- Clarify the checkpoint procedure|"
if printf '%s\n' "$notes" | grep -q -x 'Implements protocol version 0.1.'; then
  ok "the section notes the protocol version"
else bad "the section notes the protocol version"; fi
is "the previous section is still there, once" "$(grep -c '^## 0.1.0 ' CHANGELOG.md)" "1"
is "exactly the three files changed" "$(git status --porcelain | tr '\n' '|')" \
  " M .claude-plugin/plugin.json| M CHANGELOG.md| M skills/lore/SKILL.md|"
validates "validate.sh passes on the result"
finish_release

section "Minor (from a commit message)"
change skills/lore/SKILL.md "Add a workflow" "Explains the new workflow.

Release: minor
Co-Authored-By: Someone <someone@example.invalid>"
change .claude-plugin/marketplace.json "Reword the marketplace description"
run --date 2026-01-04
is "bumps 0.1.1 to 0.2.0" "$r_release $r_version $r_level" "true 0.2.0 minor"
is "all three places agree" "$(skill_version) $(plugin_version) $(changelog_heading)" "0.2.0 0.2.0 ## 0.2.0 — 2026-01-04"
is "release commits are not listed in the section" \
  "$(.github/scripts/release.sh --notes 0.2.0 | grep -c '^- Release ')" "0"
validates "validate.sh passes on the result"
finish_release

section "Major"
change skills/lore/SKILL.md "Rename an operation" "Release: minor"
change skills/lore/SKILL.md "Remove an operation" "release: MAJOR"
run --date 2026-01-05
is "the highest level named since the tag wins: 0.2.0 to 1.0.0" "$r_release $r_version $r_level" "true 1.0.0 major"
validates "validate.sh passes on the result"
finish_release
change .claude-plugin/plugin.json "Describe the plugin differently"
run --level major --date 2026-01-06
is "an explicit level: 1.0.0 to 2.0.0" "$r_release $r_version $r_level" "true 2.0.0 major"
finish_release
change skills/lore/SKILL.md "Fix a typo" "Release: major"
run --level patch --date 2026-01-07
is "an explicit level overrides commit messages: 2.0.0 to 2.0.1" "$r_release $r_version $r_level" "true 2.0.1 patch"
finish_release

section "A version written by hand"
sed -E 's/^([[:space:]]+version:).*/\1 "3.0.0"/' skills/lore/SKILL.md > "$work/skill" &&
  cat "$work/skill" > skills/lore/SKILL.md
awk '!done && /^## [0-9]/ { print "## 3.0.0 — 2026-01-08\n\nWritten by hand.\n"; done=1 } { print }' \
  CHANGELOG.md > "$work/changelog" && cat "$work/changelog" > CHANGELOG.md
git add -A && git commit -q -m "Release 3.0.0"
run --date 2026-01-09
is "is released as it stands, not bumped again" "$r_release $r_version $r_level" "true 3.0.0 none"
is "plugin.json is brought into line" "$(plugin_version)" "3.0.0"
is "its changelog section is left as written" "$(.github/scripts/release.sh --notes 3.0.0)" "Written by hand."
validates "validate.sh passes on the result"

section "Throughout"
is "the protocol version was never changed" \
  "$(grep -E 'lore-protocol:|^\*\*Protocol version:\*\*' skills/lore/SKILL.md skills/lore/references/protocol.md)" \
  "$protocol_before"
is "tags are the released versions" "$(git tag --sort=v:refname | tr '\n' ' ')" "v0.1.0 v0.1.1 v0.2.0 v1.0.0 v2.0.0 v2.0.1 "
run --level sideways
is "an unknown level is refused" "$status" "2"

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
