#!/usr/bin/env bash
# Stop hook: Claude keeps working while the check fails.
# Mode comes from DEVFLOW_STOP_CHECK:
#   fast (default): `make check-fast` (lint + typecheck), only when code outside docs/ has uncommitted changes.
#                   Tests are left out on purpose: failing tests are expected during TDD, planning turns
#                   shouldn't pay for a test run, and hooks run outside the sandbox.
#   full:           `scripts/check.sh` on every stop. For unattended cloud threads whose definition of done
#                   is "check.sh passes"; set it in the cloud environment's variables.
#   off:            no check.
# Exit codes: 0 = done, 2 = keep working (stderr goes to Claude). Anything else counts as a broken hook,
# so every path below ends in 0 or 2.
# After 3 failed tries in a row it lets Claude stop with a visible message, so it cannot loop forever;
# CI still has to pass before merge.
set -uo pipefail

input="$(cat)"
mode="${DEVFLOW_STOP_CHECK:-fast}"
[ "$mode" = "off" ] && exit 0
project="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cd "$project" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

session="$(printf '%s' "$input" | jq -r '.session_id // "default"' 2>/dev/null)"
tries_file="${TMPDIR:-/tmp}/devflow-stop-tries-${session:-default}"
log="${TMPDIR:-/tmp}/devflow-check-${session:-default}.log"

if [ "$mode" = "full" ]; then
  if [ -f scripts/check.sh ]; then
    name="scripts/check.sh"; run() { bash scripts/check.sh; }
  else
    name="make check"; run() { make -s check; }
  fi
else
  [ -f Makefile ] && make -n check-fast >/dev/null 2>&1 || exit 0
  [ -n "$(git status --porcelain -- . ':(exclude)docs' 2>/dev/null)" ] || exit 0
  name="make check-fast"; run() { make -s check-fast; }
fi

if run >"$log" 2>&1 </dev/null; then
  rm -f "$tries_file"
  exit 0
fi

echo try >> "$tries_file"
if [ "$(wc -l < "$tries_file")" -gt 3 ]; then
  rm -f "$tries_file"
  echo "{\"systemMessage\": \"devflow: $name still fails after three tries. Claude stopped; run it yourself before merging.\"}"
  exit 0
fi

{
  echo "devflow: $name failed:"
  tail -n 80 "$log" | tail -c 8000
  echo "Fix it before finishing. If a check is wrong or you can't reach something it needs, don't work around it: say what's blocking you."
} >&2
echo "Checks failed"
exit 2
