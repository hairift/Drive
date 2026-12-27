program RetroDrive;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
{$APPTYPE GUI}
{$R ikon.res}
uses Windows, SysUtils, Math, MMSystem,
  Balapan in 'sumber\Balapan.pas', Kanvas in 'sumber\Kanvas.pas',
  Mesin3D in 'sumber\Mesin3D.pas', Jalan in 'sumber\Jalan.pas', Suara in 'sumber\Suara.pas',
  Permainan in 'sumber\Permainan.pas';

var
  jendela:HWND;
  kelas:TWndClassW;
  pesan:TMsg;
  lama,area:TRect;
  aktif,diperbesar:boolean;
  lalu,sekarang,frekuensi:Int64;
  sisa:double;
  ditekan:array[0..255] of boolean;

procedure tampil;
var tujuan:HDC; l,t,x,y:integer;
begin
  GetClientRect(jendela,area);
  l:=min(area.Right,area.Bottom*16 div 9); t:=l*9 div 16;
  x:=(area.Right-l) div 2; y:=(area.Bottom-t) div 2;
  tujuan:=GetDC(jendela);
  SetStretchBltMode(tujuan,COLORONCOLOR);
  StretchBlt(tujuan,x,y,l,t,dc,0,0,640,360,SRCCOPY);
  ReleaseDC(jendela,tujuan);
end;

procedure ubahUkuran;
begin
  if penuh=diperbesar then exit;
  diperbesar:=penuh;
  if penuh then begin
    GetWindowRect(jendela,lama);
    SetWindowLongW(jendela,GWL_STYLE,WS_POPUP or WS_VISIBLE);
    SetWindowPos(jendela,0,0,0,GetSystemMetrics(0),GetSystemMetrics(1),SWP_FRAMECHANGED);
  end else begin
    SetWindowLongW(jendela,GWL_STYLE,WS_OVERLAPPEDWINDOW or WS_VISIBLE);
    SetWindowPos(jendela,0,lama.Left,lama.Top,lama.Right-lama.Left,lama.Bottom-lama.Top,SWP_FRAMECHANGED);
  end;
  InvalidateRect(jendela,nil,true);
end;

function terima(h:HWND; kode:UINT; w:WPARAM; l:LPARAM):LRESULT; stdcall;
begin
  Result:=0;
  case kode of
    WM_CLOSE:keluar:=true;
    WM_SETFOCUS:aktif:=true;
    WM_KILLFOCUS:begin
      aktif:=false; FillChar(ditekan,sizeof(ditekan),0);
      if halaman=lomba then tombol(VK_ESCAPE);
    end;
    WM_KEYDOWN:if w<256 then begin
      if not ditekan[w] then tombol(w);
      ditekan[w]:=true;
    end;
    WM_KEYUP:if w<256 then ditekan[w]:=false;
    else Result:=DefWindowProcW(h,kode,w,l);
  end;
end;

procedure main;
const langkahTetap=1/120;
var arah,l:integer;
begin
  kelas.lpfnWndProc:=@terima; kelas.hInstance:=HInstance;
  kelas.lpszClassName:='RetroDrive';
  kelas.hbrBackground:=GetStockObject(BLACK_BRUSH);
  kelas.hCursor:=LoadCursor(0,IDC_ARROW);
  kelas.hIcon:=LoadIconW(HInstance,'UTAMA');
  kelas.style:=CS_HREDRAW or CS_VREDRAW;
  RegisterClassW(kelas);
  l:=min(1280,min(GetSystemMetrics(0)-80,(GetSystemMetrics(1)-130)*16 div 9));
  SetRect(area,0,0,l,l*9 div 16);
  AdjustWindowRect(area,WS_OVERLAPPEDWINDOW,false);
  jendela:=CreateWindowExW(0,'RetroDrive','RetroDrive',WS_OVERLAPPEDWINDOW,
    (GetSystemMetrics(0)-l) div 2-8,(GetSystemMetrics(1)-l*9 div 16) div 2-24,
    area.Right-area.Left,area.Bottom-area.Top,0,0,HInstance,nil);
  if jendela=0 then RaiseLastOSError;
  if ParamStr(1)<>'--uji-jendela' then ShowWindow(jendela,SW_SHOW) else begin
    PostMessage(jendela,WM_KEYDOWN,VK_RETURN,0);
    PostMessage(jendela,WM_KEYUP,VK_RETURN,0);
    PostMessage(jendela,WM_KEYDOWN,VK_F11,0);
    PostMessage(jendela,WM_KEYUP,VK_F11,0);
  end;
  QueryPerformanceFrequency(frekuensi); QueryPerformanceCounter(lalu);
  timeBeginPeriod(1);
  repeat
    while PeekMessageW(pesan,0,0,0,PM_REMOVE) do begin
      TranslateMessage(pesan); DispatchMessageW(pesan);
    end;
    if ParamStr(1)='--uji-jendela' then begin
      if (halaman<>garasi) or not penuh then Halt(3);
      gambar; tampil; DestroyWindow(jendela); timeEndPeriod(1); exit;
    end;
    ubahUkuran;
    QueryPerformanceCounter(sekarang);
    if (sekarang-lalu)*60<frekuensi then begin Sleep(1); continue end;
    sisa:=sisa+min(0.1,(sekarang-lalu)/frekuensi); lalu:=sekarang;
    arah:=ord(ditekan[68] or ditekan[VK_RIGHT])-ord(ditekan[65] or ditekan[VK_LEFT]);
    while sisa>=langkahTetap do begin
      perbarui(langkahTetap,arah,ditekan[87] or ditekan[VK_UP],
        ditekan[83] or ditekan[VK_DOWN],ditekan[VK_SHIFT] or ditekan[VK_SPACE]);
      sisa:=sisa-langkahTetap;
    end;
    if aktif then putar(halaman=lomba,kecepatan,melesat);
    if not IsIconic(jendela) then begin gambar; tampil end;
  until keluar;
  timeEndPeriod(1); simpan; DestroyWindow(jendela);
end;

{$I sumber/Uji.inc}
begin
  SetCurrentDir(ExtractFilePath(ParamStr(0)));
  try
    siapkan; buka3D; buka; bukaAudio;
    try
      if ParamStr(1)='--uji' then uji
      else if ParamStr(1)='--cuplikan' then cuplikan
      else main;
    finally tutupAudio; tutup3D; tutup end;
  except
    on masalah:Exception do begin
      if ParamStr(1)='' then MessageBoxW(0,PWideChar(masalah.Message),'RetroDrive',MB_ICONERROR);
      Halt(1);
    end;
  end;
end.
