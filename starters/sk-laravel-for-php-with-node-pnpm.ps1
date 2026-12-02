$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install.ps1" -ForPhp -WithNodePnpm @args
exit $LASTEXITCODE
