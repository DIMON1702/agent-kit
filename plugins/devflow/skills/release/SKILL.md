---
name: release
description: Prepare the release - PR with evidence, risk tier, rollout and rollback notes, CI followed to green. Stops before merge and deploy.
argument-hint: [task-folder]
disable-model-invocation: true
---
Task folder: `docs/tasks/$ARGUMENTS` if given, else the one in `docs/tasks/CURRENT`.

Preconditions: VERIFY.md all PASS on the current HEAD (re-run `/devflow:verify` if HEAD moved) and no open Important item in FINDINGS.md. If not, stop and say what is missing.

1. Write `RELEASE.md`:
   ```markdown
   # Release: <title>
   ## What changes for users / other services
   ## Contracts touched (API, events, DB) and compatibility
   ## Risk tier: small / ordinary / risky — and why (paths touched, CODEOWNERS)
   ## Deployment order (migrations first? consumers before producers?)
   ## Feature flag / gradual rollout
   ## How to verify in staging and production (signals, dashboards, queries)
   ## Rollback: exact steps and when to trigger them
   ```
   The tier sets how many people review: small (docs, copy) needs none once automated review and CI are green; ordinary needs one; risky needs two. Paths listed in CODEOWNERS decide the tier, not the author.
2. Add a CHANGELOG entry if the project keeps one.
3. Push the branch and open a PR with `gh`. Body: summary, link to SPEC.md, the acceptance-criteria table from VERIFY.md, review outcome, risk tier, rollout and rollback.
4. Follow CI. If a job fails, read its log and fix through small steps. `/autofix-pr` can do this on the PR, except in repos where a PR comment can trigger a deploy.
5. Stop at a green PR. Merging, deploying and production migrations are a person's call: they cannot be undone by reverting code. Deny rules and branch protection enforce this.

Append to PROGRESS.md: PR link and CI status. End with: "After merge and rollout: `/devflow:retro`".
