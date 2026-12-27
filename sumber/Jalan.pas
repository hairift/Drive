unit Jalan;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Math, Windows, SysUtils, {$IFDEF FPC}GL{$ELSE}OpenGL{$ENDIF}, Kanvas, Mesin3D, Balapan;
var kameraJauh:boolean;
procedure arena;
procedure peragaan(n:integer; depan:boolean);
procedure pratinjau(n:integer);
implementation
type
  TPoros=record x,z,sudut:single end;
const
  atas:array[0..3] of cardinal=($493894,$1363BB,$070E35,$2160A9);
  bawah:array[0..3] of cardinal=($FFB45C,$B1F6FF,$8548A0,$FFE1B1);
  tanah:array[0..3] of cardinal=($996154,$608643,$33304B,$C88E59);
  gunung:array[0..3] of cardinal=($563A61,$256257,$242045,$B55B39);
  jalanRaya:array[0..3] of cardinal=($55505B,$595E63,$373650,$635960);
  batasJalan=6.5;
var
  jalur:array[-20..4030] of TPoros;
  terakhir:integer=-1;
  aspal:cardinal;
  daftarTepi:array[-1..330] of cardinal;

procedure susun(n:integer);
var i:integer; a:double;
begin
  if terakhir=n then exit;
  for i:=low(daftarTepi) to high(daftarTepi) do if daftarTepi[i]<>0 then begin
    glDeleteLists(daftarTepi[i],1); daftarTepi[i]:=0;
  end;
  terakhir:=n; a:=0;
  // Integrasi arah per meter menjaga bentuk ruas tetap ketika kamera bergerak.
  for i:=-19 to 4030 do begin
    if i>0 then a:=a+belokan(i)*0.0039;
    jalur[i].sudut:=a;
    jalur[i].x:=jalur[i-1].x+sin(a);
    jalur[i].z:=jalur[i-1].z-cos(a);
  end;
end;

function poros(d:double):TPoros;
var i:integer; f:single;
begin
  i:=floor(d); f:=d-i;
  Result.x:=jalur[i].x+(jalur[i+1].x-jalur[i].x)*f;
  Result.z:=jalur[i].z+(jalur[i+1].z-jalur[i].z)*f;
  Result.sudut:=jalur[i].sudut+(jalur[i+1].sudut-jalur[i].sudut)*f;
end;

procedure blok(x,y,l,t:single;k:cardinal);
begin
  warna(k); glVertex2f(x,y); glVertex2f(x+l,y); glVertex2f(x+l,y+t); glVertex2f(x,y+t);
end;

procedure langit(n:integer; arah:single);
var i,j,k,x,y,l,h,geser:integer; p:single; w:cardinal;
begin
  geser:=round(arah*255);
  glBegin(GL_QUADS);
  warna(atas[n]); glVertex2i(0,0); glVertex2i(640,0);
  warna(bawah[n]); glVertex2i(640,128); glVertex2i(0,128);
  blok(0,128,640,232,tanah[n]);
  if n=2 then for i:=1 to 80 do
    blok((1200+i*97-geser) mod 640,(i*i*3) mod 110,1,1,$DBD8FF);
  x:=165-geser;
  for i:=-29 to 29 do begin
    l:=round(sqrt(841-i*i));
    if (n<>0) or (i<6) or (i mod 5<>0) then blok(x-l,87+i,l*2,1,$FFF2B1);
  end;
  for i:=1 to 26 do if n<>2 then begin
    x:=((i*137+2400-geser) mod 800)-100; y:=24+(i*i*11) mod 74;
    if n=0 then w:=$FF987A else w:=$E2F8FF;
    blok(x,y,20+i*2,2,w); blok(x+13,y-2,7+i,2,w);
  end;
  glEnd;
  if n<>2 then for j:=1 downto 0 do begin
    glBegin(GL_QUAD_STRIP);
    for i:=-2 to 68 do begin
      p:=(i*10+geser)*0.013;
      h:=round((16+11*sin(p)+7*sin(p*2.4)+4*sin(p*5.5))*(1+j*0.38));
      if n=0 then h:=h div 3;
      if n=3 then h:=h div 9*9;
      warna(gunung[n]+cardinal(j)*$192035); glVertex2i(i*10,128-h);
      warna(gunung[n]); glVertex2i(i*10,129);
    end;
    glEnd;
  end;
  if n in [0,2] then begin
    glBegin(GL_QUADS);
    for i:=-50 to 85 do begin
      x:=i*14-geser;
      if (n=0) and (x+geser<317) and (geser>=0) then continue;
      h:=14+((i+61)*157 mod 49);
      if n=0 then h:=h*2 div 3;
      w:=$181832+cardinal((i+60) mod 5)*$08071A;
      blok(x,129-h,17,h,w); blok(x+5,125-h,8,4,w);
      for j:=1 to h div 5-1 do for k:=0 to 2 do
        if (j*7+k+i) mod 4<>0 then begin
          if odd(i) then w:=$E4B977 else w:=$79B9DF;
          blok(x+2+k*4,128-h+j*5,2,2,w);
        end;
    end;
    glEnd;
  end;
end;

procedure titik(const a:TPoros; sisi,y:single);
begin glVertex3f(a.x+sisi*cos(a.sudut),y,a.z+sisi*sin(a.sudut)) end;

procedure bidang(const a,b:TPoros; x1,x2,y1,y2:single; k:cardinal);
begin
  warna(k); titik(a,x1,y1); titik(a,x2,y2); titik(b,x2,y2); titik(b,x1,y1);
end;

procedure pohon(n:integer);
var i,j:integer; a,b,c,d:single;
begin
  if n=1 then begin
    balok(-0.12,0,-0.12,0.24,4,0.24,$543E36);
    for i:=0 to 2 do begin
      glBegin(GL_TRIANGLE_FAN); warna($509449); glVertex3f(0,5.8-i*1.1,0);
      for j:=0 to 8 do begin
        warna($154837); glVertex3f(cos(j*pi/4)*(1.1+i*0.5),3.2-i,sin(j*pi/4)*(1.1+i*0.5));
      end;
      glEnd;
    end;
    exit;
  end;
  balok(-0.12,0,-0.12,0.24,6.4,0.24,$513445);
  glBegin(GL_TRIANGLES);
  for i:=0 to 15 do begin
    a:=cos(i*2.4); b:=sin(i*2.4); c:=1.3+0.36*(i mod 3); d:=7.8-i*0.106;
    warna($163737); glVertex3f(0,6.3,0);
    warna($39704D); glVertex3f(a*c+b*0.60,d,b*c-a*0.60);
    glVertex3f(a*c-b*0.60,d,b*c+a*0.60);
    glVertex3f(a*c+b*0.60,d,b*c-a*0.60);
    glVertex3f(a*c-b*0.60,d,b*c+a*0.60);
    warna($13313C); glVertex3f(a*c*1.9,d-1.8,b*c*1.9);
  end;
  glEnd;
end;

procedure tepi(i,s,n:integer);
var h:single; j:integer;
begin
  glPushMatrix;
  glTranslatef(jalur[i].x,0,jalur[i].z);
  glRotatef(-radToDeg(jalur[i].sudut),0,1,0);
  glTranslatef(s*7.4,0,0);
  balok(-0.07,0,-0.07,0.14,0.94,0.14,$545264);
  balok(-0.09,0.83,-0.1,0.18,0.16,0.2,$FF532B);
  if (i mod 72=0) and (i>0) then begin
    balok(-0.08,0,-0.1,0.16,2,0.2,$373750);
    balok(-0.9,1.12,-0.08,1.8,1,0.16,$19162A);
    glPushMatrix;
    if belokan(i+40)<0 then glScalef(-1,1,1);
    glBegin(GL_QUADS);
    for j:=-1 to 1 do begin
      warna($FFD531);
      glVertex3f(j*0.52-0.27,2,0.11); glVertex3f(j*0.52,2,0.11);
      glVertex3f(j*0.52+0.28,1.62,0.11); glVertex3f(j*0.52,1.62,0.11);
      glVertex3f(j*0.52-0.27,1.24,0.11); glVertex3f(j*0.52,1.24,0.11);
      glVertex3f(j*0.52+0.28,1.62,0.11); glVertex3f(j*0.52,1.62,0.11);
    end;
    glEnd; glPopMatrix;
  end;
  glTranslatef(s*(3+abs(i mod 7)),0,0);
  case n of
    0,1:if (i mod 24=0) or (s=1) then pohon(n);
    2:begin
      balok(-0.1,0,-0.1,0.2,7,0.2,$302641);
      if s>0 then glScalef(-1,1,1);
      balok(0,6.9,-0.18,4,0.14,0.36,$80D8FF);
      h:=8+((i+52)*17 mod 14);
      balok(-12,0,-5,7,h,10,$272140);
      for j:=1 to trunc(h/2)-1 do begin
        if odd(i div 12) then balok(-11.6,j*2,5.01,6.25,0.33,0.02,$4E80AE)
        else balok(-11.6,j*2,5.01,6.25,0.33,0.02,$E49377);
      end;
      for j:=1 to trunc(h/2)-1 do
        balok(-5.05,j*2, -4,0.08,0.42,8,$836BB2);
    end;
    3:begin
      h:=2+(i+20) mod 9;
      balok(-2,0,-3,5,h,6,$AA4F32); balok(-2.4,h*0.65,-3.3,5.8,h*0.14,6.6,$E38A4A);
    end;
  end;
  glPopMatrix;
end;

procedure buatAspal;
var data:array[0..127,0..127] of byte;
    i,j,k,l,tingkat:integer; benih:cardinal;
begin
  benih:=319;
  glGenTextures(1,@aspal); glBindTexture(GL_TEXTURE_2D,aspal);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR_MIPMAP_LINEAR);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
  glPixelStorei(GL_UNPACK_ALIGNMENT,1);
  for i:=0 to 127 do for j:=0 to 127 do begin
    benih:=(benih*16807) mod 65521;
    data[i,j]:=209+integer(benih mod 45);
    if (j mod 42 in [6..12,29..35]) then dec(data[i,j],9);
  end;
  l:=128;
  for tingkat:=0 to 7 do begin
    glTexImage2D(GL_TEXTURE_2D,tingkat,GL_LUMINANCE,l,l,0,GL_LUMINANCE,GL_UNSIGNED_BYTE,@data);
    k:=l div 2;
    for i:=0 to k-1 do for j:=0 to k-1 do
      PByteArray(@data)^[i*k+j]:=(PByteArray(@data)^[i*2*l+j*2]+PByteArray(@data)^[i*2*l+j*2+1]+
        PByteArray(@data)^[i*2*l+l+j*2]+PByteArray(@data)^[i*2*l+l+j*2+1]) div 4;
    l:=k;
  end;
end;

procedure lintas(n:integer; d:double);
var i,s,j,awal:integer; a,b:TPoros; w:cardinal;
    kabut:array[0..3] of single;
begin
  kabut[0]:=((gunung[n] shr 16) and 255)/255;
  kabut[1]:=((gunung[n] shr 8) and 255)/255;
  kabut[2]:=(gunung[n] and 255)/255; kabut[3]:=1;
  glEnable(GL_FOG); glFogi(GL_FOG_MODE,GL_LINEAR);
  glFogf(GL_FOG_START,65); glFogf(GL_FOG_END,245); glFogfv(GL_FOG_COLOR,@kabut);
  awal:=(floor(d) div 12)*12-12;
  if aspal=0 then buatAspal;
  glEnable(GL_TEXTURE_2D); glBindTexture(GL_TEXTURE_2D,aspal);
  warna(jalanRaya[n]+$090909);
  glBegin(GL_QUAD_STRIP);
  for j:=0 to 75 do begin
    i:=awal+j*4;
    glTexCoord2f(0,i/12); titik(jalur[i],-7.5,0);
    glTexCoord2f(1,i/12); titik(jalur[i],7.5,0);
  end;
  glEnd;
  glDisable(GL_TEXTURE_2D);
  i:=awal;
  glBegin(GL_QUADS);
  while i<awal+300 do begin
    a:=jalur[i]; b:=jalur[i+4];
    w:=tanah[n];
    if n=0 then w:=$665686;
    bidang(a,b,-100,-7,-0.12,-0.12,w);
    bidang(a,b,7,100,-0.12,-0.12,tanah[n]);

    for s:=-1 to 1 do if s<>0 then begin
      bidang(a,b,s*6.31,s*6.44,0.01,0.01,$F4ECCF);
      if i mod 12=0 then bidang(a,b,s*2.14,s*2.27,0.012,0.012,$F8F4DD);
      if i mod 8=0 then w:=$E34832 else w:=$F6E6CD;
      bidang(a,b,s*batasJalan,s*6.95,0.01,0.026,w);
      bidang(a,b,s*7.3,s*7.3,0.23,0.64,$686B7A);
      bidang(a,b,s*7.3,s*7.3,0.64,0.71,$D6D3CF);
      bidang(a,b,s*7.3,s*7.55,0.71,0.71,$ADADB4);
    end;
    inc(i,4);
  end;
  if d>panjang[n]-220 then for j:=0 to 3 do begin
    a:=poros(panjang[n]+j*0.5); b:=poros(panjang[n]+(j+1)*0.5);
    for i:=-13 to 12 do begin
      if odd(i+j) then w:=$FFFFFF else w:=$151521;
      bidang(a,b,i*0.5,(i+1)*0.5,0.03,0.03,w);
    end;
  end;
  glEnd;
  i:=awal;
  while i<awal+240 do begin
    j:=i div 12;
    if daftarTepi[j]=0 then begin
      daftarTepi[j]:=glGenLists(1);
      glNewList(daftarTepi[j],GL_COMPILE);
      tepi(i,-1,n); tepi(i,1,n);
      glEndList;
    end;
    glCallList(daftarTepi[j]);
    inc(i,12);
  end;
end;

procedure tempatMobil(n:integer; d,sisi,putar,roda:double; rem,nitro:boolean);
var a:TPoros;
begin
  a:=poros(d);
  glPushMatrix;
  glTranslatef(a.x,0,a.z);
  glRotatef(-radToDeg(a.sudut),0,1,0);
  glTranslatef(sisi*5.45,0,0);
  glRotatef(180-putar,0,1,0);
  kendaraan3D(n,roda,d,rem,nitro);
  glPopMatrix;
end;

procedure arena;
var a:TPoros; i:integer;
begin
  susun(lintasan); a:=poros(jarak);
  awalBingkai; langit(lintasan,a.sudut);
  proyeksi(433,320,127);
  if kameraJauh then glTranslatef(-kamera*5.45,-3.65,-12.2)
  else glTranslatef(-kamera*5.45,-2.32,-8.7);
  glRotatef(radToDeg(a.sudut),0,1,0);
  glTranslatef(-a.x,0,-a.z);
  lintas(lintasan,jarak);
  if jenis<>2 then for i:=1 to 7 do
    if (lawan[i].meter>jarak-4.5) and (lawan[i].meter<jarak+215) then
      tempatMobil(lawan[i].mobil,lawan[i].meter,lawan[i].sisi,0,0,false,false);
  tempatMobil(mobil,jarak,posisi,hadap,setir,mengerem,melesat);
  akhirBingkai;
end;

procedure peragaan(n:integer; depan:boolean);
var sudut:single;
begin
  awalBingkai;
  if depan then begin
    langit(0,-1.35); proyeksi(426,449,125);
    glTranslatef(0,-1.72,-6.42);
    sudut:=137+sin(GetTickCount64*0.0003)*6;
  end else begin
    langit(1,0); proyeksi(348,175,132);
    glTranslatef(0,-1.67,-7.3);
    sudut:=135+(GetTickCount64 mod 24000)*0.015;
  end;
  glBegin(GL_QUADS);
  warna($79707B); glVertex3f(-80,0,-70); glVertex3f(80,0,-70);
  warna($252432); glVertex3f(80,0,5); glVertex3f(-80,0,5);
  glEnd;
  glRotatef(20,0,1,0);
  balok(-80,0,-6,160,0.45,0.28,$403D59);
  balok(-80,0.58,-6,160,0.08,0.28,$FCE0AC);
  balok(-80,0.002,2.8,160,0.003,0.075,$FFF0B3);
  glRotatef(sudut-20,0,1,0);
  kendaraan3D(n,0,0,false,false);
  akhirBingkai;
end;

procedure pratinjau(n:integer);
begin
  susun(n); awalBingkai; langit(n,0); proyeksi(385,320,127);
  glTranslatef(0,-2.35,-8-jalur[0].z); lintas(n,0); akhirBingkai;
end;
end.
