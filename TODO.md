# Status pengerjaan 3.0.0

- [x] Ganti kode, menu, lintasan dan mobil versi 2 di pohon kerja.
- [x] Adaptasi perhitungan transmisi, traksi, peringkat dan kejuaraan Speed.
- [x] Konversi delapan model TORCS, tekstur tim, roda dan foto lingkungan ke PWAD.
- [x] Muat delapan lintasan CSV, gerakan lateral mobil dan tiga kamera.
- [x] Tambahkan mode tunggal, latihan, kejuaraan, rekor, profil, pengaturan dan 15 bahasa.
- [x] Uji input SDL, balapan otomatis di delapan trek, posisi 20 pembalap, transmisi, audio mesin, simpan dan lanjut.
- [x] Ambil tangkapan layar dan cuplikan dari program. Ekstrak ZIP Windows dan uji ulang.

## Perbedaan terhadap Speed

| Bagian | RetroDrive 3.0.0 |
|---|---|
| Kompilasi | Free Pascal mode DelphiUnicode untuk Win32. Proyek GLSpeed asli menolak FPC. Kompilasi dengan Embarcadero Delphi belum diuji. |
| Mesin dan level | OpenGL, SDL2, PWAD khusus aset dan jalur CSV. Arsip speedh.jcl tidak tersedia dalam sumber yang dipelajari. Mesin DelphiDoom, BSP, episode JCL dan editor peta asli belum dipindahkan. |
| Simulasi | Kemudi mengubah sudut dan posisi lateral dengan bantuan mengikuti arah trek. Perilaku lawan dan benturan berbeda dari Speed. |
| Modifikasi | Pascal Script menangani poin kejuaraan. Konsol menyediakan enam perintah. API skrip lengkap dan mod Speed belum kompatibel. |
| Aset | Model TRB1 komunitas dan trek dari data TUM. Lingkungan sekitar trek merupakan interpretasi visual. |

Pengujian otomatis mencakup jalur permainan di Windows pada mesin pengembangan. Kenyamanan kamera, rasa kemudi dan performa pada perangkat lain tetap perlu dinilai saat bermain.
