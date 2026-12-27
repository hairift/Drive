unit Kanvas;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, SysUtils, Math, Classes;
const
  putih=$FFF9E7; gelap=$0D1028; emas=$FFDB32; merah=$FF3947; biru=$60E6FF;
type
  TLayar=array[0..359,0..639] of cardinal;
var
  layar:^TLayar;
  dc:HDC;
  bahasa:integer;
procedure siapkan;
procedure tutup;
procedure kotak(x,y,l,t:integer; warna:cardinal);
procedure pita(x,y,l,t:integer; warna:cardinal);
procedure teks(x,y,uk:integer; const isi:string; warna:cardinal=putih; rata:integer=0; batas:integer=630);
procedure foto(const nama:string);
implementation
var
  info:TBitmapInfo;
  bidang,asal:HGDIOBJ;
  huruf:array[0..4,1..80] of HFONT;

function pasang(nama:PWideChar; opsi:cardinal; data:pointer):integer; stdcall;
  external 'gdi32.dll' name 'AddFontResourceExW';
function lepas(nama:PWideChar; opsi:cardinal; data:pointer):longbool; stdcall;
  external 'gdi32.dll' name 'RemoveFontResourceExW';
const kode:array[1..4] of string=('sc','jp','kr','balap');

procedure siapkan;
var i:integer;
begin
  dc:=CreateCompatibleDC(0);
  with info.bmiHeader do begin
    biSize:=SizeOf(TBitmapInfoHeader); biWidth:=640; biHeight:=-360;
    biPlanes:=1; biBitCount:=32; biCompression:=BI_RGB;
  end;
  bidang:=CreateDIBSection(dc,info,DIB_RGB_COLORS,pointer(layar),0,0);
  asal:=SelectObject(dc,bidang);
  SetBkMode(dc,TRANSPARENT);
  for i:=1 to 4 do pasang(PWideChar('aset\'+kode[i]+'.ttf'),16,nil);


end;

procedure tutup;
var i,j:integer;
begin
  SelectObject(dc,asal); DeleteObject(bidang); DeleteDC(dc);
  for i:=0 to 4 do for j:=1 to 80 do
    if huruf[i,j]<>0 then DeleteObject(huruf[i,j]);
  for i:=1 to 4 do lepas(PWideChar('aset\'+kode[i]+'.ttf'),16,nil);
end;

procedure kotak(x,y,l,t:integer; warna:cardinal);
var i,j:integer;
begin
  for j:=max(0,y) to min(359,y+t-1) do
    for i:=max(0,x) to min(639,x+l-1) do layar^[j,i]:=warna;
end;

procedure pita(x,y,l,t:integer; warna:cardinal);
var i:integer;
begin
  for i:=0 to t-1 do kotak(x+(t-i) div 3,y+i,l,1,warna);
end;

procedure teks(x,y,uk:integer; const isi:string; warna:cardinal; rata,batas:integer);
var jenis:integer; nama:string; luas:TSize; lama:HGDIOBJ;
begin
  jenis:=0;
  case bahasa of 2:jenis:=1; 3:jenis:=2; 5:jenis:=3 end;
  nama:='Arial';
  if (jenis=0) and (bahasa<>4) and (uk>=17) then jenis:=4;
  if (isi='RetroDrive') or (isi='RETRODRIVE') then jenis:=4;
  if jenis>0 then nama:='Retro'+kode[jenis];
  if jenis=4 then nama:='Racing Sans One';
  lama:=GetCurrentObject(dc,OBJ_FONT);
  repeat
    if huruf[jenis,uk]=0 then
      huruf[jenis,uk]:=CreateFontW(-uk,0,0,0,400+ord(jenis<>4)*500,ord(jenis=0),0,0,DEFAULT_CHARSET,
        OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,ANTIALIASED_QUALITY,0,PWideChar(nama));
    SelectObject(dc,huruf[jenis,uk]);
    GetTextExtentPoint32W(dc,PWideChar(isi),length(isi),luas);
    dec(uk);
  until (luas.cx<=batas) or (uk<=7);
  x:=x-luas.cx*rata div 2;
  y:=y-luas.cy div 2;
  if warna<>gelap then begin
    SetTextColor(dc,RGB(9,8,28));
    TextOutW(dc,x-1,y,PWideChar(isi),length(isi));
    TextOutW(dc,x,y-1,PWideChar(isi),length(isi));
    TextOutW(dc,x+1,y+2,PWideChar(isi),length(isi));
  end;
  SetTextColor(dc,RGB((warna shr 16) and 255,(warna shr 8) and 255,warna and 255));
  TextOutW(dc,x,y,PWideChar(isi),length(isi));
  SelectObject(dc,lama);
  GdiFlush;
end;

procedure foto(const nama:string);
var berkas:TFileStream; kepala:TBitmapFileHeader;
begin
  FillChar(kepala,sizeof(kepala),0);
  kepala.bfType:=$4D42; kepala.bfOffBits:=sizeof(kepala)+sizeof(TBitmapInfoHeader);
  kepala.bfSize:=kepala.bfOffBits+sizeof(TLayar);
  berkas:=TFileStream.Create(nama,fmCreate);
  try
    berkas.WriteBuffer(kepala,sizeof(kepala));
    berkas.WriteBuffer(info.bmiHeader,sizeof(TBitmapInfoHeader));
    berkas.WriteBuffer(layar^,sizeof(TLayar));
  finally berkas.Free end;
end;
end.
