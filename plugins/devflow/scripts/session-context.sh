#!/usr/bin/env bash
# SessionStart: print a few lines about the current devflow task. Stdout is added to Claude's context.
set -uo pipefail

cat >/dev/null
project="${CLAUDE_PROJECT_DIR:-$(pwd)}"
current_file="$project/docs/tasks/CURRENT"
[ -f "$current_file" ] || exit 0
task="$(head -n1 "$current_file" | tr -d '[:space:]')"
[ -n "$task" ] || exit 0
dir="$project/docs/tasks/$task"
[ -d "$dir" ] || exit 0

statuses=""
for doc in IDEA OPTIONS SPEC PLAN VERIFY FINDINGS RELEASE; do
  f="$dir/$doc.md"
  [ -f "$f" ] || continue
  s="$(grep -m1 -i '^Status:' "$f" | sed 's/^[Ss]tatus:[[:space:]]*//')"
  statuses="$statuses $doc=${s:-present}"
done

echo "devflow: current task $task —$statuses"
if [ -f "$dir/PROGRESS.md" ]; then
  echo "devflow: last progress: $(grep -v '^[[:space:]]*$' "$dir/PROGRESS.md" | tail -n1)"
fi
echo "devflow: run /devflow:status for the next step."
exit 0
