program LAUNCHCHECK;
{ build.sh runs this after each build. It opens a lobby on this computer for about a second, makes small game folders in
  the temporary folder and opens the launcher's window for a few seconds, with settings of its own. }
{$APPTYPE CONSOLE}
{$R LAUNCHER.RES}

uses Windows, Messages, WinSock, SysUtils, Classes, FileCtrl, Forms, ShlObj, ASSETS in 'ASSETS.PAS', FLAT in 'FLAT.PAS',
  GAMES in 'GAMES.PAS', LOBBY in 'LOBBY.PAS', MAINWIN in 'MAINWIN.PAS', PAINT in 'PAINT.PAS', TUNNEL in 'TUNNEL.PAS',
  WORK in 'WORK.PAS';

type
  TEars = class
    Heard, Why: string;
    Launched: Boolean;
    procedure Chat(const Text: string);
    procedure Left(const Text: string);
    procedure Launch(Sender: TObject);
  end;

procedure TEars.Chat(const Text: string);
begin
  Heard := Text;
end;

procedure TEars.Left(const Text: string);
begin
  Why := Text;
end;

procedure TEars.Launch(Sender: TObject);
begin
  Launched := True;
end;

var
  Failures: Integer;

procedure Check(Condition: Boolean; const What: string);
begin
  if Condition then Exit;
  Inc(Failures);
  WriteLn('FAILED: ', What);
end;

procedure CheckGames;
const
  Bad: array[0..6] of string = ('', '640', '639x480', '8193x600', '8192x8192', '-800x600', '800x600x2');
  BadAddresses: array[0..6] of string = ('', '1.2.3', '1.2.3.4.5', '1.2.3.256', '01.2.3.4', '1.2.3.4 /host', 'host');
var
  I, Width, Height: Integer;
  Settings: TSettings;
begin
  Check(ParseSize(' 1920 X 1080', Width, Height) and (Width = 1920) and (Height = 1080), 'size');
  for I := Low(Bad) to High(Bad) do
  begin
    Width := 1920;
    Height := 1080;
    Check(not ParseSize(Bad[I], Width, Height) and (Width = 1920) and (Height = 1080), 'refused size ' + Bad[I]);
  end;
  Check((StripSlash('D:\') = 'D:\') and (StripSlash('C:\games\') = 'C:\games') and (StripSlash('') = ''), 'StripSlash');
  Check(IsAddress('192.168.1.20') and IsAddress('0.0.0.0'), 'address');
  for I := Low(BadAddresses) to High(BadAddresses) do
    Check(not IsAddress(BadAddresses[I]), 'refused address ' + BadAddresses[I]);
  Settings := DefaultSettings;
  Check((Settings.Scale = 2) and (Settings.MapScale = 2) and Settings.Achievements,
    'default 2x scale and achievements');
  Settings.German := True;
  Settings.Width := 1280;
  Settings.Height := 960;
  Check(Arguments(Settings, gbPlus, gmSolo, '') =
    '/de /size=1280x960 /scale=2 /mapscale=2 /fixes /vsync /achievements /fps=0', 'solo');
  Check(Arguments(Settings, gbPlus, gmHost, '') =
    '/de /size=1280x960 /scale=2 /mapscale=2 /fixes /vsync /achievements /fps=0 /skipintro /host', 'host');
  Check(Copy(Arguments(Settings, gbPlus, gmHost, Loopback), 76, MaxInt) = '/skipintro /host=127.0.0.1',
    'host for a tunnel');
  Check(Copy(Arguments(Settings, gbPlus, gmHost, '', '10.0.0.3'), 76, MaxInt) = '/skipintro /host /guest=10.0.0.3',
    'host with a guest');
  try
    Arguments(Settings, gbPlus, gmHost, '', '10.0.0.3 /evil');
    Check(False, 'unsafe guest rejected');
  except
    on Exception do;
  end;
  try
    Arguments(Settings, gbPlus, gmJoin, '10.0.0.2 /evil');
    Check(False, 'unsafe join address rejected');
  except
    on Exception do;
  end;
  Check(Arguments(Settings, gbPlus, gmJoin, '10.0.0.2') =
    '/de /size=1280x960 /scale=2 /mapscale=2 /fixes /vsync /achievements /fps=0 /join=10.0.0.2', 'guest');
  Settings.PlayerName := 'Ben "B" M'#252'ller';
  Check(Copy(Arguments(Settings, gbPlus, gmJoin, '10.0.0.2'), 76, MaxInt) = '/join=10.0.0.2 "/name=Ben B M'#252'ller"',
    'player name');
  Check(Pos('name', Arguments(Settings, gbPlus, gmSolo, '')) = 0, 'no name in a solo game');
  Settings.Achievements := False;
  Check(Arguments(Settings, gbPlus, gmSolo, '') =
    '/de /size=1280x960 /scale=2 /mapscale=2 /fixes /vsync /noachievements /fps=0', 'solo no achievements');
  Settings.Achievements := True;
  Settings.Scale := 1;
  Settings.MapScale := 1;
  Check(Arguments(Settings, gbPlus, gmSolo, '') =
    '/de /size=1280x960 /scale=1 /mapscale=1 /fixes /vsync /achievements /fps=0', 'solo 1x');
  Check((Arguments(Settings, gbEnglish32, gmSolo, '') = '') and (Arguments(Settings, gbGerman32, gmSolo, '') = ''),
    '32-bit classic');
  Check(Arguments(Settings, gbGerman16, gmSolo, '') = '', 'retail');
end;

procedure CheckSettings;
const
  Old: array[0..5] of TBuild = (gbPlus, gbPlus, gbEnglish32, gbPlus, gbEnglish16, gbGerman16);
var
  Buffer: array[0..MAX_PATH] of Char;
  Name: string;
  I: Integer;
  Build: TBuild;
  Settings: TSettings;
  Folders, Lines: TStringList;
begin
  GetTempPath(SizeOf(Buffer), Buffer);
  Name := WithSlash(Buffer) + 'launchcheck' + IntToStr(GetCurrentProcessId) + '.ini';
  Folders := TStringList.Create;
  Lines := TStringList.Create;
  for I := Low(Old) to High(Old) do
  begin
    Lines.Text := '[Launcher]'#13#10'Version=' + IntToStr(I);
    Lines.SaveToFile(Name);
    LoadSettings(Name, Settings, Folders);
    Check(Settings.Build = Old[I], 'version saved by 0.26.0: ' + IntToStr(I));
    Check((Settings.Scale = 2) and (Settings.MapScale = 2) and Settings.Achievements,
      'missing scale and achievements default');
  end;
  Settings.Scale := 1;
  Settings.MapScale := 1;
  Settings.Achievements := False;
  SaveSettings(Name, Settings, Folders);
  LoadSettings(Name, Settings, Folders);
  Check((Settings.Scale = 1) and (Settings.MapScale = 1) and not Settings.Achievements,
    'saved 1x scale and disabled achievements preserved');
  for Build := Low(TBuild) to High(TBuild) do
  begin
    Settings.Build := Build;
    SaveSettings(Name, Settings, Folders);
    LoadSettings(Name, Settings, Folders);
    Check(Settings.Build = Build, 'saved version ' + Builds[Build].FileName);
  end;
  Lines.Free;
  Folders.Free;
  SysUtils.DeleteFile(Name);
end;

{ The memory of the games that every copy of the launcher shares. }
procedure CheckMemory;
var
  Buffer: array[0..MAX_PATH] of Char;
  Base, User, Own: string;
  Settings, Former: TSettings;
  Added, Known, Lines: TStringList;

  procedure Age(const Name: string; const Date: TDateTime);
  begin
    Check(FileSetDate(Name, DateTimeToFileDate(Date)) = 0, 'date of ' + Name);
  end;

begin
  GetTempPath(SizeOf(Buffer), Buffer);
  Base := WithSlash(Buffer) + 'launchmemory' + IntToStr(GetCurrentProcessId);
  User := Base + '\user\LAUNCHER.INI';
  Own := Base + '\copy\LAUNCHER.INI';
  ForceDirectories(Base + '\user');
  ForceDirectories(Base + '\copy');
  Added := TStringList.Create;
  Known := TStringList.Create;
  Lines := TStringList.Create;
  try
    Recall(User, Own, Settings, Added, Known);
    Former := DefaultSettings;
    Check((Settings.Folder = '') and (Settings.Build = Former.Build) and (Added.Count + Known.Count = 0),
      'first start');
    { As 0.30.0 left it beside the program. }
    Lines.Text := '[Launcher]'#13#10'Folder=C:\old'#13#10'Size=1280x960'#13#10'PlayerName=Ben'#13#10 +
      '[Folders]'#13#10'Count=1'#13#10'0=C:\added';
    Lines.SaveToFile(Own);
    Recall(User, Own, Settings, Added, Known);
    Check((Settings.Folder = 'C:\old') and (Settings.Width = 1280) and (Settings.PlayerName = 'Ben'),
      'settings of 0.30.0');
    Check((Added.Text = 'C:\added'#13#10) and (Known.Text = 'C:\old'#13#10), 'games of 0.30.0');
    Known.Add('C:\new');
    Check(Remember(User, Own, Settings, Added, Known) and FileExists(User), 'saved for the user');
    { Another copy of the launcher. }
    Recall(User, Base + '\other\LAUNCHER.INI', Settings, Added, Known);
    Check((Settings.Folder = 'C:\old') and (Settings.Width = 1280) and (Added.Count = 1) and (Known.Count = 2),
      'another copy knows the games');
    Check(Remember(User, Base + '\other\LAUNCHER.INI', Settings, Added, Known) and
      not DirectoryExists(Base + '\other'), 'another copy leaves no file');
    { Two copies with their own files: the newer one has the settings, the games add up. }
    Lines.Text := '[Launcher]'#13#10'Folder=C:\second'#13#10'Size=800x600';
    Lines.SaveToFile(Own);
    Age(User, Now - 2);
    Age(Own, Now - 1);
    Recall(User, Own, Settings, Added, Known);
    Check((Settings.Folder = 'C:\second') and (Settings.Width = 800) and (Added.Count = 1) and (Known.Count = 3),
      'newer settings beside the program');
    Age(Own, Now - 3);
    Recall(User, Own, Settings, Added, Known);
    Check((Settings.Folder = 'C:\old') and (Settings.Width = 1280) and (Known.Count = 3), 'newer settings of the user');
    { A launcher that is still open does not drop what another one has installed. }
    Known.Clear;
    Known.Add('C:\third');
    Remember(User, Own, Settings, Added, Known);
    Recall(User, Own, Settings, Added, Known);
    Check((Known[0] = 'C:\third') and (Known.IndexOf('C:\new') > 0), 'games of two open launchers');
    { Without a profile the file beside the program is all there is. }
    SysUtils.DeleteFile(Own);
    Settings.Folder := 'C:\alone';
    Check(Remember('', Own, Settings, Added, Known) and FileExists(Own), 'saved without a profile');
    Recall('', Own, Settings, Added, Known);
    Check(Settings.Folder = 'C:\alone', 'read without a profile');
    Check(not Remember(Base + '\none\LAUNCHER.INI', '', Settings, Added, Known), 'nowhere to save');
    Check(not FileExists(User + '.new') and not FileExists(Own + '.new'), 'no half files');
  finally
    Lines.Free;
    Known.Free;
    Added.Free;
    RemoveTree(Base);
  end;
end;

{ Where a game went, and which one to offer. }
procedure CheckMoves;
var
  Buffer: array[0..MAX_PATH] of Char;
  Base: string;
  Added, Known, Found: TStringList;
  Games: TGames;

  procedure MakeGame(const Folder: string);
  begin
    ForceDirectories(Folder + '\DATA');
    with TFileStream.Create(Folder + '\' + Builds[gbPlus].FileName, fmCreate) do Free;
  end;

  procedure Find;
  begin
    Found.Clear;
    FindFolders(Base + '\launcher', Base + '\launcher', Added, Known, Found);
  end;

begin
  GetTempPath(SizeOf(Buffer), Buffer);
  Base := WithSlash(Buffer) + 'launchmoves' + IntToStr(GetCurrentProcessId);
  Added := TStringList.Create;
  Known := TStringList.Create;
  Found := TStringList.Create;
  try
    ForceDirectories(Base + '\launcher');
    MakeGame(Base + '\games\one');
    Known.Add(Base + '\games\one');
    Known.Add(Base + '\gone\two');
    Known.Add('Q:\unplugged\three');
    Find;
    Check(Found.Text = Base + '\games\one'#13#10, 'known game far from the launcher');
    RenameFile(Base + '\games\one', Base + '\games\renamed');
    Find;
    Check(Found.Text = Base + '\games\renamed'#13#10, 'renamed game');
    RemoveTree(Base + '\games\renamed');
    Find;
    Check(Found.Count = 0, 'deleted game');
    Check(not IsGame(Base + '\games\one') and not IsGame(''), 'no game');
  finally
    Found.Free;
    Known.Free;
    Added.Free;
    RemoveTree(Base);
  end;
  Check(BestGame(nil, 'C:\one', gbPlus) = -1, 'no best game');
  SetLength(Games, 3);
  Games[0].Folder := 'C:\games\half';
  Games[0].Builds := [gbPlus];
  Games[0].Missing[gbPlus] := 'GRAFIK';
  Games[1].Folder := 'D:\far';
  Games[1].Builds := [gbPlus];
  Games[2].Folder := 'C:\games\near';
  Games[2].Builds := [gbGerman32];
  Check(BestGame(Games, 'c:\Games\HALF', gbPlus) = 0, 'the chosen game, even if it is incomplete');
  Check(BestGame(Games, 'C:\games\gone', gbPlus) = 2, 'a game beside one that is gone');
  Check(BestGame(Games, 'E:\gone', gbPlus) = 1, 'a complete game');
  Check((BuildOf(Games[2], gbPlus) = gbGerman32) and (BuildOf(Games[1], gbGerman16) = gbPlus), 'a version it has');
  Games[1].Builds := [gbPlus, gbEnglish32];
  Games[1].Missing[gbPlus] := '';
  Games[1].Missing[gbEnglish32] := 'English game files';
  Check(BuildOf(Games[1], gbEnglish32) = gbPlus, 'prefers a usable build over a broken one');
end;

procedure CheckPaint;
const
  White = $FFFFFF;
var
  Sheet, Large, Raw: TSheet;
  Shape: TShape;
  Diff: TRect;
begin
  Sheet := TSheet.Create(20, 10);
  Large := TSheet.Create(40, 20);
  Raw := TSheet.CreateRaw(20, 10);
  Shape := TShape.Create;
  Shape.Box(2, 2, 10, 6, 0);
  Shape.Box(4, 4, 2, 2, 0, True);
  Shape.Draw(Sheet, White);
  Check((Sheet.Inks[2 * 20 + 2] = White) and (Sheet.Inks[2 * 20 + 1] = 0) and (Sheet.Inks[4 * 20 + 4] = 0) and
    (Sheet.Inks[7 * 20 + 11] = White) and (Sheet.Inks[8 * 20 + 11] = 0), 'a box with a hole');
  Shape.Clear;
  Shape.Box(14.5, 0, 3, 10, 0);
  Sheet.Clip := Rect(0, 5, 17, 10);
  Shape.Draw(Sheet, White);
  Check((Sheet.Inks[6 * 20 + 14] and $FF in [126..129]) and (Sheet.Inks[6 * 20 + 16] = White) and
    (Sheet.Inks[6 * 20 + 17] = 0) and (Sheet.Inks[4 * 20 + 16] = 0), 'half a pixel, and the clipping');
  { Far outside, as for a window that is smaller than its picture. }
  Sheet.Clip := Rect(0, 0, 20, 10);
  Sheet.Fill(Sheet.Clip, 0);
  Shape.Clear;
  Shape.Circle(10, 5, 500);
  Shape.Draw(Sheet, White, 128);
  Check((Sheet.Inks[0] and $FF in [126..129]) and (Sheet.Inks[0] = Sheet.Inks[199]), 'a shape larger than the sheet');
  Large.Fill(Rect(0, 0, 40, 20), $204060);
  Sheet.Fit(Large);
  Check((Sheet.Inks[0] = $204060) and (Sheet.Inks[199] = $204060), 'a picture made smaller');
  { Fast raw sheet, TakeFrom clipping, FillDWords, and Difference. }
  Raw.Fill(Rect(0, 0, 20, 10), $204060);
  Diff := Sheet.Difference(Raw, Rect(0, 0, 20, 10));
  Check(IsRectEmpty(Diff), 'identical sheets have empty difference');
  Raw.Fill(Rect(3, 2, 8, 5), $112233);
  Diff := Sheet.Difference(Raw, Rect(0, 0, 20, 10));
  Check((Diff.Left = 3) and (Diff.Top = 2) and (Diff.Right = 8) and (Diff.Bottom = 5), 'difference bounds');
  Sheet.TakeFrom(Raw, Rect(3, 2, 8, 5), 10, 4);
  Check((Sheet.Inks[4 * 20 + 10] = $112233) and (Sheet.Inks[6 * 20 + 14] = $112233) and
    (Sheet.Inks[4 * 20 + 9] = $204060), 'TakeFrom sub-rect');
  { Negative SrcArea.Left/Top shifts DestX/DestY symmetrically without pixel misalignment. }
  Sheet.Fill(Rect(0, 0, 20, 10), 0);
  Raw.Fill(Rect(0, 0, 20, 10), 0);
  Raw.Fill(Rect(0, 0, 4, 3), $445566);
  Sheet.TakeFrom(Raw, Rect(-2, -1, 4, 3), 2, 1);
  Check((Sheet.Inks[2 * 20 + 4] = $445566) and (Sheet.Inks[1 * 20 + 2] = 0) and
    (Sheet.Inks[4 * 20 + 7] = $445566) and (Sheet.Inks[4 * 20 + 8] = 0), 'TakeFrom negative SrcArea');
  { PrintBox with zero/negative width or empty text never crashes; Fitting Path never emits four dots. }
  LoadFont;
  Check(PrintBox(Sheet, tsText, White, 0, 0, 0, 'hello') = 0, 'PrintBox zero width');
  Check(PrintBox(Sheet, tsText, White, 0, 0, -5, 'hello') = 0, 'PrintBox negative width');
  Check(Pos('....', Fitting(tsSmall, 'C:\very\long\path\to\holiday\island\game', 45, True)) = 0,
    'Fitting path no 4 dots');
  { PrintStub tolerates non-ASCII characters in barcode text safely. }
  PrintStub(Sheet, 100, 0, 0, ikCoral, ikInk, 'OK', '', '32'#228#246, -1, False);
  Raw.Free;
  Shape.Free;
  Large.Free;
  Sheet.Free;
end;

procedure CheckTunnel;
var
  Buffer: array[0..MAX_PATH] of Char;
  Name, Code: string;
  Lines: TStringList;
begin
  Code := 'tc' + StringOfChar('A', 60) + '-_9';
  Check(InviteCode(Code) = Code, 'invite code');
  Check(InviteCode('My code: "' + Code + '".'#13#10) = Code, 'invite code in a message');
  Check((InviteCode('') = '') and (InviteCode('tcABC') = '') and (InviteCode('x' + Code) = ''), 'no invite code');
  Check(InviteCode('--key=' + Code) = Code, 'invite code without an option');
  Check(InviteCode(Code + StringOfChar('A', 2000)) = '', 'endless invite code');
  Check(LastLine('a'#10'2026/12/24 12:17:55 no network'#10'# ended'#10#10) = 'no network', 'last line');
  Check(LastLine('/usr/bin/tailcat/bin: not found'#10) = '/usr/bin/tailcat/bin: not found',
    'last line preserves paths');
  Check(LastLine('') = '', 'no last line');
  GetTempPath(SizeOf(Buffer), Buffer);
  Name := WithSlash(Buffer) + 'launchcheck' + IntToStr(GetCurrentProcessId) + '.txt';
  Lines := TStringList.Create;
  Lines.SaveToFile(Name);
  Check(Sha256(Name) = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855', 'SHA-256 of nothing');
  Lines.Text := 'abc';
  Lines.SaveToFile(Name);
  Check(Sha256(Name) = '552bab6864c7a7b69a502ed1854b9245c0e1a30f008aaa0b281da62585fdb025', 'SHA-256');
  Lines.Free;
  SysUtils.DeleteFile(Name);
end;

procedure MakeFile(const Name: string; Bytes: Integer);
var
  Stream: TFileStream;
begin
  ForceDirectories(ExtractFileDir(Name));
  Stream := TFileStream.Create(Name, fmCreate);
  Stream.Size := Bytes;
  Stream.Free;
end;

{ The kind of source Path makes, or -1. }
function SourceKind(const Path: string): Integer;
var
  Source: TAssetSource;
begin
  Result := -1;
  try
    Source := TAssetSource.Create(Path);
    Result := Ord(Source.Kind);
    Source.Free;
  except
    on Exception do;
  end;
end;

{ A CD image with two files. Sectors cuts it off. }
procedure MakeImage(const Name: string; Sectors: Integer);
const
  SectorBytes = 2048;
var
  Image: array[0..22 * SectorBytes + SectorBytes - 1] of Char;
  Stream: TFileStream;

  { Name is '' for the root folder's own record. }
  procedure Entry(At: Integer; const Name: string; Sector, Size: Integer; Folder: Boolean);
  begin
    Image[At] := Char(34 + Length(Name) + Ord(Odd(Length(Name))));
    PInteger(@Image[At + 2])^ := Sector;
    PInteger(@Image[At + 10])^ := Size;
    Image[At + 25] := Char(2 * Ord(Folder));
    Image[At + 32] := Char(Length(Name));
    if Name <> '' then Move(Name[1], Image[At + 33], Length(Name));
  end;

begin
  FillChar(Image, SizeOf(Image), 0);
  Move(PChar(#1'CD001')^, Image[16 * SectorBytes], 6);
  Entry(16 * SectorBytes + 156, '', 18, SectorBytes, True);
  Entry(18 * SectorBytes, 'DATA', 19, SectorBytes, True);
  Entry(18 * SectorBytes + 38, 'TEXTE', 20, SectorBytes, True);
  Entry(19 * SectorBytes, 'MODATYP.DAT;1', 21, MarkSizes[atRules], False);
  Entry(20 * SectorBytes, 'START.TXT;1', 22, 5, False);
  ForceDirectories(ExtractFileDir(Name));
  Stream := TFileStream.Create(Name, fmCreate);
  Stream.WriteBuffer(Image, Sectors * SectorBytes);
  Stream.Free;
end;

{ Difference of brightness as in WCAG 2: 4.5 is enough for small text. }
function Contrast(Ink, Paper: TInk): Double;

  function Light(Ink: TInk): Double;
  const
    Weights: array[0..2] of Double = (0.0722, 0.7152, 0.2126);
  var
    I: Integer;
    Part: Double;
  begin
    Result := 0;
    for I := 0 to 2 do
    begin
      Part := (Ink shr (8 * I) and $FF) / 255;
      if Part <= 0.03928 then Part := Part / 12.92 else Part := Exp(Ln((Part + 0.055) / 1.055) * 2.4);
      Result := Result + Weights[I] * Part;
    end;
  end;

var
  A, B: Double;
begin
  A := Light(Ink) + 0.05;
  B := Light(Paper) + 0.05;
  if A > B then Result := A / B else Result := B / A;
end;

procedure CheckInks;
begin
  Check(Abs(Contrast(ikFoam, 0) - 21) < 0.01, 'contrast of black and white');
  Check((Contrast(ikSoft, ikFoam) >= 4.5) and (Contrast(ikSoft, ikSand) >= 4.5) and (Contrast(ikSoft,
    ikSandDeep) >= 4.5) and
    (Contrast(ikDeep, ikSand) >= 4.5) and (Contrast(ikDeep, ikSun) >= 4.5), 'labels can be read');
  Check((Contrast(ikCoralDeep, ikFoam) >= 4.5) and (Contrast(ikCoralDeep, ikSand) >= 4.5) and
    (Contrast(ikInk, ikCoral) >= 4.5) and (Contrast(ikInk, ikSun) >= 4.5) and (Contrast(ikInk, ikLagoon) >= 4.5),
    'errors and the main button can be read');
end;

procedure CheckPrograms;
const
  Names: array[0..4] of string = ('HOLIDAYPLUS.EXE', 'HOLIDAY32E.EXE', 'HOLIDAY32X.EXE', 'HOLIDAY32.EXE',
    'WAVEMIX.DLL');
  { 2020 as a DOS date. }
  Oldest = (2020 - 1980) shl 25;
var
  I: Integer;
  Stream: TMemoryStream;
begin
  Stream := TMemoryStream.Create;
  Check(BuildTime(Stream) = 0, 'build time of nothing');
  for I := Low(Names) to High(Names) do
  begin
    Stream.LoadFromFile(Names[I]);
    Check(BuildTime(Stream) > Oldest, 'build time of ' + Names[I]);
    Stream.Size := 1000;
    Check(BuildTime(Stream) = 0, 'build time of half of ' + Names[I]);
  end;
  Stream.Free;
end;

procedure CheckData;
const
  Folders: array[0..6] of string = ('TEXTE', 'SZENARIO', 'FILMHI', 'GRAFIK', 'MAPS', 'SPRADEU1', 'SOUND');
var
  Buffer: array[0..MAX_PATH] of Char;
  Base, Game: string;
  I: Integer;
  Asset: TAssetType;
  Added, Known, Found: TStringList;
  Installer: TInstaller;
  Info: TGame;
begin
  GetTempPath(SizeOf(Buffer), Buffer);
  Base := WithSlash(Buffer) + 'launchcheck' + IntToStr(GetCurrentProcessId);
  Game := Base + '\one\game';
  Added := TStringList.Create;
  Known := TStringList.Create;
  Found := TStringList.Create;
  Installer := TInstaller.Create;
  try
    { The German CD's files without setup.dat. }
    for I := Low(Folders) to High(Folders) do ForceDirectories(Game + '\' + Folders[I]);
    for Asset := Low(TAssetType) to High(TAssetType) do MakeFile(Game + '\' + MarkNames[Asset], MarkSizes[Asset]);
    MakeFile(Game + '\TEXTE\START.TXT', 5);
    for I := 0 to 1 do MakeFile(Game + '\' + Builds[TBuild(I)].FileName, 9);
    Check(MissingPart(Game, gbPlus) = 'WAVEMIX.DLL', 'missing WAVEMIX.DLL');
    MakeFile(Game + '\WAVEMIX.DLL', 9);
    Check(MissingPart(Game, gbPlus) = 'GRAFIK\FONT.BMP', 'a copy that stopped halfway');
    MakeFile(Game + '\GRAFIK\FONT.BMP', 9);
    Check(MissingPart(Game, gbPlus) = '', 'game without setup.dat');
    PrepareFolder(Game);
    Check(FileExists(Game + '\setup.dat') and (MissingPart(Game, gbPlus) = ''), 'made setup.dat');
    Check(DataTitle(GameData(Game)) = 'German CD', 'German data');
    Check(HasLanguage(Game, gbPlus, True) and not HasLanguage(Game, gbPlus, False), 'German CD on the LAN');
    Check(HasLanguage(Game, gbPlus, True) and not HasLanguage(Game, gbEnglish32, True), 'German CD and builds');
    Check(Fits(GameData(Game), gbGerman32) and not Fits(GameData(Game), gbEnglish32), 'classic of the German CD');
    Check(HasLanguage(Game, gbGerman32, True) and not HasLanguage(Game, gbGerman32, False), 'German classic language');
    MakeFile(Game + '\HOLIDAY32E.EXE', 9);
    Check(MissingPart(Game, gbEnglish32) = 'English game files', 'English classic and the German CD');
    Check(SourceKind(Game) = Ord(skGerman), 'German source');
    Check(SourceKind(Game + '\TEXTE') = Ord(skGerman), 'source from a subfolder');
    { Another edition of the CD. }
    MakeFile(Game + '\' + MarkNames[atRules], 1700);
    Check((DataTitle(GameData(Game)) = 'German CD') and (SourceKind(Game) = Ord(skGerman)), 'another German edition');
    MakeFile(Game + '\' + MarkNames[atRules], MarkSizes[atRules]);
    Check(SourceKind(Base + '\one') = Ord(skGerman), 'source from the folder above');
    Check(SourceKind(Base) = -1, 'no source');
    MakeImage(Base + '\cd.iso', 23);
    Check(SourceKind(Base + '\cd.iso') = Ord(skGerman), 'image');
    MakeImage(Base + '\cd.iso', 22);
    Check(SourceKind(Base + '\cd.iso') = -1, 'an image that is cut off');
    SysUtils.DeleteFile(Base + '\cd.iso');
    { The lower quality alone is enough. }
    RenameFile(Game + '\SOUND', Game + '\SOUNDLO');
    MakeFile(Game + '\SOUNDLO\BREMS8B.WAV', 18482);
    Check((MissingPart(Game, gbPlus) = '') and (DataTitle(GameData(Game)) = 'German CD'), 'low quality sound');
    RenameFile(Game + '\SOUNDLO', Game + '\SOUND');
    MakeFile(Game + '\' + MarkNames[atSound], MarkSizes[atSound]);
    Installer.Offer(Game);
    Installer.Offer(Base);
    Check((Installer.SourcePath(skGerman) = Game) and not Installer.Complete, 'offered source');
    Check((Installer.ShortName(AllAssets) = 'german') and (Installer.ShortName([atMusic]) = 'mixed') and
      (Installer.ShortName([]) = 'free'), 'folder names');
    { Game has neither movies nor maps, so a whole copy found later replaces it, and not the other way round. }
    for Asset := Low(TAssetType) to High(TAssetType) do MakeFile(Base + '\whole\' + MarkNames[Asset], MarkSizes[Asset]);
    MakeFile(Base + '\whole\TEXTE\START.TXT', 5);
    MakeFile(Base + '\whole\GRAFIK\FONT.BMP', 5);
    MakeFile(Base + '\whole\FILMHI\TITEL.AVI', 5);
    MakeFile(Base + '\whole\MAPS\TUTORIAL.MAP', 5);
    Installer.Offer(Base + '\whole');
    Check(Installer.SourcePath(skGerman) = Base + '\whole', 'a whole source replaces half a copy');
    Installer.Offer(Game);
    Check(Installer.SourcePath(skGerman) = Base + '\whole', 'a whole source stays');
    RemoveTree(Base + '\whole');
    Installer.Remove(skGerman);
    { English, with German speech from elsewhere. }
    MakeFile(Game + '\UPGRADE\SZENARIO.TXT', 5);
    ForceDirectories(Game + '\SPRACHE1');
    Check(DataTitle(GameData(Game)) = 'English CD', 'English data');
    Check(HasLanguage(Game, gbPlus, False) and not HasLanguage(Game, gbPlus, True),
      'German speech without German texts');
    Check(SourceKind(Game) = Ord(skEnglish), 'English source');
    MakeFile(Game + '\DEUTSCH\START.TXT', 5);
    Check(DataTitle(GameData(Game)) = 'both CDs', 'data of both CDs');
    Check(HasLanguage(Game, gbPlus, False) and HasLanguage(Game, gbPlus, True), 'two languages');
    Check(Fits(GameData(Game), gbEnglish32) and not Fits(GameData(Game), gbGerman32), 'classic of the English CD');
    Check(HasLanguage(Game, gbEnglish32, False) and not HasLanguage(Game, gbEnglish32, True),
      'English classic language');
    Check(SourceKind(Game) = Ord(skEnglish), 'source of both CDs');
    Installer.Add(Game);
    Check(Installer.Languages(AllAssets) = 'English, Deutsch', 'languages of a copy of both CDs');
    { A mix, then only free files. }
    MakeFile(Game + '\' + MarkNames[atMusic], 100);
    Check(DataTitle(GameData(Game)) = 'original and free mixed', 'mixed data');
    Check(Pos('Music', DataDetails(GameData(Game))) = 0, 'mixed details');
    Check(SourceKind(Game) = -1, 'a mix is no source');
    for Asset := Low(TAssetType) to High(TAssetType) do MakeFile(Game + '\' + MarkNames[Asset], 100);
    Check(DataTitle(GameData(Game)) = 'free assets', 'free data');
    Check((MissingPart(Game, gbPlus) = '') and (MissingPart(Game, gbEnglish32) = '') and
      not Fits(GameData(Game), gbGerman32), 'classic with free assets');
    Check(SourceKind(Game) = Ord(skFree), 'free source');
    SysUtils.DeleteFile(Game + '\' + MarkNames[atMusic]);
    Check((DataTitle(GameData(Game)) = 'incomplete') and (MissingPart(Game, gbPlus) = MarkNames[atMusic]),
      'incomplete data');
    { The original installer leaves files on the CD. }
    MakeFile(Base + '\two\setup.dat', 0);
    with TStringList.Create do
    try
      Text := Base + '\one\game\'#13#10'1'#13#10'1'#13#10'H'#13#10'H';
      SaveToFile(Base + '\two\setup.dat');
    finally
      Free;
    end;
    MakeFile(Base + '\two\HOLIDAY.EXE', EnglishRetailBytes);
    MakeFile(Base + '\two\WAVEMIX.DLL', 9);
    Check(MissingPart(Base + '\two', gbGerman16) = 'MAPS', 'files on the CD');
    Check(BuildTitle(Base + '\two', gbGerman16) = '16-bit Classic, English', 'English retail program');
    Check(HasLanguage(Base + '\two', gbGerman16, False) and not HasLanguage(Base + '\two', gbGerman16, True),
      'English retail language');
    MakeFile(Base + '\two\HOLIDAY.EXE', JapaneseRetailBytes);
    Check((BuildTitle(Base + '\two', gbGerman16) = '16-bit Classic, English') and
      HasLanguage(Base + '\two', gbGerman16, False), 'the program of the Japanese CD');
    MakeFile(Base + '\two\HOLIDAY.EXE', ExpandedRetailBytes);
    Check((BuildTitle(Base + '\two', gbGerman16) = '16-bit Classic, German expanded') and
      HasLanguage(Base + '\two', gbGerman16, True), 'the program of the expanded German CD');
    { Games of 0.26.0 and 0.30.0 whose program had another name. }
    MakeFile(Base + '\lan\' + OldPrograms[0], 9);
    MakeFile(Base + '\lan\setup.dat', 9);
    MakeFile(Base + '\hd\' + OldPrograms[1], 9);
    MakeFile(Base + '\hd\setup.dat', 9);
    Check(HasOldProgram(Base + '\hd') and not HasOldProgram(Game), 'program with an old name');
    Added.Add(Base + '\one');
    Known.Add(Game);
    FindFolders(Base, Base, Added, Known, Found);
    Check((Found.Count = 4) and (Found.IndexOf(Base + '\hd') >= 0) and (Found.IndexOf(Base + '\lan') >= 0) and
      (Found.IndexOf(Game) >= 0) and (Found.IndexOf(Base + '\two') >= 0), 'found folders');
    { Once read, the window asks no more. }
    MakeFile(Game + '\' + MarkNames[atMusic], 100);
    Check(HasGameData(Game) and not HasGameData(Base + '\two') and not HasGameData(Game + Unfinished),
      'game data check');
    Info := Survey(Game);
    Check((Info.Builds = [gbPlus, gbEnglish32]) and (Info.Missing[gbPlus] = '') and (Info.Missing[gbEnglish32] = '') and
      (Info.Missing[gbGerman16] <> '') and (gbPlus in Info.English) and (gbPlus in Info.German) and
        (Info.Data.Original = []) and
      (Info.Titles[gbPlus] = 'Plus') and (Info.Protocol = ''), 'survey');
    { An installation without programs, from a source that was opened elsewhere. }
    Check(Installer.Accept(TAssetSource.Create(Game)) and (Installer.SourcePath(skFree) = Game), 'accepted source');
    Check(not Installer.Accept(TAssetSource.Create(Game)), 'the same source again');
    Check(Installer.Accept(TAssetSource.Create(Game), True), 'the player chose the same source again');
    { Is16BitNE distinguishes 16-bit NE from PE and junk files. }
    Check(not Is16BitNE('HOLIDAYPLUS.EXE'), 'PE is not 16-bit NE');
    with TFileStream.Create(Base + '\ne.dll', fmCreate) do
    try
      Size := 128;
      Position := 0;
      WriteBuffer(PChar('MZ')^, 2);
      Position := $3C;
      I := $40;
      WriteBuffer(I, 4);
      Position := $40;
      WriteBuffer(PChar('NE')^, 2);
    finally
      Free;
    end;
    Check(Is16BitNE(Base + '\ne.dll'), 'synthetic NE detected');
    { RemoveTree deletes read-only files inside read-only subdirectories. }
    MakeFile(Base + '\ro\sub\file.txt', 5);
    SetFileAttributes(PChar(Base + '\ro\sub\file.txt'), FILE_ATTRIBUTE_READONLY);
    SetFileAttributes(PChar(Base + '\ro\sub'), FILE_ATTRIBUTE_READONLY);
    RemoveTree(Base + '\ro');
    Check(not DirectoryExists(Base + '\ro'), 'RemoveTree clears read-only subdirs');
  finally
    Installer.Free;
    Found.Free;
    Known.Free;
    Added.Free;
    RemoveTree(Base);
  end;
  Check(not DirectoryExists(Base), 'removed folder');
end;

type
  { Stops an installation halfway. }
  TBrake = class
    Last: Integer;
    function Progress(Percent: Integer; const FileName: string): Boolean;
  end;

function TBrake.Progress(Percent: Integer; const FileName: string): Boolean;
begin
  Last := Percent;
  Result := Percent < 50;
end;

{ Lets it finish. }
type
  TQuiet = class
    function Progress(Percent: Integer; const FileName: string): Boolean;
  end;

function TQuiet.Progress(Percent: Integer; const FileName: string): Boolean;
begin
  Result := True;
end;

procedure MakeSource(const Folder: string; Free: Boolean);
const
  Movies: array[0..23] of string = ('ABENDE', 'ABGELD', 'ABKING', 'ABLEUTE', 'ABLUXUS', 'ABOEKO', 'ABPLEITE',
    'ABSURFER',
    'HAITAUCH', 'MISS', 'OEL', 'PIRANHAS', 'PLEITE', 'RATTEN', 'SAUFBIER', 'SPRENG', 'TITEL', 'TENNIS', 'ABFRIES',
      'ABCAMPER',
    'ABBBONLY', 'ABPRWUND', 'ABHURRY', 'ABCHALLE');
var
  I: Integer;
  Asset: TAssetType;
begin
  MakeFile(Folder + '\TEXTE\START.TXT', 5);
  MakeFile(Folder + '\GRAFIK\FONT.BMP', 5);
  MakeFile(Folder + '\MAPS\TUTORIAL.MAP', 5);
  MakeFile(Folder + '\MUSIK\HOLIDAY.MID', 5);
  MakeFile(Folder + '\SZENARIO\GELD.HIS', 5);
  for I := Low(Movies) to High(Movies) do MakeFile(Folder + '\FILMHI\' + Movies[I] + '.AVI', 5);
  { Some of the files above mark a type, by their size. }
  for Asset := Low(TAssetType) to High(TAssetType) do
    if Free then MakeFile(Folder + '\' + MarkNames[Asset], 100)
    else MakeFile(Folder + '\' + MarkNames[Asset], MarkSizes[Asset]);
  if not Free then Exit;
  MakeFile(Folder + '\UPGRADE\DATWIN1D.BMP', 5);
  MakeFile(Folder + '\UPGRADE\SZENARIO.TXT', 5);
  MakeFile(Folder + '\DEUTSCH\START.TXT', 5);
  MakeFile(Folder + '\SPRACHE1\ALARM.WAV', 5);
end;

procedure AddTestPrograms(const Folder: string);
begin
  MakeFile(Folder + '\HOLIDAYPLUS.EXE', 9);
  MakeFile(Folder + '\WAVEMIX.DLL', 9);
end;

procedure AddNoPrograms(const Folder: string);
begin
end;

{ The choice of original and free files on the Play page. }
procedure CheckMixes;
const
  { As in the setup of a player who has the German CD and the free version. }
  Mixed = [atMovies, atSpeech, atRules];
var
  Buffer: array[0..MAX_PATH] of Char;
  Base, Lack: string;
  Installer: TInstaller;
  Games: TGames;
  Brake: TBrake;
  I, Game: Integer;
  Added, Known, Found: TStringList;
  Failed: Boolean;
  Quiet: TQuiet;

  { A source with every file that an installation needs. }
  function Choice(Original: TAssetTypes; Build: TBuild = gbPlus; German: Boolean = True): TChoice;
  begin
    Result := Installer.Choose(Games, 0, Original, Build, German, Game, Lack);
  end;

  { '' or why the installation failed. }
  function Install(const Name: string; Original: TAssetTypes; Progress: TInstallProgress): string;
  begin
    Result := '';
    try
      Installer.Install('', Base + '\play\' + Name, Original, Progress);
    except
      on EAbort do Result := 'stopped';
      on E: Exception do Result := E.Message;
    end;
  end;

begin
  GetTempPath(SizeOf(Buffer), Buffer);
  Base := WithSlash(Buffer) + 'launchmix' + IntToStr(GetCurrentProcessId);
  Installer := TInstaller.Create;
  Installer.AddPrograms := AddTestPrograms;
  Brake := TBrake.Create;
  Quiet := TQuiet.Create;
  Added := TStringList.Create;
  Known := TStringList.Create;
  Found := TStringList.Create;
  try
    MakeSource(Base + '\cd', False);
    MakeSource(Base + '\free', True);
    { Two games: the German CD, and a mix. }
    SetLength(Games, 2);
    for I := 0 to 1 do
    begin
      Games[I].Folder := Base + '\play\' + IntToStr(I);
      Games[I].Builds := [gbPlus];
      Games[I].German := [gbPlus];
      Games[I].Data.German := True;
    end;
    Include(Games[0].Builds, gbGerman32);
    Include(Games[0].German, gbGerman32);
    Games[0].Data.Original := AllAssets;
    Games[1].Data.English := True;
    Games[1].Data.Original := Mixed;
    Games[1].Data.Free := AllAssets - Mixed;
    { What is installed needs no source. }
    Check((Choice(AllAssets) = chInstalled) and (Game = 0), 'mix: the original game is installed');
    Check((Choice(Mixed) = chInstalled) and (Game = 1), 'mix: this mix is installed');
    Check((Choice(AllAssets, gbGerman32) = chInstalled) and (Game = 0), 'mix: with the classic program');
    Check((Choice(Mixed, gbGerman32) = chInstalled) and (Game = 1), 'mix: one that the classic program cannot use');
    { The sources that are missing. }
    Check(Choice([]) = chNoFree, 'mix: no free files');
    Check(Choice([atMovies]) = chNoOriginal, 'mix: no CD');
    Installer.Add(Base + '\cd');
    Check(Choice([atMovies]) = chNoFree, 'mix: a CD, but no free files');
    Installer.Remove(skGerman);
    Installer.Add(Base + '\free');
    Check(Choice([atMovies]) = chNoOriginal, 'mix: free files, but no CD');
    Check((Choice([]) = chNew) and (Installer.Bytes > 0), 'mix: the free version can be installed');
    { A game in the other language is better than none, and no reason against a new one in this language. }
    Check((Choice(AllAssets, gbPlus, False) = chInstalled) and (Game = 0), 'mix: German is better than nothing');
    Installer.Add(Base + '\cd');
    Check((Choice(AllAssets, gbPlus, False) = chInstalled) and (Game = 0), 'mix: the German CD speaks no English');
    Check(Choice([atMovies], gbPlus, False) = chNew, 'mix: free texts speak English');
    Check(Choice([atMovies]) = chNew, 'mix: this one can be installed');
    { A game that is not whole does not count. }
    Games[1].Missing[gbPlus] := 'MAPS';
    Check(Choice(Mixed) = chNew, 'mix: half a game does not count');
    Games[1].Missing[gbPlus] := '';
    Exclude(Games[1].Data.Free, atMusic);
    Check(Choice(Mixed) = chNew, 'mix: a game without its music does not count');
    { A stopped installation leaves nothing, and nothing that looks like a game. }
    Known.Add(Base + '\play\mine');
    Check((Install('stopped', [atMovies], Brake.Progress) = 'stopped') and (Brake.Last >= 50), 'mix: stopped');
    Check(not DirectoryExists(Base + '\play\stopped') and not DirectoryExists(Base + '\play\stopped' + Unfinished) and
      not FileExists(Base + '\play\stopped.lock'), 'mix: a stopped installation leaves nothing');
    Installer.AddPrograms := AddNoPrograms;
    Check(Pos('HOLIDAYPLUS.EXE', Install('failed', [atMovies], Quiet.Progress)) > 0, 'mix: failed');
    Check(not DirectoryExists(Base + '\play\failed') and not DirectoryExists(Base + '\play\failed' + Unfinished),
      'mix: a failed installation leaves nothing');
    Installer.AddPrograms := AddTestPrograms;
    { One that was killed, with everything a game has but its name. }
    MakeSource(Base + '\play\killed' + Unfinished, True);
    AddTestPrograms(Base + '\play\killed' + Unfinished);
    MakeFile(Base + '\play\killed' + Unfinished + '\OLD.TXT', 5);
    FindFolders(Base, Base, Added, Known, Found);
    Check(Found.Count = 0, 'mix: a killed installation is no game');
    { A whole one. The folders of other games stay as they are. }
    MakeFile(Base + '\play\mine\SAVE.HIS', 5);
    Check(Install('killed', [atMovies], Quiet.Progress) = '', 'mix: installed');
    Check(not DirectoryExists(Base + '\play\killed' + Unfinished) and not FileExists(Base + '\play\killed\OLD.TXT'),
      'mix: the rest of a killed installation is gone');
    FindFolders(Base, Base, Added, Known, Found);
    Check((Found.Count = 1) and (Found[0] = Base + '\play\killed'), 'mix: the new game is found');
    SetLength(Games, 3);
    Games[2] := Survey(Base + '\play\killed');
    Check((Choice([atMovies]) = chInstalled) and (Game = 2), 'mix: and used the next time');
    Check((Choice([atMovies], gbPlus, False) = chInstalled) and (Game = 2), 'mix: also in English');
    Failed := Install('mine', [atMovies], Quiet.Progress) <> '';
    Check(Failed and FileExists(Base + '\play\mine\SAVE.HIS'), 'mix: never into a folder that is there');
    { Install rejects targets overlapping an active source; Problem validates sources without corrupting Choose Bytes. }
    try
      Installer.Install('', Base + '\cd', [atMovies], Quiet.Progress);
      Check(False, 'mix: rejects target overlapping source');
    except
      on Exception do;
    end;
    try
      Installer.Install('', Base + '\cd\sub', [atMovies], Quiet.Progress);
      Check(False, 'mix: rejects target inside source');
    except
      on Exception do;
    end;
    try
      Installer.Install('', Base + '\play\bad.part', [atMovies], Quiet.Progress);
      Check(False, 'mix: rejects .part target folder');
    except
      on Exception do;
    end;
    Check(Choice([atMovies], gbPlus, False) = chInstalled, 'mix: installed choice before Problem');
    Check(Installer.Problem('', [atMovies]) = '', 'mix: valid Problem with AddPrograms');
    Check(Choice([atMovies, atMusic], gbPlus, True) = chNew, 'mix: chNew sets Bytes');
    I := Installer.Bytes;
    Check(Installer.Problem(Base + '\cd', [atMovies]) <> '', 'mix: Problem rejects missing programs folder');
    Check(Installer.Bytes = I, 'mix: Problem does not corrupt Choose Bytes');
  finally
    Found.Free;
    Known.Free;
    Added.Free;
    Quiet.Free;
    Brake.Free;
    Installer.Free;
    RemoveTree(Base);
  end;
  Check(not DirectoryExists(Base), 'mix: removed folder');
end;

procedure MakeText(const Name, Text: string);
begin
  ForceDirectories(ExtractFileDir(Name));
  with TFileStream.Create(Name, fmCreate) do
  try
    WriteBuffer(Text[1], Length(Text));
  finally
    Free;
  end;
end;

{ A CD of 1997, whose texts name themselves in the language they are in. }
procedure MakeExpanded(const Folder: string; German: Boolean);
const
  Tables: array[0..3] of string = ('SZENARIO.TXT', 'SCHLUSS.TXT', 'SONSTIGE.TXT', 'HIGHSCO2.TXT');
  Marks: array[Boolean] of string = ('english', 'deutsch');
  Starts: array[Boolean] of string = ('A game by:', 'Ein Spiel von:');
var
  I: Integer;
begin
  MakeSource(Folder, False);
  MakeText(Folder + '\TEXTE\START.TXT', '1.0'#13#10 + Starts[German] + #13#10);
  MakeFile(Folder + '\UPGRADE\DATWIN1D.BMP', 5);
  for I := Low(Tables) to High(Tables) do MakeText(Folder + '\UPGRADE\' + Tables[I], Marks[German]);
  if German then MakeFile(Folder + '\SPRADEU1\ALARM.WAV', 5) else MakeFile(Folder + '\SPRACHE1\ALARM.WAV', 5);
end;

{ The CDs of 1996 and 1997 side by side, and which of them a game is made from. }
procedure CheckEditions;
const
  Languages: array[TEdition] of string = ('English, Deutsch', 'Deutsch', 'Deutsch', 'English');
  Names: array[TEdition] of string = ('original', 'german', 'german-expanded', 'english');
  CDs: array[TEdition] of string = ('both CDs', 'German CD', 'German expanded CD', 'English CD');
  { The CD of 1997 also has every file of the German game of 1996. }
  Classics: array[TEdition] of TBuilds = ([gbEnglish32], [gbGerman32], [gbExpanded32, gbGerman32], [gbEnglish32]);
var
  Buffer: array[0..MAX_PATH] of Char;
  Base, Folder, Lack: string;
  Installer: TInstaller;
  Quiet: TQuiet;
  Games: TGames;
  Edition: TEdition;
  Build: TBuild;
  Info: TGame;
  Game: Integer;
begin
  GetTempPath(SizeOf(Buffer), Buffer);
  Base := WithSlash(Buffer) + 'launched' + IntToStr(GetCurrentProcessId);
  Installer := TInstaller.Create;
  Installer.AddPrograms := AddTestPrograms;
  Quiet := TQuiet.Create;
  try
    MakeSource(Base + '\german', False);
    MakeText(Base + '\german\TEXTE\START.TXT', '1.0'#13#10'Ein Spiel von:'#13#10);
    MakeFile(Base + '\german\SPRADEU1\ALARM.WAV', 5);
    MakeExpanded(Base + '\expanded', True);
    MakeExpanded(Base + '\english', False);
    Check(Installer.Add(Base + '\german') = skGerman, 'edition: the German CD of 1996');
    Check(Installer.Add(Base + '\expanded') = skExpanded, 'edition: the German CD of 1997');
    Check((Installer.Languages(AllAssets) = 'Deutsch') and (Installer.ShortName(AllAssets) = 'german-expanded'),
      'edition: the newer German CD is the better one');
    Check(Installer.Add(Base + '\english') = skEnglish, 'edition: the English CD');
    SetLength(Games, Ord(High(TEdition)) + 1);
    for Edition := Low(TEdition) to High(TEdition) do
    begin
      Installer.Edition := Edition;
      Lack := 'edition ' + EditionNames[Edition] + ': ';
      Check(Installer.Languages(AllAssets) = Languages[Edition], Lack + 'languages');
      Check(Installer.ShortName(AllAssets) = Names[Edition], Lack + 'folder name');
      Check(Installer.Problem('', AllAssets) = '', Lack + Installer.Problem('', AllAssets));
      Folder := Base + '\play\' + Names[Edition];
      Installer.Install('', Folder, AllAssets, Quiet.Progress);
      for Build := gbPlus to gbGerman32 do MakeFile(Folder + '\' + Builds[Build].FileName, 9);
      Info := Survey(Folder);
      Games[Ord(Edition)] := Info;
      Check(DataTitle(Info.Data) = CDs[Edition], Lack + DataTitle(Info.Data));
      for Build := gbEnglish32 to gbGerman32 do
        Check((Info.Missing[Build] = '') = (Build in Classics[Edition]), Lack + Builds[Build].Title);
      Check(((gbPlus in Info.German) = (Edition <> edEnglish)) and
        ((gbPlus in Info.English) = (Edition in [edAll, edEnglish])), Lack + 'languages of the game');
      Check(FileExists(Folder + '\UPGRADE\SZENARIO.TXT') = (Edition <> edGerman), Lack + 'the scenarios of 1997');
      Check(FileExists(Folder + '\DEUTSCH\SZENARIO.TXT') = (Edition = edAll), Lack + 'a second language');
    end;
    { The German texts are those of the German CD, not a table with English rows. }
    with TFileStream.Create(Base + '\play\original\DEUTSCH\SZENARIO.TXT', fmOpenRead) do
    try
      SetLength(Lack, Size);
      ReadBuffer(Lack[1], Size);
    finally
      Free;
    end;
    Check(Lack = 'deutsch', 'edition: German scenarios');
    Check(GameName(Games[Ord(edExpanded)]) = 'Original, German expanded', 'edition: name of the game');
    { Each edition finds its own game, whatever language the window has. }
    for Edition := edGerman to edEnglish do
    begin
      Installer.Edition := Edition;
      Check((Installer.Choose(Games, 0, AllAssets, gbPlus, False, Game, Lack) = chInstalled) and (Game = Ord(Edition)),
        'edition ' + EditionNames[Edition] + ': installed');
    end;
    Installer.Edition := edExpanded;
    Check(Installer.Choose(Copy(Games, 0, 2), 0, AllAssets, gbPlus, True, Game, Lack) = chNew,
      'edition: another one is no substitute');
    Installer.Remove(skExpanded);
    Check(not Installer.HasOriginal and (Installer.Choose(nil, -1, AllAssets, gbPlus, True, Game, Lack) = chNoOriginal),
      'edition: without its CD');
    Installer.Edition := edAll;
    { The image of a CD with music has a file for each track. }
    MakeImage(Base + '\tracks\CD (Track 1).bin', 23);
    MakeFile(Base + '\tracks\CD (Track 2).bin', 2352);
    Check(SourceKind(Base + '\tracks') = -1, 'edition: which track has the files');
    MakeText(Base + '\tracks\CD.cue', 'FILE "CD (Track 1).bin" BINARY'#13#10'  TRACK 01 MODE1/2048'#13#10 +
      '    INDEX 01 00:00:00'#13#10'FILE "CD (Track 2).bin" BINARY'#13#10 +
      '  TRACK 02 AUDIO'#13#10'    INDEX 01 00:00:00'#13#10);
    Check(SourceKind(Base + '\tracks') = Ord(skGerman), 'edition: the folder of a cue sheet');
  finally
    Quiet.Free;
    Installer.Free;
    RemoveTree(Base);
  end;
end;

var
  Host, Guest, Third: TLobby;
  HostEars, GuestEars, ThirdEars: TEars;

procedure Run(Times: Integer);
begin
  while Times > 0 do
  begin
    Host.Tick;
    Guest.Tick;
    Third.Tick;
    Sleep(5);
    Dec(Times);
  end;
end;

{ Windows tries for two seconds before it reports that nobody listens. }
procedure RunWhileJoining;
var
  Start: DWORD;
begin
  Start := GetTickCount;
  while (Guest.State = lsJoining) and (GetTickCount - Start < 4000) do Run(1);
end;

{ Sends Data as a guest would and tells whether the host hung up. }
function HangsUp(const Data: string): Boolean;
var
  Socket: TSocket;
  Addr: TSockAddrIn;
  NonBlocking, Count: Integer;
  Buffer: array[0..1023] of Char;
begin
  Socket := WinSock.socket(AF_INET, SOCK_STREAM, 0);
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LobbyPort);
  Addr.sin_addr.S_addr := inet_addr('127.0.0.1');
  Check(connect(Socket, Addr, SizeOf(Addr)) = 0, 'raw connection');
  send(Socket, PChar(Data)^, Length(Data), 0);
  NonBlocking := 1;
  ioctlsocket(Socket, FIONBIO, NonBlocking);
  Run(10);
  repeat Count := recv(Socket, Buffer, SizeOf(Buffer), 0) until Count <= 0;
  Result := (Count = 0) or (WSAGetLastError <> WSAEWOULDBLOCK);
  closesocket(Socket);
  Run(10);
end;

procedure CheckProtocol;
var
  Protocol: string;
begin
  Protocol := LanProtocol('HOLIDAYPLUS.EXE');
  Check((Length(Protocol) = 8) and (Copy(Protocol, 1, 5) = 'HILAN') and (StrToIntDef(Copy(Protocol, 6, 3), 0) > 0),
    'LAN protocol');
  try
    LanProtocol('WAVEMIX.DLL');
    Check(False, 'protocol of another program');
  except
    on E: Exception do Check(Pos('WAVEMIX.DLL does not belong', E.Message) = 1, 'message for another program');
  end;
end;

procedure CheckLobby;
const
  Hello = 'HOLI1 0123ABCD Eve'#10;
begin
  Check(CleanText(#9' a'#13#10'b'#127' ', 9) = 'ab', 'clean text');
  Check(CleanText('abcdef', 3) = 'abc', 'text limit');
  Host.Host('Anna', '0123ABCD');
  Check(IsListening(LobbyPort), 'lobby port open');
  Guest.Join('127.0.0.1', 'Bert', '0123ABCD');
  Run(20);
  Check((Guest.State = lsJoined) and (Guest.PeerName = 'Anna') and (Host.PeerName = 'Bert'), 'greeting');
  Check(Length(Host.Found) = 0, 'own lobby not listed');
  Check(not Host.CanStart, 'no start before the guest is ready');
  Third.Join('127.0.0.1', 'Carl', '0123ABCD');
  Run(20);
  Check((Third.State = lsBrowsing) and (ThirdEars.Why = 'the game is full'), 'third player');
  Guest.Say('hello'#10'OPEN');
  Host.Say('hi');
  Run(10);
  Check((HostEars.Heard = 'helloOPEN') and (GuestEars.Heard = 'hi'), 'chat');
  { A host must not start a program here before this player agreed. }
  Host.GameStarted;
  Host.GameOpened;
  Run(10);
  Check(Guest.HostStarted and not GuestEars.Launched, 'no launch before Ready');
  Guest.SetReady(True);
  Run(10);
  Check(GuestEars.Launched, 'launch after Ready');
  Host.GameEnded;
  Run(10);
  Check(not Guest.HostStarted and not Guest.Ready and not Host.Ready, 'game ended');
  Guest.SetReady(True);
  Run(10);
  Check(Host.CanStart, 'second game');
  Guest.Leave;
  Run(10);
  Check(not Host.HasPeer and (Host.PeerAddress = '') and (HostEars.Why = 'left'), 'guest left');
  Check(HangsUp('GET / HTTP/1.0'#13#10), 'stranger');
  Check(HangsUp(StringOfChar('x', 400)), 'long line');
  Check(HangsUp('HOLI1 0123ABCD  '#10), 'empty name');
  Check(HangsUp('HOLI1 0123ABCDxBob'#10), 'malformed greeting without separator');
  Check(not HangsUp(Hello + 'PING'#10'READY 0'#10), 'known lines');
  Check(not HangsUp('HOLI1 0123ABCD Eve'#13#10'PING'#13#10'READY 1'#13#10), 'CRLF lines accepted');
  Check(HangsUp(Hello + 'READY 2'#10), 'invalid READY value rejected');
  Check(HangsUp(Hello + 'READY maybe'#10), 'non-numeric READY rejected');
  Check(not HangsUp(Hello + StringReplace(StringOfChar('P', 20), 'P', 'PING'#10, [rfReplaceAll]) + 'READY 1'#10),
    'PING burst tolerated');
  Check(HangsUp(Hello + 'OPEN'#10), 'a guest cannot open');
  Check(HangsUp(Hello + #0#1#2#10), 'control characters');
  Guest.Join('127.0.0.1', 'Bert', 'FFFFFFFF');
  Run(20);
  Guest.SetReady(True);
  Run(10);
  Check(Host.HasPeer and not Host.SameGame and not Host.CanStart, 'different protocols');
  Host.Leave;
  Run(10);
  Check((Guest.State = lsBrowsing) and (GuestEars.Why = 'the host left') and
    not Guest.LastWasJoining and (Guest.LastPeerName = 'Anna'), 'host left metadata');
  Guest.Join('127.0.0.1', 'Bert', '0123ABCD');
  RunWhileJoining;
  Check((Guest.State = lsBrowsing) and Guest.LastWasJoining, 'nobody hosts sets LastWasJoining');
  Host.Host('Anna', '0123ABCD', Loopback);
  Guest.Join('127.0.0.2', 'Bert', '0123ABCD');
  RunWhileJoining;
  Check(Guest.State = lsBrowsing, 'hidden lobby at another address');
  Guest.Join(Loopback, 'Bert', '0123ABCD');
  Run(20);
  Check(Guest.State = lsJoined, 'hidden lobby');
end;

{ A guest behind a firewall hears only answers. }
procedure CheckQuestion;
var
  Socket: TSocket;
  Addr: TSockAddrIn;
  Timeout, Size, Count: Integer;
  Buffer: array[0..255] of Char;
  Text: string;

  function Answer: string;
  var
    I: Integer;
  begin
    Text := 'HOLI? ';
    sendto(Socket, PChar(Text)^, Length(Text), 0, Addr, SizeOf(Addr));
    for I := 1 to 5 do
    begin
      Host.Tick;
      Sleep(5);
    end;
    Size := SizeOf(Addr);
    Count := recvfrom(Socket, Buffer, SizeOf(Buffer), 0, Addr, Size);
    if Count > 0 then SetString(Result, Buffer, Count) else Result := '';
  end;

begin
  Socket := WinSock.socket(AF_INET, SOCK_DGRAM, 0);
  Timeout := 300;
  setsockopt(Socket, SOL_SOCKET, SO_RCVTIMEO, @Timeout, SizeOf(Timeout));
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LobbyPort);
  Addr.sin_addr.S_addr := inet_addr('127.0.0.1');
  Check(Answer = '', 'no answer without a lobby');
  Host.Host('Anna', '0123ABCD');
  Text := Answer;
  Check((Copy(Text, 1, 8) = 'HOLI1 0 ') and (Copy(Text, 18, MaxInt) = 'Anna') and (ntohs(Addr.sin_port) = LobbyPort),
    'answer to a question');
  Host.Host('Anna', '0123ABCD', Loopback);
  Check(Answer = '', 'no answer from a hidden lobby');
  Host.Leave;
  closesocket(Socket);
end;

{ Calls of the launcher's own code that can wait for a disk, the registry, the network or another program. While
  Watching is on, those of the main thread are noted in Calls. }
const
  Watched: array[0..38] of string = ('CreateFileA', 'CreateFileW', 'ReadFile', 'WriteFile', 'FindFirstFileA',
    'GetFileAttributesA', 'GetFileAttributesExA', 'SetFileAttributesA', 'CreateDirectoryA', 'RemoveDirectoryA',
    'DeleteFileA', 'MoveFileA', 'MoveFileExA', 'CopyFileA', 'GetPrivateProfileStringA', 'WritePrivateProfileStringA',
    'GetDriveTypeA', 'GetLogicalDrives', 'GetVolumeInformationA', 'GetDiskFreeSpaceA', 'SearchPathA', 'LoadLibraryA',
    'CreateProcessA', 'WaitForSingleObject', 'Sleep', 'RegOpenKeyExA', 'RegCreateKeyExA', 'RegQueryValueExA',
    'ShellExecuteA', 'SHBrowseForFolder', 'socket', 'bind', 'send', 'sendto', 'recv', 'recvfrom', 'connect',
    'gethostbyname', 'gethostname');
  LastFileCall = 20; { in Watched }
  Libraries: array[0..3] of string = ('kernel32.dll', 'advapi32.dll', 'shell32.dll', 'wsock32.dll');
var
  Watching: Boolean;
  Calls: string;

procedure NoteCall(Index: Integer);
begin
  if Watching and (GetCurrentThreadId = MainThreadID) then Calls := Calls + ' ' + Watched[Index];
end;

{ Sends the calls through NoteCall: each one gets a few instructions that report it and go on to the function. }
procedure WatchCalls;
type
  TDetour = packed record
    PushAll: Word; { pushfd, pushad }
    LoadIndex: Byte;
    Index: Integer;
    LoadNote: Byte;
    Note: Pointer;
    CallNote: Word;
    PopAll: Word;
    Push: Byte;
    Target: Pointer;
    Return: Byte;
  end;
  TDetours = array[Low(Watched)..High(Watched)] of TDetour;
  TImport = packed record
    Names, Stamp, Forwarder, Library_, Entries: DWORD;
  end;
var
  Detours: ^TDetours;
  I, J: Integer;
  Header: PImageNtHeaders;
  Import: ^TImport;
  Entry: ^Pointer;
  Found: Integer;
  Old: DWORD;
begin
  Detours := VirtualAlloc(nil, SizeOf(TDetours), MEM_COMMIT, PAGE_EXECUTE_READWRITE);
  for I := Low(Watched) to High(Watched) do
    with Detours[I] do
    begin
      PushAll := $609C;
      LoadIndex := $B8;
      Index := I;
      LoadNote := $BA;
      Note := @NoteCall;
      CallNote := $D2FF;
      PopAll := $9D61;
      Push := $68;
      Return := $C3;
      Target := nil;
      for J := Low(Libraries) to High(Libraries) do
        if Target = nil then Target := GetProcAddress(GetModuleHandle(PChar(Libraries[J])), PChar(Watched[I]));
    end;
  Found := 0;
  Header := Pointer(HInstance + DWORD(PImageDosHeader(HInstance)._lfanew));
  Import := Pointer(HInstance + Header.OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT].VirtualAddress);
  while Import.Library_ <> 0 do
  begin
    Entry := Pointer(HInstance + Import.Entries);
    while Entry^ <> nil do
    begin
      for I := Low(Watched) to High(Watched) do
        if Entry^ = Detours[I].Target then
        begin
          VirtualProtect(Entry, SizeOf(Pointer), PAGE_READWRITE, Old);
          Entry^ := @Detours[I];
          Inc(Found);
          Break;
        end;
      Inc(Entry);
    end;
    Inc(Import);
  end;
  Check(Found >= 20, 'the watch over files, found ' + IntToStr(Found));
  Calls := '';
  Watching := True;
  FileExists('LAUNCHER.INI');
  Watching := False;
  Check(Pos('FindFirstFileA', Calls) + Pos('GetFileAttributesA', Calls) > 0, 'the watch over files');
end;

type
  TTimers = class
    Count: Integer;
    procedure Note(var Msg: TMsg; var Handled: Boolean);
  end;

procedure TTimers.Note(var Msg: TMsg; var Handled: Boolean);
begin
  if Msg.message = WM_TIMER then Inc(Count);
end;

{ The window in use: a click changes the picture once and at once, and waits for nothing. }
procedure CheckWindow;
const
  WM_MOUSELEAVE = $02A3;
var
  Base: string;
  Form: TMainForm;
  Timers: TTimers;
  Shot: TSheet;
  Whole: TRect;

  procedure Pump(Time: DWORD);
  var
    Start: DWORD;
  begin
    Start := GetTickCount;
    repeat
      Application.ProcessMessages;
      SleepEx(5, False);
    until GetTickCount - Start > Time;
  end;

  { Until no job and no timer is running. }
  procedure Settle;
  var
    Passes, Rounds: Integer;
  begin
    Rounds := 0;
    repeat
      Passes := Form.Passes;
      Timers.Count := 0;
      Pump(200);
      Inc(Rounds);
    until (Passes = Form.Passes) and (Timers.Count = 0) and Form.AtRest or (Rounds = 100);
    Check(Rounds < 100, 'a window at rest');
  end;

  { The first one in sight. }
  function Item(Kind: TFlatKind; const Caption: string): TFlat;
  var
    I: Integer;
  begin
    for I := 0 to Form.ComponentCount - 1 do
      if Form.Components[I] is TFlat then
      begin
        Result := TFlat(Form.Components[I]);
        if Result.Visible and (Result.Kind = Kind) and ((Caption = '') or (Result.Caption = Caption)) then Exit;
      end;
    raise Exception.Create('The window lacks ' + Caption);
  end;

  procedure Key(Code: Word);
  begin
    PostMessage(GetFocus, WM_KEYDOWN, Code, 0);
    PostMessage(GetFocus, WM_KEYUP, Code, 0);
    Pump(50);
  end;

  function OpenRoll: TRoll;
  var
    I: Integer;
  begin
    Result := nil;
    for I := 0 to Form.ComponentCount - 1 do
      if (Form.Components[I] is TRoll) and TRoll(Form.Components[I]).Visible then
      begin
        Result := TRoll(Form.Components[I]);
        Exit;
      end;
  end;

  { Down to the row with this text in the open list. }
  procedure GoDown(const Text: string);
  var
    I: Integer;
    List: TRoll;
  begin
    List := OpenRoll;
    Check(List <> nil, 'an open list');
    if List = nil then Exit;
    for I := 1 to List.Items.Count do
      if Pos(Text, List.Items[List.Selected]) = 0 then Key(VK_DOWN);
  end;

  procedure TakeWhole;
  begin
    Whole := Rect(0, 0, Desk.Width, Desk.Height);
    Shot.Free;
    Shot := TSheet.Create(Whole.Right, Whole.Bottom);
  end;

  { Since Shot. A partial drawing can round the edge of a shape differently, by one step of a color. }
  function Changed: Boolean;
  var
    I, Part: Integer;
  begin
    Result := True;
    for I := 0 to Desk.Width * Desk.Height - 1 do
      if Desk.Inks[I] <> Shot.Inks[I] then
        for Part := 0 to 2 do
          if Abs(Integer(Desk.Inks[I] shr (8 * Part) and $FF) - Integer(Shot.Inks[I] shr (8 * Part) and $FF)) > 1 then
            Exit;
    Result := False;
  end;

  { Passes is how often the picture may change: once when the button goes down, once when it goes up. Later tells
    whether the click starts something that reports after it. }
  procedure Click(Item: TFlat; Passes: Integer; const What: string; Later: Boolean = False);
  var
    Place, Before, TotalUs: Integer;
    Freq, T0, T1: Int64;
  begin
    Place := MakeLong(Px(Item.X + Item.W / 2), Px(Item.Y + Item.H / 2));
    Calls := '';
    Watching := True;
    Before := Form.Passes;
    SendMessage(Form.Handle, WM_MOUSEMOVE, 0, Place);
    Check(Form.Passes <= Before + 1, What + ': the mouse draws once');
    Before := Form.Passes;
    QueryPerformanceFrequency(Freq);
    QueryPerformanceCounter(T0);
    SendMessage(Form.Handle, WM_LBUTTONDOWN, MK_LBUTTON, Place);
    SendMessage(Form.Handle, WM_LBUTTONUP, 0, Place);
    QueryPerformanceCounter(T1);
    Watching := False;
    TotalUs := (T1 - T0) * 1000000 div Freq;
    if GetEnvironmentVariable('LAUNCHCHECK_PERF') <> '' then
      WriteLn(Format('  click %-24s total=%4dus', [What, TotalUs]));
    Check(Form.Passes = Before + Passes, Format('%s: drawn %d times', [What, Form.Passes - Before]));
    Check(Calls = '', What + ' waits for' + Calls);
    { The real mouse is elsewhere, and Windows would tell the window later. }
    SendMessage(Form.Handle, WM_MOUSELEAVE, 0, 0);
    Before := Form.Passes;
    Shot.Take(Desk, Whole);
    Pump(300);
    Check(Later or not Changed, Format('%s: drawn %d times more after it', [What, Form.Passes - Before]));
  end;

  { Measures an already-warm click over several repetitions and checks that its latency stays within 1 ms. }
  procedure CheckFastClick(Item: TFlat; const What: string; Reset: TFlat = nil);
  var
    I, Place, ResetPlace, Us, BestUs: Integer;
    Freq, T0, T1: Int64;
  begin
    QueryPerformanceFrequency(Freq);
    Place := MakeLong(Px(Item.X + Item.W / 2), Px(Item.Y + Item.H / 2));
    if Reset <> nil then ResetPlace := MakeLong(Px(Reset.X + Reset.W / 2), Px(Reset.Y + Reset.H / 2))
    else ResetPlace := 0;
    { Warm the target state once before timing. }
    SendMessage(Form.Handle, WM_MOUSEMOVE, 0, Place);
    SendMessage(Form.Handle, WM_LBUTTONDOWN, MK_LBUTTON, Place);
    SendMessage(Form.Handle, WM_LBUTTONUP, 0, Place);
    BestUs := MaxInt;
    for I := 1 to 5 do
    begin
      if Reset <> nil then
      begin
        SendMessage(Form.Handle, WM_MOUSEMOVE, 0, ResetPlace);
        SendMessage(Form.Handle, WM_LBUTTONDOWN, MK_LBUTTON, ResetPlace);
        SendMessage(Form.Handle, WM_LBUTTONUP, 0, ResetPlace);
      end;
      SendMessage(Form.Handle, WM_MOUSEMOVE, 0, Place);
      QueryPerformanceCounter(T0);
      SendMessage(Form.Handle, WM_LBUTTONDOWN, MK_LBUTTON, Place);
      SendMessage(Form.Handle, WM_LBUTTONUP, 0, Place);
      QueryPerformanceCounter(T1);
      Us := (T1 - T0) * 1000000 div Freq;
      if Us < BestUs then BestUs := Us;
    end;
    SendMessage(Form.Handle, WM_MOUSELEAVE, 0, 0);
    if GetEnvironmentVariable('LAUNCHCHECK_PERF') <> '' then
      WriteLn(Format('  fast  %-24s best=%4dus (%d ns)', [What, BestUs, BestUs * 1000]));
    Check(BestUs <= 1000, Format('%s latency %d us exceeds 1000 us', [What, BestUs]));
  end;

  procedure MeasurePhysicalFloor;
  var
    I: Integer;
    Freq, T0, T1, NullNs, CopyNs, BlitSmallNs, BlitPassNs: Int64;
    DC: HDC;
  begin
    if GetEnvironmentVariable('LAUNCHCHECK_PERF') = '' then Exit;
    QueryPerformanceFrequency(Freq);
    QueryPerformanceCounter(T0);
    for I := 1 to 1000 do SendMessage(Form.Handle, WM_NULL, 0, 0);
    QueryPerformanceCounter(T1);
    NullNs := (T1 - T0) * 1000000 div Freq; { 1000 calls -> ns per call }
    QueryPerformanceCounter(T0);
    for I := 1 to 50 do Desk.Take(Stage, Rect(40, 100, 508, 480));
    QueryPerformanceCounter(T1);
    CopyNs := (T1 - T0) * 1000000000 div (Freq * 50);
    DC := GetDC(Form.Handle);
    QueryPerformanceCounter(T0);
    for I := 1 to 100 do BitBlt(DC, 68, 368, 200, 26, Desk.DC, 68, 368, SRCCOPY);
    QueryPerformanceCounter(T1);
    BlitSmallNs := (T1 - T0) * 1000000000 div (Freq * 100);
    QueryPerformanceCounter(T0);
    for I := 1 to 50 do BitBlt(DC, 40, 100, 468, 380, Desk.DC, 40, 100, SRCCOPY);
    QueryPerformanceCounter(T1);
    BlitPassNs := (T1 - T0) * 1000000000 div (Freq * 50);
    ReleaseDC(Form.Handle, DC);
    WriteLn(Format('  floor SendMessage(WM_NULL)   = %d ns', [NullNs]));
    WriteLn(Format('  floor 711KB RAM copy         = %d ns', [CopyNs]));
    WriteLn(Format('  floor BitBlt 200x26 (20KB)   = %d ns', [BlitSmallNs]));
    WriteLn(Format('  floor BitBlt 468x380 (711KB) = %d ns', [BlitPassNs]));
  end;

  { As from the Explorer. }
  procedure Drop(const Path: string);
  type
    TList = record
      Head: TDropFiles;
      Names: array[0..MAX_PATH] of Char;
    end;
  var
    Handle: THandle;
    List: ^TList;
  begin
    Handle := GlobalAlloc(GHND, SizeOf(TList));
    List := GlobalLock(Handle);
    List.Head.pFiles := SizeOf(TDropFiles);
    StrPCopy(List.Names, Path);
    GlobalUnlock(Handle);
    SendMessage(Form.Handle, WM_DROPFILES, Handle, 0);
  end;

var
  Buffer: array[0..MAX_PATH] of Char;
  I: Integer;
  Settings: TSettings;
  Name: TField;
  Moved: TRect;
  Nothing: TStringList;
  Probe: HWND;
begin
  Probe := CreateWindow('STATIC', '', WS_POPUP, 0, 0, 10, 10, 0, 0, HInstance, nil);
  if Probe = 0 then
  begin
    WriteLn('Without a screen the window was not checked.');
    Exit;
  end;
  DestroyWindow(Probe);
  GetTempPath(SizeOf(Buffer), Buffer);
  Base := WithSlash(Buffer) + 'launchwin' + IntToStr(GetCurrentProcessId);
  Nothing := TStringList.Create;
  Form := nil;
  Shot := nil;
  Timers := TTimers.Create;
  Application.OnMessage := Timers.Note;
  try
    { Two complete games, and a user of its own. }
    MakeSource(Base + '\games\one', False);
    MakeSource(Base + '\games\two', True);
    AddTestPrograms(Base + '\games\one');
    AddTestPrograms(Base + '\games\two');
    PrepareFolder(Base + '\games\one');
    MakeExpanded(Base + '\cds\expanded', True);
    PrepareFolder(Base + '\games\two');
    SetEnvironmentVariable('APPDATA', PChar(Base));
    SetEnvironmentVariable('LOCALAPPDATA', PChar(Base));
    SetEnvironmentVariable('USERPROFILE', PChar(Base));
    ForceDirectories(Base + '\' + HomeFolder);
    Settings := DefaultSettings;
    Settings.German := True;
    Settings.PlayerName := 'Anna';
    Settings.Folder := Base + '\games\one';
    Nothing.Add(Base + '\games');
    Check(Remember(Base + '\' + HomeFolder + '\LAUNCHER.INI', '', Settings, Nothing, Nothing),
      'settings for the window');
    WatchCalls;
    { The window reads nothing itself. It waits a moment for the thread that does. }
    Calls := '';
    Watching := True;
    Application.CreateForm(TMainForm, Form);
    Form.Show;
    Watching := False;
    for I := Low(Watched) to LastFileCall do
      Check(Pos(' ' + Watched[I] + ' ', Calls + ' ') = 0, 'the start calls ' + Watched[I]);
    Settle;
    TakeWhole;
    Check(Item(fkDrop, '').Caption = 'Original, deutsch', 'the game of the window: ' + Item(fkDrop, '').Caption);
    Click(Item(fkTab, 'Einstellungen'), 1, 'settings');
    Click(Item(fkTab, 'Installieren'), 1, 'installation');
    Click(Item(fkTab, 'Mehrspieler'), 1, 'multiplayer');
    Click(Item(fkTab, 'Spielen'), 1, 'play');
    Click(Item(fkChoice, 'Frei'), 1, 'free files');
    Check(Pos('Frei', Item(fkDrop, '').Caption) = 1, 'the free game: ' + Item(fkDrop, '').Caption);
    Click(Item(fkChoice, 'Original'), 1, 'original files');
    Click(Item(fkDrop, ''), 1, 'an opened list');
    Check((OpenRoll <> nil) and (OpenRoll.Y >= HeaderHigh + 8) and
      (OpenRoll.X >= 12) and (Px(OpenRoll.X + OpenRoll.W) <= Form.ClientWidth - Px(12) + 1),
      'dropdown menu stays within bounds');
    Click(Item(fkDrop, ''), 1, 'a closed list');
    Check(OpenRoll = nil, 'dropdown menu closed');
    Click(Item(fkChoice, 'Mischen'), 1, 'a mix');
    Click(Item(fkChoice, 'Original'), 1, 'the original files again');
    Click(Item(fkLang, 'English'), 1, 'English');
    Click(Item(fkLang, 'Deutsch'), 1, 'German');
    { The keyboard: from the main button to the list of games, and another game from it. }
    Click(Item(fkTab, 'Spielen'), 0, 'the same page');
    Check(Item(fkStub, '').Focused, 'the main button has the focus');
    Item(fkDrop, '').SetFocus;
    Key(VK_SPACE);
    GoDown('games\two');
    Key(VK_RETURN);
    Check(Item(fkDrop, '').Caption = 'Freie Fassung', 'a game from the list: ' + Item(fkDrop, '').Caption);
    Key(VK_SPACE);
    Key(VK_UP);
    Key(VK_ESCAPE);
    Check(Item(fkDrop, '').Caption = 'Freie Fassung', 'a list that was left');
    Key(VK_TAB);
    Check(not Item(fkDrop, '').Focused, 'the Tab key');
    { A name in the only native control. }
    Click(Item(fkTab, 'Mehrspieler'), 1, 'multiplayer again');
    Name := nil;
    for I := Form.ComponentCount - 1 downto 0 do
      if (Form.Components[I] is TField) and (TField(Form.Components[I]).Text = 'Anna') then Name :=
        TField(Form.Components[I]);
    Check((Name <> nil) and Name.Visible, 'the field with the name');
    Name.SetFocus;
    Key(VK_END);
    PostMessage(GetFocus, WM_CHAR, Ord('b'), 0);
    Pump(50);
    Check(Name.Text = 'Annab', 'typing: ' + Name.Text);
    { Clicking empty background blurs the focused text field. }
    SendMessage(Form.Handle, WM_LBUTTONDOWN, MK_LBUTTON, MakeLong(Px(950), Px(500)));
    SendMessage(Form.Handle, WM_LBUTTONUP, 0, MakeLong(Px(950), Px(500)));
    Check(not Name.Focused, 'background click blurs text field');
    { Escape blurs a focused text field, and hiding it clears focus so no floating native editor remains. }
    Name.SetFocus;
    Key(VK_ESCAPE);
    Check(not Name.Focused, 'Escape blurs text field');
    Name.SetFocus;
    Click(Item(fkTab, 'Einstellungen'), 1, 'settings hides focused field');
    Check(not Name.Focused and not Name.Visible, 'tab switch clears hidden field focus');
    { Already-selected scale is a no-op; checkbox toggles in 1 pass without recomposing.
      Also test with real Win32 mouse capture held so WMCaptureChanged on mouse-up never swallows clicks. }
    Click(Item(fkChoice, '2x'), 0, 'same scale');
    Check(Item(fkCheck, 'Auf den Bildschirm warten (VSync)').Checked, 'vsync starts checked');
    SendMessage(Form.Handle, WM_LBUTTONDOWN, MK_LBUTTON,
      MakeLong(Px(Item(fkCheck, 'Auf den Bildschirm warten (VSync)').X + 20),
               Px(Item(fkCheck, 'Auf den Bildschirm warten (VSync)').Y + 12)));
    SetCapture(Form.Handle);
    SendMessage(Form.Handle, WM_LBUTTONUP, 0,
      MakeLong(Px(Item(fkCheck, 'Auf den Bildschirm warten (VSync)').X + 20),
               Px(Item(fkCheck, 'Auf den Bildschirm warten (VSync)').Y + 12)));
    Check(not Item(fkCheck, 'Auf den Bildschirm warten (VSync)').Checked, 'checkbox click works with capture held');
    Click(Item(fkCheck, 'Auf den Bildschirm warten (VSync)'), 1, 'vsync checkbox back');
    Check(Item(fkCheck, 'Auf den Bildschirm warten (VSync)').Checked, 'vsync restored');
    Click(Item(fkCheck, 'Auf den Bildschirm warten (VSync)'), 1, 'vsync checkbox');
    Click(Item(fkCheck, 'Auf den Bildschirm warten (VSync)'), 1, 'vsync checkbox back 2');
    Settle;
    Recall(Base + '\' + HomeFolder + '\LAUNCHER.INI', '', Settings, Nothing, Nothing);
    Check((Settings.PlayerName = 'Annab') and (Settings.Folder = Base + '\games\two'), 'the settings are saved: ' +
      Settings.PlayerName + ', ' + Settings.Folder);
    { Sub-millisecond click latency check across every interactive control and page. }
    MeasurePhysicalFloor;
    CheckFastClick(Item(fkTab, 'Spielen'), 'tab play', Item(fkTab, 'Einstellungen'));
    CheckFastClick(Item(fkTab, 'Einstellungen'), 'tab settings', Item(fkTab, 'Spielen'));
    CheckFastClick(Item(fkTab, 'Mehrspieler'), 'tab multiplayer', Item(fkTab, 'Spielen'));
    CheckFastClick(Item(fkTab, 'Installieren'), 'tab install', Item(fkTab, 'Spielen'));
    Click(Item(fkTab, 'Spielen'), 1, 'back to play for perf');
    CheckFastClick(Item(fkChoice, 'Original'), 'choice original', Item(fkChoice, 'Frei'));
    CheckFastClick(Item(fkChoice, 'Frei'), 'choice free', Item(fkChoice, 'Original'));
    CheckFastClick(Item(fkChoice, 'Mischen'), 'choice mix', Item(fkChoice, 'Original'));
    CheckFastClick(Item(fkDrop, ''), 'game dropdown toggle');
    SendMessage(Form.Handle, WM_KEYDOWN, VK_ESCAPE, 0);
    CheckFastClick(Item(fkLang, 'English'), 'lang English', Item(fkLang, 'Deutsch'));
    CheckFastClick(Item(fkLang, 'Deutsch'), 'lang Deutsch', Item(fkLang, 'English'));
    Click(Item(fkTab, 'Einstellungen'), 1, 'settings for perf');
    CheckFastClick(Item(fkCheck, 'Auf den Bildschirm warten (VSync)'), 'settings checkbox');
    CheckFastClick(Item(fkChoice, '1x'), 'settings scale 1x', Item(fkChoice, '2x'));
    CheckFastClick(Item(fkChoice, '2x'), 'settings scale 2x', Item(fkChoice, '1x'));
    Click(Item(fkTab, 'Mehrspieler'), 1, 'lan for perf');
    CheckFastClick(Item(fkChoice, 'Internet'), 'lan internet', Item(fkChoice, 'Dieses Netzwerk'));
    CheckFastClick(Item(fkChoice, 'Dieses Netzwerk'), 'lan local', Item(fkChoice, 'Internet'));
    { A source for an installation, and a screen with larger dots. }
    Drop(Base + '\games\one');
    Check(Item(fkTab, 'Installieren').Checked, 'a dropped folder opens the installation');
    Settle;
    Item(fkQuiet, 'Entfernen');
    { With a second CD the page asks which edition to install. }
    Drop(Base + '\cds\expanded');
    Settle;
    if not Item(fkChoice, 'Original').Checked then Click(Item(fkChoice, 'Original'), 1, 'original files to install');
    Check(Item(fkDrop, '').Caption = 'Deutsch erweitert, 1997', 'the better edition: ' + Item(fkDrop, '').Caption);
    Item(fkDrop, '').SetFocus;
    Key(VK_SPACE);
    Key(VK_UP);
    Key(VK_RETURN);
    Check(Item(fkDrop, '').Caption = 'Deutsch, 1996', 'the other edition: ' + Item(fkDrop, '').Caption);
    Click(Item(fkChoice, 'Mischen'), 1, 'a mix of an edition');
    Click(Item(fkChoice, 'Original'), 1, 'the whole edition');
    for I := 0 to Form.ComponentCount - 1 do
      if (Form.Components[I] is TFlat) and TFlat(Form.Components[I]).Visible and
        (TFlat(Form.Components[I]).Caption = 'Entfernen') and (Form.Components[I].Tag = Ord(skExpanded)) then
        Click(TFlat(Form.Components[I]), 2, 'a removed CD');
    for I := 0 to Form.ComponentCount - 1 do
      Check(not (Form.Components[I] is TFlat) or (TFlat(Form.Components[I]).Kind <> fkDrop) or
        not TFlat(Form.Components[I]).Visible, 'one CD leaves no choice of an edition');
    Settle;
    { Clearing a focused install target path does not snap back while editing. }
    Name := nil;
    for I := Form.ComponentCount - 1 downto 0 do
      if (Form.Components[I] is TField) and TField(Form.Components[I]).Visible and TField(Form.Components[I]).Path then
        Name := TField(Form.Components[I]);
    Check(Name <> nil, 'install target field');
    if Name <> nil then
    begin
      Name.SetFocus;
      PostMessage(GetFocus, WM_KEYDOWN, VK_BACK, 0);
      Pump(50);
      Check(Name.Text = '', 'clearing target field stays empty while focused: ' + Name.Text);
      SendMessage(Form.Handle, WM_LBUTTONDOWN, MK_LBUTTON, MakeLong(Px(950), Px(500)));
      SendMessage(Form.Handle, WM_LBUTTONUP, 0, MakeLong(Px(950), Px(500)));
    end;
    Moved := Form.BoundsRect;
    SendMessage(Form.Handle, WM_DPICHANGED, MakeLong(72, 72), Integer(@Moved));
    Check((Zoom = 0.75) and (Form.ClientWidth = 900) and (Stage.Width = 900) and (Desk.Height = 486), 'another scale');
    TakeWhole;
    Settle;
    Click(Item(fkTab, 'Spielen'), 1, 'a click at another scale');
    Settle;
    { The launcher has put its own programs into the games. Without them Play ends with a message. }
    SysUtils.DeleteFile(Base + '\games\one\HOLIDAYPLUS.EXE');
    SysUtils.DeleteFile(Base + '\games\two\HOLIDAYPLUS.EXE');
    Click(Item(fkStub, 'Spielen'), 2, 'the main button', True);
    Settle;
  finally
    Watching := False;
    Form.Free;
    Shot.Free;
    Application.OnMessage := nil;
    Timers.Free;
    GermanMessages := False;
    Nothing.Free;
    RemoveTree(Base);
  end;
end;

function NewLobby(var Ears: TEars): TLobby;
begin
  Ears := TEars.Create;
  Result := TLobby.Create;
  Result.OnChat := Ears.Chat;
  Result.OnLeft := Ears.Left;
  Result.OnLaunch := Ears.Launch;
end;

begin
  try
    CheckGames;
    CheckSettings;
    CheckMemory;
    CheckMoves;
    CheckPaint;
    CheckInks;
    CheckPrograms;
    CheckTunnel;
    CheckData;
    CheckMixes;
    CheckEditions;
    CheckProtocol;
    CheckWindow;
  except
    on E: Exception do Check(False, E.Message);
  end;
  Host := NewLobby(HostEars);
  CheckQuestion;
  Guest := NewLobby(GuestEars);
  Third := NewLobby(ThirdEars);
  try
    CheckLobby;
  except
    on E: Exception do Check(False, E.Message);
  end;
  Host.Free;
  Guest.Free;
  Third.Free;
  HostEars.Free;
  GuestEars.Free;
  ThirdEars.Free;
  if Failures = 0 then WriteLn('Launcher checks passed.') else Halt(1);
end.
