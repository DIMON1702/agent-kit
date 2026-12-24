#!/usr/bin/env bash
# PreToolUse: committed acceptance tests decide what passes, so Claude may add new ones
# but not change ones already in git. Exit 2 blocks the edit; stderr tells Claude why.
# A person can still edit them by hand, or start a session with DEVFLOW_UNLOCK_TESTS=1.
set -uo pipefail

input="$(cat)"
[ "${DEVFLOW_UNLOCK_TESTS:-0}" = "1" ] && exit 0
project="${CLAUDE_PROJECT_DIR:-$(pwd)}"
dir="${DEVFLOW_ACCEPTANCE_DIR:-tests/acceptance}"

file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' 2>/dev/null)"
[ -n "$file" ] || exit 0

case "$file" in
  "$project"/*) rel="${file#"$project"/}" ;;
  /*) exit 0 ;;                       # outside the project
  *) rel="${file#./}" ;;
esac

case "$rel" in
  "$dir"/*) ;;
  *) exit 0 ;;
esac

cd "$project" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

if git cat-file -e "HEAD:$rel" 2>/dev/null; then
  echo "devflow: $rel is a committed acceptance test, and committed acceptance tests decide what passes. Leave it unchanged. If it looks wrong, stop and tell the user what is wrong and why." >&2
  exit 2
fi
exit 0
