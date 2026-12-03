#!/bin/sh
set -eu

MISE_MINIMUM_RELEASE_AGE=0s
export MISE_MINIMUM_RELEASE_AGE

# Fixed tool versions. Edit these values to change the installed toolchain.
laravel_version="latest"
php_version="8.5"
rust_version="stable"
go_version="1.27"
node_version="26"
pnpm_version="latest"
bun_version="latest"
sqlite_version="latest"
postgresql_version="latest"

global=false
for_php=false
for_rust=false
for_go=false
with_node_npm=false
with_node_pnpm=false
with_bun=false
with_sqlite=false
with_postgresql=false
assume_yes=false

usage() {
  cat <<'EOF'
Install the Laravel CLI and optional development tools with mise.

Usage:
  install.sh [options]

Options:
  --for-php           Install mise-php and PHP for Laravel for PHP.
  --for-rust          Install Rust for Laravel for Rust.
  --for-go            Install Go for Laravel for Go.
  --for-all           Install PHP, Rust, and Go toolchains.
  --with-node-npm     Install Node.js and npm.
  --with-node-pnpm    Install Node.js and pnpm.
  --with-bun          Install Bun.
  --with-sqlite       Install SQLite via conda.
  --with-postgresql   Install PostgreSQL via conda.
  -g, --global        Install the selected toolchains globally instead of locally.
  -y, --yes           Accept the listed commands without prompting.
  -h, --help          Show this help.

The Laravel CLI is always installed in the global mise config with
auto_update enabled. Other tools are written to the nearest project config in
the current directory unless -g is given. Plugin installations are always
user-level in mise.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    -g|--global) global=true ;;
    --for-php) for_php=true ;;
    --for-rust) for_rust=true ;;
    --for-go) for_go=true ;;
    --for-all) for_php=true; for_rust=true; for_go=true ;;
    --with-node-npm) with_node_npm=true ;;
    --with-node-pnpm) with_node_pnpm=true ;;
    --with-bun) with_bun=true ;;
    --with-sqlite) with_sqlite=true ;;
    --with-postgresql) with_postgresql=true ;;
    -y|--yes) assume_yes=true ;;
    -h|--help) usage; exit 0 ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

confirm() {
  prompt=$1
  reply=""

  if [ "$assume_yes" = true ]; then
    return 0
  fi

  if ( : </dev/tty ) 2>/dev/null; then
    printf '%s' "$prompt" >&2
    IFS= read -r reply < /dev/tty || reply=""
  else
    printf '%s' "$prompt" >&2
    IFS= read -r reply || reply=""
  fi

  case "$reply" in
    y|Y|yes|YES|Yes) return 0 ;;
    *) return 1 ;;
  esac
}

if ! command -v mise >/dev/null 2>&1; then
  echo "mise was not found. It is required to install the Laravel CLI and toolchains." >&2
  echo "The official installer runs: curl -fsSL https://mise.run | sh" >&2
  if ! confirm "Install mise now? [y/N] "; then
    echo "Install mise manually: https://mise.jdx.dev/getting-started.html" >&2
    exit 1
  fi
  if ! command -v curl >/dev/null 2>&1; then
    echo "curl is required to install mise automatically." >&2
    exit 1
  fi
  curl -fsSL https://mise.run | sh
  export PATH="$HOME/.local/bin:$PATH"
  if ! command -v mise >/dev/null 2>&1; then
    echo "mise was installed but the mise command is not on PATH." >&2
    echo "Open a new shell or add ~/.local/bin to PATH, then rerun this script." >&2
    exit 1
  fi
fi

install_plugin() {
  plugin_name=$1
  plugin_url=$2

  if ! mise plugins ls | grep -qx "$plugin_name"; then
    mise plugins install "$plugin_name" "$plugin_url"
  fi
}

use_tool() {
  tool_spec=$1

  if [ "$global" = true ]; then
    mise use -g "$tool_spec"
  else
    mise use "$tool_spec"
  fi
}

print_use() {
  if [ "$global" = true ]; then
    echo "  mise use -g $1"
  else
    echo "  mise use $1"
  fi
}

echo "The following mise commands will run:"
echo "  mise plugins install laravel https://github.com/verzly/mise-laravel#stable (only if missing)"
echo "  mise use -g --tool-option auto_update=true laravel@$laravel_version"

if [ "$for_php" = true ]; then
  echo "  mise plugins install php https://github.com/verzly/mise-php#stable (only if missing)"
  print_use "php@$php_version"
fi

if [ "$for_rust" = true ]; then
  print_use "rust@$rust_version"
fi

if [ "$for_go" = true ]; then
  print_use "go@$go_version"
fi

if [ "$with_node_npm" = true ]; then
  print_use "node@$node_version"
fi

if [ "$with_node_pnpm" = true ]; then
  print_use "node@$node_version"
  print_use "pnpm@$pnpm_version"
fi

if [ "$with_bun" = true ]; then
  print_use "bun@$bun_version"
fi

if [ "$with_sqlite" = true ]; then
  print_use "conda:sqlite@$sqlite_version"
fi

if [ "$with_postgresql" = true ]; then
  print_use "conda:postgresql@$postgresql_version"
fi

echo

if ! confirm "Proceed? [y/N] "; then
  echo "Aborted." >&2
  exit 1
fi

install_plugin laravel "https://github.com/verzly/mise-laravel#stable"
mise use -g --tool-option auto_update=true "laravel@$laravel_version"

if [ "$for_php" = true ]; then
  install_plugin php "https://github.com/verzly/mise-php#stable"
  use_tool "php@$php_version"
fi

if [ "$for_rust" = true ]; then
  use_tool "rust@$rust_version"
fi

if [ "$for_go" = true ]; then
  use_tool "go@$go_version"
fi

if [ "$with_node_npm" = true ]; then
  use_tool "node@$node_version"
fi

if [ "$with_node_pnpm" = true ]; then
  use_tool "node@$node_version"
  use_tool "pnpm@$pnpm_version"
fi

if [ "$with_bun" = true ]; then
  use_tool "bun@$bun_version"
fi

if [ "$with_sqlite" = true ]; then
  use_tool "conda:sqlite@$sqlite_version"
fi

if [ "$with_postgresql" = true ]; then
  use_tool "conda:postgresql@$postgresql_version"
fi

echo
echo "Laravel CLI installed."
if [ "$global" = true ]; then
  echo "Verify with: laravel --version"
else
  echo "Verify with: mise exec -- laravel --version"
fi
