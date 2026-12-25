#!/usr/bin/env bash
if hash composer 2>/dev/null; then
  echo "🎼 -- Composer"
  if [[ -f "$(composer config --global home 2>/dev/null)/composer.json" ]]; then
    composer global update || exit 1
  else
    echo "   No global Composer packages."
  fi
  echo ""

  if [[ $1 == "cleanup" ]]; then
    echo "🌬 -- Cleaning concert hall"
    composer clearcache
  fi
fi
