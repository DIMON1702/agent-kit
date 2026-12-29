# Changelog

Bump `version` in `plugins/devflow/.claude-plugin/plugin.json` with every change to the plugin, or projects keep their cached copy.

## 0.2.1 — 2026-12-29

Plugin
- Claude can now start the phase skills itself when they fit the task: `disable-model-invocation` is removed from all of them except `release`, `retro` and `harvest`. The approval stops inside the phases are unchanged. Cost: the descriptions of these 11 skills are now in the context of every session.
- `/devflow:status` no longer sets `model: haiku`, so that calling it in the middle of a task doesn't change the model for the work that follows.
- Fix: `protect-acceptance-tests` did not recognise Windows paths (`C:\repo\...`) and let edits to committed acceptance tests through.

## 0.2.0 — 2026-12-18
Follows Anthropic's "Rethinking Claude Code best practices" (2026-12-16): best practice moves from the prompt to the setup.

Plugin
- Critical analysis of requests: a rule in the template's AGENTS.md ("How to treat requests": evaluate before acting, raise Concern → Why it matters → Recommendation, the user decides, effort scaled to stakes), used by start, brainstorm (new "Challenge to the request" section), spec (contradiction cross-check), plan and the architect agent.
- New optional skill `/devflow:grill`: questions one at a time until nothing decision-changing is open, challenges vague or contradictory answers, keeps GRILL.md, ends with a confirmed summary.
- New skill `/devflow:quick`: small-fix track (check the request, failing test, fix, check, commit) with a rule for when to switch to the full flow. Replaces the "skip phases" advice, which the phase gates didn't allow.
- Stop hook: `DEVFLOW_STOP_CHECK=fast|full|off` (default fast = `make check-fast` on uncommitted code changes; full = `scripts/check.sh` on every stop, for unattended cloud threads). Three failed tries in a row release Claude with a visible message; every failure path exits 0 or 2, since other codes count as a broken hook.
- One severity scale (Important / Nit) for both reviewers.
- `/devflow:implement`: "fix until it passes" no longer contradicts the two-attempt limit.
- New hook `protect-acceptance-tests`: committed tests under `tests/acceptance/` can't be edited by Claude; new ones can be added.
- Removed the `guard-paths` hook and `.devflow/protected.txt`: native `Edit(...)` deny rules do the same job, before the auto-mode classifier.
- Hooks use `command` + `args` with explicit timeouts.
- New agent `finding-checker`: confirms or rejects each review finding before it is fixed.
- `reviewer` reads the repo's `REVIEW.md`, needs file:line evidence, flags patterns, caps nits at five.
- `test-designer` writes acceptance tests in `tests/acceptance/` and picks end-to-end, property or differential tests by risk.
- `verifier` runs `scripts/check.sh`, follows the project's verify skill, reports BLOCKED instead of working around missing services.
- `/devflow:tests` stops for the user's review before committing.
- `/devflow:review`: reviewers → finding-checker → fixes, one round. Artifact renamed REVIEW.md → FINDINGS.md (the root `REVIEW.md` now holds review instructions).
- `/devflow:release`: risk tier, `/autofix-pr`, stops at a green PR.
- `/devflow:plan`: optional parallel-thread plan for Projects or `claude --cloud`.
- `/devflow:retro`: lessons go to the strongest fitting place (deny rule, check.sh, REVIEW.md, ...); suggests `/doctor prompt-audit`.
- New skill `/devflow:harvest`: mines the last 50 merged PRs for repeated bugs.
- Instructions rewritten as plain sentences with reasons, without all-caps emphasis.

Template
- `.claude/settings.json`: deny rules for irreversible git and GitHub commands, secret reads, and edits to the files that decide what passes. `ask` rules moved to your own settings (`user-settings.example.json`).
- New: `scripts/check.sh`, `.github/workflows/check.yml`, `.github/CODEOWNERS`, `REVIEW.md`, `.claude/skills/verify/SKILL.md`, `tests/acceptance/`.
- Makefile: `setup` installs uv if missing; `check` = check-fast + tests; new `test-acceptance`.
- AGENTS.md: ground rules with reasons; `scripts/check.sh` is the definition of done.

Kit
- New `user-settings.example.json`: autoMode, sandbox, personal ask/deny rules.

### Moving a 0.1.0 project to 0.2.0
1. `/plugin marketplace update agent-kit` in the project.
2. Re-run `scripts/new-project.sh <project>`: it only adds missing files (check.sh, CI, CODEOWNERS, REVIEW.md, verify skill).
3. By hand: replace `.claude/settings.json` permissions with the new deny list (drop the old `ask` block), delete `.devflow/`, add `test-acceptance` and the new `setup`/`check` recipes to the Makefile, rename task `REVIEW.md` files to `FINDINGS.md` if you want `/devflow:status` to see them.
4. Set up branch protection on `main` with the `check` job required.

## 0.1.0 — 2026-12-08
- Phase skills: start, brainstorm, spec, plan, tests, implement, verify, review, release, retro, status.
- Subagents: explorer, architect, test-designer, reviewer, security-reviewer, verifier.
- Hooks: protected paths guard, format on edit, `make check-fast` on Stop, task context on session start.
- Project template: AGENTS.md + CLAUDE.md, Makefile contract, permissions, protected paths.
