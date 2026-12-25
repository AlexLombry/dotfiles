#!/usr/bin/env bash
set -e
if hash rustup 2>/dev/null; then
    echo "🦀 -- Upgrading rustup itself"
    rustup self update
    echo "🦀 -- Upgrading rust toolchains"
    rustup update
    echo ""
fi