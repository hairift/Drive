# Kredit Drive

Kode adaptasi Drive 0.1.1 dirilis dengan GNU GPL versi 2 atau lebih baru. Lihat LICENSE dan [kode sumber versi ini](https://github.com/hairift/Drive/archive/refs/tags/v0.1.1.zip). Unduh arsip sumber untuk memperoleh kode, bahan model dan skrip konversi. Lisensi asli tiap aset tetap berlaku.

## Dasar permainan

[Speed oleh Jim Valavanis](https://github.com/jval1972/Speed) menjadi dasar adaptasi perhitungan transmisi, daya cengkeram, urutan lomba dan kejuaraan. Pemberitahuan hak cipta Noriaworks, id Software dan Jim Valavanis ada di Transmisi.pas dan Perlombaan.pas. Versi ini mengganti pemuatan lintasan, penyaji grafis, menu dan integrasi platform.

Dibuat dengan [RemObjects Pascal Script](https://github.com/remobjects/pascalscript) oleh Carlo Kok dan RemObjects Software, LLC. Perubahan untuk Free Pascal ditandai dalam sumber. Lisensinya ada di pustaka/skrip/LICENSE.md dalam sumber dan LICENSE.md dalam paket Windows.

## Mobil dan lintasan

- Delapan model [TORCS TRB1](https://github.com/fmirus/torcs-1.3.7/tree/main/data/cars/models) dari car1-trb1 sampai car8-trb1. Eric Espie, Jean-Christophe Durieu, Bernhard Wymann, Olaf Saßnick, ViPeR, Andrew Sumner, Christophe Guionneau, Eliam Speedychonchon dan Wolf-Dieter Beelitz. Lihat car1-trb1.txt sampai car8-trb1.txt untuk kredit tiap model. Model dan tekstur dasar beserta adaptasinya mengikuti Free Art License di data/LAL.txt. Dimensi roda dibaca dari konfigurasi XML TORCS. Berkas asli ada di asal/.
- Corak tambahan dari [tim berniw TORCS](https://github.com/fmirus/torcs-1.3.7/tree/main/src/drivers/berniw) karya Bernhard Wymann. Lihat baca.html dan GPL. Skrip alat/arsip.py mengubah sumbu model, mengonversi tekstur dan menyusun arsip PWAD. Nama dan tanda pada mobil berasal dari karya masing-masing pembuat.
- Delapan CSV dari [Racetrack Database, Technical University of Munich](https://github.com/TUMFTM/racetrack-database), LGPL v3. Lihat data/TUM-README.md, data/TUM-LICENSE dan data/GPL-3.txt. Kredit data peta kepada [© kontributor OpenStreetMap](https://www.openstreetmap.org/copyright). Game menghitung tepi jalan dari garis tengah dan lebar trek.

## Gambar, musik dan suara

- Panorama dan permukaan [Poly Haven, CC0](https://polyhaven.com/license). [Kloofendal 48d](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky), [Venice Sunset](https://polyhaven.com/a/venice_sunset), [Kloppenheim 06](https://polyhaven.com/a/kloppenheim_06_puresky), [Sunflowers](https://polyhaven.com/a/sunflowers_puresky), [Asphalt 02](https://polyhaven.com/a/asphalt_02), [Aerial Grass Rock](https://polyhaven.com/a/aerial_grass_rock) dan [Rocky Terrain 02](https://polyhaven.com/a/rocky_terrain_02).
- [Horse Chestnut Tree](https://opengameart.org/content/horse-chestnut-tree) dan [Purple Leaf Plum Tree](https://opengameart.org/content/purple-leaf-plum-tree) oleh Onsemeliot, opsi CC0.
- [Pixel Sprinter](https://opengameart.org/content/pixel-sprinter) oleh Zane Little Music dan [Cool Highway Remake](https://opengameart.org/content/cool-highway-remake) oleh MintoDog, CC0.
- [Racing Car Engine Sound Loops](https://opengameart.org/content/racing-car-engine-sound-loops) oleh domasx2, CC0. Sampel loop_4_0.wav untuk mesin lawan.
- [Pustaka suara TORCS 1.3.7](https://github.com/fmirus/torcs-1.3.7/tree/8134c27be99bc2039f51fd821129e1ddf7514f64/data/data/sound) oleh para kontributor TORCS. Berkas f360.wav, porsche_engine.wav, lotus.wav, viper_long.wav dan clkdtmb2.wav mengikuti pilihan mesin di XML tiap mobil. Berkas asli di asal/ mengikuti [ketentuan distribusi TORCS](https://github.com/fmirus/torcs-1.3.7/blob/8134c27be99bc2039f51fd821129e1ddf7514f64/README). Skrip alat/mesin.py menyaring frekuensi, menghaluskan sambungan dan menyeimbangkan tingkat suara.
- [Free Crowd Cheering Sounds](https://opengameart.org/content/free-crowd-cheering-sounds) oleh Gregor Quendel, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Rekaman 03 Strong Cheering I dipotong, disaring dan diberi transisi volume.
- [Car Tire Squeal Skid Loop](https://opengameart.org/content/car-tire-squeal-skid-loop) oleh audible-edge (Tom Haigh), [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
- [Crash Collision](https://opengameart.org/content/crash-collision) oleh qubodup serta [Metal Impact Sounds](https://opengameart.org/content/metal-impact-sounds) oleh BMacZero, CC0. Sampel qubodup-crash, thud2 dan thud3 dipakai untuk kontak bodi, pergantian gigi dan pagar.

Sebelas sampel efek diubah menjadi PCM mono 44.100 Hz 16 bit. Pemutar mengubah laju, volume dan posisi stereo saat bermain.

## Pustaka dan huruf

- [SDL 2.32.8](https://github.com/libsdl-org/SDL/releases/tag/release-2.32.8), [SDL_mixer 2.8.1](https://github.com/libsdl-org/SDL_mixer/releases/tag/release-2.8.1) dan [SDL_ttf 2.24.0](https://github.com/libsdl-org/SDL_ttf/releases/tag/release-2.24.0). Lihat data/SDL*.txt, data/LICENSE.xmp.txt untuk libxmp dan data/FTL.txt untuk FreeType. Sebagian perangkat lunak ini © The FreeType Project (www.freetype.org). Seluruh hak dilindungi.
- [Google Fonts](https://github.com/google/fonts/tree/main/ofl) menyediakan Black Ops One, Barlow Condensed dan Noto Sans SC, JP, KR. Tiga berkas Noto dipangkas dan dinamai Sirkuit oleh alat/huruf.py. Lihat data/OFL-*.txt untuk SIL Open Font License.
