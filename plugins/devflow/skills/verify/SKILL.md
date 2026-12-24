---
name: verify
description: Full verification with evidence - scripts/check.sh plus the running app exercised against every acceptance criterion, by the verifier subagent. Produces VERIFY.md.
argument-hint: [task-folder]
disable-model-invocation: true
---
Task folder: `docs/tasks/$ARGUMENTS` if given, else the one in `docs/tasks/CURRENT`.

1. Delegate to the `devflow:verifier` subagent with the task folder path. It runs `scripts/check.sh` and follows the project's `.claude/skills/verify/SKILL.md` to run and check the app.
2. Write `VERIFY.md` from its report: date, commit SHA (`git rev-parse --short HEAD`), each check and each acceptance criterion with PASS / FAIL / BLOCKED, the command, and the decisive output lines. Copy the evidence rather than summarising it as "all good".
3. Any FAIL: list them, append to PROGRESS.md, and end with "Next: `/devflow:implement` to fix: <items>".
4. Any BLOCKED: tell the user what is missing (service, network, credentials). Don't work around it.
5. All PASS: append to PROGRESS.md and end with "Next: `/devflow:review`".

If the project has no `.claude/skills/verify/SKILL.md` yet, say so and offer to write one with the user: how to start the app, which URLs or commands prove it works, what to stop afterwards.
