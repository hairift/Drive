from pathlib import Path
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
for kode in ['sc','jp','kr']:
 huruf=TTFont('bahan/'+kode+'.ttf')
 pilih=subset.Subsetter()
 pilih.populate(text=Path('data/bahasa.txt').read_text('utf8')+''.join(map(chr,range(32,127))))
 pilih.subset(huruf)
 instantiateVariableFont(huruf,{'wght':700},inplace=True)
 for catatan in huruf['name'].names:
  if catatan.nameID in [1,4,6,16]:catatan.string=('Sirkuit'+kode).encode(catatan.getEncoding())
 huruf.save('data/'+kode+'.ttf')
