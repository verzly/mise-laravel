$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install/install.ps1" -ForPhp -WithBun @args
exit $LASTEXITCODE
