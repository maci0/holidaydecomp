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

uses WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, SEG24;

type
  THighScoreCategory1Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory3Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory4Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory5Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory6Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory0Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreBackButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreClearButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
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
  PScroll8=^TScroll8;
  TDateText8=packed record Pad0:array[0..$190]of Byte;Text:string;end;
  PDateText8=^TDateText8;
  { Unconstructed callback view; the native manual VMT supplies this method. }
  TFileListCallback = object(SEG24.TBitmapList)
    function HandleFileListPointerEvent(PointerX,PointerY:Word; ShiftState:Byte; C:Pointer):Boolean;
  end;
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

procedure Far22C6(var A0);
procedure Far56CE(A0: Pointer);
procedure Far20C4(A0: Pointer);
procedure Far17E1(A0: Word; A1: TObj8);
procedure Far19C(A0: Pointer; A1: Word);
procedure Proc8_0180(A0, A1: Word);
procedure Proc8_0244(A0, A1: Word);
procedure Proc8_0286(A0, A1: Word);
procedure Proc8_02C8(A0, A1: Word);
procedure Proc8_0327(I: ShortInt; P: POuter8);
procedure Proc8_03E5(I: ShortInt; S: string; P: POuter8);
procedure Proc8_0460(I: ShortInt; S: string; P: POuter8);
procedure Proc8_04D9(I: ShortInt; P: POuter8);
procedure Proc8_05A4(I: ShortInt; P: POuter8);
procedure Proc8_073C(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc8_0A4C(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc8_0CD3(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc8_0E03(var P: TDateText8);
procedure Proc8_0F27(var P: TDate8);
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
procedure Proc8_1BDF(S0, S1, S2: string; Score: LongInt; P: Pointer);
procedure RedrawHighScoreRows(Window: Pointer);
procedure Proc8_24A8(P: Pointer);
procedure Proc8_2517(P: Pointer);
procedure Proc8_2579(var P:TBlk8);
procedure Proc8_284C(P: Pointer);
procedure InitializeHighScoreWindow(var Window:TBlk8);
procedure Proc8_310A(P: PBlk8);
procedure Proc8_315C(P: Pointer);
procedure Proc8_3183(P: Pointer);
procedure Proc8_34AF(P: PRec8);
procedure Proc8_355F(var P: TRec8);
procedure Proc8_372C(P: PRec8);
procedure Proc8_3748(A0: ShortInt; A1: PRec8);
procedure Proc8_376E(A0: Word; A1: Pointer);
procedure Proc8_37D8(A0: string; A1: Word; var A2: TRec8);
procedure Far15E7(A0, A1: Pointer; A2: Word);
function Far0E60(A0, A1: Word; A2: Pointer; var A3): Pointer;
procedure Far1B39(A0: Pointer);
procedure Proc8_38A1(var P: TRec8);
procedure Proc8_390F(P: PRec8);
procedure Proc8_3A45(P: Pointer);
procedure Proc8_3BAC(A0: Pointer);
procedure Proc8_3BF4(A0, A1: Word; P: Pointer);
procedure Proc8_3C05(A0, A1, A2, A3, A4: Word; P: Pointer);
procedure Proc8_3C16(A0, A1: Word; P: PByte8; A4, A5: Word);
procedure Proc8_3D02(P: PBitmapForm8);
procedure Proc8_3DB1(P: PBlk8);
procedure Proc8_3DC7(X, Y: Integer; Kind: ShortInt; var P: TBitmapForm8);
procedure Proc8_3EAD(const P:TControl);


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

uses DATWIN, GFX, HAUS, SOUND, MAP, DataVal, WinProcs, Dialogs, BACKGROU;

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
  Proc8_0F27(PDate8(PPointer8(@MAP.Pad6600)^)^);
end;

{ ADDRESS: MAIN 0x00080192 }
function TFileListCallback.HandleFileListPointerEvent(PointerX,PointerY:Word; ShiftState:Byte; C:Pointer):Boolean;
var R:TScroll8 absolute Self;
begin
 if inherited HandlePointerEvent(PointerX,PointerY,ShiftState,C) then begin
  HandleFileListPointerEvent:=True;
  if (Integer(R.Pad1B)<=R.Count) and (Integer(R.Pad1B)>=1) then
   PDateText8(PPointer8(@MAP.Pad6600)^)^.Text:=
    R.Rows^[Integer(R.Pad1B)];
  PScrollVmt8(@PDateText8(PPointer8(@MAP.Pad6600)^)^.Pad0[$180])^.SetImage(
   POuter8(PPointer8(@MAP.Pad6600)^)^.F17C,@MAP.Pad6600[4]);
  PScrollVmt8(@PDateText8(PPointer8(@MAP.Pad6600)^)^.Pad0[$180])^.Draw(
   POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
 end else HandleFileListPointerEvent:=False;
end;

{ ADDRESS: MAIN 0x00080244 }
procedure Proc8_0244;
begin
 with PDate8(PPointer8(@MAP.Pad6600)^)^.Scroll do begin
  if SEG24.PBitmapList(@Pad0[0])^.CanScrollBackward then begin
   Dec(Position);
   PScrollVmt8(@Pad0[0])^.Draw(Pointer(PBitmapForm8(PPointer8(@MAP.Pad6600)^)^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x00080286 }
procedure Proc8_0286;
begin
 with PDate8(PPointer8(@MAP.Pad6600)^)^.Scroll do begin
  if SEG24.PBitmapList(@Pad0[0])^.CanScrollForward then begin
   Inc(Position);
   PScrollVmt8(@Pad0[0])^.Draw(Pointer(PBitmapForm8(PPointer8(@MAP.Pad6600)^)^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x000802c8 }
procedure Proc8_02C8;
begin
  Proc8_0E03(PDateText8(PPointer8(@MAP.Pad6600)^)^);
end;

{$F-}
{ ADDRESS: MAIN 0x000802da }
function Proc8_02DA(First, Second: Integer; I: ShortInt): Boolean;
begin
 Proc8_02DA := GFX.PointWithinBounds(First, Second,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F00,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F02,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F04,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F06);
end;
{$F+}

{ ADDRESS: MAIN 0x00080327 }
procedure Proc8_0327(I: ShortInt; P: POuter8);
var SourceDC,DestDC:Word;
begin
 SourceDC:=TBitmap(PPointer8(@MAP.Pad6600[4])^).Canvas.Handle;
 DestDC:=TImage(P^.F17C).Canvas.Handle;
 WinProcs.BitBlt(DestDC,PMenuBounds8(@DataVal.Data1812[$0])^[I].F00,PMenuBounds8(@DataVal.Data1812[$0])^[I].F02,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F04-PMenuBounds8(@DataVal.Data1812[$0])^[I].F00+1,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F06-PMenuBounds8(@DataVal.Data1812[$0])^[I].F02+1,
  SourceDC,PMenuBounds8(@DataVal.Data1812[$0])^[I].F00,PMenuBounds8(@DataVal.Data1812[$0])^[I].F02,$00CC0020);
end;

{ ADDRESS: MAIN 0x000803e5 }
procedure Proc8_03E5(I: ShortInt; S: string; P: POuter8);
begin
 DrawBitmapText(P^.F17C,9,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F00+3,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F02+2,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F04-PMenuBounds8(@DataVal.Data1812[$0])^[I].F00,
  1,1,S);
end;

{ ADDRESS: MAIN 0x00080460 }
procedure Proc8_0460(I: ShortInt; S: string; P: POuter8);
begin
 DrawBitmapText(P^.F17C,9,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F00+2,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F02+1,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F04-PMenuBounds8(@DataVal.Data1812[$0])^[I].F00,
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
 WinProcs.BitBlt(DestDC,PMenuBounds8(@DataVal.Data1812[$0])^[I].F00,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F02,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F04-PMenuBounds8(@DataVal.Data1812[$0])^[I].F00+1,
  PMenuBounds8(@DataVal.Data1812[$0])^[I].F06-PMenuBounds8(@DataVal.Data1812[$0])^[I].F02+1,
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

procedure Proc8_0A4C;
begin
end;

procedure Proc8_0CD3;
begin
end;

{ ADDRESS: MAIN 0x00080e03 }
procedure Proc8_0E03(var P:TDateText8);
begin
 if P.Pad0[$18F]<>0 then begin
  if Proc8_0D0F(P.Text) then begin
   Screen.Cursor:=-11;
   HAUS.Proc9_2BAE(PString8(@MAP.TileAnchorA[$2C])^+P.Text+'.map');
   MAP.Pad6600[16]:=0;
   PScrollVmt8(@PDate8(@P)^.Scroll)^.SetImage(POuter8(@P)^.F17C,@MAP.Pad6600[4]);
   Proc8_1175(@PDate8(@P)^);
   PScrollVmt8(@PDate8(@P)^.Scroll)^.Draw(POuter8(@P)^.F17C);
   Screen.Cursor:=0;
  end else MessageDlg('Dateiname ung'#252'ltig',mtError,[mbOK],0);
 end else begin
  P.Pad0[$18F]:=1;
  PScrollVmt8(@P.Pad0[$180])^.SetImage(POuter8(@P)^.F17C,@MAP.Pad6600[4]);
  PScrollVmt8(@P.Pad0[$180])^.Draw(POuter8(@P)^.F17C);
 end;
 TImage(POuter8(@P)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00080f27 }
procedure Proc8_0F27(var P:TDate8);
begin
 if (Integer(P.Scroll.Pad1B)<=P.Scroll.Count) and
    (Integer(P.Scroll.Pad1B)>=1) then begin
  Screen.Cursor:=-11;
  DATEN.Proc2_26EA;
  HAUS.Proc9_2A19(PString8(@MAP.TileAnchorA[$2C])^+
    P.Scroll.Rows^[Integer(P.Scroll.Pad1B)]+'.map');
  Screen.Cursor:=0;
  DATEN.Proc2_26FA;
  TControl(@P).BringToFront;
 end;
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
 DrawBitmapText(P^.F17C,1,PMenuBounds8(@DataVal.Data1812[$0])^[2].F00,
  PMenuBounds8(@DataVal.Data1812[$0])^[2].F02+1,
  PMenuBounds8(@DataVal.Data1812[$0])^[2].F04-PMenuBounds8(@DataVal.Data1812[$0])^[2].F00,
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
  TControl(PPointer8(@MAP.Pad1751[4])^).Enabled := True;
  if P^.BC8C <> 0 then begin
    P^.BC8C := 0;
    TControl(PPointer8(@MAP.Pad6ED4[8])^).Enabled := True;
  end;
  TControl(G6EE0).Enabled := False;
  TForm(Pointer(P)).Hide;
end;

{ ADDRESS: MAIN 0x00081ba5 }
procedure THighScoreBackButton.Activate;
begin
  Proc8_1B5C(PBlk8(@PByte8(G6EE0)^));
  Proc8_310A(PBlk8(@PByte8(G6EE0)^));
end;

{ ADDRESS: MAIN 0x00081bc2 }
procedure THighScoreCloseButton.Activate;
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
procedure THighScoreClearButton.Activate;
var I: Integer;
begin
  for I := 0 to 9 do begin
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].L2A := 0;
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F00 := '';
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F15 := '';
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F2E := '';
  end;
  Proc8_2517(@PByte8(G6EE0)^);
  RedrawHighScoreRows(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x00081d49 }
procedure RedrawHighScoreRows(Window:Pointer);
var ReservedDC:Word; RowIndex:Integer;
begin
 WinProcs.BitBlt(TImage(POuter8(Window)^.F17C).Canvas.Handle,0,$30,$280,$A0,
  TBitmap(PBlk8(Window)^.FC88).Canvas.Handle,0,$30,$00CC0020);
 for RowIndex:=0 to 9 do begin
  if RowIndex<>9 then GFX.DrawBitmapText(POuter8(Window)^.F17C,9,0,RowIndex*16+$30,$80,0,1,IntToStr(RowIndex+1))
  else GFX.DrawBitmapText(POuter8(Window)^.F17C,9,0,RowIndex*16+$30,$80,0,1,'...');
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$80,RowIndex*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].F00);
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$100,RowIndex*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].F15);
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$180,RowIndex*16+$30,$80,0,1,
   IntToStr(PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].L2A));
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$200,RowIndex*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].F2E);
 end;
end;

{ ADDRESS: MAIN 0x00081f38 }
procedure THighScoreCategory1Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[1])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[2])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[3])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[4])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[5])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[6])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  G6EE8 := 1;
  RedrawHighScoreRows(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x00081ffd }
procedure THighScoreCategory2Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[0])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[2])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[3])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[4])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[5])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[6])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  G6EE8 := 2;
  RedrawHighScoreRows(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x000820c2 }
procedure THighScoreCategory3Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[0])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[1])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[3])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[4])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[5])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[6])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  G6EE8 := 3;
  RedrawHighScoreRows(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x00082187 }
procedure THighScoreCategory4Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[0])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[1])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[2])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[4])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[5])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[6])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  G6EE8 := 4;
  RedrawHighScoreRows(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x0008224c }
procedure THighScoreCategory5Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[0])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[1])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[2])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[3])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[5])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[6])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  G6EE8 := 5;
  RedrawHighScoreRows(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x00082311 }
procedure THighScoreCategory6Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[0])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[1])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[2])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[3])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[4])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[6])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  G6EE8 := 6;
  RedrawHighScoreRows(@PByte8(G6EE0)^);
end;

{ ADDRESS: MAIN 0x000823d6 }
procedure THighScoreCategory0Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[0])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[1])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[2])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[3])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[4])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(G6EE0)^.Items[5])^.ClearSelection(Pointer(PHLad8(G6EE0)^.L17C));
  G6EE8 := 0;
  RedrawHighScoreRows(@PByte8(G6EE0)^);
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
procedure Proc8_2579(var P:TBlk8);
begin
 InitializeHighScoreWindow(P);
 TForm(@P).Top:=(Integer(MAP.W54FE)-TForm(@P).Height) div 2;
 TForm(@P).Left:=(Integer(MAP.W54FC)-TForm(@P).Width) div 2;
 TImage(POuter8(@P)^.F17C).Canvas.Draw(0,0,TBitmap(P.FC88));
 PScrollVmt8(@PScoreBytes8(@P)^[$190])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$2A6])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$3BC])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$4D2])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$5EC])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$706])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$820])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$93A])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$A54])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$B6E])^.Show(POuter8(@P)^.F17C);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,1,16,0,624,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[0]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,9,0,220,640,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[3]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,0,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[11]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,128,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[12]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,256,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[13]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,384,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[14]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,512,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[15]);
 RedrawHighScoreRows(@POuter8(@P)^);
 TImage(POuter8(@P)^.F17C).Refresh;
 TForm(MAP.G6EE0).Show;
 TForm(@P).Enabled:=True;
 P.BC8C:=0;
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
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[0] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[1] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[2] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[3] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[4] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[5] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[6] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[7] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[8] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[9] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[10] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[11] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[12] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[13] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[14] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[15] := S;
  IoStatus := IOResult;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00082bf0 }
procedure InitializeHighScoreWindow(var Window:TBlk8);
var ReservedFrameWords:array[0..2]of Word;
begin
 Proc8_1853(@Window);
 Window.FC88:=TBitmap.Create;
 Window.F180:=TBitmap.Create;
 Window.F184:=TBitmap.Create;
 Window.F188:=TBitmap.Create;
 Window.F18C:=TBitmap.Create;
 TBitmap(Window.FC88).LoadFromFile(PString8(@MAP.G4F98)^+'highscor.bmp');
 TBitmap(Window.F180).LoadFromFile(PString8(@MAP.G4F98)^+'highbu.bmp');
 TBitmap(Window.F184).LoadFromFile(PString8(@MAP.G4F98)^+'highbupr.bmp');
 TBitmap(Window.F188).LoadFromFile(PString8(@MAP.G4F98)^+'strakn.bmp');
 TBitmap(Window.F18C).LoadFromFile(PString8(@MAP.G4F98)^+'straknpr.bmp');
 { shortcut: retain this table until native callers keep the preceding constant block linked. }
 DataVal.BitmapButtonConstructor.Invoke(@Window.F180,@Window.F184,
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[1],9,528,265,100,20,
  Ofs(DataVal.ScoreCloseButtonVMT),@PScoreBytes8(@Window)^[$190]);
 DataVal.PNativeHighScoreBackButton(@PScoreBytes8(@Window)^[$2A6])^.Initialize(
  @MAP.ShutdownObjects[0],@MAP.ShutdownObjects[1],'',9,0,0,16,16);
 DataVal.PNativeHighScoreClearButton(@PScoreBytes8(@Window)^[$3BC])^.Initialize(
  @Window.F180,@Window.F184,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[2],9,421,265,
  100,20);
 DataVal.PNativeHighScoreCategory1Toggle(@PScoreBytes8(@Window)^[$4D2])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[4],0,9,10,8,
  237,160,16);
 DataVal.PNativeHighScoreCategory2Toggle(@PScoreBytes8(@Window)^[$5EC])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[5],0,9,10,8,
  257,160,16);
 DataVal.PNativeHighScoreCategory3Toggle(@PScoreBytes8(@Window)^[$706])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[6],0,9,10,8,
  277,160,16);
 DataVal.PNativeHighScoreCategory4Toggle(@PScoreBytes8(@Window)^[$820])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[7],0,9,10,
  192,237,160,16);
 DataVal.PNativeHighScoreCategory5Toggle(@PScoreBytes8(@Window)^[$93A])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[8],0,9,10,
  192,257,160,16);
 DataVal.PNativeHighScoreCategory6Toggle(@PScoreBytes8(@Window)^[$A54])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[9],0,9,10,
  192,277,160,16);
 DataVal.PNativeHighScoreCategory0Toggle(@PScoreBytes8(@Window)^[$B6E])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[10],0,9,10,
  392,237,160,16);
 TForm(@Window).Height:=300;TForm(@Window).Width:=640;
 TImage(POuter8(@Window)^.F17C).Height:=300;
 TImage(POuter8(@Window)^.F17C).Width:=640;
 TImage(POuter8(@Window)^.F17C).Top:=0;
 TImage(POuter8(@Window)^.F17C).Left:=0;
 TForm(@Window).Top:=(Integer(MAP.W54FE)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.W54FC)-TForm(@Window).Width) div 2;
 case DataVal.G006E of
  0:begin
   PScoreBytes8(@Window)^[$C7D]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$B6E])^.Reserved08;
  end;
  1:begin
   PScoreBytes8(@Window)^[$5E1]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$4D2])^.Reserved08;
  end;
  2:begin
   PScoreBytes8(@Window)^[$6FB]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$5EC])^.Reserved08;
  end;
  3:begin
   PScoreBytes8(@Window)^[$815]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$706])^.Reserved08;
  end;
  4:begin
   PScoreBytes8(@Window)^[$92F]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$820])^.Reserved08;
  end;
  5:begin
   PScoreBytes8(@Window)^[$A49]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$93A])^.Reserved08;
  end;
  6:begin
   PScoreBytes8(@Window)^[$B63]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$A54])^.Reserved08;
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
procedure Proc8_315C(P: Pointer);
begin
  FreeMem(PPointer8(@MAP.Pad1751[0])^, $1000);
  FreeMem(PPointer8(@MAP.Pad174C)^, $1252);
end;

{ ADDRESS: MAIN 0x00083183 }
procedure Proc8_3183(P: Pointer);
begin
  GetMem(PPointer8(@MAP.Pad1751[0])^, $1000);
  GetMem(PPointer8(@MAP.Pad174C)^, $1252);
  Proc8_284C(@PByte8(P)^);
  Proc8_24A8(@PByte8(P)^);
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
procedure Proc8_355F(var P: TRec8);
type
 TPercent = SEG24.TBitmapPercentIndicator;
 PPercent = ^TPercent;
begin
 GetMem(P.Buf,$400);
 Proc8_34AF(@P);
 P.P286:=TBitmap.Create;
 P.Bitmap28A:=TBitmap.Create;
 P.Bitmap28E:=TBitmap.Create;
 TBitmap(P.P286).LoadFromFile(PString8(@MAP.G4F98)^+'WasNun.bmp');
 TBitmap(P.Bitmap28A).LoadFromFile(PString8(@MAP.G4F98)^+'Prozent.bmp');
 TBitmap(P.Bitmap28E).LoadFromFile(PString8(@MAP.G4F98)^+'Prozentp.bmp');
 PPercent(@P.Sub292)^.Initialize(@P.Bitmap28A,@P.Bitmap28E,50,60,100,20);
 P.F182:='';
 P.W180:=0;
 with TImage(P.F17C) do begin Height:=100;Width:=200;Top:=0;Left:=0;end;
 TForm(@P).Height:=TImage(P.F17C).Height;
 TForm(@P).Width:=TImage(P.F17C).Width;
 TForm(@P).Top:=(Integer(MAP.W54FE)-TForm(@P).Height) div 2;
 TForm(@P).Left:=(Integer(MAP.W54FC)-TForm(@P).Width) div 2;
end;

{ ADDRESS: MAIN 0x0008372c }
procedure Proc8_372C(P: PRec8);
begin
  FreeMem(P^.Buf, $400);
end;

{ ADDRESS: MAIN 0x00083748 }
procedure Proc8_3748(A0: ShortInt; A1: PRec8);
begin
  Proc8_37D8(PGrid8(A1^.Buf)^[A0], 0, A1^);
end;

{ ADDRESS: MAIN 0x0008376e }
procedure Proc8_376E(A0: Word; A1: Pointer);
var
  Saved: LongInt;
begin
  Proc8_37D8(PRec8(A1)^.F182, A0, PRec8(A1)^);
  Saved := BACKGROU.THintergrund(MAP.P6456).Timer1.Tag;
  BACKGROU.THintergrund(MAP.P6456).Timer1.Tag := 0;
  Application.ProcessMessages;
  BACKGROU.THintergrund(MAP.P6456).Timer1.Tag := Saved;
end;

{ ADDRESS: MAIN 0x000837d8 }
procedure Proc8_37D8(A0: string; A1: Word; var A2: TRec8);
begin
  A2.W180 := A1;
  A2.F182 := A0;
  TImage(A2.F17C).Canvas.Draw(0, 0, TBitmap(A2.P286));
  A2.L2A5 := Integer(A2.W180);
  PScrollVmt8(@A2.Sub292)^.Draw(A2.F17C);
  DrawBitmapText(A2.F17C, 9, 0, $15, A2.W22, 1, 1, A2.F182);
  TImage(A2.F17C).Refresh;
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
procedure Proc8_38A1(var P: TRec8);
begin
 Proc8_355F(P);
 TImage(P.F17C).Canvas.Draw(0,0,TBitmap(P.P286));
 PScrollVmt8(@P.Sub292)^.Show(Pointer(P.F17C));
 Proc8_37D8('',0,P);
 TForm(@P).Show;
end;

{ ADDRESS: MAIN 0x0008390f }
procedure Proc8_390F(P: PRec8);
begin
  TForm(P).Hide;
  Proc8_372C(@P^);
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
procedure Proc8_3DC7(X,Y:Integer;Kind:ShortInt;var P:TBitmapForm8);
begin
 if (TForm(@P).Height=0) or (P.Flag<>Kind) then begin
 P.Flag:=Kind;
 P.Image.Canvas.Draw(0,0,P.Bitmap);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,9,0,1,150,1,1,PTipRows8(DATWIN.P737A)^[Kind]);
 TForm(@P).Top:=Integer(GFX.MinInt32(LongInt(Y),LongInt(Integer(MAP.W54FE)-16)));
 TForm(@P).Left:=Integer(GFX.MinInt32(LongInt(X),LongInt(Integer(MAP.W54FC)-TForm(@P).Width)));
 TForm(@P).Enabled:=False;
 TForm(@P).Height:=16;
 TControl(@P).BringToFront;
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

{ ADDRESS: MAIN 0x00083ead }
procedure Proc8_3EAD(const P:TControl);
begin
  if P.Height<>0 then P.Height:=0;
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
var SourceDC,DestDC:Word;
begin
  DATWIN.Proc4_24A0;
  Proc8_3EAD(TControl(@PByte8(PPointer8(@MAP.TileAnchorB[$FC])^)^));
  DATEN.Proc2_2970(2);
  TForm(PPointer8(@MAP.Pad6600)^).ClientWidth:=PMenuBounds8(@DataVal.Data1812[$0])^[0].F04+1;
  TForm(PPointer8(@MAP.Pad6600)^).ClientHeight:=PMenuBounds8(@DataVal.Data1812[$0])^[0].F06+1;
  TImage(POuter8(Self)^.F17C).Top:=0;
  TImage(POuter8(Self)^.F17C).Left:=0;
  TImage(POuter8(Self)^.F17C).Width:=PMenuBounds8(@DataVal.Data1812[$0])^[0].F04+1;
  TImage(POuter8(Self)^.F17C).Height:=PMenuBounds8(@DataVal.Data1812[$0])^[0].F06+1;
  PPointer8(@MAP.Pad6600[4])^:=TBitmap.Create;
  TBitmap(PPointer8(@MAP.Pad6600[4])^).LoadFromFile(PString8(@MAP.G4F98)^+'datwin1c.BMP');
  SourceDC:=TBitmap(PPointer8(@MAP.Pad6600[4])^).Canvas.Handle;
  DestDC:=TImage(POuter8(Self)^.F17C).Canvas.Handle;
  WinProcs.BitBlt(DestDC,0,0,TForm(PPointer8(@MAP.Pad6600)^).ClientWidth,
   TForm(PPointer8(@MAP.Pad6600)^).ClientHeight,SourceDC,0,0,$00CC0020);
  Proc8_11F2(@POuter8(Self)^);
  DataVal.ScoreInitList8.Invoke(@MAP.ShutdownObjects[4],9,10,15,97,46,96,108,
  Ofs(DataVal.ScoreVScroll8),@PDate8(Self)^.Scroll);
  DataVal.BitmapButtonConstructor.Invoke(@MAP.ShutdownObjects[5],@MAP.ShutdownObjects[6],'',9,130,159,28,17,
  Ofs(DataVal.ScoreVDown8),@PBytes(Self)^[$3CA]);
  DataVal.BitmapButtonConstructor.Invoke(@MAP.ShutdownObjects[7],@MAP.ShutdownObjects[8],'',9,130,25,28,17,
  Ofs(DataVal.ScoreVUp8),@PBytes(Self)^[$2B4]);
  DataVal.ScoreInitText8.Invoke(8,'',9,11,8,90,79,19,Ofs(DataVal.ScoreVText8),@PBytes(Self)^[$180]);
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
  SEG24.TBitmapList(PDate8(Self)^.Scroll).Destroy;
  TObject(PPointer8(@MAP.Pad6600[4])^).Free;
  DATEN.Proc2_29CC;
end;

{ ADDRESS: MAIN 0x0008073c }
procedure TDateimenue.DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;TWords8=array[0..1]of Word;PWords8=^TWords8;
 PList8=^TBitmapList;PButton8=^TBitmapButton;begin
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
  if PList8(@PDate8(Self)^.Scroll)^.HandlePointerEvent(X, Y, Byte(Shift), POuter8(Self)^.F17C)
    or SEG24.HandleTextInputPointer(X, Y, POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180])
    or PButton8(@PBytes(Self)^[$3CA])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x000809ca }
procedure TDateimenue.DateimenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.P6042;
  DragOffset: TPoint absolute MAP.P6046;
begin
  if MAP.Pad6600[9] = 2 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(CursorPos);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.W54FC) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.W54FE) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
    end;
end;

{ ADDRESS: MAIN 0x00080a4c }
procedure TDateimenue.DateimenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;TWords8=array[0..1]of Word;PWords8=^TWords8;
 PList8=^TBitmapList;PButton8=^TBitmapButton;begin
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
      if Proc8_02DA(X, Y, $9) then Proc8_0F27(PDate8(Pointer(Self))^);
      MAP.Pad6600[8] := 0;
    end
    else if MAP.Pad6600[9] = $B then
    begin
      Proc8_04D9($A, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;
      SOUND.Proc20_30B6($A);
      if Proc8_02DA(X, Y, $B) then Proc8_0E03(PDateText8(Pointer(Self))^);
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
        PMenuBounds8(@DataVal.Data1812[$0])^[0].F06 + 1;
    MAP.Pad6600[9] := 0;
  end;
  if PButton8(@PBytes(Self)^[$3CA])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00080cd3 }
procedure TDateimenue.EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = $0D then begin
    if MAP.Pad6600[8] = 1 then
      Proc8_0E03(PDateText8(Pointer(Self))^)
    else if MAP.Pad6600[8] = 0 then
      Proc8_0F27(PDate8(Pointer(Self))^);
    Key := $FF;
  end;
end;

{ ADDRESS: MAIN 0x00081572 }
procedure TDateimenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;PInt8=^Integer;begin
  if SEG24.HandleTextInputKeyDown(Key, Byte(Shift), POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180]) then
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
      $4C: Proc8_0F27(PDate8(Pointer(Self))^);
      $53: Proc8_0E03(PDateText8(Pointer(Self))^);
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
type PButton8 = ^TBitmapButton;
begin
  if (ssLeft in Shift) and
    (PButton8(@PScoreBytes8(Self)^[$190])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$2A6])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$3BC])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$4D2]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$5EC]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$706]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$820]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$93A]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$A54]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$B6E])) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00083347 }
procedure Thighscoreform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PButton8 = ^TBitmapButton;
begin
  if PButton8(@PScoreBytes8(Self)^[$190])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$2A6])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$3BC])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;
{ Synthetic CallersInit8 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
