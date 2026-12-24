unit LANPLAY;

interface

uses Windows, LANCODE;

const
  LanMaxStateBytes = 8 * 1024 * 1024;
  LanMaxActionBytes = 1024;

type
  TLanCapture = procedure(var State: AnsiString; var GuestMayAct: Boolean);
  TLanCaptureFigures = procedure(var Figures: TLanFigures);
  { True if the last captured state misses something the guest should not wait for. }
  TLanUrgent = function: Boolean;
  { Changes lists what differs from Previous. }
  TLanApplyState = function(const State, Previous: AnsiString; Changes: TLanCoder): Boolean;
  TLanShowFigures = function(const Figures: TLanFigures): Boolean;
  TLanSound = packed record
    Effect, TileX, TileY: Byte;
  end;
  { False if there is no such sound. }
  TLanPlaySound = function(const Sound: TLanSound): Boolean;
  TLanAction = function(const Action: AnsiString): Boolean;
  { Where a player points: a tile, and the way from its middle in 64ths of a tile. }
  TLanCursor = packed record
    TileX, TileY: Byte;
    AcrossX, AcrossY: ShortInt;
  end;
  TLanCount = record
    Packets, Bytes: Integer;
  end;
  { Totals since the program started, over all connections. }
  TLanTraffic = record
    Sent, Received: TLanCount;
    WorldBytes, UpdateBytes: Integer; { the world's size and its last update as sent }
    Answers, AnswerMicroseconds: Integer; { the guest's actions, and the last one's wait for a world }
    Updates, UpdateMicroseconds: Integer; { worlds captured or received, and the time spent on them }
    { Times between worlds sent or received, and how much each differed from the one before. }
    Intervals, JitterMicroseconds: Integer;
  end;

var
  Traffic: TLanTraffic;

{ Address is this computer's one to listen at, or empty for all. Game is the window that the host's questions stay in front of. }
procedure StartHost(const Address: string; Game: HWND; Capture: TLanCapture; CaptureFigures: TLanCaptureFigures;
  Urgent: TLanUrgent; Act: TLanAction; German: Boolean = False);
procedure StartGuest(IP: string; Apply: TLanApplyState; Show: TLanShowFigures; PlaySound: TLanPlaySound;
  German: Boolean = False);
procedure StopHost;
procedure StopGuest;
procedure Stop;
function Connected: Boolean;
function IsGuest: Boolean;
function GuestTurn: Boolean;
function GuestStatus: string;
procedure InvalidateGuestTurn;
procedure SendAction(const Action: AnsiString);
{ Call it often; it sends only changes, and not too many. }
procedure SendCursor(const Cursor: TLanCursor; OnMap: Boolean);
{ False while the other player does not point at the map. }
function OtherCursor(var Cursor: TLanCursor): Boolean;
{ From the host to the guest. }
procedure SendSound(const Sound: TLanSound);
{ The host's figures have moved. }
procedure EndHostTick;
{ Moves the guest's figures as the host's moved in one tick. }
procedure PlayGuestTick;

implementation

uses Messages, WinSock, SysUtils, Classes, Controls, Forms, ExtCtrls, StdCtrls;

const
  Title = 'Holiday Island LAN';
  LanPort = 17492;
  Loopback = '127.0.0.1';
  { The first message. The launcher finds this text in the program and lets only players with the same one start a game.
    Raise the number, always three digits, when the messages, the world data or the host's handling of a guest's actions
    change. }
  WireHello: array[0..28] of Char = 'Holiday LAN protocol HILAN006';
  MaxHelloBytes = 64;
  { What passes at once and is not part of the world; its size tells which: a pointer, nothing if it leaves the map,
    or a sound. }
  MsgMoment = 0;
  MsgHello = 1;
  MsgApproved = 2;
  MsgDeclined = 3;
  MsgBusy = 4;
  MsgState = 5;
  MsgAction = 6;
  MsgPing = 7;
  KindBits = 3;
  MaxHeaderBytes = 4;
  SocketMessage = WM_USER;
  { The guest plays figures a message late, so waiting costs no smoothness. }
  TicksPerState = 10;
  UrgentTicks = 2;
  LateTicks = 3; { waiting beyond a full message before the guest catches up }
  StateInterval = 300; { while the game does not tick }
  LongestInterval = 3000000; { microseconds; anything longer was a pause }
  PingInterval = 5000;
  CursorInterval = 50;
  ConnectTimeout = 5000;
  ApprovalTimeout = 60000;
  PeerTimeout = 15000;
  ReconnectInterval = 3000;
  ActionQueueLimit = 64 * 1024;
  IoBudget = 2 * 1024 * 1024;

type
  TPeerState = (psIdle, psRetry, psConnecting, psHello, psApproval, psActive, psDeclining);

  THostWindow = class(TForm)
  private
    FGame: HWND;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
  end;

  TLanPeer = class
  private
    FHosting, FGerman, FSocketReady, FInTick, FStopping: Boolean;
    FListener, FSocket: TSocket;
    FState: TPeerState;
    FTimer: TTimer;
    FWindow: HWND; { gets SocketMessage, so that packets need not wait for the timer }
    FCoder: TLanCoder;
    FPublishNow, FCursorSent, FCursorSeen: Boolean;
    FCursor, FOtherCursor: TLanCursor;
    FCursorAt: DWORD;
    FActionAt, FLastWorld: Int64;
    FLastInterval: Integer; { microseconds between the last two worlds }
    FHostWindow: THostWindow;
    FHostStatus: TLabel;
    FApprove, FDecline: TButton;
    FPeerIP, FInvite, FStatus: string;
    FRemoteAddress: LongWord;
    FCapture: TLanCapture;
    FCaptureFigures: TLanCaptureFigures;
    FUrgent: TLanUrgent;
    FApply: TLanApplyState;
    FShow: TLanShowFigures;
    FPlaySound: TLanPlaySound;
    FAct: TLanAction;
    FSteps: array of TLanFigures; { the host's ticks not yet sent, or the guest's not yet shown }
    FFigures: TLanFigures; { the last ones sent }
    FBaseline, FSend, FInput, FBody: AnsiString;
    FTurn, FPublishedTurn, FTurnSerial: Integer;
    FKind, FBytes: Integer; { of the packet in FBody }
    FReadAt, FSent: Integer;
    FOpened, FLastRead, FLastWrite, FLastState, FActionWindow: DWORD;
    FActions: Integer;
    function Local(const English, German: string): string;
    procedure CreateHostWindow(Game: HWND);
    procedure ApproveClick(Sender: TObject);
    procedure DeclineClick(Sender: TObject);
    procedure HandleMessage(var Message: TMessage);
    procedure OpenSocket(ASocket: TSocket; State: TPeerState);
    procedure AcceptGuest;
    function Greeting: string;
    function Unreachable: string;
    procedure TryDial;
    procedure CheckConnect;
    procedure Drop(const Reason: string; Retry: Boolean);
    procedure SetStatus(const Status: string);
    procedure Queue(Kind: Integer; const Payload; Bytes: Integer);
    procedure QueueEmpty(Kind: Integer);
    procedure Flush;
    function TakePacket: Boolean;
    procedure ReadPackets;
    function PacketIsAllowed: Boolean;
    function DeliverPacket: Boolean;
    procedure CountWorld;
    procedure PublishState;
    procedure AddStep(const Figures: TLanFigures);
    procedure DropSteps(Count: Integer);
    procedure PlayTick;
    procedure EndTick;
    function DecodeState(var State: AnsiString; var Turn: Integer; var NewWorld: Boolean): Boolean;
    function ReceiveState: Boolean;
    procedure Tick(Sender: TObject);
  public
    constructor Create(Hosting, German: Boolean);
    destructor Destroy; override;
    procedure Listen(const Address: string; Game: HWND; Capture: TLanCapture; CaptureFigures: TLanCaptureFigures;
      Urgent: TLanUrgent; Act: TLanAction);
    procedure Dial(IP: string; Apply: TLanApplyState; Show: TLanShowFigures; PlaySound: TLanPlaySound);
    procedure Stop;
  end;

var
  Peer: TLanPeer;
  GuestError: string;

function MinInt(A, B: Integer): Integer;
begin
  if A < B then Result := A else Result := B;
end;

function ParseIPv4(const IP: string; var Address: LongWord): Boolean;
var
  I, Part, Digits, Dots: Integer;
begin
  Result := False;
  Address := 0;
  Part := 0;
  Digits := 0;
  Dots := 0;
  for I := 1 to Length(IP) do
    if IP[I] = '.' then
    begin
      if (Digits = 0) or (Dots = 3) then Exit;
      Address := (Address shl 8) or LongWord(Part);
      Inc(Dots);
      Part := 0;
      Digits := 0;
    end
    else
    begin
      if not (IP[I] in ['0'..'9']) then Exit;
      Part := Part * 10 + Ord(IP[I]) - Ord('0');
      Inc(Digits);
      if (Part > 255) or (Digits > 3) then Exit;
    end;
  if (Dots <> 3) or (Digits = 0) then Exit;
  Address := (Address shl 8) or LongWord(Part);
  if ((Address shr 24) = 0) or ((Address shr 24) >= 224) then Exit;
  Address := htonl(Address);
  Result := True;
end;

function Addresses: string;
var
  Name: array[0..255] of Char;
  Entry: PHostEnt;
  Addr: ^PInAddr;
  IP: string;
begin
  Result := '';
  if gethostname(Name, SizeOf(Name)) = 0 then
  begin
    Entry := gethostbyname(Name);
    if (Entry <> nil) and (Entry^.h_addrtype = AF_INET) and
       (Entry^.h_length = SizeOf(TInAddr)) then
    begin
      Addr := Pointer(Entry^.h_addr_list);
      while Addr^ <> nil do
      begin
        IP := inet_ntoa(Addr^^);
        if Length(Result) + Length(IP) > 64 then Break; { two lines of the host window }
        if Result <> '' then Result := Result + ', ';
        Result := Result + IP;
        Inc(Addr);
      end;
    end;
  end;
end;

function MakeNonblocking(Socket: TSocket): Boolean;
var
  Enabled: u_long;
begin
  Enabled := 1;
  Result := ioctlsocket(Socket, FIONBIO, Enabled) = 0;
end;

function NewSocket: TSocket;
begin
  Result := WinSock.socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
  if (Result <> INVALID_SOCKET) and not MakeNonblocking(Result) then
  begin
    closesocket(Result);
    Result := INVALID_SOCKET;
  end;
end;

function TLanPeer.Local(const English, German: string): string;
begin
  if FGerman then Result := German else Result := English;
end;

constructor TLanPeer.Create(Hosting, German: Boolean);
var
  Info: TWSAData;
begin
  inherited Create;
  FListener := INVALID_SOCKET;
  FSocket := INVALID_SOCKET;
  FGerman := German;
  if WSAStartup($0101, Info) <> 0 then
    raise Exception.Create(Local('Windows networking could not start.',
      'Das Windows-Netzwerk konnte nicht gestartet werden.'));
  FSocketReady := True;
  FHosting := Hosting;
  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.Interval := 20;
  FTimer.OnTimer := Tick;
  FWindow := Classes.AllocateHWnd(HandleMessage);
end;

destructor TLanPeer.Destroy;
begin
  FTimer.Free;
  if FWindow <> 0 then Classes.DeallocateHWnd(FWindow);
  FCoder.Free;
  if FListener <> INVALID_SOCKET then closesocket(FListener);
  if FSocket <> INVALID_SOCKET then closesocket(FSocket);
  if FSocketReady then WSACleanup;
  FHostWindow.Free;
  inherited Destroy;
end;

{ Owned by the game's window. Otherwise a click on a full-screen game hides the question. }
procedure THostWindow.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WndParent := FGame;
end;

procedure TLanPeer.CreateHostWindow(Game: HWND);
begin
  FHostWindow := THostWindow.CreateNew(nil);
  FHostWindow.FGame := Game;
  FHostWindow.Caption := Title + Local(' - Host', ' - Gastgeber');
  FHostWindow.Position := poScreenCenter;
  FHostWindow.BorderStyle := bsDialog;
  FHostWindow.ClientWidth := 430;
  FHostWindow.ClientHeight := 120;
  FHostStatus := TLabel.Create(FHostWindow);
  FHostStatus.Parent := FHostWindow;
  FHostStatus.AutoSize := False;
  FHostStatus.WordWrap := True;
  FHostStatus.SetBounds(14, 14, 402, 56);
  FApprove := TButton.Create(FHostWindow);
  FApprove.Parent := FHostWindow;
  FApprove.Caption := Local('&Allow Guest', 'Gast &zulassen');
  FApprove.SetBounds(202, 78, 102, 28);
  FApprove.OnClick := ApproveClick;
  FDecline := TButton.Create(FHostWindow);
  FDecline.Parent := FHostWindow;
  FDecline.Caption := Local('&Decline', '&Ablehnen');
  FDecline.SetBounds(314, 78, 102, 28);
  FDecline.OnClick := DeclineClick;
end;

procedure TLanPeer.SetStatus(const Status: string);
begin
  FStatus := Status;
  if not FHosting then Exit;
  FHostStatus.Caption := Status;
  FApprove.Visible := FState = psApproval;
  FDecline.Visible := FState = psApproval;
end;

procedure TLanPeer.Listen(const Address: string; Game: HWND; Capture: TLanCapture; CaptureFigures: TLanCaptureFigures;
  Urgent: TLanUrgent; Act: TLanAction);
var
  Addr: TSockAddrIn;
  Own: string;
  Bound: LongWord;
begin
  Bound := INADDR_ANY;
  if (Address <> '') and not ParseIPv4(Address, Bound) then
    raise Exception.Create(Local('Invalid host address: ', 'Ung'#252'ltige Adresse des Gastgebers: ') + Address);
  FListener := NewSocket;
  if FListener = INVALID_SOCKET then
    raise Exception.Create(Local('Could not open the LAN listener.', 'Der LAN-Port konnte nicht ge'#246'ffnet werden.'));
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LanPort);
  Addr.sin_addr.S_addr := Bound;
  if (bind(FListener, Addr, SizeOf(Addr)) <> 0) or (WinSock.listen(FListener, 1) <> 0) then
    raise Exception.Create(Local('Could not listen on TCP port ', 'TCP-Port nicht verf'#252'gbar: ') +
      IntToStr(LanPort) + '.');
  FCapture := Capture;
  FCaptureFigures := CaptureFigures;
  FUrgent := Urgent;
  FAct := Act;
  if Address = '' then Own := Addresses else Own := Address;
  if Own = '' then Own := Local('your local IPv4 address', 'Ihrer lokalen IPv4-Adresse');
  { Guests come through the launcher's tunnel. }
  if Address = Loopback then FInvite := Local('Waiting for the other player.', 'Warte auf den anderen Spieler.')
  else FInvite := Local('Listening on TCP ', 'Warte auf TCP-Port ') + IntToStr(LanPort) +
    '.'#13#10 + Local('Guest joins ', 'Gast verbindet sich mit ') + Own + '.';
  CreateHostWindow(Game);
  SetStatus(FInvite);
  FHostWindow.Show;
  FTimer.Enabled := True;
end;

procedure TLanPeer.HandleMessage(var Message: TMessage);
begin
  if Message.Msg = SocketMessage then Tick(nil)
  else Message.Result := DefWindowProc(FWindow, Message.Msg, Message.WParam, Message.LParam);
end;

procedure TLanPeer.OpenSocket(ASocket: TSocket; State: TPeerState);
var
  Enabled: Integer;
begin
  FSocket := ASocket;
  Enabled := 1;
  setsockopt(FSocket, IPPROTO_TCP, TCP_NODELAY, PChar(@Enabled), SizeOf(Enabled));
  { The timer still polls the socket, so a refused request only costs speed. }
  WSAAsyncSelect(FSocket, FWindow, SocketMessage, FD_READ or FD_WRITE or FD_CONNECT or FD_CLOSE);
  FreeAndNil(FCoder);
  FCoder := TLanCoder.Create;
  FPublishNow := False;
  FCursorSent := False;
  FCursorSeen := False;
  FActionAt := 0;
  FLastWorld := 0;
  FLastInterval := 0;
  FState := State;
  FOpened := GetTickCount;
  FLastRead := FOpened;
  FLastWrite := FOpened;
  FLastState := FOpened;
  FActionWindow := FOpened;
  FActions := 0;
end;

procedure TLanPeer.Dial(IP: string; Apply: TLanApplyState; Show: TLanShowFigures; PlaySound: TLanPlaySound);
begin
  if not ParseIPv4(IP, FRemoteAddress) then
  begin
    SetStatus(Local('Use the host''s IPv4 address, for example 192.168.1.10.',
      'IPv4-Adresse des Gastgebers eingeben, z. B. 192.168.1.10.'));
    Exit;
  end;
  FPeerIP := IP;
  FApply := Apply;
  FShow := Show;
  FPlaySound := PlaySound;
  TryDial;
  FTimer.Enabled := True;
end;

{ The launcher's tunnel accepts the connection itself, whether or not the host is still there. }
function TLanPeer.Greeting: string;
begin
  if FPeerIP = Loopback then Result := Local('Waiting for the other player.', 'Warte auf den anderen Spieler.')
  else Result := Local('Waiting for the host to approve.', 'Warte auf Zustimmung des Gastgebers.');
end;

function TLanPeer.Unreachable: string;
begin
  if FPeerIP = Loopback then Result := Local('The other player could not be reached.', 'Der andere Spieler ist nicht erreichbar.')
  else Result := FPeerIP + Local(' could not be reached.', ' ist nicht erreichbar.');
end;

procedure TLanPeer.TryDial;
var
  Addr: TSockAddrIn;
  S: TSocket;
begin
  S := NewSocket;
  if S = INVALID_SOCKET then
  begin
    Drop(Local('Could not open the LAN connection.', 'LAN-Verbindung konnte nicht ge'#246'ffnet werden.'), True);
    Exit;
  end;
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LanPort);
  Addr.sin_addr.S_addr := FRemoteAddress;
  OpenSocket(S, psConnecting);
  if FPeerIP = Loopback then SetStatus(Local('Connecting to the other player...', 'Verbinde mit dem anderen Spieler...'))
  else SetStatus(Local('Connecting to ', 'Verbinde mit ') + FPeerIP + '...');
  if connect(S, Addr, SizeOf(Addr)) = 0 then
  begin
    FState := psApproval;
    Queue(MsgHello, WireHello, SizeOf(WireHello));
    SetStatus(Greeting);
  end
  else if WSAGetLastError <> WSAEWOULDBLOCK then
    Drop(Unreachable, True);
end;

procedure TLanPeer.CheckConnect;
var
  WriteSet, ErrorSet: TFDSet;
  Timeout: TTimeVal;
  Error, ErrorSize, Ready: Integer;
begin
  FD_ZERO(WriteSet);
  FD_SET(FSocket, WriteSet);
  ErrorSet := WriteSet;
  FillChar(Timeout, SizeOf(Timeout), 0);
  Ready := select(0, nil, @WriteSet, @ErrorSet, @Timeout);
  if (Ready = 0) and (GetTickCount - FOpened < ConnectTimeout) then Exit;
  Error := 0;
  ErrorSize := SizeOf(Error);
  if (Ready <= 0) or (ErrorSet.fd_count <> 0) or
     (getsockopt(FSocket, SOL_SOCKET, SO_ERROR, PChar(@Error), ErrorSize) <> 0) or (Error <> 0) then
    Drop(Unreachable, True)
  else
  begin
    FState := psApproval;
    FOpened := GetTickCount;
    Queue(MsgHello, WireHello, SizeOf(WireHello));
    SetStatus(Greeting);
  end;
end;

procedure TLanPeer.AcceptGuest;
var
  S: TSocket;
  Addr: TSockAddrIn;
  AddrSize: Integer;
  Reply: Byte;
begin
  AddrSize := SizeOf(Addr);
  S := accept(FListener, @Addr, @AddrSize);
  if S = INVALID_SOCKET then Exit;
  if not MakeNonblocking(S) then
  begin
    closesocket(S);
    Exit;
  end;
  if FState <> psIdle then
  begin
    Reply := MsgBusy;
    send(S, Reply, SizeOf(Reply), 0);
    closesocket(S);
    Exit;
  end;
  FPeerIP := inet_ntoa(Addr.sin_addr);
  OpenSocket(S, psHello);
end;

procedure TLanPeer.ApproveClick(Sender: TObject);
begin
  if FInTick or (FState <> psApproval) then Exit;
  FState := psActive;
  FLastRead := GetTickCount;
  QueueEmpty(MsgApproved);
  SetStatus(Local('Guest connected from ', 'Gast verbunden von ') + FPeerIP + '.');
  FHostWindow.Hide;
end;

procedure TLanPeer.DeclineClick(Sender: TObject);
begin
  if FInTick or (FState <> psApproval) then Exit;
  FState := psDeclining;
  FOpened := GetTickCount;
  QueueEmpty(MsgDeclined);
  SetStatus(FInvite);
  FHostWindow.Hide;
end;

procedure TLanPeer.Drop(const Reason: string; Retry: Boolean);
var
  WasActive: Boolean;
begin
  WasActive := FState = psActive;
  if FSocket <> INVALID_SOCKET then closesocket(FSocket);
  FSocket := INVALID_SOCKET;
  FState := psIdle;
  FReadAt := 0;
  FSent := 0;
  FInput := '';
  FBody := '';
  FSend := '';
  FBaseline := '';
  FFigures := nil;
  FSteps := nil;
  FTurn := 0;
  FPublishedTurn := 0;
  if FHosting then
  begin
    SetStatus(Reason + #13#10 + FInvite);
    if WasActive then FHostWindow.Show;
  end
  else if Retry then
  begin
    FState := psRetry;
    FOpened := GetTickCount;
    SetStatus(Reason + Local(' Retrying...', ' Neuer Versuch folgt.'));
  end
  else
  begin
    SetStatus(Reason);
    FTimer.Enabled := False;
  end;
end;

{ A packet starts with its kind and the size of its body in one number, seven bits to a byte, lowest first. }
procedure TLanPeer.Queue(Kind: Integer; const Payload; Bytes: Integer);
var
  Header: AnsiString;
  Rest, OldLength: Integer;
begin
  Header := '';
  Rest := Kind or (Bytes shl KindBits);
  while Rest > 127 do
  begin
    Header := Header + Char(Rest and 127 or 128);
    Rest := Rest shr 7;
  end;
  Header := Header + Char(Rest);
  if Length(FSend) = 0 then FLastWrite := GetTickCount;
  FSend := FSend + Header;
  OldLength := Length(FSend);
  SetLength(FSend, OldLength + Bytes);
  if Bytes <> 0 then Move(Payload, FSend[OldLength + 1], Bytes);
  Inc(Traffic.Sent.Packets);
end;

procedure TLanPeer.QueueEmpty(Kind: Integer);
begin
  Queue(Kind, Kind, 0);
end;

procedure TLanPeer.Flush;
var
  Sent: Integer;
begin
  if FSent = Length(FSend) then Exit;
  Sent := send(FSocket, FSend[FSent + 1], MinInt(Length(FSend) - FSent, IoBudget), 0);
  if Sent > 0 then
  begin
    FLastWrite := GetTickCount;
    Inc(FSent, Sent);
    Inc(Traffic.Sent.Bytes, Sent);
    if FSent = Length(FSend) then
    begin
      FSent := 0;
      FSend := '';
    end;
  end
  else if (Sent = 0) or (WSAGetLastError <> WSAEWOULDBLOCK) then Drop(Local('Connection lost.', 'Verbindung unterbrochen.'), True);
end;

function TLanPeer.PacketIsAllowed: Boolean;
begin
  Result := False;
  case FKind of
    MsgHello: Result := FHosting and (FState = psHello) and (FBytes <= MaxHelloBytes);
    MsgApproved, MsgDeclined, MsgBusy:
      Result := not FHosting and (FState = psApproval) and (FBytes = 0);
    MsgMoment:
      Result := (FState = psActive) and ((FBytes = 0) or (FBytes = SizeOf(TLanCursor)) or
        not FHosting and (FBytes = SizeOf(TLanSound)));
    MsgPing: Result := (FState = psActive) and (FBytes = 0);
    MsgState:
      Result := not FHosting and (FState = psActive) and
        (FBytes <= LanMaxStateBytes);
    MsgAction:
      Result := FHosting and (FState = psActive) and (FBytes > 1) and
        (FBytes <= 1 + LanMaxActionBytes);
  end;
end;

procedure CountUpdate(Started: Int64);
var
  Now, Frequency: Int64;
begin
  QueryPerformanceCounter(Now);
  QueryPerformanceFrequency(Frequency);
  Inc(Traffic.Updates);
  Inc(Traffic.UpdateMicroseconds, (Now - Started) * 1000000 div Frequency);
end;

function TLanPeer.DeliverPacket: Boolean;
var
  Started: Int64;
  Now: DWORD;
  Sound: TLanSound;
begin
  Result := True;
  case FKind of
    MsgMoment:
      if FBytes = SizeOf(TLanSound) then
      begin
        Move(FBody[1], Sound, SizeOf(Sound));
        Result := FPlaySound(Sound);
      end
      else
      begin
        FCursorSeen := FBytes <> 0;
        if not FCursorSeen then Exit;
        Move(FBody[1], FOtherCursor, SizeOf(FOtherCursor));
        Result := (FOtherCursor.TileX < LanSide) and (FOtherCursor.TileY < LanSide);
      end;
    MsgHello:
      begin
        if FBody <> WireHello then
        begin
          Drop(Local('The guest has another version of the game.', 'Der Gast hat eine andere Version des Spiels.'), False);
          Exit;
        end;
        FState := psApproval;
        FOpened := GetTickCount;
        if FPeerIP = Loopback then SetStatus(Local('Allow the other player to join?', 'Den anderen Spieler zulassen?'))
        else SetStatus(Local('Allow the Holiday Island guest at ', 'Gast mit Adresse ') +
          FPeerIP + Local(' to join?', ' zulassen?') + #13#10 + FInvite);
        FHostWindow.Show;
        FHostWindow.BringToFront;
      end;
    MsgApproved:
      begin
        FState := psActive;
        SetStatus(Local('Connected. Waiting for game state...', 'Verbunden. Warte auf Spielstand...'));
      end;
    MsgDeclined: Drop(Local('Host declined the connection.', 'Gastgeber hat die Verbindung abgelehnt.'), False);
    MsgBusy: Drop(Local('The host already has a guest or approval request.', 'Gastgeber hat bereits einen Gast oder eine Anfrage.'), True);
    MsgState:
      begin
        QueryPerformanceCounter(Started);
        Result := ReceiveState;
        CountUpdate(Started);
      end;
    MsgAction:
      begin
        Now := GetTickCount;
        if Now - FActionWindow >= 1000 then
        begin
          FActionWindow := Now;
          FActions := 0;
        end;
        Inc(FActions);
        Result := FActions <= 200;
        { Too late if the game was paused or saved meanwhile. }
        if Result and (FTurn <> 0) and (Ord(FBody[1]) = Byte(FTurn)) then
        begin
          Result := FAct(Copy(FBody, 2, LanMaxActionBytes));
          FPublishNow := True;
        end;
      end;
  end;
end;

{ Moves the next whole packet from FInput to FKind and FBody. Drops the connection if its header is wrong. }
function TLanPeer.TakePacket: Boolean;
var
  At, Shift, Header: Integer;
begin
  Result := False;
  At := FReadAt;
  Shift := 0;
  Header := 0;
  repeat
    if At = Length(FInput) then Exit;
    Inc(At);
    Header := Header or ((Ord(FInput[At]) and 127) shl Shift);
    Inc(Shift, 7);
  until (Ord(FInput[At]) < 128) or (At - FReadAt = MaxHeaderBytes);
  FKind := Header and (1 shl KindBits - 1);
  FBytes := Header shr KindBits;
  if (Ord(FInput[At]) > 127) or not PacketIsAllowed then
  begin
    Drop(Local('Invalid LAN message or incompatible version.', 'Ung'#252'ltige LAN-Nachricht oder falsche Version.'), False);
    Exit;
  end;
  if Length(FInput) - At < FBytes then Exit;
  FBody := Copy(FInput, At + 1, FBytes);
  FReadAt := At + FBytes;
  if FReadAt = Length(FInput) then
  begin
    FInput := '';
    FReadAt := 0;
  end;
  Result := True;
end;

procedure TLanPeer.ReadPackets;
var
  Buffer: array[0..16383] of Char;
  Received, Budget, Packets, OldLength: Integer;
begin
  Budget := IoBudget;
  Packets := 0;
  repeat
    while (Packets < 64) and TakePacket do
    begin
      FLastRead := GetTickCount;
      Inc(Packets);
      Inc(Traffic.Received.Packets);
      if not DeliverPacket then Drop(Local('Invalid LAN game data.', 'Ung'#252'ltige LAN-Spieldaten.'), False);
      if FStopping then Exit;
    end;
    if (FSocket = INVALID_SOCKET) or (Packets = 64) or (Budget <= 0) then Exit;
    Received := recv(FSocket, Buffer, SizeOf(Buffer), 0);
    if Received <= 0 then
    begin
      if (Received = 0) or (WSAGetLastError <> WSAEWOULDBLOCK) then
        if not FHosting and (FState = psApproval) then
          Drop(Local('The host closed the connection. Both games need the same version.',
            'Verbindung vom Gastgeber beendet. Beide Spiele brauchen dieselbe Version.'), True)
        else Drop(Local('Connection closed.', 'Verbindung geschlossen.'), True);
      Exit;
    end;
    Inc(Traffic.Received.Bytes, Received);
    Dec(Budget, Received);
    if FReadAt > 0 then Delete(FInput, 1, FReadAt);
    FReadAt := 0;
    OldLength := Length(FInput);
    SetLength(FInput, OldLength + Received);
    Move(Buffer, FInput[OldLength + 1], Received);
  until False;
end;

procedure TLanPeer.CountWorld;
var
  Now, Frequency, Interval: Int64;
begin
  QueryPerformanceCounter(Now);
  QueryPerformanceFrequency(Frequency);
  Interval := (Now - FLastWorld) * 1000000 div Frequency;
  if (FLastWorld = 0) or (Interval > LongestInterval) then Interval := 0;
  if (Interval > 0) and (FLastInterval > 0) then
  begin
    Inc(Traffic.Intervals);
    Inc(Traffic.JitterMicroseconds, Abs(Interval - FLastInterval));
  end;
  FLastWorld := Now;
  FLastInterval := Interval;
end;

procedure TLanPeer.AddStep(const Figures: TLanFigures);
begin
  SetLength(FSteps, Length(FSteps) + 1);
  FSteps[High(FSteps)] := Figures;
end;

procedure TLanPeer.DropSteps(Count: Integer);
var
  I: Integer;
begin
  for I := Count to High(FSteps) do FSteps[I - Count] := FSteps[I];
  SetLength(FSteps, Length(FSteps) - Count);
end;

procedure TLanPeer.PublishState;
var
  CapturedTurn, NewWorld, Moved: Boolean;
  Turn, I: Integer;
  State, Body: AnsiString;
  Figures: TLanFigures;
begin
  CapturedTurn := False;
  FCapture(State, CapturedTurn);
  if FStopping then Exit;
  if (State = '') or (Length(State) > LanMaxStateBytes) then
  begin
    Drop(Local('The game state exceeds the LAN size limit.', 'Spielstand '#252'berschreitet die LAN-Gr'#246#223'engrenze.'), False);
    Exit;
  end;
  Turn := FTurn;
  if not CapturedTurn then Turn := 0
  else if FTurn = 0 then
  begin
    if FTurnSerial = High(Integer) then FTurnSerial := 0;
    Inc(FTurnSerial);
    Turn := FTurnSerial;
  end;

  NewWorld := State <> FBaseline;
  { An action can add figures between ticks. After a long stall the figures jump. }
  FCaptureFigures(Figures);
  if Length(FSteps) > MaxLanSteps then FSteps := nil;
  if Length(FSteps) > 0 then Moved := not SameLanFigures(Figures, FSteps[High(FSteps)])
  else Moved := not SameLanFigures(Figures, FFigures);
  if (Turn = FPublishedTurn) and not NewWorld and not Moved and (Length(FSteps) = 0) then Exit;
  FCoder.StartEncoding;
  if FCoder.Flag(LanHasTurn, Turn <> FPublishedTurn) then FCoder.Serial(Turn);
  if FCoder.Flag(LanHasWorld, NewWorld) then FCoder.CodeWorld(State, FBaseline);
  for I := 0 to High(FSteps) do
  begin
    FCoder.Flag(LanHasFigures, True);
    FCoder.CodeFigures(FSteps[I], State, FCoder.Flag(LanFiguresTicked, True));
  end;
  if FCoder.Flag(LanHasFigures, Moved) then FCoder.CodeFigures(Figures, State, FCoder.Flag(LanFiguresTicked, False));
  if Moved then FCoder.Flag(LanHasFigures, False);
  Body := FCoder.FinishEncoding;
  Traffic.UpdateBytes := -Length(FSend);
  Queue(MsgState, Pointer(Body)^, Length(Body));
  Inc(Traffic.UpdateBytes, Length(FSend));
  Traffic.WorldBytes := Length(State);
  CountWorld;
  FBaseline := State;
  FFigures := Figures;
  FSteps := nil;
  FTurn := Turn;
  FPublishedTurn := Turn;
end;

{ The parts come in the order in which PublishState writes them. }
function TLanPeer.DecodeState(var State: AnsiString; var Turn: Integer; var NewWorld: Boolean): Boolean;
var
  Figures: TLanFigures;
  Added: Integer;
begin
  Result := False;
  try
    FCoder.StartDecoding(FBody);
    Turn := FTurn;
    if FCoder.Flag(LanHasTurn, False) then Turn := FCoder.Serial(0);
    NewWorld := FCoder.Flag(LanHasWorld, False);
    if NewWorld then FCoder.CodeWorld(State, FBaseline) else State := FBaseline;
    if (State = '') or (Length(State) > LanMaxStateBytes) or (Turn < 0) then Exit;
    Added := 0;
    while FCoder.Flag(LanHasFigures, False) do
    begin
      if Added > MaxLanSteps then Exit;
      Inc(Added);
      FCoder.CodeFigures(Figures, State, FCoder.Flag(LanFiguresTicked, False));
      AddStep(Figures);
    end;
    FCoder.FinishDecoding;
    Result := True;
  except
    on ELanData do;
  end;
end;

function TLanPeer.ReceiveState: Boolean;
var
  Now, Frequency: Int64;
  Turn: Integer;
  NewWorld, First: Boolean;
  State: AnsiString;
begin
  Result := False;
  First := FBaseline = '';
  if not DecodeState(State, Turn, NewWorld) then Exit;
  Traffic.WorldBytes := Length(State);
  Traffic.UpdateBytes := Length(FBody) + 1 + Ord(FBytes > 15) + Ord(FBytes > 2047);
  CountWorld;
  if FActionAt <> 0 then
  begin
    QueryPerformanceCounter(Now);
    QueryPerformanceFrequency(Frequency);
    Inc(Traffic.Answers);
    Traffic.AnswerMicroseconds := (Now - FActionAt) * 1000000 div Frequency;
    FActionAt := 0;
  end;
  if NewWorld and not FApply(State, FBaseline, FCoder) then Exit;
  if FStopping then
  begin
    Result := True;
    Exit;
  end;
  FBaseline := State;
  FTurn := Turn;
  { Nothing plays the steps while the game is behind a dialog. }
  if First or (Length(FSteps) > 3 * TicksPerState) then
  begin
    if Length(FSteps) > 1 then DropSteps(Length(FSteps) - 1);
    if (Length(FSteps) = 1) and not FShow(FSteps[0]) then Exit;
    FSteps := nil;
  end;
  if First then SetStatus(Local('Connected to ', 'Verbunden mit ') + FPeerIP + '.');
  Result := True;
end;

procedure TLanPeer.PlayTick;
var
  Figures: TLanFigures;
begin
  if Length(FSteps) = 0 then Exit;
  if Length(FSteps) > TicksPerState + LateTicks then DropSteps(1);
  Figures := FSteps[0];
  DropSteps(1);
  if not FShow(Figures) then Drop(Local('Invalid LAN game data.', 'Ung'#252'ltige LAN-Spieldaten.'), False);
end;

procedure TLanPeer.EndTick;
var
  Figures: TLanFigures;
begin
  FLastState := GetTickCount;
  Figures := nil;
  if FBaseline <> '' then
  begin
    FCaptureFigures(Figures);
    AddStep(Figures);
    if (Length(FSteps) < TicksPerState) and ((Length(FSteps) < UrgentTicks) or not FUrgent) then Exit;
  end;
  FPublishNow := True;
  Tick(nil);
end;

procedure TLanPeer.Tick(Sender: TObject);
var
  Started: Int64;
  Now: DWORD;
begin
  if FInTick then Exit;
  FInTick := True;
  try
    if FHosting then AcceptGuest
    else if (FState = psRetry) and (GetTickCount - FOpened >= ReconnectInterval) then TryDial;
    if FState = psConnecting then CheckConnect;
    if FState in [psIdle, psRetry, psConnecting] then Exit;
    Now := GetTickCount;
    case FState of
      psHello:
        if Now - FOpened >= ConnectTimeout then Drop(Local('Guest did not start the LAN handshake.', 'Gast hat keine LAN-Anfrage gesendet.'), False);
      psApproval:
        if Now - FOpened >= ApprovalTimeout then
          if not FHosting and (FPeerIP = Loopback) then Drop(Unreachable, False)
          else Drop(Local('Guest approval timed out.', 'Zeitlimit f'#252'r Zulassung des Gastes erreicht.'), False);
      psActive:
        if (Now - FLastRead >= PeerTimeout) or
           ((Length(FSend) <> 0) and (Now - FLastWrite >= PeerTimeout)) then
          Drop(Local('Connection timed out.', 'Zeitlimit f'#252'r die Verbindung erreicht.'), True);
    end;
    if FState in [psHello, psApproval, psActive] then ReadPackets;
    if not FStopping and (FState = psActive) then
    begin
      if FHosting and (Length(FSend) = 0) and
         (FPublishNow or (GetTickCount - FLastState >= StateInterval)) then
      begin
        FPublishNow := False;
        FLastState := GetTickCount;
        QueryPerformanceCounter(Started);
        PublishState;
        CountUpdate(Started);
      end;
      if not FStopping and (FState = psActive) and (Length(FSend) = 0) and
         (GetTickCount - FLastWrite >= PingInterval) then QueueEmpty(MsgPing);
    end;
    if not FStopping and (FSocket <> INVALID_SOCKET) then Flush;
    if (FState = psDeclining) and ((Length(FSend) = 0) or (Now - FOpened >= ConnectTimeout)) then
      Drop(Local('Guest declined.', 'Gast abgelehnt.'), False);
  finally
    FInTick := False;
    if FStopping then Free;
  end;
end;

procedure TLanPeer.Stop;
begin
  FStopping := True;
  FTimer.Enabled := False;
  if not FInTick then Free;
end;

procedure StartHost(const Address: string; Game: HWND; Capture: TLanCapture; CaptureFigures: TLanCaptureFigures;
  Urgent: TLanUrgent; Act: TLanAction; German: Boolean);
begin
  if Peer <> nil then Exit;
  try
    Peer := TLanPeer.Create(True, German);
    Peer.Listen(Address, Game, Capture, CaptureFigures, Urgent, Act);
  except
    on E: Exception do
    begin
      Stop;
      Application.MessageBox(PChar(AnsiString(E.Message)), Title, MB_OK or MB_ICONERROR);
    end;
  end;
end;

procedure StartGuest(IP: string; Apply: TLanApplyState; Show: TLanShowFigures; PlaySound: TLanPlaySound;
  German: Boolean);
begin
  if Peer <> nil then Exit;
  GuestError := '';
  try
    Peer := TLanPeer.Create(False, German);
    Peer.Dial(IP, Apply, Show, PlaySound);
  except
    on E: Exception do
    begin
      Stop;
      GuestError := E.Message;
    end;
  end;
end;

procedure Stop;
var
  Leaving: TLanPeer;
begin
  Leaving := Peer;
  Peer := nil;
  if Leaving <> nil then Leaving.Stop;
end;

procedure StopHost;
begin
  if (Peer <> nil) and Peer.FHosting then Stop;
end;

procedure StopGuest;
begin
  if IsGuest then Stop;
end;

function Connected: Boolean;
begin
  Result := (Peer <> nil) and (Peer.FState = psActive) and
    (Peer.FHosting or (Peer.FBaseline <> ''));
end;

function IsGuest: Boolean;
begin
  Result := (Peer <> nil) and not Peer.FHosting;
end;

function GuestTurn: Boolean;
begin
  Result := IsGuest and Connected and (Peer.FTurn <> 0);
end;

function GuestStatus: string;
begin
  if IsGuest then Result := Peer.FStatus
  else Result := GuestError;
end;

procedure InvalidateGuestTurn;
begin
  if Peer <> nil then
  begin
    Peer.FTurn := 0;
    Peer.FPublishNow := True;
  end;
end;

procedure EndHostTick;
begin
  if (Peer <> nil) and Peer.FHosting and (Peer.FState = psActive) then Peer.EndTick;
end;

procedure PlayGuestTick;
begin
  if (Peer <> nil) and not Peer.FHosting then Peer.PlayTick;
end;

procedure SendAction(const Action: AnsiString);
var
  Payload: AnsiString;
begin
  if not GuestTurn or Peer.FInTick or (Length(Action) = 0) or
     (Length(Action) > LanMaxActionBytes) then Exit;
  if Length(Peer.FSend) > ActionQueueLimit then
  begin
    Peer.Drop(Peer.Local('Connection stalled while sending an action.',
      'Aktion konnte nicht gesendet werden.'), True);
    Exit;
  end;
  Payload := Char(Byte(Peer.FTurn)) + Action;
  if Peer.FActionAt = 0 then QueryPerformanceCounter(Peer.FActionAt);
  Peer.Queue(MsgAction, Payload[1], Length(Payload));
  Peer.Flush;
end;

procedure SendCursor(const Cursor: TLanCursor; OnMap: Boolean);
begin
  if not Connected or Peer.FInTick or (Length(Peer.FSend) <> 0) or
    (GetTickCount - Peer.FCursorAt < CursorInterval) then Exit;
  if OnMap = Peer.FCursorSent then
    if not OnMap or CompareMem(@Cursor, @Peer.FCursor, SizeOf(Cursor)) then Exit;
  Peer.FCursorAt := GetTickCount;
  Peer.FCursorSent := OnMap;
  Peer.FCursor := Cursor;
  if OnMap then Peer.Queue(MsgMoment, Cursor, SizeOf(Cursor)) else Peer.QueueEmpty(MsgMoment);
  Peer.Flush;
end;

procedure SendSound(const Sound: TLanSound);
begin
  if (Peer = nil) or not Peer.FHosting or not Connected then Exit;
  Peer.Queue(MsgMoment, Sound, SizeOf(Sound));
  if not Peer.FInTick then Peer.Flush;
end;

function OtherCursor(var Cursor: TLanCursor): Boolean;
begin
  Result := Connected and Peer.FCursorSeen;
  if Result then Cursor := Peer.FOtherCursor;
end;

initialization
finalization
  Stop;
end.
