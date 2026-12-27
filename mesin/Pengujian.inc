procedure periksa;
var i,j,k,banyak:integer; sumber:TSumber; laporan:TStringList; acara:TAcara;
  procedure cek(benar:boolean;const pesan:string);
  begin
    if not benar then raise Exception.Create('Gagal: '+pesan);
    inc(banyak);laporan.Add('Lulus  '+pesan);
  end;
  procedure ujiMotor;
  var mobil,i,lama:integer; isi:array[0..8191] of SmallInt; energi:int64;
  begin
    lama:=efek;efek:=8;aturan.mode:=2;aturan.seri:=0;
    for mobil:=0 to 7 do begin
      aturan.mobil:=mobil;siapkanGrid(true);hitung:=0;
      tim[0].jarak:=panjang/2;tim[0].mesin.rpm:=6200;
      suaraLomba(true,false);
      FillChar(isi,sizeof(isi),0);campur(nil,@isi[0],sizeof(isi));
      energi:=0;
      for i:=4096 to high(isi) do inc(energi,int64(isi[i])*isi[i]);
      cek((energi>4096*700*700) and (energi<int64(4096)*5000*5000),
        'Tingkat suara mesin '+nama[mobil]);
      hening;
      for i:=1 to 3 do begin
        FillChar(isi,sizeof(isi),0);campur(nil,@isi[0],sizeof(isi));
      end;
    end;
    efek:=lama;aturan.mobil:=0;aturan.mode:=1;
  end;
  procedure tangkap(const nama:string);
  begin gambar; foto(direktori+nama+'.bmp'); SDL_GL_SwapWindow(jendela) end;
begin
  laporan:=TStringList.Create;
  try
    banyak:=0; RandSeed:=1999;
    for sumber:=motor to gigi do
      cek(ujiSuara(sumber),'Kanal stereo '+IntToStr(ord(sumber)+1));
    ujiMotor;
    bahasa:=3;cek(ord(kata(0)[1])=$65E5,'Unicode Jepang');
    bahasa:=2;cek(ord(kata(0)[1])=$7B80,'Unicode Mandarin');
    bahasa:=4;cek(ord(kata(0)[1])=$0420,'Unicode Rusia');
    bahasa:=5;cek(ord(kata(0)[1])=$D55C,'Unicode Korea');
    bahasa:=0;cek((kata(13)='Kesulitan') and (kata(29)='Pilih') and (kata(31)='Gas'),'Indeks bahasa');
    if Mix_PlayingMusic<>0 then laporan.Add('Musik menu dimuat') else laporan.Add('Periksa perangkat audio');
    FillChar(acara,sizeof(acara),0); acara.kode:=$300;acara.pindai:=40;
    cek(SDL_PushEvent(acara)=1,'Masukan SDL');
    while SDL_PollEvent(acara)<>0 do if acara.kode=$300 then tekan(acara.pindai);
    cek(halaman=garasi,'Interaksi lewat antrean SDL');pindah(beranda);
    cek(hadiah[1]=20,'PascalScript');
    adaSimpanan:=false;aturan.nama:='R01';aturan.cat:=0;
    tangkap('utama');tekan(40);tangkap('garasi');tekan(40);tangkap('sirkuit');
    for i:=1 to 5 do tekan(40);
    cek((halaman=balapan) and (aturan.jumlah=20),'Start 20 mobil');
    if Mix_PlayingMusic<>0 then laporan.Add('Musik balap dimuat');
    tangkap('start');tekan(41);tangkap('jeda');tekan(40);
    cek(halaman=balapan,'Jeda dan lanjut');
    tekan(53);cek(konsol,'Konsol');masukan:='PETA';tekan(40);tekan(41);
    cek(petaBesar,'Perintah peta');tangkap('peta');tekan(tombol[8]);
    tekan(tombol[7]);cek(kamera=1,'Kamera kedua');kamera:=0;
    otomatisUji:=true;
    for j:=0 to 7 do begin
      aturan.seri:=j;aturan.mobil:=j;siapkanGrid(true);pindah(balapan);
      for k:=0 to 30000 do begin
        detakLomba;
        if k=280 then tangkap('lomba'+IntToStr(j));
        if k=460 then begin
          kamera:=1;tangkap('jauh'+IntToStr(j));kamera:=0;
        end;
        if k=1200 then tangkap('putaran'+IntToStr(j));
        if selesai then break;
      end;
      cek(selesai and (halaman=hasil) and (tim[0].terbaik>0),sirkuit[j]+' '+jam(waktu));
      for i:=1 to 20 do cek(tim[peringkat[i]].peringkat=i,'Posisi '+IntToStr(i)+' '+sirkuit[j]);
    end;
    halamanHasil:=1;tangkap('hasil');
    otomatisUji:=false;aturan.mode:=2;aturan.seri:=1;aturan.mobil:=0;siapkanGrid(true);
    pindah(balapan);hitung:=0;tahan[tombol[0]]:=true;
    for i:=1 to 160 do detakLomba;
    kamera:=2;tangkap('kap');kamera:=0;
    lihatBelakang:=true;tangkap('belakang');lihatBelakang:=false;
    cek((aturan.jumlah=1) and (tim[0].mesin.gigi>=2),'Latihan dan transmisi otomatis');
    tahan[tombol[3]]:=true;for i:=1 to 10 do detakLomba;
    cek((tim[0].sisi>0) and (tim[0].yaw>0),'Kemudi');
    FillChar(tahan,sizeof(tahan),0);
    tahan[tombol[1]]:=true;for i:=1 to 110 do detakLomba;
    cek(tim[0].mesin.kecepatan=0,'Rem');
    tahan[tombol[1]]:=false;tahan[tombol[4]]:=true;for i:=1 to 35 do detakLomba;
    cek(tim[0].mesin.kecepatan<0,'Mundur');
    FillChar(tahan,sizeof(tahan),0);aturan.manual:=true;
    siapkanGrid(true);hitung:=0;tekan(tombol[5]);
    for i:=1 to 8 do detakLomba;
    cek(tim[0].mesin.gigi=2,'Transmisi manual');
    aturan.mode:=0;aturan.seri:=0;aturan.putaran:=2;
    siapkanGrid(true);hitung:=0;tim[0].jarak:=panjang*2-0.02;tim[0].lap:=2;
    tim[0].mesin.kecepatan:=190*skala;waktu:=5200;tim[0].awal:=2550;
    detakLomba;cek(adaSimpanan and (tim[0].poin=20),'Simpan kejuaraan');
    tekan(41);tekan(82);tekan(40);
    cek((aturan.seri=1) and (tim[0].poin=20),'Lanjut kejuaraan');
    pindah(kendali);tekan(40);tekan(9);cek(tombol[0]=9,'Ubah kontrol');tekan(40);tekan(26);
    tangkap('kendali');pindah(pilihan);
    for i:=0 to 14 do begin bahasa:=i;tangkap('opsi'+IntToStr(i)) end;
    bahasa:=0;pindah(rekor);tangkap('rekor');
    aturan.mode:=1;aturan.seri:=0;siapkanGrid(true);hitung:=0;
    tim[0].jarak:=tim[1].jarak-3;tim[0].sisi:=tim[1].sisi-1;
    tim[0].mesin.kecepatan:=90*skala;
    simulasi(0,false,false,false);
    cek((dayaBentur>0.5) and not kenaPagar,'Benturan dengan lawan');
    cek(arahBentur>0,'Lawan di sisi kanan');
    aturan.mode:=2;siapkanGrid(true);hitung:=0;
    tim[0].sisi:=-30;tim[0].mesin.kecepatan:=110*skala;
    simulasi(0,false,false,false);
    cek(kenaPagar and (arahBentur<0) and (dayaBentur>0),'Pagar kiri');
    simulasi(0,false,false,false);
    cek(dayaBentur=0,'Redam benturan beruntun');
    laporan.Add(IntToStr(banyak)+' pemeriksaan berhasil');
    laporan.SaveToFile(direktori+'hasil.txt');
  finally laporan.Free end;
end;

procedure rekam;
var i,j,k,nomor:integer; audio:TFileStream;
begin
  RandSeed:=1999;nomor:=0;aturan.tingkat:=2;
  ForceDirectories(direktori+'video');
  audio:=TFileStream.Create(direktori+'balap.pcm',fmCreate);
  try
  for j:=0 to 2 do begin
    aturan.seri:=j;aturan.mobil:=j;aturan.cat:=0;
    aturan.mode:=1;aturan.manual:=false;siapkanGrid(true);pindah(balapan);
    hitung:=0;otomatisUji:=j<>0;
    if j>0 then for k:=1 to 890 do detakLomba;
    for i:=1 to 140 do begin
      tahan[tombol[0]]:=true;
      tahan[tombol[3]]:=(i>39) and (i<55);
      tahan[tombol[2]]:=(i>99) and (i<110);
      detakLomba;
      rekamSuara(audio);
      gambar;foto(direktori+'video/'+Format('%.4d',[nomor])+'.bmp');
      inc(nomor);
    end;
  end;
  finally audio.Free end;
end;
