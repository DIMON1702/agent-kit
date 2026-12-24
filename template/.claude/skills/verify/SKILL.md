---
name: verify
description: How to run this app and check that a change really works. Follow it before saying a task is done.
---
<!-- Fill this in for the project, then follow it once yourself in a fresh clone. -->

## Start
1. `docker compose up -d --wait` (PostgreSQL, Kafka)
2. `make run`, wait for "Application startup complete" on http://localhost:8000

## Check
- `curl -fsS localhost:8000/health` returns `{"status": "ok"}`
- [The main user flow, as commands with the expected result]
- [For a Kafka change: how to publish a test event and where to see it consumed]

## Stop
- Stop the app, then `docker compose down`

Report each check with its command and output. If something can't start, say what is missing instead of working around it.
