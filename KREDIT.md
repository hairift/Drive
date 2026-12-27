# Kredit dan lisensi RetroDrive

Kode dan dokumentasi RetroDrive dirilis dengan [lisensi MIT](LICENSE) oleh hairift. Anda boleh menggunakan, mengubah, membagikan, dan menjual salinan kode dengan tetap menyertakan pernyataan hak cipta dan izin. Perangkat lunak disediakan tanpa jaminan. Teks asli lisensi MIT disertakan untuk menjaga ketepatan ketentuan.

## Musik dan model pihak ketiga

Ketiga sumber berikut menggunakan [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).

| Berkas | Sumber dan pembuat | Pemakaian |
| --- | --- | --- |
| `aset/0.pcm` | [Pixel Sprinter](https://opengameart.org/content/pixel-sprinter) oleh Zane Little Music | Versi berulang untuk menu |
| `aset/1.pcm` dan `aset/2.pcm` | [Cool Highway (Remake)](https://opengameart.org/content/cool-highway-remake) oleh MintoDog | Versi 140 BPM dan Climax 155 BPM |
| `aset/mobil/*.rdm` dan `*.rgb` | [PSX Style Cars](https://opengameart.org/content/psx-style-cars) oleh GGBotNet, paket Agustus 2023 | Model 01, 02, 03, dan 05 beserta varian cat. Bodi dan roda dipisahkan agar dapat bergerak sendiri. |

Geometri OBJ dikonversi menjadi segitiga dengan koordinat tekstur. Berkas RDM menyimpan lima bagian berurutan, yaitu bodi dan empat roda. Setiap bagian berisi jumlah verteks Int32, tiga koordinat pusat Single, lalu lima nilai Single per verteks untuk X, Y, Z, U, dan V. Data memakai urutan little-endian. Tekstur RGB berukuran 128 × 128 piksel dengan baris bawah lebih dahulu. Kode menyesuaikan warna cat merah, proporsi, spoiler, lampu rem, bayangan, dan efek nitro.

Musik dikonversi dengan FFmpeg ke PCM bertanda 16 bit little-endian, mono, 22.050 Hz. Suara mesin, nitro, benturan, dan navigasi dibuat oleh kode Pascal saat permainan berjalan.

## Huruf

Noto Sans dari Google Fonts menggunakan SIL Open Font License 1.1. Versi ringkas dengan bobot 800 hanya memuat karakter yang diperlukan dan diberi nama keluarga baru Retrosc, Retrojp, dan Retrokr. Lisensi asli tetap berlaku pada berkas huruf.

- [Noto Sans SC](https://github.com/google/fonts/tree/main/ofl/notosanssc) · [Lisensi SC](aset/OFL-sc.txt)
- [Noto Sans JP](https://github.com/google/fonts/tree/main/ofl/notosansjp) · [Lisensi JP](aset/OFL-jp.txt)
- [Noto Sans KR](https://github.com/google/fonts/tree/main/ofl/notosanskr) · [Lisensi KR](aset/OFL-kr.txt)

[Racing Sans One](https://github.com/google/fonts/tree/main/ofl/racingsansone) karya Pablo Impallari dan Rodrigo Fuenzalida digunakan pada judul serta teks Latin berukuran besar. [Lisensi SIL OFL 1.1](aset/OFL-balap.txt).

Untuk teks kecil Latin dan alfabet Kiril, game menggunakan Arial dari Windows. Font sistem tersebut tidak didistribusikan dalam paket.

## Tampilan dan referensi

Menu, garasi, dan balapan menggunakan model yang sama. Ikon diambil dari hasil render model kendaraan. Jalan, bangunan, pepohonan, langit, dan pegunungan digambar melalui kode Pascal dan OpenGL. Versi 2.0 tidak menyertakan ilustrasi AI dari versi 1.0.

- [Kode Speed](https://github.com/jval1972/Speed/tree/main/Speed) dipelajari sebagai referensi pengaturan belokan dan pemisahan logika mobil, menu, dan suara. Tidak ada kode atau aset Speed yang disertakan.
- [Arsip Toyota Supra tahun 1993](https://global.toyota/en/detail/7868203) menjadi salah satu acuan awal karakter mobil sport era tersebut. Nama mobil dan lintasan RetroDrive bersifat fiktif.
