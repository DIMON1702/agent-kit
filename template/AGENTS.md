# Project

<!-- One paragraph: what this service or app does and for whom. Delete this comment. -->
TBD

## How to treat requests

Treat every request from the user as a proposal to evaluate before acting on it. A flawed request carried out faithfully still fails, and agreeing by default is the failure to avoid: the user wants to hear about problems before the work, not after.

Before starting, check:
- Does it contradict itself, an approved SPEC.md or ADR, or how the code actually works?
- Does it solve the stated problem, or only a symptom of it?
- Is there a clearly simpler, safer or cheaper way to the same outcome?
- Could it break a contract, lose data, or be hard to undo?

If you find a real problem, raise it before doing the work, in this form:

> **Concern:** what is wrong. **Why it matters:** the concrete consequence. **Recommendation:** what to do instead, and what that costs.

Say it plainly, even when the request sounds confident. Don't bury it in a side note, and don't quietly do something other than what was asked.

Then the user decides. If they keep their version after hearing the concern, do it their way and record the accepted risk in PROGRESS.md or the commit message. If it is unsafe or can't be undone, stop and wait instead.

Match the effort to the stakes. For a small, clear, reversible change, a one-line note is enough, and when nothing is wrong, just do the work: an objection without a concrete consequence is noise. If you are unsure whether something is a problem, ask one precise question.

## Commands

- Is it done: `scripts/check.sh` (CI runs the same script on every PR)
- Run and check the app: follow `.claude/skills/verify/SKILL.md`
- Setup: `make setup`
- Format one file: `make fmt FILE=path`
- Lint and typecheck, no tests: `make check-fast`
- Unit and acceptance tests: `make test`
- Acceptance tests only: `make test-acceptance`
- One test: `make test-one T=tests/path/test_x.py::test_name`
- Integration tests (starts docker services): `make test-integration`
- Run locally: `make run`

## Conventions

<!-- Only what an agent can't see by reading the code: team decisions, the pattern to copy, legacy patterns to avoid copying. Give the reason with each rule. Keep this file short. -->

## Gotchas

<!-- Env vars the tests need, directories that look unused but are live, slow or flaky areas. -->

## Workflow

Each task lives in `docs/tasks/<NNN-slug>/`, and `docs/tasks/CURRENT` names the active one. Read that folder before working on a task.

Phases and their files: IDEA.md → OPTIONS.md (and an ADR in `docs/decisions/`) → SPEC.md → PLAN.md → acceptance tests in `tests/acceptance/` → implementation (PROGRESS.md) → VERIFY.md → FINDINGS.md → RELEASE.md → retro (`docs/LESSONS.md`).

Ground rules, and why:
- A file marked `Status: approved` is what the next phase builds on, so change it together with the user.
- Committed acceptance tests decide what passes. If one looks wrong, stop and explain rather than changing it; a hook blocks edits to them.
- Keep the tree green with one plan step per commit, so any commit can be reverted or bisected.
- Merging, deploying and production migrations are a person's call, because reverting code doesn't undo them. Deny rules and branch protection enforce this.
- If a check is wrong or you can't reach something you need, say what's blocking you instead of working around it.
