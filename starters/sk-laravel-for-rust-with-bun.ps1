$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install/install.ps1" -ForRust -WithNodeNpm -WithBun @args
exit $LASTEXITCODE
