unit Suara;
{$mode delphiunicode}
interface
uses SysUtils, Classes, Windows, Math, Perlombaan, Transmisi;
type
  TSumber=(motor,datarEnam,empatSilinder,sepuluhSilinder,delapanSilinder,pesaing,tribun,ban,bentur,pagar,gigi);
var
  efek:integer;
procedure muatSuara;
procedure hening;
procedure bunyi(hz:integer);
procedure suaraLomba(gas,rem:boolean);
procedure campur(data:pointer; aliran:PSmallInt; jumlah:integer);cdecl;
procedure rekamSuara(berkas:TStream);
function ujiSuara(s:TSumber):boolean;

implementation
type
  TKanal=record
    sampel:array of SmallInt;
    pesan:LongInt;
    fase,laju,kiri,kanan:double;
    aktif:boolean;
  end;
var
  kanal:array[TSumber] of TKanal;
  isyarat,nada,sisaNada,jedaBentur:integer;

procedure muatSuara;
const nama:array[TSumber] of string=('f360','porsche_engine','lotus','viper_long','clkdtmb2','lawan','tribun','ban','bentur','pagar','gigi');
var s:TSumber;
begin
  for s:=low(TSumber) to high(TSumber) do
    with TFileStream.Create('data/'+nama[s]+'.pcm',fmOpenRead or fmShareDenyWrite) do
    try
      if odd(Size) or (Size<1024) or (Size>4410000) then
        raise Exception.Create('Sampel rusak '+nama[s]);
      SetLength(kanal[s].sampel,Size div 2+1);
      ReadBuffer(kanal[s].sampel[0],Size);
      if s<=ban then kanal[s].sampel[Size div 2]:=kanal[s].sampel[0];
    finally Free end;
end;

{ Satu pesan atomik per kanal. Utas audio memegang posisi baca dan
  tidak melakukan alokasi atau membuka berkas selama pemutaran. }
procedure kirim(s:TSumber; volume,laju,arah:double);
var nilai:LongInt;
begin
  nilai:=round(EnsureRange(volume,0.0,1.0)*1023)
    or (round(EnsureRange(laju,0.25,3.0)*1000) shl 10)
    or (round(EnsureRange(arah,-1.0,1.0)*100+100) shl 22);
  InterlockedExchange(kanal[s].pesan,nilai);
end;

procedure bunyi(hz:integer);
begin InterlockedExchange(isyarat,hz) end;

procedure hening;
var s:TSumber;
begin
  for s:=motor to ban do kirim(s,0,1,0);
  for s:=bentur to gigi do InterlockedExchange(kanal[s].pesan,-1);
  jedaBentur:=0;
end;

procedure suaraLomba(gas,rem:boolean);
const
  { Nomor model mengikuti bagian Sound pada XML car1-trb1 sampai car8-trb1. }
  mesinModel:array[1..8] of TSumber=(motor,datarEnam,empatSilinder,motor,
    sepuluhSilinder,delapanSilinder,motor,delapanSilinder);
  nadaDasar:array[motor..delapanSilinder] of double=(1.06,0.92,0.78,0.96,0.91);
var sumber:TSumber; i,dekat,rpm:integer; v,d,jarakMin,arah,beban,derit,jarakTribun,ramai:double;
begin
  v:=abs(laju(tim[0].mesin));
  rpm:=max(950,tim[0].mesin.rpm);
  if gas and (hitung>0) then rpm:=4200+round(950*sin(hitung*0.24));
  beban:=ord(gas and (tim[0].mesin.jeda=0) and not rem);
  sumber:=mesinModel[urutan[aturan.mobil]];
  { Pertahankan nada dasar saat langsam dan turunkan beban ketika kopling terbuka. }
  kirim(sumber,0.178+0.113*beban+0.032*rpm/puncak,
    (0.60+rpm/11600)*nadaDasar[sumber],0);

  { Titik nol lintasan berada di tengah deretan tribun. }
  d:=putaran(tim[0].jarak);
  jarakTribun:=min(d,panjang-d)/peta[aturan.seri].langkah;
  ramai:=EnsureRange((48-jarakTribun)/22,0.0,1.0);
  kirim(tribun,0.012+ramai*(0.17+0.07*ord(hitung>0)),1,0.12*sin(d/65));

  dekat:=0;jarakMin:=46;
  for i:=1 to aturan.jumlah-1 do begin
    d:=putaran(tim[i].jarak-tim[0].jarak);
    d:=hypot(min(d,panjang-d),tim[i].sisi-tim[0].sisi);
    if d<jarakMin then begin dekat:=i;jarakMin:=d end;
  end;
  arah:=(tim[dekat].sisi-tim[0].sisi)/5;
  kirim(pesaing,0.085*sqr(1-jarakMin/46),0.55+tim[dekat].mesin.rpm/8800,arah);
  derit:=max(abs(tim[0].mesin.selip)/9,ord(rem)*0.72);
  kirim(ban,0.18*EnsureRange((derit-0.22)*v/125,0.0,1.0),0.82+v/800,0);
  if (hitung=0) and (waktu>0) and (tim[0].mesin.gigi<>sebelum[0].mesin.gigi) then
    kirim(gigi,0.25,1.25,0);
  if jedaBentur>0 then dec(jedaBentur);
  if (dayaBentur>0) and (jedaBentur=0) then begin
    kirim(bentur,0.13+0.51*dayaBentur,0.98-0.25*dayaBentur,arahBentur);
    if kenaPagar then kirim(pagar,0.5,0.78,arahBentur);
    jedaBentur:=10;
  end;
end;

procedure campur(data:pointer; aliran:PSmallInt; jumlah:integer);cdecl;
const blok=1024;
var kiriBlok,kananBlok:array[0..blok-1] of double;
    s:TSumber; i,j,n,p:integer; v,tuju,arah,kuat,a,b,pengali:double;
begin
  pengali:=efek/10;
  p:=InterlockedExchange(isyarat,0);
  if p>0 then begin nada:=p;sisaNada:=3500 end;
  while jumlah>=4 do begin
    n:=min(blok,jumlah div 4);
    FillChar(kiriBlok,n*sizeof(double),0);FillChar(kananBlok,n*sizeof(double),0);
    for s:=motor to gigi do with kanal[s] do begin
      if s<=ban then p:=pesan else p:=InterlockedExchange(pesan,0);
      if p=-1 then begin aktif:=false;kiri:=0;kanan:=0;continue end;
      if p>0 then begin
        kuat:=(p and 1023)/1023;
        tuju:=((p shr 10) and 4095)/1000;
        arah:=(p shr 22)/100-1;
        a:=kuat*(1-max(0.0,arah)*0.82);
        b:=kuat*(1+min(0.0,arah)*0.82);
        if s>ban then begin fase:=0;laju:=tuju;kiri:=a;kanan:=b end;
        aktif:=true;
      end else begin a:=kiri;b:=kanan;tuju:=laju end;
      if not aktif then continue;
      if (a+b+kiri+kanan<0.00001) then begin aktif:=false;continue end;
      for i:=0 to n-1 do begin
        j:=trunc(fase);
        v:=sampel[j]+(sampel[j+1]-sampel[j])*(fase-j);
        kiri:=kiri+(a-kiri)*0.0014;kanan:=kanan+(b-kanan)*0.0014;
        laju:=laju+(tuju-laju)*0.0008;
        kiriBlok[i]:=kiriBlok[i]+kiri*v;
        kananBlok[i]:=kananBlok[i]+kanan*v;
        fase:=fase+laju;
        if fase>=high(sampel) then begin
          fase:=fase-high(sampel);
          if s>ban then begin aktif:=false;break end;
        end;
      end;
    end;
    for i:=0 to n-1 do begin
      v:=0;
      if sisaNada>0 then begin
        v:=2800*sin(nada*sisaNada*2*pi/44100)*min(1.0,sisaNada/400);
        dec(sisaNada);
      end;
      aliran^:=EnsureRange(aliran^+round((kiriBlok[i]+v)*pengali),-32768,32767);inc(aliran);
      aliran^:=EnsureRange(aliran^+round((kananBlok[i]+v)*pengali),-32768,32767);inc(aliran);
    end;
    dec(jumlah,n*4);
  end;
end;

procedure rekamSuara(berkas:TStream);
var isi:array[1..44100 div detak*2] of SmallInt;
begin
  FillChar(isi,sizeof(isi),0);
  campur(nil,@isi[1],sizeof(isi));
  berkas.WriteBuffer(isi,sizeof(isi));
end;

function ujiSuara(s:TSumber):boolean;
var isi:array[0..44100*2-1] of SmallInt; i,lama:integer; a,b:int64;
begin
  lama:=efek;efek:=10;
  FillChar(isi,sizeof(isi),0);
  kirim(s,0.4,1,0.75);campur(nil,@isi[0],sizeof(isi));
  a:=0;b:=0;
  for i:=0 to 44099 do begin inc(a,abs(isi[i*2]));inc(b,abs(isi[i*2+1])) end;
  Result:=(a>10000) and (b>2*a);
  FillChar(isi,sizeof(isi),0);efek:=0;kirim(s,0.4,1,0.75);campur(nil,@isi[0],sizeof(isi));
  for i:=0 to high(isi) do if isi[i]<>0 then Result:=false;
  efek:=lama;kanal[s].aktif:=false;kanal[s].pesan:=0;
  kanal[s].kiri:=0;kanal[s].kanan:=0;kanal[s].fase:=0;
end;
end.
