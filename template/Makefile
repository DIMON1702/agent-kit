# Makefile contract used by agents, devflow hooks and scripts/check.sh.
# Default recipes are for a Python service with uv, ruff, mypy, pytest and Docker Compose.
# Replace the commands for another stack; keep the target names.

SRC ?= src
FILE ?=
T ?=

.PHONY: setup fmt lint typecheck test test-acceptance test-one test-integration check-fast check run

setup:
	command -v uv >/dev/null 2>&1 || pipx install uv
	uv sync

# Called by the PostToolUse hook after every edit: format one file, ignore non-Python files.
fmt:
	@f="$(or $(FILE),.)"; case "$$f" in *.py|.) uv run ruff format -q "$$f" && uv run ruff check --fix -q "$$f" || true ;; *) : ;; esac

lint:
	uv run ruff check .
	uv run ruff format --check .

typecheck:
	uv run mypy $(SRC)

# Unit and acceptance tests that need no external services.
test:
	uv run pytest -q -m "not integration"

test-acceptance:
	uv run pytest -q tests/acceptance

test-one:
	uv run pytest -q $(T)

# Needs docker; scripts/check.sh runs it when docker is available.
test-integration:
	docker compose up -d --wait
	uv run pytest -q -m integration

# Used by the local Stop hook: fast, deterministic, no tests (failing tests are expected during TDD,
# and hooks run outside the sandbox).
check-fast: lint typecheck

check: check-fast test

run:
	uv run uvicorn app.main:app --reload
