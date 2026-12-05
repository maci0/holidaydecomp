unit Geldmenu;
{ Reconstructed Pascal unit for German code segment 14 (15560 bytes).
  Role: form TGeldmenuform (component count 3).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
  TFinanceMenuButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFinanceValueToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TFinanceImageView = record
    Filler: array[0..379] of Byte;
    HeadingImage: Pointer;
    Image: Pointer;
    MenuImage: Pointer;
  end;
  PFinanceImageView = ^TFinanceImageView;
  TFinanceItemBounds = packed record
    Left: Word;
    Top: Word;
    Right: Word;
    Bottom: Word;
  end;
  PFinanceItemBoundsTable = ^TFinanceItemBoundsTable;
  TFinanceItemBoundsTable = array[0..255] of TFinanceItemBounds;
  TFinanceItemLabelView = packed record
    Pad: array[0..1023] of Byte;
    TakeLoanLabel: String;
    RepayLoanLabel: String;
  end;
  PFinanceItemLabelView = ^TFinanceItemLabelView;
  TFinanceCloseLabelView = packed record
    CloseLabel: String;
  end;
  PFinanceCloseLabelView = ^TFinanceCloseLabelView;
  TFinanceItemTableView = packed record
    Pad: array[0..392] of Byte;
    ItemLabels: PFinanceItemLabelView;
    CloseLabelBank: PFinanceCloseLabelView;
    PadB: array[0..1280] of Byte;
    Items: PFinanceItemBoundsTable;
  end;
  PFinanceItemTableView = ^TFinanceItemTableView;
  TFinanceInteractionView = packed record
    Pad0: array[0..383] of Byte;
    Image: TImage;
    Pad1: array[0..3] of Byte;
    ViewMode: Byte;
    Pad2: array[0..123] of Byte;
    PressedButton: Byte;
    Pad3: array[0..1168] of Byte;
    ValueToggleStorage: Byte;
  end;
  PFinanceInteractionView = ^TFinanceInteractionView;
  TFinanceBackgroundBitmapView = object
    Pad0: array[1..392] of Byte;
    Mode: Byte;
    Pad189: array[1..138] of Byte;
    Mode0Bitmap, Mode1Bitmap, OtherModeBitmap, MenuBitmap, HeadingBitmap: Graphics.TBitmap;
    function SelectBitmap(ItemIndex: ShortInt): Graphics.TBitmap;
  end;
  TFinanceAdvertisingCaptions = array[0..7] of String[20];
  PFinanceAdvertisingCaptions = ^TFinanceAdvertisingCaptions;
  TFinanceRenovationCaptions = array[0..5] of String[20];
  PFinanceRenovationCaptions = ^TFinanceRenovationCaptions;
  TFinanceCaptionBanks = packed record
    Pad: array[0..85] of Byte;
    AdvertisingCaptions: PFinanceAdvertisingCaptions; RenovationCaptions: PFinanceRenovationCaptions; Tail: Word;
  end;
  TFinanceRenovationModeView = packed record
    Pad: array[0..105] of Byte; Current: Byte; Tail: array[0..20] of Byte;
  end;
{ Period slots: previous $52..$5E rolls from current $5F..$6B; $6C..$6E are live balance/loan/net. }
const
  FinanceAccountArrayLow = $52;
  FinanceAccountPreviousTotal = $5E;
  FinanceAccountPeriodFirst = $5F;
  FinanceAccountLedger0 = FinanceAccountPeriodFirst;
  FinanceAccountLedger1 = $60;
  FinanceAccountLedger2 = $61;
  FinanceAccountLedger3 = $62;
  FinanceAccountLedger4 = $63;
  FinanceAccountLedger5 = $64;
  FinanceAccountLedger6 = $65;
  FinanceAccountLedger7 = $66;
  FinanceAccountPeriod8 = $67;
  FinanceAccountLedger8 = $68;
  FinanceAccountLedger10 = $69;
  FinanceAccountPeriodLast = $6A;
  FinanceAccountPeriodTotal = $6B;
  FinanceAccountBalance = $6C;
  FinanceAccountLoan = $6D;
  FinanceAccountNet = $6E;

type
  TFinanceAccountValues = array[FinanceAccountArrayLow..FinanceAccountNet] of LongInt;
  TFinanceCurrentStats = packed record Pad: array[0..400] of Byte; Values: TFinanceAccountValues; end;
  PFinanceCurrentStats = ^TFinanceCurrentStats;
  TFinanceHistory = packed record
    Rows: array[0..119, 1..8] of LongInt;
    MaxValue, MinValue: LongInt;
    Count, First: Byte;
  end;
  TFinanceHistoryTable = array[2..5] of TFinanceHistory;
  PFinanceHistoryTable = ^TFinanceHistoryTable;
  TFinanceModeCycle = array[0..5] of Byte;
  TFinanceModeByItem = array[9..14] of Byte;
  TFinanceSelectedItems = array[0..5] of ShortInt;
  TFinanceModeTables = packed record
    UnrecoveredModeTablePrefix: array[0..49] of Byte;
    PreviousMode, NextMode: TFinanceModeCycle;
    ModeByItem: TFinanceModeByItem;
    SelectedItem: TFinanceSelectedItems;
  end;
const
  FinanceModeTablesSizeCheck = 1 div Ord(SizeOf(TFinanceModeTables) = $4A);

type
  TFinanceWindowStateView = packed record
    Pad: array[0..379] of Byte;
    Heading, Image, Menu: TImage;
    ViewMode: Byte; WindowLabels, ShortLabel: Pointer;
    AccountValues: TFinanceAccountValues;
    PressedButton: Byte; DragOffset, DragPosition: WinTypes.TPoint; SavedMainMenuItemIndex: Byte;
    Bitmaps: array[0..14] of Graphics.TBitmap;
    HistoryGraphs: PFinanceHistoryTable;
    MenuButton: TFinanceMenuButton;
    PrimaryCaption, SecondaryCaption, ValueCaption: DATEN.TLabelCallbacks;
    ItemBounds: PFinanceItemBoundsTable; TitleDoubleClick: Byte; ValueToggle: TFinanceValueToggle;
  end;
  PFinanceWindowStateView = ^TFinanceWindowStateView;
const
  FinanceWindowStateSizeCheck = 1 div Ord(SizeOf(TFinanceWindowStateView) = $7AF);

function HitTestFinanceItem(X, Y: Word; ItemIndex: ShortInt; var Window: TFinanceItemTableView): Byte;
function SelectFinanceItemImage(ItemIndex: ShortInt; Window: PFinanceImageView): Pointer;
function GetFinanceItemImageDC(ItemIndex: Byte; var Window: TFinanceItemTableView): Word;
function GetFinanceItemBackgroundDC(ItemIndex: Byte; var Window): Word;
procedure RestoreFinanceItemBackground(ItemIndex: ShortInt; Window: PFinanceItemTableView);
procedure DrawFinanceText(ItemIndex, Style: ShortInt; Text: String; var Window: TFinanceItemTableView);
procedure RestoreFinanceReleasedItem(ItemIndex: Byte; var Window: TFinanceItemTableView);
procedure DrawFinancePressedItem(ItemIndex: ShortInt; var Window: TFinanceItemTableView);
function SumRecentFinanceHistory(SeriesIndex: Byte; var Window: TFinanceWindowStateView): LongInt;
function GetFinanceAccountValue(AccountIndex: ShortInt; Window: PFinanceWindowStateView): LongInt;
procedure AddFinanceAccountValue(AccountIndex: ShortInt; Amount: LongInt; Window: PFinanceWindowStateView);
procedure RefreshFinanceAccountTotals(var Window: TFinanceWindowStateView);
procedure DrawFinanceGraphPoint(ColorIndex: Byte; X, Y: Word; var Window: TFinanceWindowStateView);
procedure DrawFinanceGraphLine(ColorIndex: Byte; X1, Y1, X2, Y2: Integer; var Window: TFinanceWindowStateView);
procedure DrawFinanceHistoryGraphs(var Window: TFinanceInteractionView);
procedure HideFinanceValueControls(var Window: TFinanceInteractionView);
procedure RefreshFinanceValueCaptions(var Window: TFinanceInteractionView);
procedure RedrawFinanceWindow(var Window: TFinanceInteractionView);
procedure DrawFinanceHeading(var Window: TFinanceInteractionView);
procedure DrawFinanceMenuSelection(var Window: TFinanceItemTableView);
procedure SetFinanceViewMode(Mode: Byte; var Window: TFinanceInteractionView);
procedure RecordFinanceHistorySample(Window: Pointer);
procedure RefreshFinanceTotalsIfVisible(var Window: TFinanceWindowStateView);
procedure RefreshFinanceSelection(var Window: TFinanceWindowStateView);
procedure ClearFinanceAccountValues(Window: PFinanceWindowStateView);
procedure RollFinanceAccountValues(Window: PFinanceWindowStateView);
procedure DrawFinanceAccountValues(var Window: TFinanceInteractionView);
procedure DrawFinanceViewLabels(var Window: TFinanceInteractionView);
procedure RefreshFinanceAccountSummary(var Window: TFinanceWindowStateView);
procedure OpenFinanceView(Mode: Byte; var Window: TFinanceInteractionView);
procedure ShowFinanceWindow(var Window: TFinanceInteractionView);
procedure CloseFinanceWindow(Window: Pointer);
procedure LoadFinanceWindowData(var Finance: TFinanceItemTableView);
procedure InitializeFinanceWindow(var Window);
procedure ReleaseFinanceWindowResources(var Window: TFinanceWindowStateView);
procedure WriteFinanceWindowState(var Stream: File; var Window: TFinanceWindowStateView);
procedure ReadFinanceWindowState(var Stream: File; var Window: TFinanceWindowStateView);


type
  TGeldmenuform = class(TForm)
    UeberschriftImage: TImage;
    BildImage: TImage;
    MenuImage: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..1574] of Byte;
  published
    procedure BildimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure UeberschriftImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenuImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MenuImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure MenuImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
  end;

{$I GELDMENU.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, SESSION, ABRECHNE, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, LADEN, WAVEFX, OPTIONEN,
  SCHLUSS, WORLDOBJ, UBERMENU, SOUND, MAP;
{$ELSE}
uses WinProcs, ABRECHNE, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, LADEN, OPTIONEN, SCHLUSS, WORLDOBJ,
  UBERMENU, SOUND, MAP;
{$ENDIF}

var
  FinanceModeTables: TFinanceModeTables absolute SCHLUSS.Data3200;

{ ADDRESS: MAIN 0x000e01e8 }
procedure TFinanceMenuButton.Activate;
begin
  UBERMENU.ShowMenu(UBERMENU.TMenuWindowState(GFX.PPointerSlot(@MAP.MenuWindowOffset)^^));
end;

{ ADDRESS: MAIN 0x000e01fc }
procedure TFinanceValueToggle.Activate;
type
  TFinanceCaptionControlView = UIBASE.TBitmapControlCallView;
  PFinanceCaptionControlView = ^TFinanceCaptionControlView;
  TFinanceValueCaption = packed record
    UnknownPrefix: array[0..8] of Byte; VmtOffset: Word; Text: String; UnknownTail: array[0..3] of Byte;
  end;
  TFinanceCaptionWindowView = packed record
    Pad0: array[0..383] of Byte; Image: TImage;
    Pad184: array[0..142] of Byte; FinanceBackground: Graphics.TBitmap;
    Pad217: array[0..875] of Byte; Caption: TFinanceValueCaption;
  end;
  PFinanceCaptionWindowView = ^TFinanceCaptionWindowView;
  TFinanceValueLabels = array[0..5] of String;
  PFinanceValueLabels = ^TFinanceValueLabels;
const
  FinanceValueCaptionSizeCheck = 1 div Ord(SizeOf(TFinanceValueCaption) = 271);
  FinanceCaptionWindowSizeCheck = 1 div Ord(SizeOf(TFinanceCaptionWindowView) = 1682);
begin
  DATEN.EndingFinanceColorState[2] := Selected;
  PFinanceCaptionWindowView(MAP.FinanceMenuFormPtr)^.Caption.Text :=
    GFX.FormatScaledInteger(ABRECHNE.ComputeSelectedPropertyValueCharge) + '_' +
    PFinanceValueLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];
  PFinanceCaptionControlView(@PFinanceCaptionWindowView(MAP.FinanceMenuFormPtr)^.Caption)^.RestoreBackground(
    PFinanceCaptionWindowView(MAP.FinanceMenuFormPtr)^.Image,
      PFinanceCaptionWindowView(MAP.FinanceMenuFormPtr)^.FinanceBackground);
  PFinanceCaptionControlView(@PFinanceCaptionWindowView(MAP.FinanceMenuFormPtr)^.Caption)^.Draw(
    PFinanceCaptionWindowView(MAP.FinanceMenuFormPtr)^.Image);
end;

{ ADDRESS: MAIN 0x000e0294 }
function HitTestFinanceItem(X, Y: Word; ItemIndex: ShortInt; var Window: TFinanceItemTableView): Byte;
begin
  Result := Byte(GFX.PointWithinBounds(X, Y,
    Window.Items^[ItemIndex].Left, Window.Items^[ItemIndex].Top,
    Window.Items^[ItemIndex].Right, Window.Items^[ItemIndex].Bottom));
end;

{ ADDRESS: MAIN 0x000e0300 }
procedure TGeldmenuform.BildimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    if UIBASE.ToggleSelectionAtPoint(Word(X), Word(Y), PFinanceInteractionView(Self)^.Image,
      PFinanceWindowStateView(Self)^.ValueToggle) <> 0 then
      TImage(PFinanceInteractionView(Self)^.Image).Refresh
    else
      case PFinanceInteractionView(Self)^.ViewMode of
        0:
          if HitTestFinanceItem(Word(X), Word(Y), 23, PFinanceItemTableView(Self)^) <> 0 then
          begin
            PFinanceInteractionView(Self)^.PressedButton := 23;
            DrawFinancePressedItem(23, PFinanceItemTableView(Self)^);
            TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 24, PFinanceItemTableView(Self)^) <> 0 then
          begin
            PFinanceInteractionView(Self)^.PressedButton := 24;
            DrawFinancePressedItem(24, PFinanceItemTableView(Self)^);
            TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 18, PFinanceItemTableView(Self)^) <> 0 then
          begin
            PFinanceInteractionView(Self)^.PressedButton := 18;
            DrawFinancePressedItem(18, PFinanceItemTableView(Self)^);
            TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 19, PFinanceItemTableView(Self)^) <> 0 then
          begin
            PFinanceInteractionView(Self)^.PressedButton := 19;
            DrawFinancePressedItem(19, PFinanceItemTableView(Self)^);
            TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 20, PFinanceItemTableView(Self)^) <> 0 then
          begin
            PFinanceInteractionView(Self)^.PressedButton := 20;
            DrawFinancePressedItem(20, PFinanceItemTableView(Self)^);
            TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 21, PFinanceItemTableView(Self)^) <> 0 then
          begin
            PFinanceInteractionView(Self)^.PressedButton := 21;
            DrawFinancePressedItem(21, PFinanceItemTableView(Self)^);
            TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
          end;
      end;
end;

{ ADDRESS: MAIN 0x000e04d3 }
procedure TGeldmenuform.BildimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TFinanceGlobalLabels = array[0..5] of String; PFinanceGlobalLabels = ^TFinanceGlobalLabels;
  TRenovationCycles = packed record
    Pad: array[0..147] of Byte; Previous, Next: array[0..5] of Byte;
    Tail: array[0..351] of Byte;
  end;
  TFinanceTransferAmount = packed record Pad: array[0..7] of Byte; Words: array[0..1] of Word; Tail: array[0..11]
    of Byte; end;
const
  RenovationCyclesSizeCheck = 1 div Ord(SizeOf(TRenovationCycles) = 512);
  AmountSize14 = 1 div Ord(SizeOf(TFinanceTransferAmount) = 24);
var
  Names: TFinanceCaptionBanks absolute MAP.WindowUiStateStorage;
  RenovationMode: TFinanceRenovationModeView absolute DATEN.PadData1200_00CA;
  RenovationCycles: TRenovationCycles absolute SCHLUSS.Data3200;
  Amount: TFinanceTransferAmount absolute MAP.FinanceParametersStorage;
begin
  if Button = mbLeft then
  begin
    case PFinanceInteractionView(Self)^.ViewMode of
      0:
        if PFinanceInteractionView(Self)^.PressedButton = 23 then
        begin
          RestoreFinanceReleasedItem(23, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 23, PFinanceItemTableView(Self)^) <> 0 then
          begin
            WORLDOBJ.TryTakeActorLoan(LongInt(Amount.Words), 1);
            RefreshFinanceAccountSummary(PFinanceWindowStateView(Self)^);
            DrawFinanceAccountValues(PFinanceInteractionView(Self)^);
          end;
          TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
        end
        else if PFinanceInteractionView(Self)^.PressedButton = 24 then
        begin
          RestoreFinanceReleasedItem(24, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 24, PFinanceItemTableView(Self)^) <> 0 then
          begin
            WORLDOBJ.TryRepayActorLoan(LongInt(Amount.Words), 1);
            RefreshFinanceAccountSummary(PFinanceWindowStateView(Self)^);
            DrawFinanceAccountValues(PFinanceInteractionView(Self)^);
          end;
          TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
        end
        else if PFinanceInteractionView(Self)^.PressedButton = 18 then
        begin
          RestoreFinanceReleasedItem(18, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 18, PFinanceItemTableView(Self)^) <> 0 then
          begin
            RenovationMode.Current := RenovationCycles.Next[RenovationMode.Current];
            DrawFinanceText(27, 5, Names.RenovationCaptions^[RenovationMode.Current], PFinanceItemTableView(Self)^);
          end;
          TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
        end
        else if PFinanceInteractionView(Self)^.PressedButton = 19 then
        begin
          RestoreFinanceReleasedItem(19, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 19, PFinanceItemTableView(Self)^) <> 0 then
          begin
            RenovationMode.Current := RenovationCycles.Previous[RenovationMode.Current];
            DrawFinanceText(27, 5, Names.RenovationCaptions^[RenovationMode.Current], PFinanceItemTableView(Self)^);
          end;
          TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
        end
        else if PFinanceInteractionView(Self)^.PressedButton = 20 then
        begin
          RestoreFinanceReleasedItem(20, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 20, PFinanceItemTableView(Self)^) <> 0 then
          begin
            GFX.PByteValue(MAP.ActorStatusPtr)^ := Byte(GFX.MaxInt32(0, Integer(GFX.PByteValue(MAP.ActorStatusPtr)^) - 1));
            DrawFinanceText(25, 5, Names.AdvertisingCaptions^[GFX.PByteValue(MAP.ActorStatusPtr)^],
              PFinanceItemTableView(Self)^);
            DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(1)) + ' ' +
              PFinanceGlobalLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(Self)^);
          end;
          TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
        end
        else if PFinanceInteractionView(Self)^.PressedButton = 21 then
        begin
          RestoreFinanceReleasedItem(21, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 21, PFinanceItemTableView(Self)^) <> 0 then
          begin
            GFX.PByteValue(MAP.ActorStatusPtr)^ := Byte(GFX.MinInt32(7, Integer(GFX.PByteValue(MAP.ActorStatusPtr)^) + 1));
            DrawFinanceText(25, 5, Names.AdvertisingCaptions^[GFX.PByteValue(MAP.ActorStatusPtr)^],
              PFinanceItemTableView(Self)^);
            DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(1)) + ' ' +
              PFinanceGlobalLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(Self)^);
          end;
          TImage(PFinanceInteractionView(Self)^.Image).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
        end;
    end;
    PFinanceInteractionView(Self)^.PressedButton := 0;
  end;
end;

{ ADDRESS: MAIN 0x000e0820 }
procedure TGeldmenuform.UeberschriftImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
type
  TFinanceDrag = packed record
    Pad0: array[0..517] of Byte;
    X0, Y0, X1, Y1: Integer;
  end;
  PFinanceDrag = ^TFinanceDrag;
  PPoint = ^TPoint;
begin
  if (Button = mbLeft) and
    (HitTestFinanceItem(Word(X), Word(Y), 5, PFinanceItemTableView(Self)^) <> 0) then
  begin
    PFinanceInteractionView(Self)^.PressedButton := 5;
    DrawFinancePressedItem(5, PFinanceItemTableView(Self)^);
    UeberschriftImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
  end;
  if HitTestFinanceItem(Word(X), Word(Y), 6, PFinanceItemTableView(Self)^) <> 0 then
  begin
    PFinanceInteractionView(Self)^.PressedButton := 6;
    WinProcs.GetCursorPos(PPoint(@PFinanceDrag(Self)^.X0)^);
    PFinanceDrag(Self)^.X0 := PFinanceDrag(Self)^.X0 - TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Left;
    PFinanceDrag(Self)^.Y0 := PFinanceDrag(Self)^.Y0 - TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Top;
    TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Height := 16;
    PFinanceWindowStateView(Self)^.TitleDoubleClick := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x000e08e0 }
procedure TGeldmenuform.UeberschriftImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  TFinanceDrag = packed record
    Pad0: array[0..517] of Byte;
    X0, Y0, X1, Y1: Integer;
  end;
  PFinanceDrag = ^TFinanceDrag;
  PPoint = ^TPoint;
begin
  if (PFinanceInteractionView(Self)^.PressedButton = 6) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PPoint(@PFinanceDrag(Self)^.X1)^);
    Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width,
      GFX.MaxInt32(0, PFinanceDrag(Self)^.X1 - PFinanceDrag(Self)^.X0));
    Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height,
      GFX.MaxInt32(0, PFinanceDrag(Self)^.Y1 - PFinanceDrag(Self)^.Y0));
  end;
end;

{ ADDRESS: MAIN 0x000e096d }
procedure TGeldmenuform.UeberschriftImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if (Button = mbLeft) and (PFinanceInteractionView(Self)^.PressedButton = 5) then
  begin
    RestoreFinanceReleasedItem(5, PFinanceItemTableView(Self)^);
    UeberschriftImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
    if HitTestFinanceItem(Word(X), Word(Y), 5, PFinanceItemTableView(Self)^) <> 0 then
      CloseFinanceWindow(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^);
  end;
  if (PFinanceInteractionView(Self)^.PressedButton = 6) and (PFinanceWindowStateView(Self)^.TitleDoubleClick = 0) then
    TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Height :=
      PFinanceItemTableView(Self)^.Items^[0].Bottom + 1;
  PFinanceInteractionView(Self)^.PressedButton := 0;
end;

{ ADDRESS: MAIN 0x000e09f7 }
procedure TGeldmenuform.MenuImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var I: ShortInt;
begin
  if Button = mbLeft then
    if OPTIONEN.PControlDispatchView(@PFinanceWindowStateView(Self)^.MenuButton)^.HandleMouseDown(X, Y, MenuImage) then
      MenuImage.Refresh
    else if HitTestFinanceItem(Word(X), Word(Y), 15, PFinanceItemTableView(Self)^) <> 0 then
    begin
      PFinanceInteractionView(Self)^.PressedButton := 15;
      DrawFinancePressedItem(15, PFinanceItemTableView(Self)^);
      MenuImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else
      for I := 9 to 14 do
        if HitTestFinanceItem(Word(X), Word(Y), I, PFinanceItemTableView(Self)^) <> 0 then
          if FinanceModeTables.ModeByItem[I] <> PFinanceInteractionView(Self)^.ViewMode then
          begin
            SetFinanceViewMode(FinanceModeTables.ModeByItem[I], PFinanceInteractionView(Self)^);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
          end;
end;

{ ADDRESS: MAIN 0x000e0ad5 }
procedure TGeldmenuform.MenuImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
{ Original two-byte frame; local name and type are unresolved. }
var Reserved: Integer;
begin
end;

{ ADDRESS: MAIN 0x000e0add }
procedure TGeldmenuform.MenuImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if OPTIONEN.PControlDispatchView(@PFinanceWindowStateView(Self)^.MenuButton)^.HandleMouseUp(X, Y, MenuImage) then
      MenuImage.Refresh
    else if PFinanceInteractionView(Self)^.PressedButton = 15 then
    begin
      RestoreFinanceReleasedItem(15, PFinanceItemTableView(Self)^);
      MenuImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if HitTestFinanceItem(Word(X), Word(Y), 15, PFinanceItemTableView(Self)^) <> 0 then
        CloseFinanceWindow(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^);
    end;
    PFinanceInteractionView(Self)^.PressedButton := 0;
  end;
end;

{ ADDRESS: MAIN 0x000e0b76 }
function SelectFinanceItemImage(ItemIndex: ShortInt; Window: PFinanceImageView): Pointer;
begin
  if (ItemIndex >= 17) and (ItemIndex <= 117) then
    Result := Window^.Image
  else if (ItemIndex >= 8) and (ItemIndex <= 16) then
    Result := Window^.MenuImage
  else if (ItemIndex >= 4) and (ItemIndex <= 7) then
    Result := Window^.HeadingImage;
end;

{ ADDRESS: MAIN 0x000e0be5 }
function TFinanceBackgroundBitmapView.SelectBitmap(ItemIndex: ShortInt): Graphics.TBitmap;
begin
  if (ItemIndex >= 17) and (ItemIndex <= 117) then
  begin
    case Mode of
      0: SelectBitmap := Mode0Bitmap;
      1: SelectBitmap := Mode1Bitmap;
    else
      SelectBitmap := OtherModeBitmap;
    end;
    Exit;
  end;
  if (ItemIndex >= 8) and (ItemIndex <= 16) then
    SelectBitmap := MenuBitmap
  else if (ItemIndex >= 4) and (ItemIndex <= 7) then
    SelectBitmap := HeadingBitmap;
end;

{ ADDRESS: MAIN 0x000e0c8b }
function GetFinanceItemImageDC(ItemIndex: Byte; var Window: TFinanceItemTableView): Word;
begin
  GetFinanceItemImageDC := TImage(SelectFinanceItemImage(ItemIndex, @Window)).Canvas.Handle;
end;

{ ADDRESS: MAIN 0x000e0cbd }
function GetFinanceItemBackgroundDC(ItemIndex: Byte; var Window): Word;
begin
  GetFinanceItemBackgroundDC := TFinanceBackgroundBitmapView(Window).SelectBitmap(ItemIndex).Canvas.Handle;
end;

{ ADDRESS: MAIN 0x000e0cef }
procedure RestoreFinanceItemBackground(ItemIndex: ShortInt; Window: PFinanceItemTableView);
var SourceDC, DestDC: Word;
begin
  SourceDC := GetFinanceItemBackgroundDC(ItemIndex, Window^);
  DestDC := GetFinanceItemImageDC(ItemIndex, Window^);
  WinProcs.BitBlt(DestDC,
    Window^.Items^[ItemIndex].Left,
    Window^.Items^[ItemIndex].Top,
    Window^.Items^[ItemIndex].Right - Window^.Items^[ItemIndex].Left + 1,
    Window^.Items^[ItemIndex].Bottom - Window^.Items^[ItemIndex].Top + 1,
    SourceDC,
    Window^.Items^[ItemIndex].Left,
    Window^.Items^[ItemIndex].Top,
    SRCCOPY);
end;

{ ADDRESS: MAIN 0x000e0dea }
procedure DrawFinanceText(ItemIndex, Style: ShortInt; Text: String; var Window: TFinanceItemTableView);
var Image: Pointer;
begin
  case Style of
    4, 7, 5, 6:
      RestoreFinanceItemBackground(ItemIndex, @Window);
  end;
  Image := SelectFinanceItemImage(ItemIndex, PFinanceImageView(@Window));
  case Style of
    2, 6:
      GFX.DrawBitmapText(Image, 9, Window.Items^[ItemIndex].Left, Window.Items^[ItemIndex].Top,
        Window.Items^[ItemIndex].Right - Window.Items^[ItemIndex].Left + 1, 0, 0, Text);
    1, 5, 9:
      GFX.DrawBitmapText(Image, 9, Window.Items^[ItemIndex].Left, Window.Items^[ItemIndex].Top,
        Window.Items^[ItemIndex].Right - Window.Items^[ItemIndex].Left + 1, 0, 1, Text);
    3:
      GFX.DrawBitmapText(Image, 1, Window.Items^[ItemIndex].Left, Window.Items^[ItemIndex].Top,
        Window.Items^[ItemIndex].Right - Window.Items^[ItemIndex].Left + 1, 0, 1, Text);
    0, 4:
      GFX.DrawBitmapText(Image, 9, Window.Items^[ItemIndex].Left, Window.Items^[ItemIndex].Top,
        Window.Items^[ItemIndex].Right - Window.Items^[ItemIndex].Left + 1, 0, 2, Text);
    7:
      GFX.DrawBitmapText(Image, 11, Window.Items^[ItemIndex].Left, Window.Items^[ItemIndex].Top,
        Window.Items^[ItemIndex].Right - Window.Items^[ItemIndex].Left + 1, 0, 2, Text);
    8:
      GFX.DrawBitmapText(Image, 9, Window.Items^[ItemIndex].Left + 1, Window.Items^[ItemIndex].Top + 1,
        Window.Items^[ItemIndex].Right - Window.Items^[ItemIndex].Left + 1, 0, 1, Text);
  end;
end;

{ ADDRESS: MAIN 0x000e1100 }
procedure RestoreFinanceReleasedItem(ItemIndex: Byte; var Window: TFinanceItemTableView);
begin
  RestoreFinanceItemBackground(ItemIndex, @Window);
  case ItemIndex of
    23: DrawFinanceText(32, 9, Window.ItemLabels^.TakeLoanLabel, Window);
    24: DrawFinanceText(33, 9, Window.ItemLabels^.RepayLoanLabel, Window);
    15: DrawFinanceText(16, 9, Window.CloseLabelBank^.CloseLabel, Window);
  end;
end;

{ ADDRESS: MAIN 0x000e1178 }
procedure DrawFinancePressedItem(ItemIndex: ShortInt; var Window: TFinanceItemTableView);
var SourceDC, DestinationDC: Word;
begin
  DestinationDC := GetFinanceItemImageDC(Byte(ItemIndex), Window);
  case ItemIndex of
    5: SourceDC := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
    23, 24: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[7].Canvas.Handle;
    20, 18: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[8].Canvas.Handle;
    21, 19: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[10].Canvas.Handle;
    15: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[9].Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, Window.Items^[ItemIndex].Left, Window.Items^[ItemIndex].Top,
    Window.Items^[ItemIndex].Right - Window.Items^[ItemIndex].Left + 1,
    Window.Items^[ItemIndex].Bottom - Window.Items^[ItemIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case ItemIndex of
    23: DrawFinanceText(32, 8, Window.ItemLabels^.TakeLoanLabel, Window);
    24: DrawFinanceText(33, 8, Window.ItemLabels^.RepayLoanLabel, Window);
    15: DrawFinanceText(16, 8, Window.CloseLabelBank^.CloseLabel, Window);
  end;
end;

{ ADDRESS: MAIN 0x000e1345 }
function SumRecentFinanceHistory(SeriesIndex: Byte; var Window: TFinanceWindowStateView): LongInt;
const
  HistorySampleCapacity = 120;
  RecentSampleLimit = 12;
var
  SampleIndex: Byte;
  ReservedStackByte: Byte;
  Total: LongInt;
begin
  with Window.HistoryGraphs^[4] do
  begin
    Total := 0;
    for SampleIndex := 1 to Byte(GFX.MinInt32(LongInt(Count), RecentSampleLimit)) do
      Total := Total + Rows[(Byte(Count) + Byte(First) - SampleIndex) mod HistorySampleCapacity, SeriesIndex];
  end;
  Result := Total;
end;

{ ADDRESS: MAIN 0x000e13f1 }
function GetFinanceAccountValue(AccountIndex: ShortInt; Window: PFinanceWindowStateView): LongInt;
begin
  GetFinanceAccountValue := Window^.AccountValues[AccountIndex];
end;

{ ADDRESS: MAIN 0x000e1419 }
procedure AddFinanceAccountValue(AccountIndex: ShortInt; Amount: LongInt; Window: PFinanceWindowStateView);
begin
  Window^.AccountValues[AccountIndex] := Window^.AccountValues[AccountIndex] + Amount;
end;

{ ADDRESS: MAIN 0x000e1452 }
procedure RefreshFinanceAccountTotals(var Window: TFinanceWindowStateView);
var ItemIndex: ShortInt;
begin
  Window.AccountValues[FinanceAccountPeriodTotal] := 0;
  for ItemIndex := FinanceAccountPeriodFirst to FinanceAccountPeriodLast do
    Window.AccountValues[FinanceAccountPeriodTotal] :=
      Window.AccountValues[ItemIndex] +
      Window.AccountValues[FinanceAccountPeriodTotal];
  RefreshFinanceAccountSummary(Window);
  RedrawFinanceWindow(PFinanceInteractionView(@Window)^);
end;

{ ADDRESS: MAIN 0x000e14b4 }
procedure DrawFinanceGraphPoint(ColorIndex: Byte; X, Y: Word; var Window: TFinanceWindowStateView);
var DestDC, SourceDC: Word;
begin
  DestDC := Window.Image.Canvas.Handle;
  SourceDC := Window.Bitmaps[0].Canvas.Handle;
  WinProcs.BitBlt(DestDC, X, Y, 2, 2, SourceDC, (ColorIndex - 1) * 2, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000e151b }
procedure DrawFinanceGraphLine(ColorIndex: Byte; X1, Y1, X2, Y2: Integer; var Window: TFinanceWindowStateView);
var
  Coordinate: Integer;
  SwapCoordinate: Integer;
  Step: Double;
  Interpolated: Double;
  Delta: Double;
begin
  if Abs(Y1 - Y2) > Abs(X1 - X2) then
  begin
    if Y1 > Y2 then
    begin
      SwapCoordinate := Y1;
      Y1 := Y2;
      Y2 := SwapCoordinate;
      SwapCoordinate := X1;
      X1 := X2;
      X2 := SwapCoordinate;
    end;
    Delta := X2 - X1;
    Step := Delta / (Y2 - Y1);
    Interpolated := X1;
    DrawFinanceGraphPoint(ColorIndex, X1, Y1, PFinanceWindowStateView(@Window)^);
    for Coordinate := Y1 + 1 to Y2 do
    begin
      Interpolated := Interpolated + Step;
      DrawFinanceGraphPoint(ColorIndex, Round(Interpolated), Coordinate, PFinanceWindowStateView(@Window)^);
    end;
  end
  else
  begin
    Delta := Y2 - Y1;
    Step := Delta / (X2 - X1);
    Interpolated := Y1;
    DrawFinanceGraphPoint(ColorIndex, X1, Y1, PFinanceWindowStateView(@Window)^);
    for Coordinate := X1 + 1 to X2 do
    begin
      Interpolated := Interpolated + Step;
      DrawFinanceGraphPoint(ColorIndex, Coordinate, Round(Interpolated), PFinanceWindowStateView(@Window)^);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e16b7 }
procedure DrawFinanceHistoryGraphs(var Window: TFinanceInteractionView);
type
  TFinanceGraphColors = array[-3..8] of Byte;
  TFinanceCalendar = GFX.TCalendarTextView;
  PFinanceCalendar = ^TFinanceCalendar;
  TFinanceGraphLabels = array[0..5] of String; PFinanceGraphLabels = ^TFinanceGraphLabels;
const
  HistorySampleCapacity = 120;
  HistorySize14 = 1 div Ord(SizeOf(TFinanceHistory) = 3850);
  HistoriesSize14 = 1 div Ord(SizeOf(TFinanceHistoryTable) = $3C28);
var
  Scale, Origin, Span, Bottom, Top: Double;
  Width, Series, Sample: LongInt;
  Colors: TFinanceGraphColors absolute DATEN.EndingFinanceColorState;
begin
  case Window.ViewMode of
    2..5:
      with PFinanceHistoryTable(PFinanceWindowStateView(@Window)^.HistoryGraphs)^[ShortInt(Window.ViewMode)] do
      begin
        Span := MaxValue div 2 - MinValue div 2;
        if Span <> 0 then
        begin
          Bottom := Integer(PFinanceItemTableView(@Window)^.Items^[111].Bottom) - 1;
          Top := Integer(PFinanceItemTableView(@Window)^.Items^[111].Top);
          Scale := (Top - Bottom) / Span / 2;
          Origin := (MaxValue * Bottom - MinValue * Top) / Span / 2;
          Width := Integer(PFinanceItemTableView(@Window)^.Items^[111].Right) - 1 - Integer(PFinanceItemTableView(
            @Window)^.Items^[111].Left);
          for Series := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] downto 1 do
            for Sample := 1 to Count - 1 do
              DrawFinanceGraphLine(Colors[Series],
                Integer(PFinanceItemTableView(@Window)^.Items^[111].Left) + (Sample - 1) * Width div (Count - 1),
                Round(Rows[(First + Sample - 1) mod HistorySampleCapacity, Series] * Scale + Origin),
                Integer(PFinanceItemTableView(@Window)^.Items^[111].Left) + Sample * Width div (Count - 1),
                Round(Rows[(First + Sample) mod HistorySampleCapacity, Series] * Scale + Origin),
                PFinanceWindowStateView(@Window)^);
        end;
        DrawFinanceText(116, 2, GFX.GetEarlierCalendarMonthName(120, PFinanceCalendar(MAP.GameCalendar)^) + ' ' +
          GFX.FormatEarlierCalendarYear(10, GFX.PCalendarFieldsView(MAP.GameCalendar)^), PFinanceItemTableView(@Window)^);
        DrawFinanceText(117, 0, GFX.GetCalendarMonthName(PFinanceCalendar(MAP.GameCalendar)^) + ' ' +
          GFX.FormatCalendarYear(GFX.PCalendarFieldsView(MAP.GameCalendar)^), PFinanceItemTableView(@Window)^);
        case Window.ViewMode of
          2, 3:
          begin
            DrawFinanceText(113, 2, GFX.FormatScaledInteger(MaxValue) + '_' +
              PFinanceGraphLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
            DrawFinanceText(114, 2, GFX.FormatScaledInteger((MaxValue + MinValue) div 2) + '_' +
              PFinanceGraphLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
            DrawFinanceText(115, 2, GFX.FormatScaledInteger(MinValue) + '_' +
              PFinanceGraphLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
          end;
          4, 5:
          begin
            DrawFinanceText(113, 0, IntToStr(MaxValue), PFinanceItemTableView(@Window)^);
            DrawFinanceText(114, 0, IntToStr((MaxValue + MinValue) div 2), PFinanceItemTableView(@Window)^);
            DrawFinanceText(115, 0, IntToStr(MinValue), PFinanceItemTableView(@Window)^);
          end;
        end;
      end;
  end;
end;

{ ADDRESS: MAIN 0x000e1ba5 }
procedure HideFinanceValueControls(var Window: TFinanceInteractionView);
var Finance: TFinanceWindowStateView absolute Window;
begin
  case Finance.ViewMode of
    0: ;
    1: begin
      if Finance.ValueToggle.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.ValueToggle)^.Disable(Finance.Image, @Finance.Bitmaps[2]);
      if Finance.PrimaryCaption.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.PrimaryCaption)^.Disable(Finance.Image, @Finance.Bitmaps[2]);
      if Finance.SecondaryCaption.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.SecondaryCaption)^.Disable(Finance.Image, @Finance.Bitmaps[2]);
      if Finance.ValueCaption.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.ValueCaption)^.Disable(Finance.Image, @Finance.Bitmaps[2]);
    end;
  else
    begin
      if Finance.ValueToggle.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.ValueToggle)^.Disable(Finance.Image, @Finance.Bitmaps[3]);
      if Finance.PrimaryCaption.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.PrimaryCaption)^.Disable(Finance.Image, @Finance.Bitmaps[3]);
      if Finance.SecondaryCaption.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.SecondaryCaption)^.Disable(Finance.Image, @Finance.Bitmaps[3]);
      if Finance.ValueCaption.Enabled <> 0 then
        OPTIONEN.PControlDispatchView(@Finance.ValueCaption)^.Disable(Finance.Image, @Finance.Bitmaps[3]);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e1d1f }
procedure RefreshFinanceValueCaptions(var Window: TFinanceInteractionView);
type
  TFinanceValueControlsView = packed record
    Pad0: array[0..383] of Byte; Image: TImage;
    Pad184: array[0..3] of Byte; Mode: Byte;
    Pad189: array[0..137] of Byte; BackgroundBitmap: Graphics.TBitmap;
    Pad217: array[0..333] of Byte;
    PrimaryCaption, SecondaryCaption, ValueCaption: DATEN.TLabelCallbacks;
    Pad692: array[0..4] of Byte; ValueToggle: TFinanceValueToggle;
  end;
  TFinanceLabelPrefix = array[0..5] of String;
  PFinanceLabelPrefix = ^TFinanceLabelPrefix;
const
  CaptionSizeCheck = 1 div Ord(SizeOf(DATEN.TLabelCallbacks) = 271);
  ToggleSizeCheck = 1 div Ord(SizeOf(TFinanceValueToggle) = 280);
  WindowSizeCheck = 1 div Ord(SizeOf(TFinanceValueControlsView) = 1967);
var Finance: TFinanceValueControlsView absolute Window;
begin
  case Finance.Mode of
    0:
    begin
      if Finance.ValueToggle.Enabled = 0 then
        Finance.ValueToggle.Enable(Finance.Image);
      Finance.ValueToggle.RestoreBackground(Finance.Image, Finance.BackgroundBitmap);
      Finance.ValueToggle.Draw(Finance.Image);
      if Finance.PrimaryCaption.Enabled = 0 then
        Finance.PrimaryCaption.Enable(Finance.Image);
      Finance.PrimaryCaption.RestoreBackground(Finance.Image, Finance.BackgroundBitmap);
      Finance.PrimaryCaption.Draw(Finance.Image);
      if Finance.SecondaryCaption.Enabled = 0 then
        Finance.SecondaryCaption.Enable(Finance.Image);
      Finance.SecondaryCaption.RestoreBackground(Finance.Image, Finance.BackgroundBitmap);
      Finance.SecondaryCaption.Draw(Finance.Image);
      Finance.ValueCaption.Text := GFX.FormatScaledInteger(ABRECHNE.ComputeSelectedPropertyValueCharge) + '_' +
        PFinanceLabelPrefix(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];
      if Finance.ValueCaption.Enabled = 0 then
        Finance.ValueCaption.Enable(Finance.Image);
      Finance.ValueCaption.RestoreBackground(Finance.Image, Finance.BackgroundBitmap);
      Finance.ValueCaption.Draw(Finance.Image);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e1eeb }
procedure RedrawFinanceWindow(var Window: TFinanceInteractionView);
begin
  HideFinanceValueControls(Window);
  RestoreFinanceItemBackground(17, @Window);
  DrawFinanceViewLabels(Window);
  DrawFinanceAccountValues(Window);
  DrawFinanceHistoryGraphs(Window);
  RefreshFinanceValueCaptions(Window);
  TImage(Window.Image).Refresh;
end;

{ ADDRESS: MAIN 0x000e1f3f }
procedure DrawFinanceHeading;
type
  TFinanceMessageSlots = array[0..14] of String;
  PFinanceMessageSlots = ^TFinanceMessageSlots;
begin
  RestoreFinanceItemBackground(4, PFinanceItemTableView(@Window));
  DrawFinanceText(7, 3, PFinanceMessageSlots(MAP.SharedTextPointers.CommonCaptionsPtr)^[14], PFinanceItemTableView(@Window)^);
  TImage(PFinanceImageView(@Window)^.Image).Refresh;
end;

{ ADDRESS: MAIN 0x000e1f79 }
procedure DrawFinanceMenuSelection(var Window: TFinanceItemTableView);
type
  PFinanceSelectionPaint = ^TFinanceSelectionPaint;
  TFinanceSelectionPaint = packed record
    Pad0: array[0..387] of Byte;
    MenuImage: TImage;
    Mode: ShortInt;
    Pad189: array[0..157] of Byte;
    Bitmap227: Graphics.TBitmap;
    Pad22B: array[0..35] of Byte;
    Dispatch: OPTIONEN.TControlDispatchView;
    Pad25A: array[0..1079] of Byte;
    Items: PFinanceItemBoundsTable;
  end;
const
  PaintViewSize14 = 1 div Ord(SizeOf(TFinanceSelectionPaint) = 1686);
var Src, Dst: Word; N: ShortInt;
begin
  RestoreFinanceItemBackground(8, PFinanceItemTableView(@PFinanceSelectionPaint(@Window)^));
  Src := PFinanceSelectionPaint(@Window)^.Bitmap227.Canvas.Handle;
  Dst := PFinanceSelectionPaint(@Window)^.MenuImage.Canvas.Handle;
  N := FinanceModeTables.SelectedItem[PFinanceSelectionPaint(@Window)^.Mode];
  WinProcs.BitBlt(Dst,
    PFinanceSelectionPaint(@Window)^.Items^[N].Left, PFinanceSelectionPaint(@Window)^.Items^[N].Top,
    PFinanceSelectionPaint(@Window)^.Items^[N].Right - PFinanceSelectionPaint(@Window)^.Items^[N].Left + 1,
    PFinanceSelectionPaint(@Window)^.Items^[N].Bottom - PFinanceSelectionPaint(@Window)^.Items^[N].Top + 1,
    Src, PFinanceSelectionPaint(@Window)^.Items^[N].Left - PFinanceSelectionPaint(@Window)^.Items^[9].Left,
    PFinanceSelectionPaint(@Window)^.Items^[N].Top - PFinanceSelectionPaint(@Window)^.Items^[9].Top, SRCCOPY);
  RestoreFinanceReleasedItem(15, Window);
  OPTIONEN.PControlDispatchView(@PFinanceSelectionPaint(@Window)^.Dispatch)^.Draw(PFinanceSelectionPaint(@Window)
    ^.MenuImage);
  PFinanceSelectionPaint(@Window)^.MenuImage.Repaint;
end;

{ ADDRESS: MAIN 0x000e20e7 }
procedure SetFinanceViewMode(Mode: Byte; var Window: TFinanceInteractionView);
begin
  Window.ViewMode := Mode;
  RedrawFinanceWindow(Window);
  DrawFinanceMenuSelection(PFinanceItemTableView(@Window)^);
end;

{ ADDRESS: MAIN 0x000e210a }
procedure RecordFinanceHistorySample(Window: Pointer);
type
  TFinancePlayerCounters = packed record Pad: array[0..47] of Byte; Counters: array[1..8] of Byte; end;
  PFinancePlayerCounters = ^TFinancePlayerCounters;
const
  HistorySampleCapacity = 120;
  HistorySize14 = 1 div Ord(SizeOf(TFinanceHistory) = 3850);
  HistoriesSize14 = 1 div Ord(SizeOf(TFinanceHistoryTable) = $3C28);
var ActorIndex: Byte;
begin
  with PFinanceHistoryTable(PFinanceWindowStateView(Window)^.HistoryGraphs)^[2] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    begin
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := WORLDOBJ.GetActorBalance(ActorIndex) -
    WORLDOBJ.GetActorLoanBalance(ActorIndex);
      MaxValue := GFX.MaxInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MaxValue);
      MinValue := GFX.MinInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MinValue);
      MaxValue := GFX.MaxInt32(-MinValue, MaxValue);
      MinValue := GFX.MinInt32(MinValue, -MaxValue);
    end;
    if Count < HistorySampleCapacity then Inc(Count)
    else First := (First + 1) mod HistorySampleCapacity;
  end;
  with PFinanceHistoryTable(PFinanceWindowStateView(Window)^.HistoryGraphs)^[3] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    begin
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := ABRECHNE.ComputeActorNetWorth(ActorIndex);
      MaxValue := GFX.MaxInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MaxValue);
      MinValue := GFX.MinInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MinValue);
      MaxValue := GFX.MaxInt32(-MinValue, MaxValue);
      MinValue := GFX.MinInt32(MinValue, -MaxValue);
    end;
    if Count < HistorySampleCapacity then Inc(Count)
    else First := (First + 1) mod HistorySampleCapacity;
  end;
  with PFinanceHistoryTable(PFinanceWindowStateView(Window)^.HistoryGraphs)^[4] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    begin
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := WORLDOBJ.GetActorClassZeroCount(ActorIndex);
      MaxValue := ((GFX.MaxInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MaxValue) + 1) div 2) * 2;
    end;
    if Count < HistorySampleCapacity then Inc(Count)
    else First := (First + 1) mod HistorySampleCapacity;
  end;
  with PFinanceHistoryTable(PFinanceWindowStateView(Window)^.HistoryGraphs)^[5] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    begin
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := PFinancePlayerCounters(
    MAP.ActorStatusPtr)^.Counters[ActorIndex];
    end;
    if Count < HistorySampleCapacity then Inc(Count)
    else First := (First + 1) mod HistorySampleCapacity;
  end;
end;

{ ADDRESS: MAIN 0x000e2617 }
procedure RefreshFinanceTotalsIfVisible(var Window: TFinanceWindowStateView);
var ReservedStackWord: Word;
begin
  if TControl(@Window).Height > 0 then
    RefreshFinanceAccountTotals(Window);
end;

{ ADDRESS: MAIN 0x000e2630 }
procedure RefreshFinanceSelection(var Window: TFinanceWindowStateView);
var ReservedStackWord: Word;
begin
  if TControl(@Window).Height > 0 then
    RefreshFinanceAccountTotals(Window);
  DrawFinanceMenuSelection(PFinanceItemTableView(@Window)^);
end;

{ ADDRESS: MAIN 0x000e2653 }
procedure ClearFinanceAccountValues(Window: PFinanceWindowStateView);
var PreviousIndex, CurrentIndex: ShortInt;
begin
  PreviousIndex := FinanceAccountArrayLow;
  CurrentIndex := FinanceAccountPeriodFirst;
  while PreviousIndex <= FinanceAccountPreviousTotal do
  begin
    Window^.AccountValues[PreviousIndex] := 0;
    Window^.AccountValues[CurrentIndex] := 0;
    Inc(PreviousIndex);
    Inc(CurrentIndex);
  end;
end;

{ ADDRESS: MAIN 0x000e269d }
procedure RollFinanceAccountValues(Window: PFinanceWindowStateView);
var PreviousIndex, CurrentIndex: ShortInt;
begin
  RefreshFinanceAccountTotals(Window^);
  PreviousIndex := FinanceAccountArrayLow;
  CurrentIndex := FinanceAccountPeriodFirst;
  while PreviousIndex <= FinanceAccountPreviousTotal do
  begin
    Window^.AccountValues[PreviousIndex] := Window^.AccountValues[CurrentIndex];
    Window^.AccountValues[CurrentIndex] := 0;
    Inc(PreviousIndex);
    Inc(CurrentIndex);
  end;
  RefreshFinanceTotalsIfVisible(Window^);
end;

{ ADDRESS: MAIN 0x000e270f }
procedure DrawFinanceAccountValues(var Window: TFinanceInteractionView);
type
  TFinanceSummaryLabels = array[0..5] of String;
  PFinanceSummaryLabels = ^TFinanceSummaryLabels;
const
  FinanceCaptionBanksSizeCheck = 1 div Ord(SizeOf(TFinanceCaptionBanks) = 96);
  ModeViewSize14 = 1 div Ord(SizeOf(TFinanceRenovationModeView) = 128);
  AdvertisingCaptionSizeCheck = 1 div Ord(SizeOf(TFinanceAdvertisingCaptions) = 168);
  RenovationCaptionSizeCheck = 1 div Ord(SizeOf(TFinanceRenovationCaptions) = 126);
var
  ItemIndex: ShortInt;
  Names: TFinanceCaptionBanks absolute MAP.WindowUiStateStorage;
  RenovationMode: TFinanceRenovationModeView absolute DATEN.PadData1200_00CA;
begin
  case Window.ViewMode of
    0:
    begin
      DrawFinanceText(25, 5, Names.AdvertisingCaptions^[GFX.PByteValue(MAP.ActorStatusPtr)^],
              PFinanceItemTableView(@Window)^);
      DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(1)) + ' ' +
        PFinanceSummaryLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
      DrawFinanceText(27, 5, Names.RenovationCaptions^[RenovationMode.Current], PFinanceItemTableView(@Window)^);
      for ItemIndex := FinanceAccountBalance to FinanceAccountNet do
        if PFinanceCurrentStats(@Window)^.Values[ItemIndex] >= 0 then
          DrawFinanceText(ItemIndex, 4, GFX.FormatScaledInteger(PFinanceCurrentStats(@Window)^.Values[ItemIndex]),
    PFinanceItemTableView(@Window)^)
        else
          DrawFinanceText(ItemIndex, 7, GFX.FormatScaledInteger(PFinanceCurrentStats(@Window)^.Values[ItemIndex]),
    PFinanceItemTableView(@Window)^);
    end;
    1:
      for ItemIndex := FinanceAccountArrayLow to FinanceAccountNet do
        if PFinanceCurrentStats(@Window)^.Values[ItemIndex] >= 0 then
          DrawFinanceText(ItemIndex, 4, GFX.FormatScaledInteger(PFinanceCurrentStats(@Window)^.Values[ItemIndex]),
    PFinanceItemTableView(@Window)^)
        else
          DrawFinanceText(ItemIndex, 7, GFX.FormatScaledInteger(PFinanceCurrentStats(@Window)^.Values[ItemIndex]),
    PFinanceItemTableView(@Window)^);
  end;
end;

{ ADDRESS: MAIN 0x000e28d3 }
procedure DrawFinanceViewLabels(var Window: TFinanceInteractionView);
type
  TFinanceMenuLabels = array[28..52] of String;
  PFinanceMenuLabels = ^TFinanceMenuLabels;
  TFinanceGlobalLabels = array[0..5] of String;
  PFinanceGlobalLabels = ^TFinanceGlobalLabels;
  TFinanceShortLabels = array[0..34] of String[30];
  PFinanceShortLabels = ^TFinanceShortLabels;
const
  MenuLabelsSize14 = 1 div Ord(SizeOf(TFinanceMenuLabels) = $1900);
  ShortLabelsSize14 = 1 div Ord(SizeOf(TFinanceShortLabels) = 1085);
var
  ItemIndex: ShortInt;
begin
  case ShortInt(Window.ViewMode) of
    0:
    begin
      for ItemIndex := 28 to 28 do
        DrawFinanceText(ItemIndex, 2, PFinanceMenuLabels(PFinanceItemTableView(@Window)^.ItemLabels)^[ItemIndex],
          PFinanceItemTableView(@Window)^);
      for ItemIndex := 30 to 30 do
        DrawFinanceText(ItemIndex, 2, PFinanceMenuLabels(PFinanceItemTableView(@Window)^.ItemLabels)^[ItemIndex],
          PFinanceItemTableView(@Window)^);
      for ItemIndex := 29 to 29 do
        DrawFinanceText(ItemIndex, 2, PFinanceMenuLabels(PFinanceItemTableView(@Window)^.ItemLabels)^[ItemIndex],
          PFinanceItemTableView(@Window)^);
      for ItemIndex := 51 to 52 do
        DrawFinanceText(ItemIndex, 2, PFinanceMenuLabels(PFinanceItemTableView(@Window)^.ItemLabels)^[ItemIndex],
          PFinanceItemTableView(@Window)^);
      for ItemIndex := 79 to 81 do
        DrawFinanceText(ItemIndex, 2, PFinanceGlobalLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5],
          PFinanceItemTableView(@Window)^);
      for ItemIndex := 32 to 33 do
        DrawFinanceText(ItemIndex, 1, PFinanceMenuLabels(PFinanceItemTableView(@Window)^.ItemLabels)^[ItemIndex],
          PFinanceItemTableView(@Window)^);
    end;
    1:
    begin
      for ItemIndex := 34 to 52 do
        DrawFinanceText(ItemIndex, 2, PFinanceMenuLabels(PFinanceItemTableView(@Window)^.ItemLabels)^[ItemIndex],
          PFinanceItemTableView(@Window)^);
      for ItemIndex := 53 to 81 do
        DrawFinanceText(ItemIndex, 2, PFinanceGlobalLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[5],
          PFinanceItemTableView(@Window)^);
    end;
    2, 3, 4, 5:
      DrawFinanceText(112, 1, PFinanceShortLabels(MAP.ContextHints)^[FinanceModeNameIndices[ShortInt(Window.ViewMode)]],
        PFinanceItemTableView(@Window)^);
  end;
end;

{ ADDRESS: MAIN 0x000e2ab8 }
procedure RefreshFinanceAccountSummary(var Window: TFinanceWindowStateView);
begin
  Window.AccountValues[FinanceAccountBalance] := WORLDOBJ.GetActorBalance(1);
  Window.AccountValues[FinanceAccountLoan] := -WORLDOBJ.GetActorLoanBalance(1);
  Window.AccountValues[FinanceAccountNet] := WORLDOBJ.GetActorBalance(1) - WORLDOBJ.GetActorLoanBalance(1);
end;

{ ADDRESS: MAIN 0x000e2b11 }
procedure OpenFinanceView(Mode: Byte; var Window: TFinanceInteractionView);
begin
  if Mode <> Window.ViewMode then
    SetFinanceViewMode(Mode, Window);
  ShowFinanceWindow(Window);
end;

{ ADDRESS: MAIN 0x000e2b3a }
procedure ShowFinanceWindow(var Window: TFinanceInteractionView);
begin
  INFOBOXU.HideInfoBox(@GFX.PByteValue(MAP.InfoBoxFormPtr)^);
  TControl(@Window).Enabled := True;
  PFinanceWindowStateView(@Window)^.SavedMainMenuItemIndex := MAP.MainMenuItemIndex;
  Window.PressedButton := 17;
  RefreshFinanceAccountTotals(PFinanceWindowStateView(@Window)^);
  TControl(@Window).BringToFront;
  TControl(@Window).Height := PFinanceItemTableView(@Window)^.Items^[0].Bottom - 1;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(13);
  if Window.ViewMode = 1 then
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(37)
  else
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(13);
end;

{ ADDRESS: MAIN 0x000e2bb4 }
procedure CloseFinanceWindow;
begin

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(14);

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(4);
  TControl(Window).Height := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x000e2bfa }
procedure LoadFinanceWindowData(var Finance: TFinanceItemTableView);
type
  PFinancePathString = ^String;
  TFinanceMenuTextLines = array[28..52] of String;
  PFinanceMenuTextLines = ^TFinanceMenuTextLines;
  TFinanceBoundsWords = array[0..117, 0..3] of Word;
  PFinanceBoundsWords = ^TFinanceBoundsWords;
var
  ItemIndex, CoordinateIndex: ShortInt;
  InputFile: Text;
  LineText: String;
begin
  {$I-}
  Assign(InputFile, PFinancePathString(@MAP.TextFilesDirectory)^ + 'Geldmenu.txt');
  Reset(InputFile);
  if not Eof(InputFile) then ReadLn(InputFile, LineText) else Halt(0);
  for ItemIndex := 28 to 52 do
  begin
    if not Eof(InputFile) then ReadLn(InputFile, LineText) else Halt(0);
    PFinanceMenuTextLines(Finance.ItemLabels)^[ItemIndex] := LineText;
  end;
  ReadLn(InputFile, LineText);
  Finance.CloseLabelBank^.CloseLabel := LineText;
  Close(InputFile);
  Assign(InputFile, MAP.GameDataDirectory + 'Geldmenu.dat');
  Reset(InputFile);
  for ItemIndex := 0 to 117 do
  begin
    if not Eof(InputFile) then ReadLn(InputFile) else Halt(0);
    for CoordinateIndex := 0 to 3 do
    begin
      Read(InputFile, PFinanceBoundsWords(Finance.Items)^[ItemIndex, CoordinateIndex]);
    end;
  end;
  Close(InputFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x000e2e6c }
procedure InitializeFinanceWindow(var Window);
type
  TCommonFinanceLabels = array[0..23] of String; PCommonFinanceLabels = ^TCommonFinanceLabels;
  TFinanceWindowLabels = array[28..52] of String; PFinanceWindowLabels = ^TFinanceWindowLabels;
  TFinanceAllocatedItemBounds = array[0..117] of TFinanceItemBounds;
const
  FinanceWindowSizeCheck = 1 div Ord(SizeOf(TFinanceWindowStateView) = 1967);
var AccountIndex, GraphIndex: ShortInt; SampleIndex, SeriesIndex: Integer;
  Finance:TFinanceWindowStateView absolute Window;
begin
  Finance.ViewMode := 0;
  GetMem(Finance.ItemBounds, SizeOf(TFinanceAllocatedItemBounds));
  GetMem(Finance.WindowLabels, SizeOf(TFinanceWindowLabels));
  GetMem(Finance.ShortLabel, SizeOf(String));
  GetMem(Finance.HistoryGraphs, SizeOf(TFinanceHistoryTable));
  for GraphIndex := 2 to 5 do
    case GraphIndex of
      2, 3:
      begin
        Finance.HistoryGraphs^[GraphIndex].MinValue := -1;
        Finance.HistoryGraphs^[GraphIndex].MaxValue := 1;
        Finance.HistoryGraphs^[GraphIndex].Count := 1;
        Finance.HistoryGraphs^[GraphIndex].First := 0;
        for SeriesIndex := 1 to 8 do
          for SampleIndex := 0 to 119 do
            Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
      end;
      4:
      begin
        Finance.HistoryGraphs^[GraphIndex].MinValue := 0;
        Finance.HistoryGraphs^[GraphIndex].MaxValue := 2;
        Finance.HistoryGraphs^[GraphIndex].Count := 1;
        Finance.HistoryGraphs^[GraphIndex].First := 0;
        for SeriesIndex := 1 to 8 do
          for SampleIndex := 0 to 119 do
            Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
      end;
      5:
      begin
        Finance.HistoryGraphs^[GraphIndex].MinValue := 1;
        Finance.HistoryGraphs^[GraphIndex].MaxValue := 100;
        Finance.HistoryGraphs^[GraphIndex].Count := 1;
        Finance.HistoryGraphs^[GraphIndex].First := 0;
        for SeriesIndex := 1 to 8 do
          for SampleIndex := 0 to 119 do
            Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 50;
      end;
    end;
  LoadFinanceWindowData(PFinanceItemTableView(@Window)^);
  for AccountIndex := FinanceAccountArrayLow to FinanceAccountPeriodTotal do Finance.AccountValues[AccountIndex] := 0;
  Finance.AccountValues[FinanceAccountBalance] := WORLDOBJ.GetActorBalance(1);
  Finance.AccountValues[FinanceAccountLoan] := -WORLDOBJ.GetActorLoanBalance(1);
  Finance.AccountValues[FinanceAccountNet] := WORLDOBJ.GetActorBalance(1) - WORLDOBJ.GetActorLoanBalance(1);
  Finance.Bitmaps[0] := Graphics.TBitmap.Create;
  Finance.Bitmaps[1] := Graphics.TBitmap.Create;
  Finance.Bitmaps[2] := Graphics.TBitmap.Create;
  Finance.Bitmaps[3] := Graphics.TBitmap.Create;
  Finance.Bitmaps[4] := Graphics.TBitmap.Create;
  Finance.Bitmaps[5] := Graphics.TBitmap.Create;
  Finance.Bitmaps[7] := Graphics.TBitmap.Create;
  Finance.Bitmaps[8] := Graphics.TBitmap.Create;
  Finance.Bitmaps[9] := Graphics.TBitmap.Create;
  Finance.Bitmaps[10] := Graphics.TBitmap.Create;
  Finance.Bitmaps[6] := Graphics.TBitmap.Create;
  Finance.Bitmaps[0].LoadFromFile(MAP.BitmapDirectory + 'spieler.bmp');
  Finance.Bitmaps[1].LoadFromFile(MAP.BitmapDirectory + 'geldfin.bmp');
  Finance.Bitmaps[2].LoadFromFile(MAP.BitmapDirectory + 'geldbil.bmp');
  Finance.Bitmaps[3].LoadFromFile(MAP.BitmapDirectory + 'geldstat.bmp');
  Finance.Bitmaps[4].LoadFromFile(MAP.BitmapDirectory + 'geldmenu.BMP');
  Finance.Bitmaps[5].LoadFromFile(MAP.BitmapDirectory + 'geldueb.BMP');
  Finance.Bitmaps[7].LoadFromFile(MAP.BitmapDirectory + 'geldb1pr.BMP');
  Finance.Bitmaps[8].LoadFromFile(MAP.BitmapDirectory + 'geldb7pr.BMP');
  Finance.Bitmaps[9].LoadFromFile(MAP.BitmapDirectory + 'geldb3pr.BMP');
  Finance.Bitmaps[10].LoadFromFile(MAP.BitmapDirectory + 'geldb2pr.BMP');
  Finance.Bitmaps[6].LoadFromFile(MAP.BitmapDirectory + 'geldmepr.BMP');
  Finance.Bitmaps[13] := Graphics.TBitmap.Create;
  Finance.Bitmaps[14] := Graphics.TBitmap.Create;
  Finance.Bitmaps[13].LoadFromFile(MAP.BitmapDirectory + 'geldb5.BMP');
  Finance.Bitmaps[14].LoadFromFile(MAP.BitmapDirectory + 'geldb5pr.BMP');
  PNativeFinanceMenuButton(@Finance.MenuButton)^.Initialize(
    @Finance.Bitmaps[13], @Finance.Bitmaps[14],
    PCommonFinanceLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[21],
    9, 8, 5, 112, 32);
  Finance.Bitmaps[11] := Graphics.TBitmap.Create;
  Finance.Bitmaps[12] := Graphics.TBitmap.Create;
  Finance.Bitmaps[11].LoadFromFile(MAP.BitmapDirectory + 'geldch.BMP');
  Finance.Bitmaps[12].LoadFromFile(MAP.BitmapDirectory + 'geldchpr.BMP');
  PNativeFinanceValueToggle(@Finance.ValueToggle)^.Initialize(
    @Finance.Bitmaps[11], @Finance.Bitmaps[12],
    PFinanceWindowLabels(Finance.WindowLabels)^[31],
    0, 9, 242, 124, 130, 18);
  DATEN.PNativeTextLabel(@Finance.PrimaryCaption)^.Initialize(
    PCommonFinanceLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[22],
    0, 9, 10, 124, 200, 18);
  DATEN.PNativeTextLabel(@Finance.SecondaryCaption)^.Initialize(
    PCommonFinanceLabels(MAP.SharedTextPointers.CommonCaptionsPtr)^[23],
    0, 9, 20, 145, 190, 18);
  DATEN.PNativeTextLabel(@Finance.ValueCaption)^.Initialize(
    '',
    2, 9, 266, 145, 104, 18);
  TForm(@Window).Width := Finance.ItemBounds^[0].Right + 1;
  TForm(@Window).Top := 0;
  TForm(@Window).Left := Integer(MAP.DisplayWidth) - Integer(Finance.ItemBounds^[0].Right);
  Finance.Heading.Width := Finance.ItemBounds^[4].Right + 1;
  Finance.Heading.Height := Finance.ItemBounds^[4].Bottom + 1;
  Finance.Heading.Left := Finance.ItemBounds^[1].Left;
  Finance.Heading.Top := Finance.ItemBounds^[1].Top;
  Finance.Image.Width := Finance.ItemBounds^[17].Right + 1;
  Finance.Image.Height := Finance.ItemBounds^[17].Bottom + 1;
  Finance.Image.Left := Finance.ItemBounds^[2].Left;
  Finance.Image.Top := Finance.ItemBounds^[2].Top;
  Finance.Menu.Width := Finance.ItemBounds^[8].Right + 1;
  Finance.Menu.Height := Finance.ItemBounds^[8].Bottom + 1;
  Finance.Menu.Left := Finance.ItemBounds^[3].Left;
  Finance.Menu.Top := Finance.ItemBounds^[3].Top;
  DrawFinanceHeading(PFinanceInteractionView(@Window)^);
  RedrawFinanceWindow(PFinanceInteractionView(@Window)^);
  OPTIONEN.PControlDispatchView(@Finance.MenuButton)^.Enable(Finance.Menu);
  DrawFinanceMenuSelection(PFinanceItemTableView(@Window)^);
  TForm(@Window).Height := 0;
  TForm(@Window).Show;
end;

{ ADDRESS: MAIN 0x000e38d2 }
procedure ReleaseFinanceWindowResources(var Window: TFinanceWindowStateView);
type
  TFinanceWindowLabels = array[28..52] of String;
  TFinanceAllocatedItemBounds = array[0..117] of TFinanceItemBounds;
var ReservedStackWord: Word; { Native two-byte stack slot. }
begin
  TForm(@Window).Hide;
  FreeMem(Window.ShortLabel, SizeOf(String));
  FreeMem(Window.WindowLabels, SizeOf(TFinanceWindowLabels));
  FreeMem(Window.ItemBounds, SizeOf(TFinanceAllocatedItemBounds));
  FreeMem(Window.HistoryGraphs, SizeOf(TFinanceHistoryTable));
  Window.Bitmaps[0].Free;
  Window.Bitmaps[1].Free;
  Window.Bitmaps[2].Free;
  Window.Bitmaps[3].Free;
  Window.Bitmaps[6].Free;
  Window.Bitmaps[7].Free;
  Window.Bitmaps[8].Free;
  Window.Bitmaps[9].Free;
  Window.Bitmaps[10].Free;
end;

{ ADDRESS: MAIN 0x000e39bf }
procedure TGeldmenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      13, 27: CloseFinanceWindow(@PFinanceInteractionView(Self)^);
      32: TControl(MAP.MainScreenFormPtr).BringToFront;
      37: SetFinanceViewMode(FinanceModeTables.PreviousMode[ShortInt(PFinanceInteractionView(Self)^.ViewMode)],
        PFinanceInteractionView(Self)^);
      39: SetFinanceViewMode(FinanceModeTables.NextMode[ShortInt(PFinanceInteractionView(Self)^.ViewMode)],
        PFinanceInteractionView(Self)^);
      49: if PFinanceInteractionView(Self)^.ViewMode <> 0 then
        SetFinanceViewMode(0, PFinanceInteractionView(Self)^);
      50: if PFinanceInteractionView(Self)^.ViewMode <> 1 then
        SetFinanceViewMode(1, PFinanceInteractionView(Self)^);
      51: if PFinanceInteractionView(Self)^.ViewMode <> 2 then
        SetFinanceViewMode(2, PFinanceInteractionView(Self)^);
      52: if PFinanceInteractionView(Self)^.ViewMode <> 3 then
        SetFinanceViewMode(3, PFinanceInteractionView(Self)^);
      53: if PFinanceInteractionView(Self)^.ViewMode <> 4 then
        SetFinanceViewMode(4, PFinanceInteractionView(Self)^);
      54: if PFinanceInteractionView(Self)^.ViewMode <> 5 then
        SetFinanceViewMode(5, PFinanceInteractionView(Self)^);
    else
      SCHIRM.THauptschirm(@GFX.PByteValue(MAP.MainScreenFormPtr)^).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = 115 then
    begin
      Key := 255;
      CloseFinanceWindow(@PFinanceInteractionView(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x000e3b27 }
procedure WriteFinanceWindowState(var Stream: File; var Window: TFinanceWindowStateView);
begin
  {$I-}
  BlockWrite(Stream, Window.ViewMode, 1);
  BlockWrite(Stream, Window.AccountValues, SizeOf(TFinanceAccountValues));
  BlockWrite(Stream, Window.PressedButton, 1);
  BlockWrite(Stream, Window.DragOffset, 4);
  BlockWrite(Stream, Window.DragPosition, 4);
  BlockWrite(Stream, Window.SavedMainMenuItemIndex, 1);
  BlockWrite(Stream, Window.TitleDoubleClick, 1);
  BlockWrite(Stream, Window.HistoryGraphs^, SizeOf(TFinanceHistoryTable));
  {$I+}
end;

{ ADDRESS: MAIN 0x000e3bf8 }
procedure ReadFinanceWindowState(var Stream: File; var Window: TFinanceWindowStateView);
begin
  {$I-}
  BlockRead(Stream, Window.ViewMode, 1);
  BlockRead(Stream, Window.AccountValues, SizeOf(TFinanceAccountValues));
  BlockRead(Stream, Window.PressedButton, 1);
  BlockRead(Stream, Window.DragOffset, 4);
  BlockRead(Stream, Window.DragPosition, 4);
  BlockRead(Stream, Window.SavedMainMenuItemIndex, 1);
  BlockRead(Stream, Window.TitleDoubleClick, 1);
  BlockRead(Stream, Window.HistoryGraphs^, SizeOf(TFinanceHistoryTable));
  {$I+}
end;
end.
