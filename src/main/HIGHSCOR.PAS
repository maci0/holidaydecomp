unit HIGHSCOR;
{ Reconstructed scaffold, holiday.exe code segment 8 (16070 bytes).
  This is unit holding TDateimenue, THelpform, TPauseform, TWasNunForm, Thighscoreform; the
  original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: form TDateimenue (1 components), form THelpform (1 components), form TPauseform (1
  components), form TWasNunForm (1 components), form Thighscoreform (1 components).
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  TBitmapForm8 = packed record
    Pad17C: array[0..$17B] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    Flag: ShortInt;
  end;
  PBitmapForm8 = ^TBitmapForm8;
  TBlk8 = packed record
    Pad180: array[0..$17F] of Byte;
    F180: Pointer;
    F184: Pointer;
    F188: Pointer;
    F18C: Pointer;
    Pad190: array[0..$AF7] of Byte;
    FC88: Pointer;
    BC8C: Byte;
  end;
  PBlk8 = ^TBlk8;
  TScoreBytes8 = array[0..$C8C] of Byte;
  PScoreBytes8 = ^TScoreBytes8;
  TBlob8 = packed record
    Pad: array[0..0] of Byte;
  end;
  PBlob8 = ^TBlob8;
  TDisp14 = packed record
    Pad0: array[0..19] of Byte;
    H14: procedure(A0, A1: Pointer);
  end;
  PDisp14 = ^TDisp14;
  TSub292 = packed record
    Pad0: array[0..8] of Byte;
    Disp: PDisp14;
    Rest: array[0..5] of Byte;
  end;
  TRec8 = packed record
    Pad22: array[0..$21] of Byte;
    W22: Word;
    W24: Word;
    Pad26: array[0..$155] of Byte;
    F17C: PBlob8;
    W180: Word;
    F182: string;
    Buf: Pointer;
    P286: Pointer;
    Bitmap28A, Bitmap28E: TBitmap;
    Sub292: TSub292;
    L2A5: LongInt;
  end;
  PRec8 = ^TRec8;
  PByte8 = ^Byte;
  PWord8 = ^Word;
  PPointer8 = ^Pointer;
  PNode8 = ^TNode8;
  TNode8 = packed record
    Text: string;
    Next: PNode8;
  end;
  PHead8 = ^PNode8;
  PString8 = ^string;
  TTipRows8 = array[0..34] of string[30];
  PTipRows8 = ^TTipRows8;
  { shortcut: one-row native buffer view; bind its extent when the allocator is recovered. }
  TStringRows8 = array[1..1] of string;
  PStringRows8 = ^TStringRows8;
  TScroll8 = packed record
    Pad0: array[0..$16] of Byte;
    Rows: PStringRows8;
    Pad1B: Word;
    Count, Position: Integer;
  end;
  TDate8 = packed record
    Pad0: array[0..$292] of Byte;
    Scroll: TScroll8;
  end;
  PDate8 = ^TDate8;
  { Unconstructed native dispatch view; its reserved methods install no VMT. }
  TScrollVmt8 = object
    Pad: array[0..8] of Byte;
    procedure Reserved08; virtual;
    procedure Show(Image: Pointer); virtual;
    procedure Reserved10; virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure SetImage(Image, Bitmap: Pointer); virtual;
  end;
  PScrollVmt8 = ^TScrollVmt8;
  TMenuBounds8 = packed record
    F00, F02, F04, F06: Integer;
  end;
  { shortcut: twenty observed rows; bind the full native extent when its owner is resolved. }
  TMenuBoundsRows8 = array[0..19] of TMenuBounds8;
  PMenuBounds8 = ^TMenuBoundsRows8;
  { shortcut: eleven observed text rows; bind the complete allocation at its loader. }
  TMenuText8 = array[0..10] of string;
  PMenuText8 = ^TMenuText8;
  TMapAction8 = procedure(S: string);
  PScroll8=^TScroll8;
  TDateText8=packed record Pad0:array[0..$190]of Byte;Text:string;end;
  PDateText8=^TDateText8;
  TScoreEntry8 = packed record
    F00, F15: string[20];
    L2A: LongInt;
    F2E: string[20];
  end;
  TScoreTable8 = array[0..9, 0..6] of TScoreEntry8;
  PScoreTable8 = ^TScoreTable8;
  TObj8 = object
    Pad23: array[1..36] of Byte;
    W24: Word;
    procedure Probe;
  end;
  PObj8 = ^TObj8;
  TDisp8 = record
    Pad: array[0..$1F] of Byte;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Byte;
  end;
  PDisp8 = ^TDisp8;
  TItem8 = packed record
    Pad: array[0..8] of Byte;
    Disp: PDisp8;
    Rest: array[0..266] of Byte;
  end;
  TOuter8 = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: Pointer;
    Pad180: array[0..15] of Byte;
    Items: array[0..2] of TItem8;
  end;
  POuter8 = ^TOuter8;
  TRow8 = string;
  TGrid8 = array[0..3] of TRow8;
  PGrid8 = ^TGrid8;
  TFileRows8 = array[0..15] of string;
  PFileRows8 = ^TFileRows8;
  TRecLad8 = packed record
    Pad: array[0..281] of Byte;
  end;
  THLad8 = packed record
    Pad17C: array[0..$17B] of Byte;
    L17C: LongInt;
    Pad184: array[0..$351] of Byte;
    Items: array[0..6] of TRecLad8;
  end;
  PHLad8 = ^THLad8;
  TDisp1C8 = packed record
    Pad0: array[0..27] of Byte;
    H1C: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PDisp1C8 = ^TDisp1C8;
  TItemD8 = packed record
    Pad0: array[0..8] of Byte;
    Disp: PDisp1C8;
    Rest: array[0..264] of Byte;
  end;
  TObs31BC = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: PBlob8;
    Pad180: array[0..15] of Byte;
    Items: array[0..2] of TItemD8;
    Cells: array[0..6] of TRecLad8;
  end;
procedure Far22C6(var A0);
procedure Far56CE(A0: Pointer);
procedure Far20C4(A0: Pointer);
procedure Far17E1(A0: Word; A1: TObj8);
procedure Far19C(A0: Pointer; A1: Word);
procedure Proc8_0180(A0, A1: Word);
function Proc8_0192(X,Y:Word; Button:Byte; ImageSeg,ImageOff:Word; R:PScroll8):Boolean;
procedure Proc8_0244(A0, A1: Word);
procedure Proc8_0286(A0, A1: Word);
procedure Proc8_02C8(A0, A1: Word);
procedure Proc8_0327(I: ShortInt; P: POuter8);
procedure Proc8_03E5(I: ShortInt; S: string; P: POuter8);
procedure Proc8_0460(I: ShortInt; S: string; P: POuter8);
procedure Proc8_04D9(I: ShortInt; P: POuter8);
procedure Proc8_05A4(I: ShortInt; P: POuter8);
procedure Proc8_073C(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc8_09CA(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc8_0A4C(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc8_0CD3(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc8_0E03(P: Pointer);
procedure Proc8_0F27(P: Pointer);
procedure Proc8_1175(P: PDate8);
procedure Proc8_11F2(P: POuter8);
procedure Proc8_12BE(A0, A1, A2, A3: Word);
procedure Proc8_1525(A0, A1, A2, A3: Word);
procedure Proc8_154D;
procedure Proc8_1564(A0, A1: Word);
procedure Proc8_156B(A0, A1: Word);
procedure Proc8_1572(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc8_1853(P: Pointer);
procedure Proc8_1B5C(P: PBlk8);
procedure Proc8_1BA5(A0, A1: Word);
procedure Proc8_1BC2(A0, A1: Word);
procedure Proc8_1BDF(S0, S1, S2: string; Score: LongInt; P: Pointer);
procedure Proc8_1CA7(A0, A1: Word);
procedure Proc8_1D49(P: Pointer);
procedure Proc8_1F38(A0, A1: Word);
procedure Proc8_1FFD(A0, A1: Word);
procedure Proc8_20C2(A0, A1: Word);
procedure Proc8_2187(A0, A1: Word);
procedure Proc8_224C(A0, A1: Word);
procedure Proc8_2311(A0, A1: Word);
procedure Proc8_23D6(A0, A1: Word);
procedure Proc8_24A8(P: Pointer);
procedure Proc8_2517(P: Pointer);
procedure Proc8_2579(P: Pointer);
procedure Proc8_284C(P: Pointer);
procedure Proc8_2BF0(P: Pointer);
procedure Proc8_310A(P: PBlk8);
procedure Proc8_315C(A0, A1: Word);
procedure Proc8_3183(P: Pointer);
procedure Proc8_31BC(A0, A1, A2: Word; A3: Byte; A4, A5: Word; var A6: TObs31BC);
procedure Proc8_3347(A0, A1, A2, A3, A4, A5: Word; P: POuter8);
procedure Proc8_34AF(P: PRec8);
procedure Proc8_355F(P: PRec8);
procedure Proc8_372C(P: PRec8);
procedure Proc8_3748(A0: ShortInt; A1: PRec8);
procedure Proc8_376E(A0: Word; A1: Pointer);
procedure Proc8_37D8(A0: string; A1: Word; A2: PRec8);
procedure Far15E7(A0, A1: Pointer; A2: Word);
function Far0E60(A0, A1: Word; A2: Pointer; var A3): Pointer;
procedure Far1B39(A0: Pointer);
procedure Proc8_38A1(P: PRec8);
procedure Proc8_390F(P: PRec8);
procedure Proc8_3A45(P: Pointer);
procedure Proc8_3BAC(A0: Pointer);
procedure Proc8_3BF4(A0, A1: Word; P: Pointer);
procedure Proc8_3C05(A0, A1, A2, A3, A4: Word; P: Pointer);
procedure Proc8_3C16(A0, A1: Word; P: PByte8; A4, A5: Word);
procedure Proc8_3D02(P: PBitmapForm8);
procedure Proc8_3DB1(P: PBlk8);
procedure Proc8_3DC7(X, Y: Integer; Kind: ShortInt; P: Pointer);


type
  TDateimenue = class(TForm)
    Dateimenuebild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..863] of Byte;
  published
    procedure FormShow(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure DateimenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure DateimenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;
  THelpform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..4] of Byte;
  end;
  TPauseform = class(TForm)
    Pausebild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..3] of Byte;
  published
    procedure PausebildClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;
  TWasNunForm = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..296] of Byte;
  end;
  Thighscoreform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..2828] of Byte;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  end;

implementation

uses DATEN, DATWIN, GFX, HAUS, SOUND, MAP, SEG24, DataVal, WinProcs, Dialogs;

procedure Far22C6(var A0);
begin
end;

procedure Far56CE(A0: Pointer);
begin
end;

procedure Far20C4(A0: Pointer);
begin
end;

procedure Far17E1(A0: Word; A1: TObj8);
begin
end;

procedure Far19C(A0: Pointer; A1: Word);
begin
end;

{$F-}
{ ADDRESS: MAIN 0x00080d0f }
function Proc8_0D0F(Src: string): Boolean;
var
  I: Integer;
begin
  Proc8_0D0F := True;
  if Length(Src) < 1 then
    Proc8_0D0F := False
  else if Length(Src) > 8 then
    Proc8_0D0F := False
  else if not ((((Src[1] >= 'a') and (Src[1] <= 'z')) or
                ((Src[1] >= 'A') and (Src[1] <= 'Z')))) then
    Proc8_0D0F := False
  else
    for I := 2 to Length(Src) do
      if not ((((Src[I] >= 'a') and (Src[I] <= 'z')) or
               ((Src[I] >= 'A') and (Src[I] <= 'Z')) or
               ((Src[I] >= '0') and (Src[I] <= '9')) or
               (Src[I] = '_'))) then
        Proc8_0D0F := False;
end;
{$F+}

{ ADDRESS: MAIN 0x00080180 }
procedure Proc8_0180;
begin
  Proc8_0F27(@PByte8(PPointer8(@MAP.Pad6600)^)^);
end;

{ ADDRESS: MAIN 0x00080192 }
function Proc8_0192(X,Y:Word; Button:Byte; ImageSeg,ImageOff:Word; R:PScroll8):Boolean;
type PState=^TRectState24;
begin
 if Proc24_0431(X,Y,Button,ImageSeg,ImageOff,PState(R)^) then begin
  Proc8_0192:=True;
  if (Integer(R^.Pad1B)<=R^.Count) and (Integer(R^.Pad1B)>=1) then
   PDateText8(PPointer8(@MAP.Pad6600)^)^.Text:=
    R^.Rows^[Integer(R^.Pad1B)];
  PScrollVmt8(@PDateText8(PPointer8(@MAP.Pad6600)^)^.Pad0[$180])^.SetImage(
   POuter8(PPointer8(@MAP.Pad6600)^)^.F17C,@MAP.Pad6600[4]);
  PScrollVmt8(@PDateText8(PPointer8(@MAP.Pad6600)^)^.Pad0[$180])^.Draw(
   POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
 end else Proc8_0192:=False;
end;

{ ADDRESS: MAIN 0x00080244 }
procedure Proc8_0244;
begin
 with PDate8(PPointer8(@MAP.Pad6600)^)^.Scroll do begin
  if Proc24_03CC(@Pad0[0]) then begin
   Dec(Position);
   PScrollVmt8(@Pad0[0])^.Draw(Pointer(PBitmapForm8(PPointer8(@MAP.Pad6600)^)^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x00080286 }
procedure Proc8_0286;
begin
 with PDate8(PPointer8(@MAP.Pad6600)^)^.Scroll do begin
  if Proc24_03E7(@Pad0[0]) then begin
   Inc(Position);
   PScrollVmt8(@Pad0[0])^.Draw(Pointer(PBitmapForm8(PPointer8(@MAP.Pad6600)^)^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x000802c8 }
procedure Proc8_02C8;
begin
  Proc8_0E03(@PByte8(PPointer8(@MAP.Pad6600)^)^);
end;

{$F-}
{ ADDRESS: MAIN 0x000802da }
function Proc8_02DA(First, Second: Integer; I: ShortInt): Boolean;
begin
 Proc8_02DA := GFX.Proc6_1517(First, Second,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F04,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F06);
end;
{$F+}

{ ADDRESS: MAIN 0x00080327 }
procedure Proc8_0327(I: ShortInt; P: POuter8);
var SourceDC,DestDC:Word;
begin
 SourceDC:=TBitmap(PPointer8(@MAP.Pad6600[4])^).Canvas.Handle;
 DestDC:=TImage(P^.F17C).Canvas.Handle;
 WinProcs.BitBlt(DestDC,PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00,PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F04-PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00+1,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F06-PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02+1,
  SourceDC,PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00,PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02,$00CC0020);
end;

{ ADDRESS: MAIN 0x000803e5 }
procedure Proc8_03E5(I: ShortInt; S: string; P: POuter8);
begin
 Proc6_23D3(P^.F17C,9,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00+3,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02+2,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F04-PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00,
  1,1,S);
end;

{ ADDRESS: MAIN 0x00080460 }
procedure Proc8_0460(I: ShortInt; S: string; P: POuter8);
begin
 Proc6_23D3(P^.F17C,9,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00+2,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02+1,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F04-PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00,
  1,1,S);
end;

{ ADDRESS: MAIN 0x000804d9 }
procedure Proc8_04D9(I: ShortInt; P: POuter8);
begin
 Proc8_0327(I,@P^);
 case I of
  8: Proc8_0460(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@P^);
  10: Proc8_0460(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@P^);
  13: Proc8_0460(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@P^);
  15: Proc8_0460(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@P^);
  19: Proc8_0460(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@P^);
  17: Proc8_0460(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@P^);
 end;
end;

{ ADDRESS: MAIN 0x000805a4 }
procedure Proc8_05A4(I:ShortInt; P:POuter8);
var SourceDC,DestDC:Word;
begin
 DestDC:=TImage(P^.F17C).Canvas.Handle;
 case I of
  1:SourceDC:=TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  8,10,13,15,19,17:SourceDC:=TBitmap(MAP.ShutdownObjects[3]).Canvas.Handle;
 end;
 WinProcs.BitBlt(DestDC,PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F04-PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F00+1,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F06-PMenuBounds8(@DataVal.Data1800_0000[$12])^[I].F02+1,
  SourceDC,0,0,$00CC0020);
 case I of
  8:Proc8_03E5(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@P^);
  10:Proc8_03E5(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@P^);
  13:Proc8_03E5(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@P^);
  15:Proc8_03E5(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@P^);
  19:Proc8_03E5(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@P^);
  17:Proc8_03E5(I,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@P^);
 end;
end;

procedure Proc8_073C;
begin
end;

procedure Proc8_09CA;
begin
end;

procedure Proc8_0A4C;
begin
end;

procedure Proc8_0CD3;
begin
end;

{ ADDRESS: MAIN 0x00080e03 }
procedure Proc8_0E03(P:Pointer);
var Save:TMapAction8;
begin
 if PDateText8(P)^.Pad0[$18F]<>0 then begin
  if Proc8_0D0F(PDateText8(P)^.Text) then begin
   Screen.Cursor:=-11;
   PPointer8(@@Save)^:=@Proc9_2BAE;
   Save(PString8(@MAP.TileAnchorA[$2C])^+PDateText8(P)^.Text+'.map');
   MAP.Pad6600[16]:=0;
   PScrollVmt8(@PDate8(P)^.Scroll)^.SetImage(POuter8(P)^.F17C,@MAP.Pad6600[4]);
   Proc8_1175(@PDate8(P)^);
   PScrollVmt8(@PDate8(P)^.Scroll)^.Draw(POuter8(P)^.F17C);
   Screen.Cursor:=0;
  end else MessageDlg('Dateiname ung'#252'ltig',mtError,[mbOK],0);
 end else begin
  PDateText8(P)^.Pad0[$18F]:=1;
  PScrollVmt8(@PDateText8(P)^.Pad0[$180])^.SetImage(POuter8(P)^.F17C,@MAP.Pad6600[4]);
  PScrollVmt8(@PDateText8(P)^.Pad0[$180])^.Draw(POuter8(P)^.F17C);
 end;
 TImage(POuter8(P)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00080f27 }
procedure Proc8_0F27(P:Pointer);
var Load:TMapAction8;
begin
 if (Integer(PDate8(P)^.Scroll.Pad1B)<=PDate8(P)^.Scroll.Count) and
    (Integer(PDate8(P)^.Scroll.Pad1B)>=1) then begin
  Screen.Cursor:=-11;
  DATEN.Proc2_26EA;
  PPointer8(@@Load)^:=@Proc9_2A19;
  Load(PString8(@MAP.TileAnchorA[$2C])^+
    PDate8(P)^.Scroll.Rows^[Integer(PDate8(P)^.Scroll.Pad1B)]+'.map');
  Screen.Cursor:=0;
  DATEN.Proc2_26FA;
 end;
 TControl(P).BringToFront;
end;

{$F-}
{ ADDRESS: MAIN 0x00080fb0 }
procedure Proc8_0FB0;
begin
  PHead8(@MAP.Pad6600[10])^ := nil;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00080fbd }
procedure Proc8_0FBD;
var Next: PNode8;
begin
  while PHead8(@MAP.Pad6600[10])^ <> nil do begin
    Next := PHead8(@MAP.Pad6600[10])^^.Next;
    FreeMem(PHead8(@MAP.Pad6600[10])^, $104);
    PHead8(@MAP.Pad6600[10])^ := Next;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00080fff }
procedure Proc8_0FFF(S: string);
var Node: PNode8;
begin
  GetMem(Node, $104);
  Node^.Next := PHead8(@MAP.Pad6600[10])^;
  Node^.Text := S;
  PHead8(@MAP.Pad6600[10])^ := Node;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0008106f }
function Proc8_106F(Index: Integer): string;
var Count: Integer; Node: PNode8;
begin
  Count := 0;
  Node := PHead8(@MAP.Pad6600[10])^;
  while (Count < Index) and (Node <> nil) do begin
    Inc(Count);
    Node := Node^.Next;
  end;
  if Node <> nil then Proc8_106F := Node^.Text
  else Proc8_106F := 'Fehler!!';
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000810e5 }
procedure Proc8_10E5;
var Info: TSearchRec; Count: Integer;
begin
  Proc8_0FBD;
  Count := 0;
  if FindFirst(PString8(@MAP.TileAnchorA[$2C])^ + '*.map', $3F, Info) = 0 then begin
    Delete(Info.Name, Length(Info.Name) - 3, 4);
    Proc8_0FFF(Info.Name);
    Count := 1;
    while FindNext(Info) = 0 do begin
      Delete(Info.Name, Length(Info.Name) - 3, 4);
      Proc8_0FFF(Info.Name);
      Inc(Count);
    end;
  end;
  PWord8(@MAP.Pad6600[14])^ := Count;
end;
{$F+}

{ ADDRESS: MAIN 0x00081175 }
procedure Proc8_1175(P: PDate8);
var I: Integer;
begin
  if MAP.Pad6600[16] = 0 then begin
    Proc8_10E5;
    MAP.Pad6600[16] := 1;
  end;
  with P^.Scroll do begin
    for I := 1 to Integer(PWord8(@MAP.Pad6600[14])^) do
      Rows^[I] := Proc8_106F(I - 1);
    Count := Integer(PWord8(@MAP.Pad6600[14])^);
    Position := 1;
  end;
end;

{ ADDRESS: MAIN 0x000811f2 }
procedure Proc8_11F2(P: POuter8);
begin
 Proc8_0460(8,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@P^);
 Proc8_0460(10,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@P^);
 Proc8_0460(13,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@P^);
 Proc8_0460(15,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@P^);
 Proc8_0460(19,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@P^);
 Proc8_0460(17,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@P^);
 Proc6_23D3(P^.F17C,1,PMenuBounds8(@DataVal.Data1800_0000[$12])^[2].F00,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[2].F02+1,
  PMenuBounds8(@DataVal.Data1800_0000[$12])^[2].F04-PMenuBounds8(@DataVal.Data1800_0000[$12])^[2].F00,
  1,1,PMenuText8(PPointer8(@MAP.Pad734E)^)^[6]);
end;

procedure Proc8_12BE;
begin
end;

procedure Proc8_1525;
begin
end;

{ ADDRESS: MAIN 0x0008154d }
procedure Proc8_154D;
begin
  MAP.Pad6600[9] := 0;
  MAP.Pad6600[8] := 2;
  MAP.Pad6600[16] := 0;
  Proc8_0FB0;
end;

{ ADDRESS: MAIN 0x00081564 }
procedure Proc8_1564(A0, A1: Word);
begin
end;

{ ADDRESS: MAIN 0x0008156b }
procedure Proc8_156B(A0, A1: Word);
begin
end;

procedure Proc8_1572;
begin
end;

{ ADDRESS: MAIN 0x00081853 }
procedure Proc8_1853;
var TempScore:LongInt; TempText:string; Pass,I:Integer; C:ShortInt;
begin
  for C := 0 to 6 do
    for Pass := 0 to 9 do
      for I := 0 to 8 do
        if PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].L2A <
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].L2A then begin
          TempScore := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].L2A;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].L2A := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].L2A;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].L2A := TempScore;
          TempText := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F00;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F00 := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F00;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F00 := TempText;
          TempText := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F2E;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F2E := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F2E;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F2E := TempText;
          TempText := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F15;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F15 := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F15;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F15 := TempText;
        end;
  Proc8_2517(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x00081b5c }
procedure Proc8_1B5C(P: PBlk8);
begin
  TControl(PPointer8(@MAP.Pad1751[5])^).Enabled := True;
  if P^.BC8C <> 0 then begin
    P^.BC8C := 0;
    TControl(PPointer8(@MAP.Pad6ED4[8])^).Enabled := True;
  end;
  TControl(G6EE0).Enabled := False;
  TForm(Pointer(P)).Hide;
end;

{ ADDRESS: MAIN 0x00081ba5 }
procedure Proc8_1BA5;
begin
  Proc8_1B5C(PBlk8(@PByte8(G6EE0)^));
  Proc8_310A(PBlk8(@PByte8(G6EE0)^));
end;

{ ADDRESS: MAIN 0x00081bc2 }
procedure Proc8_1BC2;
begin
  Proc8_1B5C(PBlk8(@PByte8(G6EE0)^));
  Proc8_310A(PBlk8(@PByte8(G6EE0)^));
end;

{ ADDRESS: MAIN 0x00081bdf }
procedure Proc8_1BDF(S0, S1, S2: string; Score: LongInt; P: Pointer);
begin
  G6EE8 := DataVal.Pair006E[0];
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].L2A := Score;
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].F00 := S0;
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].F15 := S1;
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].F2E := S2;
  Proc8_1853(@PByte8(P)^);
end;

{ ADDRESS: MAIN 0x00081ca7 }
procedure Proc8_1CA7;
var I: Integer;
begin
  for I := 0 to 9 do begin
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].L2A := 0;
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F00 := '';
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F15 := '';
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F2E := '';
  end;
  Proc8_2517(@PByte8(G6EE0)^);
  Proc8_1D49(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x00081d49 }
procedure Proc8_1D49(P:Pointer);
var UnusedDC:Word; I:Integer;
begin
 WinProcs.BitBlt(TImage(POuter8(P)^.F17C).Canvas.Handle,0,$30,$280,$A0,
  TBitmap(PBlk8(P)^.FC88).Canvas.Handle,0,$30,$00CC0020);
 for I:=0 to 9 do begin
  if I<>9 then GFX.Proc6_23D3(POuter8(P)^.F17C,9,0,I*16+$30,$80,0,1,IntToStr(I+1))
  else GFX.Proc6_23D3(POuter8(P)^.F17C,9,0,I*16+$30,$80,0,1,'...');
  GFX.Proc6_23D3(POuter8(P)^.F17C,9,$80,I*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,ShortInt(MAP.G6EE8)].F00);
  GFX.Proc6_23D3(POuter8(P)^.F17C,9,$100,I*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,ShortInt(MAP.G6EE8)].F15);
  GFX.Proc6_23D3(POuter8(P)^.F17C,9,$180,I*16+$30,$80,0,1,
   IntToStr(PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,ShortInt(MAP.G6EE8)].L2A));
  GFX.Proc6_23D3(POuter8(P)^.F17C,9,$200,I*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,ShortInt(MAP.G6EE8)].F2E);
 end;
end;

{ ADDRESS: MAIN 0x00081f38 }
procedure Proc8_1F38(A0, A1: Word);
begin
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[1]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[2]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[3]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[4]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[5]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[6]);
  G6EE8 := 1;
  Proc8_1D49(G6EE0);
end;

{ ADDRESS: MAIN 0x00081ffd }
procedure Proc8_1FFD(A0, A1: Word);
begin
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[0]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[2]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[3]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[4]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[5]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[6]);
  G6EE8 := 2;
  Proc8_1D49(G6EE0);
end;

{ ADDRESS: MAIN 0x000820c2 }
procedure Proc8_20C2(A0, A1: Word);
begin
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[0]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[1]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[3]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[4]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[5]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[6]);
  G6EE8 := 3;
  Proc8_1D49(G6EE0);
end;

{ ADDRESS: MAIN 0x00082187 }
procedure Proc8_2187(A0, A1: Word);
begin
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[0]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[1]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[2]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[4]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[5]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[6]);
  G6EE8 := 4;
  Proc8_1D49(G6EE0);
end;

{ ADDRESS: MAIN 0x0008224c }
procedure Proc8_224C(A0, A1: Word);
begin
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[0]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[1]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[2]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[3]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[5]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[6]);
  G6EE8 := 5;
  Proc8_1D49(G6EE0);
end;

{ ADDRESS: MAIN 0x00082311 }
procedure Proc8_2311(A0, A1: Word);
begin
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[0]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[1]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[2]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[3]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[4]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[6]);
  G6EE8 := 6;
  Proc8_1D49(G6EE0);
end;

{ ADDRESS: MAIN 0x000823d6 }
procedure Proc8_23D6(A0, A1: Word);
begin
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[0]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[1]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[2]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[3]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[4]);
  Proc24_06FE(PHLad8(G6EE0)^.L17C, @PHLad8(G6EE0)^.Items[5]);
  G6EE8 := 0;
  Proc8_1D49(G6EE0);
end;

{ ADDRESS: MAIN 0x000824a8 }
procedure Proc8_24A8;
var F: file; IoStatus: Integer;
begin
  {$I-}
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Reset(F, 1);
  BlockRead(F, PByte8(PPointer8(@MAP.Pad174C)^)^, $1252);
  IoStatus := IOResult;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00082517 }
procedure Proc8_2517;
var F: file; IoStatus: Integer;
begin
  {$I-}
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Rewrite(F, 1);
  BlockWrite(F, PByte8(PPointer8(@MAP.Pad174C)^)^, $1252);
  IoStatus := IOResult;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00082579 }
procedure Proc8_2579(P:Pointer);
begin
 Proc8_2BF0(@PBlk8(P)^);
 TForm(P).Top:=(Integer(MAP.W54FE)-TForm(P).Height) div 2;
 TForm(P).Left:=(Integer(MAP.W54FC)-TForm(P).Width) div 2;
 TImage(POuter8(P)^.F17C).Canvas.Draw(0,0,TBitmap(PBlk8(P)^.FC88));
 PScrollVmt8(@PScoreBytes8(P)^[$190])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$2A6])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$3BC])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$4D2])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$5EC])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$706])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$820])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$93A])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$A54])^.Show(POuter8(P)^.F17C);
 PScrollVmt8(@PScoreBytes8(P)^[$B6E])^.Show(POuter8(P)^.F17C);
 GFX.Proc6_23D3(POuter8(P)^.F17C,1,16,0,624,0,1,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[0]);
 GFX.Proc6_23D3(POuter8(P)^.F17C,9,0,220,640,0,1,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[3]);
 GFX.Proc6_23D3(POuter8(P)^.F17C,11,0,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[11]);
 GFX.Proc6_23D3(POuter8(P)^.F17C,11,128,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[12]);
 GFX.Proc6_23D3(POuter8(P)^.F17C,11,256,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[13]);
 GFX.Proc6_23D3(POuter8(P)^.F17C,11,384,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[14]);
 GFX.Proc6_23D3(POuter8(P)^.F17C,11,512,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[15]);
 Proc8_1D49(@POuter8(P)^);
 TImage(POuter8(P)^.F17C).Refresh;
 TForm(MAP.G6EE0).Show;
 TForm(P).Enabled:=True;
 PBlk8(P)^.BC8C:=0;
end;

{ ADDRESS: MAIN 0x0008284c }
procedure Proc8_284C(P: Pointer);
var
  F: Text;
  S: string;
  IoStatus: Integer;
begin
  {$I-}
  Assign(F, PString8(@MAP.AuktionTxt)^ + 'highscor.txt');
  Reset(F);
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[0] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[1] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[2] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[3] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[4] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[5] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[6] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[7] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[8] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[9] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[10] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[11] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[12] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[13] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[14] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[15] := S;
  IoStatus := IOResult;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00082bf0 }
procedure Proc8_2BF0(P:Pointer);
type
 TVmt7=packed record Size:Word;Neg:Integer;Parent:Pointer;Slots:array[0..6]of Pointer;end;
 TVmt6=packed record Size:Word;Neg:Integer;Parent:Pointer;Slots:array[0..5]of Pointer;end;
 TButtonCtor=procedure(N,P:Pointer;S:string;A:Word;T,L,H,W:Integer;Vmt:Word;R:Pointer);
 TToggleCtor=procedure(N,P:Pointer;S:string;M,C,A:Word;T,L,H,W:Integer;Vmt:Word;R:Pointer);
 TButtonBinding=packed record case Byte of 0:(Code:Pointer);1:(Invoke:TButtonCtor);end;
 TToggleBinding=packed record case Byte of 0:(Code:Pointer);1:(Invoke:TToggleCtor);end;
const
 VClose:TVmt7=(Size:$116;Neg:-$116;Parent:nil;
  Slots:(@Proc8_1BC2,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_1432,@SEG24.TControl24.Slot18,@Proc2_14C1,@Proc2_14F7));
 VBack:TVmt7=(Size:$116;Neg:-$116;Parent:nil;
  Slots:(@Proc8_1BA5,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_1432,@SEG24.TControl24.Slot18,@Proc2_14C1,@Proc2_14F7));
 VClear:TVmt7=(Size:$116;Neg:-$116;Parent:nil;
  Slots:(@Proc8_1CA7,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_1432,@SEG24.TControl24.Slot18,@Proc2_14C1,@Proc2_14F7));
 V0:TVmt6=(Size:$11A;Neg:-$11A;Parent:nil;
  Slots:(@Proc8_1F38,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_15EA,@SEG24.TControl24.Slot18,@Proc2_169D));
 V1:TVmt6=(Size:$11A;Neg:-$11A;Parent:nil;
  Slots:(@Proc8_1FFD,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_15EA,@SEG24.TControl24.Slot18,@Proc2_169D));
 V2:TVmt6=(Size:$11A;Neg:-$11A;Parent:nil;
  Slots:(@Proc8_20C2,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_15EA,@SEG24.TControl24.Slot18,@Proc2_169D));
 V3:TVmt6=(Size:$11A;Neg:-$11A;Parent:nil;
  Slots:(@Proc8_2187,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_15EA,@SEG24.TControl24.Slot18,@Proc2_169D));
 V4:TVmt6=(Size:$11A;Neg:-$11A;Parent:nil;
  Slots:(@Proc8_224C,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_15EA,@SEG24.TControl24.Slot18,@Proc2_169D));
 V5:TVmt6=(Size:$11A;Neg:-$11A;Parent:nil;
  Slots:(@Proc8_2311,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_15EA,@SEG24.TControl24.Slot18,@Proc2_169D));
 V6:TVmt6=(Size:$11A;Neg:-$11A;Parent:nil;
  Slots:(@Proc8_23D6,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_15EA,@SEG24.TControl24.Slot18,@Proc2_169D));
 InitButton:TButtonBinding=(Code:@SEG24.TButton24.Proc24_083B);
 InitToggle:TToggleBinding=(Code:@SEG24.TExtendedToggle24.Proc24_072C);
var Unused:array[0..2]of Word;
begin
 Proc8_1853(@PBlk8(P)^);
 PBlk8(P)^.FC88:=TBitmap.Create;
 PBlk8(P)^.F180:=TBitmap.Create;
 PBlk8(P)^.F184:=TBitmap.Create;
 PBlk8(P)^.F188:=TBitmap.Create;
 PBlk8(P)^.F18C:=TBitmap.Create;
 TBitmap(PBlk8(P)^.FC88).LoadFromFile(PString8(@MAP.G4F98)^+'highscor.bmp');
 TBitmap(PBlk8(P)^.F180).LoadFromFile(PString8(@MAP.G4F98)^+'highbu.bmp');
 TBitmap(PBlk8(P)^.F184).LoadFromFile(PString8(@MAP.G4F98)^+'highbupr.bmp');
 TBitmap(PBlk8(P)^.F188).LoadFromFile(PString8(@MAP.G4F98)^+'strakn.bmp');
 TBitmap(PBlk8(P)^.F18C).LoadFromFile(PString8(@MAP.G4F98)^+'straknpr.bmp');
 InitButton.Invoke(@PBlk8(P)^.F180,@PBlk8(P)^.F184,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[1],9,528,265,
  100,20,Ofs(VClose),@PScoreBytes8(P)^[$190]);
 InitButton.Invoke(@MAP.ShutdownObjects[0],@MAP.ShutdownObjects[1],'',9,0,0,16,16,Ofs(VBack),@PScoreBytes8(P)^[$2A6]);
 InitButton.Invoke(@PBlk8(P)^.F180,@PBlk8(P)^.F184,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[2],9,421,265,
  100,20,Ofs(VClear),@PScoreBytes8(P)^[$3BC]);
 InitToggle.Invoke(@PBlk8(P)^.F188,@PBlk8(P)^.F18C,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[4],0,9,10,8,
  237,160,16,Ofs(V0),@PScoreBytes8(P)^[$4D2]);
 InitToggle.Invoke(@PBlk8(P)^.F188,@PBlk8(P)^.F18C,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[5],0,9,10,8,
  257,160,16,Ofs(V1),@PScoreBytes8(P)^[$5EC]);
 InitToggle.Invoke(@PBlk8(P)^.F188,@PBlk8(P)^.F18C,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[6],0,9,10,8,
  277,160,16,Ofs(V2),@PScoreBytes8(P)^[$706]);
 InitToggle.Invoke(@PBlk8(P)^.F188,@PBlk8(P)^.F18C,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[7],0,9,10,
  192,237,160,16,Ofs(V3),@PScoreBytes8(P)^[$820]);
 InitToggle.Invoke(@PBlk8(P)^.F188,@PBlk8(P)^.F18C,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[8],0,9,10,
  192,257,160,16,Ofs(V4),@PScoreBytes8(P)^[$93A]);
 InitToggle.Invoke(@PBlk8(P)^.F188,@PBlk8(P)^.F18C,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[9],0,9,10,
  192,277,160,16,Ofs(V5),@PScoreBytes8(P)^[$A54]);
 InitToggle.Invoke(@PBlk8(P)^.F188,@PBlk8(P)^.F18C,PFileRows8(PPointer8(@MAP.Pad1751[1])^)^[10],0,9,10,
  392,237,160,16,Ofs(V6),@PScoreBytes8(P)^[$B6E]);
 TForm(P).Height:=300;TForm(P).Width:=640;
 TImage(POuter8(P)^.F17C).Height:=300;
 TImage(POuter8(P)^.F17C).Width:=640;
 TImage(POuter8(P)^.F17C).Top:=0;
 TImage(POuter8(P)^.F17C).Left:=0;
 TForm(P).Top:=(Integer(MAP.W54FE)-TForm(P).Height) div 2;
 TForm(P).Left:=(Integer(MAP.W54FC)-TForm(P).Width) div 2;
 case DataVal.G006E of
  0:begin
   PScoreBytes8(P)^[$C7D]:=1;
   PScrollVmt8(@PScoreBytes8(P)^[$B6E])^.Reserved08;
  end;
  1:begin
   PScoreBytes8(P)^[$5E1]:=1;
   PScrollVmt8(@PScoreBytes8(P)^[$4D2])^.Reserved08;
  end;
  2:begin
   PScoreBytes8(P)^[$6FB]:=1;
   PScrollVmt8(@PScoreBytes8(P)^[$5EC])^.Reserved08;
  end;
  3:begin
   PScoreBytes8(P)^[$815]:=1;
   PScrollVmt8(@PScoreBytes8(P)^[$706])^.Reserved08;
  end;
  4:begin
   PScoreBytes8(P)^[$92F]:=1;
   PScrollVmt8(@PScoreBytes8(P)^[$820])^.Reserved08;
  end;
  5:begin
   PScoreBytes8(P)^[$A49]:=1;
   PScrollVmt8(@PScoreBytes8(P)^[$93A])^.Reserved08;
  end;
  6:begin
   PScoreBytes8(P)^[$B63]:=1;
   PScrollVmt8(@PScoreBytes8(P)^[$A54])^.Reserved08;
  end;
 end;
end;

{ ADDRESS: MAIN 0x0008310a }
procedure Proc8_310A(P: PBlk8);
begin
  TObject(P^.FC88).Free;
  TObject(P^.F180).Free;
  TObject(P^.F184).Free;
  TObject(P^.F188).Free;
  TObject(P^.F18C).Free;
end;

{ ADDRESS: MAIN 0x0008315c }
procedure Proc8_315C(A0, A1: Word);
begin
  FreeMem(PPointer8(@MAP.Pad1751[1])^, $1000);
  FreeMem(PPointer8(@MAP.Pad174C)^, $1252);
end;

{ ADDRESS: MAIN 0x00083183 }
procedure Proc8_3183(P: Pointer);
begin
  GetMem(PPointer8(@MAP.Pad1751[1])^, $1000);
  GetMem(PPointer8(@MAP.Pad174C)^, $1252);
  Proc8_284C(@PByte8(P)^);
  Proc8_24A8(@PByte8(P)^);
end;

procedure Proc8_31BC(A0, A1, A2: Word; A3: Byte; A4, A5: Word; var A6: TObs31BC);
begin
  if ((A3 and 8) <> 0)
     and (A6.Items[0].Disp^.H1C(A4, A5, A6.F17C, @A6.Items[0])
          or A6.Items[1].Disp^.H1C(A4, A5, A6.F17C, @A6.Items[1])
          or A6.Items[2].Disp^.H1C(A4, A5, A6.F17C, @A6.Items[2])
          or Proc24_0666(A4, A5, A6.F17C, @A6.Cells[0])
          or Proc24_0666(A4, A5, A6.F17C, @A6.Cells[1])
          or Proc24_0666(A4, A5, A6.F17C, @A6.Cells[2])
          or Proc24_0666(A4, A5, A6.F17C, @A6.Cells[3])
          or Proc24_0666(A4, A5, A6.F17C, @A6.Cells[4])
          or Proc24_0666(A4, A5, A6.F17C, @A6.Cells[5])
          or Proc24_0666(A4, A5, A6.F17C, @A6.Cells[6])) then
    Far22C6(A6.F17C^);
end;

procedure Proc8_3347(A0, A1, A2, A3, A4, A5: Word; P: POuter8);
label Tail, Done;
begin
  if P^.Items[0].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[0]) <> 0 then goto Tail;
  if P^.Items[1].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[1]) <> 0 then goto Tail;
  if P^.Items[2].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[2]) = 0 then goto Done;
Tail:
  Far22C6(P^.F17C^);
Done:
end;

{ ADDRESS: MAIN 0x000834af }
procedure Proc8_34AF(P: PRec8);
var
  I: ShortInt;
  F: Text;
  S: string;
begin
  {$I-}
  Assign(F, PString8(@MAP.AuktionTxt)^ + 'WasNun.txt');
  Reset(F);
  for I := 0 to 3 do begin
    ReadLn(F, S);
    PGrid8(P^.Buf)^[I] := S;
  end;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x0008355f }
procedure Proc8_355F(P:PRec8);
type
 TVmt=packed record Size:Word;Neg:Integer;Parent:Pointer;Slots:array[0..4]of Pointer;end;
 TCtor=procedure(B,O:Pointer;T,L,H,W:Integer;Vmt:Word;Self:Pointer);
 TBinding=packed record case Byte of 0:(Code:Pointer);1:(Invoke:TCtor);end;
const
 Vmt:TVmt=(Size:$17;Neg:-$17;Parent:nil;
  Slots:(@SEG24.TControl24.Slot08,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @SEG24.TPercent24.Slot14,@SEG24.TControl24.Slot18));
 Init:TBinding=(Code:@SEG24.TPercent24.Proc24_0181);
begin
 GetMem(P^.Buf,$400);
 Proc8_34AF(@P^);
 P^.P286:=TBitmap.Create;
 P^.Bitmap28A:=TBitmap.Create;
 P^.Bitmap28E:=TBitmap.Create;
 TBitmap(P^.P286).LoadFromFile(PString8(@MAP.G4F98)^+'WasNun.bmp');
 TBitmap(P^.Bitmap28A).LoadFromFile(PString8(@MAP.G4F98)^+'Prozent.bmp');
 TBitmap(P^.Bitmap28E).LoadFromFile(PString8(@MAP.G4F98)^+'Prozentp.bmp');
 Init.Invoke(@P^.Bitmap28A,@P^.Bitmap28E,50,60,100,20,Ofs(Vmt),@P^.Sub292);
 P^.F182:='';
 P^.W180:=0;
 with TImage(P^.F17C) do begin Height:=100;Width:=200;Top:=0;Left:=0;end;
 TForm(P).Height:=TImage(P^.F17C).Height;
 TForm(P).Width:=TImage(P^.F17C).Width;
 TForm(P).Top:=(Integer(MAP.W54FE)-TForm(P).Height) div 2;
 TForm(P).Left:=(Integer(MAP.W54FC)-TForm(P).Width) div 2;
end;

{ ADDRESS: MAIN 0x0008372c }
procedure Proc8_372C(P: PRec8);
begin
  Far19C(P^.Buf, $400);
end;

{ ADDRESS: MAIN 0x00083748 }
procedure Proc8_3748(A0: ShortInt; A1: PRec8);
begin
  Proc8_37D8(PGrid8(A1^.Buf)^[A0], 0, A1);
end;

{ ADDRESS: MAIN 0x0008376e }
procedure Proc8_376E(A0: Word; A1: Pointer);
begin
end;

{ ADDRESS: MAIN 0x000837d8 }
procedure Proc8_37D8(A0: string; A1: Word; A2: PRec8);
begin
  A2^.W180 := A1;
  Far15E7(@A0, @A2^.F182, $FF);
  Far1B39(Far0E60(0, 0, A2^.P286, A2^.F17C^));
  A2^.L2A5 := A2^.W180;
  A2^.Sub292.Disp^.H14(A2^.F17C, @A2^.Sub292);
  Proc6_23D3(A2^.F17C, 9, 0, $15, A2^.W22, 1, 1, A2^.F182);
  Far22C6(A2^.F17C^);
end;

procedure Far15E7(A0, A1: Pointer; A2: Word);
begin
end;

function Far0E60(A0, A1: Word; A2: Pointer; var A3): Pointer;
begin
end;

procedure Far1B39(A0: Pointer);
begin
end;

{ ADDRESS: MAIN 0x000838a1 }
procedure Proc8_38A1(P: PRec8);
begin
 Proc8_355F(@P^);
 TImage(P^.F17C).Canvas.Draw(0,0,TBitmap(P^.P286));
 PScrollVmt8(@P^.Sub292)^.Show(Pointer(P^.F17C));
 Proc8_37D8('',0,@P^);
 TForm(P).Show;
end;

{ ADDRESS: MAIN 0x0008390f }
procedure Proc8_390F(P: PRec8);
begin
  Far56CE(P);
  Proc8_372C(P);
end;

{ ADDRESS: MAIN 0x00083a45 }
procedure Proc8_3A45(P:Pointer);
var SourceDC,DestDC:Word;
begin
 DATWIN.Proc4_24A0;
 PObj8(PPointer8(@MAP.TileAnchorB[$FC])^)^.Probe;
 DATEN.Proc2_2970(11);
 TForm(P).ClientHeight:=210;
 TForm(P).ClientWidth:=350;
 TForm(P).Top:=Integer(MAP.W54FE) div 2-105;
 TForm(P).Left:=Integer(MAP.W54FC) div 2-175;
 PBitmapForm8(P)^.Image.Top:=0;
 PBitmapForm8(P)^.Image.Left:=0;
 PBitmapForm8(P)^.Image.Height:=210;
 PBitmapForm8(P)^.Image.Width:=350;
 PBitmapForm8(P)^.Bitmap:=TBitmap.Create;
 PBitmapForm8(P)^.Bitmap.LoadFromFile(PString8(@MAP.G4F98)^+'Pause1.BMP');
 SourceDC:=PBitmapForm8(P)^.Bitmap.Canvas.Handle;
 DestDC:=PBitmapForm8(P)^.Image.Canvas.Handle;
 WinProcs.BitBlt(DestDC,0,0,TForm(P).ClientWidth,TForm(P).ClientHeight,SourceDC,0,0,$00CC0020);
 TForm(P).Show;
end;

{ ADDRESS: MAIN 0x00083bac }
procedure Proc8_3BAC(A0: Pointer);
begin
  TForm(A0).Hide;
  DATEN.Proc2_2ADE(1);
  DATEN.Proc2_29CC;
  TObject(PBlk8(A0)^.F180).Free;
  TWinControl(MAP.P6532).SetFocus;
  DATWIN.Proc4_24B7;
  TForm(A0).Close;
end;

procedure Proc8_3BF4(A0, A1: Word; P: Pointer);
begin
  Proc8_3BAC(P);
end;

procedure Proc8_3C05(A0, A1, A2, A3, A4: Word; P: Pointer);
begin
  Proc8_3BAC(P);
end;

procedure Proc8_3C16(A0, A1: Word; P: PByte8; A4, A5: Word);
begin
  P^ := 2;
end;

{ ADDRESS: MAIN 0x00083d02 }
procedure Proc8_3D02(P: PBitmapForm8);
begin
 P^.Bitmap:=TBitmap.Create;
 P^.Bitmap.LoadFromFile(PString8(@MAP.G4F98)^ + 'Help.bmp');
 with P^.Image do begin
  Top:=0;
  Left:=0;
  Width:=150;
  Height:=16;
 end;
 TForm(P).Width:=150;
 TForm(P).Height:=0;
 TForm(P).Show;
end;

{ ADDRESS: MAIN 0x00083db1 }
procedure Proc8_3DB1(P: PBlk8);
begin
  TObject(P^.F180).Free;
end;

{ ADDRESS: MAIN 0x00083dc7 }
procedure Proc8_3DC7(X,Y:Integer;Kind:ShortInt;P:Pointer);
begin
 if (TForm(P).Height=0) or (PBitmapForm8(P)^.Flag<>Kind) then begin
 PBitmapForm8(P)^.Flag:=Kind;
 PBitmapForm8(P)^.Image.Canvas.Draw(0,0,PBitmapForm8(P)^.Bitmap);
 GFX.Proc6_23D3(POuter8(P)^.F17C,9,0,1,150,1,1,PTipRows8(DATWIN.P737A)^[Kind]);
 TForm(P).Top:=Integer(GFX.Proc6_0F53(LongInt(Y),LongInt(Integer(MAP.W54FE)-16)));
 TForm(P).Left:=Integer(GFX.Proc6_0F53(LongInt(X),LongInt(Integer(MAP.W54FC)-TForm(P).Width)));
 TForm(P).Enabled:=False;
 TForm(P).Height:=16;
 TControl(P).BringToFront;
 end;
 PWord8(@DataVal.Pair009C)^:=10;
end;

procedure TScrollVmt8.Reserved08;
begin
end;

procedure TScrollVmt8.Show;
begin
end;

procedure TScrollVmt8.Reserved10;
begin
end;

procedure TScrollVmt8.Draw;
begin
end;

procedure TScrollVmt8.SetImage;
begin
end;

procedure TObj8.Probe;
begin
  if W24 <> 0 then
    Far17E1(0, Self);
end;

{ ADDRESS: MAIN 0x000812be }
procedure TDateimenue.FormShow;
type
 TVmt5=packed record Size:Word;Neg:Integer;Parent:Pointer;Slots:array[0..4]of Pointer;end;
 TVmt7=packed record Size:Word;Neg:Integer;Parent:Pointer;Slots:array[0..6]of Pointer;end;
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;
 TListCtor=procedure(B:Pointer;A,B1,C,T,L,H,W:Integer;Vmt:Word;R:Pointer);
 TButtonCtor=procedure(N,P:Pointer;S:string;A:Word;T,L,H,W:Integer;Vmt:Word;R:Pointer);
 TTextCtor=procedure(Cap:Byte;S:string;A,B:Word;T,L,H,W:Integer;Vmt:Word;R:Pointer);
 TListBinding=packed record case Byte of 0:(Code:Pointer);1:(Invoke:TListCtor);end;
 TButtonBinding=packed record case Byte of 0:(Code:Pointer);1:(Invoke:TButtonCtor);end;
 TTextBinding=packed record case Byte of 0:(Code:Pointer);1:(Invoke:TTextCtor);end;
const
 VScroll:TVmt7=(Size:$21;Neg:-$21;Parent:nil;
  Slots:(@Proc8_0180,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_1838,@SEG24.TControl24.Slot18,@Proc2_1919,@Proc8_0192));
 VDown:TVmt7=(Size:$116;Neg:-$116;Parent:nil;
  Slots:(@Proc8_0286,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_1432,@SEG24.TControl24.Slot18,@Proc2_14C1,@Proc2_14F7));
 VUp:TVmt7=(Size:$116;Neg:-$116;Parent:nil;
  Slots:(@Proc8_0244,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_1432,@SEG24.TControl24.Slot18,@Proc2_14C1,@Proc2_14F7));
 VText:TVmt5=(Size:$113;Neg:-$113;Parent:nil;
  Slots:(@Proc8_02C8,@SEG24.TControl24.Slot0C,@SEG24.TControl24.Slot10,
   @Proc2_172F,@SEG24.TControl24.Slot18));
 InitList:TListBinding=(Code:@SEG24.TList24.Proc24_0316);
 InitButton:TButtonBinding=(Code:@SEG24.TButton24.Proc24_083B);
 InitText:TTextBinding=(Code:@SEG24.TText24.Proc24_1930);
var SourceDC,DestDC:Word;
begin
  DATWIN.Proc4_24A0;
  PObj8(PPointer8(@MAP.TileAnchorB[$FC])^)^.Probe;
  DATEN.Proc2_2970(2);
  TForm(PPointer8(@MAP.Pad6600)^).ClientWidth:=PMenuBounds8(@DataVal.Data1800_0000[$12])^[0].F04+1;
  TForm(PPointer8(@MAP.Pad6600)^).ClientHeight:=PMenuBounds8(@DataVal.Data1800_0000[$12])^[0].F06+1;
  TImage(POuter8(Self)^.F17C).Top:=0;
  TImage(POuter8(Self)^.F17C).Left:=0;
  TImage(POuter8(Self)^.F17C).Width:=PMenuBounds8(@DataVal.Data1800_0000[$12])^[0].F04+1;
  TImage(POuter8(Self)^.F17C).Height:=PMenuBounds8(@DataVal.Data1800_0000[$12])^[0].F06+1;
  PPointer8(@MAP.Pad6600[4])^:=TBitmap.Create;
  TBitmap(PPointer8(@MAP.Pad6600[4])^).LoadFromFile(PString8(@MAP.G4F98)^+'datwin1c.BMP');
  SourceDC:=TBitmap(PPointer8(@MAP.Pad6600[4])^).Canvas.Handle;
  DestDC:=TImage(POuter8(Self)^.F17C).Canvas.Handle;
  WinProcs.BitBlt(DestDC,0,0,TForm(PPointer8(@MAP.Pad6600)^).ClientWidth,
   TForm(PPointer8(@MAP.Pad6600)^).ClientHeight,SourceDC,0,0,$00CC0020);
  Proc8_11F2(@POuter8(Self)^);
  InitList.Invoke(@MAP.ShutdownObjects[4],9,10,15,97,46,96,108,Ofs(VScroll),@PDate8(Self)^.Scroll);
  InitButton.Invoke(@MAP.ShutdownObjects[5],@MAP.ShutdownObjects[6],'',9,130,159,28,17,Ofs(VDown),@PBytes(Self)^[$3CA]);
  InitButton.Invoke(@MAP.ShutdownObjects[7],@MAP.ShutdownObjects[8],'',9,130,25,28,17,Ofs(VUp),@PBytes(Self)^[$2B4]);
  InitText.Invoke(8,'',9,11,8,90,79,19,Ofs(VText),@PBytes(Self)^[$180]);
  PScrollVmt8(@PBytes(Self)^[$180])^.Show(POuter8(Self)^.F17C);
  MAP.Pad6600[16]:=0;
  Proc8_1175(@PDate8(Self)^);
  PScrollVmt8(@PDate8(Self)^.Scroll)^.Show(POuter8(Self)^.F17C);
  PScrollVmt8(@PBytes(Self)^[$2B4])^.Show(POuter8(Self)^.F17C);
  PScrollVmt8(@PBytes(Self)^[$3CA])^.Show(POuter8(Self)^.F17C);
  DATEN.Proc2_2ADE(0);
  TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00081525 }
procedure TDateimenue.FormHide;
begin
  SEG24.TList24(PDate8(Self)^.Scroll).Proc24_039D;
  TObject(PPointer8(@MAP.Pad6600[4])^).Free;
  DATEN.Proc2_29CC;
end;

{ ADDRESS: MAIN 0x0008073c }
procedure TDateimenue.DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;TWords8=array[0..1]of Word;PWords8=^TWords8;
 PList8=^TList24;PButton8=^TButton24;begin
  if Button = mbLeft then
    if Proc8_02DA(X, Y, $1) then
    begin
      MAP.Pad6600[9] := $1;
      Proc8_05A4($1, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc8_02DA(X, Y, $12) then
    begin
      MAP.Pad6600[9] := $12;
      Proc8_05A4($11, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc8_02DA(X, Y, $14) then
    begin
      MAP.Pad6600[9] := $14;
      Proc8_05A4($13, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc8_02DA(X, Y, $10) then
    begin
      MAP.Pad6600[9] := $10;
      Proc8_05A4($F, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc8_02DA(X, Y, $9) then
    begin
      MAP.Pad6600[9] := $9;
      Proc8_05A4($8, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc8_02DA(X, Y, $B) then
    begin
      MAP.Pad6600[9] := $B;
      Proc8_05A4($A, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc8_02DA(X, Y, $E) then
    begin
      MAP.Pad6600[9] := $E;
      Proc8_05A4($D, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6(8);
    end
    else if Proc8_02DA(X, Y, 2) then
    begin
      MAP.Pad6600[9] := 2;
      WinProcs.GetCursorPos(TPoint(MAP.P6046));
      TPoint(MAP.P6046).X := TPoint(MAP.P6046).X - TForm(PPointer8(@MAP.Pad6600)^).Left;
      TPoint(MAP.P6046).Y := TPoint(MAP.P6046).Y - TForm(PPointer8(@MAP.Pad6600)^).Top;
      TForm(PPointer8(@MAP.Pad6600)^).ClientHeight := $10;
    end;
  if PList8(@PDate8(Self)^.Scroll)^.Slot20(X, Y, Byte(Shift), PWords8(@POuter8(Self)^.F17C)^[1],
      PWords8(@POuter8(Self)^.F17C)^[0])
    or SEG24.Proc24_1C1B(X, Y, POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180])
    or PButton8(@PBytes(Self)^[$3CA])^.Slot1C(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.Slot1C(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x000809ca }
procedure TDateimenue.DateimenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
end;

{ ADDRESS: MAIN 0x00080a4c }
procedure TDateimenue.DateimenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;TWords8=array[0..1]of Word;PWords8=^TWords8;
 PList8=^TList24;PButton8=^TButton24;begin
  if Button = mbLeft then
  begin
    if MAP.Pad6600[9] = $1 then
    begin
      Proc8_04D9($1, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $1) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        DATWIN.Proc4_24B7;
      end;
    end
    else if MAP.Pad6600[9] = $12 then
    begin
      Proc8_04D9($11, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $12) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        DATWIN.Proc4_24B7;
      end;
    end
    else if MAP.Pad6600[9] = $14 then
    begin
      Proc8_04D9($13, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $14) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        DATWIN.Proc4_24B7;
      end;
    end
    else if MAP.Pad6600[9] = $10 then
    begin
      Proc8_04D9($F, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $10) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        TForm(MAP.P6612).Show;
      end;
    end
    else if MAP.Pad6600[9] = $9 then
    begin
      Proc8_04D9($8, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $9) then Proc8_0F27(@PByte8(Pointer(Self))^);
      MAP.Pad6600[8] := 0;
    end
    else if MAP.Pad6600[9] = $B then
    begin
      Proc8_04D9($A, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $B) then Proc8_0E03(@PByte8(Pointer(Self))^);
      MAP.Pad6600[8] := 1;
    end
    else if MAP.Pad6600[9] = $E then
    begin
      Proc8_04D9($D, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $E) then DATEN.Proc2_25DC;
    end
    else if MAP.Pad6600[9] = 2 then
      TForm(PPointer8(@MAP.Pad6600)^).ClientHeight :=
        PMenuBounds8(@DataVal.Data1800_0000[$12])^[0].F06 + 1;
    MAP.Pad6600[9] := 0;
  end;
  if PButton8(@PBytes(Self)^[$3CA])^.Slot20(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.Slot20(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00080cd3 }
procedure TDateimenue.EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = $0D then begin
    if MAP.Pad6600[8] = 1 then
      Proc8_0E03(@PByte8(Pointer(Self))^)
    else if MAP.Pad6600[8] = 0 then
      Proc8_0F27(@PByte8(Pointer(Self))^);
    Key := $FF;
  end;
end;

{ ADDRESS: MAIN 0x00081572 }
procedure TDateimenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;PInt8=^Integer;begin
  if SEG24.Proc24_19D7(Key, Byte(Shift), POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180]) then
    TImage(POuter8(Self)^.F17C).Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $20:
        begin
          Hide;
          DATWIN.Proc4_24B7;
        end;
      $0D:
        begin
          PBytes(Self)^[$18F] := 1;
          PScrollVmt8(@PBytes(Self)^[$180])^.SetImage(POuter8(Self)^.F17C, @MAP.Pad6600[4]);
          PScrollVmt8(@PBytes(Self)^[$180])^.Draw(POuter8(Self)^.F17C);
        end;
      $4C: Proc8_0F27(@PByte8(Pointer(Self))^);
      $53: Proc8_0E03(@PByte8(Pointer(Self))^);
      $51:
        begin
          Hide;
          TForm(MAP.P6612).Show;
        end;
      $4E: DATEN.Proc2_25DC;
      $26:
        with PDate8(PPointer8(@MAP.Pad6600)^)^.Scroll do
          if Integer(Pad1B) > 1 then
          begin
            Dec(Pad1B);
            if Integer(Pad1B) < Position then Dec(Position);
            PScrollVmt8(@Pad0[0])^.Draw(POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
          end;
      $28:
        with PDate8(PPointer8(@MAP.Pad6600)^)^.Scroll do
          if Integer(Pad1B) < Count then
          begin
            Inc(Pad1B);
            if Position + PInt8(@Pad0[$15])^ <= Integer(Pad1B) then Inc(Position);
            PScrollVmt8(@Pad0[0])^.Draw(POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = $73) then
  begin
    Key := $FF;
    Hide;
    DATWIN.Proc4_24B7;
  end;
  TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00083bf4 }
procedure TPauseform.PausebildClick(Sender: TObject);
begin
  Proc8_3BAC(Self);
end;

{ ADDRESS: MAIN 0x00083c05 }
procedure TPauseform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Proc8_3BAC(Self);
end;

{ ADDRESS: MAIN 0x00083c16 }
procedure TPauseform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

{ ADDRESS: MAIN 0x000831bc }
procedure Thighscoreform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
end;

{ ADDRESS: MAIN 0x00083347 }
procedure Thighscoreform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
end;
{ Synthetic CallersInit8 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
