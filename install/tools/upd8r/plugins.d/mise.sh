#!/usr/bin/env bash
# Upgrading a runtime drops its global packages, so save them first and
# reinstall them when the runtime version changed.
set -uo pipefail
command -v mise >/dev/null 2>&1 || exit 0

cd "$HOME" || exit 1 # use the global config, not a project's
STATE_DIR="$HOME/.local/state/upd8r"
mkdir -p "$STATE_DIR"
status=0

# "Python 3.12.1" and "ruby 3.3.1 (...)" have the version second, node has it alone
version_of() { mise exec -- "$1" --version 2>/dev/null | awk '{print (NF > 1) ? $2 : $1}'; }

list_packages() {
  local root dir name
  case "$1" in
    python) mise exec -- python -m pip freeze ;;
    ruby) mise exec -- ruby -e 'Gem::Specification.reject(&:default_gem?).each { |s| puts "#{s.name}:#{s.version}" }' ;;
    node)
      root="$(mise exec -- npm root -g)" || return 1
      for dir in "$root"/* "$root"/@*/*; do
        name="${dir#"$root"/}"
        [[ -f "$dir/package.json" && "$name" != npm && "$name" != corepack ]] || continue
        # Linked local packages are reinstalled from their real path
        if [[ -L "$dir" ]]; then readlink -f "$dir"; else echo "$name"; fi
      done
      ;;
  esac
}

restore_packages() {
  # pnpm and yarn are Corepack shims living inside the Node install
  if [[ "$1" == node ]]; then mise exec -- corepack enable || return 1; fi
  [[ -s "$2" ]] || return 0
  case "$1" in
    python) mise exec -- python -m pip install -r "$2" ;;
    ruby) tr '\n' '\0' < "$2" | xargs -0 mise exec -- gem install --conservative --no-document ;;
    node) tr '\n' '\0' < "$2" | xargs -0 mise exec -- npm install -g ;;
  esac
}

echo "⚙️ -- mise"
mise self-update --yes || status=1

before=()
for tool in python ruby node; do
  version="$(version_of "$tool")"
  [[ -n "$version" ]] || continue
  if ! list_packages "$tool" > "$STATE_DIR/$tool-$version.txt"; then
    echo "❌ Cannot list $tool packages, not upgrading mise tools." >&2
    exit 1
  fi
  before+=("$tool=$version")
done

echo "🌬 -- Upgrading mise tools"
mise upgrade --yes || status=1

for entry in ${before[@]+"${before[@]}"}; do
  tool="${entry%%=*}"
  old="${entry#*=}"
  [[ "$(version_of "$tool")" != "$old" ]] || continue
  saved="$STATE_DIR/$tool-$old.txt"
  echo "📦 -- Restoring $tool global packages"
  if ! restore_packages "$tool" "$saved"; then
    echo "❌ Restore failed, package list kept in $saved" >&2
    status=1
  fi
done

echo ""
exit "$status"
