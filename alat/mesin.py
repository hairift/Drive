"""Siapkan suara mobil TORCS dari arsip asli. Memerlukan Python 3 dan FFmpeg."""
from pathlib import Path
from subprocess import check_output
from array import array
from math import sqrt
import sys

for nama in ['f360', 'porsche_engine', 'lotus', 'viper_long', 'clkdtmb2']:
    sumber = Path('asal') / (nama + '.wav')
    # Kurangi gemuruh subbas dan nada tajam sebelum laju putar berubah.
    mentah = check_output(['ffmpeg', '-loglevel', 'error', '-i', str(sumber),
                           '-af', 'highpass=f=85,lowpass=f=2700', '-ar', '44100',
                           '-ac', '1', '-f', 's16le', '-'])
    suara = array('h', mentah)
    if sys.byteorder != 'little':
        suara.byteswap()
    # Sambungkan kedua ujung sepanjang 30 ms supaya pengulangan tidak berdetak.
    panjang = 1323
    for i in range(panjang):
        t = i / panjang
        suara[i] = round(suara[i-panjang]*(1-t) + suara[i]*t)
    del suara[-panjang:]
    rms = sqrt(sum(x*x for x in suara) / len(suara))
    pengali = min(9400/rms, 30000/max(map(abs, suara)))
    hasil = array('h', (round(x*pengali) for x in suara))
    if sys.byteorder != 'little':
        hasil.byteswap()
    (Path('data') / (nama + '.pcm')).write_bytes(hasil.tobytes())
