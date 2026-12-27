unit Suara;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, MMSystem, SysUtils, Classes, Math;
var musik,efek:boolean; lagu:integer;
procedure bukaAudio;
procedure bunyi(hertz,lama:integer);
procedure putar(mesin:boolean; laju:double; nitro:boolean);
procedure tutupAudio;
implementation
const ukuran=512;
type TSampel=array of smallint;
var
  keluaran:HWAVEOUT;
  kepala:array[0..3] of TWaveHdr;
  isi:array[0..3,0..ukuran-1] of smallint;
  rekaman:array[0..2] of TSampel;
  indeks:array[0..2] of integer;
  nada,sisa,blok:integer;
  fase:double;
  siap:boolean;

procedure bukaAudio;
var format:TWaveFormatEx; i:integer; berkas:TFileStream;
begin
  for i:=0 to 2 do begin
    berkas:=TFileStream.Create('aset\'+IntToStr(i)+'.pcm',fmOpenRead or fmShareDenyNone);
    try
      SetLength(rekaman[i],berkas.Size div 2);
      berkas.ReadBuffer(rekaman[i][0],length(rekaman[i])*2);
    finally berkas.Free end;
  end;
  FillChar(format,sizeof(format),0);
  format.wFormatTag:=WAVE_FORMAT_PCM;
  format.nChannels:=1; format.nSamplesPerSec:=22050;
  format.nAvgBytesPerSec:=44100; format.nBlockAlign:=2; format.wBitsPerSample:=16;
  siap:=waveOutOpen(@keluaran,WAVE_MAPPER,@format,0,0,CALLBACK_NULL)=0;
  if not siap then exit;
  for i:=0 to 3 do begin
    kepala[i].lpData:=PAnsiChar(@isi[i]);
    kepala[i].dwBufferLength:=sizeof(isi[i]);
    waveOutPrepareHeader(keluaran,@kepala[i],sizeof(TWaveHdr));
  end;
end;

procedure bunyi(hertz,lama:integer);
begin
  nada:=hertz; sisa:=lama*22;
end;

procedure putar(mesin:boolean; laju:double; nitro:boolean);
var i,j,nilai:integer;
begin
  if not siap then exit;
  for j:=0 to 3 do begin
    if kepala[blok].dwFlags and WHDR_INQUEUE<>0 then exit;
    for i:=0 to ukuran-1 do begin
      nilai:=0;
      if musik then begin
        nilai:=rekaman[lagu][indeks[lagu]] div 2;
        indeks[lagu]:=(indeks[lagu]+1) mod length(rekaman[lagu]);
      end;
      if efek and mesin then begin
        fase:=frac(fase+(39+0.39*laju+0.8*(trunc(laju) mod 48))/22050);
        nilai:=nilai+round((fase-0.5)*2500+sin(fase*4*pi)*800);
        if nitro then inc(nilai,Random(2800)-1400);
      end;
      if sisa>0 then begin
        if efek then inc(nilai,round(sin(2*pi*sisa*nada/22050)*min(sisa,500)*8));
        dec(sisa);
      end;
      isi[blok,i]:=nilai;
    end;
    waveOutWrite(keluaran,@kepala[blok],sizeof(TWaveHdr));
    blok:=(blok+1) mod 4;
  end;
end;

procedure tutupAudio;
var i:integer;
begin
  if not siap then exit;
  waveOutReset(keluaran);
  for i:=0 to 3 do waveOutUnprepareHeader(keluaran,@kepala[i],sizeof(TWaveHdr));
  waveOutClose(keluaran);
end;
end.
