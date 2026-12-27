unit Jalan;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Math, SysUtils, Kanvas, Balapan;
procedure arena;
procedure mobilDi(nomor,x,y,lebar,miring:integer);
implementation
const
  tanah:array[0..3] of cardinal=($864559,$379651,$282350,$D98044);
  aspal:array[0..3] of cardinal=($514D63,$57596B,$353452,$665461);
  cakrawala=145;

procedure mobilDi(nomor,x,y,lebar,miring:integer);
var tinggi,i,radius:integer;
begin
  tinggi:=round(lebar*0.55);
  for i:=-tinggi div 11 to tinggi div 11 do begin
    radius:=round(lebar*0.4*sqrt(max(0.0,1-sqr(i*10/(tinggi+1)))));
    kotak(x-radius,y-tinggi div 12+i,2*radius+1,1,$100F23);
  end;
  salin(kendaraan,(nomor mod 4)*220,nomor div 4*148,220,148,
    x-lebar div 2,y-tinggi,lebar,tinggi,true,miring);
end;

procedure tepi(x,y,ukuran,arah,urutan:integer);
var i:integer;
begin
  if ukuran<2 then exit;
  if urutan mod 4=0 then begin
    kotak(x-ukuran div 18,y-ukuran,ukuran div 9+1,ukuran,$201D35);
    kotak(x-ukuran div 2,y-ukuran,ukuran,ukuran div 2,$18152D);
    for i:=-1 to 1 do
      pitA(x+i*ukuran div 4-ukuran div 10,y-ukuran*9 div 10,ukuran div 8+1,ukuran div 3,emas);
  end else if lintasan=2 then begin
    kotak(x-ukuran div 29,y-ukuran*2,ukuran div 14+1,ukuran*2,$131839);
    kotak(x-ukuran div 30,y-ukuran*2,ukuran div 36+1,ukuran*2,$807BC9);
    if arah>0 then x:=x-ukuran div 2;
    kotak(x,y-ukuran*2,ukuran div 2,ukuran div 12+1,biru);
    kotak(x,y-ukuran*2,ukuran div 2,ukuran div 28+1,putih);
  end else if lintasan=3 then begin
    kotak(x,y-ukuran*2,ukuran div 22+1,ukuran*2,$392245);
    for i:=0 to ukuran div 2 do begin
      if arah>0 then
        kotak(x+i,y-ukuran*2+i div 3,1,(ukuran-i*2) div 3,merah)
      else kotak(x-i,y-ukuran*2+i div 3,1,(ukuran-i*2) div 3,emas);
    end;
  end else begin
    salin(pohon,0,0,128,160,x-ukuran,y-ukuran*5 div 2,ukuran*2,ukuran*5 div 2,true);
  end;
end;

procedure arena;
var i,j,y,tengah,lebar,pinggir,garis,corak,uk,geser,nomor,x:integer;
    jauh,skala,lengkung,sisa:double;
    dasar,permukaan:cardinal;
begin
  lengkung:=belokan(jarak);
  geser:=160+round(sin(jarak/310)*102+lengkung*40);
  salin(langit,geser,lintasan*160+2,640,156,0,0,640,cakrawala);
  // Setiap baris mewakili sepotong jalan. Jarak berbanding terbalik
  // dengan selisih tinggi piksel dari cakrawala.
  for y:=cakrawala to 359 do begin
    skala:=(y-cakrawala+1)/155;
    jauh:=min(600.0,9/skala-9);
    tengah:=320-round(posisi*246*skala)+round(lengkung*165*sqr(1-min(1.0,skala)));
    lebar:=round(246*skala);
    pinggir:=max(1,round(17*skala));
    garis:=max(1,round(5*skala));
    corak:=floor((jarak+jauh+8)/4);
    dasar:=tanah[lintasan]; permukaan:=aspal[lintasan];
    if odd(corak) then inc(dasar,$090705);
    if odd(corak div 2) then inc(permukaan,$040405);
    kotak(0,y,640,1,dasar);
    if lintasan=0 then kotak(0,y,max(0,tengah-lebar*2),1,$664D91+cardinal(corak and 3)*$070506);
    if odd(corak) then dasar:=merah else dasar:=putih;
    kotak(tengah-lebar-pinggir,y,(lebar+pinggir)*2,1,dasar);
    kotak(tengah-lebar,y,2*lebar,1,permukaan);
    for i:=-1 to 1 do if i<>0 then begin
      x:=tengah+i*(lebar-garis*2);
      kotak(x,y,garis,1,putih);
      if corak mod 3<>0 then kotak(tengah+i*lebar div 3,y,garis,1,$EAE3CC);

    end;
    sisa:=panjang[lintasan]-jarak-jauh;
    if abs(sisa)<1.2 then for j:=0 to 23 do begin
      if odd(j+floor(sisa*2)) then dasar:=gelap else dasar:=putih;
      kotak(tengah-lebar+j*lebar div 12,y,lebar div 12+1,1,dasar);
    end;
  end;
  // Pagar mengikuti perspektif jalan dan memantulkan warna lingkungan.
  for y:=cakrawala+1 to 359 do begin
    skala:=(y-cakrawala+1)/155;
    tengah:=320-round(posisi*246*skala)+round(lengkung*165*sqr(1-min(1.0,skala)));
    uk:=max(1,round(22*skala));
    for i:=-1 to 1 do if i<>0 then begin
      x:=tengah+i*round(295*skala);
      kotak(x,y-uk,5,uk,$363047);
      kotak(x,y-uk,5,uk div 4+1,$E5DAD9);
      if lintasan=2 then kotak(x,y-uk div 2,5,2,biru)
      else kotak(x,y-uk div 2,5,uk div 5+1,$978998);
    end;
  end;
  // Objek jauh digambar dahulu agar mobil terdekat menutupi lawan di depan.
  for j:=18 downto 0 do begin
    nomor:=floor(jarak/14)+j;
    jauh:=nomor*14-jarak;
    if jauh< -2 then continue;
    skala:=9/(9+jauh);
    tengah:=320-round(posisi*246*skala)+round(lengkung*165*sqr(1-skala));
    y:=cakrawala+round(155*skala);
    uk:=round(115*skala);
    for i:=-1 to 1 do if i<>0 then begin
      x:=tengah+i*round(295*skala);
      kotak(x-uk div 24,y-uk div 3,uk div 12+1,uk div 3,putih);
      kotak(x-uk div 24,y-uk div 3,uk div 12+1,uk div 9,merah);
      if (nomor mod 2=0) or (i=1) then tepi(tengah+i*round(360*skala),y,uk,i,nomor);
    end;
  end;
  if jenis<>2 then for i:=7 downto 1 do begin
    jauh:=lawan[i].meter-jarak;
    if (jauh< -2) or (jauh>230) then continue;
    skala:=9/(9+jauh);
    x:=320+round((lawan[i].sisi-posisi)*246*skala+lengkung*165*sqr(1-skala));
    mobilDi(lawan[i].mobil,x,cakrawala+round(155*skala),round(126*skala),0);
  end;
  if melesat then for i:=0 to 26 do begin
    y:=292+i;
    uk:=max(1,(27-i) div 3);
    x:=320-24-i div 3;
    kotak(x-uk,y,uk*2,1,$3273EA);
    kotak(x-uk div 2,y,uk,1,biru);
    kotak(640-x-uk,y,uk*2,1,$3273EA);
    kotak(640-x-uk div 2,y,uk,1,biru);
  end;
  x:=320;
  if kebal>1 then inc(x,round(5*sin(waktu*100)));
  mobilDi(mobil,x,300+ord((abs(posisi)>1) and odd(trunc(jarak))),126,round(setir*8));
end;
end.
