#!/usr/bin/env bash
set -euo pipefail

plugin="${1:-laravel-dev}"
version="${2:-0.3.0}"
repo_root="${3:-$PWD}"

mise plugins link --force "${plugin}" "${repo_root}"

if ! mise ls-remote --prerelease "${plugin}" | tr -d '\r' | grep -qx "${version}"; then
    echo "Laravel CLI ${version} is not listed by ${plugin}." >&2
    exit 1
fi

mise install "${plugin}@${version}"

actual="$(mise exec "${plugin}@${version}" -- laravel --version)"
expected="Laravel CLI ${version}"

if [ "${actual}" != "${expected}" ]; then
    echo "Expected '${expected}', got '${actual}'." >&2
    exit 1
fi

install_dir="$(mise where "${plugin}@${version}")"

if [ ! -x "${install_dir}/bin/laravel" ]; then
    echo "Missing executable: ${install_dir}/bin/laravel" >&2
    exit 1
fi

mise uninstall "${plugin}@${version}"

if mise ls "${plugin}" | tr -d '\r' | awk -v plugin="${plugin}" -v version="${version}" '$1 == plugin && $2 == version { found = 1 } END { exit !found }'; then
    echo "Laravel CLI ${version} is still installed after uninstall." >&2
    exit 1
fi

echo "Laravel CLI ${version}: install, verify and uninstall passed."
