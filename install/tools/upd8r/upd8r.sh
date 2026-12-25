#!/usr/bin/env bash
cat <<'BANNER'

░██     ░██                   ░██  ░██████  ░█████████
░██     ░██                   ░██ ░██   ░██ ░██     ░██
░██     ░██ ░████████   ░████████ ░██   ░██ ░██     ░██
░██     ░██ ░██    ░██ ░██    ░██  ░██████  ░█████████
░██     ░██ ░██    ░██ ░██    ░██ ░██   ░██ ░██   ░██
 ░██   ░██  ░███   ░██ ░██   ░███ ░██   ░██ ░██    ░██
  ░██████   ░██░█████   ░█████░██  ░██████  ░██     ░██
            ░██
            ░██

BANNER

echo "🚀 Running Upd8R to keep your working environment up to date!"

MAX_WIDTH=50
CURRENT_WIDTH="$(tput cols 2>/dev/null || echo 80)"
COLUMNS=$(( CURRENT_WIDTH > MAX_WIDTH ? MAX_WIDTH : CURRENT_WIDTH ))
printf '%*s\n' "${COLUMNS}" '' | tr ' ' =

# Resolve symlinks so the global `upd8r` command finds its plugins
SELF="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPTS_DIR="$(dirname "$SELF")/plugins.d"

if [[ ! -d "$SCRIPTS_DIR" ]]; then
  echo "❌ Plugins directory not found: $SCRIPTS_DIR" >&2
  exit 1
fi

# An upgrade interrupted by a full disk leaves broken packages behind
MIN_FREE_GB="${UPD8R_MIN_FREE_GB:-10}"
FREE_GB="$(( $(df -Pk "$HOME" | awk 'NR==2 {print $4}') / 1048576 ))"
if (( FREE_GB < MIN_FREE_GB )); then
  echo "❌ Only ${FREE_GB} GB free, ${MIN_FREE_GB} GB required. Run 'mo analyze' to see what takes space." >&2
  exit 1
fi

failed=()
shopt -s nullglob
for script in "$SCRIPTS_DIR"/*; do
  if [[ -f "$script" && -x "$script" ]]; then
    "$script" "$@" || failed+=("$(basename "$script")")
  fi
done

if (( ${#failed[@]} )); then
  echo "❌ Failed: ${failed[*]}" >&2
  exit 1
fi
echo "✅ All updates finished."
