unit Permainan;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, SysUtils, Classes, Math, IniFiles, Kanvas, Balapan, Jalan, Suara;
type THalaman=(utama,garasi,peta,opsi,rekor,lomba,jeda,hasil);
var halaman:THalaman; keluar,penuh:boolean; folder:string;
procedure buka;
procedure simpan;
procedure tombol(k:integer);
procedure perbarui(dt:double; arah:integer; gas,rem,nitro:boolean);
procedure gambar;
implementation
var
  pilihan:integer;
  kamus:array of array[0..37] of string;
  catatan:array[0..3] of integer;
  baru:boolean;

function kata(i:integer):string;
begin Result:=kamus[bahasa,i] end;

function jam(ms:integer):string;
begin
  Result:=Format('%.2d:%.2d.%.3d',[ms div 60000,(ms div 1000) mod 60,ms mod 1000]);
end;

procedure buka;
var i,j,p:integer; data:TFileStream; mentah:UTF8String; baris,s:string; daftar:string; awal:integer; arsip:TIniFile;
begin
  data:=TFileStream.Create('aset\bahasa.txt',fmOpenRead or fmShareDenyNone);
  try
    SetLength(mentah,data.Size); data.ReadBuffer(mentah[1],data.Size);
  finally data.Free end;
  // Simpan teks dalam UTF-16 sepanjang proses, termasuk saat memisah baris.
  daftar:=UTF8ToString(mentah)+#10;
  awal:=1;
  while awal<=length(daftar) do begin
    p:=awal;
    while (p<=length(daftar)) and (daftar[p]<>#10) do inc(p);
    baris:=Trim(copy(daftar,awal,p-awal));
    awal:=p+1;
    if baris='' then continue;
    i:=length(kamus); SetLength(kamus,i+1);
    baris:=baris+'|';
    for j:=0 to 37 do begin
      p:=pos('|',baris); s:=copy(baris,1,p-1);
      if s='' then raise Exception.Create('Terjemahan belum lengkap');
      kamus[i,j]:=s; delete(baris,1,p);
    end;
  end;
  folder:=GetEnvironmentVariable('LOCALAPPDATA')+'\RetroDrive\';
  if (ParamStr(1)='--uji') or (ParamStr(1)='--cuplikan') then folder:=ExtractFilePath(ParamStr(0))+'.alat\uji\';
  ForceDirectories(folder);
  arsip:=TIniFile.Create(folder+'profil.ini');
  try
    bahasa:=EnsureRange(arsip.ReadInteger('opsi','bahasa',0),0,high(kamus));
    kameraJauh:=arsip.ReadBool('opsi','kameraJauh',false);
    if (ParamStr(1)='--uji') or (ParamStr(1)='--cuplikan') then kameraJauh:=false;
    kesulitan:=EnsureRange(arsip.ReadInteger('opsi','tingkat',1),0,2);
    musik:=arsip.ReadBool('opsi','musik',true); efek:=arsip.ReadBool('opsi','efek',true);
    for i:=0 to 3 do catatan[i]:=arsip.ReadInteger('waktu',rute[i],0);
    if ParamStr(1)='--uji' then FillChar(catatan,sizeof(catatan),0);
  finally arsip.Free end;
end;

procedure simpan;
var i:integer; arsip:TIniFile;
begin
  arsip:=TIniFile.Create(folder+'profil.ini');
  try
    arsip.WriteBool('opsi','kameraJauh',kameraJauh);
    arsip.WriteInteger('opsi','bahasa',bahasa); arsip.WriteInteger('opsi','tingkat',kesulitan);
    arsip.WriteBool('opsi','musik',musik); arsip.WriteBool('opsi','efek',efek);
    for i:=0 to 3 do arsip.WriteInteger('waktu',rute[i],catatan[i]);
    arsip.UpdateFile;
  finally arsip.Free end;
end;

procedure pindah(tujuan:THalaman);
begin
  halaman:=tujuan; pilihan:=0;
  if tujuan=lomba then begin mulai; lagu:=1+lintasan mod 2 end
  else if tujuan<>jeda then lagu:=0;
end;

procedure tombol(k:integer);
var arah,jumlah:integer; terima,mundur:boolean;
begin
  if (k=ord('C')) and (halaman in [lomba,jeda]) then begin kameraJauh:=not kameraJauh; exit end;
  if k=VK_F11 then begin penuh:=not penuh; exit end;
  if k=VK_F12 then begin foto(folder+FormatDateTime('yyyymmdd-hhnnss-zzz',Now)+'.bmp'); exit end;
  terima:=k=VK_RETURN; mundur:=k=VK_ESCAPE;
  if halaman=lomba then begin
    if mundur or (k=ord('P')) then pindah(jeda);
    exit;
  end;
  arah:=0;
  case k of
    VK_LEFT,VK_UP,65,87:arah:=-1;
    VK_RIGHT,VK_DOWN,68,83:arah:=1;
  end;
  if (arah=0) and not terima and not mundur then exit;
  if terima then bunyi(960,100) else bunyi(620,55);
  jumlah:=0;
  case halaman of utama:jumlah:=6; opsi:jumlah:=5; jeda:jumlah:=3 end;
  if (jumlah>0) and ((halaman<>opsi) or (k in [VK_UP,VK_DOWN,87,83])) then
    pilihan:=(pilihan+arah+jumlah) mod jumlah;
  case halaman of
    utama:begin
      if mundur then pilihan:=5;
      if terima then case pilihan of
        0..2:begin jenis:=pilihan; poin:=0; pindah(garasi) end;
        3:pindah(opsi);
        4:pindah(rekor);
        5:keluar:=true;
      end;
    end;
    garasi:begin
      mobil:=(mobil+arah+12) mod 12;
      if mundur then pindah(utama);
      if terima then begin lintasan:=0; pindah(peta) end;
    end;
    peta:begin
      if jenis<>1 then lintasan:=(lintasan+arah+4) mod 4;
      if mundur then pindah(garasi);
      if terima then pindah(lomba);
    end;
    opsi:begin
      if mundur then begin simpan; pindah(utama) end
      else if terima or (k in [VK_LEFT,VK_RIGHT,65,68]) then begin
        if terima then arah:=1;
        case pilihan of
          0:bahasa:=(bahasa+arah+length(kamus)) mod length(kamus);
          1:musik:=not musik;
          2:efek:=not efek;
          3:kesulitan:=(kesulitan+arah+3) mod 3;
          4:penuh:=not penuh;
        end;
      end;
    end;
    rekor:if mundur or terima then pindah(utama);
    jeda:if mundur or terima then begin
      if mundur or (pilihan=0) then halaman:=lomba
      else if pilihan=1 then pindah(lomba) else pindah(utama);
    end;
    hasil:if mundur then pindah(utama) else if terima then begin
      if (jenis=1) and (lintasan<3) then begin inc(lintasan); pindah(lomba) end
      else pindah(utama);
    end;
  end;
end;

procedure perbarui(dt:double; arah:integer; gas,rem,nitro:boolean);
var sebelum,ms:integer;
begin
  if halaman<>lomba then exit;
  sebelum:=ceil(hitung);
  langkah(dt,arah,gas,rem,nitro);
  if benturan then bunyi(80,250);
  if ceil(hitung)<>sebelum then bunyi(1200-200*ceil(hitung),120);
  if not selesai then exit;
  ms:=round(waktu*1000);
  baru:=(catatan[lintasan]=0) or (ms<catatan[lintasan]);
  if baru then begin catatan[lintasan]:=ms; simpan end;
  bunyi(1240,300); pindah(hasil);
end;

procedure sorot(x,y,l:integer; aktif:boolean; const nama:string);
begin
  if aktif then begin
    pita(x-6,y-13,l,27,merah); pita(x,y-14,l,26,emas);
    teks(x+14,y-1,20,nama,gelap,0,l-26);
  end else teks(x+14,y,19,nama,putih,0,l-26);
end;

procedure judul(const nama:string);
begin
  kotak(0,0,640,360,gelap);
  pita(-18,12,390,37,merah); pita(-24,12,390,37,emas);
  teks(27,30,26,nama,gelap,0,310);
  teks(610,30,20,'RetroDrive',putih,2);
end;

procedure petunjuk(const isi:string);
begin
  kotak(0,332,640,28,$08091A);
  kotak(0,332,640,1,$484569);
  teks(320,345,14,isi,putih,1,605);
end;

procedure panelBalap;
var i:integer; s:string;
begin
  arena;
  pita(-20,9,152,39,$151524);
  if jenis=2 then s:=kata(3) else s:=kata(27)+'  '+IntToStr(peringkat)+'/8';
  teks(14,28,22,s,emas,0,116);
  pita(469,9,180,39,$151524);
  teks(622,28,24,jam(round(waktu*1000)),putih,2,137);
  kotak(164,22,289,5,gelap);
  kotak(164,22,round(289*min(1.0,jarak/panjang[lintasan])),5,emas);
  kotak(164+round(289*min(1.0,jarak/panjang[lintasan])),18,5,13,putih);
  if hitung>0 then begin
    teks(320,106,68,IntToStr(ceil(hitung)),emas,1);
    petunjuk('W  '+kata(32)+'      S  '+kata(33)+'      A / D  '+kata(34)+'      SHIFT  Nitro      ESC  '+kata(23));
    exit;
  end;
  for i:=0 to 23 do begin
    if i<round(kecepatan/15) then begin
      if i<17 then pita(473+i*6,302-i div 4,4,6+i div 4,emas)
      else pita(473+i*6,302-i div 4,4,6+i div 4,merah);
    end;
  end;
  teks(571,329,44,Format('%.3d',[round(kecepatan)]),emas,2);
  teks(625,337,15,'km/h',putih,2);
  pita(-18,315,203,33,$151524);
  teks(12,331,16,'NITRO',biru);
  for i:=0 to 9 do begin
    if turbo>i*10 then pita(73+i*10,324,8,15,biru)
    else pita(73+i*10,324,8,15,$383454);
  end;
  if waktu<0.7 then teks(320,106,42,kata(37),emas,1);
end;

procedure gambar;
const opsiKata:array[0..4] of integer=(12,13,14,15,35);
var i,y,n:integer; s,bantuan:string;
begin
  bantuan:='ENTER  '+kata(21)+'       ESC  '+kata(22);
  case halaman of
    utama:begin
      peragaan(0,true);
      kotak(0,0,640,12,$10111A);
      kotak(0,324,640,36,$10111A);
      kotak(0,322,640,2,merah);
      pita(-46,36,388,67,$161729);
      pita(-26,101,342,6,merah);
      for i:=0 to 3 do for n:=0 to 4 do
        if odd(i+n) then kotak(354+n*9-i*3,46+i*9,9,9,putih);
      teks(17,69,61,'RetroDrive',putih,0,312);
      for i:=0 to 5 do begin
        y:=143+i*30;
        if pilihan=i then begin
          pita(-14,y-13,220,26,$E82E20);
          pita(202,y-13,6,26,putih);
          pita(212,y-13,3,26,putih);
        end;
        teks(23,y,22,kata(i+1),putih,0,179);
      end;
      teks(23,341,14,'W / S      ENTER   '+kata(21)+'      F11   '+kata(35),putih,0,360);
      teks(616,341,14,'v2.0.0',emas,2);
    end;
    garasi:begin
      peragaan(mobil,false);
      kotak(0,0,640,49,gelap);
      teks(23,24,28,kata(7),putih);
      teks(613,24,23,Format('%.2d / 12',[mobil+1]),emas,2);
      kotak(0,252,640,81,gelap);
      pita(327,77,330,139,gelap);
      teks(369,101,26,namaMobil[mobil],emas);
      for i:=0 to 2 do begin
        y:=136+i*27;
        teks(359,y,15,kata(9+i),putih,0,112);
        case i of
          0:n:=(batas[mobil]-190);
          1:n:=dorong[mobil]*2-15;
          else n:=kendali[mobil];
        end;
        pita(478,y-4,105,10,$373551); pita(478,y-4,n,10,biru);
      end;
      for i:=0 to 11 do begin
        if i=mobil then pita(11+i*51,260,44,28,merah);
        teks(36+i*51,274,19,Format('%.2d',[i+1]),putih,1);
      end;
      teks(320,311,18,IntToStr(batas[mobil])+' km/h',emas,1);
      petunjuk('A / D     '+bantuan);
    end;
    peta:begin
      pratinjau(lintasan);
      kotak(0,0,640,46,gelap);
      if jenis=1 then s:=kata(2) else s:=kata(8);
      teks(21,22,25,s,putih);
      teks(611,22,21,namaMobil[mobil],emas,2);
      kotak(0,251,640,82,gelap);
      teks(22,274,26,rute[lintasan],emas);
      teks(608,274,21,IntToStr(panjang[lintasan])+' m',putih,2);
      for i:=0 to 3 do begin
        if i=lintasan then pita(12+i*155,296,148,27,merah);
        teks(91+i*155,310,16,rute[i],putih,1,138);
      end;
      if jenis<>1 then bantuan:='A / D     '+bantuan;
      petunjuk(bantuan);
    end;
    opsi:begin
      judul(kata(4));
      for i:=0 to 4 do begin
        y:=91+i*42;
        sorot(57,y,235,i=pilihan,kata(opsiKata[i]));
        case i of
          0:s:=kata(0);
          1:s:=kata(20-ord(musik));
          2:s:=kata(20-ord(efek));
          3:s:=kata(16+kesulitan);
          else s:=kata(20-ord(penuh));
        end;
        teks(462,y,19,'<   '+s+'   >',biru,1,248);
      end;
      petunjuk('W / S      A / D      '+bantuan);
    end;
    rekor:begin
      judul(kata(5));
      for i:=0 to 3 do begin
        y:=92+i*63;
        pita(-18,y-17,136,34,merah);
        teks(58,y,23,Format('%.2d',[i+1]),putih,1);
        teks(145,y,22,rute[i]);
        if catatan[i]=0 then s:='--:--.---' else s:=jam(catatan[i]);
        teks(605,y,22,s,emas,2);
      end;
      petunjuk('ESC  '+kata(22));
    end;
    lomba:panelBalap;
    jeda,hasil:begin
      arena;
      pita(153,60,286,222,gelap);
      if halaman=jeda then begin
        teks(327,90,30,kata(23),emas,1,245);
        for i:=0 to 2 do sorot(209-i*11,143+40*i,222,i=pilihan,kata(24+i));
      end else begin
        s:=kata(30);
        if baru then s:=kata(36);
        teks(339,93,26,s,emas,1,240);
        teks(330,135,20,jam(round(waktu*1000)),putih,1);
        if jenis<>2 then teks(321,166,19,kata(27)+'   '+IntToStr(peringkat)+'/8',biru,1);
        if jenis=1 then teks(310,197,18,kata(29)+'   '+IntToStr(poin)+'/32',putih,1);
        n:=26;
        if (jenis=1) and (lintasan<3) then n:=31;
        teks(300,245,16,'ENTER   '+kata(n),emas,1,240);
      end;
    end;
  end;
end;
end.
