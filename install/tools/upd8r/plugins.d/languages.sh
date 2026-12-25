#!/usr/bin/env bash
# Languages and tools installed outside Homebrew, mise and rustup.
# Homebrew already covers Go, PHP, Deno, etc.
status=0

if [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]]; then
  echo "☕ -- SDKMAN (Java, Kotlin, Gradle...)"
  # shellcheck source=/dev/null
  source "$HOME/.sdkman/bin/sdkman-init.sh"
  # shellcheck disable=SC2034 # read by sdk, skips its prompts
  sdkman_auto_answer=true
  sdk selfupdate || status=1
  sdk update || status=1
  sdk upgrade || status=1
  echo ""
fi

if [[ -x "$HOME/.bun/bin/bun" ]]; then
  echo "🥟 -- Bun"
  "$HOME/.bun/bin/bun" upgrade || status=1
  echo ""
fi

if [[ -x "$HOME/.local/bin/uv" ]]; then
  echo "🐍 -- uv"
  "$HOME/.local/bin/uv" self update || status=1
  "$HOME/.local/bin/uv" tool upgrade --all || status=1
  echo ""
fi

if command -v go >/dev/null 2>&1; then
  echo "🐹 -- Go tools"
  for bin in "$(go env GOPATH)"/bin/*; do
    [[ -x "$bin" ]] || continue
    # Skip local builds, they have no published version to install
    pkg="$(go version -m "$bin" 2>/dev/null | awk '$1=="path" {p=$2} $1=="mod" && $3!="(devel)" {print p}')"
    [[ -n "$pkg" ]] || continue
    echo "   $pkg"
    go install "$pkg@latest" || status=1
  done
  echo ""
fi

exit "$status"
