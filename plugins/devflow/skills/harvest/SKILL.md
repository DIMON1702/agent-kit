---
name: harvest
description: Mine recently merged PRs for repeated bugs and review comments, and propose tests, lint rules and REVIEW.md lines that would have caught them. Run locally every few weeks.
argument-hint: [number-of-prs, default 50]
disable-model-invocation: true
---
Number of PRs: $ARGUMENTS if given, otherwise 50. Look at that many recently merged PRs to find what keeps going wrong. Run this on your own machine: `gh pr` does not work in cloud sessions.

1. List them: `gh pr list --state merged --limit <N> --json number,title,url,mergedAt`.
2. For each, gather the signal cheaply: review comments and requested changes (`gh pr view <n> --comments`), follow-up fix commits, and later PRs titled fix/hotfix/revert that touch the same files. Use a script or `devflow:explorer` for the bulk reading, so raw PR text stays out of this conversation.
3. Group into bug classes that appear at least twice (e.g. "consumer not idempotent on retry", "missing tenant filter in query", "timezone-naive datetime").
4. For each class propose the cheapest durable guard, in this order of preference: a test or a property test; a lint or type-check rule; a check in `scripts/check.sh`; a line in `REVIEW.md` ("When X changes, check Y"); a line in `AGENTS.md`.
5. Write `docs/HARVEST-<date>.md`: class → example PRs → proposed guard → exact text or config. Apply nothing until the user picks; deny rules protect `REVIEW.md` and CI files, so those changes are made by hand.
