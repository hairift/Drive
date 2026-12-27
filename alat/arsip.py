"""Bangun PWAD untuk port Speed. Jalankan dari akar proyek dengan Python dan FFmpeg."""
from pathlib import Path
from struct import pack
from subprocess import check_output
import re
import urllib.request

asal = Path('asal')
entri = {}

def gambar(nama, berkas, lebar, tinggi):
    piksel = check_output(['ffmpeg', '-loglevel', 'error', '-i', str(berkas),
                           '-vf', f'scale={lebar}:{tinggi}:flags=lanczos,vflip',
                           '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'])
    assert len(piksel) == lebar * tinggi * 3
    entri[nama] = pack('<ii', lebar, tinggi) + piksel

def kendaraan(i):
    induk = asal / f'{i}car{i}-trb1'
    teks = induk.with_suffix('.xml').read_bytes().decode('latin1')
    def nilai(bagian, kunci):
        ruas = teks.split('<section name="'+bagian+'">')[1].split('</section>')[0]
        return float(re.search('name="'+kunci+'"[^>]*val="([^"]+)"', ruas)[1])
    data = bytearray()
    for sisi in ('Front', 'Rear'):
        roda = sisi+' Right Wheel'
        x = nilai(sisi+' Axle','xpos')
        y = abs(nilai(roda,'ypos'))
        lebar = nilai(roda,'tire width') / 1000
        radius = nilai(roda,'rim diameter') * 0.0127 + lebar * nilai(roda,'tire height-width ratio')
        data.extend(pack('<4f', x,y,lebar,radius))
    # AC3D milik TRB1 menggunakan strip segitiga dengan sumbu depan +X.
    bagian = induk.with_suffix('.acc').read_text('latin1').split('OBJECT poly')[1:]
    for bentuk in bagian:
        if 'driver.rgb' in bentuk: continue
        baris = iter(bentuk.splitlines())
        for b in baris:
            if b.startswith('numvert '):
                titik = [list(map(float, next(baris).split())) for _ in range(int(b.split()[1]))]
            if b.startswith('refs '):
                jumlah = int(b.split()[1])
                data.extend(pack('<i', jumlah))
                for _ in range(jumlah):
                    indeks,u,v = next(baris).split()[:3]
                    x,y,z,nx,ny,nz = titik[int(indeks)]
                    data.extend(pack('<6f', z,y,-x,float(u),float(v),0.82+0.18*ny))
    entri['GT'+str(i)] = data
    gambar('CAT'+str(i), induk.with_suffix('.rgb'),512,512)
    gambar('BAN'+str(i), asal / f'{i}tex-wheel.rgb',128,128)
    if i<8: gambar('TIM'+str(i),asal / f'berniw{i}.rgb',512,512)

for i in range(1,9): kendaraan(i)
for i,nama in enumerate(['kloofendal_48d_partly_cloudy_puresky','venice_sunset',
                         'kloppenheim_06_puresky','sunflowers_puresky','asphalt_02',
                         'aerial_grass_rock','rocky_terrain_02']):
    berkas=Path('bahan')/(nama+'.jpg')
    if not berkas.exists():
        berkas.parent.mkdir(exist_ok=True)
        jalur='HDRIs/extra/Tonemapped%20JPG/'+nama if i<4 else 'Textures/jpg/1k/'+nama+'/'+nama+'_diff_1k'
        urllib.request.urlretrieve('https://dl.polyhaven.org/file/ph-assets/'+jalur+'.jpg',berkas)
    gambar('DUNIA'+str(i),berkas,2048 if i<4 else 512,1024 if i<4 else 512)
for i,nama in enumerate(['pohon','plum']):
    berkas=asal/(nama+'.png')
    piksel=check_output(['ffmpeg','-loglevel','error','-i',str(berkas),'-vf','scale=512:512,vflip',
                        '-pix_fmt','rgba','-f','rawvideo','-'])
    entri['POHON'+str(i)]=pack('<ii',512,512)+piksel
with open('data/retro.wad','wb') as arsip:
    arsip.write(bytes(12))
    indeks=bytearray()
    for nama,isi in entri.items():
        indeks.extend(pack('<ii8s',arsip.tell(),len(isi),nama.encode()))
        arsip.write(isi)
    akhir=arsip.tell()
    arsip.write(indeks)
    arsip.seek(0)
    arsip.write(pack('<4sii',b'PWAD',len(entri),akhir))

