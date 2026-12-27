unit Perlombaan;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
{ Adaptasi pengurutan Speed/speed_path.pas dan konfigurasi speed_championship.pas.
  Copyright (C) 1995 Noriaworks, 1993-1996 id Software, Inc.
  Copyright (C) 2004-2022 Jim Valavanis. GPL-2.0-or-later. }
interface
uses SysUtils, Classes, Math, Transmisi;
const
  sirkuit:array[0..7] of string=('Norisring','Sepang','BrandsHatch','Melbourne','Zandvoort','Montreal','Spielberg','Monza');
  negara:array[0..7] of string=('DEU','MYS','GBR','AUS','NLD','CAN','AUT','ITA');
  urutan:array[0..7] of integer=(6,3,2,1,4,5,7,8);
  nama:array[0..7] of string=('TRB1 / 06','TRB1 / 03','TRB1 / 02','TRB1 / 01','TRB1 / 04','TRB1 / 05','TRB1 / 07','TRB1 / 08');
  pembalap:array[0..19] of string=('ARI','RIO','EKA','SEN','JAY','LIA','MAX','TAK','KAI','VEN','TED','INA','GIO','RAY','HAN','ALI','KIM','BEN','RIN','SAM');
var hadiah:array[1..10] of integer=(20,15,12,10,8,6,4,3,2,1);
type
  TTepi=record x,z,arah,lebar:double end;
  TSirkuit=record
    ruas:array of TTepi;
    panjang,langkah,xmin,xmaks,zmin,zmaks:double;
  end;
  TPilot=record
    mesin:TMesin;
    jarak,sisi,yaw,putar:double;
    tipe,peringkat,finis,lap,awal,terakhir,terbaik,poin:integer;
  end;
  TTim=array[0..19] of TPilot;
  TAturan=record
    mode,seri,putaran,tingkat,mobil,jumlah,cat:integer;
    manual:boolean;
    nama:string;
  end;
var
  peta:array[0..7] of TSirkuit;
  aturan:TAturan;
  tim,sebelum:TTim;
  jedaGambar,sampingLama,arahLama:double;
  peringkat:array[1..20] of integer;
  waktu,hitung,kamera,tabrak:integer;
  dayaBentur,arahBentur:double;
  kenaPagar:boolean;
  samping,putarKamera:double;
  selesai,lihatBelakang,otomatisUji:boolean;
procedure bacaJalur;
procedure siapkanGrid(baru:boolean);
procedure simulasi(arah:integer;gas,rem,mundur:boolean);
function lintas(d:double):TTepi;
function selisih(a,b:double):double;
function putaran(d:double):double;
function kelokan(d:double):double;
function jam(t:integer):string;
function panjang:double;
implementation

function jam(t:integer):string;
begin
  if t<0 then exit('--:--.---');
  Result:=Format('%.2d:%.2d.%.3d',[t div 2100,(t div 35) mod 60,(t mod 35)*1000 div 35]);
end;

function panjang:double;
begin Result:=peta[aturan.seri].panjang end;

function selisih(a,b:double):double;
begin Result:=a-b; while Result>pi do Result:=Result-2*pi;while Result< -pi do Result:=Result+2*pi end;

procedure bacaJalur;
var n,i,j,k,u:integer; data,angka:TStringList; fmt:TFormatSettings; a,b:TTepi;
begin
  fmt:=DefaultFormatSettings;fmt.DecimalSeparator:='.';
  data:=TStringList.Create;angka:=TStringList.Create;angka.Delimiter:=',';angka.StrictDelimiter:=true;
  try
    for n:=0 to 7 do with peta[n] do begin
      data.LoadFromFile('data/'+sirkuit[n]+'.csv');
      k:=data.Count-1;
      if k<20 then raise Exception.Create(sirkuit[n]);
      SetLength(ruas,k);
      panjang:=0;
      for i:=0 to k-1 do begin
        angka.DelimitedText:=data[i+1];
        ruas[i].x:=StrToFloat(angka[0],fmt);
        ruas[i].z:=-StrToFloat(angka[1],fmt);
        ruas[i].lebar:=EnsureRange((StrToFloat(angka[2],fmt)+StrToFloat(angka[3],fmt))/2,6.0,10.0);
        xmin:=min(xmin,ruas[i].x);xmaks:=max(xmaks,ruas[i].x);
        zmin:=min(zmin,ruas[i].z);zmaks:=max(zmaks,ruas[i].z);
      end;
      for i:=0 to k-1 do begin
        j:=(i+1) mod k; u:=(i+k-1) mod k;
        a:=ruas[u]; b:=ruas[j];
        ruas[i].arah:=arctan2(b.x-a.x,a.z-b.z);
        panjang:=panjang+hypot(b.x-ruas[i].x,b.z-ruas[i].z);
      end;
      langkah:=panjang/k;
    end;
  finally data.Free;angka.Free end;
end;

function putaran(d:double):double;
begin Result:=d-floor(d/panjang)*panjang end;

function lintas(d:double):TTepi;
var i,j:integer; f:double; a,b:TTepi;
begin
  with peta[aturan.seri] do begin
    f:=putaran(d)/langkah; i:=min(high(ruas),floor(f)); j:=(i+1) mod length(ruas); f:=f-i;
    a:=ruas[i]; b:=ruas[j];
    Result.x:=a.x+(b.x-a.x)*f; Result.z:=a.z+(b.z-a.z)*f;
    Result.arah:=a.arah+selisih(b.arah,a.arah)*f;
    Result.lebar:=a.lebar+(b.lebar-a.lebar)*f;
  end;
end;

function kelokan(d:double):double;
begin Result:=selisih(lintas(d+24).arah,lintas(d-6).arah) end;

procedure urutkan;
var i,j,k:integer;
  function unggul(a,b:integer):boolean;
  begin
    if tim[a].finis>0 then Result:=(tim[b].finis=0) or (tim[a].finis<tim[b].finis)
    else Result:=(tim[b].finis=0) and (tim[a].jarak>tim[b].jarak);
  end;
begin
  for i:=1 to aturan.jumlah do begin
    k:=i-1;j:=i;
    while (j>1) and unggul(k,peringkat[j-1]) do begin
      peringkat[j]:=peringkat[j-1]; dec(j);
    end;
    peringkat[j]:=k;
  end;
  for i:=1 to aturan.jumlah do tim[peringkat[i]].peringkat:=i;
end;

procedure siapkanGrid(baru:boolean);
var i,p:integer;
begin
  if aturan.mode=2 then aturan.jumlah:=1 else aturan.jumlah:=20;
  for i:=0 to 19 do begin
    p:=tim[i].poin; FillChar(tim[i],sizeof(TPilot),0);
    with tim[i] do begin
      if not baru then poin:=p;
      tipe:=(aturan.mobil+i*3) mod 8;
      jarak:=-6.5*(aturan.jumlah-i)-2;
      sisi:=(2*(i mod 2)-1)*2.15;
      mesin.gigi:=1;
    end;
  end;
  if aturan.mode=2 then tim[0].sisi:=0;
  hitung:=105;waktu:=0;selesai:=false;tabrak:=0;
  samping:=tim[0].sisi;putarKamera:=lintas(tim[0].jarak).arah;
  sebelum:=tim;sampingLama:=samping;arahLama:=putarKamera;
  urutkan;
end;

procedure simulasi(arah:integer;gas,rem,mundur:boolean);
var i,j,k,medan:integer; batasJalan,v,kurva,tujuan,beda,lateral,batasAI,tikungan:double;
    mesinOtomatis,akselerasi,pengereman:boolean;
begin
  dayaBentur:=0;kenaPagar:=false;
  if selesai then exit;
  if hitung>0 then begin dec(hitung); exit end;
  sebelum:=tim;sampingLama:=samping;arahLama:=putarKamera;
  inc(waktu);if tabrak>0 then dec(tabrak);
  for i:=0 to aturan.jumlah-1 do with tim[i] do begin
    if finis>0 then continue;
    v:=laju(mesin);
    kurva:=kelokan(jarak);
    batasJalan:=lintas(jarak).lebar;
    mesinOtomatis:=(i<>0) or otomatisUji;
    akselerasi:=gas;pengereman:=rem;lateral:=arah;
    if mesinOtomatis then begin
      batasAI:=batas[tipe]*(0.64+aturan.tingkat*0.053+i*0.005);
      for k:=0 to 6 do begin
        tikungan:=abs(kelokan(jarak+k*18));
        batasAI:=min(batasAI,75+34/sqrt(0.01+tikungan)+k*18);
      end;
      tujuan:=(2*(i mod 2)-1)*1.85+sin(i+waktu*0.01)*0.7;
      for j:=0 to aturan.jumlah-1 do if j<>i then begin
        beda:=tim[j].jarak-jarak;
        if (beda>0) and (beda<13) and (abs(tim[j].sisi-sisi)<2.25) then begin
          tujuan:=-sign(tim[j].sisi+0.01)*3.2;
          if beda<6 then batasAI:=min(batasAI,laju(tim[j].mesin)*0.9);
        end;
      end;
      akselerasi:=v<batasAI; pengereman:=v>batasAI+6;
      lateral:=EnsureRange((tujuan-sisi)*0.56-yaw*0.055+kurva*0.46,-1.0,1.0);
    end;
    medan:=0;
    if abs(sisi)>batasJalan then medan:=1+aturan.seri mod 3;
    gerak(mesin,tipe,medan,akselerasi,pengereman,(i=0) and mundur,mesinOtomatis or not aturan.manual,lateral);
    v:=laju(mesin);
    yaw:=yaw+(lateral*(16-6*abs(v)/320)-yaw)*0.21;
    // Koordinat lateral dalam meter. Radius kecil menambah gaya keluar tikungan.
    sisi:=sisi+(sin(degToRad(yaw))*sign(v)*min(46.0,abs(v)/3.6)
      -EnsureRange(kurva,-1.0,1.0)*sqr(v/190)*5.5)/detak;
    if abs(sisi)>batasJalan+1.55 then begin
      sisi:=sign(sisi)*(batasJalan+1.55);
      if (i=0) and (tabrak=0) then begin
        kenaPagar:=true;dayaBentur:=min(1.0,abs(v)/180);arahBentur:=sign(sisi);
        tabrak:=14;mesin.kecepatan:=mesin.kecepatan*3 div 4;
      end;
    end;
    putar:=putar+v/3.6/detak;
    jarak:=max(-220.0,jarak+v*cos(degToRad(yaw))/3.6/detak);
    if (jarak>=0) and (lap=0) then begin lap:=1;awal:=waktu end;
    if (lap>0) and (jarak>=lap*panjang) then begin
      terakhir:=waktu-awal; awal:=waktu;
      if (terbaik=0) or (terakhir<terbaik) then terbaik:=terakhir;
      if lap=aturan.putaran then finis:=waktu else inc(lap);
    end;
  end;
  for i:=0 to aturan.jumlah-2 do for j:=i+1 to aturan.jumlah-1 do begin
    beda:=tim[j].jarak-tim[i].jarak;
    if (abs(beda)<4.5) and (abs(tim[i].sisi-tim[j].sisi)<1.92)
      and (tim[i].finis+tim[j].finis=0) then begin
      if i=0 then begin
        tabrak:=12;
        dayaBentur:=min(1.0,0.12+abs(laju(tim[i].mesin)-laju(tim[j].mesin))/100);
        arahBentur:=(tim[j].sisi-tim[i].sisi)/2;
      end;
      if beda>=0 then begin
        tim[i].jarak:=tim[j].jarak-4.51;
        tim[i].mesin.kecepatan:=min(tim[i].mesin.kecepatan,tim[j].mesin.kecepatan*9 div 10);
      end else begin
        tim[j].jarak:=tim[i].jarak-4.51;
        tim[j].mesin.kecepatan:=min(tim[j].mesin.kecepatan,tim[i].mesin.kecepatan*9 div 10);
      end;
    end;
  end;
  urutkan;
  samping:=samping+(tim[0].sisi*0.69-samping)*0.16;
  putarKamera:=putarKamera+selisih(lintas(tim[0].jarak+4).arah,putarKamera)*0.28;
  if abs(putarKamera)>pi then putarKamera:=selisih(putarKamera,0);
  selesai:=tim[0].finis>0;
  if selesai and (aturan.mode=0) then for i:=0 to 9 do
    inc(tim[peringkat[i+1]].poin,hadiah[i+1]);
end;
end.
