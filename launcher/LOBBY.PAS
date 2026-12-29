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
    FInput, FOutput, FAddress, FName, FProtocol, FId: string;
    FPeerName, FPeerProtocol, FPeerAddress, FLastPeerName: string;
    FReady, FHostStarted, FOpened, FHidden, FLastWasJoining: Boolean;
    FHeard, FPinged, FAnnounced, FFinderTried, FPatience: DWORD;
    FError: Integer;
    FSearching, FHasRound: Boolean;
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
    procedure FlushSend;
    function Handle(const Line: string): Boolean;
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
    property LastPeerName: string read FLastPeerName; { preserved for OnLeft }
    property LastWasJoining: Boolean read FLastWasJoining; { True when OnLeft reports a failed Join }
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

const
  LoopbackFirstOctet = 127;
  HostOffsetOne = $01000000;
  ApipaPrefixLE = $FEA9;
  BroadcastMask = $FFFFFFFF;
  Ipv4SubnetMask = $FFFFFF;
  WinsockVersion11 = $0101;

{ The networks this computer is attached to, without loopback, disconnected, or deleted interfaces. }
function Networks: TNetworks;
const
  MIB_IPADDR_DISCONNECTED = $0008;
  MIB_IPADDR_DELETED = $0040;
var
  Table: PAddressTable;
  Row: ^TAddressRow;
  Size: DWORD;
  I, Attempt: Integer;
  Ok: Boolean;
begin
  Result := nil;
  Size := 0;
  Table := nil;
  Ok := False;
  try
    for Attempt := 1 to 3 do
      case GetIpAddrTable(Table, Size, False) of
        0:
          begin
            Ok := True;
            Break;
          end;
        ERROR_INSUFFICIENT_BUFFER: ReallocMem(Table, Size);
      else
        Exit;
      end;
    if not Ok or (Table = nil) then Exit;
    Row := @Table^.Rows[0];
    for I := 0 to Integer(Table^.Count) - 1 do
    begin
      if (Row^.State and (MIB_IPADDR_DISCONNECTED or MIB_IPADDR_DELETED) = 0) and
        (Row^.Address and $FF <> LoopbackFirstOctet) and (Row^.Address <> 0) then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)].Address := Row^.Address;
        Result[High(Result)].Mask := Row^.Mask;
      end;
      Inc(Row);
    end;
  finally
    FreeMem(Table);
  end;
end;

{ This computer has the network's first address, usually because it made the network: Docker, a virtual machine, a
  hotspot. }
function IsOwn(const Network: TNetwork): Boolean;
begin
  Result := Network.Address and not Network.Mask = HostOffsetOne;
end;

{ 169.254.0.0/16 link-local APIPA addresses assigned when DHCP fails. }
function IsApipa(Address: DWORD): Boolean;
begin
  Result := (Address and $FFFF) = ApipaPrefixLE;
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
  I, Pass: Integer;
begin
  List.Clear;
  All := Networks;
  { Prefer non-.1 private LAN addresses, then other non-.1 non-APIPA, then .1 hotspots/routers, then APIPA last. }
  for Pass := 0 to 3 do
    if List.Count = 0 then
      for I := 0 to High(All) do
        case Pass of
          0: if IsPrivate(All[I].Address) and not IsOwn(All[I]) then List.Add(ToText(All[I].Address));
          1: if not IsApipa(All[I].Address) and not IsOwn(All[I]) then List.Add(ToText(All[I].Address));
          2: if not IsApipa(All[I].Address) and IsOwn(All[I]) then List.Add(ToText(All[I].Address));
          3: if IsApipa(All[I].Address) then List.Add(ToText(All[I].Address));
        end;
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
  Row: ^TTcpRow;
  Size: DWORD;
  I, Attempt: Integer;
  Ok: Boolean;
begin
  Result := False;
  Size := 0;
  Table := nil;
  Ok := False;
  try
    { The table can grow between the calls. }
    for Attempt := 1 to 3 do
      case GetTcpTable(Table, Size, False) of
        0:
          begin
            Ok := True;
            Break;
          end;
        ERROR_INSUFFICIENT_BUFFER: ReallocMem(Table, Size);
      else
        Exit;
      end;
    if not Ok or (Table = nil) then Exit;
    Row := @Table^.Rows[0];
    for I := 0 to Integer(Table^.Count) - 1 do
    begin
      if (Row^.State = Listening) and (Word(Row^.LocalPort) = htons(Port)) then
      begin
        Result := True;
        Exit;
      end;
      Inc(Row);
    end;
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
  FError := WSAStartup(WinsockVersion11, Data);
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
  CleanName: string;
  Err: Integer;
begin
  Leave;
  CleanName := CleanText(Name, MaxName);
  if CleanName = '' then raise Exception.Create(Local('Enter your name.', 'Geben Sie Ihren Namen ein.'));
  if Length(Protocol) <> 8 then
    raise Exception.Create(Local('Invalid game protocol.', 'Ung'#252'ltiges Spielprotokoll.'));
  if (Address <> '') and ((DWORD(inet_addr(PChar(Address))) = DWORD(INADDR_NONE)) or (Address = '255.255.255.255')) then
    raise Exception.Create(Local('Invalid address: ', 'Ung'#252'ltige Adresse: ') + Address);
  FListener := NewSocket(SOCK_STREAM);
  Addr := SocketAddress(Address, LobbyPort);
  if (bind(FListener, Addr, SizeOf(Addr)) <> 0) or (listen(FListener, 2) <> 0) then
  begin
    Err := WSAGetLastError;
    Close(FListener);
    if Err = WSAEADDRINUSE then
      raise Exception.CreateFmt(Local('TCP port %d is in use. Is another launcher already hosting?',
        'TCP-Port %d ist belegt. Hat schon ein anderer Launcher eine Lobby offen?'), [LobbyPort])
    else if Err = WSAEACCES then
      raise Exception.CreateFmt(Local('TCP port %d is blocked by the system or firewall.',
        'TCP-Port %d wird vom System oder der Firewall blockiert.'), [LobbyPort])
    else
      raise Exception.Create(Local('Cannot open lobby: ',
        'Lobby konnte nicht ge'#246'ffnet werden: ') + SysErrorMessage(Err));
  end;
  FName := CleanName;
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
  CleanName: string;
  IP: DWORD;
  Err: Integer;
begin
  Leave;
  CleanName := CleanText(Name, MaxName);
  if CleanName = '' then raise Exception.Create(Local('Enter your name.', 'Geben Sie Ihren Namen ein.'));
  if Length(Protocol) <> 8 then
    raise Exception.Create(Local('Invalid game protocol.', 'Ung'#252'ltiges Spielprotokoll.'));
  IP := DWORD(inet_addr(PChar(Address)));
  if (Address = '') or (IP = DWORD(INADDR_NONE)) or (IP = 0) or (Address = '255.255.255.255') then
    raise Exception.Create(Local('Invalid address: ', 'Ung'#252'ltige Adresse: ') + Address);
  FPeer := NewSocket(SOCK_STREAM);
  Addr := SocketAddress(Address, LobbyPort);
  if (connect(FPeer, Addr, SizeOf(Addr)) <> 0) and (WSAGetLastError <> WSAEWOULDBLOCK) then
  begin
    Err := WSAGetLastError;
    Close(FPeer);
    raise Exception.Create(SysErrorMessage(Err));
  end;
  FName := CleanName;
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
  FOutput := '';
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
var
  WasPeer: Boolean;
begin
  FLastWasJoining := FState = lsJoining;
  FLastPeerName := FPeerName;
  if FState = lsHosting then
  begin
    { A stranger that never greeted leaves without a word. }
    WasPeer := HasPeer;
    Close(FPeer);
    FInput := '';
    FOutput := '';
    FPeerAddress := '';
    if WasPeer then
    begin
      FPeerName := '';
      FPeerProtocol := '';
      FReady := False;
      FAnnounced := GetTickCount - AnnounceInterval;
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

procedure TLobby.FlushSend;
var
  Sent, Err: Integer;
begin
  while (FPeer <> INVALID_SOCKET) and (FOutput <> '') do
  begin
    Sent := WinSock.send(FPeer, FOutput[1], Length(FOutput), 0);
    if Sent > 0 then
    begin
      Delete(FOutput, 1, Sent);
      Continue;
    end;
    if Sent < 0 then
    begin
      Err := WSAGetLastError;
      if Err = WSAEWOULDBLOCK then Exit;
    end;
    DropPeer(Local('connection lost', 'Verbindung verloren'));
    Exit;
  end;
end;

procedure TLobby.Send(const Line: string);
const
  MaxOut = 8192;
begin
  if FPeer = INVALID_SOCKET then Exit;
  if Length(FOutput) + Length(Line) + 1 > MaxOut then
  begin
    DropPeer(Local('connection lost', 'Verbindung verloren'));
    Exit;
  end;
  FOutput := FOutput + Line + #10;
  FlushSend;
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
  if FState <> lsHosting then Exit;
  FHostStarted := True;
  Send('SETUP');
  Changed;
end;

procedure TLobby.GameOpened;
begin
  if FState <> lsHosting then Exit;
  FOpened := True;
  if HasPeer and SameGame and FReady then Send('OPEN');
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

{ Returns True if UI-visible state changed. }
function TLobby.Handle(const Line: string): Boolean;
var
  Known: Boolean;
  Msg, Peer: string;
begin
  Result := False;
  if not HasPeer then
  begin
    if (FState <> lsHosting) and (Line = 'BUSY') then DropPeer(Local('the game is full', 'die Lobby ist voll'))
    else if (Copy(Line, 1, Length(Greeting)) <> Greeting) or (Length(Line) < 16) or (Line[15] <> ' ') then
      DropPeer(Local('not a compatible launcher', 'kein passender Launcher'))
    else
    begin
      Peer := CleanText(Copy(Line, 16, MaxLine), MaxName);
      if Peer = '' then
      begin
        DropPeer(Local('not a compatible launcher', 'kein passender Launcher'));
        Exit;
      end;
      FPeerProtocol := Copy(Line, 7, 8);
      FPeerName := Peer;
      FHeard := GetTickCount;
      FPinged := FHeard;
      if FState <> lsHosting then
      begin
        FState := lsJoined;
        Send(Greeting + FProtocol + ' ' + FName);
      end
      else
      begin
        FAnnounced := GetTickCount - AnnounceInterval;
        if FHostStarted then Send('SETUP');
      end;
      Result := True;
    end;
    Exit;
  end;
  Known := True;
  if Copy(Line, 1, 4) = 'SAY ' then
  begin
    Msg := CleanText(Copy(Line, 5, MaxLine), MaxChat);
    if (Msg <> '') and Assigned(FOnChat) then
    begin
      FOnChat(Msg);
      Result := True;
    end;
  end
  else if Line = 'PING' then
    { Keepalive only; no UI redraw needed. }
  else if FState = lsHosting then
  begin
    if (Line = 'READY 0') or (Line = 'READY 1') then
    begin
      FReady := Line = 'READY 1';
      { A guest can come back to a running game. }
      if SameGame and FReady and FOpened then Send('OPEN');
      Result := True;
    end
    else Known := False;
  end
  else if Line = 'SETUP' then
  begin
    FHostStarted := True;
    Result := True;
  end
  else if Line = 'END' then
  begin
    FHostStarted := False;
    FReady := False;
    Result := True;
  end
  else if Line = 'OPEN' then
  begin
    { Only after this player pressed Ready does a host start a program here. }
    if SameGame and FReady and Assigned(FOnLaunch) then FOnLaunch(Self);
    Result := True;
  end
  else Known := False;
  if not Known then DropPeer(Local('not a compatible launcher', 'kein passender Launcher'));
end;

procedure TLobby.Read;
const
  MaxInput = 4096;
  MaxLinesPerTick = 64;
var
  Buffer: array[0..1023] of Char;
  Count, Offset, Break_, LineEnd, Lines: Integer;
  Chunk, Line: string;
  Closed, Dirty: Boolean;
begin
  Closed := False;
  Count := recv(FPeer, Buffer, SizeOf(Buffer), 0);
  if Count = 0 then Closed := True
  else if Count < 0 then
  begin
    if WSAGetLastError <> WSAEWOULDBLOCK then
    begin
      DropPeer(Local('connection lost', 'Verbindung verloren'));
      Exit;
    end;
    Count := 0;
  end;
  if Count > 0 then
  begin
    { Only refresh timeout once authenticated so slowloris greetings strictly obey FPatience. }
    if HasPeer then FHeard := GetTickCount;
    if Length(FInput) + Count > MaxInput then
    begin
      DropPeer(Local('not a compatible launcher', 'kein passender Launcher'));
      Exit;
    end;
    SetString(Chunk, Buffer, Count);
    FInput := FInput + Chunk;
  end;
  Offset := 1;
  Lines := 0;
  Dirty := False;
  while (FPeer <> INVALID_SOCKET) and (Offset <= Length(FInput)) do
  begin
    Break_ := Offset;
    while (Break_ <= Length(FInput)) and (FInput[Break_] <> #10) do Inc(Break_);
    if Break_ > Length(FInput) then
    begin
      if Length(FInput) - Offset + 1 > MaxLine then
      begin
        DropPeer(Local('not a compatible launcher', 'kein passender Launcher'));
        Exit;
      end;
      Break;
    end;
    if Break_ - Offset + 1 > MaxLine then
    begin
      DropPeer(Local('not a compatible launcher', 'kein passender Launcher'));
      Exit;
    end;
    LineEnd := Break_ - 1;
    if (LineEnd >= Offset) and (FInput[LineEnd] = #13) then Dec(LineEnd);
    Line := Copy(FInput, Offset, LineEnd - Offset + 1);
    Offset := Break_ + 1;
    Inc(Lines);
    if Lines > MaxLinesPerTick then
    begin
      DropPeer(Local('not a compatible launcher', 'kein passender Launcher'));
      Exit;
    end;
    if Handle(Line) then Dirty := True;
  end;
  if FPeer <> INVALID_SOCKET then
  begin
    if Offset > 1 then Delete(FInput, 1, Offset - 1);
    if Dirty then Changed;
  end;
  if Closed and (FPeer <> INVALID_SOCKET) then
  begin
    if FState = lsJoined then DropPeer(Local('the host left', 'der Gastgeber ist gegangen'))
    else if HasPeer then DropPeer(Local('left', 'hat die Lobby verlassen'))
    else DropPeer(Local('no answer', 'keine Antwort'));
  end;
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
    shutdown(Socket, SD_SEND);
    closesocket(Socket);
    Exit;
  end;
  FPeer := Socket;
  FPeerAddress := ToText(Addr.sin_addr.S_addr);
  FInput := '';
  FOutput := '';
  FHeard := GetTickCount;
  FPinged := FHeard;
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
  for I := 0 to High(List) do
    if (List[I].Mask <> 0) and (List[I].Mask <> BroadcastMask) then
      Tell(Socket, List[I].Address or not List[I].Mask, Text);
end;

function TLobby.Hello: string;
begin
  Result := Greeting + Char(Ord('0') + Ord(FPeer <> INVALID_SOCKET)) + ' ' + FId + ' ' + FName;
end;

procedure TLobby.Announce;
var
  Socket: TSocket;
begin
  if FFinder <> INVALID_SOCKET then
  begin
    TellAll(FFinder, Networks, Hello);
    Exit;
  end;
  try
    Socket := NewSocket(SOCK_DGRAM);
  except
    Exit;
  end;
  try
    Allow(Socket, SO_BROADCAST);
    TellAll(Socket, Networks, Hello);
  finally
    closesocket(Socket);
  end;
end;

procedure TLobby.SetSearching(Value: Boolean);
begin
  if Value and not FSearching then
  begin
    FNetworks := nil;
    FNext := 0;
    FHasRound := False;
    FRoundStart := GetTickCount - RoundInterval;
  end;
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
  FHasRound := True;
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
      Target := (Address and Ipv4SubnetMask) or (DWORD(FNext mod 256) shl 24);
      if (Target <> Address) and ((Target xor Address) and Mask = 0) and (Target and not Mask <> 0) and
        (Target or Mask <> BroadcastMask) then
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
  Size, Count, I, At, Turn, Err: Integer;
  Text, Name, From, Id: string;
  Full, Difference: Boolean;
begin
  Difference := False;
  for Turn := 1 to 1000 do
  begin
    Size := SizeOf(Addr);
    Count := recvfrom(FFinder, Buffer, SizeOf(Buffer), 0, Addr, Size);
    if Count < 0 then
    begin
      Err := WSAGetLastError;
      if Err = WSAEWOULDBLOCK then Break;
      { Windows reports ICMP Port Unreachable (WSAECONNRESET) here when a probed host has no launcher. }
      if (Err = WSAECONNRESET) or (Err = WSAEMSGSIZE) then Continue;
      Close(FFinder);
      Break;
    end;
    SetString(Text, Buffer, Count);
    if (Text = Question) and (FState = lsHosting) and not FHidden then
    begin
      Text := Hello;
      sendto(FFinder, PChar(Text)^, Length(Text), 0, Addr, SizeOf(Addr));
      Continue;
    end;
    if (Length(Text) < 18) or (Copy(Text, 1, Length(Greeting)) <> Greeting) or
      not (Text[7] in ['0', '1']) or (Text[8] <> ' ') or (Text[17] <> ' ') then Continue;
    Full := Text[7] = '1';
    Id := Copy(Text, 9, 8);
    Name := CleanText(Copy(Text, 18, MaxLine), MaxName);
    From := inet_ntoa(Addr.sin_addr);
    { This launcher's own lobby, still on its way when it was closed. }
    if (Name = '') or (Trim(Id) = '') or (Id = FId) then Continue;
    At := -1;
    for I := 0 to High(Found) do
      if Found[I].Address = From then
      begin
        At := I;
        Break;
      end;
    if At < 0 then
      for I := 0 to High(Found) do
        if Found[I].Id = Id then
        begin
          At := I;
          Break;
        end;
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
  SockErr, Len: Integer;
begin
  FD_ZERO(Writable);
  FD_SET(FPeer, Writable);
  FD_ZERO(Failed);
  FD_SET(FPeer, Failed);
  FillChar(Wait, SizeOf(Wait), 0);
  if select(0, nil, @Writable, @Failed, @Wait) <= 0 then Exit;
  SockErr := 0;
  Len := SizeOf(SockErr);
  getsockopt(FPeer, SOL_SOCKET, SO_ERROR, PChar(@SockErr), Len);
  if FD_ISSET(FPeer, Failed) or (SockErr <> 0) then
  begin
    if (SockErr = 0) or (SockErr = WSAECONNREFUSED) then
      DropPeer(Local('no launcher is hosting there', 'dort ist keine Lobby offen'))
    else if SockErr = WSAETIMEDOUT then
      DropPeer(Local('no answer', 'keine Antwort'))
    else if (SockErr = WSAENETUNREACH) or (SockErr = WSAEHOSTUNREACH) then
      DropPeer(Local('address not reachable', 'Adresse nicht erreichbar'))
    else
      DropPeer(SysErrorMessage(SockErr));
  end
  else
  begin
    FHeard := GetTickCount;
    FPinged := FHeard;
    FInput := '';
    FOutput := '';
    { Connected, but not greeted. The host speaks first, so that a guest it refuses can still read why. }
    FPeerProtocol := '?';
  end;
end;

function TLobby.Pause: Integer;
const
  Short = 100;
  Long = 500;
begin
  if (FState = lsBrowsing) and FHasRound and (FNext >= Length(FNetworks) * 256) then Result := Long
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
    if (FFinder <> INVALID_SOCKET) and FSearching and (FState in [lsBrowsing, lsJoining]) then Ask;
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
  if (FState = lsJoining) and (FPeerProtocol = '') then Connecting
  else
  begin
    FlushSend;
    if FPeer <> INVALID_SOCKET then Read;
  end;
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
