# Upstream distribution contract

Verified on 2026-12-02 from the official Laravel CLI installer scripts and release metadata. The plugin downloads these artifacts directly; it never executes the installer scripts.

## Source

| Property | Value |
|---|---|
| Release repository | <https://github.com/laravel/cli-releases> |
| Installer script (Unix) | <https://laravel.com/install.sh> |
| Installer script (Windows) | <https://laravel.com/install.ps1> |
| Release metadata API | `https://api.github.com/repos/laravel/cli-releases/releases` |
| Release download base | `https://github.com/laravel/cli-releases/releases/download/v<version>` |
| Release producer | `cargo-dist` 0.34.0 |
| Current stable | `0.3.0`, published 2026-12-01T11:58:14Z |
| Current prerelease | `0.3.0-rc.1`, published 2026-11-30T22:17:35Z |

The upstream installer resolves `APP_VERSION` and the artifact download URL for the release it was generated for. The plugin resolves the same tag and asset names from the GitHub Releases API, but for every requested version.

## Version discovery

- Every GitHub release tag has the form `vX.Y.Z` or `vX.Y.Z-<prerelease>`.
- The plugin strips the leading `v` and returns the bare version to mise.
- Stable versions have no suffix; prereleases preserve their suffix, such as `0.3.0-rc.1`.
- The GitHub Releases API returns the newest release first. The plugin sorts by SemVer and lets mise apply its own prerelease filtering.
- Version discovery is paginated with `per_page=100` and follows the `Link` header while present, up to ten pages.
- A GitHub token (`GITHUB_TOKEN`, `MISE_GITHUB_TOKEN`, or `GH_TOKEN`) is optional and only raises API rate limits.
- Upstream does not publish a separate version manifest. The release list is the version index.
- Draft releases are ignored.
- Historical versions are available only while the GitHub release and its assets remain published. The plugin never substitutes a different version for a requested one.

## Platforms and assets

Asset names are exact. The plugin never guesses an archive name from a partial match.

| Target triple | Operating system | Architecture | Archive | Executable |
|---|---|---|---|---|
| `x86_64-unknown-linux-gnu` | Linux | x86_64 | `.tar.xz` | `laravel` |
| `x86_64-unknown-linux-musl` | Linux | x86_64 | `.tar.xz` | `laravel` |
| `aarch64-unknown-linux-gnu` | Linux | ARM64 | `.tar.xz` | `laravel` |
| `x86_64-apple-darwin` | macOS | x86_64 | `.tar.xz` | `laravel` |
| `aarch64-apple-darwin` | macOS | ARM64 | `.tar.xz` | `laravel` |
| `x86_64-pc-windows-msvc` | Windows | x86_64 | `.zip` | `laravel.exe` |
| `aarch64-pc-windows-msvc` | Windows | ARM64 | `.zip` | `laravel.exe` |

The upstream installer applies these runtime constraints:

- Linux x86_64 uses the GNU asset when glibc is at least 2.35, otherwise the static musl asset.
- Linux ARM64 has only the GNU asset and requires glibc 2.35 or newer.
- macOS uses the matching Apple target.
- Windows uses the matching MSVC target.

The plugin follows the same rules. Linux ARM64 on musl or older glibc fails with an explicit unsupported-platform error.

## Archive layout

The Unix archives contain one top-level directory:

```text
laravel-cli-x86_64-unknown-linux-gnu/
├── LICENSE.md
└── laravel
```

mise strips a single top-level directory during extraction, so the installed files arrive at the root of the mise install directory. The plugin moves the executable to `bin/laravel`.

The Windows archive is flat:

```text
laravel.exe
LICENSE.md
```

The plugin moves `laravel.exe` to `bin\laravel.exe`. The LICENSE file is preserved.

## Integrity

Every asset has a sibling checksum file:

```text
<asset>.sha256
```

The file contains the SHA-256 digest followed by a space, an asterisk, and the asset name:

```text
b9271c4f929a24875c915681fe0d004139e004d4d4ade95c743569066b98ce69 *laravel-cli-x86_64-unknown-linux-gnu.tar.xz
```

The release also publishes `sha256.sum` and `dist-manifest.json`. The plugin uses the per-asset `.sha256` file because it is the narrowest source for the selected artifact. mise verifies the checksum before extracting the archive.

Upstream does not publish signatures or GitHub artifact attestations in the verified release metadata. A missing or malformed checksum fails the installation; the plugin does not skip verification.

## Download behavior

- Downloads use HTTPS and GitHub's normal release redirect to object storage.
- No authentication is required for downloads.
- No custom headers are required beyond a user agent.
- GitHub may rate-limit unauthenticated API requests; downloads are not affected.
- The installer script is not downloaded or executed by the plugin.

## Self-update

The official Unix installer records an installation receipt and installs an updater when `LARAVEL_CLI_DISABLE_UPDATE` is not set. The Laravel documentation also states that `laravel new` can offer to update the CLI.

The plugin installs only the requested executable and does not install the upstream updater or receipt. Users who need reproducible versions should upgrade through mise rather than through the CLI.

## Known limitations

- Only the published GitHub releases are available; upstream has no independent historical index.
- Release assets are mutable on GitHub. The version-specific URL is stable, but a maintainer could theoretically replace an asset after publication.
- No upstream signature or attestation was found, so integrity is limited to the published SHA-256 checksum.
- Linux ARM64 has no musl asset.
- Linux GNU builds require glibc 2.35 or newer.
- Upstream currently publishes a single stable release, so side-by-side switching can only be exercised with the stable and prerelease releases.
- Minimum macOS and Windows versions are not stated in the release metadata. The plugin advertises only platforms for which upstream publishes an asset.

## References

- <https://github.com/laravel/cli-releases/releases>
- <https://laravel.com/install.sh>
- <https://laravel.com/install.ps1>
- <https://laravel.com/rust/docs/installation>
- <https://mise.jdx.dev/tool-plugin-development.html>
