[CmdletBinding()]
param(
    [Alias('g')]
    [switch]$Global,

    [Alias('for-php')]
    [switch]$ForPhp,

    [Alias('for-rust')]
    [switch]$ForRust,

    [Alias('for-go')]
    [switch]$ForGo,

    [Alias('for-all')]
    [switch]$ForAll,

    [Alias('with-node-npm')]
    [switch]$WithNodeNpm,

    [Alias('with-node-pnpm')]
    [switch]$WithNodePnpm,

    [Alias('with-bun')]
    [switch]$WithBun,

    [Alias('with-sqlite')]
    [switch]$WithSqlite,

    [Alias('with-postgresql')]
    [switch]$WithPostgresql,

    [Alias('y')]
    [switch]$Yes,

    [Alias('h')]
    [switch]$Help
)

# Fixed tool versions. Edit these values to change the installed toolchain.
$LaravelVersion = 'latest'
$PhpVersion = '8.5'
$RustVersion = 'stable'
$GoVersion = '1.27'
$NodeVersion = '26'
$PnpmVersion = 'latest'
$BunVersion = 'latest'
$SqliteVersion = 'latest'
$PostgresqlVersion = 'latest'

$ErrorActionPreference = 'Stop'
$env:MISE_MINIMUM_RELEASE_AGE = '0s'

function Show-Usage {
    @'
Install the Laravel CLI and optional development tools with mise.

Usage:
  install.ps1 [options]

Options:
  -ForPhp           Install mise-php and PHP for Laravel for PHP.
  -ForRust          Install Rust for Laravel for Rust.
  -ForGo            Install Go for Laravel for Go.
  -ForAll           Install the PHP, Rust, and Go toolchains.
  -WithNodeNpm      Install Node.js and npm.
  -WithNodePnpm     Install Node.js and pnpm.
  -WithBun          Install Bun.
  -WithSqlite       Install SQLite via conda.
  -WithPostgresql   Install PostgreSQL via conda.
  -Global, -g       Install the selected toolchains globally instead of locally.
  -Yes, -y          Accept the listed commands without prompting.
  -Help, -h         Show this help.

The Laravel CLI is always installed in the global mise config with
auto_update enabled. Other tools are written to the nearest project config in
the current directory unless -Global is given. Plugin installations are always
user-level in mise.
'@
}

if ($Help) {
    Show-Usage
    exit 0
}

if (-not (Get-Command mise -ErrorAction SilentlyContinue)) {
    Write-Host 'mise was not found. It is required to install the Laravel CLI and toolchains.'
    Write-Host 'The official installer runs: irm https://mise.run/powershell | iex'

    if (-not $Yes) {
        $reply = Read-Host 'Install mise now? [y/N]'
        if ($reply -notmatch '^(?i)y(es)?$') {
            Write-Host 'Install mise manually: https://mise.jdx.dev/getting-started.html'
            exit 1
        }
    }

    try {
        Invoke-RestMethod https://mise.run/powershell | Invoke-Expression
    }
    catch {
        Write-Error "Unable to install mise: $($_.Exception.Message)"
        exit 1
    }

    $env:Path = "$HOME\.local\bin;$env:Path"
    if (-not (Get-Command mise -ErrorAction SilentlyContinue)) {
        Write-Error 'mise was installed but the mise command is not on PATH. Open a new shell or add ~\.local\bin to PATH, then rerun this script.'
        exit 1
    }
}

if ($ForAll) {
    $ForPhp = $true
    $ForRust = $true
    $ForGo = $true
}

function Test-MisePlugin {
    param([string]$Name)

    $plugins = @(& mise plugins ls)
    if ($LASTEXITCODE -ne 0) {
        throw 'Unable to list mise plugins.'
    }

    return $plugins -contains $Name
}

function Install-MisePlugin {
    param(
        [string]$Name,
        [string]$Url
    )

    if (-not (Test-MisePlugin $Name)) {
        & mise plugins install $Name $Url
        if ($LASTEXITCODE -ne 0) {
            throw "Unable to install the $Name mise plugin."
        }
    }
}

function Use-MiseTool {
    param([string]$Spec)

    $miseArgs = @()
    if ($Global) {
        $miseArgs += '-g'
    }
    $miseArgs += $Spec

    & mise use @miseArgs
    if ($LASTEXITCODE -ne 0) {
        throw "mise use $Spec failed."
    }
}

$usePrefix = if ($Global) { 'mise use -g' } else { 'mise use' }
$plan = @()
$plan += 'mise plugins install laravel https://github.com/verzly/mise-laravel#stable (only if missing)'
$plan += "mise use -g --tool-option auto_update=true laravel@$LaravelVersion"

if ($ForPhp) {
    $plan += 'mise plugins install php https://github.com/verzly/mise-php#stable (only if missing)'
    $plan += "$usePrefix php@$PhpVersion"
}

if ($ForRust) {
    $plan += "$usePrefix rust@$RustVersion"
}

if ($ForGo) {
    $plan += "$usePrefix go@$GoVersion"
}

if ($WithNodeNpm) {
    $plan += "$usePrefix node@$NodeVersion"
}

if ($WithNodePnpm) {
    $plan += "$usePrefix node@$NodeVersion"
    $plan += "$usePrefix pnpm@$PnpmVersion"
}

if ($WithBun) {
    $plan += "$usePrefix bun@$BunVersion"
}
if ($WithSqlite) {
    $plan += "$usePrefix conda:sqlite@$SqliteVersion"
}
if ($WithPostgresql) {
    $plan += "$usePrefix conda:postgresql@$PostgresqlVersion"
}

Write-Host 'The following mise commands will run:'
$plan | ForEach-Object { Write-Host "  $_" }
Write-Host

if (-not $Yes) {
    $reply = Read-Host 'Proceed? [y/N]'
    if ($reply -notmatch '^(?i)y(es)?$') {
        Write-Host 'Aborted.'
        exit 1
    }
}

Install-MisePlugin -Name 'laravel' -Url 'https://github.com/verzly/mise-laravel#stable'
& mise use -g --tool-option auto_update=true "laravel@$LaravelVersion"
if ($LASTEXITCODE -ne 0) {
    throw 'Unable to install the Laravel CLI.'
}

if ($ForPhp) {
    Install-MisePlugin -Name 'php' -Url 'https://github.com/verzly/mise-php#stable'
    Use-MiseTool -Spec "php@$PhpVersion"
}

if ($ForRust) {
    Use-MiseTool -Spec "rust@$RustVersion"
}

if ($ForGo) {
    Use-MiseTool -Spec "go@$GoVersion"
}

if ($WithNodeNpm) {
    Use-MiseTool -Spec "node@$NodeVersion"
}

if ($WithNodePnpm) {
    Use-MiseTool -Spec "node@$NodeVersion"
    Use-MiseTool -Spec "pnpm@$PnpmVersion"
}

if ($WithBun) {
    Use-MiseTool -Spec "bun@$BunVersion"
}
if ($WithSqlite) {
    Use-MiseTool -Spec "conda:sqlite@$SqliteVersion"
}
if ($WithPostgresql) {
    Use-MiseTool -Spec "conda:postgresql@$PostgresqlVersion"
}

Write-Host
Write-Host 'Laravel CLI installed.'
if ($Global) {
    Write-Host 'Verify with: laravel --version'
}
else {
    Write-Host 'Verify with: mise exec -- laravel --version'
}
