unit UIBASE;
{ Pascal reconstruction of German code segment 24 (7430 bytes).
  Role: shared bitmap controls and input dispatch.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics;

const
{$IFDEF HD_WIN32}
  VclFormBytes = 752;
  { Four wider coordinates and a four-byte virtual method table pointer. }
  ControlExtraBytes = 10;
{$ELSE}
  VclFormBytes = 380;
  ControlExtraBytes = 0;
{$ENDIF}

type
  TBooleanControlBoundsView = packed record
    Top: Integer;
    Left: Integer;
    Width: Integer;
    Height: Integer;
    Enabled: Boolean;
  end;
  TControlBoundsView = packed record
    Top, Left, Width, Height: {$IFDEF HD_WIN32}Integer{$ELSE}SmallInt{$ENDIF};
    Enabled: Byte;
  end;
{$IFNDEF HD_WIN32}
  TListSelectionView = packed record
    ListPrefixBeforeSelection: array[0..26] of Byte;
    SelectedIndex: Integer;
    ItemCount: Integer;
  end;
{$ENDIF}
  { Win16 VMT at +9. Never instantiate this receiver view. }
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
  TBitmapToggleCallView = object(TBitmapControlCallView)
    TextLabelFields: array[0..259] of Byte;
    Selected: Byte;
    procedure OnStateChange; virtual;
  end;
  TBitmapButtonCallView = object(TBitmapControlCallView)
    Pressed: Byte;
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
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean; virtual;
  end;
  TTextInputCallView = object(TBitmapControlCallView)
    InactiveFontIndex, ActiveFontIndex: Word;
    Focused, UnusedTextInputByte: Byte;
    Text: string;
    Cursor, MaxLength: Byte;
  end;
  PBitmapReference = ^TBitmap;
  POwnedBitmapReference = ^TBitmap;
  TBitmapControlBase = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    procedure Activate; virtual;
  end;
  TBitmapControl = object(TBitmapControlBase)
    procedure Enable(C: Pointer); virtual;
    procedure Disable(C: Pointer; var Back: TBitmap); virtual;
    procedure Draw(C: Pointer); virtual;
    procedure RestoreBackground(C: Pointer; var Back: TBitmap); virtual;
    destructor Destroy;
    constructor Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer; InitiallyEnabled: Byte);
  end;
  TTextLabel = object(TBitmapControl)
    Text: string;
    TextAlignment, FontIndex: Word;
    constructor Initialize(Caption: string; InitialTextAlignment, InitialFontIndex: Word;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  PBitmapPercentIndicator = ^TBitmapPercentIndicator;
  TBitmapPercentIndicator = object(TBitmapControl)
    BaseBitmap, OverlayBitmap: POwnedBitmapReference;
    Percent: LongInt;
    procedure Draw(C: Pointer); virtual;
    constructor Initialize(BaseBitmapRef, OverlayBitmapRef: POwnedBitmapReference;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  PBitmapToggle = ^TBitmapToggle;
  TBitmapToggle = object(TTextLabel)
    Selected: Byte;
    NormalBitmap, SelectedBitmap: POwnedBitmapReference;
    procedure Draw(C: Pointer); virtual;
    procedure OnStateChange; virtual;
    constructor Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
      InitialTextAlignment, InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
    procedure ClearSelection(C: Pointer);
  end;
  TExtendedBitmapToggle = object(TBitmapToggle)
    SelectedFontIndex: Word;
    constructor Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
      InitialTextAlignment, InitialFontIndex, InitialSelectedFontIndex: Word;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  TTextInput = object(TBitmapControl)
    InactiveFontIndex, ActiveFontIndex: Word;
    Focused, UnusedTextInputByte: Byte;
    Text: string;
    Cursor, MaxLength: Byte;
    procedure Draw(C: Pointer); virtual;
    constructor Initialize(MaximumLength: Byte; InitialText: string;
      InitialInactiveFontIndex, InitialActiveFontIndex: Word;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  PBitmapButton = ^TBitmapButton;
  TBitmapButton = object(TBitmapControl)
    Pressed: Byte;
    NormalBitmap, PressedBitmap: POwnedBitmapReference;
    Text: string;
    FontIndex: Word;
    procedure Draw(C: Pointer); virtual;
    function HandleMouseDown(PointerX, PointerY: Word; C: Pointer): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; C: Pointer): Boolean; virtual;
    constructor Initialize(NormalBitmapRef, PressedBitmapRef: POwnedBitmapReference; Caption: string;
      InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  TBitmapSlider = object(TBitmapControl)
    Horizontal: Byte;
    Images: array[0..5] of POwnedBitmapReference;
    Minimum, Maximum, Value, Step, Page: LongInt;
    InteractionState: Byte;
    PointerX, PointerY: Integer;
    Changed: Byte;
    procedure Draw(C: Pointer); virtual;
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
    constructor Initialize(DecreaseBitmapRef, IncreaseBitmapRef,
      DecreasePressedBitmapRef, IncreasePressedBitmapRef, ThumbBitmapRef, TrackBitmapRef: POwnedBitmapReference;
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
  end;
  PBitmapList = ^TBitmapList;
  TBitmapList = object(TBitmapControl)
    BackgroundBitmap: POwnedBitmapReference;
    NormalFontIndex, SelectedFontIndex, RowHeight, VisibleCapacity: Integer;
    Items: Pointer;
    SelectedIndex, ItemCount, FirstVisibleIndex: Integer;
    procedure Draw(C: Pointer); virtual;
    procedure OnSelectionChange; virtual;
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean; virtual;
    destructor Destroy;
    constructor Initialize(BackgroundBitmapRef: POwnedBitmapReference;
      InitialNormalFontIndex, InitialSelectedFontIndex, InitialRowHeight,
      InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
    function CanScrollBackward: Boolean;
    function CanScrollForward: Boolean;
  end;
{$IFDEF HD_WIN32}
  TListSelectionView = TBitmapList;
{$ENDIF}
  TBitmapControlBaseMethods = object(TBitmapControl)
    procedure CallBaseActivate;
    procedure CallBaseEnable(C: Pointer);
    procedure CallBaseDisable(C: Pointer; var Back: TBitmap);
    procedure CallBaseDraw(C: Pointer);
    procedure CallBaseRestoreBackground(C: Pointer; var Back: TBitmap);
  end;
  TPercentIndicatorBaseMethods = object(TBitmapPercentIndicator)
    procedure CallBaseDraw(C: Pointer);
  end;
  TBitmapToggleBaseMethods = object(TBitmapToggle)
    procedure CallBaseDraw(C: Pointer);
    procedure CallBaseOnStateChange;
  end;
  PBitmapToggleBaseMethods = ^TBitmapToggleBaseMethods;
  TTextInputBaseMethods = object(TTextInput)
    procedure CallBaseDraw(C: Pointer);
  end;
  TBitmapButtonBaseMethods = object(TBitmapButton)
    procedure CallBaseDraw(C: Pointer);
    function CallBaseHandleMouseDown(PointerX, PointerY: Word; C: Pointer): Boolean;
    function CallBaseHandleMouseUp(PointerX, PointerY: Word; C: Pointer): Boolean;
  end;
  TBitmapSliderBaseMethods = object(TBitmapSlider)
    procedure CallBaseOnArrowPress;
    procedure CallBaseOnRelease;
    procedure CallBaseOnPageStep;
  end;
  PBitmapSliderBaseMethods = ^TBitmapSliderBaseMethods;
  TBitmapListBaseMethods = object(TBitmapList)
    procedure CallBaseDraw(C: Pointer);
    procedure CallBaseOnSelectionChange;
    function CallBaseHandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean;
  end;
  PBitmapListBaseMethods = ^TBitmapListBaseMethods;

procedure DrawControlBase(Image: Pointer; var ControlStorage);
{$IFNDEF HD_WIN32}
function HandleListPointerEventBase(PointerX, PointerY: Word; ShiftFlags: Byte; ImageSelector, ImageOffset: Word;
  var ListStorage: TControlBoundsView): Boolean;
{$ENDIF}
procedure DrawBitmapListBase(Image: Pointer; var ListStorage);
{$IFNDEF HD_WIN32}
procedure NotifyListSelectionBase(ReceiverSelector, ReceiverOffset: Word);
{$ENDIF}
procedure DrawBitmapToggleBase(Image: Pointer; var ToggleStorage);
{$IFNDEF HD_WIN32}
procedure NotifyToggleStateBase(ReceiverSelector, ReceiverOffset: Word);
{$ENDIF}
procedure DrawBitmapButtonBase(Image: Pointer; var ButtonStorage);
function HandleButtonMouseDownBase(PointerX, PointerY: Word; Image: Pointer; var ButtonStorage): Boolean;
function HandleButtonMouseUpBase(PointerX, PointerY: Word; Image: Pointer; var ButtonStorage): Boolean;
{$IFNDEF HD_WIN32}
procedure NotifySliderArrowPressBase(ReceiverSelector, ReceiverOffset: Word);
procedure NotifySliderReleaseBase(ReceiverSelector, ReceiverOffset: Word);
procedure NotifySliderPageStepBase(ReceiverSelector, ReceiverOffset: Word);
{$ENDIF}
procedure DrawTextInputBase(Image: Pointer; var InputStorage);
procedure MarkControlEnabled(var Bounds: TControlBoundsView);
procedure MarkControlDisabled(var Bounds: TControlBoundsView);
function ControlContainsPoint(PointerX, PointerY: SmallInt; var Bounds: TControlBoundsView): Boolean;
function HasValidListSelection(var Selection: TListSelectionView): Boolean;
function SelectBitmapToggleAtPoint(PointerX, PointerY: Word; Image: Pointer; var ToggleStorage): Boolean;
procedure SelectBitmapToggle(Image: Pointer; var ToggleStorage);
function ToggleSelectionAtPoint(PointerX, PointerY: Word; Image: Pointer; var ToggleStorage): Byte;
procedure ToggleBitmapSelection(Image: Pointer; var ToggleStorage);
procedure BeginSliderInteraction(HitPart: Byte; var SliderStorage);
procedure FinishSliderInteraction(HitPart: Byte; var SliderStorage);
function HandleSliderMouseDown(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
function HandleSliderMouseMove(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
function HandleSliderMouseUp(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
function HandleTextInputKeyDown(Key: Word; ShiftFlags: Byte; Image: Pointer; var BackgroundSlot; var InputStorage): Boolean;
function HandleTextInputPointer(PointerX, PointerY: Word; Image: Pointer; var BackgroundSlot; var InputStorage): Boolean;
procedure InsertTextInputCharacter(CharacterCode: ShortInt; var InputStorage);

{$I UIBASE.INC}

{$IFDEF HD_WIN32}
procedure WriteSavedPoint(var Stream: file; const Point: TPoint);
procedure ReadSavedPoint(var Stream: file; var Point: TPoint);
{$ENDIF}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}WINPROCS{$IFDEF HD_WIN32}, Forms, SysUtils{$ENDIF};
{$ELSE}
uses {$IFDEF HD}HDVIEW, {$ENDIF}WinProcs{$IFDEF HD_WIN32}, Forms, SysUtils{$ENDIF};
{$ENDIF}

{$IFDEF HD_WIN32}
{ Save files store signed 16-bit coordinates. Keep the caller's pending I/O error. }
{$I-}
procedure WriteSavedPoint(var Stream: file; const Point: TPoint);
begin
  BlockWrite(Stream, Point.X, 2);
  BlockWrite(Stream, Point.Y, 2);
end;

procedure ReadSavedPoint(var Stream: file; var Point: TPoint);
begin
  BlockRead(Stream, Point.X, 2);
  BlockRead(Stream, Point.Y, 2);
  Point.X := SmallInt(Point.X);
  Point.Y := SmallInt(Point.Y);
end;
{$I+}
{$ENDIF}

{$IFDEF HD_WIN32}
type
  TBitmap = Graphics.TBitmap;
{$ENDIF}

const
  SliderDecreaseArrow = 0;
  SliderPageDecrease = 1;
  SliderThumb = 2;
  SliderPageIncrease = 3;
  SliderIncreaseArrow = 4;
  SliderIdle = 5;
  DecreaseImageSlot = 0;
  IncreaseImageSlot = 1;
  DecreasePressedImageSlot = 2;
  IncreasePressedImageSlot = 3;
  ThumbImageSlot = 4;
  TrackImageSlot = 5;
  ListSelectShift = 8;
  ListActivateShift = 72;

function TBitmapListBaseMethods.CallBaseHandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean;
begin
  CallBaseHandlePointerEvent := inherited HandlePointerEvent(PointerX, PointerY, ShiftState, C);
end;

procedure TBitmapListBaseMethods.CallBaseOnSelectionChange;
begin
  inherited OnSelectionChange;
end;

procedure TBitmapListBaseMethods.CallBaseDraw(C: Pointer);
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

function TBitmapButtonBaseMethods.CallBaseHandleMouseUp(PointerX, PointerY: Word; C: Pointer): Boolean;
begin
  CallBaseHandleMouseUp := inherited HandleMouseUp(PointerX, PointerY, C);
end;

function TBitmapButtonBaseMethods.CallBaseHandleMouseDown(PointerX, PointerY: Word; C: Pointer): Boolean;
begin
  CallBaseHandleMouseDown := inherited HandleMouseDown(PointerX, PointerY, C);
end;

procedure TBitmapButtonBaseMethods.CallBaseDraw(C: Pointer);
begin
  inherited Draw(C);
end;

procedure TTextInputBaseMethods.CallBaseDraw(C: Pointer);
begin
  inherited Draw(C);
end;

procedure TBitmapToggleBaseMethods.CallBaseOnStateChange;
begin
  inherited OnStateChange;
end;

procedure TBitmapToggleBaseMethods.CallBaseDraw(C: Pointer);
begin
  inherited Draw(C);
end;

procedure TPercentIndicatorBaseMethods.CallBaseDraw(C: Pointer);
begin
  inherited Draw(C);
end;

procedure TBitmapControlBaseMethods.CallBaseRestoreBackground(C: Pointer; var Back: TBitmap);
begin
  inherited RestoreBackground(C, Back);
end;

procedure TBitmapControlBaseMethods.CallBaseDraw(C: Pointer);
begin
  inherited Draw(C);
end;

procedure TBitmapControlBaseMethods.CallBaseDisable(C: Pointer; var Back: TBitmap);
begin
  inherited Disable(C, Back);
end;

procedure TBitmapControlBaseMethods.CallBaseEnable(C: Pointer);
begin
  inherited Enable(C);
end;

procedure TBitmapControlBaseMethods.CallBaseActivate;
begin
  inherited Activate;
end;

procedure TBitmapToggleCallView.OnStateChange;
var
  Receiver: TBitmapToggleBaseMethods absolute Self;
begin
  Receiver.CallBaseOnStateChange;
end;

procedure TBitmapSliderCallView.OnArrowPress;
var
  Receiver: TBitmapSliderBaseMethods absolute Self;
begin
  Receiver.CallBaseOnArrowPress;
end;

procedure TBitmapSliderCallView.OnRelease;
var
  Receiver: TBitmapSliderBaseMethods absolute Self;
begin
  Receiver.CallBaseOnRelease;
end;

procedure TBitmapSliderCallView.OnPageStep;
var
  Receiver: TBitmapSliderBaseMethods absolute Self;
begin
  Receiver.CallBaseOnPageStep;
end;

function TBitmapListCallView.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean;
var
  Receiver: TBitmapListBaseMethods absolute Self;
begin
  HandlePointerEvent := Receiver.CallBaseHandlePointerEvent(PointerX, PointerY, ShiftState, C);
end;

procedure TBitmapListCallView.OnSelectionChange;
var
  Receiver: TBitmapListBaseMethods absolute Self;
begin
  Receiver.CallBaseOnSelectionChange;
end;

procedure TBitmapControlCallView.Activate;
var
  Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseActivate;
end;

procedure TBitmapControlCallView.Enable(C: Pointer);
var
  Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseEnable(C);
end;

procedure TBitmapControlCallView.Disable(C: Pointer; var Back: TBitmap);
var
  Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseDisable(C, Back);
end;

procedure TBitmapControlCallView.Draw(C: Pointer);
var
  { The native thunk calls TBitmapPercentIndicator.Draw, unlike the other methods here. }
  Receiver: TPercentIndicatorBaseMethods absolute Self;
begin
  Receiver.CallBaseDraw(C);
end;

procedure TBitmapControlCallView.RestoreBackground(C: Pointer; var Back: TBitmap);
var
  Receiver: TBitmapControlBaseMethods absolute Self;
begin
  Receiver.CallBaseRestoreBackground(C, Back);
end;

procedure DrawControlBase(Image: Pointer; var ControlStorage);
var
  Receiver: TBitmapControlBaseMethods absolute ControlStorage;
begin
  Receiver.CallBaseDraw(Image);
end;

{$IFNDEF HD_WIN32}
function HandleListPointerEventBase(PointerX, PointerY: Word; ShiftFlags: Byte; ImageSelector, ImageOffset: Word;
  var ListStorage: TControlBoundsView): Boolean;
var
  Receiver: TBitmapListBaseMethods absolute ListStorage;
  Image: Pointer absolute ImageOffset;
begin
  HandleListPointerEventBase := Receiver.CallBaseHandlePointerEvent(PointerX, PointerY, ShiftFlags, Image);
end;

{$ENDIF}
procedure DrawBitmapListBase(Image: Pointer; var ListStorage);
var
  Receiver: TBitmapListBaseMethods absolute ListStorage;
begin
  Receiver.CallBaseDraw(Image);
end;

{$IFNDEF HD_WIN32}
procedure NotifyListSelectionBase(ReceiverSelector, ReceiverOffset: Word);
begin
  PBitmapListBaseMethods(Ptr(ReceiverSelector, ReceiverOffset))^.CallBaseOnSelectionChange;
end;

{$ENDIF}
procedure DrawBitmapToggleBase(Image: Pointer; var ToggleStorage);
var
  Receiver: TBitmapToggleBaseMethods absolute ToggleStorage;
begin
  Receiver.CallBaseDraw(Image);
end;

{$IFNDEF HD_WIN32}
procedure NotifyToggleStateBase(ReceiverSelector, ReceiverOffset: Word);
begin
  PBitmapToggleBaseMethods(Ptr(ReceiverSelector, ReceiverOffset))^.CallBaseOnStateChange;
end;

{$ENDIF}
procedure DrawBitmapButtonBase(Image: Pointer; var ButtonStorage);
var
  Receiver: TBitmapButtonBaseMethods absolute ButtonStorage;
begin
  Receiver.CallBaseDraw(Image);
end;

function HandleButtonMouseDownBase(PointerX, PointerY: Word; Image: Pointer; var ButtonStorage): Boolean;
var
  Receiver: TBitmapButtonBaseMethods absolute ButtonStorage;
begin
  HandleButtonMouseDownBase := Receiver.CallBaseHandleMouseDown(PointerX, PointerY, Image);
end;

function HandleButtonMouseUpBase(PointerX, PointerY: Word; Image: Pointer; var ButtonStorage): Boolean;
var
  Receiver: TBitmapButtonBaseMethods absolute ButtonStorage;
begin
  HandleButtonMouseUpBase := Receiver.CallBaseHandleMouseUp(PointerX, PointerY, Image);
end;

{$IFNDEF HD_WIN32}
procedure NotifySliderArrowPressBase(ReceiverSelector, ReceiverOffset: Word);
begin
  PBitmapSliderBaseMethods(Ptr(ReceiverSelector, ReceiverOffset))^.CallBaseOnArrowPress;
end;

procedure NotifySliderReleaseBase(ReceiverSelector, ReceiverOffset: Word);
begin
  PBitmapSliderBaseMethods(Ptr(ReceiverSelector, ReceiverOffset))^.CallBaseOnRelease;
end;

procedure NotifySliderPageStepBase(ReceiverSelector, ReceiverOffset: Word);
begin
  PBitmapSliderBaseMethods(Ptr(ReceiverSelector, ReceiverOffset))^.CallBaseOnPageStep;
end;

{$ENDIF}
procedure DrawTextInputBase(Image: Pointer; var InputStorage);
var
  Receiver: TTextInputBaseMethods absolute InputStorage;
begin
  Receiver.CallBaseDraw(Image);
end;

{ ADDRESS: ENGLISH 0x00190002 }
{ ADDRESS: MAIN 0x00180002 }
constructor TBitmapControl.Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer; InitiallyEnabled: Byte);
begin
  Top := InitialTop;
  Left := InitialLeft;
  Width := InitialWidth;
  Height := InitialHeight;
  Enabled := InitiallyEnabled;
end;

{ ADDRESS: ENGLISH 0x0019003e }
{ ADDRESS: MAIN 0x0018003e }
destructor TBitmapControl.Destroy;
begin
end;

{ ADDRESS: ENGLISH 0x0019004d }
{ ADDRESS: MAIN 0x0018004d }
procedure MarkControlEnabled(var Bounds: TControlBoundsView);
begin
  Bounds.Enabled := 1;
end;

{ ADDRESS: ENGLISH 0x0019005c }
{ ADDRESS: MAIN 0x0018005c }
procedure MarkControlDisabled(var Bounds: TControlBoundsView);
begin
  Bounds.Enabled := 0;
end;

{ ADDRESS: ENGLISH 0x0019006b }
{ ADDRESS: MAIN 0x0018006b }
function ControlContainsPoint(PointerX, PointerY: SmallInt; var Bounds: TControlBoundsView): Boolean;
begin
  ControlContainsPoint := (Bounds.Enabled <> 0) and (PointerX >= Bounds.Left) and (PointerY >= Bounds.Top) and
    (Bounds.Left + Bounds.Width >= PointerX) and (Bounds.Top + Bounds.Height >= PointerY);
end;

{ ADDRESS: ENGLISH 0x001900b3 }
{ ADDRESS: MAIN 0x001800b3 }
procedure TBitmapControlBase.Activate;
begin
end;

{ ADDRESS: ENGLISH 0x001900ba }
{ ADDRESS: MAIN 0x001800ba }
procedure TBitmapControl.Enable(C: Pointer);
var
  Bounds: TControlBoundsView absolute Self;
begin
  if Enabled = 0 then
    Draw(C);
  MarkControlEnabled(Bounds);
end;

{ ADDRESS: ENGLISH 0x001900e4 }
{ ADDRESS: MAIN 0x001800e4 }
procedure TBitmapControl.Disable(C: Pointer; var Back: TBitmap);
var
  Bounds: TControlBoundsView absolute Self;
begin
  if Enabled <> 0 then
    RestoreBackground(C, Back);
  MarkControlDisabled(Bounds);
end;

{ ADDRESS: ENGLISH 0x00190116 }
{ ADDRESS: MAIN 0x00180116 }
procedure TBitmapControl.Draw(C: Pointer);
begin
end;

{ ADDRESS: ENGLISH 0x0019011d }
{ ADDRESS: MAIN 0x0018011d }
procedure TBitmapControl.RestoreBackground(C: Pointer; var Back: TBitmap);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(C)).Handle;
{$ELSE}
  DestinationDC := TImage(C).Canvas.Handle;
{$ENDIF}
  SourceDC := Back.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, Left, Top, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190181 }
{ ADDRESS: MAIN 0x00180181 }
constructor TBitmapPercentIndicator.Initialize(BaseBitmapRef, OverlayBitmapRef: POwnedBitmapReference;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  BaseBitmap := BaseBitmapRef;
  OverlayBitmap := OverlayBitmapRef;
  Percent := 0;
end;

{ ADDRESS: ENGLISH 0x001901dc }
{ ADDRESS: MAIN 0x001801dc }
procedure TBitmapPercentIndicator.Draw(C: Pointer);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(C)).Handle;
{$ELSE}
  DestinationDC := TImage(C).Canvas.Handle;
{$ENDIF}
  SourceDC := BaseBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
  SourceDC := OverlayBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, LongInt(Width) * Percent div 100, Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x001902a2 }
{ ADDRESS: MAIN 0x001802a2 }
constructor TTextLabel.Initialize(Caption: string; InitialTextAlignment, InitialFontIndex: Word;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  Text := Caption;
  TextAlignment := InitialTextAlignment;
  FontIndex := InitialFontIndex;
end;

type
  TBitmapListItems = array[1..100] of string;

{ ADDRESS: ENGLISH 0x00190316 }
{ ADDRESS: MAIN 0x00180316 }
constructor TBitmapList.Initialize(BackgroundBitmapRef: POwnedBitmapReference;
  InitialNormalFontIndex, InitialSelectedFontIndex, InitialRowHeight,
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  GetMem(Items, SizeOf(TBitmapListItems));
  NormalFontIndex := InitialNormalFontIndex;
  SelectedFontIndex := InitialSelectedFontIndex;
  RowHeight := InitialRowHeight;
  BackgroundBitmap := BackgroundBitmapRef;
  SelectedIndex := 0;
  ItemCount := 0;
  VisibleCapacity := Height div RowHeight;
  FirstVisibleIndex := 1;
end;

{ ADDRESS: ENGLISH 0x0019039d }
{ ADDRESS: MAIN 0x0018039d }
destructor TBitmapList.Destroy;
begin
  inherited Destroy;
  FreeMem(Items, SizeOf(TBitmapListItems));
end;

{ ADDRESS: ENGLISH 0x001903cc }
{ ADDRESS: MAIN 0x001803cc }
function TBitmapList.CanScrollBackward: Boolean;
begin
  CanScrollBackward := FirstVisibleIndex > 1;
end;

{ ADDRESS: ENGLISH 0x001903e7 }
{ ADDRESS: MAIN 0x001803e7 }
function TBitmapList.CanScrollForward: Boolean;
begin
  CanScrollForward := (ItemCount - VisibleCapacity) >= FirstVisibleIndex;
end;

{ ADDRESS: ENGLISH 0x00190409 }
{ ADDRESS: MAIN 0x00180409 }
function HasValidListSelection(var Selection: TListSelectionView): Boolean;
begin
  HasValidListSelection := (Selection.SelectedIndex > 0) and (Selection.SelectedIndex <= Selection.ItemCount);
end;

{ ADDRESS: ENGLISH 0x00190431 }
{ ADDRESS: MAIN 0x00180431 }
function TBitmapList.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean;
var
  List: TBitmapList absolute Self;
  ClickedIndex: Integer;
  Bounds: TControlBoundsView absolute Self;
begin
  HandlePointerEvent := False;
  if ControlContainsPoint(PointerX, PointerY, Bounds) then
    if ShiftState = ListActivateShift then
    begin
      ClickedIndex := (Integer(PointerY) - List.Top) div List.RowHeight + List.FirstVisibleIndex;
      if ClickedIndex = List.SelectedIndex then
      begin
        List.OnSelectionChange;
        List.Activate;
      end;
    end
    else if ShiftState = ListSelectShift then
    begin
      ClickedIndex := (Integer(PointerY) - List.Top) div List.RowHeight + List.FirstVisibleIndex;
      if ClickedIndex > List.ItemCount then ClickedIndex := 0;
      if ClickedIndex <> List.SelectedIndex then
      begin
        HandlePointerEvent := True;
        List.SelectedIndex := ClickedIndex;
        List.Draw(C);
        List.OnSelectionChange;
      end;
    end;
end;

{ ADDRESS: ENGLISH 0x001904ed }
{ ADDRESS: MAIN 0x001804ed }
procedure TBitmapList.Draw(C: Pointer);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(C)).Handle;
{$ELSE}
  DestinationDC := TImage(C).Canvas.Handle;
{$ENDIF}
  SourceDC := BackgroundBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Left, Top, Width, Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190552 }
{ ADDRESS: MAIN 0x00180552 }
procedure TBitmapList.OnSelectionChange;
begin
end;

{ ADDRESS: ENGLISH 0x00190559 }
{ ADDRESS: MAIN 0x00180559 }
constructor TBitmapToggle.Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
  InitialTextAlignment, InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(Caption, InitialTextAlignment, InitialFontIndex, InitialLeft, InitialTop, InitialWidth, InitialHeight);
  NormalBitmap := NormalBitmapRef;
  SelectedBitmap := SelectedBitmapRef;
  Selected := 0;
end;

{ ADDRESS: ENGLISH 0x001905d6 }
{ ADDRESS: MAIN 0x001805d6 }
procedure TBitmapToggle.Draw(C: Pointer);
var
  DestinationDC, SourceDC: HDC;
  Toggle: TBitmapToggle absolute Self;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(C)).Handle;
{$ELSE}
  DestinationDC := TImage(C).Canvas.Handle;
{$ENDIF}
  if Toggle.Selected <> 0 then
    SourceDC := Toggle.SelectedBitmap^.Canvas.Handle
  else
    SourceDC := Toggle.NormalBitmap^.Canvas.Handle;
  { The original passes Height for both the blit width and height. }
  WinProcs.BitBlt(DestinationDC, Toggle.Left, Toggle.Top, Toggle.Height, Toggle.Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190666 }
{ ADDRESS: MAIN 0x00180666 }
function SelectBitmapToggleAtPoint(PointerX, PointerY: Word; Image: Pointer; var ToggleStorage): Boolean;
var
  Toggle: TBitmapToggleCallView absolute ToggleStorage;
  Bounds: TControlBoundsView absolute ToggleStorage;
begin
  if ControlContainsPoint(PointerX, PointerY, Bounds) and (Toggle.Selected = 0) then
  begin
    Toggle.Selected := 1;
    Toggle.OnStateChange;
    Toggle.Activate;
    Toggle.Draw(Image);
    SelectBitmapToggleAtPoint := True;
  end
  else
    SelectBitmapToggleAtPoint := False;
end;

{ ADDRESS: ENGLISH 0x001906c7 }
{ ADDRESS: MAIN 0x001806c7 }
procedure SelectBitmapToggle(Image: Pointer; var ToggleStorage);
var
  Toggle: TBitmapToggleCallView absolute ToggleStorage;
begin
  Toggle.Selected := 1;
  Toggle.OnStateChange;
  Toggle.Activate;
  Toggle.Draw(Image);
end;

{ ADDRESS: ENGLISH 0x001906fe }
{ ADDRESS: MAIN 0x001806fe }
procedure TBitmapToggle.ClearSelection(C: Pointer);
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
begin
end;

{ ADDRESS: ENGLISH 0x0019072c }
{ ADDRESS: MAIN 0x0018072c }
constructor TExtendedBitmapToggle.Initialize(NormalBitmapRef, SelectedBitmapRef: POwnedBitmapReference; Caption: string;
  InitialTextAlignment, InitialFontIndex, InitialSelectedFontIndex: Word;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(NormalBitmapRef, SelectedBitmapRef, Caption, InitialTextAlignment, InitialFontIndex, InitialLeft,
    InitialTop, InitialWidth, InitialHeight);
  SelectedFontIndex := InitialSelectedFontIndex;
end;

{ ADDRESS: ENGLISH 0x00190797 }
{ ADDRESS: MAIN 0x00180797 }
function ToggleSelectionAtPoint(PointerX, PointerY: Word; Image: Pointer; var ToggleStorage): Byte;
var
  Toggle: TBitmapToggleCallView absolute ToggleStorage;
  Bounds: TControlBoundsView absolute ToggleStorage;
begin
  if ControlContainsPoint(PointerX, PointerY, Bounds) then
  begin
    Toggle.Selected := Byte(Toggle.Selected = 0);
    Toggle.OnStateChange;
    Toggle.Activate;
    Toggle.Draw(Image);
    ToggleSelectionAtPoint := 1;
  end
  else
    ToggleSelectionAtPoint := 0;
end;

{ ADDRESS: ENGLISH 0x001907fa }
{ ADDRESS: MAIN 0x001807fa }
procedure ToggleBitmapSelection(Image: Pointer; var ToggleStorage);
var
  Toggle: TBitmapToggleCallView absolute ToggleStorage;
begin
  Toggle.Selected := Byte(Toggle.Selected = 0);
  Toggle.OnStateChange;
  Toggle.Activate;
  Toggle.Draw(Image);
end;

{ ADDRESS: ENGLISH 0x0019083b }
{ ADDRESS: MAIN 0x0018083b }
constructor TBitmapButton.Initialize(NormalBitmapRef, PressedBitmapRef: POwnedBitmapReference; Caption: string;
  InitialFontIndex: Word; InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  NormalBitmap := NormalBitmapRef;
  PressedBitmap := PressedBitmapRef;
  Pressed := 0;
  Text := Caption;
  FontIndex := InitialFontIndex;
end;

{ ADDRESS: ENGLISH 0x001908cb }
{ ADDRESS: MAIN 0x001808cb }
procedure TBitmapButton.Draw(C: Pointer);
var
  DestinationDC, SourceDC: HDC;
  Button: TBitmapButton absolute Self;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(C)).Handle;
{$ELSE}
  DestinationDC := TImage(C).Canvas.Handle;
{$ENDIF}
  if Button.Pressed <> 0 then
    SourceDC := Button.PressedBitmap^.Canvas.Handle
  else
    SourceDC := Button.NormalBitmap^.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, Button.Left, Button.Top, Button.Width, Button.Height, SourceDC, 0, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x00190958 }
{ ADDRESS: MAIN 0x00180958 }
function TBitmapButton.HandleMouseDown(PointerX, PointerY: Word; C: Pointer): Boolean;
var
  Button: TBitmapButton absolute Self;
  Bounds: TControlBoundsView absolute Self;
begin
  if ControlContainsPoint(PointerX, PointerY, Bounds) then
  begin
    Button.Pressed := 1;
    Button.Draw(C);
    HandleMouseDown := True;
  end
  else
    HandleMouseDown := False;
end;

{ ADDRESS: ENGLISH 0x00190998 }
{ ADDRESS: MAIN 0x00180998 }
function TBitmapButton.HandleMouseUp(PointerX, PointerY: Word; C: Pointer): Boolean;
var
  Button: TBitmapButton absolute Self;
  Bounds: TControlBoundsView absolute Self;
begin
  if Button.Pressed <> 0 then
  begin
    Button.Pressed := 0;
    Button.Draw(C);
    if ControlContainsPoint(PointerX, PointerY, Bounds) then Button.Activate;
    HandleMouseUp := True;
  end
  else
    HandleMouseUp := False;
end;

{ ADDRESS: ENGLISH 0x001909eb }
{ ADDRESS: MAIN 0x001809eb }
constructor TBitmapSlider.Initialize(DecreaseBitmapRef, IncreaseBitmapRef,
  DecreasePressedBitmapRef, IncreasePressedBitmapRef, ThumbBitmapRef, TrackBitmapRef: POwnedBitmapReference;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  Horizontal := Byte(InitialWidth >= InitialHeight);
  Images[DecreaseImageSlot] := DecreaseBitmapRef;
  Images[IncreaseImageSlot] := IncreaseBitmapRef;
  Images[DecreasePressedImageSlot] := DecreasePressedBitmapRef;
  Images[IncreasePressedImageSlot] := IncreasePressedBitmapRef;
  Images[ThumbImageSlot] := ThumbBitmapRef;
  Images[TrackImageSlot] := TrackBitmapRef;
  { The repeated stores are kept: dropping them changes the generated code. }
  Top := InitialTop;
  Left := InitialLeft;
  Width := InitialWidth;
  Height := InitialHeight;
  Minimum := 0;
  Maximum := 100;
  Value := 1;
  Step := 1;
  Page := 10;
  InteractionState := SliderIdle;
  PointerX := 0;
  PointerY := 0;
end;

{ ADDRESS: ENGLISH 0x00190aec }
{ ADDRESS: MAIN 0x00180aec }
procedure TBitmapSlider.Draw(C: Pointer);
var
  DestinationDC, SourceDC: HDC;
  Slider: TBitmapSlider absolute Self;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(C)).Handle;
{$ELSE}
  DestinationDC := TImage(C).Canvas.Handle;
{$ENDIF}
  SourceDC := Slider.Images[TrackImageSlot]^.Canvas.Handle;
  if Slider.Horizontal <> 0 then
    WinProcs.BitBlt(DestinationDC, Slider.Left + Slider.Height, Slider.Top, Slider.Width - 2 * Slider.Height, Slider.Height,
      SourceDC, 0, 0, SRCCOPY)
  else
    WinProcs.BitBlt(DestinationDC, Slider.Left, Slider.Top + Slider.Width, Slider.Width, Slider.Height - 2 * Slider.Width,
      SourceDC, 0, 0, SRCCOPY);
  if Slider.InteractionState = SliderDecreaseArrow then
    SourceDC := Slider.Images[DecreasePressedImageSlot]^.Canvas.Handle
  else
    SourceDC := Slider.Images[DecreaseImageSlot]^.Canvas.Handle;
  if Slider.Horizontal <> 0 then
    WinProcs.BitBlt(DestinationDC, Slider.Left, Slider.Top, Slider.Height, Slider.Height, SourceDC, 0, 0, SRCCOPY)
  else
    WinProcs.BitBlt(DestinationDC, Slider.Left, Slider.Top, Slider.Width, Slider.Width, SourceDC, 0, 0, SRCCOPY);
  if Slider.InteractionState = SliderIncreaseArrow then
    SourceDC := Slider.Images[IncreasePressedImageSlot]^.Canvas.Handle
  else
    SourceDC := Slider.Images[IncreaseImageSlot]^.Canvas.Handle;
  if Slider.Horizontal <> 0 then
    WinProcs.BitBlt(DestinationDC, Slider.Left + Slider.Width - Slider.Height, Slider.Top, Slider.Height, Slider.Height,
      SourceDC, 0, 0, SRCCOPY)
  else
    WinProcs.BitBlt(DestinationDC, Slider.Left, Slider.Top + Slider.Height - Slider.Width, Slider.Width, Slider.Width,
      SourceDC, 0, 0, SRCCOPY);
  if Slider.Maximum - Slider.Minimum <> 0 then
  begin
    SourceDC := Slider.Images[ThumbImageSlot]^.Canvas.Handle;
    if Slider.Horizontal <> 0 then
      WinProcs.BitBlt(DestinationDC,
        LongInt(Slider.Left + Slider.Height) + LongInt(Slider.Width - 3 * Slider.Height) * (Slider.Value - Slider.Minimum) div
          (Slider.Maximum - Slider.Minimum),
        Slider.Top, Slider.Height, Slider.Height, SourceDC, 0, 0, SRCCOPY)
    else
      WinProcs.BitBlt(DestinationDC, Slider.Left,
        LongInt(Slider.Top + Slider.Width) + LongInt(Slider.Height - 3 * Slider.Width) * (Slider.Value - Slider.Minimum) div
          (Slider.Maximum - Slider.Minimum),
        Slider.Width, Slider.Width, SourceDC, 0, 0, SRCCOPY);
  end;
end;

{ ADDRESS: ENGLISH 0x00190e21 }
{ ADDRESS: MAIN 0x00180e21 }
procedure BeginSliderInteraction(HitPart: Byte; var SliderStorage);
var
  Slider: TBitmapSliderCallView absolute SliderStorage;
begin
  Slider.InteractionState := HitPart;
  case Slider.InteractionState of
    SliderDecreaseArrow, SliderIncreaseArrow:
      begin
        Slider.Changed := 1;
        Slider.OnArrowPress;
      end;
    SliderPageDecrease:
      begin
        Slider.Value := Slider.Value - Slider.Page;
        if Slider.Value < Slider.Minimum then Slider.Value := Slider.Minimum;
        Slider.InteractionState := SliderIdle;
        Slider.Changed := 1;
        Slider.OnPageStep;
      end;
    SliderPageIncrease:
      begin
        Slider.Value := Slider.Value + Slider.Page;
        if Slider.Value > Slider.Maximum then Slider.Value := Slider.Maximum;
        Slider.InteractionState := SliderIdle;
        Slider.Changed := 1;
        Slider.OnPageStep;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00190f10 }
{ ADDRESS: MAIN 0x00180f10 }
procedure FinishSliderInteraction(HitPart: Byte; var SliderStorage);
var
  Slider: TBitmapSliderCallView absolute SliderStorage;
begin
  if Slider.InteractionState = HitPart then
    case Slider.InteractionState of
      SliderDecreaseArrow:
        begin
          Slider.Value := Slider.Value - Slider.Step;
          if Slider.Value < Slider.Minimum then Slider.Value := Slider.Minimum;
          Slider.Changed := 1;
          Slider.OnRelease;
        end;
      SliderIncreaseArrow:
        begin
          Slider.Value := Slider.Value + Slider.Step;
          if Slider.Value > Slider.Maximum then Slider.Value := Slider.Maximum;
          Slider.Changed := 1;
          Slider.OnRelease;
        end;
    end;
  Slider.InteractionState := SliderIdle;
end;

{ ADDRESS: ENGLISH 0x00190fe3 }
{ ADDRESS: MAIN 0x00180fe3 }
function HandleSliderMouseDown(PointerX, PointerY: Integer; Image: Pointer; var SliderStorage): Boolean;
var
  Slider: TBitmapSliderCallView absolute SliderStorage;
  Bounds: TControlBoundsView absolute SliderStorage;
begin
  Slider.Changed := 0;
  if ControlContainsPoint(PointerX, PointerY, Bounds) and (Slider.Maximum - Slider.Minimum <> 0) then
  begin
    Slider.PointerX := PointerX - Slider.Left;
    Slider.PointerY := PointerY - Slider.Top;
    if Slider.Horizontal <> 0 then
    begin
      if Slider.PointerX <= Slider.Height then
        BeginSliderInteraction(SliderDecreaseArrow, SliderStorage)
      else if Slider.PointerX <= Slider.Height +
        LongInt(Slider.Width - 3 * Slider.Height) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
        BeginSliderInteraction(SliderPageDecrease, SliderStorage)
      else if Slider.PointerX <= 2 * Slider.Height +
        LongInt(Slider.Width - 3 * Slider.Height) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
        BeginSliderInteraction(SliderThumb, SliderStorage)
      else if Slider.PointerX <= Slider.Width - Slider.Height then
        BeginSliderInteraction(SliderPageIncrease, SliderStorage)
      else
        BeginSliderInteraction(SliderIncreaseArrow, SliderStorage);
      Slider.PointerX := Slider.PointerX - (Slider.Height + LongInt(Slider.Width - 3 * Slider.Height) *
          (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum));
    end
    else
    begin
      if Slider.PointerY <= Slider.Width then
        BeginSliderInteraction(SliderDecreaseArrow, SliderStorage)
      else if Slider.PointerY <= Slider.Width +
        LongInt(Slider.Height - 3 * Slider.Width) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
        BeginSliderInteraction(SliderPageDecrease, SliderStorage)
      else if Slider.PointerY <= 2 * Slider.Width +
        LongInt(Slider.Height - 3 * Slider.Width) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
        BeginSliderInteraction(SliderThumb, SliderStorage)
      else if Slider.PointerY <= Slider.Height - Slider.Width then
        BeginSliderInteraction(SliderPageIncrease, SliderStorage)
      else
        BeginSliderInteraction(SliderIncreaseArrow, SliderStorage);
      Slider.PointerY := Slider.PointerY - (Slider.Width + LongInt(Slider.Height - 3 * Slider.Width) *
          (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum));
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
var
  Slider: TBitmapSliderCallView absolute SliderStorage;
  Bounds: TControlBoundsView absolute SliderStorage;
  HorizontalTravel, VerticalTravel: Integer;
  PreviousValue: LongInt;
begin
  Slider.Changed := 0;
  if (Slider.InteractionState = SliderThumb) and ControlContainsPoint(PointerX, PointerY, Bounds) and
    (Slider.Maximum - Slider.Minimum <> 0) then
  begin
    PreviousValue := Slider.Value;
    if Slider.Horizontal <> 0 then
    begin
      PointerX := PointerX - Slider.Left;
      HorizontalTravel := PointerX - Slider.PointerX - Slider.Height;
      if HorizontalTravel < 0 then
        HorizontalTravel := 0
      else if HorizontalTravel > Slider.Width - 3 * Slider.Height then
        HorizontalTravel := Slider.Width - 3 * Slider.Height;
      Slider.Value :=
        (LongInt(HorizontalTravel) * (Slider.Maximum - Slider.Minimum) + (Slider.Width - 3 * Slider.Height) div 2) div
        (Slider.Width - 3 * Slider.Height) + Slider.Minimum;
    end
    else
    begin
      PointerY := PointerY - Slider.Top;
      VerticalTravel := PointerY - Slider.PointerY - Slider.Width;
      if VerticalTravel < 0 then
        VerticalTravel := 0
      else if VerticalTravel > Slider.Height - 3 * Slider.Width then
        VerticalTravel := Slider.Height - 3 * Slider.Width;
      Slider.Value :=
        (LongInt(VerticalTravel) * (Slider.Maximum - Slider.Minimum) + (Slider.Height - 3 * Slider.Width) div 2) div
        (Slider.Height - 3 * Slider.Width) + Slider.Minimum;
    end;
    Slider.Changed := Byte(PreviousValue <> Slider.Value);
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
var
  Slider: TBitmapSliderCallView absolute SliderStorage;
  Bounds: TControlBoundsView absolute SliderStorage;
begin
  Slider.Changed := 0;
  if ControlContainsPoint(PointerX, PointerY, Bounds) and (Slider.Maximum - Slider.Minimum <> 0) then
  begin
    Slider.PointerX := PointerX - Slider.Left;
    Slider.PointerY := PointerY - Slider.Top;
    if Slider.Horizontal <> 0 then
    begin
      if Slider.PointerX <= Slider.Height then
        FinishSliderInteraction(SliderDecreaseArrow, SliderStorage)
      else if Slider.PointerX <= Slider.Height +
        LongInt(Slider.Width - 3 * Slider.Height) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
        FinishSliderInteraction(SliderPageDecrease, SliderStorage)
      else if Slider.PointerX <= 2 * Slider.Height +
        LongInt(Slider.Width - 3 * Slider.Height) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
        FinishSliderInteraction(SliderThumb, SliderStorage)
      else if Slider.PointerX <= Slider.Width - Slider.Height then
        FinishSliderInteraction(SliderPageIncrease, SliderStorage)
      else
        FinishSliderInteraction(SliderIncreaseArrow, SliderStorage);
    end
    else if Slider.PointerY <= Slider.Width then
      FinishSliderInteraction(SliderDecreaseArrow, SliderStorage)
    else if Slider.PointerY <= Slider.Width +
      LongInt(Slider.Height - 3 * Slider.Width) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
      FinishSliderInteraction(SliderPageDecrease, SliderStorage)
    else if Slider.PointerY <= 2 * Slider.Width +
      LongInt(Slider.Height - 3 * Slider.Width) * (Slider.Value - Slider.Minimum) div (Slider.Maximum - Slider.Minimum) then
      FinishSliderInteraction(SliderThumb, SliderStorage)
    else if Slider.PointerY <= Slider.Height - Slider.Width then
      FinishSliderInteraction(SliderPageIncrease, SliderStorage)
    else
      FinishSliderInteraction(SliderIncreaseArrow, SliderStorage);
  end
  else if (Slider.Enabled <> 0) and (Slider.InteractionState <> SliderIdle) then
  begin
    Slider.InteractionState := SliderIdle;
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
begin
end;

{ ADDRESS: ENGLISH 0x00191922 }
{ ADDRESS: MAIN 0x00181922 }
procedure TBitmapSlider.OnRelease;
begin
end;

{ ADDRESS: ENGLISH 0x00191929 }
{ ADDRESS: MAIN 0x00181929 }
procedure TBitmapSlider.OnPageStep;
begin
end;

{ ADDRESS: ENGLISH 0x00191930 }
{ ADDRESS: MAIN 0x00181930 }
constructor TTextInput.Initialize(MaximumLength: Byte; InitialText: string;
  InitialInactiveFontIndex, InitialActiveFontIndex: Word;
  InitialLeft, InitialTop, InitialWidth, InitialHeight: Integer);
begin
  inherited Initialize(InitialLeft, InitialTop, InitialWidth, InitialHeight, 0);
  ActiveFontIndex := InitialActiveFontIndex;
  Focused := 0;
  InactiveFontIndex := InitialInactiveFontIndex;
  UnusedTextInputByte := 0;
  Text := InitialText;
  MaxLength := MaximumLength;
  Cursor := Length(Text);
end;

{ ADDRESS: ENGLISH 0x001919c0 }
{ ADDRESS: MAIN 0x001819c0 }
procedure TTextInput.Draw(C: Pointer);
begin
  inherited Draw(C);
end;

{ ADDRESS: ENGLISH 0x001919d7 }
{ ADDRESS: MAIN 0x001819d7 }
function HandleTextInputKeyDown(Key: Word; ShiftFlags: Byte; Image: Pointer; var BackgroundSlot; var InputStorage): Boolean;
type
  TUiShift = set of 0..15;
var
  Input: TTextInputCallView absolute InputStorage;
  Background: TBitmap absolute BackgroundSlot;
  Handled: Boolean;
  Shift: TUiShift absolute ShiftFlags;
begin
  if Input.Focused <> 0 then
  begin
    Handled := True;
    case Key of
      Ord('A')..Ord('Z'):
        if 0 in Shift then
          InsertTextInputCharacter(ShortInt(Key), InputStorage)
        else
          InsertTextInputCharacter(ShortInt(Key - Ord('A') + Ord('a')), InputStorage);
      222: { German-layout key for A-umlaut (Latin-1 196 and 228) }
        if 0 in Shift then
          InsertTextInputCharacter(-60, InputStorage)
        else
          InsertTextInputCharacter(-28, InputStorage);
      192: { German-layout key for O-umlaut (Latin-1 214 and 246) }
        if 0 in Shift then
          InsertTextInputCharacter(-42, InputStorage)
        else
          InsertTextInputCharacter(-10, InputStorage);
      186: { German-layout key for U-umlaut (Latin-1 220 and 252) }
        if 0 in Shift then
          InsertTextInputCharacter(-36, InputStorage)
        else
          InsertTextInputCharacter(-4, InputStorage);
      219: { German-layout key for sharp s (Latin-1 223); Shift gives '?' }
        if 0 in Shift then
          InsertTextInputCharacter(Ord('?'), InputStorage)
        else
          InsertTextInputCharacter(-33, InputStorage);
      Ord('0')..Ord('9'), Ord(' '): InsertTextInputCharacter(ShortInt(Key), InputStorage);
      VK_NUMPAD0..VK_NUMPAD9: InsertTextInputCharacter(ShortInt(Key + Ord('0') - VK_NUMPAD0), InputStorage);
      VK_BACK:
        if Input.Cursor > 0 then
        begin
          Delete(Input.Text, Input.Cursor, 1);
          Dec(Input.Cursor);
        end;
      VK_HOME: Input.Cursor := 0;
      VK_END: Input.Cursor := Length(Input.Text);
      VK_DELETE: if Input.Cursor < Length(Input.Text) then Delete(Input.Text, Input.Cursor + 1, 1);
      VK_LEFT: if Input.Cursor > 0 then Dec(Input.Cursor);
      VK_RIGHT: if Input.Cursor < Length(Input.Text) then Inc(Input.Cursor);
      VK_RETURN:
        begin
          Input.Activate;
          Input.Focused := 0;
        end;
    else
      Handled := False;
    end;
    if Handled then
    begin
      Input.RestoreBackground(Image, Background);
      Input.Draw(Image);
    end;
    HandleTextInputKeyDown := Handled;
  end
  else
    HandleTextInputKeyDown := False;
end;

{ ADDRESS: ENGLISH 0x00191c1b }
{ ADDRESS: MAIN 0x00181c1b }
function HandleTextInputPointer(PointerX, PointerY: Word; Image: Pointer; var BackgroundSlot; var InputStorage): Boolean;
var
  Input: TTextInputCallView absolute InputStorage;
  Bounds: TControlBoundsView absolute InputStorage;
  Background: TBitmap absolute BackgroundSlot;
begin
  if ControlContainsPoint(PointerX, PointerY, Bounds) and (Input.Focused = 0) then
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
  else
    HandleTextInputPointer := False;
end;

{ ADDRESS: ENGLISH 0x00191cc1 }
{ ADDRESS: MAIN 0x00181cc1 }
procedure InsertTextInputCharacter(CharacterCode: ShortInt; var InputStorage);
var
  Input: TTextInputCallView absolute InputStorage;
begin
  if Length(Input.Text) < Input.MaxLength then
  begin
    Inc(Input.Cursor);
    Insert(Char(CharacterCode), Input.Text, Input.Cursor);
  end;
end;
{$IFDEF HD_WIN32}
initialization
  if TForm.InstanceSize <> VclFormBytes then
    raise Exception.Create('Unsupported Win32 VCL form layout');
{$ENDIF}
end.
