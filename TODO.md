# Status pengerjaan 0.1.1

- [x] Perbarui nama game, program, arsip aset dan repositori menjadi Drive.
- [x] Adaptasi perhitungan transmisi, traksi, peringkat dan kejuaraan Speed.
- [x] Konversi delapan model TORCS, tekstur tim, roda dan foto lingkungan ke PWAD.
- [x] Muat delapan lintasan CSV, gerakan lateral mobil dan tiga kamera.
- [x] Tambahkan mode tunggal, latihan, kejuaraan, rekor, profil, pengaturan dan 15 bahasa.
- [x] Uji input SDL, balapan otomatis di delapan trek, posisi 20 pembalap, transmisi, audio mesin, simpan dan lanjut.
- [x] Ambil tangkapan layar dan cuplikan dari program. Ekstrak ZIP Windows dan uji ulang.

- [x] Uji sebelas kanal stereo, volume nol, arah tabrakan dan jeda antar benturan.

- [x] Uji tingkat suara mesin saat berakselerasi untuk semua mobil dan perbarui cuplikan dengan audio stereo.

## Perbedaan terhadap Speed

| Bagian | Drive 0.1.1 |
|---|---|
| Kompilasi | Free Pascal mode DelphiUnicode untuk Win32. Proyek GLSpeed asli menolak FPC. DelphiUnicode adalah mode kompatibilitas FPC. Proyek ini menggunakan Object Pascal dan dibangun dengan Free Pascal. |
| Mesin dan level | OpenGL, SDL2, PWAD khusus aset dan jalur CSV. Arsip speedh.jcl tidak tersedia dalam sumber yang dipelajari. Mesin DelphiDoom, BSP, episode JCL dan editor peta asli belum dipindahkan. |
| Simulasi | Kemudi mengubah sudut dan posisi lateral dengan bantuan mengikuti arah trek. Perilaku lawan dan benturan berbeda dari Speed. |
| Modifikasi | Pascal Script menangani poin kejuaraan. Konsol menyediakan enam perintah. API skrip lengkap dan mod Speed belum kompatibel. |
| Aset | Model TRB1 komunitas dan trek dari data TUM. Lingkungan sekitar trek merupakan interpretasi visual. |

Pengujian otomatis mencakup jalur permainan di Windows pada mesin pengembangan. Kenyamanan kamera, rasa kemudi dan performa pada perangkat lain tetap perlu dinilai saat bermain.
