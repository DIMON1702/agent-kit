#!/usr/bin/env bash
# One-time setup: replace the OWNER placeholder with your GitHub user or org.
# Usage: scripts/set-owner.sh <github-user-or-org> ["Display Name"]
set -euo pipefail

kit="$(cd "$(dirname "$0")/.." && pwd)"
owner="${1:?usage: set-owner.sh <github-user-or-org> [\"Display Name\"]}"
name="${2:-$owner}"

sed_i() { if sed --version >/dev/null 2>&1; then sed -i "$@"; else sed -i '' "$@"; fi; }

sed_i "s#OWNER/agent-kit#$owner/agent-kit#g" "$kit/template/.claude/settings.json" "$kit/README.md"
sed_i "s#\"name\": \"OWNER\"#\"name\": \"$name\"#g" \
  "$kit/.claude-plugin/marketplace.json" \
  "$kit/plugins/devflow/.claude-plugin/plugin.json"
sed_i "s#@OWNER#@$owner#g" "$kit/template/.github/CODEOWNERS"
sed_i "s#github.com/OWNER#github.com/$owner#g" "$kit/user-settings.example.json"

echo "Owner set to $owner. Commit and push the kit repo as github.com/$owner/agent-kit."
