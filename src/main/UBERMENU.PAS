unit ubermenu;
{ Pascal reconstruction of German code segment 16 (15517 bytes).
  Role: form Tumenuform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
  PMenuEntryView = ^TMenuEntryView;
  TMenuEntryView = packed record
    BuildingKind, WeightedTargetPercent, DistanceLookupValue: Byte;
    TileX, TileY: SmallInt;
    Condition: Byte;
    Next: PMenuEntryView;
    case Byte of
      0: (RequestedQuantity: LongInt; ClassZeroCount: SmallInt; UnitFee: LongInt);
      1: (AllocatedQuantity, CategoryRequestedQuantity: LongInt; ValueBand, AllocatedPercent: Byte; CategoryPrice: LongInt);
  end;
  TMenuEntryTable = array[0..500] of PMenuEntryView;
  PMenuEntryTable = ^TMenuEntryTable;
  TMenuTextLines = array[0..10] of string[255];
  PMenuTextLines = ^TMenuTextLines;
  TMenuScrollBar = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TMenuRepairButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TMenuLocateButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TMenuDecreaseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TMenuIncreaseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TMenuCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TMenuButtonState = packed record
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    VMTOffset: Word;
    BitmapButtonFields: array[0..266] of Byte;
  end;
  TMenuImageView = packed record
    OpaqueHead: array[0..1] of Byte;
  end;
  PMenuImageView = ^TMenuImageView;
  TMenuScrollState = packed record
    SliderPrefixBeforeMinimum: array[0..35] of Byte;
    Minimum: LongInt;
    Maximum: LongInt;
    Value: LongInt;
    SliderTailAfterValue: array[0..13] of Byte;
  end;
  TMenuWindowState = packed record
{$IFDEF HD_WIN32}
    FormFields: array[1..VclFormBytes] of Byte;
{$ELSE}
    FormFieldsBeforeWidth: array[0..33] of Byte;
    Width, Height: Integer;
    FieldsBeforeVisible: array[0..2] of Byte;
    Visible: Byte;
    FormFieldsAfterVisible: array[0..337] of Byte;
{$ENDIF}
    Image: PMenuImageView;
    ScrollUpBitmap: Graphics.TBitmap;
    ScrollUpPressedBitmap: Graphics.TBitmap;
    ScrollDownBitmap: Graphics.TBitmap;
    ScrollDownPressedBitmap: Graphics.TBitmap;
    DecreaseBitmap: Graphics.TBitmap;
    DecreasePressedBitmap: Graphics.TBitmap;
    IncreaseBitmap: Graphics.TBitmap;
    IncreasePressedBitmap: Graphics.TBitmap;
    ScrollThumbBitmap: Graphics.TBitmap;
    ScrollTrackBitmap: Graphics.TBitmap;
    MenuButtonBitmap: Graphics.TBitmap;
    MenuButtonPressedBitmap: Graphics.TBitmap;
    CloseBitmap: Graphics.TBitmap;
    ClosePressedBitmap: Graphics.TBitmap;
    PercentGaugeBitmap: Graphics.TBitmap;
{$IFDEF HD_WIN32}
    RepairButton, LocateButton, DecreaseButton, IncreaseButton, CloseButton: UIBASE.TBitmapButton;
{$ELSE}
    RepairButton, LocateButton, DecreaseButton, IncreaseButton, CloseButton: TMenuButtonState;
{$ENDIF}
    TitleDragging: Byte;
    TitleDragOffset, TitleDragPosition: WinTypes.TPoint;
    TitleExpandedHeight: Word;
    TitleCollapsed: Byte;
    BackgroundBitmap: Graphics.TBitmap;
    ScrollBar: {$IFDEF HD_WIN32}TMenuScrollBar{$ELSE}TMenuScrollState{$ENDIF};
  end;
  PMenuWindowState = ^TMenuWindowState;
  { Call view only: no instance or VMT of this type is constructed. }
  TMenuControlCalls = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(Control: Pointer); virtual;
    procedure Disable(Control, Bitmap: Pointer); virtual;
    procedure Draw(Control: Pointer); virtual;
    procedure RestoreBackground(Control, Bitmap: Pointer); virtual;
    function MouseDown(X, Y: Integer; Control: Pointer): Boolean; virtual;
    function MouseUp(X, Y: Integer; Control: Pointer): Boolean; virtual;
  end;
  PMenuControlCalls = ^TMenuControlCalls;

procedure RefreshMenu;
procedure DrawMenuRows(UnusedMode: Word);
procedure MenuControlNoOp(UnusedReceiver: Pointer);
procedure HideMenu(Window: Pointer);
procedure ShowMenu(var State: TMenuWindowState);
procedure LoadMenuText(UnusedReceiver: Pointer);
procedure InitializeMenu(var State: TMenuWindowState);
procedure ReleaseMenuResources(Window: Pointer);
function CanExtendConstructionDragLine(TileX, TileY: Word): Boolean;
function CanPlaceConstructionGroundTile(TileX, TileY: Word): Boolean;
function CanPlaceConstructionCrossingTile(TileX, TileY: Word): Boolean;
procedure PlaceConstructionGroundTile(TileX, TileY: Word);
procedure RefreshAdjacentConstructionTiles(TileX, TileY: Word);
procedure BeginConstructionLineDrag;
procedure PlaceSelectedConstructionLine;
function TryPlaceOwnedTileLine(Owner, StartX, StartY, EndX, EndY: Byte;
  var LastX, LastY: Byte; var NewlyOwnedTileCount: LongInt): Boolean;
procedure WriteConstructionDragState(var Stream: file);
procedure ReadConstructionDragState(var Stream: file);

type
  Tumenuform = class(TForm)
    bild: TImage;
  private
    ScrollUpBitmap, ScrollUpPressedBitmap: Graphics.TBitmap;
    ScrollDownBitmap, ScrollDownPressedBitmap: Graphics.TBitmap;
    DecreaseBitmap, DecreasePressedBitmap: Graphics.TBitmap;
    IncreaseBitmap, IncreasePressedBitmap: Graphics.TBitmap;
    ScrollThumbBitmap, ScrollTrackBitmap: Graphics.TBitmap;
    MenuButtonBitmap, MenuButtonPressedBitmap: Graphics.TBitmap;
    CloseBitmap, ClosePressedBitmap, PercentGaugeBitmap: Graphics.TBitmap;
    RepairButton: TMenuRepairButton;
    LocateButton: TMenuLocateButton;
    DecreaseButton: TMenuDecreaseButton;
    IncreaseButton: TMenuIncreaseButton;
    CloseButton: TMenuCloseButton;
    TitleDragging: Byte;
    TitleDragOffset, TitleDragPosition: WinTypes.TPoint;
    TitleExpandedHeight: Word;
    TitleCollapsed: Byte;
    BackgroundBitmap: Graphics.TBitmap;
    ScrollBar: TMenuScrollBar;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

{$I UBERMENU.INC}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF MULTIPLAYER}LANCMD, LANPLAY, {$ENDIF}{$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, DUMMY, BACKGROU, BAUMENU, SCHIRM, ENDE, GFX, WAVEFX, SCHLUSS, WORLDOBJ, CREDIT,
  SOUND, MAP;
{$ELSE}
uses {$IFDEF MULTIPLAYER}LANCMD, LANPLAY, {$ENDIF}
  WinProcs, BACKGROU, DUMMY, BAUMENU, SCHIRM, ENDE, GFX, SCHLUSS, WORLDOBJ, CREDIT, SOUND, MAP;
{$ENDIF}

procedure TMenuControlCalls.Activate;
begin
end;

procedure TMenuControlCalls.Enable(Control: Pointer);
begin
end;

procedure TMenuControlCalls.Disable(Control, Bitmap: Pointer);
begin
end;

procedure TMenuControlCalls.Draw(Control: Pointer);
begin
end;

procedure TMenuControlCalls.RestoreBackground(Control, Bitmap: Pointer);
begin
end;

function TMenuControlCalls.MouseDown(X, Y: Integer; Control: Pointer): Boolean;
begin
  MouseDown := False;
end;

function TMenuControlCalls.MouseUp(X, Y: Integer; Control: Pointer): Boolean;
begin
  MouseUp := False;
end;

{ ADDRESS: MAIN 0x00100123 }
procedure RefreshMenu;
var
  State: PMenuWindowState absolute MenuWindowOffset;
begin
  if {$IFDEF HD_WIN32}TForm(State).Visible{$ELSE}State^.Visible <> 0{$ENDIF} then
  begin
    DrawMenuRows(MenuMode);
    Tumenuform(State).bild.Refresh;
  end;
end;

{ ADDRESS: MAIN 0x0010014c }
procedure TMenuRepairButton.Activate;
var
  Selected: SmallInt absolute MenuSelectedIndex;
  Limit: SmallInt absolute MenuLastEntryIndex;
  Entries: PMenuEntryTable absolute MenuEntriesOffset;
begin
  if Selected <= Limit then
  begin
{$IFDEF MULTIPLAYER}
    if LanMatch then
      with Entries^[Selected]^ do
      begin
        if TileOwnerIdMap^[TileX, TileY] <> ActiveCompany then Exit;
        if LANPLAY.IsGuest then
        begin
          LANCMD.QueueBuildingAction(0, GFX.PackTile(TileX, TileY));
          DrawMenuRows(MenuMode);
          Exit;
        end;
      end;
{$ENDIF}
    RepairBuilding(Entries^[Selected], {$IFDEF MULTIPLAYER}ActiveCompany{$ELSE}1{$ENDIF});
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: MAIN 0x0010017f }
procedure TMenuLocateButton.Activate;
var
  Selected: SmallInt absolute MenuSelectedIndex;
  Limit: SmallInt absolute MenuLastEntryIndex;
  Entries: PMenuEntryTable absolute MenuEntriesOffset;
begin
  if Selected <= Limit then
    with Entries^[Selected]^ do
      RecenterMainMapViewport(TileX, TileY, @SCHIRM.TMainWindowStateView(MainScreenFormPtr^));
end;

{ ADDRESS: MAIN 0x001001b2 }
procedure TMenuDecreaseButton.Activate;
var
  Selected: SmallInt absolute MenuSelectedIndex;
  Limit: SmallInt absolute MenuLastEntryIndex;
  Entries: PMenuEntryTable absolute MenuEntriesOffset;
begin
  if Selected <= Limit then
  begin
{$IFDEF MULTIPLAYER}
    if LanMatch then
      with Entries^[Selected]^ do
      begin
        if TileOwnerIdMap^[TileX, TileY] <> ActiveCompany then Exit;
        if LANPLAY.IsGuest then
        begin
          LANCMD.QueueBuildingAction(1, GFX.PackTile(TileX, TileY));
          DrawMenuRows(MenuMode);
          Exit;
        end;
      end;
{$ENDIF}
    case MenuMode of
      0, 1:
        with Entries^[Selected]^ do
          UnitFee := StepFeeDown(UnitFee);
    else
      with Entries^[Selected]^ do
        CategoryPrice := StepPriceDown(CategoryPrice);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: MAIN 0x00100235 }
procedure TMenuIncreaseButton.Activate;
var
  Selected: SmallInt absolute MenuSelectedIndex;
  Limit: SmallInt absolute MenuLastEntryIndex;
  Entries: PMenuEntryTable absolute MenuEntriesOffset;
begin
  if Selected <= Limit then
  begin
{$IFDEF MULTIPLAYER}
    if LanMatch then
      with Entries^[Selected]^ do
      begin
        if TileOwnerIdMap^[TileX, TileY] <> ActiveCompany then Exit;
        if LANPLAY.IsGuest then
        begin
          LANCMD.QueueBuildingAction(2, GFX.PackTile(TileX, TileY));
          DrawMenuRows(MenuMode);
          Exit;
        end;
      end;
{$ENDIF}
    case MenuMode of
      0, 1:
        with Entries^[Selected]^ do
          UnitFee := StepFeeUp(UnitFee);
    else
      with Entries^[Selected]^ do
        CategoryPrice := StepPriceUp(CategoryPrice, BuildingKind);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: MAIN 0x001002bc }
procedure TMenuCloseButton.Activate;
type
  PByteValue = ^Byte;
var
  Menu: Pointer absolute MenuWindowOffset;
begin
  HideMenu(@PByteValue(Menu)^);
  ReleaseMenuResources(@PByteValue(Menu)^);
end;

{ ADDRESS: MAIN 0x001002d9 }
procedure DrawMenuRows(UnusedMode: Word);
type
  TMenuRowColorView = packed record
    Prefix: array[0..379] of Byte;
    Values: array[Boolean] of Word;
  end;
var
  Colors: TMenuRowColorView absolute SCHLUSS.Data3200;
  UnusedFrameWord: Integer;
  FirstChild, SecondChild: PMenuEntryView;
  Count, Index: Integer;
  Menu: Tumenuform absolute MenuWindowOffset;
  Mode: Word absolute MenuMode;
  Selected: SmallInt absolute MenuSelectedIndex;
  Entries: PMenuEntryTable absolute MenuEntriesOffset;
  Last: SmallInt absolute MenuLastEntryIndex;
  FirstChildHead: PMenuEntryView absolute FirstRegionChildHeadOffset;
  SecondChildHead: PMenuEntryView absolute SecondRegionChildHeadOffset;
begin
  UnusedFrameWord := 0;
{$IFDEF HD}
  WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, 0, 47, 290, 201, Menu.BackgroundBitmap.Canvas.Handle, 0, 47, SRCCOPY);
{$ELSE}
  WinProcs.BitBlt(Menu.bild.Canvas.Handle, 0, 47, 290, 201, Menu.BackgroundBitmap.Canvas.Handle, 0, 47, SRCCOPY);
{$ENDIF}
{$IFDEF HD}
  WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, 200, 265, 67, 16, Menu.BackgroundBitmap.Canvas.Handle, 200, 67, SRCCOPY);
{$ELSE}
  WinProcs.BitBlt(Menu.bild.Canvas.Handle, 200, 265, 67, 16, Menu.BackgroundBitmap.Canvas.Handle, 200, 67, SRCCOPY);
{$ENDIF}
  case Mode of
    0, 1:
      begin
        FirstChild := FirstChildHead;
        Count := 0;
        while FirstChild <> nil do
        begin
          with FirstChild^ do
            if (Count <= 500) and
              (TileOwnerIdMap^[TileX, TileY] = {$IFDEF MULTIPLAYER}ActiveCompany{$ELSE}1{$ENDIF}) and
              (GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[BuildingKind].ClassID = Mode) then
            begin
              Entries^[Count] := FirstChild;
              Inc(Count);
            end;
          FirstChild := FirstChild^.Next;
        end;
      end;
  else
    SecondChild := SecondChildHead;
    Count := 0;
    while SecondChild <> nil do
    begin
      with SecondChild^ do
        if (Count <= 500) and
          (TileOwnerIdMap^[TileX, TileY] = {$IFDEF MULTIPLAYER}ActiveCompany{$ELSE}1{$ENDIF}) and
          (GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[BuildingKind].ClassID = Mode) then
        begin
          Entries^[Count] := SecondChild;
          Inc(Count);
        end;
      SecondChild := SecondChild^.Next;
    end;
  end;
  Last := Count - 1;
  Menu.ScrollBar.Maximum := MaxInt32(0, LongInt(Last - 11));
  PMenuControlCalls(@Menu.ScrollBar)^.Draw(Menu.bild);
  for Count := 0 to 11 do
  begin
    Index := Count + Menu.ScrollBar.Value;
    if Index <= Last then
      case Mode of
        0, 1:
          with Entries^[Index]^ do
          begin
            DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 8, Count * 16 + 48, 100, 0, TextAlignLeft,
              BuildingShortNamesPtr^[BuildingKind]);
{$IFDEF HD}
            WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, 108, Count * 16 + 47, 32, 16,
{$ELSE}
            WinProcs.BitBlt(Menu.bild.Canvas.Handle, 108, Count * 16 + 47, 32, 16,
{$ENDIF}
              Menu.PercentGaugeBitmap.Canvas.Handle,
              (9 - (((LongInt(ClassZeroCount) * 100 div
                      GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[BuildingKind].Capacity) - 1) div 10)) * 32, 0,
              SRCCOPY);
            DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 108, Count * 16 + 48, 32, 0, TextAlignCenter,
              IntToStr(LongInt(ClassZeroCount) * 100 div
                  GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[BuildingKind].Capacity));
{$IFDEF HD}
            WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, 180, Count * 16 + 47, 32, 16,
{$ELSE}
            WinProcs.BitBlt(Menu.bild.Canvas.Handle, 180, Count * 16 + 47, 32, 16,
{$ENDIF}
              Menu.PercentGaugeBitmap.Canvas.Handle,
              (9 - (((LongInt(Condition) * 100 div 127) - 1) div 10)) * 32, 0, SRCCOPY);
            DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 180, Count * 16 + 48, 32, 0, TextAlignCenter,
              IntToStr(LongInt(Condition) * 100 div 127));
            DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 190, Count * 16 + 48, 100, 0, TextAlignRight,
              GFX.FormatScaledInteger(LongInt(ClassZeroCount) * UnitFee -
                  GFX.PBuildingPriceTable(BuildingPricesPtr)^[BuildingKind].MaintenanceCost));
          end;
      else
        with Entries^[Index]^ do
        begin
          DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 8, Count * 16 + 48, 100, 0, TextAlignLeft,
            BuildingShortNamesPtr^[BuildingKind]);
{$IFDEF HD}
          WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, 108, Count * 16 + 47, 32, 16,
{$ELSE}
          WinProcs.BitBlt(Menu.bild.Canvas.Handle, 108, Count * 16 + 47, 32, 16,
{$ENDIF}
            Menu.PercentGaugeBitmap.Canvas.Handle,
            (9 - ((Integer(AllocatedPercent) - 1) div 10)) * 32, 0, SRCCOPY);
          DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 108, Count * 16 + 48, 32, 0, TextAlignCenter,
            IntToStr(LongInt(AllocatedPercent)));
{$IFDEF HD}
          WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, 180, Count * 16 + 47, 32, 16,
{$ELSE}
          WinProcs.BitBlt(Menu.bild.Canvas.Handle, 180, Count * 16 + 47, 32, 16,
{$ENDIF}
            Menu.PercentGaugeBitmap.Canvas.Handle,
            (9 - (((LongInt(Condition) * 100 div 127) - 1) div 10)) * 32, 0, SRCCOPY);
          DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 180, Count * 16 + 48, 32, 0, TextAlignCenter,
            IntToStr(LongInt(Condition) * 100 div 127));
          DrawBitmapText(Menu.bild, Colors.Values[Index = Selected], 190, Count * 16 + 48, 100, 0, TextAlignRight,
            GFX.FormatScaledInteger(LongInt(AllocatedPercent) * CategoryPrice div 100 -
                GFX.PBuildingPriceTable(BuildingPricesPtr)^[BuildingKind].MaintenanceCost));
        end;
      end;
  end;
  if Selected <= Last then
    case Mode of
      0, 1:
        with Entries^[Selected]^ do
          DrawBitmapText(Menu.bild, 9, 200, 265, 67, 0, TextAlignCenter, GFX.FormatScaledInteger(UnitFee div 4));
    else
      with Entries^[Selected]^ do
        DrawBitmapText(Menu.bild, 9, 200, 265, 67, 0, TextAlignCenter,
          GFX.FormatScaledHundredths(((CategoryPrice * 100) div 30) div
              GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[BuildingKind].Capacity));
    end;
end;

{ ADDRESS: MAIN 0x00100be9 }
procedure TMenuScrollBar.Activate;
begin
  DrawMenuRows(MenuMode);
end;

{$F-}
{ ADDRESS: MAIN 0x00100bfb }
procedure DrawMenuModeHeader(SelectedMode: Integer);
var
  ButtonIndex: Integer;
  SourceDC: HDC;
  Menu: Tumenuform absolute MenuWindowOffset;
  Texts: PMenuTextLines absolute MenuTextTablePointer;
begin
  SourceDC := Graphics.TBitmap(SharedBitmapSlots.DisabledButtonBitmap).Canvas.Handle;
  for ButtonIndex := 0 to 10 do
    if ButtonIndex < 7 then
{$IFDEF HD}
      WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle,
   ButtonIndex * 25 + 8, 286, 25, 25, SourceDC, ButtonIndex * 25 + 264, 0, SRCCOPY)
{$ELSE}
      WinProcs.BitBlt(Menu.bild.Canvas.Handle, ButtonIndex * 25 + 8, 286, 25, 25, SourceDC, ButtonIndex * 25 + 264, 0, SRCCOPY)
{$ENDIF}
    else
{$IFDEF HD}
      WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, ButtonIndex * 25 + 8, 286, 25, 25,
{$ELSE}
      WinProcs.BitBlt(Menu.bild.Canvas.Handle, ButtonIndex * 25 + 8, 286, 25, 25,
{$ENDIF}
        SourceDC, (ButtonIndex + 1) * 25 + 264, 0, SRCCOPY);
  SourceDC := Graphics.TBitmap(SharedBitmapSlots.ButtonBitmap).Canvas.Handle;
{$IFDEF HD}
  WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle,
   184, 249, 99, 16, Menu.BackgroundBitmap.Canvas.Handle, 184, 249, SRCCOPY);
{$ELSE}
  WinProcs.BitBlt(Menu.bild.Canvas.Handle, 184, 249, 99, 16, Menu.BackgroundBitmap.Canvas.Handle, 184, 249, SRCCOPY);
{$ENDIF}
  case SelectedMode of
    0, 1: DrawBitmapText(Menu.bild, 9, 180, 249, 103, 0, TextAlignCenter, Texts^[6] + '_' + Texts^[7]);
  else
    DrawBitmapText(Menu.bild, 9, 180, 249, 103, 0, TextAlignCenter,
      GFX.GetMappedCategoryName(Byte(SelectedMode)) + '_' + PString(SharedTextPointers.CurrencyTextPtr)^);
  end;
  if SelectedMode < 7 then
  begin
{$IFDEF HD}
    WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, SelectedMode * 25 + 8, 286, 25, 25,
{$ELSE}
    WinProcs.BitBlt(Menu.bild.Canvas.Handle, SelectedMode * 25 + 8, 286, 25, 25,
{$ENDIF}
      SourceDC, SelectedMode * 25 + 264, 0, SRCCOPY);
    Menu.ScrollBar.Value := 0;
    DrawMenuRows(SelectedMode);
  end
  else
  begin
{$IFDEF HD}
    WinProcs.BitBlt(LogicalCanvas(Menu.bild).Handle, (SelectedMode - 1) * 25 + 8, 286, 25, 25,
{$ELSE}
    WinProcs.BitBlt(Menu.bild.Canvas.Handle, (SelectedMode - 1) * 25 + 8, 286, 25, 25,
{$ENDIF}
      SourceDC, SelectedMode * 25 + 264, 0, SRCCOPY);
    Menu.ScrollBar.Value := 0;
    DrawMenuRows(SelectedMode);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00100e8b }
procedure MenuControlNoOp(UnusedReceiver: Pointer);
begin
end;

{ ADDRESS: MAIN 0x00100e92 }
procedure HideMenu(Window: Pointer);
begin
  TForm(Window).Hide;
end;

{ ADDRESS: MAIN 0x00100ea8 }
procedure ShowMenu(var State: TMenuWindowState);
var
  Texts: PMenuTextLines absolute MenuTextTablePointer;
  Mode: Word absolute MenuMode;
  Menu: Pointer absolute MenuWindowOffset;
begin
  InitializeMenu(State);
  TForm(@State).Top := (Integer(DisplayHeight) - {$IFDEF HD_WIN32}TForm(@State){$ELSE}State{$ENDIF}.Height) div 2;
  TForm(@State).Left := (Integer(DisplayWidth) - {$IFDEF HD_WIN32}TForm(@State){$ELSE}State{$ENDIF}.Width) div 2;
{$IFDEF HD}
  LogicalCanvas(TImage(State.Image)).Draw(0, 0, Tumenuform(@State).BackgroundBitmap);
{$ELSE}
  TImage(State.Image).Canvas.Draw(0, 0, Tumenuform(@State).BackgroundBitmap);
{$ENDIF}
  PMenuControlCalls(@Tumenuform(@State).ScrollBar)^.Enable(State.Image);
  PMenuControlCalls(@Tumenuform(@State).RepairButton)^.Enable(State.Image);
  PMenuControlCalls(@Tumenuform(@State).LocateButton)^.Enable(State.Image);
  PMenuControlCalls(@Tumenuform(@State).DecreaseButton)^.Enable(State.Image);
  PMenuControlCalls(@Tumenuform(@State).IncreaseButton)^.Enable(State.Image);
  PMenuControlCalls(@Tumenuform(@State).CloseButton)^.Enable(State.Image);
  DrawMenuModeHeader(Mode);
  DrawBitmapText(State.Image, 1, 16, 1, 320, 0, TextAlignCenter, Texts^[0]);
  DrawBitmapText(State.Image, 9, 8, 32, 100, 0, TextAlignLeft, Texts^[1]);
  DrawBitmapText(State.Image, 9, 80, 32, 70, 0, TextAlignLeft, Texts^[2] + '_%');
  DrawBitmapText(State.Image, 9, 170, 32, 60, 0, TextAlignLeft, Texts^[3] + '_%');
  DrawBitmapText(State.Image, 9, 205, 32, 100, 0, TextAlignRight,
    Texts^[4] + '_' + PString(SharedTextPointers.CurrencyTextPtr)^);
  DrawBitmapText(State.Image, 9, 180, 249, 103, 0, TextAlignCenter, Texts^[6] + '_' + Texts^[7]);
  DrawMenuRows(Mode);
  TControl(State.Image).Refresh;
  TForm(Menu).Show;
end;

{ ADDRESS: MAIN 0x00101141 }
procedure LoadMenuText(UnusedReceiver: Pointer);
var
  DataFile: Text;
  DataLine: string[255];
  FilePath: string[22] absolute TextFilesDirectory;
  Texts: PMenuTextLines absolute MenuTextTablePointer;
begin
  {$I-}
  Assign(DataFile, FilePath + 'umenu.txt');
  Reset(DataFile);
  ReadLn(DataFile, DataLine);
  Texts^[0] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[1] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[2] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[3] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[4] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[5] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[6] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[7] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[8] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[9] := DataLine;
  ReadLn(DataFile, DataLine);
  Texts^[10] := DataLine;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x0010145f }
procedure InitializeMenu(var State: TMenuWindowState);
const
  ButtonBytes = 278 + ControlExtraBytes;
  MenuButtonSizeCheck = 1 div Ord((SizeOf(TMenuRepairButton) = ButtonBytes) and
      (SizeOf(TMenuLocateButton) = ButtonBytes) and (SizeOf(TMenuDecreaseButton) = ButtonBytes) and
      (SizeOf(TMenuIncreaseButton) = ButtonBytes) and (SizeOf(TMenuCloseButton) = ButtonBytes));
  MenuScrollBarSizeCheck = 1 div Ord(SizeOf(TMenuScrollBar) = {$IFDEF HD_WIN32}76{$ELSE}62{$ENDIF});
var
  Texts: PMenuTextLines absolute MenuTextTablePointer;
  Entries: Pointer absolute MenuEntriesOffset;
  Mode: SmallInt absolute MenuMode;
  Selected: SmallInt absolute MenuSelectedIndex;
begin
  Mode := 0;
  Selected := 0;
  GetMem(Texts, SizeOf(TMenuTextLines));
  GetMem(Entries, SizeOf(TMenuEntryTable));
  LoadMenuText(@State);
  Tumenuform(@State).ScrollUpBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).ScrollUpPressedBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).ScrollDownBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).ScrollDownPressedBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).DecreaseBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).DecreasePressedBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).IncreaseBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).IncreasePressedBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).ScrollThumbBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).ScrollTrackBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).MenuButtonBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).MenuButtonPressedBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).CloseBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).ClosePressedBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).PercentGaugeBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).BackgroundBitmap := Graphics.TBitmap.Create;
  Tumenuform(@State).BackgroundBitmap.LoadFromFile(BitmapDirectory + 'menu.bmp');
  Tumenuform(@State).ScrollUpBitmap.LoadFromFile(BitmapDirectory + 'menuscu.bmp');
  Tumenuform(@State).ScrollUpPressedBitmap.LoadFromFile(BitmapDirectory + 'menuscup.bmp');
  Tumenuform(@State).ScrollDownBitmap.LoadFromFile(BitmapDirectory + 'menuscd.bmp');
  Tumenuform(@State).ScrollDownPressedBitmap.LoadFromFile(BitmapDirectory + 'menuscdp.bmp');
  Tumenuform(@State).DecreaseBitmap.LoadFromFile(BitmapDirectory + 'ibblnk.bmp');
  Tumenuform(@State).DecreasePressedBitmap.LoadFromFile(BitmapDirectory + 'ibblnkpr.bmp');
  Tumenuform(@State).IncreaseBitmap.LoadFromFile(BitmapDirectory + 'ibbrts.bmp');
  Tumenuform(@State).IncreasePressedBitmap.LoadFromFile(BitmapDirectory + 'ibbrtspr.bmp');
  Tumenuform(@State).ScrollThumbBitmap.LoadFromFile(BitmapDirectory + 'menuscli.bmp');
  Tumenuform(@State).ScrollTrackBitmap.LoadFromFile(BitmapDirectory + 'menuscrl.bmp');
  Tumenuform(@State).MenuButtonBitmap.LoadFromFile(BitmapDirectory + 'menubu.bmp');
  Tumenuform(@State).MenuButtonPressedBitmap.LoadFromFile(BitmapDirectory + 'menubupr.bmp');
  Tumenuform(@State).CloseBitmap.LoadFromFile(BitmapDirectory + 'menuexit.bmp');
  Tumenuform(@State).ClosePressedBitmap.LoadFromFile(BitmapDirectory + 'menuexpr.bmp');
  Tumenuform(@State).PercentGaugeBitmap.LoadFromFile(BitmapDirectory + 'menuaus.bmp');
  PNativeMenuScrollBar(@State.ScrollBar)^.Initialize(@Tumenuform(@State).ScrollUpBitmap, @Tumenuform(@State).ScrollDownBitmap,
    @Tumenuform(@State).ScrollUpPressedBitmap, @Tumenuform(@State).ScrollDownPressedBitmap,
    @Tumenuform(@State).ScrollThumbBitmap, @Tumenuform(@State).ScrollTrackBitmap, 299, 49, 16, 197);
  Tumenuform(@State).ScrollBar.Minimum := 0;
  Tumenuform(@State).ScrollBar.Value := 0;
  PNativeMenuRepairButton(@State.RepairButton)^.Initialize(
    @Tumenuform(@State).MenuButtonBitmap, @Tumenuform(@State).MenuButtonPressedBitmap, Texts^[9], 9, 8, 261, 80, 20);
  PNativeMenuLocateButton(@State.LocateButton)^.Initialize(
    @Tumenuform(@State).MenuButtonBitmap, @Tumenuform(@State).MenuButtonPressedBitmap, Texts^[10], 9, 96, 261, 80, 20);
  PNativeMenuDecreaseButton(@State.DecreaseButton)^.Initialize(
    @Tumenuform(@State).DecreaseBitmap, @Tumenuform(@State).DecreasePressedBitmap, '', 9, 182, 265, 16, 16);
  PNativeMenuIncreaseButton(@State.IncreaseButton)^.Initialize(
    @Tumenuform(@State).IncreaseBitmap, @Tumenuform(@State).IncreasePressedBitmap, '', 9, 267, 265, 16, 16);
  PNativeMenuCloseButton(@State.CloseButton)^.Initialize(
    @SharedButtonBitmaps[0], @SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  MenuControlNoOp(@State);
  TForm(@State).Height := 320;
  TForm(@State).Width := 320;
  TControl(State.Image).Height := 320;
  TControl(State.Image).Width := 320;
  TControl(State.Image).Top := 0;
  TControl(State.Image).Left := 0;
{$IFDEF HD}
  PrepareScaledBitmap(TImage(State.Image));
  ScalePanel(TForm(@State), TImage(State.Image));
{$ENDIF}
  TForm(@State).Top := (Integer(DisplayHeight) - {$IFDEF HD_WIN32}TForm(@State){$ELSE}State{$ENDIF}.Height) div 2;
  TForm(@State).Left := (Integer(DisplayWidth) - {$IFDEF HD_WIN32}TForm(@State){$ELSE}State{$ENDIF}.Width) div 2;
end;

{ ADDRESS: MAIN 0x00101b24 }
procedure ReleaseMenuResources(Window: Pointer);
var
  Texts: Pointer absolute MenuTextTablePointer;
  Entries: Pointer absolute MenuEntriesOffset;
begin
  FreeMem(Texts, SizeOf(TMenuTextLines));
  FreeMem(Entries, SizeOf(TMenuEntryTable));
  Tumenuform(Window).ScrollUpBitmap.Free;
  Tumenuform(Window).ScrollUpPressedBitmap.Free;
  Tumenuform(Window).ScrollDownBitmap.Free;
  Tumenuform(Window).ScrollDownPressedBitmap.Free;
  Tumenuform(Window).DecreaseBitmap.Free;
  Tumenuform(Window).DecreasePressedBitmap.Free;
  Tumenuform(Window).IncreaseBitmap.Free;
  Tumenuform(Window).IncreasePressedBitmap.Free;
  Tumenuform(Window).ScrollThumbBitmap.Free;
  Tumenuform(Window).ScrollTrackBitmap.Free;
  Tumenuform(Window).MenuButtonBitmap.Free;
  Tumenuform(Window).MenuButtonPressedBitmap.Free;
  Tumenuform(Window).CloseBitmap.Free;
  Tumenuform(Window).ClosePressedBitmap.Free;
  Tumenuform(Window).PercentGaugeBitmap.Free;
  Tumenuform(Window).BackgroundBitmap.Free;
end;

{ ADDRESS: ENGLISH 0x00111c3b }
{ ADDRESS: MAIN 0x00101c3b }
procedure Tumenuform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Mode: SmallInt absolute MenuMode;
  Selected: SmallInt absolute MenuSelectedIndex;
{$IFDEF ENGLISH}
  PreviousMode: Integer;
{$ENDIF}
begin
  TitleDragging := 0;
  if ssLeft in Shift then
  begin
    if (X >= 8) and (X <= {$IFDEF ENGLISH}282{$ELSE}283{$ENDIF}) and (Y >= 287) and (Y <= 312) then
    begin
{$IFDEF ENGLISH}
      PreviousMode := Mode;
{$ENDIF}
      Mode := (X - 8) div 25;
      if Mode >= 7 then Inc(Mode);
{$IFDEF ENGLISH}
      if PreviousMode <> Mode then Selected := 0;
{$ENDIF}
      DrawMenuModeHeader(Mode);
      bild.Refresh;
    end;
    if (X >= 8) and (X <= 300) and (Y >= 48) and (Y <= 240) then
    begin
      Selected := ((Y - 48) div 16) + ScrollBar.Value;
      DrawMenuRows(Mode);
      bild.Refresh;
    end;
    if UIBASE.HandleSliderMouseDown(X, Y, bild, ScrollBar) or
      RepairButton.HandleMouseDown(X, Y, bild) or
      LocateButton.HandleMouseDown(X, Y, bild) or
      DecreaseButton.HandleMouseDown(X, Y, bild) or
      IncreaseButton.HandleMouseDown(X, Y, bild) or
      CloseButton.HandleMouseDown(X, Y, bild) then
      bild.Refresh
    else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
    begin
      TitleDragging := 1;
      GetCursorPos(TitleDragOffset);
      TitleDragOffset.X := TitleDragOffset.X - Left;
      TitleDragOffset.Y := TitleDragOffset.Y - Top;
      if TitleCollapsed = 0 then
      begin
        TitleExpandedHeight := Height;
        Height := 16{$IFDEF HD} * UIScale{$ENDIF};
      end;
      TitleCollapsed := Byte(ssDouble in Shift);
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00111e69 }
{ ADDRESS: MAIN 0x00101e54 }
procedure Tumenuform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (Shift = [ssLeft]) and UIBASE.HandleSliderMouseMove(X, Y, bild, ScrollBar) then
    bild.Refresh;
  if (TitleDragging <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(TitleDragPosition);
    Left := MinInt32(Integer(DisplayWidth) - Width, MaxInt32(0, TitleDragPosition.X - TitleDragOffset.X));
    Top := MinInt32(Integer(DisplayHeight) - Height, MaxInt32(0, TitleDragPosition.Y - TitleDragOffset.Y));
  end;
end;

{ ADDRESS: ENGLISH 0x00111f2d }
{ ADDRESS: MAIN 0x00101f18 }
procedure Tumenuform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if UIBASE.HandleSliderMouseUp(X, Y, bild, ScrollBar) or
    RepairButton.HandleMouseUp(X, Y, bild) or
    LocateButton.HandleMouseUp(X, Y, bild) or
    DecreaseButton.HandleMouseUp(X, Y, bild) or
    IncreaseButton.HandleMouseUp(X, Y, bild) or
    CloseButton.HandleMouseUp(X, Y, bild) then
    bild.Refresh
  else if (TitleDragging <> 0) and (TitleCollapsed = 0) then
    Height := TitleExpandedHeight;
end;

{ ADDRESS: ENGLISH 0x00112040 }
{ ADDRESS: MAIN 0x0010202b }
procedure Tumenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Menu: Tumenuform absolute MenuWindowOffset;
  Mode: SmallInt absolute MenuMode;
  Selected: SmallInt absolute MenuSelectedIndex;
  Limit: SmallInt absolute MenuLastEntryIndex;
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      VK_ESCAPE, VK_SPACE: HideMenu(@PMenuWindowState(Self)^);
      Ord('R'):
        begin
          RepairButton.Activate;
          bild.Refresh;
        end;
      VK_LEFT:
        begin
          if Mode = 0 then
            Mode := 11
          else
            Dec(Mode);
          if Mode = 7 then Mode := 6;
{$IFDEF ENGLISH}
          Menu.ScrollBar.Value := 0;
          Selected := 0;
{$ENDIF}
          DrawMenuModeHeader(Mode);
          bild.Refresh;
        end;
      VK_RIGHT:
        begin
          if Mode = 11 then
            Mode := 0
          else
            Inc(Mode);
          if Mode = 7 then Mode := 8;
{$IFDEF ENGLISH}
          Menu.ScrollBar.Value := 0;
          Selected := 0;
{$ENDIF}
          DrawMenuModeHeader(Mode);
          bild.Refresh;
        end;
      VK_UP:
        begin
          if Selected > 0 then Dec(Selected);
          DrawMenuModeHeader(Mode);
          if LongInt(Selected) > Menu.ScrollBar.Value then
          begin
{$IFDEF ENGLISH}
            Menu.ScrollBar.Value := MaxInt32(0, MinInt32(LongInt(Selected), LongInt(Limit - 11)));
{$ELSE}
            Menu.ScrollBar.Value := MinInt32(LongInt(Selected), LongInt(Limit - 11));
{$ENDIF}
            Menu.ScrollBar.Draw(Menu.bild);
          end;
          DrawMenuRows(Selected);
          bild.Refresh;
        end;
      VK_DOWN:
        begin
          if Selected < Limit then Inc(Selected);
          DrawMenuModeHeader(Mode);
          if Selected >= 11 then
          begin
{$IFDEF ENGLISH}
            Menu.ScrollBar.Value := MaxInt32(0, MinInt32(LongInt(Selected - 11), LongInt(Limit)));
{$ELSE}
            Menu.ScrollBar.Value := MinInt32(LongInt(Selected - 11), LongInt(Limit));
{$ENDIF}
            Menu.ScrollBar.Draw(Menu.bild);
          end;
          DrawMenuRows(Selected);
          bild.Refresh;
        end;
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      187, VK_ADD: { 187 is the main-keyboard plus key }
        begin
          IncreaseButton.Activate;
          DrawMenuModeHeader(Mode);
          bild.Refresh;
        end;
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      189, VK_SUBTRACT: { 189 is the main-keyboard minus key }
        begin
          DecreaseButton.Activate;
          DrawMenuModeHeader(Mode);
          bild.Refresh;
        end;
      VK_RETURN:
        begin
          LocateButton.Activate;
          bild.Refresh;
        end;
    end
  else if (Shift = [ssAlt]) and (Key = VK_F4) then
  begin
    Key := 255;
    HideMenu(@PMenuWindowState(Self)^);
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00112316 }
{ ADDRESS: MAIN 0x001022be }
function GetConstructionBankOffset(TileX, TileY: Word): Word;
begin
  case ReadBoundedTerrainBaseKind(TileX, TileY) of
    SandTerrainKind: GetConstructionBankOffset := 0;
    GrassTerrainKind: GetConstructionBankOffset := 15;
    WaterTerrainKind: GetConstructionBankOffset := 95;
    3: GetConstructionBankOffset := 95;
    GrassSandTerrainKind, 5: GetConstructionBankOffset := 30;
  else
    GetConstructionBankOffset := 0;
  end;
end;

{ ADDRESS: MAIN 0x0010232a }
function SelectConnectedConstructionTile(TileX, TileY: Word): Word;
var
  NeighborMask: Word;
  TerrainKind: Word;
begin
  NeighborMask := 0;
  if ReadBoundedTerrainBaseKind(TileX, TileY) >= FirstRiverBridgeTerrainKind then
  begin
    TerrainKind := ReadBoundedTerrainBaseKind(TileX, TileY);
    case ReadBoundedTerrainBaseKind(TileX, TileY) of
      59:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind;
          StructureTileKindMap^[TileX, TileY] := 11;
          TileVisualVariantMap^[TileX, TileY] := 0;
        end;
      60:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind + 2;
          StructureTileKindMap^[TileX, TileY] := 11;
          TileVisualVariantMap^[TileX, TileY] := 2;
        end;
      61:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind + 1;
          StructureTileKindMap^[TileX, TileY] := 11;
          TileVisualVariantMap^[TileX, TileY] := 1;
        end;
      62:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind + 3;
          StructureTileKindMap^[TileX, TileY] := 11;
          TileVisualVariantMap^[TileX, TileY] := 3;
        end;
    end;
    SelectConnectedConstructionTile := TerrainKind;
  end
  else
  begin
    MAP.RefreshTerrainTile(Lo(TileX), Lo(TileY));
    if ((ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= FirstRoadTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= LastRiverBridgeTerrainKind)) or
      ((ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= FirstBridgeSpanTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= LastBridgeSpanTerrainKind)) then
      NeighborMask := NeighborMask + 1;
    if ((ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= FirstRoadTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= LastRiverBridgeTerrainKind)) or
      ((ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= FirstBridgeSpanTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= LastBridgeSpanTerrainKind)) then
      NeighborMask := NeighborMask + 2;
    if ((ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= FirstRoadTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= LastRiverBridgeTerrainKind)) or
      ((ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= FirstBridgeSpanTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= LastBridgeSpanTerrainKind)) then
      NeighborMask := NeighborMask + 4;
    if ((ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= FirstRoadTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= LastRiverBridgeTerrainKind)) or
      ((ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= FirstBridgeSpanTerrainKind) and
        (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= LastBridgeSpanTerrainKind)) then
      NeighborMask := NeighborMask + 8;
    case NeighborMask of
      0: TerrainKind := 10;
      1: TerrainKind := 11;
      2: TerrainKind := 10;
      3: TerrainKind := 19;
      4: TerrainKind := 11;
      5: TerrainKind := 11;
      6: TerrainKind := 18;
      7: TerrainKind := 13;
      8: TerrainKind := 10;
      9: TerrainKind := 20;
      10: TerrainKind := 10;
      11: TerrainKind := 14;
      12: TerrainKind := 17;
      13: TerrainKind := 15;
      14: TerrainKind := 12;
      15: TerrainKind := 16;
    end;
    SelectConnectedConstructionTile := GetConstructionBankOffset(TileX, TileY) + TerrainKind;
  end;
end;

{ ADDRESS: MAIN 0x0010261a }
function SelectConstructionCrossingTile(TileX, TileY: Word): Word;
var
  UnusedFrameWord: Word;
  TerrainKind: Word;
begin
  UnusedFrameWord := 0;
  TerrainKind := ReadBoundedTerrainBaseKind(TileX, TileY);
  case ReadBoundedTerrainSlopeKind(TileX, TileY) of
    16:
      if (((ReadBoundedTileVisualVariant(TileX + 1, TileY) = 4) or (ReadBoundedTileVisualVariant(TileX + 1, TileY) = 0) or
            (ReadBoundedTileVisualVariant(TileX + 1, TileY) = 2)) and
          (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= FirstBridgeSpanTerrainKind) and
          (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= LastBridgeSpanTerrainKind)) or
        (((ReadBoundedTileVisualVariant(TileX - 1, TileY) = 4) or (ReadBoundedTileVisualVariant(TileX - 1, TileY) = 0) or
            (ReadBoundedTileVisualVariant(TileX - 1, TileY) = 2)) and
          (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= FirstBridgeSpanTerrainKind) and
          (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= LastBridgeSpanTerrainKind)) then
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 4;
        StructureTileKindMap^[TileX, TileY] := 52;
        TileVisualVariantMap^[TileX, TileY] := 4;
      end
      else
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 5;
        StructureTileKindMap^[TileX, TileY] := 52;
        TileVisualVariantMap^[TileX, TileY] := 5;
      end;
    0:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind;
        StructureTileKindMap^[TileX, TileY] := 52;
        TileVisualVariantMap^[TileX, TileY] := 0;
      end;
    1:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 1;
        StructureTileKindMap^[TileX, TileY] := 52;
        TileVisualVariantMap^[TileX, TileY] := 1;
      end;
    2:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 2;
        StructureTileKindMap^[TileX, TileY] := 52;
        TileVisualVariantMap^[TileX, TileY] := 2;
      end;
    3:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 3;
        StructureTileKindMap^[TileX, TileY] := 52;
        TileVisualVariantMap^[TileX, TileY] := 3;
      end;
  end;
  SelectConstructionCrossingTile := TerrainKind;
end;
{$F+}

{ ADDRESS: MAIN 0x00102831 }
function CanExtendConstructionDragLine(TileX, TileY: Word): Boolean;
begin
  if ((ReadBoundedStructureTileKind(TileX, TileY) = EmptyStructureTileKind) or
      (ReadBoundedStructureTileKind(TileX, TileY) = PalmTreeTileKind)) and
    (ReadBoundedTerrainBaseKind(TileX, TileY) <> 3) and (ReadBoundedTerrainBaseKind(TileX, TileY) <> WaterTerrainKind) and
    ((PointerInput.DragStartTerrainKind = SandTerrainKind) or
      (PointerInput.DragStartTerrainKind = GrassTerrainKind) or
      (PointerInput.DragStartTerrainKind = GrassSandTerrainKind) or
      (PointerInput.DragStartTerrainKind = 5) or
      ((PointerInput.DragStartTerrainKind >= FirstRoadTerrainKind) and
        (PointerInput.DragStartTerrainKind <= LastRiverBridgeTerrainKind)) or
      ((PointerInput.DragStartTerrainKind >= 59) and
        (PointerInput.DragStartTerrainKind <= 62))) then
  begin
    if ReadBoundedTerrainSlopeKind(TileX, TileY) <> FlatTerrainSlopeKind then
      case ReadBoundedTerrainSlopeKind(TileX, TileY) of
        0:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        1:
          if DragPreviewStartX = TileX then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        2:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        3:
          if DragPreviewStartX = TileX then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
      else
        CanExtendConstructionDragLine := False;
      end
    else if ReadBoundedTerrainBaseKind(TileX, TileY) >= 58 then
      case ReadBoundedTerrainBaseKind(TileX, TileY) of
        59:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        60:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        61:
          if DragPreviewStartX = TileX then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        62:
          if DragPreviewStartX = TileX then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
      else
        CanExtendConstructionDragLine := False;
      end
    else
      CanExtendConstructionDragLine := True;
  end
  else
    CanExtendConstructionDragLine := False;
end;

{ ADDRESS: MAIN 0x001029d8 }
function CanPlaceConstructionGroundTile(TileX, TileY: Word): Boolean;
begin
  if ((ReadBoundedStructureTileKind(TileX, TileY) = EmptyStructureTileKind) or
      (ReadBoundedStructureTileKind(TileX, TileY) = PalmTreeTileKind)) and
    ((ReadBoundedTerrainBaseKind(TileX, TileY) <> 3) and (ReadBoundedTerrainBaseKind(TileX, TileY) <> WaterTerrainKind)) then
    if (ReadBoundedTerrainSlopeKind(TileX, TileY) = FlatTerrainSlopeKind) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 0) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = 1) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 2) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = 3) then
      CanPlaceConstructionGroundTile := True
    else
      CanPlaceConstructionGroundTile := False
  else
    CanPlaceConstructionGroundTile := False;
end;

{ ADDRESS: MAIN 0x00102a82 }
function CanPlaceConstructionCrossingTile(TileX, TileY: Word): Boolean;
begin
  if (ReadBoundedTerrainBaseKind(TileX, TileY) = 3) or (ReadBoundedTerrainBaseKind(TileX, TileY) = WaterTerrainKind) then
    if (ReadBoundedTerrainSlopeKind(TileX, TileY) = FlatTerrainSlopeKind) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 0) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = 1) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 2) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = 3) then
      CanPlaceConstructionCrossingTile := True
    else
      CanPlaceConstructionCrossingTile := False
  else
    CanPlaceConstructionCrossingTile := False;
end;

{ ADDRESS: MAIN 0x00102b0c }
procedure PlaceConstructionGroundTile(TileX, TileY: Word);
begin
  if CanPlaceConstructionGroundTile(TileX, TileY) then
  begin
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = FlatTerrainSlopeKind then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := SelectConnectedConstructionTile(TileX, TileY);
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 0 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + 21;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 1 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + 22;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 2 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + 23;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 3 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + 24;
    end;
    if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) = FlatTerrainSlopeKind) and
      (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= FirstRoadTerrainKind) and
      (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= LastRiverBridgeTerrainKind) then
      TerrainBaseKindMap^[TileX + 1, TileY] := SelectConnectedConstructionTile(TileX + 1, TileY);
    if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) = FlatTerrainSlopeKind) and
      (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= FirstRoadTerrainKind) and
      (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= LastRiverBridgeTerrainKind) then
      TerrainBaseKindMap^[TileX - 1, TileY] := SelectConnectedConstructionTile(TileX - 1, TileY);
    if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) = FlatTerrainSlopeKind) and
      (ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= FirstRoadTerrainKind) and
      (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= LastRiverBridgeTerrainKind) then
      TerrainBaseKindMap^[TileX, TileY + 1] := SelectConnectedConstructionTile(TileX, TileY + 1);
    if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) = FlatTerrainSlopeKind) and
      (ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= FirstRoadTerrainKind) and
      (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= LastRiverBridgeTerrainKind) then
      TerrainBaseKindMap^[TileX, TileY - 1] := SelectConnectedConstructionTile(TileX, TileY - 1);
    PrimaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
    SecondaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00102e6a }
procedure PlaceConstructionCrossingTile(TileX, TileY: Word);
begin
  if CanPlaceConstructionCrossingTile(TileX, TileY) then
  begin
    TerrainBaseKindMap^[TileX, TileY] := SelectConstructionCrossingTile(TileX, TileY);
    PrimaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
    SecondaryActorTileStateMap^[TileX, TileY] := EmptyActorTileState;
  end;
  if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX + 1, TileY] := SelectConnectedConstructionTile(TileX + 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX - 1, TileY] := SelectConnectedConstructionTile(TileX - 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX, TileY + 1] := SelectConnectedConstructionTile(TileX, TileY + 1);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX, TileY - 1] := SelectConnectedConstructionTile(TileX, TileY - 1);
end;
{$F+}

{ ADDRESS: MAIN 0x0010302a }
procedure RefreshAdjacentConstructionTiles(TileX, TileY: Word);
begin
  if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX + 1, TileY] := SelectConnectedConstructionTile(TileX + 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX - 1, TileY] := SelectConnectedConstructionTile(TileX - 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX, TileY + 1] := SelectConnectedConstructionTile(TileX, TileY + 1);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) = FlatTerrainSlopeKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= FirstRoadTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= LastRiverBridgeTerrainKind) then
    TerrainBaseKindMap^[TileX, TileY - 1] := SelectConnectedConstructionTile(TileX, TileY - 1);
end;

{ ADDRESS: MAIN 0x00103195 }
procedure BeginConstructionLineDrag;
begin
  UpdateHoveredMapTile;
  if IsValidPackedMapPoint(MAP.HoveredTilePosition) then
  begin
    DragPreviewStartX := HoveredTileX;
    DragPreviewStartY := HoveredTileY;
    DragPreviewEnd.X := HoveredTileX;
    DragPreviewEnd.Y := HoveredTileY;
    DragPreviewActiveFlag := 1;
    PointerInput.DragStartTerrainKind := ReadBoundedTerrainBaseKind(HoveredTileX, HoveredTileY);
    PointerInput.DragStartSlopeKind := ReadBoundedTerrainSlopeKind(HoveredTileX, HoveredTileY);
  end;
end;

{ ADDRESS: MAIN 0x001031ed }
procedure PlaceSelectedConstructionLine;
var
  LastPoint: WORLDOBJ.TConstructionPoint;
begin
  if DragPreviewActiveFlag <> 0 then
    TryPlaceConstructionLine(DragPreviewStartY, DragPreviewStartX, DragPreviewEnd.Y, DragPreviewEnd.X,
      LastPoint, {$IFDEF MULTIPLAYER}ActiveCompany{$ELSE}1{$ENDIF});
end;

{ ADDRESS: MAIN 0x00103216 }
function TryPlaceOwnedTileLine(Owner, StartX, StartY, EndX, EndY: Byte;
  var LastX, LastY: Byte; var NewlyOwnedTileCount: LongInt): Boolean;
var
  TileX, TileY: Byte;
  Changed: Boolean;
  StartSlopeKind, EndSlopeKind: Integer;
begin
  NewlyOwnedTileCount := 0;
  DATEN.ActorFrameEnabled := 0;
  Changed := False;
  DragPreviewStartX := StartX;
  DragPreviewStartY := StartY;
  if (PointerInput.DragStartTerrainKind <> WaterTerrainKind) and (PointerInput.DragStartTerrainKind <> 3) then
  begin
    if CanExtendConstructionDragLine(StartX, StartY) then
    begin
      TileX := StartX;
      TileY := StartY;
      if Abs(EndX - StartX) > Abs(EndY - StartY) then
      begin
        LastY := StartY;
        if StartX < EndX then
          while CanExtendConstructionDragLine(TileX, TileY) and (TileX <= EndX) do
          begin
            if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
              ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
            begin
              if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
              PlaceConstructionGroundTile(TileX, TileY);
              TileOwnerIdMap^[TileX, TileY] := Owner;
              Changed := True;
            end;
            LastX := TileX;
            Inc(TileX);
          end
        else
          while CanExtendConstructionDragLine(TileX, TileY) and (TileX >= EndX) do
          begin
            if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
              ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
            begin
              if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
              PlaceConstructionGroundTile(TileX, TileY);
              TileOwnerIdMap^[TileX, TileY] := Owner;
              Changed := True;
            end;
            LastX := TileX;
            Dec(TileX);
          end;
      end
      else
      begin
        LastX := StartX;
        if StartY < EndY then
          while CanExtendConstructionDragLine(TileX, TileY) and (TileY <= EndY) do
          begin
            if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
              ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
            begin
              if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
              PlaceConstructionGroundTile(TileX, TileY);
              TileOwnerIdMap^[TileX, TileY] := Owner;
              Changed := True;
            end;
            LastY := TileY;
            Inc(TileY);
          end
        else
          while CanExtendConstructionDragLine(TileX, TileY) and (TileY >= EndY) do
          begin
            if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
              ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
            begin
              if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
              PlaceConstructionGroundTile(TileX, TileY);
              TileOwnerIdMap^[TileX, TileY] := Owner;
              Changed := True;
            end;
            LastY := TileY;
            Dec(TileY);
          end;
      end;
    end;
  end
  else
  begin
    TileX := StartX;
    TileY := StartY;
    if Abs(EndX - StartX) > Abs(EndY - StartY) then
    begin
      if StartX < EndX then
      begin
        while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileX <= EndX) do Inc(TileX);
        Dec(TileX);
      end
      else
      begin
        while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileX >= EndX) do Dec(TileX);
        Inc(TileX);
      end;
    end
    else if StartY < EndY then
    begin
      while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileY <= EndY) do Inc(TileY);
      Dec(TileY);
    end
    else
    begin
      while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileY >= EndY) do Dec(TileY);
      Inc(TileY);
    end;
    StartSlopeKind := ReadBoundedTerrainSlopeKind(StartX, StartY);
    EndSlopeKind := ReadBoundedTerrainSlopeKind(TileX, TileY);
    { The repeated store is kept: dropping it changes the generated code. }
    Changed := False;
    if ((StartSlopeKind = 0) and (EndSlopeKind = 2)) or
      ((StartSlopeKind = 2) and (EndSlopeKind = 0)) or
      ((StartSlopeKind = 1) and (EndSlopeKind = 3)) or
      ((StartSlopeKind = 3) and (EndSlopeKind = 1)) then
      if CanPlaceConstructionCrossingTile(StartX, StartY) then
      begin
        TileX := StartX;
        TileY := StartY;
        if Abs(EndX - StartX) > Abs(EndY - StartY) then
        begin
          LastY := StartY;
          if StartX < EndX then
            while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileX <= EndX) do
            begin
              if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                  (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
                ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
              begin
                if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
                PlaceConstructionCrossingTile(TileX, TileY);
                TileOwnerIdMap^[TileX, TileY] := Owner;
                Changed := True;
              end;
              LastX := TileX;
              Inc(TileX);
            end
          else
            while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileX >= EndX) do
            begin
              if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                  (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
                ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
              begin
                if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
                PlaceConstructionCrossingTile(TileX, TileY);
                TileOwnerIdMap^[TileX, TileY] := Owner;
                Changed := True;
              end;
              LastX := TileX;
              Dec(TileX);
            end;
        end
        else
        begin
          LastX := StartX;
          if StartY < EndY then
            while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileY <= EndY) do
            begin
              if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                  (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
                ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
              begin
                if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
                PlaceConstructionCrossingTile(TileX, TileY);
                TileOwnerIdMap^[TileX, TileY] := Owner;
                Changed := True;
              end;
              LastY := TileY;
              Inc(TileY);
            end
          else
            while CanPlaceConstructionCrossingTile(TileX, TileY) and (TileY >= EndY) do
            begin
              if ((ReadBoundedTerrainBaseKind(TileX, TileY) < FirstRoadTerrainKind) or
                  (ReadBoundedTerrainBaseKind(TileX, TileY) > LastRiverBridgeTerrainKind)) and
                ((ReadBoundedTileOwnerId(TileX, TileY) = 0) or (Owner = ReadBoundedTileOwnerId(TileX, TileY))) then
              begin
                if TileOwnerIdMap^[TileX, TileY] = 0 then Inc(NewlyOwnedTileCount);
                PlaceConstructionCrossingTile(TileX, TileY);
                TileOwnerIdMap^[TileX, TileY] := Owner;
                Changed := True;
              end;
              LastY := TileY;
              Dec(TileY);
            end;
        end;
      end;
  end;
  if (Owner = {$IFDEF MULTIPLAYER}ActiveCompany{$ELSE}1{$ENDIF}) and Changed then
    PlaySoundEffect(SoundRoadBuild);
  DragPreviewActiveFlag := 0;
  DATEN.ActorFrameEnabled := 1;
  TryPlaceOwnedTileLine := Changed;
end;

{ ADDRESS: MAIN 0x00103c3c }
procedure WriteConstructionDragState(var Stream: file);
begin
  {$I-}
  BlockWrite(Stream, PointerInput.DragStartTerrainKind, 1);
  BlockWrite(Stream, PointerInput.DragStartSlopeKind, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x00103c6d }
procedure ReadConstructionDragState(var Stream: file);
begin
  {$I-}
  BlockRead(Stream, PointerInput.DragStartTerrainKind, 1);
  BlockRead(Stream, PointerInput.DragStartSlopeKind, 1);
  {$I+}
end;
end.
