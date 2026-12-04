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

  TBooleanControlBoundsView = packed record
    Top: Integer;
    Left: Integer;
    Width: Integer;
    Height: Integer;
    Enabled: Boolean;
  end;
  PBooleanControlBoundsView = ^TBooleanControlBoundsView;
  TControlBoundsView = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
  end;
  TListSelectionView = packed record
    Pad: array[0..$1A] of Byte;
    SelectedIndex: Integer;
    ItemCount: Integer;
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
  PBitmapControlCallView = ^TBitmapControlCallView;
  TBitmapControlCallView = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(C: Pointer); virtual;
    procedure Disable(C: Pointer; var Back: TBitmap); virtual;
    procedure Draw(C: Pointer); virtual;
    procedure RestoreBackground(C: Pointer; var Back: TBitmap); virtual;
  end;
  PControlBoundsView = ^TControlBoundsView;
  TBitmapToggleCallView = object(TBitmapControlCallView)
    Pad0B: array[0..$103] of Byte;
    Selected: Byte;
    procedure OnStateChange; virtual;
  end;
  PBitmapToggleCallView = ^TBitmapToggleCallView;
  TBitmapButtonCallView = object(TBitmapControlCallView)
    Pressed: Byte;
  end;
  TTextInputStateView = object(TBitmapControlCallView)
    Pad0B: array[0..3] of Byte;
    Focused: Byte;
  end;
  TBitmapSliderCallView = object(TBitmapControlCallView)
    Horizontal: Byte;
    Images: array[0..5] of Pointer;
    Minimum, Maximum, Value, Step, Page: LongInt;
    InteractionState: Byte;
    PointerX, PointerY: Integer;
    Changed: Byte;
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
  end;
  PBitmapListCallView = ^TBitmapListCallView;
  TBitmapListCallView = object(TBitmapControlCallView)
    BackgroundBitmap: Pointer;
    NormalFontIndex, SelectedFontIndex, RowHeight, VisibleCapacity: Integer;
    Items: Pointer;
    SelectedIndex, ItemCount, FirstVisibleIndex: Integer;
    procedure OnSelectionChange; virtual;
    function HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;Control:Pointer):Boolean; virtual;
  end;
  TTextInputCallView = object(TBitmapControlCallView)
    InactiveFontIndex, ActiveFontIndex: Word;
    Focused, UnknownStateByte: Byte;
    Text: string;
    Cursor, MaxLength: Byte;
  end;
  PBitmapReference = ^TBitmap;
  { Owning types: direct construction follows reviewed VMT providers per family. }
  POwnedBitmapReference = ^TBitmap;
  TBitmapControlBase = object
   Top,Left,Width,Height:Integer;
   Enabled:Byte;
    procedure Activate; virtual;
  end;
  TBitmapControl = object(TBitmapControlBase)
    procedure Enable(C:Pointer); virtual;
    procedure Disable(C:Pointer;var Back:TBitmap); virtual;
    procedure Draw(C:Pointer); virtual;
    procedure RestoreBackground(C:Pointer;var Back:TBitmap); virtual;
    destructor Destroy;
    constructor Initialize(InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer;
      InitiallyEnabled:Byte);
  end;
  TTextLabel = object(TBitmapControl)
   Text:string;
   TextAlignment,FontIndex:Word;
    constructor Initialize(Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialLeft:Integer;
      InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  TBitmapPercentIndicator = object(TBitmapControl)
   BaseBitmap,OverlayBitmap:POwnedBitmapReference;
   Percent:LongInt;
    procedure Draw(C:Pointer); virtual;
    constructor Initialize(BaseBitmapRef:POwnedBitmapReference; OverlayBitmapRef:POwnedBitmapReference;
      InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  PBitmapToggle = ^TBitmapToggle;
  TBitmapToggle = object(TTextLabel)
   Selected:Byte;
   NormalBitmap,SelectedBitmap:POwnedBitmapReference;
    procedure Draw(C:Pointer); virtual;
    procedure OnStateChange; virtual;
    constructor Initialize(NormalBitmapRef:POwnedBitmapReference; SelectedBitmapRef:POwnedBitmapReference;
      Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialLeft:Integer; InitialTop:Integer;
      InitialWidth:Integer; InitialHeight:Integer);
    procedure ClearSelection(C:Pointer);
  end;
  TExtendedBitmapToggle = object(TBitmapToggle)
   SelectedFontIndex:Word;
    constructor Initialize(NormalBitmapRef:POwnedBitmapReference; SelectedBitmapRef:POwnedBitmapReference;
      Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialSelectedFontIndex:Word;
      InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  TTextInput = object(TBitmapControl)
   InactiveFontIndex,ActiveFontIndex:Word;
   Focused,UnknownStateByte:Byte;
   Text:string;
   Cursor,MaxLength:Byte;
    procedure Draw(C:Pointer); virtual;
    constructor Initialize(MaximumLength:Byte; InitialText:string; InitialInactiveFontIndex:Word;
      InitialActiveFontIndex:Word; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer;
      InitialHeight:Integer);
  end;
  PBitmapButton = ^TBitmapButton;
  TBitmapButton = object(TBitmapControl)
   Pressed:Byte;
   NormalBitmap,PressedBitmap:POwnedBitmapReference;
   Text:string;
   FontIndex:Word;
    procedure Draw(C:Pointer); virtual;
    function HandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean; virtual;
    function HandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean; virtual;
    constructor Initialize(NormalBitmapRef:POwnedBitmapReference; PressedBitmapRef:POwnedBitmapReference;
      Caption:string; InitialFontIndex:Word; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer;
      InitialHeight:Integer);
  end;
  TBitmapSlider = object(TBitmapControl)
   Horizontal:Byte;
   Images:array[0..5]of POwnedBitmapReference;
   Minimum,Maximum,Value,Step,Page:LongInt;
   InteractionState:Byte;
   PointerX,PointerY:Integer;
   Changed:Byte;
    procedure Draw(C:Pointer); virtual;
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
    constructor Initialize(DecreaseBitmapRef:POwnedBitmapReference; IncreaseBitmapRef:POwnedBitmapReference;
      DecreasePressedBitmapRef:POwnedBitmapReference; IncreasePressedBitmapRef:POwnedBitmapReference;
      ThumbBitmapRef:POwnedBitmapReference; TrackBitmapRef:POwnedBitmapReference; InitialLeft:Integer;
      InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  PBitmapList = ^TBitmapList;
  TBitmapList = object(TBitmapControl)
   BackgroundBitmap:POwnedBitmapReference;
   NormalFontIndex,SelectedFontIndex,RowHeight,VisibleCapacity:Integer;
   Items:Pointer;
   SelectedIndex,ItemCount,FirstVisibleIndex:Integer;
    procedure Draw(C:Pointer); virtual;
    procedure OnSelectionChange; virtual;
    function HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean; virtual;
    destructor Destroy;
    constructor Initialize(BackgroundBitmapRef:POwnedBitmapReference; InitialNormalFontIndex:Integer;
      InitialSelectedFontIndex:Integer; InitialRowHeight:Integer; InitialLeft:Integer; InitialTop:Integer;
      InitialWidth:Integer; InitialHeight:Integer);
    function CanScrollBackward:Boolean;
    function CanScrollForward:Boolean;
  end;
  TBitmapControlBaseMethods = object(TBitmapControl)
    procedure CallBaseActivate;
    procedure CallBaseEnable(C:Pointer);
    procedure CallBaseDisable(C:Pointer;var Back:TBitmap);
    procedure CallBaseDraw(C:Pointer);
    procedure CallBaseRestoreBackground(C:Pointer;var Back:TBitmap);
  end;
  PBitmapControlBaseMethods = ^TBitmapControlBaseMethods;
  TPercentIndicatorBaseMethods = object(TBitmapPercentIndicator)
    procedure CallBaseDraw(C:Pointer);
  end;
  PPercentIndicatorBaseMethods = ^TPercentIndicatorBaseMethods;
  TBitmapToggleBaseMethods = object(TBitmapToggle)
    procedure CallBaseDraw(C:Pointer);
    procedure CallBaseOnStateChange;
  end;
  PBitmapToggleBaseMethods = ^TBitmapToggleBaseMethods;
  TTextInputBaseMethods = object(TTextInput)
    procedure CallBaseDraw(C:Pointer);
  end;
  PTextInputBaseMethods = ^TTextInputBaseMethods;
  TBitmapButtonBaseMethods = object(TBitmapButton)
    procedure CallBaseDraw(C:Pointer);
    function CallBaseHandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean;
    function CallBaseHandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean;
  end;
  PBitmapButtonBaseMethods = ^TBitmapButtonBaseMethods;
  TBitmapSliderBaseMethods = object(TBitmapSlider)
    procedure CallBaseOnArrowPress;
    procedure CallBaseOnRelease;
    procedure CallBaseOnPageStep;
  end;
  PBitmapSliderBaseMethods = ^TBitmapSliderBaseMethods;
  TBitmapListBaseMethods = object(TBitmapList)
    procedure CallBaseDraw(C:Pointer);
    procedure CallBaseOnSelectionChange;
    function CallBaseHandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean;
  end;
  PBitmapListBaseMethods = ^TBitmapListBaseMethods;

procedure DrawControlBase(C: Pointer; var R);
function HandleListPointerEventBase(A0, A1: Word; A2: Byte; A3, A4: Word; var A5: TControlBoundsView): Boolean;
procedure DrawBitmapListBase(A0: Pointer; var A1);
procedure NotifyListSelectionBase(A0, A1: Word);
procedure DrawBitmapToggleBase(A0: Pointer; var A1);
procedure NotifyToggleStateBase(A0, A1: Word);
procedure DrawBitmapButtonBase(A0: Pointer; var A1);
function HandleButtonMouseDownBase(PointerX, PointerY: Word; C: Pointer; var A1): Boolean;
function HandleButtonMouseUpBase(PointerX, PointerY: Word; C: Pointer; var A1): Boolean;
procedure NotifySliderArrowPressBase(A0, A1: Word);
procedure NotifySliderReleaseBase(A0, A1: Word);
procedure NotifySliderPageStepBase(A0, A1: Word);
procedure DrawTextInputBase(C: Pointer; var R);
procedure MarkControlEnabled(var R: TControlBoundsView);
procedure MarkControlDisabled(var R: TControlBoundsView);
function ControlContainsPoint(PointerX, PointerY: SmallInt; var R: TControlBoundsView): Boolean;
function HasValidListSelection(var R: TListSelectionView): Boolean;
function SelectBitmapToggleAtPoint(PointerX, PointerY: Word; Image: Pointer; var ToggleStorage): Boolean;
procedure SelectBitmapToggle(C: Pointer; var A1);
function ToggleSelectionAtPoint(A0, A1: Word; A2: Pointer; var A3): Byte;
procedure ToggleBitmapSelection(C: Pointer; var A1);
procedure BeginSliderInteraction(A0: Byte; var A1);
procedure FinishSliderInteraction(A0: Byte; var A1);
function HandleSliderMouseDown(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
function HandleSliderMouseMove(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
function HandleSliderMouseUp(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
function HandleTextInputKeyDown(Key: Word; ShiftFlags: Byte; Image: Pointer; var BackgroundSlot; var InputStorage):
  Boolean;
function HandleTextInputPointer(PointerX, PointerY: Word; Image: Pointer; var BackgroundSlot; var InputStorage): Boolean;
procedure InsertTextInputCharacter(A0: ShortInt; var A1);


{$I SEG24.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS;
{$ELSE}
uses WinProcs;
{$ENDIF}


function TBitmapListBaseMethods.CallBaseHandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean;
begin
  CallBaseHandlePointerEvent := inherited HandlePointerEvent(PointerX,PointerY,ShiftState,C);
end;

procedure TBitmapListBaseMethods.CallBaseOnSelectionChange;
begin
  inherited OnSelectionChange;
end;

procedure TBitmapListBaseMethods.CallBaseDraw(C:Pointer);
begin
  inherited Draw(C);
end;

procedure TBitmapSliderBaseMethods.CallBaseOnPageStep;
begin
  inherited OnPageStep;
end;

procedure TBitmapSliderBaseMethods.CallBaseOnRelease;
begin
  inherited OnRelease;
end;

procedure TBitmapSliderBaseMethods.CallBaseOnArrowPress;
begin
  inherited OnArrowPress;
end;

function TBitmapButtonBaseMethods.CallBaseHandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean;
begin
  CallBaseHandleMouseUp := inherited HandleMouseUp(PointerX,PointerY,C);
end;

function TBitmapButtonBaseMethods.CallBaseHandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean;
begin
  CallBaseHandleMouseDown := inherited HandleMouseDown(PointerX,PointerY,C);
end;

procedure TBitmapButtonBaseMethods.CallBaseDraw(C:Pointer);
begin
  inherited Draw(C);
end;

procedure TTextInputBaseMethods.CallBaseDraw(C:Pointer);
begin
  inherited Draw(C);
end;

procedure TBitmapToggleBaseMethods.CallBaseOnStateChange;
begin
  inherited OnStateChange;
end;

procedure TBitmapToggleBaseMethods.CallBaseDraw(C:Pointer);
begin
  inherited Draw(C);
end;

procedure TPercentIndicatorBaseMethods.CallBaseDraw(C:Pointer);
begin
  inherited Draw(C);
end;

procedure TBitmapControlBaseMethods.CallBaseRestoreBackground(C:Pointer;var Back:TBitmap);
begin
  inherited RestoreBackground(C,Back);
end;

procedure TBitmapControlBaseMethods.CallBaseDraw(C:Pointer);
begin
  inherited Draw(C);
end;

procedure TBitmapControlBaseMethods.CallBaseDisable(C:Pointer;var Back:TBitmap);
begin
  inherited Disable(C,Back);
end;

procedure TBitmapControlBaseMethods.CallBaseEnable(C:Pointer);
begin
  inherited Enable(C);
end;

procedure TBitmapControlBaseMethods.CallBaseActivate;
begin
  inherited Activate;
end;

procedure TBitmapToggleCallView.OnStateChange;
var Receiver: TBitmapToggleBaseMethods absolute Self;
begin
  Receiver.CallBaseOnStateChange;
end;

procedure TBitmapSliderCallView.OnArrowPress;
var Receiver: TBitmapSliderBaseMethods absolute Self;
begin
  Receiver.CallBaseOnArrowPress;
end;

procedure TBitmapSliderCallView.OnRelease;
var Receiver: TBitmapSliderBaseMethods absolute Self;
begin
  Receiver.CallBaseOnRelease;
end;

procedure TBitmapSliderCallView.OnPageStep;
var Receiver: TBitmapSliderBaseMethods absolute Self;
begin
  Receiver.CallBaseOnPageStep;
end;

function TBitmapListCallView.HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;Control:Pointer):Boolean;
var Receiver:TBitmapListBaseMethods absolute Self;
begin
  HandlePointerEvent := Receiver.CallBaseHandlePointerEvent(PointerX,PointerY,ShiftState,Control);
end;

procedure TBitmapListCallView.OnSelectionChange;
var Receiver: TBitmapListBaseMethods absolute Self;
begin
  Receiver.CallBaseOnSelectionChange;
end;

procedure TBitmapControlCallView.Activate;
var Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseActivate;
end;

procedure TBitmapControlCallView.Enable(C: Pointer);
var Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseEnable(C);
end;

procedure TBitmapControlCallView.Disable(C: Pointer; var Back: TBitmap);
var Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseDisable(C,Back);
end;

procedure TBitmapControlCallView.Draw(C: Pointer);
var Receiver: TPercentIndicatorBaseMethods absolute Self;
begin
  Receiver.CallBaseDraw(C);
end;

procedure TBitmapControlCallView.RestoreBackground(C: Pointer; var Back: TBitmap);
var Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseRestoreBackground(C,Back);
end;

procedure DrawControlBase(C: Pointer; var R);
var Receiver: TBitmapControlBaseMethods absolute R;
begin
  Receiver.CallBaseDraw(C);
end;

function HandleListPointerEventBase(A0, A1: Word; A2: Byte; A3, A4: Word; var A5: TControlBoundsView): Boolean;
var Receiver: TBitmapListBaseMethods absolute A5;
    C:Pointer absolute A4;
begin
  HandleListPointerEventBase := Receiver.CallBaseHandlePointerEvent(A0,A1,A2,C);
end;

procedure DrawBitmapListBase(A0: Pointer; var A1);
var Receiver: TBitmapListBaseMethods absolute A1;
begin
  Receiver.CallBaseDraw(A0);
end;

procedure NotifyListSelectionBase(A0, A1: Word);
begin
  PBitmapListBaseMethods(Ptr(A0,A1))^.CallBaseOnSelectionChange;
end;

procedure DrawBitmapToggleBase(A0: Pointer; var A1);
var Receiver: TBitmapToggleBaseMethods absolute A1;
begin
  Receiver.CallBaseDraw(A0);
end;

procedure NotifyToggleStateBase(A0, A1: Word);
begin
  PBitmapToggleBaseMethods(Ptr(A0,A1))^.CallBaseOnStateChange;
end;

procedure DrawBitmapButtonBase(A0: Pointer; var A1);
var Receiver: TBitmapButtonBaseMethods absolute A1;
begin
  Receiver.CallBaseDraw(A0);
end;

function HandleButtonMouseDownBase(PointerX, PointerY: Word; C: Pointer; var A1): Boolean;
var Receiver: TBitmapButtonBaseMethods absolute A1;
begin
  HandleButtonMouseDownBase := Receiver.CallBaseHandleMouseDown(PointerX,PointerY,C);
end;

function HandleButtonMouseUpBase(PointerX, PointerY: Word; C: Pointer; var A1): Boolean;
var Receiver: TBitmapButtonBaseMethods absolute A1;
begin
  HandleButtonMouseUpBase := Receiver.CallBaseHandleMouseUp(PointerX,PointerY,C);
end;

procedure NotifySliderArrowPressBase(A0, A1: Word);
begin
  PBitmapSliderBaseMethods(Ptr(A0,A1))^.CallBaseOnArrowPress;
end;

procedure NotifySliderReleaseBase(A0, A1: Word);
begin
  PBitmapSliderBaseMethods(Ptr(A0,A1))^.CallBaseOnRelease;
end;

procedure NotifySliderPageStepBase(A0, A1: Word);
begin
  PBitmapSliderBaseMethods(Ptr(A0,A1))^.CallBaseOnPageStep;
end;

procedure DrawTextInputBase(C: Pointer; var R);
var Receiver: TTextInputBaseMethods absolute R;
begin
  Receiver.CallBaseDraw(C);
end;

{ ADDRESS: ENGLISH 0x00190002 }
{ ADDRESS: MAIN 0x00180002 }
constructor TBitmapControl.Initialize(InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer;
  InitialHeight:Integer; InitiallyEnabled:Byte);
begin Top:=InitialTop;Left:=InitialLeft;Width:=InitialWidth;Height:=InitialHeight;Enabled:=InitiallyEnabled end;

{ ADDRESS: ENGLISH 0x0019003e }
{ ADDRESS: MAIN 0x0018003e }
destructor TBitmapControl.Destroy;
begin end;

{ ADDRESS: ENGLISH 0x0019004d }
{ ADDRESS: MAIN 0x0018004d }
procedure MarkControlEnabled(var R: TControlBoundsView);
begin
  R.Enabled := 1;
end;

{ ADDRESS: ENGLISH 0x0019005c }
{ ADDRESS: MAIN 0x0018005c }
procedure MarkControlDisabled(var R: TControlBoundsView);
begin
  R.Enabled := 0;
end;

{ ADDRESS: ENGLISH 0x0019006b }
{ ADDRESS: MAIN 0x0018006b }
function ControlContainsPoint(PointerX, PointerY: SmallInt; var R: TControlBoundsView): Boolean;
begin
  ControlContainsPoint := (R.Enabled <> 0) and (PointerX >= R.Left) and (PointerY >= R.Top) and
                  (R.Left + R.Width >= PointerX) and (R.Top + R.Height >= PointerY);
end;

{ ADDRESS: ENGLISH 0x001900b3 }
{ ADDRESS: MAIN 0x001800b3 }
procedure TBitmapControlBase.Activate;
begin end;

{ ADDRESS: ENGLISH 0x001900ba }
{ ADDRESS: MAIN 0x001800ba }
procedure TBitmapControl.Enable(C:Pointer);
var R:TControlBoundsView absolute Self;
begin if Enabled=0 then Draw(C);MarkControlEnabled(R) end;

{ ADDRESS: ENGLISH 0x001900e4 }
{ ADDRESS: MAIN 0x001800e4 }
procedure TBitmapControl.Disable(C:Pointer;var Back:TBitmap);
var R:TControlBoundsView absolute Self;
begin if Enabled<>0 then RestoreBackground(C,Back);MarkControlDisabled(R) end;

{ ADDRESS: ENGLISH 0x00190116 }
{ ADDRESS: MAIN 0x00180116 }
procedure TBitmapControl.Draw(C:Pointer);
begin end;

{ ADDRESS: ENGLISH 0x0019011d }
{ ADDRESS: MAIN 0x0018011d }
procedure TBitmapControl.RestoreBackground(C:Pointer;var Back:TBitmap);
var Dest,Src:Word;
begin
 Dest:=TImage(C).Canvas.Handle;Src:=Back.Canvas.Handle;
 WinProcs.BitBlt(Dest,Left,Top,Width,Height,Src,Left,Top,$00CC0020);
end;

{ ADDRESS: ENGLISH 0x00190181 }
{ ADDRESS: MAIN 0x00180181 }
constructor TBitmapPercentIndicator.Initialize(BaseBitmapRef:POwnedBitmapReference;
  OverlayBitmapRef:POwnedBitmapReference; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer;
  InitialHeight:Integer);
begin
 inherited Initialize(InitialLeft,InitialTop,InitialWidth,InitialHeight,0);
 BaseBitmap:=BaseBitmapRef;OverlayBitmap:=OverlayBitmapRef;Percent:=0;
end;

{ ADDRESS: ENGLISH 0x001901dc }
{ ADDRESS: MAIN 0x001801dc }
procedure TBitmapPercentIndicator.Draw(C:Pointer);
var Dest,Src:Word;
begin
 Dest:=TImage(C).Canvas.Handle;Src:=BaseBitmap^.Canvas.Handle;
 WinProcs.BitBlt(Dest,Left,Top,Width,Height,Src,0,0,$00CC0020);
 Src:=OverlayBitmap^.Canvas.Handle;
 WinProcs.BitBlt(Dest,Left,Top,LongInt(Width)*Percent div 100,Height,Src,0,0,$00CC0020);
end;

{ ADDRESS: ENGLISH 0x001902a2 }
{ ADDRESS: MAIN 0x001802a2 }
constructor TTextLabel.Initialize(Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialLeft:Integer;
  InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
begin
 inherited Initialize(InitialLeft,InitialTop,InitialWidth,InitialHeight,0);
 Text:=Caption;TextAlignment:=InitialTextAlignment;FontIndex:=InitialFontIndex;
end;

{ ADDRESS: ENGLISH 0x00190316 }
{ ADDRESS: MAIN 0x00180316 }
constructor TBitmapList.Initialize(BackgroundBitmapRef:POwnedBitmapReference; InitialNormalFontIndex:Integer;
  InitialSelectedFontIndex:Integer; InitialRowHeight:Integer; InitialLeft:Integer; InitialTop:Integer;
  InitialWidth:Integer; InitialHeight:Integer);
begin
 inherited Initialize(InitialLeft,InitialTop,InitialWidth,InitialHeight,0);
 GetMem(Items,$6400);
 NormalFontIndex:=InitialNormalFontIndex;
 SelectedFontIndex:=InitialSelectedFontIndex;
 RowHeight:=InitialRowHeight;
 BackgroundBitmap:=BackgroundBitmapRef;
 SelectedIndex:=0;ItemCount:=0;VisibleCapacity:=Height div RowHeight;FirstVisibleIndex:=1;
end;

{ ADDRESS: ENGLISH 0x0019039d }
{ ADDRESS: MAIN 0x0018039d }
destructor TBitmapList.Destroy;
begin
 inherited Destroy;
 FreeMem(Items,$6400);
end;

{ ADDRESS: ENGLISH 0x001903cc }
{ ADDRESS: MAIN 0x001803cc }
function TBitmapList.CanScrollBackward;
begin
  CanScrollBackward := FirstVisibleIndex > 1;
end;

{ ADDRESS: ENGLISH 0x001903e7 }
{ ADDRESS: MAIN 0x001803e7 }
function TBitmapList.CanScrollForward;
begin
  CanScrollForward := (ItemCount - VisibleCapacity) >= FirstVisibleIndex;
end;

{ ADDRESS: ENGLISH 0x00190409 }
{ ADDRESS: MAIN 0x00180409 }
function HasValidListSelection(var R: TListSelectionView): Boolean;
begin
  HasValidListSelection := (R.SelectedIndex > 0) and (R.SelectedIndex <= R.ItemCount);
end;

{ ADDRESS: ENGLISH 0x00190431 }
{ ADDRESS: MAIN 0x00180431 }
function TBitmapList.HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean;
var R: TBitmapList absolute Self;
    N: Integer;
    Rect: TControlBoundsView absolute Self;
begin
  HandlePointerEvent := False;
  if ControlContainsPoint(PointerX, PointerY, Rect) then
    if ShiftState = $48 then
    begin
      N := (Integer(PointerY) - R.Top) div R.RowHeight + R.FirstVisibleIndex;
      if N = R.SelectedIndex then begin R.OnSelectionChange; R.Activate end;
    end
    else if ShiftState = $08 then
    begin
      N := (Integer(PointerY) - R.Top) div R.RowHeight + R.FirstVisibleIndex;
      if N > R.ItemCount then N := 0;
      if N <> R.SelectedIndex then
      begin
        HandlePointerEvent := True;
        R.SelectedIndex := N;
        R.Draw(C);
        R.OnSelectionChange;
      end;
    end;
end;

{ ADDRESS: ENGLISH 0x001904ed }
{ ADDRESS: MAIN 0x001804ed }
procedure TBitmapList.Draw(C:Pointer);
var Dest,Src:Word;
begin
 Dest:=TImage(C).Canvas.Handle;Src:=BackgroundBitmap^.Canvas.Handle;
 WinProcs.BitBlt(Dest,Left,Top,Width,Height,Src,0,0,$00CC0020);
end;

{ ADDRESS: ENGLISH 0x00190552 }
{ ADDRESS: MAIN 0x00180552 }
procedure TBitmapList.OnSelectionChange;
begin end;

{ ADDRESS: ENGLISH 0x00190559 }
{ ADDRESS: MAIN 0x00180559 }
constructor TBitmapToggle.Initialize(NormalBitmapRef:POwnedBitmapReference; SelectedBitmapRef:POwnedBitmapReference;
  Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialLeft:Integer; InitialTop:Integer;
  InitialWidth:Integer; InitialHeight:Integer);
begin
 inherited Initialize(Caption,InitialTextAlignment,InitialFontIndex,InitialLeft,InitialTop,InitialWidth,InitialHeight);
 NormalBitmap:=NormalBitmapRef;SelectedBitmap:=SelectedBitmapRef;Selected:=0;
end;

{ ADDRESS: ENGLISH 0x001905d6 }
{ ADDRESS: MAIN 0x001805d6 }
procedure TBitmapToggle.Draw(C:Pointer);
type
  POwnedBitmapReference = ^TBitmap;
  TTogglePaintView = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    VmtOffset: Word;
    Pad: array[0..$103] of Byte;
    Selected: Byte;
    NormalBitmap, SelectedBitmap: POwnedBitmapReference;
  end;
var Dest, Src: Word;
  R: TTogglePaintView absolute Self;
begin
  Dest := TImage(C).Canvas.Handle;
  if R.Selected <> 0 then
    Src := R.SelectedBitmap^.Canvas.Handle
  else
    Src := R.NormalBitmap^.Canvas.Handle;
  WinProcs.BitBlt(Dest, R.Left, R.Top, R.Height, R.Height,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: ENGLISH 0x00190666 }
{ ADDRESS: MAIN 0x00180666 }
function SelectBitmapToggleAtPoint(PointerX, PointerY: Word; Image: Pointer; var ToggleStorage): Boolean;
var Toggle: TBitmapToggleCallView absolute ToggleStorage;
    Rect: TControlBoundsView absolute ToggleStorage;
begin
  if ControlContainsPoint(PointerX, PointerY, Rect) and (Toggle.Selected = 0) then
  begin
    Toggle.Selected := 1;
    Toggle.OnStateChange;
    Toggle.Activate;
    Toggle.Draw(Image);
    SelectBitmapToggleAtPoint := True;
  end
  else SelectBitmapToggleAtPoint := False;
end;

{ ADDRESS: ENGLISH 0x001906c7 }
{ ADDRESS: MAIN 0x001806c7 }
procedure SelectBitmapToggle(C: Pointer; var A1);
var R: TBitmapToggleCallView absolute A1;
begin
  R.Selected := 1;
  R.OnStateChange;
  R.Activate;
  R.Draw(C);
end;

{ ADDRESS: ENGLISH 0x001906fe }
{ ADDRESS: MAIN 0x001806fe }
procedure TBitmapToggle.ClearSelection(C:Pointer);
begin
  if Selected <> 0 then
  begin
    Selected := 0;
    Draw(C);
  end;
end;

{ ADDRESS: ENGLISH 0x00190725 }
{ ADDRESS: MAIN 0x00180725 }
procedure TBitmapToggle.OnStateChange;
begin end;

{ ADDRESS: ENGLISH 0x0019072c }
{ ADDRESS: MAIN 0x0018072c }
constructor TExtendedBitmapToggle.Initialize(NormalBitmapRef:POwnedBitmapReference;
  SelectedBitmapRef:POwnedBitmapReference; Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word;
  InitialSelectedFontIndex:Word; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
begin
 inherited Initialize(NormalBitmapRef,SelectedBitmapRef,Caption,InitialTextAlignment,InitialFontIndex,InitialLeft,
   InitialTop,InitialWidth,InitialHeight);
 SelectedFontIndex:=InitialSelectedFontIndex;
end;

{ ADDRESS: ENGLISH 0x00190797 }
{ ADDRESS: MAIN 0x00180797 }
function ToggleSelectionAtPoint(A0, A1: Word; A2: Pointer; var A3): Byte;
var R: TBitmapToggleCallView absolute A3;
    Rect: TControlBoundsView absolute A3;
begin
  if ControlContainsPoint(A0, A1, Rect) then
  begin
    R.Selected := Byte(R.Selected = 0);
    R.OnStateChange;
    R.Activate;
    R.Draw(A2);
    ToggleSelectionAtPoint := 1;
  end
  else ToggleSelectionAtPoint := 0;
end;

{ ADDRESS: ENGLISH 0x001907fa }
{ ADDRESS: MAIN 0x001807fa }
procedure ToggleBitmapSelection(C: Pointer; var A1);
var R: TBitmapToggleCallView absolute A1;
begin
  R.Selected := Byte(R.Selected = 0);
  R.OnStateChange;
  R.Activate;
  R.Draw(C);
end;

{ ADDRESS: ENGLISH 0x0019083b }
{ ADDRESS: MAIN 0x0018083b }
constructor TBitmapButton.Initialize(NormalBitmapRef:POwnedBitmapReference; PressedBitmapRef:POwnedBitmapReference;
  Caption:string; InitialFontIndex:Word; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer;
  InitialHeight:Integer);
begin
 inherited Initialize(InitialLeft,InitialTop,InitialWidth,InitialHeight,0);
 NormalBitmap:=NormalBitmapRef;PressedBitmap:=PressedBitmapRef;Pressed:=0;Text:=Caption;FontIndex:=InitialFontIndex;
end;

{ ADDRESS: ENGLISH 0x001908cb }
{ ADDRESS: MAIN 0x001808cb }
procedure TBitmapButton.Draw(C:Pointer);
type
  POwnedBitmapReference = ^TBitmap;
  TButtonPaintView = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    VmtOffset: Word;
    Pressed: Byte;
    NormalBitmap, PressedBitmap: POwnedBitmapReference;
  end;
var Dest, Src: Word;
  R: TButtonPaintView absolute Self;
begin
  Dest := TImage(C).Canvas.Handle;
  if R.Pressed <> 0 then
    Src := R.PressedBitmap^.Canvas.Handle
  else
    Src := R.NormalBitmap^.Canvas.Handle;
  WinProcs.BitBlt(Dest, R.Left, R.Top, R.Width, R.Height,
    Src, 0, 0, $00CC0020);
end;

{ ADDRESS: ENGLISH 0x00190958 }
{ ADDRESS: MAIN 0x00180958 }
function TBitmapButton.HandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean;
var R: TBitmapButton absolute Self;
    Rect: TControlBoundsView absolute Self;
begin
  if ControlContainsPoint(PointerX, PointerY, Rect) then
  begin
    R.Pressed := 1;
    R.Draw(C);
    HandleMouseDown := True;
  end
  else HandleMouseDown := False;
end;

{ ADDRESS: ENGLISH 0x00190998 }
{ ADDRESS: MAIN 0x00180998 }
function TBitmapButton.HandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean;
var R: TBitmapButton absolute Self;
    Rect: TControlBoundsView absolute Self;
begin
  if R.Pressed <> 0 then
  begin
    R.Pressed := 0;
    R.Draw(C);
    if ControlContainsPoint(PointerX, PointerY, Rect) then R.Activate;
    HandleMouseUp := True;
  end
  else HandleMouseUp := False;
end;

{ ADDRESS: ENGLISH 0x001909eb }
{ ADDRESS: MAIN 0x001809eb }
constructor TBitmapSlider.Initialize(DecreaseBitmapRef:POwnedBitmapReference; IncreaseBitmapRef:POwnedBitmapReference;
  DecreasePressedBitmapRef:POwnedBitmapReference; IncreasePressedBitmapRef:POwnedBitmapReference;
  ThumbBitmapRef:POwnedBitmapReference; TrackBitmapRef:POwnedBitmapReference; InitialLeft:Integer; InitialTop:Integer;
  InitialWidth:Integer; InitialHeight:Integer);
begin
 inherited Initialize(InitialLeft,InitialTop,InitialWidth,InitialHeight,0);
 Horizontal:=Byte(InitialWidth>=InitialHeight);
 Images[0]:=DecreaseBitmapRef;Images[1]:=IncreaseBitmapRef;Images[2]:=DecreasePressedBitmapRef;
 Images[3]:=IncreasePressedBitmapRef;Images[4]:=ThumbBitmapRef;Images[5]:=TrackBitmapRef;
 Top:=InitialTop;Left:=InitialLeft;Width:=InitialWidth;Height:=InitialHeight;
 Minimum:=0;Maximum:=100;Value:=1;Step:=1;Page:=10;
 InteractionState:=5;PointerX:=0;PointerY:=0;
end;

{ ADDRESS: ENGLISH 0x00190aec }
{ ADDRESS: MAIN 0x00180aec }
procedure TBitmapSlider.Draw(C:Pointer);
var Dest, Src: Word;
    R: TBitmapSlider absolute Self;
begin
  Dest := TImage(C).Canvas.Handle;
  Src := POwnedBitmapReference(R.Images[5])^.Canvas.Handle;
  if R.Horizontal <> 0 then
    WinProcs.BitBlt(Dest,R.Left+R.Height,R.Top,R.Width-2*R.Height,R.Height,Src,0,0,$00CC0020)
  else
    WinProcs.BitBlt(Dest,R.Left,R.Top+R.Width,R.Width,R.Height-2*R.Width,Src,0,0,$00CC0020);
  if R.InteractionState = 0 then Src := POwnedBitmapReference(R.Images[2])^.Canvas.Handle
  else Src := POwnedBitmapReference(R.Images[0])^.Canvas.Handle;
  if R.Horizontal <> 0 then
    WinProcs.BitBlt(Dest,R.Left,R.Top,R.Height,R.Height,Src,0,0,$00CC0020)
  else
    WinProcs.BitBlt(Dest,R.Left,R.Top,R.Width,R.Width,Src,0,0,$00CC0020);
  if R.InteractionState = 4 then Src := POwnedBitmapReference(R.Images[3])^.Canvas.Handle
  else Src := POwnedBitmapReference(R.Images[1])^.Canvas.Handle;
  if R.Horizontal <> 0 then
    WinProcs.BitBlt(Dest,R.Left+R.Width-R.Height,R.Top,R.Height,R.Height,Src,0,0,$00CC0020)
  else
    WinProcs.BitBlt(Dest,R.Left,R.Top+R.Height-R.Width,R.Width,R.Width,Src,0,0,$00CC0020);
  if R.Maximum - R.Minimum <> 0 then
  begin
    Src := POwnedBitmapReference(R.Images[4])^.Canvas.Handle;
    if R.Horizontal <> 0 then
      WinProcs.BitBlt(Dest, LongInt(R.Left+R.Height)+LongInt(R.Width-3*R.Height)*(R.Value-R.Minimum) div
        (R.Maximum-R.Minimum), R.Top, R.Height, R.Height, Src, 0, 0, $00CC0020)
    else
      WinProcs.BitBlt(Dest, R.Left, LongInt(R.Top+R.Width)+LongInt(R.Height-3*R.Width)*(R.Value-R.Minimum) div
        (R.Maximum-R.Minimum), R.Width, R.Width, Src, 0, 0, $00CC0020);
  end;
end;

{ ADDRESS: ENGLISH 0x00190e21 }
{ ADDRESS: MAIN 0x00180e21 }
procedure BeginSliderInteraction(A0: Byte; var A1);
var R: TBitmapSliderCallView absolute A1;
begin
  R.InteractionState := A0;
  case R.InteractionState of
    0,4: begin R.Changed := 1; R.OnArrowPress end;
    1: begin
      R.Value := R.Value - R.Page;
      if R.Value < R.Minimum then R.Value := R.Minimum;
      R.InteractionState := 5;
      R.Changed := 1;
      R.OnPageStep;
    end;
    3: begin
      R.Value := R.Value + R.Page;
      if R.Value > R.Maximum then R.Value := R.Maximum;
      R.InteractionState := 5;
      R.Changed := 1;
      R.OnPageStep;
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00190f10 }
{ ADDRESS: MAIN 0x00180f10 }
procedure FinishSliderInteraction(A0: Byte; var A1);
var R: TBitmapSliderCallView absolute A1;
begin
  if R.InteractionState = A0 then
    case R.InteractionState of
      0: begin
        R.Value := R.Value - R.Step;
        if R.Value < R.Minimum then R.Value := R.Minimum;
        R.Changed := 1;
        R.OnRelease;
      end;
      4: begin
        R.Value := R.Value + R.Step;
        if R.Value > R.Maximum then R.Value := R.Maximum;
        R.Changed := 1;
        R.OnRelease;
      end;
    end;
  R.InteractionState := 5;
end;

{ ADDRESS: ENGLISH 0x00190fe3 }
{ ADDRESS: MAIN 0x00180fe3 }
function HandleSliderMouseDown(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
var Slider: TBitmapSliderCallView absolute SliderStorage;
    Rect: TControlBoundsView absolute SliderStorage;
begin
  Slider.Changed := 0;
  if ControlContainsPoint(PointerX,PointerY,Rect) and (Slider.Maximum-Slider.Minimum <> 0) then
  begin
    Slider.PointerX := PointerX-Slider.Left;
    Slider.PointerY := PointerY-Slider.Top;
    if Slider.Horizontal <> 0 then
    begin
      if Slider.PointerX <= Slider.Height then BeginSliderInteraction(0,SliderStorage)
      else if Slider.PointerX <= Slider.Height+LongInt(Slider.Width-3*Slider.Height)*(Slider.Value-Slider.Minimum) div
        (Slider.Maximum-Slider.Minimum) then
        BeginSliderInteraction(1, SliderStorage)
      else if Slider.PointerX <= 2*Slider.Height+LongInt(Slider.Width-3*Slider.Height)*(Slider.Value-Slider.Minimum)
        div (Slider.Maximum-Slider.Minimum) then
        BeginSliderInteraction(2, SliderStorage)
      else if Slider.PointerX <= Slider.Width-Slider.Height then BeginSliderInteraction(3,SliderStorage)
      else BeginSliderInteraction(4,SliderStorage);
      Slider.PointerX := Slider.PointerX-(Slider.Height+LongInt(Slider.Width-3*Slider.Height)
        *(Slider.Value-Slider.Minimum) div (Slider.Maximum-Slider.Minimum));
    end
    else
    begin
      if Slider.PointerY <= Slider.Width then BeginSliderInteraction(0,SliderStorage)
      else if Slider.PointerY <= Slider.Width+LongInt(Slider.Height-3*Slider.Width)*(Slider.Value-Slider.Minimum) div
        (Slider.Maximum-Slider.Minimum) then
        BeginSliderInteraction(1, SliderStorage)
      else if Slider.PointerY <= 2*Slider.Width+LongInt(Slider.Height-3*Slider.Width)*(Slider.Value-Slider.Minimum) div
        (Slider.Maximum-Slider.Minimum) then
        BeginSliderInteraction(2, SliderStorage)
      else if Slider.PointerY <= Slider.Height-Slider.Width then BeginSliderInteraction(3,SliderStorage)
      else BeginSliderInteraction(4,SliderStorage);
      Slider.PointerY := Slider.PointerY-(Slider.Width+LongInt(Slider.Height-3*Slider.Width)
        *(Slider.Value-Slider.Minimum) div (Slider.Maximum-Slider.Minimum));
    end;
  end;
  if Slider.Changed <> 0 then
  begin
    Slider.Draw(Image);
    Slider.Activate;
  end;
  HandleSliderMouseDown := Boolean(Slider.Changed);
end;

{ ADDRESS: ENGLISH 0x001913b0 }
{ ADDRESS: MAIN 0x001813b0 }
function HandleSliderMouseMove(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
var Slider: TBitmapSliderCallView absolute SliderStorage;
    Rect: TControlBoundsView absolute SliderStorage;
    I, J: Integer;
    Old: LongInt;
begin
  Slider.Changed := 0;
  if (Slider.InteractionState = 2) and ControlContainsPoint(PointerX,PointerY,Rect) and (Slider.Maximum-Slider.Minimum
    <> 0) then
  begin
    Old := Slider.Value;
    if Slider.Horizontal <> 0 then
    begin
      PointerX := PointerX-Slider.Left;
      I := PointerX-Slider.PointerX-Slider.Height;
      if I < 0 then I := 0
      else if I > Slider.Width-3*Slider.Height then I := Slider.Width-3*Slider.Height;
      Slider.Value := (LongInt(I)*(Slider.Maximum-Slider.Minimum)+(Slider.Width-3*Slider.Height) div 2) div
        (Slider.Width-3*Slider.Height)+Slider.Minimum;
    end
    else
    begin
      PointerY := PointerY-Slider.Top;
      J := PointerY-Slider.PointerY-Slider.Width;
      if J < 0 then J := 0
      else if J > Slider.Height-3*Slider.Width then J := Slider.Height-3*Slider.Width;
      Slider.Value := (LongInt(J)*(Slider.Maximum-Slider.Minimum)+(Slider.Height-3*Slider.Width) div 2) div
        (Slider.Height-3*Slider.Width)+Slider.Minimum;
    end;
    Slider.Changed := Byte(Old <> Slider.Value);
  end;
  if Slider.Changed <> 0 then
  begin
    Slider.Draw(Image);
    Slider.Activate;
  end;
  HandleSliderMouseMove := Boolean(Slider.Changed);
end;

{ ADDRESS: ENGLISH 0x001915f7 }
{ ADDRESS: MAIN 0x001815f7 }
function HandleSliderMouseUp(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
var Slider: TBitmapSliderCallView absolute SliderStorage;
    Rect: TControlBoundsView absolute SliderStorage;
begin
  Slider.Changed := 0;
  if ControlContainsPoint(PointerX,PointerY,Rect) and (Slider.Maximum-Slider.Minimum <> 0) then
  begin
    Slider.PointerX := PointerX-Slider.Left;
    Slider.PointerY := PointerY-Slider.Top;
    if Slider.Horizontal <> 0 then
    begin
      if Slider.PointerX <= Slider.Height then FinishSliderInteraction(0,SliderStorage)
      else if Slider.PointerX <= Slider.Height+LongInt(Slider.Width-3*Slider.Height)*(Slider.Value-Slider.Minimum) div
        (Slider.Maximum-Slider.Minimum) then
        FinishSliderInteraction(1, SliderStorage)
      else if Slider.PointerX <= 2*Slider.Height+LongInt(Slider.Width-3*Slider.Height)*(Slider.Value-Slider.Minimum)
        div (Slider.Maximum-Slider.Minimum) then
        FinishSliderInteraction(2, SliderStorage)
      else if Slider.PointerX <= Slider.Width-Slider.Height then FinishSliderInteraction(3,SliderStorage)
      else FinishSliderInteraction(4,SliderStorage);
    end
    else
    begin
      if Slider.PointerY <= Slider.Width then FinishSliderInteraction(0,SliderStorage)
      else if Slider.PointerY <= Slider.Width+LongInt(Slider.Height-3*Slider.Width)*(Slider.Value-Slider.Minimum) div
        (Slider.Maximum-Slider.Minimum) then
        FinishSliderInteraction(1, SliderStorage)
      else if Slider.PointerY <= 2*Slider.Width+LongInt(Slider.Height-3*Slider.Width)*(Slider.Value-Slider.Minimum) div
        (Slider.Maximum-Slider.Minimum) then
        FinishSliderInteraction(2, SliderStorage)
      else if Slider.PointerY <= Slider.Height-Slider.Width then FinishSliderInteraction(3,SliderStorage)
      else FinishSliderInteraction(4,SliderStorage);
    end;
  end
  else if (Slider.Enabled <> 0) and (Slider.InteractionState <> 5) then
  begin
    Slider.InteractionState := 5;
    Slider.OnRelease;
    Slider.Changed := 1;
  end;
  if Slider.Changed <> 0 then
  begin
    Slider.Draw(Image);
    Slider.Activate;
  end;
  HandleSliderMouseUp := Boolean(Slider.Changed);
end;

{ ADDRESS: ENGLISH 0x0019191b }
{ ADDRESS: MAIN 0x0018191b }
procedure TBitmapSlider.OnArrowPress;
begin end;

{ ADDRESS: ENGLISH 0x00191922 }
{ ADDRESS: MAIN 0x00181922 }
procedure TBitmapSlider.OnRelease;
begin end;

{ ADDRESS: ENGLISH 0x00191929 }
{ ADDRESS: MAIN 0x00181929 }
procedure TBitmapSlider.OnPageStep;
begin end;

{ ADDRESS: ENGLISH 0x00191930 }
{ ADDRESS: MAIN 0x00181930 }
constructor TTextInput.Initialize(MaximumLength:Byte; InitialText:string; InitialInactiveFontIndex:Word;
  InitialActiveFontIndex:Word; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
begin
 inherited Initialize(InitialLeft,InitialTop,InitialWidth,InitialHeight,0);
 ActiveFontIndex:=InitialActiveFontIndex;
 Focused:=0;
 InactiveFontIndex:=InitialInactiveFontIndex;
 UnknownStateByte:=0;
 Text:=InitialText;
 MaxLength:=MaximumLength;Cursor:=Length(Text);
end;

{ ADDRESS: ENGLISH 0x001919c0 }
{ ADDRESS: MAIN 0x001819c0 }
procedure TTextInput.Draw(C:Pointer);
begin inherited Draw(C) end;

{ ADDRESS: ENGLISH 0x001919d7 }
{ ADDRESS: MAIN 0x001819d7 }
function HandleTextInputKeyDown(Key: Word; ShiftFlags: Byte; Image: Pointer; var BackgroundSlot; var InputStorage):
  Boolean;
type TShift24 = set of 0..15;
var Input: TTextInputCallView absolute InputStorage;
    Background: TBitmap absolute BackgroundSlot;
    Handled: Boolean;
    Shift: TShift24 absolute ShiftFlags;
begin
  if Input.Focused <> 0 then
  begin
    Handled := True;
    case Key of
      $41..$5A:
        if 0 in Shift then InsertTextInputCharacter(ShortInt(Key),InputStorage)
        else InsertTextInputCharacter(ShortInt(Key-$41+$61),InputStorage);
      $DE:
        if 0 in Shift then InsertTextInputCharacter(-60,InputStorage) else InsertTextInputCharacter(-28,InputStorage);
      $C0:
        if 0 in Shift then InsertTextInputCharacter(-42,InputStorage) else InsertTextInputCharacter(-10,InputStorage);
      $BA:
        if 0 in Shift then InsertTextInputCharacter(-36,InputStorage) else InsertTextInputCharacter(-4,InputStorage);
      $DB:
        if 0 in Shift then InsertTextInputCharacter(63,InputStorage) else InsertTextInputCharacter(-33,InputStorage);
      $30..$39,$20: InsertTextInputCharacter(ShortInt(Key),InputStorage);
      $60..$69: InsertTextInputCharacter(ShortInt(Key+$30-$60),InputStorage);
      8: if Input.Cursor > 0 then begin Delete(Input.Text,Input.Cursor,1); Dec(Input.Cursor) end;
      $24: Input.Cursor := 0;
      $23: Input.Cursor := Length(Input.Text);
      $2E: if Input.Cursor < Length(Input.Text) then Delete(Input.Text,Input.Cursor+1,1);
      $25: if Input.Cursor > 0 then Dec(Input.Cursor);
      $27: if Input.Cursor < Length(Input.Text) then Inc(Input.Cursor);
      $0D: begin Input.Activate; Input.Focused := 0 end;
      else Handled := False;
    end;
    if Handled then begin Input.RestoreBackground(Image,Background); Input.Draw(Image) end;
    HandleTextInputKeyDown := Handled;
  end
  else HandleTextInputKeyDown := False;
end;

{ ADDRESS: ENGLISH 0x00191c1b }
{ ADDRESS: MAIN 0x00181c1b }
function HandleTextInputPointer(PointerX, PointerY: Word; Image: Pointer; var BackgroundSlot; var InputStorage): Boolean;
var Input: TTextInputStateView absolute InputStorage;
    Rect: TControlBoundsView absolute InputStorage;
    Background: TBitmap absolute BackgroundSlot;
begin
  if ControlContainsPoint(PointerX, PointerY, Rect) and (Input.Focused = 0) then
  begin
    Input.Focused := 1;
    Input.RestoreBackground(Image, Background);
    Input.Draw(Image);
    HandleTextInputPointer := True;
  end
  else if (Input.Focused <> 0) and (Input.Enabled <> 0) then
  begin
    Input.Focused := 0;
    Input.RestoreBackground(Image, Background);
    Input.Draw(Image);
    HandleTextInputPointer := True;
  end
  else HandleTextInputPointer := False;
end;

{ ADDRESS: ENGLISH 0x00191cc1 }
{ ADDRESS: MAIN 0x00181cc1 }
procedure InsertTextInputCharacter(A0: ShortInt; var A1);
type
 TTextInputBufferView=packed record
  Pad:array[0..$10] of Byte;
  Text:string;
  Cursor,MaxLength:Byte;
 end;
var R:TTextInputBufferView absolute A1;
begin
 if Length(R.Text)<R.MaxLength then
 begin
  Inc(R.Cursor);
  Insert(Char(A0),R.Text,R.Cursor);
 end;
end;
end.
