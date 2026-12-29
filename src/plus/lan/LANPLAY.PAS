unit LANPLAY;

interface

uses Windows, LANCODE;

const
  LanMaxActionBytes = 64;
  LanMaxTextLength = 160;

type
  { The parameters of MONITOR.QueueNewsMessage. }
  TLanNews = packed record
    Kind, FirstName, SecondName: Byte;
    FirstAmount, SecondAmount, Point: LongInt;
  end;
  { Where a player points: a tile, and the way from its middle in 64ths of a tile. }
  TLanCursor = packed record
    TileX, TileY: Byte;
    AcrossX, AcrossY: ShortInt;
  end;
  { What the guest does shows at once in its own game. The host does the same as soon as it hears of it. Number counts
    these actions since the players met, so that both draw the same random numbers. }
  TLanAction = record
    Number: Integer;
    Tried: Boolean; { the guest's game does it too }
    Refused: Boolean; { and gave the player a message instead, which only the guest's game knows }
    Data: AnsiString;
  end;

  { The game at one end of the connection. A function returns False if what the other game sent makes no sense. }
  TLanSide = class
    { A line of chat, which may hold any bytes. }
    procedure ShowText(const Text: AnsiString); virtual; abstract;
    { The header (LanHeaderBytes) of a new match, with the prices and building data that this game plays with. }
    procedure CopyStart(Start: PChar); virtual; abstract;
    { For the host. }
    procedure Capture(var World: TLanWorld); virtual; abstract;
    { See LANCODE.Fetch: for CaptureFigures and IsOutdated. }
    procedure FetchTick(const Known: TLanWorld); virtual; abstract;
    procedure CaptureFigures(var Figures: TLanFigures); virtual; abstract;
    function GuestMayAct: Boolean; virtual; abstract;
    { True if a guest with this view sees at once that something is not as in Known. }
    function IsOutdated(const Known: TLanWorld; const View: TLanView): Boolean; virtual; abstract;
    { Done unless the guest's player gets a message instead. }
    function Act(const Action: TLanAction; var Done: Boolean): Boolean; virtual; abstract;
    { For the guest. The host has not handled the actions in Open yet. HasRead if the player has read what the host
      answers to another one. }
    function Apply(const World: TLanWorld; const Open: array of TLanAction; HasRead: Boolean): Boolean; virtual;
      abstract;
    function ShowFigures(const Figures: TLanFigures; Foreseen: Boolean): Boolean; virtual; abstract;
    { So many days have begun since the last world. }
    procedure ShowDate(DaysAhead: Integer); virtual; abstract;
    { The palms have grown so many times in all. }
    procedure ShowPalms(Growths: Integer); virtual; abstract;
    { With the next ShowChanges. }
    function PlaySound(const Sound: TLanSound): Boolean; virtual; abstract;
    function ShowNews(const News: TLanNews): Boolean; virtual; abstract;
    { Shows what messages have changed. Ticked if the host's game has made a tick that this one has not. }
    procedure ShowChanges(Ticked: Boolean); virtual; abstract;
  end;

  TLanCount = record
    Packets, Bytes: Integer;
  end;
  { Totals since the program started, over all connections. }
  TLanTraffic = record
    Sent, Received: TLanCount;
    WorldBytes, UpdateBytes: Integer; { the world's size and its last update as sent }
    Pings, PingMicroseconds: Integer; { measurements of the way there and back, and the last one }
    { Ticks of the host's game, and the time this game spent on coding or decoding and installing them. }
    Ticks, TickMicroseconds: Integer;
    { For the guest how far ticks came from when they were due, for the host how much a ping differed from the one
      before. }
    Deviations, JitterMicroseconds: Integer;
    HashChecks, Desyncs: Integer;
    LastDesyncWorld, LastDesyncExpected, LastDesyncActual: LongWord;
  end;

var
  Traffic: TLanTraffic;

{ Address is this computer's one to listen at, or empty for all. The host is not asked about a guest from the address
  Invited, which may be empty. Window is the one that the host's questions stay in front of. }
procedure StartHost(const Address, Invited: string; Window: HWND; Side: TLanSide; German: Boolean = False);
procedure StartGuest(IP: string; Side: TLanSide; German: Boolean = False);
procedure StopGuest;
procedure Stop;
function Connected: Boolean;
function IsGuest: Boolean;
function GuestTurn: Boolean;
function GuestStatus: string;
{ Milliseconds that a message from the other game is overdue, or 0. }
function Silence: Integer;
procedure InvalidateGuestTurn;
{ From the guest to the host. Returns the action's number, or 0 if it was not sent. Call EndAction if the guest's game
  could not do it. }
function SendAction(const Data: AnsiString; Tried: Boolean): Integer;
procedure EndAction(Number: Integer; Tried, Refused: Boolean);
{ Installs the host's world again. }
procedure ReturnToHostWorld;
{ Call both often; they send only what the other player's game has a use for. }
procedure SendCursor(const Cursor: TLanCursor; OnMap: Boolean);
procedure SendView(const View: TLanView);
{ False while the other player does not point at the map. }
function OtherCursor(var Cursor: TLanCursor): Boolean;
{ From the host to the guest: at once, or with the tick in which the island makes it. }
procedure SendSound(const Sound: TLanSound; InTick: Boolean);
procedure SendNews(const News: TLanNews);
{ Either way. False if it cannot be sent now. }
function SendText(const Text: AnsiString): Boolean;
{ The host's own player has done something, which the guest sees at once if it changed the island, or is about to. }
procedure Publish;
procedure PublishSoon;
{ The host's figures have moved. Pace is the time in milliseconds that a tick should take. }
procedure EndHostTick(const Clock: TLanClock; Pace: Integer);
{ The guest's game makes each tick at the moment when the host's does. It works out what the figures do and shows it.
  The host tells what comes out otherwise. }
function GuestTickDue: Boolean;
procedure PlayGuestTick;
{ Milliseconds until the guest's next tick is due. }
function GuestTickLeft: Extended;
{ So many ticks pass until the guest sees what the host makes of something the guest does now. }
function GuestDelay: Integer;

implementation

uses Messages, WinSock, SysUtils, Math, Classes, Controls, Forms, ExtCtrls, StdCtrls, PERFVIEW;

const
  Title = 'Holiday Island LAN';
  LanPort = 17492;
  Loopback = '127.0.0.1';
  { The launcher finds this text in the program and lets only players with the same one start a game. The guest's first
    message has the number. Raise it, always three digits, when the messages, the world data or the host's handling of a
    guest's actions change. }
  WireHello: array[0..28] of Char = 'Holiday LAN protocol HILAN011';
  VersionAt = 26;
  MaxHelloBytes = 64;
  { What passes at once and is not part of the world; its size tells which: a pointer, nothing if it leaves the map,
    a view, a sound or news. }
  MsgMoment = 0;
  MsgHello = 1;
  MsgApproved = 2;
  MsgDeclined = 3;
  MsgBusy = 4;
  MsgState = 5;
  MsgAction = 6;
  { Tells by its size too: nothing asks for an answer, one byte is that answer, more is a line of chat and a zero. }
  MsgNote = 7;
  KindBits = 3;
  MaxHeaderBytes = 4;
  SocketMessage = WM_USER;
  { The guest foresees most of what the host's game does. The host sends a message at once if the guest sees something
    else, if its game stops, and otherwise only this often. In milliseconds. }
  StateInterval = 10000;
  HashInterval = StateInterval; { periodic confirmed world-state hash check }
  ResyncInterval = 60000; { minimum time between automatic desync reconnects }
  LongestAlone = StateInterval + 2000; { for the guest without a message: then the line is down }
  LongestOpen = 2000; { ticks in a message that a slow line keeps from going out }
  StillTicks = 5; { the host's game stands if no tick comes for as long as so many take }
  UsualTick = 100; { milliseconds }
  ShortestTick = 9;
  LongestTick = 260;
  LateTicks = 3; { a message as late as this shows that the host's game stood still }
  LateMessages = 4; { the guest's clock follows the least late of so many }
  LongestLead = 200;
  LeadShare = 4; { the lead follows longer pings by this part }
  { The host measures how long its last ticks took, over so many. }
  FewestMeasured = 32;
  MostMeasured = 64;
  TickTimeUnits = 16; { in a millisecond }
  TickTimeDeadband = 2; { 0.125 ms jitter threshold before resending TickTime }
  AskInterval = 30000;
  FirstAsks = 1; { asked without waiting that long }
  OverdueTime = 2000;
  { Between two places of a pointer that the other player sees. }
  CursorInterval = 50;
  NearBits = 6;
  NearMask = 63;
  NearTiles = 32;
  ViewInterval = 100;
  WholeIsland: TLanView = (TileX: LanSide div 2; TileY: LanSide div 2; Sum: LanSide; Difference: LanSide;
    Ratings: True; WholeMap: True; Everything: False);
  ConnectTimeout = 5000;
  ApprovalTimeout = 60000;
  PeerTimeout = 15000;
  ReconnectInterval = 3000;
  ActionWindowMs = 1000;
  MaxActionsPerSecond = 200;
  MaxPacketsPerRead = 64;
  RecvBufferBytes = 16384;
  VarintValueMask = 127;
  VarintContinueBit = 128;
  PingUnitMicroseconds = 100;
  PingHalfToMsDivisor = 20;
  ActionQueueLimit = 64 * 1024;
  TurnMask = 127; { of the byte before an action }
  UntriedMark = 128;
  MaxStateBytes = 1024 * 1024;
  MaxSendQueueBytes = 2 * 1024 * 1024;
  MaxInBufferBytes = MaxStateBytes + RecvBufferBytes + MaxHeaderBytes;
  MaxPendingSounds = 128;
  IoBudget = 2 * 1024 * 1024;

type
  THello = packed record
    Version: Word;
    Start: LongWord; { a checksum of TLanSide.CopyStart }
  end;
  { Moments are told apart by their sizes. A pointer near the middle of the sender's view: from the lowest bit on, six
    bits each for the tiles from there and the way from the middle of the tile in 32nds, which is one pixel of the map.
    }
  TNearCursor = array[0..2] of Byte;
  TLoneSound = packed record
    Sound: TLanSound;
    Unused: Word;
  end;
  { A view as sent: only its place if the rest is as before. }
  TViewPlace = packed record
    TileX, TileY: Byte;
  end;
  TWholeView = packed record
    Place: TViewPlace;
    Sum, Difference: Word;
    Flags: Byte;
  end;
  TWorldHash = packed record
    Number, Hash: LongWord; { coder world counter and FNV-1a digest }
  end;
  TPeerState = (psIdle, psRetry, psConnecting, psHello, psApproval, psActive, psDeclining);

  THostWindow = class(TForm)
  private
    FOwner: HWND;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
  end;

  TLanPeer = class
  private
    FSide: TLanSide;
    FHosting, FGerman, FSocketReady, FInTick, FStopping: Boolean;
    FListener, FSocket: TSocket;
    FState: TPeerState;
    FTimer: TTimer;
    FWindow: HWND; { gets SocketMessage, so that packets need not wait for the timer }
    FCoder: TLanCoder;
    FMirror: TLanCoder; { the host's copy of the guest's, once the guest foresees something else than what happens }
    FDiverged: Boolean; { it does }
    FPublishNow, FWorldDue, FPlayerActed, FApprovalDue, FStands: Boolean;
    FCursor, FSentCursor, FOtherCursor: TLanCursor;
    FCursorOnMap, FCursorSent, FCursorSeen: Boolean;
    FView, FSentView, FOtherView: TLanView;
    FCursorAt, FViewAt, FWorldAt: DWORD;
    FAskedAt: Int64;
    FLastAsk: DWORD;
    FAsks: Integer;
    FPing: Integer; { microseconds, not yet told to the guest }
    FHostWindow: THostWindow;
    FHostStatus: TLabel;
    FApprove, FDecline: TButton;
    FPeerIP, FInvite, FStatus: string;
    FAllowedIP: string; { of the guest the host has let in, who may come back }
    FRemoteAddress: LongWord;
    { The host's message opens after the last one was sent and gets every tick at once. }
    FOpenTicks, FOpenDays: Integer; { the days since the guest foresees something else }
    FClock: TLanClock;
    FTick: TLanTick;
    FAfterTick: Boolean;
    FPace, FMeasuredTicks, FToldTickTime: Integer;
    { In milliseconds: when the host's last tick was over, and how long its ticks take. For the guest when its next tick
      could arrive from the host, and how long before it makes that tick. }
    FTickedAt, FTickTime, FDue, FLead: Extended;
    FLeastLate: Extended; { of the last FLateMessages }
    FLateMessages: Integer;
    FNewDays: Integer; { since the last world }
    FStateAt: Extended; { when the guest got the last message }
    FPolledAt, FAwakeAt: Extended; { the last call of Tick, and the first one after this program was busy }
    FTickWaits, FChanged: Boolean; { a tick of the host's is not shown yet, or something else }
    FStateRead: Boolean; { what the guest sends now goes along with the acknowledgment }
    FActionCount, FAnswered: Integer;
    FOpenActions: array of TLanAction;
    FSendBuf, FInBuf: PByteBuf;
    FSendLen, FSendCap, FInLen, FInCap: Integer;
    FBodyPtr: Pointer;
    FTurn, FTurnSerial: Integer;
    FKind, FBytes: Integer; { of the packet in FBodyPtr }
    FReadAt, FSent: Integer;
    FOpened, FLastRead, FLastWrite, FLastState, FActionWindow, FHashAt, FResyncAt: DWORD;
    FLastHash: TWorldHash;
    FHashSent, FDesyncReported, FResynced: Boolean;
    FActions: Integer;
    function Local(const English, German: string): string;
    procedure CreateHostWindow(Window: HWND);
    procedure LetGuestIn;
    function OwnHello: THello;
    procedure Greet;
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
    procedure ReadView;
    function DeliverPacket: Boolean;
    function HandleAction: Boolean;
    function Stands: Boolean;
    procedure SendWorldHash;
    procedure RecordDesync(WorldNumber, Expected, Actual: LongWord);
    function PublishState: Boolean;
    procedure MeasureTick(Pace: Integer);
    procedure EndTick(const Clock: TLanClock; Pace: Integer);
    procedure CheckView;
    function ShowTick: Boolean;
    procedure PlayTick;
    function ApplyWorld(HasRead: Boolean): Boolean;
    function SetClock(Before, Added: Integer; OnTime: Boolean): Integer;
    function ReceiveState: Boolean;
    function ReadNearCursor(const Near: TNearCursor): Boolean;
    function WriteNearCursor(var Near: TNearCursor): Boolean;
    procedure ShareCursor(Along: Boolean);
    procedure ShareView;
    procedure Tick(Sender: TObject);
  public
    constructor Create(Hosting, German: Boolean; Side: TLanSide);
    destructor Destroy; override;
    procedure Listen(const Address, Invited: string; Window: HWND);
    procedure Dial(IP: string);
    procedure Stop;
  end;

var
  Peer: TLanPeer;
  GuestError: string;
  Captured: TLanFigures;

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

constructor TLanPeer.Create(Hosting, German: Boolean; Side: TLanSide);
const
  WinsockVersion11 = $0101;
var
  Info: TWSAData;
begin
  inherited Create;
  FSide := Side;
  FListener := INVALID_SOCKET;
  FSocket := INVALID_SOCKET;
  FGerman := German;
  if WSAStartup(WinsockVersion11, Info) <> 0 then
    raise Exception.Create(Local('Windows networking could not start.',
      'Das Windows-Netzwerk konnte nicht gestartet werden.'));
  FSocketReady := True;
  FHosting := Hosting;
  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.Interval := 20;
  FTimer.OnTimer := Tick;
  FWindow := Classes.AllocateHWnd(HandleMessage);
  FSendCap := 8192;
  GetMem(FSendBuf, FSendCap);
  FInCap := 16384;
  GetMem(FInBuf, FInCap);
end;

destructor TLanPeer.Destroy;
begin
  FTimer.Free;
  if FWindow <> 0 then Classes.DeallocateHWnd(FWindow);
  FMirror.Free;
  FCoder.Free;
  if FSendBuf <> nil then FreeMem(FSendBuf);
  if FInBuf <> nil then FreeMem(FInBuf);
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
  Params.WndParent := FOwner;
end;

procedure TLanPeer.CreateHostWindow(Window: HWND);
begin
  FHostWindow := THostWindow.CreateNew(nil);
  FHostWindow.FOwner := Window;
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

procedure TLanPeer.Listen(const Address, Invited: string; Window: HWND);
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
    raise Exception.Create(Local('Could not open the LAN listener.',
      'Der LAN-Port konnte nicht ge'#246'ffnet werden.'));
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LanPort);
  Addr.sin_addr.S_addr := Bound;
  if (bind(FListener, Addr, SizeOf(Addr)) <> 0) or (WinSock.listen(FListener, 1) <> 0) then
    raise Exception.Create(Local('Could not listen on TCP port ', 'TCP-Port nicht verf'#252'gbar: ') +
      IntToStr(LanPort) + '.');
  FAllowedIP := Invited;
  if Address = '' then Own := Addresses else Own := Address;
  if Own = '' then Own := Local('your local IPv4 address', 'Ihrer lokalen IPv4-Adresse');
  { Guests come through the launcher's tunnel. }
  if Address = Loopback then FInvite := Local('Waiting for the other player.', 'Warte auf den anderen Spieler.')
  else FInvite := Local('Listening on TCP ', 'Warte auf TCP-Port ') + IntToStr(LanPort) +
    '.'#13#10 + Local('Guest joins ', 'Gast verbindet sich mit ') + Own + '.';
  CreateHostWindow(Window);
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
  FreeAndNil(FMirror);
  if FHosting then FMirror := TLanCoder.Create;
  FDiverged := False;
  FPublishNow := False;
  FWorldDue := False;
  FPlayerActed := False;
  FApprovalDue := False;
  FStands := False;
  FCursorSent := False;
  FCursorSeen := False;
  FOtherView := WholeIsland;
  FillChar(FSentView, SizeOf(FSentView), 0);
  FAskedAt := 0;
  FPing := 0;
  FOpenTicks := 0;
  FOpenDays := 0;
  FTick.SoundCount := 0;
  FTickTime := UsualTick;
  FLead := 0;
  FPace := 0;
  FToldTickTime := 0;
  FLateMessages := 0;
  FAsks := 0;
  FNewDays := 0;
  FTickWaits := False;
  FChanged := False;
  FStateRead := False;
  FActionCount := 0;
  FAnswered := 0;
  FOpenActions := nil;
  FState := State;
  FOpened := GetTickCount;
  FLastRead := FOpened;
  FLastWrite := FOpened;
  FLastState := FOpened;
  FLastAsk := FOpened - AskInterval;
  FActionWindow := FOpened;
  FHashAt := FOpened;
  FillChar(FLastHash, SizeOf(FLastHash), 0);
  FHashSent := False;
  FDesyncReported := False;
  FActions := 0;
end;

procedure TLanPeer.Dial(IP: string);
begin
  if not ParseIPv4(IP, FRemoteAddress) then
  begin
    SetStatus(Local('Use the host''s IPv4 address, for example 192.168.1.10.',
      'IPv4-Adresse des Gastgebers eingeben, z. B. 192.168.1.10.'));
    Exit;
  end;
  FPeerIP := IP;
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
  if FPeerIP = Loopback then Result :=
    Local('The other player could not be reached.', 'Der andere Spieler ist nicht erreichbar.')
  else Result := FPeerIP + Local(' could not be reached.', ' ist nicht erreichbar.');
end;

{ The coder begins with the header of a new match. The host sends a whole one if the checksum tells that they differ. }
function TLanPeer.OwnHello: THello;
var
  Start: array[0..LanHeaderBytes - 1] of Char;
  I: Integer;
begin
  FSide.CopyStart(Start);
  Result.Version := StrToInt(Copy(WireHello, 1 + VersionAt, 3));
  Result.Start := LanHeaderBytes;
  for I := 0 to LanHeaderBytes - 1 do Result.Start := (Result.Start xor Ord(Start[I])) * 16777619; { FNV-1a }
  FCoder.KnowStart(Start);
end;

procedure TLanPeer.Greet;
var
  Hello: THello;
begin
  FState := psApproval;
  Hello := OwnHello;
  Queue(MsgHello, Hello, SizeOf(Hello));
  SetStatus(Greeting);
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
  if FPeerIP = Loopback then SetStatus(Local('Connecting to the other player...',
    'Verbinde mit dem anderen Spieler...'))
  else SetStatus(Local('Connecting to ', 'Verbinde mit ') + FPeerIP + '...');
  if connect(S, Addr, SizeOf(Addr)) = 0 then
  begin
    Greet;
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
    FOpened := GetTickCount;
    Greet;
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

procedure TLanPeer.LetGuestIn;
begin
  FAllowedIP := FPeerIP;
  FState := psActive;
  FLastRead := GetTickCount;
  FLastState := FLastRead;
  FTickedAt := Milliseconds;
  FApprovalDue := True; { goes along with the island, which waits for the next tick }
  SetStatus(Local('Guest connected from ', 'Gast verbunden von ') + FPeerIP + '.');
  FHostWindow.Hide;
end;

procedure TLanPeer.ApproveClick(Sender: TObject);
begin
  if not FInTick and (FState = psApproval) then LetGuestIn;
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
begin
  if FSocket <> INVALID_SOCKET then closesocket(FSocket);
  FSocket := INVALID_SOCKET;
  FState := psIdle;
  FReadAt := 0;
  FInLen := 0;
  FSent := 0;
  FSendLen := 0;
  FBodyPtr := nil;
  FTickWaits := False;
  FOpenActions := nil;
  FTurn := 0;
  if FHosting then SetStatus(Reason + #13#10 + FInvite)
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

{ Number of varint header bytes for a packet of this kind and body size. }
function PacketHeaderBytes(Kind, Bytes: Integer): Integer;
var
  Rest: Integer;
begin
  Result := 1;
  Rest := Kind or (Bytes shl KindBits);
  while Rest > 127 do
  begin
    Inc(Result);
    Rest := Rest shr 7;
  end;
end;

procedure TLanPeer.Queue(Kind: Integer; const Payload; Bytes: Integer);
var
  Rest, HeaderLen, Unsent, Need, NewCap: Integer;
begin
  if (FSocket = INVALID_SOCKET) or (Bytes < 0) then Exit;
  if FSent = FSendLen then
  begin
    FSent := 0;
    FSendLen := 0;
    FLastWrite := GetTickCount;
  end
  else if (FSent >= 4096) and (FSent >= FSendLen div 2) then
  begin
    Unsent := FSendLen - FSent;
    Move(FSendBuf^[FSent], FSendBuf^[0], Unsent);
    FSendLen := Unsent;
    FSent := 0;
  end;
  HeaderLen := PacketHeaderBytes(Kind, Bytes);
  if (FSent > 0) and (FSendLen > FSendCap - HeaderLen - Bytes) then
  begin
    Unsent := FSendLen - FSent;
    Move(FSendBuf^[FSent], FSendBuf^[0], Unsent);
    FSendLen := Unsent;
    FSent := 0;
  end;
  if (Bytes > MaxSendQueueBytes) or (FSendLen > MaxSendQueueBytes - HeaderLen - Bytes) then
  begin
    Drop(Local('LAN send queue overflow.', 'LAN-Sendepuffer '#252'berlaufen.'), True);
    Exit;
  end;
  Need := FSendLen + HeaderLen + Bytes;
  if Need > FSendCap then
  begin
    NewCap := FSendCap;
    if NewCap < 1024 then NewCap := 1024;
    while NewCap < Need do
      if NewCap > MaxSendQueueBytes div 2 then NewCap := Need
      else NewCap := NewCap * 2;
    ReallocMem(FSendBuf, NewCap);
    FSendCap := NewCap;
  end;
  Rest := Kind or (Bytes shl KindBits);
  while Rest > 127 do
  begin
    FSendBuf^[FSendLen] := Byte((Rest and 127) or 128);
    Inc(FSendLen);
    Rest := Rest shr 7;
  end;
  FSendBuf^[FSendLen] := Byte(Rest);
  Inc(FSendLen);
  if Bytes <> 0 then
  begin
    Move(Payload, FSendBuf^[FSendLen], Bytes);
    Inc(FSendLen, Bytes);
  end;
  Inc(Traffic.Sent.Packets);
end;

procedure TLanPeer.QueueEmpty(Kind: Integer);
begin
  Queue(Kind, Kind, 0);
end;

procedure TLanPeer.Flush;
var
  Sent, Unsent: Integer;
begin
  if FSent = FSendLen then Exit;
  Sent := send(FSocket, FSendBuf^[FSent], Min(FSendLen - FSent, IoBudget), 0);
  if Sent > 0 then
  begin
    FLastWrite := GetTickCount;
    Inc(FSent, Sent);
    Inc(Traffic.Sent.Bytes, Sent);
    if FSent = FSendLen then
    begin
      FSent := 0;
      FSendLen := 0;
    end
    else if (FSent >= 4096) and (FSent >= FSendLen div 2) then
    begin
      Unsent := FSendLen - FSent;
      Move(FSendBuf^[FSent], FSendBuf^[0], Unsent);
      FSendLen := Unsent;
      FSent := 0;
    end;
  end
  else if (Sent = 0) or (WSAGetLastError <> WSAEWOULDBLOCK) then Drop(Local('Connection lost.',
    'Verbindung unterbrochen.'), True);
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
        (FBytes = SizeOf(TNearCursor)) or (FBytes = SizeOf(TViewPlace)) or (FBytes = SizeOf(TWholeView)) or
        (FBytes = SizeOf(TWorldHash)) or
        not FHosting and ((FBytes = SizeOf(TLoneSound)) or (FBytes = SizeOf(TLanNews))));
    MsgNote: Result := (FState = psActive) and (FBytes <= LanMaxTextLength + 1);
    MsgState:
      Result := not FHosting and (FState = psActive) and (FBytes <= MaxStateBytes);
    MsgAction:
      Result := FHosting and (FState = psActive) and (FBytes > 1) and
        (FBytes <= 1 + LanMaxActionBytes);
  end;
end;

var
  PerfFrequency: Int64;

function MicrosecondsSince(Started: Int64): Integer;
var
  Now: Int64;
begin
  if PerfFrequency = 0 then QueryPerformanceFrequency(PerfFrequency);
  if PerfFrequency <= 0 then
  begin
    Result := 0;
    Exit;
  end;
  QueryPerformanceCounter(Now);
  Result := (Now - Started) * 1000000 div PerfFrequency;
end;

procedure CountDeviation(Milliseconds: Extended);
begin
  Inc(Traffic.Deviations);
  Inc(Traffic.JitterMicroseconds, Round(Abs(Milliseconds) * 1000));
end;

procedure CountTicks(Count: Integer; Started: Int64);
begin
  Inc(Traffic.Ticks, Count);
  Inc(Traffic.TickMicroseconds, MicrosecondsSince(Started));
end;

{ Too late if the game was paused or saved meanwhile. The guest's game then takes back what it did. }
function TLanPeer.HandleAction: Boolean;
var
  Action: TLanAction;
  Now: DWORD;
  Done: Boolean;
begin
  Now := GetTickCount;
  if Now - FActionWindow >= ActionWindowMs then
  begin
    FActionWindow := Now;
    FActions := 0;
  end;
  Inc(FActions);
  Result := FActions <= MaxActionsPerSecond;
  if not Result then Exit;
  Inc(FActionCount);
  Inc(FAnswered);
  Action.Number := FActionCount;
  Action.Tried := PByteBuf(FBodyPtr)^[0] and UntriedMark = 0;
  Action.Refused := False;
  SetLength(Action.Data, Min(FBytes - 1, LanMaxActionBytes));
  if Length(Action.Data) > 0 then Move(PByteBuf(FBodyPtr)^[1], Action.Data[1], Length(Action.Data));
  Done := False;
  if (FTurn <> 0) and (PByteBuf(FBodyPtr)^[0] and TurnMask = FTurn and TurnMask) then Result := FSide.Act(Action, Done);
  FChanged := True;
  { The next world brings the answer. It can wait if the guest's player saw already what comes of it. }
  if Done and Action.Tried then Exit;
  FPublishNow := True;
  FWorldDue := True;
end;

procedure TLanPeer.ReadView;
begin
  with TWholeView(FBodyPtr^) do
  begin
    FOtherView.TileX := Place.TileX;
    FOtherView.TileY := Place.TileY;
    if FBytes < SizeOf(TWholeView) then Exit;
    FOtherView.Sum := Sum;
    FOtherView.Difference := Difference;
    FOtherView.Ratings := Flags and 1 <> 0;
    FOtherView.WholeMap := Flags and 2 <> 0;
    FOtherView.Everything := Flags and 4 <> 0;
  end;
end;

function TLanPeer.ReadNearCursor(const Near: TNearCursor): Boolean;
var
  Bits, X, Y: Integer;
begin
  Bits := Near[0] + Near[1] shl 8 + Near[2] shl 16;
  X := FOtherView.TileX + Bits and NearMask - NearTiles;
  Y := FOtherView.TileY + Bits shr NearBits and NearMask - NearTiles;
  Result := (X in [0..LanSide - 1]) and (Y in [0..LanSide - 1]);
  if not Result then Exit;
  FOtherCursor.TileX := X;
  FOtherCursor.TileY := Y;
  FOtherCursor.AcrossX := 2 * (Bits shr (2 * NearBits) and NearMask - NearTiles);
  FOtherCursor.AcrossY := 2 * (Bits shr (3 * NearBits) - NearTiles);
end;

{ False if it is not near enough, or if the other game does not know the view yet. }
function TLanPeer.WriteNearCursor(var Near: TNearCursor): Boolean;
var
  Bits: Integer;

  function Fits(Value, Shift: Integer): Boolean;
  begin
    Result := (Value >= -NearTiles) and (Value < NearTiles);
    Bits := Bits + (Value + NearTiles) shl Shift;
  end;

begin
  Bits := 0;
  Result := (FSentView.Sum > 0) and Fits(FCursor.TileX - FSentView.TileX, 0) and
    Fits(FCursor.TileY - FSentView.TileY, NearBits) and Fits(Round(FCursor.AcrossX / 2), 2 * NearBits) and
    Fits(Round(FCursor.AcrossY / 2), 3 * NearBits);
  Move(Bits, Near, SizeOf(Near));
end;

function TLanPeer.DeliverPacket: Boolean;
var
  News: TLanNews;
  Own: THello;
  Text: AnsiString;
  IncomingHash, ReplyHash: TWorldHash;
  LocalHash: LongWord;
begin
  Result := True;
  case FKind of
    MsgMoment:
      if FBytes = SizeOf(TLoneSound) then
      begin
        Result := FSide.PlaySound(TLoneSound(FBodyPtr^).Sound);
        FChanged := True;
      end
      else if FBytes = SizeOf(TLanNews) then
      begin
        Move(FBodyPtr^, News, SizeOf(News));
        Result := FSide.ShowNews(News);
      end
      else if (FBytes = SizeOf(TViewPlace)) or (FBytes = SizeOf(TWholeView)) then
      begin
        ReadView;
        if FHosting and FCoder.HasWorld then CheckView;
      end
      else if FBytes = SizeOf(TWorldHash) then
      begin
        Move(FBodyPtr^, IncomingHash, SizeOf(IncomingHash));
        if FHosting then
        begin
          if FHashSent and not FDesyncReported and
            ((IncomingHash.Number <> FLastHash.Number) or (IncomingHash.Hash <> FLastHash.Hash)) then
          begin
            FDesyncReported := True;
            RecordDesync(IncomingHash.Number, FLastHash.Hash, IncomingHash.Hash);
            if not FResynced or (GetTickCount - FResyncAt >= ResyncInterval) then
            begin
              FResynced := True;
              FResyncAt := GetTickCount;
              Drop(Local('LAN state mismatch detected; reconnecting.', 'LAN-Abweichung erkannt; verbinde neu.'), True);
            end;
          end;
        end
        else
        begin
          if not FCoder.HasWorld then
          begin
            Result := False;
            Exit;
          end;
          Inc(Traffic.HashChecks);
          LocalHash := FCoder.WorldHash;
          if (LongWord(FCoder.World.Number) <> IncomingHash.Number) or (LocalHash <> IncomingHash.Hash) then
          begin
            RecordDesync(IncomingHash.Number, IncomingHash.Hash, LocalHash);
            ReplyHash.Number := LongWord(FCoder.World.Number);
            ReplyHash.Hash := LocalHash;
            Queue(MsgMoment, ReplyHash, SizeOf(ReplyHash));
          end;
        end;
      end
      else
      begin
        FChanged := True;
        FCursorSeen := FBytes <> 0;
        if not FCursorSeen then Exit;
        if FBytes = SizeOf(TNearCursor) then Result := ReadNearCursor(TNearCursor(FBodyPtr^))
        else Move(FBodyPtr^, FOtherCursor, SizeOf(FOtherCursor));
        Result := Result and (FOtherCursor.TileX < LanSide) and (FOtherCursor.TileY < LanSide);
      end;
    MsgHello:
      begin
        Own := OwnHello;
        if (FBytes <> SizeOf(THello)) or (THello(FBodyPtr^).Version <> Own.Version) then
        begin
          Drop(Local('The guest has another version of the game.', 'Der Gast hat eine andere Version des Spiels.'),
            False);
          Exit;
        end;
        if THello(FBodyPtr^).Start <> Own.Start then FCoder.ForgetStart;
        if FPeerIP = FAllowedIP then
        begin
          LetGuestIn;
          Exit;
        end;
        FState := psApproval;
        FOpened := GetTickCount;
        if FPeerIP = Loopback then SetStatus(Local('Allow the other player to join?', 'Den anderen Spieler zulassen?'))
        else SetStatus(Local('Allow the Holiday Island guest at ', 'Gast mit Adresse ') +
          FPeerIP + Local(' to join?', ' zulassen?') + #13#10 + FInvite);
        FHostWindow.Show;
        FHostWindow.BringToFront;
        FlashWindow(FHostWindow.FOwner, True);
      end;
    MsgApproved:
      begin
        FState := psActive;
        SetStatus(Local('Connected. Waiting for game state...', 'Verbunden. Warte auf Spielstand...'));
      end;
    MsgDeclined: Drop(Local('Host declined the connection.', 'Gastgeber hat die Verbindung abgelehnt.'), False);
    MsgBusy: Drop(Local('The host already has a guest or approval request.',
      'Gastgeber hat bereits einen Gast oder eine Anfrage.'), True);
    MsgState:
      begin
        Result := ReceiveState;
        FStateRead := True;
      end;
    MsgAction: Result := HandleAction;
    MsgNote:
      if FBytes = 0 then Queue(MsgNote, FKind, 1)
      else if FBytes > 1 then
      begin
        SetLength(Text, FBytes - 1);
        Move(FBodyPtr^, Text[1], FBytes - 1);
        FSide.ShowText(Text);
      end
      else if FAskedAt <> 0 then
      begin
        Inc(Traffic.Pings);
        FPing := MicrosecondsSince(FAskedAt);
        if Traffic.PingMicroseconds > 0 then CountDeviation((FPing - Traffic.PingMicroseconds) / 1000);
        Traffic.PingMicroseconds := FPing;
        FAskedAt := 0;
      end;
  end;
end;

{ Points FBodyPtr at the next whole packet in FInBuf. Drops the connection if its header is wrong. }
function TLanPeer.TakePacket: Boolean;
var
  At, Shift, Header: Integer;
  B: Byte;
begin
  Result := False;
  At := FReadAt;
  Shift := 0;
  Header := 0;
  repeat
    if At = FInLen then Exit;
    B := FInBuf^[At];
    Inc(At);
    Header := Header or ((Integer(B) and VarintValueMask) shl Shift);
    Inc(Shift, 7);
  until (B < VarintContinueBit) or (At - FReadAt = MaxHeaderBytes);
  FKind := Header and (1 shl KindBits - 1);
  FBytes := Header shr KindBits;
  if (B >= VarintContinueBit) or not PacketIsAllowed then
  begin
    Drop(Local('Invalid LAN message or incompatible version.', 'Ung'#252'ltige LAN-Nachricht oder falsche Version.'),
      False);
    Exit;
  end;
  if FInLen - At < FBytes then Exit;
  if FBytes > 0 then FBodyPtr := @FInBuf^[At] else FBodyPtr := nil;
  FReadAt := At + FBytes;
  Result := True;
end;

procedure TLanPeer.ReadPackets;
var
  Received, Budget, Packets, Remain, Space, NewCap: Integer;
begin
  Budget := IoBudget;
  Packets := 0;
  repeat
    while (Packets < MaxPacketsPerRead) and TakePacket do
    begin
      FLastRead := GetTickCount;
      Inc(Packets);
      Inc(Traffic.Received.Packets);
      if not DeliverPacket then Drop(Local('Invalid LAN game data.', 'Ung'#252'ltige LAN-Spieldaten.'), False);
      if FStopping then Exit;
    end;
    if FReadAt = FInLen then
    begin
      FReadAt := 0;
      FInLen := 0;
    end;
    if (FSocket = INVALID_SOCKET) or (Packets = MaxPacketsPerRead) or (Budget <= 0) then Exit;
    if FReadAt > 0 then
    begin
      Remain := FInLen - FReadAt;
      if Remain > 0 then Move(FInBuf^[FReadAt], FInBuf^[0], Remain);
      FInLen := Remain;
      FReadAt := 0;
    end;
    if FInCap - FInLen < RecvBufferBytes then
    begin
      if FInLen > MaxInBufferBytes - RecvBufferBytes then
      begin
        Drop(Local('Invalid LAN message or incompatible version.',
          'Ung'#252'ltige LAN-Nachricht oder falsche Version.'), False);
        Exit;
      end;
      NewCap := FInCap;
      if NewCap < RecvBufferBytes then NewCap := RecvBufferBytes;
      while NewCap - FInLen < RecvBufferBytes do
        if NewCap > MaxInBufferBytes div 2 then NewCap := FInLen + RecvBufferBytes
        else NewCap := NewCap * 2;
      ReallocMem(FInBuf, NewCap);
      FInCap := NewCap;
    end;
    Space := Min(FInCap - FInLen, RecvBufferBytes);
    Received := recv(FSocket, FInBuf^[FInLen], Space, 0);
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
    Inc(FInLen, Received);
  until False;
end;

{ Notes what the guest sees and should not. }
procedure TLanPeer.CheckView;
var
  World: TLanWorld;
begin
  if FSide.IsOutdated(FCoder.World, FOtherView) then FWorldDue := True
  else if FOtherView.Everything then
  begin
    FSide.Capture(World);
    if FCoder.Differs(World) then FWorldDue := True;
  end;
  if FWorldDue or FDiverged and not LookAlike(FMirror.Figures^, Captured, FOtherView) then FPublishNow := True;
end;

procedure TLanPeer.MeasureTick(Pace: Integer);
var
  Now, Time: Extended;
begin
  Now := Milliseconds;
  Time := Now - FTickedAt;
  FTickedAt := Now;
  if Pace <> FPace then
  begin
    FPace := Pace;
    FTickTime := Pace;
    FMeasuredTicks := FewestMeasured;
    Exit;
  end;
  if FMeasuredTicks < MostMeasured then Inc(FMeasuredTicks);
  { A single late tick must not count for much. }
  FTickTime := FTickTime + Max(-FTickTime / 8, Min(FTickTime / 8, Time - FTickTime)) / FMeasuredTicks;
end;

{ Every tick goes into the open message at once, which spreads the work. }
procedure TLanPeer.EndTick(const Clock: TLanClock; Pace: Integer);
var
  Started: Int64;
begin
  MeasureTick(Pace);
  FClock := Clock;
  if not FCoder.HasWorld or FStands then FPublishNow := True;
  if FCoder.HasWorld and (FOpenTicks < LongestOpen) then
  begin
    QueryPerformanceCounter(Started);
    Fetch(@TLanPeer.CheckView, 128);
    Fetch(@MicrosecondsSince, 256); { and CountTicks }
    FCoder.FetchTick;
    FSide.FetchTick(FCoder.World);
    FSide.CaptureFigures(Captured);
    if FOpenTicks = 0 then FCoder.StartEncoding;
    FTick.NewDay := Clock.DayTicks = 0;
    if not FCoder.Expects(@Captured, FTick) and not FDiverged then
    begin
      FDiverged := True;
      FOpenDays := 0;
      FMirror.CopyForesightFrom(FCoder);
    end;
    FCoder.CodeTick(@Captured, FTick);
    Inc(FOpenTicks);
    if FDiverged then
    begin
      FMirror.Foresee;
      Inc(FOpenDays, Ord(FTick.NewDay));
      if (FOpenDays <> FMirror.ForeseenDays) or (FTick.SoundCount > 0) then FPublishNow := True;
    end;
    CheckView;
    CountTicks(1, Started);
  end;
  FTick.SoundCount := 0;
  FAfterTick := True;
  try
    Tick(nil);
  finally
    FAfterTick := False;
  end;
end;

{ The host's game does not tick, though this unit's timer does. }
function TLanPeer.Stands: Boolean;
begin
  Result := FPolledAt - Max(FTickedAt, FAwakeAt) > StillTicks * FTickTime;
end;

procedure TLanPeer.SendWorldHash;
var
  Note: TWorldHash;
begin
  Note.Number := LongWord(FCoder.World.Number);
  Note.Hash := FCoder.WorldHash;
  Queue(MsgMoment, Note, SizeOf(Note));
  FHashAt := GetTickCount;
  FHashSent := True;
  FLastHash := Note;
  FDesyncReported := False;
  Inc(Traffic.HashChecks);
end;

procedure TLanPeer.RecordDesync(WorldNumber, Expected, Actual: LongWord);
begin
  Inc(Traffic.Desyncs);
  Traffic.LastDesyncWorld := WorldNumber;
  Traffic.LastDesyncExpected := Expected;
  Traffic.LastDesyncActual := Actual;
  OutputDebugString(PChar(AnsiString(Format(
    'Holiday Island LAN: world-state desync at world %u (host=%8.8x guest=%8.8x)',
    [WorldNumber, Expected, Actual]))));
end;

{ False if there is nothing to tell. }
function TLanPeer.PublishState: Boolean;
var
  Report: TLanReport;
  World: TLanWorld;
  Started: Int64;
  BodyPtr: Pointer;
  BodyBytes: Integer;
begin
  Result := False;
  QueryPerformanceCounter(Started);
  if FApprovalDue then QueueEmpty(MsgApproved);
  FApprovalDue := False;
  if not FSide.GuestMayAct then FTurn := 0
  else if FTurn = 0 then
  begin
    FTurnSerial := (FTurnSerial + 1) and TurnMask;
    if FTurnSerial = 0 then Inc(FTurnSerial);
    FTurn := FTurnSerial;
  end;
  Report.Turn := FTurn;
  Report.Ping := FPing div PingUnitMicroseconds;
  if Abs(FTickTime * TickTimeUnits - FToldTickTime) > TickTimeDeadband then
    FToldTickTime := Round(FTickTime * TickTimeUnits);
  Report.TickTime := FToldTickTime;
  Report.HasWorld := FWorldDue or not FCoder.HasWorld or (FOpenTicks = 0) or
    (GetTickCount - FWorldAt >= StateInterval);
  Report.Answered := 0;
  if Report.HasWorld then
  begin
    FSide.Capture(World);
    if FStopping then Exit;
    Report.HasWorld := FCoder.Differs(World);
    { The guest takes back what it did when a world comes, so an answer needs one that has it. }
    Report.Answered := FAnswered;
    FAnswered := 0;
    FWorldDue := False;
    FWorldAt := GetTickCount;
  end;
  { An action can add figures between ticks. }
  if not FAfterTick or (FOpenTicks = 0) or (FOpenTicks = LongestOpen) then FSide.CaptureFigures(Captured);
  Report.OnTime := FAfterTick;
  Report.Clock := FClock;
  Report.Stands := not FAfterTick and Stands;
  if (FOpenTicks = 0) and (FTurn = FCoder.Turn) and (Report.Answered = 0) and not Report.HasWorld and
    (Report.Stands = FStands) and SameLanFigures(Captured, FCoder.Figures^) then Exit;
  FStands := Report.Stands;
  if FOpenTicks = 0 then FCoder.StartEncoding;
  FCoder.CodeTick(nil, FTick);
  FCoder.CodeReport(Report, World, @Captured);
  FCoder.FinishEncodingBuf(BodyPtr, BodyBytes);
  if BodyBytes > MaxStateBytes then
  begin
    Drop(Local('LAN state message exceeded maximum size.', 'LAN-Statusnachricht zu gro'#223'.'), False);
    Exit;
  end;
  Queue(MsgState, BodyPtr^, BodyBytes);
  { Follow confirmed world updates in FIFO order so the guest compares the exact same state. }
  if FCoder.HasWorld and (not FHashSent or (GetTickCount - FHashAt >= HashInterval)) then
    SendWorldHash;
  ShareCursor(True);
  Traffic.UpdateBytes := BodyBytes + PacketHeaderBytes(MsgState, BodyBytes);
  Traffic.WorldBytes := FCoder.WorldBytes;
  FOpenTicks := 0;
  FDiverged := False;
  FPing := 0;
  Result := True;
  CountTicks(0, Started);
end;

function TLanPeer.ApplyWorld(HasRead: Boolean): Boolean;
begin
  FChanged := True;
  Result := FSide.Apply(FCoder.World, FOpenActions, HasRead);
  { FCoder.World's header already reflects confirmed NewDay ticks via AdvanceHeaderDay. }
  if Result then FNewDays := 0;
end;

{ The coder's figures as they are now. }
function TLanPeer.ShowTick: Boolean;
begin
  Result := FSide.ShowFigures(FCoder.Figures^, FCoder.Foreseen > 0);
  FSide.ShowDate(FNewDays + FCoder.ForeseenDays);
  FSide.ShowPalms(FCoder.ShownGrowths);
end;

{ Sets the guest's clock by a message. It brought Added ticks when Before ticks were foreseen. The clock follows the
  messages that take the shortest way, so that a late one changes nothing if it brings what was foreseen. Returns how
  many ticks the guest stays ahead of the message. }
function TLanPeer.SetClock(Before, Added: Integer; OnTime: Boolean): Integer;
var
  Now, Due, Late: Extended;
begin
  Result := Max(Before - Added, 0);
  if Added = 0 then Exit;
  Now := Milliseconds;
  Due := FDue - (Before - Added + 1) * FTickTime; { when the last of these ticks could arrive }
  Late := Now - Due;
  if OnTime and (Abs(Late) <= LateTicks * FTickTime) then
  begin
    CountDeviation(Late);
    if (FLateMessages = 0) or (Late < FLeastLate) then FLeastLate := Late;
    Inc(FLateMessages);
    if (Late < 0) or (FLateMessages = LateMessages) then
    begin
      Due := Due + FLeastLate;
      FLateMessages := 0;
    end;
  end
  else if OnTime or (Late < 0) then
  begin
    if Late > 0 then Result := 0;
    Due := Now;
    FLateMessages := 0;
  end;
  FDue := Due + (Result + 1) * FTickTime;
end;

function TLanPeer.ReceiveState: Boolean;
var
  Report: TLanReport;
  None: TLanWorld;
  First, HasRead: Boolean;
  Started: Int64;
  Before, Added, Ahead, I, NewDays, PendingSoundCount: Integer;
  PendingSounds: array[0..MaxPendingSounds - 1] of TLanSound;
  Lead: Extended;
begin
  Result := False;
  QueryPerformanceCounter(Started);
  First := not FCoder.HasWorld;
  Before := FCoder.Foreseen;
  Added := 0;
  NewDays := 0;
  PendingSoundCount := 0;
  FStateAt := Milliseconds;
  FillChar(None, SizeOf(None), 0);
  try
    FCoder.StartDecodingBuf(FBodyPtr, FBytes);
    while FCoder.CodeTick(nil, FTick) do
    begin
      if Added = LongestOpen then Exit;
      Inc(Added);
      Inc(NewDays, Ord(FTick.NewDay));
      for I := 0 to FTick.SoundCount - 1 do
        if PendingSoundCount < MaxPendingSounds then
        begin
          PendingSounds[PendingSoundCount] := FTick.Sounds[I];
          Inc(PendingSoundCount);
        end;
    end;
    FCoder.CodeReport(Report, None, nil);
    FCoder.FinishDecoding;
  except
    on ELanData do Exit;
  end;
  if not FCoder.HasWorld or (Report.Turn < 0) or (Report.Turn > TurnMask) or
    (Report.Answered < 0) or (Report.Answered > Length(FOpenActions)) or
    (Report.Ping < 0) or (Report.TickTime <= 0) then Exit;
  { Play sounds only after the full packet has decoded and validated cleanly. }
  for I := 0 to PendingSoundCount - 1 do
    if not FSide.PlaySound(PendingSounds[I]) then Exit;
  Inc(FNewDays, NewDays);
  Traffic.WorldBytes := FCoder.WorldBytes;
  Traffic.UpdateBytes := FBytes + PacketHeaderBytes(FKind, FBytes);
  if Report.Ping > 0 then
  begin
    Inc(Traffic.Pings);
    Traffic.PingMicroseconds := Report.Ping * PingUnitMicroseconds;
    Lead := Min(Report.Ping / PingHalfToMsDivisor, LongestLead); { half of it }
    if (FLead = 0) or (Lead < FLead) then FLead := Lead else FLead := FLead + (Lead - FLead) / LeadShare;
  end;
  HasRead := False;
  if Report.Answered > 0 then
  begin
    for I := 0 to Report.Answered - 1 do HasRead := HasRead or FOpenActions[I].Refused;
    for I := Report.Answered to High(FOpenActions) do FOpenActions[I - Report.Answered] := FOpenActions[I];
    SetLength(FOpenActions, Length(FOpenActions) - Report.Answered);
  end;
  FTurn := Report.Turn;
  FTickTime := Max(ShortestTick, Min(LongestTick, Report.TickTime / TickTimeUnits));
  FStands := Report.Stands;
  if First then FDue := Milliseconds + FTickTime
  else
  begin
    Ahead := SetClock(Before, Added, Report.OnTime);
    if FStands then Ahead := 0;
    if Added > Before then FTickWaits := True;
    for I := 1 to Ahead do FCoder.Foresee;
  end;
  if (Report.HasWorld or (Report.Answered > 0)) and not ApplyWorld(HasRead) then Exit;
  { A new tick shows its figures itself. }
  if not FTickWaits then
  begin
    if not ShowTick then Exit;
    FChanged := True;
  end;
  CountTicks(Added, Started);
  if First and not FStopping then SetStatus(Local('Connected to ', 'Verbunden mit ') + FPeerIP + '.');
  Result := True;
end;

procedure TLanPeer.PlayTick;
var
  Now: Extended;
begin
  if not FTickWaits then
  begin
    { This game may have stood still. }
    Now := Milliseconds + FLead;
    if Now - FDue > LateTicks * FTickTime then FDue := Now;
    FDue := FDue + FTickTime;
  end;
  if (FState <> psActive) or not FCoder.HasWorld then Exit;
  if not FTickWaits then
  begin
    if FStands or (Milliseconds - FStateAt > LongestAlone) then Exit;
    FCoder.Foresee;
  end;
  FTickWaits := False;
  if not ShowTick then Drop(Local('Invalid LAN game data.', 'Ung'#252'ltige LAN-Spieldaten.'), False);
end;

{ The other game gets the pointer at once if its player sees it there or saw it where it was, else Along with something
  else. }
procedure TLanPeer.ShareCursor(Along: Boolean);
var
  Seen: Boolean;
  Near: TNearCursor;
begin
  if (FCursorOnMap = FCursorSent) and
    (not FCursorOnMap or CompareMem(@FCursor, @FSentCursor, SizeOf(FCursor))) then Exit;
  Seen := (FCursorOnMap and Sees(FOtherView, FCursor.TileX, FCursor.TileY) or
    FCursorSent and Sees(FOtherView, FSentCursor.TileX, FSentCursor.TileY)) and
      (GetTickCount - FCursorAt >= CursorInterval);
  if not Seen and not Along and ((FSendLen = 0) or (FSent > 0)) then Exit;
  FCursorAt := GetTickCount;
  FCursorSent := FCursorOnMap;
  FSentCursor := FCursor;
  if not FCursorOnMap then QueueEmpty(MsgMoment)
  else if WriteNearCursor(Near) then Queue(MsgMoment, Near, SizeOf(Near))
  else Queue(MsgMoment, FCursor, SizeOf(FCursor));
end;

procedure TLanPeer.ShareView;
var
  Whole: TWholeView;
begin
  if (GetTickCount - FViewAt < ViewInterval) or CompareMem(@FView, @FSentView, SizeOf(FView)) then Exit;
  FViewAt := GetTickCount;
  Whole.Place.TileX := FView.TileX;
  Whole.Place.TileY := FView.TileY;
  FSentView.TileX := FView.TileX;
  FSentView.TileY := FView.TileY;
  if CompareMem(@FView, @FSentView, SizeOf(FView)) then
  begin
    Queue(MsgMoment, Whole.Place, SizeOf(Whole.Place));
    Exit;
  end;
  FSentView := FView;
  Whole.Sum := FView.Sum;
  Whole.Difference := FView.Difference;
  Whole.Flags := Ord(FView.Ratings) + 2 * Ord(FView.WholeMap) + 4 * Ord(FView.Everything);
  Queue(MsgMoment, Whole, SizeOf(Whole));
end;

procedure TLanPeer.Tick(Sender: TObject);
var
  Now: DWORD;
  Side: TLanSide;
  Changed, Ticked: Boolean;
  Started: Extended;
begin
  if FInTick then Exit;
  Started := Milliseconds;
  if Started - FPolledAt > FTickTime then FAwakeAt := Started;
  FPolledAt := Started;
  FInTick := True;
  try
    if FHosting then AcceptGuest
    else if (FState = psRetry) and (GetTickCount - FOpened >= ReconnectInterval) then TryDial;
    if FState = psConnecting then CheckConnect;
    if FState in [psIdle, psRetry, psConnecting] then Exit;
    Now := GetTickCount;
    case FState of
      psHello:
        if Now - FOpened >= ConnectTimeout then Drop(Local('Guest did not start the LAN handshake.',
          'Gast hat keine LAN-Anfrage gesendet.'), False);
      psApproval:
        if Now - FOpened >= ApprovalTimeout then
          if not FHosting and (FPeerIP = Loopback) then Drop(Unreachable, False)
          else Drop(Local('Guest approval timed out.', 'Zeitlimit f'#252'r Zulassung des Gastes erreicht.'), False);
      psActive:
        if (FHosting and (FAskedAt <> 0) and (Now - FLastAsk >= PeerTimeout)) or
           (not FHosting and (Now - FLastRead >= PeerTimeout)) or
           ((FSendLen <> 0) and (Now - FLastWrite >= PeerTimeout)) then
          Drop(Local('Connection timed out.', 'Zeitlimit f'#252'r die Verbindung erreicht.'), True);
    end;
    if FState in [psHello, psApproval, psActive] then ReadPackets;
    if not FStopping and (FState = psActive) then
    begin
      if FHosting and (FSendLen = 0) then
      begin
        if FPlayerActed and FCoder.HasWorld and FSide.IsOutdated(FCoder.World, WholeIsland) then FWorldDue := True;
        FPlayerActed := False;
        if FPublishNow or FWorldDue or (GetTickCount - FLastState >= StateInterval) or
          (FCoder.HasWorld or FApprovalDue) and not FStands and Stands then
        begin
          FPublishNow := False;
          FLastState := GetTickCount;
          { A game that has ended has nothing else to send. }
          if (not PublishState or (FAsks < FirstAsks) or (GetTickCount - FLastAsk >= AskInterval)) and
            (FState = psActive) and
            (FAskedAt = 0) then
          begin
            Inc(FAsks);
            FLastAsk := GetTickCount;
            QueryPerformanceCounter(FAskedAt);
            QueueEmpty(MsgNote);
          end;
        end;
      end;
      if not FStopping and (FState = psActive) and not FApprovalDue then
      begin
        ShareView;
        ShareCursor(FStateRead);
        FStateRead := False;
      end;
    end;
    if not FStopping and (FSocket <> INVALID_SOCKET) then Flush;
    if (FState = psDeclining) and ((FSendLen = 0) or (Now - FOpened >= ConnectTimeout)) then
      Drop(Local('Guest declined.', 'Gast abgelehnt.'), False);
  finally
    FInTick := False;
    Side := FSide;
    Ticked := FTickWaits and not FStopping;
    Changed := (FChanged or FTickWaits) and not FStopping;
    FChanged := False;
    if FStopping then Free;
  end;
  if not Changed then Exit;
  Side.ShowChanges(Ticked);
  PERFVIEW.CountChange(Started);
end;

procedure TLanPeer.Stop;
begin
  FStopping := True;
  FTimer.Enabled := False;
  if not FInTick then Free;
end;

procedure StartHost(const Address, Invited: string; Window: HWND; Side: TLanSide; German: Boolean);
begin
  if Peer <> nil then Exit;
  try
    Peer := TLanPeer.Create(True, German, Side);
    Peer.Listen(Address, Invited, Window);
  except
    on E: Exception do
    begin
      Stop;
      Application.MessageBox(PChar(AnsiString(E.Message)), Title, MB_OK or MB_ICONERROR);
    end;
  end;
end;

procedure StartGuest(IP: string; Side: TLanSide; German: Boolean);
begin
  if Peer <> nil then Exit;
  GuestError := '';
  try
    Peer := TLanPeer.Create(False, German, Side);
    Peer.Dial(IP);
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

procedure StopGuest;
begin
  if IsGuest then Stop;
end;

function Connected: Boolean;
begin
  Result := (Peer <> nil) and (Peer.FState = psActive) and not Peer.FApprovalDue and
    (Peer.FHosting or Peer.FCoder.HasWorld);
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

{ The host is heard at least once per StateInterval, the guest when the host has asked. }
function Silence: Integer;
begin
  Result := 0;
  if not Connected then Exit;
  if not Peer.FHosting then Result := Integer(GetTickCount - Peer.FLastRead) - StateInterval
  else if Peer.FAskedAt <> 0 then Result := GetTickCount - Peer.FLastAsk;
  if Result < OverdueTime then Result := 0;
end;

procedure InvalidateGuestTurn;
begin
  if Peer <> nil then
  begin
    Peer.FTurn := 0;
    Peer.FPublishNow := True;
  end;
end;

procedure Publish;
begin
  if (Peer = nil) or not Peer.FHosting or (Peer.FState <> psActive) then Exit;
  Peer.FPlayerActed := True;
  Peer.Tick(nil);
end;

procedure PublishSoon;
begin
  if (Peer = nil) or not Peer.FHosting or (Peer.FState <> psActive) then Exit;
  Peer.FPlayerActed := True;
  PostMessage(Peer.FWindow, SocketMessage, 0, 0);
end;

procedure EndHostTick(const Clock: TLanClock; Pace: Integer);
begin
  if (Peer <> nil) and Peer.FHosting and (Peer.FState = psActive) then Peer.EndTick(Clock, Pace);
end;

function GuestTickDue: Boolean;
begin
  Result := IsGuest and (Peer.FTickWaits or (Milliseconds + Peer.FLead >= Peer.FDue));
end;

procedure PlayGuestTick;
begin
  if IsGuest then Peer.PlayTick;
end;

function GuestTickLeft: Extended;
begin
  if Peer = nil then Result := UsualTick else Result := Max(1, Peer.FDue - Peer.FLead - Milliseconds);
end;

function GuestDelay: Integer;
begin
  if Peer = nil then Result := 0 else Result := 1 + Round(Traffic.PingMicroseconds / 1000 / Peer.FTickTime);
end;

function SendAction(const Data: AnsiString; Tried: Boolean): Integer;
var
  Action: TLanAction;
  Payload: AnsiString;
begin
  Result := 0;
  if not GuestTurn or (Data = '') or (Length(Data) > LanMaxActionBytes) then Exit;
  if Peer.FSendLen - Peer.FSent > ActionQueueLimit then
  begin
    Peer.Drop(Peer.Local('Connection stalled while sending an action.',
      'Aktion konnte nicht gesendet werden.'), True);
    Exit;
  end;
  Inc(Peer.FActionCount);
  Action.Number := Peer.FActionCount;
  Action.Tried := Tried;
  Action.Refused := False;
  Action.Data := Data;
  SetLength(Peer.FOpenActions, Length(Peer.FOpenActions) + 1);
  Peer.FOpenActions[High(Peer.FOpenActions)] := Action;
  Payload := Char(Peer.FTurn and TurnMask + UntriedMark * Ord(not Tried)) + Data;
  Peer.Queue(MsgAction, Payload[1], Length(Payload));
  if not Peer.FInTick then Peer.Flush;
  Result := Action.Number;
end;

procedure EndAction(Number: Integer; Tried, Refused: Boolean);
var
  I: Integer;
begin
  if Peer = nil then Exit;
  for I := 0 to High(Peer.FOpenActions) do
    if Peer.FOpenActions[I].Number = Number then
    begin
      Peer.FOpenActions[I].Tried := Tried;
      Peer.FOpenActions[I].Refused := Refused;
    end;
end;

procedure ReturnToHostWorld;
begin
  if IsGuest and Connected and not Peer.ApplyWorld(False) then
    Peer.Drop(Peer.Local('Invalid LAN game data.', 'Ung'#252'ltige LAN-Spieldaten.'), False);
end;

procedure SendCursor(const Cursor: TLanCursor; OnMap: Boolean);
begin
  if not Connected or Peer.FInTick then Exit;
  Peer.FCursor := Cursor;
  Peer.FCursorOnMap := OnMap;
end;

procedure SendView(const View: TLanView);
begin
  if not Connected or Peer.FInTick then Exit;
  Peer.FView := View;
  Peer.ShareView;
  Peer.Flush;
end;

procedure SendSound(const Sound: TLanSound; InTick: Boolean);
var
  Lone: TLoneSound;
begin
  if (Peer = nil) or not Peer.FHosting or not Connected then Exit;
  if InTick then
  begin
    if (Peer.FTick.SoundCount = MaxTickSounds) or not Sees(Peer.FOtherView, Sound.TileX, Sound.TileY) then Exit;
    Peer.FTick.Sounds[Peer.FTick.SoundCount] := Sound;
    Inc(Peer.FTick.SoundCount);
    Exit;
  end;
  Lone.Sound := Sound;
  Lone.Unused := 0;
  Peer.Queue(MsgMoment, Lone, SizeOf(Lone));
  if not Peer.FInTick then Peer.Flush;
end;

procedure SendNews(const News: TLanNews);
begin
  if (Peer = nil) or not Peer.FHosting or not Connected then Exit;
  Peer.Queue(MsgMoment, News, SizeOf(News));
  if not Peer.FInTick then Peer.Flush;
end;

function SendText(const Text: AnsiString): Boolean;
begin
  Result :=
    Connected and (Text <> '') and (Length(Text) <= LanMaxTextLength) and
      (Peer.FSendLen - Peer.FSent <= ActionQueueLimit);
  if not Result then Exit;
  Peer.Queue(MsgNote, PChar(Text)^, Length(Text) + 1);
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
