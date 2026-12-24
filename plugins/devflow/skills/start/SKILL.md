---
name: start
description: Start a new task. Creates the task folder with IDEA.md, points docs/tasks/CURRENT at it and opens a branch.
argument-hint: <short-slug> <problem in your own words>
disable-model-invocation: true
---
Start a new task from: $ARGUMENTS

1. Take the first word as the slug (lowercase, hyphens). Number the task: next free `NNN` in `docs/tasks/` (001, 002, …). Folder: `docs/tasks/NNN-slug/`.
2. Write `docs/tasks/NNN-slug/IDEA.md` using the user's own words; do not invent requirements:

   ```markdown
   # <title>
   Status: draft
   ## Problem
   <what hurts, for whom, how we know>
   ## Desired outcome
   <what is different when this is solved; how we would measure it>
   ## Constraints and context
   <deadlines, tech limits, things that must not change>
   ## Unknowns
   <questions to resolve in brainstorm>
   ```
   Leave a section as `TBD` rather than guessing.
3. Write the folder name (just `NNN-slug`) into `docs/tasks/CURRENT`.
4. If this is a git repo with a clean tree, create and switch to branch `task/NNN-slug`. If the tree is dirty, do not touch git; say so.
5. Append to `docs/tasks/NNN-slug/PROGRESS.md`: `- <date> start: task created`.

6. Read the idea critically, as AGENTS.md "How to treat requests" describes. If it already contradicts itself, aims at a symptom, or has an obviously better alternative, put that in the reply as a Concern with a recommendation. Don't hold back a real problem to keep the start smooth.

Reply in a few lines: the folder, any Concern, what in IDEA.md is still TBD, and the next step:
- `/devflow:grill` if the idea is big, fuzzy or high-stakes and needs questioning first;
- `/devflow:brainstorm` to compare solutions;
- `/devflow:spec` if the solution is already obvious;
- or, if this turns out to be a small fix, `/devflow:quick` instead of the full flow.

Write task documents in the language the user writes in.
