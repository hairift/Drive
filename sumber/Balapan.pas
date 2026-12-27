unit Balapan;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Math, SysUtils;
const
  namaMobil: array[0..11] of string = ('BARA GT','KILAT V12','BAYU RS','EMBUN Si',
    'SURYA R','PERAK ZX','NILA SX','GUNTUR S','SAKURA','OMBAK GT','LEBAH XR','GARUDA LM');
  batas: array[0..11] of integer = (268,286,260,246,274,264,270,280,250,282,254,290);
  dorong: array[0..11] of integer = (46,40,49,55,45,48,47,43,54,41,52,39);
  kendali: array[0..11] of integer = (86,72,93,98,83,90,80,76,96,75,95,70);
  rute: array[0..3] of string = ('TELUK SENJA','PUNCAK HIJAU','KOTA NEON','LEMBAH BARA');
  panjang: array[0..3] of integer = (2400,2800,3200,3600);
type
  TPesaing = record
    meter, sisi, laju: double;
    mobil: integer;
  end;
var
  mobil, lintasan, kesulitan, jenis, peringkat, poin: integer;
  jarak, posisi, kecepatan, waktu, turbo, kebal, setir, hitung: double;
  lawan: array[1..7] of TPesaing;
  kamera,hadap:double;
  mengerem:boolean;
  melesat, benturan, selesai: boolean;
function belokan(meter:double):double;
procedure mulai;
procedure langkah(detik:double; arah:integer; gas,rem,nitro:boolean);
implementation

function belokan(meter:double):double;
var sudut:double;
begin
  sudut:=meter*2*pi/panjang[lintasan];
  Result:=(sin(sudut*(3+lintasan))*0.73+sin(sudut*7)*0.37)*min(1.0,meter/140);
end;

procedure mulai;
var i:integer;
begin
  kamera:=0; hadap:=0; mengerem:=false;
  jarak:=0; posisi:=0; kecepatan:=0; waktu:=0; turbo:=100;
  kebal:=0; setir:=0; hitung:=3; selesai:=false; melesat:=false; benturan:=false;
  peringkat:=8;
  for i:=1 to 7 do begin
    lawan[i].meter:=7+i*6;
    lawan[i].sisi:=((i mod 3)-1)*0.61;
    lawan[i].laju:=0;
    lawan[i].mobil:=(mobil+i*5) mod 12;
  end;
end;

procedure langkah(detik:double; arah:integer; gas,rem,nitro:boolean);
var i:integer; target,selisih,lengkung:double;
begin
  benturan:=false;
  if selesai then exit;
  if hitung>0 then begin hitung:=max(0.0,hitung-detik); exit end;
  waktu:=waktu+detik;
  kebal:=max(0.0,kebal-detik);
  lengkung:=belokan(jarak);
  melesat:=nitro and gas and not rem and (turbo>0) and (abs(posisi)<1);
  target:=batas[mobil];
  if melesat then begin
    turbo:=max(0.0,turbo-22*detik);
    target:=target+65;
  end else if not nitro then turbo:=min(100.0,turbo+3.5*detik);
  mengerem:=rem;
  if rem then kecepatan:=kecepatan-124*detik
  else if gas then begin
    if kecepatan<target then
      kecepatan:=min(target,kecepatan+(dorong[mobil]+ord(melesat)*100)*detik);
  end
  else kecepatan:=kecepatan-32*detik;
  if kecepatan>target then kecepatan:=max(target,kecepatan-105*detik);
  if (abs(posisi)>1) and (kecepatan>70) then kecepatan:=kecepatan-138*detik;
  kecepatan:=max(0.0,kecepatan);
  // Gaya ke luar tikungan meningkat sebanding kuadrat kecepatan.
  setir:=setir+(arah-setir)*min(1.0,9*detik);
  posisi:=posisi+detik*(setir*(0.92+kendali[mobil]/145)*min(1.0,kecepatan/45)
    -lengkung*sqr(kecepatan/245)*0.61);
  posisi:=EnsureRange(posisi,-1.12,1.12);
  // Kamera mengejar sebagian perpindahan mobil tanpa ikut mengayun atau miring.
  kamera:=kamera+(posisi*0.63-kamera)*min(1.0,6*detik);
  hadap:=hadap+(setir*min(1.0,kecepatan/36)*20-hadap)*min(1.0,10*detik);
  jarak:=jarak+kecepatan*detik/3.6;
  peringkat:=1;
  if jenis<>2 then for i:=1 to 7 do begin
    target:=162+kesulitan*20+i*6-abs(belokan(lawan[i].meter))*18+sin(waktu+i)*6;
    lawan[i].laju:=min(target,lawan[i].laju+detik*(30+i*1.3));
    lawan[i].meter:=lawan[i].meter+lawan[i].laju*detik/3.6;
    lawan[i].sisi:=((i mod 3)-1)*0.61+sin(waktu*0.9+i)*0.13;
    selisih:=lawan[i].meter-jarak;
    if selisih>0 then inc(peringkat);
    if (selisih>0) and (selisih<4.95) and (abs(posisi-lawan[i].sisi)<0.355)
       and (kecepatan>lawan[i].laju) and (kebal<=0) then begin
      kecepatan:=lawan[i].laju*0.79; kebal:=1.25; benturan:=true;
    end;
  end;
  selesai:=jarak>=panjang[lintasan];
  if selesai and (jenis=1) then inc(poin,9-peringkat);
end;
end.
