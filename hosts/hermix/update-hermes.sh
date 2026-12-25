#!/usr/bin/env bash
# Update the hermes-agent input and record which release it is based on (hermes-version.json).
# Upstream's flake doesn't know its own version, so Hermes would otherwise report v0.0.0.
# Usage: update-hermes.sh [--stamp-only]   (--stamp-only keeps the locked commit)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."

[[ "${1:-}" == "--stamp-only" ]] || nix flake update hermes-agent

repo=repos/NousResearch/hermes-agent
rev=$(jq -er '.nodes[.nodes.root.inputs["hermes-agent"]].locked.rev' flake.lock)
tag=$(gh api "$repo/releases/latest" --jq .tag_name)
# Commits since the release, as in `git describe`
distance=$(gh api "$repo/compare/$tag...$rev" --jq .ahead_by)

json=$(jq -en --arg rev "$rev" --arg version "${tag#v}" --argjson distance "$distance" \
  '{$rev, $version, $distance}')
printf '%s\n' "$json" | tee hosts/hermix/hermes-version.json
