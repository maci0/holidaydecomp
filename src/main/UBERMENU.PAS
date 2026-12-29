unit ubermenu;
{ Pascal reconstruction of German code segment 16 (15517 bytes).
  Role: form Tumenuform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
  PMenuEntryView = UIBASE.PMenuEntryView;
  TMenuEntryView = UIBASE.TMenuEntryView;
  TMenuEntryTable = UIBASE.TMenuEntryTable;
  PMenuEntryTable = UIBASE.PMenuEntryTable;
  TMenuTextLines = UIBASE.TMenuTextLines;
  PMenuTextLines = UIBASE.PMenuTextLines;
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
procedure DrawMenuRows(SelectedMode: Word);
function CanExtendConstructionDragLine(TileX, TileY: Integer): Boolean;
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

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANCMD, LANPLAY, PLUSVIEW, {$ENDIF}
  WINPROCS, DUMMY, BACKGROU, BAUMENU, MAPCURS, SCHIRM, ENDE, GFX, WAVEFX, SCHLUSS, WORLDOBJ, ANIM,
  CREDIT, SOUND, MAP;
{$ELSE}
uses WinProcs, BACKGROU, DUMMY, BAUMENU, MAPCURS, SCHIRM, ENDE, GFX, SCHLUSS, WORLDOBJ, ANIM, CREDIT,
  SOUND, WAVEFX, MAP;
{$ENDIF}

var
  MenuForm: Tumenuform absolute MenuFormPtr;

{ ADDRESS: ENGLISH 0x00110123 }
{ ADDRESS: ERWEITERT 0x00110123 }
{ ADDRESS: MAIN 0x00100123 }
procedure RefreshMenu;
begin
  if MenuForm.Visible then
  begin
    DrawMenuRows(MenuMode);
    MenuForm.bild.Refresh;
  end;
end;

{ ADDRESS: ENGLISH 0x0011014c }
{ ADDRESS: ERWEITERT 0x0011014c }
{ ADDRESS: MAIN 0x0010014c }
procedure TMenuRepairButton.Activate;
begin
  if MenuSelectedIndex <= MenuLastEntryIndex then
  begin
{$IFDEF PLUS}
    if LanMatch then
      with MenuEntriesPtr^[MenuSelectedIndex]^ do
      begin
        if TileOwnerIdMap^[TileX, TileY] <> ActiveCompany then Exit;
        if LANPLAY.IsGuest then
        begin
          LANCMD.QueueBuildingAction(LANCMD.BuildingActionRepair, GFX.PackTile(TileX, TileY));
          DrawMenuRows(MenuMode);
          Exit;
        end;
      end;
{$ENDIF}
    RepairBuilding(MenuEntriesPtr^[MenuSelectedIndex], ActiveCompany);
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: ENGLISH 0x0011017f }
{ ADDRESS: ERWEITERT 0x0011017f }
{ ADDRESS: MAIN 0x0010017f }
procedure TMenuLocateButton.Activate;
begin
  if MenuSelectedIndex <= MenuLastEntryIndex then
    with MenuEntriesPtr^[MenuSelectedIndex]^ do
      THauptschirm(MainScreenFormPtr).RecenterMainMapViewport(TileX, TileY);
end;

{ ADDRESS: ENGLISH 0x001101b2 }
{ ADDRESS: ERWEITERT 0x001101b2 }
{ ADDRESS: MAIN 0x001001b2 }
procedure TMenuDecreaseButton.Activate;
begin
  if MenuSelectedIndex <= MenuLastEntryIndex then
  begin
{$IFDEF PLUS}
    if LanMatch then
      with MenuEntriesPtr^[MenuSelectedIndex]^ do
      begin
        if TileOwnerIdMap^[TileX, TileY] <> ActiveCompany then Exit;
        if LANPLAY.IsGuest then
        begin
          LANCMD.QueueBuildingAction(LANCMD.BuildingActionDecreasePrice, GFX.PackTile(TileX, TileY));
          DrawMenuRows(MenuMode);
          Exit;
        end;
      end;
{$ENDIF}
    case MenuMode of
      0, 1:
        with MenuEntriesPtr^[MenuSelectedIndex]^ do
          UnitFee := StepFeeDown(UnitFee);
    else
      with MenuEntriesPtr^[MenuSelectedIndex]^ do
        CategoryPrice := StepPriceDown(CategoryPrice);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: ENGLISH 0x00110235 }
{ ADDRESS: ERWEITERT 0x00110235 }
{ ADDRESS: MAIN 0x00100235 }
procedure TMenuIncreaseButton.Activate;
begin
  if MenuSelectedIndex <= MenuLastEntryIndex then
  begin
{$IFDEF PLUS}
    if LanMatch then
      with MenuEntriesPtr^[MenuSelectedIndex]^ do
      begin
        if TileOwnerIdMap^[TileX, TileY] <> ActiveCompany then Exit;
        if LANPLAY.IsGuest then
        begin
          LANCMD.QueueBuildingAction(LANCMD.BuildingActionIncreasePrice, GFX.PackTile(TileX, TileY));
          DrawMenuRows(MenuMode);
          Exit;
        end;
      end;
{$ENDIF}
    case MenuMode of
      0, 1:
        with MenuEntriesPtr^[MenuSelectedIndex]^ do
          UnitFee := StepFeeUp(UnitFee);
    else
      with MenuEntriesPtr^[MenuSelectedIndex]^ do
        CategoryPrice := StepPriceUp(CategoryPrice, BuildingKind);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: ENGLISH 0x001102bc }
{ ADDRESS: ERWEITERT 0x001102bc }
{ ADDRESS: MAIN 0x001002bc }
procedure TMenuCloseButton.Activate;
begin
  MenuForm.HideMenu;
  MenuForm.ReleaseMenuResources;
end;

{ ADDRESS: ENGLISH 0x001102d9 }
{ ADDRESS: ERWEITERT 0x001102d9 }
{ ADDRESS: MAIN 0x001002d9 }
procedure DrawMenuRows(SelectedMode: Word);
var
  UnusedFrameWord: Integer;
  LodgingNode: PLodgingNode;
  FacilityNode: PFacilityNode;
  Count, Index: Integer;
begin
  UnusedFrameWord := 0; { kept: native dead store; dropping it changes the generated code. }
  WinProcs.BitBlt({$IFDEF PLUS}LogicalCanvas(MenuForm.bild){$ELSE}MenuForm.bild.Canvas{$ENDIF}.Handle,
    0, 47, 290, 201, MenuForm.BackgroundBitmap.Canvas.Handle, 0, 47, SRCCOPY);
  WinProcs.BitBlt({$IFDEF PLUS}LogicalCanvas(MenuForm.bild){$ELSE}MenuForm.bild.Canvas{$ENDIF}.Handle,
    200, 265, 67, 16, MenuForm.BackgroundBitmap.Canvas.Handle, 200, 67, SRCCOPY);
  case MenuMode of
    0, 1:
      begin
        LodgingNode := LodgingHeadOffset;
        Count := 0;
        while LodgingNode <> nil do
        begin
          with LodgingNode^ do
            if (Count <= 500) and
              (TileOwnerIdMap^[TileX, TileY] = ActiveCompany) and
              (BuildingAttributesPtr^[Kind].ClassID = MenuMode) then
            begin
              MenuEntriesPtr^[Count] := PMenuEntryView(LodgingNode);
              Inc(Count);
            end;
          LodgingNode := LodgingNode^.Next;
        end;
      end;
  else
    FacilityNode := FacilityHeadOffset;
    Count := 0;
    while FacilityNode <> nil do
    begin
      with FacilityNode^ do
        if (Count <= 500) and
          (TileOwnerIdMap^[TileX, TileY] = ActiveCompany) and
          (BuildingAttributesPtr^[Kind].ClassID = MenuMode) then
        begin
          MenuEntriesPtr^[Count] := PMenuEntryView(FacilityNode);
          Inc(Count);
        end;
      FacilityNode := FacilityNode^.Next;
    end;
  end;
  MenuLastEntryIndex := Count - 1;
  MenuForm.ScrollBar.Maximum := MaxInt32(0, LongInt(MenuLastEntryIndex - 11));
  MenuForm.ScrollBar.Draw(MenuForm.bild);
  for Count := 0 to 11 do
  begin
    Index := Count + MenuForm.ScrollBar.Value;
    if Index <= MenuLastEntryIndex then
      case MenuMode of
        0, 1:
          with MenuEntriesPtr^[Index]^ do
          begin
            DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 8, Count * 16 + 48, 100, 0,
              TextAlignLeft, BuildingShortNamesPtr^[BuildingKind]);
{$IFDEF PLUS}
            WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle, 108, Count * 16 + 47, 32, 16,
{$ELSE}
            WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, 108, Count * 16 + 47, 32, 16,
{$ENDIF}
              MenuForm.PercentGaugeBitmap.Canvas.Handle,
              (9 - (((LongInt(OccupiedGuests) * 100 div
                      BuildingAttributesPtr^[BuildingKind].Capacity) - 1) div 10)) * 32, 0,
              SRCCOPY);
            DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 108, Count * 16 + 48, 32, 0,
              TextAlignCenter,
              IntToStr(LongInt(OccupiedGuests) * 100 div BuildingAttributesPtr^[BuildingKind].Capacity));
{$IFDEF PLUS}
            WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle, 180, Count * 16 + 47, 32, 16,
{$ELSE}
            WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, 180, Count * 16 + 47, 32, 16,
{$ENDIF}
              MenuForm.PercentGaugeBitmap.Canvas.Handle,
              (9 - (((LongInt(Condition) * 100 div FullBuildingCondition) - 1) div 10)) * 32, 0, SRCCOPY);
            DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 180, Count * 16 + 48, 32, 0,
              TextAlignCenter, IntToStr(LongInt(Condition) * 100 div FullBuildingCondition));
            DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 190, Count * 16 + 48, 100, 0,
              TextAlignRight,
              GFX.FormatScaledInteger(LongInt(OccupiedGuests) * UnitFee -
                  BuildingPricesPtr^[BuildingKind].MaintenanceCost));
          end;
      else
        with MenuEntriesPtr^[Index]^ do
        begin
          DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 8, Count * 16 + 48, 100, 0,
            TextAlignLeft, BuildingShortNamesPtr^[BuildingKind]);
{$IFDEF PLUS}
          WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle, 108, Count * 16 + 47, 32, 16,
{$ELSE}
          WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, 108, Count * 16 + 47, 32, 16,
{$ENDIF}
            MenuForm.PercentGaugeBitmap.Canvas.Handle,
            (9 - ((Integer(AllocatedPercent) - 1) div 10)) * 32, 0, SRCCOPY);
          DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 108, Count * 16 + 48, 32, 0,
            TextAlignCenter, IntToStr(LongInt(AllocatedPercent)));
{$IFDEF PLUS}
          WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle, 180, Count * 16 + 47, 32, 16,
{$ELSE}
          WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, 180, Count * 16 + 47, 32, 16,
{$ENDIF}
            MenuForm.PercentGaugeBitmap.Canvas.Handle,
            (9 - (((LongInt(Condition) * 100 div FullBuildingCondition) - 1) div 10)) * 32, 0, SRCCOPY);
          DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 180, Count * 16 + 48, 32, 0,
            TextAlignCenter, IntToStr(LongInt(Condition) * 100 div FullBuildingCondition));
          DrawBitmapText(MenuForm.bild, MenuRowColors[Index = MenuSelectedIndex], 190, Count * 16 + 48, 100, 0,
            TextAlignRight,
            GFX.FormatScaledInteger(LongInt(AllocatedPercent) * CategoryPrice div 100 -
                BuildingPricesPtr^[BuildingKind].MaintenanceCost));
        end;
      end;
  end;
  if MenuSelectedIndex <= MenuLastEntryIndex then
    case MenuMode of
      0, 1:
        with MenuEntriesPtr^[MenuSelectedIndex]^ do
          DrawBitmapText(MenuForm.bild, GFX.FontBody, 200, 265, 67, 0, TextAlignCenter,
            GFX.FormatScaledInteger(UnitFee div 4));
    else
      with MenuEntriesPtr^[MenuSelectedIndex]^ do
        DrawBitmapText(MenuForm.bild, GFX.FontBody, 200, 265, 67, 0, TextAlignCenter,
          GFX.FormatScaledHundredths(((CategoryPrice * 100) div 30) div
              BuildingAttributesPtr^[BuildingKind].Capacity));
    end;
end;

{ ADDRESS: ENGLISH 0x00110be9 }
{ ADDRESS: ERWEITERT 0x00110be9 }
{ ADDRESS: MAIN 0x00100be9 }
procedure TMenuScrollBar.Activate;
begin
  DrawMenuRows(MenuMode);
end;

{$F-}
{ ADDRESS: ENGLISH 0x00110bfb }
{ ADDRESS: ERWEITERT 0x00110bfb }
{ ADDRESS: MAIN 0x00100bfb }
procedure DrawMenuModeHeader(SelectedMode: Integer);
var
  ButtonIndex: Integer;
  SourceDC: HDC;
begin
  SourceDC := SharedBitmapSlots.DisabledButtonBitmap.Canvas.Handle;
  for ButtonIndex := 0 to 10 do
    if ButtonIndex < 7 then
{$IFDEF PLUS}
      WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle,
        ButtonIndex * 25 + 8, 286, 25, 25, SourceDC, ButtonIndex * 25 + 264, 0, SRCCOPY)
{$ELSE}
      WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, ButtonIndex * 25 + 8, 286, 25, 25,
        SourceDC, ButtonIndex * 25 + 264, 0, SRCCOPY)
{$ENDIF}
    else
{$IFDEF PLUS}
      WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle, ButtonIndex * 25 + 8, 286, 25, 25,
{$ELSE}
      WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, ButtonIndex * 25 + 8, 286, 25, 25,
{$ENDIF}
        SourceDC, (ButtonIndex + 1) * 25 + 264, 0, SRCCOPY);
  SourceDC := SharedBitmapSlots.ButtonBitmap.Canvas.Handle;
{$IFDEF PLUS}
  WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle,
    184, 249, 99, 16, MenuForm.BackgroundBitmap.Canvas.Handle, 184, 249, SRCCOPY);
{$ELSE}
  WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, 184, 249, 99, 16, MenuForm.BackgroundBitmap.Canvas.Handle, 184, 249,
    SRCCOPY);
{$ENDIF}
  case SelectedMode of
    0, 1: DrawBitmapText(MenuForm.bild, GFX.FontBody, 180, 249, 103, 0, TextAlignCenter,
      MenuTextTablePtr^[6] + '_' + MenuTextTablePtr^[7]);
  else
    DrawBitmapText(MenuForm.bild, GFX.FontBody, 180, 249, 103, 0, TextAlignCenter,
      GFX.GetMappedCategoryName(Byte(SelectedMode)) + '_' + SharedTextPointers.CurrencyTextPtr^);
  end;
  if SelectedMode < 7 then
  begin
{$IFDEF PLUS}
    WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle, SelectedMode * 25 + 8, 286, 25, 25,
{$ELSE}
    WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, SelectedMode * 25 + 8, 286, 25, 25,
{$ENDIF}
      SourceDC, SelectedMode * 25 + 264, 0, SRCCOPY);
    MenuForm.ScrollBar.Value := 0;
    DrawMenuRows(SelectedMode);
  end
  else
  begin
{$IFDEF PLUS}
    WinProcs.BitBlt(LogicalCanvas(MenuForm.bild).Handle, (SelectedMode - 1) * 25 + 8, 286, 25, 25,
{$ELSE}
    WinProcs.BitBlt(MenuForm.bild.Canvas.Handle, (SelectedMode - 1) * 25 + 8, 286, 25, 25,
{$ENDIF}
      SourceDC, SelectedMode * 25 + 264, 0, SRCCOPY);
    MenuForm.ScrollBar.Value := 0;
    DrawMenuRows(SelectedMode);
  end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00110e8b }
{ ADDRESS: ERWEITERT 0x00110e8b }
{ ADDRESS: MAIN 0x00100e8b }
procedure Tumenuform.MenuControlNoOp;
begin
end;

{ ADDRESS: ENGLISH 0x00110e92 }
{ ADDRESS: ERWEITERT 0x00110e92 }
{ ADDRESS: MAIN 0x00100e92 }
procedure Tumenuform.HideMenu;
begin
  Hide;
end;

{ ADDRESS: ENGLISH 0x00110ea8 }
{ ADDRESS: ERWEITERT 0x00110ea8 }
{ ADDRESS: MAIN 0x00100ea8 }
procedure Tumenuform.ShowMenu;
begin
  InitializeMenu;
  Top := (DisplayHeight - Height) div 2;
  Left := (DisplayWidth - Width) div 2;
{$IFDEF PLUS}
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
  DrawMenuModeHeader(MenuMode);
  DrawBitmapText(bild, GFX.FontTitle, 16, 1, 320, 0, TextAlignCenter, MenuTextTablePtr^[0]);
  DrawBitmapText(bild, GFX.FontBody, 8, 32, 100, 0, TextAlignLeft, MenuTextTablePtr^[1]);
  DrawBitmapText(bild, GFX.FontBody, 80, 32, 70, 0, TextAlignLeft, MenuTextTablePtr^[2] + '_%');
  DrawBitmapText(bild, GFX.FontBody, 170, 32, 60, 0, TextAlignLeft, MenuTextTablePtr^[3] + '_%');
  DrawBitmapText(bild, GFX.FontBody, 205, 32, 100, 0, TextAlignRight,
    MenuTextTablePtr^[4] + '_' + SharedTextPointers.CurrencyTextPtr^);
  DrawBitmapText(bild, GFX.FontBody, 180, 249, 103, 0, TextAlignCenter,
    MenuTextTablePtr^[6] + '_' + MenuTextTablePtr^[7]);
  DrawMenuRows(MenuMode);
  bild.Refresh;
  MenuForm.Show;
end;

{ ADDRESS: ENGLISH 0x00111141 }
{ ADDRESS: ERWEITERT 0x00111141 }
{ ADDRESS: MAIN 0x00101141 }
procedure Tumenuform.LoadMenuText;
var
  DataFile: System.Text;
  DataLine: string[255];
begin
  {$I-}
  System.Assign(DataFile, TextDirectory + 'umenu.txt');
  Reset(DataFile);
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[0] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[1] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[2] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[3] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[4] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[5] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[6] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[7] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[8] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[9] := DataLine;
  ReadLn(DataFile, DataLine);
  MenuTextTablePtr^[10] := DataLine;
  System.Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0011145f }
{ ADDRESS: ERWEITERT 0x0011145f }
{ ADDRESS: MAIN 0x0010145f }
procedure Tumenuform.InitializeMenu;
const
  MenuButtonSizeCheck = 1 div Ord((SizeOf(TMenuRepairButton) = ControlButtonBytes) and
      (SizeOf(TMenuLocateButton) = ControlButtonBytes) and (SizeOf(TMenuDecreaseButton) = ControlButtonBytes) and
      (SizeOf(TMenuIncreaseButton) = ControlButtonBytes) and (SizeOf(TMenuCloseButton) = ControlButtonBytes));
  MenuScrollBarSizeCheck = 1 div Ord(SizeOf(TMenuScrollBar) = 62 + 7 * (SizeOf(Integer) - SizeOf(SmallInt)));
begin
  MenuMode := 0;
  MenuSelectedIndex := 0;
  GetMem(MenuTextTablePtr, SizeOf(TMenuTextLines));
  GetMem(MenuEntriesPtr, SizeOf(TMenuEntryTable));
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
    @MenuButtonBitmap, @MenuButtonPressedBitmap, MenuTextTablePtr^[9], GFX.FontBody, 8, 261, 80, 20);
  PNativeMenuLocateButton(@LocateButton)^.Initialize(
    @MenuButtonBitmap, @MenuButtonPressedBitmap, MenuTextTablePtr^[10], GFX.FontBody, 96, 261, 80, 20);
  PNativeMenuDecreaseButton(@DecreaseButton)^.Initialize(
    @DecreaseBitmap, @DecreasePressedBitmap, '', GFX.FontBody, 182, 265, 16, 16);
  PNativeMenuIncreaseButton(@IncreaseButton)^.Initialize(
    @IncreaseBitmap, @IncreasePressedBitmap, '', GFX.FontBody, 267, 265, 16, 16);
  PNativeMenuCloseButton(@CloseButton)^.Initialize(
    @SharedButtonBitmaps[MAP.SharedBitmapClose], @SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody,
    0, 0, 16, 16);
  MenuControlNoOp;
  Height := 320;
  Width := 320;
  bild.Height := 320;
  bild.Width := 320;
  bild.Top := 0;
  bild.Left := 0;
{$IFDEF PLUS}
  PrepareScaledBitmap(bild);
  ScalePanel(Self, bild);
{$ENDIF}
  Top := (DisplayHeight - Height) div 2;
  Left := (DisplayWidth - Width) div 2;
end;

{ ADDRESS: ENGLISH 0x00111b24 }
{ ADDRESS: ERWEITERT 0x00111b24 }
{ ADDRESS: MAIN 0x00101b24 }
procedure Tumenuform.ReleaseMenuResources;
begin
  FreeMem(MenuTextTablePtr, SizeOf(TMenuTextLines));
  FreeMem(MenuEntriesPtr, SizeOf(TMenuEntryTable));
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
{ ADDRESS: ERWEITERT 0x00111c3b }
{ ADDRESS: MAIN 0x00101c3b }
procedure Tumenuform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
{$IFDEF EXPANDED}
var
  PreviousMode: Integer;
{$ENDIF}
begin
  TitleDragging := 0;
  if ssLeft in Shift then
  begin
    if (X >= 8) and (X <= {$IFDEF EXPANDED}282{$ELSE}283{$ENDIF}) and (Y >= 287) and (Y <= 312) then
    begin
{$IFDEF EXPANDED}
      PreviousMode := MenuMode;
{$ENDIF}
      MenuMode := (X - 8) div 25;
      if MenuMode >= 7 then Inc(MenuMode);
{$IFDEF EXPANDED}
      if PreviousMode <> MenuMode then MenuSelectedIndex := 0;
{$ENDIF}
      DrawMenuModeHeader(MenuMode);
      bild.Refresh;
    end;
    if (X >= 8) and (X <= 300) and (Y >= 48) and (Y <= 240) then
    begin
      MenuSelectedIndex := ((Y - 48) div 16) + ScrollBar.Value;
      DrawMenuRows(MenuMode);
      bild.Refresh;
    end;
    if ScrollBar.HandleMouseDown(X, Y, bild) or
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
        Height := 16{$IFDEF PLUS} * UIScale{$ENDIF};
      end;
      TitleCollapsed := Byte(ssDouble in Shift);
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00111e69 }
{ ADDRESS: ERWEITERT 0x00111e69 }
{ ADDRESS: MAIN 0x00101e54 }
procedure Tumenuform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (Shift = [ssLeft]) and ScrollBar.HandleMouseMove(X, Y, bild) then
    bild.Refresh;
  if (TitleDragging <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(TitleDragPosition);
    Left := MinInt32(DisplayWidth - Width, MaxInt32(0, TitleDragPosition.X - TitleDragOffset.X));
    Top := MinInt32(DisplayHeight - Height, MaxInt32(0, TitleDragPosition.Y - TitleDragOffset.Y));
  end;
end;

{ ADDRESS: ENGLISH 0x00111f2d }
{ ADDRESS: ERWEITERT 0x00111f2d }
{ ADDRESS: MAIN 0x00101f18 }
procedure Tumenuform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ScrollBar.HandleMouseUp(X, Y, bild) or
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
{ ADDRESS: ERWEITERT 0x00112040 }
{ ADDRESS: MAIN 0x0010202b }
procedure Tumenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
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
          if MenuMode = 0 then
            MenuMode := UtilityBuildingClassId
          else
            Dec(MenuMode);
          if MenuMode = 7 then MenuMode := 6;
{$IFDEF EXPANDED}
          MenuForm.ScrollBar.Value := 0;
          MenuSelectedIndex := 0;
{$ENDIF}
          DrawMenuModeHeader(MenuMode);
          bild.Refresh;
        end;
      VK_RIGHT:
        begin
          if MenuMode = UtilityBuildingClassId then
            MenuMode := 0
          else
            Inc(MenuMode);
          if MenuMode = 7 then MenuMode := 8;
{$IFDEF EXPANDED}
          MenuForm.ScrollBar.Value := 0;
          MenuSelectedIndex := 0;
{$ENDIF}
          DrawMenuModeHeader(MenuMode);
          bild.Refresh;
        end;
      VK_UP:
        begin
          if MenuSelectedIndex > 0 then Dec(MenuSelectedIndex);
          DrawMenuModeHeader(MenuMode);
          if LongInt(MenuSelectedIndex) > MenuForm.ScrollBar.Value then
          begin
{$IFDEF EXPANDED}
            MenuForm.ScrollBar.Value :=
              MaxInt32(0, MinInt32(LongInt(MenuSelectedIndex), LongInt(MenuLastEntryIndex - 11)));
{$ELSE}
            MenuForm.ScrollBar.Value := MinInt32(LongInt(MenuSelectedIndex), LongInt(MenuLastEntryIndex - 11));
{$ENDIF}
            MenuForm.ScrollBar.Draw(MenuForm.bild);
          end;
          DrawMenuRows(MenuSelectedIndex);
          bild.Refresh;
        end;
      VK_DOWN:
        begin
          if MenuSelectedIndex < MenuLastEntryIndex then Inc(MenuSelectedIndex);
          DrawMenuModeHeader(MenuMode);
          if MenuSelectedIndex >= 11 then
          begin
{$IFDEF EXPANDED}
            MenuForm.ScrollBar.Value :=
              MaxInt32(0, MinInt32(LongInt(MenuSelectedIndex - 11), LongInt(MenuLastEntryIndex)));
{$ELSE}
            MenuForm.ScrollBar.Value := MinInt32(LongInt(MenuSelectedIndex - 11), LongInt(MenuLastEntryIndex));
{$ENDIF}
            MenuForm.ScrollBar.Draw(MenuForm.bild);
          end;
          DrawMenuRows(MenuSelectedIndex);
          bild.Refresh;
        end;
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      UIBASE.VkOemPlus, VK_ADD:
        begin
          IncreaseButton.Activate;
          DrawMenuModeHeader(MenuMode);
          bild.Refresh;
        end;
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      UIBASE.VkOemMinus, VK_SUBTRACT:
        begin
          DecreaseButton.Activate;
          DrawMenuModeHeader(MenuMode);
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
    Key := MAP.KeyConsumed;
    HideMenu;
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00112316 }
{ ADDRESS: ERWEITERT 0x00112316 }
{ ADDRESS: MAIN 0x001022be }
function GetConstructionBankOffset(TileX, TileY: Word): Word;
begin
  case ReadBoundedTerrainBaseKind(TileX, TileY) of
    SandTerrainKind: GetConstructionBankOffset := 0;
    GrassTerrainKind: GetConstructionBankOffset := 15;
    WaterTerrainKind: GetConstructionBankOffset := FirstBridgeSpanTerrainKind;
    ShoreTerrainKind: GetConstructionBankOffset := FirstBridgeSpanTerrainKind;
    GrassSandTerrainKind, 5: GetConstructionBankOffset := 30;
  else
    GetConstructionBankOffset := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00112382 }
{ ADDRESS: ERWEITERT 0x00112382 }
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
      FirstBridgeableRiverTerrainKind:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind;
          StructureTileKindMap^[TileX, TileY] := RiverBridgeTileKind;
          TileVisualVariantMap^[TileX, TileY] := 0;
        end;
      FirstBridgeableRiverTerrainKind + 1:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind + 2;
          StructureTileKindMap^[TileX, TileY] := RiverBridgeTileKind;
          TileVisualVariantMap^[TileX, TileY] := 2;
        end;
      FirstBridgeableRiverTerrainKind + 2:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind + 1;
          StructureTileKindMap^[TileX, TileY] := RiverBridgeTileKind;
          TileVisualVariantMap^[TileX, TileY] := 1;
        end;
      LastBridgeableRiverTerrainKind:
        begin
          TerrainKind := FirstRiverBridgeTerrainKind + 3;
          StructureTileKindMap^[TileX, TileY] := RiverBridgeTileKind;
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

{ ADDRESS: ENGLISH 0x00112672 }
{ ADDRESS: ERWEITERT 0x00112672 }
{ ADDRESS: MAIN 0x0010261a }
function SelectConstructionCrossingTile(TileX, TileY: Word): Word;
var
  UnusedFrameWord: Word;
  TerrainKind: Word;
begin
  UnusedFrameWord := 0; { kept: native dead store; dropping it changes the generated code. }
  TerrainKind := ReadBoundedTerrainBaseKind(TileX, TileY);
  case ReadBoundedTerrainSlopeKind(TileX, TileY) of
    FlatTerrainSlopeKind:
      if (((ReadBoundedTileVisualVariant(TileX + 1, TileY) = 4) or (ReadBoundedTileVisualVariant(TileX + 1,
        TileY) = 0) or
            (ReadBoundedTileVisualVariant(TileX + 1, TileY) = 2)) and
          (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= FirstBridgeSpanTerrainKind) and
          (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= LastBridgeSpanTerrainKind)) or
        (((ReadBoundedTileVisualVariant(TileX - 1, TileY) = 4) or (ReadBoundedTileVisualVariant(TileX - 1,
          TileY) = 0) or
            (ReadBoundedTileVisualVariant(TileX - 1, TileY) = 2)) and
          (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= FirstBridgeSpanTerrainKind) and
          (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= LastBridgeSpanTerrainKind)) then
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 4;
        StructureTileKindMap^[TileX, TileY] := BridgeSpanTileKind;
        TileVisualVariantMap^[TileX, TileY] := 4;
      end
      else
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 5;
        StructureTileKindMap^[TileX, TileY] := BridgeSpanTileKind;
        TileVisualVariantMap^[TileX, TileY] := 5;
      end;
    SlopeRisingNegX:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind;
        StructureTileKindMap^[TileX, TileY] := BridgeSpanTileKind;
        TileVisualVariantMap^[TileX, TileY] := 0;
      end;
    SlopeRisingPosY:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 1;
        StructureTileKindMap^[TileX, TileY] := BridgeSpanTileKind;
        TileVisualVariantMap^[TileX, TileY] := 1;
      end;
    SlopeRisingPosX:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 2;
        StructureTileKindMap^[TileX, TileY] := BridgeSpanTileKind;
        TileVisualVariantMap^[TileX, TileY] := 2;
      end;
    SlopeRisingNegY:
      begin
        TerrainKind := FirstBridgeSpanTerrainKind + 3;
        StructureTileKindMap^[TileX, TileY] := BridgeSpanTileKind;
        TileVisualVariantMap^[TileX, TileY] := 3;
      end;
  end;
  SelectConstructionCrossingTile := TerrainKind;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00112889 }
{ ADDRESS: ERWEITERT 0x00112889 }
{ ADDRESS: MAIN 0x00102831 }
function CanExtendConstructionDragLine(TileX, TileY: Integer): Boolean;
begin
  if ((ReadBoundedStructureTileKind(TileX, TileY) = EmptyStructureTileKind) or
      (ReadBoundedStructureTileKind(TileX, TileY) = PalmTreeTileKind)) and
    (ReadBoundedTerrainBaseKind(TileX, TileY) <> ShoreTerrainKind) and
    (ReadBoundedTerrainBaseKind(TileX, TileY) <> WaterTerrainKind) and
    ((PointerInput.DragStartTerrainKind = SandTerrainKind) or
      (PointerInput.DragStartTerrainKind = GrassTerrainKind) or
      (PointerInput.DragStartTerrainKind = GrassSandTerrainKind) or
      (PointerInput.DragStartTerrainKind = 5) or
      ((PointerInput.DragStartTerrainKind >= FirstRoadTerrainKind) and
        (PointerInput.DragStartTerrainKind <= LastRiverBridgeTerrainKind)) or
      ((PointerInput.DragStartTerrainKind >= FirstBridgeableRiverTerrainKind) and
        (PointerInput.DragStartTerrainKind <= LastBridgeableRiverTerrainKind))) then
  begin
    if ReadBoundedTerrainSlopeKind(TileX, TileY) <> FlatTerrainSlopeKind then
      case ReadBoundedTerrainSlopeKind(TileX, TileY) of
        SlopeRisingNegX:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        SlopeRisingPosY:
          if DragPreviewStartX = TileX then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        SlopeRisingPosX:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        SlopeRisingNegY:
          if DragPreviewStartX = TileX then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
      else
        CanExtendConstructionDragLine := False;
      end
    else if ReadBoundedTerrainBaseKind(TileX, TileY) >= LastRiverBridgeTerrainKind then
      case ReadBoundedTerrainBaseKind(TileX, TileY) of
        FirstBridgeableRiverTerrainKind:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        FirstBridgeableRiverTerrainKind + 1:
          if DragPreviewStartY = TileY then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        FirstBridgeableRiverTerrainKind + 2:
          if DragPreviewStartX = TileX then
            CanExtendConstructionDragLine := True
          else
            CanExtendConstructionDragLine := False;
        LastBridgeableRiverTerrainKind:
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

{ ADDRESS: ENGLISH 0x00112a30 }
{ ADDRESS: ERWEITERT 0x00112a30 }
{ ADDRESS: MAIN 0x001029d8 }
function CanPlaceConstructionGroundTile(TileX, TileY: Word): Boolean;
begin
  if ((ReadBoundedStructureTileKind(TileX, TileY) = EmptyStructureTileKind) or
      (ReadBoundedStructureTileKind(TileX, TileY) = PalmTreeTileKind)) and
    ((ReadBoundedTerrainBaseKind(TileX, TileY) <> ShoreTerrainKind) and
      (ReadBoundedTerrainBaseKind(TileX, TileY) <> WaterTerrainKind)) then
    if (ReadBoundedTerrainSlopeKind(TileX, TileY) = FlatTerrainSlopeKind) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingNegX) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingPosY) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingPosX) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingNegY) then
      CanPlaceConstructionGroundTile := True
    else
      CanPlaceConstructionGroundTile := False
  else
    CanPlaceConstructionGroundTile := False;
end;

{ ADDRESS: ENGLISH 0x00112ada }
{ ADDRESS: ERWEITERT 0x00112ada }
{ ADDRESS: MAIN 0x00102a82 }
function CanPlaceConstructionCrossingTile(TileX, TileY: Word): Boolean;
begin
  if (ReadBoundedTerrainBaseKind(TileX, TileY) = ShoreTerrainKind) or
    (ReadBoundedTerrainBaseKind(TileX, TileY) = WaterTerrainKind) then
    if (ReadBoundedTerrainSlopeKind(TileX, TileY) = FlatTerrainSlopeKind) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingNegX) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingPosY) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingPosX) or
      (ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingNegY) then
      CanPlaceConstructionCrossingTile := True
    else
      CanPlaceConstructionCrossingTile := False
  else
    CanPlaceConstructionCrossingTile := False;
end;

{ ADDRESS: ENGLISH 0x00112b64 }
{ ADDRESS: ERWEITERT 0x00112b64 }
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
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingNegX then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + 21;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingPosY then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + 22;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingPosX then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := EmptyStructureTileKind;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + 23;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = SlopeRisingNegY then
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
{ ADDRESS: ENGLISH 0x00112ec2 }
{ ADDRESS: ERWEITERT 0x00112ec2 }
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

{ ADDRESS: ENGLISH 0x00113082 }
{ ADDRESS: ERWEITERT 0x00113082 }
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

{ ADDRESS: ENGLISH 0x001131ed }
{ ADDRESS: ERWEITERT 0x001131ed }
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

{ ADDRESS: ENGLISH 0x00113245 }
{ ADDRESS: ERWEITERT 0x00113245 }
{ ADDRESS: MAIN 0x001031ed }
procedure PlaceSelectedConstructionLine;
var
  LastPoint: WORLDOBJ.TConstructionPoint;
begin
  if DragPreviewActiveFlag <> 0 then
    TryPlaceConstructionLine(DragPreviewStartY, DragPreviewStartX, DragPreviewEnd.Y, DragPreviewEnd.X,
      LastPoint, ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x0011326e }
{ ADDRESS: ERWEITERT 0x0011326e }
{ ADDRESS: MAIN 0x00103216 }
function TryPlaceOwnedTileLine(Owner, StartX, StartY, EndX, EndY: Byte;
  var LastX, LastY: Byte; var NewlyOwnedTileCount: LongInt): Boolean;
var
  TileX, TileY: Byte;
  Changed: Boolean;
  StartSlopeKind, EndSlopeKind: Integer;
begin
  NewlyOwnedTileCount := 0;
  DATEN.ActorUpdateFlags.ActorFrameEnabled := 0;
  Changed := False;
  DragPreviewStartX := StartX;
  DragPreviewStartY := StartY;
  if (PointerInput.DragStartTerrainKind <> WaterTerrainKind) and
    (PointerInput.DragStartTerrainKind <> ShoreTerrainKind) then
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
    if ((StartSlopeKind = SlopeRisingNegX) and (EndSlopeKind = SlopeRisingPosX)) or
      ((StartSlopeKind = SlopeRisingPosX) and (EndSlopeKind = SlopeRisingNegX)) or
      ((StartSlopeKind = SlopeRisingPosY) and (EndSlopeKind = SlopeRisingNegY)) or
      ((StartSlopeKind = SlopeRisingNegY) and (EndSlopeKind = SlopeRisingPosY)) then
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
  if (Owner = ActiveCompany) and Changed then
    PlaySoundEffect(SoundRoadBuild);
  DragPreviewActiveFlag := 0;
  DATEN.ActorUpdateFlags.ActorFrameEnabled := 1;
  TryPlaceOwnedTileLine := Changed;
end;

{ ADDRESS: ENGLISH 0x00113c94 }
{ ADDRESS: ERWEITERT 0x00113c94 }
{ ADDRESS: MAIN 0x00103c3c }
procedure WriteConstructionDragState(var Stream: file);
begin
  {$I-}
  BlockWrite(Stream, PointerInput.DragStartTerrainKind, 1);
  BlockWrite(Stream, PointerInput.DragStartSlopeKind, 1);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00113cc5 }
{ ADDRESS: ERWEITERT 0x00113cc5 }
{ ADDRESS: MAIN 0x00103c6d }
procedure ReadConstructionDragState(var Stream: file);
begin
  {$I-}
  BlockRead(Stream, PointerInput.DragStartTerrainKind, 1);
  BlockRead(Stream, PointerInput.DragStartSlopeKind, 1);
  {$I+}
end;
end.
