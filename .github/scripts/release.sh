#!/usr/bin/env bash
# Prepare a Lore release: decide whether one is due, choose the version, and
# edit the files that carry it. Commits, tags, and pushes nothing; the release
# workflow does that after tests/validate.sh passes.
#
# Usage:
#   .github/scripts/release.sh [--level auto|patch|minor|major]
#                              [--date YYYY-MM-DD] [--dry-run]
#   .github/scripts/release.sh --notes <version>
#
# The skill version is metadata.version in skills/lore/SKILL.md. The decision:
#
#   1. That version has no tag v<version> yet: release it as it stands. Only
#      .claude-plugin/plugin.json is brought into line. This covers the first
#      automated release and a version and changelog section written by hand.
#   2. HEAD is a release commit ("Release X.Y.Z"): nothing to do.
#   3. Nothing under skills/ or .claude-plugin/ changed since the tag: nothing
#      to do.
#   4. Otherwise bump. The level is --level, or with "auto" the highest
#      "Release: major|minor|patch" line in a commit message since the tag,
#      or patch. The new version is written to SKILL.md and plugin.json, and
#      a dated section listing the commit subjects since the tag is inserted
#      at the top of CHANGELOG.md.
#
# The protocol version (lore-protocol, and the line in protocol.md) is read
# for the changelog entry and never changed.
#
# Prints key=value lines (release, reason, version, tag, previous, level) and
# appends them to $GITHUB_OUTPUT when that is set. --notes prints the body of
# one version's CHANGELOG section, for use as release notes.
#
# Needs bash, git, and POSIX tools (grep, sed, awk, date).

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
cd "$root"

skill_md="skills/lore/SKILL.md"
plugin_json=".claude-plugin/plugin.json"
changelog="CHANGELOG.md"
semver='^[0-9]+\.[0-9]+\.[0-9]+$'

die() { printf 'release.sh: %s\n' "$*" >&2; exit 2; }

# --- reading ---------------------------------------------------------------

# A value under "metadata:" in the SKILL.md frontmatter.
skill_meta() { # skill_meta <key>
  awk -v key="$1" '
    NR==1 && $0!="---" { exit }
    NR==1 { next }
    $0=="---" { exit }
    /^metadata:/ { inside=1; next }
    inside && /^[^ \t]/ { exit }
    inside && $0 ~ "^[ \t]+" key ":" {
      sub("^[ \t]+" key ":[ \t]*", ""); gsub(/"/, ""); print; exit }' "$skill_md"
}

changelog_version() {
  grep -m 1 -E '^## [0-9]+\.[0-9]+\.[0-9]+' "$changelog" |
    sed -E 's/^## ([0-9]+\.[0-9]+\.[0-9]+).*/\1/'
}

# The body of one version's CHANGELOG section, without its heading.
notes() { # notes <version>
  awk -v v="$1" '
    index($0, "## " v " ") == 1 || $0 == "## " v { on=1; next }
    on && /^## / { exit }
    on && !started && $0 == "" { next }
    on { started=1; print }' "$changelog"
}

# --- editing ---------------------------------------------------------------

replace_file() { # replace_file <new> <target>: keep the target's mode
  cat "$1" > "$2" && rm -f "$1"
}

set_skill_version() { # set_skill_version <version>
  local tmp; tmp="$(mktemp)"
  awk -v v="$1" '
    NR==1 && $0=="---" { fm=1; print; next }
    fm && $0=="---" { fm=0; meta=0; print; next }
    fm && /^metadata:/ { meta=1; print; next }
    fm && meta && /^[^ \t]/ { meta=0 }
    fm && meta && !done && /^[ \t]+version:/ {
      sub(/version:.*/, "version: \"" v "\""); done=1 }
    { print }
    END { exit done ? 0 : 1 }' "$skill_md" > "$tmp" ||
    { rm -f "$tmp"; die "no metadata.version line in $skill_md"; }
  replace_file "$tmp" "$skill_md"
}

# Replace the "version" value, or add the key after "name" if it is absent.
set_plugin_version() { # set_plugin_version <version>
  local tmp; tmp="$(mktemp)"
  if grep -q '"version"[[:space:]]*:' "$plugin_json"; then
    awk -v v="$1" '
      !done && /"version"[ \t]*:[ \t]*"[^"]*"/ {
        sub(/"version"[ \t]*:[ \t]*"[^"]*"/, "\"version\": \"" v "\""); done=1 }
      { print }
      END { exit done ? 0 : 1 }' "$plugin_json" > "$tmp" ||
      { rm -f "$tmp"; die "could not rewrite \"version\" in $plugin_json"; }
  else
    awk -v v="$1" '
      !done && /^[ \t]*"name"[ \t]*:/ {
        indent=$0; sub(/"name".*/, "", indent)
        if ($0 ~ /,[ \t]*$/) { print; print indent "\"version\": \"" v "\"," }
        else { print $0 ","; print indent "\"version\": \"" v "\"" }
        done=1; next }
      { print }
      END { exit done ? 0 : 1 }' "$plugin_json" > "$tmp" ||
      { rm -f "$tmp"; die "no \"name\" line in $plugin_json to add \"version\" after"; }
  fi
  replace_file "$tmp" "$plugin_json"
}

# Insert a section for <version> above the newest existing one.
add_changelog_section() { # add_changelog_section <version> <date> <tag-of-previous>
  local section tmp subjects
  section="$(mktemp)"; tmp="$(mktemp)"
  subjects="$(git log --reverse --no-merges --format=%s "$3..HEAD" |
    grep -v -E '^Release [0-9]+\.[0-9]+\.[0-9]+$' || true)"
  {
    printf '## %s — %s\n\n' "$1" "$2"
    printf 'Implements protocol version %s.\n\n' "$(skill_meta lore-protocol)"
    printf '### Changes\n\n'
    if [ -n "$subjects" ]; then printf '%s\n' "$subjects" | sed 's/^/- /'
    else printf -- '- Changes merged since %s.\n' "$3"; fi
  } > "$section"
  awk -v section="$section" '
    function emit(  line) { while ((getline line < section) > 0) print line }
    !done && /^## [0-9]+\.[0-9]+\.[0-9]+/ { emit(); print ""; done=1 }
    { print }
    END { if (!done) { print ""; emit() } }' "$changelog" > "$tmp"
  rm -f "$section"
  replace_file "$tmp" "$changelog"
}

# --- arguments -------------------------------------------------------------

level="auto"
today=""
dry_run=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --level) [ "$#" -ge 2 ] || die "--level needs a value"; level="$2"; shift 2 ;;
    --date) [ "$#" -ge 2 ] || die "--date needs a value"; today="$2"; shift 2 ;;
    --dry-run) dry_run=1; shift ;;
    --notes) [ "$#" -ge 2 ] || die "--notes needs a version"; notes "$2"; exit 0 ;;
    -h|--help) sed -n '2,/^$/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done
case "$level" in auto|patch|minor|major) ;; *) die "--level must be auto, patch, minor, or major" ;; esac
[ -n "$today" ] || today="$(date -u +%Y-%m-%d)"
printf '%s' "$today" | grep -q -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' || die "--date must be YYYY-MM-DD"

# --- decision --------------------------------------------------------------

current="$(skill_meta version)"
printf '%s' "$current" | grep -q -E "$semver" ||
  die "metadata.version in $skill_md is not MAJOR.MINOR.PATCH: '$current'"
tag="v$current"

release="false"
version="$current"
chosen="none"
reason=""

if ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
  [ "$(changelog_version)" = "$current" ] ||
    die "version $current is not tagged, and the newest $changelog section is $(changelog_version); they must agree"
  release="true"
  reason="version $current has no tag yet; releasing it as it stands"
elif git log -1 --format=%s | grep -q -E '^Release [0-9]+\.[0-9]+\.[0-9]+$'; then
  reason="HEAD is a release commit"
else
  git merge-base --is-ancestor "$tag" HEAD ||
    die "tag $tag is not an ancestor of HEAD; cannot tell what changed since it"
  if git diff --quiet "$tag" HEAD -- skills .claude-plugin; then
    reason="nothing under skills/ or .claude-plugin/ changed since $tag"
  else
    chosen="$level"
    if [ "$chosen" = "auto" ]; then
      messages="$(git log --format=%B "$tag..HEAD")"
      if printf '%s\n' "$messages" | grep -q -i -E '^Release:[[:space:]]*major[[:space:]]*$'; then chosen="major"
      elif printf '%s\n' "$messages" | grep -q -i -E '^Release:[[:space:]]*minor[[:space:]]*$'; then chosen="minor"
      else chosen="patch"; fi
    fi
    IFS=. read -r major minor patch <<EOF
$current
EOF
    case "$chosen" in
      major) version="$((major + 1)).0.0" ;;
      minor) version="$major.$((minor + 1)).0" ;;
      patch) version="$major.$minor.$((patch + 1))" ;;
    esac
    if git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
      die "tag v$version already exists"
    fi
    release="true"
    reason="$chosen bump from $current"
  fi
fi

# --- edits -----------------------------------------------------------------

if [ "$release" = "true" ] && [ -z "$dry_run" ]; then
  if [ "$version" != "$current" ]; then
    set_skill_version "$version"
    add_changelog_section "$version" "$today" "$tag"
  fi
  set_plugin_version "$version"
fi

report() {
  printf 'release=%s\n' "$release"
  printf 'reason=%s\n' "$reason"
  printf 'version=%s\n' "$version"
  printf 'tag=v%s\n' "$version"
  printf 'previous=%s\n' "$current"
  printf 'level=%s\n' "$chosen"
}
report
if [ -n "${GITHUB_OUTPUT:-}" ]; then report >> "$GITHUB_OUTPUT"; fi
