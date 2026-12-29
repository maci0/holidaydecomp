unit GAMES;
{ Finds installed games and tells what they hold, keeps the settings and builds the command line. }

interface

uses Classes;

const
  MaxDimension = 8192;
  MaxPixels = MaxDimension * 4320;
  MaxFrameLimit = 1000;

type
  TBuild = (gbPlus, gbEnglish32, gbExpanded32, gbGerman32, gbEnglish16, gbExpanded16, gbGerman16);
  TBuilds = set of TBuild;
  { The games that were sold: German in 1996, then with six more scenarios in German and in English in 1997. edAll takes
    every language there is. }
  TEdition = (edAll, edGerman, edExpanded, edEnglish);
  TEditions = set of TEdition;
  TMode = (gmSolo, gmHost, gmJoin);
  TAssetType = (atGraphics, atMovies, atSound, atMusic, atSpeech, atRules);
  TAssetTypes = set of TAssetType;
  TMarkSizes = array[TAssetType] of Integer; { 0 for a missing file }
  TGameData = record
    Original, Free: TAssetTypes; { a type in neither is missing }
    English, German: Boolean; { the languages of the texts }
    Expanded: Boolean; { German only, with the six scenarios of 1997 }
  end;
  TBuildInfo = record
    FileName, Title: string;
    Win32, Retail: Boolean; { Retail: the language of its files and no options }
  end;
  TSettings = record
    Folder: string;
    Build: TBuild;
    German, Fixes, SkipIntro, VSync, Achievements, Internet: Boolean;
    Width, Height: Integer; { 0 is the desktop size }
    Scale, MapScale, FrameLimit: Integer;
    PlayerName, HostAddress: string;
    Sources: array[0..3] of string; { of the Install page }
  end;
  { What the window shows of an installed game. Survey reads it from the disk once. }
  TGame = record
    Folder: string;
    Builds, English, German: TBuilds; { those in the folder, and those with a language }
    Titles, Missing: array[TBuild] of string; { as BuildTitle and MissingPart return them }
    Data: TGameData;
    Protocol: string; { '' if it cannot play on the LAN }
  end;
  TGames = array of TGame;

const
  Builds: array[TBuild] of TBuildInfo = (
    (FileName: 'HOLIDAYPLUS.EXE'; Title: 'Plus'; Win32: True; Retail: False),
    (FileName: 'HOLIDAY32E.EXE'; Title: '32-bit Classic, English'; Win32: True; Retail: True),
    (FileName: 'HOLIDAY32X.EXE'; Title: '32-bit Classic, German expanded'; Win32: True; Retail: True),
    (FileName: 'HOLIDAY32.EXE'; Title: '32-bit Classic, German'; Win32: True; Retail: True),
    (FileName: 'HOLIDAYE.EXE'; Title: '16-bit Classic, English'; Win32: False; Retail: True),
    (FileName: 'HOLIDAYX.EXE'; Title: '16-bit Classic, German expanded'; Win32: False; Retail: True),
    (FileName: 'HOLIDAY.EXE'; Title: '16-bit Classic, German'; Win32: False; Retail: True));
  Classic32 = [gbEnglish32, gbExpanded32, gbGerman32];
  Classic16 = [gbEnglish16, gbExpanded16, gbGerman16];
  { Earlier names of the Plus program: for LAN games until 0.26.0, and until 0.30.0. }
  OldPrograms: array[0..1] of string = ('HOLIDAY32MP.EXE', 'HOLIDAY32HD.EXE');
  AllAssets = [Low(TAssetType)..High(TAssetType)];
  { The end of a folder's name while a game is installed into it. }
  Unfinished = '.part';
  { One file of each type. Every CD has it in this size, the free assets in another. }
  MarkNames: array[TAssetType] of string = ('DATA\HAUSPOS.DAT', 'DATA\FILMNAME.DAT', 'SOUND\BREMS8B.WAV',
    'MUSIK\HOLIDAY.MID', 'DATA\SOUNNAME.DAT', 'DATA\MODATYP.DAT');
  MarkSizes: TMarkSizes = (61892, 1536, 36988, 33490, 2628, 1644);
  LowSoundBytes = 18482; { the sound mark in SOUNDLO }
  { Every CD names its program HOLIDAY.EXE. The Japanese CD has the English game. }
  EnglishRetailBytes = 689392;
  JapaneseRetailBytes = 688624;
  ExpandedRetailBytes = 689424;
  { Every folder beside the program, films and sound in high quality. }
  SetupText = '.\'#13#10'0'#13#10'0'#13#10'H'#13#10'H'#13#10;

var
  GermanMessages: Boolean;

function Local(const English, German: string): string;
function DefaultSettings: TSettings;
procedure LoadSettings(const IniName: string; var Settings: TSettings; Folders: TStrings);
procedure SaveSettings(const IniName: string; const Settings: TSettings; Folders: TStrings; Known: TStrings = nil);
{ The settings, the added folders and the known games belong to the user, so that every copy of the launcher finds them
  in UserIni. Until 0.30.0 each copy had its own OwnIni: the newer of the two files has the settings, and the folders
  and games of both count. Either name can be ''. }
procedure Recall(const UserIni, OwnIni: string; var Settings: TSettings; Added, Known: TStrings);
{ Writes UserIni, and OwnIni if it is there or the only one. Games that another launcher has added meanwhile stay. False
  if neither file can be written. }
function Remember(const UserIni, OwnIni: string; const Settings: TSettings; Added, Known: TStrings): Boolean;
{ Lists the folders with a game: Base, its subfolders, those of Base\play and of play beside Base, the same for Home,
  Added with its subfolders, and Known. Beside a known folder that is gone it looks for its new name. }
procedure FindFolders(const Base, Home: string; Added, Known, Found: TStrings);
function Survey(const Folder: string): TGame;
{ The game to offer: the one in Folder, or else a complete one, first from beside a Folder that is gone. -1 for none. }
function BestGame(const Games: TGames; const Folder: string; Build: TBuild): Integer;
{ Build, or the first one the game has. }
function BuildOf(const Game: TGame; Build: TBuild): TBuild;
function HasBuild(const Folder: string; Build: TBuild): Boolean;
{ One of Wanted. }
function HasAnyBuild(const Folder: string; Wanted: TBuilds): Boolean;
{ A program and data, or the setup.dat that tells where the data is. }
function IsGame(const Folder: string): Boolean;
{ Complete Holiday Island data files in Folder, even before programs are unpacked beside them. }
function HasGameData(const Folder: string): Boolean;
{ 32-bit Classic is the original game of one language and plays matching-language data. }
function Fits(const Data: TGameData; Build: TBuild): Boolean;
function HasOldProgram(const Folder: string): Boolean;
function BuildTitle(const Folder: string; Build: TBuild): string;
function HasLanguage(const Folder: string; Build: TBuild; German: Boolean): Boolean;
{ '' if the game can start, else what is missing. PrepareFolder supplies a missing setup.dat. }
function MissingPart(const Folder: string; Build: TBuild): string;
procedure PrepareFolder(const Folder: string);
{ The types whose file has the size it has on the CDs. Bilingual: the data has a DEUTSCH folder, as all free data
  does. }
function OriginalTypes(const Sizes: TMarkSizes; Bilingual: Boolean): TAssetTypes;
function GameData(const Folder: string): TGameData;
{ Start is the start of TEXTE\START.TXT. }
function InGerman(const Start: string): Boolean;
function EditionTitle(Edition: TEdition): string;
{ Such as 'free assets' or 'German CD'. }
function DataTitle(const Data: TGameData): string;
{ What the player calls it, such as 'Mix, German', or 'Free version' if it speaks both languages. Its folder tells two
  of the same name apart. }
function GameName(const Game: TGame): string;
{ For a mix: which types are original. }
function DataDetails(const Data: TGameData): string;
{ A complete game with exactly these original files and free ones for the rest, in this language and with this program
  if such a game can have it, or -1. Current goes first. An Edition other than edAll decides the language. }
function FindMix(const Games: TGames; Current: Integer; Original: TAssetTypes; Build: TBuild; German: Boolean;
  AnyLanguage: Boolean = False; Edition: TEdition = edAll): Integer;
function AssetTitle(Asset: TAssetType): string;
function ParseSize(const Text: string; var Width, Height: Integer): Boolean;
function IsAddress(const Text: string): Boolean;
{ Address is the host's, or for a host its only one that guests can reach. The game lets a player from the address Guest
  in without asking. }
function Arguments(const Settings: TSettings; Build: TBuild; Mode: TMode; const Address: string;
  const Guest: string = ''): string;
{ Names the LAN messages the game program understands (WireHello in LANPLAY.PAS). Raises Exception. }
function LanProtocol(const FileName: string): string;
{ When a Delphi program or library was linked, as a DOS date and time. File dates tell only when it was copied. 0 for
  anything else. }
function BuildTime(Program_: TCustomMemoryStream): LongWord;
function WithSlash(const Folder: string): string;
function StripSlash(const Path: string): string;
function Is16BitNE(const FileName: string): Boolean;

implementation

uses Windows, SysUtils, IniFiles, FileCtrl;

const
  Section = 'Launcher';
  MaxKnown = 50;
type
  { Where setup.dat puts the files. The original installer can leave some on the CD. }
  TLayout = record
    Root, Graphics, Speech: string;
  end;

function Local(const English, German: string): string;
begin
  if GermanMessages then Result := German else Result := English;
end;

function WithSlash(const Folder: string): string;
begin
  Result := IncludeTrailingPathDelimiter(Folder);
end;

function StripSlash(const Path: string): string;
begin
  Result := Path;
  while (Length(Result) > 1) and (Result[Length(Result)] in ['\', '/']) do
  begin
    if (Length(Result) = 3) and (Result[2] = ':') then Break;
    Delete(Result, Length(Result), 1);
  end;
end;

const
  NeExecutableSignature = $454E; { 'NE' }
  PrimaryLangIdMask = $3FF;

function Is16BitNE(const FileName: string): Boolean;
var
  Stream: TFileStream;
  Header: TImageDosHeader;
  Sig: Word;
begin
  Result := False;
  if not FileExists(FileName) then Exit;
  try
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      if Stream.Size < SizeOf(Header) then Exit;
      Stream.ReadBuffer(Header, SizeOf(Header));
      if (Header.e_magic <> IMAGE_DOS_SIGNATURE) or (Header._lfanew < SizeOf(Header)) or
        (Header._lfanew > Stream.Size - 2) then Exit;
      Stream.Seek(Header._lfanew, soFromBeginning);
      Stream.ReadBuffer(Sig, SizeOf(Sig));
      Result := Sig = NeExecutableSignature;
    finally
      Stream.Free;
    end;
  except
    on Exception do;
  end;
end;

function DefaultSettings: TSettings;
begin
  Finalize(Result);
  FillChar(Result, SizeOf(Result), 0);
  Result.Build := gbPlus;
  Result.German := (GetUserDefaultLangID and PrimaryLangIdMask) = LANG_GERMAN;
  Result.Fixes := True;
  Result.VSync := True;
  Result.Achievements := True;
  Result.Scale := 2;
  Result.MapScale := 2;
end;

function Limited(Value, Low, High, Default: Integer): Integer;
begin
  if (Value < Low) or (Value > High) then Result := Default else Result := Value;
end;

function ReadBuild(Ini: TCustomIniFile): TBuild;
const
  { The numbers that 0.26.0 and earlier saved as Version. }
  Old: array[0..5] of TBuild = (gbPlus, gbPlus, gbEnglish32, gbPlus, gbEnglish16, gbGerman16);
var
  Name: string;
begin
  Name := Ini.ReadString(Section, 'Program', '');
  for Result := Low(TBuild) to High(TBuild) do
    if CompareText(Builds[Result].FileName, Name) = 0 then Exit;
  Result := Old[Limited(Ini.ReadInteger(Section, 'Version', 0), 0, High(Old), 0)];
end;

{ Adds what List lacks. }
procedure ReadList(Ini: TCustomIniFile; const Section: string; List: TStrings);
var
  I: Integer;
  Folder: string;
begin
  for I := 0 to Ini.ReadInteger(Section, 'Count', 0) - 1 do
  begin
    Folder := Ini.ReadString(Section, IntToStr(I), '');
    if Folder = '' then Break;
    if List.IndexOf(Folder) < 0 then List.Add(Folder);
  end;
end;

procedure ReadIni(const IniName: string; var Settings: TSettings; Added, Known: TStrings; Choices: Boolean);
var
  Ini: TMemIniFile;
  I: Integer;
begin
  { Reads the file once, not for every value. }
  Ini := TMemIniFile.Create(IniName);
  try
    if Choices then
      with Settings do
      begin
        Folder := Ini.ReadString(Section, 'Folder', '');
        Build := ReadBuild(Ini);
        German := Ini.ReadBool(Section, 'German', German);
        Fixes := Ini.ReadBool(Section, 'TerrainFixes', Fixes);
        SkipIntro := Ini.ReadBool(Section, 'SkipIntro', SkipIntro);
        VSync := Ini.ReadBool(Section, 'VSync', VSync);
        Achievements := Ini.ReadBool(Section, 'Achievements', Achievements);
        if not ParseSize(Ini.ReadString(Section, 'Size', ''), Width, Height) then
        begin
          Width := 0;
          Height := 0;
        end;
        Scale := Limited(Ini.ReadInteger(Section, 'Scale', Scale), 1, 2, Scale);
        MapScale := Limited(Ini.ReadInteger(Section, 'MapScale', MapScale), 1, 2, MapScale);
        FrameLimit := Limited(Ini.ReadInteger(Section, 'FrameLimit', 0), 0, MaxFrameLimit, 0);
        PlayerName := Trim(StringReplace(Ini.ReadString(Section, 'PlayerName', ''), '"', '', [rfReplaceAll]));
        HostAddress := Trim(Ini.ReadString(Section, 'HostAddress', ''));
        Internet := Ini.ReadBool(Section, 'Internet', Internet);
        for I := Low(Sources) to High(Sources) do Sources[I] := Ini.ReadString('Sources', IntToStr(I), '');
      end;
    if Added <> nil then ReadList(Ini, 'Folders', Added);
    if Known <> nil then ReadList(Ini, 'Games', Known);
    { The chosen game is known too. Until 0.30.0 only its folder was saved. }
    if (Known <> nil) and (Ini.ReadString(Section, 'Folder', '') <> '') and
      (Known.IndexOf(Ini.ReadString(Section, 'Folder', '')) < 0) then Known.Add(Ini.ReadString(Section, 'Folder', ''));
  finally
    Ini.Free;
  end;
end;

procedure LoadSettings(const IniName: string; var Settings: TSettings; Folders: TStrings);
begin
  Settings := DefaultSettings;
  Folders.Clear;
  ReadIni(IniName, Settings, Folders, nil, True);
end;

procedure SaveSettings(const IniName: string; const Settings: TSettings; Folders: TStrings; Known: TStrings);
var
  Ini: TMemIniFile;
  I, Tries: Integer;
  Lines: TStringList;
  TempName: string;
  Attr, Code: DWORD;

  procedure WriteList(const Section: string; List: TStrings);
  var
    I: Integer;
  begin
    Ini.EraseSection(Section);
    Ini.WriteInteger(Section, 'Count', List.Count);
    for I := 0 to List.Count - 1 do Ini.WriteString(Section, IntToStr(I), List[I]);
  end;

begin
  TempName := Format('%s.%u.%u.new', [IniName, GetCurrentProcessId, GetTickCount]);
  Ini := TMemIniFile.Create(IniName);
  try
    with Settings do
    begin
      Ini.WriteString(Section, 'Folder', Folder);
      Ini.WriteString(Section, 'Program', Builds[Build].FileName);
      Ini.WriteBool(Section, 'German', German);
      Ini.WriteBool(Section, 'TerrainFixes', Fixes);
      Ini.WriteBool(Section, 'SkipIntro', SkipIntro);
      Ini.WriteBool(Section, 'VSync', VSync);
      Ini.WriteBool(Section, 'Achievements', Achievements);
      if Width = 0 then Ini.WriteString(Section, 'Size', '')
      else Ini.WriteString(Section, 'Size', Format('%dx%d', [Width, Height]));
      Ini.WriteInteger(Section, 'Scale', Scale);
      Ini.WriteInteger(Section, 'MapScale', MapScale);
      Ini.WriteInteger(Section, 'FrameLimit', FrameLimit);
      Ini.WriteString(Section, 'PlayerName', PlayerName);
      Ini.WriteString(Section, 'HostAddress', HostAddress);
      Ini.WriteBool(Section, 'Internet', Internet);
      for I := Low(Sources) to High(Sources) do Ini.WriteString('Sources', IntToStr(I), Sources[I]);
    end;
    WriteList('Folders', Folders);
    if Known <> nil then WriteList('Games', Known);
    { The old file stays until the new one is complete. }
    Lines := TStringList.Create;
    try
      Ini.GetStrings(Lines);
      try
        Lines.SaveToFile(TempName);
      except
        SysUtils.DeleteFile(TempName);
        raise;
      end;
    finally
      Lines.Free;
    end;
    Attr := GetFileAttributes(PChar(IniName));
    if (Attr <> DWORD(-1)) and (Attr and FILE_ATTRIBUTE_READONLY <> 0) then
      SetFileAttributes(PChar(IniName), Attr and not FILE_ATTRIBUTE_READONLY);
    Tries := 0;
    while not MoveFileEx(PChar(TempName), PChar(IniName), MOVEFILE_REPLACE_EXISTING) do
    begin
      Code := GetLastError;
      if (Tries >= 20) or not (Code in [ERROR_ACCESS_DENIED, ERROR_SHARING_VIOLATION]) then
      begin
        SysUtils.DeleteFile(TempName);
        raise EInOutError.Create(IniName);
      end;
      Inc(Tries);
      Sleep(25);
    end;
  finally
    Ini.Free;
  end;
end;

procedure Recall(const UserIni, OwnIni: string; var Settings: TSettings; Added, Known: TStrings);
var
  Own, ReadOk: Boolean;

  function SafeRead(const IniName: string; Choices: Boolean): Boolean;
  begin
    Result := False;
    try
      ReadIni(IniName, Settings, Added, Known, Choices);
      Result := True;
    except
      on EStreamError do;
      on EInOutError do;
    end;
  end;

begin
  Settings := DefaultSettings;
  Added.Clear;
  Known.Clear;
  Own := (OwnIni <> '') and FileExists(OwnIni) and
    ((UserIni = '') or not FileExists(UserIni) or (FileAge(OwnIni) > FileAge(UserIni)));
  if Own then
  begin
    ReadOk := SafeRead(OwnIni, True);
    if (UserIni <> '') and FileExists(UserIni) then SafeRead(UserIni, not ReadOk);
  end
  else
  begin
    if (UserIni <> '') and FileExists(UserIni) then ReadOk := SafeRead(UserIni, True) else ReadOk := False;
    if (OwnIni <> '') and FileExists(OwnIni) then SafeRead(OwnIni, not ReadOk);
  end;
end;

function Remember(const UserIni, OwnIni: string; const Settings: TSettings; Added, Known: TStrings): Boolean;
var
  IgnoredSettings: TSettings;
  AllAdded, AllKnown: TStringList;
  MergeIni: string;

  function Write(const IniName: string): Boolean;
  begin
    Result := False;
    try
      SaveSettings(IniName, Settings, AllAdded, AllKnown);
      Result := True;
    except
      { The game still starts; only the choices are lost. }
      on EInOutError do;
      on EStreamError do;
    end;
  end;

begin
  Result := False;
  AllAdded := TStringList.Create;
  AllKnown := TStringList.Create;
  try
    AllAdded.Assign(Added);
    AllKnown.Assign(Known);
    if (UserIni <> '') and FileExists(UserIni) then MergeIni := UserIni
    else if (UserIni = '') and (OwnIni <> '') and FileExists(OwnIni) then MergeIni := OwnIni
    else MergeIni := '';
    if MergeIni <> '' then
    try
      ReadIni(MergeIni, IgnoredSettings, AllAdded, AllKnown, False);
    except
      on EStreamError do;
      on EInOutError do;
    end;
    while AllKnown.Count > MaxKnown do AllKnown.Delete(AllKnown.Count - 1);
    if UserIni <> '' then Result := Write(UserIni);
    if (OwnIni <> '') and (FileExists(OwnIni) or not Result) and Write(OwnIni) then Result := True;
  finally
    AllKnown.Free;
    AllAdded.Free;
  end;
end;

function HasBuild(const Folder: string; Build: TBuild): Boolean;
begin
  Result := (Folder <> '') and FileExists(WithSlash(Folder) + Builds[Build].FileName);
end;

function HasAnyBuild(const Folder: string; Wanted: TBuilds): Boolean;
var
  Build: TBuild;
begin
  Result := True;
  for Build := Low(TBuild) to High(TBuild) do
    if (Build in Wanted) and HasBuild(Folder, Build) then Exit;
  Result := False;
end;

function Fits(const Data: TGameData; Build: TBuild): Boolean;
begin
  if Build = gbEnglish32 then Result := Data.English
  else if Build = gbExpanded32 then Result := Data.Expanded
  else if Build = gbGerman32 then Result := Data.German and not Data.English
  else Result := True;
end;

function HasOldProgram(const Folder: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := Low(OldPrograms) to High(OldPrograms) do
    Result := Result or (Folder <> '') and FileExists(WithSlash(Folder) + OldPrograms[I]);
end;

function FileBytes(const FileName: string): Integer;
var
  Search: TSearchRec;
begin
  Result := 0;
  if FindFirst(FileName, faAnyFile, Search) <> 0 then Exit;
  if Search.Attr and faDirectory = 0 then Result := Search.Size;
  SysUtils.FindClose(Search);
end;

{ The game that a CD's HOLIDAY.EXE is. }
function RetailBuild(const Folder: string): TBuild;
begin
  case FileBytes(WithSlash(Folder) + Builds[gbGerman16].FileName) of
    EnglishRetailBytes, JapaneseRetailBytes: Result := gbEnglish16;
    ExpandedRetailBytes: Result := gbExpanded16;
  else
    Result := gbGerman16;
  end;
end;

function InGerman(const Start: string): Boolean;
begin
  Result := Pos('Ein Spiel', Copy(Start, 1, 64)) > 0;
end;

{ The language of the folder that the CDs keep their texts in. }
function GermanTexts(const Root: string): Boolean;
var
  Stream: TFileStream;
  Start: string;
begin
  Result := False;
  if FileBytes(Root + 'TEXTE\START.TXT') = 0 then Exit;
  try
    Stream := TFileStream.Create(Root + 'TEXTE\START.TXT', fmOpenRead or fmShareDenyNone);
    try
      SetLength(Start, 64);
      SetLength(Start, Stream.Read(Start[1], Length(Start)));
      Result := InGerman(Start);
    finally
      Stream.Free;
    end;
  except
    on EStreamError do;
  end;
end;

function BuildTitle(const Folder: string; Build: TBuild): string;
begin
  Result := Builds[Build].Title;
  if Build = gbGerman16 then Result := Builds[RetailBuild(Folder)].Title;
end;

function ReadLayout(const Folder: string): TLayout;
var
  Lines: TStringList;
  Root, Line0: string;
begin
  Root := WithSlash(Folder);
  Result.Root := Root;
  Result.Graphics := Root;
  Result.Speech := Root;
  if FileBytes(Root + 'setup.dat') = 0 then Exit;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(Root + 'setup.dat');
    except
      on EStreamError do Exit;
    end;
    if Lines.Count < 3 then Exit;
    Line0 := Trim(Lines[0]);
    if Line0 <> '' then
    begin
      if ExtractFileDrive(Line0) <> '' then Result.Root := WithSlash(Line0)
      else if Line0[1] = '\' then Result.Root := WithSlash(ExtractFileDrive(ExpandFileName(Root)) + Line0)
      else Result.Root := WithSlash(ExpandFileName(Root + Line0));
    end;
    if Trim(Lines[1]) <> '0' then Result.Speech := Result.Root;
    if Trim(Lines[2]) <> '0' then Result.Graphics := Result.Root;
  finally
    Lines.Free;
  end;
end;

function IsGame(const Folder: string): Boolean;
var
  Build: TBuild;
begin
  Result := HasOldProgram(Folder);
  for Build := Low(TBuild) to High(TBuild) do Result := Result or HasBuild(Folder, Build);
  Result := Result and (DirectoryExists(WithSlash(Folder) + 'DATA') or FileExists(WithSlash(Folder) + 'setup.dat'));
end;

function HasGameData(const Folder: string): Boolean;
var
  Clean, Root: string;
begin
  Result := False;
  Clean := StripSlash(Folder);
  if (Clean = '') or (CompareText(ExtractFileExt(Clean), Unfinished) = 0) then Exit;
  Root := WithSlash(Folder);
  Result := (FileBytes(Root + 'DATA\MODATYP.DAT') > 0) and (FileBytes(Root + 'GRAFIK\FONT.BMP') > 0) and
    (FileBytes(Root + 'TEXTE\START.TXT') > 0) and DirectoryExists(Root + 'SZENARIO') and
    DirectoryExists(Root + 'MUSIK') and DirectoryExists(Root + 'MAPS') and
    (DirectoryExists(Root + 'FILMHI') or DirectoryExists(Root + 'FILMLO')) and
    (DirectoryExists(Root + 'SOUND') or DirectoryExists(Root + 'SOUNDLO'));
end;

procedure FindFolders(const Base, Home: string; Added, Known, Found: TStrings);
var
  I: Integer;

  procedure Check(const Folder: string);
  var
    Clean: string;
  begin
    Clean := StripSlash(Folder);
    if Clean = '' then Exit;
    if (Found.IndexOf(Clean) < 0) and (CompareText(ExtractFileExt(Clean), Unfinished) <> 0) and IsGame(Clean) then
      Found.Add(Clean);
  end;

  procedure CheckSubfolders(const Parent: string);
  var
    Search: TSearchRec;
    Dir: string;
  begin
    if Parent = '' then Exit;
    Dir := WithSlash(Parent);
    if FindFirst(Dir + '*', faDirectory, Search) <> 0 then Exit;
    try
      repeat
        if (Search.Attr and faDirectory <> 0) and (Search.Name[1] <> '.') then Check(Dir + Search.Name);
      until FindNext(Search) <> 0;
    finally
      SysUtils.FindClose(Search);
    end;
  end;

  procedure CheckAround(const Folder: string);
  var
    Clean, ParentDir: string;
  begin
    Clean := StripSlash(Folder);
    if Clean = '' then Exit;
    Check(Clean);
    CheckSubfolders(WithSlash(Clean));
    CheckSubfolders(WithSlash(Clean) + 'play\');
    { A launcher in the repository's dist finds the games in its play folder. }
    ParentDir := ExtractFilePath(Clean);
    if ParentDir <> '' then CheckSubfolders(WithSlash(ParentDir) + 'play\');
  end;

begin
  Found.Clear;
  CheckAround(Base);
  if (Home <> '') and (CompareText(WithSlash(Home), WithSlash(Base)) <> 0) then CheckAround(Home);
  for I := 0 to Added.Count - 1 do
    if Added[I] <> '' then
    begin
      Check(Added[I]);
      CheckSubfolders(WithSlash(Added[I]));
    end;
  for I := 0 to Known.Count - 1 do
    if Known[I] <> '' then
    begin
      if DirectoryExists(Known[I]) then Check(Known[I])
      else CheckSubfolders(ExtractFilePath(StripSlash(Known[I])));
    end;
end;

function MissingPartWithData(const Folder: string; Build: TBuild; const Data: TGameData): string; forward;

function Survey(const Folder: string): TGame;
var
  Build: TBuild;
begin
  Result.Folder := Folder;
  Result.Builds := [];
  Result.English := [];
  Result.German := [];
  Result.Protocol := '';
  Result.Data := GameData(Folder);
  for Build := Low(TBuild) to High(TBuild) do
  begin
    Result.Titles[Build] := '';
    Result.Missing[Build] := Builds[Build].FileName;
    if not HasBuild(Folder, Build) then Continue;
    Include(Result.Builds, Build);
    Result.Titles[Build] := BuildTitle(Folder, Build);
    Result.Missing[Build] := MissingPartWithData(Folder, Build, Result.Data);
    if Fits(Result.Data, Build) then
    begin
      if HasLanguage(Folder, Build, False) then Include(Result.English, Build);
      if HasLanguage(Folder, Build, True) then Include(Result.German, Build);
    end;
  end;
  if (Result.Missing[gbPlus] = '') and (gbPlus in Result.English + Result.German) then
  try
    Result.Protocol := LanProtocol(WithSlash(Folder) + Builds[gbPlus].FileName);
  except
    { Another program with this name still plays alone. }
    on Exception do;
  end;
end;

function BuildOf(const Game: TGame; Build: TBuild): TBuild;
begin
  Result := Build;
  if (Result in Game.Builds) and (Game.Missing[Result] = '') then Exit;
  for Result := Low(TBuild) to High(TBuild) do
    if (Result in Game.Builds) and (Game.Missing[Result] = '') then Exit;
  Result := Build;
  if Result in Game.Builds then Exit;
  for Result := Low(TBuild) to High(TBuild) do
    if Result in Game.Builds then Exit;
  Result := gbPlus;
end;

function BestGame(const Games: TGames; const Folder: string; Build: TBuild): Integer;
var
  Near: Boolean;
begin
  for Result := 0 to High(Games) do
    if AnsiCompareText(Games[Result].Folder, Folder) = 0 then Exit;
  for Near := True downto False do
    for Result := 0 to High(Games) do
      if (Games[Result].Missing[BuildOf(Games[Result], Build)] = '') and
        (not Near or (AnsiCompareText(ExtractFilePath(Games[Result].Folder), ExtractFilePath(Folder)) = 0)) then Exit;
  if Games = nil then Result := -1 else Result := 0;
end;

function HasLanguage(const Folder: string; Build: TBuild; German: Boolean): Boolean;
var
  Root: string;
  Layout: TLayout;
begin
  Root := WithSlash(Folder);
  if Builds[Build].Retail then
  begin
    if Build = gbGerman16 then Result := German = (RetailBuild(Folder) <> gbEnglish16)
    else Result := German = not (Build in [gbEnglish32, gbEnglish16]);
    Exit;
  end;
  Layout := ReadLayout(Folder);
  if not German then
    Result := DirectoryExists(Layout.Root + 'UPGRADE') and DirectoryExists(Layout.Speech + 'SPRACHE1') and
      not GermanTexts(Layout.Root)
  else Result := FileExists(Layout.Root + 'DEUTSCH\START.TXT') or
    { The HD game reads the German CDs' own files. An English installation can have German speech, but no German
      texts. }
    (FileExists(Layout.Root + 'TEXTE\START.TXT') and
    (not DirectoryExists(Layout.Root + 'UPGRADE') or GermanTexts(Layout.Root)) and
    DirectoryExists(Layout.Speech + 'SPRADEU1'));
end;

{ The folder of an asset type's mark file. }
function MarkRoot(const Folder: string; const Layout: TLayout; Asset: TAssetType): string;
begin
  if Asset in [atSound, atMusic] then Result := WithSlash(Folder) else Result := Layout.Root;
end;

function MissingPartWithData(const Folder: string; Build: TBuild; const Data: TGameData): string;
var
  Layout: TLayout;
  Asset: TAssetType;

  procedure Need(const Root, Name: string);
  begin
    if (Result = '') and not DirectoryExists(Root + Name) and (FileBytes(Root + Name) = 0) then
      if CompareText(Root, WithSlash(Folder)) = 0 then Result := Name else Result := Root + Name;
  end;

begin
  Result := '';
  if not HasBuild(Folder, Build) then
  begin
    Result := Builds[Build].FileName;
    Exit;
  end;
  if not FileExists(WithSlash(Folder) + 'WAVEMIX.DLL') or
    (Builds[Build].Win32 and Is16BitNE(WithSlash(Folder) + 'WAVEMIX.DLL')) then
  begin
    Result := 'WAVEMIX.DLL';
    Exit;
  end;
  Layout := ReadLayout(Folder);
  Need(Layout.Root, 'DATA');
  Need(Layout.Root, 'TEXTE');
  Need(Layout.Root, 'SZENARIO');
  if not DirectoryExists(Layout.Root + 'FILMLO') then Need(Layout.Root, 'FILMHI');
  Need(Layout.Graphics, 'GRAFIK');
  Need(WithSlash(Folder), 'MAPS');
  Need(WithSlash(Folder), 'MUSIK');
  if not DirectoryExists(WithSlash(Folder) + 'SOUNDLO') then Need(WithSlash(Folder), 'SOUND');
  { A copy that stopped halfway has the folders, but not every file. }
  for Asset := Low(TAssetType) to High(TAssetType) do
    if (Asset <> atSound) or (FileBytes(WithSlash(Folder) + 'SOUNDLO\BREMS8B.WAV') = 0) then
      Need(MarkRoot(Folder, Layout, Asset), MarkNames[Asset]);
  Need(Layout.Graphics, 'GRAFIK\FONT.BMP');
  if (Result = '') and not Fits(Data, Build) then
    if Build = gbGerman32 then Result := Local('German game files', 'deutsche Spieldateien')
    else if Build = gbExpanded32 then
      Result := Local('German expanded game files', 'Spieldateien der Erweiterten Version')
    else Result := Local('English game files', 'englische Spieldateien');
end;

function MissingPart(const Folder: string; Build: TBuild): string;
begin
  Result := MissingPartWithData(Folder, Build, GameData(Folder));
end;

procedure PrepareFolder(const Folder: string);
var
  Output: TFileStream;
  Text, Path: string;
begin
  Path := WithSlash(Folder) + 'setup.dat';
  if FileBytes(Path) > 0 then Exit;
  Text := SetupText;
  Output := TFileStream.Create(Path, fmCreate);
  try
    try
      Output.WriteBuffer(Text[1], Length(Text));
    finally
      Output.Free;
    end;
  except
    SysUtils.DeleteFile(Path);
    raise;
  end;
end;

function OriginalTypes(const Sizes: TMarkSizes; Bilingual: Boolean): TAssetTypes;
var
  Asset: TAssetType;
  OtherEdition: Boolean;
begin
  Result := [];
  OtherEdition := not Bilingual and (Sizes[atRules] > 0) and (Sizes[atRules] <> MarkSizes[atRules]);
  for Asset := Low(TAssetType) to High(TAssetType) do
    if (Sizes[Asset] > 0) and (OtherEdition or (Sizes[Asset] = MarkSizes[Asset])) then Include(Result, Asset);
end;

function GameData(const Folder: string): TGameData;
var
  Sizes: TMarkSizes;
  Asset: TAssetType;
  Layout: TLayout;
begin
  Layout := ReadLayout(Folder);
  for Asset := Low(TAssetType) to High(TAssetType) do
    Sizes[Asset] := FileBytes(MarkRoot(Folder, Layout, Asset) + MarkNames[Asset]);
  if Sizes[atSound] = 0 then
  begin
    Sizes[atSound] := FileBytes(WithSlash(Folder) + 'SOUNDLO\BREMS8B.WAV');
    if Sizes[atSound] = LowSoundBytes then Sizes[atSound] := MarkSizes[atSound];
  end;
  Result.Original := OriginalTypes(Sizes, FileExists(Layout.Root + 'DEUTSCH\START.TXT'));
  Result.Free := [];
  for Asset := Low(TAssetType) to High(TAssetType) do
    if (Sizes[Asset] > 0) and not (Asset in Result.Original) then Include(Result.Free, Asset);
  Result.Expanded := DirectoryExists(Layout.Root + 'UPGRADE') and GermanTexts(Layout.Root);
  Result.English := DirectoryExists(Layout.Root + 'UPGRADE') and not Result.Expanded;
  Result.German := FileExists(Layout.Root + 'DEUTSCH\START.TXT') or
    (not Result.English and FileExists(Layout.Root + 'TEXTE\START.TXT'));
end;

function EditionTitle(Edition: TEdition): string;
begin
  case Edition of
    edGerman: Result := Local('German, 1996', 'Deutsch, 1996');
    edExpanded: Result := Local('German expanded, 1997', 'Deutsch erweitert, 1997');
    edEnglish: Result := Local('English, 1997', 'Englisch, 1997');
  else
    Result := Local('Both languages', 'Beide Sprachen');
  end;
end;

function DataTitle(const Data: TGameData): string;
begin
  if Data.Original + Data.Free <> AllAssets then Result := Local('incomplete', 'unvollst'#228'ndig')
  else if Data.Original = [] then Result := Local('free assets', 'freie Daten')
  else if Data.Free <> [] then Result := Local('original and free mixed', 'Original und frei gemischt')
  else if Data.English and Data.German then Result := Local('both CDs', 'beide CDs')
  else if Data.English then Result := Local('English CD', 'englische CD')
  else if Data.Expanded then Result := Local('German expanded CD', 'deutsche CD, Erweiterte Version')
  else Result := Local('German CD', 'deutsche CD');
end;

function GameName(const Game: TGame): string;
var
  English, German: Boolean;
begin
  with Game.Data do
    if Original + Free <> AllAssets then Result := Local('Incomplete', 'Unvollst'#228'ndig')
    else if Original = [] then Result := Local('Free version', 'Freie Fassung')
    else if Free = [] then Result := 'Original'
    else Result := Local('Mix', 'Mischung');
  English := Game.English <> [];
  German := Game.German <> [];
  { With both the page tells which one the game uses. }
  if English and German then Exit;
  if English then Result := Result + Local(', English', ', englisch')
  else if German and Game.Data.Expanded then Result := Result + Local(', German expanded', ', deutsch erweitert')
  else if German then Result := Result + Local(', German', ', deutsch');
end;

function AssetTitle(Asset: TAssetType): string;
begin
  case Asset of
    atGraphics: Result := Local('Graphics', 'Grafik');
    atMovies: Result := Local('Movies', 'Filme');
    atSound: Result := Local('Sound effects', 'Ger'#228'usche');
    atMusic: Result := Local('Music', 'Musik');
    atSpeech: Result := Local('News speech', 'Nachrichten');
  else
    Result := Local('Rules and texts', 'Regeln und Texte');
  end;
end;

function FindMix(const Games: TGames; Current: Integer; Original: TAssetTypes; Build: TBuild; German: Boolean;
  AnyLanguage: Boolean; Edition: TEdition): Integer;

  function IsEdition(const Data: TGameData): Boolean;
  begin
    case Edition of
      edGerman: Result := Data.German and not Data.English and not Data.Expanded;
      edExpanded: Result := Data.Expanded;
      edEnglish: Result := Data.English and not Data.German;
    else
      Result := True;
    end;
  end;

  function Has(const Game: TGame): Boolean;
  var
    Needed: TBuild;
  begin
    Needed := Build;
    if not Builds[Build].Win32 or not Fits(Game.Data, Build) then Needed := gbPlus;
    Result :=
      IsEdition(Game.Data) and (Game.Data.Original = Original) and (Game.Data.Free = AllAssets - Original) and
        (Needed in Game.Builds) and
      (Game.Missing[Needed] = '') and ((German or AnyLanguage) and (Needed in Game.German) or
      (not German or AnyLanguage) and (Needed in Game.English));
  end;

begin
  if Edition <> edAll then AnyLanguage := True;
  Result := Current;
  if (Current >= 0) and Has(Games[Current]) then Exit;
  for Result := 0 to High(Games) do
    if Has(Games[Result]) then Exit;
  Result := -1;
end;

function DataDetails(const Data: TGameData): string;
var
  Asset: TAssetType;
begin
  Result := '';
  if (Data.Original = []) or (Data.Free = []) then Exit;
  for Asset := Low(TAssetType) to High(TAssetType) do
    if Asset in Data.Original then
    begin
      if Result <> '' then Result := Result + ', ';
      Result := Result + AssetTitle(Asset);
    end;
  Result := 'Original: ' + Result;
end;

function Digits(const Text: string; MaxLength: Integer): Boolean;
var
  I: Integer;
begin
  Result := (Text <> '') and (Length(Text) <= MaxLength);
  for I := 1 to Length(Text) do
    if not (Text[I] in ['0'..'9']) then Result := False;
end;

function ParseSize(const Text: string; var Width, Height: Integer): Boolean;
var
  Clean: string;
  I, Split, W, H: Integer;
begin
  Result := False;
  Clean := '';
  for I := 1 to Length(Text) do
    if Text[I] = #215 then Clean := Clean + 'X'
    else if Text[I] <> ' ' then Clean := Clean + UpCase(Text[I]);
  Split := Pos('X', Clean);
  if not Digits(Copy(Clean, 1, Split - 1), 4) or not Digits(Copy(Clean, Split + 1, MaxInt), 4) then Exit;
  W := StrToInt(Copy(Clean, 1, Split - 1));
  H := StrToInt(Copy(Clean, Split + 1, MaxInt));
  Result := (W >= 640) and (H >= 480) and (W <= MaxDimension) and (H <= MaxDimension) and (W * H <= MaxPixels);
  if Result then
  begin
    Width := W;
    Height := H;
  end;
end;

function IsAddress(const Text: string): Boolean;
var
  Rest, Part: string;
  I, Dot: Integer;
begin
  Result := False;
  Rest := Text + '.';
  for I := 1 to 4 do
  begin
    Dot := Pos('.', Rest);
    Part := Copy(Rest, 1, Dot - 1);
    if not Digits(Part, 3) or (StrToInt(Part) > 255) or ((Length(Part) > 1) and (Part[1] = '0')) then Exit;
    Delete(Rest, 1, Dot);
  end;
  Result := Rest = '';
end;

function Arguments(const Settings: TSettings; Build: TBuild; Mode: TMode; const Address, Guest: string): string;
var
  CleanName: string;
begin
  Result := '';
  if Builds[Build].Retail then Exit;
  if Settings.German then Result := '/de' else Result := '/en';
  if Settings.Width > 0 then Result := Result + Format(' /size=%dx%d', [Settings.Width, Settings.Height]);
  Result := Result + Format(' /scale=%d /mapscale=%d', [Settings.Scale, Settings.MapScale]);
  if Settings.Fixes then Result := Result + ' /fixes' else Result := Result + ' /original';
  if Settings.VSync then Result := Result + ' /vsync' else Result := Result + ' /novsync';
  if Settings.Achievements then Result := Result + ' /achievements' else Result := Result + ' /noachievements';
  Result := Result + Format(' /fps=%d', [Settings.FrameLimit]);
  { The other player waits for a host; a guest's game never shows the intro. }
  if (Mode = gmHost) or (Settings.SkipIntro and (Mode <> gmJoin)) then Result := Result + ' /skipintro';
  case Mode of
    gmHost:
      begin
        Result := Result + ' /host';
        if Address <> '' then
        begin
          if not IsAddress(Address) then
            raise Exception.Create(Local('Invalid address: ', 'Ung'#252'ltige Adresse: ') + Address);
          Result := Result + '=' + Address;
        end;
        if Guest <> '' then
        begin
          if not IsAddress(Guest) then
            raise Exception.Create(Local('Invalid address: ', 'Ung'#252'ltige Adresse: ') + Guest);
          Result := Result + ' /guest=' + Guest;
        end;
      end;
    gmJoin:
      begin
        if not IsAddress(Address) then raise Exception.Create(Local('Invalid address: ',
          'Ung'#252'ltige Adresse: ') + Address);
        Result := Result + ' /join=' + Address;
      end;
  end;
  if Mode <> gmSolo then
  begin
    CleanName := Trim(StringReplace(Settings.PlayerName, '"', '', [rfReplaceAll]));
    if CleanName <> '' then Result := Result + ' "/name=' + CleanName + '"';
  end;
end;

function LanProtocol(const FileName: string): string;
const
  Mark = 'Holiday LAN protocol ';
  Digits = 8;
var
  Stream: TFileStream;
  Data: string;
  At, I: Integer;
begin
  Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Data, Stream.Size);
    if Data <> '' then Stream.ReadBuffer(Data[1], Length(Data));
  finally
    Stream.Free;
  end;
  At := Pos(Mark, Data);
  if At = 0 then
    raise Exception.Create(ExtractFileName(FileName) + Local(' does not belong to this launcher.',
      ' geh'#246'rt nicht zu diesem Launcher.'));
  Result := Copy(Data, At + Length(Mark), Digits);
  if Length(Result) <> Digits then
    raise Exception.Create(ExtractFileName(FileName) + Local(' does not belong to this launcher.',
      ' geh'#246'rt nicht zu diesem Launcher.'));
  for I := 1 to Digits do
    if not (Result[I] in ['0'..'9', 'A'..'Z', 'a'..'z', '-', '_']) then
      raise Exception.Create(ExtractFileName(FileName) + Local(' does not belong to this launcher.',
        ' geh'#246'rt nicht zu diesem Launcher.'));
end;

function BuildTime(Program_: TCustomMemoryStream): LongWord;
const
  IMAGE_NT_OPTIONAL_HDR32_MAGIC = $010B;
var
  Start: PChar;
  Size, Offset, I: Integer;
  Resources: LongWord;
  Place: Int64;
  Headers: PImageNtHeaders;
  Section: PImageSectionHeader;
begin
  Result := 0;
  Start := Program_.Memory;
  Size := Program_.Size;
  if Size < SizeOf(TImageDosHeader) then Exit;
  if PImageDosHeader(Start)^.e_magic <> IMAGE_DOS_SIGNATURE then Exit;
  Offset := PImageDosHeader(Start)^._lfanew;
  if (Offset < 0) or (Offset > Size - SizeOf(TImageNtHeaders)) then Exit;
  Headers := PImageNtHeaders(Start + Offset);
  if Headers^.Signature <> IMAGE_NT_SIGNATURE then Exit;
  if (Headers^.FileHeader.SizeOfOptionalHeader < 112) or
    (Headers^.OptionalHeader.Magic <> IMAGE_NT_OPTIONAL_HDR32_MAGIC) or
    (Headers^.OptionalHeader.NumberOfRvaAndSizes <= IMAGE_DIRECTORY_ENTRY_RESOURCE) then Exit;
  Resources := Headers^.OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_RESOURCE].VirtualAddress;
  if Resources = 0 then Exit;
  Inc(Offset, SizeOf(Headers^.Signature) + SizeOf(TImageFileHeader) + Headers^.FileHeader.SizeOfOptionalHeader);
  for I := 1 to Headers^.FileHeader.NumberOfSections do
  begin
    if (Offset < 0) or (Offset > Size - SizeOf(TImageSectionHeader)) then Exit;
    Section := PImageSectionHeader(Start + Offset);
    if (Resources >= Section^.VirtualAddress) and (Section^.SizeOfRawData >= 8) and
      (Resources - Section^.VirtualAddress <= Section^.SizeOfRawData - 8) then
    begin
      { The time follows the directory's first four bytes. }
      Place := Int64(Section^.PointerToRawData) + Int64(Resources - Section^.VirtualAddress) + 4;
      if (Place >= 0) and (Place <= Int64(Size) - SizeOf(Result)) then Result := PLongWord(Start + Place)^;
      Exit;
    end;
    Inc(Offset, SizeOf(TImageSectionHeader));
  end;
end;

end.
