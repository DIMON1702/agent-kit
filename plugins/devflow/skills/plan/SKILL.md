---
name: plan
description: Research the code and write PLAN.md - small ordered steps, each with its own check. For large tasks also feature_list.json. Needs an approved SPEC.md.
argument-hint: [task-folder]
disable-model-invocation: true
---
Task folder: `docs/tasks/$ARGUMENTS` if given, else the one in `docs/tasks/CURRENT`. Stop if SPEC.md is missing or not `Status: approved`.

Do not edit production code in this phase.

1. Ask the `devflow:explorer` subagent for a map of the code this spec touches: files, patterns to copy, consumers of changed contracts, existing tests.
2. If the map shows the spec can't work as written (a contract it would break, a constraint it ignores) or a much simpler route exists, raise a Concern with a recommendation before writing the plan, and wait for the user.
3. If a step has a real design choice left, send it to the `devflow:architect` subagent with the spec path.
4. Write `PLAN.md`:

   ```markdown
   # Plan: <title>
   Status: draft
   ## Approach (5–10 lines; link ADRs)
   ## Files to change
   ## Steps
   1. <step> — touches: <files> — check: <exact command or observable result> — covers: AC1, EC2
   2. …
   ## Migrations / contract changes (order of deployment)
   ## Risks and how we will notice
   ## Test strategy (acceptance in tests/acceptance: end-to-end / property / differential; unit; manual)
   ```
   Steps are small enough to finish and verify in one go (roughly under an hour of work each). Every step has a check that comes back pass/fail. Order steps so the tree is green after each one.
5. If there are more than ~8 steps or the work will span several sessions, also write `feature_list.json`: one entry per acceptance criterion/feature `{ "id", "description", "steps": [...], "passes": false }`. Implementation may only flip `passes`, never delete or rewrite entries.
6. If parts of the work are independent and large, add `## Parallel threads` to PLAN.md: one thread per part, the files each touches, and its done condition (`scripts/check.sh` passes and the verify skill was followed, with the output in the report). Run at most three at a time, and never two that touch the same files. The user can run them as Project threads or one `claude --cloud "<thread prompt>"` each. Cloud threads may not load this repo's deny rules and hooks, so CI and branch protection are what actually guard them; put the off-limits files in each thread's prompt too.
7. Present the plan in a few lines and ask the user to approve or correct it. This is the cheapest point to catch a wrong assumption. On approval set `Status: approved` and append to PROGRESS.md.

End with: "Next: `/clear`, then `/devflow:tests`". Write in the user's language.
