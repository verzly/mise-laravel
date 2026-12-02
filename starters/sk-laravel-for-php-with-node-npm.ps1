$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install.ps1" -ForPhp -WithNodeNpm @args
exit $LASTEXITCODE
