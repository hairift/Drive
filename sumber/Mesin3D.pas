unit Mesin3D;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, Classes, SysUtils, Math, {$IFDEF FPC}GL{$ELSE}OpenGL{$ENDIF}, Kanvas;
procedure buka3D;
procedure tutup3D;
procedure awalBingkai;
procedure proyeksi(fokus,tengah,horizon:single);
procedure akhirBingkai;
procedure warna(k:cardinal);
procedure balok(x,y,z,l,t,p:single; k:cardinal);
procedure kendaraan3D(n:integer; arah,putaran:single; rem,nitro:boolean);
implementation
type
  TTitik=packed record x,y,z,u,v:single end;
  TBagian=record daftar:cardinal; x,y,z:single; titik:array of TTitik end;
const
  bentuk:array[0..11] of integer=(2,5,2,3,5,1,2,5,3,1,3,1);
var
  jendela:HWND;
  tujuan:HDC;
  konteks:THANDLE;
  tekstur:array[0..11] of cardinal;
  model:array[1..5,0..4] of TBagian;
  piksel:array[0..359,0..639] of cardinal;

function buat(dc:HDC):THANDLE; stdcall; external 'opengl32.dll' name 'wglCreateContext';
function pilih(dc:HDC; rc:THANDLE):LongBool; stdcall; external 'opengl32.dll' name 'wglMakeCurrent';
function hapus(rc:THANDLE):LongBool; stdcall; external 'opengl32.dll' name 'wglDeleteContext';

procedure buka3D;
var format:TPixelFormatDescriptor; i,j,n,k:integer; berkas:TFileStream;
    data:array[0..128*128*3-1] of byte;
begin
  // Jendela tersembunyi menyediakan penyangga warna dan kedalaman OpenGL.
  jendela:=CreateWindowExW(0,'STATIC','',WS_POPUP,0,0,640,360,0,0,HInstance,nil);
  tujuan:=GetDC(jendela);
  FillChar(format,sizeof(format),0);
  format.nSize:=sizeof(format); format.nVersion:=1;
  format.dwFlags:=PFD_DRAW_TO_WINDOW or PFD_SUPPORT_OPENGL or PFD_DOUBLEBUFFER;
  format.iPixelType:=PFD_TYPE_RGBA; format.cColorBits:=32; format.cDepthBits:=24;
  i:=ChoosePixelFormat(tujuan,@format);
  if not SetPixelFormat(tujuan,i,@format) then RaiseLastOSError;
  konteks:=buat(tujuan);
  if not pilih(tujuan,konteks) then raise Exception.Create('OpenGL tidak tersedia');
  glViewport(0,0,640,360);
  glDepthFunc(GL_LEQUAL);
  glGenTextures(12,@tekstur[0]);
  for i:=0 to 11 do begin
    berkas:=TFileStream.Create('aset\mobil\'+IntToStr(i)+'.rgb',fmOpenRead or fmShareDenyNone);
    try berkas.ReadBuffer(data,sizeof(data)) finally berkas.Free end;
    // Cat merah mendapat sorotan terang, sementara kaca dan ban tetap gelap.
    if i in [0,8,11] then for j:=0 to 16383 do begin
      n:=j*3;
      if (data[n]>data[n+1]*1.42) and (data[n]>data[n+2]*1.5) then begin
        data[n]:=min(255,round(data[n]*1.82));
        data[n+1]:=round(data[n+1]*0.6);
        data[n+2]:=round(data[n+2]*0.77);
      end;
    end;
    glBindTexture(GL_TEXTURE_2D,tekstur[i]);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_NEAREST);
    glTexImage2D(GL_TEXTURE_2D,0,GL_RGB,128,128,0,GL_RGB,GL_UNSIGNED_BYTE,@data);
  end;
  for i:=1 to 5 do if i<>4 then begin
    berkas:=TFileStream.Create('aset\mobil\'+IntToStr(i)+'.rdm',fmOpenRead or fmShareDenyNone);
    try
      for j:=0 to 4 do with model[i,j] do begin
        berkas.ReadBuffer(n,4);
        if (n<3) or (n>6000) then raise Exception.Create('Model rusak');
        berkas.ReadBuffer(x,4); berkas.ReadBuffer(y,4); berkas.ReadBuffer(z,4);
        SetLength(titik,n); berkas.ReadBuffer(titik[0],n*sizeof(TTitik));
        // Kompilasi mesh sekali agar tiap bingkai hanya perlu mengubah transformasi.
        daftar:=glGenLists(1);
        glNewList(daftar,GL_COMPILE);
        glBegin(GL_TRIANGLES);
        for k:=0 to high(titik) do with titik[k] do begin
          glTexCoord2f(u,v); glVertex3f(x,y,z);
        end;
        glEnd;
        glEndList;
        SetLength(titik,0);
      end;
    finally berkas.Free end;
  end;
end;

procedure tutup3D;
begin
  pilih(0,0); hapus(konteks); ReleaseDC(jendela,tujuan); DestroyWindow(jendela);
end;

procedure awalBingkai;
begin
  glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT);
  glDisable(GL_DEPTH_TEST); glDisable(GL_FOG);
  glMatrixMode(GL_PROJECTION); glLoadIdentity; glOrtho(0,640,360,0,-1,1);
  glMatrixMode(GL_MODELVIEW); glLoadIdentity;
end;

procedure proyeksi(fokus,tengah,horizon:single);
begin
  glEnable(GL_DEPTH_TEST);
  glMatrixMode(GL_PROJECTION); glLoadIdentity;
  glFrustum(-tengah/fokus,(640-tengah)/fokus,(horizon-360)/fokus,horizon/fokus,1,460);
  glMatrixMode(GL_MODELVIEW); glLoadIdentity;
end;

procedure akhirBingkai;
var y:integer;
begin
  glReadPixels(0,0,640,360,$80E1,GL_UNSIGNED_BYTE,@piksel);
  for y:=0 to 359 do Move(piksel[359-y],layar^[y],640*4);
end;

procedure warna(k:cardinal);
begin glColor3ub((k shr 16) and 255,(k shr 8) and 255,k and 255) end;

procedure balok(x,y,z,l,t,p:single; k:cardinal);
var a,b,c:single;
begin
  a:=x+l; b:=y+t; c:=z+p;
  glBegin(GL_QUADS);
  warna(k);
  glVertex3f(x,y,c); glVertex3f(a,y,c); glVertex3f(a,b,c); glVertex3f(x,b,c);
  glVertex3f(x,y,z); glVertex3f(a,y,z); glVertex3f(a,b,z); glVertex3f(x,b,z);
  warna((k and $FEFEFE) shr 1+(k and $FCFCFC) shr 2);
  glVertex3f(x,y,z); glVertex3f(x,y,c); glVertex3f(x,b,c); glVertex3f(x,b,z);
  glVertex3f(a,y,z); glVertex3f(a,y,c); glVertex3f(a,b,c); glVertex3f(a,b,z);
  warna((k and $FEFEFE) shr 1+$767676);
  glVertex3f(x,b,z); glVertex3f(a,b,z); glVertex3f(a,b,c); glVertex3f(x,b,c);
  glEnd;
end;

procedure kendaraan3D(n:integer; arah,putaran:single; rem,nitro:boolean);
const
  panjang:array[1..5] of single=(3.0,3.24,2.78,0,3.62);
  skala:array[1..5] of single=(0.77,0.77,0.8,0,0.74);
var i,b:integer; p:single;
begin
  b:=bentuk[n]; p:=panjang[b];
  glPushMatrix;
  glScalef(skala[b],skala[b]*0.89,skala[b]);
  glBegin(GL_QUADS); warna($17151E);
  glVertex3f(-1.18,0.015,-p+0.72); glVertex3f(1.18,0.015,-p+0.72);
  glVertex3f(1.18,0.015,p-0.52); glVertex3f(-1.18,0.015,p-0.52); glEnd;
  glTranslatef(0,0.045,0);
  glEnable(GL_TEXTURE_2D); glBindTexture(GL_TEXTURE_2D,tekstur[n]);
  warna($FFFFFF);
  for i:=0 to 4 do with model[b,i] do begin
    glPushMatrix;
    glTranslatef(x,y,z);
    if i>0 then begin
      if z>0 then glRotatef(arah*22,0,1,0);
      glRotatef(putaran*166,1,0,0);
    end;
    glCallList(daftar);
    glPopMatrix;
  end;
  glDisable(GL_TEXTURE_2D);
  if b in [2,5] then begin
    for i:=-1 to 1 do if i<>0 then
      balok(i*0.79-0.05,1.03,-p+0.28,0.1,0.58,0.24,$222334);
    balok(-1.32,1.61,-p+0.18,2.64,0.085,0.33,$202331);
  end;
  if rem then balok(-0.52,1.23,-p-0.025,1.04,0.06,0.04,$FF3521);
  if nitro then for i:=-1 to 1 do if i<>0 then begin
    glBegin(GL_TRIANGLES);
    warna($F8FFFF); glVertex3f(i*0.78-0.13,0.45,-p); glVertex3f(i*0.78+0.13,0.45,-p);
    warna($3385FF); glVertex3f(i*0.78,0.16,-p-0.92-0.15*sin(putaran)); glEnd;
  end;
  glPopMatrix;
end;
end.
