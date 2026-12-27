$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$bin=Join-Path $HOME 'scoop/apps/freepascal/current/bin/i386-win32'
if (-not (Test-Path "$bin/fpc.exe")) { $bin=Split-Path (Get-Command fpc.exe).Source }
New-Item -ItemType Directory -Path keluaran -Force | Out-Null
& "$bin/fpcres.exe" -of res -o lambang.res lambang.rc
if ($LASTEXITCODE) {throw 'Kompilasi ikon gagal'}
& "$bin/fpc.exe" "-Fu$bin/../../units/i386-win32/*" -Fumesin -Fupustaka/skrip -FUkeluaran -B -O2 -Xs -WG RetroDrive.dpr
if ($LASTEXITCODE) {throw 'Kompilasi game gagal'}
Copy-Item pustaka/*.dll . -Force
