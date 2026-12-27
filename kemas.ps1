$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
& ./bangun.ps1
$nama='RetroDrive-3.0.0-Windows.zip'
$zip=Join-Path "$PSScriptRoot/keluaran" $nama
$uji=Join-Path "$PSScriptRoot/keluaran" ("Uji paket "+[guid]::NewGuid())
$isi=@('RetroDrive.exe','data','pustaka/*.dll','MULAI.txt','KREDIT.md','LICENSE',
       'asal/car*.txt','asal/baca.html','pustaka/skrip/LICENSE.md')
Compress-Archive -Path $isi -DestinationPath $zip -CompressionLevel Optimal -Force
Expand-Archive -LiteralPath $zip -DestinationPath $uji
$proses=Start-Process "$uji/RetroDrive.exe" -WorkingDirectory $uji -WindowStyle Hidden -ArgumentList '--uji' -PassThru
if (-not $proses.WaitForExit(120000)) { $proses.Kill(); throw 'Waktu uji paket habis' }
if ($proses.ExitCode -ne 0) {
    if (Test-Path "$uji/galat.log") {Get-Content "$uji/galat.log"}
    throw 'Uji paket gagal'
}
$hasil=Get-Content "$uji/uji/hasil.txt" -Tail 1
if ($hasil -ne '190 pemeriksaan berhasil') { throw $hasil }
$nilai=(Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
"$nilai  $nama" | Set-Content -Encoding ascii "$zip.sha256"
Write-Output $hasil,$nilai,$uji
