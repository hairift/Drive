unit Transmisi;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
{ Adaptasi Speed/speed_cars.pas dan speed_race.pas, diubah untuk RetroDrive 2026.
  Copyright (C) 1995 Noriaworks, 1993-1996 id Software, Inc.
  Copyright (C) 2004-2022 Jim Valavanis. GPL-2.0-or-later, lihat LICENSE. }
interface
uses Math;
const
  skala=4370;
  detak=35;
  puncak=13000;
  batas:array[0..7] of integer=(299,307,294,301,315,292,320,312);
type
  TMesin=record
    gigi,tujuan,jeda,kunci,rpm,kecepatan:integer;
    roda,selip:double;
  end;
procedure ganti(var m:TMesin; arah,maks:integer; otomatis:boolean);
procedure gerak(var m:TMesin; tipe,medan:integer; gas,rem,mundur,otomatis:boolean; arah:double);
function laju(const m:TMesin):double;
implementation
const
  daya:array[-1..6,0..15] of integer=(
    (64,56,32,0,0,0,0,0,0,0,0,0,0,0,0,0),
    (0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0),
    (64,64,64,32,16,1,0,0,0,0,0,0,0,0,0,0),
    (32,48,64,64,64,32,16,1,0,0,0,0,0,0,0,0),
    (16,24,32,48,64,64,64,48,32,16,2,0,0,0,0,0),
    (12,16,24,32,48,64,64,64,64,48,32,16,4,0,0,0),
    (8,12,16,24,32,40,48,54,64,64,64,48,32,16,8,0),
    (4,6,8,12,16,24,32,40,48,56,64,64,64,48,32,16));
  rendah:array[0..3] of integer=(224,150,100,80);
  tinggi:array[0..3] of integer=(255,220,180,150);

function laju(const m:TMesin):double;
begin Result:=m.kecepatan/skala end;

function kolom(const m:TMesin;maks:integer):integer;
begin Result:=min(15,abs(m.kecepatan) div (maks*skala div 16)) end;

procedure ganti(var m:TMesin;arah,maks:integer;otomatis:boolean);
var baru:integer;
begin
  baru:=m.gigi+arah;
  if (m.jeda+m.kunci>0) or (baru<1) or (baru>6) then exit;
  if daya[baru,kolom(m,maks)]=0 then exit;
  m.tujuan:=baru;
  if otomatis then m.jeda:=detak div 8 else m.jeda:=detak div 16;
  m.kunci:=m.jeda;
end;

procedure gerak(var m:TMesin;tipe,medan:integer;gas,rem,mundur,otomatis:boolean;arah:double);
var f,torsi,maks,cengkeram,tuju,i:integer; sudut:double;
begin
  maks:=batas[tipe]; f:=kolom(m,maks);
  if m.jeda>0 then begin
    dec(m.jeda); if m.jeda=0 then m.gigi:=m.tujuan;
  end else if m.kunci>0 then dec(m.kunci);
  if mundur and (m.kecepatan<=0) then m.gigi:=-1
  else if gas and (m.gigi<=0) then m.gigi:=1;
  if otomatis and (m.gigi>0) then begin
    if (m.gigi<6) and (daya[m.gigi,f]<daya[m.gigi+1,f]) then ganti(m,1,maks,true)
    else if (m.gigi>1) and (daya[m.gigi,f]<daya[m.gigi-1,f]) then ganti(m,-1,maks,true);
  end;
  cengkeram:=rendah[medan]+Random(tinggi[medan]-rendah[medan]+1);
  torsi:=0;
  if rem or (mundur and (m.kecepatan>0)) then torsi:=-12800
  else if mundur then torsi:=-3480
  else if gas then begin
    if m.jeda=0 then torsi:=(5900+115*tipe)*daya[m.gigi,f] div 64;
  end else torsi:=-min(1800,abs(m.kecepatan))*sign(m.kecepatan);
  if (m.kecepatan<0) and not mundur then torsi:=min(9600,-m.kecepatan);
  m.kecepatan:=EnsureRange(m.kecepatan+int64(torsi)*cengkeram div 255,-50*skala,maks*skala);
  if rem and not mundur then m.kecepatan:=max(0,m.kecepatan);
  if cengkeram<224 then m.kecepatan:=(7*m.kecepatan+m.kecepatan*cengkeram div 255) div 8;
  if arah<>0 then m.roda:=EnsureRange(m.roda+arah*2,-20.0,20.0)
  else m.roda:=m.roda-sign(m.roda)*min(abs(m.roda),1.0+ord(laju(m)>maks/2));
  sudut:=max(0.0,laju(m)/maks);
  m.selip:=m.selip*15/16;
  if laju(m)>10 then m.selip:=EnsureRange(m.selip+m.roda*sudut/16,-20*sudut,20*sudut);
  tuju:=0;
  if (m.jeda=0) and (m.gigi<>0) then begin
    i:=0;
    while (i<16) and (daya[m.gigi,i]<>0) do inc(i);
    tuju:=min(puncak,(abs(m.kecepatan) div skala)*puncak div max(1,i*maks div 16));
  end;
  m.rpm:=m.rpm+EnsureRange(tuju-m.rpm,-370,370);
end;
end.
