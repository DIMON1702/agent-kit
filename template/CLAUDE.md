@AGENTS.md

## Claude Code

- Task phases are the `devflow` plugin's commands: `/devflow:start`, `brainstorm`, `spec`, `plan`, `tests`, `implement`, `verify`, `review`, `release`, `retro`. Small fixes go through `/devflow:quick`; `/devflow:grill` questions a big or fuzzy idea until it is clear; `/devflow:status` shows where a task stands.
- Run `/clear` between phases: each phase reads its inputs from the task folder, not from chat history.
- Wide codebase searches go to the `devflow:explorer` subagent; ask it for a short map.
