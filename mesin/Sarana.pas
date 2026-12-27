unit Sarana;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, SysUtils, Classes, Math, {$IFDEF FPC}GL{$ELSE}OpenGL{$ENDIF};
const
  sdl='SDL2.dll'; suara='SDL2_mixer.dll'; huruf='SDL2_ttf.dll';
  kapur=$FFFDEB; arang=$070C13; kuning=$FFCC28; jingga=$FC4122; perak=$ADBBC6; es=$79E8FF;
type
  TAcara=packed record
    kode,waktu,id:cardinal;
    keadaan,ulang,a,b:byte;
    pindai,tombol:integer;
    sisa:array[0..39] of byte;
  end;
  TPermukaan=packed record
    tanda:cardinal; format:pointer; lebar,tinggi,langkah:integer; isi:pointer;
  end;
  PPermukaan=^TPermukaan;
function SDL_Init(mode:cardinal):integer;cdecl;external sdl;
function SDL_CreateWindow(nama:PAnsiChar;x,y,l,t:integer;mode:cardinal):pointer;cdecl;external sdl;
function SDL_GL_CreateContext(j:pointer):pointer;cdecl;external sdl;
function SDL_GL_SetSwapInterval(i:integer):integer;cdecl;external sdl;
procedure SDL_GL_SwapWindow(j:pointer);cdecl;external sdl;
procedure SDL_GL_DeleteContext(k:pointer);cdecl;external sdl;
procedure SDL_DestroyWindow(j:pointer);cdecl;external sdl;
procedure SDL_Quit;cdecl;external sdl;
function SDL_PushEvent(var acara:TAcara):integer;cdecl;external sdl;
function SDL_PollEvent(var acara:TAcara):integer;cdecl;external sdl;
function SDL_GetTicks:cardinal;cdecl;external sdl;
procedure SDL_Delay(ms:cardinal);cdecl;external sdl;
function SDL_SetWindowFullscreen(j:pointer;mode:cardinal):integer;cdecl;external sdl;
procedure SDL_SetWindowSize(j:pointer;l,t:integer);cdecl;external sdl;
procedure SDL_GetWindowSize(j:pointer;var l,t:integer);cdecl;external sdl;
procedure SDL_SetWindowPosition(j:pointer;x,y:integer);cdecl;external sdl;
function SDL_GetError:PAnsiChar;cdecl;external sdl;
function SDL_ShowCursor(i:integer):integer;cdecl;external sdl;
procedure SDL_FreeSurface(p:PPermukaan);cdecl;external sdl;
function TTF_Init:integer;cdecl;external huruf;
function TTF_OpenFont(nama:PAnsiChar;uk:integer):pointer;cdecl;external huruf;
function TTF_RenderUTF8_Blended(f:pointer;s:PAnsiChar;warna:cardinal):PPermukaan;cdecl;external huruf;
procedure TTF_CloseFont(f:pointer);cdecl;external huruf;
procedure TTF_Quit;cdecl;external huruf;
function Mix_OpenAudio(hz:integer;format:word;saluran,sampel:integer):integer;cdecl;external suara;
function Mix_LoadMUS(nama:PAnsiChar):pointer;cdecl;external suara;
function Mix_PlayMusic(p:pointer;ulang:integer):integer;cdecl;external suara;
function Mix_VolumeMusic(v:integer):integer;cdecl;external suara;
function Mix_PlayingMusic:integer;cdecl;external suara;
function Mix_HaltMusic:integer;cdecl;external suara;
procedure Mix_FreeMusic(p:pointer);cdecl;external suara;
procedure Mix_CloseAudio;cdecl;external suara;
procedure Mix_SetPostMix(f,p:pointer);cdecl;external suara;
var
  jendela:pointer;
  bahasa:integer;
  direktori:string;
  layarPenuh,tanpaBatas:boolean;
  resolusi:integer;
  musik,efek:integer;
  putaranSuara,nada,sisaNada:integer;
  lebarLayar,tinggiLayar,kiriLayar,atasLayar:integer;
  uji:boolean;
procedure hidup;
procedure mati;
procedure aturLayar;
procedure bunyi(hz:integer);
function ujiMesin:boolean;
procedure lagu(n:integer);
procedure mulaiGambar;
procedure datar;
procedure cat(w:cardinal;alfa:byte=255);
procedure kotak(x,y,l,t:single;w:cardinal;alfa:byte=255);
procedure tulis(x,y,uk:integer;const s:string;w:cardinal=kapur;rata:integer=0;maks:integer=790;tipe:integer=0);
procedure foto(const nama:string);
implementation
type
  TCap=record isi:string; ukuran,gaya,l,t:integer; id:cardinal end;
var
  konteks:pointer;
  jenis:array[0..4,1..96] of pointer;
  cap:array[0..255] of TCap;
  siap:boolean;
  trek:pointer;
  contoh:array of SmallInt;
  fase,laju,kuat:double;
  kanal:integer=-1;
const berkas:array[0..4] of AnsiString=('barlowcondensed','blackopsone','sc','jp','kr');

procedure campur(data:pointer; aliran:PSmallInt; jumlah:integer);cdecl;
var i,v,j:integer; rpm:integer;
begin
  rpm:=putaranSuara;
  for i:=1 to jumlah div 4 do begin
    v:=0;
    { Haluskan perubahan saat pindah gigi dan saat keluar lintasan. }
    kuat:=kuat+(ord(rpm>0)*0.14-kuat)*0.003;
    if kuat>0.00001 then begin
      laju:=laju+(0.45+rpm/7300-laju)*0.001;
      fase:=fase+laju;
      if fase>=High(contoh) then fase:=fase-High(contoh);
      j:=trunc(fase);
      v:=round(kuat*(contoh[j]+(contoh[j+1]-contoh[j])*(fase-j)));
    end;
    if sisaNada>0 then begin
      inc(v,round(2800*sin(nada*sisaNada*2*pi/44100)*min(1.0,sisaNada/400)));
      dec(sisaNada);
    end;
    v:=v*efek div 10;
    aliran^:=EnsureRange(aliran^+v,-32768,32767); inc(aliran);
    aliran^:=EnsureRange(aliran^+v,-32768,32767); inc(aliran);
  end;
end;

procedure bunyi(hz:integer);
begin nada:=hz; sisaNada:=3500 end;

function ujiMesin:boolean;
var hasil:array[0..4095] of SmallInt; i,volume:integer;
begin
  FillChar(hasil,sizeof(hasil),0);
  volume:=efek; efek:=10; putaranSuara:=5000; sisaNada:=0;
  campur(nil,@hasil[0],sizeof(hasil));
  efek:=volume; putaranSuara:=0;
  Result:=false;
  for i:=0 to High(hasil) do if abs(hasil[i])>100 then exit(true);
end;

procedure lagu(n:integer);
const jalur:array[0..1] of AnsiString=('data/paddock.ogg','data/lintasan.ogg');
var nama:AnsiString;
begin
  if not siap then exit;
  if uji then Mix_VolumeMusic(0) else Mix_VolumeMusic(musik*8);
  if n=kanal then exit;
  Mix_HaltMusic;
  if trek<>nil then Mix_FreeMusic(trek);
  nama:=jalur[n];
  if (n=1) and FileExists('data/pilihan.mod') then nama:='data/pilihan.mod';
  trek:=Mix_LoadMUS(PAnsiChar(nama));
  if trek<>nil then Mix_PlayMusic(trek,-1);
  kanal:=n;
end;

procedure aturLayar;
const ukuran:array[0..3] of integer=(800,960,1024,1280);
begin
  SDL_SetWindowFullscreen(jendela,ord(layarPenuh)*$1001);
  if not layarPenuh then begin
    SDL_SetWindowSize(jendela,ukuran[resolusi],ukuran[resolusi]*3 div 4);
    SDL_SetWindowPosition(jendela,$2FFF0000,$2FFF0000);
  end;
  SDL_GL_SetSwapInterval(ord(not tanpaBatas));
end;

procedure hidup;
var mode:cardinal;
begin
  if SDL_Init($20)<>0 then raise Exception.Create(string(SDL_GetError));
  mode:=$22; if uji then mode:=$A;
  jendela:=SDL_CreateWindow('RetroDrive  /  GT 99',$2FFF0000,$2FFF0000,800,600,mode);
  if jendela=nil then raise Exception.Create(string(SDL_GetError));
  konteks:=SDL_GL_CreateContext(jendela);
  if konteks=nil then raise Exception.Create(string(SDL_GetError));
  if TTF_Init<>0 then raise Exception.Create(string(SDL_GetError));
  SDL_ShowCursor(0); aturLayar;
  with TFileStream.Create('data/mesin.pcm',fmOpenRead or fmShareDenyWrite) do
  try
    if (Size<1024) or (Size>4410000) then raise Exception.Create('Sampel mesin rusak');
    SetLength(contoh,Size div 2+1);
    ReadBuffer(contoh[0],High(contoh)*2);contoh[High(contoh)]:=contoh[0];
  finally Free end;
  siap:=Mix_OpenAudio(44100,$8010,2,1024)=0;
  if siap and not uji then Mix_SetPostMix(@campur,nil);
  glBlendFunc(GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA);
  glDepthFunc(GL_LEQUAL);
end;

procedure mati;
var i,j:integer;
begin
  if siap then begin
    Mix_HaltMusic; Mix_CloseAudio;
    if trek<>nil then Mix_FreeMusic(trek);
  end;
  for i:=0 to 4 do for j:=1 to 96 do if jenis[i,j]<>nil then TTF_CloseFont(jenis[i,j]);
  TTF_Quit;
  SDL_GL_DeleteContext(konteks); SDL_DestroyWindow(jendela); SDL_Quit;
end;

procedure datar;
begin
  glDisable(GL_DEPTH_TEST); glDisable(GL_FOG); glDisable(GL_TEXTURE_2D);
  glEnable(GL_BLEND);
  glMatrixMode(GL_PROJECTION); glLoadIdentity; glOrtho(0,800,600,0,-1,1);
  glMatrixMode(GL_MODELVIEW); glLoadIdentity;
end;

procedure mulaiGambar;
var l,t:integer;
begin
  SDL_GetWindowSize(jendela,l,t);
  lebarLayar:=min(l,t*4 div 3); tinggiLayar:=lebarLayar*3 div 4;
  kiriLayar:=(l-lebarLayar) div 2; atasLayar:=(t-tinggiLayar) div 2;
  glViewport(kiriLayar,atasLayar,lebarLayar,tinggiLayar);
  glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT); datar;
end;

procedure cat(w:cardinal;alfa:byte);
begin glColor4ub((w shr 16) and 255,(w shr 8) and 255,w and 255,alfa) end;

procedure kotak(x,y,l,t:single;w:cardinal;alfa:byte);
begin
  cat(w,alfa);glBegin(GL_QUADS);
  glVertex2f(x,y);glVertex2f(x+l,y);glVertex2f(x+l,y+t);glVertex2f(x,y+t);
  glEnd;
end;

procedure tulis(x,y,uk:integer;const s:string;w:cardinal;rata,maks,tipe:integer);
var kode:cardinal; i,l,t:integer; p:PPermukaan; nama:AnsiString; teks:UTF8String;
  procedure cetak(a,b:integer);
  begin
    glBegin(GL_QUADS);
    glTexCoord2f(0,0);glVertex2i(a,b);glTexCoord2f(1,0);glVertex2i(a+l,b);
    glTexCoord2f(1,1);glVertex2i(a+l,b+t);glTexCoord2f(0,1);glVertex2i(a,b+t);
    glEnd;
  end;
begin
  if (s='') or (maks<1) then exit;
  kode:=uk;
  for i:=1 to length(s) do begin
    kode:=(kode*31+ord(s[i])) and 65535;
    if ord(s[i])>255 then case bahasa of
      3:tipe:=3;5:tipe:=4;else tipe:=2 end;
  end;
  if jenis[tipe,uk]=nil then begin
    nama:='data/'+berkas[tipe]+'.ttf';
    jenis[tipe,uk]:=TTF_OpenFont(PAnsiChar(nama),uk);
    if jenis[tipe,uk]=nil then raise Exception.Create('Huruf gagal dibuka '+string(nama));
  end;
  with cap[(kode+tipe*79) and 255] do begin
    if id=0 then glGenTextures(1,@id);
    glEnable(GL_TEXTURE_2D); glBindTexture(GL_TEXTURE_2D,id);
    if (isi<>s) or (ukuran<>uk) or (gaya<>tipe) then begin
      teks:=UTF8Encode(s);
      p:=TTF_RenderUTF8_Blended(jenis[tipe,uk],PAnsiChar(teks),$FFFFFFFF);
      if p=nil then raise Exception.Create('Teks gagal dirender');
      cap[(kode+tipe*79) and 255].l:=p^.lebar;cap[(kode+tipe*79) and 255].t:=p^.tinggi;
      glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
      glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
      glPixelStorei(GL_UNPACK_ROW_LENGTH,p^.langkah div 4); glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA,p^.lebar,p^.tinggi,0,GL_RGBA,GL_UNSIGNED_BYTE,p^.isi);
      glPixelStorei(GL_UNPACK_ROW_LENGTH,0); SDL_FreeSurface(p); isi:=s; ukuran:=uk; gaya:=tipe;
    end;
  end;
  i:=(kode+tipe*79) and 255;
  l:=min(maks,cap[i].l); t:=round(cap[i].t*l/max(1,cap[i].l));
  x:=x-l*rata div 2; y:=y-t div 2;
  if w<>arang then begin cat(0,215);cetak(x+2,y+2) end;
  cat(w);cetak(x,y);glDisable(GL_TEXTURE_2D);
end;

procedure foto(const nama:string);
var berkas:TFileStream; kepala:TBitmapFileHeader; info:TBitmapInfoHeader; isi:TBytes;
begin
  FillChar(kepala,sizeof(kepala),0); FillChar(info,sizeof(info),0);
  kepala.bfType:=$4D42; kepala.bfOffBits:=sizeof(kepala)+sizeof(info);
  info.biSize:=sizeof(info); info.biWidth:=lebarLayar; info.biHeight:=tinggiLayar;
  info.biPlanes:=1; info.biBitCount:=24;
  SetLength(isi,((lebarLayar*3+3) and not 3)*tinggiLayar);
  kepala.bfSize:=kepala.bfOffBits+length(isi);
  glReadPixels(kiriLayar,atasLayar,lebarLayar,tinggiLayar,$80E0,GL_UNSIGNED_BYTE,@isi[0]);
  berkas:=TFileStream.Create(nama,fmCreate);
  try
    berkas.WriteBuffer(kepala,sizeof(kepala)); berkas.WriteBuffer(info,sizeof(info));
    berkas.WriteBuffer(isi[0],length(isi));
  finally berkas.Free end;
end;
end.
