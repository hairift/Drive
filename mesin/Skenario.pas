unit Skenario;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
procedure bacaAturan;
implementation
uses SysUtils, Classes, uPSCompiler, uPSRuntime, uPSUtils, Perlombaan;

procedure poin(posisi,nilai:integer);
begin
  if (posisi>=1) and (posisi<=10) and (nilai>=0) and (nilai<=100) then hadiah[posisi]:=nilai;
end;

function daftar(penerjemah:TPSPascalCompiler;const nama:tbtString):boolean;
begin
  Result:=nama='SYSTEM';
  if Result then penerjemah.AddDelphiFunction('procedure Poin(Posisi, Nilai: Integer);');
end;

procedure bacaAturan;
var penerjemah:TPSPascalCompiler; pelaksana:TPSExec; sumber:TStringList; kode:tbtString;
begin
  penerjemah:=TPSPascalCompiler.Create;
  pelaksana:=TPSExec.Create; sumber:=TStringList.Create;
  try
    sumber.LoadFromFile('data/kejuaraan.ps');
    penerjemah.OnUses:=@daftar;
    if not penerjemah.Compile(sumber.Text) then raise Exception.Create('Kesalahan pada data/kejuaraan.ps');
    penerjemah.GetOutput(kode);
    pelaksana.RegisterDelphiFunction(@poin,'Poin',cdRegister);
    if not pelaksana.LoadData(kode) or not pelaksana.RunScript then
      raise Exception.Create('Gagal menjalankan aturan poin');
  finally sumber.Free;pelaksana.Free;penerjemah.Free end;
end;
end.
