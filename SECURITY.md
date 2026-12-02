# Security policy

## Supported versions

Security fixes are provided for the latest published plugin release. Laravel CLI vulnerabilities are fixed upstream and should be reported to the Laravel team; upgrading the CLI through mise installs the fixed upstream build once it is published.

| Component | Supported |
|---|---|
| `verzly/mise-laravel` | Latest stable plugin release |
| Laravel CLI | Latest stable upstream release, and the latest prerelease when explicitly requested |

## Reporting a vulnerability

Do not open a public issue for a security problem. Use GitHub's private vulnerability reporting:

1. Open the repository's **Security** tab.
2. Select **Report a vulnerability**.
3. Include the affected plugin and CLI versions, platform, reproduction steps, and impact.

If private reporting is unavailable, contact the maintainers through the repository's published contact details before disclosing the issue publicly.

## Installation integrity

The plugin downloads only from the official `laravel/cli-releases` GitHub releases and verifies the SHA-256 checksum published next to each asset. It never executes the upstream installer scripts and does not request elevated privileges. The version cache branch contains release identifiers and timestamps only; it never hosts binaries.

Upstream publishes checksums but no signatures or attestations in the verified release metadata. A checksum detects corrupted or replaced downloads relative to the published value; it does not provide an independent signature chain.

## Secrets

The plugin reads `GITHUB_TOKEN`, `MISE_GITHUB_TOKEN`, or `GH_TOKEN` only to raise GitHub API rate limits. Tokens are sent only to `api.github.com` and are never written to logs, URLs, or installation metadata.

Please report any path traversal, unsafe archive handling, credential exposure, or checksum bypass as a security issue.
