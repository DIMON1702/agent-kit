---
name: review
description: One round of independent review - correctness and security by fresh read-only subagents, each finding double-checked, then fix the confirmed ones. Produces FINDINGS.md.
argument-hint: [task-folder] [base-branch]
disable-model-invocation: true
---
Task folder: from the first argument if it names a folder in `docs/tasks/`, else `docs/tasks/CURRENT`. Base branch: second argument, else `main`.

Three separate jobs, so nobody grades their own work: fresh agents find problems, another agent checks the findings, and this session fixes them. `REVIEW.md` at the repo root says what failure means here; every reviewer reads it.

1. Save the diff: `git diff $(git merge-base HEAD <base>) -- . ':(exclude)docs/tasks' > docs/tasks/<task>/review.diff`.
2. Run `devflow:reviewer` and `devflow:security-reviewer` in parallel, each with the task folder path. They have not seen this conversation, which is the point.
3. Send all their findings to `devflow:finding-checker`. Keep CONFIRMED, discuss PLAUSIBLE with the user, drop REJECTED.
4. Write `FINDINGS.md`: each finding with severity, source, verdict, and a decision column: fix / won't fix (reason) / follow-up.
5. Fix the confirmed Important findings in this session through small steps (a failing test first when it is a behaviour bug), then run `/devflow:verify` again. Take Nits only when they are cheap.
6. One round. Do not re-run the full review after the fixes; if a fix was large, review only the changed part. Repeated rounds mostly produce new nits.
7. Delete `review.diff` (it is regenerated each time). Append the outcome to PROGRESS.md.

End with: "Next: `/devflow:release`". If the repo has Claude Code Review or the GitHub Action set up, it reviews the PR again from the same `REVIEW.md`.
