# verzly/mise-laravel

> [!IMPORTANT]
> `verzly/mise-laravel` manages the standalone **Laravel CLI**, not the Laravel PHP framework, Laravel for Rust, Laravel for Go, or the legacy Composer-based `laravel/installer`. The CLI version and the framework version are independent.
>
> The official Laravel CLI is new. As of 2026-12-02, upstream publishes `0.3.0` (stable) and `0.3.0-rc.1` (prerelease). Install the latest stable release with `laravel@latest`.

![verzly-mise-laravel-example](assets/verzly-mise-laravel.gif)

`verzly/mise-laravel` is a [jdx/mise](https://github.com/jdx/mise) plugin that installs and manages the official Laravel CLI on Linux, macOS, and Windows.

Install multiple CLI versions side by side, switch between them globally or per project, and use the same Laravel development tooling across reproducible environments. The plugin downloads prebuilt binaries from the official [`laravel/cli-releases`](https://github.com/laravel/cli-releases) repository; it does not need PHP, Composer, Rust, Cargo, Node.js, or administrator privileges to install the CLI.

`verzly/mise-laravel` is a sister project to [`verzly/mise-php`](https://github.com/verzly/mise-php), which manages PHP itself. The two plugins are independent: installing one does not install the other.

- [How it works](#how-does-it-differ-from-the-other-laravel-installers)
  - [Official binaries](#official-binaries)
  - [What the plugin does not do](#what-the-plugin-does-not-do)
- [Supported platforms](#supported-platforms)
- [Get started](#get-started)
  - [Install mise](#install-mise)
  - [Install the plugin](#install-the-plugin)
  - [Full setup from zero](#full-setup-from-zero)
  - [Up-to-date](#up-to-date)
- [Usage](#usage)
  - [Laravel CLI](#laravel-cli)
  - [Laravel for PHP](#laravel-for-php)
  - [Laravel for Rust](#laravel-for-rust)
  - [Laravel for Go](#laravel-for-go)
  - [Node.js and package managers](#nodejs-and-package-managers)
  - [PATH conflicts](#path-conflicts)
- [Debugging](#debugging)
  - [Version cache](#version-cache)
- [Known Issues](#known-issues)
- [Contributing](#contributing)
- [Security](#security)
- [Disclaimer](#disclaimer)
- [License & Acknowledgments](#license--acknowledgments)

Read on to learn how the plugin maps upstream releases to mise versions and platforms. Or jump straight to [Get started](#get-started) for installation.

## How does it differ from the other Laravel installers?

The Laravel CLI is distributed as a standalone native executable. It is separate from:

- the legacy Composer package `laravel/installer`, which requires PHP and Composer;
- the `laravel` command shipped by [Laravel Herd](https://herd.laravel.com/);
- the Laravel PHP framework version used by an application;
- the Laravel for Rust framework version used by a Rust application;
- the Laravel for Go framework version used by a Go application.

`verzly/mise-laravel` installs only the official CLI executable from `laravel/cli-releases`. It does not install or modify PHP, Composer, Rust, Node.js, Git, Laravel Herd, or any framework packages.

### Official binaries

The official installer scripts use `cargo-dist` artifacts published on GitHub Releases. The plugin resolves the same release assets directly:

| Platform | Asset |
|---|---|
| Linux x86_64, glibc 2.35+ | `laravel-cli-x86_64-unknown-linux-gnu.tar.xz` |
| Linux x86_64, older glibc or musl | `laravel-cli-x86_64-unknown-linux-musl.tar.xz` |
| Linux ARM64, glibc 2.35+ | `laravel-cli-aarch64-unknown-linux-gnu.tar.xz` |
| macOS ARM64 | `laravel-cli-aarch64-apple-darwin.tar.xz` |
| macOS x86_64 | `laravel-cli-x86_64-apple-darwin.tar.xz` |
| Windows x86_64 | `laravel-cli-x86_64-pc-windows-msvc.zip` |
| Windows ARM64 | `laravel-cli-aarch64-pc-windows-msvc.zip` |

Every downloaded asset is verified against the SHA-256 checksum published next to it. The official installation scripts are never executed.

### What the plugin does not do

- It does not manage PHP, Composer, Rust, Cargo, Node.js, or Git.
- It does not install Laravel framework packages or create applications by itself.
- It does not build the Laravel CLI from source.
- It does not mirror binaries or install a global command outside mise.
- It does not require `sudo` or administrator access.

## Supported platforms

| Operating system | Architecture | Support |
|---|---|---|
| Linux | x86_64 | glibc 2.35+ uses the GNU build; older glibc and musl use the static musl build |
| Linux | ARM64 | Requires glibc 2.35 or newer |
| macOS | ARM64 | Supported |
| macOS | x86_64 | Supported |
| Windows | x86_64 | Supported |
| Windows | ARM64 | Supported when upstream publishes the asset |

Upstream does not publish a Linux ARM64 musl build. Unsupported platforms fail with the requested version, detected OS, detected architecture, and the reason.

## Get started

> [!IMPORTANT]
> The plugin requires a [jdx/mise](https://github.com/jdx/mise) installation. <a href="https://mise.jdx.dev/getting-started.html" target="_blank">Go to the install guide</a>

### Install mise

```sh
# Linux or macOS
curl https://mise.run | sh

# Windows
winget install jdx.mise
```

Activate mise in your shell so global tools and shims work. <a href="https://mise.jdx.dev/getting-started.html#activate-mise" target="_blank">Go to the activation guide</a>

```sh
# Linux or macOS
echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc

# Windows PowerShell
(&mise activate pwsh) | Out-String | Invoke-Expression
```

### Install the plugin

```sh
# Track the latest stable plugin release
mise plugins install laravel https://github.com/verzly/mise-laravel#latest

# Or pin an exact plugin release
mise plugins install laravel https://github.com/verzly/mise-laravel#v0.1.0

# Install the latest stable Laravel CLI globally and keep it updated
mise use -g --tool-option auto_update=true laravel@latest

# Verify
laravel --version
```

> [!TIP]
> `auto_update` is opt-in and is honored only in the global config. mise checks for a newer Laravel CLI release when the tool runs or when the shell prompt appears, and stays within the `latest` request. Use an interval such as `auto_update=12h` instead of `true` to check less often.

> [!NOTE]
> Until the first tagged plugin release is published, install from `#master` instead of `#latest`. The `latest`, `vX`, and `vX.Y` channel tags are created by the release workflow.

Once the plugin is installed, continue with [usage](#usage) or [up-to-date](#up-to-date).

> [!TIP]
> For reproducible environments, pin both the plugin release and the Laravel CLI version. Plugin releases and Laravel CLI releases are independent.

### Full setup from zero

`install/install.sh` and `install/install.ps1` install the plugin, the Laravel CLI, and an optional development toolchain. Before running any mise command, they print the exact command list and ask for confirmation. Use `-y` / `--yes` (PowerShell: `-Yes`) only after reviewing that list.

The Laravel CLI is always added to the global mise config with `auto_update` enabled; a project-local Laravel CLI has no practical benefit. Flags can be combined, but `-g` / `--global` is all-or-nothing: it applies to every selected optional toolchain. Without it, all optional tools are written to the nearest project config in the current directory.

<details>
<summary><strong>New to mise? What "local" means and how many copies are installed</strong></summary>

>
> mise stores one installation per resolved version. "Local" means the version request is written to the nearest `mise.toml` in the current directory; it does not copy the tool into the project. The binary stays in mise's shared data directory.
>
> - Different projects can use different versions at the same time. mise selects the version from each project's `mise.toml`, so both versions remain installed.
> - If every project requests `php@8.5`, they share one resolved PHP 8.5 installation. After `mise upgrade php` (or a global `auto_update` setting), a newer PHP 8.5 patch replaces the active one and every project using `php@8.5` switches to that patch.
> - A project pinned to an exact patch, such as `php@8.5.2`, does not move. Old versions may remain on disk until `mise prune` removes unused ones.
> - The Laravel CLI is installed globally because every project can share it.
>
</details>

<details>
<summary><strong>Where is mise.toml created, and can I move it?</strong></summary>

>
> Without `-g` / `-Global`, the installer writes tool requests to the nearest project `mise.toml`. If no project config exists, it creates `mise.toml` in the directory where you ran the command.
>
> The file is portable. If you ran the installer before creating your Laravel project, move `mise.toml` into the Laravel project root. From then on, its versions apply in that root and every subdirectory.
>
> For example, your global config may pin `php@8.1` for an older project, while the new Laravel project's `mise.toml` requests `php@8.5`. Running `php` inside the Laravel project uses 8.5; outside it, the global 8.1 remains active.
>
> With `-g` / `-Global`, no project `mise.toml` is created. The requests go to the global mise config: `~/.config/mise/config.toml` (`%USERPROFILE%\.config\mise\config.toml` on Windows). The Laravel CLI is always written there.
>
</details>

#### Linux and macOS

```sh
# Example: PHP 8.5 + Node.js/npm
curl -fsSL https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.sh | sh -s -- --for-php --with-node-npm --with-sqlite

# Example: Rust + Node.js/npm
curl -fsSL https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.sh | sh -s -- --for-rust --with-node-npm --with-sqlite
```

<details>
<summary><strong>Starting from zero: no Laravel project yet</strong></summary>

>
> First `cd ~` to start in your home folder (on Windows this is `C:\Users\<your-name>`), then `cd` into the folder where you keep your projects. `laravel new` creates the application in a new subdirectory (`example-app` below; replace it with any name).
>
> PHP application:
>
> ```sh
> # cd into the folder where you keep your projects
> cd ~
>
> # Install the Laravel CLI, PHP 8.5, Node.js/npm, and SQLite
> curl -fsSL https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.sh | sh -s -- --for-php --with-node-npm --with-sqlite
>
> # Create a new Laravel PHP application
> laravel new example-app
>
> # Move the generated mise.toml into the application
> cp mise.toml ./example-app/mise.toml
>
> # Enter the application directory
> cd example-app
>
> # Start the development server
> composer run dev
> ```
>
> Laravel for Rust application (PostgreSQL by default):
>
> ```sh
> # cd into the folder where you keep your projects
> cd ~
>
> # Install the Laravel CLI, Rust, Node.js/npm, and PostgreSQL
> curl -fsSL https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.sh | sh -s -- --for-rust --with-node-npm --with-postgresql
>
> # Create a new Laravel for Rust application
> laravel new rust-api-demo --rust
>
> # Move the generated mise.toml into the application
> cp mise.toml ./rust-api-demo/mise.toml
>
> # Enter the application directory
> cd rust-api-demo
>
> # Start the development server
> laravel dev
> ```
>
> Open a new terminal if `laravel` is not on PATH yet, or prefix the Laravel commands with `mise exec --`.
>
</details>

#### Windows PowerShell

```powershell
# Example: PHP 8.5 + Node.js/npm
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.ps1))) -ForPhp -WithNodeNpm -WithSqlite

# Example: Rust + Node.js/npm
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.ps1))) -ForRust -WithNodeNpm -WithSqlite
```

<details>
<summary><strong>Starting from zero: no Laravel project yet</strong></summary>

>
> First `cd ~` to start in your home folder (on Windows this is `C:\Users\<your-name>`), then `cd` into the folder where you keep your projects. `laravel new` creates the application in a new subdirectory (`example-app` below; replace it with any name).
>
> PHP application:
>
> ```powershell
> # cd into the folder where you keep your projects
> cd ~
>
> # Install the Laravel CLI, PHP 8.5, Node.js/npm, and SQLite
> & ([scriptblock]::Create((irm https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.ps1))) -ForPhp -WithNodeNpm -WithSqlite
>
> # Create a new Laravel PHP application
> laravel new example-app
>
> # Move the generated mise.toml into the application
> Copy-Item mise.toml .\example-app\mise.toml
>
> # Enter the application directory
> cd example-app
>
> # Start the development server
> composer run dev
> ```
>
> Laravel for Rust application (PostgreSQL by default):
>
> ```powershell
> # cd into the folder where you keep your projects
> cd ~
>
> # Install the Laravel CLI, Rust, Node.js/npm, and PostgreSQL
> & ([scriptblock]::Create((irm https://raw.githubusercontent.com/verzly/mise-laravel/latest/install/install.ps1))) -ForRust -WithNodeNpm -WithPostgresql
>
> # Create a new Laravel for Rust application
> laravel new rust-api-demo --rust
>
> # Move the generated mise.toml into the application
> Copy-Item mise.toml .\rust-api-demo\mise.toml
>
> # Enter the application directory
> cd rust-api-demo
>
> # Start the development server
> laravel dev
> ```
>
> Open a new terminal if `laravel` is not on PATH yet, or prefix the Laravel commands with `mise exec --`.
>
</details>

Append the flags for the toolchain you need:

| Toolchain | Linux/macOS flags | Windows flags |
|---|---|---|
| PHP 8.5 | `--for-php` | `-ForPhp` |
| PHP 8.5 + Node.js/npm | `--for-php --with-node-npm` | `-ForPhp -WithNodeNpm` |
| PHP 8.5 + Node.js/pnpm | `--for-php --with-node-pnpm` | `-ForPhp -WithNodePnpm` |
| PHP 8.5 + Bun | `--for-php --with-bun` | `-ForPhp -WithBun` |
| Rust | `--for-rust` | `-ForRust` |
| Rust + Node.js/npm | `--for-rust --with-node-npm` | `-ForRust -WithNodeNpm` |
| Rust + Node.js/pnpm | `--for-rust --with-node-pnpm` | `-ForRust -WithNodePnpm` |
| Rust + Node.js/Bun | `--for-rust --with-node-npm --with-bun` | `-ForRust -WithNodeNpm -WithBun` |
| Go | `--for-go` | `-ForGo` |
| Go + Node.js/npm | `--for-go --with-node-npm` | `-ForGo -WithNodeNpm` |
| Go + Node.js/pnpm | `--for-go --with-node-pnpm` | `-ForGo -WithNodePnpm` |
| Go + Node.js/Bun | `--for-go --with-node-npm --with-bun` | `-ForGo -WithNodeNpm -WithBun` |
| PHP 8.5 + Rust + Go | `--for-all` | `-ForAll` |
| PHP 8.5 + Rust + Go + Node.js/npm | `--for-all --with-node-npm` | `-ForAll -WithNodeNpm` |
| PHP 8.5 + Rust + Go + Node.js/pnpm | `--for-all --with-node-pnpm` | `-ForAll -WithNodePnpm` |
| PHP 8.5 + Rust + Go + Node.js/Bun | `--for-all --with-node-npm --with-bun` | `-ForAll -WithNodeNpm -WithBun` |

Add `-g` / `-Global` to install the optional toolchain globally instead of in the current directory.

SQLite and PostgreSQL are optional. The example commands include SQLite; add `--with-postgresql` / `-WithPostgresql` for PostgreSQL, or omit `--with-sqlite` / `-WithSqlite` to skip SQLite.

If mise is missing, `install/install.sh` offers the official `curl -fsSL https://mise.run | sh` installer, and `install/install.ps1` offers `irm https://mise.run/powershell | iex`. The scripts never run the upstream Laravel `install.sh` or `install.ps1`. They set `MISE_MINIMUM_RELEASE_AGE=0s` so a release published moments ago can be installed immediately.

### Up-to-date

```sh
# Upgrade the plugin, following its installed target such as #latest
mise plugins update laravel

# Upgrade the plugin to a specific release tag
mise plugins update laravel#v0.1.0

# Upgrade an installed Laravel CLI version to the latest matching release
mise upgrade laravel
```

Plugin release channels follow the `verzly` convention:

| Tag | Purpose |
|---|---|
| `vX.Y.Z` | Exact immutable plugin release |
| `vX.Y` | Latest eligible release in a minor series |
| `vX` | Latest eligible release in a major series |
| `latest` | Latest stable plugin release |
| `next` | Latest plugin release, including prereleases |

`latest` never moves to a prerelease. Plugin updates and Laravel CLI updates are separate operations.

## Usage

After installing the plugin, mise can install tools named `laravel` from the official CLI releases.

### Laravel CLI

Most setups should install the latest stable CLI globally and let mise keep it current:

```sh
mise use -g --tool-option auto_update=true laravel@latest
```

<details>
<summary>Prereleases, exact versions, and version listing</summary>

>
> Use these commands only when you need to inspect available releases, pin an exact version, or test a prerelease.
>
> ```sh
>
> # List stable Laravel CLI versions
> mise ls-remote laravel
>
> # List stable versions plus prereleases
> mise ls-remote --prerelease laravel
>
> # Print the latest stable version
> mise latest laravel
>
> # Check installed versions
> mise ls laravel
>
> # Latest patch in a major or minor series
> mise use laravel@0
> mise use laravel@0.3
>
> # Exact version
> mise use laravel@0.3.0
>
> # Exact prerelease
> mise use laravel@0.3.0-rc.1
>
> # Check the active version
> laravel --version
> ```
>
</details>

### Laravel for PHP

The CLI can create a Laravel PHP application. Install the PHP plugin and a PHP 8.5 runtime before creating the project:

```sh
mise plugins install php https://github.com/verzly/mise-php#latest
mise use -g php@8.5
php --version

mise exec -- laravel new example-app --php
```

Composer, Node.js, and database tooling remain separate requirements; install them with mise or your normal system tooling.

See the official [Laravel installation guide](https://laravel.com/docs/13.x/installation) for framework prerequisites.

### Laravel for Rust

Laravel for Rust requires Rust 1.99 or newer, Node.js, and Git. Install the Rust toolchain before creating the project:

```sh
mise use -g rust@stable
rustc --version

mise exec -- laravel new rust-api-demo --rust
```

The Rust toolchain is not installed by the Laravel CLI plugin itself.

See the official [Laravel for Rust installation guide](https://laravel.com/rust/docs/installation) for framework prerequisites.

### Laravel for Go

Laravel for Go requires Go 1.27 or newer, Node.js, and Git. Install the Go toolchain before creating the project:

```sh
mise use -g go@1.27
go version

mise exec -- laravel new go-api-demo --go
```

The Go toolchain is not installed by the Laravel CLI plugin itself. New Go applications use PostgreSQL by default; run `laravel migrate` in the project directory to create the schema. SQLite and MySQL require changing the driver in `bootstrap/app.go` and running `go mod tidy`.

See the official [Laravel for Go installation guide](https://laravel.com/go/docs/installation) for framework prerequisites.

### Node.js and package managers

The Laravel CLI can install and build frontend dependencies through npm using `laravel new ... --npm`. Node.js is required for that path.

Install Node.js and one package manager with mise:

```sh
# pnpm
mise use -g node@26 pnpm@latest
pnpm --version

# OR bun (standalone runtime and package manager)
mise use -g bun@latest
bun --version
```

To use pnpm or bun instead of npm for a new Laravel PHP application, skip the CLI's Node step and run the chosen manager yourself:

```sh
mise exec -- laravel new example-app --php --no-node
cd example-app
pnpm install
pnpm run build
```

Replace `pnpm` with `bun` when using Bun. Laravel for Rust also requires Node.js; install it with the commands above, then use pnpm or bun for the generated project's frontend commands.

### PATH conflicts

Laravel Herd and the legacy Composer installer also provide a `laravel` command. mise puts its shims first when the tool is active, but an existing shell may still resolve an older installation.

```sh
# Show which executable the current environment uses
mise which laravel

# Rebuild shims after changing installations
mise reshim
```

If the wrong binary wins, remove the conflicting directory from your shell `PATH` or disable the other Laravel installer for that shell. The plugin never modifies shell profiles, the Windows Registry, or global `PATH` entries.

> [!WARNING]
> The official installer also installs a self-updater, and `laravel new` may offer to update the CLI. This plugin installs only the versioned executable. Manage upgrades with `mise upgrade laravel`; do not let a self-update replace a version that mise pins.

## Debugging

```sh
# Show mise's installation decisions and hook output
MISE_VERBOSE=1 mise install -f laravel@0.3.0

# Check the mise environment, plugin registration, and shims
mise doctor

# Inspect the installed files
mise where laravel@0.3.0
```

Plugin errors name the requested version, platform, and the upstream URL or checksum that failed. Version discovery normally reads the generated cache branch; if both that branch and the GitHub API fallback fail, set a token to raise the API limit:

```sh
export GITHUB_TOKEN=ghp_...
mise ls-remote laravel
```

### Version cache

`hooks/available.lua` reads `versions.txt` from the dedicated [`cache` branch](https://github.com/verzly/mise-laravel/tree/cache). The branch is generated daily by `.github/workflows/cache.yml` and can be refreshed manually with a workflow dispatch.

If the cache branch is missing or empty, the plugin falls back to the GitHub Releases API so a fresh checkout still works. The cache is an index only; binaries are always downloaded from the official release assets and verified by checksum.

## Known Issues

### Upstream version availability

The Laravel CLI is new. Upstream currently publishes one stable release and one prerelease. `laravel@latest` resolves only to a stable release; a prerelease must be requested exactly, for example `laravel@0.3.0-rc.1`. If upstream publishes only prereleases, `latest` fails instead of silently installing one.

The plugin reads the generated `cache` branch first, so normal version listing does not consume GitHub API quota. If the cache is unavailable, the API fallback can be rate-limited; set `GITHUB_TOKEN` or `MISE_GITHUB_TOKEN` to authenticate the fallback.

### Linux glibc requirement

The GNU Linux builds require glibc 2.35 or newer. On older glibc, x86_64 falls back to the static musl build. Linux ARM64 has no musl fallback and fails clearly when glibc is too old.

### No Linux ARM64 musl build

Upstream does not publish `aarch64-unknown-linux-musl`. Alpine or musl-based ARM64 systems are unsupported until upstream adds the asset.

### Self-updates

The official CLI may offer to update itself. A self-update mutates the executable managed by mise and breaks version reproducibility. Use mise to install and switch CLI versions.

### Checksums, not signatures

Upstream publishes SHA-256 checksums but no signatures or attestations in the verified release metadata. The plugin verifies the published checksum. This detects corrupted downloads but does not provide an independent signature chain.

## Contributing

```sh
# Link the working copy under a development name
mise plugins link laravel-dev /path/to/verzly/mise-laravel

# List versions and install through the development plugin
mise ls-remote --prerelease laravel-dev

# Run the install smoke test
bash .github/scripts/check-laravel-install.sh laravel-dev 0.3.0 "$PWD"

# Run the unit tests
lua tests/versions_test.lua
lua tests/platform_test.lua
lua tests/releases_test.lua
lua tests/cache_test.lua
lua tests/installer_test.lua
```

Use Conventional Commits. The release workflow is manual and must be dispatched from the default branch. Do not publish releases without maintainer authorization.

## Security

The plugin downloads only from the official `laravel/cli-releases` GitHub releases, verifies the published SHA-256 checksum, and never executes upstream installer scripts. See [SECURITY.md](SECURITY.md) for the vulnerability reporting process and supported versions.

## Disclaimer

`verzly/mise-laravel` is an independent community plugin. It is not affiliated with, endorsed by, or sponsored by the Laravel project or its maintainers.

The name "Laravel" in `mise-laravel` refers only to the official Laravel CLI executable that this plugin installs and manages. It is not used as branding, and the plugin claims no ownership of the Laravel name or marks.

We thank the Laravel team for maintaining the official Laravel CLI and for publishing its release binaries.

## License & Acknowledgments

This project would not exist without the Laravel team and the creators and contributors of [mise-en-place](https://github.com/jdx/mise). It is open source and released under the [GNU Affero General Public License v3.0 (AGPL-3.0)](https://www.gnu.org/licenses/agpl-3.0.html).

We are grateful to the Laravel team for the official CLI releases, and to the creators and contributors of [mise-en-place](https://github.com/jdx/mise) for the version management ecosystem and plugin support.

Copyright (C) 2026 [Zoltán Rózsa](https://github.com/rozsazoltan) & [Verzly](https://github.com/verzly)
