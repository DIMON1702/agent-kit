---
name: tests
description: Write failing acceptance tests for every criterion and edge case before implementation, stop for the user's review, then commit them so they become the locked contract.
argument-hint: [task-folder]
disable-model-invocation: true
---
Task folder: `docs/tasks/$ARGUMENTS` if given, else the one in `docs/tasks/CURRENT`. Stop if PLAN.md is not `Status: approved`.

Why this phase exists: a vague task like "move auth to the new API" has several wrong results that all look done. Tests written first, from the user's side, turn "done" into something a check can decide. They are also much shorter to review than the final diff.

1. Delegate to the `devflow:test-designer` subagent with the task folder path.
2. Run the command it reports yourself and confirm each new test fails for the stated reason (missing behaviour, not an import error or typo).
3. Read the tests against SPEC.md: every AC and EC covered, tested through public interfaces, the right test type for each risk.
4. Stop and show the user the criterion → test table and the test file paths. This review matters most: after the commit, the tests are locked.
5. After the user approves, commit only the tests and stubs: `test(<slug>): acceptance tests for <title>`. From now on the `protect-acceptance-tests` hook blocks edits to them. If one later turns out wrong, the user changes it by hand.
6. Append to PROGRESS.md: the command that runs these tests, and `- <date> tests: N failing acceptance tests committed`.

End with: "Next: `/clear`, then `/devflow:implement`". Skip this phase only for changes with no testable behaviour (docs, config), and note that in PROGRESS.md.
