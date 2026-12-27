## Drive untuk Windows

Unduh **[Drive-0.1.1-Windows.zip](https://github.com/hairift/Drive/releases/download/v0.1.1/Drive-0.1.1-Windows.zip)**, ekstrak semuanya dan jalankan **Drive.exe**. Folder data serta empat DLL sudah disertakan. Game berjalan luring dengan OpenGL.

[Cuplikan permainan 12 detik dengan audio stereo](https://github.com/hairift/Drive/releases/download/v0.1.1/Drive-0.1.1-Cuplikan.mp4) · [Galeri dan panduan](https://github.com/hairift/Drive/tree/v0.1.1#mulai-bermain) · [Kode sumber lengkap](https://github.com/hairift/Drive/archive/refs/tags/v0.1.1.zip)

### Suara mesin di Drive 0.1.1

- Delapan mobil kini memakai lima rekaman mesin TORCS. Nada dan tenaga mesin terdengar berubah ketika berakselerasi, melepas gas dan berpindah gigi.
- Musik balap, sorakan, suara lawan dan decit ban diturunkan agar suara mesin pemain lebih jelas. Volume musik menu tetap sama.
- Cuplikan 12 detik kini memakai rekaman baru dengan audio stereo. Coba dengarkan perbedaan suara mesin pada tiga mobil.

Ekstrak ZIP ke folder baru. Drive membaca profil dan progres yang sudah tersimpan. Pengaturan **Efek suara** mengendalikan volume mesin dan suara lintasan.

Gunakan panah dan Enter di menu. W untuk gas, S untuk rem, A dan D untuk kemudi. Tekan C untuk mengganti kamera, Tab untuk peta dan Esc untuk jeda. Profil Drive tersimpan di `%LOCALAPPDATA%\Drive`.

### Verifikasi

ZIP hasil ekstraksi lulus 212 pemeriksaan otomatis di Windows. Untuk memeriksa unduhan, jalankan `Get-FileHash .\Drive-0.1.1-Windows.zip` di PowerShell dan cocokkan hasilnya dengan [SHA-256](https://github.com/hairift/Drive/releases/download/v0.1.1/Drive-0.1.1-Windows.zip.sha256).

Drive ditulis dalam Object Pascal dengan compiler Free Pascal, OpenGL dan SDL2. DelphiUnicode adalah mode kompatibilitas FPC. Dukungan arsip JCL, editor dan API skrip lengkap Speed belum tersedia. [Catatan teknis](https://github.com/hairift/Drive/blob/v0.1.1/TODO.md) · [Lisensi dan sumber aset](https://github.com/hairift/Drive/blob/v0.1.1/KREDIT.md)
