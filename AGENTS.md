# Agent guidelines

These instructions apply repository-wide; follow more specific nested guidance.

## Development

Start development on a new branch; merge through a PR. Use Conventional Commits. Obtain explicit authorization before committing, pushing, creating or merging PRs, or releasing.

Write only the code needed to preserve or improve functionality. Reuse helpers; avoid speculative abstractions, dependencies, and unrelated refactors. Match existing style. Keep comments brief, explaining non-obvious intent or constraints. Preserve unrelated changes.

This Lua jdx/mise plugin uses `hooks/` for entry points and `lib/` for implementation. Hooks must stay thin; platform mapping, release resolution, and filesystem normalization belong in `lib/`. Keep Lua 5.1-compatible syntax and use the built-in mise/vfox modules (`http`, `json`, `file`, `cmd`) instead of external runtime dependencies.

Preserve supported Linux, macOS, and Windows paths, mise hook contracts, and the official upstream release contract. The plugin installs a prebuilt CLI; do not add PHP, Composer, Rust, Cargo, Node.js, or a custom binary build system. Do not execute upstream installer scripts. Verify the published SHA-256 checksum for every download and fail when it is missing or malformed.

Update `README.md` when user-facing behavior or the verified upstream contract changes. Do not claim compatibility that has not been tested.

Version discovery uses the generated `cache` branch (`versions.txt`) and falls back to the GitHub API. The cache workflow must merge complete API responses, never replace valid entries with an incomplete response, and must not mirror binaries.

## Validation

Run the unit tests and a real installation through an isolated plugin name:

```sh
lua tests/versions_test.lua
lua tests/platform_test.lua
lua tests/releases_test.lua
lua tests/cache_test.lua
lua tests/installer_test.lua

mise plugins link laravel-dev /path/to/verzly/mise-laravel
mise ls-remote --prerelease laravel-dev
bash .github/scripts/check-laravel-install.sh laravel-dev 0.3.0 "$PWD"
```

CI smoke tests require the PR's `needs-ci` label or a manual dispatch. Installation checks need mise, network access, and the official release assets. No single smoke test proves full platform compatibility. Report the checks run and the remaining gaps.

## Collaboration and releases

Use professional English for code, comments, documentation, commit messages, issues, and PRs. Keep issue and PR descriptions brief: problem or change, rationale, validation; no templated filler.

Dispatch `.github/workflows/release.yml` from the default branch and choose patch, minor, major, or current recovery. The first release from `0.0.0` uses **minor** to reach `0.1.0`. Releases must not run automatically after PRs. Each release creates an immutable `vX.Y.Z` tag and force-updates the single `stable` branch to that release. There are no moving `latest`, `vX`, `vX.Y`, or `next` tags and no prerelease channel. Pin an exact `vX.Y.Z` tag for a fixed plugin version, or use `#stable` for rolling updates. The release workflow uses `GITHUB_TOKEN` by default.

Plugin releases and Laravel CLI releases are independent. Never change `PLUGIN.version` outside the release workflow.
