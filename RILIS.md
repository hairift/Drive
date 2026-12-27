## Drive untuk Windows

Unduh **[Drive-0.1.0-Windows.zip](https://github.com/hairift/Drive/releases/download/v0.1.0/Drive-0.1.0-Windows.zip)**, ekstrak semuanya dan jalankan **Drive.exe**. Folder data serta empat DLL sudah disertakan. Game berjalan luring dengan OpenGL.

[Cuplikan permainan 12 detik dengan audio stereo](https://github.com/hairift/Drive/releases/download/v0.1.0/Drive-0.1.0-Cuplikan.mp4) · [Galeri dan panduan](https://github.com/hairift/Drive/tree/v0.1.0#mulai-bermain) · [Kode sumber lengkap](https://github.com/hairift/Drive/archive/refs/tags/v0.1.0.zip)

### Rilis perdana

- Audio stereo dengan mesin lawan, sorakan di tribun, ban berdecit, perpindahan gigi dan benturan yang mengikuti arah serta kekuatan kontak.
- Delapan mobil GT TRB1 dari TORCS, tujuh pilihan corak tambahan dan suara mesin yang mengikuti RPM.
- Delapan sirkuit dengan geometri dari data TUM, mulai dari Norisring sampai Monza.
- Balapan 20 mobil, latihan sendiri dan kejuaraan delapan seri dengan progres tersimpan.
- Kamera dekat, jauh dan kap mobil, pandangan belakang serta peta lintasan.
- Transmisi otomatis atau manual, lima tingkat kesulitan, kontrol yang bisa diganti dan 15 bahasa.

Gunakan panah dan Enter di menu. W untuk gas, S untuk rem, A dan D untuk kemudi. Tekan C untuk mengganti kamera, Tab untuk peta dan Esc untuk jeda. Profil Drive tersimpan di `%LOCALAPPDATA%\Drive`.

### Verifikasi

ZIP hasil ekstraksi lulus 200 pemeriksaan otomatis di Windows. Untuk memeriksa unduhan, jalankan `Get-FileHash .\Drive-0.1.0-Windows.zip` di PowerShell dan cocokkan hasilnya dengan [SHA-256](https://github.com/hairift/Drive/releases/download/v0.1.0/Drive-0.1.0-Windows.zip.sha256).

Drive ditulis dalam Object Pascal dengan compiler Free Pascal, OpenGL dan SDL2. DelphiUnicode adalah mode kompatibilitas FPC. Dukungan arsip JCL, editor dan API skrip lengkap Speed belum tersedia. [Catatan teknis](https://github.com/hairift/Drive/blob/v0.1.0/TODO.md) · [Lisensi dan sumber aset](https://github.com/hairift/Drive/blob/v0.1.0/KREDIT.md)
