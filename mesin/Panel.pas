unit Panel;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses SysUtils,Math,{$IFDEF FPC}GL{$ELSE}OpenGL{$ENDIF},Sarana,Suara,Arsip,Transmisi,Perlombaan,Lintasan,Menu;
procedure gambar;
implementation
procedure kotakBalap(x,y,l,t:integer;w:cardinal;alfa:byte=255);
begin
  cat(w,alfa);glBegin(GL_QUADS);
  glVertex2i(x+t div 3,y);glVertex2i(x+l+t div 3,y);
  glVertex2i(x+l,y+t);glVertex2i(x,y+t);glEnd;
end;

procedure bendera(x,y,k,jumlah:integer);
var i,j:integer;
begin
  for j:=0 to 2 do for i:=0 to jumlah-1 do if odd(i+j) then
    kotak(x+i*k-j*2,y+j*k,k,k,kapur);
end;

procedure barisMenu(i,x,y,l:integer;const judul:string);
begin
  if i=baris then begin
    kotakBalap(x-1,y-17,l,36,jingga);
    kotakBalap(x+l+4,y-17,5,36,kuning);
    kotakBalap(x+l+13,y-17,3,36,kuning);
    tulis(x+16,y-1,28,judul,kapur,0,l-23);
  end else tulis(x+15,y,26,judul,kapur,0,l-20);
end;

procedure dasar(const judul:string);
var i:integer;
begin
  kotak(0,0,800,600,$0E1C33);
  for i:=0 to 120 do kotak(0,5*i,800,1,$223456);
  kotak(0,0,800,79,arang);kotak(0,79,800,4,jingga);
  bendera(29,22,12,5);tulis(107,36,39,judul,kapur,0,445);
  tulis(770,40,26,'DRIVE',kuning,2,210,1);
end;

procedure petunjuk;
begin
  kotak(0,551,800,49,arang);
  tulis(30,573,21,'ENTER   '+kata(29),kuning);
  tulis(769,573,21,'ESC   '+kata(30),kapur,2);
end;

procedure utama;
var i:integer;
begin
  putarMobil(0,0,143+5*sin(SDL_GetTicks*0.00034),true);
  kotak(0,0,800,14,arang);
  kotakBalap(-60,38,491,97,$0C1835,237);
  kotakBalap(-70,135,493,8,jingga);
  kotakBalap(-74,145,456,4,kuning);
  tulis(31,91,87,'DRIVE',$344C85,0,606,1);
  tulis(28,84,87,'DRIVE',kapur,0,606,1);
  kotakBalap(346,56,17,60,jingga);
  kotakBalap(371,56,17,60,kuning);
  kotakBalap(396,56,17,60,kapur);
  for i:=0 to 320 do kotak(i,158,1,386,arang,round((1-i/320)*233));
  for i:=0 to 5 do barisMenu(i,26,213+i*45,246,kata(i+1));
  if adaSimpanan then barisMenu(6,26,483,246,kata(48));
  kotak(0,544,800,56,arang);kotak(0,541,800,3,jingga);
  bendera(33,559,8,6);
  tulis(104,570,22,'ENTER   '+kata(29),kuning);
  tulis(765,570,21,aturan.nama+'   /   0.1.0',perak,2);
end;

procedure garasiGT;
var i:integer;
begin
  putarMobil(aturan.mobil,aturan.cat,35+(SDL_GetTicks mod 20000)*0.018,false);
  kotak(0,0,800,80,arang);kotak(0,78,800,3,jingga);
  tulis(28,38,38,kata(7),kapur);
  tulis(769,37,30,Format('%.2d / 08',[aturan.mobil+1]),kuning,2,180,1);
  kotak(0,425,800,127,$081323,240);kotak(0,425,800,3,jingga);
  tulis(32,464,37,'<  '+nama[aturan.mobil]+'  >',kapur,0,350,1);
  tulis(762,464,34,IntToStr(batas[aturan.mobil])+' km/h',kuning,2);
  if aturan.mobil<>7 then tulis(32,511,23,'W / S    '+kata(47)+'  '+IntToStr(aturan.cat+1));
  for i:=0 to 7 do begin
    if i=aturan.mobil then kotakBalap(360+i*50,496,43,32,jingga)
    else kotakBalap(360+i*50,496,43,32,$334964);
    tulis(386+i*50,511,21,Format('%.2d',[i+1]),kapur,1);
  end;
  petunjuk;
end;

procedure pilihLintasan;
var i:integer;s:string;
begin
  i:=1;if aturan.mode=0 then i:=2 else if aturan.mode=2 then i:=3;
  dasar(kata(i));
  for i:=0 to 3 do barisMenu(i,30,151+i*84,251,kata(8+i+ord(i=3)*2));
  barisMenu(4,30,490,251,kata(14));
  s:=sirkuit[aturan.seri]; if aturan.mode<>0 then s:='< '+s+' >';
  tulis(49,188,25,s,kuning);
  tulis(49,272,25,'< '+IntToStr(aturan.putaran)+' >',kuning);
  tulis(49,356,25,'< '+kata(11+ord(aturan.manual))+' >',kuning,0,243);
  tulis(49,440,25,'< '+IntToStr(aturan.tingkat+1)+' / 5 >',kuning);
  kotak(331,126,431,362,arang,180);
  tulis(353,157,29,UpperCase(sirkuit[aturan.seri]),kapur,0,300,1);
  tulis(739,157,24,negara[aturan.seri],es,2);
  denah(364,207,357,197,false);
  tulis(354,452,25,nama[aturan.mobil],perak);tulis(740,452,25,IntToStr(round(panjang))+' m',kuning,2);
  petunjuk;
end;

procedure opsi;
const
  judul:array[0..8] of integer=(15,16,17,18,19,0,38,42,20);
  ukuran:array[0..3] of string=('800 x 600','960 x 720','1024 x 768','1280 x 960');
var i,y:integer;s:string;
begin
  dasar(kata(5));
  for i:=0 to 8 do begin
    y:=128+i*47;
    if i=5 then s:='FPS' else s:=kata(judul[i]);
    barisMenu(i,69,y,314,s);
    case i of
      0:s:=kata(0);1:s:=IntToStr(musik)+'/10';2:s:=IntToStr(efek)+'/10';
      3:s:=kata(45-ord(layarPenuh));4:s:=ukuran[resolusi];
      5:if tanpaBatas then s:='MAX' else s:='V-SYNC';
      6:s:=IntToStr(kamera+1)+' / 3';
      7:if mengetik then s:=masukan+'_' else s:=aturan.nama;
      8:s:='ENTER';
    end;
    tulis(583,y,26,'<  '+s+'  >',kuning,1,269);
  end;
  petunjuk;
end;

procedure kunci;
var i:integer;s:string;
begin
  dasar(kata(20));
  for i:=0 to 9 do begin
    if i=9 then s:=kata(43) else s:=kata(31+i);
    barisMenu(i,69,120+i*44,315,s);
    if menunggu and (i=baris) then s:='...' else s:=namaTombol(tombol[i]);
    tulis(590,120+i*44,27,s,kuning,1);
  end;
  petunjuk;
end;

procedure putaranMesin;
var i:integer; a:single; w:cardinal; s:string;
begin
  lingkar(688,488,91,arang,219);
  with tim[0].mesin do begin
    for i:=0 to 52 do begin
      a:=degToRad(146+4.8*i);
      if i>=43 then w:=jingga else w:=kapur;
      if i mod 4=0 then begin
        tulis(round(688+cos(a)*62),round(488+sin(a)*62),15,IntToStr(i div 4),w,1);
        glLineWidth(3);
      end else glLineWidth(1);
      cat(w);glBegin(GL_LINES);glVertex2f(688+cos(a)*75,488+sin(a)*75);
      glVertex2f(688+cos(a)*83,488+sin(a)*83);glEnd;
    end;
    a:=degToRad(146+249.6*rpm/puncak);
    glLineWidth(3);cat(jingga);glBegin(GL_LINES);
    glVertex2f(688,488);glVertex2f(688+cos(a)*74,488+sin(a)*74);glEnd;
    glLineWidth(1);lingkar(688,488,6,kapur);
    s:=IntToStr(gigi);if gigi<0 then s:='R';
    kotakBalap(562,513,59,60,jingga);tulis(602,541,45,s,kapur,1,47,1);
  end;
  tulis(688,526,41,Format('%.3d',[round(abs(laju(tim[0].mesin)))]),kuning,1,115,1);
  tulis(688,554,17,'km/h',kapur,1);
end;

function namaPilot(i:integer):string;
begin if i=0 then Result:=aturan.nama else Result:=pembalap[i] end;

procedure panelBalap;
var i,k,j:integer;s:string;
begin
  tampilJalan;
  kotakBalap(-30,13,237,51,arang,218);
  tulis(14,37,22,kata(27),perak,0,86);
  tulis(193,36,31,Format('%d / %d',[tim[0].peringkat,aturan.jumlah]),kuning,2,89,1);
  kotakBalap(558,13,264,51,arang,218);
  tulis(593,37,22,kata(9),perak,0,87);
  tulis(782,36,31,Format('%d / %d',[max(1,tim[0].lap),aturan.putaran]),kuning,2,94,1);
  tulis(780,86,29,jam(waktu-tim[0].awal),kapur,2);
  if tim[0].terbaik>0 then tulis(780,116,21,kata(46)+'  '+jam(tim[0].terbaik),kuning,2);
  j:=max(1,tim[0].peringkat-2);
  for i:=j to min(aturan.jumlah,j+3) do begin
    k:=peringkat[i];
    if k=0 then kotak(13,74+(i-j)*23,111,22,jingga) else kotak(13,74+(i-j)*23,111,22,arang,158);
    tulis(20,84+(i-j)*23,18,Format('%.2d   %s',[i,namaPilot(k)]),kapur,0,98);
  end;
  if petaBesar then begin
    kotak(110,74,580,450,arang,210);denah(145,109,510,378,true);
  end else denah(29,418,167,135,true);
  putaranMesin;
  if hitung>0 then begin
    for i:=0 to 2 do begin
      lingkar(356+i*44,163,20,arang);
      if i<3-(hitung-1) div 35 then lingkar(356+i*44,163,15,jingga)
      else lingkar(356+i*44,163,15,$522622);
    end;
  end else if waktu<31 then tulis(400,165,51,kata(14),kuning,1);
  if (hitung=0) and (abs(kelokan(tim[0].jarak+65))>0.5) then begin
    if kelokan(tim[0].jarak+65)>0 then s:='>>>' else s:='<<<';
    tulis(400,94,45,s,kuning,1);
  end;
  if konsol then begin
    kotak(0,0,800,162,arang,242);
    tulis(25,36,25,'Drive  /  PascalScript',kuning);
    tulis(25,82,23,balasan);tulis(25,129,25,'> '+masukan+'_',es);
  end;
end;

procedure hasilAkhir;
var i,j,k,awal:integer; w:cardinal;s:string; daftar:array[1..20] of integer;
begin
  dasar(kata(25)+'   /   '+sirkuit[aturan.seri]);
  for i:=1 to aturan.jumlah do begin
    k:=peringkat[i];j:=i;
    if (aturan.mode=0) and (aturan.seri=7) then
      while (j>1) and (tim[daftar[j-1]].poin<tim[k].poin) do begin
        daftar[j]:=daftar[j-1];dec(j);
      end;
    daftar[j]:=k;
  end;
  awal:=1+halamanHasil*10;
  if aturan.jumlah=1 then awal:=1;
  tulis(42,113,20,kata(27),es);tulis(187,113,20,kata(40),es);
  tulis(478,113,20,kata(46),es,2);tulis(632,113,20,kata(26),es,2);tulis(751,113,20,kata(28),es,2);
  for i:=awal to min(awal+9,aturan.jumlah) do begin
    k:=daftar[i];j:=147+(i-awal)*34;w:=kapur;
    if k=0 then begin w:=kuning;kotak(28,j-15,744,32,$233F65) end;
    tulis(48,j,24,IntToStr(i),w);tulis(187,j,24,namaPilot(k),w);
    tulis(478,j,23,jam(tim[k].terbaik),w,2);
    s:='--';if tim[k].finis>0 then s:=jam(tim[k].finis);
    tulis(632,j,23,s,w,2);tulis(751,j,23,IntToStr(tim[k].poin),w,2);
  end;
  if aturan.jumlah>1 then tulis(400,511,23,Format('<   %d / 2   >',[halamanHasil+1]),kuning,1);
  if (aturan.mode=0) and adaSimpanan then s:=kata(41) else s:=kata(24);
  tulis(400,570,24,'ENTER   '+s,kapur,1);
end;

procedure gambar;
var i:integer;
begin
  mulaiGambar;
  case halaman of
    beranda:utama;
    garasi:garasiGT;
    persiapan:pilihLintasan;
    pilihan:opsi;
    kendali:kunci;
    rekor:begin
      dasar(kata(4));
      for i:=0 to 7 do begin
        tulis(63,136+i*51,26,negara[i],es);
        tulis(187,136+i*51,28,sirkuit[i]);
        tulis(727,136+i*51,26,jam(catatan[i]),kuning,2);
      end;petunjuk;
    end;
    balapan:panelBalap;
    jeda:begin
      tampilJalan;kotak(0,0,800,600,arang,145);kotak(222,153,356,273,arang,235);
      tulis(400,197,38,kata(21),kuning,1);
      for i:=0 to 2 do barisMenu(i,260,263+i*53,265,kata(22+i));
    end;
    hasil:hasilAkhir;
  end;
end;
end.
