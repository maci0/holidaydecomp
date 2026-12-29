program INSTALL;
{ The launcher's installer for a command line. install.sh runs it on Linux. }
{$APPTYPE CONSOLE}

uses Windows, SysUtils, Classes, ASSETS in 'ASSETS.PAS', GAMES in 'GAMES.PAS';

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
  WriteLn('INSTALL TARGET /from=PATH [/from=PATH ...] [/programs=FOLDER] [/edition=NAME] [/TYPE=original|free ...]');
  WriteLn;
  WriteLn('TARGET    a new folder for the game');
  WriteLn('/from     an original CD, its ISO image, an installed copy, or the free assets; repeat for several');
  WriteLn('/programs the folder with HOLIDAYPLUS.EXE, WAVEMIX.DLL and the programs of 32-bit Classic: HOLIDAY32E.EXE,');
  WriteLn('          HOLIDAY32X.EXE and HOLIDAY32.EXE; default: this program''s');
  WriteLn('/edition  the CD to use of several: german (1996), expanded (German, 1997), english, ' +
    'or all for both languages;');
  WriteLn('          default: all');
  WriteLn('/TYPE     graphics, movies, sound, music, speech, rules or all; default: original if a /from has it');
  Halt(2);
end;

var
  Installer: TInstaller;
  Console: TConsole;
  Original: TAssetTypes;
  Asset: TAssetType;
  I, Split: Integer;
  Target, Programs, Option, LowerOpt, Value: string;
  Sources: TStringList;
  Edition: TEdition;
  Known: Boolean;
begin
  Installer := TInstaller.Create;
  Console := TConsole.Create;
  Sources := TStringList.Create;
  try
    try
      Programs := ExtractFileDir(ParamStr(0));
      for I := 1 to ParamCount do
      begin
        Option := ParamStr(I);
        LowerOpt := LowerCase(Option);
        if (LowerOpt = '/?') or (LowerOpt = '/help') or (LowerOpt = '-h') or (LowerOpt = '--help') then Usage;
        Split := Pos('=', Option);
        Value := Copy(Option, Split + 1, MaxInt);
        if (Option = '') or (Option[1] <> '/') or (Split = 0) then
        begin
          if (Option = '') or (Option[1] = '/') or (Target <> '') then Usage;
          Target := Option;
        end
        else if LowerCase(Copy(Option, 1, Split)) = '/from=' then
        begin
          if Trim(Value) = '' then Usage;
          Sources.Add(Value);
        end
        else if LowerCase(Copy(Option, 1, Split)) = '/programs=' then
        begin
          if Trim(Value) = '' then Usage;
          Programs := Value;
        end
        else if LowerCase(Copy(Option, 1, Split)) = '/edition=' then
        begin
          Known := False;
          for Edition := Low(TEdition) to High(TEdition) do
            if LowerCase(Value) = EditionNames[Edition] then
            begin
              Known := True;
              Installer.Edition := Edition;
            end;
          if not Known then Usage;
        end
        else
        begin
          LowerOpt := LowerCase(Copy(Option, 2, Split - 2));
          Known := LowerOpt = 'all';
          for Asset := Low(TAssetType) to High(TAssetType) do
            if LowerOpt = AssetNames[Asset] then Known := True;
          if not Known or ((LowerCase(Value) <> 'original') and (LowerCase(Value) <> 'free')) then Usage;
        end;
      end;
      if (Target = '') or (Sources.Count = 0) then Usage;
      for I := 0 to Sources.Count - 1 do
        WriteLn(Sources[I], ': ', SourceNames[Installer.Add(Sources[I])]);
      if (Installer.Edition <> edAll) and not Installer.HasOriginal then
        raise Exception.Create('No /from has the CD of /edition=' + EditionNames[Installer.Edition] + '.');
      if Installer.HasOriginal then Original := [Low(TAssetType)..High(TAssetType)] else Original := [];
      for I := 1 to ParamCount do
      begin
        Option := LowerCase(ParamStr(I));
        Split := Pos('=', Option);
        if (Option = '') or (Option[1] <> '/') or (Split = 0) then Continue;
        Value := Copy(Option, Split + 1, MaxInt);
        Option := Copy(Option, 2, Split - 2);
        if (Option = 'from') or (Option = 'programs') or (Option = 'edition') then Continue;
        for Asset := Low(TAssetType) to High(TAssetType) do
          if (Option = 'all') or (Option = AssetNames[Asset]) then
          begin
            if Value = 'original' then Include(Original, Asset)
            else Exclude(Original, Asset);
          end;
      end;
      Installer.Install(Programs, Target, Original, Console.Progress);
      WriteLn('Installed in ', Target, '. Languages: ', Installer.Languages(Original), '.');
    except
      on E: Exception do
      begin
        WriteLn(ErrOutput, E.Message);
        ExitCode := 1;
      end;
    end;
  finally
    Sources.Free;
    Console.Free;
    Installer.Free;
  end;
end.
