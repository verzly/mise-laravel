$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install/install.ps1" -ForPhp -WithNodePnpm @args
exit $LASTEXITCODE
