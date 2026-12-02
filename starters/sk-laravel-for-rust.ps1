$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install.ps1" -ForRust -WithNodeNpm @args
exit $LASTEXITCODE
