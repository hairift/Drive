# Drive

[Unduh untuk Windows • 0.1.1](https://github.com/hairift/Drive/releases/download/v0.1.1/Drive-0.1.1-Windows.zip) · [Catatan rilis](RILIS.md)

Berangkat dari posisi ke-20 di Norisring. Cari celah di antara dua baris mobil, lepas gas sebelum tikungan pertama, lalu kejar waktu terbaikmu.

## Cuplikan balapan

[![Cuplikan tiga mobil di lintasan. Klik untuk mengunduh MP4 bersuara.](dokumentasi/Drive.webp)](https://github.com/hairift/Drive/releases/download/v0.1.1/Drive-0.1.1-Cuplikan.mp4)

[Unduh MP4 dengan suara mesin stereo · 12 detik](https://github.com/hairift/Drive/releases/download/v0.1.1/Drive-0.1.1-Cuplikan.mp4)

## Mulai bermain

1. Ekstrak seluruh ZIP Windows dan buka **Drive.exe**. Biarkan folder data dan empat DLL di samping program. Game bisa dimainkan luring.
2. Pilih **Latihan** untuk menjajal lintasan sendiri, **Balapan tunggal** untuk menghadapi 19 lawan atau **Kejuaraan** untuk mengikuti delapan seri.
3. Gunakan panah kiri dan kanan di garasi untuk memilih mobil. Panah atas dan bawah mengganti tim pada tujuh model. Tekan Enter.
4. Atur 2–10 putaran, transmisi dan satu dari lima tingkat kesulitan. Pilih **Mulai**. Untuk melihat lebih banyak jalan di depan, tekan C sekali dari kamera awal.

| Tombol | Fungsi |
|---|---|
| W, S, A, D atau panah | Gas, rem, kiri, kanan |
| R | Mundur dari posisi berhenti |
| E dan Q | Naik dan turun gigi saat memakai transmisi manual |
| C, Spasi, Tab | Ganti kamera, tahan untuk melihat belakang, buka peta |
| Enter, Esc | Pilih, kembali atau jeda |
| F11, F12 | Ubah layar penuh, simpan gambar BMP |

Tekan kiri atau kanan untuk membaca halaman kedua hasil lomba. **Lanjutkan kejuaraan** muncul di menu utama setelah satu seri selesai selama masih ada seri tersisa. Pengaturan, rekor dan progres tersimpan di `%LOCALAPPDATA%\Drive\profil.ini`. Gambar F12 masuk ke folder yang sama.

Di **Pengaturan**, ubah nama, kontrol, musik, efek, kamera, resolusi dan bahasa. Tersedia bahasa Indonesia, Inggris, Mandarin sederhana, Jepang, Rusia, Korea, Spanyol, Prancis, Jerman, Portugis, Italia, Turki, Melayu, Belanda dan Polandia.

![Menu utama](dokumentasi/utama.png)

<details>
<summary>Buka galeri lengkap dari dalam game</summary>

![Garasi](dokumentasi/garasi.png)

![Persiapan](dokumentasi/sirkuit.png)

![Grid](dokumentasi/start.png)

![Kamera jauh](dokumentasi/jauh0.png)

![Kamera kap](dokumentasi/kap.png)

![Pandangan belakang](dokumentasi/belakang.png)

![Peta](dokumentasi/peta.png)

![Sepang](dokumentasi/putaran1.png)

![Brands Hatch](dokumentasi/putaran2.png)

![Melbourne](dokumentasi/putaran3.png)

![Zandvoort](dokumentasi/putaran4.png)

![Montreal](dokumentasi/putaran5.png)

![Spielberg](dokumentasi/putaran6.png)

![Monza](dokumentasi/putaran7.png)

![Jeda](dokumentasi/jeda.png)

![Hasil](dokumentasi/hasil.png)

![Catatan waktu](dokumentasi/rekor.png)

![Kontrol](dokumentasi/kendali.png)

![Indonesia](dokumentasi/opsi0.png)

![Mandarin](dokumentasi/opsi2.png)

![Jepang](dokumentasi/opsi3.png)

![Rusia](dokumentasi/opsi4.png)

![Korea](dokumentasi/opsi5.png)

</details>

## Mobil dan sirkuit

Delapan model balap TRB1 berasal dari TORCS. Beberapa memakai bagian model 360 Modena dan Porsche GT3 RS. Model komunitas ini tidak mewakili replika resmi pabrikan.

Garis tengah dan lebar jalan mengikuti data Technical University of Munich. Urutan kejuaraan dimulai di Norisring, lalu Sepang, Brands Hatch, Melbourne, Zandvoort, Montreal, Spielberg dan Monza. Pagar, tribun dan lanskap disusun untuk permainan. Pemandangan bisa berbeda dari lokasi asli.

## Suara di lintasan

Delapan mobil memakai lima rekaman mesin sesuai model TORCS. Coba tahan gas saat hitung mundur, lalu dengarkan perubahan RPM ketika naik gigi. Suara lawan terdekat bergeser dari kiri ke kanan sesuai posisinya. Sorakan menguat saat melewati tribun di sekitar garis start. Rem keras atau belokan tajam pada kecepatan tinggi memicu bunyi ban. Benturan pagar menambahkan dentang logam.

Untuk mendengar efek lebih jelas, buka **Pengaturan** dan turunkan **Musik**. Pengaturan **Efek suara** mengendalikan seluruh suara balapan. Saat pertama dibuka, Drive menyalin profil GT 99 lama jika tersedia dan belum ada profil Drive.

## Membangun dari sumber

Kode game menggunakan **Object Pascal** dengan compiler **Free Pascal**. Direktif DelphiUnicode mengaktifkan mode kompatibilitas bahasa pada FPC.

Gunakan Windows dengan OpenGL, PowerShell dan Free Pascal 3.2.2 target i386-win32. Tambahkan direktori fpc.exe dan fpcres.exe ke PATH atau gunakan pemasangan Scoop. DLL dan aset permainan tersedia di repositori.

```powershell
.\bangun.ps1
.\Drive.exe
```

Jalankan `.\kemas.ps1` untuk mengompilasi ulang, mengemas, mengekstrak dan menguji ZIP dalam folder terpisah. Hasilnya ada di keluaran/. Untuk menguji tanpa mengemas, jalankan `Start-Process .\Drive.exe -ArgumentList '--uji' -Wait` lalu periksa uji/hasil.txt. Mode uji memerlukan sesi grafis dan memakai profil terpisah.

| Berkas | Tanggung jawab |
|---|---|
| Drive.dpr | Antrean masukan, simulasi 35 langkah per detik dan interpolasi |
| mesin/Transmisi.pas dan Perlombaan.pas | Akselerasi, gigi, traksi, kemudi, lawan, tabrakan dan hasil |
| mesin/Arsip.pas dan Lintasan.pas | PWAD, model, roda, lintasan 3D dan kamera |
| mesin/Menu.pas dan Panel.pas | Profil, kontrol, menu dan instrumen |
| mesin/Sarana.pas | SDL, teks, musik dan tangkapan layar |
| mesin/Suara.pas | Pemutaran sebelas sampel PCM, volume dinamis dan arah suara stereo |
| mesin/Skenario.pas dan data/kejuaraan.ps | Fungsi Poin untuk sepuluh posisi teratas |

Saat balapan, tekan tombol aksen grave di bawah Esc pada papan ketik AS, ketik PETA, KAMERA, FPS, ULANG, MENU atau KELUAR lalu tekan Enter. Esc menutup konsol. Untuk mengganti musik balap, letakkan berkas musik MOD di data/pilihan.mod.

Jalankan `python alat/mesin.py` untuk mengolah ulang lima berkas WAV di asal/ menjadi sampel mesin. Skrip memerlukan Python 3 dan FFmpeg.

Untuk menyusun ulang data/drive.wad, jalankan `python alat/arsip.py` dari akar proyek dengan Python 3 dan FFmpeg di PATH. Skrip mengunduh foto Poly Haven jika perlu. Untuk memperbarui huruf setelah menyunting data/bahasa.txt, pasang FontTools dan simpan Noto Sans SC, JP dan KR versi variabel dari Google Fonts di bahan/sc.ttf, bahan/jp.ttf dan bahan/kr.ttf. Jalankan `python alat/huruf.py`.

## Lisensi dan cakupan

Adaptasi [Speed](https://github.com/jval1972/Speed) ini memakai [GPL versi 2 atau lebih baru](LICENSE). Dibuat dengan [RemObjects Pascal Script](https://github.com/remobjects/pascalscript). Lihat [kredit dan lisensi tiap aset](KREDIT.md) serta [daftar pekerjaan dan perbedaan dari Speed](TODO.md).
