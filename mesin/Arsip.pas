unit Arsip;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses SysUtils, Classes, Math, {$IFDEF FPC}GL,GLU{$ELSE}OpenGL{$ENDIF}, Sarana, Perlombaan;
procedure muatAset;
procedure mobil3D(tipe,corak:integer; jarak,kemudi:double; rem:boolean);
procedure langit(n:integer;arah:double);
procedure perspektif(fokus,x,y:double);
var dunia:array[0..6] of cardinal; pohon:array[0..1] of cardinal;
implementation
type
  TEntri=packed record letak,ukuran:integer; nama:array[0..7] of AnsiChar end;
  TRoda=packed record maju,sisi,lebar,radius:single end;
  TVerteks=packed record x,y,z,u,v,terang:single end;
var
  arsipWad:TFileStream;
  daftar:array of TEntri;
  bodi,ban,standar,balap:array[1..8] of cardinal;
  roda:array[1..8,0..1] of TRoda;
  lingkaran:cardinal;

function cari(const nama:string):int64;
var i:integer; teks:AnsiString;
begin
  for i:=0 to high(daftar) do begin
    SetString(teks,PAnsiChar(@daftar[i].nama[0]),8);
    if string(TrimRight(teks))=nama then begin
      arsipWad.Position:=daftar[i].letak;
      Result:=arsipWad.Position+daftar[i].ukuran;
      if (arsipWad.Position<12) or (Result>arsipWad.Size) then break;
      exit;
    end;
  end;
  raise Exception.Create('Entri WAD rusak: '+nama);
end;

function tekstur(const nama:string):cardinal;
var l,t,kanal,format:integer; isi:TBytes; akhir:int64;
begin
  kanal:=3;format:=GL_RGB;
  if copy(nama,1,5)='POHON' then begin kanal:=4;format:=GL_RGBA end;
  akhir:=cari(nama);
  arsipWad.ReadBuffer(l,4);arsipWad.ReadBuffer(t,4);
  if (l<1) or (t<1) or (l>4096) or (t>4096) or (akhir-arsipWad.Position<>l*t*kanal) then
    raise Exception.Create(nama);
  SetLength(isi,l*t*kanal); arsipWad.ReadBuffer(isi[0],length(isi));
  glGenTextures(1,@Result); glBindTexture(GL_TEXTURE_2D,Result);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR_MIPMAP_LINEAR);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
  gluBuild2DMipmaps(GL_TEXTURE_2D,kanal,l,t,format,GL_UNSIGNED_BYTE,@isi[0]);
end;

procedure muatAset;
var i,j,n,k:integer; v:TVerteks; akhir:int64; a,u,w:double; id:string;
begin
  arsipWad:=TFileStream.Create('data/retro.wad',fmOpenRead or fmShareDenyNone);
  try
    arsipWad.ReadBuffer(k,4);
    arsipWad.ReadBuffer(n,4);arsipWad.ReadBuffer(i,4);
    if (k<>$44415750) or (n<1) or (n>1024) then raise Exception.Create('PWAD tidak valid');
    SetLength(daftar,n); arsipWad.Position:=i;arsipWad.ReadBuffer(daftar[0],n*sizeof(TEntri));
    for i:=0 to 1 do pohon[i]:=tekstur('POHON'+IntToStr(i));
    for i:=0 to 6 do dunia[i]:=tekstur('DUNIA'+IntToStr(i));
    for i:=1 to 8 do begin
      id:=IntToStr(i);
      standar[i]:=tekstur('CAT'+id);ban[i]:=tekstur('BAN'+id);
      if i<8 then balap[i]:=tekstur('TIM'+id) else balap[i]:=standar[i];
      akhir:=cari('GT'+id);
      arsipWad.ReadBuffer(roda[i],sizeof(roda[i]));
      bodi[i]:=glGenLists(1);glNewList(bodi[i],GL_COMPILE);
      while arsipWad.Position<akhir do begin
        arsipWad.ReadBuffer(k,4);
        if (k<3) or (k>65536) then raise Exception.Create('Geometri tidak valid');
        glBegin(GL_TRIANGLE_STRIP);
        for j:=1 to k do begin
          arsipWad.ReadBuffer(v,sizeof(v));
          glColor3f(v.terang,v.terang,v.terang);
          glTexCoord2f(v.u,v.v);glVertex3f(v.x,v.y,v.z);
        end;
        glEnd;
      end;
      glEndList;
    end;
  finally arsipWad.Free end;
  lingkaran:=glGenLists(1);glNewList(lingkaran,GL_COMPILE);
  glDisable(GL_TEXTURE_2D);
  glBegin(GL_QUAD_STRIP);
  for j:=0 to 24 do begin
    a:=j*pi/12;u:=cos(a);w:=sin(a);
    glColor3f(0.083+u*0.04,0.08+u*0.04,0.09+u*0.04);
    glVertex3f(-0.5,u,w);glVertex3f(0.5,u,w);
  end;
  glEnd;
  glEnable(GL_TEXTURE_2D);cat($FFFFFF);
  glBegin(GL_TRIANGLE_FAN);glTexCoord2f(0.25,0.75);glVertex3f(0.5,0,0);
  for j:=0 to 24 do begin
    a:=j*pi/12;u:=cos(a);w:=sin(a);
    glTexCoord2f(0.25+u*0.246,0.75+w*0.246);glVertex3f(0.5,u,w);
  end;
  glEnd;glEndList;
end;

procedure mobil3D(tipe,corak:integer; jarak,kemudi:double; rem:boolean);
var i,j,b:integer;
begin
  b:=urutan[tipe];glDisable(GL_TEXTURE_2D);
  glBegin(GL_QUADS);cat($121219);
  glVertex3f(-1.01,0.026,-1.9);glVertex3f(1.01,0.026,-1.9);
  glVertex3f(1.01,0.026,2.04);glVertex3f(-1.01,0.026,2.04);glEnd;
  glEnable(GL_TEXTURE_2D);
  if corak=0 then glBindTexture(GL_TEXTURE_2D,balap[b]) else glBindTexture(GL_TEXTURE_2D,standar[b]);
  glCallList(bodi[b]);
  glBindTexture(GL_TEXTURE_2D,ban[b]);
  for i:=0 to 1 do with roda[b,i] do for j:=-1 to 1 do if j<>0 then begin
    glPushMatrix;glTranslatef(j*sisi,radius,-maju);
    if i=0 then glRotatef(-kemudi,0,1,0);
    glRotatef(-radToDeg(jarak/radius),1,0,0);
    glScalef(j*lebar,radius,radius);glCallList(lingkaran);glPopMatrix;
  end;
  glDisable(GL_TEXTURE_2D);
  if rem then begin
    glBegin(GL_QUADS);cat($FF2811);
    glVertex3f(-0.31,0.79,2.39);glVertex3f(0.31,0.79,2.39);
    glVertex3f(0.31,0.84,2.39);glVertex3f(-0.31,0.84,2.39);glEnd;
  end;
end;

procedure langit(n:integer;arah:double);
var u:single;
begin
  datar;glEnable(GL_TEXTURE_2D);glBindTexture(GL_TEXTURE_2D,dunia[n mod 4]);cat($FFFFFF);
  u:=arah/(2*pi)+0.37;
  glBegin(GL_QUADS);
  glTexCoord2f(u,0.65);glVertex2i(0,0);glTexCoord2f(u+0.24,0.65);glVertex2i(800,0);
  glTexCoord2f(u+0.24,0.29);glVertex2i(800,600);glTexCoord2f(u,0.29);glVertex2i(0,600);
  glEnd;glDisable(GL_TEXTURE_2D);
end;

procedure perspektif(fokus,x,y:double);
begin
  glEnable(GL_DEPTH_TEST);glDisable(GL_BLEND);
  glMatrixMode(GL_PROJECTION);glLoadIdentity;
  glFrustum(-x/fokus*0.4,(800-x)/fokus*0.4,(y-600)/fokus*0.4,y/fokus*0.4,0.4,720);
  glMatrixMode(GL_MODELVIEW);glLoadIdentity;
end;
end.
