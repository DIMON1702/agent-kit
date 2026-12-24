---
name: status
description: Show where the current task stands - phase, approvals, last progress, next command. Cheap; use at the start of a session.
argument-hint: [task-folder]
disable-model-invocation: true
model: haiku
---
Task folder: `docs/tasks/$ARGUMENTS` if given, else the one in `docs/tasks/CURRENT`. If there is none, list `docs/tasks/` and suggest `/devflow:start`.

Read only the first 3 lines of each artifact (IDEA, OPTIONS, SPEC, PLAN, VERIFY, FINDINGS, RELEASE) to get its Status, plus the last 5 lines of PROGRESS.md and `git status --short | head`.

Reply in at most 8 lines:
- Task and branch
- Phase: the furthest artifact that is approved / done
- Last progress line
- Uncommitted changes, if any
- Next command to run
