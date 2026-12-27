unit Lintasan;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Math, SysUtils, {$IFDEF FPC}GL{$ELSE}OpenGL{$ENDIF}, Arsip, Sarana, Perlombaan, Transmisi;
procedure tampilJalan;
procedure putarMobil(tipe,corak:integer; sudut:double; utama:boolean);
procedure denah(x,y,l,t:integer; peserta:boolean);
procedure lingkar(x,y,r:single;w:cardinal;alfa:byte=255);
implementation
var
  ruasJadi:array[0..7,0..1499] of cardinal;
const
  langitSeri:array[0..7] of integer=(0,3,2,1,0,2,3,1);

procedure lingkar(x,y,r:single;w:cardinal;alfa:byte);
var i:integer;
begin
  cat(w,alfa);glBegin(GL_TRIANGLE_FAN);glVertex2f(x,y);
  for i:=0 to 48 do glVertex2f(x+cos(i*pi/24)*r,y+sin(i*pi/24)*r);
  glEnd;
end;

procedure balok(x,y,z,l,t,p:single;w:cardinal);
var a,b,c:single;
begin
  a:=x+l;b:=y+t;c:=z+p;
  glBegin(GL_QUADS);cat(w);
  glVertex3f(x,y,z);glVertex3f(a,y,z);glVertex3f(a,b,z);glVertex3f(x,b,z);
  glVertex3f(x,y,c);glVertex3f(a,y,c);glVertex3f(a,b,c);glVertex3f(x,b,c);
  cat(((w and $FEFEFE) shr 1)+((w and $FCFCFC) shr 2));
  glVertex3f(x,y,z);glVertex3f(x,b,z);glVertex3f(x,b,c);glVertex3f(x,y,c);
  glVertex3f(a,y,z);glVertex3f(a,b,z);glVertex3f(a,b,c);glVertex3f(a,y,c);
  cat(((w and $FEFEFE) shr 1)+$7F7F7F);
  glVertex3f(x,b,z);glVertex3f(a,b,z);glVertex3f(a,b,c);glVertex3f(x,b,c);
  glEnd;
end;

procedure pepohonan(i:integer);
var j:integer; r:single;
begin
  r:=3.9+(i*31 mod 5)*0.57;
  glEnable(GL_TEXTURE_2D);glEnable(GL_ALPHA_TEST);glAlphaFunc(GL_GREATER,0.32);
  glBindTexture(GL_TEXTURE_2D,pohon[ord((i+aturan.seri*3) mod 8<2)]);
  glPushMatrix;glRotatef(i*23 mod 60,0,1,0);
  cat($FFFFFF);
  for j:=0 to 1 do begin
    glBegin(GL_QUADS);
    glTexCoord2f(0,0);glVertex3f(-r,-0.19,0);glTexCoord2f(1,0);glVertex3f(r,-0.19,0);
    glTexCoord2f(1,1);glVertex3f(r,r*1.85,0);glTexCoord2f(0,1);glVertex3f(-r,r*1.85,0);
    glEnd;
    glRotatef(90,0,1,0);
  end;
  glPopMatrix;glDisable(GL_ALPHA_TEST);glDisable(GL_TEXTURE_2D);
end;

procedure bangunan(i,n:integer);
var j,k,h:integer;w:cardinal;
begin
  if (i<30) or (i>n-32) then begin
    // Tribun bertingkat dengan kanopi dan barisan penonton.
    for j:=0 to 5 do begin
      balok(j,0,-5,1.05,j*0.65+1,10.1,$92959B);
      for k:=0 to 16 do begin
        w:=$242635+cardinal((i+j*13+k*71) mod 8)*$171711;
        if (j+k) mod 6=0 then w:=jingga;
        balok(j+0.2,j*0.65+1,-4.8+k*0.59,0.32,0.47,0.31,w);
      end;
    end;
    balok(4.8,0,0,0.26,7.8,0.26,$BCBFC9);
    balok(-1,7.7,-5,8,0.34,10.2,$294663);
    balok(-1.1,7.63,-5,0.28,0.45,10.2,$EC4625);
  end else if (aturan.seri in [0,3,5]) and (i mod 10<>4) then begin
    h:=5+(i*7 mod 13)+(i*17 mod 19);
    balok(2,0,-7,10,h,14,$B4AA98);
    for j:=1 to h div 3 do begin
      balok(1.95,j*3-1.7,-6.5,0.1,1.25,13,$3C536B);
      balok(2.4,j*3-1.7,6.94,9,1.25,0.12,$405266);
    end;
    for j:=-3 to 3 do balok(1.84,0,j*1.88,0.27,h,0.24,$BFB5A3);
    for j:=0 to 4 do balok(2.5+j*2,0,6.93,0.28,h,0.28,$BFB5A3);
    balok(1.6,h,-7.3,10.7,0.44,14.6,$8B8077);
  end else begin
    pepohonan(i);
    glTranslatef(4,0,4);pepohonan(i+3);
    glTranslatef(4,0,-9);pepohonan(i+6);
  end;
end;

procedure titik(const a:TTepi; x,y,u,v:single);
begin
  glTexCoord2f(u,v);
  glVertex3f(a.x+x*cos(a.arah),y,a.z+x*sin(a.arah));
end;

procedure ruas(i:integer);
var a,b,c:TTepi; n,j,s,k:integer; v:single; w:cardinal;
  procedure jalur(x1,x2,x3,x4,y1,y2,ulangan:single; warna:cardinal);
  begin
    cat(warna);
    titik(a,x1,y1,0,v);titik(a,x2,y2,ulangan,v);
    titik(b,x4,y2,ulangan,v+0.5);titik(b,x3,y1,0,v+0.5);
  end;
  function aman(sisi:integer):boolean;
  var j:integer;x,z:single;
  begin
    x:=a.x+sisi*(a.lebar+10)*cos(a.arah);z:=a.z+sisi*(a.lebar+10)*sin(a.arah);
    for j:=0 to n-1 do if (abs(i-j)>4) and (abs(i-j)<n-4) and
      (sqr(peta[aturan.seri].ruas[j].x-x)+sqr(peta[aturan.seri].ruas[j].z-z)<625) then exit(false);
    Result:=true;
  end;
begin
  n:=length(peta[aturan.seri].ruas);
  a:=peta[aturan.seri].ruas[i];b:=peta[aturan.seri].ruas[(i+1) mod n];
  v:=(i mod 2)*0.5;
  glEnable(GL_TEXTURE_2D);
  glBindTexture(GL_TEXTURE_2D,dunia[4]);glBegin(GL_QUADS);
  jalur(-a.lebar,a.lebar,-b.lebar,b.lebar,0,0,1.75,$B9B9B9);
  glEnd;
  glBindTexture(GL_TEXTURE_2D,dunia[5+ord(aturan.seri=4)]);glBegin(GL_QUADS);
  for s:=-1 to 1 do if s<>0 then begin
    jalur(s*a.lebar,s*(a.lebar+8),s*b.lebar,s*(b.lebar+8),-0.01,-0.08,1,$C9DAA6);
    jalur(s*(a.lebar+8),s*98,s*(b.lebar+8),s*98,-0.08,-1,7,$AEBA91);
  end;
  glEnd;glDisable(GL_TEXTURE_2D);
  glBegin(GL_QUADS);
  for s:=-1 to 1 do if s<>0 then begin
    jalur(s*(a.lebar-0.2),s*a.lebar,s*(b.lebar-0.2),s*b.lebar,0.018,0.018,1,kapur);
    if odd(i) then w:=$DB361C else w:=$FFFBE2;
    jalur(s*a.lebar,s*(a.lebar+0.75),s*b.lebar,s*(b.lebar+0.75),0.02,0.06,1,w);
    if i mod 3=0 then jalur(s*2.2,s*2.29,s*2.2,s*2.29,0.013,0.013,1,$DBD9CC);
    if (i div 5) mod 3=0 then w:=$24408F else w:=$BFC3BE;
    jalur(s*(a.lebar+3),s*(a.lebar+3),s*(b.lebar+3),s*(b.lebar+3),-0.1,0.74,1,w);
    jalur(s*(a.lebar+3),s*(a.lebar+3),s*(b.lebar+3),s*(b.lebar+3),0.74,0.86,1,kapur);
    if (i<34) or (i>n-34) then for k:=1 to 4 do
      jalur(s*(a.lebar+3),s*(a.lebar+3),s*(b.lebar+3),s*(b.lebar+3),k*0.51+0.75,k*0.51+0.79,1,$66696F);
  end;
  glEnd;
  glPushMatrix;glTranslatef(a.x,0,a.z);glRotatef(-radToDeg(a.arah),0,1,0);
  for s:=-1 to 1 do if s<>0 then begin
    glPushMatrix;
    glScalef(s,1,1); glTranslatef(a.lebar+3,0,0);
    if (i<34) or (i>n-34) then balok(0,0,-0.08,0.1,3,0.16,$494D54)
    else if i mod 4=0 then balok(0,0,0,0.14,1.18,0.12,$E7EBDE);
    if (i mod 6=0) and (abs(kelokan(i*peta[aturan.seri].langkah+12))>0.22) then begin
      balok(0,0,-0.12,0.15,1.86,0.18,$332D2C);
      balok(-1.06,1.17,0,2.12,1.16,0.12,$0B152A);
      glPushMatrix;
      if kelokan(i*peta[aturan.seri].langkah+12)*s<0 then glScalef(-1,1,1);
      glBegin(GL_QUADS);cat(kuning);
      for k:=-1 to 1 do for j:=-1 to 1 do if j<>0 then begin
        glVertex3f(k*0.64-0.31,1.75+j*0.46,0.13);glVertex3f(k*0.64,1.75+j*0.46,0.13);
        glVertex3f(k*0.64+0.29,1.75,0.13);glVertex3f(k*0.64-0.02,1.75,0.13);
      end;
      glEnd;glPopMatrix;
    end;
    if (i mod 2=0) and aman(s) then begin
      glTranslatef(4.7,0,0);bangunan(i,n);
    end;
    glPopMatrix;
  end;
  if (i>n-30) and odd(i) then begin
    s:=1-2*ord(i mod 4=1);
    balok(s*2.15-1.2,0.014,0,2.4,0.015,0.13,kapur);
    for j:=-1 to 1 do if j<>0 then balok(s*2.15+j*1.16,0.014,0,0.09,0.015,1.15,kapur);
  end;
  if i=0 then begin
    for j:=-11 to 10 do for k:=0 to 2 do begin
      if odd(k+j) then w:=arang else w:=kapur;
      balok(j*0.54,0.02,k*0.5,0.54,0.02,0.5,w);
    end;
    for s:=-1 to 1 do if s<>0 then balok(s*(a.lebar+2),0,0,0.45,7,0.47,$353D4D);
    balok(-a.lebar-2,5.5,0,2*a.lebar+4.5,1.5,0.45,$14294C);
    for j:=-3 to 3 do balok(j*0.73-0.22,5.83,0.46,0.44,0.62,0.05,$F23C23);
    for j:=-5 to 4 do for k:=0 to 2 do if odd(j+k) then
      for s:=-1 to 1 do if s<>0 then balok(6*s+j*0.45,5.55+k*0.46,0.46,0.45,0.46,0.05,kapur);
  end;
  glPopMatrix;
end;

procedure tampilJalan;
var i,j,n,k,m:integer; tampilan:TTim; a,b:TTepi; d,jarakKamera,h,yaw,x,z:double;
    kabut:array[0..3] of single;
begin
  // Interpolasi hanya mengubah salinan untuk render, tidak mengubah catatan putaran.
  tampilan:=tim;
  for i:=0 to aturan.jumlah-1 do with tampilan[i] do begin
    jarak:=jarak+(sebelum[i].jarak-jarak)*jedaGambar;
    sisi:=sisi+(sebelum[i].sisi-sisi)*jedaGambar;
    yaw:=yaw+(sebelum[i].yaw-yaw)*jedaGambar;
    putar:=putar+(sebelum[i].putar-putar)*jedaGambar;
  end;
  n:=length(peta[aturan.seri].ruas);d:=tampilan[0].jarak;
  a:=lintas(d); yaw:=putarKamera+selisih(arahLama,putarKamera)*jedaGambar;
  h:=2.22;jarakKamera:=7.1;
  if kamera=1 then begin h:=3.55;jarakKamera:=10.1 end;
  if kamera=2 then begin h:=1.06;jarakKamera:=-0.25 end;
  if lihatBelakang then begin yaw:=yaw+pi;jarakKamera:=-2.6; h:=1.4 end;
  langit(langitSeri[aturan.seri],yaw);perspektif(526,400,234);
  kabut[0]:=0.71;kabut[1]:=0.78;kabut[2]:=0.84;kabut[3]:=1;
  glEnable(GL_FOG);glFogi(GL_FOG_MODE,GL_LINEAR);glFogf(GL_FOG_START,85);
  glFogf(GL_FOG_END,400);glFogfv(GL_FOG_COLOR,@kabut);
  glTranslatef(0,-h,-jarakKamera);
  glRotatef(radToDeg(yaw),0,1,0);
  if (kamera=2) or lihatBelakang then x:=tampilan[0].sisi else x:=samping+(sampingLama-samping)*jedaGambar;
  glTranslatef(-a.x-cos(a.arah)*x,0,-a.z-sin(a.arah)*x);
  k:=floor(putaran(d)/peta[aturan.seri].langkah);
  for j:=-5 to 90 do begin
    if lihatBelakang then i:=(k-j+n) mod n else i:=(k+j+n) mod n;
    m:=aturan.seri;
    if ruasJadi[m,i]=0 then begin
      ruasJadi[m,i]:=glGenLists(1);glNewList(ruasJadi[m,i],GL_COMPILE);ruas(i);glEndList;
    end;
    glCallList(ruasJadi[m,i]);
  end;
  for i:=aturan.jumlah-1 downto 0 do begin
    if (i=0) and ((kamera=2) or lihatBelakang) then continue;
    z:=putaran(tampilan[i].jarak-d+panjang*0.5)-panjang*0.5;
    if lihatBelakang then z:=-z;
    if (z>220) or (z< -4.3) then continue;
    b:=lintas(tampilan[i].jarak);glPushMatrix;
    glTranslatef(b.x,0.03,b.z);glRotatef(-radToDeg(b.arah),0,1,0);
    glTranslatef(tampilan[i].sisi,0,0); glRotatef(-tampilan[i].yaw-tampilan[i].mesin.selip*0.38,0,1,0);
    if i=0 then m:=aturan.cat else m:=(i div 8) mod 2;
    mobil3D(tampilan[i].tipe,m,tampilan[i].putar,tampilan[i].mesin.roda,(i=0) and (tabrak>0));
    glPopMatrix;
  end;
  datar;
end;

procedure putarMobil(tipe,corak:integer;sudut:double;utama:boolean);
begin
  if utama then begin
    langit(1,0.71);perspektif(503,544,235);glTranslatef(0,-1.38,-5.93);
  end else begin
    langit(0,0.18);perspektif(570,400,205);glTranslatef(0,-1.55,-5.86);
  end;
  glEnable(GL_TEXTURE_2D);glBindTexture(GL_TEXTURE_2D,dunia[4]);
  glBegin(GL_QUADS);cat($C5BFBD);
  glTexCoord2f(0,0);glVertex3f(-65,0,-130);glTexCoord2f(20,0);glVertex3f(65,0,-130);
  glTexCoord2f(20,22);glVertex3f(65,0,7);glTexCoord2f(0,22);glVertex3f(-65,0,7);
  glEnd;glDisable(GL_TEXTURE_2D);
  balok(-60,0,-7,120,0.59,0.23,$313E58);
  balok(-60,0.62,-7,120,0.08,0.23,$DFE0DB);
  glRotatef(-17,0,1,0);balok(-50,0,2.26,100,0.01,0.13,$EFE8CC);
  glRotatef(sudut+17,0,1,0);mobil3D(tipe,corak,0,0,false);datar;
end;

procedure denah(x,y,l,t:integer;peserta:boolean);
var i,j:integer; faktor,cx,cy:double; a:TTepi;
begin
  with peta[aturan.seri] do begin
    faktor:=min(l/(xmaks-xmin),t/(zmaks-zmin));cx:=x+l/2-(xmaks+xmin)*faktor/2;cy:=y+t/2-(zmaks+zmin)*faktor/2;
    if l>300 then begin
      glEnable(GL_TEXTURE_2D);glBindTexture(GL_TEXTURE_2D,dunia[5]);cat($789661);
      glBegin(GL_QUADS);
      glTexCoord2f(0,0);glVertex2f(x-9,y-9);glTexCoord2f(5,0);glVertex2f(x+l+9,y-9);
      glTexCoord2f(5,4);glVertex2f(x+l+9,y+t+9);glTexCoord2f(0,4);glVertex2f(x-9,y+t+9);
      glEnd;glDisable(GL_TEXTURE_2D);
    end;
    for j:=0 to 1 do begin
      if j=0 then begin glLineWidth(7);cat(arang) end else begin glLineWidth(3);cat(kapur) end;
      glBegin(GL_LINE_LOOP);for i:=0 to high(ruas) do glVertex2f(cx+ruas[i].x*faktor,cy+ruas[i].z*faktor);glEnd;
    end;
    glLineWidth(1);
    if peserta then for i:=aturan.jumlah-1 downto 0 do begin
      a:=lintas(tim[i].jarak);
      if i=0 then lingkar(cx+a.x*faktor,cy+a.z*faktor,6,kuning)
      else lingkar(cx+a.x*faktor,cy+a.z*faktor,3,jingga);
    end else lingkar(cx+ruas[0].x*faktor,cy+ruas[0].z*faktor,6,jingga);
  end;
end;
end.
