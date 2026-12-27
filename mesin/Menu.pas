unit Menu;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, Suara, SysUtils, Classes, IniFiles, Math, Sarana, Perlombaan, Transmisi, Skenario;
type THalaman=(beranda,garasi,persiapan,pilihan,kendali,rekor,balapan,jeda,hasil);
var
  halaman:THalaman;
  selesaiAplikasi,potret,petaBesar,konsol,menunggu,mengetik,adaSimpanan:boolean;
  tombol:array[0..9] of integer;
  tahan:array[0..511] of boolean;
  baris,kolom,halamanHasil:integer;
  catatan:array[0..7] of integer;
  masukan,balasan:string;
  profil:TIniFile;
function kata(i:integer):string;
function namaTombol(k:integer):string;
procedure bacaProfil;
procedure simpan;
procedure tekan(k:integer);
procedure detakLomba;
procedure pindah(h:THalaman);
implementation
function SDL_GetScancodeName(k:integer):PAnsiChar;cdecl;external sdl;
const
  awal:array[0..9] of integer=(26,22,4,7,21,8,20,6,43,44);
var kamus:array[0..14,0..48] of string;

function kata(i:integer):string;
begin Result:=kamus[bahasa,i] end;
function namaTombol(k:integer):string;
begin Result:=string(SDL_GetScancodeName(k)) end;

procedure bacaProfil;
var i,j,p:integer; teks:UTF8String; s,lama:string; f:TFileStream;
begin
  f:=TFileStream.Create('data/bahasa.txt',fmOpenRead or fmShareDenyNone);
  try SetLength(teks,f.Size);f.ReadBuffer(teks[1],f.Size) finally f.Free end;
  s:=UTF8ToString(teks)+'|';
  for i:=length(s) downto 1 do
    if s[i]=#10 then s[i]:='|' else if s[i]=#13 then delete(s,i,1);
  for i:=0 to 14 do for j:=0 to 48 do begin
    p:=pos('|',s);if p<2 then raise Exception.Create('Bahasa tidak lengkap');
    kamus[i,j]:=copy(s,1,p-1);delete(s,1,p);
  end;
  lama:=SysUtils.GetEnvironmentVariable('LOCALAPPDATA')+'\RetroDrive\GT99\profil.ini';
  direktori:=SysUtils.GetEnvironmentVariable('LOCALAPPDATA')+'\Drive\';
  if uji then direktori:=GetCurrentDir+'\uji\';
  ForceDirectories(direktori);
  if not uji and FileExists(lama) and not FileExists(direktori+'profil.ini') then
    CopyFileW(PWideChar(lama),PWideChar(direktori+'profil.ini'),true);
  profil:=TIniFile.Create(direktori+'profil.ini');
  with profil do begin
    bahasa:=EnsureRange(ReadInteger('opsi','bahasa',0),0,14);
    resolusi:=EnsureRange(ReadInteger('opsi','resolusi',0),0,3);
    musik:=EnsureRange(ReadInteger('opsi','musik',6),0,10);
    efek:=EnsureRange(ReadInteger('opsi','efek',8),0,10);
    kamera:=EnsureRange(ReadInteger('opsi','kamera',0),0,2);
    layarPenuh:=ReadBool('opsi','penuh',false);
    tanpaBatas:=ReadBool('opsi','bebas',false);
    aturan.nama:=copy(ReadString('opsi','nama','R01'),1,8);
    adaSimpanan:=ReadBool('piala','aktif',false);
    for i:=0 to 9 do tombol[i]:=EnsureRange(ReadInteger('tombol',IntToStr(i),awal[i]),1,511);
    for i:=0 to 7 do catatan[i]:=ReadInteger('rekor',sirkuit[i],-1);
  end;
  aturan.tingkat:=2; aturan.putaran:=2;
end;

procedure simpan;
var i:integer;
begin
  with profil do begin
    WriteInteger('opsi','bahasa',bahasa);WriteInteger('opsi','resolusi',resolusi);
    WriteInteger('opsi','musik',musik); WriteInteger('opsi','efek',efek);
    WriteInteger('opsi','kamera',kamera);WriteBool('opsi','penuh',layarPenuh);
    WriteBool('opsi','bebas',tanpaBatas);WriteString('opsi','nama',aturan.nama);
    for i:=0 to 9 do WriteInteger('tombol',IntToStr(i),tombol[i]);
    for i:=0 to 7 do WriteInteger('rekor',sirkuit[i],catatan[i]);
    UpdateFile;
  end;
end;

procedure piala(baca:boolean);
var i:integer;
  procedure angka(const k:string;var nilai:integer;minimum,maksimum:integer);
  begin
    if baca then nilai:=EnsureRange(profil.ReadInteger('piala',k,minimum),minimum,maksimum)
    else profil.WriteInteger('piala',k,nilai);
  end;
begin
  if baca then aturan.mode:=0;
  angka('seri',aturan.seri,0,7); angka('mobil',aturan.mobil,0,7);angka('tim',aturan.cat,0,1);
  angka('tingkat',aturan.tingkat,0,4); angka('putaran',aturan.putaran,2,10);
  for i:=0 to 19 do angka('poin'+IntToStr(i),tim[i].poin,0,800);
  if baca then begin
    aturan.manual:=profil.ReadBool('piala','manual',false);
    aturan.nama:=profil.ReadString('piala','nama','R01');
  end else begin
    profil.WriteString('piala','nama',aturan.nama);
    profil.WriteBool('piala','manual',aturan.manual);
    profil.WriteBool('piala','aktif',adaSimpanan);profil.UpdateFile;
  end;
end;

procedure pindah(h:THalaman);
begin
  halaman:=h;baris:=0;kolom:=0;halamanHasil:=0;
  menunggu:=false;mengetik:=false;konsol:=false;petaBesar:=false;
  lihatBelakang:=false;hening;
  if h in [balapan,jeda] then lagu(1) else lagu(0);
end;

procedure mulai(baru:boolean);
begin
  siapkanGrid(baru);pindah(balapan);
  if aturan.mode=0 then begin adaSimpanan:=true;piala(false) end;
end;

procedure detakLomba;
var sebelum:integer;
begin
  if (halaman<>balapan) or konsol then exit;
  sebelum:=hitung;
  lihatBelakang:=tahan[tombol[9]];
  simulasi(ord(tahan[tombol[3]] or tahan[79])-ord(tahan[tombol[2]] or tahan[80]),
    tahan[tombol[0]] or tahan[82],tahan[tombol[1]] or tahan[81],tahan[tombol[4]]);
  if (sebelum>0) and (hitung mod 35=0) then bunyi(550+ord(hitung=0)*450);
  suaraLomba(tahan[tombol[0]] or tahan[82] or otomatisUji,tahan[tombol[1]] or tahan[81]);
  if selesai then begin
    with tim[0] do if (catatan[aturan.seri]<0) or (terbaik<catatan[aturan.seri]) then
      catatan[aturan.seri]:=terbaik;
    if aturan.mode=0 then begin
      adaSimpanan:=aturan.seri<7;
      if adaSimpanan then inc(aturan.seri);
      piala(false);
      if adaSimpanan then dec(aturan.seri);
    end;
    simpan;pindah(hasil);halamanHasil:=ord(tim[0].peringkat>10);
  end;
end;

procedure perintah;
begin
  balasan:='PETA   KAMERA   FPS   ULANG   MENU   KELUAR';
  if masukan='PETA' then petaBesar:=not petaBesar
  else if masukan='KAMERA' then kamera:=(kamera+1) mod 3
  else if masukan='FPS' then begin tanpaBatas:=not tanpaBatas;aturLayar end
  else if masukan='ULANG' then mulai(false)
  else if masukan='MENU' then pindah(beranda)
  else if masukan='KELUAR' then selesaiAplikasi:=true
  else exit;
  balasan:='OK  '+masukan;
end;

procedure tekan(k:integer);
var atas,sisi,jumlah,i:integer; ya,batal:boolean;
begin
  ya:=k=40;batal:=k=41;
  if menunggu then begin
    if (k>0) and (k<=255) and not batal and not (k in [40,53,68,69,79..82]) then begin
      for i:=0 to 9 do if tombol[i]=k then tombol[i]:=tombol[baris];
      tombol[baris]:=k;
    end;
    menunggu:=false;exit;
  end;
  if mengetik or konsol then begin
    if k=42 then delete(masukan,length(masukan),1);
    if (k>=4) and (k<=39) and (length(masukan)<16) then masukan:=masukan+UpperCase(namaTombol(k));
    if ya then begin
      if konsol then perintah else if masukan<>'' then aturan.nama:=copy(masukan,1,8);
      mengetik:=false;masukan:='';
    end;
    if batal or (k=53) then begin konsol:=false;mengetik:=false end;
    exit;
  end;
  if k=68 then begin layarPenuh:=not layarPenuh;aturLayar;exit end;
  if k=69 then begin potret:=true;exit end;
  if halaman=balapan then begin
    if batal then pindah(jeda)
    else if k=53 then begin konsol:=true;hening;masukan:='';balasan:='PETA   KAMERA   FPS   ULANG   MENU   KELUAR' end
    else if k=tombol[7] then kamera:=(kamera+1) mod 3
    else if k=tombol[8] then petaBesar:=not petaBesar
    else if aturan.manual then begin
      if k=tombol[5] then ganti(tim[0].mesin,1,batas[aturan.mobil],false);
      if k=tombol[6] then ganti(tim[0].mesin,-1,batas[aturan.mobil],false);
    end;
    exit;
  end;
  atas:=0;sisi:=0;
  case k of
    82,26:atas:=-1;81,22:atas:=1;80,4:sisi:=-1;79,7:sisi:=1;
  end;
  if not (ya or batal) and (atas+sisi=0) then exit;
  bunyi(480+ord(ya)*300);
  jumlah:=1;
  case halaman of
    beranda:jumlah:=6+ord(adaSimpanan);
    persiapan:jumlah:=5;
    pilihan:jumlah:=9;
    kendali:jumlah:=10;
    jeda:jumlah:=3;
  end;
  baris:=(baris+atas+jumlah) mod jumlah;
  case halaman of
    beranda:begin
      if batal then baris:=5;
      if ya then case baris of
        0..2:begin
          case baris of 0:aturan.mode:=1;1:aturan.mode:=0;2:aturan.mode:=2 end;
          aturan.seri:=0;pindah(garasi);
        end;
        3:pindah(rekor);
        4:pindah(pilihan);
        5:selesaiAplikasi:=true;
        6:begin piala(true);mulai(false) end;
      end;
    end;
    garasi:begin
      aturan.mobil:=(aturan.mobil+sisi+8) mod 8;
      if (atas<>0) and (aturan.mobil<>7) then aturan.cat:=1-aturan.cat;
      if aturan.mobil=7 then aturan.cat:=0;
      if batal then pindah(beranda) else if ya then pindah(persiapan);
    end;
    persiapan:begin
      if batal then begin pindah(garasi);exit end;
      if ya and (baris=4) then begin mulai(true);exit end;
      case baris of
        0:if aturan.mode<>0 then aturan.seri:=(aturan.seri+sisi+8) mod 8;
        1:aturan.putaran:=2+(aturan.putaran-2+sisi+9) mod 9;
        2:if sisi<>0 then aturan.manual:=not aturan.manual;
        3:aturan.tingkat:=(aturan.tingkat+sisi+5) mod 5;
      end;
      if ya then inc(baris);
    end;
    pilihan:begin
      if batal then begin simpan;pindah(beranda);exit end;
      if ya then sisi:=1;
      if sisi<>0 then case baris of
        0:bahasa:=(bahasa+sisi+15) mod 15;
        1:begin musik:=(musik+sisi+11) mod 11;lagu(0) end;
        2:efek:=(efek+sisi+11) mod 11;
        3:begin layarPenuh:=not layarPenuh;aturLayar end;
        4:begin resolusi:=(resolusi+sisi+4) mod 4;aturLayar end;
        5:begin tanpaBatas:=not tanpaBatas;aturLayar end;
        6:kamera:=(kamera+sisi+3) mod 3;
        7:begin mengetik:=true;masukan:='' end;
        8:pindah(kendali);
      end;
    end;
    kendali:if batal then pindah(pilihan) else if ya then menunggu:=true;
    rekor:if ya or batal then pindah(beranda);
    jeda:if batal or (ya and (baris=0)) then pindah(balapan)
      else if ya and (baris=1) then mulai(false) else if ya then pindah(beranda);
    hasil:begin
      if sisi<>0 then halamanHasil:=1-halamanHasil;
      if ya and (aturan.mode=0) and adaSimpanan then begin piala(true);mulai(false) end
      else if ya or batal then pindah(beranda);
    end;
  end;
end;
end.
