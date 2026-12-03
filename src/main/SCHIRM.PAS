unit Schirm;
{ Reconstructed scaffold, holiday.exe code segment 4 (16212 bytes).
  This is form unit for THauptschirm; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form THauptschirm, 11 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, SEG24;

type
  TMainCompassToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TMainCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMainMinimizeButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
type
  TFlagSet4 = set of 0..7;
  TInnerA = packed record
    Pad: array[0..35] of Byte;      { 0x00 .. 0x23 }
    W24: Integer;                   { 0x24 .. 0x25 }
  end;
  PInnerA = ^TInnerA;
  TInnerB = packed record
    Pad: array[0..33] of Byte;      { 0x00 .. 0x21 }
    W22: Integer;                   { 0x22 .. 0x23 }
  end;
  PInnerB = ^TInnerB;
  { What TState4.Ptr190 points at: only the word at +0x1c is read, by
    4:0x2e09 before its MaxInt32 and MinInt32 calls; extent unknown. }
  TInner190 = packed record
    Pad: array[0..27] of Byte;      { 0x00 .. 0x1b }
    W1C: Word;                      { 0x1c .. 0x1d }
  end;
  PInner190 = ^TInner190;
  { What MAP.EndFormPtr points at, read by 4:0x2e09 (Byte at +0x180) and by
    the mode-2 arm of that ladder; extent unknown, nothing allocated. }
  TRec6612 = packed record
    Pad: array[0..383] of Byte;     { 0x000 .. 0x17f }
    B180: Byte;                     { 0x180 }
  end;
  PRec6612 = ^TRec6612;
  { The dispatch key object behind 4:0x2e09's A2: only the first word is
    read, as the case selector; extent unknown. }
  TKey4 = packed record
    W0: Word;                       { 0x00 .. 0x01 }
  end;
  PKey4 = ^TKey4;  { What MAP.OverviewMapFormPtr points at. Only the far pointer at +0x18c is read,
    by 4:0x0cf7 before its Far22C6 call, so the object's own extent is
    not established and nothing here is allocated. }
  TThing18C = packed record
    Pad: array[0..0] of Byte;
  end;
  PThing18C = ^TThing18C;
  TObj18C = packed record
    Pad: array[0..395] of Byte;      { 0x00 .. 0x18b }
    F18C: PThing18C;                 { 0x18c .. 0x18f }
  end;
  PObj18C = ^TObj18C;
  { Borrowed main-form view for the observed timer reference at +0x190. }
  TRec6532 = packed record
    Pad: array[0..399] of Byte;      { 0x000 .. 0x18f }
    F190: Pointer;                   { 0x190 .. 0x193 }
  end;
  PTRec6532 = ^TRec6532;  { Four object references the free-four wrapper releases, then the record it sets. }
  TObj4 = packed record
    Pad0: array[0..423] of Byte;    { 0x000 .. 0x1a7 }
    Obj1A8, Obj1AC, Obj1B0, Obj1B4: TObject;  { 0x1a8 .. 0x1b7 }
  end;
  { The twenty-one BlockRead/BlockWrite field addresses of 4:0x2909 and 4:0x2b1d. }
  { Each pad lands on the offset the call site adds to the record base. }
  TState4 = packed record
    Pad0: array[0..270] of Byte;      { 0x000 .. 0x10e }
    B10F: Byte;                       { 0x10f }
    Pad110: array[0..119] of Byte;    { 0x110 .. 0x187 }
    Ptr188: PInnerA;                  { 0x188 .. 0x18b }
    Ptr18C: PInnerB;                  { 0x18c .. 0x18f }
    Ptr190: PInner190;               { 0x190 .. 0x193 }
    Pad194: array[0..7] of Byte;      { 0x194 .. 0x19b }
    Ptr19C: Pointer;                  { 0x19c .. 0x19f }
    Ptr1A0: Pointer;                  { 0x1a0 .. 0x1a3 }
    Ptr1A4: Pointer;                  { 0x1a4 .. 0x1a7 }
    Pad1A8: array[0..15] of Byte;     { 0x1a8 .. 0x1b7 }
    W1B8: Integer;                    { 0x1b8 .. 0x1b9 }
    W1BA: Integer;                    { 0x1ba .. 0x1bb }
    W1BC, W1BE, W1C0: Integer;        { 0x1bc .. 0x1c1 }
    W1C2, W1C4, W1C6: Integer;        { 0x1c2 .. 0x1c7 }
    L1C8: LongInt;                    { 0x1c8 .. 0x1cb }
    B1CC, B1CD, B1CE, B1CF: Byte;     { 0x1cc .. 0x1cf }
    B1D0, B1D1: Byte;                 { 0x1d0 .. 0x1d1 }
    L1D2: LongInt;                    { 0x1d2 .. 0x1d5 }
    W1D6, W1D8: Word;                 { 0x1d6 .. 0x1d9 }
    B1DA: Byte;                       { 0x1da }
    Pad1DB: array[0..277] of Byte;    { 0x1db .. 0x2f0 }
    Pad2F1: array[0..277] of Byte;    { 0x2f1 .. 0x406 }
    B407: Byte;                       { 0x407 }
    W408: Integer;                    { 0x408 .. 0x409 }
    W40A: Integer;                    { 0x40a .. 0x40b }
    Pad40C: array[0..270] of Byte;    { 0x40c .. 0x51a }
    B51B: Byte;                       { 0x51b }
  end;
  { Reconstruction-only opaque view for 4:0x32C0 KleinbildMouseDown,
    never allocated in our build: prefix 420B to the stored far
    pointer at +0x1A4, pointer 4B, gap 51B (0x1DB-0x1A8) to the
    receiver at +0x1DB. Total before Disp = 420+4+51 = 475
    = 0x1DB. Receiver is a synthetic nine-byte nonvirtual
    ancestor (Virt0 to Virt4 plus Hit as the sixth virtual) so
    the call emits VMT+9 and slot 0x1C; original class/ancestor/
    VMT slot identity is unknown, and extent beyond receiver
    plus Hit read is unestablished. No VMT install, constructor
    or storage is created. Tail 29:22C6 proven as Controls Refresh
    (19 bytes, 9 instructions, VMT slot 48, retf4); the actual
    declaring base is TControl, the lowest VCL base checked. }
  TBase32C0 = object
    F0, F1, F2, F3, F4, F5, F6, F7, F8: Byte;
    procedure InitBase32C0;
  end;
  TDerived32C0 = object(TBase32C0)
    procedure Virt0; virtual;
    procedure Virt1(Component: Pointer); virtual;
    procedure Virt2; virtual;
    procedure Virt3; virtual;
    procedure Virt4; virtual;
    function Hit32C0(X, Y: Word; S: Pointer): Boolean; virtual;
    function Release32C0(X, Y: Word; S: Pointer): Boolean; virtual;
  end;
  TView32C0 = packed record
    Pad0: array[0..419] of Byte;      { 0x000 .. 0x1A3 }
    StoredFarPtr32C0: Pointer;        { 0x1A4 .. 0x1A7 }
    Pad1A8: array[0..50] of Byte;     { 0x1A8 .. 0x1DA }
    Disp32C0: TDerived32C0;           { 0x1DB }
  end;
  PView32C0 = ^TView32C0;
  TMouseHistory4 = packed record
    X, Y, PrevX, PrevY: Integer;
    Shift: Byte;
  end;
  PMouseHistory4 = ^TMouseHistory4;

  { Non-owning close-button view: stored pointer $1A0, inline receiver $2F1. }
  TCloseView324C = packed record
    Pad0: array[0..415] of Byte;
    Stored324C: Pointer;
    Pad1A4: array[0..332] of Byte;
    Disp324C: TDerived32C0;
  end;
  PCloseView324C = ^TCloseView324C;

procedure RedrawMainMap(Window: Pointer);
procedure ShowInfoBoxAtCursor(A0: Pointer);
procedure HideMainInfoBox(var Sender);
procedure Proc4_051D(A0, A1: Pointer);
procedure Proc4_052E(A0, A1: Pointer);
procedure Proc4_0549(A0, A1, A2, A3: Word);
procedure IslandInfoButtonHook(var A0);
procedure Proc4_0558(A0, A1, A2, A3: Word);
procedure GlobalInfoButtonHook(var A0);
procedure Proc4_0566(A0, A1: Pointer);
procedure Proc4_0577(A0, A1, A2, A3: Word);
procedure Proc4_0595(A0, A1, A2, A3: Word);
procedure RefreshMainMapScrollbars(var A0: TState4);
procedure RestoreMapScrollbarBackgrounds(Window: Pointer);
procedure SetViewportOriginFromScrollCoordinates(var A0: TState4);
procedure SetRoundedViewportOriginFromScrollCoordinates(var A0: TState4);
procedure SetScrollCoordinatesFromViewportOrigin(var A0: TState4);
procedure RecenterMainMapViewport(A0, A1: Integer; A2: Pointer);
procedure ScrollMainMapViewport(A0, A1: Integer; var A2: TState4);
procedure InitializeVerticalMapScrollbar(A0, A1, A2, A3: Integer; A4: Pointer);
procedure SetVerticalMapScrollbarRange(A0, A1, A2: Word; var A3: TState4);
function VerticalMapScrollbarThumbY(var A0: TState4): LongInt;
procedure DrawVerticalMapScrollbarThumb(var A0: TState4);
procedure RestoreVerticalMapScrollbarBackground(A0: Pointer);
procedure StepVerticalMapScrollbar(A0: Integer; var A1: TState4);
procedure Proc4_0D92(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_0FA2(A0, A1: Word; A2: TFlagSet4; A3: Word; A4: Integer; var A5: TState4);
procedure Proc4_10B6(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure InitializeHorizontalMapScrollbar(A0, A1, A2, A3: Integer; A4: Pointer);
procedure SetHorizontalMapScrollbarRange(A0, A1, A2: Word; var A3: TState4);
function HorizontalMapScrollbarThumbX(var A0: TState4): LongInt;
procedure DrawHorizontalMapScrollbarThumb(var A0: TState4);
procedure RestoreHorizontalMapScrollbarBackground(A0: Pointer);
procedure StepHorizontalMapScrollbar(A0: Integer; var A1: TState4);
procedure Proc4_151A(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_172A(A0, A1: Word; A2: TFlagSet4; A3: Integer; A4: Word; var A5: TState4);
procedure Proc4_181F(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_1946(A0, A1, A2, A3: Word);
procedure Proc4_1952(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc4_1984(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_1AE6(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc4_1B31(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_1B8E(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_1BD9(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc4_1C58(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure ApplyMainWindowLayout(A0: Pointer);
procedure RestoreMainWindowImageStrips(A0: Pointer);
procedure DrawMainWindowHeading(A0: Pointer);
procedure Proc4_1E9B(A0, A1, A2, A3: Word);
procedure PauseMainAnimationTimer;
procedure ResumeMainAnimationTimer;
procedure InitializeMainWindowControls(var Window: TState4);
procedure ActivateMainWindowAfterStartup(A0: Pointer);
procedure Proc4_2866(A0, A1, A2, A3: Word);
procedure Proc4_28BF(var A0: TObj4; var A1: Byte; var A2: Byte);
procedure WriteMainWindowState(var Stream: File; var Window: TState4);
procedure ReadMainWindowState(var Stream: File; var Window: TState4);
procedure Proc4_3214(A0, A1, A2, A3, A4, A5: Word; var A6: TState4);
procedure Proc4_324C(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_3286(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_32C0(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_32FA(A0, A1, A2, A3, A4, A5, A6, A7: Word);


type
  THauptschirm = class(TForm)
    Ueberschriftbild: TImage;
    ButtonImage: TImage;
    Hauptbild: TImage;
    NSScrollbild: TImage;
    WOScrollbild: TImage;
    AnimationsTimer: TTimer;
    InfoImage: TImage;
    Statusimage: TImage;
    eckimage: TImage;
    CloseBild: TImage;
    Kleinbild: TImage;
  private
    { Observed private references; original field names and subclasses are unresolved. }
    CloseObjects: array[0..3] of TObject;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..875] of Byte;
  published
    procedure InfoboxOKButtonClick(Sender: TObject);
    procedure InfoboxInselbuttonClick(Sender: TObject);
    procedure InselboxOkbuttonClick(Sender: TObject);
    procedure GlobalboxOkbuttonClick(Sender: TObject);
    procedure InfoboxGlobalbuttonClick(Sender: TObject);
    procedure CloseButtonDblClick(Sender: TObject);
    procedure MinimizeButtonClick(Sender: TObject);
    procedure NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure WOScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure WOScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure WOScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ButtonImageClick(Sender: TObject);
    procedure ButtonImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HauptbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HauptbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure HauptbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure AnimationsTimerTimer(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure eckimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure CloseBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure CloseBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure KleinbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure KleinbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  end;

{$I SCHIRM.INC}

implementation

{$IFDEF ENGLISH}
uses WinProcs, WinTypes, MIDIPLAY, ABRECHNE, BAUMENU, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU,
  DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN,
  PAUSE, HELP, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ELSE}
uses WinProcs, WinTypes, ABRECHNE, BAUMENU, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE,
  HELP, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

procedure TBase32C0.InitBase32C0;
begin
  F0 := 0;
end;

procedure TDerived32C0.Virt0;
begin
end;

procedure TDerived32C0.Virt1(Component: Pointer);
begin
end;

procedure TDerived32C0.Virt2;
begin
end;

procedure TDerived32C0.Virt3;
begin
end;

procedure TDerived32C0.Virt4;
begin
end;

function TDerived32C0.Hit32C0(X, Y: Word; S: Pointer): Boolean;
begin
  Hit32C0 := False;
end;

function TDerived32C0.Release32C0(X, Y: Word; S: Pointer): Boolean;
begin
  Release32C0 := False;
end;

{ ADDRESS: MAIN 0x00040456 }
procedure TMainCompassToggle.Activate;
begin
  if Selected <> 0 then
    ExpandCompass(MAP.CompassFormPtr^)
  else
    CollapseCompass(MAP.CompassFormPtr^);
end;

{ ADDRESS: MAIN 0x00040480 }
procedure TMainCloseButton.Activate;
begin
  if PRec6612(MAP.EndFormPtr)^.B180 = 0 then
    TForm(MAP.EndFormPtr).Show;
end;

{ ADDRESS: MAIN 0x0004049e }
procedure TMainMinimizeButton.Activate;
begin
  Application.Minimize;
end;

{ ADDRESS: MAIN 0x000404b0 }
procedure RedrawMainMap(Window: Pointer);
begin
  RenderFullMapView;
end;

{ ADDRESS: MAIN 0x000404bc }
procedure ShowInfoBoxAtCursor(A0: Pointer);
var
  Cursor: TPoint;
  R: array[0..3] of Integer;
  { The native call pushes R[1]:R[0] as one LongInt. }
  R01: LongInt absolute R;
begin
  WinProcs.GetCursorPos(Cursor);
  BAUMENU.ReadCursorMapCell(R);
  R[3] := Cursor.X - TControl(MAP.MainScreenFormPtr).Left;
  R[2] := Cursor.Y - TControl(MAP.MainScreenFormPtr).Top;
  INFOBOXU.ShowInfoBoxByCursor(R[3], R[2], R01, INFOBOXU.TInfoBoxState(MAP.InfoBoxFormPtr^));
end;

{ ADDRESS: MAIN 0x0004050b }
procedure HideMainInfoBox;
begin
  INFOBOXU.HideInfoBox(@GFX.PByte6(MAP.InfoBoxFormPtr)^);
end;

procedure Proc4_051D;
begin
  HideMainInfoBox(A1^);
end;

{ ADDRESS: MAIN 0x0004051d }
procedure THauptschirm.InfoboxOKButtonClick(Sender: TObject);
begin
  HideMainInfoBox(Pointer(Self)^);
end;

procedure Proc4_052E;
begin
  HideMainInfoBox(A1^);
  IslandInfoButtonHook(A1^);
end;

{ ADDRESS: MAIN 0x0004052e }
procedure THauptschirm.InfoboxInselbuttonClick(Sender: TObject);
begin
  HideMainInfoBox(Pointer(Self)^);
  IslandInfoButtonHook(Pointer(Self)^);
end;

procedure Proc4_0549;
begin
end;

{ ADDRESS: MAIN 0x00040549 }
procedure THauptschirm.InselboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x00040550 }
procedure IslandInfoButtonHook;
var
  Spare550: LongInt;
begin
end;

procedure Proc4_0558;
begin
end;

{ ADDRESS: MAIN 0x00040558 }
procedure THauptschirm.GlobalboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x0004055f }
procedure GlobalInfoButtonHook;
begin
end;

procedure Proc4_0566;
begin
  GlobalInfoButtonHook(A1^);
end;

{ ADDRESS: MAIN 0x00040566 }
procedure THauptschirm.InfoboxGlobalbuttonClick(Sender: TObject);
begin
  GlobalInfoButtonHook(Pointer(Self)^);
end;

procedure Proc4_0577;
begin
end;

{ ADDRESS: MAIN 0x00040577 }
procedure THauptschirm.CloseButtonDblClick(Sender: TObject);
begin
  if PRec6612(MAP.EndFormPtr)^.B180 = 0 then
    TForm(MAP.EndFormPtr).Show;
end;

procedure Proc4_0595;
begin
end;

{ ADDRESS: MAIN 0x00040595 }
procedure THauptschirm.MinimizeButtonClick(Sender: TObject);
begin
  Application.Minimize;
end;

{ ADDRESS: MAIN 0x000405a7 }
procedure RefreshMainMapScrollbars(var A0: TState4);
begin
  if DATEN.PadData1200_00CA[$74] <> 0 then
    SetRoundedViewportOriginFromScrollCoordinates(A0)
  else
    SetViewportOriginFromScrollCoordinates(A0);
  RestoreVerticalMapScrollbarBackground(@A0);
  RestoreHorizontalMapScrollbarBackground(@A0);
  case DATEN.Pred7c of
      0: begin
        A0.W1C0 := A0.W40A;
        A0.W1C6 := A0.W408;
      end;
      1: begin
        A0.W1C0 := A0.W1BC - A0.W408;
        A0.W1C6 := A0.W40A;
      end;
      2: begin
        A0.W1C0 := A0.W1BC - A0.W40A;
        A0.W1C6 := A0.W1C2 - A0.W408;
      end;
      3: begin
        A0.W1C0 := A0.W408;
        A0.W1C6 := A0.W1C2 - A0.W40A;
      end;
    end;
  DrawVerticalMapScrollbarThumb(A0);
  DrawHorizontalMapScrollbarThumb(A0);
end;

{ ADDRESS: MAIN 0x0004067c }
procedure RestoreMapScrollbarBackgrounds;
begin
  RestoreVerticalMapScrollbarBackground(@GFX.PByte6(Window)^);
  RestoreHorizontalMapScrollbarBackground(@GFX.PByte6(Window)^);
end;

{ ADDRESS: MAIN 0x00040697 }
procedure SetViewportOriginFromScrollCoordinates(var A0: TState4);
begin
  MAP.ViewportOriginY := ((A0.W40A + $3E8 - A0.W408) div 2) + $7D - $1F4;
  MAP.ViewportOriginX := ((A0.W408 + $3E8 + A0.W40A + 1) div 2) + (-$7E) - $1F4;
  MAP.ViewportParityBias := (A0.W408 + $FA + A0.W40A) mod 2;
end;

{ ADDRESS: MAIN 0x000406f1 }
procedure SetRoundedViewportOriginFromScrollCoordinates(var A0: TState4);
begin
  MAP.ViewportOriginY := ((A0.W40A + $3E8 - A0.W408 + 1) div 2) + $7D - $1F4;
  MAP.ViewportOriginX := ((A0.W408 + $3E8 + A0.W40A + 2) div 2) + (-$7E) - $1F4;
  MAP.ViewportParityBias := (A0.W408 + $FA + A0.W40A) mod 2;
end;

{ ADDRESS: MAIN 0x0004074d }
procedure SetScrollCoordinatesFromViewportOrigin(var A0: TState4);
begin
  A0.W408 := LongInt(MAP.ViewportOriginXSigned) + $FA - LongInt(MAP.ViewportOriginYSigned);
  A0.W40A := LongInt(MAP.ViewportOriginXSigned) + LongInt(MAP.ViewportOriginYSigned);
end;

{ ADDRESS: MAIN 0x00040787 }
procedure RecenterMainMapViewport(A0, A1: Integer; A2: Pointer);
type
  PState0787 = ^TState4;
begin
  UEMAP2.EraseOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
  MAP.ViewportOriginXSigned := A0 - 10;
  MAP.ViewportOriginYSigned := A1;
  SetScrollCoordinatesFromViewportOrigin(PState0787(A2)^);
  RefreshMainMapScrollbars(PState0787(A2)^);
  DARSTELL.RenderFullMapView;
  UEMAP2.DrawOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
  TControl(PObj18C(MAP.OverviewMapFormPtr)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x000407dc }
procedure ScrollMainMapViewport(A0, A1: Integer; var A2: TState4);
begin
  ANIM.ClearInitialActorSlotKinds;
  case DATEN.Pred7c of
    0: begin
      A2.W408 := A2.W408 + A0;
      A2.W40A := A2.W40A + A1;
      A2.W408 := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W408, A2.W1C4), A2.W1C2));
      A2.W40A := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W40A, A2.W1BE), A2.W1BC));
      SetViewportOriginFromScrollCoordinates(A2);
      DARSTELL.ScrollMapView(A0, A1);
    end;
    1: begin
      A2.W408 := A2.W408 - A1;
      A2.W40A := A2.W40A + A0;
      A2.W408 := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W408, A2.W1BE), A2.W1BC));
      A2.W40A := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W40A, A2.W1C4), A2.W1C2));
      SetViewportOriginFromScrollCoordinates(A2);
      DARSTELL.ScrollMapView(-A1, A0);
    end;
    2: begin
      A2.W408 := A2.W408 - A0;
      A2.W40A := A2.W40A - A1;
      A2.W408 := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W408, A2.W1C4), A2.W1C2));
      A2.W40A := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W40A, A2.W1BE), A2.W1BC));
      SetViewportOriginFromScrollCoordinates(A2);
      DARSTELL.ScrollMapView(-A0, -A1);
    end;
    3: begin
      A2.W408 := A2.W408 + A1;
      A2.W40A := A2.W40A - A0;
      A2.W408 := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W408, A2.W1BE), A2.W1BC));
      A2.W40A := Integer(GFX.MinInt32(GFX.MaxInt32(A2.W40A, A2.W1C4), A2.W1C2));
      SetViewportOriginFromScrollCoordinates(A2);
      DARSTELL.ScrollMapView(A1, -A0);
    end;
  end;
  ANIM.RenderAnimationFrame;
end;

{ ADDRESS: MAIN 0x00040a55 }
procedure InitializeVerticalMapScrollbar(A0, A1, A2, A3: Integer; A4: Pointer);
type
  PState0A55 = ^TState4;
  PPointer0A55 = ^Pointer;
var
  Src, Dest: Word;
begin
  TImage(PState0A55(MAP.MainScreenFormPtr)^.Ptr188).Left := A0;
  TImage(PState0A55(MAP.MainScreenFormPtr)^.Ptr188).Top := A1;
  TImage(PState0A55(MAP.MainScreenFormPtr)^.Ptr188).Width := A2;
  TImage(PState0A55(MAP.MainScreenFormPtr)^.Ptr188).Height := A3;
  Src := Graphics.TBitmap(PPointer0A55(@MAP.Pad5FE4[$36])^).Canvas.Handle;
  Dest := TImage(PState0A55(A4)^.Ptr188).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, TImage(PState0A55(A4)^.Ptr188).Width,
    TImage(PState0A55(A4)^.Ptr188).Height, Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00040b0f }
procedure SetVerticalMapScrollbarRange;
begin
  A3.W1BE := A0;
  A3.W1BC := A1;
  A3.W1C0 := A2;
  DrawVerticalMapScrollbarThumb(A3);
end;

{ ADDRESS: MAIN 0x00040b38 }
function VerticalMapScrollbarThumbY(var A0: TState4): LongInt;
var
  V1, V2, V3, C16, T, R: LongInt;
begin
  V1 := A0.W1BE;
  V2 := A0.W1BC;
  V3 := A0.W1C0;
  C16 := 16;
  T := A0.Ptr188^.W24 - $10 - $13;
  R := ((V3 - V1) * (T - C16) + (V2 - V1) * C16) div (V2 - V1);
  Result := R;
end;

{ ADDRESS: MAIN 0x00040bf4 }
procedure DrawVerticalMapScrollbarThumb(var A0: TState4);
type
  PPointer0BF4 = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer0BF4(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(A0.Ptr188).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Integer(VerticalMapScrollbarThumbY(A0)), 16, 20,
    Src, 0, 16, $008800C6);
  WinProcs.BitBlt(Dest, 0, Integer(VerticalMapScrollbarThumbY(A0)), 16, 20,
    Src, 16, 16, $00660046);
  TImage(A0.Ptr188).Refresh;
end;

{ ADDRESS: MAIN 0x00040c8b }
procedure RestoreVerticalMapScrollbarBackground(A0: Pointer);
type
  PState0C8B = ^TState4;
  PPointer0C8B = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer0C8B(@MAP.Pad5FE4[$36])^).Canvas.Handle;
  Dest := TImage(PState0C8B(A0)^.Ptr188).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Integer(VerticalMapScrollbarThumbY(PState0C8B(A0)^)), 16, 20,
    Src, 0, Integer(VerticalMapScrollbarThumbY(PState0C8B(A0)^)), $00CC0020);
end;

{ ADDRESS: MAIN 0x00040cf7 }
procedure StepVerticalMapScrollbar;
var
  T, Diff: Integer;
begin
  T := A1.W1C0 + A0;
  if T < A1.W1BE then
    T := A1.W1BE
  else if T > A1.W1BC then
    T := A1.W1BC;
  Diff := T - A1.W1C0;
  RestoreVerticalMapScrollbarBackground(@A1);
  A1.W1C0 := T;
  DrawVerticalMapScrollbarThumb(A1);
  EraseOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
  ScrollMainMapViewport(0, Diff, A1);
  DrawOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
  TControl(@Byte(PObj18C(MAP.OverviewMapFormPtr)^.F18C^)).Refresh;
end;

procedure Proc4_0D92;
begin
end;

{ ADDRESS: MAIN 0x00040d92 }
procedure THauptschirm.NSScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PState0D92 = ^TState4;
  PInteger0D92 = ^Integer;
  PLongInt0D92 = ^LongInt;
  PPointer0D92 = ^Pointer;
var Src, Dest: Word;
begin
  if Shift = [ssLeft] then
  begin
    if Y <= 16 then
    begin
      Src := Graphics.TBitmap(PPointer0D92(@MAP.Pad5FE4[$3E])^).Canvas.Handle;
      Dest := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$18] := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(-1, PState0D92(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 1;
    end
    else if NSScrollbild.Height - 16 <= Y then
    begin
      Src := Graphics.TBitmap(PPointer0D92(@MAP.Pad5FE4[$42])^).Canvas.Handle;
      Dest := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$19] := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(1, PState0D92(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 4;
    end
    else if LongInt(Y) < VerticalMapScrollbarThumbY(PState0D92(Self)^) then
    begin
      StepVerticalMapScrollbar(-16, PState0D92(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 2;
    end
    else if LongInt(Y) > VerticalMapScrollbarThumbY(PState0D92(Self)^) + 15 then
    begin
      StepVerticalMapScrollbar(16, PState0D92(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 3;
    end
    else
    begin
      PInteger0D92(@UnrecoveredState[2])^ := LongInt(Y) - VerticalMapScrollbarThumbY(PState0D92(Self)^);
      UnrecoveredState[$15] := 1;
      PLongInt0D92(@UnrecoveredState[$10])^ := Y - PInteger0D92(@UnrecoveredState[2])^;
    end;
  end;
end;

procedure Proc4_0FA2;
var
  L: LongInt;
begin
  if 3 in A2 then
    if A5.B1CD <> 0 then
      if A4 > $10 then
        if A5.Ptr188^.W24 - $10 > A4 then
        begin
          L := A4 - A5.W1BA;
          if L < 0 then
            L := 0
          else
          begin
            if A5.Ptr188^.W24 - $0e < L then
              L := A5.Ptr188^.W24 - $0e;
          end;
          StepVerticalMapScrollbar(Word(((A5.Ptr188^.W24 - $2f) div 2 +
            (L - A5.L1C8) * LongInt(A5.W1BC - A5.W1BE)) div
            (A5.Ptr188^.W24 - $30)), A5);
          A5.L1C8 := L;
        end;
end;

{ ADDRESS: MAIN 0x00040fa2 }
procedure THauptschirm.NSScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PState0FA2 = ^TState4;
  PInteger0FA2 = ^Integer;
  PLongInt0FA2 = ^LongInt;
var T: LongInt;
begin
  if (ssLeft in Shift) and (UnrecoveredState[$15] <> 0) and
     (Y > 16) and (NSScrollbild.Height - 16 > Y) then
  begin
    T := Y - PInteger0FA2(@UnrecoveredState[2])^;
    if T < 0 then
      T := 0
    else if T > NSScrollbild.Height - 14 then
      T := NSScrollbild.Height - 14;
    StepVerticalMapScrollbar(Integer(((T - PLongInt0FA2(@UnrecoveredState[$10])^) *
      LongInt(PInteger0FA2(@UnrecoveredState[4])^ - PInteger0FA2(@UnrecoveredState[6])^) +
      LongInt((NSScrollbild.Height - 47) div 2)) div LongInt(NSScrollbild.Height - 48)), PState0FA2(Self)^);
    PLongInt0FA2(@UnrecoveredState[$10])^ := T;
  end;
end;

procedure Proc4_10B6;
begin
end;

{ ADDRESS: MAIN 0x000410b6 }
procedure THauptschirm.NSScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PPointer10B6 = ^Pointer;
var Src, Dest: Word;
begin
  if UnrecoveredState[$19] <> 0 then
  begin
    Src := Graphics.TBitmap(PPointer10B6(@MAP.Pad5FE4[$36])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16,
      Src, 0, NSScrollbild.Height - 16, $00CC0020);
    UnrecoveredState[$19] := 0;
    NSScrollbild.Refresh;
  end;
  if UnrecoveredState[$18] <> 0 then
  begin
    Src := Graphics.TBitmap(PPointer10B6(@MAP.Pad5FE4[$36])^).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
    UnrecoveredState[$18] := 0;
    NSScrollbild.Refresh;
  end;
  UnrecoveredState[$15] := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;
end;

{ ADDRESS: MAIN 0x000411dd }
procedure InitializeHorizontalMapScrollbar(A0, A1, A2, A3: Integer; A4: Pointer);
type
  PState11DD = ^TState4;
  PPointer11DD = ^Pointer;
var
  Src, Dest: Word;
begin
  TImage(PState11DD(MAP.MainScreenFormPtr)^.Ptr18C).Left := A0;
  TImage(PState11DD(MAP.MainScreenFormPtr)^.Ptr18C).Top := A1;
  TImage(PState11DD(MAP.MainScreenFormPtr)^.Ptr18C).Width := A2;
  TImage(PState11DD(MAP.MainScreenFormPtr)^.Ptr18C).Height := A3;
  Src := Graphics.TBitmap(PPointer11DD(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
  Dest := TImage(PState11DD(A4)^.Ptr18C).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, TImage(PState11DD(A4)^.Ptr18C).Width,
    TImage(PState11DD(A4)^.Ptr18C).Height, Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00041297 }
procedure SetHorizontalMapScrollbarRange;
begin
  A3.W1C4 := A0;
  A3.W1C2 := A1;
  A3.W1C6 := A2;
  DrawHorizontalMapScrollbarThumb(A3);
end;

{ ADDRESS: MAIN 0x000412c0 }
function HorizontalMapScrollbarThumbX(var A0: TState4): LongInt;
var
  V1, V2, V3, C16, T, R: LongInt;
begin
  V1 := A0.W1C4;
  V2 := A0.W1C2;
  V3 := A0.W1C6;
  C16 := 16;
  T := A0.Ptr18C^.W22 - $10 - $13;
  R := ((V3 - V1) * (T - C16) + (V2 - V1) * C16) div (V2 - V1);
  Result := R;
end;

{ ADDRESS: MAIN 0x0004137c }
procedure DrawHorizontalMapScrollbarThumb(var A0: TState4);
type
  PPointer137C = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer137C(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(A0.Ptr18C).Canvas.Handle;
  WinProcs.BitBlt(Dest, Integer(HorizontalMapScrollbarThumbX(A0)), 0, 20, 16,
    Src, 0, 0, $008800C6);
  WinProcs.BitBlt(Dest, Integer(HorizontalMapScrollbarThumbX(A0)), 0, 20, 16,
    Src, 20, 0, $00660046);
  TImage(A0.Ptr18C).Refresh;
end;

{ ADDRESS: MAIN 0x00041413 }
procedure RestoreHorizontalMapScrollbarBackground(A0: Pointer);
type
  PState1413 = ^TState4;
  PPointer1413 = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer1413(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
  Dest := TImage(PState1413(A0)^.Ptr18C).Canvas.Handle;
  WinProcs.BitBlt(Dest, Integer(HorizontalMapScrollbarThumbX(PState1413(A0)^)), 0, 20, 16,
    Src, Integer(HorizontalMapScrollbarThumbX(PState1413(A0)^)), 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x0004147f }
procedure StepHorizontalMapScrollbar;
var
  T, Diff: Integer;
begin
  T := A1.W1C6 + A0;
  if T < A1.W1C4 then
    T := A1.W1C4
  else if T > A1.W1C2 then
    T := A1.W1C2;
  Diff := T - A1.W1C6;
  RestoreHorizontalMapScrollbarBackground(@A1);
  A1.W1C6 := T;
  DrawHorizontalMapScrollbarThumb(A1);
  EraseOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
  ScrollMainMapViewport(Diff, 0, A1);
  DrawOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
  TControl(@Byte(PObj18C(MAP.OverviewMapFormPtr)^.F18C^)).Refresh;
end;

procedure Proc4_151A;
begin
end;

{ ADDRESS: MAIN 0x0004151a }
procedure THauptschirm.WOScrollBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PState151A = ^TState4;
  PInteger151A = ^Integer;
  PLongInt151A = ^LongInt;
var Src, Dest: Word;
begin
  if Shift = [ssLeft] then
  begin
    if X <= 16 then
    begin
      Src := Graphics.TBitmap(MAP.G602A).Canvas.Handle;
      Dest := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$16] := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(-1, PState151A(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 5;
    end
    else if WOScrollbild.Width - 16 <= X then
    begin
      Src := Graphics.TBitmap(MAP.G602E).Canvas.Handle;
      Dest := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, WOScrollbild.Width - 16, 0, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$17] := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(1, PState151A(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 8;
    end
    else if LongInt(X) < HorizontalMapScrollbarThumbX(PState151A(Self)^) then
    begin
      StepHorizontalMapScrollbar(-18, PState151A(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 6;
    end
    else if LongInt(X) > HorizontalMapScrollbarThumbX(PState151A(Self)^) + 15 then
    begin
      StepHorizontalMapScrollbar(18, PState151A(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 7;
    end
    else
    begin
      PInteger151A(@UnrecoveredState[0])^ := LongInt(X) - HorizontalMapScrollbarThumbX(PState151A(Self)^);
      UnrecoveredState[$14] := 1;
      PLongInt151A(@UnrecoveredState[$10])^ := X - PInteger151A(@UnrecoveredState[0])^;
    end;
  end;
end;

procedure Proc4_172A;
var
  L: Integer;
  Spare: Word;
begin
  if 3 in A2 then
    if A5.B1CC <> 0 then
      if A3 > $10 then
        if A5.Ptr18C^.W22 - $10 > A3 then
        begin
          L := A3 - A5.W1B8;
          if L < 0 then
            L := 0
          else
          begin
            if A5.Ptr18C^.W22 - $0e < L then
              L := A5.Ptr18C^.W22 - $0e;
          end;
          StepHorizontalMapScrollbar(Word(((A5.Ptr18C^.W22 - $2f) div 2 +
            (LongInt(L) - A5.L1C8) * LongInt(A5.W1C2 - A5.W1C4)) div
            (A5.Ptr18C^.W22 - $30)), A5);
          A5.L1C8 := L;
        end;
end;

{ ADDRESS: MAIN 0x0004172a }
procedure THauptschirm.WOScrollbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PState172A = ^TState4;
  PInteger172A = ^Integer;
  PLongInt172A = ^LongInt;
var T: Integer; Reserved: Word;
begin
  if (ssLeft in Shift) and (UnrecoveredState[$14] <> 0) and
     (X > 16) and (WOScrollbild.Width - 16 > X) then
  begin
    T := X - PInteger172A(@UnrecoveredState[0])^;
    if T < 0 then
      T := 0
    else if T > WOScrollbild.Width - 14 then
      T := WOScrollbild.Width - 14;
    StepHorizontalMapScrollbar(Integer(((LongInt(T) - PLongInt172A(@UnrecoveredState[$10])^) *
      LongInt(PInteger172A(@UnrecoveredState[$A])^ - PInteger172A(@UnrecoveredState[$C])^) +
      LongInt((WOScrollbild.Width - 47) div 2)) div LongInt(WOScrollbild.Width - 48)), PState172A(Self)^);
    PLongInt172A(@UnrecoveredState[$10])^ := T;
  end;
end;

procedure Proc4_181F;
begin
end;

{ ADDRESS: MAIN 0x0004181f }
procedure THauptschirm.WOScrollBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PPointer181F = ^Pointer;
var Src, Dest: Word;
begin
  if UnrecoveredState[$17] <> 0 then
  begin
    Src := Graphics.TBitmap(PPointer181F(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
    Dest := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, WOScrollbild.Width - 16, 0, 16, 16,
      Src, WOScrollbild.Width - 16, 0, $00CC0020);
    UnrecoveredState[$17] := 0;
    WOScrollbild.Refresh;
  end;
  if UnrecoveredState[$16] <> 0 then
  begin
    Src := Graphics.TBitmap(PPointer181F(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
    Dest := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, $00CC0020);
    UnrecoveredState[$16] := 0;
    WOScrollbild.Refresh;
  end;
  UnrecoveredState[$14] := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;
end;

procedure Proc4_1946;
begin
  HandleModeButtonClick;
end;

{ ADDRESS: MAIN 0x00041946 }
procedure THauptschirm.ButtonImageClick(Sender: TObject);
begin
  HandleModeButtonClick;
end;

procedure Proc4_1952;
begin
end;

{ ADDRESS: MAIN 0x00041952 }
procedure THauptschirm.ButtonImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var Reserved: Word; { Preserve the native two-byte frame. }
begin
  PMouseHistory4(@MAP.Pad7044[0])^.Shift := Byte(Shift);
  if MAP.B6054 = 0 then
  begin
    PMouseHistory4(@MAP.Pad7044[0])^.PrevX := PMouseHistory4(@MAP.Pad7044[0])^.X;
    PMouseHistory4(@MAP.Pad7044[0])^.PrevY := PMouseHistory4(@MAP.Pad7044[0])^.Y;
  end;
  PMouseHistory4(@MAP.Pad7044[0])^.X := X;
  PMouseHistory4(@MAP.Pad7044[0])^.Y := Y;
  BAUMENU.ClearMouseHistoryHold;
end;

procedure Proc4_1984;
begin
end;

{ ADDRESS: MAIN 0x00041984 }
procedure THauptschirm.HauptbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PState1984 = ^TState4;
  PInteger1984 = ^Integer;
var Cursor: TPoint;
begin
  if Shift = [] then UnrecoveredState[$24F] := 0
  else UnrecoveredState[$24F] := 1;
  PMouseHistory4(@MAP.Pad7044[0])^.X := X;
  PMouseHistory4(@MAP.Pad7044[0])^.Y := Y;
  if Shift = [ssLeft] then
  begin
    SABOTAGE.ApplySelectedMapTool;
    case MAP.ActiveMapToolMode of
      $10: BeginConstructionLineDrag;
      $16: begin
        MAP.Pad645A[$5E] := 0;
        ShowInfoBoxAtCursor(@PState1984(Self)^);
      end;
    end;
  end
  else if Shift = [ssLeft, ssDouble] then
  begin
    case MAP.ActiveMapToolMode of
      $16: begin
        MAP.Pad645A[$5E] := 1;
        ShowInfoBoxAtCursor(@PState1984(Self)^);
      end;
    end;
  end
  else if Shift = [ssRight] then
  begin
    PInteger1984(@UnrecoveredState[$1A])^ := TControl(MAP.MainScreenFormPtr).Left + Hauptbild.Left +
      Hauptbild.Width div 2;
    PInteger1984(@UnrecoveredState[$1C])^ := TControl(MAP.MainScreenFormPtr).Top + Hauptbild.Top +
      Hauptbild.Height div 2;
    WinProcs.GetCursorPos(Cursor);
    UEMAP2.EraseOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
    ScrollMainMapViewport((-PInteger1984(@UnrecoveredState[$1A])^ + Cursor.X) div 32,
      (-PInteger1984(@UnrecoveredState[$1C])^ + Cursor.Y) div 18, PState1984(Self)^);
    UEMAP2.DrawOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
    TControl(PObj18C(MAP.OverviewMapFormPtr)^.F18C).Refresh;
    RefreshMainMapScrollbars(PState1984(Self)^);
  end
  else Hauptbild.Cursor := 0;
end;

procedure Proc4_1AE6;
begin
end;

{ ADDRESS: MAIN 0x00041ae6 }
procedure THauptschirm.HauptbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PMain1AE6 = ^TState4;
begin
  if Byte(Shift) = 0 then
    PMain1AE6(Self)^.B407 := 0
  else
    PMain1AE6(Self)^.B407 := 1;
  PMouseHistory4(@MAP.Pad7044[0])^.Shift := Byte(Shift);
  if MAP.B6054 = 0 then
  begin
    PMouseHistory4(@MAP.Pad7044[0])^.PrevX := PMouseHistory4(@MAP.Pad7044[0])^.X;
    PMouseHistory4(@MAP.Pad7044[0])^.PrevY := PMouseHistory4(@MAP.Pad7044[0])^.Y;
  end;
  PMouseHistory4(@MAP.Pad7044[0])^.X := X;
  PMouseHistory4(@MAP.Pad7044[0])^.Y := Y;
  BAUMENU.ClearMouseHistoryHold;
end;

procedure Proc4_1B31;
begin
end;

{ ADDRESS: MAIN 0x00041b31 }
procedure THauptschirm.HauptbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PState1B31 = ^TState4;
begin
  if Shift = [] then
    PState1B31(Self)^.B407 := 0
  else
    PState1B31(Self)^.B407 := 1;
  Hauptbild.Cursor := 0;
  case MAP.ActiveMapToolMode of
    $10: if Button = mbLeft then PlaceSelectedConstructionLine;
    $16: if MAP.Pad645A[$5E] = 0 then HideMainInfoBox(PState1B31(Self)^);
  end;
end;

procedure Proc4_1B8E;
begin
end;

{ ADDRESS: MAIN 0x00041b8e }
procedure THauptschirm.UeberschriftbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
type
  PState1B8E = ^TState4;
  PPoint1B8E = ^TPoint;
begin
  PState1B8E(Self)^.B1DA := Byte(ssDouble in Shift);
  WinProcs.GetCursorPos(PPoint1B8E(@MAP.P6046)^);
  PPoint1B8E(@MAP.P6046)^.X := PPoint1B8E(@MAP.P6046)^.X - TControl(MAP.MainScreenFormPtr).Left;
  PPoint1B8E(@MAP.P6046)^.Y := PPoint1B8E(@MAP.P6046)^.Y - TControl(MAP.MainScreenFormPtr).Top;
  TForm(MAP.MainScreenFormPtr).ClientHeight := $10;
end;

procedure Proc4_1BD9;
begin
end;

{ ADDRESS: MAIN 0x00041bd9 }
procedure THauptschirm.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PPoint1BD9 = ^TPoint;
begin
  if ssLeft in Shift then
  begin
    WinProcs.GetCursorPos(PPoint1BD9(@MAP.P6042)^);
    TControl(MAP.MainScreenFormPtr).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.W54FC) - TControl(MAP.MainScreenFormPtr).Width),
      GFX.MaxInt32(0, LongInt(PPoint1BD9(@MAP.P6042)^.X - PPoint1BD9(@MAP.P6046)^.X))));
    TControl(MAP.MainScreenFormPtr).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.W54FE) - TControl(MAP.MainScreenFormPtr).Height),
      GFX.MaxInt32(0, LongInt(PPoint1BD9(@MAP.P6042)^.Y - PPoint1BD9(@MAP.P6046)^.Y))));
  end;
end;

procedure Proc4_1C58;
begin
end;

{ ADDRESS: MAIN 0x00041c58 }
procedure THauptschirm.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
type
  PState1C58 = ^TState4;
  PHeight1C58 = ^Integer;
begin
  if PState1C58(Self)^.B1DA = 0 then
    TForm(MAP.MainScreenFormPtr).ClientHeight := PHeight1C58(@Data1400[$17A])^;
end;

{$F-}
{ ADDRESS: MAIN 0x00041c79 }
procedure ApplyMainControlLayoutRow(A0: Pointer; A1: Integer);
type
  TLayout1C79 = packed record
    W0, Left, Top, Width, Height: Integer;
  end;
  TLayouts1C79 = array[0..10] of TLayout1C79;
  PLayouts1C79 = ^TLayouts1C79;
begin
  TControl(A0).Left := PLayouts1C79(@DATEN.Data1400[$172])^[A1].Left;
  TControl(A0).Top := PLayouts1C79(@DATEN.Data1400[$172])^[A1].Top;
  TControl(A0).Width := PLayouts1C79(@DATEN.Data1400[$172])^[A1].Width;
  TControl(A0).Height := PLayouts1C79(@DATEN.Data1400[$172])^[A1].Height;
  if PLayouts1C79(@DATEN.Data1400[$172])^[A1].W0 = 0 then
    TControl(A0).Show
  else
    TControl(A0).Hide;
end;
{$F+}

{ ADDRESS: MAIN 0x00041ce9 }
procedure ApplyMainWindowLayout(A0: Pointer);
type
  TLayout1CE9 = packed record
    W0, Left, Top, Width, Height: Integer;
  end;
  TLayouts1CE9 = array[0..10] of TLayout1CE9;
  PLayouts1CE9 = ^TLayouts1CE9;
  TMain1CE9 = packed record
    Pad: array[0..$17B] of Byte;
    F17C, F180, F184: Pointer;
    Pad188: array[0..11] of Byte;
    F194, F198, F19C: Pointer;
  end;
  PMain1CE9 = ^TMain1CE9;
begin
  TControl(A0).Width := PLayouts1CE9(@DATEN.Data1400[$172])^[0].Width;
  TControl(A0).Left := Integer(MAP.W54FC) div 2 - PLayouts1CE9(@DATEN.Data1400[$172])^[0].Width div 2;
  TControl(A0).Top := Integer(MAP.W54FE) div 2 - PLayouts1CE9(@DATEN.Data1400[$172])^[0].Height div 2;
  ApplyMainControlLayoutRow(PMain1CE9(MAP.MainScreenFormPtr)^.F17C, 2);
  ApplyMainControlLayoutRow(PMain1CE9(MAP.MainScreenFormPtr)^.F194, 4);
  ApplyMainControlLayoutRow(PMain1CE9(MAP.MainScreenFormPtr)^.F180, 5);
  ApplyMainControlLayoutRow(PMain1CE9(MAP.MainScreenFormPtr)^.F184, 6);
  InitializeVerticalMapScrollbar(PLayouts1CE9(@DATEN.Data1400[$172])^[7].Left,
    PLayouts1CE9(@DATEN.Data1400[$172])^[7].Top,
    PLayouts1CE9(@DATEN.Data1400[$172])^[7].Width,
    PLayouts1CE9(@DATEN.Data1400[$172])^[7].Height, @A0^);
  ApplyMainControlLayoutRow(PMain1CE9(MAP.MainScreenFormPtr)^.F198, 8);
  InitializeHorizontalMapScrollbar(PLayouts1CE9(@DATEN.Data1400[$172])^[9].Left,
    PLayouts1CE9(@DATEN.Data1400[$172])^[9].Top,
    PLayouts1CE9(@DATEN.Data1400[$172])^[9].Width,
    PLayouts1CE9(@DATEN.Data1400[$172])^[9].Height, @A0^);
  ApplyMainControlLayoutRow(PMain1CE9(MAP.MainScreenFormPtr)^.F19C, 10);
end;

{ ADDRESS: MAIN 0x00041df3 }
procedure RestoreMainWindowImageStrips(A0: Pointer);
type
  TScreen1DF3 = packed record
    Pad0: array[0..$17B] of Byte;
    Heading: TImage;
    Pad180: array[0..$13] of Byte;
    Ref194, Ref198: TControl;
  end;
  PScreen1DF3 = ^TScreen1DF3;
  TRoot1DF3 = string;
  PRoot1DF3 = ^TRoot1DF3;
begin
  GFX.RestoreInfoImageStrip(0, PScreen1DF3(A0)^.Ref194.Width);
  GFX.RestoreStatusImageStrip(0, PScreen1DF3(A0)^.Ref198.Width);
  PScreen1DF3(A0)^.Heading.Picture.LoadFromFile(PRoot1DF3(@MAP.G4F98[0])^ + 'menulei3.bmp');
end;

{ ADDRESS: MAIN 0x00041e4f }
procedure DrawMainWindowHeading(A0: Pointer);
type
  TView1E4F = packed record
    Pad: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PView1E4F = ^TView1E4F;
  TText1E4F = string;
  PText1E4F = ^TText1E4F;
  PWidth1E4F = ^Integer;
  PPointer1E4F = ^Pointer;
begin
  GFX.DrawBitmapText(PView1E4F(MAP.MainScreenFormPtr)^.Image, 1, 0, 1,
    PWidth1E4F(@Data1400[$18C])^, 1, 1, PText1E4F(PPointer1E4F(@MAP.Pad734E[0])^)^);
end;

procedure Proc4_1E9B;
begin
end;

{ ADDRESS: MAIN 0x00041e9b }
procedure THauptschirm.AnimationsTimerTimer(Sender: TObject);
type
  PTimerState = ^TState4;
  TTimerHintRoot = packed record
    Prefix: array[0..$FB] of Byte;
    Window: TWinControl;
    Tail: array[0..3] of Byte;
  end;
  TTimerRect = packed record Left, Top, Right, Bottom: Integer; end;
  TTimerRects = array[0..255] of TTimerRect;
  PTimerRects = ^TTimerRects;
  TTimerMoney = packed record
    Prefix: array[0..$183] of Byte;
    Image: TImage;
    Gap: array[0..$509] of Byte;
    Rects: PTimerRects;
    Busy: Byte;
  end;
  PTimerMoney = ^TTimerMoney;
  TTimerOverview = packed record
    Prefix: array[0..$187] of Byte;
    Image: TImage;
    Gap: array[0..$81] of Byte;
    Rects: UEMAP2.PGrid8;
    Busy: Byte;
    Mode: ShortInt;
  end;
  PTimerOverview = ^TTimerOverview;
  TTimerMenuData = packed record
    Prefix: array[0..$15] of Byte;
    Bounds: array[0..22] of packed record Left, Right: Integer; end;
  end;
  TTimerHints = packed record
    case Byte of
      0: (Prefix26: array[0..$25] of Byte; Overview: array[0..255] of Byte);
      1: (Prefix27: array[0..$26] of Byte; Money: array[0..255] of Byte);
      2: (Prefix3C: array[0..$3B] of Byte; Main: array[0..255] of Byte);
  end;
var
  Reserved: Word;
  I, K, J: ShortInt;
  Cursor: TPoint;
  Found: Boolean;
  HintRoot: TTimerHintRoot absolute MAP.TileAnchorB;
  MenuData: TTimerMenuData absolute DATEN.Pair12AA;
  Hints: TTimerHints absolute Data1600;
  Period: LongInt absolute DATEN.Pair0096;
  StatusTicks: Integer absolute DATEN.Pair009A;
  FrameTick: Integer absolute DATEN.Pair009E;
begin
  DATEN.EnableGameWindowsIfUnblocked;
  if StatusTicks > 0 then
  begin
    Dec(StatusTicks);
    if StatusTicks = 0 then GFX.DrawStatusText(' ');
  end;
  if DATEN.Pair0060[0] <> 0 then
  begin
    Found := False;
    with PTimerMoney(MAP.FinanceMenuFormPtr)^ do
    begin
    if (TWinControl(@Prefix[0]).Focused or HintRoot.Window.Focused)
        and TControl(@Prefix[0]).Enabled and (PTimerMoney(MAP.FinanceMenuFormPtr)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for I := 9 to 14 do
        if GELDMENU.HitTestFinanceItem(Cursor.X - (Image.Left + TControl(@Prefix[0]).Left),
            Cursor.Y - (TControl(@Prefix[0]).Top + Image.Top),
            I, GELDMENU.PRec0DEA(@Prefix[0])^) <> 0 then
        begin
          HELP.ShowContextHint(Rects^[I].Left + Image.Left
              + TControl(@Prefix[0]).Left,
            Rects^[I].Bottom + TControl(@Prefix[0]).Top
              + Image.Top,
            Hints.Money[I], DATMENU.PBitmapForm8(HintRoot.Window)^);
          TWinControl(@Prefix[0]).SetFocus;
          Found := True;
          Break;
        end;
    end;
    end;
    with PTimerOverview(MAP.OverviewMapFormPtr)^ do
    begin
    if (TWinControl(@Prefix[0]).Focused or HintRoot.Window.Focused)
        and TControl(@Prefix[0]).Enabled and (PTimerOverview(MAP.OverviewMapFormPtr)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for K := 16 to 20 do
        if UEMAP2.HitTestOverviewControl(Cursor.X - (Image.Left + TControl(@Prefix[0]).Left),
            Cursor.Y - (TControl(@Prefix[0]).Top + Image.Top),
            K, UEMAP2.POver23(@Prefix[0])^) <> 0 then
        begin
          HELP.ShowContextHint(Integer(Rects^[Mode, K].W0)
              + Image.Left + TControl(@Prefix[0]).Left,
            Integer(Rects^[Mode, K].W3)
              + TControl(@Prefix[0]).Top + Image.Top,
            Hints.Overview[K], DATMENU.PBitmapForm8(HintRoot.Window)^);
          TWinControl(@Prefix[0]).SetFocus;
          Found := True;
          Break;
        end;
    end;
    end;
    if (Focused or HintRoot.Window.Focused) and Enabled and (UnrecoveredState[$22] = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      if (Top + 34 <= Cursor.Y) and (Top + 59 >= Cursor.Y)
          and (Cursor.X >= Left) and (Left + Width >= Cursor.X) then
      begin
        J := BAUMENU.GetMainMenuItemUnderCursor;
        if J <> 23 then
        begin
          HELP.ShowContextHint(MenuData.Bounds[J].Left + Left, Top + 59,
            Hints.Main[J], DATMENU.PBitmapForm8(HintRoot.Window)^);
          SetFocus;
          Found := True;
        end;
      end;
    end;
    if not Found then
      HELP.CollapseControlHeight(TControl(@PTimerState(HintRoot.Window)^));
  end;
  if DATEN.Pair0066[1] = 0 then
  begin
    Inc(PTimerState(Self)^.W1D6);
    Inc(PTimerState(Self)^.W1D8);
    case PTimerState(Self)^.W1D8 of
      1: DATEN.AdvanceTimedEvents;
      2: SOUND.AdvanceSabotageAndBuildingEvents;
      3, 5: DATEN.UpdateRandomType12Tiles;
      4: ABRECHNE.UpdateClassZeroNodeKind36Tiles;
    end;
    if LongInt(PTimerState(Self)^.W1D8) >= Period * 6 then
    begin
      PTimerState(Self)^.W1D8 := 0;
      GFX.AdvanceCalendarDay(GFX.PCalendarFieldsView(MAP.GameCalendar)^);
      GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));

{$IFDEF ENGLISH}
MIDIPLAY.UpdateMidiPlayback
{$ELSE}
BAUMENU.UpdateMidiPlayback
{$ENDIF}
;
    end;
    if LongInt(PTimerState(Self)^.W1D6) >= Period * 1 then
    begin
      PTimerState(Self)^.W1D6 := 0;
      ABRECHNE.DispatchAccountingTick;
    end;
  end;
  Inc(FrameTick);
  FrameTick := FrameTick mod 30;
  SEG15.TriggerPhaseScheduledNodeEvents(FrameTick);
  case Word(THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag) of
    0: ;
    1: StepVerticalMapScrollbar(-1, PTimerState(Self)^);
    2: StepVerticalMapScrollbar(-16, PTimerState(Self)^);
    3: StepVerticalMapScrollbar(16, PTimerState(Self)^);
    4: StepVerticalMapScrollbar(1, PTimerState(Self)^);
    5: StepHorizontalMapScrollbar(-1, PTimerState(Self)^);
    6: StepHorizontalMapScrollbar(-18, PTimerState(Self)^);
    7: StepHorizontalMapScrollbar(18, PTimerState(Self)^);
    8: StepHorizontalMapScrollbar(1, PTimerState(Self)^);
  end;
  if DATEN.Pair0086[1] = 1 then
  begin
    TControl(MAP.MainScreenFormPtr).Left := LongInt(TControl(MAP.MainScreenFormPtr).Left) +
      LongInt(Word(Random(7))) - 3;
    TControl(MAP.MainScreenFormPtr).Top := LongInt(TControl(MAP.MainScreenFormPtr).Top) + LongInt(Word(Random(7))) - 3;
    if PTimerState(Self)^.W1D6 = 1 then SOUND.ApplyRandomTileDamageBatch;
  end;
  if Byte(TControl(MAP.MonitorFormPtr).Visible) = 1 then MONITOR.UpdateNewsMonitorPlayback;
  if DATEN.Data0000_004E[6] <> 0 then
  begin
    EREIGN.AdvanceEventActors;
    if DATEN.G0056 = 1 then
    begin
      EREIGN.SpawnWorldAndViewportActors;
      ANIM.CollectAndSortVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.UpdateMapToolPreview;
      ANIM.RenderSortedVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.RenderConstructionPreview;
      THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.RestoreObjectBackgroundRects;
      EREIGN.RestoreSortedObjectBackgroundRects;
    end;
  end
  else THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;
end;

{ ADDRESS: MAIN 0x000424a0 }
procedure PauseMainAnimationTimer;
begin
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Enabled := False;
end;

{ ADDRESS: MAIN 0x000424b7 }
procedure ResumeMainAnimationTimer;
begin
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Enabled := True;
end;

{ ADDRESS: MAIN 0x00042501 }
procedure InitializeMainWindowControls(var Window: TState4);
type
  PMainWindowBitmaps = ^TObj4;
  TAssetRoot = string;
  PAssetRoot = ^TAssetRoot;

begin
  Window.B1CC := 0;
  Window.B1CD := 0;
  Window.B1CE := 0;
  Window.B1CF := 0;
  Window.B1D0 := 0;
  Window.B1D1 := 0;
  TControl(@Window).Height := 0;
  ApplyMainWindowLayout(@Window);
  RestoreMainWindowImageStrips(@Window);
  DrawMainWindowHeading(@Window);
  Window.W408 := $F0;
  Window.W40A := $ED;
  SetViewportOriginFromScrollCoordinates(Window);
  SetVerticalMapScrollbarRange(0, $1DC, Window.W40A, Window);
  SetHorizontalMapScrollbarRange(0, $1E1, Window.W408, Window);
  DATEN.RedrawModeButtons;
  PMainWindowBitmaps(@Window)^.Obj1A8 := Graphics.TBitmap.Create;
  PMainWindowBitmaps(@Window)^.Obj1AC := Graphics.TBitmap.Create;
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.Obj1A8).LoadFromFile(PAssetRoot(@MAP.G4F98[0])^ + 'kompkn.bmp');
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.Obj1AC).LoadFromFile(PAssetRoot(@MAP.G4F98[0])^ + 'kompknpr.bmp');
  PNativeMainCompassToggle(@Window.Pad40C[0])^.Initialize(
    @PMainWindowBitmaps(@Window)^.Obj1A8, @PMainWindowBitmaps(@Window)^.Obj1AC, '', 0, 9, 0, 0, 16, 16);
  SEG24.PBitmapControlCallView(@Window.Pad40C[0])^.Enable(Window.Ptr19C);
  with TControl(Window.Ptr1A0) do
  begin
    Height := 16;
    Width := 16;
    Left := 0;
    Top := 0;
  end;
  with TControl(Window.Ptr1A4) do
  begin
    Height := 16;
    Width := 16;
    Left := $270;
    Top := 0;
  end;
  PMainWindowBitmaps(@Window)^.Obj1B0 := Graphics.TBitmap.Create;
  PMainWindowBitmaps(@Window)^.Obj1B4 := Graphics.TBitmap.Create;
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.Obj1B0).LoadFromFile(PAssetRoot(@MAP.G4F98[0])^ + 'minimize.bmp');
  Graphics.TBitmap(PMainWindowBitmaps(@Window)^.Obj1B4).LoadFromFile(PAssetRoot(@MAP.G4F98[0])^ + 'minimizp.bmp');
  PNativeMainCloseButton(@Window.Pad2F1[0])^.Initialize(
    @MAP.ShutdownObjects[0], @MAP.ShutdownObjects[1], '', 9, 0, 0, 16, 16);
  SEG24.PBitmapControlCallView(@Window.Pad2F1[0])^.Enable(Window.Ptr1A0);
  PNativeMainMinimizeButton(@Window.Pad1DB[0])^.Initialize(
    @PMainWindowBitmaps(@Window)^.Obj1B0, @PMainWindowBitmaps(@Window)^.Obj1B4, '', 9, 0, 0, 16, 16);
  SEG24.PBitmapControlCallView(@Window.Pad1DB[0])^.Enable(Window.Ptr1A4);
  TForm(@Window).Show;
  TControl(@Window).Repaint;
  THauptschirm(@Window).Hauptbild.Repaint;
end;

{ ADDRESS: MAIN 0x0004283b }
procedure ActivateMainWindowAfterStartup(A0: Pointer);
type PHeight283B = ^Integer;
begin
  Data0000_00A0[0] := 1;
  TTimer(PTRec6532(A0)^.F190).Enabled := True;
  TControl(A0).Height := PHeight283B(@Data1400[$17A])^;
end;

procedure Proc4_2866;
begin
end;

{ ADDRESS: MAIN 0x00042866 }
procedure THauptschirm.FormShow;
type
  TOuter2DAA = packed record
    Pad0: array[0..$183] of Byte;
    F184: Pointer;
  end;
  POuter2DAA = ^TOuter2DAA;
  TInner2DAA = packed record
    Pad0: array[0..$B] of Byte;
    F0C: Pointer;
  end;
  PInner2DAA = ^TInner2DAA;
var Saved: Pointer;
begin
  Saved := PInner2DAA(POuter2DAA(MAP.BackgroundFormPtr)^.F184)^.F0C;
  PInner2DAA(POuter2DAA(MAP.BackgroundFormPtr)^.F184)^.F0C := nil;
  Application.ProcessMessages;
  PInner2DAA(POuter2DAA(MAP.BackgroundFormPtr)^.F184)^.F0C := Saved;
  DARSTELL.RenderFullMapView;
end;

procedure Proc4_28BF;
begin
  A0.Obj1A8.Free;
  A0.Obj1AC.Free;
  A0.Obj1B0.Free;
  A0.Obj1B4.Free;
  A1 := 2;
end;

{ ADDRESS: MAIN 0x000428bf }
procedure THauptschirm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  CloseObjects[0].Free;
  CloseObjects[1].Free;
  CloseObjects[2].Free;
  CloseObjects[3].Free;
  Action := caFree;
end;

{ ADDRESS: MAIN 0x00042909 }
procedure WriteMainWindowState(var Stream: File; var Window: TState4);
begin
  {$I-}
  BlockWrite(Stream, Window.W408, 4);
  BlockWrite(Stream, Window.W1B8, 2);
  BlockWrite(Stream, Window.W1BA, 2);
  BlockWrite(Stream, Window.W1BC, 2);
  BlockWrite(Stream, Window.W1BE, 2);
  BlockWrite(Stream, Window.W1C0, 2);
  BlockWrite(Stream, Window.W1C2, 2);
  BlockWrite(Stream, Window.W1C4, 2);
  BlockWrite(Stream, Window.W1C6, 2);
  BlockWrite(Stream, Window.L1C8, 4);
  BlockWrite(Stream, Window.B1CC, 1);
  BlockWrite(Stream, Window.B1CD, 1);
  BlockWrite(Stream, Window.B1CE, 1);
  BlockWrite(Stream, Window.B1CF, 1);
  BlockWrite(Stream, Window.B1D0, 1);
  BlockWrite(Stream, Window.B1D1, 1);
  BlockWrite(Stream, Window.L1D2, 4);
  BlockWrite(Stream, Window.W1D6, 2);
  BlockWrite(Stream, Window.W1D8, 2);
  BlockWrite(Stream, Window.B1DA, 1);
  BlockWrite(Stream, Window.B51B, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00042b1d }
procedure ReadMainWindowState(var Stream: File; var Window: TState4);
begin
  {$I-}
  BlockRead(Stream, Window.W408, 4);
  BlockRead(Stream, Window.W1B8, 2);
  BlockRead(Stream, Window.W1BA, 2);
  BlockRead(Stream, Window.W1BC, 2);
  BlockRead(Stream, Window.W1BE, 2);
  BlockRead(Stream, Window.W1C0, 2);
  BlockRead(Stream, Window.W1C2, 2);
  BlockRead(Stream, Window.W1C4, 2);
  BlockRead(Stream, Window.W1C6, 2);
  BlockRead(Stream, Window.L1C8, 4);
  BlockRead(Stream, Window.B1CC, 1);
  BlockRead(Stream, Window.B1CD, 1);
  BlockRead(Stream, Window.B1CE, 1);
  BlockRead(Stream, Window.B1CF, 1);
  BlockRead(Stream, Window.B1D0, 1);
  BlockRead(Stream, Window.B1D1, 1);
  BlockRead(Stream, Window.L1D2, 4);
  BlockRead(Stream, Window.W1D6, 2);
  BlockRead(Stream, Window.W1D8, 2);
  BlockRead(Stream, Window.B1DA, 1);
  BlockRead(Stream, Window.B51B, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00042e09 }
procedure THauptschirm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TDirectionKeys2E09 = array[0..3] of Byte;
  PDirectionKeys2E09 = ^TDirectionKeys2E09;
var Reserved: Word;

{$F-}
{ ADDRESS: MAIN 0x00042d31 }
procedure RotateMapAndRefreshCompass(A0: Byte);
begin
  DATEN.SetMapOrientation(Byte(A0));
  KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00042d4c }
procedure ScrollMapFromKeyboard(A0, A1: Integer);
type
  PState2D4C = ^TState4;
begin
  if Self.UnrecoveredState[$24F] = 0 then
  begin
    UEMAP2.EraseOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
    ScrollMainMapViewport(A0, A1, PState2D4C(Self)^);
    UEMAP2.DrawOverviewViewportOutline(UEMAP2.POver23(MAP.OverviewMapFormPtr)^);
    TControl(PObj18C(MAP.OverviewMapFormPtr)^.F18C).Refresh;
    RefreshMainMapScrollbars(PState2D4C(Self)^);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00042daa }
procedure ToggleModeButtonFromKeyboard(A0: Byte);
type
  TOuter2DAA = packed record
    Pad0: array[0..$183] of Byte;
    F184: Pointer;
  end;
  POuter2DAA = ^TOuter2DAA;
  TInner2DAA = packed record
    Pad0: array[0..$B] of Byte;
    F0C: Pointer;
  end;
  PInner2DAA = ^TInner2DAA;
var Saved: Pointer;
begin
  MAP.B5FBE := Byte(A0);
  Saved := PInner2DAA(POuter2DAA(MAP.BackgroundFormPtr)^.F184)^.F0C;
  PInner2DAA(POuter2DAA(MAP.BackgroundFormPtr)^.F184)^.F0C := nil;
  Application.ProcessMessages;
  PInner2DAA(POuter2DAA(MAP.BackgroundFormPtr)^.F184)^.F0C := Saved;
  DATEN.ToggleSelectedModeButton;
end;
{$F+}
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $51: if PRec6612(MAP.EndFormPtr)^.B180 = 0 then
        TForm(MAP.EndFormPtr).Show;
      $31, $44: ToggleModeButtonFromKeyboard(0);
      $32, $13, $50: ToggleModeButtonFromKeyboard(1);
      $33, $4F: ToggleModeButtonFromKeyboard(2);
      $34, $4E: ToggleModeButtonFromKeyboard(3);
      $35, $47: ToggleModeButtonFromKeyboard(4);
      $36, $55, $BA: ToggleModeButtonFromKeyboard(5);
      $37, $48: ToggleModeButtonFromKeyboard(6);
      $38, $53: ToggleModeButtonFromKeyboard(7);
      $39, $41: ToggleModeButtonFromKeyboard(8);
      $30, $59: ToggleModeButtonFromKeyboard(21);
      $DB, $49: ToggleModeButtonFromKeyboard(22);
      $70: ToggleModeButtonFromKeyboard(9);
      $71: ToggleModeButtonFromKeyboard(10);
      $72: ToggleModeButtonFromKeyboard(11);
      $73: ToggleModeButtonFromKeyboard(12);
      $74: ToggleModeButtonFromKeyboard(13);
      $75: ToggleModeButtonFromKeyboard(14);
      $76: ToggleModeButtonFromKeyboard(15);
      $77: ToggleModeButtonFromKeyboard(16);
      $78: ToggleModeButtonFromKeyboard(17);
      $79: ToggleModeButtonFromKeyboard(18);
      $7A: ToggleModeButtonFromKeyboard(19);
      $7B: ToggleModeButtonFromKeyboard(20);
      $23, $61: ScrollMapFromKeyboard(-2, 2);
      $28, $62: ScrollMapFromKeyboard(0, 2);
      $22, $63: ScrollMapFromKeyboard(2, 2);
      $25, $64: ScrollMapFromKeyboard(-2, 0);
      $27, $66: ScrollMapFromKeyboard(2, 0);
      $24, $67: ScrollMapFromKeyboard(-2, -2);
      $26, $68: ScrollMapFromKeyboard(0, -2);
      $21, $69: ScrollMapFromKeyboard(2, -2);
      $2D, $60: RotateMapAndRefreshCompass(PDirectionKeys2E09(@DATEN.Pair007E[0])^[DATEN.Pred7c]);
      $2E, $6E: RotateMapAndRefreshCompass(PDirectionKeys2E09(@DATEN.Pair007E[4])^[DATEN.Pred7c]);
    end
  else if Shift = [ssCtrl] then
    case Key of
      $23, $61: ScrollMapFromKeyboard(-6, 6);
      $28, $62: ScrollMapFromKeyboard(0, 6);
      $22, $63: ScrollMapFromKeyboard(6, 6);
      $25, $64: ScrollMapFromKeyboard(-6, 0);
      $27, $66: ScrollMapFromKeyboard(6, 0);
      $24, $67: ScrollMapFromKeyboard(-6, -6);
      $26, $68: ScrollMapFromKeyboard(0, -6);
      $21, $69: ScrollMapFromKeyboard(6, -6);
    end
  else if Shift = [ssAlt] then
  begin
    if Key = $73 then
    begin
      Key := $FF;
      if PRec6612(MAP.EndFormPtr)^.B180 = 0 then
        TForm(MAP.EndFormPtr).Show;
    end;
  end
  else if Shift = [ssShift, ssAlt, ssCtrl] then
    case Key of
      $47: begin
        SEG15.AdjustActorBalance(1000000000, 1);
        DATEN.Pair006E[1] := 1;
      end;
      $4E: AnimationsTimer.Interval := Word(GFX.MaxInt32(10, LongInt(Word(AnimationsTimer.Interval - 10))));
      $4D: AnimationsTimer.Interval := Word(GFX.MinInt32(200, LongInt(Word(AnimationsTimer.Interval + 10))));
    end;
end;

procedure Proc4_3214;
begin
  if ToggleSelectionAtPoint(A4, A5, A6.Ptr19C, A6.Pad40C) <> 0 then
    TControl(@Byte(A6.Ptr19C^)).Refresh;
end;

{ ADDRESS: MAIN 0x00043214 }
procedure THauptschirm.eckimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PEck3214 = ^TState4;
begin
  if ToggleSelectionAtPoint(X, Y, PEck3214(Self)^.Ptr19C, PEck3214(Self)^.Pad40C) <> 0 then
    TControl(PEck3214(Self)^.Ptr19C).Refresh;
end;

procedure Proc4_324C;
begin
end;

{ ADDRESS: MAIN 0x0004324c }
procedure THauptschirm.CloseBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PCloseView324C(Self)^.Disp324C.Hit32C0(X, Y, PCloseView324C(Self)^.Stored324C) then
    TControl(PCloseView324C(Self)^.Stored324C).Refresh;
end;

procedure Proc4_3286;
begin
end;

{ ADDRESS: MAIN 0x00043286 }
procedure THauptschirm.CloseBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PCloseView324C(Self)^.Disp324C.Release32C0(X, Y, PCloseView324C(Self)^.Stored324C) then
    TControl(PCloseView324C(Self)^.Stored324C).Refresh;
end;

procedure Proc4_32C0;
begin
end;

{ ADDRESS: MAIN 0x000432c0 }
procedure THauptschirm.KleinbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PView32C0(Self)^.Disp32C0.Hit32C0(X, Y, PView32C0(Self)^.StoredFarPtr32C0) then
    TControl(PView32C0(Self)^.StoredFarPtr32C0).Refresh;
end;

procedure Proc4_32FA;
begin
end;

{ ADDRESS: MAIN 0x000432fa }
procedure THauptschirm.KleinbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PView32C0(Self)^.Disp32C0.Release32C0(X, Y, PView32C0(Self)^.StoredFarPtr32C0) then
    TControl(PView32C0(Self)^.StoredFarPtr32C0).Refresh;
end;
{ Synthetic CallersInit4 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
