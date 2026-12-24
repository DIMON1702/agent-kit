#!/usr/bin/env bash
# The single definition of "done": CI runs it on every PR, the devflow Stop hook runs it in cloud sessions,
# and agents report its output. It has to work from a fresh clone on Ubuntu.
# Keep it fast; move slow suites to separate CI jobs.
set -euo pipefail
cd "$(dirname "$0")/.."

make setup
make check

# Integration tests need docker; start services only when they can run.
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  make test-integration
elif [ "${REQUIRE_INTEGRATION:-0}" = "1" ]; then
  echo "check.sh: docker is unavailable but REQUIRE_INTEGRATION=1" >&2
  exit 1
else
  echo "check.sh: integration tests skipped (no docker here); CI runs them"
fi
