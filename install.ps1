[CmdletBinding()]
param(
    [Alias('g')]
    [switch]$Global,

    [Alias('for-php')]
    [switch]$ForPhp,

    [Alias('for-rust')]
    [switch]$ForRust,

    [Alias('for-both')]
    [switch]$ForBoth,

    [Alias('with-node-npm')]
    [switch]$WithNodeNpm,

    [Alias('with-node-pnpm')]
    [switch]$WithNodePnpm,

    [Alias('with-bun')]
    [switch]$WithBun,

    [Alias('y')]
    [switch]$Yes,

    [Alias('h')]
    [switch]$Help
)

$ErrorActionPreference = 'Stop'

function Show-Usage {
    @'
Install the Laravel CLI and optional development tools with mise.

Usage:
  install.ps1 [options]

Options:
  -ForPhp           Install mise-php and PHP 8 for Laravel for PHP.
  -ForRust          Install Rust for Laravel for Rust.
  -ForBoth          Install both the PHP and Rust toolchains.
  -WithNodeNpm      Install Node.js and npm.
  -WithNodePnpm     Install Node.js and pnpm.
  -WithBun          Install Bun.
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
    Write-Error 'mise is required. Install it from https://mise.jdx.dev/getting-started.html'
    exit 1
}

if ($ForBoth) {
    $ForPhp = $true
    $ForRust = $true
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
$plan += 'mise plugins install laravel https://github.com/verzly/mise-laravel#latest (only if missing)'
$plan += 'mise use -g --tool-option auto_update=true laravel@latest'

if ($ForPhp) {
    $plan += 'mise plugins install php https://github.com/verzly/mise-php#latest (only if missing)'
    $plan += "$usePrefix php@8"
}

if ($ForRust) {
    $plan += "$usePrefix rust@latest"
}

if ($WithNodeNpm) {
    $plan += "$usePrefix node@latest"
}

if ($WithNodePnpm) {
    $plan += "$usePrefix node@latest"
    $plan += "$usePrefix pnpm@latest"
}

if ($WithBun) {
    $plan += "$usePrefix bun@latest"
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

Install-MisePlugin -Name 'laravel' -Url 'https://github.com/verzly/mise-laravel#latest'
& mise use -g --tool-option auto_update=true laravel@latest
if ($LASTEXITCODE -ne 0) {
    throw 'Unable to install the Laravel CLI.'
}

if ($ForPhp) {
    Install-MisePlugin -Name 'php' -Url 'https://github.com/verzly/mise-php#latest'
    Use-MiseTool -Spec 'php@8'
}

if ($ForRust) {
    Use-MiseTool -Spec 'rust@latest'
}

if ($WithNodeNpm) {
    Use-MiseTool -Spec 'node@latest'
}

if ($WithNodePnpm) {
    Use-MiseTool -Spec 'node@latest'
    Use-MiseTool -Spec 'pnpm@latest'
}

if ($WithBun) {
    Use-MiseTool -Spec 'bun@latest'
}

Write-Host
Write-Host 'Laravel CLI installed.'
if ($Global) {
    Write-Host 'Verify with: laravel --version'
}
else {
    Write-Host 'Verify with: mise exec -- laravel --version'
}
