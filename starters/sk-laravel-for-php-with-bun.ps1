$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/../install.ps1" -ForPhp -WithBun @args
exit $LASTEXITCODE
