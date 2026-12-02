$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install/install.ps1" -ForRust -WithNodePnpm @args
exit $LASTEXITCODE
