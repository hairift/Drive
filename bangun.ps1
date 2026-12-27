$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$bin = Join-Path $HOME 'scoop/apps/freepascal/current/bin/i386-win32'
if (-not (Test-Path "$bin/fpc.exe")) { $bin = Split-Path (Get-Command fpc.exe).Source }
& "$bin/fpcres.exe" -of res -o ikon.res ikon.rc
if ($LASTEXITCODE) { throw 'Gagal membuat ikon' }
& "$bin/fpc.exe" "-Fu$bin/../../units/i386-win32/*" -Fusumber -B -O2 -Xs -WG RetroDrive.dpr
if ($LASTEXITCODE) { throw 'Kompilasi gagal' }
