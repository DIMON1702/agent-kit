#!/usr/bin/env bash
# Copy the project template into a new or existing project.
# Usage: scripts/new-project.sh <target-dir> [--force]
#   Existing files are kept unless --force is given.
set -euo pipefail

kit="$(cd "$(dirname "$0")/.." && pwd)"
target="${1:?usage: new-project.sh <target-dir> [--force]}"
force="${2:-}"

mkdir -p "$target"
target="$(cd "$target" && pwd)"

if grep -q 'OWNER/agent-kit' "$kit/template/.claude/settings.json"; then
  echo "warning: template still points at OWNER/agent-kit. Run scripts/set-owner.sh <github-user> once in the kit repo." >&2
fi

# Copy file by file; without --force, files that already exist in the project are kept.
(cd "$kit/template" && find . -type f) | while IFS= read -r f; do
  dest="$target/${f#./}"
  if [ "$force" = "--force" ] || [ ! -e "$dest" ]; then
    mkdir -p "$(dirname "$dest")"
    cp "$kit/template/$f" "$dest"
  fi
done

if [ -f "$target/.gitignore" ] && [ -f "$kit/template/.gitignore" ] && [ "$force" != "--force" ]; then
  # Make sure the kit's ignore lines exist even if the project had its own .gitignore.
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    grep -qxF "$line" "$target/.gitignore" || printf '%s\n' "$line" >> "$target/.gitignore"
  done < "$kit/template/.gitignore"
fi

if [ ! -d "$target/.git" ]; then
  git -C "$target" init -q -b main
fi

cat <<EOF
Template copied to $target

Next:
  1. Edit AGENTS.md (Project, Conventions, Gotchas) and the Makefile commands for this stack.
  2. cd $target && claude      # accept the folder trust prompt, then the marketplace/plugin prompt
  3. /plugin                   # check that devflow@agent-kit is installed and enabled
  4. /devflow:start <slug> <problem in your own words>
EOF
