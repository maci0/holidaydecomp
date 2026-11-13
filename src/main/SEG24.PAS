unit SEG24;
{ Reconstructed scaffold, holiday.exe code segment 24 (7430 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: no strings, logic-only unit, name unknown.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses ExtCtrls, Graphics;

type
  { The far-procedure directive above makes procedure variables far, so a table entry can
    hold a loader-assigned selector:offset pair and still be callable. Without it an entry
    is a near pointer and the far indirect call cannot be expressed at all (round 246). }
  TDispatchMethod = procedure(Second, First: Word; P: Pointer);
  { Wrapped in a record so `^TDispatch` is a NEAR pointer: the target loads it with
    `mov di, [es:di + 9]`, and a pointer to an array type compiles far (round 252). }
  { A Turbo Pascal `object` with virtual methods: the instance carries a NEAR VMT offset
    at its start, the VMT lives in the data segment, and a virtual call compiles to
    `mov di, [es:di + 9]` then `lcall [di + slot]` â exactly the target's pair (round 259). }
  TDispatch = object
    procedure Call(Second, First: Word; P: Pointer); virtual;
    procedure Slot2(Second, First: Word; P: Pointer); virtual;
    procedure Slot3(Second, First: Word; P: Pointer); virtual;
    procedure Slot4(Second, First: Word; P: Pointer); virtual;
    procedure Slot5(Second, First: Word; P: Pointer); virtual;
    procedure Slot6(Second, First: Word; P: Pointer); virtual;
  end;
  PDispatch = ^TDispatch;

  PRecord24 = ^TRecord24;
  TRecord24 = packed record
    Pad0: array[0..7] of Byte;
    Flag: Byte;
    Dispatch: TDispatch;   { an INLINE object: its first word at +0x09 is the VMT offset }
    Left: SmallInt;
    Top: SmallInt;
    Height: SmallInt;
    Width: SmallInt;
    Word0F: Word;
    Field15: SmallInt;
    Field17: Word;
    Field19: Word;
    Field1B: SmallInt;
    Field1D: SmallInt;
    Field1F: SmallInt;
    Pad21: array[0..$16] of Byte;   { 0x21 .. 0x37 }
    Field38: Word;                  { 0x38 }
    Pad3A: array[0..2] of Byte;     { 0x3a .. 0x3c }
    Field3D: Word;                  { 0x3d }
    Pad3F: Byte;                    { 0x3f }
    Pad40: array[0..$CE] of Byte;   { through +0x10E }
    Byte10F: Byte;                  { 0x10f }
  end;
  TRectState = object
    Left, Top, Height, Width: SmallInt;
    Enabled: Byte;
    constructor Init(E: Byte; W, H, T, L: SmallInt);
  end;

type
  { The record the flag setters write and RectContains reads: four SmallInt
    fields and a Byte, the nine-byte layout the constructor allocates. }
  PRectState = ^TRectState;
  PByteArray = ^TByteArray;
  TByteArray = array[0..32767] of Byte;
  TRect24 = packed record
    Left: Integer;
    Top: Integer;
    Height: Integer;
    Width: Integer;
    Valid: Boolean;
  end;
  PRect24 = ^TRect24;
  TRectState24 = packed record
    Left, Top, Height, Width: SmallInt;
    Valid: Byte;
  end;
  TRec409 = packed record
    Pad: array[0..$1A] of Byte;
    F1B: Integer;
    F1D: Integer;
  end;
  TCell21 = packed record
    F0, F1, F2, F3, F4, F5, F6: Byte;
  end;
  TCellArr21 = array[0..0] of TCell21;
  PCell21 = ^TCellArr21;
  TMap21 = packed record
    W0, W1, W2, W3, W4: Word;
    W5: Word;
    W6, W7, W8, W9: Word;
  end;
  TMapArr21 = array[0..0] of TMap21;
  PMap21 = ^TMapArr21;
  { Whole receiver view: VMT at +9; never instantiate this support type. }
  TNative24View = object
    Left, Top, Height, Width: Integer;
    Enabled: Byte;
    procedure Slot08; virtual;
    procedure Slot0C(C: Pointer); virtual;
    procedure Slot10(C: Pointer; var Back: TBitmap); virtual;
    procedure Slot14(C: Pointer); virtual;
    procedure Slot18(C: Pointer; var Back: TBitmap); virtual;
  end;
  PRectState24View = ^TRectState24;
  TToggle24View = object(TNative24View)
    Pad0B: array[0..$103] of Byte;
    State: Byte;
    procedure Slot1C; virtual;
  end;
  PToggle24View = ^TToggle24View;
  TButton24View = object(TNative24View)
    Pressed: Byte;
  end;
  TEdit24View = object(TNative24View)
    Pad0B: array[0..3] of Byte;
    Active: Byte;
  end;
  TSlider24View = object(TNative24View)
    Orientation: Byte;
    Images: array[0..5] of Pointer;
    Minimum, Maximum, Value, Step, Page: LongInt;
    State: Byte;
    PosY, PosX: Integer;
    Changed: Byte;
    procedure Slot1C; virtual;
    procedure Slot20; virtual;
    procedure Slot24; virtual;
  end;
  TList24View = object(TNative24View)
    BitmapRef: Pointer;
    Word0F, Word11, CellWidth, Capacity: Integer;
    Storage: Pointer;
    Selected, Count, First: Integer;
    procedure Slot1C; virtual;
  end;
  TText24View = object(TNative24View)
    Word0B, Word0D: Word;
    Active, Byte10: Byte;
    Text: string;
    Cursor, Capacity: Byte;
  end;
  PBitmap24Ref = ^TBitmap;
  { Owning types: no construction until all native VMT providers are migrated. }
  POwnedBitmap24 = ^TBitmap;
  TControl24 = object
   Left,Top,Height,Width:Integer;
   Enabled:Byte;
    procedure Slot08; virtual;
    procedure Slot0C(C:Pointer); virtual;
    procedure Slot10(C:Pointer;var Back:TBitmap); virtual;
    procedure Slot14(C:Pointer); virtual;
    procedure Slot18(C:Pointer;var Back:TBitmap); virtual;
    destructor Proc24_003E;
    constructor Proc24_0002(T,L,H,W:Integer;E:Byte);
  end;
  TLabel24 = object(TControl24)
   Text:string;
   Mode,Color:Word;
    constructor Proc24_02A2(S:string;M,C:Word;T,L,H,W:Integer);
  end;
  TPercent24 = object(TControl24)
   BitmapRef,OverlayRef:POwnedBitmap24;
   Percent:LongInt;
    procedure Slot14(C:Pointer); virtual;
    constructor Proc24_0181(B,O:POwnedBitmap24;T,L,H,W:Integer);
  end;
  TToggle24 = object(TLabel24)
   State:Byte;
   Normal,Selected:POwnedBitmap24;
    procedure Slot14(C:Pointer); virtual;
    procedure Slot1C; virtual;
    constructor Proc24_0559(N,P:POwnedBitmap24;S:string;M,C:Word;T,L,H,W:Integer);
  end;
  TExtendedToggle24 = object(TToggle24)
   Word118:Word;
    constructor Proc24_072C(N,P:POwnedBitmap24;S:string;M,C,A:Word;T,L,H,W:Integer);
  end;
  TText24 = object(TControl24)
   Word0B,Word0D:Word;
   Active,Byte10:Byte;
   Text:string;
   Cursor,Capacity:Byte;
    procedure Slot14(C:Pointer); virtual;
    constructor Proc24_1930(Cap:Byte;S:string;A,B:Word;T,L,H,W:Integer);
  end;
  TButton24 = object(TControl24)
   Pressed:Byte;
   Normal,Selected:POwnedBitmap24;
   Text:string;
   Word114:Word;
    procedure Slot14(C:Pointer); virtual;
    function Slot1C(Y,X:Word;C:Pointer):Boolean; virtual;
    function Slot20(Y,X:Word;C:Pointer):Boolean; virtual;
    constructor Proc24_083B(N,P:POwnedBitmap24;S:string;A:Word;T,L,H,W:Integer);
  end;
  TSlider24 = object(TControl24)
   Orientation:Byte;
   Images:array[0..5]of POwnedBitmap24;
   Minimum,Maximum,Value,Step,Page:LongInt;
   State:Byte;
   PosY,PosX:Integer;
   ChangedFlag:Byte;
    procedure Slot14(C:Pointer); virtual;
    procedure Slot1C; virtual;
    procedure Slot20; virtual;
    procedure Slot24; virtual;
    constructor Proc24_09EB(I0,I1,I2,I3,I4,I5:POwnedBitmap24;T,L,H,W:Integer);
  end;
  TList24 = object(TControl24)
   BitmapRef:POwnedBitmap24;
   Word0F,Word11,CellWidth,Capacity:Integer;
   Storage:Pointer;
   Selected,Count,First:Integer;
    procedure Slot14(C:Pointer); virtual;
    procedure Slot1C; virtual;
    function Slot20(A0,A1:Word;A2:Byte;A3,A4:Word):Boolean; virtual;
    destructor Proc24_039D;
    constructor Proc24_0316(B:POwnedBitmap24;A,B1,C,T,L,H,W:Integer);
  end;
  TControl24StaticBridge = object(TControl24)
    procedure CallBaseSlot08;
    procedure CallBaseSlot0C(C:Pointer);
    procedure CallBaseSlot10(C:Pointer;var Back:TBitmap);
    procedure CallBaseSlot14(C:Pointer);
    procedure CallBaseSlot18(C:Pointer;var Back:TBitmap);
  end;
  PTControl24StaticBridge = ^TControl24StaticBridge;
  TPercent24StaticBridge = object(TPercent24)
    procedure CallBaseSlot14(C:Pointer);
  end;
  PTPercent24StaticBridge = ^TPercent24StaticBridge;
  TToggle24StaticBridge = object(TToggle24)
    procedure CallBaseSlot14(C:Pointer);
    procedure CallBaseSlot1C;
  end;
  PTToggle24StaticBridge = ^TToggle24StaticBridge;
  TText24StaticBridge = object(TText24)
    procedure CallBaseSlot14(C:Pointer);
  end;
  PTText24StaticBridge = ^TText24StaticBridge;
  TButton24StaticBridge = object(TButton24)
    procedure CallBaseSlot14(C:Pointer);
    function CallBaseSlot1C(Y,X:Word;C:Pointer):Boolean;
    function CallBaseSlot20(Y,X:Word;C:Pointer):Boolean;
  end;
  PTButton24StaticBridge = ^TButton24StaticBridge;
  TSlider24StaticBridge = object(TSlider24)
    procedure CallBaseSlot1C;
    procedure CallBaseSlot20;
    procedure CallBaseSlot24;
  end;
  PTSlider24StaticBridge = ^TSlider24StaticBridge;
  TList24StaticBridge = object(TList24)
    procedure CallBaseSlot14(C:Pointer);
    procedure CallBaseSlot1C;
    function CallBaseSlot20(A0,A1:Word;A2:Byte;A3,A4:Word):Boolean;
  end;
  PTList24StaticBridge = ^TList24StaticBridge;
  T74CA = class
    function M6F58: Byte;
  end;
function HasRoom(R: PRecord24): Boolean;
function HitTest(R: PRecord24; Y, X: Word): Boolean;
function Past1(R: PRecord24): Boolean;
function Proc24_006B(Y, X: SmallInt; var R: TRectState24): Boolean;
function Proc24_0409(var R: TRec409): Boolean;
function RectContains(Y, X: SmallInt; var R: TRectState): Boolean;
function SpanAtLeast(R: PRecord24): Boolean;
procedure Empty0;
procedure Empty2(a: LongInt);
procedure Empty4(a: LongInt; b: LongInt);
procedure EmptySevenA;
procedure EmptySevenB;
procedure EmptySevenC;
procedure EmptySevenD;
procedure EmptySevenE;
procedure EmptySevenF;
procedure EmptySevenG;
procedure Flag0(P: PByteArray);
procedure Flag1(P: PByteArray);
procedure ForwardToTarget(Second, First: Word; var P: TRecord24);
procedure ForwardedTarget(Second, First: Word; var P: TRecord24);
procedure GuardedCall(Second, First: Word; var P: TRecord24);
procedure GuardedCallEx(Second, First: Word; var P: TRecord24);
procedure MakeNine(A, B, C: Word);
procedure Proc24_004D(var R: TRectState24);
procedure Proc24_005C(var R: TRectState24);
procedure Proc24_0116(C: Pointer; var R);
function Proc24_03CC(A0: Pointer): Boolean;
function Proc24_03E7(A0: Pointer): Boolean;
function Proc24_0431(A0, A1: Word; A2: Byte; A3, A4: Word; var A5: TRectState24): Boolean;
procedure Proc24_04ED(A0: Pointer; var A1);
procedure Proc24_0552(A0, A1: Word);
procedure Proc24_05D6(A0: Pointer; var A1);
function Proc24_0666(A0, A1: Word; A2, A3: Pointer): Boolean;
procedure Proc24_06C7(C: Pointer; var A1);
procedure Proc24_06FE(A0: LongInt; A1: Pointer);
procedure Proc24_0725(A0, A1: Word);
function Proc24_0797(A0, A1: Word; A2: Pointer; var A3): Byte;
procedure Proc24_07FA(C: Pointer; var A1);
procedure Proc24_08CB(A0: Pointer; var A1);
function Proc24_0958(Y, X: Word; C: Pointer; var A1): Boolean;
function Proc24_0998(Y, X: Word; C: Pointer; var A1): Boolean;
procedure Proc24_0E21(A0: Byte; var A1);
procedure Proc24_0F10(A0: Byte; var A1);
function Proc24_0FE3(Y, X: Integer; C: Pointer; var A1): Boolean;
function Proc24_13B0(Y, X: Integer; C: Pointer; var A1): Boolean;
function Proc24_15F7(Y, X: Integer; C: Pointer; var A1): Boolean;
procedure Proc24_191B(A0, A1: Word);
procedure Proc24_1922(A0, A1: Word);
procedure Proc24_1929(A0, A1: Word);
procedure Proc24_19C0(C: Pointer; var R);
function Proc24_19D7(A0: Word; A1: Byte; C: Pointer; var A4; var A5): Boolean;
function Proc24_1C1B(A0, A1: Word; A2: Pointer; var A3; var A4): Boolean;
procedure Proc24_1CC1(A0: ShortInt; var A1);
procedure ResetAndCall(Second, First: Word; var P: TRecord24);
procedure SetFlagOne(var P: TRecord24);
procedure SetFlagZero(var P: TRecord24);
var
  Pad73AE: array[0..283] of Byte;
  G74CA: T74CA;
  P74CA: Pointer absolute G74CA;

implementation

uses WinProcs;

{ ADDRESS: MAIN 0x00180316 }
constructor TList24.Proc24_0316(B:POwnedBitmap24;A,B1,C,T,L,H,W:Integer);
begin
 inherited Proc24_0002(T,L,H,W,0);
 GetMem(Storage,$6400);
 Word0F:=A;Word11:=B1;CellWidth:=C;BitmapRef:=B;
 Selected:=0;Count:=0;Capacity:=Width div CellWidth;First:=1;
end;

{ ADDRESS: MAIN 0x0018039d }
destructor TList24.Proc24_039D;
begin
 inherited Proc24_003E;
 FreeMem(Storage,$6400);
end;

function TList24StaticBridge.CallBaseSlot20(A0,A1:Word;A2:Byte;A3,A4:Word):Boolean;
begin
  CallBaseSlot20 := inherited Slot20(A0,A1,A2,A3,A4);
end;

{ ADDRESS: MAIN 0x00180431 }
function TList24.Slot20(A0,A1:Word;A2:Byte;A3,A4:Word):Boolean;
var R: TList24 absolute Self;
    N: Integer;
    Rect: TRectState24 absolute Self;
    C: Pointer absolute A4;
begin
  Slot20 := False;
  if Proc24_006B(A0, A1, Rect) then
    if A2 = $48 then
    begin
      N := (Integer(A1) - R.Left) div R.CellWidth + R.First;
      if N = R.Selected then begin R.Slot1C; R.Slot08 end;
    end
    else if A2 = $08 then
    begin
      N := (Integer(A1) - R.Left) div R.CellWidth + R.First;
      if N > R.Count then N := 0;
      if N <> R.Selected then
      begin
        Slot20 := True;
        R.Selected := N;
        R.Slot14(C);
        R.Slot1C;
      end;
    end;
end;

procedure TList24StaticBridge.CallBaseSlot1C;
begin
  inherited Slot1C;
end;

{ ADDRESS: MAIN 0x00180552 }
procedure TList24.Slot1C;
begin end;

procedure TList24StaticBridge.CallBaseSlot14(C:Pointer);
begin
  inherited Slot14(C);
end;

{ ADDRESS: MAIN 0x001804ed }
procedure TList24.Slot14(C:Pointer);
var Dest,Src:Word;
begin
 Dest:=TImage(C).Canvas.Handle;Src:=BitmapRef^.Canvas.Handle;
 WinProcs.BitBlt(Dest,Top,Left,Height,Width,Src,0,0,$00CC0020);
end;

{ ADDRESS: MAIN 0x001809eb }
constructor TSlider24.Proc24_09EB(I0,I1,I2,I3,I4,I5:POwnedBitmap24;T,L,H,W:Integer);
begin
 inherited Proc24_0002(T,L,H,W,0);
 Orientation:=Byte(H>=W);
 Images[0]:=I0;Images[1]:=I1;Images[2]:=I2;
 Images[3]:=I3;Images[4]:=I4;Images[5]:=I5;
 Left:=L;Top:=T;Height:=H;Width:=W;
 Minimum:=0;Maximum:=100;Value:=1;Step:=1;Page:=10;
 State:=5;PosY:=0;PosX:=0;
end;

procedure TSlider24StaticBridge.CallBaseSlot24;
begin
  inherited Slot24;
end;

{ ADDRESS: MAIN 0x00181929 }
procedure TSlider24.Slot24;
begin end;

procedure TSlider24StaticBridge.CallBaseSlot20;
begin
  inherited Slot20;
end;

{ ADDRESS: MAIN 0x00181922 }
procedure TSlider24.Slot20;
begin end;

procedure TSlider24StaticBridge.CallBaseSlot1C;
begin
  inherited Slot1C;
end;

{ ADDRESS: MAIN 0x0018191b }
procedure TSlider24.Slot1C;
begin end;

{ ADDRESS: MAIN 0x00180aec }
procedure TSlider24.Slot14(C:Pointer);
var Dest, Src: Word;
    R: TSlider24 absolute Self;
begin
  Dest := TImage(C).Canvas.Handle;
  Src := POwnedBitmap24(R.Images[5])^.Canvas.Handle;
  if R.Orientation <> 0 then
    WinProcs.BitBlt(Dest,R.Top+R.Width,R.Left,R.Height-2*R.Width,R.Width,Src,0,0,$00CC0020)
  else
    WinProcs.BitBlt(Dest,R.Top,R.Left+R.Height,R.Height,R.Width-2*R.Height,Src,0,0,$00CC0020);
  if R.State = 0 then Src := POwnedBitmap24(R.Images[2])^.Canvas.Handle
  else Src := POwnedBitmap24(R.Images[0])^.Canvas.Handle;
  if R.Orientation <> 0 then
    WinProcs.BitBlt(Dest,R.Top,R.Left,R.Width,R.Width,Src,0,0,$00CC0020)
  else
    WinProcs.BitBlt(Dest,R.Top,R.Left,R.Height,R.Height,Src,0,0,$00CC0020);
  if R.State = 4 then Src := POwnedBitmap24(R.Images[3])^.Canvas.Handle
  else Src := POwnedBitmap24(R.Images[1])^.Canvas.Handle;
  if R.Orientation <> 0 then
    WinProcs.BitBlt(Dest,R.Top+R.Height-R.Width,R.Left,R.Width,R.Width,Src,0,0,$00CC0020)
  else
    WinProcs.BitBlt(Dest,R.Top,R.Left+R.Width-R.Height,R.Height,R.Height,Src,0,0,$00CC0020);
  if R.Maximum - R.Minimum <> 0 then
  begin
    Src := POwnedBitmap24(R.Images[4])^.Canvas.Handle;
    if R.Orientation <> 0 then
      WinProcs.BitBlt(Dest, LongInt(R.Top+R.Width)+LongInt(R.Height-3*R.Width)*(R.Value-R.Minimum) div
        (R.Maximum-R.Minimum), R.Left, R.Width, R.Width, Src, 0, 0, $00CC0020)
    else
      WinProcs.BitBlt(Dest, R.Top, LongInt(R.Left+R.Height)+LongInt(R.Width-3*R.Height)*(R.Value-R.Minimum) div
        (R.Maximum-R.Minimum), R.Height, R.Height, Src, 0, 0, $00CC0020);
  end;
end;

{ ADDRESS: MAIN 0x0018083b }
constructor TButton24.Proc24_083B(N,P:POwnedBitmap24;S:string;A:Word;T,L,H,W:Integer);
begin
 inherited Proc24_0002(T,L,H,W,0);
 Normal:=N;Selected:=P;Pressed:=0;Text:=S;Word114:=A;
end;

function TButton24StaticBridge.CallBaseSlot20(Y,X:Word;C:Pointer):Boolean;
begin
  CallBaseSlot20 := inherited Slot20(Y,X,C);
end;

{ ADDRESS: MAIN 0x00180998 }
function TButton24.Slot20(Y,X:Word;C:Pointer):Boolean;
var R: TButton24 absolute Self;
    Rect: TRectState24 absolute Self;
begin
  if R.Pressed <> 0 then
  begin
    R.Pressed := 0;
    R.Slot14(C);
    if Proc24_006B(Y, X, Rect) then R.Slot08;
    Slot20 := True;
  end
  else Slot20 := False;
end;

function TButton24StaticBridge.CallBaseSlot1C(Y,X:Word;C:Pointer):Boolean;
begin
  CallBaseSlot1C := inherited Slot1C(Y,X,C);
end;

{ ADDRESS: MAIN 0x00180958 }
function TButton24.Slot1C(Y,X:Word;C:Pointer):Boolean;
var R: TButton24 absolute Self;
    Rect: TRectState24 absolute Self;
begin
  if Proc24_006B(Y, X, Rect) then
  begin
    R.Pressed := 1;
    R.Slot14(C);
    Slot1C := True;
  end
  else Slot1C := False;
end;

procedure TButton24StaticBridge.CallBaseSlot14(C:Pointer);
begin
  inherited Slot14(C);
end;

{ ADDRESS: MAIN 0x001808cb }
procedure TButton24.Slot14(C:Pointer);
type
  POwnedBitmap24 = ^TBitmap;
  TBlitState = packed record
    Left, Top, Height, Width: SmallInt;
    Flag: Byte;
    Table: Word;
    FlagB: Byte;
    Normal, Pressed: POwnedBitmap24;
  end;
var Dest, Src: Word;
  R: TBlitState absolute Self;
begin
  Dest := TImage(C).Canvas.Handle;
  if R.FlagB <> 0 then
    Src := R.Pressed^.Canvas.Handle
  else
    Src := R.Normal^.Canvas.Handle;
  WinProcs.BitBlt(Dest, R.Top, R.Left, R.Height, R.Width,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00181930 }
constructor TText24.Proc24_1930(Cap:Byte;S:string;A,B:Word;T,L,H,W:Integer);
begin
 inherited Proc24_0002(T,L,H,W,0);
 Word0D:=B;Active:=0;Word0B:=A;Byte10:=0;Text:=S;
 Capacity:=Cap;Cursor:=Length(Text);
end;

procedure TText24StaticBridge.CallBaseSlot14(C:Pointer);
begin
  inherited Slot14(C);
end;

{ ADDRESS: MAIN 0x001819c0 }
procedure TText24.Slot14(C:Pointer);
begin inherited Slot14(C) end;

{ ADDRESS: MAIN 0x0018072c }
constructor TExtendedToggle24.Proc24_072C(N,P:POwnedBitmap24;S:string;M,C,A:Word;T,L,H,W:Integer);
begin
 inherited Proc24_0559(N,P,S,M,C,T,L,H,W);
 Word118:=A;
end;

{ ADDRESS: MAIN 0x00180559 }
constructor TToggle24.Proc24_0559(N,P:POwnedBitmap24;S:string;M,C:Word;T,L,H,W:Integer);
begin
 inherited Proc24_02A2(S,M,C,T,L,H,W);
 Normal:=N;Selected:=P;State:=0;
end;

procedure TToggle24StaticBridge.CallBaseSlot1C;
begin
  inherited Slot1C;
end;

{ ADDRESS: MAIN 0x00180725 }
procedure TToggle24.Slot1C;
begin end;

procedure TToggle24StaticBridge.CallBaseSlot14(C:Pointer);
begin
  inherited Slot14(C);
end;

{ ADDRESS: MAIN 0x001805d6 }
procedure TToggle24.Slot14(C:Pointer);
type
  POwnedBitmap24 = ^TBitmap;
  TBlitState = packed record
    Left, Top, Height, Width: SmallInt;
    Flag: Byte;
    Table: Word;
    Pad: array[0..$103] of Byte;
    Flag10F: Byte;
    Normal, Pressed: POwnedBitmap24;
  end;
var Dest, Src: Word;
  R: TBlitState absolute Self;
begin
  Dest := TImage(C).Canvas.Handle;
  if R.Flag10F <> 0 then
    Src := R.Pressed^.Canvas.Handle
  else
    Src := R.Normal^.Canvas.Handle;
  WinProcs.BitBlt(Dest, R.Top, R.Left, R.Width, R.Width,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: MAIN 0x00180181 }
constructor TPercent24.Proc24_0181(B,O:POwnedBitmap24;T,L,H,W:Integer);
begin
 inherited Proc24_0002(T,L,H,W,0);
 BitmapRef:=B;OverlayRef:=O;Percent:=0;
end;

procedure TPercent24StaticBridge.CallBaseSlot14(C:Pointer);
begin
  inherited Slot14(C);
end;

{ ADDRESS: MAIN 0x001801dc }
procedure TPercent24.Slot14(C:Pointer);
var Dest,Src:Word;
begin
 Dest:=TImage(C).Canvas.Handle;Src:=BitmapRef^.Canvas.Handle;
 WinProcs.BitBlt(Dest,Top,Left,Height,Width,Src,0,0,$00CC0020);
 Src:=OverlayRef^.Canvas.Handle;
 WinProcs.BitBlt(Dest,Top,Left,LongInt(Height)*Percent div 100,Width,Src,0,0,$00CC0020);
end;

{ ADDRESS: MAIN 0x001802a2 }
constructor TLabel24.Proc24_02A2(S:string;M,C:Word;T,L,H,W:Integer);
begin
 inherited Proc24_0002(T,L,H,W,0);
 Text:=S;Mode:=M;Color:=C;
end;

{ ADDRESS: MAIN 0x00180002 }
constructor TControl24.Proc24_0002(T,L,H,W:Integer;E:Byte);
begin Left:=L;Top:=T;Height:=H;Width:=W;Enabled:=E end;

{ ADDRESS: MAIN 0x0018003e }
destructor TControl24.Proc24_003E;
begin end;

procedure TControl24StaticBridge.CallBaseSlot18(C:Pointer;var Back:TBitmap);
begin
  inherited Slot18(C,Back);
end;

{ ADDRESS: MAIN 0x0018011d }
procedure TControl24.Slot18(C:Pointer;var Back:TBitmap);
var Dest,Src:Word;
begin
 Dest:=TImage(C).Canvas.Handle;Src:=Back.Canvas.Handle;
 WinProcs.BitBlt(Dest,Top,Left,Height,Width,Src,Top,Left,$00CC0020);
end;

procedure TControl24StaticBridge.CallBaseSlot14(C:Pointer);
begin
  inherited Slot14(C);
end;

{ ADDRESS: MAIN 0x00180116 }
procedure TControl24.Slot14(C:Pointer);
begin end;

procedure TControl24StaticBridge.CallBaseSlot10(C:Pointer;var Back:TBitmap);
begin
  inherited Slot10(C,Back);
end;

{ ADDRESS: MAIN 0x001800e4 }
procedure TControl24.Slot10(C:Pointer;var Back:TBitmap);
var R:TRectState24 absolute Self;
begin if Enabled<>0 then Slot18(C,Back);Proc24_005C(R) end;

procedure TControl24StaticBridge.CallBaseSlot0C(C:Pointer);
begin
  inherited Slot0C(C);
end;

{ ADDRESS: MAIN 0x001800ba }
procedure TControl24.Slot0C(C:Pointer);
var R:TRectState24 absolute Self;
begin if Enabled=0 then Slot14(C);Proc24_004D(R) end;

procedure TControl24StaticBridge.CallBaseSlot08;
begin
  inherited Slot08;
end;

{ ADDRESS: MAIN 0x001800b3 }
procedure TControl24.Slot08;
begin end;

procedure TToggle24View.Slot1C;
var Receiver: TToggle24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot1C;
end;

procedure TSlider24View.Slot1C;
var Receiver: TSlider24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot1C;
end;

procedure TSlider24View.Slot20;
var Receiver: TSlider24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot20;
end;

procedure TSlider24View.Slot24;
var Receiver: TSlider24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot24;
end;

procedure TList24View.Slot1C;
var Receiver: TList24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot1C;
end;

procedure TNative24View.Slot08;
var Receiver: TControl24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot08;
end;

procedure TNative24View.Slot0C(C: Pointer);
var Receiver: TControl24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot0C(C);
end;

procedure TNative24View.Slot10(C: Pointer; var Back: TBitmap);
var Receiver: TControl24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot10(C,Back);
end;

procedure TNative24View.Slot14(C: Pointer);
var Receiver: TPercent24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot14(C);
end;

procedure TNative24View.Slot18(C: Pointer; var Back: TBitmap);
var Receiver: TControl24StaticBridge absolute Self;
begin
  Receiver.CallBaseSlot18(C,Back);
end;

function T74CA.M6F58: Byte;
begin
  Result := 0;
end;

constructor TRectState.Init(E: Byte; W, H, T, L: SmallInt);
begin
  Left := L;
  Top := T;
  Height := H;
  Width := W;
  Enabled := E;
end;

function HasRoom(R: PRecord24): Boolean;
begin
  HasRoom := (R^.Field1B > 0) and (R^.Field1B <= R^.Field1D);
end;

function HitTest(R: PRecord24; Y, X: Word): Boolean;
begin
  HitTest := (R^.Flag <> 0) and (Y >= R^.Top) and (X >= R^.Left)
    and (R^.Top + R^.Height >= Y) and (R^.Left + R^.Width >= X);
end;

function Past1(R: PRecord24): Boolean;
begin
  Past1 := R^.Field1F > 1;
end;

{ ADDRESS: MAIN 0x0018006b }
function Proc24_006B(Y, X: SmallInt; var R: TRectState24): Boolean;
begin
  Proc24_006B := (R.Valid <> 0) and (Y >= R.Top) and (X >= R.Left) and
                  (R.Top + R.Height >= Y) and (R.Left + R.Width >= X);
end;

{ ADDRESS: MAIN 0x00180409 }
function Proc24_0409(var R: TRec409): Boolean;
begin
  Proc24_0409 := (R.F1B > 0) and (R.F1B <= R.F1D);
end;

function RectContains(Y, X: SmallInt; var R: TRectState): Boolean;
begin
  RectContains := (R.Enabled <> 0) and (Y >= R.Top) and (X >= R.Left) and
                  (R.Top + R.Height >= Y) and (R.Left + R.Width >= X);
end;

function SpanAtLeast(R: PRecord24): Boolean;
begin
  SpanAtLeast := (R^.Field1D - R^.Field15) >= R^.Field1F;
end;

procedure Empty0; begin end;

procedure Empty2(a: LongInt); begin end;

procedure Empty4(a: LongInt; b: LongInt); begin end;

procedure EmptySevenA;
begin
end;

procedure EmptySevenB;
begin
end;

procedure EmptySevenC;
begin
end;

procedure EmptySevenD;
begin
end;

procedure EmptySevenE;
begin
end;

procedure EmptySevenF;
begin
end;

procedure EmptySevenG;
begin
end;

procedure Flag0(P: PByteArray);
begin
  P^[8] := 0;
end;

procedure Flag1(P: PByteArray);
begin
  P^[8] := 1;
end;

procedure ForwardToTarget(Second, First: Word; var P: TRecord24);
begin
  ForwardedTarget(Second, First, P);
end;

procedure ForwardedTarget(Second, First: Word; var P: TRecord24);
begin
end;

procedure GuardedCall(Second, First: Word; var P: TRecord24);
var M: TDispatchMethod;
begin
  if P.Flag = 0 then
  begin
    P.Dispatch.Call(Second, First, @P);
    M(Second, First, @P);
  end;
end;

procedure GuardedCallEx(Second, First: Word; var P: TRecord24);
begin
  if P.Flag = 0 then
    P.Dispatch.Slot6(Second, First, @P);
end;

procedure MakeNine(A, B, C: Word);
var P: PRecord24;
begin
  New(P);
end;

{ ADDRESS: MAIN 0x0018004d }
procedure Proc24_004D(var R: TRectState24);
begin
  R.Valid := 1;
end;

{ ADDRESS: MAIN 0x0018005c }
procedure Proc24_005C(var R: TRectState24);
begin
  R.Valid := 0;
end;

procedure Proc24_0116(C: Pointer; var R);
var Receiver: TControl24StaticBridge absolute R;
begin
  Receiver.CallBaseSlot14(C);
end;

{ ADDRESS: MAIN 0x001803cc }
function Proc24_03CC(A0: Pointer): Boolean;
begin
  Proc24_03CC := PRecord24(A0)^.Field1F > 1;
end;

{ ADDRESS: MAIN 0x001803e7 }
function Proc24_03E7(A0: Pointer): Boolean;
begin
  with PRecord24(A0)^ do
    Proc24_03E7 := (Field1D - Field15) >= Field1F;
end;

function Proc24_0431(A0, A1: Word; A2: Byte; A3, A4: Word; var A5: TRectState24): Boolean;
var Receiver: TList24StaticBridge absolute A5;
begin
  Proc24_0431 := Receiver.CallBaseSlot20(A0,A1,A2,A3,A4);
end;

procedure Proc24_04ED(A0: Pointer; var A1);
var Receiver: TList24StaticBridge absolute A1;
begin
  Receiver.CallBaseSlot14(A0);
end;

procedure Proc24_0552(A0, A1: Word);
begin
  PTList24StaticBridge(Ptr(A0,A1))^.CallBaseSlot1C;
end;

procedure Proc24_05D6(A0: Pointer; var A1);
var Receiver: TToggle24StaticBridge absolute A1;
begin
  Receiver.CallBaseSlot14(A0);
end;

{ ADDRESS: MAIN 0x00180666 }
function Proc24_0666(A0, A1: Word; A2, A3: Pointer): Boolean;
begin
  if Proc24_006B(A0, A1, PRectState24View(A3)^) and (PToggle24View(A3)^.State = 0) then
  begin
    PToggle24View(A3)^.State := 1;
    PToggle24View(A3)^.Slot1C;
    PToggle24View(A3)^.Slot08;
    PToggle24View(A3)^.Slot14(A2);
    Proc24_0666 := True;
  end
  else Proc24_0666 := False;
end;

{ ADDRESS: MAIN 0x001806c7 }
procedure Proc24_06C7(C: Pointer; var A1);
var R: TToggle24View absolute A1;
begin
  R.State := 1;
  R.Slot1C;
  R.Slot08;
  R.Slot14(C);
end;

{ ADDRESS: MAIN 0x001806fe }
procedure Proc24_06FE(A0: LongInt; A1: Pointer);
begin
  with PToggle24View(A1)^ do
    if State <> 0 then
    begin
      State := 0;
      Slot14(Pointer(A0));
    end;
end;

procedure Proc24_0725(A0, A1: Word);
begin
  PTToggle24StaticBridge(Ptr(A0,A1))^.CallBaseSlot1C;
end;

{ ADDRESS: MAIN 0x00180797 }
function Proc24_0797(A0, A1: Word; A2: Pointer; var A3): Byte;
var R: TToggle24View absolute A3;
    Rect: TRectState24 absolute A3;
begin
  if Proc24_006B(A0, A1, Rect) then
  begin
    R.State := Byte(R.State = 0);
    R.Slot1C;
    R.Slot08;
    R.Slot14(A2);
    Proc24_0797 := 1;
  end
  else Proc24_0797 := 0;
end;

{ ADDRESS: MAIN 0x001807fa }
procedure Proc24_07FA(C: Pointer; var A1);
var R: TToggle24View absolute A1;
begin
  R.State := Byte(R.State = 0);
  R.Slot1C;
  R.Slot08;
  R.Slot14(C);
end;

procedure Proc24_08CB(A0: Pointer; var A1);
var Receiver: TButton24StaticBridge absolute A1;
begin
  Receiver.CallBaseSlot14(A0);
end;

function Proc24_0958(Y, X: Word; C: Pointer; var A1): Boolean;
var Receiver: TButton24StaticBridge absolute A1;
begin
  Proc24_0958 := Receiver.CallBaseSlot1C(Y,X,C);
end;

function Proc24_0998(Y, X: Word; C: Pointer; var A1): Boolean;
var Receiver: TButton24StaticBridge absolute A1;
begin
  Proc24_0998 := Receiver.CallBaseSlot20(Y,X,C);
end;

{ ADDRESS: MAIN 0x00180e21 }
procedure Proc24_0E21(A0: Byte; var A1);
var R: TSlider24View absolute A1;
begin
  R.State := A0;
  case R.State of
    0,4: begin R.Changed := 1; R.Slot1C end;
    1: begin
      R.Value := R.Value - R.Page;
      if R.Value < R.Minimum then R.Value := R.Minimum;
      R.State := 5;
      R.Changed := 1;
      R.Slot24;
    end;
    3: begin
      R.Value := R.Value + R.Page;
      if R.Value > R.Maximum then R.Value := R.Maximum;
      R.State := 5;
      R.Changed := 1;
      R.Slot24;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00180f10 }
procedure Proc24_0F10(A0: Byte; var A1);
var R: TSlider24View absolute A1;
begin
  if R.State = A0 then
    case R.State of
      0: begin
        R.Value := R.Value - R.Step;
        if R.Value < R.Minimum then R.Value := R.Minimum;
        R.Changed := 1;
        R.Slot20;
      end;
      4: begin
        R.Value := R.Value + R.Step;
        if R.Value > R.Maximum then R.Value := R.Maximum;
        R.Changed := 1;
        R.Slot20;
      end;
    end;
  R.State := 5;
end;

{ ADDRESS: MAIN 0x00180fe3 }
function Proc24_0FE3(Y, X: Integer; C: Pointer; var A1): Boolean;
var R: TSlider24View absolute A1;
    Rect: TRectState24 absolute A1;
begin
  R.Changed := 0;
  if Proc24_006B(Y,X,Rect) and (R.Maximum-R.Minimum <> 0) then
  begin
    R.PosY := Y-R.Top;
    R.PosX := X-R.Left;
    if R.Orientation <> 0 then
    begin
      if R.PosY <= R.Width then Proc24_0E21(0,A1)
      else if R.PosY <= R.Width+LongInt(R.Height-3*R.Width)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0E21(1, A1)
      else if R.PosY <= 2*R.Width+LongInt(R.Height-3*R.Width)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0E21(2, A1)
      else if R.PosY <= R.Height-R.Width then Proc24_0E21(3,A1)
      else Proc24_0E21(4,A1);
      R.PosY := R.PosY-(R.Width+LongInt(R.Height-3*R.Width)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum));
    end
    else
    begin
      if R.PosX <= R.Height then Proc24_0E21(0,A1)
      else if R.PosX <= R.Height+LongInt(R.Width-3*R.Height)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0E21(1, A1)
      else if R.PosX <= 2*R.Height+LongInt(R.Width-3*R.Height)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0E21(2, A1)
      else if R.PosX <= R.Width-R.Height then Proc24_0E21(3,A1)
      else Proc24_0E21(4,A1);
      R.PosX := R.PosX-(R.Height+LongInt(R.Width-3*R.Height)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum));
    end;
  end;
  if R.Changed <> 0 then
  begin
    R.Slot14(C);
    R.Slot08;
  end;
  Proc24_0FE3 := Boolean(R.Changed);
end;

{ ADDRESS: MAIN 0x001813b0 }
function Proc24_13B0(Y, X: Integer; C: Pointer; var A1): Boolean;
var R: TSlider24View absolute A1;
    Rect: TRectState24 absolute A1;
    I, J: Integer;
    Old: LongInt;
begin
  R.Changed := 0;
  if (R.State = 2) and Proc24_006B(Y,X,Rect) and (R.Maximum-R.Minimum <> 0) then
  begin
    Old := R.Value;
    if R.Orientation <> 0 then
    begin
      Y := Y-R.Top;
      I := Y-R.PosY-R.Width;
      if I < 0 then I := 0
      else if I > R.Height-3*R.Width then I := R.Height-3*R.Width;
      R.Value := (LongInt(I)*(R.Maximum-R.Minimum)+(R.Height-3*R.Width) div 2) div (R.Height-3*R.Width)+R.Minimum;
    end
    else
    begin
      X := X-R.Left;
      J := X-R.PosX-R.Height;
      if J < 0 then J := 0
      else if J > R.Width-3*R.Height then J := R.Width-3*R.Height;
      R.Value := (LongInt(J)*(R.Maximum-R.Minimum)+(R.Width-3*R.Height) div 2) div (R.Width-3*R.Height)+R.Minimum;
    end;
    R.Changed := Byte(Old <> R.Value);
  end;
  if R.Changed <> 0 then
  begin
    R.Slot14(C);
    R.Slot08;
  end;
  Proc24_13B0 := Boolean(R.Changed);
end;

{ ADDRESS: MAIN 0x001815f7 }
function Proc24_15F7(Y, X: Integer; C: Pointer; var A1): Boolean;
var R: TSlider24View absolute A1;
    Rect: TRectState24 absolute A1;
begin
  R.Changed := 0;
  if Proc24_006B(Y,X,Rect) and (R.Maximum-R.Minimum <> 0) then
  begin
    R.PosY := Y-R.Top;
    R.PosX := X-R.Left;
    if R.Orientation <> 0 then
    begin
      if R.PosY <= R.Width then Proc24_0F10(0,A1)
      else if R.PosY <= R.Width+LongInt(R.Height-3*R.Width)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0F10(1, A1)
      else if R.PosY <= 2*R.Width+LongInt(R.Height-3*R.Width)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0F10(2, A1)
      else if R.PosY <= R.Height-R.Width then Proc24_0F10(3,A1)
      else Proc24_0F10(4,A1);
    end
    else
    begin
      if R.PosX <= R.Height then Proc24_0F10(0,A1)
      else if R.PosX <= R.Height+LongInt(R.Width-3*R.Height)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0F10(1, A1)
      else if R.PosX <= 2*R.Height+LongInt(R.Width-3*R.Height)*(R.Value-R.Minimum) div (R.Maximum-R.Minimum) then
        Proc24_0F10(2, A1)
      else if R.PosX <= R.Width-R.Height then Proc24_0F10(3,A1)
      else Proc24_0F10(4,A1);
    end;
  end
  else if (R.Enabled <> 0) and (R.State <> 5) then
  begin
    R.State := 5;
    R.Slot20;
    R.Changed := 1;
  end;
  if R.Changed <> 0 then
  begin
    R.Slot14(C);
    R.Slot08;
  end;
  Proc24_15F7 := Boolean(R.Changed);
end;

procedure Proc24_191B(A0, A1: Word);
begin
  PTSlider24StaticBridge(Ptr(A0,A1))^.CallBaseSlot1C;
end;

procedure Proc24_1922(A0, A1: Word);
begin
  PTSlider24StaticBridge(Ptr(A0,A1))^.CallBaseSlot20;
end;

procedure Proc24_1929(A0, A1: Word);
begin
  PTSlider24StaticBridge(Ptr(A0,A1))^.CallBaseSlot24;
end;

procedure Proc24_19C0(C: Pointer; var R);
var Receiver: TText24StaticBridge absolute R;
begin
  Receiver.CallBaseSlot14(C);
end;

{ ADDRESS: MAIN 0x001819d7 }
function Proc24_19D7(A0: Word; A1: Byte; C: Pointer; var A4; var A5): Boolean;
type TShift24 = set of 0..15;
var R: TText24View absolute A5;
    Back: TBitmap absolute A4;
    Handled: Boolean;
    Shift: TShift24 absolute A1;
begin
  if R.Active <> 0 then
  begin
    Handled := True;
    case A0 of
      $41..$5A:
        if 0 in Shift then Proc24_1CC1(ShortInt(A0),A5)
        else Proc24_1CC1(ShortInt(A0-$41+$61),A5);
      $DE:
        if 0 in Shift then Proc24_1CC1(-60,A5) else Proc24_1CC1(-28,A5);
      $C0:
        if 0 in Shift then Proc24_1CC1(-42,A5) else Proc24_1CC1(-10,A5);
      $BA:
        if 0 in Shift then Proc24_1CC1(-36,A5) else Proc24_1CC1(-4,A5);
      $DB:
        if 0 in Shift then Proc24_1CC1(63,A5) else Proc24_1CC1(-33,A5);
      $30..$39,$20: Proc24_1CC1(ShortInt(A0),A5);
      $60..$69: Proc24_1CC1(ShortInt(A0+$30-$60),A5);
      8: if R.Cursor > 0 then begin Delete(R.Text,R.Cursor,1); Dec(R.Cursor) end;
      $24: R.Cursor := 0;
      $23: R.Cursor := Length(R.Text);
      $2E: if R.Cursor < Length(R.Text) then Delete(R.Text,R.Cursor+1,1);
      $25: if R.Cursor > 0 then Dec(R.Cursor);
      $27: if R.Cursor < Length(R.Text) then Inc(R.Cursor);
      $0D: begin R.Slot08; R.Active := 0 end;
      else Handled := False;
    end;
    if Handled then begin R.Slot18(C,Back); R.Slot14(C) end;
    Proc24_19D7 := Handled;
  end
  else Proc24_19D7 := False;
end;

{ ADDRESS: MAIN 0x00181c1b }
function Proc24_1C1B(A0, A1: Word; A2: Pointer; var A3; var A4): Boolean;
var R: TEdit24View absolute A4;
    Rect: TRectState24 absolute A4;
    Back: TBitmap absolute A3;
begin
  if Proc24_006B(A0, A1, Rect) and (R.Active = 0) then
  begin
    R.Active := 1;
    R.Slot18(A2, Back);
    R.Slot14(A2);
    Proc24_1C1B := True;
  end
  else if (R.Active <> 0) and (R.Enabled <> 0) then
  begin
    R.Active := 0;
    R.Slot18(A2, Back);
    R.Slot14(A2);
    Proc24_1C1B := True;
  end
  else Proc24_1C1B := False;
end;

{ ADDRESS: MAIN 0x00181cc1 }
procedure Proc24_1CC1(A0: ShortInt; var A1);
type
 TText24=packed record
  Pad:array[0..$10] of Byte;
  S:string;
  Cursor,Capacity:Byte;
 end;
var R:TText24 absolute A1;
begin
 if Length(R.S)<R.Capacity then
 begin
  Inc(R.Cursor);
  Insert(Char(A0),R.S,R.Cursor);
 end;
end;

procedure ResetAndCall(Second, First: Word; var P: TRecord24);
begin
  if P.Byte10F <> 0 then
  begin
    P.Byte10F := 0;
    P.Dispatch.Call(Second, First, @P);
  end;
end;

procedure SetFlagOne(var P: TRecord24);
begin
  P.Flag := 1;
end;

procedure SetFlagZero(var P: TRecord24);
begin
  P.Flag := 0;
end;

procedure TDispatch.Call(Second, First: Word; P: Pointer);
begin
end;

procedure TDispatch.Slot2(Second, First: Word; P: Pointer);
begin
end;

procedure TDispatch.Slot3(Second, First: Word; P: Pointer);
begin
end;

procedure TDispatch.Slot4(Second, First: Word; P: Pointer);
begin
end;

procedure TDispatch.Slot5(Second, First: Word; P: Pointer);
begin
end;

procedure TDispatch.Slot6(Second, First: Word; P: Pointer);
begin
end;
{ Synthetic CallersInit24 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
