#!/usr/bin/env bash
# PostToolUse: format the file Claude just wrote, via the project's `make fmt FILE=...`.
# Never blocks: formatting problems are left to the lint step.
set -uo pipefail

input="$(cat)"
project="${CLAUDE_PROJECT_DIR:-$(pwd)}"
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)"
[ -n "$file" ] && [ -f "$file" ] || exit 0
[ -f "$project/Makefile" ] || exit 0

cd "$project" || exit 0
# Only if the project defines an `fmt` target.
make -n fmt FILE="$file" >/dev/null 2>&1 || exit 0
make -s fmt FILE="$file" >/dev/null 2>&1 || true
exit 0
