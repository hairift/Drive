program Drive;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
{$APPTYPE GUI}
{$R lambang.res}
uses Windows, SysUtils, Math, Classes,
  Suara in 'mesin\Suara.pas',
  Sarana in 'mesin\Sarana.pas',
  Arsip in 'mesin\Arsip.pas',
  Transmisi in 'mesin\Transmisi.pas',
  Perlombaan in 'mesin\Perlombaan.pas',
  Lintasan in 'mesin\Lintasan.pas',
  Skenario in 'mesin\Skenario.pas',
  Menu in 'mesin\Menu.pas',
  Panel in 'mesin\Panel.pas';

procedure main;
var acara:TAcara; lalu,sekarang:cardinal; sisa:double; fokus:boolean;
begin
  lalu:=SDL_GetTicks; sisa:=0;fokus:=true;
  while not selesaiAplikasi do begin
    while SDL_PollEvent(acara)<>0 do case acara.kode of
      $100:selesaiAplikasi:=true;
      $200:case acara.keadaan of
        12:begin fokus:=true;lagu(ord(halaman in [balapan,jeda])) end;
        13:begin
          fokus:=false;FillChar(tahan,sizeof(tahan),0);
          if halaman=balapan then pindah(jeda);Mix_VolumeMusic(0);
        end;
        14:selesaiAplikasi:=true;
      end;
      $300,$301:if (acara.pindai>=0) and (acara.pindai<=511) then begin
        tahan[acara.pindai]:=acara.kode=$300;
        if (acara.kode=$300) and (acara.ulang=0) then tekan(acara.pindai);
      end;
    end;
    sekarang:=SDL_GetTicks;
    sisa:=sisa+min(0.15,cardinal(sekarang-lalu)/1000);lalu:=sekarang;
    while sisa>=1/detak do begin detakLomba;sisa:=sisa-1/detak end;
    if not fokus then begin SDL_Delay(35);continue end;
    if (halaman=balapan) and not konsol then jedaGambar:=1-sisa*detak else jedaGambar:=0;
    gambar;
    if potret then begin
      foto(direktori+FormatDateTime('yyyymmdd-hhnnss-zzz',Now)+'.bmp');potret:=false;
    end;
    SDL_GL_SwapWindow(jendela);
    if not tanpaBatas then SDL_Delay(1);
  end;
  simpan;
end;

{$I mesin/Pengujian.inc}
begin
  try
    SetCurrentDir(ExtractFilePath(ParamStr(0)));
    uji:=(ParamStr(1)='--uji') or (ParamStr(1)='--rekam');
    bacaProfil;
    try
      if uji then begin layarPenuh:=false;resolusi:=0;bahasa:=0;kamera:=0 end;
      hidup;
      try
        bacaAturan;bacaJalur;muatAset;pindah(beranda);
        if ParamStr(1)='--rekam' then rekam else if uji then periksa else main;
      finally mati end;
    finally profil.Free end;
  except
    on gagal:Exception do begin
      if uji then begin
        with TStringList.Create do try Add(gagal.Message);SaveToFile('galat.log') finally Free end;
      end else MessageBoxW(0,PWideChar(gagal.Message),'Drive',MB_ICONERROR);
      Halt(1);
    end;
  end;
end.
