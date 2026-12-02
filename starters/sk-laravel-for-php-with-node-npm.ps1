$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install/install.ps1" -ForPhp -WithNodeNpm @args
exit $LASTEXITCODE
