#!/usr/bin/env bash
set -euo pipefail

# Node is managed by mise: use the npm already in PATH
if ! command -v npm >/dev/null 2>&1; then
  echo "📦 -- npm: not found"
  echo ""
  exit 0
fi

echo "📦 -- npm global packages"
echo "   npm version: $(npm --version)"

# npm outdated exits 1 when packages are outdated — suppress to avoid aborting set -e
outdated_before=$(npm outdated -g --parseable 2>/dev/null || true)

npm update -g

if [[ -n "$outdated_before" ]]; then
  echo "   Updated packages:"
  echo "$outdated_before" | awk -F: '{print "   •", $5}' | sort -u
else
  echo "   All global packages are up to date."
fi

echo ""
