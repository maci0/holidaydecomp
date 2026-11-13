unit DATWIN;
{ Reconstructed scaffold, holiday.exe code segment 4 (16212 bytes).
  This is unit holding TEndeform, THauptschirm; the original kept its forms inside the segment's
  own  unit (docs/tree.md).
  Evidence: form TEndeform (1 components), form THauptschirm (11 components).
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes;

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
    4:0x2e09 before its Proc6_0F19 and Proc6_0F53 calls; extent unknown. }
  TInner190 = packed record
    Pad: array[0..27] of Byte;      { 0x00 .. 0x1b }
    W1C: Word;                      { 0x1c .. 0x1d }
  end;
  PInner190 = ^TInner190;
  { What MAP.P6612 points at, read by 4:0x2e09 (Byte at +0x180) and by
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
  PKey4 = ^TKey4;  { What MAP.G723A points at. Only the far pointer at +0x18c is read,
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

procedure Proc4_0456(var A0: TState4);
procedure Proc4_0480(A0, A1: Word);
procedure Proc4_049E(A0, A1: Word);
procedure Proc4_04B0(A0: Pointer);
procedure Proc4_04BC(A0: Pointer);
procedure Proc4_050B(A0: Pointer);
procedure Proc4_051D(A0, A1: Pointer);
procedure Proc4_052E(A0, A1: Pointer);
procedure Proc4_0549(A0, A1, A2, A3: Word);
procedure Proc4_0550(A0: Pointer);
procedure Proc4_0558(A0, A1, A2, A3: Word);
procedure Proc4_055F(A0: Pointer);
procedure Proc4_0566(A0, A1: Pointer);
procedure Proc4_0577(A0, A1, A2, A3: Word);
procedure Proc4_0595(A0, A1, A2, A3: Word);
procedure Proc4_05A7(A0: Pointer);
procedure Proc4_067C(A0: Pointer);
procedure Proc4_0697(var A0: TState4);
procedure Proc4_06F1(var A0: TState4);
procedure Proc4_074D(var A0: TState4);
procedure Proc4_0787(A0, A1: Integer; A2: Pointer);
procedure Proc4_07DC(A0, A1: Integer; var A2: TState4);
procedure Proc4_0A55(A0, A1, A2, A3: Integer; A4: Pointer);
procedure Proc4_0B0F(A0, A1, A2: Word; var A3: TState4);
function Proc4_0B38(var A0: TState4): LongInt;
procedure Proc4_0BF4(var A0: TState4);
procedure Proc4_0C8B(A0: Pointer);
procedure Proc4_0CF7(A0: Integer; var A1: TState4);
procedure Proc4_0D92(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_0FA2(A0, A1: Word; A2: TFlagSet4; A3: Word; A4: Integer; var A5: TState4);
procedure Proc4_10B6(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_11DD(A0, A1, A2, A3: Integer; A4: Pointer);
procedure Proc4_1297(A0, A1, A2: Word; var A3: TState4);
function Proc4_12C0(var A0: TState4): LongInt;
procedure Proc4_137C(var A0: TState4);
procedure Proc4_1413(A0: Pointer);
procedure Proc4_147F(A0: Integer; var A1: TState4);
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
procedure Proc4_1C79(A0: Pointer; A1: Integer);
procedure Proc4_1CE9(A0: Pointer);
procedure Proc4_1DF3(A0: Pointer);
procedure Proc4_1E4F(A0: Pointer);
procedure Proc4_1E9B(A0, A1, A2, A3: Word);
procedure Proc4_24A0;
procedure Proc4_24B7;
procedure Proc4_2501(var A0: TState4);
procedure Proc4_283B(A0: Pointer);
procedure Proc4_2866(A0, A1, A2, A3: Word);
procedure Proc4_28BF(var A0: TObj4; var A1: Byte; var A2: Byte);
procedure Proc4_2909(var A0: file; var A1: TState4);
procedure Proc4_2B1D(var A0: file; var A1: TState4);
procedure Proc4_2E09(A0: Pointer; A1: Pointer; A2: TShiftState; A3: Pointer);
procedure Proc4_3214(A0, A1, A2, A3, A4, A5: Word; var A6: TState4);
procedure Proc4_324C(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_3286(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_32C0(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_32FA(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_34CA(A0: ShortInt; A1: Pointer);
procedure Proc4_3588(A0: ShortInt; A1: string; A2: Pointer);
procedure Proc4_3603(A0: ShortInt; A1: string; A2: Pointer);
procedure Proc4_367C(A0: ShortInt; A1: Pointer);
procedure Proc4_36CE(A0: ShortInt; A1: Pointer);
procedure Proc4_37DD(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_38D4(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc4_395F(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc4_3AAD(A0: Pointer);
procedure Proc4_3B5F(A0, A1, A2, A3: Word);
procedure Proc4_3D05(A0, A1, A2, A3: Word);
procedure Proc4_3D30(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc4_3EA6;
procedure Proc4_3F02;
procedure Proc4_3F47(A0, A1: Word);
procedure Proc4_3F4E(A0, A1: Word);
var
  { ADDRESS: MAIN 0x00227376 }
  P7376: Pointer;
  { ADDRESS: MAIN 0x0022737A }
  P737A: Pointer;


type
  TEndeform = class(TForm)
    EndeImage: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..0] of Byte;
  published
    procedure FormShow(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure EndeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure EndeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure EndeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;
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
    procedure GlobalInfo;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..875] of Byte;
  published
    procedure InfoboxOKButtonClick;
    procedure InfoboxInselbuttonClick;
    procedure InselboxOkbuttonClick(Sender: TObject);
    procedure GlobalboxOkbuttonClick(Sender: TObject);
    procedure InfoboxGlobalbuttonClick(Sender: TObject);
    procedure CloseButtonDblClick;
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

implementation

uses ABRECHNE, DATEN, BAUFEN, AUKTION, GFX, KOMPASS, HIGHSCOR, HAUS, DARSTELL, SCHLUSS, GELD,
  SEG15, MENU, ANIM, EREIGN, SOUND, MAP, UEBERMAP, SEG24, DataVal, WinProcs, WinTypes;

{ ADDRESS: MAIN 0x00040456 }
procedure Proc4_0456;
begin
  if A0.B10F <> 0 then
    Proc7_314F(MAP.G6620^)
  else
    Proc7_3243(MAP.G6620^);
end;

{ ADDRESS: MAIN 0x00040480 }
procedure Proc4_0480;
begin
  if PRec6612(MAP.P6612)^.B180 = 0 then
    TForm(MAP.P6612).Show;
end;

{ ADDRESS: MAIN 0x0004049e }
procedure Proc4_049E;
begin
  Application.Minimize;
end;

{ ADDRESS: MAIN 0x000404b0 }
procedure Proc4_04B0;
begin
  Proc10_2700;
end;

{ ADDRESS: MAIN 0x000404bc }
procedure Proc4_04BC(A0: Pointer);
var
  Cursor: TPoint;
  R: array[0..3] of Integer;
begin
  WinProcs.GetCursorPos(Cursor);
  BAUFEN.Proc3_3D8D(R);
  R[3] := Cursor.X - TControl(MAP.P6532).Left;
  R[2] := Cursor.Y - TControl(MAP.P6532).Top;
  { shortcut: compass header still has two Words; use Pointer when that declaration is corrected. }
  KOMPASS.Proc7_1EAC(R[3], R[2], R[1], R[0], Seg(MAP.P65FC^), Ofs(MAP.P65FC^));
end;

{ ADDRESS: MAIN 0x0004050b }
procedure Proc4_050B;
begin
  KOMPASS.Proc7_1EE0(MAP.P65FC);
end;

procedure Proc4_051D;
begin
  Proc4_050B(A1);
end;

procedure Proc4_052E;
begin
  Proc4_050B(A1);
  Proc4_0550(A1);
end;

procedure Proc4_0549;
begin
end;

{ ADDRESS: MAIN 0x00040550 }
procedure Proc4_0550;
var
  Spare550: LongInt;
begin
end;

procedure Proc4_0558;
begin
end;

{ ADDRESS: MAIN 0x0004055f }
procedure Proc4_055F;
begin
end;

procedure Proc4_0566;
begin
  Proc4_055F(A1);
end;

procedure Proc4_0577;
begin
end;

procedure Proc4_0595;
begin
end;

{ ADDRESS: MAIN 0x000405a7 }
procedure Proc4_05A7(A0: Pointer);
type
  PState05A7 = ^TState4;
begin
  if DataVal.PadData1200_00CA[$74] <> 0 then
    Proc4_06F1(PState05A7(A0)^)
  else
    Proc4_0697(PState05A7(A0)^);
  Proc4_0C8B(@A0^);
  Proc4_1413(@A0^);
  { shortcut: Pointer ABI adds a four-byte with cache; replace when callers permit a var state formal. }
  with PState05A7(A0)^ do
    case DataVal.Pred7c of
      0: begin
        W1C0 := W40A;
        W1C6 := W408;
      end;
      1: begin
        W1C0 := W1BC - W408;
        W1C6 := W40A;
      end;
      2: begin
        W1C0 := W1BC - W40A;
        W1C6 := W1C2 - W408;
      end;
      3: begin
        W1C0 := W408;
        W1C6 := W1C2 - W40A;
      end;
    end;
  Proc4_0BF4(PState05A7(A0)^);
  Proc4_137C(PState05A7(A0)^);
end;

{ ADDRESS: MAIN 0x0004067c }
procedure Proc4_067C;
begin
  Proc4_0C8B(A0);
  Proc4_1413(A0);
end;

{ ADDRESS: MAIN 0x00040697 }
procedure Proc4_0697(var A0: TState4);
begin
  MAP.W5532 := ((A0.W40A + $3E8 - A0.W408) div 2) + $7D - $1F4;
  MAP.W5530 := ((A0.W408 + $3E8 + A0.W40A + 1) div 2) + (-$7E) - $1F4;
  MAP.W5534 := (A0.W408 + $FA + A0.W40A) mod 2;
end;

{ ADDRESS: MAIN 0x000406f1 }
procedure Proc4_06F1(var A0: TState4);
begin
  MAP.W5532 := ((A0.W40A + $3E8 - A0.W408 + 1) div 2) + $7D - $1F4;
  MAP.W5530 := ((A0.W408 + $3E8 + A0.W40A + 2) div 2) + (-$7E) - $1F4;
  MAP.W5534 := (A0.W408 + $FA + A0.W40A) mod 2;
end;

{ ADDRESS: MAIN 0x0004074d }
procedure Proc4_074D(var A0: TState4);
begin
  A0.W408 := LongInt(MAP.I5530) + $FA - LongInt(MAP.I5532);
  A0.W40A := LongInt(MAP.I5530) + LongInt(MAP.I5532);
end;

{ ADDRESS: MAIN 0x00040787 }
procedure Proc4_0787(A0, A1: Integer; A2: Pointer);
type
  PState0787 = ^TState4;
begin
  UEBERMAP.Proc23_1485(UEBERMAP.POver23(MAP.G723A)^);
  MAP.I5530 := A0 - 10;
  MAP.I5532 := A1;
  Proc4_074D(PState0787(A2)^);
  Proc4_05A7(@A2^);
  DARSTELL.Proc10_2700;
  UEBERMAP.Proc23_1349(UEBERMAP.POver23(MAP.G723A)^);
  TControl(PObj18C(MAP.G723A)^.F18C).Refresh;
end;

{ ADDRESS: MAIN 0x000407dc }
procedure Proc4_07DC(A0, A1: Integer; var A2: TState4);
begin
  ANIM.Proc17_6C8B;
  case DataVal.Pred7c of
    0: begin
      A2.W408 := A2.W408 + A0;
      A2.W40A := A2.W40A + A1;
      A2.W408 := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W408, A2.W1C4), A2.W1C2));
      A2.W40A := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W40A, A2.W1BE), A2.W1BC));
      Proc4_0697(A2);
      DARSTELL.Proc10_0144(A0, A1);
    end;
    1: begin
      A2.W408 := A2.W408 - A1;
      A2.W40A := A2.W40A + A0;
      A2.W408 := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W408, A2.W1BE), A2.W1BC));
      A2.W40A := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W40A, A2.W1C4), A2.W1C2));
      Proc4_0697(A2);
      DARSTELL.Proc10_0144(-A1, A0);
    end;
    2: begin
      A2.W408 := A2.W408 - A0;
      A2.W40A := A2.W40A - A1;
      A2.W408 := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W408, A2.W1C4), A2.W1C2));
      A2.W40A := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W40A, A2.W1BE), A2.W1BC));
      Proc4_0697(A2);
      DARSTELL.Proc10_0144(-A0, -A1);
    end;
    3: begin
      A2.W408 := A2.W408 + A1;
      A2.W40A := A2.W40A - A0;
      A2.W408 := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W408, A2.W1BE), A2.W1BC));
      A2.W40A := Integer(GFX.Proc6_0F53(GFX.Proc6_0F19(A2.W40A, A2.W1C4), A2.W1C2));
      Proc4_0697(A2);
      DARSTELL.Proc10_0144(A1, -A0);
    end;
  end;
  ANIM.Proc17_7FB1;
end;

{ ADDRESS: MAIN 0x00040a55 }
procedure Proc4_0A55(A0, A1, A2, A3: Integer; A4: Pointer);
type
  PState0A55 = ^TState4;
  PPointer0A55 = ^Pointer;
var
  Src, Dest: Word;
begin
  TImage(PState0A55(MAP.P6532)^.Ptr188).Left := A0;
  TImage(PState0A55(MAP.P6532)^.Ptr188).Top := A1;
  TImage(PState0A55(MAP.P6532)^.Ptr188).Width := A2;
  TImage(PState0A55(MAP.P6532)^.Ptr188).Height := A3;
  Src := Graphics.TBitmap(PPointer0A55(@MAP.Pad5FE4[$36])^).Canvas.Handle;
  Dest := TImage(PState0A55(A4)^.Ptr188).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, TImage(PState0A55(A4)^.Ptr188).Width,
    TImage(PState0A55(A4)^.Ptr188).Height, Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00040b0f }
procedure Proc4_0B0F;
begin
  A3.W1BE := A0;
  A3.W1BC := A1;
  A3.W1C0 := A2;
  Proc4_0BF4(A3);
end;

{ ADDRESS: MAIN 0x00040b38 }
function Proc4_0B38(var A0: TState4): LongInt;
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
procedure Proc4_0BF4(var A0: TState4);
type
  PPointer0BF4 = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer0BF4(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(A0.Ptr188).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Integer(Proc4_0B38(A0)), 16, 20,
    Src, 0, 16, $008800C6);
  WinProcs.BitBlt(Dest, 0, Integer(Proc4_0B38(A0)), 16, 20,
    Src, 16, 16, $00660046);
  TImage(A0.Ptr188).Refresh;
end;

{ ADDRESS: MAIN 0x00040c8b }
procedure Proc4_0C8B(A0: Pointer);
type
  PState0C8B = ^TState4;
  PPointer0C8B = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer0C8B(@MAP.Pad5FE4[$36])^).Canvas.Handle;
  Dest := TImage(PState0C8B(A0)^.Ptr188).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, Integer(Proc4_0B38(PState0C8B(A0)^)), 16, 20,
    Src, 0, Integer(Proc4_0B38(PState0C8B(A0)^)), $00CC0020);
end;

{ ADDRESS: MAIN 0x00040cf7 }
procedure Proc4_0CF7;
var
  T, Diff: Integer;
begin
  T := A1.W1C0 + A0;
  if T < A1.W1BE then
    T := A1.W1BE
  else if T > A1.W1BC then
    T := A1.W1BC;
  Diff := T - A1.W1C0;
  Proc4_0C8B(@A1);
  A1.W1C0 := T;
  Proc4_0BF4(A1);
  Proc23_1485(UEBERMAP.POver23(MAP.G723A)^);
  Proc4_07DC(0, Diff, A1);
  Proc23_1349(UEBERMAP.POver23(MAP.G723A)^);
  Far22C6(PObj18C(MAP.G723A)^.F18C^);
end;

procedure Proc4_0D92;
begin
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
          Proc4_0CF7(Word(((A5.Ptr188^.W24 - $2f) div 2 +
            (L - A5.L1C8) * LongInt(A5.W1BC - A5.W1BE)) div
            (A5.Ptr188^.W24 - $30)), A5);
          A5.L1C8 := L;
        end;
end;

procedure Proc4_10B6;
begin
end;

{ ADDRESS: MAIN 0x000411dd }
procedure Proc4_11DD(A0, A1, A2, A3: Integer; A4: Pointer);
type
  PState11DD = ^TState4;
  PPointer11DD = ^Pointer;
var
  Src, Dest: Word;
begin
  TImage(PState11DD(MAP.P6532)^.Ptr18C).Left := A0;
  TImage(PState11DD(MAP.P6532)^.Ptr18C).Top := A1;
  TImage(PState11DD(MAP.P6532)^.Ptr18C).Width := A2;
  TImage(PState11DD(MAP.P6532)^.Ptr18C).Height := A3;
  Src := Graphics.TBitmap(PPointer11DD(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
  Dest := TImage(PState11DD(A4)^.Ptr18C).Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, TImage(PState11DD(A4)^.Ptr18C).Width,
    TImage(PState11DD(A4)^.Ptr18C).Height, Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00041297 }
procedure Proc4_1297;
begin
  A3.W1C4 := A0;
  A3.W1C2 := A1;
  A3.W1C6 := A2;
  Proc4_137C(A3);
end;

{ ADDRESS: MAIN 0x000412c0 }
function Proc4_12C0(var A0: TState4): LongInt;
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
procedure Proc4_137C(var A0: TState4);
type
  PPointer137C = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer137C(@MAP.Pad5FE4[$32])^).Canvas.Handle;
  Dest := TImage(A0.Ptr18C).Canvas.Handle;
  WinProcs.BitBlt(Dest, Integer(Proc4_12C0(A0)), 0, 20, 16,
    Src, 0, 0, $008800C6);
  WinProcs.BitBlt(Dest, Integer(Proc4_12C0(A0)), 0, 20, 16,
    Src, 20, 0, $00660046);
  TImage(A0.Ptr18C).Refresh;
end;

{ ADDRESS: MAIN 0x00041413 }
procedure Proc4_1413(A0: Pointer);
type
  PState1413 = ^TState4;
  PPointer1413 = ^Pointer;
var
  Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer1413(@MAP.Pad5FE4[$3A])^).Canvas.Handle;
  Dest := TImage(PState1413(A0)^.Ptr18C).Canvas.Handle;
  WinProcs.BitBlt(Dest, Integer(Proc4_12C0(PState1413(A0)^)), 0, 20, 16,
    Src, Integer(Proc4_12C0(PState1413(A0)^)), 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x0004147f }
procedure Proc4_147F;
var
  T, Diff: Integer;
begin
  T := A1.W1C6 + A0;
  if T < A1.W1C4 then
    T := A1.W1C4
  else if T > A1.W1C2 then
    T := A1.W1C2;
  Diff := T - A1.W1C6;
  Proc4_1413(@A1);
  A1.W1C6 := T;
  Proc4_137C(A1);
  Proc23_1485(UEBERMAP.POver23(MAP.G723A)^);
  Proc4_07DC(Diff, 0, A1);
  Proc23_1349(UEBERMAP.POver23(MAP.G723A)^);
  Far22C6(PObj18C(MAP.G723A)^.F18C^);
end;

procedure Proc4_151A;
begin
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
          Proc4_147F(Word(((A5.Ptr18C^.W22 - $2f) div 2 +
            (LongInt(L) - A5.L1C8) * LongInt(A5.W1C2 - A5.W1C4)) div
            (A5.Ptr18C^.W22 - $30)), A5);
          A5.L1C8 := L;
        end;
end;

procedure Proc4_181F;
begin
end;

procedure Proc4_1946;
begin
  Proc2_2C20;
end;

procedure Proc4_1952;
begin
end;

procedure Proc4_1984;
begin
end;

procedure Proc4_1AE6;
begin
end;

procedure Proc4_1B31;
begin
end;

procedure Proc4_1B8E;
begin
end;

procedure Proc4_1BD9;
begin
end;

procedure Proc4_1C58;
begin
end;

{ ADDRESS: MAIN 0x00041c79 }
procedure Proc4_1C79(A0: Pointer; A1: Integer);
type
  TLayout1C79 = packed record
    W0, Left, Top, Width, Height: Integer;
  end;
  TLayouts1C79 = array[0..10] of TLayout1C79;
  PLayouts1C79 = ^TLayouts1C79;
begin
  TControl(A0).Left := PLayouts1C79(@DataVal.Data1400[$172])^[A1].Left;
  TControl(A0).Top := PLayouts1C79(@DataVal.Data1400[$172])^[A1].Top;
  TControl(A0).Width := PLayouts1C79(@DataVal.Data1400[$172])^[A1].Width;
  TControl(A0).Height := PLayouts1C79(@DataVal.Data1400[$172])^[A1].Height;
  if PLayouts1C79(@DataVal.Data1400[$172])^[A1].W0 = 0 then
    TControl(A0).Show
  else
    TControl(A0).Hide;
end;

{ ADDRESS: MAIN 0x00041ce9 }
procedure Proc4_1CE9(A0: Pointer);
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
  TControl(A0).Width := PLayouts1CE9(@DataVal.Data1400[$172])^[0].Width;
  TControl(A0).Left := Integer(MAP.W54FC) div 2 - PLayouts1CE9(@DataVal.Data1400[$172])^[0].Width div 2;
  TControl(A0).Top := Integer(MAP.W54FE) div 2 - PLayouts1CE9(@DataVal.Data1400[$172])^[0].Height div 2;
  Proc4_1C79(PMain1CE9(MAP.P6532)^.F17C, 2);
  Proc4_1C79(PMain1CE9(MAP.P6532)^.F194, 4);
  Proc4_1C79(PMain1CE9(MAP.P6532)^.F180, 5);
  Proc4_1C79(PMain1CE9(MAP.P6532)^.F184, 6);
  Proc4_0A55(PLayouts1CE9(@DataVal.Data1400[$172])^[7].Left,
    PLayouts1CE9(@DataVal.Data1400[$172])^[7].Top,
    PLayouts1CE9(@DataVal.Data1400[$172])^[7].Width,
    PLayouts1CE9(@DataVal.Data1400[$172])^[7].Height, @A0^);
  Proc4_1C79(PMain1CE9(MAP.P6532)^.F198, 8);
  Proc4_11DD(PLayouts1CE9(@DataVal.Data1400[$172])^[9].Left,
    PLayouts1CE9(@DataVal.Data1400[$172])^[9].Top,
    PLayouts1CE9(@DataVal.Data1400[$172])^[9].Width,
    PLayouts1CE9(@DataVal.Data1400[$172])^[9].Height, @A0^);
  Proc4_1C79(PMain1CE9(MAP.P6532)^.F19C, 10);
end;

{ ADDRESS: MAIN 0x00041df3 }
procedure Proc4_1DF3(A0: Pointer);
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
  GFX.Proc6_213F(0, PScreen1DF3(A0)^.Ref194.Width);
  GFX.Proc6_21A8(0, PScreen1DF3(A0)^.Ref198.Width);
  PScreen1DF3(A0)^.Heading.Picture.LoadFromFile(PRoot1DF3(@MAP.G4F98[0])^ + 'menulei3.bmp');
end;

{ ADDRESS: MAIN 0x00041e4f }
procedure Proc4_1E4F(A0: Pointer);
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
  GFX.Proc6_23D3(PView1E4F(MAP.P6532)^.Image, 1, 0, 1,
    PWidth1E4F(@Data1400[$18C])^, 1, 1, PText1E4F(PPointer1E4F(@MAP.Pad734E[0])^)^);
end;

procedure Proc4_1E9B;
begin
end;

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

{ ADDRESS: MAIN 0x000424a0 }
procedure Proc4_24A0;
begin
  THauptschirm(MAP.P6532).AnimationsTimer.Enabled := False;
end;

{ ADDRESS: MAIN 0x000424b7 }
procedure Proc4_24B7;
begin
  THauptschirm(MAP.P6532).AnimationsTimer.Enabled := True;
end;

{ ADDRESS: MAIN 0x00042501 }
procedure Proc4_2501(var A0: TState4);
type
  PState2501 = ^TState4;
  PObjects2501 = ^TObj4;
  PInline2501 = ^TDerived32C0;
  TRoot2501 = string;
  PRoot2501 = ^TRoot2501;
  TVMT6 = packed record
    Size, NegativeSize: Word;
    Parent: LongInt;
    Slots: array[0..5] of Pointer;
  end;
  TVMT7 = packed record
    Size, NegativeSize: Word;
    Parent: LongInt;
    Slots: array[0..6] of Pointer;
  end;
  TButtonInit2501 = procedure(var Normal, Pressed: TObject; Caption: string;
    Flag: Byte; Font, X, Y, W, H, VMT: Word; var Obj);
  TIconInit2501 = procedure(var Normal, Pressed: TObject; Caption: string;
    Font, X, Y, W, H, VMT: Word; var Obj);
const
  CompassVMT: TVMT6 = (Size:280; NegativeSize:$FEE8; Parent:0;
    Slots:(@Proc4_0456, @SEG24.TControl24.Slot0C, @SEG24.TControl24.Slot10,
      @DATEN.Proc2_16B5, @SEG24.TControl24.Slot18, @DATEN.Proc2_1715));
  CloseVMT: TVMT7 = (Size:278; NegativeSize:$FEEA; Parent:0;
    Slots:(@Proc4_0480, @SEG24.TControl24.Slot0C, @SEG24.TControl24.Slot10,
      @DATEN.Proc2_1432, @SEG24.TControl24.Slot18, @DATEN.Proc2_14C1, @DATEN.Proc2_14F7));
  MiniVMT: TVMT7 = (Size:278; NegativeSize:$FEEA; Parent:0;
    Slots:(@Proc4_049E, @SEG24.TControl24.Slot0C, @SEG24.TControl24.Slot10,
      @DATEN.Proc2_1432, @SEG24.TControl24.Slot18, @DATEN.Proc2_14C1, @DATEN.Proc2_14F7));
var ButtonInit: TButtonInit2501; IconInit: TIconInit2501;
begin
  A0.B1CC := 0;
  A0.B1CD := 0;
  A0.B1CE := 0;
  A0.B1CF := 0;
  A0.B1D0 := 0;
  A0.B1D1 := 0;
  TControl(@A0).Height := 0;
  Proc4_1CE9(@A0);
  Proc4_1DF3(@A0);
  Proc4_1E4F(@A0);
  A0.W408 := $F0;
  A0.W40A := $ED;
  Proc4_0697(A0);
  Proc4_0B0F(0, $1DC, A0.W40A, A0);
  Proc4_1297(0, $1E1, A0.W408, A0);
  DATEN.Proc2_2B3B;
  PObjects2501(@A0)^.Obj1A8 := Graphics.TBitmap.Create;
  PObjects2501(@A0)^.Obj1AC := Graphics.TBitmap.Create;
  Graphics.TBitmap(PObjects2501(@A0)^.Obj1A8).LoadFromFile(PRoot2501(@MAP.G4F98[0])^ + 'kompkn.bmp');
  Graphics.TBitmap(PObjects2501(@A0)^.Obj1AC).LoadFromFile(PRoot2501(@MAP.G4F98[0])^ + 'kompknpr.bmp');
  { shortcut: typed views until SEG24 exposes the proven constructor argument groups. }
  @ButtonInit := @SEG24.TToggle24.Proc24_0559;
  ButtonInit(PObjects2501(@A0)^.Obj1A8, PObjects2501(@A0)^.Obj1AC, '', 0,
    9, 0, 0, 16, 16, Ofs(CompassVMT), A0.Pad40C[0]);
  PInline2501(@A0.Pad40C[0])^.Virt1(A0.Ptr19C);
  with TControl(A0.Ptr1A0) do
  begin
    Height := 16;
    Width := 16;
    Left := 0;
    Top := 0;
  end;
  with TControl(A0.Ptr1A4) do
  begin
    Height := 16;
    Width := 16;
    Left := $270;
    Top := 0;
  end;
  PObjects2501(@A0)^.Obj1B0 := Graphics.TBitmap.Create;
  PObjects2501(@A0)^.Obj1B4 := Graphics.TBitmap.Create;
  Graphics.TBitmap(PObjects2501(@A0)^.Obj1B0).LoadFromFile(PRoot2501(@MAP.G4F98[0])^ + 'minimize.bmp');
  Graphics.TBitmap(PObjects2501(@A0)^.Obj1B4).LoadFromFile(PRoot2501(@MAP.G4F98[0])^ + 'minimizp.bmp');
  @IconInit := @SEG24.TButton24.Proc24_083B;
  IconInit(MAP.ShutdownObjects[0], MAP.ShutdownObjects[1], '', 9, 0, 0, 16, 16,
    Ofs(CloseVMT), A0.Pad2F1[0]);
  PInline2501(@A0.Pad2F1[0])^.Virt1(A0.Ptr1A0);
  IconInit(PObjects2501(@A0)^.Obj1B0, PObjects2501(@A0)^.Obj1B4, '', 9, 0, 0, 16, 16,
    Ofs(MiniVMT), A0.Pad1DB[0]);
  PInline2501(@A0.Pad1DB[0])^.Virt1(A0.Ptr1A4);
  TForm(@A0).Show;
  TControl(@A0).Repaint;
  THauptschirm(@A0).Hauptbild.Repaint;
end;

{ ADDRESS: MAIN 0x0004283b }
procedure Proc4_283B(A0: Pointer);
type PHeight283B = ^Integer;
begin
  Data0000_00A0[0] := 1;
  TTimer(PTRec6532(A0)^.F190).Enabled := True;
  TControl(A0).Height := PHeight283B(@Data1400[$17A])^;
end;

procedure Proc4_2866;
begin
end;

procedure Proc4_28BF;
begin
  A0.Obj1A8.Free;
  A0.Obj1AC.Free;
  A0.Obj1B0.Free;
  A0.Obj1B4.Free;
  A1 := 2;
end;

{ ADDRESS: MAIN 0x00042909 }
procedure Proc4_2909;
begin
  BlockWrite(A0, A1.W408, 4);
  BlockWrite(A0, A1.W1B8, 2);
  BlockWrite(A0, A1.W1BA, 2);
  BlockWrite(A0, A1.W1BC, 2);
  BlockWrite(A0, A1.W1BE, 2);
  BlockWrite(A0, A1.W1C0, 2);
  BlockWrite(A0, A1.W1C2, 2);
  BlockWrite(A0, A1.W1C4, 2);
  BlockWrite(A0, A1.W1C6, 2);
  BlockWrite(A0, A1.L1C8, 4);
  BlockWrite(A0, A1.B1CC, 1);
  BlockWrite(A0, A1.B1CD, 1);
  BlockWrite(A0, A1.B1CE, 1);
  BlockWrite(A0, A1.B1CF, 1);
  BlockWrite(A0, A1.B1D0, 1);
  BlockWrite(A0, A1.B1D1, 1);
  BlockWrite(A0, A1.L1D2, 4);
  BlockWrite(A0, A1.W1D6, 2);
  BlockWrite(A0, A1.W1D8, 2);
  BlockWrite(A0, A1.B1DA, 1);
  BlockWrite(A0, A1.B51B, 1);
end;

{ ADDRESS: MAIN 0x00042b1d }
procedure Proc4_2B1D;
begin
  BlockRead(A0, A1.W408, 4);
  BlockRead(A0, A1.W1B8, 2);
  BlockRead(A0, A1.W1BA, 2);
  BlockRead(A0, A1.W1BC, 2);
  BlockRead(A0, A1.W1BE, 2);
  BlockRead(A0, A1.W1C0, 2);
  BlockRead(A0, A1.W1C2, 2);
  BlockRead(A0, A1.W1C4, 2);
  BlockRead(A0, A1.W1C6, 2);
  BlockRead(A0, A1.L1C8, 4);
  BlockRead(A0, A1.B1CC, 1);
  BlockRead(A0, A1.B1CD, 1);
  BlockRead(A0, A1.B1CE, 1);
  BlockRead(A0, A1.B1CF, 1);
  BlockRead(A0, A1.B1D0, 1);
  BlockRead(A0, A1.B1D1, 1);
  BlockRead(A0, A1.L1D2, 4);
  BlockRead(A0, A1.W1D6, 2);
  BlockRead(A0, A1.W1D8, 2);
  BlockRead(A0, A1.B1DA, 1);
  BlockRead(A0, A1.B51B, 1);
end;

procedure Proc4_2E09;
type PKey2E09 = ^Word;
begin
  THauptschirm(A3).FormKeyDown(TObject(A0), PKey2E09(A1)^, A2);
end;

procedure Proc4_3214;
begin
  if Proc24_0797(A4, A5, A6.Ptr19C, A6.Pad40C) <> 0 then
    Far22C6(A6.Ptr19C^);
end;

procedure Proc4_324C;
begin
end;

procedure Proc4_3286;
begin
end;

procedure Proc4_32C0;
begin
end;

procedure Proc4_32FA;
begin
end;

{$F-}
{ ADDRESS: MAIN 0x0004347d }
function Proc4_347D(A0, A1: Integer; A2: ShortInt): Boolean;
type
  TBounds347D = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows347D = array[0..7] of TBounds347D;
  PBoundsRows347D = ^TBoundsRows347D;
begin
  Proc4_347D := GFX.Proc6_1517(A0, A1,
    PBoundsRows347D(@Data1800_0000[$BA])^[A2].AMin,
    PBoundsRows347D(@Data1800_0000[$BA])^[A2].BMin,
    PBoundsRows347D(@Data1800_0000[$BA])^[A2].AMax,
    PBoundsRows347D(@Data1800_0000[$BA])^[A2].BMax);
end;
{$F+}

{ ADDRESS: MAIN 0x000434ca }
procedure Proc4_34CA(A0: ShortInt; A1: Pointer);
type
  TView34CA = packed record
    Pad: array[0..$17B] of Byte;
    Image: TImage;
  end;
  PView34CA = ^TView34CA;
  TBounds34CA = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows34CA = array[0..7] of TBounds34CA;
  PBoundsRows34CA = ^TBoundsRows34CA;
  PPointer34CA = ^Pointer;
var Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer34CA(@MAP.Pad6616[0])^).Canvas.Handle;
  Dest := PView34CA(A1)^.Image.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    PBoundsRows34CA(@Data1800_0000[$BA])^[A0].AMin,
    PBoundsRows34CA(@Data1800_0000[$BA])^[A0].BMin,
    PBoundsRows34CA(@Data1800_0000[$BA])^[A0].AMax - PBoundsRows34CA(@Data1800_0000[$BA])^[A0].AMin + 1,
    PBoundsRows34CA(@Data1800_0000[$BA])^[A0].BMax - PBoundsRows34CA(@Data1800_0000[$BA])^[A0].BMin + 1,
    Src,
    PBoundsRows34CA(@Data1800_0000[$BA])^[A0].AMin,
    PBoundsRows34CA(@Data1800_0000[$BA])^[A0].BMin, $00CC0020);
end;

{ ADDRESS: MAIN 0x00043588 }
procedure Proc4_3588(A0: ShortInt; A1: string; A2: Pointer);
type
  TView3588 = packed record
    Pad: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PView3588 = ^TView3588;
  TBounds3588 = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows3588 = array[0..7] of TBounds3588;
  PBoundsRows3588 = ^TBoundsRows3588;
begin
  GFX.Proc6_23D3(PView3588(A2)^.Image, 9,
    PBoundsRows3588(@Data1800_0000[$BA])^[A0].AMin + 3,
    PBoundsRows3588(@Data1800_0000[$BA])^[A0].BMin + 2,
    PBoundsRows3588(@Data1800_0000[$BA])^[A0].AMax - PBoundsRows3588(@Data1800_0000[$BA])^[A0].AMin,
    1, 1, A1);
end;

{ ADDRESS: MAIN 0x00043603 }
procedure Proc4_3603(A0: ShortInt; A1: string; A2: Pointer);
type
  TView3603 = packed record
    Pad: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PView3603 = ^TView3603;
  TBounds3603 = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows3603 = array[0..7] of TBounds3603;
  PBoundsRows3603 = ^TBoundsRows3603;
begin
  GFX.Proc6_23D3(PView3603(A2)^.Image, 9,
    PBoundsRows3603(@Data1800_0000[$BA])^[A0].AMin + 2,
    PBoundsRows3603(@Data1800_0000[$BA])^[A0].BMin + 1,
    PBoundsRows3603(@Data1800_0000[$BA])^[A0].AMax - PBoundsRows3603(@Data1800_0000[$BA])^[A0].AMin,
    1, 1, A1);
end;

{ ADDRESS: MAIN 0x0004367c }
procedure Proc4_367C(A0: ShortInt; A1: Pointer);
type
  PPointer367C = ^Pointer;
  TTexts367C = array[0..23] of string;
  PTexts367C = ^TTexts367C;
begin
  Proc4_34CA(A0, @A1^);
  case A0 of
  6:
    Proc4_3603(A0, PTexts367C(PPointer367C(@MAP.Pad734E[0])^)^[3], @A1^);
  4:
    Proc4_3603(A0, PTexts367C(PPointer367C(@MAP.Pad734E[0])^)^[4], @A1^);
  end;
end;

{ ADDRESS: MAIN 0x000436ce }
procedure Proc4_36CE(A0: ShortInt; A1: Pointer);
type
  TView36CE = packed record
    Pad: array[0..$17B] of Byte;
    Image: TImage;
  end;
  PView36CE = ^TView36CE;
  TBounds36CE = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows36CE = array[0..7] of TBounds36CE;
  PBoundsRows36CE = ^TBoundsRows36CE;
  TTexts36CE = array[0..23] of string;
  PTexts36CE = ^TTexts36CE;
  PPointer36CE = ^Pointer;
var Src, Dest: Word;
begin
  Dest := PView36CE(A1)^.Image.Canvas.Handle;
  { Native callers supply 1/4/6; other source handles are undefined. }
  case A0 of
  1: Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  6, 4: Src := Graphics.TBitmap(PPointer36CE(@MAP.Pad6616[4])^).Canvas.Handle;
  end;
  WinProcs.BitBlt(Dest,
    PBoundsRows36CE(@Data1800_0000[$BA])^[A0].AMin,
    PBoundsRows36CE(@Data1800_0000[$BA])^[A0].BMin,
    PBoundsRows36CE(@Data1800_0000[$BA])^[A0].AMax - PBoundsRows36CE(@Data1800_0000[$BA])^[A0].AMin + 1,
    PBoundsRows36CE(@Data1800_0000[$BA])^[A0].BMax - PBoundsRows36CE(@Data1800_0000[$BA])^[A0].BMin + 1,
    Src, 0, 0, $00CC0020);
  case A0 of
  6: Proc4_3588(A0, PTexts36CE(PPointer36CE(@MAP.Pad734E[0])^)^[3], @A1^);
  4: Proc4_3588(A0, PTexts36CE(PPointer36CE(@MAP.Pad734E[0])^)^[4], @A1^);
  end;
end;

procedure Proc4_37DD;
begin
end;

procedure Proc4_38D4;
begin
end;

procedure Proc4_395F;
begin
end;

{ ADDRESS: MAIN 0x00043aad }
procedure Proc4_3AAD(A0: Pointer);
type
  TView3AAD = packed record
    Pad: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PView3AAD = ^TView3AAD;
  TBounds3AAD = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows3AAD = array[0..7] of TBounds3AAD;
  PBoundsRows3AAD = ^TBoundsRows3AAD;
  TTexts3AAD = array[0..23] of string;
  PTexts3AAD = ^TTexts3AAD;
  PPointer3AAD = ^Pointer;
begin
  Proc4_3603(6, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[3], @A0^);
  Proc4_3603(4, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[4], @A0^);
  GFX.Proc6_23D3(PView3AAD(A0)^.Image, 1,
    PBoundsRows3AAD(@Data1800_0000[$BA])^[2].AMin,
    PBoundsRows3AAD(@Data1800_0000[$BA])^[2].BMin + 1,
    PBoundsRows3AAD(@Data1800_0000[$BA])^[2].AMax - PBoundsRows3AAD(@Data1800_0000[$BA])^[2].AMin,
    1, 1, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[1]);
  GFX.Proc6_23D3(PView3AAD(A0)^.Image, 7,
    PBoundsRows3AAD(@Data1800_0000[$BA])^[3].AMin,
    PBoundsRows3AAD(@Data1800_0000[$BA])^[3].BMin,
    PBoundsRows3AAD(@Data1800_0000[$BA])^[3].AMax - PBoundsRows3AAD(@Data1800_0000[$BA])^[3].AMin,
    1, 1, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[2]);
end;

procedure Proc4_3B5F;
begin
end;

procedure Proc4_3D05;
begin
end;

procedure Proc4_3D30;
begin
end;

{$F-}
{ ADDRESS: MAIN 0x00043dc4 }
procedure Proc4_3DC4;
{$I-}
type
  PLong3DC4 = ^LongInt;
  PPointer3DC4 = ^Pointer;
  TRoot3DC4 = string;
  PRoot3DC4 = ^TRoot3DC4;
  TTextTable3DC4 = array[0..23] of string;
  PTextTable3DC4 = ^TTextTable3DC4;
  TShortRows3DC4 = array[0..34] of string[30];
  PShortRows3DC4 = ^TShortRows3DC4;
var
  F: Text;
  I: ShortInt;
  Reserved: Byte; { Preserve the native gap before the second counter. }
  J: ShortInt;
begin
  Assign(F, PRoot3DC4(@MAP.AuktionTxt[0])^ + 'Sonstige.txt');
  Reset(F);
  ReadLn(F);
  ReadLn(F, PLong3DC4(@MAP.TileAnchorB[$100])^);
  for I := 0 to 23 do
  begin
    ReadLn(F);
    ReadLn(F, PTextTable3DC4(PPointer3DC4(@MAP.Pad734E[0])^)^[I]);
  end;
  ReadLn(F);
  for J := 0 to 34 do
    ReadLn(F, PShortRows3DC4(P737A)^[J]);
  Close(F);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x00043ea6 }
procedure Proc4_3EA6;
type
  PPointer3EA6 = ^Pointer;
  TText3EA6 = string;
  PText3EA6 = ^TText3EA6;
  TTextTable3EA6 = array[0..23] of TText3EA6;
  PTextTable3EA6 = ^TTextTable3EA6;
begin
  GetMem(PPointer3EA6(@MAP.Pad734E[0])^, $1800);
  GetMem(PPointer3EA6(@MAP.Pad734E[4])^, $100);
  GetMem(P7376, $4C8);
  GetMem(P737A, $43D);
  Proc4_3DC4;
  PText3EA6(PPointer3EA6(@MAP.Pad734E[4])^)^ :=
    PTextTable3EA6(PPointer3EA6(@MAP.Pad734E[0])^)^[5];
end;

{ ADDRESS: MAIN 0x00043f02 }
procedure Proc4_3F02;
type PPointer3F02 = ^Pointer;
begin
  FreeMem(P7376, $4C8);
  FreeMem(PPointer3F02(@MAP.Pad734E[0])^, $1800);
  FreeMem(PPointer3F02(@MAP.Pad734E[4])^, $100);
  FreeMem(P737A, $43D);
end;

{ ADDRESS: MAIN 0x00043f47 }
procedure Proc4_3F47;
begin
end;

{ ADDRESS: MAIN 0x00043f4e }
procedure Proc4_3F4E;
begin
end;

{ ADDRESS: MAIN 0x00043b5f }
procedure TEndeform.FormShow;
type
  TBitmap3B5F = Graphics.TBitmap;
  PBitmap3B5F = ^TBitmap3B5F;
  TRoot3B5F = string;
  PRoot3B5F = ^TRoot3B5F;
  PSize3B5F = ^Integer;
  PReceiver3B5F = ^Byte;
var Src, Dest: Word;
begin
  Proc4_24A0;
  DATEN.Proc2_2970(3);
  Enabled := True;
  Top := (Integer(MAP.W54FE) - PSize3B5F(@Data1800_0000[$C0])^) div 2;
  Left := (Integer(MAP.W54FC) - PSize3B5F(@Data1800_0000[$BE])^) div 2;
  Width := PSize3B5F(@Data1800_0000[$BE])^ + 1;
  Height := PSize3B5F(@Data1800_0000[$C0])^ + 1;
  EndeImage.Top := 0;
  EndeImage.Left := 0;
  EndeImage.Width := PSize3B5F(@Data1800_0000[$BE])^ + 1;
  EndeImage.Height := PSize3B5F(@Data1800_0000[$C0])^ + 1;
  PBitmap3B5F(@MAP.Pad6616[0])^ := Graphics.TBitmap.Create;
  PBitmap3B5F(@MAP.Pad6616[0])^.LoadFromFile(PRoot3B5F(@MAP.G4F98[0])^ + 'Exitform.BMP');
  PBitmap3B5F(@MAP.Pad6616[4])^ := Graphics.TBitmap.Create;
  PBitmap3B5F(@MAP.Pad6616[4])^.LoadFromFile(PRoot3B5F(@MAP.G4F98[0])^ + 'BilButPr.BMP');
  Src := PBitmap3B5F(@MAP.Pad6616[0])^.Canvas.Handle;
  Dest := EndeImage.Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, Width, Height, Src, 0, 0, $00CC0020);
  Proc4_3AAD(@PReceiver3B5F(Self)^);
  EndeImage.Refresh;
end;

{ ADDRESS: MAIN 0x00043d05 }
procedure TEndeform.FormHide;
type
  PObject3D05 = ^TObject;
begin
  PObject3D05(@MAP.Pad6616[0])^.Free;
  PObject3D05(@MAP.Pad6616[4])^.Free;
  DATEN.Proc2_29CC;
end;

{ ADDRESS: MAIN 0x000437dd }
procedure TEndeform.EndeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PPoint37DD = ^TPoint;
  PReceiver37DD = ^Byte;
begin
  if Button = mbLeft then
  begin
    if Proc4_347D(X, Y, 1) then
    begin
      MAP.Pad6616[8] := 1;
      Proc4_36CE(1, @PReceiver37DD(Self)^);
      EndeImage.Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc4_347D(X, Y, 5) then
    begin
      MAP.Pad6616[8] := 5;
      Proc4_36CE(4, @PReceiver37DD(Self)^);
      EndeImage.Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc4_347D(X, Y, 7) then
    begin
      MAP.Pad6616[8] := 7;
      Proc4_36CE(6, @PReceiver37DD(Self)^);
      EndeImage.Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc4_347D(X, Y, 2) then
    begin
      MAP.Pad6616[8] := 2;
      WinProcs.GetCursorPos(PPoint37DD(@MAP.P6046)^);
      PPoint37DD(@MAP.P6046)^.X := PPoint37DD(@MAP.P6046)^.X - Left;
      PPoint37DD(@MAP.P6046)^.Y := PPoint37DD(@MAP.P6046)^.Y - Top;
      Height := $10;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000438d4 }
procedure TEndeform.EndeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PPoint38D4 = ^TPoint;
begin
  if (MAP.Pad6616[8] = 2) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PPoint38D4(@MAP.P6042)^);
    TControl(Self).Left := Integer(GFX.Proc6_0F53(
      LongInt(Integer(MAP.W54FC) - TControl(Self).Width),
      GFX.Proc6_0F19(0, LongInt(PPoint38D4(@MAP.P6042)^.X - PPoint38D4(@MAP.P6046)^.X))));
    TControl(Self).Top := Integer(GFX.Proc6_0F53(
      LongInt(Integer(MAP.W54FE) - TControl(Self).Height),
      GFX.Proc6_0F19(0, LongInt(PPoint38D4(@MAP.P6042)^.Y - PPoint38D4(@MAP.P6046)^.Y))));
  end;
end;

{ ADDRESS: MAIN 0x0004395f }
procedure TEndeform.EndeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TFileAction395F = procedure(S: string);
  PPointer395F = ^Pointer;
  TRoot395F = string;
  PRoot395F = ^TRoot395F;
  PReceiver395F = ^Byte;
  PHeight395F = ^Integer;
var FileAction: TFileAction395F;
begin
  if Button = mbLeft then
  begin
    if MAP.Pad6616[8] = 1 then
    begin
      Proc4_367C(1, @PReceiver395F(Self)^);
      EndeImage.Refresh;
      SOUND.Proc20_30B6(10);
      if Proc4_347D(X, Y, 1) then
      begin
        Hide;
        Proc4_24B7;
      end;
    end
    else if MAP.Pad6616[8] = 5 then
    begin
      Proc4_367C(4, @PReceiver395F(Self)^);
      EndeImage.Refresh;
      SOUND.Proc20_30B6(10);
      if Proc4_347D(X, Y, 5) then
      begin
        Hide;
        Proc4_24B7;
      end;
    end
    else if MAP.Pad6616[8] = 7 then
    begin
      Proc4_367C(6, @PReceiver395F(Self)^);
      EndeImage.Refresh;
      SOUND.Proc20_30B6(10);
      if Proc4_347D(X, Y, 7) then
      begin
        Hide;
        PRec6612(Self)^.B180 := 1;
        Application.ProcessMessages;
        { shortcut: typed call view until the owning file declaration exposes its proven string argument. }
        @FileAction := @HAUS.Proc9_2BAE;
        FileAction(PRoot395F(@MAP.TileAnchorA[$2C])^ + 'Last.map');
        SCHLUSS.Proc13_0F52(Seg(PPointer395F(@MAP.Pad1751[4])^^), Ofs(PPointer395F(@MAP.Pad1751[4])^^));
        PRec6612(Self)^.B180 := 0;
      end;
    end
    else if MAP.Pad6616[8] = 2 then
      Height := PHeight395F(@Data1800_0000[$C0])^ + 1;
    MAP.Pad6616[8] := 0;
  end;
end;

{ ADDRESS: MAIN 0x00043d30 }
procedure TEndeform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TFileAction3D30 = procedure(S: string);
  PPointer3D30 = ^Pointer;
  TRoot3D30 = string;
  PRoot3D30 = ^TRoot3D30;
var FileAction: TFileAction3D30;
begin
  case Key of
  $20, $1B:
    if PRec6612(Self)^.B180 = 0 then
    begin
      Hide;
      Proc4_24B7;
    end;
  $0D:
    begin
      Hide;
      PRec6612(Self)^.B180 := 1;
      Application.ProcessMessages;
      { shortcut: typed call view until the owning file declaration exposes its proven string argument. }
      @FileAction := @HAUS.Proc9_2BAE;
      FileAction(PRoot3D30(@MAP.TileAnchorA[$2C])^ + 'Last.map');
      SCHLUSS.Proc13_0F52(Seg(PPointer3D30(@MAP.Pad1751[4])^^), Ofs(PPointer3D30(@MAP.Pad1751[4])^^));
      PRec6612(Self)^.B180 := 0;
    end;
  end;
end;

{ ADDRESS: MAIN 0x0004051d }
procedure THauptschirm.InfoboxOKButtonClick;
begin
  Proc4_050B(Self);
end;

{ ADDRESS: MAIN 0x0004052e }
procedure THauptschirm.InfoboxInselbuttonClick;
begin
  Proc4_050B(Self);
  Proc4_0550(Self);
end;

{ ADDRESS: MAIN 0x00040549 }
procedure THauptschirm.InselboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x00040558 }
procedure THauptschirm.GlobalboxOkbuttonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x00040566 }
procedure THauptschirm.InfoboxGlobalbuttonClick(Sender: TObject);
begin
  GlobalInfo;
end;

{ ADDRESS: MAIN 0x00040577 }
procedure THauptschirm.CloseButtonDblClick;
begin
  if PRec6612(MAP.P6612)^.B180 = 0 then
    UEBERMAP.Far56E1(MAP.P6612);
end;

{ ADDRESS: MAIN 0x00040595 }
procedure THauptschirm.MinimizeButtonClick(Sender: TObject);
begin
  Application.Minimize;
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
      Proc4_0CF7(-1, PState0D92(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 1;
    end
    else if NSScrollbild.Height - 16 <= Y then
    begin
      Src := Graphics.TBitmap(PPointer0D92(@MAP.Pad5FE4[$42])^).Canvas.Handle;
      Dest := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$19] := 1;
      NSScrollbild.Refresh;
      Proc4_0CF7(1, PState0D92(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 4;
    end
    else if LongInt(Y) < Proc4_0B38(PState0D92(Self)^) then
    begin
      Proc4_0CF7(-16, PState0D92(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 2;
    end
    else if LongInt(Y) > Proc4_0B38(PState0D92(Self)^) + 15 then
    begin
      Proc4_0CF7(16, PState0D92(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 3;
    end
    else
    begin
      PInteger0D92(@UnrecoveredState[2])^ := LongInt(Y) - Proc4_0B38(PState0D92(Self)^);
      UnrecoveredState[$15] := 1;
      PLongInt0D92(@UnrecoveredState[$10])^ := Y - PInteger0D92(@UnrecoveredState[2])^;
    end;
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
    Proc4_0CF7(Integer(((T - PLongInt0FA2(@UnrecoveredState[$10])^) *
      LongInt(PInteger0FA2(@UnrecoveredState[4])^ - PInteger0FA2(@UnrecoveredState[6])^) +
      LongInt((NSScrollbild.Height - 47) div 2)) div LongInt(NSScrollbild.Height - 48)), PState0FA2(Self)^);
    PLongInt0FA2(@UnrecoveredState[$10])^ := T;
  end;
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
  THauptschirm(MAP.P6532).AnimationsTimer.Tag := 0;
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
      Proc4_147F(-1, PState151A(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 5;
    end
    else if WOScrollbild.Width - 16 <= X then
    begin
      Src := Graphics.TBitmap(MAP.G602E).Canvas.Handle;
      Dest := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, WOScrollbild.Width - 16, 0, 16, 16, Src, 0, 0, $00CC0020);
      UnrecoveredState[$17] := 1;
      WOScrollbild.Refresh;
      Proc4_147F(1, PState151A(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 8;
    end
    else if LongInt(X) < Proc4_12C0(PState151A(Self)^) then
    begin
      Proc4_147F(-18, PState151A(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 6;
    end
    else if LongInt(X) > Proc4_12C0(PState151A(Self)^) + 15 then
    begin
      Proc4_147F(18, PState151A(Self)^);
      THauptschirm(MAP.P6532).AnimationsTimer.Tag := 7;
    end
    else
    begin
      PInteger151A(@UnrecoveredState[0])^ := LongInt(X) - Proc4_12C0(PState151A(Self)^);
      UnrecoveredState[$14] := 1;
      PLongInt151A(@UnrecoveredState[$10])^ := X - PInteger151A(@UnrecoveredState[0])^;
    end;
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
    Proc4_147F(Integer(((LongInt(T) - PLongInt172A(@UnrecoveredState[$10])^) *
      LongInt(PInteger172A(@UnrecoveredState[$A])^ - PInteger172A(@UnrecoveredState[$C])^) +
      LongInt((WOScrollbild.Width - 47) div 2)) div LongInt(WOScrollbild.Width - 48)), PState172A(Self)^);
    PLongInt172A(@UnrecoveredState[$10])^ := T;
  end;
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
  THauptschirm(MAP.P6532).AnimationsTimer.Tag := 0;
end;

{ ADDRESS: MAIN 0x00041946 }
procedure THauptschirm.ButtonImageClick(Sender: TObject);
begin
  Proc2_2C20;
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
  BAUFEN.Proc3_399A;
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
    AUKTION.Proc5_3DD0;
    case MAP.W6056 of
      $10: Proc16_3195;
      $16: begin
        MAP.Pad645A[$5E] := 0;
        Proc4_04BC(@PState1984(Self)^);
      end;
    end;
  end
  else if Shift = [ssLeft, ssDouble] then
  begin
    case MAP.W6056 of
      $16: begin
        MAP.Pad645A[$5E] := 1;
        Proc4_04BC(@PState1984(Self)^);
      end;
    end;
  end
  else if Shift = [ssRight] then
  begin
    PInteger1984(@UnrecoveredState[$1A])^ := TControl(MAP.P6532).Left + Hauptbild.Left + Hauptbild.Width div 2;
    PInteger1984(@UnrecoveredState[$1C])^ := TControl(MAP.P6532).Top + Hauptbild.Top + Hauptbild.Height div 2;
    WinProcs.GetCursorPos(Cursor);
    UEBERMAP.Proc23_1485(UEBERMAP.POver23(MAP.G723A)^);
    Proc4_07DC((-PInteger1984(@UnrecoveredState[$1A])^ + Cursor.X) div 32,
      (-PInteger1984(@UnrecoveredState[$1C])^ + Cursor.Y) div 18, PState1984(Self)^);
    UEBERMAP.Proc23_1349(UEBERMAP.POver23(MAP.G723A)^);
    TControl(PObj18C(MAP.G723A)^.F18C).Refresh;
    Proc4_05A7(@PState1984(Self)^);
  end
  else Hauptbild.Cursor := 0;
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
  BAUFEN.Proc3_399A;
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
  case MAP.W6056 of
    $10: if Button = mbLeft then Proc16_31ED;
    $16: if MAP.Pad645A[$5E] = 0 then Proc4_050B(@PState1B31(Self)^);
  end;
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
  PPoint1B8E(@MAP.P6046)^.X := PPoint1B8E(@MAP.P6046)^.X - TControl(MAP.P6532).Left;
  PPoint1B8E(@MAP.P6046)^.Y := PPoint1B8E(@MAP.P6046)^.Y - TControl(MAP.P6532).Top;
  TForm(MAP.P6532).ClientHeight := $10;
end;

{ ADDRESS: MAIN 0x00041bd9 }
procedure THauptschirm.UeberschriftbildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PPoint1BD9 = ^TPoint;
begin
  if ssLeft in Shift then
  begin
    WinProcs.GetCursorPos(PPoint1BD9(@MAP.P6042)^);
    TControl(MAP.P6532).Left := Integer(GFX.Proc6_0F53(
      LongInt(Integer(MAP.W54FC) - TControl(MAP.P6532).Width),
      GFX.Proc6_0F19(0, LongInt(PPoint1BD9(@MAP.P6042)^.X - PPoint1BD9(@MAP.P6046)^.X))));
    TControl(MAP.P6532).Top := Integer(GFX.Proc6_0F53(
      LongInt(Integer(MAP.W54FE) - TControl(MAP.P6532).Height),
      GFX.Proc6_0F19(0, LongInt(PPoint1BD9(@MAP.P6042)^.Y - PPoint1BD9(@MAP.P6046)^.Y))));
  end;
end;

{ ADDRESS: MAIN 0x00041c58 }
procedure THauptschirm.UeberschriftbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
type
  PState1C58 = ^TState4;
  PHeight1C58 = ^Integer;
begin
  if PState1C58(Self)^.B1DA = 0 then
    TForm(MAP.P6532).ClientHeight := PHeight1C58(@Data1400[$17A])^;
end;

{ ADDRESS: MAIN 0x00041e9b }
procedure THauptschirm.AnimationsTimerTimer(Sender: TObject);
type
  PTimerState = ^TState4;
  PTimerPointer = ^Pointer;
  TTimerCell = GFX.TCell6;
  PTimerCell = ^TTimerCell;
  TTimerHint = procedure(X, Y: Integer; Index: ShortInt; Receiver: Pointer);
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
    Rects: UEBERMAP.PGrid8;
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
  TTimerScratch = packed record
    case Byte of
      0: (DateText: string);
      1: (Padding: array[0..251] of Byte; Hover: Pointer);
  end;
const EmptyStatus: string[1] = '';
var
  Reserved: Word;
  I, K, J: ShortInt;
  Cursor: TPoint;
  Found: Boolean;
  Scratch: TTimerScratch;
  Hint: TTimerHint;
  HintRoot: TTimerHintRoot absolute MAP.TileAnchorB;
  MenuData: TTimerMenuData absolute DataVal.Pair12AA;
  Hints: TTimerHints absolute DataVal.Data1600;
  Period: LongInt absolute DataVal.Pair0096;
  StatusTicks: Integer absolute DataVal.Pair009A;
  FrameTick: Integer absolute DataVal.Pair009E;
begin
  @Hint := @HIGHSCOR.Proc8_3DC7;
  DATEN.Proc2_2A0C;
  if StatusTicks > 0 then
  begin
    Dec(StatusTicks);
    if StatusTicks = 0 then GFX.Proc6_22DE(Seg(EmptyStatus), Ofs(EmptyStatus));
  end;
  if DataVal.Pair0060[0] <> 0 then
  begin
    Found := False;
    Scratch.Hover := MAP.G6F04;
    if (TWinControl(Scratch.Hover).Focused or HintRoot.Window.Focused)
        and TControl(Scratch.Hover).Enabled and (PTimerMoney(MAP.G6F04)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for I := 9 to 14 do
        if GELD.Proc14_0294(Cursor.X - (PTimerMoney(Scratch.Hover)^.Image.Left + TControl(Scratch.Hover).Left),
            Cursor.Y - (TControl(Scratch.Hover).Top + PTimerMoney(Scratch.Hover)^.Image.Top),
            I, GELD.PRec0DEA(Scratch.Hover)^) <> 0 then
        begin
          Hint(PTimerMoney(Scratch.Hover)^.Rects^[I].Left + PTimerMoney(Scratch.Hover)^.Image.Left
              + TControl(Scratch.Hover).Left,
            PTimerMoney(Scratch.Hover)^.Rects^[I].Bottom + TControl(Scratch.Hover).Top
              + PTimerMoney(Scratch.Hover)^.Image.Top,
            Hints.Money[I], @PTimerMoney(HintRoot.Window)^);
          TWinControl(Scratch.Hover).SetFocus;
          Found := True;
          Break;
        end;
    end;
    Scratch.Hover := MAP.G723A;
    if (TWinControl(Scratch.Hover).Focused or HintRoot.Window.Focused)
        and TControl(Scratch.Hover).Enabled and (PTimerOverview(MAP.G723A)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for K := 16 to 20 do
        if UEBERMAP.Proc23_02E9(Cursor.X - (PTimerOverview(Scratch.Hover)^.Image.Left + TControl(Scratch.Hover).Left),
            Cursor.Y - (TControl(Scratch.Hover).Top + PTimerOverview(Scratch.Hover)^.Image.Top),
            K, @PTimerOverview(Scratch.Hover)^) <> 0 then
        begin
          Hint(Integer(PTimerOverview(Scratch.Hover)^.Rects^[PTimerOverview(Scratch.Hover)^.Mode, K].W0)
              + PTimerOverview(Scratch.Hover)^.Image.Left + TControl(Scratch.Hover).Left,
            Integer(PTimerOverview(Scratch.Hover)^.Rects^[PTimerOverview(Scratch.Hover)^.Mode, K].W3)
              + TControl(Scratch.Hover).Top + PTimerOverview(Scratch.Hover)^.Image.Top,
            Hints.Overview[K], @PTimerOverview(HintRoot.Window)^);
          TWinControl(Scratch.Hover).SetFocus;
          Found := True;
          Break;
        end;
    end;
    if (Focused or HintRoot.Window.Focused) and Enabled and (UnrecoveredState[$22] = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      if (Top + 34 <= Cursor.Y) and (Top + 59 >= Cursor.Y)
          and (Cursor.X >= Left) and (Left + Width >= Cursor.X) then
      begin
        BAUFEN.Proc3_394E;
        asm mov J, al end;
        if J <> 23 then
        begin
          Hint(MenuData.Bounds[J].Left + Left, Top + 59,
            Hints.Main[J], @PTimerState(HintRoot.Window)^);
          SetFocus;
          Found := True;
        end;
      end;
    end;
    { shortcut: inline the proven25B hide helper until its external provider has the correct Self ABI. }
    if not Found then
      if HintRoot.Window.Height <> 0 then HintRoot.Window.Height := 0;
  end;
  if DataVal.Pair0066[1] = 0 then
  begin
    Inc(PTimerState(Self)^.W1D6);
    Inc(PTimerState(Self)^.W1D8);
    case PTimerState(Self)^.W1D8 of
      1: DATEN.Proc2_3084;
      2: SOUND.Proc20_117E;
      3: DATEN.Proc2_129E;
      4: ;
      5: ABRECHNE.Proc1_1B4B;
    end;
    if LongInt(PTimerState(Self)^.W1D8) >= Period * 6 then
    begin
      PTimerState(Self)^.W1D8 := 0;
      GFX.Proc6_00EB(GFX.PCur6(MAP.G65D6)^);
      { shortcut: explicit result buffer until the external date formatter exposes its native string ABI. }
      GFX.Proc6_0148(PTimerPointer(@Scratch.DateText)^, PTimerCell(MAP.G65D6)^);
      GFX.Proc6_228D(Seg(Scratch.DateText), Ofs(Scratch.DateText));
      BAUFEN.Proc3_367E;
    end;
    if LongInt(PTimerState(Self)^.W1D6) >= Period * 1 then
    begin
      PTimerState(Self)^.W1D6 := 0;
      ABRECHNE.Proc1_5307;
    end;
  end;
  Inc(FrameTick);
  FrameTick := FrameTick mod 30;
  SEG15.Proc15_0002(FrameTick);
  case Word(THauptschirm(MAP.P6532).AnimationsTimer.Tag) of
    0: ;
    1: Proc4_0CF7(-1, PTimerState(Self)^);
    2: Proc4_0CF7(-16, PTimerState(Self)^);
    3: Proc4_0CF7(16, PTimerState(Self)^);
    4: Proc4_0CF7(1, PTimerState(Self)^);
    5: Proc4_147F(-1, PTimerState(Self)^);
    6: Proc4_147F(-18, PTimerState(Self)^);
    7: Proc4_147F(18, PTimerState(Self)^);
    8: Proc4_147F(1, PTimerState(Self)^);
  end;
  if DataVal.Pair0086[1] = 1 then
  begin
    TControl(MAP.P6532).Left := LongInt(TControl(MAP.P6532).Left) + LongInt(Word(Random(7))) - 3;
    TControl(MAP.P6532).Top := LongInt(TControl(MAP.P6532).Top) + LongInt(Word(Random(7))) - 3;
    if PTimerState(Self)^.W1D6 = 1 then SOUND.Proc20_0D1C;
  end;
  if Byte(TControl(MAP.G6628).Visible) = 1 then HAUS.Proc9_1B3E;
  if DataVal.Data0000_004E[6] <> 0 then
  begin
    EREIGN.Proc18_5293;
    if DataVal.G0056 = 1 then
    begin
      EREIGN.Proc18_2373;
      ANIM.Proc17_385D;
      if ((Integer(MAP.W6056) <= 21) and (Integer(MAP.W6056) >= 8))
          or (MAP.W6056 = 6) or (MAP.W6056 = 7) then EREIGN.Proc18_124F;
      ANIM.Proc17_38C4;
      if ((Integer(MAP.W6056) <= 21) and (Integer(MAP.W6056) >= 8))
          or (MAP.W6056 = 6) or (MAP.W6056 = 7) then EREIGN.Proc18_155B;
      THauptschirm(MAP.P6532).Hauptbild.Repaint;
      if ((Integer(MAP.W6056) <= 21) and (Integer(MAP.W6056) >= 8))
          or (MAP.W6056 = 6) or (MAP.W6056 = 7) then EREIGN.Proc18_1836;
      EREIGN.Proc18_1919;
    end;
  end
  else THauptschirm(MAP.P6532).Hauptbild.Repaint;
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
  Saved := PInner2DAA(POuter2DAA(MAP.P6456)^.F184)^.F0C;
  PInner2DAA(POuter2DAA(MAP.P6456)^.F184)^.F0C := nil;
  Application.ProcessMessages;
  PInner2DAA(POuter2DAA(MAP.P6456)^.F184)^.F0C := Saved;
  DARSTELL.Proc10_2700;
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

{ ADDRESS: MAIN 0x00042e09 }
procedure THauptschirm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TDirectionKeys2E09 = array[0..3] of Byte;
  PDirectionKeys2E09 = ^TDirectionKeys2E09;
var Reserved: Word;

{$F-}
{ ADDRESS: MAIN 0x00042d31 }
procedure Proc4_2D31(A0: Byte);
begin
  DATEN.Proc2_254D(Byte(A0));
  { shortcut: compass has two Word formals; replace this pair when its Pointer declaration is restored. }
  KOMPASS.Proc7_3256(Seg(MAP.G6620^), Ofs(MAP.G6620^));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00042d4c }
procedure Proc4_2D4C(A0, A1: Integer);
type
  PState2D4C = ^TState4;
begin
  if Self.UnrecoveredState[$24F] = 0 then
  begin
    UEBERMAP.Proc23_1485(UEBERMAP.POver23(MAP.G723A)^);
    Proc4_07DC(A0, A1, PState2D4C(Self)^);
    UEBERMAP.Proc23_1349(UEBERMAP.POver23(MAP.G723A)^);
    TControl(PObj18C(MAP.G723A)^.F18C).Refresh;
    Proc4_05A7(@PState2D4C(Self)^);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00042daa }
procedure Proc4_2DAA(A0: Byte);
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
  Saved := PInner2DAA(POuter2DAA(MAP.P6456)^.F184)^.F0C;
  PInner2DAA(POuter2DAA(MAP.P6456)^.F184)^.F0C := nil;
  Application.ProcessMessages;
  PInner2DAA(POuter2DAA(MAP.P6456)^.F184)^.F0C := Saved;
  DATEN.Proc2_2C8B;
end;
{$F+}
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $51: if PRec6612(MAP.P6612)^.B180 = 0 then
        TForm(MAP.P6612).Show;
      $31, $44: Proc4_2DAA(0);
      $32, $13, $50: Proc4_2DAA(1);
      $33, $4F: Proc4_2DAA(2);
      $34, $4E: Proc4_2DAA(3);
      $35, $47: Proc4_2DAA(4);
      $36, $55, $BA: Proc4_2DAA(5);
      $37, $48: Proc4_2DAA(6);
      $38, $53: Proc4_2DAA(7);
      $39, $41: Proc4_2DAA(8);
      $30, $59: Proc4_2DAA(21);
      $DB, $49: Proc4_2DAA(22);
      $70: Proc4_2DAA(9);
      $71: Proc4_2DAA(10);
      $72: Proc4_2DAA(11);
      $73: Proc4_2DAA(12);
      $74: Proc4_2DAA(13);
      $75: Proc4_2DAA(14);
      $76: Proc4_2DAA(15);
      $77: Proc4_2DAA(16);
      $78: Proc4_2DAA(17);
      $79: Proc4_2DAA(18);
      $7A: Proc4_2DAA(19);
      $7B: Proc4_2DAA(20);
      $23, $61: Proc4_2D4C(-2, 2);
      $28, $62: Proc4_2D4C(0, 2);
      $22, $63: Proc4_2D4C(2, 2);
      $25, $64: Proc4_2D4C(-2, 0);
      $27, $66: Proc4_2D4C(2, 0);
      $24, $67: Proc4_2D4C(-2, -2);
      $26, $68: Proc4_2D4C(0, -2);
      $21, $69: Proc4_2D4C(2, -2);
      $2D, $60: Proc4_2D31(PDirectionKeys2E09(@DataVal.Pair007E[0])^[DataVal.Pred7c]);
      $2E, $6E: Proc4_2D31(PDirectionKeys2E09(@DataVal.Pair007E[4])^[DataVal.Pred7c]);
    end
  else if Shift = [ssCtrl] then
    case Key of
      $23, $61: Proc4_2D4C(-6, 6);
      $28, $62: Proc4_2D4C(0, 6);
      $22, $63: Proc4_2D4C(6, 6);
      $25, $64: Proc4_2D4C(-6, 0);
      $27, $66: Proc4_2D4C(6, 0);
      $24, $67: Proc4_2D4C(-6, -6);
      $26, $68: Proc4_2D4C(0, -6);
      $21, $69: Proc4_2D4C(6, -6);
    end
  else if Shift = [ssAlt] then
  begin
    if Key = $73 then
    begin
      Key := $FF;
      if PRec6612(MAP.P6612)^.B180 = 0 then
        TForm(MAP.P6612).Show;
    end;
  end
  else if Shift = [ssShift, ssAlt, ssCtrl] then
    case Key of
      $47: begin
        SEG15.Proc15_01E7($3B9A, $CA00, 1);
        DataVal.Pair006E[1] := 1;
      end;
      $4E: AnimationsTimer.Interval := Word(GFX.Proc6_0F19(10, LongInt(Word(AnimationsTimer.Interval - 10))));
      $4D: AnimationsTimer.Interval := Word(GFX.Proc6_0F53(200, LongInt(Word(AnimationsTimer.Interval + 10))));
    end;
end;

{ ADDRESS: MAIN 0x00043214 }
procedure THauptschirm.eckimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PEck3214 = ^TState4;
begin
  if Proc24_0797(X, Y, PEck3214(Self)^.Ptr19C, PEck3214(Self)^.Pad40C) <> 0 then
    TControl(PEck3214(Self)^.Ptr19C).Refresh;
end;

{ ADDRESS: MAIN 0x0004324c }
procedure THauptschirm.CloseBildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PCloseView324C(Self)^.Disp324C.Hit32C0(X, Y, PCloseView324C(Self)^.Stored324C) then
    TControl(PCloseView324C(Self)^.Stored324C).Refresh;
end;

{ ADDRESS: MAIN 0x00043286 }
procedure THauptschirm.CloseBildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PCloseView324C(Self)^.Disp324C.Release32C0(X, Y, PCloseView324C(Self)^.Stored324C) then
    TControl(PCloseView324C(Self)^.Stored324C).Refresh;
end;

{ ADDRESS: MAIN 0x000432c0 }
procedure THauptschirm.KleinbildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PView32C0(Self)^.Disp32C0.Hit32C0(X, Y, PView32C0(Self)^.StoredFarPtr32C0) then
    TControl(PView32C0(Self)^.StoredFarPtr32C0).Refresh;
end;

{ ADDRESS: MAIN 0x000432fa }
procedure THauptschirm.KleinbildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PView32C0(Self)^.Disp32C0.Release32C0(X, Y, PView32C0(Self)^.StoredFarPtr32C0) then
    TControl(PView32C0(Self)^.StoredFarPtr32C0).Refresh;
end;

procedure THauptschirm.GlobalInfo;
begin
end;
{ Synthetic CallersInit4 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
