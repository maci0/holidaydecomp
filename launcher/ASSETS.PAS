unit ASSETS;
{ Installs a game from the original CDs, their ISO images, installed copies and the free assets, chosen by asset type.

  All sources use the same file names, so an install takes each file from the first of its sources that has it. Two groups
  of files must stay together: graphics with the tables of their positions, and scenarios with every text. }

interface

uses Windows, SysUtils, Classes;

type
  TAssetType = (atGraphics, atMovies, atSound, atMusic, atSpeech, atRules);
  TAssetTypes = set of TAssetType;
  TSourceKind = (skGerman, skEnglish, skFree);
  { Reads a folder or an ISO 9660 image. }
  TAssetSource = class
  private
    FPath: string;
    FKind: TSourceKind;
    FFiles: TStringList; { upper case names, with the size and first sector }
    FImage: TFileStream;
    FSectorSize, FDataOffset: Integer;
    procedure ListFolder(const Folder: string);
    procedure ListImage(Sector, Size: LongWord; const Folder: string; Depth: Integer);
    procedure OpenImage;
    procedure ReadSector(Sector: LongWord; var Buffer);
    function Index(const Name: string): Integer;
  public
    { Raises Exception if Path has no game files. }
    constructor Create(const Path: string);
    destructor Destroy; override;
    function Has(const Name: string): Boolean;
    function Read(const Name: string): string;
    procedure Copy(const Name, Target: string);
    function Size(const Name: string): Integer;
    property Path: string read FPath;
    property Kind: TSourceKind read FKind;
  end;
  { False stops the installation. }
  TInstallProgress = function(Percent: Integer; const FileName: string): Boolean of object;
  TInstaller = class
  private
    FSources: array[TSourceKind] of TAssetSource;
    FPlan: TStringList; { target=source name; the object is the source }
    procedure Plan(Original: TAssetTypes);
    function GermanTable(const Name: string): string;
  public
    destructor Destroy; override;
    { Replaces the source of the same kind. }
    function Add(const Path: string): TSourceKind;
    procedure Remove(Kind: TSourceKind);
    function SourcePath(Kind: TSourceKind): string;
    { Original lists the types to take from the CDs. Programs has HOLIDAY32*.EXE and WAVEMIX.DLL. Target must not
      exist; a failed or stopped installation leaves nothing behind. }
    procedure Install(const Programs, Target: string; Original: TAssetTypes; Progress: TInstallProgress);
    { '' if Install can start with these choices, else why not. }
    function Problem(const Programs: string; Original: TAssetTypes): string;
    { What the finished game can do. }
    function Languages(Original: TAssetTypes): string;
    function AllowsLan(Original: TAssetTypes): Boolean;
  end;

const
  AssetNames: array[TAssetType] of string = ('graphics', 'movies', 'sound', 'music', 'speech', 'rules');
  SourceNames: array[TSourceKind] of string = ('original German', 'original English', 'free');

implementation

uses FileCtrl, GAMES;

type
  TEntry = class
    Size: Integer;
    Sector: LongWord;
  end;

const
  SectorBytes = 2048;
  { Everything else in DATA belongs to the rules. }
  GraphicsTables = '|ANIMDAT1|ANIMDAT2|ANIMDAT3|ANIMDAT4|BAUMENU|DARSTELL|FILENAME|FLUSSPOS|FONTDAT1|FONTDAT2|GELDMENU|' +
    'GFXPOS|GROUNDNR|GROUNPOS|HAUSNR|HAUSPOS|INFOBOX|NEINTRAG|PALMEPOS|STRASPOS|UEBERMAP|';
  Extensions = '|.AVI|.BMP|.DAT|.HIS|.MAP|.MID|.TXT|.WAV|';
  Challenges = 6;

constructor TAssetSource.Create(const Path: string);
begin
  inherited Create;
  FPath := ExcludeTrailingPathDelimiter(ExpandFileName(Path));
  FFiles := TStringList.Create;
  if DirectoryExists(FPath) then ListFolder('')
  else if FileExists(FPath) then OpenImage
  else raise Exception.Create(FPath + ' does not exist.');
  FFiles.Sorted := True;
  if not Has('DATA\MODATYP.DAT') or not Has('TEXTE\START.TXT') then
    raise Exception.Create(FPath + ' is not a Holiday Island CD, image or game folder.');
  if Has('DEUTSCH\START.TXT') then FKind := skFree
  else if Has('UPGRADE\SZENARIO.TXT') then FKind := skEnglish
  else FKind := skGerman;
end;

destructor TAssetSource.Destroy;
var
  I: Integer;
begin
  if FFiles <> nil then
    for I := 0 to FFiles.Count - 1 do FFiles.Objects[I].Free;
  FFiles.Free;
  FImage.Free;
  inherited Destroy;
end;

{ Only the game's own folders and kinds of file: no saves, settings or extraction reports. }
function IsAsset(const Name: string): Boolean;
var
  Folder, FileName: string;
begin
  Folder := '|' + ExtractFileDir(Name) + '|';
  FileName := ExtractFileName(Name);
  Result := (Pos(Folder, '|DATA|FILMHI|FILMLO|GRAFIK|GRAFIK2|MAPS|MUSIK|SOUND|SOUNDLO|SPRADEU1|SPRADEU2|SPRADEU3|' +
    'SPRACHE1|SPRACHE2|SPRACHE3|SZENARIO|TEXTE|UPGRADE|DEUTSCH|') > 0) and
    (Pos('|' + ExtractFileExt(FileName) + '|', Extensions) > 0) and
    (Pos('.', FileName) = Length(FileName) - 3) and
    ((Folder <> '|MAPS|') or (FileName = 'TUTORIAL.MAP'));
end;

procedure TAssetSource.ListFolder(const Folder: string);
var
  Search: TSearchRec;
  Entry: TEntry;
  Name: string;
begin
  if FindFirst(FPath + '\' + Folder + '*', faAnyFile, Search) <> 0 then Exit;
  try
    repeat
      Name := AnsiUpperCase(Search.Name);
      if Search.Attr and faDirectory <> 0 then
      begin
        if (Folder = '') and (Name[1] <> '.') then ListFolder(Name + '\');
      end
      { An empty file counts as missing, so that another source can fill in. }
      else if IsAsset(Folder + Name) and (Search.Size > 0) then
      begin
        Entry := TEntry.Create;
        Entry.Size := Search.Size;
        FFiles.AddObject(Folder + Name, Entry);
      end;
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
end;

procedure TAssetSource.ReadSector(Sector: LongWord; var Buffer);
begin
  if FImage.Seek(Int64(Sector) * FSectorSize + FDataOffset, soBeginning) < 0 then Abort;
  FImage.ReadBuffer(Buffer, SectorBytes);
end;

procedure TAssetSource.OpenImage;
const
  { Plain image, then the two forms of raw CD sectors, without and with subchannels. }
  Layouts: array[0..4, 0..1] of Integer = ((2048, 0), (2352, 16), (2352, 24), (2448, 16), (2448, 24));
  DescriptorSector = 16;
var
  Buffer: array[0..SectorBytes - 1] of Char;
  I: Integer;
begin
  FImage := TFileStream.Create(FPath, fmOpenRead or fmShareDenyWrite);
  for I := Low(Layouts) to High(Layouts) do
  begin
    FSectorSize := Layouts[I, 0];
    FDataOffset := Layouts[I, 1];
    if FImage.Size < Int64(DescriptorSector + 1) * FSectorSize then Continue;
    ReadSector(DescriptorSector, Buffer);
    if (Buffer[0] = #1) and (StrLComp(@Buffer[1], 'CD001', 5) = 0) then
    begin
      { The root folder's record starts at byte 156. }
      ListImage(PLongWord(@Buffer[158])^, PLongWord(@Buffer[166])^, '', 0);
      Exit;
    end;
  end;
  raise Exception.Create(FPath + ' is not a CD image (ISO 9660).');
end;

procedure TAssetSource.ListImage(Sector, Size: LongWord; const Folder: string; Depth: Integer);
var
  Buffer: array[0..SectorBytes - 1] of Char;
  At, RecordBytes, NameBytes, Version: Integer;
  First, Bytes: LongWord;
  Name: string;
  Entry: TEntry;
begin
  { A damaged image must not make this read forever. }
  if (Size > 1024 * 1024) or (Depth > 1) then Exit;
  while Size > 0 do
  begin
    ReadSector(Sector, Buffer);
    At := 0;
    while At < SectorBytes - 33 do
    begin
      RecordBytes := Ord(Buffer[At]);
      NameBytes := Ord(Buffer[At + 32]);
      if (RecordBytes < 34) or (At + RecordBytes > SectorBytes) or (33 + NameBytes > RecordBytes) then Break;
      SetString(Name, PChar(@Buffer[At + 33]), NameBytes);
      Name := AnsiUpperCase(Name);
      Version := Pos(';', Name);
      if Version > 0 then Name := System.Copy(Name, 1, Version - 1);
      First := PLongWord(@Buffer[At + 2])^;
      Bytes := PLongWord(@Buffer[At + 10])^;
      if (Name <> '') and (Name[1] > #1) then
        if Ord(Buffer[At + 25]) and 2 <> 0 then
        begin
          if Folder = '' then ListImage(First, Bytes, Name + '\', Depth + 1);
        end
        else if IsAsset(Folder + Name) and (Bytes > 0) and (Bytes < 1024 * 1024 * 1024) then
        begin
          Entry := TEntry.Create;
          Entry.Size := Bytes;
          Entry.Sector := First;
          FFiles.AddObject(Folder + Name, Entry);
        end;
      Inc(At, RecordBytes);
    end;
    Inc(Sector);
    if Size > SectorBytes then Dec(Size, SectorBytes) else Size := 0;
  end;
end;

function TAssetSource.Index(const Name: string): Integer;
begin
  Result := FFiles.IndexOf(Name);
end;

function TAssetSource.Has(const Name: string): Boolean;
begin
  Result := Index(Name) >= 0;
end;

function TAssetSource.Size(const Name: string): Integer;
begin
  Result := TEntry(FFiles.Objects[Index(Name)]).Size;
end;

procedure TAssetSource.Copy(const Name, Target: string);
var
  Output: TFileStream;
  Entry: TEntry;
  Buffer: array[0..SectorBytes - 1] of Char;
  Left, Count: Integer;
  Sector: LongWord;
begin
  if FImage = nil then
  begin
    if not CopyFile(PChar(FPath + '\' + Name), PChar(Target), True) then
      raise Exception.Create(FPath + '\' + Name + ': ' + SysErrorMessage(GetLastError));
    { Files from a CD are read-only. }
    SetFileAttributes(PChar(Target), FILE_ATTRIBUTE_NORMAL);
    Exit;
  end;
  Entry := TEntry(FFiles.Objects[Index(Name)]);
  Output := TFileStream.Create(Target, fmCreate);
  try
    Left := Entry.Size;
    Sector := Entry.Sector;
    while Left > 0 do
    begin
      ReadSector(Sector, Buffer);
      Count := Left;
      if Count > SectorBytes then Count := SectorBytes;
      Output.WriteBuffer(Buffer, Count);
      Dec(Left, Count);
      Inc(Sector);
    end;
  finally
    Output.Free;
  end;
end;

function TAssetSource.Read(const Name: string): string;
var
  Input: TFileStream;
  Entry: TEntry;
  Buffer: array[0..SectorBytes - 1] of Char;
  Sector: LongWord;
  Part: string;
begin
  Entry := TEntry(FFiles.Objects[Index(Name)]);
  if FImage = nil then
  begin
    Input := TFileStream.Create(FPath + '\' + Name, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Result, Entry.Size);
      Input.ReadBuffer(Result[1], Entry.Size);
    finally
      Input.Free;
    end;
    Exit;
  end;
  Result := '';
  Sector := Entry.Sector;
  while Length(Result) < Entry.Size do
  begin
    ReadSector(Sector, Buffer);
    { Some German texts have zero bytes. }
    SetString(Part, PChar(@Buffer), SectorBytes);
    Result := Result + Part;
    Inc(Sector);
  end;
  SetLength(Result, Entry.Size);
end;

destructor TInstaller.Destroy;
var
  Kind: TSourceKind;
begin
  for Kind := Low(TSourceKind) to High(TSourceKind) do FSources[Kind].Free;
  FPlan.Free;
  inherited Destroy;
end;

function TInstaller.Add(const Path: string): TSourceKind;
var
  Source: TAssetSource;
begin
  Source := TAssetSource.Create(Path);
  Result := Source.Kind;
  FSources[Result].Free;
  FSources[Result] := Source;
end;

procedure TInstaller.Remove(Kind: TSourceKind);
begin
  FreeAndNil(FSources[Kind]);
end;

function TInstaller.SourcePath(Kind: TSourceKind): string;
begin
  if FSources[Kind] = nil then Result := '' else Result := FSources[Kind].Path;
end;

function TypeOf(const Name: string): TAssetType;
var
  Folder, Stem, Extension: string;
begin
  Folder := ExtractFileDir(Name);
  Extension := ExtractFileExt(Name);
  Stem := ChangeFileExt(ExtractFileName(Name), '');
  if (Extension = '.BMP') or ((Folder = 'DATA') and (Pos('|' + Stem + '|', GraphicsTables) > 0)) then
    Result := atGraphics
  else if (Copy(Folder, 1, 4) = 'FILM') or (Name = 'DATA\FILMNAME.DAT') then Result := atMovies
  else if (Copy(Folder, 1, 4) = 'SPRA') or (Name = 'DATA\SOUNNAME.DAT') then Result := atSpeech
  else if (Extension = '.WAV') or (Name = 'DATA\SOUNDDAT.DAT') then Result := atSound
  else if Folder = 'MUSIK' then Result := atMusic
  else Result := atRules;
end;

procedure TInstaller.Plan(Original: TAssetTypes);
var
  Kind: TSourceKind;
  GermanOnly, German: Boolean;
  I: Integer;
  Name, Folder: string;

  procedure Take(Kind: TSourceKind);
  var
    I: Integer;
    Name: string;
    Asset: TAssetType;
  begin
    if FSources[Kind] = nil then Exit;
    for I := 0 to FSources[Kind].FFiles.Count - 1 do
    begin
      Name := FSources[Kind].FFiles[I];
      Folder := ExtractFileDir(Name);
      Asset := TypeOf(Name);
      { Rules never mix. Double-size map sheets fit only the graphics they came with. }
      if (Asset = atRules) and ((Kind <> skFree) <> (atRules in Original)) then Continue;
      if (Folder = 'GRAFIK2') and (atGraphics in Original) then Continue;
      if GermanOnly and ((Folder = 'UPGRADE') or (Folder = 'DEUTSCH')) then Continue;
      if not German and (Folder = 'DEUTSCH') then Continue;
      { The German CD keeps its texts where a bilingual game has the English ones. }
      if (Kind = skGerman) and not GermanOnly and (Folder = 'TEXTE') then Continue;
      if (Kind = skFree) = (Asset in Original) then Continue;
      if FPlan.IndexOfName(Name) < 0 then FPlan.AddObject(Name + '=' + Name, FSources[Kind]);
    end;
  end;

  { Files the preferred sources lack, such as the speech of the other language. }
  procedure Fill(Kind: TSourceKind);
  var
    I: Integer;
    Name: string;
    Asset: TAssetType;
  begin
    if FSources[Kind] = nil then Exit;
    for I := 0 to FSources[Kind].FFiles.Count - 1 do
    begin
      Name := FSources[Kind].FFiles[I];
      Folder := ExtractFileDir(Name);
      Asset := TypeOf(Name);
      if (Asset = atRules) or (Folder = 'GRAFIK2') or (GermanOnly and ((Folder = 'UPGRADE') or (Folder = 'DEUTSCH'))) or
        (Folder = 'DEUTSCH') then Continue;
      { Tables describe their own graphics. }
      if (Asset = atGraphics) and (Folder <> 'UPGRADE') then Continue;
      if FPlan.IndexOfName(Name) < 0 then FPlan.AddObject(Name + '=' + Name, FSources[Kind]);
    end;
  end;

  procedure TakeGerman(const Name, From: string);
  var
    At: Integer;
  begin
    At := FPlan.IndexOfName(From);
    if (At >= 0) and (FPlan.IndexOfName(Name) < 0) then
      FPlan.AddObject(Name + '=' + FPlan.Values[From], FPlan.Objects[At]);
  end;

begin
  FreeAndNil(FPlan);
  FPlan := TStringList.Create;
  GermanOnly := (atRules in Original) and (FSources[skEnglish] = nil);
  German := not (atRules in Original) or (FSources[skGerman] <> nil);
  { The English CD has more movies and pictures. }
  Take(skEnglish);
  Take(skGerman);
  Take(skFree);
  for Kind := High(TSourceKind) downto Low(TSourceKind) do Fill(Kind);
  if GermanOnly or not German then Exit;
  { A bilingual game reads German from its own folder, which no CD has. }
  for I := 0 to FPlan.Count - 1 do
  begin
    Name := FPlan.Names[I];
    if (ExtractFileDir(Name) = 'UPGRADE') and (ExtractFileExt(Name) <> '.TXT') then
      TakeGerman('DEUTSCH\' + ExtractFileName(Name), Name);
  end;
  if atRules in Original then
  begin
    with FSources[skGerman] do
      for I := 0 to FFiles.Count - 1 do
        if ExtractFileDir(FFiles[I]) = 'TEXTE' then
          FPlan.AddObject('DEUTSCH\' + ExtractFileName(FFiles[I]) + '=' + FFiles[I], FSources[skGerman]);
    TakeGerman('DEUTSCH\HIGHSCO2.TXT', 'UPGRADE\HIGHSCO2.TXT');
  end;
end;

{ The English edition added six challenges. Their rows go where its tables have them, in English. }
function TInstaller.GermanTable(const Name: string): string;
var
  Rows, English: TStringList;

  procedure Insert(First, Count: Integer);
  var
    I: Integer;
  begin
    if (Rows.Count < First) or (English.Count < First + Count) then
      raise Exception.Create(Name + ' does not have the expected rows.');
    for I := First to First + Count - 1 do Rows.Insert(I, English[I]);
  end;

begin
  Rows := TStringList.Create;
  English := TStringList.Create;
  try
    Rows.Text := FSources[skGerman].Read('TEXTE\' + Name);
    English.Text := FSources[skEnglish].Read('UPGRADE\' + Name);
    if Name = 'SZENARIO.TXT' then
    begin
      while Rows.Count > 13 do Rows.Delete(Rows.Count - 1);
      Insert(13, 2 * Challenges);
    end
    else if Name = 'SCHLUSS.TXT' then
    begin
      Insert(13, Challenges);
      Insert(27, Challenges);
    end
    else
    begin
      Insert(51, 2);
      Rows[52] := 'L'#246'schen';
    end;
    Result := Rows.Text;
  finally
    English.Free;
    Rows.Free;
  end;
end;

function TInstaller.Problem(const Programs: string; Original: TAssetTypes): string;
const
  Movies: array[0..17] of string = ('ABENDE', 'ABGELD', 'ABKING', 'ABLEUTE', 'ABLUXUS', 'ABOEKO', 'ABPLEITE', 'ABSURFER',
    'HAITAUCH', 'MISS', 'OEL', 'PIRANHAS', 'PLEITE', 'RATTEN', 'SAUFBIER', 'SPRENG', 'TITEL', 'TENNIS');
  NewMovies: array[0..5] of string = ('ABFRIES', 'ABCAMPER', 'ABBBONLY', 'ABPRWUND', 'ABHURRY', 'ABCHALLE');
  Needed: array[0..4] of string = ('DATA\HAUSPOS.DAT', 'GRAFIK\FONT.BMP', 'SZENARIO\GELD.HIS', 'MUSIK\HOLIDAY.MID',
    'MAPS\TUTORIAL.MAP');
var
  Asset: TAssetType;
  I: Integer;

  procedure Need(const Name: string);
  begin
    if (Result = '') and (FPlan.IndexOfName(Name) < 0) then
      Result := 'The chosen sources have no ' + Name + '.';
  end;

begin
  Result := '';
  for Asset := Low(TAssetType) to High(TAssetType) do
    if (Asset in Original) and (FSources[skGerman] = nil) and (FSources[skEnglish] = nil) then
      Result := 'Add an original CD, ISO image or game folder for the ' + AssetNames[Asset] + '.'
    else if not (Asset in Original) and (FSources[skFree] = nil) then
      Result := 'Add the free assets for the ' + AssetNames[Asset] + '.';
  if Result <> '' then Exit;
  if not HasBuild(Programs, gbHD32) or not FileExists(WithSlash(Programs) + 'WAVEMIX.DLL') then
  begin
    Result := 'HOLIDAY32HD.EXE and WAVEMIX.DLL are not in ' + Programs + '.';
    Exit;
  end;
  Plan(Original);
  for I := Low(Needed) to High(Needed) do Need(Needed[I]);
  for I := Low(Movies) to High(Movies) do Need('FILMHI\' + Movies[I] + '.AVI');
  if not ((atRules in Original) and (FSources[skEnglish] = nil)) then
  begin
    for I := Low(NewMovies) to High(NewMovies) do Need('FILMHI\' + NewMovies[I] + '.AVI');
    Need('UPGRADE\DATWIN1D.BMP');
    Need('UPGRADE\SZENARIO.TXT');
  end;
end;

function TInstaller.Languages(Original: TAssetTypes): string;
begin
  if not (atRules in Original) or ((FSources[skGerman] <> nil) and (FSources[skEnglish] <> nil)) then
    Result := 'English, Deutsch'
  else if FSources[skEnglish] <> nil then Result := 'English'
  else Result := 'Deutsch';
end;

function TInstaller.AllowsLan(Original: TAssetTypes): Boolean;
begin
  Result := Languages(Original) <> 'Deutsch';
end;

procedure WriteText(const FileName, Text: string);
var
  Output: TFileStream;
begin
  Output := TFileStream.Create(FileName, fmCreate);
  try
    Output.WriteBuffer(Text[1], Length(Text));
  finally
    Output.Free;
  end;
end;

{ Removes what this installation wrote; the folder did not exist before. }
procedure RemoveTree(const Folder: string);
var
  Search: TSearchRec;
begin
  if FindFirst(Folder + '\*', faAnyFile, Search) = 0 then
  try
    repeat
      if (Search.Name = '.') or (Search.Name = '..') then Continue;
      if Search.Attr and faDirectory <> 0 then RemoveTree(Folder + '\' + Search.Name)
      else SysUtils.DeleteFile(Folder + '\' + Search.Name);
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
  RemoveDir(Folder);
end;

procedure TInstaller.Install(const Programs, Target: string; Original: TAssetTypes; Progress: TInstallProgress);
var
  Into, Name, From, FileName: string;
  Total, Done, Free, Whole: Int64;
  I: Integer;
  Build: TBuild;
  Source: TAssetSource;

  procedure CopyProgram(const Name: string);
  begin
    if not CopyFile(PChar(WithSlash(Programs) + Name), PChar(Into + '\' + Name), True) then
      raise Exception.Create(Name + ': ' + SysErrorMessage(GetLastError));
  end;

begin
  FileName := Problem(Programs, Original);
  if FileName <> '' then raise Exception.Create(FileName);
  Into := ExcludeTrailingPathDelimiter(ExpandFileName(Target));
  if FileExists(Into) or DirectoryExists(Into) then raise Exception.Create(Into + ' already exists.');
  Total := 1;
  for I := 0 to FPlan.Count - 1 do
    Total := Total + TAssetSource(FPlan.Objects[I]).Size(FPlan.Values[FPlan.Names[I]]);
  if not ForceDirectories(Into) then raise Exception.Create('Cannot create ' + Into + '.');
  try
    if GetDiskFreeSpaceEx(PChar(Into), Free, Whole, nil) and (Free < Total + 16 * 1024 * 1024) then
      raise Exception.CreateFmt('The game needs %d MB of free space.', [Total div (1024 * 1024) + 16]);
    Done := 0;
    for I := 0 to FPlan.Count - 1 do
    begin
      Name := FPlan.Names[I];
      From := FPlan.Values[Name];
      Source := TAssetSource(FPlan.Objects[I]);
      if not Progress(Done * 100 div Total, Name) then Abort;
      ForceDirectories(Into + '\' + ExtractFileDir(Name));
      FileName := ExtractFileName(Name);
      if (Source.Kind = skGerman) and (Copy(Name, 1, 8) = 'DEUTSCH\') and
        ((FileName = 'SZENARIO.TXT') or (FileName = 'SCHLUSS.TXT') or (FileName = 'SONSTIGE.TXT')) then
        WriteText(Into + '\' + Name, GermanTable(FileName))
      else Source.Copy(From, Into + '\' + Name);
      Done := Done + Source.Size(From);
    end;
    for Build := gbHD32 to gbClassic32 do
      { The classic game reads neither the 24-bit graphics nor a German CD. }
      if HasBuild(Programs, Build) and ((Build = gbHD32) or AllowsLan(Original)) and
        ((Build <> gbClassic32) or not DirectoryExists(Into + '\GRAFIK2')) then CopyProgram(Builds[Build].FileName);
    CopyProgram('WAVEMIX.DLL');
    WriteText(Into + '\setup.dat', '.\'#13#10'0'#13#10'0'#13#10'H'#13#10'H'#13#10);
    Progress(100, '');
  except
    RemoveTree(Into);
    raise;
  end;
end;

end.
