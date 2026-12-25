unit GAMES;
{ Finds installed games and tells what they hold, keeps the settings and builds the command line. }

interface

uses Classes;

const
  MaxDimension = 8192;
  MaxPixels = MaxDimension * 4320;
  MaxFrameLimit = 1000;

type
  TBuild = (gbHD32, gbEnglish32, gbGerman32, gbHD16, gbEnglish16, gbGerman16);
  TMode = (gmSolo, gmHost, gmJoin);
  TAssetType = (atGraphics, atMovies, atSound, atMusic, atSpeech, atRules);
  TAssetTypes = set of TAssetType;
  TMarkSizes = array[TAssetType] of Integer; { 0 for a missing file }
  TGameData = record
    Original, Free: TAssetTypes; { a type in neither is missing }
    English, German: Boolean; { the languages of the texts }
  end;
  TBuildInfo = record
    FileName, Title: string;
    HD, Win32, Retail: Boolean; { Retail: the language of its files and no options }
  end;
  TSettings = record
    Folder: string;
    Build: TBuild;
    German, Fixes, SkipIntro, VSync, Internet: Boolean;
    Width, Height: Integer; { 0 is the desktop size }
    Scale, MapScale, FrameLimit: Integer;
    PlayerName, HostAddress: string;
    Sources: array[0..2] of string; { of the Install page }
  end;

const
  Builds: array[TBuild] of TBuildInfo = (
    (FileName: 'HOLIDAY32HD.EXE'; Title: '32-bit HD'; HD: True; Win32: True; Retail: False),
    (FileName: 'HOLIDAY32E.EXE'; Title: '32-bit Classic, English'; HD: False; Win32: True; Retail: True),
    (FileName: 'HOLIDAY32.EXE'; Title: '32-bit Classic, German'; HD: False; Win32: True; Retail: True),
    (FileName: 'HOLIDAYHD.EXE'; Title: '16-bit HD'; HD: True; Win32: False; Retail: False),
    (FileName: 'HOLIDAYE.EXE'; Title: '16-bit Classic, English'; HD: False; Win32: False; Retail: True),
    (FileName: 'HOLIDAY.EXE'; Title: '16-bit Classic, German'; HD: False; Win32: False; Retail: True));
  { Until 0.26.0 LAN games had a program of their own. }
  OldLanProgram = 'HOLIDAY32MP.EXE';
  AllAssets = [Low(TAssetType)..High(TAssetType)];
  { The free files of these types do not fit the original game. }
  ClassicOriginals = [atGraphics, atRules];
  { One file of each type. Both CDs have it in this size, the free assets in another. }
  MarkNames: array[TAssetType] of string = ('DATA\HAUSPOS.DAT', 'DATA\FILMNAME.DAT', 'SOUND\BREMS8B.WAV',
    'MUSIK\HOLIDAY.MID', 'DATA\SOUNNAME.DAT', 'DATA\MODATYP.DAT');
  MarkSizes: TMarkSizes = (61892, 1536, 36988, 33490, 2628, 1644);
  LowSoundBytes = 18482; { the sound mark in SOUNDLO }
  EnglishRetailBytes = 689392; { both CDs name their program HOLIDAY.EXE }
  { Every folder beside the program, films and sound in high quality. }
  SetupText = '.\'#13#10'0'#13#10'0'#13#10'H'#13#10'H'#13#10;

var
  GermanMessages: Boolean;

function Local(const English, German: string): string;
function DefaultSettings: TSettings;
procedure LoadSettings(const IniName: string; var Settings: TSettings; Folders: TStrings);
procedure SaveSettings(const IniName: string; const Settings: TSettings; Folders: TStrings);
{ Lists the folders with a game: Base, its subfolders, those of Base\play and of play beside Base, the same for Home, and
  Added with its subfolders. }
procedure FindFolders(const Base, Home: string; Added, Found: TStrings);
function HasBuild(const Folder: string; Build: TBuild): Boolean;
{ 32-bit Classic is the original game of one language and plays only the CD of that language. }
function Fits(const Data: TGameData; Build: TBuild): Boolean;
function HasOldLan(const Folder: string): Boolean;
function BuildTitle(const Folder: string; Build: TBuild): string;
function HasLanguage(const Folder: string; Build: TBuild; German: Boolean): Boolean;
{ '' if the game can start, else what is missing. PrepareFolder supplies a missing setup.dat. }
function MissingPart(const Folder: string; Build: TBuild): string;
procedure PrepareFolder(const Folder: string);
{ The types whose file has the size it has on the CDs. Bilingual: the data has a DEUTSCH folder, as all free data does. }
function OriginalTypes(const Sizes: TMarkSizes; Bilingual: Boolean): TAssetTypes;
function GameData(const Folder: string): TGameData;
{ Such as 'free assets' or 'German CD'. }
function DataTitle(const Data: TGameData): string;
{ For a mix: which types are original. }
function DataDetails(const Data: TGameData): string;
function AssetTitle(Asset: TAssetType): string;
function ParseSize(const Text: string; var Width, Height: Integer): Boolean;
function IsAddress(const Text: string): Boolean;
{ Address is the host's, or for a host its only one that guests can reach. The game lets a player from the address Guest in
  without asking. }
function Arguments(const Settings: TSettings; Build: TBuild; Mode: TMode; const Address: string; const Guest: string = ''): string;
{ Names the LAN messages the game program understands (WireHello in LANPLAY.PAS). Raises Exception. }
function LanProtocol(const FileName: string): string;
{ When a Delphi program or library was linked, as a DOS date and time. File dates tell only when it was copied. 0 for
  anything else. }
function BuildTime(Program_: TCustomMemoryStream): LongWord;
function WithSlash(const Folder: string): string;

implementation

uses Windows, SysUtils, IniFiles, FileCtrl;

const
  Section = 'Launcher';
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

function DefaultSettings: TSettings;
begin
  Finalize(Result);
  FillChar(Result, SizeOf(Result), 0);
  Result.Build := gbHD32;
  Result.German := (GetUserDefaultLangID and $3FF) = LANG_GERMAN;
  Result.Fixes := True;
  Result.VSync := True;
  Result.Scale := 2;
  Result.MapScale := 2;
end;

function Limited(Value, Low, High, Default: Integer): Integer;
begin
  if (Value < Low) or (Value > High) then Result := Default else Result := Value;
end;

function ReadBuild(Ini: TIniFile): TBuild;
const
  { The numbers that 0.26.0 and earlier saved as Version. }
  Old: array[0..5] of TBuild = (gbHD32, gbHD32, gbEnglish32, gbHD16, gbEnglish16, gbGerman16);
var
  Name: string;
begin
  Name := Ini.ReadString(Section, 'Program', '');
  for Result := Low(TBuild) to High(TBuild) do
    if CompareText(Builds[Result].FileName, Name) = 0 then Exit;
  Result := Old[Limited(Ini.ReadInteger(Section, 'Version', 0), 0, High(Old), 0)];
end;

procedure LoadSettings(const IniName: string; var Settings: TSettings; Folders: TStrings);
var
  Ini: TIniFile;
  I: Integer;
  Folder: string;
begin
  Settings := DefaultSettings;
  Ini := TIniFile.Create(IniName);
  try
    with Settings do
    begin
      Folder := Ini.ReadString(Section, 'Folder', '');
      Build := ReadBuild(Ini);
      German := Ini.ReadBool(Section, 'German', German);
      Fixes := Ini.ReadBool(Section, 'TerrainFixes', Fixes);
      SkipIntro := Ini.ReadBool(Section, 'SkipIntro', SkipIntro);
      VSync := Ini.ReadBool(Section, 'VSync', VSync);
      if not ParseSize(Ini.ReadString(Section, 'Size', ''), Width, Height) then
      begin
        Width := 0;
        Height := 0;
      end;
      Scale := Limited(Ini.ReadInteger(Section, 'Scale', Scale), 1, 2, Scale);
      MapScale := Limited(Ini.ReadInteger(Section, 'MapScale', MapScale), 1, 2, MapScale);
      FrameLimit := Limited(Ini.ReadInteger(Section, 'FrameLimit', 0), 0, MaxFrameLimit, 0);
      PlayerName := Ini.ReadString(Section, 'PlayerName', '');
      HostAddress := Ini.ReadString(Section, 'HostAddress', '');
      Internet := Ini.ReadBool(Section, 'Internet', Internet);
      for I := Low(Sources) to High(Sources) do Sources[I] := Ini.ReadString('Sources', IntToStr(I), '');
    end;
    Folders.Clear;
    for I := 0 to Ini.ReadInteger('Folders', 'Count', 0) - 1 do
    begin
      Folder := Ini.ReadString('Folders', IntToStr(I), '');
      if Folder = '' then Break;
      Folders.Add(Folder);
    end;
  finally
    Ini.Free;
  end;
end;

procedure SaveSettings(const IniName: string; const Settings: TSettings; Folders: TStrings);
var
  Ini: TIniFile;
  I: Integer;
begin
  Ini := TIniFile.Create(IniName);
  try
    with Settings do
    begin
      Ini.WriteString(Section, 'Folder', Folder);
      Ini.WriteString(Section, 'Program', Builds[Build].FileName);
      Ini.WriteBool(Section, 'German', German);
      Ini.WriteBool(Section, 'TerrainFixes', Fixes);
      Ini.WriteBool(Section, 'SkipIntro', SkipIntro);
      Ini.WriteBool(Section, 'VSync', VSync);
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
    Ini.EraseSection('Folders');
    Ini.WriteInteger('Folders', 'Count', Folders.Count);
    for I := 0 to Folders.Count - 1 do Ini.WriteString('Folders', IntToStr(I), Folders[I]);
  finally
    Ini.Free;
  end;
end;

function HasBuild(const Folder: string; Build: TBuild): Boolean;
begin
  Result := (Folder <> '') and FileExists(WithSlash(Folder) + Builds[Build].FileName);
end;

function Fits(const Data: TGameData; Build: TBuild): Boolean;
begin
  Result := not (Build in [gbEnglish32, gbGerman32]) or
    (ClassicOriginals <= Data.Original) and (Data.English = (Build = gbEnglish32));
end;

function HasOldLan(const Folder: string): Boolean;
begin
  Result := (Folder <> '') and FileExists(WithSlash(Folder) + OldLanProgram);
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

function EnglishRetail(const Folder: string): Boolean;
begin
  Result := FileBytes(WithSlash(Folder) + Builds[gbGerman16].FileName) = EnglishRetailBytes;
end;

function BuildTitle(const Folder: string; Build: TBuild): string;
begin
  Result := Builds[Build].Title;
  if (Build = gbGerman16) and EnglishRetail(Folder) then Result := Builds[gbEnglish16].Title;
end;

function ReadLayout(const Folder: string): TLayout;
var
  Lines: TStringList;
  Root: string;
begin
  Root := WithSlash(Folder);
  Result.Root := Root;
  Result.Graphics := Root;
  Result.Speech := Root;
  if not FileExists(Root + 'setup.dat') then Exit;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(Root + 'setup.dat');
    except
      on EStreamError do Exit;
    end;
    if Lines.Count < 3 then Exit;
    if ExtractFileDrive(Lines[0]) <> '' then Result.Root := WithSlash(Lines[0])
    else Result.Root := WithSlash(ExpandFileName(Root + Lines[0]));
    if Lines[1] <> '0' then Result.Speech := Result.Root;
    if Lines[2] <> '0' then Result.Graphics := Result.Root;
  finally
    Lines.Free;
  end;
end;

procedure FindFolders(const Base, Home: string; Added, Found: TStrings);
var
  I: Integer;

  procedure Check(const Folder: string);
  var
    Build: TBuild;
    HasGame: Boolean;
  begin
    if Found.IndexOf(Folder) >= 0 then Exit;
    HasGame := HasOldLan(Folder);
    for Build := Low(TBuild) to High(TBuild) do HasGame := HasGame or HasBuild(Folder, Build);
    if HasGame and (DirectoryExists(WithSlash(Folder) + 'DATA') or FileExists(WithSlash(Folder) + 'setup.dat')) then
      Found.Add(Folder);
  end;

  procedure CheckSubfolders(const Parent: string);
  var
    Search: TSearchRec;
  begin
    if FindFirst(Parent + '*', faDirectory, Search) <> 0 then Exit;
    try
      repeat
        if (Search.Attr and faDirectory <> 0) and (Search.Name[1] <> '.') then Check(Parent + Search.Name);
      until FindNext(Search) <> 0;
    finally
      SysUtils.FindClose(Search);
    end;
  end;

  procedure CheckAround(const Folder: string);
  begin
    Check(ExcludeTrailingPathDelimiter(Folder));
    CheckSubfolders(WithSlash(Folder));
    CheckSubfolders(WithSlash(Folder) + 'play\');
    { A launcher in the repository's dist finds the games in its play folder. }
    CheckSubfolders(ExtractFilePath(ExcludeTrailingPathDelimiter(Folder)) + 'play\');
  end;

begin
  Found.Clear;
  CheckAround(Base);
  if CompareText(WithSlash(Home), WithSlash(Base)) <> 0 then CheckAround(Home);
  for I := 0 to Added.Count - 1 do
  begin
    Check(Added[I]);
    CheckSubfolders(WithSlash(Added[I]));
  end;
end;

function HasLanguage(const Folder: string; Build: TBuild; German: Boolean): Boolean;
var
  Root: string;
  Layout: TLayout;
begin
  Root := WithSlash(Folder);
  if Builds[Build].Retail then
  begin
    Result := German = ((Build = gbGerman32) or (Build = gbGerman16) and not EnglishRetail(Folder));
    Exit;
  end;
  Layout := ReadLayout(Folder);
  if not German then Result := DirectoryExists(Root + 'UPGRADE') and DirectoryExists(Layout.Speech + 'SPRACHE1')
  else Result := FileExists(Layout.Root + 'DEUTSCH\START.TXT') or
    { This build reads the German CD's own files. An English installation can have German speech, but no German texts. }
    ((Build = gbHD32) and FileExists(Layout.Root + 'TEXTE\START.TXT') and
    not DirectoryExists(Root + 'UPGRADE') and DirectoryExists(Layout.Speech + 'SPRADEU1'));
end;

{ The folder of an asset type's mark file. }
function MarkRoot(const Folder: string; const Layout: TLayout; Asset: TAssetType): string;
begin
  if Asset in [atSound, atMusic] then Result := WithSlash(Folder) else Result := Layout.Root;
end;

function MissingPart(const Folder: string; Build: TBuild): string;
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
  if not FileExists(WithSlash(Folder) + 'WAVEMIX.DLL') then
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
  if (Result = '') and not Fits(GameData(Folder), Build) then
    if Build = gbGerman32 then Result := Local('files of the German CD', 'Dateien der deutschen CD')
    else Result := Local('files of the English CD', 'Dateien der englischen CD');
end;

procedure PrepareFolder(const Folder: string);
var
  Output: TFileStream;
  Text: string;
begin
  if FileExists(WithSlash(Folder) + 'setup.dat') then Exit;
  Text := SetupText;
  Output := TFileStream.Create(WithSlash(Folder) + 'setup.dat', fmCreate);
  try
    Output.WriteBuffer(Text[1], Length(Text));
  finally
    Output.Free;
  end;
end;

function OriginalTypes(const Sizes: TMarkSizes; Bilingual: Boolean): TAssetTypes;
var
  Asset: TAssetType;
  OtherEdition: Boolean;
begin
  Result := [];
  OtherEdition := not Bilingual and (Sizes[atRules] <> MarkSizes[atRules]);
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
  Result.English := DirectoryExists(WithSlash(Folder) + 'UPGRADE');
  Result.German := FileExists(Layout.Root + 'DEUTSCH\START.TXT') or
    (not Result.English and FileExists(Layout.Root + 'TEXTE\START.TXT'));
end;

function DataTitle(const Data: TGameData): string;
begin
  if Data.Original + Data.Free <> AllAssets then Result := Local('incomplete', 'unvollst'#228'ndig')
  else if Data.Original = [] then Result := Local('free assets', 'freie Daten')
  else if Data.Free <> [] then Result := Local('original and free mixed', 'Original und frei gemischt')
  else if Data.English and Data.German then Result := Local('both CDs', 'beide CDs')
  else if Data.English then Result := Local('English CD', 'englische CD')
  else Result := Local('German CD', 'deutsche CD');
end;

function AssetTitle(Asset: TAssetType): string;
begin
  case Asset of
    atGraphics: Result := Local('Graphics', 'Grafik');
    atMovies: Result := Local('Movies', 'Filme');
    atSound: Result := Local('Sound effects', 'Ger'#228'usche');
    atMusic: Result := Local('Music', 'Musik');
    atSpeech: Result := Local('News speech', 'Nachrichtensprecher');
  else
    Result := Local('Rules and texts', 'Regeln und Texte');
  end;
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
  I, Split: Integer;
begin
  Result := False;
  Clean := '';
  for I := 1 to Length(Text) do
    if Text[I] = #215 then Clean := Clean + 'X'
    else if Text[I] <> ' ' then Clean := Clean + UpCase(Text[I]);
  Split := Pos('X', Clean);
  if not Digits(Copy(Clean, 1, Split - 1), 4) or not Digits(Copy(Clean, Split + 1, MaxInt), 4) then Exit;
  Width := StrToInt(Copy(Clean, 1, Split - 1));
  Height := StrToInt(Copy(Clean, Split + 1, MaxInt));
  Result := (Width >= 640) and (Height >= 480) and (Width <= MaxDimension) and (Height <= MaxDimension) and
    (Width * Height <= MaxPixels);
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
begin
  Result := '';
  if Builds[Build].Retail then Exit;
  if Settings.German then Result := '/de' else Result := '/en';
  if Builds[Build].HD then
  begin
    if Settings.Width > 0 then Result := Result + Format(' /size=%dx%d', [Settings.Width, Settings.Height]);
    Result := Result + Format(' /scale=%d /mapscale=%d', [Settings.Scale, Settings.MapScale]);
    if Settings.Fixes then Result := Result + ' /fixes' else Result := Result + ' /original';
    if Builds[Build].Win32 then
    begin
      if Settings.VSync then Result := Result + ' /vsync' else Result := Result + ' /novsync';
      Result := Result + Format(' /fps=%d', [Settings.FrameLimit]);
    end;
  end;
  { The other player waits for a host; a guest's game never shows the intro. }
  if (Mode = gmHost) or (Settings.SkipIntro and (Mode <> gmJoin)) then Result := Result + ' /skipintro';
  case Mode of
    gmHost:
      begin
        Result := Result + ' /host';
        if Address <> '' then Result := Result + '=' + Address;
        if Guest <> '' then Result := Result + ' /guest=' + Guest;
      end;
    gmJoin:
      begin
        if not IsAddress(Address) then raise Exception.Create(Local('Invalid address: ', 'Ung'#252'ltige Adresse: ') + Address);
        Result := Result + ' /join=' + Address;
      end;
  end;
  if (Mode <> gmSolo) and (Settings.PlayerName <> '') then
    Result := Result + ' "/name=' + StringReplace(Settings.PlayerName, '"', '', [rfReplaceAll]) + '"';
end;

function LanProtocol(const FileName: string): string;
const
  Mark = 'Holiday LAN protocol ';
  Digits = 8;
var
  Stream: TFileStream;
  Data: string;
  At: Integer;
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
    raise Exception.Create(ExtractFileName(FileName) + Local(' does not belong to this launcher.', ' geh'#246'rt nicht zu diesem Launcher.'));
  Result := Copy(Data, At + Length(Mark), Digits);
end;

function BuildTime(Program_: TCustomMemoryStream): LongWord;
var
  Start: PChar;
  Size, Offset, I: Integer;
  Resources, Place: LongWord;
  Headers: PImageNtHeaders;
  Section: PImageSectionHeader;
begin
  Result := 0;
  Start := Program_.Memory;
  Size := Program_.Size;
  if Size < SizeOf(TImageDosHeader) then Exit;
  Offset := PImageDosHeader(Start)^._lfanew;
  if (Offset < 0) or (Offset > Size - SizeOf(TImageNtHeaders)) then Exit;
  Headers := PImageNtHeaders(Start + Offset);
  if Headers^.Signature <> IMAGE_NT_SIGNATURE then Exit;
  Resources := Headers^.OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_RESOURCE].VirtualAddress;
  Inc(Offset, SizeOf(Headers^.Signature) + SizeOf(TImageFileHeader) + Headers^.FileHeader.SizeOfOptionalHeader);
  for I := 1 to Headers^.FileHeader.NumberOfSections do
  begin
    if Offset > Size - SizeOf(TImageSectionHeader) then Exit;
    Section := PImageSectionHeader(Start + Offset);
    if (Resources >= Section^.VirtualAddress) and (Resources - Section^.VirtualAddress < Section^.SizeOfRawData) then
    begin
      { The time follows the directory's first four bytes. }
      Place := Section^.PointerToRawData + (Resources - Section^.VirtualAddress) + 4;
      if Place <= LongWord(Size) - SizeOf(Result) then Result := PLongWord(Start + Place)^;
      Exit;
    end;
    Inc(Offset, SizeOf(TImageSectionHeader));
  end;
end;

end.
