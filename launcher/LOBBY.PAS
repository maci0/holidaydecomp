unit LOBBY;
{ Finds games on the LAN and brings two players together before the game's own connection starts.

  A host announces itself by UDP broadcast every second (HOLI1 full id name). Firewalls often drop what they did not ask
  for, so a launcher that searches also asks (HOLI?) by broadcast and address by address, and the host answers the same.
  The host accepts one guest over TCP. Both speak in lines:
    HOLI1 protocol name   first line of each side, the host's first; protocol is the game's LanProtocol, 8 characters
    BUSY                  instead of the host's first line: it has a guest
    READY 0 | READY 1     the guest
    SAY text              chat
    SETUP                 the host has started its game
    OPEN                  the host's island is open: the guest joins it
    END                   the host's game has ended
    PING                  every few seconds
  Everything received is untrusted: lines are short, names and chat lose their control characters, and the guest takes
  the address to join from the connection, never from a message. }

interface

uses Windows, WinSock, SysUtils, Classes;

const
  LobbyPort = 17493;
  GamePort = 17492;
  MaxName = 24;
  MaxChat = 200;
  GreetingTimeout = 5000;

type
  TLobbyState = (lsBrowsing, lsHosting, lsJoining, lsJoined);
  TFoundGame = record
    Name, Address, Id: string;
    Full: Boolean;
    Seen: DWORD;
  end;
  { In network byte order: the last byte of an address is the highest. }
  TNetwork = record
    Address, Mask: DWORD;
  end;
  TNetworks = array of TNetwork;
  TLobbyLine = procedure(const Text: string) of object;
  TLobby = class
  private
    FState: TLobbyState;
    FListener, FPeer, FFinder: TSocket;
    FInput, FAddress, FName, FProtocol, FId: string;
    FPeerName, FPeerProtocol, FPeerAddress: string;
    FReady, FHostStarted, FOpened, FHidden: Boolean;
    FHeard, FPinged, FAnnounced, FFinderTried, FPatience: DWORD;
    FError: Integer;
    FSearching: Boolean;
    FNetworks: TNetworks; { of this round of questions }
    FNext, FRound: Integer; { the next address of FNetworks to ask, 256 for each network }
    FRoundStart, FAsked: DWORD;
    FOnChange, FOnLaunch: TNotifyEvent;
    FOnChat, FOnLeft: TLobbyLine;
    procedure Accept;
    procedure Announce;
    procedure Ask;
    procedure Changed;
    procedure Connecting;
    procedure DropPeer(const Reason: string);
    procedure Find;
    procedure Handle(const Line: string);
    procedure OpenFinder;
    procedure Read;
    procedure Send(const Line: string);
    procedure SetSearching(Value: Boolean);
    procedure StartRound;
    function Hello: string;
  public
    Found: array of TFoundGame;
    constructor Create;
    destructor Destroy; override;
    { Both raise Exception. With an Address of this computer, guests must use that one, and nobody hears of the lobby. }
    procedure Host(const Name, Protocol: string; const Address: string = '');
    procedure Join(const Address, Name, Protocol: string; Patience: DWORD = GreetingTimeout);
    procedure Leave;
    procedure Say(const Text: string);
    procedure SetReady(Ready: Boolean);
    procedure GameStarted;
    procedure GameOpened;
    procedure GameEnded;
    { Call it again after Pause. }
    procedure Tick;
    { In milliseconds: long while a search only listens. }
    function Pause: Integer;
    function HasPeer: Boolean;
    function SameGame: Boolean;
    function CanStart: Boolean;
    property State: TLobbyState read FState;
    { Look for games while there is no lobby. Windows asks the player about its firewall once this or a lobby on the LAN
      opens the port. }
    property Searching: Boolean read FSearching write SetSearching;
    property PeerName: string read FPeerName;
    property PeerAddress: string read FPeerAddress; { the guest's, for the host }
    property Address: string read FAddress; { the host's, for the guest }
    property Ready: Boolean read FReady;
    property HostStarted: Boolean read FHostStarted;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnLaunch: TNotifyEvent read FOnLaunch write FOnLaunch; { the guest starts its game }
    property OnChat: TLobbyLine read FOnChat write FOnChat;
    property OnLeft: TLobbyLine read FOnLeft write FOnLeft; { why the other player is gone }
  end;

function CleanText(const Text: string; MaxLength: Integer): string;
{ Those other players can use, as far as that can be told. }
procedure LocalAddresses(List: TStrings);
{ True once a program on this computer accepts connections at Port. Connecting to find out would disturb the game. }
function IsListening(Port: Word): Boolean;

implementation

uses GAMES;

const
  Greeting = 'HOLI1 ';
  Question = 'HOLI? ';
  MaxLine = 300;
  AnnounceInterval = 1000;
  FinderInterval = 5000;
  RoundInterval = 10000;
  { For each tick. Linux remembers about 1000 addresses that do not answer, each for some seconds. }
  Questions = 10;
  ForgetAfter = 4000;
  PingInterval = 4000;
  SilenceTimeout = 20000;
  MaxFound = 32;

function CleanText(const Text: string; MaxLength: Integer): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(Text) do
    if (Text[I] >= ' ') and (Text[I] <> #127) then Result := Result + Text[I];
  Result := Trim(Copy(Trim(Result), 1, MaxLength));
end;

type
  TAddressRow = record
    Address, Interface_, Mask, BroadcastBit, Largest: DWORD;
    Unused, State: Word;
  end;
  PAddressTable = ^TAddressTable;
  TAddressTable = record
    Count: DWORD;
    Rows: array[0..0] of TAddressRow;
  end;

function GetIpAddrTable(Table: PAddressTable; var Size: DWORD; Sorted: BOOL): DWORD; stdcall; external 'iphlpapi.dll';

function ToText(Address: DWORD): string;
begin
  Result := inet_ntoa(TInAddr(Address));
end;

{ The networks this computer is attached to, without the loopback. }
function Networks: TNetworks;
var
  Table: PAddressTable;
  Size: DWORD;
  I: Integer;
begin
  Result := nil;
  Size := 0;
  if GetIpAddrTable(nil, Size, False) <> ERROR_INSUFFICIENT_BUFFER then Exit;
  GetMem(Table, Size);
  try
    { A network that appears between the calls is found a second later. }
    if GetIpAddrTable(Table, Size, False) <> 0 then Exit;
    for I := 0 to Integer(Table^.Count) - 1 do
{$R-}
      if (Table^.Rows[I].Address and $FF <> 127) and (Table^.Rows[I].Address <> 0) then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)].Address := Table^.Rows[I].Address;
        Result[High(Result)].Mask := Table^.Rows[I].Mask;
      end;
  finally
    FreeMem(Table);
  end;
end;

{ This computer has the network's first address, usually because it made the network: Docker, a virtual machine, a hotspot. }
function IsOwn(const Network: TNetwork): Boolean;
begin
  Result := Network.Address and not Network.Mask = $01000000;
end;

{ 10.x, 172.16.x to 172.31.x and 192.168.x. Other addresses can belong to strangers. }
function IsPrivate(Address: DWORD): Boolean;
begin
  case Address and $FF of
    10: Result := True;
    172: Result := (Address shr 8) and $F0 = 16;
    192: Result := (Address shr 8) and $FF = 168;
  else
    Result := False;
  end;
end;

procedure LocalAddresses(List: TStrings);
var
  All: TNetworks;
  I: Integer;
  Own: Boolean;
begin
  List.Clear;
  All := Networks;
  for Own := False to True do
    if List.Count = 0 then
      for I := 0 to High(All) do
        if IsOwn(All[I]) = Own then List.Add(ToText(All[I].Address));
end;

type
  TTcpRow = record
    State, LocalAddress, LocalPort, RemoteAddress, RemotePort: DWORD;
  end;
  PTcpTable = ^TTcpTable;
  TTcpTable = record
    Count: DWORD;
    Rows: array[0..0] of TTcpRow;
  end;

function GetTcpTable(Table: PTcpTable; var Size: DWORD; Sorted: BOOL): DWORD; stdcall; external 'iphlpapi.dll';

function IsListening(Port: Word): Boolean;
const
  Listening = 2;
var
  Table: PTcpTable;
  Size: DWORD;
  I, Attempt: Integer;
begin
  Result := False;
  Size := 0;
  Table := nil;
  try
    { The table can grow between the calls. }
    for Attempt := 1 to 3 do
      case GetTcpTable(Table, Size, False) of
        0: Break;
        ERROR_INSUFFICIENT_BUFFER: ReallocMem(Table, Size);
      else
        Exit;
      end;
    if (Table = nil) or (GetTcpTable(Table, Size, False) <> 0) then Exit;
    for I := 0 to Integer(Table^.Count) - 1 do
{$R-}
      if (Table^.Rows[I].State = Listening) and (Word(Table^.Rows[I].LocalPort) = htons(Port)) then Result := True;
  finally
    FreeMem(Table);
  end;
end;

procedure Close(var Socket: TSocket);
begin
  if Socket <> INVALID_SOCKET then closesocket(Socket);
  Socket := INVALID_SOCKET;
end;

function NewSocket(Kind: Integer): TSocket;
var
  NonBlocking: Integer;
begin
  Result := socket(AF_INET, Kind, 0);
  if Result = INVALID_SOCKET then
    raise Exception.Create(Local('No network: ', 'Kein Netzwerk: ') + SysErrorMessage(WSAGetLastError));
  NonBlocking := 1;
  ioctlsocket(Result, FIONBIO, NonBlocking);
  { Programs the launcher starts must not keep the port. }
  SetHandleInformation(Result, HANDLE_FLAG_INHERIT, 0);
end;

function SocketAddress(const Address: string; Port: Word): TSockAddrIn;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.sin_family := AF_INET;
  Result.sin_port := htons(Port);
  if Address <> '' then Result.sin_addr.S_addr := inet_addr(PChar(Address));
end;

procedure Allow(Socket: TSocket; Option: Integer);
var
  On_: Integer;
begin
  On_ := 1;
  setsockopt(Socket, SOL_SOCKET, Option, PChar(@On_), SizeOf(On_));
end;

constructor TLobby.Create;
var
  Data: TWSAData;
begin
  inherited Create;
  FListener := INVALID_SOCKET;
  FPeer := INVALID_SOCKET;
  FFinder := INVALID_SOCKET;
  FError := WSAStartup($0101, Data);
  FFinderTried := GetTickCount - FinderInterval;
end;

destructor TLobby.Destroy;
begin
  FOnChange := nil;
  Close(FPeer);
  Close(FListener);
  Close(FFinder);
  if FError = 0 then WSACleanup;
  inherited Destroy;
end;

procedure TLobby.OpenFinder;
var
  Addr: TSockAddrIn;
begin
  Close(FFinder);
  FFinderTried := GetTickCount;
  try
    FFinder := NewSocket(SOCK_DGRAM);
  except
    Exit; { players still join by address }
  end;
  Allow(FFinder, SO_REUSEADDR);
  Allow(FFinder, SO_BROADCAST);
  Addr := SocketAddress('', LobbyPort);
  if bind(FFinder, Addr, SizeOf(Addr)) <> 0 then Close(FFinder);
end;

procedure TLobby.Changed;
begin
  if Assigned(FOnChange) then FOnChange(Self);
end;

function TLobby.HasPeer: Boolean;
begin
  Result := FPeerName <> '';
end;

function TLobby.SameGame: Boolean;
begin
  Result := FPeerProtocol = FProtocol;
end;

function TLobby.CanStart: Boolean;
begin
  Result := (FState = lsHosting) and HasPeer and SameGame and FReady and not FHostStarted;
end;

procedure TLobby.Host(const Name, Protocol, Address: string);
var
  Addr: TSockAddrIn;
begin
  Leave;
  FListener := NewSocket(SOCK_STREAM);
  Addr := SocketAddress(Address, LobbyPort);
  if (bind(FListener, Addr, SizeOf(Addr)) <> 0) or (listen(FListener, 2) <> 0) then
  begin
    Close(FListener);
    raise Exception.CreateFmt(Local('TCP port %d is in use. Is another launcher already hosting?',
      'TCP-Port %d ist belegt. Hat schon ein anderer Launcher eine Lobby offen?'), [LobbyPort]);
  end;
  FName := CleanText(Name, MaxName);
  FProtocol := Protocol;
  FPatience := GreetingTimeout;
  FHidden := Address <> '';
  FState := lsHosting;
  FAnnounced := GetTickCount - AnnounceInterval;
  Randomize;
  FId := IntToHex(Random(MaxInt), 8);
  if not FHidden and (FFinder = INVALID_SOCKET) then OpenFinder;
  Changed;
end;

procedure TLobby.Join(const Address, Name, Protocol: string; Patience: DWORD);
var
  Addr: TSockAddrIn;
begin
  Leave;
  FPeer := NewSocket(SOCK_STREAM);
  Addr := SocketAddress(Address, LobbyPort);
  if (connect(FPeer, Addr, SizeOf(Addr)) <> 0) and (WSAGetLastError <> WSAEWOULDBLOCK) then
  begin
    Close(FPeer);
    raise Exception.Create(SysErrorMessage(WSAGetLastError));
  end;
  FName := CleanText(Name, MaxName);
  FProtocol := Protocol;
  FAddress := Address;
  FPatience := Patience;
  FHeard := GetTickCount;
  FState := lsJoining;
  Changed;
end;

procedure TLobby.Leave;
begin
  Close(FPeer);
  Close(FListener);
  FInput := '';
  FPeerName := '';
  FPeerProtocol := '';
  FPeerAddress := '';
  FAddress := '';
  FReady := False;
  FHostStarted := False;
  FOpened := False;
  FState := lsBrowsing;
  Changed;
end;

procedure TLobby.DropPeer(const Reason: string);
begin
  if FState = lsHosting then
  begin
    { A stranger that never greeted leaves without a word. }
    Close(FPeer);
    FInput := '';
    FPeerAddress := '';
    if HasPeer then
    begin
      FPeerName := '';
      FPeerProtocol := '';
      FReady := False;
      if Assigned(FOnLeft) then FOnLeft(Reason);
    end;
    Changed;
  end
  else
  begin
    Leave;
    if Assigned(FOnLeft) then FOnLeft(Reason);
  end;
end;

procedure TLobby.Send(const Line: string);
var
  Data: string;
begin
  if FPeer = INVALID_SOCKET then Exit;
  Data := Line + #10;
  if WinSock.send(FPeer, Data[1], Length(Data), 0) <> Length(Data) then DropPeer(Local('connection lost', 'Verbindung verloren'));
end;

procedure TLobby.Say(const Text: string);
var
  Clean: string;
begin
  Clean := CleanText(Text, MaxChat);
  if (Clean <> '') and HasPeer then Send('SAY ' + Clean);
end;

procedure TLobby.SetReady(Ready: Boolean);
begin
  if FState <> lsJoined then Exit;
  FReady := Ready;
  Send('READY ' + IntToStr(Ord(Ready)));
  Changed;
end;

procedure TLobby.GameStarted;
begin
  FHostStarted := True;
  Send('SETUP');
  Changed;
end;

procedure TLobby.GameOpened;
begin
  FOpened := True;
  if FReady then Send('OPEN');
end;

procedure TLobby.GameEnded;
begin
  if FState = lsHosting then
  begin
    FHostStarted := False;
    FOpened := False;
    FReady := False;
    Send('END');
    Changed;
  end
  else if FState = lsJoined then SetReady(False);
end;

procedure TLobby.Handle(const Line: string);
var
  Known: Boolean;
begin
  if not HasPeer then
  begin
    if (FState <> lsHosting) and (Line = 'BUSY') then DropPeer(Local('the game is full', 'die Lobby ist voll'))
    else if (Copy(Line, 1, Length(Greeting)) <> Greeting) or (Length(Line) < 16) or (Line[15] <> ' ') or
      (CleanText(Copy(Line, 16, MaxName), MaxName) = '') then
      DropPeer(Local('not a compatible launcher', 'kein passender Launcher'))
    else
    begin
      FPeerProtocol := Copy(Line, 7, 8);
      FPeerName := CleanText(Copy(Line, 16, MaxLine), MaxName);
      if FState <> lsHosting then
      begin
        FState := lsJoined;
        Send(Greeting + FProtocol + ' ' + FName);
      end
      else if FHostStarted then Send('SETUP');
      Changed;
    end;
    Exit;
  end;
  Known := True;
  if Copy(Line, 1, 4) = 'SAY ' then
  begin
    if Assigned(FOnChat) then FOnChat(CleanText(Copy(Line, 5, MaxLine), MaxChat));
  end
  else if Line = 'PING' then
  else if FState = lsHosting then
  begin
    if Copy(Line, 1, 6) = 'READY ' then
    begin
      FReady := Line = 'READY 1';
      { A guest can come back to a running game. }
      if FReady and FOpened then Send('OPEN');
    end
    else Known := False;
  end
  else if Line = 'SETUP' then FHostStarted := True
  else if Line = 'END' then
  begin
    FHostStarted := False;
    FReady := False;
  end
  else if Line = 'OPEN' then
  begin
    { Only after this player pressed Ready does a host start a program here. }
    if FReady and Assigned(FOnLaunch) then FOnLaunch(Self);
  end
  else Known := False;
  if not Known then DropPeer(Local('not a compatible launcher', 'kein passender Launcher')) else Changed;
end;

procedure TLobby.Read;
var
  Buffer: array[0..1023] of Char;
  Count, Break_, Lines: Integer;
  Line: string;
begin
  Count := recv(FPeer, Buffer, SizeOf(Buffer), 0);
  if Count = 0 then
  begin
    if FState = lsJoined then DropPeer(Local('the host left', 'der Gastgeber ist gegangen'))
    else if HasPeer then DropPeer(Local('left', 'hat die Lobby verlassen'))
    else DropPeer(Local('no answer', 'keine Antwort'));
    Exit;
  end;
  if Count < 0 then
  begin
    if WSAGetLastError <> WSAEWOULDBLOCK then DropPeer(Local('connection lost', 'Verbindung verloren'));
    Exit;
  end;
  FHeard := GetTickCount;
  SetString(Line, Buffer, Count);
  FInput := FInput + Line;
  Lines := 0;
  repeat
    Break_ := Pos(#10, FInput);
    if (Break_ > MaxLine) or ((Break_ = 0) and (Length(FInput) > MaxLine)) then
    begin
      DropPeer(Local('not a compatible launcher', 'kein passender Launcher'));
      Exit;
    end;
    if Break_ = 0 then Exit;
    Line := Copy(FInput, 1, Break_ - 1);
    Delete(FInput, 1, Break_);
    Inc(Lines);
    Handle(Line);
  until (FPeer = INVALID_SOCKET) or (Lines > 200);
end;

procedure TLobby.Accept;
var
  Socket: TSocket;
  Addr: TSockAddrIn;
  Size, NonBlocking: Integer;
  Busy: string;
begin
  Size := SizeOf(Addr);
  Socket := WinSock.accept(FListener, @Addr, @Size);
  if Socket = INVALID_SOCKET then Exit;
  NonBlocking := 1;
  ioctlsocket(Socket, FIONBIO, NonBlocking);
  SetHandleInformation(Socket, HANDLE_FLAG_INHERIT, 0);
  if FPeer <> INVALID_SOCKET then
  begin
    Busy := 'BUSY'#10;
    WinSock.send(Socket, Busy[1], Length(Busy), 0);
    closesocket(Socket);
    Exit;
  end;
  FPeer := Socket;
  FPeerAddress := ToText(Addr.sin_addr.S_addr);
  FInput := '';
  FHeard := GetTickCount;
  Send(Greeting + FProtocol + ' ' + FName);
end;

{ False if the socket takes nothing at the moment. }
function Tell(Socket: TSocket; Address: DWORD; const Text: string): Boolean;
var
  Target: TSockAddrIn;
begin
  Target := SocketAddress('', LobbyPort);
  Target.sin_addr.S_addr := Address;
  Result := (sendto(Socket, PChar(Text)^, Length(Text), 0, Target, SizeOf(Target)) >= 0) or
    (WSAGetLastError <> WSAEWOULDBLOCK);
end;

{ 255.255.255.255 would leave through one network only. }
procedure TellAll(Socket: TSocket; const List: TNetworks; const Text: string);
var
  I: Integer;
begin
  for I := 0 to High(List) do Tell(Socket, List[I].Address or not List[I].Mask, Text);
end;

function TLobby.Hello: string;
begin
  Result := Greeting + Char(Ord('0') + Ord(FPeer <> INVALID_SOCKET)) + ' ' + FId + ' ' + FName;
end;

procedure TLobby.Announce;
var
  Socket: TSocket;
begin
  Socket := WinSock.socket(AF_INET, SOCK_DGRAM, 0);
  if Socket = INVALID_SOCKET then Exit;
  Allow(Socket, SO_BROADCAST);
  TellAll(Socket, Networks, Hello);
  closesocket(Socket);
end;

procedure TLobby.SetSearching(Value: Boolean);
begin
  if Value and not FSearching then FRoundStart := GetTickCount - RoundInterval;
  FSearching := Value;
end;

{ Every round asks the ordinary networks and one of this computer's own: Docker alone can have dozens. }
procedure TLobby.StartRound;
var
  All: TNetworks;
  Own: array of Integer;
  I: Integer;
begin
  FRoundStart := GetTickCount;
  FNext := 0;
  FNetworks := nil;
  Own := nil;
  All := Networks;
  TellAll(FFinder, All, Question);
  for I := 0 to High(All) do
    if not IsPrivate(All[I].Address) then Continue
    else if IsOwn(All[I]) then
    begin
      SetLength(Own, Length(Own) + 1);
      Own[High(Own)] := I;
    end
    else
    begin
      SetLength(FNetworks, Length(FNetworks) + 1);
      FNetworks[High(FNetworks)] := All[I];
    end;
  if Length(Own) = 0 then Exit;
  SetLength(FNetworks, Length(FNetworks) + 1);
  FNetworks[High(FNetworks)] := All[Own[FRound mod Length(Own)]];
  Inc(FRound);
end;

{ In a network with more than 254 addresses, only those that share the first three numbers with this computer's. }
procedure TLobby.Ask;
var
  I, Sent: Integer;
  Target: DWORD;
begin
  if GetTickCount - FAsked >= AnnounceInterval then
  begin
    FAsked := GetTickCount;
    { They stay in the list although no broadcast arrives. }
    for I := 0 to High(Found) do Tell(FFinder, inet_addr(PChar(Found[I].Address)), Question);
  end;
  if (FNext >= Length(FNetworks) * 256) and (GetTickCount - FRoundStart >= RoundInterval) then StartRound;
  Sent := 0;
  while (Sent < Questions) and (FNext < Length(FNetworks) * 256) do
  begin
    with FNetworks[FNext div 256] do
    begin
      Target := (Address and $FFFFFF) or (DWORD(FNext mod 256) shl 24);
      if (Target <> Address) and ((Target xor Address) and Mask = 0) and (Target and not Mask <> 0) and
        (Target or Mask <> $FFFFFFFF) then
      begin
        if not Tell(FFinder, Target, Question) then Exit;
        Inc(Sent);
      end;
    end;
    Inc(FNext);
  end;
end;

procedure TLobby.Find;
var
  Buffer: array[0..255] of Char;
  Addr: TSockAddrIn;
  Size, Count, I, At, Turn: Integer;
  Text, Name, From, Id: string;
  Full, Difference: Boolean;
begin
  Difference := False;
  for Turn := 1 to 1000 do
  begin
    Size := SizeOf(Addr);
    Count := recvfrom(FFinder, Buffer, SizeOf(Buffer), 0, Addr, Size);
    if Count < 0 then
      { Windows reports here that a computer asked before has no launcher. }
      if WSAGetLastError = WSAEWOULDBLOCK then Break else Continue;
    SetString(Text, Buffer, Count);
    if (Text = Question) and (FState = lsHosting) and not FHidden then
    begin
      Text := Hello;
      sendto(FFinder, PChar(Text)^, Length(Text), 0, Addr, SizeOf(Addr));
      Continue;
    end;
    if Copy(Text, 1, Length(Greeting)) <> Greeting then Continue;
    Full := Copy(Text, 7, 1) = '1';
    Id := Copy(Text, 9, 8);
    Name := CleanText(Copy(Text, 18, MaxLine), MaxName);
    From := inet_ntoa(Addr.sin_addr);
    { This launcher's own lobby, still on its way when it was closed. }
    if (Name = '') or (Id = FId) then Continue;
    At := -1;
    for I := 0 to High(Found) do
      if (Found[I].Address = From) or (Found[I].Id = Id) then At := I;
    { A host heard through several networks is one game: the first address stays until it falls silent. }
    if (At >= 0) and (Found[At].Address <> From) then Continue;
    if At < 0 then
    begin
      if Length(Found) >= MaxFound then Continue;
      At := Length(Found);
      SetLength(Found, At + 1);
      Found[At].Address := From;
      Difference := True;
    end;
    Difference := Difference or (Found[At].Name <> Name) or (Found[At].Full <> Full);
    Found[At].Name := Name;
    Found[At].Id := Id;
    Found[At].Full := Full;
    Found[At].Seen := GetTickCount;
  end;
  I := 0;
  while I < Length(Found) do
    if GetTickCount - Found[I].Seen > ForgetAfter then
    begin
      for At := I to High(Found) - 1 do Found[At] := Found[At + 1];
      SetLength(Found, Length(Found) - 1);
      Difference := True;
    end
    else Inc(I);
  if Difference then Changed;
end;

procedure TLobby.Connecting;
var
  Writable, Failed: TFDSet;
  Wait: TTimeVal;
begin
  FD_ZERO(Writable);
  FD_SET(FPeer, Writable);
  FD_ZERO(Failed);
  FD_SET(FPeer, Failed);
  FillChar(Wait, SizeOf(Wait), 0);
  if select(0, nil, @Writable, @Failed, @Wait) <= 0 then Exit;
  if FD_ISSET(FPeer, Failed) then DropPeer(Local('no launcher is hosting there', 'dort ist keine Lobby offen'))
  else
  begin
    FHeard := GetTickCount;
    FPinged := FHeard;
    FInput := '';
    { Connected, but not greeted. The host speaks first, so that a guest it refuses can still read why. }
    FPeerProtocol := '?';
  end;
end;

function TLobby.Pause: Integer;
const
  Short = 100;
  Long = 500;
begin
  if (FState = lsBrowsing) and (Length(FNetworks) > 0) and (FNext >= Length(FNetworks) * 256) then Result := Long
  else Result := Short;
end;

procedure TLobby.Tick;
var
  Limit: DWORD;
begin
  if FError <> 0 then Exit;
  if not FSearching and ((FState <> lsHosting) or FHidden) then
  begin
    Close(FFinder);
    FFinderTried := GetTickCount - FinderInterval;
    if Found <> nil then
    begin
      Found := nil;
      Changed;
    end;
  end
  else if FFinder <> INVALID_SOCKET then
  begin
    Find;
    if FSearching and (FState in [lsBrowsing, lsJoining]) then Ask;
  end
  else if GetTickCount - FFinderTried >= FinderInterval then OpenFinder;
  if FState = lsHosting then
  begin
    Accept;
    if not FHidden and (GetTickCount - FAnnounced >= AnnounceInterval) then
    begin
      FAnnounced := GetTickCount;
      Announce;
    end;
  end;
  if FPeer = INVALID_SOCKET then Exit;
  if (FState = lsJoining) and (FPeerProtocol = '') then Connecting else Read;
  if FPeer = INVALID_SOCKET then Exit;
  if HasPeer then Limit := SilenceTimeout else Limit := FPatience;
  if GetTickCount - FHeard > Limit then DropPeer(Local('no answer', 'keine Antwort'))
  else if HasPeer and (GetTickCount - FPinged > PingInterval) then
  begin
    FPinged := GetTickCount;
    Send('PING');
  end;
end;

end.
