program LAUNCHCHECK;
{ build.sh runs this after each build. It opens a lobby on this computer for about a second and makes small game folders in
  the temporary folder. }
{$APPTYPE CONSOLE}

uses Windows, WinSock, SysUtils, Classes, FileCtrl, ASSETS in 'ASSETS.PAS', GAMES in 'GAMES.PAS', LOBBY in 'LOBBY.PAS',
  TUNNEL in 'TUNNEL.PAS';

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
  for I := Low(Bad) to High(Bad) do Check(not ParseSize(Bad[I], Width, Height), 'refused size ' + Bad[I]);
  Check(IsAddress('192.168.1.20') and IsAddress('0.0.0.0'), 'address');
  for I := Low(BadAddresses) to High(BadAddresses) do
    Check(not IsAddress(BadAddresses[I]), 'refused address ' + BadAddresses[I]);
  Settings := DefaultSettings;
  Check((Settings.Scale = 2) and (Settings.MapScale = 2), 'default 2x scale');
  Settings.German := True;
  Settings.Width := 1280;
  Settings.Height := 960;
  Check(Arguments(Settings, gbHD32, gmSolo, '') = '/de /size=1280x960 /scale=2 /mapscale=2 /fixes /vsync /fps=0', 'solo');
  Check(Arguments(Settings, gbHD32, gmHost, '') =
    '/de /size=1280x960 /scale=2 /mapscale=2 /fixes /vsync /fps=0 /skipintro /host', 'host');
  Check(Copy(Arguments(Settings, gbHD32, gmHost, Loopback), 62, MaxInt) = '/skipintro /host=127.0.0.1', 'host for a tunnel');
  Check(Copy(Arguments(Settings, gbHD32, gmHost, '', '10.0.0.3'), 62, MaxInt) = '/skipintro /host /guest=10.0.0.3', 'host with a guest');
  Check(Arguments(Settings, gbHD32, gmJoin, '10.0.0.2') =
    '/de /size=1280x960 /scale=2 /mapscale=2 /fixes /vsync /fps=0 /join=10.0.0.2', 'guest');
  Settings.PlayerName := 'Ben "B" M'#252'ller';
  Check(Copy(Arguments(Settings, gbHD32, gmJoin, '10.0.0.2'), 62, MaxInt) = '/join=10.0.0.2 "/name=Ben B M'#252'ller"', 'player name');
  Check(Pos('name', Arguments(Settings, gbHD32, gmSolo, '')) = 0, 'no name in a solo game');
  Check(Arguments(Settings, gbHD16, gmSolo, '') = '/de /size=1280x960 /scale=2 /mapscale=2 /fixes', '16-bit HD');
  Settings.Scale := 1;
  Settings.MapScale := 1;
  Check(Arguments(Settings, gbHD32, gmSolo, '') = '/de /size=1280x960 /scale=1 /mapscale=1 /fixes /vsync /fps=0', 'solo 1x');
  Check((Arguments(Settings, gbEnglish32, gmSolo, '') = '') and (Arguments(Settings, gbGerman32, gmSolo, '') = ''), '32-bit classic');
  Check(Arguments(Settings, gbGerman16, gmSolo, '') = '', 'retail');
end;

procedure CheckSettings;
const
  Old: array[0..5] of TBuild = (gbHD32, gbHD32, gbEnglish32, gbHD16, gbEnglish16, gbGerman16);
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
    Check((Settings.Scale = 2) and (Settings.MapScale = 2), 'missing scale defaults to 2');
  end;
  Settings.Scale := 1;
  Settings.MapScale := 1;
  SaveSettings(Name, Settings, Folders);
  LoadSettings(Name, Settings, Folders);
  Check((Settings.Scale = 1) and (Settings.MapScale = 1), 'saved 1x scale preserved');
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
  Stream := TFileStream.Create(Name, fmCreate);
  Stream.WriteBuffer(Image, Sectors * SectorBytes);
  Stream.Free;
end;

procedure CheckPrograms;
const
  Names: array[0..3] of string = ('HOLIDAY32HD.EXE', 'HOLIDAY32E.EXE', 'HOLIDAY32.EXE', 'WAVEMIX.DLL');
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
  Added, Found: TStringList;
  Installer: TInstaller;
begin
  GetTempPath(SizeOf(Buffer), Buffer);
  Base := WithSlash(Buffer) + 'launchcheck' + IntToStr(GetCurrentProcessId);
  Game := Base + '\one\game';
  Added := TStringList.Create;
  Found := TStringList.Create;
  Installer := TInstaller.Create;
  try
    { The German CD's files without setup.dat. }
    for I := Low(Folders) to High(Folders) do ForceDirectories(Game + '\' + Folders[I]);
    for Asset := Low(TAssetType) to High(TAssetType) do MakeFile(Game + '\' + MarkNames[Asset], MarkSizes[Asset]);
    MakeFile(Game + '\TEXTE\START.TXT', 5);
    for I := 0 to 1 do MakeFile(Game + '\' + Builds[TBuild(I)].FileName, 9);
    Check(MissingPart(Game, gbHD32) = 'WAVEMIX.DLL', 'missing WAVEMIX.DLL');
    MakeFile(Game + '\WAVEMIX.DLL', 9);
    Check(MissingPart(Game, gbHD32) = 'GRAFIK\FONT.BMP', 'a copy that stopped halfway');
    MakeFile(Game + '\GRAFIK\FONT.BMP', 9);
    Check(MissingPart(Game, gbHD32) = '', 'game without setup.dat');
    PrepareFolder(Game);
    Check(FileExists(Game + '\setup.dat') and (MissingPart(Game, gbHD32) = ''), 'made setup.dat');
    Check(DataTitle(GameData(Game)) = 'German CD', 'German data');
    Check(HasLanguage(Game, gbHD32, True) and not HasLanguage(Game, gbHD32, False), 'German CD on the LAN');
    Check(HasLanguage(Game, gbHD32, True) and not HasLanguage(Game, gbHD16, True), 'German CD and builds');
    Check(Fits(GameData(Game), gbGerman32) and not Fits(GameData(Game), gbEnglish32), 'classic of the German CD');
    Check(HasLanguage(Game, gbGerman32, True) and not HasLanguage(Game, gbGerman32, False), 'German classic language');
    MakeFile(Game + '\HOLIDAY32E.EXE', 9);
    Check(MissingPart(Game, gbEnglish32) = 'files of the English CD', 'English classic and the German CD');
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
    Check((MissingPart(Game, gbHD32) = '') and (DataTitle(GameData(Game)) = 'German CD'), 'low quality sound');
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
    Check(HasLanguage(Game, gbHD32, False) and not HasLanguage(Game, gbHD32, True), 'German speech without German texts');
    Check(SourceKind(Game) = Ord(skEnglish), 'English source');
    MakeFile(Game + '\DEUTSCH\START.TXT', 5);
    Check(DataTitle(GameData(Game)) = 'both CDs', 'data of both CDs');
    Check(HasLanguage(Game, gbHD32, False) and HasLanguage(Game, gbHD32, True), 'two languages');
    Check(Fits(GameData(Game), gbEnglish32) and not Fits(GameData(Game), gbGerman32), 'classic of the English CD');
    Check(HasLanguage(Game, gbEnglish32, False) and not HasLanguage(Game, gbEnglish32, True), 'English classic language');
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
    Check((MissingPart(Game, gbHD32) = '') and (MissingPart(Game, gbEnglish32) = 'files of the English CD'),
      'classic needs original data');
    Check(SourceKind(Game) = Ord(skFree), 'free source');
    SysUtils.DeleteFile(Game + '\' + MarkNames[atMusic]);
    Check((DataTitle(GameData(Game)) = 'incomplete') and (MissingPart(Game, gbHD32) = MarkNames[atMusic]), 'incomplete data');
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
    { A LAN game of 0.26.0. }
    MakeFile(Base + '\lan\' + OldLanProgram, 9);
    MakeFile(Base + '\lan\setup.dat', 9);
    Added.Add(Base + '\one');
    FindFolders(Base, Base, Added, Found);
    Check((Found.Count = 3) and (Found.IndexOf(Base + '\lan') >= 0) and (Found.IndexOf(Game) >= 0) and (Found.IndexOf(Base + '\two') >= 0), 'found folders');
  finally
    Installer.Free;
    Found.Free;
    Added.Free;
    RemoveTree(Base);
  end;
  Check(not DirectoryExists(Base), 'removed folder');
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
  Protocol := LanProtocol('HOLIDAY32HD.EXE');
  Check((Length(Protocol) = 8) and (Copy(Protocol, 1, 5) = 'HILAN') and (StrToIntDef(Copy(Protocol, 6, 3), 0) > 0), 'LAN protocol');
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
  Check(not Host.HasPeer and (HostEars.Why = 'left'), 'guest left');
  Check(HangsUp('GET / HTTP/1.0'#13#10), 'stranger');
  Check(HangsUp(StringOfChar('x', 400)), 'long line');
  Check(HangsUp('HOLI1 0123ABCD  '#10), 'empty name');
  Check(not HangsUp(Hello + 'PING'#10'READY 0'#10), 'known lines');
  Check(HangsUp(Hello + 'OPEN'#10), 'a guest cannot open');
  Check(HangsUp(Hello + #0#1#2#10), 'control characters');
  Guest.Join('127.0.0.1', 'Bert', 'FFFFFFFF');
  Run(20);
  Guest.SetReady(True);
  Run(10);
  Check(Host.HasPeer and not Host.SameGame and not Host.CanStart, 'different protocols');
  Host.Leave;
  Run(10);
  Check((Guest.State = lsBrowsing) and (GuestEars.Why = 'the host left'), 'host left');
  Guest.Join('127.0.0.1', 'Bert', '0123ABCD');
  RunWhileJoining;
  Check(Guest.State = lsBrowsing, 'nobody hosts');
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

function NewLobby(var Ears: TEars): TLobby;
begin
  Ears := TEars.Create;
  Result := TLobby.Create;
  Result.OnChat := Ears.Chat;
  Result.OnLeft := Ears.Left;
  Result.OnLaunch := Ears.Launch;
end;

begin
  CheckGames;
  CheckSettings;
  CheckPrograms;
  CheckTunnel;
  try
    CheckData;
    CheckProtocol;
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
