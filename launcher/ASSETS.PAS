unit ASSETS;
{ Installs a game from the original CDs, their ISO images, installed copies and the free assets, chosen by asset type.

  All sources use the same file names,
    so an install takes each file from the first of its sources that has it. Two groups
  of files must stay together: graphics with the tables of their positions, and scenarios with every text. }

interface

uses Windows, SysUtils, Classes, GAMES;

type
  { skExpanded is the German CD of 1997. An installed copy of an English and a German CD counts as English. }
  TSourceKind = (skGerman, skExpanded, skEnglish, skFree);
  { Reads a folder or an ISO 9660 image. }
  TAssetSource = class
  private
    FPath: string;
    FKind: TSourceKind;
    FFiles: TStringList; { upper case names, with the size and first sector }
    FImage: TFileStream;
    FSectorSize, FDataOffset: Integer;
    procedure Note(const Name: string; Size: Integer; Sector: LongWord);
    procedure ListFolder(const Folder: string);
    procedure ListImage(Sector, Size: LongWord; const Folder: string; Depth: Integer);
    procedure FindRoot;
    procedure Identify;
    procedure OpenImage;
    procedure Release;
    procedure ReadSector(Sector: LongWord; var Buffer);
    function Index(const Name: string): Integer;
  public
    { Path is an image, a CD, a game's folder, one of its subfolders, or a folder with one of these. Raises Exception if
      it has no game files. }
    constructor Create(const Path: string);
    destructor Destroy; override;
    function Has(const Name: string): Boolean;
    { False for a copy that stopped halfway. }
    function Whole: Boolean;
    function Read(const Name: string): string;
    procedure Copy(const Name, Target: string);
    function Size(const Name: string): Integer;
    property Path: string read FPath;
    property Kind: TSourceKind read FKind;
  end;
  { False stops the installation. }
  TInstallProgress = function(Percent: Integer; const FileName: string): Boolean of object;
  { What it takes to play a game with certain original files: nothing, an installation, or a source that is not there. }
  TChoice = (chInstalled, chNew, chNoOriginal, chNoFree, chBroken);
  TInstaller = class
  private
    FSources: array[TSourceKind] of TAssetSource;
    FPlan: TStringList; { target=source name; the object is the source }
    FPlanned: TStringList; { the targets of FPlan, sorted: it has about 900 }
    FBytes, FPlanBytes: Int64;
    FHasPlan: Boolean;
    FPlanOriginal: TAssetTypes;
    FEdition: TEdition;
    FCheckValid: array[TEdition, 0..63] of Boolean;
    FCheckMissing: array[TEdition, 0..63] of string;
    FCheckBytes: array[TEdition, 0..63] of Int64;
    procedure InvalidatePlans;
    procedure SetEdition(Value: TEdition);
    function Chosen(Kind: TSourceKind): TAssetSource;
    function German: TAssetSource;
    procedure Put(const Name, From: string; Size: Integer; Source: TAssetSource);
    procedure Plan(Original: TAssetTypes);
    function GermanTable(const Name: string): string;
  public
    AddPrograms: procedure(const Folder: string); { for an Install without Programs, or nil }
    destructor Destroy; override;
    { Replaces the source of the same kind. }
    function Add(const Path: string): TSourceKind;
    { Adds only a kind that has no source yet or an incomplete one, without raising exceptions. }
    procedure Offer(const Path: string);
    { The same for a source that is open already, perhaps by another thread. Accept owns it. False if it is not
      needed. }
    function Accept(Source: TAssetSource; Always: Boolean = False): Boolean;
    { Nothing is left to search for. }
    function Complete: Boolean;
    function Count: Integer;
    procedure Remove(Kind: TSourceKind);
    function SourcePath(Kind: TSourceKind): string;
    { The edition has a CD to install. }
    function HasOriginal: Boolean;
    { The CDs to use for original files: those of one edition, or with edAll the English one and the newer German one. }
    property Edition: TEdition read FEdition write SetEdition;
    { Original lists the types to take from the CDs. Programs has the 32-bit EXEs and WAVEMIX.DLL; with '' AddPrograms
      brings them. Target must not exist. It gets its name when the game is complete: a failed or stopped installation
      leaves nothing behind, and one that was killed leaves a folder with the end Unfinished,
        which the next one removes. }
    procedure Install(const Programs, Target: string; Original: TAssetTypes; Progress: TInstallProgress);
    { '' if Install can start with these choices, else why not. }
    function Problem(const Programs: string; Original: TAssetTypes): string;
    { Of the finished game. }
    function Languages(Original: TAssetTypes): string;
    function Speaks(Original: TAssetTypes; German: Boolean): Boolean;
    { Of the files in the last plan, which Problem makes. }
    function Bytes: Int64;
    { Game is the installed one to switch to, or -1. Problem is '' or why chBroken cannot be installed. A game in the
      other language counts if the sources have no better one. }
    function Choose(const Games: TGames; Current: Integer; Original: TAssetTypes; Build: TBuild; German: Boolean;
      var Game: Integer; var Lack: string): TChoice;
    { A word for the name of its folder. }
    function ShortName(Original: TAssetTypes): string;
  end;

const
  AssetNames: array[TAssetType] of string = ('graphics', 'movies', 'sound', 'music', 'speech', 'rules');
  SourceNames: array[TSourceKind] of string = ('original German', 'original German expanded', 'original English',
    'free');
  EditionNames: array[TEdition] of string = ('all', 'german', 'expanded', 'english');

procedure RemoveTree(const Folder: string);

implementation

uses FileCtrl;

const
  Utf8Bom = #$EF#$BB#$BF;
  IsoFlagDirectory = $02;
  IsoFlagMultiExtent = $80;

type
  TGroup = (grOther, grDeutsch, grGrafik2, grTexte, grUpgrade); { folders with rules of their own }
  { A plan looks at every file several times, so what it asks is found once. }
  TEntry = class
    Size: Integer;
    Sector: LongWord;
    Asset: TAssetType;
    Group: TGroup;
  end;

  { A sorted list of upper case names. Comparing them by the rules of a language took most of the time of a plan. }
  TNames = class(TStringList)
  protected
    function CompareStrings(const S1, S2: string): Integer; override;
  end;

const
  SectorBytes = 2048;
  { Everything else in DATA belongs to the rules. }
  GraphicsTables =
    '|ANIMDAT1|ANIMDAT2|ANIMDAT3|ANIMDAT4|BAUMENU|DARSTELL|FILENAME|FLUSSPOS|FONTDAT1|FONTDAT2|GELDMENU|' +
    'GFXPOS|GROUNDNR|GROUNPOS|HAUSNR|HAUSPOS|INFOBOX|NEINTRAG|PALMEPOS|STRASPOS|UEBERMAP|';
  Extensions = '|.AVI|.BMP|.DAT|.HIS|.MAP|.MID|.TXT|.WAV|';
  Challenges = 6;
  Images: array[0..3] of string = ('.iso', '.mdf', '.img', '.bin');

function TNames.CompareStrings(const S1, S2: string): Integer;
begin
  Result := CompareStr(S1, S2);
end;

function IsGameFolder(const Folder: string): Boolean;
begin
  Result := FileExists(WithSlash(Folder) + 'DATA\MODATYP.DAT');
end;

function CueTarget(const CuePath: string): string;
var
  Lines: TStringList;
  I, Q1, Q2: Integer;
  Line, Ref, Dir: string;
begin
  Result := '';
  Dir := ExtractFilePath(CuePath);
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(CuePath);
    except
      on EStreamError do Exit;
    end;
    for I := 0 to Lines.Count - 1 do
    begin
      Line := Lines[I];
      if (I = 0) and (Copy(Line, 1, 3) = Utf8Bom) then Delete(Line, 1, 3);
      Line := Trim(Line);
      if (Length(Line) < 5) or (CompareText(Copy(Line, 1, 4), 'FILE') <> 0) or not (Line[5] in [' ', #9]) then Continue;
      Delete(Line, 1, 5);
      Line := TrimLeft(Line);
      if Line = '' then Continue;
      if Line[1] = '"' then
      begin
        Q1 := 2;
        Q2 := Pos('"', Copy(Line, 2, MaxInt));
        if Q2 = 0 then Continue;
        Ref := Copy(Line, Q1, Q2 - 1);
      end
      else
      begin
        Q2 := 1;
        while (Q2 <= Length(Line)) and not (Line[Q2] in [' ', #9]) do Inc(Q2);
        Ref := Copy(Line, 1, Q2 - 1);
      end;
      if Ref = '' then Continue;
      if FileExists(Dir + Ref) then
      begin
        Result := Dir + Ref;
        Exit;
      end;
      if FileExists(Dir + ExtractFileName(Ref)) then
      begin
        Result := Dir + ExtractFileName(Ref);
        Exit;
      end;
      if ((ExtractFileDrive(Ref) <> '') or (Copy(Ref, 1, 2) = '\\')) and FileExists(Ref) then
      begin
        Result := Ref;
        Exit;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

{ Lets a folder stand for the game or the one image inside it, a game's subfolder for the game, and a cue sheet for its
  image. }
procedure TAssetSource.FindRoot;
var
  Search: TSearchRec;
  Image, Parent, Extension, Target, Cue: string;
  I: Integer;
begin
  Extension := LowerCase(ExtractFileExt(FPath));
  if FileExists(FPath) and ((Extension = '.cue') or (Extension = '.ccd') or (Extension = '.mds')) then
  begin
    if Extension = '.cue' then
    begin
      Target := CueTarget(FPath);
      if Target <> '' then
      begin
        FPath := Target;
        Exit;
      end;
    end;
    for I := Low(Images) to High(Images) do
      if FileExists(ChangeFileExt(FPath, Images[I])) then
      begin
        FPath := ChangeFileExt(FPath, Images[I]);
        Exit;
      end;
  end;
  if not DirectoryExists(FPath) or IsGameFolder(FPath) then Exit;
  Parent := StripSlash(ExtractFilePath(StripSlash(FPath)));
  if (Parent <> '') and (CompareText(Parent, FPath) <> 0) and IsGameFolder(Parent) then
  begin
    FPath := Parent;
    Exit;
  end;
  Image := '';
  Cue := '';
  if FindFirst(WithSlash(FPath) + '*', faAnyFile, Search) <> 0 then Exit;
  try
    repeat
      if Search.Attr and faDirectory <> 0 then
      begin
        if (Search.Name[1] <> '.') and IsGameFolder(WithSlash(FPath) + Search.Name) then
        begin
          FPath := WithSlash(FPath) + Search.Name;
          Exit;
        end;
      end
      else if LowerCase(ExtractFileExt(Search.Name)) = '.cue' then Cue := WithSlash(FPath) + Search.Name
      else
        for I := Low(Images) to High(Images) do
          if LowerCase(ExtractFileExt(Search.Name)) = Images[I] then
            if Image = '' then Image := WithSlash(FPath) + Search.Name
            else Image := '?';
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
  { A CD with music has a file for each track. }
  if (Image = '?') and (Cue <> '') then Image := CueTarget(Cue);
  if (Image <> '') and (Image <> '?') then FPath := Image;
end;

constructor TAssetSource.Create(const Path: string);
begin
  inherited Create;
  if Trim(Path) = '' then
    raise Exception.Create(Local('No source path given.', 'Kein Quellpfad angegeben.'));
  FPath := StripSlash(ExpandFileName(Path));
  FFiles := TNames.Create;
  FindRoot;
  if DirectoryExists(FPath) then ListFolder('')
  else if FileExists(FPath) then OpenImage
  else raise Exception.Create(FPath + Local(' does not exist.', ' ist nicht vorhanden.'));
  Release;
  FFiles.Sorted := True;
  if not Has('DATA\MODATYP.DAT') or not Has('TEXTE\START.TXT') then
    raise Exception.Create(FPath + Local(' is not a Holiday Island CD, image or game folder.',
      ' ist keine CD, kein Abbild und kein Spielordner von Holiday Island.'));
  Identify;
end;

procedure TAssetSource.Identify;
var
  Sizes: TMarkSizes;
  Asset: TAssetType;
  Original: TAssetTypes;
begin
  for Asset := Low(TAssetType) to High(TAssetType) do
    if Has(MarkNames[Asset]) then Sizes[Asset] := Size(MarkNames[Asset]) else Sizes[Asset] := 0;
  Original := OriginalTypes(Sizes, Has('DEUTSCH\START.TXT'));
  { A copy may lack a type, but must not have another kind's. }
  for Asset := Low(TAssetType) to High(TAssetType) do
    if (Sizes[Asset] > 0) and ((Asset in Original) <> (atRules in Original)) then
      raise Exception.Create(FPath +
        Local(' mixes original and free data. Add the CDs, images or free assets it was made from.',
        ' mischt originale und freie Daten. F'#252'gen Sie die CDs, Abbilder oder freien Daten hinzu, ' +
        'aus denen es entstand.'));
  if not (atRules in Original) then FKind := skFree
  else if not Has('UPGRADE\SZENARIO.TXT') then FKind := skGerman
  else if InGerman(Read('TEXTE\START.TXT')) then FKind := skExpanded
  else FKind := skEnglish;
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

procedure TAssetSource.Note(const Name: string; Size: Integer; Sector: LongWord);
const
  Folders: array[TGroup] of string = ('', 'DEUTSCH', 'GRAFIK2', 'TEXTE', 'UPGRADE');
var
  Entry: TEntry;
  Group: TGroup;
begin
  Entry := TEntry.Create;
  Entry.Size := Size;
  Entry.Sector := Sector;
  Entry.Asset := TypeOf(Name);
  for Group := Low(TGroup) to High(TGroup) do
    if ExtractFileDir(Name) = Folders[Group] then Entry.Group := Group;
  FFiles.AddObject(Name, Entry);
end;

procedure TAssetSource.ListFolder(const Folder: string);
var
  Search: TSearchRec;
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
      else if IsAsset(Folder + Name) and (Search.Size > 0) then Note(Folder + Name, Search.Size, 0);
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
end;

procedure TAssetSource.ReadSector(Sector: LongWord; var Buffer);
var
  Offset: Int64;
begin
  if FImage = nil then FImage := TFileStream.Create(FPath, fmOpenRead or fmShareDenyWrite);
  Offset := Int64(Sector) * FSectorSize + FDataOffset;
  if (Offset < 0) or (Offset + SectorBytes > FImage.Size) or (FImage.Seek(Offset, soBeginning) <> Offset) then
    raise Exception.Create(FPath + Local(' is incomplete. Copy or download it again.',
      ' ist unvollst'#228'ndig. Kopieren oder laden Sie es noch einmal.'));
  FImage.ReadBuffer(Buffer, SectorBytes);
end;

{ An image stays closed until it is read again, so that the player can move or delete it. }
procedure TAssetSource.Release;
begin
  FreeAndNil(FImage);
end;

procedure TAssetSource.OpenImage;
const
  { Plain image, then the two forms of raw CD sectors, without and with subchannels. }
  Layouts: array[0..4, 0..1] of Integer = ((2048, 0), (2352, 16), (2352, 24), (2448, 16), (2448, 24));
  DescriptorSector = 16;
  MaxDescriptors = 32;
var
  Buffer: array[0..SectorBytes - 1] of Char;
  I, Step, File_: Integer;

  procedure Incomplete;
  begin
    raise Exception.Create(FPath + Local(' is incomplete. Copy or download it again.',
      ' ist unvollst'#228'ndig. Kopieren oder laden Sie es noch einmal.'));
  end;

begin
  FImage := TFileStream.Create(FPath, fmOpenRead or fmShareDenyWrite);
  for I := Low(Layouts) to High(Layouts) do
  begin
    FSectorSize := Layouts[I, 0];
    FDataOffset := Layouts[I, 1];
    if FImage.Size < Int64(DescriptorSector + 1) * FSectorSize then Continue;
    for Step := 0 to MaxDescriptors - 1 do
    begin
      if Int64(DescriptorSector + Step) * FSectorSize + FDataOffset + SectorBytes > FImage.Size then Break;
      ReadSector(DescriptorSector + Step, Buffer);
      if StrLComp(@Buffer[1], 'CD001', 5) <> 0 then Break;
      if Buffer[0] = #255 then Break;
      if (Buffer[0] = #1) and (Ord(Buffer[156]) >= 34) then
      begin
        { The root folder's record starts at byte 156. }
        ListImage(PLongWord(@Buffer[158])^, PLongWord(@Buffer[166])^, '', 0);
        for File_ := 0 to FFiles.Count - 1 do
          with TEntry(FFiles.Objects[File_]) do
            if (Int64(Sector) + (Int64(Size) + SectorBytes - 1) div SectorBytes - 1) * FSectorSize + FDataOffset +
              SectorBytes > FImage.Size then Incomplete;
        Exit;
      end;
    end;
  end;
  raise Exception.Create(FPath + Local(' is not a CD image (ISO 9660).', ' ist kein CD-Abbild (ISO 9660).'));
end;

procedure TAssetSource.ListImage(Sector, Size: LongWord; const Folder: string; Depth: Integer);
var
  Buffer: array[0..SectorBytes - 1] of Char;
  At, RecordBytes, NameBytes, Version: Integer;
  First, Bytes: LongWord;
  Name: string;
  InMultiExtent: Boolean;
begin
  { A damaged image must not make this read forever. }
  if (Size > 1024 * 1024) or (Depth > 1) then Exit;
  InMultiExtent := False;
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
        if Ord(Buffer[At + 25]) and IsoFlagDirectory <> 0 then
        begin
          InMultiExtent := False;
          if Folder = '' then ListImage(First, Bytes, Name + '\', Depth + 1);
        end
        else if Ord(Buffer[At + 25]) and IsoFlagMultiExtent <> 0 then InMultiExtent := True
        else if InMultiExtent then InMultiExtent := False
        else if IsAsset(Folder + Name) and (Bytes > 0) and (Bytes < 1024 * 1024 * 1024) then
          Note(Folder + Name, Bytes, First);
      Inc(At, RecordBytes);
    end;
    if Size > SectorBytes then
    begin
      if Sector = High(LongWord) then Break;
      Inc(Sector);
      Dec(Size, SectorBytes);
    end
    else Size := 0;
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

function TAssetSource.Whole: Boolean;
var
  Asset: TAssetType;
begin
  Result := Has('GRAFIK\FONT.BMP') and Has('FILMHI\TITEL.AVI') and Has('MAPS\TUTORIAL.MAP');
  for Asset := Low(TAssetType) to High(TAssetType) do Result := Result and Has(MarkNames[Asset]);
end;

function TAssetSource.Size(const Name: string): Integer;
var
  At: Integer;
begin
  At := Index(Name);
  if At < 0 then
    raise Exception.Create(FPath + Local(' lacks ', ' fehlt ') + Name + '.');
  Result := TEntry(FFiles.Objects[At]).Size;
end;

procedure TAssetSource.Copy(const Name, Target: string);
var
  Output: TFileStream;
  Entry: TEntry;
  Buffer: array[0..SectorBytes - 1] of Char;
  At, Left, Count: Integer;
  Sector: LongWord;
begin
  if FSectorSize = 0 then
  begin
    if not CopyFile(PChar(WithSlash(FPath) + Name), PChar(Target), True) then
      raise Exception.Create(WithSlash(FPath) + Name + ': ' + SysErrorMessage(GetLastError));
    { Files from a CD are read-only. }
    SetFileAttributes(PChar(Target), FILE_ATTRIBUTE_NORMAL);
    Exit;
  end;
  At := Index(Name);
  if At < 0 then raise Exception.Create(FPath + Local(' lacks ', ' fehlt ') + Name + '.');
  Entry := TEntry(FFiles.Objects[At]);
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
  At: Integer;
  Sector: LongWord;
  Part: string;
  WasClosed: Boolean;
begin
  At := Index(Name);
  if At < 0 then raise Exception.Create(FPath + Local(' lacks ', ' fehlt ') + Name + '.');
  Entry := TEntry(FFiles.Objects[At]);
  if FSectorSize = 0 then
  begin
    Input := TFileStream.Create(WithSlash(FPath) + Name, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Result, Entry.Size);
      if Entry.Size > 0 then Input.ReadBuffer(Result[1], Entry.Size);
    finally
      Input.Free;
    end;
    Exit;
  end;
  WasClosed := FImage = nil;
  try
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
  finally
    if WasClosed then Release;
  end;
end;

destructor TInstaller.Destroy;
var
  Kind: TSourceKind;
begin
  for Kind := Low(TSourceKind) to High(TSourceKind) do FSources[Kind].Free;
  FPlan.Free;
  FPlanned.Free;
  inherited Destroy;
end;

procedure TInstaller.InvalidatePlans;
begin
  FHasPlan := False;
  FreeAndNil(FPlan);
  FreeAndNil(FPlanned);
  FBytes := 0;
  FPlanBytes := 0;
  FillChar(FCheckValid, SizeOf(FCheckValid), 0);
end;

procedure TInstaller.SetEdition(Value: TEdition);
begin
  if FEdition = Value then Exit;
  FEdition := Value;
  FHasPlan := False;
end;

{ The source of this kind, or nil if the edition does not use it. }
function TInstaller.Chosen(Kind: TSourceKind): TAssetSource;
const
  Editions: array[skGerman..skEnglish] of TEdition = (edGerman, edExpanded, edEnglish);
begin
  Result := FSources[Kind];
  if (Kind = skFree) or (FEdition = Editions[Kind]) then Exit;
  { The newer German CD has every file of the older one. }
  if (FEdition <> edAll) or (Kind = skGerman) and (FSources[skExpanded] <> nil) then Result := nil;
end;

function TInstaller.German: TAssetSource;
begin
  Result := Chosen(skExpanded);
  if Result = nil then Result := Chosen(skGerman);
end;

function TInstaller.HasOriginal: Boolean;
begin
  Result := (German <> nil) or (Chosen(skEnglish) <> nil);
end;

function TInstaller.Accept(Source: TAssetSource; Always: Boolean): Boolean;
var
  Former: TAssetSource;
begin
  Former := FSources[Source.Kind];
  Result := Always or (Former = nil) or Source.Whole and not Former.Whole;
  if Result then
  begin
    FSources[Source.Kind] := Source;
    Former.Free;
    InvalidatePlans;
  end
  else Source.Free;
end;

function TInstaller.Add(const Path: string): TSourceKind;
var
  Source: TAssetSource;
begin
  Source := TAssetSource.Create(Path);
  Result := Source.Kind;
  Accept(Source, True);
end;

procedure TInstaller.Offer(const Path: string);
var
  Source: TAssetSource;
begin
  try
    Source := TAssetSource.Create(Path);
  except
    on Exception do Exit; { not a source }
  end;
  Accept(Source);
end;

function TInstaller.Complete: Boolean;
var
  Kind: TSourceKind;
begin
  Result := True;
  for Kind := Low(TSourceKind) to High(TSourceKind) do
    Result := Result and (FSources[Kind] <> nil) and FSources[Kind].Whole;
end;

function TInstaller.Count: Integer;
var
  Kind: TSourceKind;
begin
  Result := 0;
  for Kind := Low(TSourceKind) to High(TSourceKind) do if FSources[Kind] <> nil then Inc(Result);
end;

procedure TInstaller.Remove(Kind: TSourceKind);
begin
  if FSources[Kind] = nil then Exit;
  FreeAndNil(FSources[Kind]);
  InvalidatePlans;
end;

function TInstaller.SourcePath(Kind: TSourceKind): string;
begin
  if FSources[Kind] = nil then Result := '' else Result := FSources[Kind].Path;
end;

{ The first source of a file wins. }
procedure TInstaller.Put(const Name, From: string; Size: Integer; Source: TAssetSource);
begin
  if FPlanned.IndexOf(Name) >= 0 then Exit;
  FPlanned.Add(Name);
  FBytes := FBytes + Size;
  FPlan.AddObject(Name + '=' + From, Source);
end;

procedure TInstaller.Plan(Original: TAssetTypes);
var
  Kind: TSourceKind;
  OneLanguage, Upgrade, Translated, Bilingual: Boolean;
  I: Integer;
  Name: string;
  Entry: TEntry;

  procedure Take(Kind: TSourceKind);
  var
    I: Integer;
    Name: string;
    Entry: TEntry;
    Source: TAssetSource;
  begin
    Source := Chosen(Kind);
    if Source = nil then Exit;
    for I := 0 to Source.FFiles.Count - 1 do
    begin
      Entry := TEntry(Source.FFiles.Objects[I]);
      { Rules never mix. Double-size map sheets fit only the graphics they came with. }
      if (Entry.Asset = atRules) and ((Kind <> skFree) <> (atRules in Original)) then Continue;
      if (Entry.Group = grGrafik2) and (atGraphics in Original) then Continue;
      if not Upgrade and (Entry.Group = grUpgrade) or not Translated and (Entry.Group = grDeutsch) then Continue;
      { The German CDs keep their texts where a bilingual game has the English ones. }
      if (Kind in [skGerman, skExpanded]) and not OneLanguage and (Entry.Group = grTexte) then Continue;
      if (Kind = skFree) = (Entry.Asset in Original) then Continue;
      Name := Source.FFiles[I];
      Put(Name, Name, Entry.Size, Source);
    end;
  end;

  { Files the preferred sources lack, such as the speech of the other language. }
  procedure Fill(Kind: TSourceKind);
  var
    I: Integer;
    Name: string;
    Entry: TEntry;
    Source: TAssetSource;
  begin
    Source := Chosen(Kind);
    if Source = nil then Exit;
    for I := 0 to Source.FFiles.Count - 1 do
    begin
      Entry := TEntry(Source.FFiles.Objects[I]);
      if (Entry.Asset = atRules) or (Entry.Group in [grGrafik2, grDeutsch]) or not Upgrade and
        (Entry.Group = grUpgrade) then
        Continue;
      { Tables describe their own graphics. }
      if (Entry.Asset = atGraphics) and (Entry.Group <> grUpgrade) then Continue;
      Name := Source.FFiles[I];
      Put(Name, Name, Entry.Size, Source);
    end;
  end;

  { The German folder gets a file that the plan has in another one. }
  procedure TakeGerman(At: Integer);
  var
    From: string;
    Src: TAssetSource;
  begin
    if At < 0 then Exit;
    Name := FPlan[At];
    From := Copy(Name, Pos('=', Name) + 1, MaxInt);
    Src := TAssetSource(FPlan.Objects[At]);
    Put('DEUTSCH\' + ExtractFileName(FPlan.Names[At]), From, Src.Size(From), Src);
  end;

begin
  if FHasPlan and (FPlanOriginal = Original) then
  begin
    FBytes := FPlanBytes;
    Exit;
  end;
  FreeAndNil(FPlan);
  FreeAndNil(FPlanned);
  FPlan := TStringList.Create;
  FPlan.Capacity := 1024;
  FPlanned := TNames.Create;
  FPlanned.Capacity := 1024;
  FPlanned.Sorted := True;
  FBytes := 0;
  FPlanBytes := 0;
  { Original texts of one language stay in TEXTE; else TEXTE is English and DEUTSCH has the German ones. }
  OneLanguage := (atRules in Original) and (Chosen(skEnglish) = nil);
  Upgrade := not OneLanguage or (Chosen(skExpanded) <> nil);
  Bilingual := (Chosen(skEnglish) <> nil) and Chosen(skEnglish).Has('DEUTSCH\START.TXT');
  Translated := not OneLanguage and (not (atRules in Original) or (German <> nil) or Bilingual);
  { The English CD has more movies and pictures than the German one of 1996. }
  Take(skEnglish);
  Take(skExpanded);
  Take(skGerman);
  Take(skFree);
  for Kind := High(TSourceKind) downto Low(TSourceKind) do Fill(Kind);
  if Translated then
  begin
    { A bilingual game reads German from its own folder, which no CD has. The CD of 1997 has it all in German. }
    if (atRules in Original) and not Bilingual and (Chosen(skExpanded) <> nil) then
      for I := 0 to Chosen(skExpanded).FFiles.Count - 1 do
      begin
        Name := Chosen(skExpanded).FFiles[I];
        Entry := TEntry(Chosen(skExpanded).FFiles.Objects[I]);
        if (Entry.Group = grUpgrade) and (Entry.Asset in Original) then
          Put('DEUTSCH\' + ExtractFileName(Name), Name, Entry.Size, Chosen(skExpanded));
      end;
    for I := 0 to FPlan.Count - 1 do
    begin
      Name := FPlan.Names[I];
      if (ExtractFileDir(Name) = 'UPGRADE') and (ExtractFileExt(Name) <> '.TXT') then TakeGerman(I);
    end;
    if (atRules in Original) and not Bilingual then
    begin
      with German do
        for I := 0 to FFiles.Count - 1 do
          if ExtractFileDir(FFiles[I]) = 'TEXTE' then
            Put('DEUTSCH\' + ExtractFileName(FFiles[I]), FFiles[I], TEntry(FFiles.Objects[I]).Size, German);
      TakeGerman(FPlan.IndexOfName('UPGRADE\HIGHSCO2.TXT'));
    end;
  end;
  FHasPlan := True;
  FPlanOriginal := Original;
  FPlanBytes := FBytes;
end;

{ Splits binary text by CR/LF without stopping at embedded #0 bytes. }
procedure SplitLines(const Data: string; Dest: TStringList);
var
  Start, I, N: Integer;
begin
  Dest.Clear;
  N := Length(Data);
  Start := 1;
  I := 1;
  while I <= N do
  begin
    if (Data[I] = #13) or (Data[I] = #10) then
    begin
      Dest.Add(Copy(Data, Start, I - Start));
      if (Data[I] = #13) and (I < N) and (Data[I + 1] = #10) then Inc(I);
      Start := I + 1;
    end;
    Inc(I);
  end;
  if Start <= N then Dest.Add(Copy(Data, Start, N - Start + 1));
end;

{ The English edition added six challenges. Without the German CD of 1997 their rows go where its tables have them, in
  English. }
function TInstaller.GermanTable(const Name: string): string;
const
  ScenarioChallengeRow = 13;
  EndingFirstChallengeRow = 13;
  EndingSecondChallengeRow = 27;
  MenuInsertRow = 51;
  MenuDeleteRow = 52;
var
  Rows, English: TStringList;

  procedure Insert(First, Count: Integer);
  var
    I: Integer;
  begin
    if (Rows.Count < First) or (English.Count < First + Count) then
      raise Exception.Create(Name + Local(' does not have the expected rows.', ' hat nicht die erwarteten Zeilen.'));
    for I := First to First + Count - 1 do Rows.Insert(I, English[I]);
  end;

begin
  Rows := TStringList.Create;
  English := TStringList.Create;
  try
    SplitLines(FSources[skGerman].Read('TEXTE\' + Name), Rows);
    SplitLines(FSources[skEnglish].Read('UPGRADE\' + Name), English);
    if Name = 'SZENARIO.TXT' then
    begin
      while Rows.Count > ScenarioChallengeRow do Rows.Delete(Rows.Count - 1);
      Insert(ScenarioChallengeRow, 2 * Challenges);
    end
    else if Name = 'SCHLUSS.TXT' then
    begin
      Insert(EndingFirstChallengeRow, Challenges);
      Insert(EndingSecondChallengeRow, Challenges);
    end
    else
    begin
      Insert(MenuInsertRow, 2);
      if Rows.Count > MenuDeleteRow then Rows[MenuDeleteRow] := 'L'#246'schen';
    end;
    Result := Rows.Text;
  finally
    English.Free;
    Rows.Free;
  end;
end;

function TInstaller.Problem(const Programs: string; Original: TAssetTypes): string;
const
  Movies: array[0..17] of string = ('ABENDE', 'ABGELD', 'ABKING', 'ABLEUTE', 'ABLUXUS', 'ABOEKO', 'ABPLEITE',
    'ABSURFER',
    'HAITAUCH', 'MISS', 'OEL', 'PIRANHAS', 'PLEITE', 'RATTEN', 'SAUFBIER', 'SPRENG', 'TITEL', 'TENNIS');
  NewMovies: array[0..5] of string = ('ABFRIES', 'ABCAMPER', 'ABBBONLY', 'ABPRWUND', 'ABHURRY', 'ABCHALLE');
  Needed: array[0..4] of string = ('DATA\HAUSPOS.DAT', 'GRAFIK\FONT.BMP', 'SZENARIO\GELD.HIS', 'MUSIK\HOLIDAY.MID',
    'MAPS\TUTORIAL.MAP');
var
  Asset: TAssetType;
  I, Mask: Integer;
  Missing, NeedOrig, NeedFree: string;
  NeedAllOrig, NeedAllFree: Boolean;

  procedure Need(const Name: string);
  begin
    if (Missing = '') and (FPlanned.IndexOf(Name) < 0) then Missing := Name;
  end;

  function MissingMessage(const Name: string): string;
  begin
    if Name = '' then Result := ''
    else Result := Local('The chosen sources have no ', 'In den gew'#228'hlten Quellen fehlt ') + Name + ' (' +
      AssetTitle(TypeOf(Name)) + ').';
  end;

begin
  Result := '';
  NeedOrig := '';
  NeedFree := '';
  NeedAllOrig := (Original = AllAssets) and not HasOriginal;
  NeedAllFree := (Original = []) and (FSources[skFree] = nil);
  for Asset := Low(TAssetType) to High(TAssetType) do
    if (Asset in Original) and not HasOriginal then
    begin
      if NeedOrig <> '' then NeedOrig := NeedOrig + ', ';
      NeedOrig := NeedOrig + AssetTitle(Asset);
    end
    else if not (Asset in Original) and (FSources[skFree] = nil) then
    begin
      if NeedFree <> '' then NeedFree := NeedFree + ', ';
      NeedFree := NeedFree + AssetTitle(Asset);
    end;
  if NeedAllOrig then
    Result :=
      Local('Add an original CD or its ISO image.', 'F'#252'gen Sie eine Original-CD oder ihr ISO-Abbild hinzu.')
  else if NeedAllFree then
    Result := Local('Add the free assets.', 'F'#252'gen Sie die freien Daten hinzu.')
  else if NeedOrig <> '' then
    Result := Local('Add an original CD or its ISO image for: ',
      'F'#252'gen Sie eine Original-CD oder ihr ISO-Abbild hinzu f'#252'r: ') + NeedOrig + '.'
  else if NeedFree <> '' then
    Result := Local('Add the free assets for: ', 'F'#252'gen Sie die freien Daten hinzu f'#252'r: ') + NeedFree + '.';
  if Result <> '' then Exit;
  if (Programs <> '') and (not HasBuild(Programs, gbPlus) or not FileExists(WithSlash(Programs) + 'WAVEMIX.DLL')) then
  begin
    Result := Local('HOLIDAYPLUS.EXE and WAVEMIX.DLL are not in ',
      'HOLIDAYPLUS.EXE und WAVEMIX.DLL fehlen in ') + Programs + '.';
    Exit;
  end;
  Mask := Byte(Original);
  if FCheckValid[FEdition, Mask] and (Programs = '') then
  begin
    FBytes := FCheckBytes[FEdition, Mask];
    Result := MissingMessage(FCheckMissing[FEdition, Mask]);
    Exit;
  end;
  Plan(Original);
  Missing := '';
  for I := Low(Needed) to High(Needed) do Need(Needed[I]);
  for I := Low(Movies) to High(Movies) do Need('FILMHI\' + Movies[I] + '.AVI');
  if not (atRules in Original) or (Chosen(skEnglish) <> nil) or (Chosen(skExpanded) <> nil) then
  begin
    for I := Low(NewMovies) to High(NewMovies) do Need('FILMHI\' + NewMovies[I] + '.AVI');
    Need('UPGRADE\DATWIN1D.BMP');
    Need('UPGRADE\SZENARIO.TXT');
    if (atRules in Original) and (Chosen(skExpanded) <> nil) and (Chosen(skEnglish) <> nil) then
      Need('DEUTSCH\SZENARIO.TXT')
    else if (atRules in Original) and (Chosen(skGerman) <> nil) and (Chosen(skEnglish) <> nil) and
      not FSources[skEnglish].Has('DEUTSCH\START.TXT') then
    begin
      Need('UPGRADE\SCHLUSS.TXT');
      Need('UPGRADE\SONSTIGE.TXT');
      if (Missing = '') and not FSources[skGerman].Has('TEXTE\SZENARIO.TXT') then Missing := 'TEXTE\SZENARIO.TXT';
      if (Missing = '') and not FSources[skGerman].Has('TEXTE\SCHLUSS.TXT') then Missing := 'TEXTE\SCHLUSS.TXT';
      if (Missing = '') and not FSources[skGerman].Has('TEXTE\SONSTIGE.TXT') then Missing := 'TEXTE\SONSTIGE.TXT';
    end;
  end;
  FCheckValid[FEdition, Mask] := True;
  FCheckMissing[FEdition, Mask] := Missing;
  FCheckBytes[FEdition, Mask] := FPlanBytes;
  Result := MissingMessage(Missing);
end;

function TInstaller.Speaks(Original: TAssetTypes; German: Boolean): Boolean;
begin
  Result := not (atRules in Original) or (Chosen(skEnglish) <> nil) and (not German or
    Chosen(skEnglish).Has('DEUTSCH\START.TXT')) or German and (Self.German <> nil);
end;

function TInstaller.Languages(Original: TAssetTypes): string;
begin
  if not Speaks(Original, False) and not Speaks(Original, True) then Result := ''
  else if not Speaks(Original, False) then Result := 'Deutsch'
  else if Speaks(Original, True) then Result := 'English, Deutsch'
  else Result := 'English';
end;

function TInstaller.Bytes: Int64;
begin
  Result := FBytes;
end;

function TInstaller.Choose(const Games: TGames; Current: Integer; Original: TAssetTypes; Build: TBuild; German: Boolean;
  var Game: Integer; var Lack: string): TChoice;
var
  Wanted: TEdition;
begin
  Result := chInstalled;
  Lack := '';
  { Only the rules tell the edition of an installed game. }
  if atRules in Original then Wanted := FEdition else Wanted := edAll;
  Game := FindMix(Games, Current, Original, Build, German, False, Wanted);
  if Game >= 0 then Exit;
  if (Original <> []) and not HasOriginal then Result := chNoOriginal
  else if (Original <> AllAssets) and (FSources[skFree] = nil) then Result := chNoFree
  else
  begin
    Lack := Problem('', Original);
    if Lack <> '' then Result := chBroken
    else
    begin
      Result := chNew;
      if (Wanted <> edAll) or Speaks(Original, German) then Exit;
    end;
  end;
  Game := FindMix(Games, Current, Original, Build, German, True, Wanted);
  if Game >= 0 then
  begin
    Result := chInstalled;
    Lack := '';
  end;
end;

function TInstaller.ShortName(Original: TAssetTypes): string;
begin
  if Original = [] then Result := 'free'
  else if Original <> AllAssets then Result := 'mixed'
  else if (Languages(Original) = 'Deutsch') and (Chosen(skExpanded) <> nil) then Result := 'german-expanded'
  else if Languages(Original) = 'Deutsch' then Result := 'german'
  else if Languages(Original) = 'English' then Result := 'english'
  else Result := 'original';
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

procedure RemoveTree(const Folder: string);
const
  FILE_ATTRIBUTE_REPARSE_POINT = $00000400;
var
  Search: TSearchRec;
  Path: string;
  Attr: DWORD;
begin
  if Folder = '' then Exit;
  Attr := GetFileAttributes(PChar(Folder));
  if (Attr <> DWORD(-1)) and (Attr and FILE_ATTRIBUTE_REPARSE_POINT <> 0) then
  begin
    if Attr and FILE_ATTRIBUTE_READONLY <> 0 then SetFileAttributes(PChar(Folder), FILE_ATTRIBUTE_NORMAL);
    RemoveDir(Folder);
    Exit;
  end;
  if FindFirst(WithSlash(Folder) + '*', faAnyFile, Search) = 0 then
  try
    repeat
      if (Search.Name = '.') or (Search.Name = '..') then Continue;
      Path := WithSlash(Folder) + Search.Name;
      if Search.Attr and faDirectory <> 0 then
      begin
        if Search.FindData.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT <> 0 then
        begin
          if Search.FindData.dwFileAttributes and FILE_ATTRIBUTE_READONLY <> 0 then
            SetFileAttributes(PChar(Path), FILE_ATTRIBUTE_NORMAL);
          RemoveDir(Path);
        end
        else RemoveTree(Path);
      end
      else
      begin
        if Search.FindData.dwFileAttributes and FILE_ATTRIBUTE_READONLY <> 0 then
          SetFileAttributes(PChar(Path), FILE_ATTRIBUTE_NORMAL);
        SysUtils.DeleteFile(Path);
      end;
    until FindNext(Search) <> 0;
  finally
    SysUtils.FindClose(Search);
  end;
  SetFileAttributes(PChar(Folder), FILE_ATTRIBUTE_NORMAL);
  RemoveDir(Folder);
end;

function PathsOverlap(const A, B: string): Boolean;
var
  Left_, Right_: string;
begin
  Left_ := AnsiLowerCase(WithSlash(ExpandFileName(A)));
  Right_ := AnsiLowerCase(WithSlash(ExpandFileName(B)));
  Result := (Left_ = Right_) or (Copy(Left_, 1, Length(Right_)) = Right_) or
    (Copy(Right_, 1, Length(Left_)) = Left_);
end;

function IsReservedName(const Name: string): Boolean;
const
  Reserved =
    '|CON|PRN|AUX|NUL|COM1|COM2|COM3|COM4|COM5|COM6|COM7|COM8|COM9|LPT1|LPT2|LPT3|LPT4|LPT5|LPT6|LPT7|LPT8|LPT9|';
var
  Stem: string;
  Dot: Integer;
begin
  Stem := UpperCase(Name);
  Dot := Pos('.', Stem);
  if Dot > 0 then Stem := Copy(Stem, 1, Dot - 1);
  Result := Pos('|' + Stem + '|', Reserved) > 0;
end;

procedure TInstaller.Install(const Programs, Target: string; Original: TAssetTypes; Progress: TInstallProgress);
const
  FILE_FLAG_DELETE_ON_CLOSE = $04000000;
var
  Into, Part, Name, From, FileName, Leaf: string;
  Total, Done, Free, Whole: Int64;
  I: Integer;
  Lock: THandle;
  Code: DWORD;
  Build: TBuild;
  Kind: TSourceKind;
  Source: TAssetSource;

  procedure ReleaseSources;
  var
    Kind: TSourceKind;
  begin
    for Kind := Low(TSourceKind) to High(TSourceKind) do if FSources[Kind] <> nil then FSources[Kind].Release;
  end;

  function From_(Index: Integer): string;
  begin
    Result := Copy(FPlan[Index], Pos('=', FPlan[Index]) + 1, MaxInt);
  end;

  procedure CopyProgram(const Name: string);
  begin
    if not CopyFile(PChar(WithSlash(Programs) + Name), PChar(Part + '\' + Name), True) then
      raise Exception.Create(Name + ': ' + SysErrorMessage(GetLastError));
    SetFileAttributes(PChar(Part + '\' + Name), FILE_ATTRIBUTE_NORMAL);
  end;

begin
  FileName := Problem(Programs, Original);
  if FileName <> '' then raise Exception.Create(FileName);
  if (Programs = '') and not Assigned(AddPrograms) then
    raise Exception.Create(Local('No program folder given.', 'Kein Programmordner angegeben.'));
  Plan(Original);
  Into := StripSlash(ExpandFileName(Trim(Target)));
  Leaf := ExtractFileName(Into);
  if (Into = '') or (Leaf = '') or (Length(Into) > MAX_PATH - 40) or IsReservedName(Leaf) or
    (Into[Length(Into)] in [' ', '.']) or (CompareText(ExtractFileExt(Leaf), Unfinished) = 0) then
    raise Exception.Create(Into + Local(' is not a valid target folder.', ' ist kein g'#252'ltiger Zielordner.'));
  if FileExists(Into) or DirectoryExists(Into) then
    raise Exception.Create(Into + Local(' already exists.', ' ist schon vorhanden.'));
  Part := Into + Unfinished;
  for Kind := Low(TSourceKind) to High(TSourceKind) do
    if (FSources[Kind] <> nil) and (PathsOverlap(Into, FSources[Kind].Path) or PathsOverlap(Part,
      FSources[Kind].Path)) then
      raise Exception.Create(Into + Local(' overlaps one of the chosen sources.',
        ' '#252'berschneidet sich mit einer gew'#228'hlten Quelle.'));
  Total := Bytes + 1;
  ForceDirectories(ExtractFileDir(Into));
  { Another launcher may be at work on the same folder. }
  Lock := CreateFile(PChar(Into + '.lock'), GENERIC_WRITE, 0, nil, CREATE_ALWAYS,
    FILE_ATTRIBUTE_TEMPORARY or FILE_FLAG_DELETE_ON_CLOSE, 0);
  if Lock = INVALID_HANDLE_VALUE then raise Exception.Create(Into + ': ' + SysErrorMessage(GetLastError));
  try
    if DirectoryExists(Part) then RemoveTree(Part);
    if not ForceDirectories(Part) then
      raise Exception.Create(Into + Local(' cannot be created.', ' kann nicht angelegt werden.'));
    if GetDiskFreeSpaceEx(PChar(Part), Free, Whole, nil) and (Free < Total + 16 * 1024 * 1024) then
      raise Exception.CreateFmt(Local('The game needs %d MB of free space.',
        'Das Spiel braucht %d MB freien Speicher.'),
        [(Total + 16 * 1024 * 1024 + 1024 * 1024 - 1) div (1024 * 1024)]);
    Done := 0;
    for I := 0 to FPlan.Count - 1 do
    begin
      Name := FPlan.Names[I];
      From := From_(I);
      Source := TAssetSource(FPlan.Objects[I]);
      if not Progress(Done * 100 div Total, Name) then Abort;
      if not ForceDirectories(Part + '\' + ExtractFileDir(Name)) then
        raise Exception.Create(Part + '\' + ExtractFileDir(Name) + Local(' cannot be created.',
          ' kann nicht angelegt werden.'));
      FileName := ExtractFileName(Name);
      if (Source.Kind = skGerman) and (Copy(Name, 1, 8) = 'DEUTSCH\') and
        ((FileName = 'SZENARIO.TXT') or (FileName = 'SCHLUSS.TXT') or (FileName = 'SONSTIGE.TXT')) then
        WriteText(Part + '\' + Name, GermanTable(FileName))
      else Source.Copy(From, Part + '\' + Name);
      Done := Done + Source.Size(From);
    end;
    if Programs <> '' then
    begin
      for Build := gbPlus to gbGerman32 do
        if HasBuild(Programs, Build) and Fits(GameData(Part), Build) then
          CopyProgram(Builds[Build].FileName);
      CopyProgram('WAVEMIX.DLL');
    end;
    PrepareFolder(Part);
    if (Programs = '') and Assigned(AddPrograms) then
    begin
      AddPrograms(Part);
      Name := MissingPart(Part, gbPlus);
      if Name <> '' then raise Exception.Create(Local('Cannot write ',
        'Nicht beschreibbar: ') + WithSlash(Into) + Name);
    end;
    if not Progress(100, '') then Abort;
    { A virus scanner can hold a new file for a moment. }
    I := 0;
    while not MoveFile(PChar(Part), PChar(Into)) do
    begin
      Code := GetLastError;
      if (I = 50) or not (Code in [ERROR_ACCESS_DENIED, ERROR_SHARING_VIOLATION]) then
        raise Exception.Create(Into + ': ' + SysErrorMessage(Code));
      if not Progress(100, '') then Abort;
      Inc(I);
      Sleep(100);
    end;
  except
    ReleaseSources;
    RemoveTree(Part);
    CloseHandle(Lock);
    raise;
  end;
  CloseHandle(Lock);
  ReleaseSources;
end;

end.
