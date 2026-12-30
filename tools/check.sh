#!/usr/bin/env bash
# Runs every check. Stops at the first one that fails.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

stylua --check WowWishlist tests
luacheck WowWishlist tests
lua-language-server --check . --checklevel=Warning
busted --lua=/usr/bin/lua5.1 tests
