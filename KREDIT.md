# Kredit dan lisensi RetroDrive

Kode dan dokumentasi RetroDrive dirilis dengan [lisensi MIT](LICENSE) oleh hairift. Anda boleh menggunakan, mengubah, membagikan, dan menjual salinan kode dengan tetap menyertakan pernyataan hak cipta dan izin. Perangkat lunak disediakan tanpa jaminan. Teks asli lisensi MIT disertakan untuk menjaga ketepatan ketentuan.

## Musik dan gambar pihak ketiga

Ketiga sumber berikut menggunakan [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).

| Berkas | Sumber dan pembuat | Pemakaian |
| --- | --- | --- |
| `aset/0.pcm` | [Pixel Sprinter](https://opengameart.org/content/pixel-sprinter) oleh Zane Little Music | Versi berulang untuk menu |
| `aset/1.pcm` dan `aset/2.pcm` | [Cool Highway (Remake)](https://opengameart.org/content/cool-highway-remake) oleh MintoDog | Versi 140 BPM dan Climax 155 BPM |
| `aset/pohon.bmp` | [Oasis Palm Trees](https://opengameart.org/content/oasis-palm-trees) oleh City Building Game Art, CityBuildingKit.com | Sprite PalmTree01 nomor 01 dengan latar hijau untuk transparansi |

Musik dikonversi dengan FFmpeg ke PCM bertanda 16 bit little-endian, mono, 22.050 Hz. Suara mesin, nitro, benturan, dan navigasi dibuat oleh kode Pascal saat permainan berjalan.

## Huruf

Noto Sans dari Google Fonts menggunakan SIL Open Font License 1.1. Versi ringkas dengan bobot 800 hanya memuat karakter yang diperlukan dan diberi nama keluarga baru Retrosc, Retrojp, dan Retrokr. Lisensi asli tetap berlaku pada berkas huruf.

- [Noto Sans SC](https://github.com/google/fonts/tree/main/ofl/notosanssc) · [Lisensi SC](aset/OFL-sc.txt)
- [Noto Sans JP](https://github.com/google/fonts/tree/main/ofl/notosansjp) · [Lisensi JP](aset/OFL-jp.txt)
- [Noto Sans KR](https://github.com/google/fonts/tree/main/ofl/notosanskr) · [Lisensi KR](aset/OFL-kr.txt)

Untuk alfabet Latin dan Kiril, game menggunakan Arial dari Windows. Font sistem tersebut tidak didistribusikan dalam paket.

## Ilustrasi dan referensi

Sampul, logo, panorama, dan sprite mobil dibuat khusus untuk RetroDrive dengan bantuan OpenAI ImageGen. Ikon berasal dari sprite mobil pertama. Nama kendaraan dan lokasi bersifat fiktif.

- [Lou's Pseudo 3D Page](https://www.extentofthejam.com/pseudo/index.html) menjadi acuan untuk proyeksi jalan per baris dan lengkungan menuju cakrawala.
- [Arsip Toyota Supra tahun 1993](https://global.toyota/en/detail/7868203) menjadi referensi karakter desain mobil sport era tersebut.
- GLSpeed dari folder referensi Speed-main dipelajari untuk pemisahan logika pemain, menu, dan suara mesin. Tidak ada kode, aset, atau data game Speed yang disertakan.
