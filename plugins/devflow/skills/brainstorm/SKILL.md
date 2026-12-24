---
name: brainstorm
description: Explore the problem and compare solution options with the user, stress-tested by the architect subagent. Produces OPTIONS.md and an ADR for the chosen direction.
argument-hint: [task-folder]
disable-model-invocation: true
---
Task folder: `docs/tasks/$ARGUMENTS` if an argument was given, otherwise the folder named in `docs/tasks/CURRENT`. If neither exists, stop and suggest `/devflow:start`.

Goal: leave this phase with one chosen direction the user agrees with, and the reasons written down. No production code in this phase.

1. Read IDEA.md (and GRILL.md if the idea was grilled). Ask only about gaps that would change which option wins: a few multiple-choice questions at a time (AskUserQuestion when available). If the idea is big or fuzzy and wasn't grilled, suggest `/devflow:grill` rather than running a long interview here. Update IDEA.md as you go.
2. Challenge the request itself before generating options: is the problem framed right, is it worth solving now, would not building it (or configuring something existing) be better? Raise any real problem as a Concern with a recommendation, following AGENTS.md "How to treat requests".
3. Use the `devflow:explorer` subagent if the codebase matters to the options: what exists, what the change would touch. Ask it for a short map only.
4. Draft 2–4 genuinely different options, including the simplest thing that could work and, if relevant, "don't build it / buy / configure". For each: how it works (3–5 lines), effort (S/M/L), risks, reversibility.
5. Send the options and IDEA.md path to the `devflow:architect` subagent for a skeptical comparison. Fold its findings in; keep its disagreements visible.
6. Write `OPTIONS.md`:

   ```markdown
   # Options: <title>
   Status: draft
   ## Challenge to the request
   <concerns about the framing, and what the user decided about each; "none" if there were none>
   ## Option A — <name>
   How / Effort / Risks / Reversibility
   ## Option B — …
   ## Comparison
   | | A | B | C |  (criteria rows: fit, effort, risk, reversibility, ops cost)
   ## Recommendation
   <one option, the strongest reason, the main accepted risk>
   ## Spikes worth doing first
   ```
7. Ask the user to choose. When they do, set `Status: approved`, record the choice under `## Decision`, and if the decision is hard to reverse or cross-cutting, write `docs/decisions/NNNN-<slug>.md` (ADR: Context, Decision, Consequences, Alternatives considered).
8. Append to PROGRESS.md: `- <date> brainstorm: chose <option>`.

End with: the decision in one line, and "Next: `/clear`, then `/devflow:spec`". Write documents in the user's language.
