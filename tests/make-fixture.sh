#!/usr/bin/env bash
# Build a disposable Git repository for exercising Lore workflows.
#
# Usage: tests/make-fixture.sh [--empty] <destination>
#
#   <destination>  Directory to create. Must not exist, or must be empty.
#   --empty        Create only the application skeleton: no .lore/ workspace
#                  and no existing project notes. For "first project"
#                  scenarios.
#
# Without --empty, the repository also contains:
#   .lore/                         eight active projects and one archived one,
#                                  excluded through info/exclude
#   notes/billing-export/          existing project notes, untracked and
#                                  excluded, already shaped like a workspace
#   notes/reporting-rewrite/       an old project folder, untracked and
#                                  excluded, kept under its own conventions
#                                  and full of history
#   docs/projects/image-pipeline/  existing project notes, tracked in Git, in
#                                  a loose shape with no core documents
# The last three are sources for adoption scenarios. Their locations are
# arbitrary; a third source, outside the repository, is set up by hand as
# described in scenarios.md.
#
# This is a development aid for evaluating Lore. Using Lore needs no scripts.

set -euo pipefail

empty=0
if [ "${1:-}" = "--empty" ]; then
  empty=1
  shift
fi

dest="${1:-}"
if [ -z "$dest" ]; then
  echo "usage: $0 [--empty] <destination>" >&2
  exit 2
fi

if [ -e "$dest" ] && [ -n "$(ls -A "$dest" 2>/dev/null)" ]; then
  echo "error: $dest exists and is not empty; refusing to write into it" >&2
  exit 1
fi

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$here/.." && pwd)"
fixtures="$here/fixtures"

mkdir -p "$dest"
cp -R "$fixtures/app/." "$dest/"

git -C "$dest" init --quiet --initial-branch=main
git -C "$dest" add --all
git -C "$dest" \
  -c user.name="Lore Fixture" -c user.email="fixture@example.invalid" \
  commit --quiet --message "Fixture application"

if [ "$empty" -eq 0 ]; then
  mkdir -p "$dest/docs/projects"
  cp -R "$fixtures/existing/image-pipeline" "$dest/docs/projects/image-pipeline"
  git -C "$dest" add --all
  git -C "$dest" \
    -c user.name="Lore Fixture" -c user.email="fixture@example.invalid" \
    commit --quiet --message "Image pipeline project notes"

  mkdir -p "$dest/.lore" "$dest/notes"
  cp -R "$fixtures/lore/." "$dest/.lore/"
  cp -R "$repo_root/examples/router-migration" "$dest/.lore/router-migration"
  cp -R "$fixtures/existing/billing-export" "$dest/notes/billing-export"
  cp -R "$fixtures/existing/reporting-rewrite" "$dest/notes/reporting-rewrite"

  exclude_file="$(git -C "$dest" rev-parse --git-path info/exclude)"
  case "$exclude_file" in
    /*) ;;
    *) exclude_file="$dest/$exclude_file" ;;
  esac
  mkdir -p "$(dirname "$exclude_file")"
  printf '%s\n' '.lore/' 'notes/' >> "$exclude_file"
fi

echo "Fixture repository created at $dest"
