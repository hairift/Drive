procedure uji;
var i,j,k,arah,x,y,merahMobil:integer; terlihat:boolean; catat:TextFile;
  procedure cek(benar:boolean; const nama:string);
  begin
    WriteLn(catat,nama,' ',benar); Flush(catat);
    if not benar then Halt(2);
  end;
  procedure ambil(const nama:string);
  begin gambar; foto(folder+nama+'.bmp') end;
begin
  AssignFile(catat,folder+'uji.txt'); Rewrite(catat);
  bahasa:=0; kesulitan:=1; musik:=true; efek:=true;
  ambil('menu'); tombol(13); ambil('garasi'); tombol(13); ambil('lintasan');
  tombol(13); ambil('start'); tombol(27); ambil('jeda');
  cek(halaman=jeda,'Jeda'); tombol(13); cek(halaman=lomba,'Lanjut');
  for i:=0 to 11 do for j:=0 to 3 do begin
    mobil:=i; lintasan:=j; jenis:=0; mulai; halaman:=lomba;
    for k:=0 to 16000 do begin
      arah:=0;
      if posisi>0.04 then arah:=-1;
      if posisi< -0.04 then arah:=1;
      perbarui(1/120,arah,true,false,k mod 1200<440);
      if (i=j) and (k=1190+j*103) then ambil('balap'+IntToStr(j));
      if selesai then break;
    end;
    cek(selesai and (halaman=hasil),namaMobil[i]+' '+rute[j]);
  end;
  ambil('hasil'); tombol(13); tombol(83); tombol(83); tombol(83); tombol(13);
  cek(halaman=opsi,'Opsi');
  for i:=0 to 14 do begin bahasa:=i; ambil('opsi'+IntToStr(i)) end;
  bahasa:=0; tombol(27); tombol(87); tombol(87); tombol(13); ambil('rekor');
  cek(halaman=rekor,'Rekor');
  jenis:=2; mulai; posisi:=1.2; hitung:=0;
  for k:=0 to 120 do langkah(1/120,-1,true,false,false);
  cek((posisi<1) and (kecepatan>0),'Kembali ke aspal');
  cek(peringkat=1,'Uji waktu');
  posisi:=0; kecepatan:=185; jenis:=0; lawan[1].meter:=jarak+3; lawan[1].laju:=120;
  langkah(1/120,0,true,false,false);
  cek(benturan and (kecepatan<120),'Benturan');
  jenis:=1; lintasan:=0; poin:=0; mulai; halaman:=lomba;
  for j:=0 to 3 do begin
    waktu:=180; jarak:=panjang[j]-0.1; hitung:=0; kecepatan:=250;
    perbarui(1/120,0,true,false,false); tombol(13);
  end;
  cek((poin=32) and (halaman=utama),'Kejuaraan');
  mulai; hitung:=0; kecepatan:=170;
  langkah(1/120,0,true,false,true);
  cek(melesat and (turbo<100) and (kecepatan>170),'Nitro');
  langkah(1/120,0,false,true,false);
  cek(not melesat and (kecepatan<171),'Rem');
  for i:=0 to 11 do begin
    mobil:=i; mulai; hitung:=0; jenis:=2; kecepatan:=batas[i];
    for k:=1 to 220 do begin
      posisi:=0;
      langkah(1/120,0,true,false,true);
    end;
    cek(abs(kecepatan-batas[i]-65)<0.01,'Batas nitro '+namaMobil[i]);
    for k:=1 to 120 do begin
      posisi:=0;
      langkah(1/120,0,true,false,false);
    end;
    cek(abs(kecepatan-batas[i])<0.01,'Batas biasa '+namaMobil[i]);
  end;
  jenis:=2; mobil:=0; lintasan:=0; mulai; halaman:=lomba;
  hitung:=0; kecepatan:=160; waktu:=1;
  for i:=1 to 59 do langkah(1/120,1,true,false,false);
  cek((posisi>0.5) and (kamera<posisi) and (hadap>10),'Gerak ke kanan dan jeda kamera');
  ambil('kemudi'); tombol(67);
  cek(kameraJauh,'Kamera jauh'); ambil('jauh'); tombol(67);
  for i:=1 to 150 do langkah(1/120,-1,true,false,false);
  cek((posisi< -0.45) and (hadap< -10),'Gerak ke kiri');
  for j:=0 to 3 do begin
    lintasan:=j; mulai; hitung:=0; terlihat:=true;
    for k:=0 to panjang[j] div 24 do begin
      jarak:=k*24; arena; merahMobil:=0;
      for y:=185 to 265 do for x:=270 to 370 do
        if ((layar^[y,x] shr 16) and 255>155) and
           ((layar^[y,x] shr 8) and 255<55) then inc(merahMobil);
      if merahMobil<250 then terlihat:=false;
    end;
    cek(terlihat,'Mobil terlihat sepanjang '+rute[j]);
  end;
  putar(true,180,true);
  CloseFile(catat);
end;

procedure cuplikan;
var i,j,arah:integer; tujuan:double;
begin
  bahasa:=0; jenis:=0; lintasan:=0; mobil:=0; kesulitan:=1;
  halaman:=lomba; mulai; hitung:=0;
  ForceDirectories(folder+'cuplikan');
  for i:=0 to 359 do begin
    for j:=1 to 4 do begin
      tujuan:=0;
      if (i>110) and (i<179) then tujuan:=-0.62;
      if (i>=179) and (i<249) then tujuan:=0.36;
      if (i>=249) and (i<307) then tujuan:=0.84;
      arah:=0;
      if posisi<tujuan-0.105 then arah:=1;
      if posisi>tujuan+0.105 then arah:=-1;
      langkah(1/120,arah,true,false,(i>=155) and (i<246));
    end;
    gambar;
    foto(folder+'cuplikan\'+Format('%.4d',[i])+'.bmp');
  end;
end;
