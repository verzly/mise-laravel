#!/usr/bin/env bash
set -euo pipefail
script_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
exec "$script_dir/../install/install.sh" --for-rust --with-node-npm --with-bun "$@"
