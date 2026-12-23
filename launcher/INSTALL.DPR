program INSTALL;
{ The launcher's installer for a command line. install.sh runs it on Linux. }
{$APPTYPE CONSOLE}

uses Windows, SysUtils, ASSETS in 'ASSETS.PAS', GAMES in 'GAMES.PAS';

type
  TConsole = class
    Shown: Integer;
    function Progress(Percent: Integer; const FileName: string): Boolean;
  end;

function TConsole.Progress(Percent: Integer; const FileName: string): Boolean;
begin
  if Percent div 10 <> Shown then
  begin
    Shown := Percent div 10;
    WriteLn(Percent, '%');
  end;
  Result := True;
end;

procedure Usage;
begin
  WriteLn('INSTALL TARGET /from=PATH [/from=PATH ...] [/programs=FOLDER] [/TYPE=original|free ...]');
  WriteLn;
  WriteLn('TARGET    a new folder for the game');
  WriteLn('/from     an original CD, its ISO image, an installed copy, or the free assets; repeat for several');
  WriteLn('/programs the folder with HOLIDAY32HD.EXE and WAVEMIX.DLL; default: this program''s');
  WriteLn('/TYPE     graphics, movies, sound, music, speech, rules or all; default: original if a /from has it');
  Halt(2);
end;

var
  Installer: TInstaller;
  Console: TConsole;
  Original: TAssetTypes;
  Asset: TAssetType;
  I, Split: Integer;
  Target, Programs, Option, Value: string;
  Known, HasOriginal: Boolean;
begin
  Installer := TInstaller.Create;
  Console := TConsole.Create;
  try
    try
      Programs := ExtractFileDir(ParamStr(0));
      for I := 1 to ParamCount do
      begin
        Option := ParamStr(I);
        Split := Pos('=', Option);
        Value := Copy(Option, Split + 1, MaxInt);
        if (Option[1] <> '/') or (Split = 0) then
        begin
          if Target <> '' then Usage;
          Target := Option;
        end
        else if LowerCase(Copy(Option, 1, Split)) = '/from=' then
          WriteLn(Value, ': ', SourceNames[Installer.Add(Value)])
        else if LowerCase(Copy(Option, 1, Split)) = '/programs=' then Programs := Value;
      end;
      if Target = '' then Usage;
      HasOriginal := (Installer.SourcePath(skGerman) <> '') or (Installer.SourcePath(skEnglish) <> '');
      if HasOriginal then Original := [Low(TAssetType)..High(TAssetType)] else Original := [];
      for I := 1 to ParamCount do
      begin
        Option := LowerCase(ParamStr(I));
        Split := Pos('=', Option);
        if (Option[1] <> '/') or (Split = 0) then Continue;
        Value := Copy(Option, Split + 1, MaxInt);
        Option := Copy(Option, 2, Split - 2);
        if (Option = 'from') or (Option = 'programs') then Continue;
        Known := False;
        for Asset := Low(TAssetType) to High(TAssetType) do
          if (Option = 'all') or (Option = AssetNames[Asset]) then
          begin
            Known := True;
            if Value = 'original' then Include(Original, Asset)
            else if Value = 'free' then Exclude(Original, Asset)
            else Usage;
          end;
        if not Known then Usage;
      end;
      Installer.Install(Programs, Target, Original, Console.Progress);
      Write('Installed in ', Target, '. Languages: ', Installer.Languages(Original), '. LAN games: ');
      if Installer.AllowsLan(Original) then WriteLn('yes') else WriteLn('no, they need the English CD or free rules');
    except
      on E: Exception do
      begin
        WriteLn(ErrOutput, E.Message);
        ExitCode := 1;
      end;
    end;
  finally
    Console.Free;
    Installer.Free;
  end;
end.
