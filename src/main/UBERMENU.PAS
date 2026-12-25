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

procedure RefreshMenu;
procedure DrawMenuRows(UnusedMode: Word);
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
  public
    procedure MenuControlNoOp;
    procedure HideMenu;
    procedure ShowMenu;
    procedure LoadMenuText;
    procedure InitializeMenu;
    procedure ReleaseMenuResources;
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

{ ADDRESS: MAIN 0x00100123 }
procedure RefreshMenu;
var
  Menu: Tumenuform absolute MenuWindowOffset;
begin
  if Menu.Visible then
  begin
    DrawMenuRows(MenuMode);
    Menu.bild.Refresh;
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
var
  Menu: Tumenuform absolute MenuWindowOffset;
begin
  Menu.HideMenu;
  Menu.ReleaseMenuResources;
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
  Menu.ScrollBar.Draw(Menu.bild);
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
procedure Tumenuform.MenuControlNoOp;
begin
end;

{ ADDRESS: MAIN 0x00100e92 }
procedure Tumenuform.HideMenu;
begin
  Hide;
end;

{ ADDRESS: MAIN 0x00100ea8 }
procedure Tumenuform.ShowMenu;
var
  Texts: PMenuTextLines absolute MenuTextTablePointer;
  Mode: Word absolute MenuMode;
  Menu: Tumenuform absolute MenuWindowOffset;
begin
  InitializeMenu;
  Top := (Integer(DisplayHeight) - Height) div 2;
  Left := (Integer(DisplayWidth) - Width) div 2;
{$IFDEF HD}
  LogicalCanvas(bild).Draw(0, 0, BackgroundBitmap);
{$ELSE}
  bild.Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
  ScrollBar.Enable(bild);
  RepairButton.Enable(bild);
  LocateButton.Enable(bild);
  DecreaseButton.Enable(bild);
  IncreaseButton.Enable(bild);
  CloseButton.Enable(bild);
  DrawMenuModeHeader(Mode);
  DrawBitmapText(bild, 1, 16, 1, 320, 0, TextAlignCenter, Texts^[0]);
  DrawBitmapText(bild, 9, 8, 32, 100, 0, TextAlignLeft, Texts^[1]);
  DrawBitmapText(bild, 9, 80, 32, 70, 0, TextAlignLeft, Texts^[2] + '_%');
  DrawBitmapText(bild, 9, 170, 32, 60, 0, TextAlignLeft, Texts^[3] + '_%');
  DrawBitmapText(bild, 9, 205, 32, 100, 0, TextAlignRight,
    Texts^[4] + '_' + PString(SharedTextPointers.CurrencyTextPtr)^);
  DrawBitmapText(bild, 9, 180, 249, 103, 0, TextAlignCenter, Texts^[6] + '_' + Texts^[7]);
  DrawMenuRows(Mode);
  bild.Refresh;
  Menu.Show;
end;

{ ADDRESS: MAIN 0x00101141 }
procedure Tumenuform.LoadMenuText;
var
  DataFile: System.Text;
  DataLine: string[255];
  FilePath: string[22] absolute TextFilesDirectory;
  Texts: PMenuTextLines absolute MenuTextTablePointer;
begin
  {$I-}
  System.Assign(DataFile, FilePath + 'umenu.txt');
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
  System.Close(DataFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x0010145f }
procedure Tumenuform.InitializeMenu;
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
  LoadMenuText;
  ScrollUpBitmap := Graphics.TBitmap.Create;
  ScrollUpPressedBitmap := Graphics.TBitmap.Create;
  ScrollDownBitmap := Graphics.TBitmap.Create;
  ScrollDownPressedBitmap := Graphics.TBitmap.Create;
  DecreaseBitmap := Graphics.TBitmap.Create;
  DecreasePressedBitmap := Graphics.TBitmap.Create;
  IncreaseBitmap := Graphics.TBitmap.Create;
  IncreasePressedBitmap := Graphics.TBitmap.Create;
  ScrollThumbBitmap := Graphics.TBitmap.Create;
  ScrollTrackBitmap := Graphics.TBitmap.Create;
  MenuButtonBitmap := Graphics.TBitmap.Create;
  MenuButtonPressedBitmap := Graphics.TBitmap.Create;
  CloseBitmap := Graphics.TBitmap.Create;
  ClosePressedBitmap := Graphics.TBitmap.Create;
  PercentGaugeBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(BitmapDirectory + 'menu.bmp');
  ScrollUpBitmap.LoadFromFile(BitmapDirectory + 'menuscu.bmp');
  ScrollUpPressedBitmap.LoadFromFile(BitmapDirectory + 'menuscup.bmp');
  ScrollDownBitmap.LoadFromFile(BitmapDirectory + 'menuscd.bmp');
  ScrollDownPressedBitmap.LoadFromFile(BitmapDirectory + 'menuscdp.bmp');
  DecreaseBitmap.LoadFromFile(BitmapDirectory + 'ibblnk.bmp');
  DecreasePressedBitmap.LoadFromFile(BitmapDirectory + 'ibblnkpr.bmp');
  IncreaseBitmap.LoadFromFile(BitmapDirectory + 'ibbrts.bmp');
  IncreasePressedBitmap.LoadFromFile(BitmapDirectory + 'ibbrtspr.bmp');
  ScrollThumbBitmap.LoadFromFile(BitmapDirectory + 'menuscli.bmp');
  ScrollTrackBitmap.LoadFromFile(BitmapDirectory + 'menuscrl.bmp');
  MenuButtonBitmap.LoadFromFile(BitmapDirectory + 'menubu.bmp');
  MenuButtonPressedBitmap.LoadFromFile(BitmapDirectory + 'menubupr.bmp');
  CloseBitmap.LoadFromFile(BitmapDirectory + 'menuexit.bmp');
  ClosePressedBitmap.LoadFromFile(BitmapDirectory + 'menuexpr.bmp');
  PercentGaugeBitmap.LoadFromFile(BitmapDirectory + 'menuaus.bmp');
  PNativeMenuScrollBar(@ScrollBar)^.Initialize(@ScrollUpBitmap, @ScrollDownBitmap,
    @ScrollUpPressedBitmap, @ScrollDownPressedBitmap,
    @ScrollThumbBitmap, @ScrollTrackBitmap, 299, 49, 16, 197);
  ScrollBar.Minimum := 0;
  ScrollBar.Value := 0;
  PNativeMenuRepairButton(@RepairButton)^.Initialize(
    @MenuButtonBitmap, @MenuButtonPressedBitmap, Texts^[9], 9, 8, 261, 80, 20);
  PNativeMenuLocateButton(@LocateButton)^.Initialize(
    @MenuButtonBitmap, @MenuButtonPressedBitmap, Texts^[10], 9, 96, 261, 80, 20);
  PNativeMenuDecreaseButton(@DecreaseButton)^.Initialize(
    @DecreaseBitmap, @DecreasePressedBitmap, '', 9, 182, 265, 16, 16);
  PNativeMenuIncreaseButton(@IncreaseButton)^.Initialize(
    @IncreaseBitmap, @IncreasePressedBitmap, '', 9, 267, 265, 16, 16);
  PNativeMenuCloseButton(@CloseButton)^.Initialize(
    @SharedButtonBitmaps[0], @SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  MenuControlNoOp;
  Height := 320;
  Width := 320;
  bild.Height := 320;
  bild.Width := 320;
  bild.Top := 0;
  bild.Left := 0;
{$IFDEF HD}
  PrepareScaledBitmap(bild);
  ScalePanel(Self, bild);
{$ENDIF}
  Top := (Integer(DisplayHeight) - Height) div 2;
  Left := (Integer(DisplayWidth) - Width) div 2;
end;

{ ADDRESS: MAIN 0x00101b24 }
procedure Tumenuform.ReleaseMenuResources;
var
  Texts: Pointer absolute MenuTextTablePointer;
  Entries: Pointer absolute MenuEntriesOffset;
begin
  FreeMem(Texts, SizeOf(TMenuTextLines));
  FreeMem(Entries, SizeOf(TMenuEntryTable));
  ScrollUpBitmap.Free;
  ScrollUpPressedBitmap.Free;
  ScrollDownBitmap.Free;
  ScrollDownPressedBitmap.Free;
  DecreaseBitmap.Free;
  DecreasePressedBitmap.Free;
  IncreaseBitmap.Free;
  IncreasePressedBitmap.Free;
  ScrollThumbBitmap.Free;
  ScrollTrackBitmap.Free;
  MenuButtonBitmap.Free;
  MenuButtonPressedBitmap.Free;
  CloseBitmap.Free;
  ClosePressedBitmap.Free;
  PercentGaugeBitmap.Free;
  BackgroundBitmap.Free;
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
      VK_ESCAPE, VK_SPACE: HideMenu;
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
    HideMenu;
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
