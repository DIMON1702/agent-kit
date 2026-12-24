---
name: quick
description: Small, clear, reversible change without the full task flow - sanity-check the request, reproduce with a failing test, fix, check, commit. For bug fixes and small tweaks.
argument-hint: <what to change, in your own words>
disable-model-invocation: true
---
Change: $ARGUMENTS

This track fits a change that touches a few files, has an obvious expected result, and is easy to undo. If any of that turns out false along the way (a contract or migration is involved, the expected behaviour is debatable, the fix keeps growing), stop and suggest `/devflow:start`, saying which condition failed: a change like that needs a spec.

1. Sanity-check the request as AGENTS.md "How to treat requests" describes. For a change this size a one-line Concern is enough, and no Concern when nothing is wrong. Ask at most one question, and only if the answer changes the fix.
2. If you are on the default branch, create `fix/<short-slug>` first.
3. Find the code. Use `devflow:explorer` only if the search is broad.
4. If behaviour changes, write a test that reproduces the bug or describes the new behaviour, next to the existing tests for that code. Run it and confirm it fails for the right reason.
5. Make the smallest change that makes it pass. No drive-by refactors.
6. Run the new test, the tests of the touched area and `make check-fast`. If the same failure survives two fix attempts, stop and explain what you tried.
7. Commit the fix together with its test: `<type>: <summary>`.

Reply briefly: what changed (files), the evidence (commands and results), any accepted risk, and anything the user should look at. Suggest `/devflow:review` only if the change touched auth, data access, contracts or migrations.
