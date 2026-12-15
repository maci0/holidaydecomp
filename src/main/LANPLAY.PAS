unit LANPLAY;

interface

const
  LanMaxStateBytes = 16 * 1024 * 1024;
  LanMaxActionBytes = 1024;

type
  TLanCapture = procedure(var State: AnsiString; var GuestTurn: Boolean);
  TLanApplyState = function(const State: AnsiString): Boolean;
  TLanAction = function(const Action: AnsiString): Boolean;

procedure StartHost(Capture: TLanCapture; Act: TLanAction; German: Boolean = False);
procedure StartGuest(IP: string; Apply: TLanApplyState; German: Boolean = False);
procedure StopHost;
procedure StopGuest;
procedure Stop;
function Connected: Boolean;
function IsGuest: Boolean;
function GuestTurn: Boolean;
function GuestStatus: string;
procedure InvalidateGuestTurn;
procedure SendAction(const Action: AnsiString);

implementation

uses Windows, WinSock, SysUtils, Controls, Forms, ExtCtrls, StdCtrls;

const
  Title = 'Holiday Island LAN';
  LanPort = 17492;
  WireMagic = $324C4948; { HIL2 }
  MsgHello = 1;
  MsgApproved = 2;
  MsgDeclined = 3;
  MsgBusy = 4;
  MsgState = 5;
  MsgDelta = 6;
  MsgAction = 7;
  MsgPing = 8;
  DeltaBlock = 256;
  StateInterval = 150;
  PingInterval = 1000;
  ConnectTimeout = 5000;
  ApprovalTimeout = 60000;
  PeerTimeout = 15000;
  ReconnectInterval = 3000;
  ActionQueueLimit = 64 * 1024;
  IoBudget = 2 * 1024 * 1024;

type
  TPeerState = (psIdle, psRetry, psConnecting, psHello, psApproval, psActive, psDeclining);

  { Packet metadata uses little-endian 32-bit fields. The game owns payload encoding. }
  TPacket = packed record
    Magic, Kind, Bytes: Integer;
  end;
  TStateInfo = packed record
    Turn, Size: Integer;
  end;
  TSpan = packed record
    Offset, Bytes: Integer;
  end;

  TLanPeer = class
  private
    FHosting, FGerman, FSocketReady, FInTick, FStopping: Boolean;
    FListener, FSocket: TSocket;
    FState: TPeerState;
    FTimer: TTimer;
    FHostWindow: TForm;
    FHostStatus: TLabel;
    FApprove, FDecline: TButton;
    FPeerIP, FInvite, FStatus: string;
    FRemoteAddress: LongWord;
    FCapture: TLanCapture;
    FApply: TLanApplyState;
    FAct: TLanAction;
    FBaseline, FSend, FBody: AnsiString;
    FTurn, FPublishedTurn, FTurnSerial: Integer;
    FPacket: TPacket;
    FReadAt, FSent: Integer;
    FOpened, FLastRead, FLastWrite, FLastState, FActionWindow: DWORD;
    FActions: Integer;
    function Local(const English, German: string): string;
    procedure CreateHostWindow;
    procedure ApproveClick(Sender: TObject);
    procedure DeclineClick(Sender: TObject);
    procedure OpenSocket(ASocket: TSocket; State: TPeerState);
    procedure AcceptGuest;
    procedure TryDial;
    procedure CheckConnect;
    procedure Drop(const Reason: string; Retry: Boolean);
    procedure SetStatus(const Status: string);
    procedure Queue(Kind: Integer; const Payload; Bytes: Integer);
    procedure QueueEmpty(Kind: Integer);
    procedure Flush;
    procedure ReadPackets;
    function PacketIsAllowed: Boolean;
    function DeliverPacket: Boolean;
    procedure PublishState;
    function ReceiveState: Boolean;
    procedure Tick(Sender: TObject);
  public
    constructor Create(Hosting, German: Boolean);
    destructor Destroy; override;
    procedure Listen(Capture: TLanCapture; Act: TLanAction);
    procedure Dial(IP: string; Apply: TLanApplyState);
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
        if Length(Result) + Length(IP) > 106 then Break;
        if Result <> '' then Result := Result + ', ';
        Result := Result + IP;
        Inc(Addr);
      end;
    end;
  end;
  if Result = '' then Result := 'your local IPv4 address';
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
end;

destructor TLanPeer.Destroy;
begin
  FTimer.Free;
  if FListener <> INVALID_SOCKET then closesocket(FListener);
  if FSocket <> INVALID_SOCKET then closesocket(FSocket);
  if FSocketReady then WSACleanup;
  FHostWindow.Free;
  inherited Destroy;
end;

procedure TLanPeer.CreateHostWindow;
begin
  FHostWindow := TForm.CreateNew(nil);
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

procedure TLanPeer.Listen(Capture: TLanCapture; Act: TLanAction);
var
  Addr: TSockAddrIn;
begin
  FListener := NewSocket;
  if FListener = INVALID_SOCKET then
    raise Exception.Create(Local('Could not open the LAN listener.', 'Der LAN-Port konnte nicht ge'#246'ffnet werden.'));
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LanPort);
  if (bind(FListener, Addr, SizeOf(Addr)) <> 0) or (WinSock.listen(FListener, 1) <> 0) then
    raise Exception.Create(Local('Could not listen on TCP port ', 'TCP-Port nicht verf'#252'gbar: ') +
      IntToStr(LanPort) + '.');
  FCapture := Capture;
  FAct := Act;
  FInvite := Local('Listening on TCP ', 'Warte auf TCP-Port ') + IntToStr(LanPort) +
    '.'#13#10 + Local('Guest joins ', 'Gast verbindet sich mit ') + Addresses + '.';
  CreateHostWindow;
  SetStatus(FInvite);
  FHostWindow.Show;
  FTimer.Enabled := True;
end;

procedure TLanPeer.OpenSocket(ASocket: TSocket; State: TPeerState);
var
  Enabled: Integer;
begin
  FSocket := ASocket;
  Enabled := 1;
  setsockopt(FSocket, IPPROTO_TCP, TCP_NODELAY, PChar(@Enabled), SizeOf(Enabled));
  FState := State;
  FOpened := GetTickCount;
  FLastRead := FOpened;
  FLastWrite := FOpened;
  FLastState := FOpened;
  FActionWindow := FOpened;
  FActions := 0;
end;

procedure TLanPeer.Dial(IP: string; Apply: TLanApplyState);
begin
  if not ParseIPv4(IP, FRemoteAddress) then
  begin
    SetStatus(Local('Use the host''s IPv4 address, for example 192.168.1.10.',
      'IPv4-Adresse des Gastgebers eingeben, z. B. 192.168.1.10.'));
    Exit;
  end;
  FPeerIP := IP;
  FApply := Apply;
  TryDial;
  FTimer.Enabled := True;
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
  SetStatus(Local('Connecting to ', 'Verbinde mit ') + FPeerIP + '...');
  if connect(S, Addr, SizeOf(Addr)) = 0 then
  begin
    FState := psApproval;
    QueueEmpty(MsgHello);
    SetStatus(Local('Waiting for the host to approve.', 'Warte auf Zustimmung des Gastgebers.'));
  end
  else if WSAGetLastError <> WSAEWOULDBLOCK then
    Drop(FPeerIP + Local(' could not be reached.', ' ist nicht erreichbar.'), True);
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
    Drop(FPeerIP + Local(' could not be reached.', ' ist nicht erreichbar.'), True)
  else
  begin
    FState := psApproval;
    FOpened := GetTickCount;
    QueueEmpty(MsgHello);
    SetStatus(Local('Waiting for the host to approve.', 'Warte auf Zustimmung des Gastgebers.'));
  end;
end;

procedure TLanPeer.AcceptGuest;
var
  S: TSocket;
  Addr: TSockAddrIn;
  AddrSize: Integer;
  Reply: TPacket;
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
    Reply.Magic := WireMagic;
    Reply.Kind := MsgBusy;
    Reply.Bytes := 0;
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
  FBody := '';
  FSend := '';
  FBaseline := '';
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

procedure TLanPeer.Queue(Kind: Integer; const Payload; Bytes: Integer);
var
  Header: TPacket;
  OldLength: Integer;
begin
  Header.Magic := WireMagic;
  Header.Kind := Kind;
  Header.Bytes := Bytes;
  OldLength := Length(FSend);
  if OldLength = 0 then FLastWrite := GetTickCount;
  SetLength(FSend, OldLength + SizeOf(Header) + Bytes);
  Move(Header, FSend[OldLength + 1], SizeOf(Header));
  if Bytes <> 0 then Move(Payload, FSend[OldLength + SizeOf(Header) + 1], Bytes);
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
  if FPacket.Magic <> WireMagic then Exit;
  case FPacket.Kind of
    MsgHello: Result := FHosting and (FState = psHello) and (FPacket.Bytes = 0);
    MsgApproved, MsgDeclined, MsgBusy:
      Result := not FHosting and (FState = psApproval) and (FPacket.Bytes = 0);
    MsgPing: Result := (FState = psActive) and (FPacket.Bytes = 0);
    MsgState, MsgDelta:
      Result := not FHosting and (FState = psActive) and
        (FPacket.Bytes >= SizeOf(TStateInfo)) and (FPacket.Bytes <= SizeOf(TStateInfo) + LanMaxStateBytes);
    MsgAction:
      Result := FHosting and (FState = psActive) and (FPacket.Bytes > SizeOf(Integer)) and
        (FPacket.Bytes <= SizeOf(Integer) + LanMaxActionBytes);
  end;
end;

function TLanPeer.DeliverPacket: Boolean;
var
  Turn: Integer;
  Now: DWORD;
begin
  Result := True;
  case FPacket.Kind of
    MsgHello:
      begin
        FState := psApproval;
        FOpened := GetTickCount;
        SetStatus(Local('Allow the Holiday Island guest at ', 'Gast mit Adresse ') +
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
    MsgState, MsgDelta: Result := ReceiveState;
    MsgAction:
      begin
        Move(FBody[1], Turn, SizeOf(Turn));
        Now := GetTickCount;
        if Now - FActionWindow >= 1000 then
        begin
          FActionWindow := Now;
          FActions := 0;
        end;
        Inc(FActions);
        Result := (Turn > 0) and (FActions <= 200);
        if Result and (Turn = FTurn) then
          Result := FAct(Copy(FBody, SizeOf(Turn) + 1, LanMaxActionBytes));
      end;
  end;
end;

procedure TLanPeer.ReadPackets;
var
  Target: PChar;
  Bytes, Received, Budget, Packets: Integer;
begin
  Budget := IoBudget;
  Packets := 0;
  while (Budget > 0) and (Packets < 64) and (FSocket <> INVALID_SOCKET) and not FStopping do
  begin
    if FReadAt < SizeOf(TPacket) then
    begin
      Target := PChar(@FPacket) + FReadAt;
      Bytes := SizeOf(TPacket) - FReadAt;
    end
    else
    begin
      Target := PChar(FBody) + (FReadAt - SizeOf(TPacket));
      Bytes := FPacket.Bytes - (FReadAt - SizeOf(TPacket));
    end;
    Received := recv(FSocket, Target^, MinInt(Bytes, Budget), 0);
    if Received <= 0 then
    begin
      if (Received = 0) or (WSAGetLastError <> WSAEWOULDBLOCK) then Drop(Local('Connection closed.', 'Verbindung geschlossen.'), True);
      Exit;
    end;
    Inc(FReadAt, Received);
    Dec(Budget, Received);
    if FReadAt = SizeOf(TPacket) then
    begin
      if not PacketIsAllowed then
      begin
        Drop(Local('Invalid LAN message or incompatible version.', 'Ung'#252'ltige LAN-Nachricht oder falsche Version.'), False);
        Exit;
      end;
      SetLength(FBody, FPacket.Bytes);
    end;
    if (FReadAt >= SizeOf(TPacket)) and (FReadAt - SizeOf(TPacket) = FPacket.Bytes) then
    begin
      FLastRead := GetTickCount;
      Inc(Packets);
      if not DeliverPacket then
      begin
        Drop(Local('Invalid LAN game data.', 'Ung'#252'ltige LAN-Spieldaten.'), False);
        Exit;
      end;
      FReadAt := 0;
      FBody := '';
    end;
  end;
end;

procedure TLanPeer.PublishState;
var
  CapturedTurn: Boolean;
  Info: TStateInfo;
  Span: TSpan;
  State, Body: AnsiString;
  Kind, Offset, Block, BodyAt: Integer;
begin
  CapturedTurn := False;
  FCapture(State, CapturedTurn);
  if FStopping then Exit;
  if Length(State) > LanMaxStateBytes then
  begin
    Drop(Local('The game state exceeds the LAN size limit.', 'Spielstand '#252'berschreitet die LAN-Gr'#246#223'engrenze.'), False);
    Exit;
  end;
  if State = '' then
  begin
    CapturedTurn := False;
    State := FBaseline;
    if State = '' then Exit;
  end;
  Info.Size := Length(State);
  Info.Turn := FTurn;
  if not CapturedTurn then Info.Turn := 0
  else if FTurn = 0 then
  begin
    if FTurnSerial = High(Integer) then FTurnSerial := 0;
    Inc(FTurnSerial);
    Info.Turn := FTurnSerial;
  end;

  Kind := MsgState;
  if Info.Size = Length(FBaseline) then Kind := MsgDelta;
  BodyAt := SizeOf(Info);
  if (Kind = MsgDelta) and CompareMem(@State[1], @FBaseline[1], Info.Size) then
  begin
    if Info.Turn = FPublishedTurn then Exit;
    SetLength(Body, BodyAt);
  end
  else
  begin
    SetLength(Body, SizeOf(Info) + Info.Size);
    Offset := 0;
    while (Kind = MsgDelta) and (Offset < Info.Size) do
    begin
      Block := MinInt(Info.Size - Offset, DeltaBlock);
      if CompareMem(@State[Offset + 1], @FBaseline[Offset + 1], Block) then
        Inc(Offset, Block)
      else
      begin
        Span.Offset := Offset;
        repeat
          Inc(Offset, Block);
          if Offset = Info.Size then Break;
          Block := MinInt(Info.Size - Offset, DeltaBlock);
        until CompareMem(@State[Offset + 1], @FBaseline[Offset + 1], Block);
        Span.Bytes := Offset - Span.Offset;
        if BodyAt + SizeOf(Span) + Span.Bytes >= Length(Body) then
          Kind := MsgState
        else
        begin
          Move(Span, Body[BodyAt + 1], SizeOf(Span));
          Inc(BodyAt, SizeOf(Span));
          Move(State[Span.Offset + 1], Body[BodyAt + 1], Span.Bytes);
          Inc(BodyAt, Span.Bytes);
        end;
      end;
    end;
    if Kind = MsgState then
    begin
      Move(State[1], Body[SizeOf(Info) + 1], Info.Size);
      BodyAt := Length(Body);
    end;
  end;
  Move(Info, Body[1], SizeOf(Info));
  Queue(Kind, Body[1], BodyAt);
  FBaseline := State;
  FTurn := Info.Turn;
  FPublishedTurn := Info.Turn;
end;

function TLanPeer.ReceiveState: Boolean;
var
  Info: TStateInfo;
  Span: TSpan;
  Applied: AnsiString;
  At, PreviousEnd: Integer;
begin
  Result := False;
  Move(FBody[1], Info, SizeOf(Info));
  if (Info.Size <= 0) or (Info.Size > LanMaxStateBytes) or (Info.Turn < 0) then Exit;
  At := SizeOf(Info);
  if FPacket.Kind = MsgState then
  begin
    if Info.Size <> Length(FBody) - At then Exit;
    Applied := Copy(FBody, At + 1, Info.Size);
  end
  else
  begin
    if (Length(FBaseline) <> Info.Size) or (Length(FBody) - At >= Info.Size) then Exit;
    if Length(FBody) = At then
    begin
      FTurn := Info.Turn;
      Result := True;
      Exit;
    end;
    Applied := FBaseline;
    UniqueString(Applied);
    PreviousEnd := 0;
    while At < Length(FBody) do
    begin
      if Length(FBody) - At < SizeOf(Span) then Exit;
      Move(FBody[At + 1], Span, SizeOf(Span));
      Inc(At, SizeOf(Span));
      if (Span.Bytes <= 0) or (Span.Offset < PreviousEnd) or (Span.Offset >= Info.Size) or
         (Span.Bytes > Info.Size - Span.Offset) or (Span.Bytes > Length(FBody) - At) then Exit;
      if (Span.Offset mod DeltaBlock <> 0) or
         ((Span.Offset + Span.Bytes < Info.Size) and (Span.Bytes mod DeltaBlock <> 0)) then Exit;
      Move(FBody[At + 1], Applied[Span.Offset + 1], Span.Bytes);
      Inc(At, Span.Bytes);
      PreviousEnd := Span.Offset + Span.Bytes;
    end;
  end;
  if not FApply(Applied) then Exit;
  if not FStopping then
  begin
    FBaseline := Applied;
    FTurn := Info.Turn;
    SetStatus(Local('Connected to ', 'Verbunden mit ') + FPeerIP + '.');
  end;
  Result := True;
end;

procedure TLanPeer.Tick(Sender: TObject);
var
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
        if Now - FOpened >= ApprovalTimeout then Drop(Local('Guest approval timed out.', 'Zeitlimit f'#252'r Zulassung des Gastes erreicht.'), False);
      psActive:
        if (Now - FLastRead >= PeerTimeout) or
           ((Length(FSend) <> 0) and (Now - FLastWrite >= PeerTimeout)) then
          Drop(Local('Connection timed out.', 'Zeitlimit f'#252'r die Verbindung erreicht.'), True);
    end;
    if FState in [psHello, psApproval, psActive] then ReadPackets;
    if not FStopping and (FState = psActive) then
    begin
      if FHosting and (Length(FSend) = 0) and (GetTickCount - FLastState >= StateInterval) then
      begin
        FLastState := GetTickCount;
        PublishState;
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

procedure StartHost(Capture: TLanCapture; Act: TLanAction; German: Boolean);
begin
  if Peer <> nil then Exit;
  try
    Peer := TLanPeer.Create(True, German);
    Peer.Listen(Capture, Act);
  except
    on E: Exception do
    begin
      Stop;
      Application.MessageBox(PChar(AnsiString(E.Message)), Title, MB_OK or MB_ICONERROR);
    end;
  end;
end;

procedure StartGuest(IP: string; Apply: TLanApplyState; German: Boolean);
begin
  if Peer <> nil then Exit;
  GuestError := '';
  try
    Peer := TLanPeer.Create(False, German);
    Peer.Dial(IP, Apply);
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
  if Peer <> nil then Peer.FTurn := 0;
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
  SetLength(Payload, SizeOf(Peer.FTurn) + Length(Action));
  Move(Peer.FTurn, Payload[1], SizeOf(Peer.FTurn));
  Move(Action[1], Payload[SizeOf(Peer.FTurn) + 1], Length(Action));
  Peer.Queue(MsgAction, Payload[1], Length(Payload));
end;

initialization
finalization
  Stop;
end.
