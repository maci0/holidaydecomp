unit FLAT;
{ The launcher's look: colors, letters, the boarding pass and what can be clicked on it.

  Positions are in units: the window has 1200 x 648 of them, each Zoom pixels wide. }

interface

uses Windows, Messages, Classes, Graphics, Controls, Forms, StdCtrls, PAINT;

const
  ikInk = $05202B;
  ikDeep = $0B3A4C;
  ikLagoon = $12B5B0;
  ikLagoonDeep = $0A6E74;
  ikSun = $FFBF3C;
  ikCoral = $FF6B4A;
  ikCoralDeep = $B8351A;
  ikSand = $FFF1D2;
  ikSandDeep = $F3E4C2; { disabled paper }
  ikFoam = $FFFFFF;
  ikSoft = $3D5662; { muted labels and placeholders, shared --muted }
  ikLine = $9B8F74; { muted border for disabled controls }

  { Top navigation bar and the boarding pass. Its stub hangs below the perforation. }
  HeaderHigh = 60;
  PassLeft = 40;
  PassTop = 82;
  PassStripe = 26; { lagoon travel-line header band along the top of the boarding pass }
  Perforation = 480;
  PassBottom = 612;
  NarrowPass = 468;
  WidePass = 760;
  Padding = 28;
  FieldHigh = 38;

  WM_SHOW_ = WM_USER + 10;
  WM_MOUSELEAVE = $02A3;

function InkToColorRef(Ink: TInk): TColorRef;

type
  TStyle = (tsTitle, tsValue, tsTab, tsButton, tsSection, tsText, tsStrong, tsSmall);
  TPoster = class;
  { A part of the poster that takes clicks and keys. It is no window: with Wine, showing and hiding windows took longer
    than drawing the page. }
  TItem = class(TComponent)
  private
    FPoster: TPoster;
    FBounds: TRect; { in pixels }
    FVisible, FEnabled, FHover: Boolean;
    FCaption: string;
    FOnClick: TNotifyEvent;
    procedure SetVisible(Value: Boolean);
    procedure SetEnabled(Value: Boolean);
    procedure SetCaption(const Value: string);
  protected
    procedure Draw; virtual; abstract; { on Desk, which has the stage at its place }
    procedure Stale; { it looks different now }
    procedure Press(X, Y: Integer); virtual; { the left button goes down on it }
    procedure Slide(X, Y: Integer); virtual; { the mouse moves on it, or anywhere while the button is down }
    procedure Release(X, Y: Integer); virtual;
    procedure Leave; virtual; { the mouse is no longer on it }
    procedure Scroll(Rows: Integer); virtual;
    function UseKey(Key: Word): Boolean; virtual; { False if it has no use for it }
    procedure Click; virtual;
    function HitTest(X, Y: Integer): Boolean; virtual;
    procedure SetBounds(Left, Top, Right, Bottom: Integer);
  public
    X, Y, W, H: Double; { in units }
    constructor Create(AOwner: TComponent); override; { AOwner is the TPoster }
    { Moves it when these or Zoom have changed. }
    procedure Place(AX, AY, AW: Double; AH: Double = FieldHigh); virtual;
    function CanFocus: Boolean;
    function Focused: Boolean;
    procedure SetFocus;
    property Visible: Boolean read FVisible write SetVisible;
    property Enabled: Boolean read FEnabled write SetEnabled;
    property Caption: string read FCaption write SetCaption;
    property Hover: Boolean read FHover;
    property OnClick: TNotifyEvent read FOnClick write FOnClick;
  end;
  TFlatKind = (fkTab, fkLang, fkStub, fkPlain, fkQuiet, fkChoice, fkCheck, fkDrop, fkPick);
  TSegment = (sgSingle, sgLeft, sgMiddle, sgRight);
  TFlat = class(TItem)
  private
    FDown, FChecked: Boolean;
    FDetail, FCode: string;
    FPercent: Integer;
    procedure SetChecked(Value: Boolean);
    procedure SetDetail(const Value: string);
    procedure SetCode(const Value: string);
    procedure SetPercent(Value: Integer);
    procedure DrawStub;
  protected
    procedure Draw; override;
    procedure Press(X, Y: Integer); override;
    procedure Release(X, Y: Integer); override;
    function UseKey(Key: Word): Boolean; override;
    function HitTest(X, Y: Integer): Boolean; override;
  public
    Kind: TFlatKind;
    Segment: TSegment;
    constructor Create(AOwner: TComponent); override;
    procedure Place(AX, AY, AW: Double; AH: Double = FieldHigh); override;
    property Checked: Boolean read FChecked write SetChecked;
    property Detail: string read FDetail write SetDetail; { a second, smaller text }
    property Code: string read FCode write SetCode; { in the bars on a stub }
    property Percent: Integer read FPercent write SetPercent; { done of a stub's work, or -1 }
  end;
  TRollKind = (rkMenu, rkRows, rkTalk);
  { A list: a menu below a button, the lobbies on the network, or the chat, whose lines it wraps. }
  TRoll = class(TItem)
  private
    FItems: TStringList; { a second column follows a tab }
    FLines: TStringList; { of a chat }
    FTop, FSelected, FVersion: Integer; { FTop is the first row shown }
    FWrapZoom, FDragOffset: Double;
    FDragging: Boolean;
    FOnPick: TNotifyEvent;
    procedure Change(Top, Selected: Integer);
    function Count: Integer;
    function Rows: Integer;
    function RowAt(X, Y: Integer): Integer;
    procedure ThumbMetrics(out Top_, High_: Double);
    procedure Wrap(const Text: string);
    procedure Drag(Y: Integer);
  protected
    procedure Draw; override;
    procedure Press(X, Y: Integer); override;
    procedure Slide(X, Y: Integer); override;
    procedure Release(X, Y: Integer); override;
    procedure Leave; override;
    procedure Scroll(Rows: Integer); override;
    function UseKey(Key: Word): Boolean; override;
    function HitTest(X, Y: Integer): Boolean; override;
  public
    Kind: TRollKind;
    RowHigh: Double;
    Checked: Integer; { the current choice of a menu }
    Action: string; { what a click on a row does }
    Cue: string; { shown while there are no rows }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Place(AX, AY, AW: Double; AH: Double = FieldHigh); override;
    { Keeps the selected row if its text is still there. }
    procedure SetItems(List: TStrings);
    procedure Add(const Text: string);
    procedure Clear;
    procedure Choose(Row: Integer);
    property Items: TStringList read FItems;
    property Top: Integer read FTop;
    property Selected: Integer read FSelected;
    property Version: Integer read FVersion;
    { Sender is nil when a menu is left without a choice. }
    property OnPick: TNotifyEvent read FOnPick write FOnPick;
  end;
  { A line of text. The one with the focus is edited in the window's only native control; a path shows its last folder
    otherwise. }
  TField = class(TItem)
  private
    FText: string;
    FOnChange, FOnEnter: TNotifyEvent;
    procedure SetText(const Value: string);
  protected
    procedure Draw; override;
    function UseKey(Key: Word): Boolean; override;
  public
    MaxLength: Integer;
    Path: Boolean;
    Whole: Boolean; { a click selects all of it }
    Cue: string; { an example for an empty field }
    procedure Place(AX, AY, AW: Double; AH: Double = FieldHigh); override;
    property Text: string read FText write SetText; { does not call OnChange }
    property OnChange: TNotifyEvent read FOnChange write FOnChange; { by the player }
    property OnEnter: TNotifyEvent read FOnEnter write FOnEnter;
  end;
  TEditor = class(TEdit)
  private
    FLoading: Boolean;
  protected
    procedure Change; override;
    procedure Click; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;
  public
    Field: TField;
  end;
  { The window. It draws itself: Compose brings the page to Stage, the items go on Desk above a copy of it, and only
    what then differs from the window is shown, once for each message. }
  TPoster = class(TForm)
  private
    FItems: TList; { in the order of the Tab key }
    FFocus, FHeld, FOver: TItem;
    FEditor: TEditor;
    FDC: HDC; { persistent window DC via CS_OWNDC }
    FAreas: array[0..31] of TRect; { what to draw again }
    FChanges: array[0..32] of TRect; { what to blit (FastArea + up to 32 dirty rects) }
    FAreaCount, FChangeCount, FPasses: Integer;
    FPageStale, FNeedCapture: Boolean; { Compose has something new; capture after blit }
    FAsked: Boolean; { WM_SHOW_ is on its way }
    FInputDepth: Integer; { input handler calls Present directly when > 0 }
    FPainted: Boolean;
    FMouse: TPoint;
    FInside, FTracking, FReleasing: Boolean; { the mouse is in the window, and Windows tells when it leaves }
    FWheelRemainder: Integer;
    FWheelTarget: TItem;
    procedure Mark(const Area: TRect);
    procedure AskToShow;
    procedure Render;
    procedure Track;
    procedure CancelCapture;
    procedure StopEditing;
    procedure PositionEditor(Field: TField);
    procedure Edit(Field: TField);
    procedure Step(Forward_: Boolean);
    function GetFocus: TItem;
    procedure SetFocus_(Item: TItem);
    procedure WMPaint(var Msg: TWMPaint); message WM_PAINT;
    procedure WMEraseBkgnd(var Msg: TMessage); message WM_ERASEBKGND;
    procedure WMMouseLeave(var Msg: TMessage); message WM_MOUSELEAVE;
    procedure WMActivate(var Msg: TWMActivate); message WM_ACTIVATE;
    procedure WMCancelMode(var Msg: TMessage); message WM_CANCELMODE;
    procedure WMLButtonUp(var Msg: TWMLButtonUp); message WM_LBUTTONUP;
    procedure WMCaptureChanged(var Msg: TMessage); message WM_CAPTURECHANGED;
    procedure WMNcButtonDown(var Msg: TMessage); message WM_NCLBUTTONDOWN;
    procedure WMNcRButtonDown(var Msg: TMessage); message WM_NCRBUTTONDOWN;
    procedure WMContextMenu(var Msg: TWMContextMenu); message WM_CONTEXTMENU;
    procedure WMSysCommand(var Msg: TWMSysCommand); message WM_SYSCOMMAND;
    procedure WMShow(var Msg: TMessage); message WM_SHOW_;
    procedure CMDialogKey(var Msg: TCMDialogKey); message CM_DIALOGKEY;
  protected
    PageArea: TRect; { the part that Compose draws, in pixels }
    Opened: TRoll; { the menu that is open, or nil }
    Opener: TItem; { its button }
    function BeginModal: Integer;
    procedure EndModal(Saved: Integer);
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
    procedure Compose; virtual; abstract;
    function TryFastPage(var FastArea: TRect): Boolean; virtual;
    procedure AfterPageRender(const Area: TRect); virtual;
    procedure EnsureStage(const Area: TRect); virtual;
    procedure CaptureAreaClean(Target: TSheet; const Area: TRect);
    { The page is out of date. It is drawn at the end of the message. }
    procedure Redraw;
    { Shows what has changed. }
    procedure Present;
    { Takes the sheets for a new size. }
    procedure Resized(Width, Height: Integer);
    { Item comes before Next for the Tab key. }
    procedure Reorder(Item, Next: TItem);
    procedure LeaveMenu;
    function UseKey(Key: Word): Boolean; virtual;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    property Focus: TItem read GetFocus write SetFocus_;
    property OverItem: TItem read FOver;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    destructor Destroy; override;
    { The visible item at a pixel, or nil. }
    function ItemAt(X, Y: Integer): TItem;
    property Passes: Integer read FPasses; { how often the window has been drawn }
  end;
  { Prepares the picture while the window is being created: it is the longest work of the start. }
  TPainter = class(TThread)
  private
    FWidth, FHeight: Integer;
  protected
    procedure Execute; override;
  public
    Scene: TSheet; { with the title }
    Boards: array[Boolean] of TSheet; { with an empty pass, narrow or wide }
    Error: string;
    constructor Create(Width, Height: Integer);
    { Waits and hands the three over. Raises Exception. }
    procedure Finish;
  end;

var
  Zoom: Double = 1;
  Stage, Desk: TSheet; { the page, and the page with its items }
  { The focus is shown once the keyboard is used. }
  Keyboard: Boolean;

function Px(Units: Double): Integer;
{ Registers the font of the text fields and returns its name, or '' if the system refuses it. }
function LoadFont: string;
function TextHeight(Style: TStyle): Integer; { in pixels, for a text field }
function TextWide(Style: TStyle; const Text: string): Double;
{ Text that does not fit gets dots at its end, or in the middle of a path. }
function Fitting(Style: TStyle; const Text: string; W: Double; Path: Boolean = False): string;
{ One line, W wide if W > 0. Y is its top. }
procedure PrintLine(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y: Double; const Text: string; W: Double = 0;
  Path: Boolean = False);
{ Wraps the text and returns the height it took, at most Lines lines. }
function PrintBox(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y, W: Double; const Text: string;
  Lines: Integer = 99): Double;
{ The largest title that fits. }
procedure PrintTitle(Sheet: TSheet; Ink: TInk; X, Y, W: Double; const Text: string);
procedure PrintBlock(Sheet: TSheet; Ink: TInk; X, Y, W, H, Radius: Double);
procedure Framed(Sheet: TSheet; X, Y, W, H, Radius: Double; Fill, Edge: TInk; Thick: Integer);
procedure FramedSegment(Sheet: TSheet; X, Y, W, H, Radius: Double; Fill, Edge: TInk; Thick: Integer; Segment: TSegment);
function Thin: Integer;
{ The pass without its stub, and the shadow of both. }
procedure PrintPass(Sheet: TSheet; W: Double; Torn: Boolean);
{ A tilted circular rubber resort stamp on the boarding pass. }
procedure PrintStamp(Sheet: TSheet; CX, CY, Radius: Double; Ink: TInk; const TopText, MidText, BotText: string);
{ Drop and Angle move the stub away from its pass. Percent fills it, or is -1. }
procedure PrintStub(Sheet: TSheet; W, Drop, Angle: Double; Fill, Ink: TInk; const Text, Detail, Code: string;
  Percent: Integer; Ring: Boolean);
{ An SVG path from the resources, scaled so that its width of Units becomes W. }
procedure PrintPath(Sheet: TSheet; const Resource: string; X, Y, W: Double);
{ Clears cached stubs and stamps after Zoom or background boards change. }
procedure ClearFlatCaches;

implementation

uses SysUtils, JPEG;

const
  LineHeights: array[TStyle] of Double = (50, 28, 26, 22, 20, 22, 22, 18);
  Sizes: array[TStyle] of Double = (50, 24, 21, 18.5, 17, 15.5, 15.5, 13.57);
  Notch = 12;
  Bite = 3;    { radius of a hole of the perforation }
  Pitch = 11.4; { between two holes }
  Lift = 5; { of a stub under the mouse }
  ShadowX = 5;
  ShadowDrop = 6;

type
  TFaces = (fcPoster, fcLabel, fcText, fcStrong);
  TCornerKind = (ckSolid4, ckThin4, ckThick4, ckSolid2, ckThin2, ckSolid25);
  TCornerStamp = record
    Band, Border: Integer;
    Outer, Inner: array of Byte;
  end;
  TStubCacheEntry = record
    Used: Boolean;
    PassW, Drop: Double;
    Fill, Ink: TInk;
    Text, Detail, Code: string;
    Percent: Integer;
    Ring: Boolean;
    Bitmap: TSheet;
  end;
  TStubShellEntry = record
    Used: Boolean;
    PassW, Drop: Double;
    Fill: TInk;
    Bitmap: TSheet;
  end;

var
  Faces: array[TFaces] of TFace;
  Pen: TShape;
  StampZoom: Double = 0;
  Corners: array[TCornerKind] of TCornerStamp;
  TickMask, DropMask, RadioOuterMask, RadioInnerMask, RadioDotMask, MenuDotMask: TMask;
  StubCache: array[0..23] of TStubCacheEntry;
  StubNext: Integer;
  StubShells: array[0..7] of TStubShellEntry;
  StubShellNext: Integer;
  OtherFontCache: array[0..7] of record
    Size: Integer;
    Bold: Boolean;
    Handle: HFONT;
  end;
  OtherFontNext: Integer;

procedure ClearOtherFonts;
var
  I: Integer;
begin
  for I := Low(OtherFontCache) to High(OtherFontCache) do
    if OtherFontCache[I].Handle <> 0 then
    begin
      DeleteObject(OtherFontCache[I].Handle);
      OtherFontCache[I].Handle := 0;
      OtherFontCache[I].Size := 0;
    end;
  OtherFontNext := 0;
end;

procedure ClearFlatCaches;
var
  I: Integer;
begin
  if StampZoom <> Zoom then StampZoom := 0;
  for I := Low(StubCache) to High(StubCache) do
  begin
    StubCache[I].Used := False;
    FreeAndNil(StubCache[I].Bitmap);
  end;
  StubNext := 0;
  for I := Low(StubShells) to High(StubShells) do
  begin
    StubShells[I].Used := False;
    FreeAndNil(StubShells[I].Bitmap);
  end;
  StubShellNext := 0;
end;

function InkToColorRef(Ink: TInk): TColorRef;
begin
  Result := (Ink and $FF) shl 16 or (Ink and $FF00) or (Ink shr 16);
end;

function MixPixel(Under, Ink: TInk; Level: LongWord): TInk;
const
  RedBlueMask = $FF00FF;
  GreenMask = $FF00;
begin
  Inc(Level, Level shr 7);
  Result := (((Ink and RedBlueMask - Under and RedBlueMask) * Level) shr 8 + Under and RedBlueMask) and RedBlueMask or
    (((Ink and GreenMask - Under and GreenMask) * Level) shr 8 + Under and GreenMask) and GreenMask;
end;

procedure BuildCorner(var Stamp_: TCornerStamp; Radius: Double; Border: Integer);
var
  Rad: Double;
  Band, Size, X, Y: Integer;
  Scratch: TSheet;
begin
  Rad := Radius * Zoom;
  Band := Trunc(Rad) + 2;
  if Band < Border + 1 then Band := Border + 1;
  Stamp_.Band := Band;
  Stamp_.Border := Border;
  SetLength(Stamp_.Outer, Band * Band);
  if Border > 0 then SetLength(Stamp_.Inner, Band * Band) else Stamp_.Inner := nil;
  Size := Band * 4;
  Scratch := TSheet.CreateRaw(Band, Band);
  try
    Scratch.Fill(Rect(0, 0, Band, Band), 0);
    Pen.Clear;
    Pen.Turn := NoTurn;
    Pen.Box(0, 0, Size, Size, Rad);
    Pen.Draw(Scratch, ikFoam);
    for Y := 0 to Band - 1 do
      for X := 0 to Band - 1 do Stamp_.Outer[Y * Band + X] := Scratch.Inks^[Y * Band + X] and $FF;
    if Border > 0 then
    begin
      Scratch.Fill(Rect(0, 0, Band, Band), 0);
      Pen.Clear;
      Pen.Turn := NoTurn;
      if Rad - Border > 0 then Pen.Box(Border, Border, Size - 2 * Border, Size - 2 * Border, Rad - Border)
      else Pen.Box(Border, Border, Size - 2 * Border, Size - 2 * Border, 0);
      Pen.Draw(Scratch, ikFoam);
      for Y := 0 to Band - 1 do
        for X := 0 to Band - 1 do Stamp_.Inner[Y * Band + X] := Scratch.Inks^[Y * Band + X] and $FF;
    end;
  finally
    Scratch.Free;
  end;
end;

procedure BuildIcon(var Mask: TMask; Left_, Top_, W, H: Integer);
var
  Scratch: TSheet;
  X, Y: Integer;
begin
  Mask.Left := Left_;
  Mask.Top := Top_;
  Mask.Width := W;
  Mask.Height := H;
  SetLength(Mask.Levels, W * H);
  Scratch := TSheet.CreateRaw(W, H);
  try
    Scratch.Fill(Rect(0, 0, W, H), 0);
    Pen.Draw(Scratch, ikFoam);
    for Y := 0 to H - 1 do
      for X := 0 to W - 1 do Mask.Levels[Y * W + X] := Scratch.Inks^[Y * W + X] and $FF;
  finally
    Scratch.Free;
  end;
end;

procedure EnsureStamps;
var
  R, S: Integer;
begin
  if StampZoom = Zoom then Exit;
  StampZoom := Zoom;
  BuildCorner(Corners[ckSolid4], 4, 0);
  BuildCorner(Corners[ckThin4], 4, Thin);
  BuildCorner(Corners[ckThick4], 4, Round(3.0 * Zoom) + Ord(Round(3.0 * Zoom) < 3) * (3 - Round(3.0 * Zoom)));
  BuildCorner(Corners[ckSolid2], 2, 0);
  BuildCorner(Corners[ckThin2], 2, Thin);
  BuildCorner(Corners[ckSolid25], 2.5, 0);
  { Checkbox tick around (0, 0). }
  R := Trunc(3 * Zoom) + 3;
  Pen.Clear;
  Pen.Turn := NoTurn;
  Pen.Stroke(R, Trunc(6 * Zoom) + 3, R + Zoom * 3.5, Trunc(6 * Zoom) + 3 + Zoom * 3.5, Zoom * 2.4);
  Pen.Stroke(R + Zoom * 3.5, Trunc(6 * Zoom) + 3 + Zoom * 3.5, R + Zoom * 10, Trunc(6 * Zoom) + 3 - Zoom * 4,
    Zoom * 2.4);
  BuildIcon(TickMask, -R, -(Trunc(6 * Zoom) + 3), Trunc(10 * Zoom) + 2 * R + 2, Trunc(10 * Zoom) + R + 6);
  { Dropdown chevron centered at (0, 0). }
  R := Trunc(8 * Zoom) + 4;
  S := Trunc(6 * Zoom) + 4;
  Pen.Clear;
  Pen.Turn := NoTurn;
  Pen.Stroke(R - Zoom * 5.5, S - Zoom * 2.5, R, S + Zoom * 3, Zoom * 2.4);
  Pen.Stroke(R, S + Zoom * 3, R + Zoom * 5.5, S - Zoom * 2.5, Zoom * 2.4);
  BuildIcon(DropMask, -R, -S, 2 * R + 1, 2 * S + 1);
  { Radio circles centered at (0, 0). }
  R := Trunc(10 * Zoom) + 3;
  Pen.Clear;
  Pen.Turn := NoTurn;
  Pen.Circle(R, R, Zoom * 10);
  BuildIcon(RadioOuterMask, -R, -R, 2 * R + 1, 2 * R + 1);
  Pen.Clear;
  Pen.Turn := NoTurn;
  Pen.Circle(R, R, Zoom * 10 - Thin);
  BuildIcon(RadioInnerMask, -R, -R, 2 * R + 1, 2 * R + 1);
  R := Trunc(5.5 * Zoom) + 3;
  Pen.Clear;
  Pen.Turn := NoTurn;
  Pen.Circle(R, R, Zoom * 5.5);
  BuildIcon(RadioDotMask, -R, -R, 2 * R + 1, 2 * R + 1);
  { Menu checked dot centered at (0, 0). }
  R := Trunc(4 * Zoom) + 3;
  Pen.Clear;
  Pen.Turn := NoTurn;
  Pen.Circle(R, R, Zoom * 4);
  BuildIcon(MenuDotMask, -R, -R, 2 * R + 1, 2 * R + 1);
end;

procedure StampCornerSolid(Sheet: TSheet; const Corner: TCornerStamp; X0, Y0: Integer; FlipX, FlipY: Boolean;
  Ink: TInk);
var
  Band, X, Y, SX, SY, L, T, R, B: Integer;
  Level: LongWord;
  Dot: ^TInk;
begin
  Band := Corner.Band;
  L := X0;
  if L < Sheet.Clip.Left then L := Sheet.Clip.Left;
  T := Y0;
  if T < Sheet.Clip.Top then T := Sheet.Clip.Top;
  R := X0 + Band;
  if R > Sheet.Clip.Right then R := Sheet.Clip.Right;
  B := Y0 + Band;
  if B > Sheet.Clip.Bottom then B := Sheet.Clip.Bottom;
  if (L >= R) or (T >= B) then Exit;
  for Y := T to B - 1 do
  begin
    if FlipY then SY := Band - 1 - (Y - Y0) else SY := Y - Y0;
    Dot := @Sheet.Inks^[Y * Sheet.Width + L];
    for X := L to R - 1 do
    begin
      if FlipX then SX := Band - 1 - (X - X0) else SX := X - X0;
      Level := Corner.Outer[SY * Band + SX];
      if Level = 255 then Dot^ := Ink
      else if Level > 0 then Dot^ := MixPixel(Dot^, Ink, Level);
      Inc(Dot);
    end;
  end;
end;

procedure StampCornerFramed(Sheet: TSheet; const Corner: TCornerStamp; X0, Y0: Integer; FlipX, FlipY: Boolean;
  Fill, Edge: TInk);
var
  Band, X, Y, SX, SY, Idx, L, T, R, B: Integer;
  AE, AF: LongWord;
  C: TInk;
  Dot: ^TInk;
begin
  Band := Corner.Band;
  L := X0;
  if L < Sheet.Clip.Left then L := Sheet.Clip.Left;
  T := Y0;
  if T < Sheet.Clip.Top then T := Sheet.Clip.Top;
  R := X0 + Band;
  if R > Sheet.Clip.Right then R := Sheet.Clip.Right;
  B := Y0 + Band;
  if B > Sheet.Clip.Bottom then B := Sheet.Clip.Bottom;
  if (L >= R) or (T >= B) then Exit;
  for Y := T to B - 1 do
  begin
    if FlipY then SY := Band - 1 - (Y - Y0) else SY := Y - Y0;
    Dot := @Sheet.Inks^[Y * Sheet.Width + L];
    for X := L to R - 1 do
    begin
      if FlipX then SX := Band - 1 - (X - X0) else SX := X - X0;
      Idx := SY * Band + SX;
      AE := Corner.Outer[Idx];
      if AE > 0 then
      begin
        AF := Corner.Inner[Idx];
        if AF = 255 then Dot^ := Fill
        else
        begin
          if AE = 255 then C := Edge else C := MixPixel(Dot^, Edge, AE);
          if AF > 0 then C := MixPixel(C, Fill, AF);
          Dot^ := C;
        end;
      end;
      Inc(Dot);
    end;
  end;
end;

function MatchCorner(Radius: Double; Border: Integer; out Kind: TCornerKind): Boolean;
begin
  Result := True;
  if Border = 0 then
  begin
    if Abs(Radius - 4) < 0.01 then Kind := ckSolid4
    else if Abs(Radius - 2) < 0.01 then Kind := ckSolid2
    else if Abs(Radius - 2.5) < 0.01 then Kind := ckSolid25
    else Result := False;
  end
  else if (Abs(Radius - 4) < 0.01) and (Border = Thin) then Kind := ckThin4
  else if (Abs(Radius - 4) < 0.01) and (Border = Corners[ckThick4].Border) then Kind := ckThick4
  else if (Abs(Radius - 2) < 0.01) and (Border = Thin) then Kind := ckThin2
  else Result := False;
end;

function AddFontMemResourceEx(Data: Pointer; Size: DWORD; Reserved: Pointer; var Count: DWORD): THandle; stdcall;
  external 'gdi32.dll';

var
  LoadedFont: string;

function LoadFont: string;
const
  Resources: array[TFaces] of string = ('POSTER', 'LABEL', 'SANS', 'SANSBOLD');
var
  Face: TFaces;
  Count: DWORD;
  Stream: TResourceStream;
begin
  if Pen <> nil then
  begin
    Result := LoadedFont;
    Exit;
  end;
  for Face := Low(TFaces) to High(TFaces) do Faces[Face] := TFace.Create(Resources[Face]);
  Pen := TShape.Create;
  Result := 'Holiday Sans';
  Stream := TResourceStream.Create(HInstance, Resources[fcText], RT_RCDATA);
  try
    if AddFontMemResourceEx(Stream.Memory, Stream.Size, nil, Count) = 0 then Result := '';
  finally
    Stream.Free;
  end;
  LoadedFont := Result;
end;

function Px(Units: Double): Integer;
begin
  Result := Round(Units * Zoom);
end;

function FaceOf(Style: TStyle): TFace;
const
  Of_: array[TStyle] of TFaces = (fcPoster, fcLabel, fcLabel, fcLabel, fcLabel, fcText, fcStrong, fcText);
begin
  Result := Faces[Of_[Style]];
end;

{ In pixels. The small letters of text get a whole number of them, which keeps their edges sharp. }
function SizeOf_(Style: TStyle): Double;
const
  SmallLetter = 0.516; { of the size }
begin
  Result := Sizes[Style] * Zoom;
  if Style in [tsText, tsStrong, tsSmall] then Result := Round(Result * SmallLetter) / SmallLetter;
end;

function TextHeight(Style: TStyle): Integer;
begin
  Result := Round(SizeOf_(Style));
end;

{ For letters that the program's fonts lack, such as Greek ones in the name of a folder. }
function OtherFont(Size: Double; Bold: Boolean): HFONT;
const
  Weights: array[Boolean] of Integer = (FW_NORMAL, FW_BOLD);
var
  H, I, Slot: Integer;
begin
  H := Round(Size);
  if H < 1 then H := 1;
  for I := Low(OtherFontCache) to High(OtherFontCache) do
    if (OtherFontCache[I].Handle <> 0) and (OtherFontCache[I].Size = H) and (OtherFontCache[I].Bold = Bold) then
    begin
      Result := OtherFontCache[I].Handle;
      Exit;
    end;
  Slot := OtherFontNext;
  OtherFontNext := (OtherFontNext + 1) mod Length(OtherFontCache);
  if OtherFontCache[Slot].Handle <> 0 then DeleteObject(OtherFontCache[Slot].Handle);
  Result := CreateFont(-H, 0, 0, 0, Weights[Bold], 0, 0, 0, DEFAULT_CHARSET, OUT_DEFAULT_PRECIS,
    CLIP_DEFAULT_PRECIS, ANTIALIASED_QUALITY, DEFAULT_PITCH, 'Tahoma');
  OtherFontCache[Slot].Size := H;
  OtherFontCache[Slot].Bold := Bold;
  OtherFontCache[Slot].Handle := Result;
end;

{ In pixels. }
function WideOf(Face: TFace; const Text: string; Size: Double): Double;
var
  DC: HDC;
  Font: HFONT;
  Extent: TSize;
  Own: Boolean;
begin
  if Text = '' then
  begin
    Result := 0;
    Exit;
  end;
  if Face.Covers(Text) then Result := Face.Wide(Text, Size)
  else
  begin
    Own := (Desk = nil) or (Desk.DC = 0);
    if Own then DC := GetDC(0) else DC := Desk.DC;
    try
      Font := SelectObject(DC, OtherFont(Size, Face <> Faces[fcText]));
      GetTextExtentPoint32(DC, PChar(Text), Length(Text), Extent);
      SelectObject(DC, Font);
      Result := Extent.cx;
    finally
      if Own then ReleaseDC(0, DC);
    end;
  end;
end;

procedure WriteOn(Sheet: TSheet; Face: TFace; Ink: TInk; X: Double; Base: Integer; Size: Double; const Text: string);
var
  Font: HFONT;
begin
  if Text = '' then Exit;
  if Face.Covers(Text) then
  begin
    Face.Print(Sheet, Ink, X, Base, Size, Text);
    Exit;
  end;
  if Sheet.DC = 0 then Exit;
  Font := SelectObject(Sheet.DC, OtherFont(Size, Face <> Faces[fcText]));
  SetBkMode(Sheet.DC, TRANSPARENT);
  SetTextAlign(Sheet.DC, TA_BASELINE);
  SetTextColor(Sheet.DC, InkToColorRef(Ink));
  ExtTextOut(Sheet.DC, Round(X), Base, ETO_CLIPPED, @Sheet.Clip, PChar(Text), Length(Text), nil);
  GdiFlush;
  SelectObject(Sheet.DC, Font);
end;

function TextWide(Style: TStyle; const Text: string): Double;
begin
  Result := WideOf(FaceOf(Style), Text, SizeOf_(Style)) / Zoom;
end;

function Fitting(Style: TStyle; const Text: string; W: Double; Path: Boolean): string;
const
  Dots = '...';
var
  Prefix, Head, Tail: string;
  Slash, Low_, High_, Mid: Integer;
begin
  Result := Text;
  if (Text = '') or (W <= 0) or (TextWide(Style, Text) <= W) then Exit;
  Prefix := '';
  Tail := '';
  Head := Text;
  if Path then
  begin
    { The last folder matters most. }
    Slash := LastDelimiter('\', ExcludeTrailingPathDelimiter(Text));
    if Slash > 1 then
    begin
      Tail := Copy(Text, Slash, MaxInt);
      Head := Copy(Text, 1, Slash - 1);
      if TextWide(Style, Dots + Tail) >= W then
      begin
        Prefix := Dots;
        Head := Tail;
        Tail := '';
      end;
    end;
  end;
  Low_ := 0;
  High_ := Length(Head);
  while Low_ < High_ do
  begin
    Mid := (Low_ + High_ + 1) div 2;
    if TextWide(Style, Prefix + Copy(Head, 1, Mid) + Dots + Tail) <= W then Low_ := Mid
    else High_ := Mid - 1;
  end;
  if Low_ = 0 then
  begin
    if (Prefix <> '') and (Tail = '') then Result := Dots
    else Result := Dots + Tail;
  end
  else Result := Prefix + TrimRight(Copy(Head, 1, Low_)) + Dots + Tail;
end;

procedure PrintLine(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y: Double; const Text: string; W: Double;
  Path: Boolean);
const
  Capital = 0.7; { height, of the size }
var
  Shown: string;
begin
  if Text = '' then Exit;
  Shown := Text;
  if W > 0 then Shown := Fitting(Style, Text, W, Path);
  WriteOn(Sheet, FaceOf(Style), Ink, X * Zoom,
    Round((Y + LineHeights[Style] / 2) * Zoom + Capital * SizeOf_(Style) / 2),
    SizeOf_(Style), Shown);
end;

{ Cuts the first line that fits from Rest. }
function CutLine(Style: TStyle; var Rest: string; W: Double): string;
var
  Stop, Space, Fits: Integer;
begin
  Stop := Pos(#10, Rest);
  if Stop = 0 then Stop := Length(Rest) + 1;
  Result := TrimRight(Copy(Rest, 1, Stop - 1));
  if (Result = '') or (W <= 0) or (TextWide(Style, Result) <= W) then
  begin
    if (Result <> '') and (W <= 0) then
    begin
      Result := Copy(Rest, 1, 1);
      Delete(Rest, 1, 1);
    end
    else Delete(Rest, 1, Stop);
    Exit;
  end;
  Fits := 0;
  if FaceOf(Style).Covers(Result) then Fits := FaceOf(Style).Fits(Result, SizeOf_(Style), W * Zoom)
  else
    while (Fits < Length(Result)) and (TextWide(Style, Copy(Result, 1, Fits + 1)) <= W) do Inc(Fits);
  Space := Fits;
  if (Fits < Length(Rest)) and (Rest[Fits + 1] = ' ') then Space := Fits + 1
  else
    while (Space > 0) and not (Rest[Space] in [' ', '\', '/']) do Dec(Space);
  { A word that is too long is cut. }
  if Space = 0 then Space := Fits;
  if Space = 0 then Space := 1;
  Result := TrimRight(Copy(Rest, 1, Space));
  Delete(Rest, 1, Space);
end;

function PrintBox(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y, W: Double; const Text: string; Lines: Integer): Double;
var
  Rest, Flat: string;
begin
  Result := 0;
  if (W <= 0) or (Lines <= 0) then Exit;
  Rest := Text;
  while Rest <> '' do
  begin
    Dec(Lines);
    if Lines = 0 then
    begin
      Flat := StringReplace(Rest, #13#10, ' ', [rfReplaceAll]);
      Flat := StringReplace(Flat, #10, ' ', [rfReplaceAll]);
      Flat := StringReplace(Flat, #13, ' ', [rfReplaceAll]);
      Flat := StringReplace(Flat, #9, ' ', [rfReplaceAll]);
      PrintLine(Sheet, Style, Ink, X, Y + Result, Flat, W);
      Rest := '';
    end
    else PrintLine(Sheet, Style, Ink, X, Y + Result, CutLine(Style, Rest, W));
    Result := Result + LineHeights[Style];
  end;
end;

procedure PrintTitle(Sheet: TSheet; Ink: TInk; X, Y, W: Double; const Text: string);
var
  Size, Wide: Double;
begin
  Size := Sizes[tsTitle] * Zoom;
  Wide := WideOf(Faces[fcPoster], Text, Size);
  if Wide > W * Zoom then Size := Size * W * Zoom / Wide;
  WriteOn(Sheet, Faces[fcPoster], Ink, X * Zoom, Px(Y + 44), Size, Text);
end;

procedure PrintBlock(Sheet: TSheet; Ink: TInk; X, Y, W, H, Radius: Double);
var
  L, T, R, B, Band: Integer;
  Rad: Double;
  Clip, Strip: TRect;
  Kind: TCornerKind;
begin
  L := Px(X);
  T := Px(Y);
  R := Px(X + W);
  B := Px(Y + H);
  Rad := Radius * Zoom;
  if Rad <= 0 then
  begin
    Sheet.Fill(Rect(L, T, R, B), Ink);
    Exit;
  end;
  EnsureStamps;
  if MatchCorner(Radius, 0, Kind) then
  begin
    Band := Corners[Kind].Band;
    if (R - L >= 2 * Band) and (B - T >= 2 * Band) then
    begin
      StampCornerSolid(Sheet, Corners[Kind], L, T, False, False, Ink);
      StampCornerSolid(Sheet, Corners[Kind], R - Band, T, True, False, Ink);
      StampCornerSolid(Sheet, Corners[Kind], L, B - Band, False, True, Ink);
      StampCornerSolid(Sheet, Corners[Kind], R - Band, B - Band, True, True, Ink);
      Sheet.Fill(Rect(L + Band, T, R - Band, T + Band), Ink);
      Sheet.Fill(Rect(L, T + Band, R, B - Band), Ink);
      Sheet.Fill(Rect(L + Band, B - Band, R - Band, B), Ink);
      Exit;
    end;
  end;
  Band := Trunc(Rad) + 2;
  if B - T <= 2 * Band then
  begin
    Pen.Clear;
    Pen.Box(L, T, R - L, B - T, Rad);
    Pen.Draw(Sheet, Ink);
    Exit;
  end;
  { Only the rounded top and bottom strips need polygon coverage. }
  Clip := Sheet.Clip;
  Pen.Clear;
  Pen.Box(L, T, R - L, B - T, Rad);
  if IntersectRect(Strip, Clip, Rect(L - 1, T - 1, R + 1, T + Band)) then
  begin
    Sheet.Clip := Strip;
    Pen.Draw(Sheet, Ink);
  end;
  if IntersectRect(Strip, Clip, Rect(L - 1, B - Band, R + 1, B + 1)) then
  begin
    Sheet.Clip := Strip;
    Pen.Draw(Sheet, Ink);
  end;
  Sheet.Clip := Clip;
  Sheet.Fill(Rect(L, T + Band, R, B - Band), Ink);
end;

{ A block with a line around it, Thick pixels wide. }
procedure Framed(Sheet: TSheet; X, Y, W, H, Radius: Double; Fill, Edge: TInk; Thick: Integer);
begin
  FramedSegment(Sheet, X, Y, W, H, Radius, Fill, Edge, Thick, sgSingle);
end;

{ A framed box whose inner seams in a segmented control stay square, as on the atlas toggle. }
procedure FramedSegment(Sheet: TSheet; X, Y, W, H, Radius: Double; Fill, Edge: TInk; Thick: Integer; Segment: TSegment);
var
  L, T, R, B, Band, BL, BR, InL, InR: Integer;
  Rad, RL, RR: Double;
  Clip, Part: TRect;
  Kind: TCornerKind;
  RoundLeft, RoundRight: Boolean;

  procedure BoxPath(Left_, Top_, Wide_, High_, RadL, RadR: Double);
  begin
    if RadL < 0 then RadL := 0;
    if RadR < 0 then RadR := 0;
    Pen.Move(Left_ + RadL, Top_);
    if RadR > 0 then Pen.Arc(Left_ + Wide_ - RadR, Top_ + RadR, RadR, -90, 0)
    else Pen.Line(Left_ + Wide_, Top_);
    if RadR > 0 then Pen.Arc(Left_ + Wide_ - RadR, Top_ + High_ - RadR, RadR, 0, 90)
    else Pen.Line(Left_ + Wide_, Top_ + High_);
    if RadL > 0 then Pen.Arc(Left_ + RadL, Top_ + High_ - RadL, RadL, 90, 180)
    else Pen.Line(Left_, Top_ + High_);
    if RadL > 0 then Pen.Arc(Left_ + RadL, Top_ + RadL, RadL, 180, 270)
    else Pen.Line(Left_, Top_);
    Pen.Close;
  end;

  procedure Strip(Top_, Bottom_: Integer);
  begin
    if not IntersectRect(Part, Clip, Rect(L - 1, Top_, R + 1, Bottom_)) then Exit;
    Sheet.Clip := Part;
    Pen.Clear;
    BoxPath(L, T, R - L, B - T, RL, RR);
    Pen.Draw(Sheet, Edge);
    Pen.Clear;
    BoxPath(L + Thick, T + Thick, R - L - 2 * Thick, B - T - 2 * Thick, RL - Thick, RR - Thick);
    Pen.Draw(Sheet, Fill);
  end;

begin
  L := Px(X);
  T := Px(Y);
  R := Px(X + W);
  B := Px(Y + H);
  if Segment = sgMiddle then
  begin
    Sheet.Fill(Rect(L, T, R, B), Edge);
    Sheet.Fill(Rect(L + Thick, T + Thick, R - Thick, B - Thick), Fill);
    Exit;
  end;
  RoundLeft := Segment in [sgSingle, sgLeft];
  RoundRight := Segment in [sgSingle, sgRight];
  EnsureStamps;
  if MatchCorner(Radius, Thick, Kind) then
  begin
    Band := Corners[Kind].Band;
    BL := Band * Ord(RoundLeft);
    BR := Band * Ord(RoundRight);
    if (R - L >= BL + BR) and (B - T >= 2 * Band) and (R - L > 2 * Thick) then
    begin
      if RoundLeft then
      begin
        StampCornerFramed(Sheet, Corners[Kind], L, T, False, False, Fill, Edge);
        StampCornerFramed(Sheet, Corners[Kind], L, B - Band, False, True, Fill, Edge);
      end;
      if RoundRight then
      begin
        StampCornerFramed(Sheet, Corners[Kind], R - Band, T, True, False, Fill, Edge);
        StampCornerFramed(Sheet, Corners[Kind], R - Band, B - Band, True, True, Fill, Edge);
      end;
      Sheet.Fill(Rect(L, T + BL, L + Thick, B - BL), Edge);
      Sheet.Fill(Rect(R - Thick, T + BR, R, B - BR), Edge);
      Sheet.Fill(Rect(L + BL, T, R - BR, T + Thick), Edge);
      Sheet.Fill(Rect(L + BL, B - Thick, R - BR, B), Edge);
      InL := BL;
      if InL < Thick then InL := Thick;
      InR := BR;
      if InR < Thick then InR := Thick;
      Sheet.Fill(Rect(L + InL, T + Thick, R - InR, T + Band), Fill);
      Sheet.Fill(Rect(L + InL, B - Band, R - InR, B - Thick), Fill);
      Sheet.Fill(Rect(L + Thick, T + Band, R - Thick, B - Band), Fill);
      Exit;
    end;
  end;
  Rad := Radius * Zoom;
  if RoundLeft then RL := Rad else RL := 0;
  if RoundRight then RR := Rad else RR := 0;
  Band := Trunc(Rad) + 2;
  if (Rad <= 0) or (B - T <= 2 * Band) or (R - L <= 2 * Thick) then
  begin
    Pen.Clear;
    BoxPath(L, T, R - L, B - T, RL, RR);
    Pen.Draw(Sheet, Edge);
    Pen.Clear;
    BoxPath(L + Thick, T + Thick, R - L - 2 * Thick, B - T - 2 * Thick, RL - Thick, RR - Thick);
    Pen.Draw(Sheet, Fill);
    Exit;
  end;
  Clip := Sheet.Clip;
  Strip(T - 1, T + Band);
  Strip(B - Band, B + 1);
  Sheet.Clip := Clip;
  Sheet.Fill(Rect(L, T + Band, L + Thick, B - Band), Edge);
  Sheet.Fill(Rect(R - Thick, T + Band, R, B - Band), Edge);
  Sheet.Fill(Rect(L + Thick, T + Band, R - Thick, B - Band), Fill);
end;

function Thin: Integer;
begin
  Result := Round(1.8 * Zoom);
  if Result < 2 then Result := 2;
end;

function Thick: Integer;
begin
  Result := Round(3.0 * Zoom);
  if Result < 3 then Result := 3;
end;

{ The torn edge at Y from left to right or back: half circles are bitten out of the paper. Down is 1 for paper above the
  edge and -1 for paper below it. }
procedure TornEdge(W, Y: Double; Down: Integer);
var
  I, Count: Integer;
  First, X: Double;
begin
  Count := Trunc((W - 2 * Notch - Pitch) / Pitch);
  First := PassLeft + (W - (Count - 1) * Pitch) / 2;
  if Down > 0 then
    for I := Count - 1 downto 0 do
    begin
      X := First + I * Pitch;
      Pen.Arc(X, Y, Bite, 0, -180);
    end
  else
    for I := 0 to Count - 1 do
    begin
      X := First + I * Pitch;
      Pen.Arc(X, Y, Bite, 180, 0);
    end;
end;

{ The holes show one color. The scene in them looked like dirt. }
procedure FillHoles(Sheet: TSheet; W: Double);
var
  I, Count: Integer;
  Place: TTurn;
begin
  Count := Trunc((W - 2 * Notch - Pitch) / Pitch);
  Place := Pen.Turn;
  Pen.Clear;
  Pen.Turn := Scaled(Zoom);
  for I := 0 to Count - 1 do Pen.Circle(PassLeft + (W - (Count - 1) * Pitch) / 2 + I * Pitch, Perforation, Bite + 0.8);
  Pen.Draw(Sheet, ikInk);
  Pen.Clear;
  Pen.Turn := Place;
end;

{ The nearest place between two pixels, for the edges of the paper: at an odd zoom the scene would shine through them. }
function Whole(Units: Double): Double;
begin
  Result := Round(Units * Zoom) / Zoom;
end;

{ Both upper corners of the pass are rounded, matching the atlas and free data cards. }
procedure TopCorners(W, Inset: Double);
var
  R: Double;
begin
  R := 4 - Inset;
  if R < 0 then R := 0;
  if R > 0 then
  begin
    Pen.Move(Whole(PassLeft) + Inset, Whole(PassTop) + Inset + R);
    Pen.Arc(Whole(PassLeft) + Inset + R, Whole(PassTop) + Inset + R, R, 180, 270);
    Pen.Arc(Whole(PassLeft + W) - Inset - R, Whole(PassTop) + Inset + R, R, -90, 0);
  end
  else
  begin
    Pen.Move(Whole(PassLeft) + Inset, Whole(PassTop) + Inset);
    Pen.Line(Whole(PassLeft + W) - Inset, Whole(PassTop) + Inset);
  end;
end;

procedure BodyShape(W, Inset: Double);
begin
  Pen.Clear;
  Pen.Turn := Scaled(Zoom);
  TopCorners(W, Inset);
  Pen.Arc(Whole(PassLeft + W), Whole(Perforation), Notch + Inset, -90, -180);
  TornEdge(W, Whole(Perforation), 1);
  Pen.Arc(Whole(PassLeft), Whole(Perforation), Notch + Inset, 0, -90);
  Pen.Close;
  Pen.Turn := NoTurn;
end;

{ Turn has the stub's place. }
procedure StubShape(W, Inset: Double);
var
  R: Double;
begin
  R := 4 - Inset;
  if R < 0 then R := 0;
  Pen.Move(Whole(PassLeft) + Notch + Inset, Whole(Perforation));
  TornEdge(W, Whole(Perforation), -1);
  Pen.Arc(Whole(PassLeft + W), Whole(Perforation), Notch + Inset, 180, 90);
  if R > 0 then
  begin
    Pen.Arc(Whole(PassLeft + W) - Inset - R, Whole(PassBottom) - Inset - R, R, 0, 90);
    Pen.Arc(Whole(PassLeft) + Inset + R, Whole(PassBottom) - Inset - R, R, 90, 180);
  end
  else
  begin
    Pen.Line(Whole(PassLeft + W) - Inset, Whole(PassBottom) - Inset);
    Pen.Line(Whole(PassLeft) + Inset, Whole(PassBottom) - Inset);
  end;
  Pen.Arc(Whole(PassLeft), Whole(Perforation), Notch + Inset, 90, 0);
  Pen.Close;
end;

const
  ShadowAlpha = 148;
  MenuShadow = 5;

procedure PrintPass(Sheet: TSheet; W: Double; Torn: Boolean);
var
  Clip, Part: TRect;
  B, HeaderSize, RightW, GateW, FlightW, PlaneX, PlaneY, MidY: Double;
  L, T, R, MidTop, MidBot, BandY, BaseY: Integer;
begin
  B := Thin / Zoom;
  Clip := Sheet.Clip;
  Pen.Clear;
  Pen.Turn := Scaled(Zoom);
  Pen.Turn.X := ShadowX * Zoom;
  Pen.Turn.Y := ShadowDrop * Zoom;
  { The shadows of both parts are one, so that they do not add up. }
  TopCorners(W, 0);
  Pen.Arc(Whole(PassLeft + W), Whole(Perforation), Notch, -90, -180);
  if not Torn then
  begin
    Pen.Arc(Whole(PassLeft + W), Whole(Perforation), Notch, -180, -270);
    Pen.Arc(Whole(PassLeft + W) - 4, Whole(PassBottom) - 4, 4, 0, 90);
    Pen.Arc(Whole(PassLeft) + 4, Whole(PassBottom) - 4, 4, 90, 180);
    Pen.Arc(Whole(PassLeft), Whole(Perforation), Notch, 90, 0);
  end;
  Pen.Arc(Whole(PassLeft), Whole(Perforation), Notch, 0, -90);
  Pen.Close;
  Pen.Draw(Sheet, ikInk, ShadowAlpha);
  if not Torn then
  begin
    { The stub has the lower halves. }
    if IntersectRect(Part, Clip, Rect(Clip.Left, Clip.Top, Clip.Right, Px(Perforation))) then
    begin
      Sheet.Clip := Part;
      FillHoles(Sheet, W);
    end;
    Sheet.Clip := Clip;
  end;
  { Bold printed ink outline around warm sand cardstock, fast-filled across the straight middle band. }
  L := Px(PassLeft);
  T := Px(PassTop);
  R := Px(PassLeft + W);
  BandY := Px(PassTop + PassStripe);
  MidTop := BandY + Thin;
  MidBot := Px(Perforation - Notch - B) - 2;
  if IntersectRect(Part, Clip, Rect(L - 1, T - 1, R + 1, MidTop)) then
  begin
    Sheet.Clip := Part;
    BodyShape(W, 0);
    Pen.Draw(Sheet, ikInk);
    BodyShape(W, B);
    Pen.Draw(Sheet, ikLagoon);
    { Crisp top highlight and vintage airline header inside the lagoon travel band. }
    Pen.Clear;
    Pen.Turn := Scaled(Zoom);
    Pen.Box(Whole(PassLeft) + B + 3, Whole(PassTop) + B, W - 2 * B - 6, 1.5, 0);
    Pen.Draw(Sheet, ikSun, 96);
    { Miniature paper-plane silhouette on the left. }
    PlaneX := PassLeft + Padding;
    PlaneY := PassTop + PassStripe / 2;
    Pen.Clear;
    Pen.Turn := Scaled(Zoom);
    Pen.Move(PlaneX, PlaneY - 1.5);
    Pen.Line(PlaneX + 16, PlaneY - 6.0);
    Pen.Line(PlaneX + 12.0, PlaneY + 6.0);
    Pen.Line(PlaneX + 7.5, PlaneY + 2.2);
    Pen.Line(PlaneX + 5.2, PlaneY + 5.2);
    Pen.Line(PlaneX + 4.8, PlaneY + 1.2);
    Pen.Close;
    Pen.Draw(Sheet, ikSand);
    HeaderSize := 13.0 * Zoom;
    MidY := PassTop + PassStripe / 2 + 0.5;
    BaseY := Round(MidY * Zoom + 0.36 * HeaderSize);
    WriteOn(Sheet, Faces[fcLabel], ikInk, (PlaneX + 23) * Zoom, BaseY, HeaderSize, 'HOLIDAY AIR');
    FlightW := WideOf(Faces[fcLabel], 'FLT 96', HeaderSize) / Zoom;
    GateW := WideOf(Faces[fcLabel], 'GATE 01', HeaderSize) / Zoom;
    RightW := FlightW + 18 + GateW;
    WriteOn(Sheet, Faces[fcLabel], ikInk, (PassLeft + W - Padding - RightW) * Zoom, BaseY, HeaderSize, 'FLT 96');
    Pen.Clear;
    Pen.Turn := Scaled(Zoom);
    Pen.Circle(PassLeft + W - Padding - GateW - 9, MidY - 0.5, 2.5);
    Pen.Draw(Sheet, ikSun);
    WriteOn(Sheet, Faces[fcLabel], ikInk, (PassLeft + W - Padding - GateW) * Zoom, BaseY, HeaderSize, 'GATE 01');
    Pen.Turn := NoTurn;
    Sheet.Fill(Rect(L, BandY, R, BandY + Thin), ikInk);
  end;
  if IntersectRect(Part, Clip, Rect(L - 1, MidBot, R + 1, Px(Perforation) + 2)) then
  begin
    Sheet.Clip := Part;
    BodyShape(W, 0);
    Pen.Draw(Sheet, ikInk);
    BodyShape(W, B);
    Pen.Draw(Sheet, ikSand);
  end;
  Sheet.Clip := Clip;
  if MidBot > MidTop then
  begin
    Sheet.Fill(Rect(L, MidTop, L + Thin, MidBot), ikInk);
    Sheet.Fill(Rect(R - Thin, MidTop, R, MidBot), ikInk);
    Sheet.Fill(Rect(L + Thin, MidTop, R - Thin, MidBot), ikSand);
  end;
end;

procedure PrintStamp(Sheet: TSheet; CX, CY, Radius: Double; Ink: TInk; const TopText, MidText, BotText: string);
const
  StampAngle = -11.0;
  StampAlpha = 186;
var
  Place: TTurn;
  Rad, InnerR, Chord, BarY, TopW, MidW, BotW, MidSize: Double;
begin
  Rad := StampAngle * Pi / 180;
  Place.A := Cos(Rad) * Zoom;
  Place.B := Sin(Rad) * Zoom;
  Place.C := -Place.B;
  Place.D := Place.A;
  Place.X := CX * Zoom - (CX * Place.A + CY * Place.C);
  Place.Y := CY * Zoom - (CX * Place.B + CY * Place.D);
  InnerR := Radius - 5.2;
  BarY := 9.2;
  Chord := Sqrt(Sqr(InnerR - 1.8) - Sqr(BarY));
  Pen.Clear;
  Pen.Turn := Place;
  { Double concentric rubber-stamp border rings. }
  Pen.Circle(CX, CY, Radius);
  Pen.Circle(CX, CY, Radius - 2.2, True);
  Pen.Circle(CX, CY, InnerR);
  Pen.Circle(CX, CY, InnerR - 1.2, True);
  { Horizontal banner rules framing the central status word. }
  Pen.Box(CX - Chord, CY - BarY - 0.7, 2 * Chord, 1.4, 0);
  Pen.Box(CX - Chord, CY + BarY - 0.7, 2 * Chord, 1.4, 0);
  { Small star dots on the left and right of the upper/lower fields. }
  Pen.Circle(CX - Chord + 4, CY - BarY - 6.5, 1.3);
  Pen.Circle(CX + Chord - 4, CY - BarY - 6.5, 1.3);
  Pen.Draw(Sheet, Ink, StampAlpha);
  { Rotated typography matching the rubber stamp ink and tilt. }
  Pen.Clear;
  Pen.Turn := Place;
  TopW := WideOf(Faces[fcLabel], TopText, 9.0);
  Faces[fcLabel].Write(Pen, CX - TopW / 2, CY - BarY - 3.4, 9.0, TopText);
  MidSize := 14.0;
  MidW := WideOf(Faces[fcStrong], MidText, MidSize);
  if MidW > 2 * Chord - 4 then
  begin
    MidSize := MidSize * (2 * Chord - 4) / MidW;
    MidW := WideOf(Faces[fcStrong], MidText, MidSize);
  end;
  Faces[fcStrong].Write(Pen, CX - MidW / 2, CY + 0.35 * MidSize, MidSize, MidText);
  BotW := WideOf(Faces[fcLabel], BotText, 9.0);
  Faces[fcLabel].Write(Pen, CX - BotW / 2, CY + BarY + 9.4, 9.0, BotText);
  Pen.Draw(Sheet, Ink, StampAlpha);
  Pen.Turn := NoTurn;
end;

{ Code 128, set B: bars and gaps in turn, in modules. }
function BarsOf(const Text: string): string;
const
  Patterns: array[0..106] of string[7] = ('212222', '222122', '222221', '121223', '121322', '131222', '122213',
    '122312',
    '132212', '221213', '221312', '231212', '112232', '122132', '122231', '113222', '123122', '123221', '223211',
      '221132',
    '221231', '213212', '223112', '312131', '311222', '321122', '321221', '312212', '322112', '322211', '212123',
      '212321',
    '232121', '111323', '131123', '131321', '112313', '132113', '132311', '211313', '231113', '231311', '112133',
      '112331',
    '132131', '113123', '113321', '133121', '313121', '211331', '231131', '213113', '213311', '213131', '311123',
      '311321',
    '331121', '312113', '312311', '332111', '314111', '221411', '431111', '111224', '111422', '121124', '121421',
      '141122',
    '141221', '112214', '112412', '122114', '122411', '142112', '142211', '241211', '221114', '413111', '241112',
      '134111',
    '111242', '121142', '121241', '114212', '124112', '124211', '411212', '421112', '421211', '212141', '214121',
      '412121',
    '111143', '111341', '131141', '114113', '114311', '411113', '411311', '113141', '114131', '311141', '411131',
      '211412',
    '211214', '211232', '2331112');
  StartB = 104;
  Stop = 106;
var
  I, Sum, Code: Integer;
begin
  Sum := StartB;
  Result := Patterns[StartB];
  for I := 1 to Length(Text) do
  begin
    Code := Ord(Text[I]) - 32;
    if (Code < 0) or (Code > 94) then Code := 0;
    Inc(Sum, I * Code);
    Result := Result + Patterns[Code];
  end;
  Result := Result + Patterns[Sum mod 103] + Patterns[Stop];
end;

procedure PrintStubDirect(Sheet: TSheet; W, Drop, Angle: Double; Fill, Ink: TInk; const Text, Detail, Code: string;
  Percent: Integer; Ring: Boolean; OffX, OffY: Integer; SkipShell: Boolean = False);
const
  Largest = 88;
  Module = 2; { width of the thinnest bar }
  BarTop = Perforation + 22;
  BarHigh = 56;
var
  Place: TTurn;
  Bars, HumanCode: string;
  I, BarY, BarBot, BarL, BarR, L, R, MidTop, MidBot, EdgePx: Integer;
  X, Room, Size, BarWide, Middle, Base, Edge, B, CodeW, CodeSize: Double;
  Clip, Part: TRect;

  procedure FillHolesAt(DX, DY: Integer);
  var
    J, Count: Integer;
    Prev: TTurn;
  begin
    Count := Trunc((W - 2 * Notch - Pitch) / Pitch);
    Prev := Pen.Turn;
    Pen.Clear;
    Pen.Turn := Scaled(Zoom);
    Pen.Turn.X := DX;
    Pen.Turn.Y := DY;
    for J := 0 to Count - 1 do Pen.Circle(PassLeft + (W - (Count - 1) * Pitch) / 2 + J * Pitch, Perforation,
      Bite + 0.8);
    Pen.Draw(Sheet, ikInk);
    Pen.Clear;
    Pen.Turn := Prev;
  end;

  procedure DrawStubFill(const SubClip: TRect);
  begin
    if not IntersectRect(Part, Clip, SubClip) then Exit;
    Sheet.Clip := Part;
    Pen.Clear;
    Pen.Turn := Place;
    StubShape(W, 0);
    Pen.Draw(Sheet, ikInk);
    Pen.Clear;
    StubShape(W, B);
    if Percent < 0 then Pen.Draw(Sheet, Fill)
    else
    begin
      Pen.Draw(Sheet, ikSandDeep);
      Edge := (PassLeft + W * Percent / 100) * Zoom + OffX;
      if Sheet.Clip.Right > Round(Edge) then Sheet.Clip.Right := Round(Edge);
      Pen.Draw(Sheet, Fill);
    end;
  end;

begin
  B := Thin / Zoom;
  { Turns around the left end of the perforation. }
  Place.A := Cos(Angle * Pi / 180) * Zoom;
  Place.B := Sin(Angle * Pi / 180) * Zoom;
  Place.C := -Place.B;
  Place.D := Place.A;
  Place.X := PassLeft * Zoom - (PassLeft * Place.A + Perforation * Place.C) + OffX;
  Place.Y := (Perforation + Drop) * Zoom - (PassLeft * Place.B + Perforation * Place.D) + OffY;
  if Angle = 0 then Place.Y := Round((Perforation + Drop) * Zoom) - Round(Perforation * Zoom) + OffY;
  if not SkipShell then
  begin
    if Drop = 0 then FillHolesAt(OffX, OffY)
    else if Angle = 0 then
    begin
      { The gap has the colour of the holes, not the many of the scene. }
      Sheet.Fill(Rect(Px(PassLeft + Notch) + OffX, Px(Perforation) + OffY,
        Px(PassLeft + W - Notch) + OffX, Px(Perforation + Drop + Bite + 1) + OffY), ikInk);
    end;
    Pen.Clear;
    Pen.Turn := Place;
    if Drop > Lift then
    begin
      Pen.Turn.X := Place.X + ShadowX * Zoom;
      Pen.Turn.Y := Place.Y + ShadowDrop * Zoom;
      StubShape(W, 0);
      Pen.Draw(Sheet, ikInk, ShadowAlpha);
      Pen.Clear;
      Pen.Turn := Place;
    end;
    if Angle = 0 then
    begin
      { Split horizontal stub into notched top strip, solid-filled middle band, and rounded bottom strip. }
      Clip := Sheet.Clip;
      L := Px(PassLeft) + OffX;
      R := Px(PassLeft + W) + OffX;
      MidTop := Px(Perforation + Drop + Notch + B) + 2 + OffY;
      MidBot := Px(PassBottom + Drop - 4 - B) - 2 + OffY;
      DrawStubFill(Rect(L - 1, Px(Perforation + Drop) - 2 + OffY, R + 1, MidTop));
      DrawStubFill(Rect(L - 1, MidBot, R + 1, Px(PassBottom + Drop) + 2 + OffY));
      Sheet.Clip := Clip;
      if MidBot > MidTop then
      begin
        Sheet.Fill(Rect(L, MidTop, L + Thin, MidBot), ikInk);
        Sheet.Fill(Rect(R - Thin, MidTop, R, MidBot), ikInk);
        if Percent < 0 then Sheet.Fill(Rect(L + Thin, MidTop, R - Thin, MidBot), Fill)
        else
        begin
          EdgePx := Round((PassLeft + W * Percent / 100) * Zoom) + OffX;
          if EdgePx < L + Thin then EdgePx := L + Thin;
          if EdgePx > R - Thin then EdgePx := R - Thin;
          Sheet.Fill(Rect(L + Thin, MidTop, EdgePx, MidBot), Fill);
          Sheet.Fill(Rect(EdgePx, MidTop, R - Thin, MidBot), ikSandDeep);
        end;
      end;
      { Subtle printed cardstock highlight below the perforation edge, plus tear chevron when hovering. }
      Pen.Clear;
      Pen.Turn := Place;
      Pen.Box(PassLeft + Notch + 4, Perforation + Bite + B + 1.0, W - 2 * Notch - 8, 1.6, 0);
      Pen.Draw(Sheet, ikSand, 88);
      if (Drop > 0) and (Drop <= Lift) then
      begin
        Pen.Clear;
        Pen.Turn := Scaled(Zoom);
        Pen.Turn.X := OffX;
        Pen.Turn.Y := OffY;
        Pen.Move(PassLeft + Notch + 2, Perforation + Drop / 2 - 2.2);
        Pen.Line(PassLeft + Notch + 7, Perforation + Drop / 2 + 0.5);
        Pen.Line(PassLeft + Notch + 2, Perforation + Drop / 2 + 3.2);
        Pen.Close;
        Pen.Draw(Sheet, ikSun);
      end;
    end
    else
    begin
      StubShape(W, 0);
      Pen.Draw(Sheet, ikInk);
      Pen.Clear;
      StubShape(W, B);
      if Percent < 0 then Pen.Draw(Sheet, Fill)
      else
      begin
        Pen.Draw(Sheet, ikSandDeep);
        Clip := Sheet.Clip;
        Edge := (PassLeft + W * Percent / 100) * Zoom + OffX;
        if Sheet.Clip.Right > Round(Edge) then Sheet.Clip.Right := Round(Edge);
        Pen.Draw(Sheet, Fill);
        Sheet.Clip := Clip;
      end;
    end;
  end;
  if Ring then
  begin
    Pen.Clear;
    Pen.Turn := Place;
    Pen.Box(PassLeft + 8, Perforation + 10, W - 16, PassBottom - Perforation - 18, 4);
    Pen.Box(PassLeft + 11, Perforation + 13, W - 22, PassBottom - Perforation - 24, 2, True);
    Pen.Draw(Sheet, ikInk);
  end;
  Room := W - 2 * Padding;
  Bars := '';
  BarWide := 0;
  if Code <> '' then
  begin
    Bars := BarsOf(Code);
    for I := 1 to Length(Bars) do BarWide := BarWide + Module * (Ord(Bars[I]) - Ord('0'));
    { Long words need the place of the bars. }
    if WideOf(Faces[fcPoster], Text, 58 * Zoom) / Zoom > Room - BarWide - Padding then Bars := ''
    else Room := Room - BarWide - Padding;
  end;
  Size := Largest;
  if Detail <> '' then Size := 64;
  X := WideOf(Faces[fcPoster], Text, Size * Zoom) / Zoom;
  if X > Room then Size := Size * Room / X;
  Middle := (Perforation + PassBottom) / 2 + 4;
  if Detail <> '' then Middle := Middle - 14;
  Base := Middle + 0.35 * Size;
  if Angle = 0 then
  begin
    WriteOn(Sheet, Faces[fcPoster], Ink, (PassLeft + Padding) * Zoom + OffX, Px(Base + Drop) + OffY, Size * Zoom, Text);
    if Detail <> '' then
      WriteOn(Sheet, Faces[fcText], Ink, (PassLeft + Padding + 1) * Zoom + OffX, Px(Base + 28 + Drop) + OffY,
        SizeOf_(tsText), Fitting(tsText, Detail, Room, Pos('\', Detail) > 0));
  end
  else
  begin
    Pen.Clear;
    Pen.Turn := Place;
    Faces[fcPoster].Write(Pen, PassLeft + Padding, Base, Size, Text);
    Pen.Draw(Sheet, Ink);
  end;
  if Bars <> '' then
  begin
    X := PassLeft + W - Padding - BarWide;
    HumanCode := '';
    for I := 1 to Length(Code) do
      if (Code[I] >= #32) and (Code[I] <= #126) then
      begin
        if HumanCode <> '' then HumanCode := HumanCode + ' ';
        HumanCode := HumanCode + Code[I];
      end;
    CodeSize := 12.5;
    if Angle = 0 then
    begin
      BarY := Px(BarTop + Drop) + OffY;
      BarBot := Px(BarTop + BarHigh + Drop) + OffY;
      for I := 1 to Length(Bars) do
      begin
        BarL := Px(X) + OffX;
        X := X + Module * (Ord(Bars[I]) - Ord('0'));
        BarR := Px(X) + OffX;
        if Odd(I) then Sheet.Fill(Rect(BarL, BarY, BarR, BarBot), Ink);
      end;
      if HumanCode <> '' then
      begin
        CodeW := WideOf(Faces[fcLabel], HumanCode, CodeSize * Zoom) / Zoom;
        WriteOn(Sheet, Faces[fcLabel], Ink,
          (PassLeft + W - Padding - BarWide / 2 - CodeW / 2) * Zoom + OffX,
          Px(BarTop + BarHigh + 17 + Drop) + OffY, CodeSize * Zoom, HumanCode);
      end;
    end
    else
    begin
      Pen.Clear;
      Pen.Turn := Place;
      for I := 1 to Length(Bars) do
      begin
        if Odd(I) then Pen.Box(X, BarTop, Module * (Ord(Bars[I]) - Ord('0')), BarHigh, 0);
        X := X + Module * (Ord(Bars[I]) - Ord('0'));
      end;
      if HumanCode <> '' then
      begin
        CodeW := WideOf(Faces[fcLabel], HumanCode, CodeSize);
        Faces[fcLabel].Write(Pen, PassLeft + W - Padding - BarWide / 2 - CodeW / 2,
          BarTop + BarHigh + 17, CodeSize, HumanCode);
      end;
      Pen.Draw(Sheet, Ink);
    end;
  end;
  Pen.Turn := NoTurn;
end;

procedure PrintStub(Sheet: TSheet; W, Drop, Angle: Double; Fill, Ink: TInk; const Text, Detail, Code: string;
  Percent: Integer; Ring: Boolean);
var
  I, Slot, ShellSlot, CW, CH: Integer;
  StubRect, Part: TRect;
begin
  if (Angle <> 0) or (Drop > Lift) or (Stage = nil) or (Sheet <> Desk) or
    not Faces[fcPoster].Covers(Text) or not Faces[fcText].Covers(Detail) then
  begin
    PrintStubDirect(Sheet, W, Drop, Angle, Fill, Ink, Text, Detail, Code, Percent, Ring, 0, 0);
    Exit;
  end;
  StubRect := Common(Rect(Px(PassLeft) - 1, Px(Perforation) - 1,
    Px(PassLeft + W + ShadowX) + 2, Px(PassBottom + Lift + ShadowDrop) + 2),
    Rect(0, 0, Stage.Width, Stage.Height));
  CW := StubRect.Right - StubRect.Left;
  CH := StubRect.Bottom - StubRect.Top;
  if (CW <= 0) or (CH <= 0) then Exit;
  Slot := -1;
  for I := Low(StubCache) to High(StubCache) do
    if StubCache[I].Used and (StubCache[I].Bitmap <> nil) and
      (StubCache[I].Bitmap.Width = CW) and (StubCache[I].Bitmap.Height = CH) and
      (Abs(StubCache[I].PassW - W) < 0.01) and (Abs(StubCache[I].Drop - Drop) < 0.01) and
      (StubCache[I].Fill = Fill) and (StubCache[I].Ink = Ink) and
      (StubCache[I].Text = Text) and (StubCache[I].Detail = Detail) and
      (StubCache[I].Code = Code) and (StubCache[I].Percent = Percent) and
      (StubCache[I].Ring = Ring) then
    begin
      Slot := I;
      Break;
    end;
  if Slot < 0 then
  begin
    Slot := StubNext;
    StubNext := (StubNext + 1) mod Length(StubCache);
    if (StubCache[Slot].Bitmap = nil) or (StubCache[Slot].Bitmap.Width <> CW) or
      (StubCache[Slot].Bitmap.Height <> CH) then
    begin
      StubCache[Slot].Bitmap.Free;
      StubCache[Slot].Bitmap := TSheet.CreateRaw(CW, CH);
    end;
    StubCache[Slot].Bitmap.Clip := Rect(0, 0, CW, CH);
    if Percent < 0 then
    begin
      ShellSlot := -1;
      for I := Low(StubShells) to High(StubShells) do
        if StubShells[I].Used and (StubShells[I].Bitmap <> nil) and
          (StubShells[I].Bitmap.Width = CW) and (StubShells[I].Bitmap.Height = CH) and
          (Abs(StubShells[I].PassW - W) < 0.01) and (Abs(StubShells[I].Drop - Drop) < 0.01) and
          (StubShells[I].Fill = Fill) then
        begin
          ShellSlot := I;
          Break;
        end;
      if ShellSlot < 0 then
      begin
        ShellSlot := StubShellNext;
        StubShellNext := (StubShellNext + 1) mod Length(StubShells);
        if (StubShells[ShellSlot].Bitmap = nil) or (StubShells[ShellSlot].Bitmap.Width <> CW) or
          (StubShells[ShellSlot].Bitmap.Height <> CH) then
        begin
          StubShells[ShellSlot].Bitmap.Free;
          StubShells[ShellSlot].Bitmap := TSheet.CreateRaw(CW, CH);
        end;
        StubShells[ShellSlot].Bitmap.Clip := Rect(0, 0, CW, CH);
        StubShells[ShellSlot].Bitmap.TakeFrom(Stage, StubRect, 0, 0);
        PrintStubDirect(StubShells[ShellSlot].Bitmap, W, Drop, 0, Fill, Ink, '', '', '', -1, False,
          -StubRect.Left, -StubRect.Top);
        StubShells[ShellSlot].Used := True;
        StubShells[ShellSlot].PassW := W;
        StubShells[ShellSlot].Drop := Drop;
        StubShells[ShellSlot].Fill := Fill;
      end;
      StubCache[Slot].Bitmap.Take(StubShells[ShellSlot].Bitmap, Rect(0, 0, CW, CH));
      PrintStubDirect(StubCache[Slot].Bitmap, W, Drop, 0, Fill, Ink, Text, Detail, Code, Percent, Ring,
        -StubRect.Left, -StubRect.Top, True);
    end
    else
    begin
      StubCache[Slot].Bitmap.TakeFrom(Stage, StubRect, 0, 0);
      PrintStubDirect(StubCache[Slot].Bitmap, W, Drop, 0, Fill, Ink, Text, Detail, Code, Percent, Ring,
        -StubRect.Left, -StubRect.Top);
    end;
    StubCache[Slot].Used := True;
    StubCache[Slot].PassW := W;
    StubCache[Slot].Drop := Drop;
    StubCache[Slot].Fill := Fill;
    StubCache[Slot].Ink := Ink;
    StubCache[Slot].Text := Text;
    StubCache[Slot].Detail := Detail;
    StubCache[Slot].Code := Code;
    StubCache[Slot].Percent := Percent;
    StubCache[Slot].Ring := Ring;
  end;
  Part := Common(Sheet.Clip, StubRect);
  Sheet.TakeFrom(StubCache[Slot].Bitmap,
    Rect(Part.Left - StubRect.Left, Part.Top - StubRect.Top, Part.Right - StubRect.Left, Part.Bottom - StubRect.Top),
    Part.Left, Part.Top);
end;

{ Lines of a color, a space and a path. The first line is the picture's left, top and width. }
procedure PrintPath(Sheet: TSheet; const Resource: string; X, Y, W: Double);
var
  Stream: TResourceStream;
  Lines: TStringList;
  Part: string;
  Left, Top, Wide: Double;
  I, Code: Integer;

  function Number: Double;
  begin
    Val(Copy(Part, 1, Pos(' ', Part) - 1), Result, Code);
    Delete(Part, 1, Pos(' ', Part));
  end;

begin
  Lines := TStringList.Create;
  Stream := TResourceStream.Create(HInstance, Resource, RT_RCDATA);
  try
    Lines.LoadFromStream(Stream);
    Part := Lines[0] + ' ';
    Left := Number;
    Top := Number;
    Wide := Number;
    Pen.Turn := Scaled(W / Wide * Zoom);
    Pen.Turn.X := X * Zoom - Left * Pen.Turn.A;
    Pen.Turn.Y := Y * Zoom - Top * Pen.Turn.A;
    for I := 1 to Lines.Count - 1 do
    begin
      Pen.Clear;
      Pen.Path(Copy(Lines[I], 8, MaxInt));
      Pen.Draw(Sheet, StrToIntDef('$' + Copy(Lines[I], 1, 6), 0));
    end;
    Pen.Turn := NoTurn;
  finally
    Stream.Free;
    Lines.Free;
  end;
end;

constructor TItem.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPoster := TPoster(AOwner);
  FPoster.FItems.Add(Self);
  FEnabled := True;
end;

procedure TItem.Stale;
begin
  if FVisible then FPoster.Mark(FBounds);
end;

procedure TItem.SetBounds(Left, Top, Right, Bottom: Integer);
var
  Bounds: TRect;
begin
  Bounds := Rect(Left, Top, Right, Bottom);
  if EqualRect(Bounds, FBounds) then Exit;
  Stale;
  FBounds := Bounds;
  Stale;
end;

procedure TItem.Place(AX, AY, AW, AH: Double);
begin
  X := AX;
  Y := AY;
  W := AW;
  H := AH;
  SetBounds(Px(X), Px(Y), Px(X + W), Px(Y + H));
end;

procedure TItem.SetVisible(Value: Boolean);
begin
  if Value = FVisible then Exit;
  Stale;
  FVisible := Value;
  if not CanFocus then
  begin
    if FPoster.FFocus = Self then FPoster.SetFocus_(nil);
    if FPoster.FHeld = Self then FPoster.CancelCapture;
  end;
  Stale;
end;

procedure TItem.SetEnabled(Value: Boolean);
begin
  if Value = FEnabled then Exit;
  FEnabled := Value;
  if not CanFocus then
  begin
    if FPoster.FFocus = Self then FPoster.SetFocus_(nil);
    if FPoster.FHeld = Self then FPoster.CancelCapture;
  end;
  Stale;
end;

procedure TItem.SetCaption(const Value: string);
begin
  if Value = FCaption then Exit;
  FCaption := Value;
  Stale;
end;

function TItem.CanFocus: Boolean;
begin
  Result := FVisible and FEnabled;
end;

function TItem.Focused: Boolean;
begin
  Result := (FPoster.FFocus = Self) and CanFocus;
end;

procedure TItem.SetFocus;
begin
  FPoster.Focus := Self;
end;

procedure TItem.Press(X, Y: Integer);
begin
end;

procedure TItem.Slide(X, Y: Integer);
begin
end;

procedure TItem.Release(X, Y: Integer);
begin
end;

procedure TItem.Leave;
begin
end;

procedure TItem.Scroll(Rows: Integer);
begin
end;

function TItem.UseKey(Key: Word): Boolean;
begin
  Result := False;
end;

procedure TItem.Click;
begin
  if Assigned(FOnClick) then FOnClick(Self);
end;

function TItem.HitTest(X, Y: Integer): Boolean;
begin
  Result := PtInRect(FBounds, Point(X, Y));
end;

constructor TFlat.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPercent := -1;
end;

procedure TFlat.Place(AX, AY, AW, AH: Double);
begin
  X := AX;
  Y := AY;
  W := AW;
  H := AH;
  { Match PrintStub's StubRect so EnsureStage(FBounds) always covers the full stub and shadow. }
  if Kind = fkStub then
    SetBounds(Px(X) - 1, Px(Y) - 1, Px(X + W + ShadowX) + 2, Px(Y + H + Lift + ShadowDrop) + 2)
  else SetBounds(Px(X), Px(Y), Px(X + W), Px(Y + H));
end;

function TFlat.HitTest(X, Y: Integer): Boolean;
var
  Drop: Double;
begin
  if Kind = fkStub then
  begin
    Drop := 0;
    if (FHover or FDown) and Enabled then Drop := Lift;
    Result := PtInRect(Rect(Px(Self.X), Px(Self.Y), Px(Self.X + W), Px(Self.Y + H + Drop)), Point(X, Y));
  end
  else Result := PtInRect(FBounds, Point(X, Y));
end;

procedure TFlat.SetChecked(Value: Boolean);
begin
  if Value = FChecked then Exit;
  FChecked := Value;
  Stale;
end;

procedure TFlat.SetDetail(const Value: string);
begin
  if Value = FDetail then Exit;
  FDetail := Value;
  Stale;
end;

procedure TFlat.SetCode(const Value: string);
begin
  if Value = FCode then Exit;
  FCode := Value;
  Stale;
end;

procedure TFlat.SetPercent(Value: Integer);
begin
  if Value = FPercent then Exit;
  FPercent := Value;
  Stale;
end;

function TFlat.UseKey(Key: Word): Boolean;
begin
  { With the mouse the focus does not show, and Enter is for the stub. }
  Result := (Key = VK_SPACE) or (Key = VK_RETURN) and (Keyboard or (Kind = fkStub));
  if Result then Click;
end;

procedure TFlat.Press(X, Y: Integer);
begin
  if Kind in [fkTab, fkLang, fkChoice, fkDrop] then
  begin
    { These act at once, as tabs and lists do elsewhere. }
    FPoster.FHeld := nil;
    Click;
    Exit;
  end;
  FDown := True;
  if Kind in [fkPlain, fkQuiet, fkStub] then Stale;
end;

procedure TFlat.Release(X, Y: Integer);
var
  Hit: Boolean;
begin
  Hit := CanFocus and HitTest(X, Y);
  FDown := False;
  if Kind in [fkPlain, fkQuiet, fkStub] then Stale;
  if Hit then Click;
end;

procedure TFlat.DrawStub;
var
  Drop: Double;
  Fill, Ink: TInk;
begin
  Fill := ikCoral;
  Ink := ikInk;
  Drop := 0;
  if not Enabled and (FPercent < 0) then
  begin
    Fill := ikSandDeep;
    Ink := ikSoft;
  end
  else if FHover and Enabled then
  begin
    Drop := Lift;
    if FDown then Drop := 2 else Fill := ikSun;
  end;
  PrintStub(Desk, W, Drop, 0, Fill, Ink, Caption, FDetail, FCode, FPercent, Focused and Keyboard);
end;

procedure TFlat.Draw;
var
  Fill, Edge, Ink: TInk;
  Ring: Boolean;
  Wide, Middle: Double;
  Style: TStyle;
  Second: string;

  procedure Tick(X, Y: Double);
  begin
    EnsureStamps;
    Stamp(Desk, ikInk, TickMask, Px(X), Px(Y));
  end;

begin
  Ring := Focused and Keyboard;
  Middle := Y + H / 2;
  Ink := ikInk;
  case Kind of
    fkStub: DrawStub;
    fkTab:
      begin
        { Navigation tab in the sand top bar: 5u coral bar when active, 5u ink bar on hover. }
        Ink := ikDeep;
        if FChecked or FHover then Ink := ikInk;
        if Ring then Framed(Desk, X + 2, Y + 6, W - 4, H - 12, 4, ikSand, ikLagoonDeep, Thick);
        if FChecked then PrintBlock(Desk, ikCoral, X + 2, Y + H - 5, W - 4, 5, 2)
        else if FHover then PrintBlock(Desk, ikInk, X + 2, Y + H - 5, W - 4, 5, 2);
        Wide := TextWide(tsTab, Caption);
        PrintLine(Desk, tsTab, Ink, X + (W - Wide) / 2, Middle - 12, Caption);
      end;
    fkLang:
      begin
        { Segmented top-bar switch: solid ink when active, foam when inactive, sun on hover. }
        Fill := ikFoam;
        Ink := ikInk;
        Style := tsButton;
        if FChecked then
        begin
          Fill := ikInk;
          Ink := ikFoam;
        end
        else if FHover then Fill := ikSun;
        if Ring then
        begin
          FramedSegment(Desk, X, Y, W, H, 4, Fill, ikInk, Thick, Segment);
          if FChecked then FramedSegment(Desk, X + 3, Y + 3, W - 6, H - 6, 2, Fill, ikSun, Thin, Segment);
        end
        else FramedSegment(Desk, X, Y, W, H, 4, Fill, ikInk, Thin, Segment);
        Wide := TextWide(Style, Caption);
        if Wide > W - 10 then PrintLine(Desk, Style, Ink, X + 5, Middle - 11, Caption, W - 8)
        else PrintLine(Desk, Style, Ink, X + (W - Wide) / 2, Middle - 11, Caption);
      end;
    fkPlain, fkQuiet, fkChoice, fkDrop:
      begin
        Fill := ikInk;
        Edge := ikInk;
        Style := tsButton;
        if Kind in [fkPlain, fkQuiet] then
        begin
          if not Enabled then
          begin
            Fill := ikSandDeep;
            Edge := ikLine;
            Ink := ikSoft;
          end
          else if Kind = fkQuiet then
          begin
            Fill := ikFoam;
            if FDown and FHover then
            begin
              Fill := ikInk;
              Ink := ikFoam;
            end
            else if FHover then Fill := ikSun;
          end
          else
          begin
            Ink := ikFoam;
            if FDown and FHover then Fill := ikLagoonDeep else if FHover then Fill := ikDeep;
            Edge := ikInk;
          end;
        end
        else
        begin
          Fill := ikFoam;
          Style := tsText;
          if FChecked then
          begin
            Fill := ikSun;
            Style := tsStrong;
          end
          else if FHover and Enabled then Fill := ikSand;
          if not Enabled then
          begin
            Edge := ikLine;
            if not FChecked then
            begin
              Fill := ikSandDeep;
              Ink := ikSoft;
            end;
          end;
        end;
        if Ring then
        begin
          if Kind = fkPlain then
          begin
            FramedSegment(Desk, X, Y, W, H, 4, Fill, ikInk, Thick, Segment);
            Framed(Desk, X + 4, Y + 4, W - 8, H - 8, 2, Fill, ikSun, Thin);
          end
          else FramedSegment(Desk, X, Y, W, H, 4, Fill, ikLagoonDeep, Thick, Segment);
        end
        else FramedSegment(Desk, X, Y, W, H, 4, Fill, Edge, Thin, Segment);
        if Kind = fkDrop then
        begin
          PrintLine(Desk, tsText, Ink, X + 12, Middle - 11, Caption, W - 46, FDetail = '');
          Wide := W - 62 - TextWide(tsText, Caption);
          if (FDetail <> '') and (Wide > 50) then
          begin
            Second := Fitting(tsSmall, FDetail, Wide, True);
            { Half a folder's name helps nobody. }
            if ExtractFileName(Second) = ExtractFileName(FDetail) then
            begin
              Wide := TextWide(tsSmall, Second);
              if Enabled then
              begin
                PrintBlock(Desk, ikSand, X + W - 40 - Wide, Middle - 11, Wide + 12, 22, 3);
                PrintLine(Desk, tsSmall, ikDeep, X + W - 34 - Wide, Middle - 9, Second);
              end
              else PrintLine(Desk, tsSmall, ikSoft, X + W - 34 - Wide, Middle - 9, Second);
            end;
          end;
          EnsureStamps;
          if Enabled then Stamp(Desk, ikInk, DropMask, Px(X + W - 18.5), Px(Middle))
          else Stamp(Desk, ikSoft, DropMask, Px(X + W - 18.5), Px(Middle));
        end
        else
        begin
          Wide := TextWide(Style, Caption);
          if Wide > W - 12 then PrintLine(Desk, Style, Ink, X + 6, Middle - 11, Caption, W - 10)
          else PrintLine(Desk, Style, Ink, X + (W - Wide) / 2, Middle - 11, Caption);
        end;
      end;
    fkCheck:
      begin
        Fill := ikFoam;
        Edge := ikInk;
        if not Enabled then
        begin
          Edge := ikLine;
          Ink := ikSoft;
          if FChecked then Fill := ikSun else Fill := ikSandDeep;
        end
        else if FChecked then Fill := ikSun
        else if FHover then Fill := ikSand;
        if Ring then Framed(Desk, X, Middle - 11, 22, 22, 4, Fill, ikLagoonDeep, Thick)
        else Framed(Desk, X + 1, Middle - 10, 20, 20, 4, Fill, Edge, Thin);
        if FChecked then
        begin
          EnsureStamps;
          if Enabled then Tick(X + 6, Middle + 0.5)
          else Stamp(Desk, ikSoft, TickMask, Px(X + 6), Px(Middle + 0.5));
        end;
        PrintLine(Desk, tsText, Ink, X + 32, Middle - 11, Caption, W - 32);
      end;
    fkPick:
      begin
        Fill := ikFoam;
        Edge := ikInk;
        if not Enabled then
        begin
          Edge := ikLine;
          Ink := ikSoft;
          if FChecked then Fill := ikSun else Fill := ikSandDeep;
        end
        else if FChecked then Fill := ikSun
        else if FHover then Fill := ikSand;
        if Ring then Framed(Desk, X, Y, W, H, 4, Fill, ikLagoonDeep, Thick)
        else Framed(Desk, X, Y, W, H, 4, Fill, Edge, Thin);
        EnsureStamps;
        Stamp(Desk, Edge, RadioOuterMask, Px(X + 24), Px(Middle));
        Stamp(Desk, ikFoam, RadioInnerMask, Px(X + 24), Px(Middle));
        if FChecked then
          if Enabled then Stamp(Desk, ikCoral, RadioDotMask, Px(X + 24), Px(Middle))
          else Stamp(Desk, ikSoft, RadioDotMask, Px(X + 24), Px(Middle));
        PrintLine(Desk, tsStrong, Ink, X + 46, Middle - 20, Caption, W - 56);
        if Enabled then PrintLine(Desk, tsSmall, ikDeep, X + 46, Middle + 2, FDetail, W - 56, True)
        else PrintLine(Desk, tsSmall, ikSoft, X + 46, Middle + 2, FDetail, W - 56, True);
      end;
  end;
end;

constructor TRoll.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FItems := TStringList.Create;
  FLines := TStringList.Create;
  FSelected := -1;
  Checked := -1;
  RowHigh := 34;
end;

destructor TRoll.Destroy;
begin
  FItems.Free;
  FLines.Free;
  inherited Destroy;
end;

const
  Rim = 4; { inside a list's frame }
  BarRoom = 14; { for the scroll bar }

procedure TRoll.Place(AX, AY, AW, AH: Double);
var
  I, Before: Integer;
  Rewrap: Boolean;
begin
  Rewrap := (Kind = rkTalk) and ((W <> AW) or (FWrapZoom <> Zoom));
  X := AX;
  Y := AY;
  W := AW;
  H := AH;
  if Kind = rkMenu then SetBounds(Px(X), Px(Y), Px(X + W + MenuShadow) + 1, Px(Y + H + MenuShadow) + 1)
  else SetBounds(Px(X), Px(Y), Px(X + W), Px(Y + H));
  if Rewrap then
  begin
    FWrapZoom := Zoom;
    FLines.Clear;
    for I := 0 to FItems.Count - 1 do
    begin
      Before := FLines.Count;
      Wrap(FItems[I]);
      FItems.Objects[I] := Pointer(FLines.Count - Before);
    end;
    Inc(FVersion);
  end;
  Change(FTop, FSelected);
end;

function TRoll.Count: Integer;
begin
  if Kind = rkTalk then Result := FLines.Count else Result := FItems.Count;
end;

function TRoll.Rows: Integer;
begin
  Result := Trunc((H - 2 * Rim + 0.01) / RowHigh);
  if Result < 1 then Result := 1;
end;

procedure TRoll.Wrap(const Text: string);
var
  Rest: string;
  Avail: Double;
begin
  Avail := W - 2 * Rim - 12 - BarRoom;
  if Avail < 16 then
  begin
    FLines.Add(Text);
    Exit;
  end;
  Rest := Text;
  repeat FLines.Add(CutLine(tsText, Rest, Avail)) until Rest = '';
end;

procedure TRoll.Change(Top, Selected: Integer);
begin
  if Selected >= Count then Selected := Count - 1;
  if Top > Count - Rows then Top := Count - Rows;
  if Top < 0 then Top := 0;
  if (Top = FTop) and (Selected = FSelected) then Exit;
  FTop := Top;
  FSelected := Selected;
  Inc(FVersion);
  Stale;
end;

procedure TRoll.SetItems(List: TStrings);
var
  Former: string;
begin
  if List.Text = FItems.Text then Exit;
  Former := '';
  if (FSelected >= 0) and (FSelected < FItems.Count) then Former := FItems[FSelected];
  FItems.Assign(List);
  Inc(FVersion);
  Change(FTop, FItems.IndexOf(Former));
  Stale;
end;

procedure TRoll.Add(const Text: string);
const
  MaxLines = 500;
var
  Before, OldCount, Evicted, NewTop: Integer;
  AtBottom: Boolean;
begin
  OldCount := FLines.Count;
  AtBottom := (OldCount <= Rows) or (FTop >= OldCount - Rows);
  FItems.Add(Text);
  Before := FLines.Count;
  FWrapZoom := Zoom;
  Wrap(Text);
  FItems.Objects[FItems.Count - 1] := Pointer(FLines.Count - Before);
  Evicted := 0;
  while (FLines.Count > MaxLines) and (FItems.Count > 1) do
  begin
    Before := Integer(FItems.Objects[0]);
    if Before < 1 then Before := 1;
    FItems.Delete(0);
    while (Before > 0) and (FLines.Count > 0) do
    begin
      FLines.Delete(0);
      Dec(Before);
      Inc(Evicted);
    end;
  end;
  Inc(FVersion);
  if AtBottom then NewTop := FLines.Count
  else
  begin
    NewTop := FTop - Evicted;
    if NewTop < 0 then NewTop := 0;
  end;
  Change(NewTop, FSelected);
  Stale;
end;

procedure TRoll.Clear;
begin
  FItems.Clear;
  FLines.Clear;
  Inc(FVersion);
  Change(0, -1);
  Stale;
end;

function TRoll.HitTest(X, Y: Integer): Boolean;
begin
  Result := PtInRect(Rect(Px(Self.X), Px(Self.Y), Px(Self.X + W), Px(Self.Y + H)), Point(X, Y));
end;

function TRoll.RowAt(X, Y: Integer): Integer;
var
  RightEdge, BoxBottom: Integer;
begin
  Result := -1;
  BoxBottom := Px(Self.Y + H);
  RightEdge := Px(Self.X + W);
  Dec(Y, FBounds.Top);
  if Count > Rows then Dec(RightEdge, Round(BarRoom * Zoom));
  if (X < FBounds.Left) or (X >= RightEdge) or (Y < Rim * Zoom) or (Y >= BoxBottom - FBounds.Top - Rim * Zoom) then
    Exit;
  Result := FTop + Trunc((Y / Zoom - Rim) / RowHigh);
  if (Result >= Count) or (Result >= FTop + Rows) then Result := -1;
end;

procedure TRoll.ThumbMetrics(out Top_, High_: Double);
var
  Track: Double;
begin
  Track := H - 2 * Rim;
  if Count <= Rows then
  begin
    Top_ := Y + Rim;
    High_ := Track;
    Exit;
  end;
  High_ := Track * Rows / Count;
  if High_ < 16 then High_ := 16;
  if High_ > Track then High_ := Track;
  Top_ := Y + Rim + (Track - High_) * FTop / (Count - Rows);
end;

function TRoll.UseKey(Key: Word): Boolean;
var
  Row: Integer;
begin
  Result := True;
  Row := FSelected;
  case Key of
    VK_UP: Dec(Row);
    VK_DOWN: Inc(Row);
    VK_PRIOR: Dec(Row, Rows);
    VK_NEXT: Inc(Row, Rows);
    VK_HOME: Row := 0;
    VK_END: Row := Count - 1;
    VK_RETURN, VK_SPACE:
      begin
        Result := (FSelected >= 0) and (Kind <> rkTalk);
        if Result and Assigned(FOnPick) then FOnPick(Self);
        Exit;
      end;
    VK_ESCAPE, VK_TAB:
      if Kind = rkMenu then
      begin
        if Assigned(FOnPick) then FOnPick(nil);
        Exit;
      end
      else Result := False;
  else
    Result := False;
  end;
  if not Result then Exit;
  if Kind = rkTalk then
  begin
    { Nothing to select: the keys scroll. }
    if Key in [VK_HOME, VK_END] then Change(Row, -1) else Change(FTop + Row - FSelected, -1);
    Exit;
  end;
  if Row < 0 then Row := 0;
  Choose(Row);
end;

{ Selects the row and shows it. }
procedure TRoll.Choose(Row: Integer);
begin
  if Row >= Count then Row := Count - 1;
  if Row < FTop then Change(Row, Row)
  else if Row >= FTop + Rows then Change(Row - Rows + 1, Row)
  else Change(FTop, Row);
end;

procedure TRoll.Drag(Y: Integer);
var
  Track, Top_, High_, Pos_: Double;
begin
  if Count <= Rows then Exit;
  ThumbMetrics(Top_, High_);
  Track := H - 2 * Rim - High_;
  if Track <= 0 then Exit;
  Pos_ := (Y - FBounds.Top) / Zoom - Rim - FDragOffset;
  Change(Round(Pos_ / Track * (Count - Rows)), FSelected);
end;

procedure TRoll.Press(X, Y: Integer);
var
  Top_, High_, LocalY: Double;
begin
  FDragging := (Count > Rows) and (X >= Px(Self.X + W) - Round(BarRoom * Zoom));
  if FDragging then
  begin
    ThumbMetrics(Top_, High_);
    LocalY := (Y - FBounds.Top) / Zoom + Self.Y;
    if (LocalY >= Top_) and (LocalY <= Top_ + High_) then FDragOffset := LocalY - Top_
    else
    begin
      FDragOffset := High_ / 2;
      Drag(Y);
    end;
  end;
end;

procedure TRoll.Slide(X, Y: Integer);
var
  Row: Integer;
begin
  if FDragging then Drag(Y)
  else if Kind <> rkTalk then
  begin
    Row := RowAt(X, Y);
    if (Kind <> rkMenu) or (Row >= 0) then Change(FTop, Row);
  end;
end;

procedure TRoll.Release(X, Y: Integer);
var
  Row: Integer;
begin
  if FDragging then FDragging := False
  else if CanFocus and (Kind <> rkTalk) then
  begin
    Row := RowAt(X, Y);
    if Row >= 0 then
    begin
      Change(FTop, Row);
      if Assigned(FOnPick) then FOnPick(Self);
    end;
  end;
end;

procedure TRoll.Leave;
begin
  if Kind = rkRows then Change(FTop, -1);
end;

procedure TRoll.Scroll(Rows: Integer);
begin
  Change(FTop + Rows, FSelected);
end;

procedure TRoll.Draw;
var
  I, Tab, Tab2: Integer;
  Top_, Room, Second, High_, Avail: Double;
  First, Rest, RowAction: string;
  Soft: TInk;
begin
  if Kind = rkMenu then
  begin
    Pen.Clear;
    Pen.Turn := Scaled(Zoom);
    Pen.Box(X + MenuShadow, Y + MenuShadow, W, H, 4);
    Pen.Draw(Desk, ikInk, ShadowAlpha);
    Pen.Turn := NoTurn;
    Framed(Desk, X, Y, W, H, 4, ikFoam, ikInk, Thick);
  end
  else if Focused and Keyboard then Framed(Desk, X, Y, W, H, 4, ikFoam, ikLagoonDeep, Thick)
  else Framed(Desk, X, Y, W, H, 4, ikFoam, ikInk, Thin);
  if (Count = 0) and (Cue <> '') then PrintBox(Desk, tsText, ikSoft, X + Rim + 10, Y + Rim + 6, W - 2 * Rim - 20, Cue);
  Room := W - 2 * Rim;
  if Count > Rows then Room := Room - BarRoom + Rim;
  for I := FTop to FTop + Rows - 1 do
  begin
    if I >= Count then Break;
    Top_ := Y + Rim + (I - FTop) * RowHigh;
    if Kind = rkTalk then
    begin
      PrintLine(Desk, tsText, ikInk, X + Rim + 8, Top_ + (RowHigh - 22) / 2, FLines[I], Room - 12);
      Continue;
    end;
    Soft := ikSoft;
    if I = FSelected then
    begin
      Soft := ikInk;
      PrintBlock(Desk, ikSun, X + Rim, Top_, Room, RowHigh, 2);
    end;
    First := FItems[I];
    Rest := '';
    RowAction := Action;
    Tab := Pos(#9, First);
    if Tab > 0 then
    begin
      Rest := Copy(First, Tab + 1, MaxInt);
      SetLength(First, Tab - 1);
      Tab2 := Pos(#9, Rest);
      if Tab2 > 0 then
      begin
        RowAction := Copy(Rest, Tab2 + 1, MaxInt);
        SetLength(Rest, Tab2 - 1);
      end;
    end;
    if Kind = rkMenu then
    begin
      if I = Checked then
      begin
        EnsureStamps;
        Stamp(Desk, ikCoral, MenuDotMask, Px(X + Rim + 12), Px(Top_ + RowHigh / 2));
      end;
      PrintLine(Desk, tsText, ikInk, X + Rim + 26, Top_ + RowHigh / 2 - 11, First, Room - 34, Rest = '');
      if Rest = '' then Continue;
      { A path gets what is left. }
      Avail := Room - 58 - TextWide(tsText, First);
      if Avail > 50 then
      begin
        Rest := Fitting(tsSmall, Rest, Avail, True);
        PrintLine(Desk, tsSmall, Soft, X + Rim + Room - 12 - TextWide(tsSmall, Rest), Top_ + RowHigh / 2 - 9, Rest);
      end;
    end
    else
    begin
      { A lobby: its host, the address, and what a click does. }
      if RowAction <> '' then Second := TextWide(tsStrong, RowAction) else Second := 0;
      Avail := Room - 24;
      if Second > 0 then Avail := Avail - Second - 14;
      PrintLine(Desk, tsStrong, ikInk, X + Rim + 10, Top_ + RowHigh / 2 - 19, First, Avail);
      PrintLine(Desk, tsSmall, Soft, X + Rim + 10, Top_ + RowHigh / 2 + 2, Rest, Avail);
      if RowAction <> '' then
        PrintLine(Desk, tsStrong, ikInk, X + Rim + Room - Second - 12, Top_ + RowHigh / 2 - 11, RowAction);
    end;
  end;
  if Count > Rows then
  begin
    ThumbMetrics(Top_, High_);
    PrintBlock(Desk, ikDeep, X + W - 10, Top_, 5, High_, 2.5);
  end;
end;

const
  FieldLeft = 11;

procedure TField.Place(AX, AY, AW, AH: Double);
begin
  inherited Place(AX, AY, AW, AH);
  if Focused then FPoster.PositionEditor(Self);
end;

procedure TField.SetText(const Value: string);
begin
  if Value = FText then Exit;
  FText := Value;
  Stale;
  if not Focused then Exit;
  FPoster.FEditor.FLoading := True;
  FPoster.FEditor.Text := Value;
  FPoster.FEditor.FLoading := False;
end;

function TField.UseKey(Key: Word): Boolean;
begin
  { Other keys go to the editor, and Enter never to the stub. }
  if Key = VK_ESCAPE then
  begin
    FPoster.Focus := nil;
    Result := True;
    Exit;
  end;
  Result := Key = VK_RETURN;
  if Result and Assigned(FOnEnter) then FOnEnter(Self);
end;

procedure TField.Draw;
var
  Ink: TInk;
begin
  if Focused then
  begin
    if Keyboard then Framed(Desk, X, Y, W, H, 4, ikFoam, ikLagoonDeep, Thick)
    else Framed(Desk, X, Y, W, H, 4, ikFoam, ikInk, Thick);
    Exit;
  end;
  if Enabled then Framed(Desk, X, Y, W, H, 4, ikFoam, ikInk, Thin)
  else Framed(Desk, X, Y, W, H, 4, ikSandDeep, ikLine, Thin);
  Ink := ikInk;
  if not Enabled or (FText = '') then Ink := ikSoft;
  if FText = '' then PrintLine(Desk, tsText, Ink, X + FieldLeft, Y + H / 2 - 11, Cue, W - 2 * FieldLeft, Path)
  else PrintLine(Desk, tsText, Ink, X + FieldLeft, Y + H / 2 - 11, FText, W - 2 * FieldLeft, Path);
end;

procedure TEditor.Change;
begin
  inherited Change;
  if FLoading or (Field = nil) then Exit;
  Field.FText := Text;
  if Assigned(Field.FOnChange) then Field.FOnChange(Field);
end;

procedure TEditor.Click;
begin
  inherited Click;
  if (Field <> nil) and Field.Whole then SelectAll;
end;

procedure TEditor.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if (Shift = [ssCtrl]) and (Key = Ord('A')) then
  begin
    SelectAll;
    Key := 0;
    Exit;
  end;
  if (Shift = []) and (Key in [VK_UP, VK_DOWN]) and (Parent is TPoster) then
  begin
    Keyboard := True;
    TPoster(Parent).Step(Key = VK_DOWN);
    TPoster(Parent).Present;
    Key := 0;
    Exit;
  end;
  inherited KeyDown(Key, Shift);
end;

procedure TEditor.KeyPress(var Key: Char);
const
  CtrlAChar = #1;
  EscapeChar = #27;
begin
  if Key in [CtrlAChar, EscapeChar] then
  begin
    Key := #0;
    Exit;
  end;
  inherited KeyPress(Key);
end;

constructor TPoster.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  FItems := TList.Create;
  inherited CreateNew(AOwner, Dummy);
  ControlStyle := ControlStyle - [csDoubleClicks] + [csOpaque];
  FEditor := TEditor.Create(Self);
  FEditor.Visible := False;
  FEditor.Parent := Self;
  FEditor.BorderStyle := bsNone;
  FEditor.Color := clWhite;
end;

destructor TPoster.Destroy;
begin
  FAsked := True;
  inherited Destroy;
  FItems.Free;
  FreeAndNil(Stage);
  FreeAndNil(Desk);
end;

procedure TPoster.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.WindowClass.Style := Params.WindowClass.Style or CS_OWNDC;
end;

procedure TPoster.CreateWnd;
begin
  inherited CreateWnd;
  FDC := GetDC(Handle);
end;

procedure TPoster.DestroyWnd;
begin
  if FDC <> 0 then
  begin
    ReleaseDC(Handle, FDC);
    FDC := 0;
  end;
  FAsked := False;
  FTracking := False;
  FPainted := False;
  inherited DestroyWnd;
end;

function TPoster.BeginModal: Integer;
begin
  Present;
  Result := FInputDepth;
  FInputDepth := 0;
end;

procedure TPoster.EndModal(Saved: Integer);
begin
  FInputDepth := Saved;
  if (FInputDepth = 0) and ((FAreaCount > 0) or FPageStale) then AskToShow;
end;

function TPoster.TryFastPage(var FastArea: TRect): Boolean;
begin
  Result := False;
end;

procedure TPoster.AfterPageRender(const Area: TRect);
begin
end;

procedure TPoster.EnsureStage(const Area: TRect);
begin
end;

procedure TPoster.CaptureAreaClean(Target: TSheet; const Area: TRect);
var
  Hit, SavedClip: TRect;
  HadHover: Boolean;

  procedure RedrawHit;
  var
    J: Integer;
    Item, Last: TItem;
    Dummy: TRect;
  begin
    EnsureStage(Hit);
    Desk.Take(Stage, Hit);
    Desk.Clip := Hit;
    Last := nil;
    if Keyboard then Last := Focus;
    for J := 0 to FItems.Count - 1 do
    begin
      Item := TItem(FItems[J]);
      if (Item <> Last) and (Item <> Opened) and Item.Visible and IntersectRect(Dummy, Item.FBounds, Hit) then
        Item.Draw;
    end;
    if (Last <> nil) and Last.Visible and IntersectRect(Dummy, Last.FBounds, Hit) then Last.Draw;
    if (Opened <> nil) and Opened.Visible and IntersectRect(Dummy, Opened.FBounds, Hit) then Opened.Draw;
  end;

begin
  SavedClip := Desk.Clip;
  HadHover := (FOver <> nil) and FOver.Visible and FOver.FHover and IntersectRect(Hit, FOver.FBounds, Area);
  if HadHover then
  begin
    FOver.FHover := False;
    RedrawHit;
  end;
  Target.TakeFrom(Desk, Area, 0, 0);
  if HadHover then
  begin
    FOver.FHover := True;
    RedrawHit;
  end;
  Desk.Clip := SavedClip;
end;

procedure TPoster.Resized(Width, Height: Integer);
var
  SelStart, SelLen: Integer;
begin
  ClearFlatCaches;
  FreeAndNil(Stage);
  FreeAndNil(Desk);
  Stage := TSheet.Create(Width, Height);
  Desk := TSheet.Create(Width, Height);
  FPainted := False;
  FAreaCount := 0;
  Mark(Rect(0, 0, Width, Height));
  FPageStale := True;
  if Focus is TField then
  begin
    SelStart := FEditor.SelStart;
    SelLen := FEditor.SelLength;
    PositionEditor(TField(FFocus));
    FEditor.SelStart := SelStart;
    FEditor.SelLength := SelLen;
  end;
  if HandleAllocated then InvalidateRect(Handle, nil, False);
end;

procedure TPoster.AskToShow;
begin
  { Whatever changes it, a job or a click, the window follows at once. Clicks and keys do not wait for the message. }
  if FAsked or (FInputDepth > 0) or not FPainted then Exit;
  FAsked := True;
  PostMessage(Handle, WM_SHOW_, 0, 0);
end;

procedure TPoster.WMShow(var Msg: TMessage);
begin
  FAsked := False;
  Present;
end;

procedure TPoster.Redraw;
begin
  FPageStale := True;
  AskToShow;
end;

{ Areas that meet become one. }
procedure TPoster.Mark(const Area: TRect);
var
  I: Integer;
  Whole, Common: TRect;
begin
  if IsRectEmpty(Area) then Exit;
  Whole := Area;
  I := 0;
  while I < FAreaCount do
    if IntersectRect(Common, FAreas[I], Whole) or (FAreaCount = High(FAreas) + 1) then
    begin
      UnionRect(Whole, FAreas[I], Whole);
      Dec(FAreaCount);
      FAreas[I] := FAreas[FAreaCount];
      I := 0;
    end
    else Inc(I);
  FAreas[FAreaCount] := Whole;
  Inc(FAreaCount);
  AskToShow;
end;

{ Brings Desk up to date and notes the areas to blit. }
procedure TPoster.Render;
var
  I, J: Integer;
  Area, Common_, FastArea, Sub: TRect;
  Last: TItem;
  DidFast: Boolean;

  procedure Show_(Item: TItem);
  begin
    if (Item <> nil) and Item.Visible and IntersectRect(Common_, Item.FBounds, Area) then Item.Draw;
  end;

  procedure RedrawPatch(const Patch: TRect);
  var
    K: Integer;
    Item: TItem;
    Dummy: TRect;
  begin
    EnsureStage(Patch);
    Desk.Take(Stage, Patch);
    Desk.Clip := Patch;
    for K := 0 to FItems.Count - 1 do
    begin
      Item := TItem(FItems[K]);
      if (Item <> Last) and (Item <> Opened) and Item.Visible and IntersectRect(Dummy, Item.FBounds, Patch) then
        Item.Draw;
    end;
    if (Last <> nil) and Last.Visible and IntersectRect(Dummy, Last.FBounds, Patch) then Last.Draw;
    if (Opened <> nil) and Opened.Visible and IntersectRect(Dummy, Opened.FBounds, Patch) then Opened.Draw;
  end;

  procedure AddChange(const R: TRect);
  begin
    if IsRectEmpty(R) then Exit;
    if FChangeCount <= High(FChanges) then
    begin
      FChanges[FChangeCount] := R;
      Inc(FChangeCount);
    end
    else UnionRect(FChanges[High(FChanges)], FChanges[High(FChanges)], R);
  end;

  function Covered(const Inner, Outer: TRect): Boolean;
  begin
    Result := (Inner.Left >= Outer.Left) and (Inner.Top >= Outer.Top) and
      (Inner.Right <= Outer.Right) and (Inner.Bottom <= Outer.Bottom);
  end;

begin
  Track;
  FNeedCapture := False;
  DidFast := False;
  FastArea := Rect(0, 0, 0, 0);
  Last := nil;
  if Keyboard then Last := Focus;
  if FPageStale then
  begin
    FPageStale := False;
    if TryFastPage(FastArea) then
    begin
      DidFast := True;
      FastArea := Common(FastArea, Rect(0, 0, Desk.Width, Desk.Height));
      if not IsRectEmpty(FastArea) then
      begin
        Area := FastArea;
        if (FOver <> nil) and FOver.Visible and IntersectRect(Sub, FOver.FBounds, Area) then
          RedrawPatch(Sub);
        if (Last <> nil) and Last.Visible and IntersectRect(Sub, Last.FBounds, Area) then
          RedrawPatch(Sub);
        Desk.Clip := Area;
        Show_(Opened);
      end;
    end
    else
    begin
      FNeedCapture := True;
      Compose;
      Mark(PageArea);
    end;
  end;
  FChangeCount := 0;
  if DidFast and not IsRectEmpty(FastArea) then AddChange(FastArea);
  for I := 0 to FAreaCount - 1 do
  begin
    IntersectRect(Area, FAreas[I], Rect(0, 0, Desk.Width, Desk.Height));
    if IsRectEmpty(Area) then Continue;
    if DidFast and Covered(Area, FastArea) then Continue;
    EnsureStage(Area);
    Desk.Take(Stage, Area);
    Desk.Clip := Area;
    for J := 0 to FItems.Count - 1 do
      if (FItems[J] <> Last) and (FItems[J] <> Opened) then Show_(TItem(FItems[J]));
    { Its ring lies on its neighbors. }
    Show_(Last);
    Show_(Opened);
    AddChange(Area);
  end;
  FAreaCount := 0;
  if FChangeCount > 0 then Inc(FPasses);
end;

procedure TPoster.Present;
var
  DC: HDC;
  I: Integer;
begin
  if not FPainted then Exit;
  Render;
  if FChangeCount > 0 then
  begin
    DC := FDC;
    if DC = 0 then DC := GetDC(Handle);
    for I := 0 to FChangeCount - 1 do
      with FChanges[I] do
        BitBlt(DC, Left, Top, Right - Left, Bottom - Top, Desk.DC, Left, Top, SRCCOPY);
    if FDC = 0 then ReleaseDC(Handle, DC);
  end;
  { Capture the rendered pass into cache after pixels are already on screen. }
  if FNeedCapture then
  begin
    FNeedCapture := False;
    AfterPageRender(PageArea);
  end;
end;

procedure TPoster.WMPaint(var Msg: TWMPaint);
var
  Info: TPaintStruct;
  DC: HDC;
  I: Integer;
begin
  if Desk <> nil then
  begin
    Render;
    if FPainted then
      for I := 0 to FChangeCount - 1 do InvalidateRect(Handle, @FChanges[I], False);
  end;
  DC := BeginPaint(Handle, Info);
  if Desk <> nil then
  begin
    FPainted := True;
    with Info.rcPaint do BitBlt(DC, Left, Top, Right - Left, Bottom - Top, Desk.DC, Left, Top, SRCCOPY);
    if FNeedCapture then
    begin
      FNeedCapture := False;
      AfterPageRender(PageArea);
    end;
  end;
  EndPaint(Handle, Info);
end;

procedure TPoster.WMEraseBkgnd(var Msg: TMessage);
begin
  Msg.Result := 1;
end;

function TPoster.ItemAt(X, Y: Integer): TItem;
var
  I: Integer;
begin
  Result := Opened;
  if (Opened <> nil) and Opened.HitTest(X, Y) then Exit;
  for I := FItems.Count - 1 downto 0 do
  begin
    Result := TItem(FItems[I]);
    if Result.Visible and Result.HitTest(X, Y) then Exit;
  end;
  Result := nil;
end;

{ Tells the items where the mouse is. It may stand still while the page below it changes. }
procedure TPoster.Track;
var
  Item: TItem;
  Tracking: TTrackMouseEvent;
begin
  Item := nil;
  if FInside then Item := ItemAt(FMouse.X, FMouse.Y);
  if (Item <> nil) and (not Item.Enabled or (Opened <> nil) and (Item <> Opened)) or (FHeld <> nil) and
    (Item <> FHeld) then
    Item := nil;
  if Item = FOver then Exit;
  if FOver <> nil then
  begin
    FOver.FHover := False;
    FOver.Stale;
    FOver.Leave;
  end;
  FOver := Item;
  if Item is TField then Cursor := crIBeam
  else if (Item is TFlat) or ((Item is TRoll) and (TRoll(Item).Kind <> rkTalk)) then Cursor := crHandPoint
  else Cursor := crDefault;
  if Item = nil then Exit;
  Item.FHover := True;
  Item.Stale;
  { Wine looks at the mouse again and again to answer this, so only when something has to change on leaving. }
  if not FTracking and HandleAllocated then
  begin
    FTracking := True;
    Tracking.cbSize := SizeOf(Tracking);
    Tracking.dwFlags := TME_LEAVE;
    Tracking.hwndTrack := Handle;
    Tracking.dwHoverTime := 0;
    TrackMouseEvent(Tracking);
  end;
end;

procedure TPoster.CancelCapture;
begin
  if FHeld = nil then Exit;
  if FHeld is TFlat then TFlat(FHeld).FDown := False
  else if FHeld is TRoll then TRoll(FHeld).FDragging := False;
  FHeld.Stale;
  FHeld := nil;
  MouseCapture := False;
end;

procedure TPoster.WMMouseLeave(var Msg: TMessage);
begin
  FInside := False;
  FTracking := False;
  Present;
end;

procedure TPoster.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  Inc(FInputDepth);
  try
    FMouse := Point(X, Y);
    FInside := True;
    Track;
    if FHeld <> nil then FHeld.Slide(X, Y) else if FOver <> nil then FOver.Slide(X, Y);
    Present;
  finally
    Dec(FInputDepth);
    if (FInputDepth = 0) and ((FAreaCount > 0) or FPageStale) then AskToShow;
  end;
end;

procedure TPoster.LeaveMenu;
begin
  if (Opened <> nil) and Assigned(Opened.FOnPick) then Opened.FOnPick(nil);
end;

procedure TPoster.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Item, Button_: TItem;
  EX, EY: Integer;
  WasFocused: Boolean;
begin
  inherited MouseDown(Button, Shift, X, Y);
  Inc(FInputDepth);
  try
    FMouse := Point(X, Y);
    if Keyboard then
    begin
      Keyboard := False;
      if FFocus <> nil then FFocus.Stale;
    end;
    Item := ItemAt(X, Y);
    if (Opened <> nil) and (Item <> Opened) then
    begin
      { A click beside the menu does what it does without one, but the menu's button only closes it. }
      Button_ := Opener;
      LeaveMenu;
      if Item = Button_ then Item := nil;
    end;
    if (Item <> nil) and not Item.Enabled then Item := nil;
    if (Item is TField) and (Button in [mbLeft, mbRight]) then
    begin
      MouseCapture := False;
      WasFocused := FFocus = Item;
      Focus := Item;
      Present;
      if Button = mbRight then Exit;
      { The editor goes on with this left click. }
      EX := X - FEditor.Left;
      EY := Y - FEditor.Top;
      if EX < 0 then EX := 0 else if EX >= FEditor.Width then EX := FEditor.Width - 1;
      if EY < 0 then EY := 0 else if EY >= FEditor.Height then EY := FEditor.Height - 1;
      if TField(Item).Whole then FEditor.SelectAll
      else if not WasFocused or ((X >= FEditor.Left) and (X < FEditor.Left + FEditor.Width) and
        (Y >= FEditor.Top) and (Y < FEditor.Top + FEditor.Height)) then
        FEditor.Perform(WM_LBUTTONDOWN, MK_LBUTTON, MakeLong(Word(EX), Word(EY)));
      Exit;
    end;
    if (Item = nil) and (FFocus is TField) then Focus := nil;
    if (Item <> nil) and (Button = mbLeft) then
    begin
      if Item <> Opened then Focus := Item;
      FHeld := Item;
      Item.Press(X, Y);
    end;
    Present;
  finally
    Dec(FInputDepth);
    if (FInputDepth = 0) and ((FAreaCount > 0) or FPageStale) then AskToShow;
  end;
end;

procedure TPoster.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Item: TItem;
begin
  inherited MouseUp(Button, Shift, X, Y);
  Item := FHeld;
  if (Button <> mbLeft) or (Item = nil) then Exit;
  Inc(FInputDepth);
  try
    FHeld := nil;
    Item.Release(X, Y);
    Present;
  finally
    Dec(FInputDepth);
    if (FInputDepth = 0) and ((FAreaCount > 0) or FPageStale) then AskToShow;
  end;
end;

function TPoster.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  Item: TItem;
  ClientPos: TPoint;
  Steps: Integer;
begin
  Inc(FInputDepth);
  try
    if Opened <> nil then Item := Opened
    else
    begin
      ClientPos := ScreenToClient(MousePos);
      Item := ItemAt(ClientPos.X, ClientPos.Y);
      if (Item = nil) or not Item.Enabled then Item := FOver;
    end;
    if Item <> FWheelTarget then
    begin
      FWheelTarget := Item;
      FWheelRemainder := 0;
    end;
    if ((FWheelRemainder > 0) and (WheelDelta < 0)) or ((FWheelRemainder < 0) and (WheelDelta > 0)) then
      FWheelRemainder := 0;
    Inc(FWheelRemainder, WheelDelta);
    Steps := -3 * FWheelRemainder div WHEEL_DELTA;
    if Steps <> 0 then
    begin
      Dec(FWheelRemainder, -Steps * WHEEL_DELTA div 3);
      if Item <> nil then
      begin
        Item.Scroll(Steps);
        if FInside and (Item is TRoll) and (TRoll(Item).Kind <> rkTalk) then
          Item.Slide(FMouse.X, FMouse.Y);
      end;
    end;
    Present;
  finally
    Dec(FInputDepth);
    if (FInputDepth = 0) and ((FAreaCount > 0) or FPageStale) then AskToShow;
  end;
  Result := True;
end;

procedure TPoster.WMActivate(var Msg: TWMActivate);
begin
  inherited;
  if (Msg.Active <> WA_INACTIVE) or (csDestroying in ComponentState) then Exit;
  LeaveMenu;
  CancelCapture;
  FInside := False;
  FTracking := False;
  Present;
end;

procedure TPoster.WMCancelMode(var Msg: TMessage);
begin
  inherited;
  LeaveMenu;
  CancelCapture;
  Present;
end;

procedure TPoster.WMLButtonUp(var Msg: TWMLButtonUp);
begin
  FReleasing := True;
  try
    inherited;
  finally
    FReleasing := False;
  end;
end;

procedure TPoster.WMCaptureChanged(var Msg: TMessage);
begin
  inherited;
  if not FReleasing and (FHeld <> nil) and (HWND(Msg.LParam) <> Handle) then
  begin
    CancelCapture;
    Present;
  end;
end;

procedure TPoster.WMNcButtonDown(var Msg: TMessage);
begin
  if Opened <> nil then
  begin
    LeaveMenu;
    Present;
  end;
  inherited;
end;

procedure TPoster.WMNcRButtonDown(var Msg: TMessage);
begin
  if Opened <> nil then
  begin
    LeaveMenu;
    Present;
  end;
  inherited;
end;

procedure TPoster.WMContextMenu(var Msg: TWMContextMenu);
var
  P: TPoint;
begin
  if (FFocus is TField) and FEditor.Visible then
  begin
    P := ScreenToClient(SmallPointToPoint(Msg.Pos));
    if PtInRect(FFocus.FBounds, P) then
    begin
      FEditor.Perform(WM_CONTEXTMENU, FEditor.Handle, MakeLong(Word(Msg.XPos), Word(Msg.YPos)));
      Exit;
    end;
  end;
  inherited;
end;

procedure TPoster.WMSysCommand(var Msg: TWMSysCommand);
begin
  if Opened <> nil then
  begin
    LeaveMenu;
    Present;
  end;
  inherited;
end;

{ An item that went away or is disabled loses the focus. }
function TPoster.GetFocus: TItem;
begin
  if (FFocus <> nil) and not FFocus.CanFocus then SetFocus_(nil);
  Result := FFocus;
end;

procedure TPoster.SetFocus_(Item: TItem);
begin
  if (Item <> nil) and not Item.CanFocus then Exit;
  if Item <> FFocus then
  begin
    if (FFocus <> nil) and (Keyboard or (FFocus is TField)) then FFocus.Stale;
    if FFocus is TField then StopEditing;
    FFocus := Item;
    if (Item <> nil) and (Keyboard or (Item is TField)) then Item.Stale;
  end;
  if Item is TField then Edit(TField(Item));
end;

procedure TPoster.StopEditing;
var
  P: TPoint;
begin
  FEditor.Field := nil;
  ActiveControl := nil;
  FEditor.Visible := False;
  if HandleAllocated and GetCursorPos(P) and (WindowFromPoint(P) = Handle) then
  begin
    P := ScreenToClient(P);
    if PtInRect(ClientRect, P) then
    begin
      FInside := True;
      FMouse := P;
    end;
  end;
end;

procedure TPoster.PositionEditor(Field: TField);
const
  EM_SETMARGINS = $00D3;
  EC_LEFTMARGIN = 1;
  EC_RIGHTMARGIN = 2;
var
  EditH, EditTop: Integer;
begin
  FEditor.Font.Height := -TextHeight(tsText);
  EditH := Px(23);
  EditTop := Px(Field.Y) + (Px(Field.H) - EditH) div 2 - 1;
  FEditor.SetBounds(Px(Field.X + FieldLeft), EditTop, Px(Field.W - 2 * FieldLeft), EditH);
  if FEditor.HandleAllocated then SendMessage(FEditor.Handle, EM_SETMARGINS, EC_LEFTMARGIN or EC_RIGHTMARGIN, 0);
end;

procedure TPoster.Edit(Field: TField);
const
  EM_SETCUEBANNER = $1501;
var
  WideCue: WideString;
begin
  if FEditor.Field = Field then Exit;
  FEditor.FLoading := True;
  PositionEditor(Field);
  FEditor.MaxLength := Field.MaxLength;
  FEditor.Text := Field.Text;
  FEditor.FLoading := False;
  FEditor.Field := Field;
  FEditor.Visible := True;
  PositionEditor(Field);
  if FEditor.HandleAllocated then
  begin
    WideCue := Field.Cue;
    SendMessageW(FEditor.Handle, EM_SETCUEBANNER, 1, Integer(PWideChar(WideCue)));
  end;
  if FEditor.CanFocus then FEditor.SetFocus;
  FEditor.SelectAll;
end;

procedure TPoster.Reorder(Item, Next: TItem);
begin
  FItems.Remove(Item);
  FItems.Insert(FItems.IndexOf(Next), Item);
end;

procedure TPoster.Step(Forward_: Boolean);
var
  I, At: Integer;
begin
  At := FItems.IndexOf(Focus);
  if (At < 0) and not Forward_ then At := 0;
  for I := 1 to FItems.Count do
  begin
    if Forward_ then Inc(At) else Dec(At);
    if At = FItems.Count then At := 0;
    if At < 0 then At := FItems.Count - 1;
    if not TItem(FItems[At]).CanFocus then Continue;
    Focus := TItem(FItems[At]);
    Exit;
  end;
end;

function TPoster.UseKey(Key: Word): Boolean;
begin
  Result := True;
  if not Keyboard and (Key in [VK_TAB, VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN]) then
  begin
    Keyboard := True;
    if FFocus <> nil then FFocus.Stale;
  end;
  if Opened <> nil then
  begin
    Opened.UseKey(Key);
    Exit;
  end;
  if (Focus <> nil) and Focus.UseKey(Key) then Exit;
  case Key of
    VK_TAB: Step(GetKeyState(VK_SHIFT) >= 0);
    VK_RIGHT, VK_DOWN: Step(True);
    VK_LEFT, VK_UP: Step(False);
  else
    Result := False;
  end;
end;

procedure TPoster.CMDialogKey(var Msg: TCMDialogKey);
begin
  Inc(FInputDepth);
  try
    Msg.Result := Ord(UseKey(Msg.CharCode));
    Present;
  finally
    Dec(FInputDepth);
    if (FInputDepth = 0) and ((FAreaCount > 0) or FPageStale) then AskToShow;
  end;
end;

{ The keys that are no dialog keys. The editor has its own use for them. }
procedure TPoster.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  Inc(FInputDepth);
  try
    if not (Key in [VK_TAB, VK_RETURN, VK_ESCAPE, VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN]) then UseKey(Key);
    Present;
  finally
    Dec(FInputDepth);
    if (FInputDepth = 0) and ((FAreaCount > 0) or FPageStale) then AskToShow;
  end;
end;

constructor TPainter.Create(Width, Height: Integer);
begin
  FWidth := Width;
  FHeight := Height;
  inherited Create(False);
end;

procedure TPainter.Execute;
var
  Picture: TJPEGImage;
  Bitmap: TBitmap;
  Stream: TResourceStream;
  Art, Target: TSheet;
  Wide: Boolean;
  X, Y: Integer;
  Row: PChar;
  Dst: ^TInk;
begin
  Stream := nil;
  Art := nil;
  Picture := nil;
  Bitmap := nil;
  try
    try
      Scene := TSheet.CreateRaw(FWidth, FHeight);
      Stream := TResourceStream.Create(HInstance, 'SCENE', RT_RCDATA);
      Picture := TJPEGImage.Create;
      { It is stored at twice the size of a small screen's window. }
      if Zoom <= 1 then Picture.Scale := jsHalf;
      Picture.LoadFromStream(Stream);
      Bitmap := TBitmap.Create;
      Bitmap.Assign(Picture);
      Bitmap.PixelFormat := pf24bit;
      if (Bitmap.Width = FWidth) and (Bitmap.Height = FHeight) then Target := Scene
      else
      begin
        Art := TSheet.CreateRaw(Bitmap.Width, Bitmap.Height);
        Target := Art;
      end;
      for Y := 0 to Target.Height - 1 do
      begin
        Row := Bitmap.ScanLine[Y];
        Dst := @Target.Inks^[Y * Target.Width];
        for X := 0 to Target.Width - 1 do
        begin
          Dst^ := Ord(Row[2]) shl 16 or Ord(Row[1]) shl 8 or Ord(Row[0]);
          Inc(Row, 3);
          Inc(Dst);
        end;
      end;
      if Art <> nil then Scene.Fit(Art);
      { Warm sand navigation bar aligned with the state machine atlas and free data site. }
      Scene.Fill(Rect(0, 0, FWidth, Px(HeaderHigh)), ikSand);
      Scene.Fill(Rect(0, Px(HeaderHigh) - Thin, FWidth, Px(HeaderHigh)), ikInk);
      PrintPath(Scene, 'MARK', 24, 10, 40);
      PrintPath(Scene, 'WORDMARK', 76, 16, 190);
      for Wide := False to True do
      begin
        Boards[Wide] := TSheet.CreateRaw(FWidth, FHeight);
        Boards[Wide].Take(Scene, Rect(0, 0, FWidth, FHeight));
        if Wide then PrintPass(Boards[Wide], WidePass, False) else PrintPass(Boards[Wide], NarrowPass, False);
      end;
      EnsureStamps;
      { Pre-warm all subpixel masks for common glyphs so the first click to any tab or language never stalls. }
      for X := Ord(tsTitle) to Ord(tsSmall) do
        FaceOf(TStyle(X)).Warm(SizeOf_(TStyle(X)),
          'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:-/()?!'#196#214#220#228#246#252#223);
      Faces[fcPoster].Warm(88 * Zoom, 'PlaySpielenInstall');
      Faces[fcPoster].Warm(64 * Zoom, 'PlaySpielenInstallOpenLadenVorhandenes');
      Faces[fcLabel].Warm(13.0 * Zoom, 'HOLIDAY AIRFLTGATE0169 ');
      Faces[fcLabel].Warm(12.5 * Zoom, 'PLUS3216ENDX ');
    except
      on E: Exception do Error := E.Message;
    end;
  finally
    Art.Free;
    Bitmap.Free;
    Picture.Free;
    Stream.Free;
  end;
end;

procedure TPainter.Finish;
begin
  WaitForSingleObject(Handle, INFINITE);
  if Error <> '' then raise Exception.Create(Error);
end;

initialization

finalization
  ClearFlatCaches;
  ClearOtherFonts;
  Pen.Free;
  Faces[fcPoster].Free;
  Faces[fcLabel].Free;
  Faces[fcText].Free;
  Faces[fcStrong].Free;

end.
