---
name: implement
description: Implement the approved plan step by step - change, run the step's check, fix, commit on green, log progress. Resumable across sessions.
argument-hint: [task-folder] [step-number]
disable-model-invocation: true
---
Task folder: from the first argument if it names a folder in `docs/tasks/`, else `docs/tasks/CURRENT`. Optional step number to start from.

Startup (every session, so a fresh context picks up where the last one stopped):
1. Read PLAN.md, SPEC.md (acceptance criteria only), the tail of PROGRESS.md, `feature_list.json` if present, and `git log --oneline -10`.
2. Run the fast check (`make check-fast`). If the tree is already red, fix that first and say so.
3. Pick the first unfinished step (or the given one).

Loop, one step at a time:
1. Make the change the step describes, following patterns PLAN.md names. Stay inside the step; no drive-by refactors.
2. Run the step's check and read the output. If it fails, fix and re-run, up to two fix attempts (see Rules).
3. Run `make check-fast`. Keep the whole tree green.
4. Commit: `<type>(<slug>): <step summary>`. One commit per step.
5. Append to PROGRESS.md: `- <date> step N done — <check command> passed`. Flip `passes` in feature_list.json only after its steps really pass.

Rules:
- The committed acceptance tests are the contract, and a hook blocks edits to them. If a test or the plan looks wrong, stop and tell the user what and why.
- If a check is wrong, or you can't reach something it needs (a service, network, credentials), say what's blocking you instead of working around it.
- If the same failure survives two fix attempts, stop, write what you tried to PROGRESS.md, and ask the user. A fresh approach beats a third patch.
- If the plan turns out wrong (a new step, a different file), update PLAN.md with a short note before continuing.
- Before the context gets long or after several steps, suggest `/clear` and resuming with `/devflow:implement` — PROGRESS.md and git carry the state.

When all steps are done and all task tests pass, end with: "Next: `/devflow:verify`".
