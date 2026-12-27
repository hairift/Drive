# RetroDrive

![Menu utama RetroDrive dengan mobil sport merah di Teluk Senja](dok/menu.png)

Balapan arkade bergaya 90-an untuk PC dan laptop Windows. Mulai dari garis belakang, cari celah di antara tujuh lawan, lalu gunakan nitro saat jalan mulai lurus. Pilih satu dari 12 mobil dan kejar waktu terbaik di empat lintasan.

**[Unduh RetroDrive untuk Windows](https://github.com/hairift/RetroDrive/releases/latest/download/RetroDrive-1.0.0-Windows.zip)** · [Catatan rilis](https://github.com/hairift/RetroDrive/releases/latest) · [Daftar kerja](TODO.md)

## Mulai bermain

1. Unduh ZIP Windows di atas dan pilih **Ekstrak semua**.
2. Buka **RetroDrive.exe** di folder hasil ekstraksi. Pertahankan folder `aset` di sampingnya. Game berjalan luring tanpa pemasangan.
3. Pilih **Balap cepat** dengan Enter. Coba **Embun Si** untuk kemudi ringan atau **Bara GT** untuk perpaduan tenaga dan kendali.
4. Pilih lintasan, tekan Enter, lalu tahan W saat hitung mundur selesai.

Paket berupa program Win32 yang ditujukan untuk Windows 10/11 pada komputer x86 atau x64. Gunakan keyboard. Jika game gagal membaca gambar atau musik, pastikan seluruh isi ZIP sudah diekstrak bersama.

<details>
<summary><strong>Buka galeri lengkap permainan</strong></summary>

### Menu dan garasi

![Menu](dok/menu.png)
![Garasi dengan 12 pilihan mobil](dok/garasi.png)
![Pilihan lintasan](dok/lintasan.png)

### Dari start sampai finis

![Hitung mundur](dok/start.png)
![Teluk Senja](dok/balap0.png)
![Puncak Hijau](dok/balap1.png)
![Kota Neon](dok/balap2.png)
![Lembah Bara](dok/balap3.png)
![Jeda](dok/jeda.png)
![Hasil balapan](dok/hasil.png)
![Rekor dari simulasi pengujian](dok/rekor.png)

### Pengaturan dan contoh aksara

![Bahasa Indonesia](dok/opsi0.png)
![Mandarin sederhana](dok/opsi2.png)
![Bahasa Jepang](dok/opsi3.png)
![Bahasa Rusia](dok/opsi4.png)
![Bahasa Korea](dok/opsi5.png)

Gambar ditangkap dari game dalam pengujian otomatis. Rekor contoh tidak ikut masuk ke profil pemain.

</details>

## Mode permainan

| Mode | Tujuan |
| --- | --- |
| Balap cepat | Pilih satu lintasan dan salip tujuh lawan. |
| Kejuaraan | Selesaikan empat lintasan berurutan. Posisi pertama memberi 8 poin, posisi terakhir 1 poin. Raih maksimal 32 poin. |
| Uji waktu | Balapan sendiri untuk memecahkan rekor lintasan. |

Kejuaraan berlangsung dalam satu sesi. Mengulangi balapan dari menu jeda mempertahankan poin dari lintasan sebelumnya. Kembali ke menu utama mengakhiri kejuaraan. Waktu terbaik setiap lintasan dihitung dari semua mode.

## Kontrol

| Tombol | Fungsi |
| --- | --- |
| W/S atau ↑/↓ | Navigasi menu, gas dan rem |
| A/D atau ←/→ | Kemudi, pilih mobil atau lintasan, ubah pengaturan |
| Enter | Konfirmasi |
| Shift atau spasi | Nitro saat gas ditekan |
| Esc | Kembali, jeda, atau lanjut dari jeda |
| P | Jeda saat balapan |
| F11 | Beralih antara jendela dan layar penuh |
| F12 | Simpan tangkapan layar BMP |

Lepas tombol nitro untuk mengisi energi. Nitro menambah hingga 65 km/jam. Kurangi laju menjelang tikungan karena mobil terdorong makin jauh ke luar saat melaju kencang. Berpindah aplikasi menjeda balapan.

## Garasi dan lintasan

| Mobil | Maksimum tanpa nitro | Mobil | Maksimum tanpa nitro |
| --- | ---: | --- | ---: |
| Bara GT | 268 km/jam | Nila SX | 270 km/jam |
| Kilat V12 | 286 km/jam | Guntur S | 280 km/jam |
| Bayu RS | 260 km/jam | Sakura | 250 km/jam |
| Embun Si | 246 km/jam | Ombak GT | 282 km/jam |
| Surya R | 274 km/jam | Lebah XR | 254 km/jam |
| Perak ZX | 264 km/jam | Garuda LM | 290 km/jam |

| Lintasan | Jarak | Suasana |
| --- | ---: | --- |
| Teluk Senja | 2,4 km | Pesisir saat matahari terbenam |
| Puncak Hijau | 2,8 km | Pegunungan tropis |
| Kota Neon | 3,2 km | Gedung dan lampu kota malam hari |
| Lembah Bara | 3,6 km | Ngarai merah dan lintasan gurun |

## Bahasa dan penyimpanan

Buka **Pengaturan** di baris keempat menu utama. Gunakan A/D pada baris pertama untuk memilih bahasa. Versi 1.0.0 memuat 15 bahasa, yaitu Indonesia, Inggris, Mandarin sederhana, Jepang, Rusia, Korea, Spanyol, Prancis, Jerman, Portugis, Italia, Turki, Melayu, Belanda, dan Polandia.

Di menu yang sama, atur musik, efek suara, tingkat kesulitan lawan, dan layar penuh. Tekan Esc untuk kembali. Game dibuka dalam jendela pada setiap sesi.

Ketik `%LOCALAPPDATA%\RetroDrive` di bilah alamat File Explorer untuk melihat `profil.ini` dan tangkapan layar. Untuk mencadangkan rekor, salin berkas profil ketika game ditutup.

## Membangun dari kode sumber

Kode ditulis dalam Object Pascal dengan proyek Delphi `RetroDrive.dpr`. Rilis Windows dibangun dan diuji memakai Free Pascal 3.2.2 target i386-win32 dalam mode Delphi Unicode. Kompilasi dengan IDE Embarcadero Delphi belum diuji.

Di PowerShell pada Windows dengan Scoop, jalankan perintah berikut dari akar repo.

```powershell
scoop install freepascal
.\bangun.ps1
.\RetroDrive.exe
```

Untuk membangun ZIP, mengujinya dari folder ekstraksi baru, dan menghasilkan checksum SHA-256, jalankan `.\kemas.ps1`. Hasil berada di `rilis`. Pengujian otomatis memakai profil terpisah dalam `.alat\uji` di sebelah program.

| Berkas | Tanggung jawab |
| --- | --- |
| `RetroDrive.dpr` | Jendela Windows, keyboard, dan simulasi bertahap 120 Hz |
| `sumber/Balapan.pas` | Karakter mobil, kemudi, lawan, tabrakan, dan skor |
| `sumber/Jalan.pas` | Proyeksi pseudo-3D dan penempatan sprite |
| `sumber/Kanvas.pas` | Gambar 640 × 360, tipografi, dan tangkapan layar |
| `sumber/Permainan.pas` | Menu, bahasa, profil, dan perpindahan mode |
| `sumber/Suara.pas` | Pencampuran audio melalui Windows waveOut |
| `sumber/Uji.inc` | Simulasi dan pemeriksaan alur permainan |

Untuk menambahkan bahasa, buat satu baris UTF-8 di `aset/bahasa.txt` mengikuti urutan 38 kolom pada baris Indonesia. Gunakan karakter `|` sebagai pemisah. Untuk aksara baru, tambahkan font yang sesuai pada `Kanvas.pas` dan perbarui cakupan karakter. Font Asia Timur dalam paket hanya mencakup karakter yang digunakan saat ini.

## Lisensi

Kode dan dokumentasi menggunakan [MIT](LICENSE). Lihat [kredit, sumber riset, dan lisensi aset](KREDIT.md) untuk musik CC0, sprite pohon, ilustrasi, dan font SIL OFL.
