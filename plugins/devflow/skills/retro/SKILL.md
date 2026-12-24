---
name: retro
description: Close the task and turn what was learned into durable improvements - for this project and for the agent-kit framework itself.
argument-hint: [task-folder]
disable-model-invocation: true
---
Task folder: `docs/tasks/$ARGUMENTS` if given, else the one in `docs/tasks/CURRENT`.

1. Read PROGRESS.md, FINDINGS.md, VERIFY.md and `git log` for the task branch. Ask the user, in one question, what went well, what was painful and what they had to correct more than once.
2. Keep only lessons that would change what an agent does next time. Drop one-off incidents and fixes for problems the current model no longer has.
3. Put each lesson in the lightest place that still guarantees enough. Prefer enforcement over instructions when breaking the rule once would be costly:

   | If the lesson is… | It goes to |
   |---|---|
   | a fact about this repo the agent can't see in the code | `AGENTS.md`, written as a plain sentence with its reason |
   | a rule for one part of the code | `.claude/rules/<topic>.md` with `paths:` |
   | something a linter, type checker or test can catch | that tool's config or a test |
   | an action that can't be undone | a deny rule in `.claude/settings.json` |
   | a check that has to pass every time | `scripts/check.sh` (runs in the Stop hook in the cloud and in CI) |
   | a recurring kind of bug reviewers should look for | a line in `REVIEW.md` |
   | a repeatable procedure | a skill (project, or the kit if universal) |
   | a better phase prompt or agent instruction | the kit: `plugins/devflow/...` |

4. Append the lessons to `docs/LESSONS.md` (date, task, lesson, where it went) and apply the project-level changes after the user agrees. Deny rules protect `.claude/settings.json`, `scripts/check.sh`, `Makefile`, `REVIEW.md` and `.github/`; for those, show the user the exact change to make by hand.
5. Universal lessons go to `docs/tasks/<task>/KIT-PROPOSALS.md`: target file in the agent-kit repo, the exact text, and why. Remind the user to apply it there, bump `version` in `plugins/devflow/.claude-plugin/plugin.json` and push.
6. Instruction hygiene: when adding a line, look for one to remove. If the model changed since the last retro, or `AGENTS.md`/skills grew, suggest `/doctor prompt-audit`; it lists instructions the current model no longer needs and changes nothing until the user agrees. `/context` shows how much space the instruction files take.
7. Mark the task done in PROGRESS.md and clear `docs/tasks/CURRENT`.

Every few tasks, suggest `/devflow:harvest` to look for patterns across merged PRs.
