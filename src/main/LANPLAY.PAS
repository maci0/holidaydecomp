unit LANPLAY;

interface

uses Graphics;

const
  LanLeftDown = 1;
  LanLeftUp = 2;
  LanRightDown = 3;
  LanRightUp = 4;
  LanMove = 5;
  LanEndTurn = 6;
  LanLeftDouble = 7;
  LanMaxFrameWidth = 1920;
  LanMaxFrameHeight = 1080;

type
  TLanCapture = procedure(Frame: TBitmap; var GuestTurn: Boolean);
  TLanAction = procedure(Action, X, Y: Integer);

procedure StartHost(Capture: TLanCapture; Act: TLanAction);
procedure StopHost;
function Connected: Boolean;
procedure InvalidateGuestTurn;
procedure RunGuest(IP: string);

implementation

uses Windows, WinSock, SysUtils, Classes, Controls, Forms, ExtCtrls, StdCtrls;

const
  Title = 'Holiday Island LAN';
  LanPort = 17492;
  WireMagic = $314C4948; { HIL1 }
  MsgHello = 1;
  MsgApproved = 2;
  MsgDeclined = 3;
  MsgFrame = 4;
  MsgAction = 5;
  MsgPing = 6;
  FrameFull = 0;
  FrameDelta = 1;
  MaxFrameBytes = LanMaxFrameWidth * LanMaxFrameHeight * 3;
  DeltaBlock = 192;
  FrameInterval = 150;
  PingInterval = 1000;
  ConnectTimeout = 5000;
  ApprovalTimeout = 60000;
  PeerTimeout = 15000;
  CommandQueueLimit = 4096;
  IoBudget = 2 * 1024 * 1024;

type
  TPeerState = (psIdle, psConnecting, psHello, psApproval, psActive, psDeclining);

  { The wire format uses packed, little-endian 32-bit fields and top-down BGR rows. }
  TPacket = packed record
    Magic, Kind, Bytes: Integer;
  end;
  TFrameInfo = packed record
    Width, Height, Turn, Encoding: Integer;
  end;
  TSpan = packed record
    Offset, Bytes: Integer;
  end;
  TAction = packed record
    Turn, Kind, X, Y: Integer;
  end;

  TLanPeer = class;

  TGuestWindow = class(TForm)
  private
    FPeer: TLanPeer;
    FView: TPaintBox;
    FStatus: TLabel;
    FEndTurn: TButton;
    FFrame: Graphics.TBitmap;
    FInitialWidth, FInitialHeight: Integer;
    FLeftHeld, FRightHeld: Boolean;
    FPointer: TPoint;
    function ViewRect: TRect;
    function MapPoint(var X, Y: Integer; Clamp: Boolean): Boolean;
    procedure PaintView(Sender: TObject);
    procedure ResizeView(Sender: TObject);
    procedure MouseDownView(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MouseUpView(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MouseMoveView(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure DeactivateView(Sender: TObject);
    procedure EndTurnClick(Sender: TObject);
    procedure ShowState(const Status: string; GuestTurn: Boolean);
    procedure FitFirstFrame(Width, Height: Integer);
    procedure DrawFrame(Width, Height: Integer; const Pixels: AnsiString);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

  TLanPeer = class
  private
    FHosting, FSocketReady, FInTick, FStopping: Boolean;
    FListener, FSocket: TSocket;
    FState: TPeerState;
    FTimer: TTimer;
    FHostWindow: TForm;
    FHostStatus: TLabel;
    FApprove, FDecline: TButton;
    FGuest: TGuestWindow;
    FPeerIP, FInvite: string;
    FCapture: TLanCapture;
    FAct: TLanAction;
    FFrame: Graphics.TBitmap;
    FFramePixels, FSend, FBody: AnsiString;
    FFrameWidth, FFrameHeight, FTurn, FPublishedTurn, FTurnSerial: Integer;
    FPacket: TPacket;
    FReadAt, FSent: Integer;
    FOpened, FLastRead, FLastWrite, FLastFrame, FActionWindow: DWORD;
    FActions: Integer;
    FMovePending: Boolean;
    FMove: TAction;
    procedure CreateHostWindow;
    procedure ApproveClick(Sender: TObject);
    procedure DeclineClick(Sender: TObject);
    procedure OpenSocket(ASocket: TSocket; State: TPeerState);
    procedure AcceptGuest;
    procedure CheckConnect;
    procedure Drop(const Reason: string);
    procedure SetStatus(const Status: string);
    procedure Queue(Kind: Integer; const Payload; Bytes: Integer);
    procedure QueueEmpty(Kind: Integer);
    procedure Flush;
    procedure ReadPackets;
    function PacketIsAllowed: Boolean;
    function DeliverPacket: Boolean;
    procedure PublishFrame;
    function ReceiveFrame: Boolean;
    procedure SendAction(Kind, X, Y: Integer);
    procedure Tick(Sender: TObject);
  public
    constructor Create(Guest: TGuestWindow);
    destructor Destroy; override;
    procedure Listen(Capture: TLanCapture; Act: TLanAction);
    procedure Dial(IP: string);
    procedure Stop;
  end;

var
  Host: TLanPeer;

function MinInt(A, B: Integer): Integer;
begin
  if A < B then Result := A else Result := B;
end;

function ClampInt(Value, Maximum: Integer): Integer;
begin
  if Value < 0 then Value := 0;
  Result := MinInt(Value, Maximum);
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

function ValidFrame(Width, Height: Integer): Boolean;
begin
  Result := (Width > 0) and (Width <= LanMaxFrameWidth) and (Height > 0) and (Height <= LanMaxFrameHeight);
end;

constructor TGuestWindow.Create(AOwner: TComponent);
var
  Bar: TPanel;
begin
  inherited CreateNew(AOwner);
  Caption := Title + ' - Guest';
  Color := clBlack;
  DoubleBuffered := True;
  Position := poScreenCenter;
  ClientWidth := MinInt(1024, Screen.Width - 32);
  ClientHeight := MinInt(768, Screen.Height - 80);
  Constraints.MinWidth := 360;
  Constraints.MinHeight := 266;
  FFrame := Graphics.TBitmap.Create;
  Bar := TPanel.Create(Self);
  Bar.Parent := Self;
  Bar.Align := alBottom;
  Bar.Height := 42;
  Bar.BevelOuter := bvNone;
  FStatus := TLabel.Create(Self);
  FStatus.Parent := Bar;
  FStatus.Align := alClient;
  FStatus.AutoSize := False;
  FStatus.WordWrap := True;
  FStatus.Layout := tlCenter;
  FEndTurn := TButton.Create(Self);
  FEndTurn.Parent := Bar;
  FEndTurn.Align := alRight;
  FEndTurn.Width := 100;
  FEndTurn.Caption := 'End Turn';
  FEndTurn.Enabled := False;
  FEndTurn.OnClick := EndTurnClick;
  FView := TPaintBox.Create(Self);
  FView.Parent := Self;
  FView.Align := alClient;
  FView.OnPaint := PaintView;
  FView.OnMouseDown := MouseDownView;
  FView.OnMouseUp := MouseUpView;
  FView.OnMouseMove := MouseMoveView;
  OnResize := ResizeView;
  OnDeactivate := DeactivateView;
  FInitialWidth := ClientWidth;
  FInitialHeight := ClientHeight;
end;

destructor TGuestWindow.Destroy;
begin
  FFrame.Free;
  inherited Destroy;
end;

function TGuestWindow.ViewRect: TRect;
var
  W, H: Integer;
begin
  W := FView.Width;
  H := FView.Height;
  Result := Rect(0, 0, 0, 0);
  if (FFrame.Width = 0) or (FFrame.Height = 0) then Exit;
  if W * FFrame.Height > H * FFrame.Width then W := H * FFrame.Width div FFrame.Height
  else H := W * FFrame.Height div FFrame.Width;
  Result.Left := (FView.Width - W) div 2;
  Result.Top := (FView.Height - H) div 2;
  Result.Right := Result.Left + W;
  Result.Bottom := Result.Top + H;
end;

function TGuestWindow.MapPoint(var X, Y: Integer; Clamp: Boolean): Boolean;
var
  R: TRect;
begin
  Result := False;
  if (FPeer = nil) or (FPeer.FTurn = 0) then Exit;
  R := ViewRect;
  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then Exit;
  if not Clamp and not PtInRect(R, Point(X, Y)) then Exit;
  X := ClampInt(X - R.Left, R.Right - R.Left - 1) * FFrame.Width div (R.Right - R.Left);
  Y := ClampInt(Y - R.Top, R.Bottom - R.Top - 1) * FFrame.Height div (R.Bottom - R.Top);
  Result := True;
end;

procedure TGuestWindow.PaintView(Sender: TObject);
var
  Bounds: TRect;
  DC: HDC;
  Saved: Integer;
begin
  FView.Canvas.Brush.Color := clBlack;
  FView.Canvas.FillRect(FView.ClientRect);
  if FFrame.Width = 0 then Exit;
  Bounds := ViewRect;
  if (Bounds.Right - Bounds.Left = FFrame.Width) and
     (Bounds.Bottom - Bounds.Top = FFrame.Height) then
    FView.Canvas.Draw(Bounds.Left, Bounds.Top, FFrame)
  else
  begin
    DC := FView.Canvas.Handle;
    Saved := SaveDC(DC);
    SetStretchBltMode(DC, HALFTONE);
    SetBrushOrgEx(DC, 0, 0, nil);
    StretchBlt(DC, Bounds.Left, Bounds.Top, Bounds.Right - Bounds.Left, Bounds.Bottom - Bounds.Top,
      FFrame.Canvas.Handle, 0, 0, FFrame.Width, FFrame.Height, SRCCOPY);
    if Saved <> 0 then RestoreDC(DC, Saved);
  end;
end;

procedure TGuestWindow.ResizeView(Sender: TObject);
begin
  if FView <> nil then FView.Invalidate;
end;

procedure TGuestWindow.MouseDownView(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if not MapPoint(X, Y, False) then Exit;
  FPointer := Point(X, Y);
  case Button of
    mbLeft:
      begin
        FLeftHeld := True;
        if ssDouble in Shift then FPeer.SendAction(LanLeftDouble, X, Y)
        else FPeer.SendAction(LanLeftDown, X, Y);
      end;
    mbRight:
      begin
        FRightHeld := True;
        FPeer.SendAction(LanRightDown, X, Y);
      end;
  end;
end;

procedure TGuestWindow.MouseUpView(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if not MapPoint(X, Y, True) then Exit;
  if (Button = mbLeft) and FLeftHeld then
  begin
    FLeftHeld := False;
    FPeer.SendAction(LanLeftUp, X, Y);
  end;
  if (Button = mbRight) and FRightHeld then
  begin
    FRightHeld := False;
    FPeer.SendAction(LanRightUp, X, Y);
  end;
end;

procedure TGuestWindow.MouseMoveView(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if not MapPoint(X, Y, FLeftHeld or FRightHeld) then Exit;
  FPointer := Point(X, Y);
  FPeer.SendAction(LanMove, X, Y);
end;

procedure TGuestWindow.DeactivateView(Sender: TObject);
begin
  if FPeer = nil then Exit;
  if FLeftHeld then FPeer.SendAction(LanLeftUp, FPointer.X, FPointer.Y);
  if FRightHeld then FPeer.SendAction(LanRightUp, FPointer.X, FPointer.Y);
  FLeftHeld := False;
  FRightHeld := False;
end;

procedure TGuestWindow.EndTurnClick(Sender: TObject);
begin
  DeactivateView(Self);
  FPeer.SendAction(LanEndTurn, 0, 0);
  ShowState('Ending your turn...', False);
end;

procedure TGuestWindow.ShowState(const Status: string; GuestTurn: Boolean);
begin
  FStatus.Caption := '  ' + Status;
  FEndTurn.Enabled := GuestTurn;
  if not GuestTurn then
  begin
    FLeftHeld := False;
    FRightHeld := False;
  end;
end;

procedure TGuestWindow.FitFirstFrame(Width, Height: Integer);
var
  WorkArea: TRect;
  MaxWidth, MaxHeight, BarHeight: Integer;
begin
  if (WindowState <> wsNormal) or (ClientWidth <> FInitialWidth) or
     (ClientHeight <> FInitialHeight) then Exit;
  WorkArea := Rect(0, 0, Screen.Width, Screen.Height);
  SystemParametersInfo(SPI_GETWORKAREA, 0, @WorkArea, 0);
  BarHeight := ClientHeight - FView.Height;
  MaxWidth := WorkArea.Right - WorkArea.Left - (Self.Width - ClientWidth);
  MaxHeight := WorkArea.Bottom - WorkArea.Top - (Self.Height - ClientHeight) - BarHeight;
  if (MaxWidth <= 0) or (MaxHeight <= 0) then Exit;
  if Width > MaxWidth then
  begin
    Height := MulDiv(Height, MaxWidth, Width);
    Width := MaxWidth;
  end;
  if Height > MaxHeight then
  begin
    Width := MulDiv(Width, MaxHeight, Height);
    Height := MaxHeight;
  end;
  ClientWidth := Width;
  ClientHeight := Height + BarHeight;
  Left := WorkArea.Left + (WorkArea.Right - WorkArea.Left - Self.Width) div 2;
  Top := WorkArea.Top + (WorkArea.Bottom - WorkArea.Top - Self.Height) div 2;
end;

procedure TGuestWindow.DrawFrame(Width, Height: Integer; const Pixels: AnsiString);
var
  Y, Pitch: Integer;
begin
  if FFrame.Width = 0 then FitFirstFrame(Width, Height);
  if (FFrame.Width <> Width) or (FFrame.Height <> Height) then
  begin
    FFrame.Width := Width;
    FFrame.Height := Height;
    FFrame.PixelFormat := pf24bit;
  end;
  Pitch := Width * 3;
  for Y := 0 to Height - 1 do
    Move(Pixels[Y * Pitch + 1], FFrame.ScanLine[Y]^, Pitch);
  FView.Invalidate;
end;

constructor TLanPeer.Create(Guest: TGuestWindow);
var
  Info: TWSAData;
begin
  inherited Create;
  FListener := INVALID_SOCKET;
  FSocket := INVALID_SOCKET;
  if WSAStartup($0101, Info) <> 0 then
    raise Exception.Create('Windows networking could not start.');
  FSocketReady := True;
  FGuest := Guest;
  FHosting := Guest = nil;
  if FHosting then FFrame := Graphics.TBitmap.Create;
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
  FFrame.Free;
  FHostWindow.Free;
  inherited Destroy;
end;

procedure TLanPeer.CreateHostWindow;
begin
  FHostWindow := TForm.CreateNew(nil);
  FHostWindow.Caption := Title + ' - Host';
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
  FApprove.Caption := '&Allow Guest';
  FApprove.SetBounds(202, 78, 102, 28);
  FApprove.OnClick := ApproveClick;
  FDecline := TButton.Create(FHostWindow);
  FDecline.Parent := FHostWindow;
  FDecline.Caption := '&Decline';
  FDecline.SetBounds(314, 78, 102, 28);
  FDecline.OnClick := DeclineClick;
end;

procedure TLanPeer.SetStatus(const Status: string);
begin
  if FHosting then
  begin
    FHostStatus.Caption := Status;
    FApprove.Visible := FState = psApproval;
    FDecline.Visible := FState = psApproval;
  end
  else FGuest.ShowState(Status, FTurn <> 0);
end;

procedure TLanPeer.Listen(Capture: TLanCapture; Act: TLanAction);
var
  Addr: TSockAddrIn;
begin
  FListener := NewSocket;
  if FListener = INVALID_SOCKET then
    raise Exception.Create('Could not open the LAN listener.');
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LanPort);
  if (bind(FListener, Addr, SizeOf(Addr)) <> 0) or (WinSock.listen(FListener, 1) <> 0) then
    raise Exception.Create('Could not listen on TCP port ' + IntToStr(LanPort) + '.');
  FCapture := Capture;
  FAct := Act;
  FInvite := 'Listening on TCP ' + IntToStr(LanPort) + '.'#13#10'Guest joins ' + Addresses + '.';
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
  FLastFrame := FOpened;
  FActionWindow := FOpened;
  FActions := 0;
end;

procedure TLanPeer.Dial(IP: string);
var
  Addr: TSockAddrIn;
  S: TSocket;
  Number: LongWord;
begin
  if not ParseIPv4(IP, Number) then
    raise Exception.Create('Use the host''s IPv4 address, for example 192.168.1.10.');
  S := NewSocket;
  if S = INVALID_SOCKET then raise Exception.Create('Could not open the LAN connection.');
  FillChar(Addr, SizeOf(Addr), 0);
  Addr.sin_family := AF_INET;
  Addr.sin_port := htons(LanPort);
  Addr.sin_addr.S_addr := Number;
  FPeerIP := IP;
  OpenSocket(S, psConnecting);
  SetStatus('Connecting to ' + FPeerIP + '...');
  if connect(S, Addr, SizeOf(Addr)) = 0 then
  begin
    FState := psApproval;
    QueueEmpty(MsgHello);
    SetStatus('Waiting for the host to approve.');
  end
  else if WSAGetLastError <> WSAEWOULDBLOCK then
    Drop('Could not reach ' + FPeerIP + '. Check the host address and LAN connection.');
  FTimer.Enabled := FSocket <> INVALID_SOCKET;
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
    Drop('Could not reach ' + FPeerIP + '. Check the host address and LAN connection.')
  else
  begin
    FState := psApproval;
    FOpened := GetTickCount;
    QueueEmpty(MsgHello);
    SetStatus('Waiting for the host to approve.');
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
    Reply.Kind := MsgDeclined;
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
  if FState <> psApproval then Exit;
  FState := psActive;
  FLastRead := GetTickCount;
  QueueEmpty(MsgApproved);
  SetStatus('Guest connected from ' + FPeerIP + '.');
  FHostWindow.Hide;
end;

procedure TLanPeer.DeclineClick(Sender: TObject);
begin
  if FState <> psApproval then Exit;
  FState := psDeclining;
  FOpened := GetTickCount;
  QueueEmpty(MsgDeclined);
  SetStatus(FInvite);
  FHostWindow.Hide;
end;

procedure TLanPeer.Drop(const Reason: string);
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
  FFramePixels := '';
  FFrameWidth := 0;
  FFrameHeight := 0;
  FTurn := 0;
  FPublishedTurn := 0;
  FMovePending := False;
  if FHosting then
  begin
    SetStatus(Reason + #13#10 + FInvite);
    if WasActive then FHostWindow.Show;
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
  else if (Sent = 0) or (WSAGetLastError <> WSAEWOULDBLOCK) then Drop('Connection lost.');
end;

function TLanPeer.PacketIsAllowed: Boolean;
begin
  Result := False;
  if FPacket.Magic <> WireMagic then Exit;
  case FPacket.Kind of
    MsgHello: Result := FHosting and (FState = psHello) and (FPacket.Bytes = 0);
    MsgApproved, MsgDeclined:
      Result := not FHosting and (FState = psApproval) and (FPacket.Bytes = 0);
    MsgPing: Result := (FState = psActive) and (FPacket.Bytes = 0);
    MsgFrame:
      Result := not FHosting and (FState = psActive) and
        (FPacket.Bytes >= SizeOf(TFrameInfo)) and (FPacket.Bytes <= SizeOf(TFrameInfo) + MaxFrameBytes);
    MsgAction:
      Result := FHosting and (FState = psActive) and (FPacket.Bytes = SizeOf(TAction));
  end;
end;

function TLanPeer.DeliverPacket: Boolean;
var
  Action: TAction;
  Now: DWORD;
begin
  Result := True;
  case FPacket.Kind of
    MsgHello:
      begin
        FState := psApproval;
        FOpened := GetTickCount;
        SetStatus('Allow the Holiday Island guest at ' + FPeerIP + ' to join?'#13#10 + FInvite);
        FHostWindow.Show;
        FHostWindow.BringToFront;
      end;
    MsgApproved:
      begin
        FState := psActive;
        SetStatus('Connected. Waiting for the game view...');
      end;
    MsgDeclined: Drop('Host declined the connection or already has a guest.');
    MsgFrame: Result := ReceiveFrame;
    MsgAction:
      begin
        Move(FBody[1], Action, SizeOf(Action));
        if (Action.Kind < LanLeftDown) or (Action.Kind > LanLeftDouble) or
           (Action.Turn <= 0) or (Action.X < 0) or (Action.Y < 0) or
           (Action.X >= LanMaxFrameWidth) or (Action.Y >= LanMaxFrameHeight) or
           ((Action.Kind = LanEndTurn) and ((Action.X <> 0) or (Action.Y <> 0))) then
        begin
          Result := False;
          Exit;
        end;
        Now := GetTickCount;
        if Now - FActionWindow >= 1000 then
        begin
          FActionWindow := Now;
          FActions := 0;
        end;
        Inc(FActions);
        if FActions > 200 then
        begin
          Result := False;
          Exit;
        end;
        if (Action.Turn <> FTurn) or
           (Action.X >= FFrameWidth) or (Action.Y >= FFrameHeight) then Exit;
        if Action.Kind = LanEndTurn then FTurn := 0;
        FAct(Action.Kind, Action.X, Action.Y);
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
      if (Received = 0) or (WSAGetLastError <> WSAEWOULDBLOCK) then Drop('Connection closed.');
      Exit;
    end;
    Inc(FReadAt, Received);
    Dec(Budget, Received);
    if FReadAt = SizeOf(TPacket) then
    begin
      if not PacketIsAllowed then
      begin
        Drop('Invalid LAN message or incompatible version.');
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
        Drop('Invalid LAN message.');
        Exit;
      end;
      FReadAt := 0;
      FBody := '';
    end;
  end;
end;

procedure TLanPeer.PublishFrame;
var
  GuestTurn: Boolean;
  Info: TFrameInfo;
  Span: TSpan;
  Pixels, Body: AnsiString;
  Y, Pitch, Offset, Bytes, By, BodyAt: Integer;
begin
  GuestTurn := False;
  FCapture(FFrame, GuestTurn);
  if FStopping then Exit;
  if not ValidFrame(FFrame.Width, FFrame.Height) then
  begin
    FTurn := 0;
    Exit;
  end;
  Info.Width := FFrame.Width;
  Info.Height := FFrame.Height;
  Info.Encoding := FrameFull;
  if (Info.Width = FFrameWidth) and (Info.Height = FFrameHeight) then Info.Encoding := FrameDelta;
  Info.Turn := FTurn;
  if not GuestTurn then Info.Turn := 0
  else if (FTurn = 0) or (Info.Encoding = FrameFull) then
  begin
    if FTurnSerial = High(Integer) then FTurnSerial := 0;
    Inc(FTurnSerial);
    Info.Turn := FTurnSerial;
  end;
  FFrame.PixelFormat := pf24bit;
  Pitch := Info.Width * 3;
  SetLength(Pixels, Pitch * Info.Height);
  for Y := 0 to Info.Height - 1 do
    Move(FFrame.ScanLine[Y]^, Pixels[Y * Pitch + 1], Pitch);
  Bytes := Length(Pixels);
  if (Info.Encoding = FrameDelta) and (Info.Turn = FPublishedTurn) and
     CompareMem(@Pixels[1], @FFramePixels[1], Bytes) then Exit;
  SetLength(Body, SizeOf(Info) + Bytes);
  BodyAt := SizeOf(Info);
  Offset := 0;
  while (Info.Encoding = FrameDelta) and (Offset < Bytes) do
  begin
    By := MinInt(Bytes - Offset, DeltaBlock);
    if CompareMem(@Pixels[Offset + 1], @FFramePixels[Offset + 1], By) then
      Inc(Offset, By)
    else
    begin
      Span.Offset := Offset;
      repeat
        Inc(Offset, By);
        if Offset = Bytes then Break;
        By := MinInt(Bytes - Offset, DeltaBlock);
      until CompareMem(@Pixels[Offset + 1], @FFramePixels[Offset + 1], By);
      Span.Bytes := Offset - Span.Offset;
      if BodyAt + SizeOf(Span) + Span.Bytes >= Length(Body) then
        Info.Encoding := FrameFull
      else
      begin
        Move(Span, Body[BodyAt + 1], SizeOf(Span));
        Inc(BodyAt, SizeOf(Span));
        Move(Pixels[Span.Offset + 1], Body[BodyAt + 1], Span.Bytes);
        Inc(BodyAt, Span.Bytes);
      end;
    end;
  end;
  if Info.Encoding = FrameFull then
  begin
    Move(Pixels[1], Body[SizeOf(Info) + 1], Bytes);
    BodyAt := Length(Body);
  end;
  Move(Info, Body[1], SizeOf(Info));
  Queue(MsgFrame, Body[1], BodyAt);
  FFramePixels := Pixels;
  FFrameWidth := Info.Width;
  FFrameHeight := Info.Height;
  FTurn := Info.Turn;
  FPublishedTurn := Info.Turn;
end;

function TLanPeer.ReceiveFrame: Boolean;
var
  Info: TFrameInfo;
  Span: TSpan;
  At, Pixels, PreviousEnd: Integer;
begin
  Result := False;
  Move(FBody[1], Info, SizeOf(Info));
  if not ValidFrame(Info.Width, Info.Height) or (Info.Turn < 0) then Exit;
  Pixels := Info.Width * Info.Height * 3;
  At := SizeOf(Info);
  case Info.Encoding of
    FrameFull:
      begin
        if Length(FBody) <> At + Pixels then Exit;
        SetLength(FFramePixels, Pixels);
        Move(FBody[At + 1], FFramePixels[1], Pixels);
      end;
    FrameDelta:
      begin
        if (Info.Width <> FFrameWidth) or (Info.Height <> FFrameHeight) then Exit;
        if Length(FBody) - At >= Pixels then Exit;
        PreviousEnd := 0;
        while At < Length(FBody) do
        begin
          if Length(FBody) - At < SizeOf(Span) then Exit;
          Move(FBody[At + 1], Span, SizeOf(Span));
          Inc(At, SizeOf(Span));
          if (Span.Bytes <= 0) or (Span.Offset < PreviousEnd) or (Span.Offset >= Pixels) or
             (Span.Bytes > Pixels - Span.Offset) or (Span.Bytes > Length(FBody) - At) then Exit;
          if (Span.Offset mod DeltaBlock <> 0) or
             ((Span.Offset + Span.Bytes < Pixels) and (Span.Bytes mod DeltaBlock <> 0)) then Exit;
          Move(FBody[At + 1], FFramePixels[Span.Offset + 1], Span.Bytes);
          Inc(At, Span.Bytes);
          PreviousEnd := Span.Offset + Span.Bytes;
        end;
      end;
  else
    Exit;
  end;
  FFrameWidth := Info.Width;
  FFrameHeight := Info.Height;
  if Info.Turn <> FTurn then FMovePending := False;
  FTurn := Info.Turn;
  if FTurn <> 0 then SetStatus('Company 2 - your turn.')
  else SetStatus('Company 1 - host''s turn.');
  if Length(FBody) <> SizeOf(Info) then FGuest.DrawFrame(Info.Width, Info.Height, FFramePixels);
  Result := True;
end;

procedure TLanPeer.SendAction(Kind, X, Y: Integer);
var
  Action: TAction;
begin
  if (FState <> psActive) or (FTurn = 0) then Exit;
  Action.Turn := FTurn;
  Action.Kind := Kind;
  Action.X := X;
  Action.Y := Y;
  if Kind = LanMove then
  begin
    FMove := Action;
    FMovePending := True;
    Exit;
  end;
  if Length(FSend) > CommandQueueLimit then
  begin
    Drop('Connection stalled while sending input.');
    Exit;
  end;
  if FMovePending then
  begin
    Queue(MsgAction, FMove, SizeOf(FMove));
    FMovePending := False;
  end;
  Queue(MsgAction, Action, SizeOf(Action));
  if Kind = LanEndTurn then FTurn := 0;
end;

procedure TLanPeer.Tick(Sender: TObject);
var
  Now: DWORD;
begin
  if FInTick then Exit;
  FInTick := True;
  try
    if FHosting then AcceptGuest;
    if FState = psConnecting then CheckConnect;
    if (FState = psIdle) or (FState = psConnecting) then Exit;
    Now := GetTickCount;
    case FState of
      psHello:
        if Now - FOpened >= ConnectTimeout then Drop('Guest did not start the LAN handshake.');
      psApproval:
        if Now - FOpened >= ApprovalTimeout then Drop('Guest approval timed out.');
      psActive:
        if (Now - FLastRead >= PeerTimeout) or
           ((Length(FSend) <> 0) and (Now - FLastWrite >= PeerTimeout)) then
          Drop('Connection timed out.');
    end;
    if (FState <> psIdle) and (FState <> psDeclining) then ReadPackets;
    if not FStopping and (FState = psActive) then
    begin
      if not FHosting and FMovePending and (Length(FSend) <= CommandQueueLimit) then
      begin
        Queue(MsgAction, FMove, SizeOf(FMove));
        FMovePending := False;
      end;
      if FHosting and (Length(FSend) = 0) and (GetTickCount - FLastFrame >= FrameInterval) then
      begin
        FLastFrame := GetTickCount;
        PublishFrame;
      end;
      if not FStopping and (Length(FSend) = 0) and (GetTickCount - FLastWrite >= PingInterval) then
        QueueEmpty(MsgPing);
    end;
    if not FStopping and (FSocket <> INVALID_SOCKET) then Flush;
    if (FState = psDeclining) and ((Length(FSend) = 0) or (Now - FOpened >= ConnectTimeout)) then
      Drop('Guest declined.');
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

procedure StartHost(Capture: TLanCapture; Act: TLanAction);
begin
  if Host <> nil then Exit;
  try
    Host := TLanPeer.Create(nil);
    Host.Listen(Capture, Act);
  except
    on E: Exception do
    begin
      StopHost;
      Application.MessageBox(PChar(AnsiString(E.Message)), Title, MB_OK or MB_ICONERROR);
    end;
  end;
end;

procedure StopHost;
var
  Peer: TLanPeer;
begin
  Peer := Host;
  Host := nil;
  if Peer <> nil then Peer.Stop;
end;

function Connected: Boolean;
begin
  Result := (Host <> nil) and (Host.FState = psActive);
end;

procedure InvalidateGuestTurn;
begin
  if Host <> nil then Host.FTurn := 0;
end;

procedure RunGuest(IP: string);
var
  Window: TGuestWindow;
  Peer: TLanPeer;
begin
  Application.CreateForm(TGuestWindow, Window);
  Peer := nil;
  try
    try
      Peer := TLanPeer.Create(Window);
      Window.FPeer := Peer;
      Peer.Dial(IP);
    except
      on E: Exception do Window.ShowState(E.Message, False);
    end;
    Application.Run;
  finally
    Window.FPeer := nil;
    Peer.Free;
    Window.Free;
  end;
end;

initialization
finalization
  StopHost;
end.
