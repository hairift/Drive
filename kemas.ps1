$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
& ./bangun.ps1
$nama = 'RetroDrive-2.0.0-Windows.zip'
$tujuan = Join-Path $PSScriptRoot 'rilis'
New-Item -ItemType Directory -Path $tujuan -Force | Out-Null
$paket = Join-Path $tujuan $nama
Compress-Archive -Path RetroDrive.exe,aset,MULAI.txt,LICENSE,KREDIT.md -DestinationPath $paket -Force
$uji = Join-Path $tujuan ('Uji paket ' + [guid]::NewGuid().ToString('N'))
Expand-Archive -LiteralPath $paket -DestinationPath $uji
foreach ($argumen in '--uji','--uji-jendela') {
    $proses = Start-Process -FilePath "$uji/RetroDrive.exe" -WorkingDirectory $uji -ArgumentList $argumen -WindowStyle Hidden -PassThru
    if (-not $proses.WaitForExit(30000)) {
        $proses.Kill()
        throw "Waktu uji habis untuk $argumen"
    }
    if ($proses.ExitCode -ne 0) { throw "Uji $argumen gagal dengan kode $($proses.ExitCode)" }
}
$laporan = Get-Content "$uji/.alat/uji/uji.txt"
if ($laporan.Count -lt 89 -or ($laporan -match 'FALSE')) { throw 'Periksa hasil pengujian' }
$ringkasan = (Get-FileHash -LiteralPath $paket -Algorithm SHA256).Hash.ToLowerInvariant()
"$ringkasan  $nama" | Set-Content -Encoding ascii "$paket.sha256"
Write-Output "$($laporan.Count) pemeriksaan dan uji jendela lulus."
Write-Output $paket
Write-Output $ringkasan
