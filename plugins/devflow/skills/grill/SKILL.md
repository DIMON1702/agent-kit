---
name: grill
description: Optional deep questioning of an idea or plan - one question at a time until nothing that would change what gets built is unclear, challenging weak answers, then a confirmed summary. For big or fuzzy tasks; skip it for small fixes.
argument-hint: [task-folder | the idea in your own words]
disable-model-invocation: true
---
Subject: if $ARGUMENTS names a folder in `docs/tasks/`, that task; if it is free text, that idea; if empty, the task in `docs/tasks/CURRENT`. For a task, read whichever of IDEA.md, OPTIONS.md, SPEC.md exist.

Goal: a shared understanding in which no open question would change what gets built, what it costs or how it can fail. That is the stop condition, not a number of questions.

Prepare:
- Answer from the code whatever the code can answer (directly or through `devflow:explorer`). Ask the user only what lives in their head: intent, priorities, constraints, trade-offs they accept.
- List the open questions and rank them by how much the answer would change the design, cost or risk. For a task, keep the list and the answers in `GRILL.md` in the task folder, so the session can be cleared and resumed.

Ask:
- One question at a time, the most decision-changing first. Use AskUserQuestion when available: 2–4 options, your recommended answer first with a one-line reason, so a good default costs the user one click.
- Check each answer against earlier answers, the task files and the code. If it contradicts something, or stays vague ("fast", "secure", "later", "like the other service"), say which part and ask a follow-up that pins it down: a number, an example, a boundary.
- Cover breadth before depth, skipping what doesn't apply: the problem and who has it; how success is measured; scope and non-goals; edge cases and failure behaviour; contracts, data, performance, security and operations; alternatives, including not building it; rollout and how to undo it.
- If the idea itself turns out flawed, stop asking around it and raise a Concern with a recommendation (AGENTS.md "How to treat requests").
- The user can say "enough" at any time. Then stop and list what is still open, with the assumption you would make for each.

Finish:
1. Summarise in the user's language: decisions, assumptions (marked as such), open questions, top risks, and your recommended next step.
2. Ask the user to confirm or correct the summary.
3. For a task, fold the confirmed result into IDEA.md (or SPEC.md if the task is past the spec), and append to PROGRESS.md: `- <date> grill: N questions, key decisions: …`.
