$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install/install.ps1" -ForRust -WithNodeNpm @args
exit $LASTEXITCODE
