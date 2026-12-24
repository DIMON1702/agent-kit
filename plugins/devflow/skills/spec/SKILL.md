---
name: spec
description: Turn the chosen direction into SPEC.md with testable acceptance criteria, edge cases and explicit out-of-scope.
argument-hint: [task-folder]
disable-model-invocation: true
---
Task folder: `docs/tasks/$ARGUMENTS` if given, else the one in `docs/tasks/CURRENT`.

Read IDEA.md and, if present, OPTIONS.md (the `## Decision`) and linked ADRs. If OPTIONS.md exists but is not approved, stop and say so.

Interview the user only about what changes behaviour and is not answered yet: limits, error behaviour, who is allowed to do what, compatibility, data retention. Prefer multiple-choice questions. Do not ask about things the code can answer; check the code (or ask the `devflow:explorer` subagent) instead.

Write `SPEC.md`:

```markdown
# Spec: <title>
Status: draft
## Problem (2–3 lines, link IDEA.md)
## Scope
## Acceptance criteria
- AC1: Given … when … then …   (each one observable and testable; numbered)
## Edge cases
- EC1: …
## Out of scope
## Constraints
<API/event/DB contracts that must stay compatible, performance budgets, security requirements>
## Rollout and rollback
<feature flag? migration order? how to undo>
## How to check by hand
```

Before showing it, cross-check the draft: criteria against each other, against the constraints, against the chosen option and ADRs, and against how the code works today. When two of them can't both hold, don't pick a side silently: raise a Concern with a recommendation (AGENTS.md "How to treat requests") and let the user resolve it.

Rules: every criterion must be checkable by a test or a command; split any criterion with "and". No implementation details unless they are constraints. Mark anything still unknown as an open question instead of inventing it.

Show the user a short summary (criteria count, open questions). When they approve, set `Status: approved` and append to PROGRESS.md.

End with: "Next: `/clear`, then `/devflow:plan`". Write in the user's language.
