program LAUNCHCHECK;
{ build.sh runs this after each build. It opens a lobby on this computer for about a second. }
{$APPTYPE CONSOLE}

uses Windows, WinSock, SysUtils, Classes, GAMES in 'GAMES.PAS', LOBBY in 'LOBBY.PAS';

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
  Settings.German := True;
  Settings.Width := 1280;
  Settings.Height := 960;
  Check(Arguments(Settings, gbHD32, gmSolo, '') = '/de /size=1280x960 /scale=1 /mapscale=1 /fixes /vsync /fps=0', 'solo');
  Check(Arguments(Settings, gbLan, gmHost, '') =
    '/de /size=1280x960 /scale=1 /mapscale=1 /fixes /vsync /fps=0 /skipintro /host', 'host');
  Check(Arguments(Settings, gbLan, gmJoin, '10.0.0.2') =
    '/de /size=1280x960 /scale=1 /mapscale=1 /fixes /vsync /fps=0 /join=10.0.0.2', 'guest');
  Check(Arguments(Settings, gbHD16, gmSolo, '') = '/de /size=1280x960 /scale=1 /mapscale=1 /fixes', '16-bit HD');
  Check(Arguments(Settings, gbClassic32, gmSolo, '') = '/de', '32-bit classic');
  Check(Arguments(Settings, gbGerman16, gmSolo, '') = '', 'retail');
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
  Check(Length(Third.Found) <= 1, 'one entry for each lobby');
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
  Check(Host.HasPeer and not Host.SameGame and not Host.CanStart, 'different builds');
  Host.Leave;
  Run(10);
  Check((Guest.State = lsBrowsing) and (GuestEars.Why = 'left'), 'host left');
  Guest.Join('127.0.0.1', 'Bert', '0123ABCD');
  Run(20);
  Check(Guest.State = lsBrowsing, 'nobody hosts');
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
  Host := NewLobby(HostEars);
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
