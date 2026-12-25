unit Geldmenu;
{ Pascal reconstruction of German code segment 14 (15560 bytes).
  Role: form TGeldmenuform (component count 3).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

const
  FinanceDragExtraBytes = 2 * (SizeOf(WinTypes.TPoint) - 4);
  FinanceControlExtraBytes = FinanceDragExtraBytes + 4 * ControlExtraBytes;
  FinanceFirstLabelIndex = 28;
  FinanceLastLabelIndex = 52;
  FinanceMode0Bitmap = 1;
  FinanceMode1Bitmap = 2;
  FinanceOtherModeBitmap = 3;
  FinanceMenuBitmap = 4;
  FinanceHeadingBitmap = 5;
  FinancePressedMenuBitmap = 6;
  FinanceGraphColorsBitmap = 0;
  FinancePressedLoanBitmap = 7;
  FinancePressedCloseBitmap = 9;
  FinanceValueToggleBitmap = 11;
  FinancePressedValueToggleBitmap = 12;
  FinanceMenuButtonBitmap = 13;
  FinancePressedMenuButtonBitmap = 14;
type
  TFinanceMenuButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TFinanceValueToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TFinanceItemBounds = packed record
    case Boolean of
      False: (Left, Top, Right, Bottom: Word);
      True: (Coordinates: array[0..3] of Word);
  end;
  { Byte-indexed access view; only FinanceItemBoundsCount entries are allocated. }
  PFinanceByteIndexedItemBounds = ^TFinanceByteIndexedItemBounds;
  TFinanceByteIndexedItemBounds = array[0..255] of TFinanceItemBounds;
  TFinanceWindowLabels = array[FinanceFirstLabelIndex..FinanceLastLabelIndex] of string;
  PFinanceWindowLabels = ^TFinanceWindowLabels;
  TFinanceCloseLabelView = packed record
    CloseLabel: string;
  end;
  PFinanceCloseLabelView = ^TFinanceCloseLabelView;
  TFinanceItemTableView = packed record
    FormImagesAndViewMode: array[1..VclFormBytes + 13] of Byte;
    ItemLabels: PFinanceWindowLabels;
    CloseLabelBank: PFinanceCloseLabelView;
    AccountValuesThroughMenuControl: array[0..1280 + FinanceControlExtraBytes] of Byte;
    ItemBounds: PFinanceByteIndexedItemBounds;
  end;
  PFinanceItemTableView = ^TFinanceItemTableView;
  TFinanceInteractionView = packed record
    FormFieldsAndUeberschriftImage: array[1..VclFormBytes + 4] of Byte;
    Image: TImage;
    MenuImage: array[0..3] of Byte;
    ViewMode: Byte;
    LabelsAndAccountValues: array[0..123] of Byte;
    PressedButton: Byte;
    DragStateThroughTitleDoubleClick: array[0..1168 + FinanceControlExtraBytes] of Byte;
    ValueToggleStorage: Byte;
  end;
  PFinanceInteractionView = ^TFinanceInteractionView;
  TFinanceBackgroundBitmapView = object
    FormFieldsAndImages: array[1..VclFormBytes + 12] of Byte;
    ViewMode: Byte;
    LabelsThroughFirstBitmap: array[1..138 + FinanceDragExtraBytes] of Byte;
    Mode0Bitmap, Mode1Bitmap, OtherModeBitmap, MenuBitmap, HeadingBitmap: Graphics.TBitmap;
    function SelectBitmap(ItemIndex: ShortInt): Graphics.TBitmap;
  end;
  TFinanceAdvertisingCaptions = array[0..7] of string[20];
  PFinanceAdvertisingCaptions = ^TFinanceAdvertisingCaptions;
  TFinanceRenovationCaptions = array[0..5] of string[20];
  PFinanceRenovationCaptions = ^TFinanceRenovationCaptions;
  TFinanceCaptionBanks = packed record
    LeadingWindowUiState: array[0..85] of Byte;
    AdvertisingCaptions: PFinanceAdvertisingCaptions;
    RenovationCaptions: PFinanceRenovationCaptions;
    Tail: Word;
  end;

const
  FinanceTakeLoanLabelIndex = 32;
  FinanceRepayLoanLabelIndex = 33;
  { Period slots: previous $52..$5E rolls from current $5F..$6B; $6C..$6E are live balance/loan/net. }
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
  FinanceAccountInvestments = $67;
  FinanceAccountLedger8 = $68;
  FinanceAccountLedger10 = $69;
  FinanceAccountPeriodLast = $6A;
  FinanceAccountPeriodTotal = $6B;
  FinanceAccountBalance = $6C;
  FinanceAccountLoan = $6D;
  FinanceAccountNet = $6E;

type
  TFinanceAccountValues = array[FinanceAccountArrayLow..FinanceAccountNet] of LongInt;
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
  FinanceModeTablesSizeCheck = 1 div Ord(SizeOf(TFinanceModeTables) = 74);

type
  TFinanceWindowStateView = packed record
    FormFields: array[1..VclFormBytes] of Byte;
    Heading, Image, Menu: TImage;
    ViewMode: Byte;
    WindowLabels: PFinanceWindowLabels;
    CloseLabelBank: PFinanceCloseLabelView;
    AccountValues: TFinanceAccountValues;
    PressedButton: Byte;
    DragOffset, DragPosition: WinTypes.TPoint;
    SavedMainMenuItemIndex: Byte;
    Bitmaps: array[0..14] of Graphics.TBitmap;
    HistoryGraphs: PFinanceHistoryTable;
    MenuButton: TFinanceMenuButton;
    PrimaryCaption, SecondaryCaption, ValueCaption: DATEN.TLabelCallbacks;
    ItemBounds: PFinanceByteIndexedItemBounds;
    TitleDoubleClick: Byte;
    ValueToggle: TFinanceValueToggle;
  end;
  PFinanceWindowStateView = ^TFinanceWindowStateView;
const
{$IFDEF HD_WIN32}
  FinanceWindowStateSizeCheck = 1 div Ord(SizeOf(TFinanceWindowStateView) = 2397);
{$ELSE}
  FinanceWindowStateSizeCheck = 1 div Ord(SizeOf(TFinanceWindowStateView) = 1967);
{$ENDIF}

function HitTestFinanceItem(X, Y: Word; ItemIndex: ShortInt; var Window: TFinanceItemTableView): Byte;
function SelectFinanceItemImage(ItemIndex: ShortInt; Window: PFinanceWindowStateView): Pointer;
function GetFinanceItemImageDC(ItemIndex: Byte; var Window: TFinanceItemTableView): HDC;
function GetFinanceItemBackgroundDC(ItemIndex: Byte; var Window): HDC;
procedure RestoreFinanceItemBackground(ItemIndex: ShortInt; Window: PFinanceItemTableView);
procedure DrawFinanceText(ItemIndex, Style: ShortInt; Text: string; var Window: TFinanceItemTableView);
procedure RestoreFinanceReleasedItem(ItemIndex: Byte; var Window: TFinanceItemTableView);
procedure DrawFinancePressedItem(ItemIndex: ShortInt; var Window: TFinanceItemTableView);
function SumRecentFinanceHistory(SeriesIndex: Byte; var Window: TFinanceWindowStateView): LongInt;
function GetFinanceAccountValue(AccountIndex: ShortInt; Window: PFinanceWindowStateView): LongInt;
procedure AddFinanceAccountValue(AccountIndex: ShortInt; Amount: LongInt; Window: PFinanceWindowStateView
  {$IFDEF MULTIPLAYER}; Actor: Byte = 0{$ENDIF});
{$IFDEF MULTIPLAYER}
procedure SelectLanFinanceCompany;
procedure CopyLanFinanceAccounts(var First, Second: TFinanceAccountValues);
procedure ApplyLanFinanceAccounts(const First, Second: TFinanceAccountValues);
procedure ApplyLanFinanceAction(Button: Byte);
function LanPreviousFinanceTotal(Company: Byte): LongInt;
procedure ReadLanFinanceAccounts(var StateFile: file);
procedure WriteLanFinanceAccounts(var StateFile: file);
{$ENDIF}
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
procedure WriteFinanceWindowState(var Stream: file; var Window: TFinanceWindowStateView);
procedure ReadFinanceWindowState(var Stream: file; var Window: TFinanceWindowStateView);

type
  TGeldmenuform = class(TForm)
    UeberschriftImage: TImage;
    BildImage: TImage;
    MenuImage: TImage;
  private
    FinanceViewMode: Byte;
    FinanceWindowLabels: PFinanceWindowLabels;
    FinanceCloseLabelBank: PFinanceCloseLabelView;
    FinanceAccountValues: TFinanceAccountValues;
    FinancePressedButton: Byte;
    FinanceDragOffset, FinanceDragPosition: WinTypes.TPoint;
    FinanceSavedMainMenuItemIndex: Byte;
    FinanceBitmaps: array[0..14] of Graphics.TBitmap;
    FinanceHistoryGraphs: PFinanceHistoryTable;
    FinanceMenuButton: TFinanceMenuButton;
    FinancePrimaryCaption, FinanceSecondaryCaption, FinanceValueCaption: DATEN.TLabelCallbacks;
    FinanceItemBounds: PFinanceByteIndexedItemBounds;
    FinanceTitleDoubleClick: Byte;
    FinanceValueToggle: TFinanceValueToggle;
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
uses {$IFDEF MULTIPLAYER}LANCMD, LANPLAY, {$ENDIF}{$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, SESSION, ABRECHNE, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, LADEN, WAVEFX, OPTIONEN,
  SCHLUSS, WORLDOBJ, UBERMENU, SOUND, MAP;
{$ELSE}
uses {$IFDEF MULTIPLAYER}LANCMD, LANPLAY, {$ENDIF}
  WinProcs, ABRECHNE, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, LADEN, OPTIONEN, SCHLUSS, WORLDOBJ,
  UBERMENU, SOUND, MAP;
{$ENDIF}

const
  FinanceItemBoundsCount = 118;
type
  TFinanceAllocatedItemBounds = array[0..FinanceItemBoundsCount - 1] of TFinanceItemBounds;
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
const
  FinanceValueCaptionSizeCheck = 1 div Ord(SizeOf(DATEN.TLabelCallbacks) = 271 + ControlExtraBytes);
begin
  DATEN.EndingFinanceColorState[2] := Selected;
  PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^.ValueCaption.Text :=
    GFX.FormatScaledInteger(ABRECHNE.ComputeSelectedPropertyValueCharge) + '_' +
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];
  PFinanceCaptionControlView(@PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^.ValueCaption)^.RestoreBackground(
    PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^.Image,
    PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^.Bitmaps[FinanceMode0Bitmap]);
  PFinanceCaptionControlView(@PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^.ValueCaption)^.Draw(
    PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^.Image);
end;

{ ADDRESS: MAIN 0x000e0294 }
function HitTestFinanceItem(X, Y: Word; ItemIndex: ShortInt; var Window: TFinanceItemTableView): Byte;
begin
  HitTestFinanceItem := Byte(GFX.PointWithinBounds(X, Y, Window.ItemBounds^[ItemIndex].Left, Window.ItemBounds^[ItemIndex].Top,
      Window.ItemBounds^[ItemIndex].Right, Window.ItemBounds^[ItemIndex].Bottom));
end;

{ ADDRESS: MAIN 0x000e0300 }
procedure TGeldmenuform.BildimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    if {$IFDEF MULTIPLAYER}(not LanMatch) and{$ENDIF}
      (UIBASE.ToggleSelectionAtPoint(Word(X), Word(Y), BildImage, FinanceValueToggle) <> 0) then
      BildImage.Refresh
    else
      { kept: a one-label case; an if test changes the generated code. }
      case FinanceViewMode of
        0:
          if HitTestFinanceItem(Word(X), Word(Y), 23, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 23;
            DrawFinancePressedItem(23, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 24, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 24;
            DrawFinancePressedItem(24, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 18, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 18;
            DrawFinancePressedItem(18, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 19, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 19;
            DrawFinancePressedItem(19, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 20, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 20;
            DrawFinancePressedItem(20, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 21, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 21;
            DrawFinancePressedItem(21, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end;
      end;
end;

type
  TRenovationCycles = packed record
    LeadingTableBytes: array[0..147] of Byte;
    Previous, Next: array[0..5] of Byte;
    TrailingTableBytes: array[0..351] of Byte;
  end;
const
  RenovationCyclesSizeCheck = 1 div Ord(SizeOf(TRenovationCycles) = 512);
var
  CaptionBanks: TFinanceCaptionBanks absolute MAP.WindowUiStateStorage;

{$IFDEF MULTIPLAYER}
procedure ApplyLanFinanceAction(Button: Byte);
var
  Cycles: TRenovationCycles absolute SCHLUSS.Data3200;
begin
  case Button of
    18: DATEN.RenovationPeriods[ActiveCompany - 1] := Cycles.Next[DATEN.RenovationPeriods[ActiveCompany - 1]];
    19: DATEN.RenovationPeriods[ActiveCompany - 1] := Cycles.Previous[DATEN.RenovationPeriods[ActiveCompany - 1]];
    20: with MAP.ActorStatusPtr^ do
          if AdvertisingLevels[ActiveCompany] > 0 then Dec(AdvertisingLevels[ActiveCompany]);
    21: with MAP.ActorStatusPtr^ do
          if AdvertisingLevels[ActiveCompany] < 7 then Inc(AdvertisingLevels[ActiveCompany]);
    23: WORLDOBJ.TryTakeActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
    24: WORLDOBJ.TryRepayActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
  end;
  RefreshFinanceTotalsIfVisible(PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000e04d3 }
procedure TGeldmenuform.BildimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
const
  FinanceTermsSizeCheck = 1 div Ord(SizeOf(MAP.TFinanceTerms) = 24);
var
  RenovationCycles: TRenovationCycles absolute SCHLUSS.Data3200;
{$IFDEF MULTIPLAYER}
  ReleasedButton: Byte;
{$ENDIF}
begin
{$IFDEF MULTIPLAYER}
  if LanMatch and (Button = mbLeft) and (FinanceViewMode = 0) and
    (FinancePressedButton in [18..21, 23, 24]) then
  begin
    ReleasedButton := FinancePressedButton;
    RestoreFinanceReleasedItem(ReleasedButton, PFinanceItemTableView(Self)^);
    FinancePressedButton := 0;
    if HitTestFinanceItem(Word(X), Word(Y), ReleasedButton, PFinanceItemTableView(Self)^) <> 0 then
    begin
      if LANPLAY.IsGuest then LANCMD.QueueFinanceAction(ReleasedButton)
      else ApplyLanFinanceAction(ReleasedButton);
    end;
    BildImage.Refresh;
    PlaySoundEffect(SoundButtonLow);
    Exit;
  end;
{$ENDIF}
  if Button = mbLeft then
  begin
    { kept: a one-label case; an if test changes the generated code. }
    case FinanceViewMode of
      0:
        if FinancePressedButton = 23 then
        begin
          RestoreFinanceReleasedItem(23, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 23, PFinanceItemTableView(Self)^) <> 0 then
          begin
            WORLDOBJ.TryTakeActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
            RefreshFinanceAccountSummary(PFinanceWindowStateView(Self)^);
            DrawFinanceAccountValues(PFinanceInteractionView(Self)^);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = 24 then
        begin
          RestoreFinanceReleasedItem(24, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 24, PFinanceItemTableView(Self)^) <> 0 then
          begin
            WORLDOBJ.TryRepayActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
            RefreshFinanceAccountSummary(PFinanceWindowStateView(Self)^);
            DrawFinanceAccountValues(PFinanceInteractionView(Self)^);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = 18 then
        begin
          RestoreFinanceReleasedItem(18, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 18, PFinanceItemTableView(Self)^) <> 0 then
          begin
            DATEN.RenovationPeriods[ActiveCompany - 1] := RenovationCycles.Next[DATEN.RenovationPeriods[ActiveCompany - 1]];
            DrawFinanceText(27, 5, CaptionBanks.RenovationCaptions^[DATEN.RenovationPeriods[ActiveCompany - 1]],
              PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = 19 then
        begin
          RestoreFinanceReleasedItem(19, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 19, PFinanceItemTableView(Self)^) <> 0 then
          begin
            DATEN.RenovationPeriods[ActiveCompany - 1] :=
              RenovationCycles.Previous[DATEN.RenovationPeriods[ActiveCompany - 1]];
            DrawFinanceText(27, 5, CaptionBanks.RenovationCaptions^[DATEN.RenovationPeriods[ActiveCompany - 1]],
              PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = 20 then
        begin
          RestoreFinanceReleasedItem(20, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 20, PFinanceItemTableView(Self)^) <> 0 then
          begin
            MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany] :=
              Byte(GFX.MaxInt32(0, Integer(MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]) - 1));
            DrawFinanceText(25, 5, CaptionBanks.AdvertisingCaptions^[MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]],
              PFinanceItemTableView(Self)^);
            DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(ActiveCompany)) + ' ' +
                DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = 21 then
        begin
          RestoreFinanceReleasedItem(21, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 21, PFinanceItemTableView(Self)^) <> 0 then
          begin
            MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany] :=
              Byte(GFX.MinInt32(7, Integer(MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]) + 1));
            DrawFinanceText(25, 5, CaptionBanks.AdvertisingCaptions^[MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]],
              PFinanceItemTableView(Self)^);
            DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(ActiveCompany)) + ' ' +
                DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end;
    end;
    FinancePressedButton := 0;
  end;
end;

const
  HistorySampleCapacity = 120;
  HistorySizeCheck = 1 div Ord(SizeOf(TFinanceHistory) = 3850);
  HistoriesSizeCheck = 1 div Ord(SizeOf(TFinanceHistoryTable) = 15400);

{ ADDRESS: MAIN 0x000e0820 }
procedure TGeldmenuform.UeberschriftImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (HitTestFinanceItem(Word(X), Word(Y), 5, PFinanceItemTableView(Self)^) <> 0) then
  begin
    FinancePressedButton := 5;
    DrawFinancePressedItem(5, PFinanceItemTableView(Self)^);
    UeberschriftImage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if HitTestFinanceItem(Word(X), Word(Y), 6, PFinanceItemTableView(Self)^) <> 0 then
  begin
    FinancePressedButton := 6;
    WinProcs.GetCursorPos(FinanceDragOffset);
    FinanceDragOffset.X := FinanceDragOffset.X - TControl(MAP.FinanceMenuFormPtr).Left;
    FinanceDragOffset.Y := FinanceDragOffset.Y - TControl(MAP.FinanceMenuFormPtr).Top;
    TControl(MAP.FinanceMenuFormPtr).Height := 16{$IFDEF HD} * UIScale{$ENDIF};
    FinanceTitleDoubleClick := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x000e08e0 }
procedure TGeldmenuform.UeberschriftImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (FinancePressedButton = 6) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(FinanceDragPosition);
    Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width, GFX.MaxInt32(0, FinanceDragPosition.X - FinanceDragOffset.X));
    Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height, GFX.MaxInt32(0, FinanceDragPosition.Y - FinanceDragOffset.Y));
  end;
end;

{ ADDRESS: MAIN 0x000e096d }
procedure TGeldmenuform.UeberschriftImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (FinancePressedButton = 5) then
  begin
    RestoreFinanceReleasedItem(5, PFinanceItemTableView(Self)^);
    UeberschriftImage.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if HitTestFinanceItem(Word(X), Word(Y), 5, PFinanceItemTableView(Self)^) <> 0 then
      CloseFinanceWindow(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^);
  end;
  if (FinancePressedButton = 6) and (FinanceTitleDoubleClick = 0) then
{$IFDEF HD}
    TControl(MAP.FinanceMenuFormPtr).Height := (FinanceItemBounds^[0].Bottom + 1) * UIScale;
{$ELSE}
    TControl(MAP.FinanceMenuFormPtr).Height := FinanceItemBounds^[0].Bottom + 1;
{$ENDIF}
  FinancePressedButton := 0;
end;

{ ADDRESS: MAIN 0x000e09f7 }
procedure TGeldmenuform.MenuImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ItemIndex: ShortInt;
begin
  if Button = mbLeft then
    if OPTIONEN.PControlDispatchView(@FinanceMenuButton)^.HandleMouseDown(X, Y, MenuImage) then
      MenuImage.Refresh
    else if HitTestFinanceItem(Word(X), Word(Y), 15, PFinanceItemTableView(Self)^) <> 0 then
    begin
      FinancePressedButton := 15;
      DrawFinancePressedItem(15, PFinanceItemTableView(Self)^);
      MenuImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else
      for ItemIndex := 9 to 14 do
        if HitTestFinanceItem(Word(X), Word(Y), ItemIndex, PFinanceItemTableView(Self)^) <> 0 then
          if FinanceModeTables.ModeByItem[ItemIndex] <> FinanceViewMode then
          begin
            SetFinanceViewMode(FinanceModeTables.ModeByItem[ItemIndex], PFinanceInteractionView(Self)^);
            PlaySoundEffect(SoundButtonMid);
          end;
end;

{ ADDRESS: MAIN 0x000e0ad5 }
procedure TGeldmenuform.MenuImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameWord: Integer;
begin
end;

{ ADDRESS: MAIN 0x000e0add }
procedure TGeldmenuform.MenuImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if OPTIONEN.PControlDispatchView(@FinanceMenuButton)^.HandleMouseUp(X, Y, MenuImage) then
      MenuImage.Refresh
    else if FinancePressedButton = 15 then
    begin
      RestoreFinanceReleasedItem(15, PFinanceItemTableView(Self)^);
      MenuImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestFinanceItem(Word(X), Word(Y), 15, PFinanceItemTableView(Self)^) <> 0 then
        CloseFinanceWindow(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^);
    end;
    FinancePressedButton := 0;
  end;
end;

{ ADDRESS: MAIN 0x000e0b76 }
function SelectFinanceItemImage(ItemIndex: ShortInt; Window: PFinanceWindowStateView): Pointer;
begin
  if (ItemIndex >= 17) and (ItemIndex <= FinanceItemBoundsCount - 1) then
    SelectFinanceItemImage := Pointer(Window^.Image)
  else if (ItemIndex >= 8) and (ItemIndex <= 16) then
    SelectFinanceItemImage := Pointer(Window^.Menu)
  else if (ItemIndex >= 4) and (ItemIndex <= 7) then
    SelectFinanceItemImage := Pointer(Window^.Heading);
end;

{ ADDRESS: MAIN 0x000e0be5 }
function TFinanceBackgroundBitmapView.SelectBitmap(ItemIndex: ShortInt): Graphics.TBitmap;
begin
  if (ItemIndex >= 17) and (ItemIndex <= FinanceItemBoundsCount - 1) then
  begin
    case ViewMode of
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
function GetFinanceItemImageDC(ItemIndex: Byte; var Window: TFinanceItemTableView): HDC;
begin
{$IFDEF HD}
  GetFinanceItemImageDC := LogicalCanvas(TImage(SelectFinanceItemImage(ItemIndex, @Window))).Handle;
{$ELSE}
  GetFinanceItemImageDC := TImage(SelectFinanceItemImage(ItemIndex, @Window)).Canvas.Handle;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000e0cbd }
function GetFinanceItemBackgroundDC(ItemIndex: Byte; var Window): HDC;
begin
  GetFinanceItemBackgroundDC := TFinanceBackgroundBitmapView(Window).SelectBitmap(ItemIndex).Canvas.Handle;
end;

{ ADDRESS: MAIN 0x000e0cef }
procedure RestoreFinanceItemBackground(ItemIndex: ShortInt; Window: PFinanceItemTableView);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := GetFinanceItemBackgroundDC(ItemIndex, Window^);
  DestinationDC := GetFinanceItemImageDC(ItemIndex, Window^);
  WinProcs.BitBlt(DestinationDC, Window^.ItemBounds^[ItemIndex].Left, Window^.ItemBounds^[ItemIndex].Top,
    Window^.ItemBounds^[ItemIndex].Right - Window^.ItemBounds^[ItemIndex].Left + 1,
    Window^.ItemBounds^[ItemIndex].Bottom - Window^.ItemBounds^[ItemIndex].Top + 1, SourceDC,
    Window^.ItemBounds^[ItemIndex].Left, Window^.ItemBounds^[ItemIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000e0dea }
procedure DrawFinanceText(ItemIndex, Style: ShortInt; Text: string; var Window: TFinanceItemTableView);
var
  Image: Pointer;
begin
  case Style of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    4, 7, 5, 6: RestoreFinanceItemBackground(ItemIndex, @Window);
  end;
  Image := SelectFinanceItemImage(ItemIndex, @Window);
  case Style of
    2, 6:
      GFX.DrawBitmapText(Image, 9, Window.ItemBounds^[ItemIndex].Left, Window.ItemBounds^[ItemIndex].Top,
        Window.ItemBounds^[ItemIndex].Right - Window.ItemBounds^[ItemIndex].Left + 1, 0, TextAlignLeft, Text);
    1, 5, 9:
      GFX.DrawBitmapText(Image, 9, Window.ItemBounds^[ItemIndex].Left, Window.ItemBounds^[ItemIndex].Top,
        Window.ItemBounds^[ItemIndex].Right - Window.ItemBounds^[ItemIndex].Left + 1, 0, TextAlignCenter, Text);
    3:
      GFX.DrawBitmapText(Image, 1, Window.ItemBounds^[ItemIndex].Left, Window.ItemBounds^[ItemIndex].Top,
        Window.ItemBounds^[ItemIndex].Right - Window.ItemBounds^[ItemIndex].Left + 1, 0, TextAlignCenter, Text);
    0, 4:
      GFX.DrawBitmapText(Image, 9, Window.ItemBounds^[ItemIndex].Left, Window.ItemBounds^[ItemIndex].Top,
        Window.ItemBounds^[ItemIndex].Right - Window.ItemBounds^[ItemIndex].Left + 1, 0, TextAlignRight, Text);
    7:
      GFX.DrawBitmapText(Image, 11, Window.ItemBounds^[ItemIndex].Left, Window.ItemBounds^[ItemIndex].Top,
        Window.ItemBounds^[ItemIndex].Right - Window.ItemBounds^[ItemIndex].Left + 1, 0, TextAlignRight, Text);
    8:
      GFX.DrawBitmapText(Image, 9, Window.ItemBounds^[ItemIndex].Left + 1, Window.ItemBounds^[ItemIndex].Top + 1,
        Window.ItemBounds^[ItemIndex].Right - Window.ItemBounds^[ItemIndex].Left + 1, 0, TextAlignCenter, Text);
  end;
end;

{ ADDRESS: MAIN 0x000e1100 }
procedure RestoreFinanceReleasedItem(ItemIndex: Byte; var Window: TFinanceItemTableView);
begin
  RestoreFinanceItemBackground(ItemIndex, @Window);
  case ItemIndex of
    23: DrawFinanceText(FinanceTakeLoanLabelIndex, 9, Window.ItemLabels^[FinanceTakeLoanLabelIndex], Window);
    24: DrawFinanceText(FinanceRepayLoanLabelIndex, 9, Window.ItemLabels^[FinanceRepayLoanLabelIndex], Window);
    15: DrawFinanceText(16, 9, Window.CloseLabelBank^.CloseLabel, Window);
  end;
end;

{ ADDRESS: MAIN 0x000e1178 }
procedure DrawFinancePressedItem(ItemIndex: ShortInt; var Window: TFinanceItemTableView);
var
  SourceDC, DestinationDC: HDC;
begin
  DestinationDC := GetFinanceItemImageDC(Byte(ItemIndex), Window);
  case ItemIndex of
    5: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
    23, 24: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[FinancePressedLoanBitmap].Canvas.Handle;
    { kept: these label orders are the native compare order; sorting the labels changes the generated code. }
    20, 18: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[8].Canvas.Handle;
    21, 19: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[10].Canvas.Handle;
    15: SourceDC := PFinanceWindowStateView(@Window)^.Bitmaps[FinancePressedCloseBitmap].Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, Window.ItemBounds^[ItemIndex].Left, Window.ItemBounds^[ItemIndex].Top,
    Window.ItemBounds^[ItemIndex].Right - Window.ItemBounds^[ItemIndex].Left + 1,
    Window.ItemBounds^[ItemIndex].Bottom - Window.ItemBounds^[ItemIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case ItemIndex of
    23: DrawFinanceText(FinanceTakeLoanLabelIndex, 8, Window.ItemLabels^[FinanceTakeLoanLabelIndex], Window);
    24: DrawFinanceText(FinanceRepayLoanLabelIndex, 8, Window.ItemLabels^[FinanceRepayLoanLabelIndex], Window);
    15: DrawFinanceText(16, 8, Window.CloseLabelBank^.CloseLabel, Window);
  end;
end;

{ ADDRESS: MAIN 0x000e1345 }
function SumRecentFinanceHistory(SeriesIndex: Byte; var Window: TFinanceWindowStateView): LongInt;
const
  RecentSampleLimit = 12;
var
  SampleIndex: Byte;
  UnusedFrameByte: Byte;
  Total: LongInt;
begin
  with Window.HistoryGraphs^[4] do
  begin
    Total := 0;
    for SampleIndex := 1 to Byte(GFX.MinInt32(LongInt(Count), RecentSampleLimit)) do
      Total := Total + Rows[(Count + First - SampleIndex) mod HistorySampleCapacity, SeriesIndex];
  end;
  SumRecentFinanceHistory := Total;
end;

{ ADDRESS: MAIN 0x000e13f1 }
function GetFinanceAccountValue(AccountIndex: ShortInt; Window: PFinanceWindowStateView): LongInt;
begin
  GetFinanceAccountValue := Window^.AccountValues[AccountIndex];
end;

{$IFDEF MULTIPLAYER}
var
  LanFinanceAccounts: array[1..LocalCompanyCount] of TFinanceAccountValues;

function LanPreviousFinanceTotal(Company: Byte): LongInt;
begin
  Result := LanFinanceAccounts[Company][FinanceAccountPreviousTotal];
end;

procedure ReadLanFinanceAccounts(var StateFile: file);
begin
  BlockRead(StateFile, LanFinanceAccounts, SizeOf(LanFinanceAccounts));
end;

procedure WriteLanFinanceAccounts(var StateFile: file);
begin
  BlockWrite(StateFile, LanFinanceAccounts, SizeOf(LanFinanceAccounts));
end;

procedure SelectLanFinanceCompany;
begin
  with PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^ do
    AccountValues := LanFinanceAccounts[ActiveCompany];
  RefreshFinanceTotalsIfVisible(PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
end;

procedure CopyLanFinanceAccounts(var First, Second: TFinanceAccountValues);
begin
  First := LanFinanceAccounts[1];
  Second := LanFinanceAccounts[2];
end;

procedure ApplyLanFinanceAccounts(const First, Second: TFinanceAccountValues);
begin
  LanFinanceAccounts[1] := First;
  LanFinanceAccounts[2] := Second;
  SelectLanFinanceCompany;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000e1419 }
procedure AddFinanceAccountValue(AccountIndex: ShortInt; Amount: LongInt; Window: PFinanceWindowStateView
  {$IFDEF MULTIPLAYER}; Actor: Byte{$ENDIF});
begin
{$IFDEF MULTIPLAYER}
  if LanMatch then
  begin
    if Actor = 0 then Actor := ActiveCompany;
    Inc(LanFinanceAccounts[Actor][AccountIndex], Amount);
    if (Actor = ActiveCompany) and not GFX.ActsForGuest then
      Window^.AccountValues[AccountIndex] := LanFinanceAccounts[Actor][AccountIndex];
    Exit;
  end;
{$ENDIF}
  Window^.AccountValues[AccountIndex] := Window^.AccountValues[AccountIndex] + Amount;
end;

{ ADDRESS: MAIN 0x000e1452 }
procedure RefreshFinanceAccountTotals(var Window: TFinanceWindowStateView);
var
  AccountIndex: ShortInt;
begin
  Window.AccountValues[FinanceAccountPeriodTotal] := 0;
  for AccountIndex := FinanceAccountPeriodFirst to FinanceAccountPeriodLast do
    Window.AccountValues[FinanceAccountPeriodTotal] :=
      Window.AccountValues[AccountIndex] + Window.AccountValues[FinanceAccountPeriodTotal];
  RefreshFinanceAccountSummary(Window);
  RedrawFinanceWindow(PFinanceInteractionView(@Window)^);
end;

{ ADDRESS: MAIN 0x000e14b4 }
procedure DrawFinanceGraphPoint(ColorIndex: Byte; X, Y: Word; var Window: TFinanceWindowStateView);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Window.Image).Handle;
{$ELSE}
  DestinationDC := Window.Image.Canvas.Handle;
{$ENDIF}
  SourceDC := Window.Bitmaps[FinanceGraphColorsBitmap].Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, X, Y, 2, 2, SourceDC, (ColorIndex - 1) * 2, 0, SRCCOPY);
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
    DrawFinanceGraphPoint(ColorIndex, X1, Y1, Window);
    for Coordinate := Y1 + 1 to Y2 do
    begin
      Interpolated := Interpolated + Step;
      DrawFinanceGraphPoint(ColorIndex, Round(Interpolated), Coordinate, Window);
    end;
  end
  else
  begin
    Delta := Y2 - Y1;
    Step := Delta / (X2 - X1);
    Interpolated := Y1;
    DrawFinanceGraphPoint(ColorIndex, X1, Y1, Window);
    for Coordinate := X1 + 1 to X2 do
    begin
      Interpolated := Interpolated + Step;
      DrawFinanceGraphPoint(ColorIndex, Coordinate, Round(Interpolated), Window);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000e16b7 }
procedure DrawFinanceHistoryGraphs(var Window: TFinanceInteractionView);
type
  TFinanceGraphColors = array[-3..8] of Byte;
var
  Scale, Origin, Span, Bottom, Top: Double;
  Width, Series, Sample: LongInt;
  Colors: TFinanceGraphColors absolute DATEN.EndingFinanceColorState;
begin
  case Window.ViewMode of
    2..5:
      with PFinanceWindowStateView(@Window)^.HistoryGraphs^[ShortInt(Window.ViewMode)] do
      begin
        Span := MaxValue div 2 - MinValue div 2;
        if Span <> 0 then
        begin
          Bottom := Integer(PFinanceItemTableView(@Window)^.ItemBounds^[111].Bottom) - 1;
          Top := Integer(PFinanceItemTableView(@Window)^.ItemBounds^[111].Top);
          Scale := (Top - Bottom) / Span / 2;
          Origin := (MaxValue * Bottom - MinValue * Top) / Span / 2;
          Width := Integer(PFinanceItemTableView(@Window)^.ItemBounds^[111].Right) - 1 -
            Integer(PFinanceItemTableView(@Window)^.ItemBounds^[111].Left);
          for Series := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] downto 1 do
            for Sample := 1 to Count - 1 do
              DrawFinanceGraphLine(Colors[Series],
                Integer(PFinanceItemTableView(@Window)^.ItemBounds^[111].Left) + (Sample - 1) * Width div (Count - 1),
                Round(Rows[(First + Sample - 1) mod HistorySampleCapacity, Series] * Scale + Origin),
                Integer(PFinanceItemTableView(@Window)^.ItemBounds^[111].Left) + Sample * Width div (Count - 1),
                Round(Rows[(First + Sample) mod HistorySampleCapacity, Series] * Scale + Origin),
                PFinanceWindowStateView(@Window)^);
        end;
        DrawFinanceText(116, 2, GFX.GetEarlierCalendarMonthName(120, GFX.PCalendarTextView(MAP.GameCalendar)^) + ' ' +
            GFX.FormatEarlierCalendarYear(10, GFX.PCalendarFieldsView(MAP.GameCalendar)^), PFinanceItemTableView(@Window)^);
        DrawFinanceText(117, 0, GFX.GetCalendarMonthName(GFX.PCalendarTextView(MAP.GameCalendar)^) + ' ' +
            GFX.FormatCalendarYear(GFX.PCalendarFieldsView(MAP.GameCalendar)^), PFinanceItemTableView(@Window)^);
        case Window.ViewMode of
          2, 3:
            begin
              DrawFinanceText(113, 2, GFX.FormatScaledInteger(MaxValue) + '_' +
                  DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
              DrawFinanceText(114, 2, GFX.FormatScaledInteger((MaxValue + MinValue) div 2) + '_' +
                  DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
              DrawFinanceText(115, 2, GFX.FormatScaledInteger(MinValue) + '_' +
                  DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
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
var
  Finance: TFinanceWindowStateView absolute Window;
begin
  case Finance.ViewMode of
    0: ;
    1:
      begin
        if Finance.ValueToggle.Enabled <> 0 then
          OPTIONEN.PControlDispatchView(@Finance.ValueToggle)^.Disable(Finance.Image, @Finance.Bitmaps[FinanceMode1Bitmap]);
        if Finance.PrimaryCaption.Enabled <> 0 then
          OPTIONEN.PControlDispatchView(@Finance.PrimaryCaption)^.Disable(Finance.Image, @Finance.Bitmaps[FinanceMode1Bitmap]);
        if Finance.SecondaryCaption.Enabled <> 0 then
          OPTIONEN.PControlDispatchView(@Finance.SecondaryCaption)^.Disable(Finance.Image,
            @Finance.Bitmaps[FinanceMode1Bitmap]);
        if Finance.ValueCaption.Enabled <> 0 then
          OPTIONEN.PControlDispatchView(@Finance.ValueCaption)^.Disable(Finance.Image, @Finance.Bitmaps[FinanceMode1Bitmap]);
      end;
  else
    if Finance.ValueToggle.Enabled <> 0 then
      OPTIONEN.PControlDispatchView(@Finance.ValueToggle)^.Disable(Finance.Image, @Finance.Bitmaps[FinanceOtherModeBitmap]);
    if Finance.PrimaryCaption.Enabled <> 0 then
      OPTIONEN.PControlDispatchView(@Finance.PrimaryCaption)^.Disable(Finance.Image, @Finance.Bitmaps[FinanceOtherModeBitmap]);
    if Finance.SecondaryCaption.Enabled <> 0 then
      OPTIONEN.PControlDispatchView(@Finance.SecondaryCaption)^.Disable(Finance.Image,
        @Finance.Bitmaps[FinanceOtherModeBitmap]);
    if Finance.ValueCaption.Enabled <> 0 then
      OPTIONEN.PControlDispatchView(@Finance.ValueCaption)^.Disable(Finance.Image, @Finance.Bitmaps[FinanceOtherModeBitmap]);
  end;
end;

{ ADDRESS: MAIN 0x000e1d1f }
procedure RefreshFinanceValueCaptions(var Window: TFinanceInteractionView);
const
  CaptionSizeCheck = 1 div Ord(SizeOf(DATEN.TLabelCallbacks) = 271 + ControlExtraBytes);
  ToggleSizeCheck = 1 div Ord(SizeOf(TFinanceValueToggle) = 280 + ControlExtraBytes);
var
  Finance: TFinanceWindowStateView absolute Window;
begin
  { kept: a one-label case; an if test changes the generated code. }
  case Finance.ViewMode of
    0:
      begin
        if Finance.ValueToggle.Enabled = 0 then
          Finance.ValueToggle.Enable(Finance.Image);
        Finance.ValueToggle.RestoreBackground(Finance.Image, Finance.Bitmaps[FinanceMode0Bitmap]);
        Finance.ValueToggle.Draw(Finance.Image);
        if Finance.PrimaryCaption.Enabled = 0 then
          Finance.PrimaryCaption.Enable(Finance.Image);
        Finance.PrimaryCaption.RestoreBackground(Finance.Image, Finance.Bitmaps[FinanceMode0Bitmap]);
        Finance.PrimaryCaption.Draw(Finance.Image);
        if Finance.SecondaryCaption.Enabled = 0 then
          Finance.SecondaryCaption.Enable(Finance.Image);
        Finance.SecondaryCaption.RestoreBackground(Finance.Image, Finance.Bitmaps[FinanceMode0Bitmap]);
        Finance.SecondaryCaption.Draw(Finance.Image);
        Finance.ValueCaption.Text := GFX.FormatScaledInteger(ABRECHNE.ComputeSelectedPropertyValueCharge) + '_' +
          DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];
        if Finance.ValueCaption.Enabled = 0 then
          Finance.ValueCaption.Enable(Finance.Image);
        Finance.ValueCaption.RestoreBackground(Finance.Image, Finance.Bitmaps[FinanceMode0Bitmap]);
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
  Window.Image.Refresh;
end;

{ ADDRESS: MAIN 0x000e1f3f }
procedure DrawFinanceHeading(var Window: TFinanceInteractionView);
begin
  RestoreFinanceItemBackground(4, @Window);
  DrawFinanceText(7, 3, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[14],
    PFinanceItemTableView(@Window)^);
  Window.Image.Refresh;
end;

{ ADDRESS: MAIN 0x000e1f79 }
procedure DrawFinanceMenuSelection(var Window: TFinanceItemTableView);
var
  SourceDC, DestinationDC: HDC;
  SelectedItemIndex: ShortInt;
  Finance: TFinanceWindowStateView absolute Window;
begin
  RestoreFinanceItemBackground(8, @Window);
  SourceDC := Finance.Bitmaps[FinancePressedMenuBitmap].Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Finance.Menu).Handle;
{$ELSE}
  DestinationDC := Finance.Menu.Canvas.Handle;
{$ENDIF}
  SelectedItemIndex := FinanceModeTables.SelectedItem[ShortInt(Finance.ViewMode)];
  WinProcs.BitBlt(DestinationDC, Finance.ItemBounds^[SelectedItemIndex].Left, Finance.ItemBounds^[SelectedItemIndex].Top,
    Finance.ItemBounds^[SelectedItemIndex].Right - Finance.ItemBounds^[SelectedItemIndex].Left + 1,
    Finance.ItemBounds^[SelectedItemIndex].Bottom - Finance.ItemBounds^[SelectedItemIndex].Top + 1,
    SourceDC, Finance.ItemBounds^[SelectedItemIndex].Left - Finance.ItemBounds^[9].Left,
    Finance.ItemBounds^[SelectedItemIndex].Top - Finance.ItemBounds^[9].Top, SRCCOPY);
  RestoreFinanceReleasedItem(15, Window);
  OPTIONEN.PControlDispatchView(@Finance.MenuButton)^.Draw(Finance.Menu);
  Finance.Menu.Repaint;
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
var
  ActorIndex: Byte;
begin
  with PFinanceWindowStateView(Window)^.HistoryGraphs^[2] do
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
    if Count < HistorySampleCapacity then
      Inc(Count)
    else
      First := (First + 1) mod HistorySampleCapacity;
  end;
  with PFinanceWindowStateView(Window)^.HistoryGraphs^[3] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    begin
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := ABRECHNE.ComputeActorNetWorth(ActorIndex);
      MaxValue := GFX.MaxInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MaxValue);
      MinValue := GFX.MinInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MinValue);
      MaxValue := GFX.MaxInt32(-MinValue, MaxValue);
      MinValue := GFX.MinInt32(MinValue, -MaxValue);
    end;
    if Count < HistorySampleCapacity then
      Inc(Count)
    else
      First := (First + 1) mod HistorySampleCapacity;
  end;
  with PFinanceWindowStateView(Window)^.HistoryGraphs^[4] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    begin
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := WORLDOBJ.GetActorClassZeroCount(ActorIndex);
      MaxValue := ((GFX.MaxInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MaxValue) + 1) div 2) * 2;
    end;
    if Count < HistorySampleCapacity then
      Inc(Count)
    else
      First := (First + 1) mod HistorySampleCapacity;
  end;
  with PFinanceWindowStateView(Window)^.HistoryGraphs^[5] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := MAP.ActorStatusPtr^.Ratings[ActorIndex];
    if Count < HistorySampleCapacity then
      Inc(Count)
    else
      First := (First + 1) mod HistorySampleCapacity;
  end;
end;

{ ADDRESS: MAIN 0x000e2617 }
procedure RefreshFinanceTotalsIfVisible(var Window: TFinanceWindowStateView);
var
  UnusedFrameWord: Word;
begin
{$IFDEF MULTIPLAYER}
  if GFX.ActsForGuest then Exit;
{$ENDIF}
  if TControl(@Window).Height > 0 then
    RefreshFinanceAccountTotals(Window);
end;

{ ADDRESS: MAIN 0x000e2630 }
procedure RefreshFinanceSelection(var Window: TFinanceWindowStateView);
var
  UnusedFrameWord: Word;
begin
  if TControl(@Window).Height > 0 then
    RefreshFinanceAccountTotals(Window);
  DrawFinanceMenuSelection(PFinanceItemTableView(@Window)^);
end;

{ ADDRESS: MAIN 0x000e2653 }
procedure ClearFinanceAccountValues(Window: PFinanceWindowStateView);
var
  PreviousIndex, CurrentIndex: ShortInt;
begin
{$IFDEF MULTIPLAYER}
  FillChar(LanFinanceAccounts, SizeOf(LanFinanceAccounts), 0);
{$ENDIF}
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
var
  PreviousIndex, CurrentIndex: ShortInt;
{$IFDEF MULTIPLAYER}
  Company: Byte;
{$ENDIF}
begin
{$IFDEF MULTIPLAYER}
  if LanMatch then
  begin
    for Company := 1 to HumanCompanies do
    begin
      LanFinanceAccounts[Company][FinanceAccountPeriodTotal] := 0;
      for CurrentIndex := FinanceAccountPeriodFirst to FinanceAccountPeriodLast do
        Inc(LanFinanceAccounts[Company][FinanceAccountPeriodTotal], LanFinanceAccounts[Company][CurrentIndex]);
      for CurrentIndex := FinanceAccountPeriodFirst to FinanceAccountPeriodTotal do
      begin
        PreviousIndex := CurrentIndex - (FinanceAccountPeriodFirst - FinanceAccountArrayLow);
        LanFinanceAccounts[Company][PreviousIndex] := LanFinanceAccounts[Company][CurrentIndex];
        LanFinanceAccounts[Company][CurrentIndex] := 0;
      end;
    end;
    SelectLanFinanceCompany;
    Exit;
  end;
{$ENDIF}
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
const
  FinanceCaptionBanksSizeCheck = 1 div Ord(SizeOf(TFinanceCaptionBanks) = 96);
{$IFNDEF HD_WIN32}
  RenovationStorageSizeCheck = 1 div Ord(SizeOf(DATEN.PadData1200_00CA) = 128);
{$ENDIF}
  AdvertisingCaptionSizeCheck = 1 div Ord(SizeOf(TFinanceAdvertisingCaptions) = 168);
  RenovationCaptionSizeCheck = 1 div Ord(SizeOf(TFinanceRenovationCaptions) = 126);
var
  ItemIndex: ShortInt;
begin
  case Window.ViewMode of
    0:
      begin
        DrawFinanceText(25, 5, CaptionBanks.AdvertisingCaptions^[MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]],
          PFinanceItemTableView(@Window)^);
        DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(ActiveCompany)) + ' ' +
            DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(@Window)^);
        DrawFinanceText(27, 5, CaptionBanks.RenovationCaptions^[DATEN.RenovationPeriods[ActiveCompany - 1]],
              PFinanceItemTableView(@Window)^);
        for ItemIndex := FinanceAccountBalance to FinanceAccountNet do
          if PFinanceWindowStateView(@Window)^.AccountValues[ItemIndex] >= 0 then
            DrawFinanceText(ItemIndex, 4, GFX.FormatScaledInteger(PFinanceWindowStateView(@Window)^.AccountValues[ItemIndex]),
              PFinanceItemTableView(@Window)^)
          else
            DrawFinanceText(ItemIndex, 7, GFX.FormatScaledInteger(PFinanceWindowStateView(@Window)^.AccountValues[ItemIndex]),
              PFinanceItemTableView(@Window)^);
      end;
    1:
      for ItemIndex := FinanceAccountArrayLow to FinanceAccountNet do
        if PFinanceWindowStateView(@Window)^.AccountValues[ItemIndex] >= 0 then
          DrawFinanceText(ItemIndex, 4, GFX.FormatScaledInteger(PFinanceWindowStateView(@Window)^.AccountValues[ItemIndex]),
            PFinanceItemTableView(@Window)^)
        else
          DrawFinanceText(ItemIndex, 7, GFX.FormatScaledInteger(PFinanceWindowStateView(@Window)^.AccountValues[ItemIndex]),
            PFinanceItemTableView(@Window)^);
  end;
end;

{$IFDEF HD}
{ Label the bottom-left net-balance row (Balance - Loan) aligned with rows 51 and 52. }
procedure DrawFinanceNetLabel(var Window: TFinanceInteractionView);
var
  Table: PFinanceItemTableView;
  BalanceLabel, NetLabel: string;
begin
  Table := PFinanceItemTableView(@Window);
  BalanceLabel := PFinanceWindowStateView(@Window)^.WindowLabels^[51];
{$IFDEF BILINGUAL}
  if MAP.LocaleMode = 0 then NetLabel := 'Gesamt' else NetLabel := 'Total';
{$ELSE}
{$IFDEF ENGLISH}
  NetLabel := 'Total';
{$ELSE}
  NetLabel := 'Gesamt';
{$ENDIF}
{$ENDIF}
  if (Length(BalanceLabel) > 0) and (BalanceLabel[Length(BalanceLabel)] = ':') then
    NetLabel := NetLabel + ':';
  GFX.DrawBitmapText(SelectFinanceItemImage(51, @Window), 9, Table^.ItemBounds^[51].Left,
    Table^.ItemBounds^[FinanceAccountNet].Top,
    Table^.ItemBounds^[51].Right - Table^.ItemBounds^[51].Left + 1, 0, TextAlignLeft, NetLabel);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000e28d3 }
procedure DrawFinanceViewLabels(var Window: TFinanceInteractionView);
const
  WindowLabelsSizeCheck = 1 div Ord(SizeOf(TFinanceWindowLabels) = 6400);
  ContextHintRowsSizeCheck = 1 div Ord(SizeOf(DATEN.TContextHintRows) = 1085);
var
  ItemIndex: ShortInt;
begin
  case ShortInt(Window.ViewMode) of
    0:
      begin
        { The one-pass loops are kept: plain statements change the generated code. }
        for ItemIndex := 28 to 28 do
          DrawFinanceText(ItemIndex, 2, PFinanceWindowStateView(@Window)^.WindowLabels^[ItemIndex],
            PFinanceItemTableView(@Window)^);
        for ItemIndex := 30 to 30 do
          DrawFinanceText(ItemIndex, 2, PFinanceWindowStateView(@Window)^.WindowLabels^[ItemIndex],
            PFinanceItemTableView(@Window)^);
        for ItemIndex := 29 to 29 do
          DrawFinanceText(ItemIndex, 2, PFinanceWindowStateView(@Window)^.WindowLabels^[ItemIndex],
            PFinanceItemTableView(@Window)^);
        for ItemIndex := 51 to FinanceLastLabelIndex do
          DrawFinanceText(ItemIndex, 2, PFinanceWindowStateView(@Window)^.WindowLabels^[ItemIndex],
            PFinanceItemTableView(@Window)^);
{$IFDEF HD}
        DrawFinanceNetLabel(Window);
{$ENDIF}
        for ItemIndex := 79 to 81 do
          DrawFinanceText(ItemIndex, 2, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5],
            PFinanceItemTableView(@Window)^);
        for ItemIndex := FinanceTakeLoanLabelIndex to FinanceRepayLoanLabelIndex do
          DrawFinanceText(ItemIndex, 1, PFinanceWindowStateView(@Window)^.WindowLabels^[ItemIndex],
            PFinanceItemTableView(@Window)^);
      end;
    1:
      begin
        for ItemIndex := 34 to FinanceLastLabelIndex do
          DrawFinanceText(ItemIndex, 2, PFinanceWindowStateView(@Window)^.WindowLabels^[ItemIndex],
            PFinanceItemTableView(@Window)^);
{$IFDEF HD}
        DrawFinanceNetLabel(Window);
{$ENDIF}
        for ItemIndex := 53 to 81 do
          DrawFinanceText(ItemIndex, 2, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5],
            PFinanceItemTableView(@Window)^);
      end;
    2, 3, 4, 5:
      DrawFinanceText(112, 1, DATEN.PContextHintRows(MAP.ContextHints)^[FinanceModeNameIndices[ShortInt(Window.ViewMode)]],
        PFinanceItemTableView(@Window)^);
  end;
end;

{ ADDRESS: MAIN 0x000e2ab8 }
procedure RefreshFinanceAccountSummary(var Window: TFinanceWindowStateView);
begin
  Window.AccountValues[FinanceAccountBalance] := WORLDOBJ.GetActorBalance(ActiveCompany);
  Window.AccountValues[FinanceAccountLoan] := -WORLDOBJ.GetActorLoanBalance(ActiveCompany);
  Window.AccountValues[FinanceAccountNet] := WORLDOBJ.GetActorBalance(ActiveCompany) -
    WORLDOBJ.GetActorLoanBalance(ActiveCompany);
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
{$IFDEF HD}
  TControl(@Window).Height := (PFinanceItemTableView(@Window)^.ItemBounds^[0].Bottom + 1) * UIScale;
  RaiseGamePanel(TForm(@Window), TControl(MAP.MainScreenFormPtr));
{$ELSE}
  TControl(@Window).Height := PFinanceItemTableView(@Window)^.ItemBounds^[0].Bottom - 1;
{$ENDIF}
  PlaySoundEffect(SoundWindowOpen);
  if Window.ViewMode = 1 then
    PlaySoundEffect(SoundPayment)
  else
    PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: MAIN 0x000e2bb4 }
procedure CloseFinanceWindow(Window: Pointer);
begin
  PlaySoundEffect(SoundWindowClose);
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(ModeButtonFinances);
  TControl(Window).Height := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x000e2bfa }
procedure LoadFinanceWindowData(var Finance: TFinanceItemTableView);
var
  ItemIndex, CoordinateIndex: ShortInt;
  InputFile: Text;
  LineText: string;
begin
  {$I-}
  Assign(InputFile, PString(@MAP.TextFilesDirectory)^ + 'Geldmenu.txt');
  Reset(InputFile);
  if not Eof(InputFile) then
    ReadLn(InputFile, LineText)
  else
    Halt(0);
  for ItemIndex := FinanceFirstLabelIndex to FinanceLastLabelIndex do
  begin
    if not Eof(InputFile) then
      ReadLn(InputFile, LineText)
    else
      Halt(0);
    PFinanceWindowStateView(@Finance)^.WindowLabels^[ItemIndex] := LineText;
  end;
  ReadLn(InputFile, LineText);
  Finance.CloseLabelBank^.CloseLabel := LineText;
  Close(InputFile);
  Assign(InputFile, MAP.GameDataDirectory + 'Geldmenu.dat');
  Reset(InputFile);
  for ItemIndex := 0 to FinanceItemBoundsCount - 1 do
  begin
    if not Eof(InputFile) then
      ReadLn(InputFile)
    else
      Halt(0);
    for CoordinateIndex := 0 to 3 do
      Read(InputFile, Finance.ItemBounds^[ItemIndex].Coordinates[CoordinateIndex]);
  end;
  Close(InputFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x000e2e6c }
procedure InitializeFinanceWindow(var Window);
var
  AccountIndex, GraphIndex: ShortInt;
  SampleIndex, SeriesIndex: Integer;
  Finance: TFinanceWindowStateView absolute Window;
begin
  Finance.ViewMode := 0;
  GetMem(Finance.ItemBounds, SizeOf(TFinanceAllocatedItemBounds));
  GetMem(Finance.WindowLabels, SizeOf(TFinanceWindowLabels));
  GetMem(Finance.CloseLabelBank, SizeOf(TFinanceCloseLabelView));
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
            for SampleIndex := 0 to HistorySampleCapacity - 1 do
              Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
        end;
      4:
        begin
          Finance.HistoryGraphs^[GraphIndex].MinValue := 0;
          Finance.HistoryGraphs^[GraphIndex].MaxValue := 2;
          Finance.HistoryGraphs^[GraphIndex].Count := 1;
          Finance.HistoryGraphs^[GraphIndex].First := 0;
          for SeriesIndex := 1 to 8 do
            for SampleIndex := 0 to HistorySampleCapacity - 1 do
              Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
        end;
      5:
        begin
          Finance.HistoryGraphs^[GraphIndex].MinValue := 1;
          Finance.HistoryGraphs^[GraphIndex].MaxValue := 100;
          Finance.HistoryGraphs^[GraphIndex].Count := 1;
          Finance.HistoryGraphs^[GraphIndex].First := 0;
          for SeriesIndex := 1 to 8 do
            for SampleIndex := 0 to HistorySampleCapacity - 1 do
              Finance.HistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 50;
        end;
    end;
  LoadFinanceWindowData(PFinanceItemTableView(@Window)^);
  for AccountIndex := FinanceAccountArrayLow to FinanceAccountPeriodTotal do Finance.AccountValues[AccountIndex] := 0;
  Finance.AccountValues[FinanceAccountBalance] := WORLDOBJ.GetActorBalance(ActiveCompany);
  Finance.AccountValues[FinanceAccountLoan] := -WORLDOBJ.GetActorLoanBalance(ActiveCompany);
  Finance.AccountValues[FinanceAccountNet] := WORLDOBJ.GetActorBalance(ActiveCompany) -
    WORLDOBJ.GetActorLoanBalance(ActiveCompany);
  Finance.Bitmaps[FinanceGraphColorsBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceMode0Bitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceMode1Bitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceOtherModeBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceMenuBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceHeadingBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinancePressedLoanBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[8] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinancePressedCloseBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[10] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinancePressedMenuBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceGraphColorsBitmap].LoadFromFile(MAP.BitmapDirectory + 'spieler.bmp');
  Finance.Bitmaps[FinanceMode0Bitmap].LoadFromFile(MAP.BitmapDirectory + 'geldfin.bmp');
  Finance.Bitmaps[FinanceMode1Bitmap].LoadFromFile(MAP.BitmapDirectory + 'geldbil.bmp');
  Finance.Bitmaps[FinanceOtherModeBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldstat.bmp');
  Finance.Bitmaps[FinanceMenuBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldmenu.BMP');
  Finance.Bitmaps[FinanceHeadingBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldueb.BMP');
  Finance.Bitmaps[FinancePressedLoanBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb1pr.BMP');
  Finance.Bitmaps[8].LoadFromFile(MAP.BitmapDirectory + 'geldb7pr.BMP');
  Finance.Bitmaps[FinancePressedCloseBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb3pr.BMP');
  Finance.Bitmaps[10].LoadFromFile(MAP.BitmapDirectory + 'geldb2pr.BMP');
  Finance.Bitmaps[FinancePressedMenuBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldmepr.BMP');
  Finance.Bitmaps[FinanceMenuButtonBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinancePressedMenuButtonBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceMenuButtonBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb5.BMP');
  Finance.Bitmaps[FinancePressedMenuButtonBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb5pr.BMP');
  PNativeFinanceMenuButton(@Finance.MenuButton)^.Initialize(
    @Finance.Bitmaps[FinanceMenuButtonBitmap], @Finance.Bitmaps[FinancePressedMenuButtonBitmap],
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[21], 9, 8, 5, 112, 32);
  Finance.Bitmaps[FinanceValueToggleBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinancePressedValueToggleBitmap] := Graphics.TBitmap.Create;
  Finance.Bitmaps[FinanceValueToggleBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldch.BMP');
  Finance.Bitmaps[FinancePressedValueToggleBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldchpr.BMP');
  PNativeFinanceValueToggle(@Finance.ValueToggle)^.Initialize(
    @Finance.Bitmaps[FinanceValueToggleBitmap], @Finance.Bitmaps[FinancePressedValueToggleBitmap],
    Finance.WindowLabels^[31], 0, 9, 242, 124, 130, 18);
  DATEN.PNativeTextLabel(@Finance.PrimaryCaption)^.Initialize(
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[22], 0, 9, 10, 124, 200, 18);
  DATEN.PNativeTextLabel(@Finance.SecondaryCaption)^.Initialize(
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[23], 0, 9, 20, 145, 190, 18);
  DATEN.PNativeTextLabel(@Finance.ValueCaption)^.Initialize('', 2, 9, 266, 145, 104, 18);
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
{$IFDEF HD}
  PrepareScaledBitmap(Finance.Heading);
  ScaleChild(Finance.Heading);
  PrepareScaledBitmap(Finance.Image);
  ScaleChild(Finance.Image);
  PrepareScaledBitmap(Finance.Menu);
  ScaleChild(Finance.Menu);
  TForm(@Window).Width := TForm(@Window).Width * UIScale;
  TForm(@Window).Left := (Screen.Width + HDVIEW.WindowWidth) div 2 - TForm(@Window).Width;
  TForm(@Window).Top := (Screen.Height - HDVIEW.WindowHeight) div 2;
{$ENDIF}
  DrawFinanceHeading(PFinanceInteractionView(@Window)^);
  RedrawFinanceWindow(PFinanceInteractionView(@Window)^);
  OPTIONEN.PControlDispatchView(@Finance.MenuButton)^.Enable(Finance.Menu);
  DrawFinanceMenuSelection(PFinanceItemTableView(@Window)^);
  TForm(@Window).Height := 0;
  TForm(@Window).Show;
end;

{ ADDRESS: MAIN 0x000e38d2 }
procedure ReleaseFinanceWindowResources(var Window: TFinanceWindowStateView);
var
  UnusedFrameWord: Word;
begin
  TForm(@Window).Hide;
  FreeMem(Window.CloseLabelBank, SizeOf(TFinanceCloseLabelView));
  FreeMem(Window.WindowLabels, SizeOf(TFinanceWindowLabels));
  FreeMem(Window.ItemBounds, SizeOf(TFinanceAllocatedItemBounds));
  FreeMem(Window.HistoryGraphs, SizeOf(TFinanceHistoryTable));
  Window.Bitmaps[FinanceGraphColorsBitmap].Free;
  Window.Bitmaps[FinanceMode0Bitmap].Free;
  Window.Bitmaps[FinanceMode1Bitmap].Free;
  Window.Bitmaps[FinanceOtherModeBitmap].Free;
  Window.Bitmaps[FinancePressedMenuBitmap].Free;
  Window.Bitmaps[FinancePressedLoanBitmap].Free;
  Window.Bitmaps[8].Free;
  Window.Bitmaps[FinancePressedCloseBitmap].Free;
  Window.Bitmaps[10].Free;
end;

{ ADDRESS: MAIN 0x000e39bf }
procedure TGeldmenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
{$IFDEF HD}{$IFDEF HD_WIN32}
  if (Key <> VK_RETURN) and SCHIRM.THauptschirm(MAP.MainScreenFormPtr).HandleAddedKey(Key, Shift) then Exit;
{$ENDIF}{$ENDIF}
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      VK_RETURN, VK_ESCAPE: CloseFinanceWindow(@PFinanceInteractionView(Self)^);
{$IFDEF HD}{$IFDEF HD_WIN32}
      VK_SPACE: CloseFinanceWindow(@PFinanceInteractionView(Self)^);
{$ELSE}
      VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}{$ELSE}
      VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}
      VK_LEFT: SetFinanceViewMode(FinanceModeTables.PreviousMode[ShortInt(FinanceViewMode)], PFinanceInteractionView(Self)^);
      VK_RIGHT: SetFinanceViewMode(FinanceModeTables.NextMode[ShortInt(FinanceViewMode)], PFinanceInteractionView(Self)^);
      Ord('1'):
        if FinanceViewMode <> 0 then
          SetFinanceViewMode(0, PFinanceInteractionView(Self)^);
      Ord('2'):
        if FinanceViewMode <> 1 then
          SetFinanceViewMode(1, PFinanceInteractionView(Self)^);
      Ord('3'):
        if FinanceViewMode <> 2 then
          SetFinanceViewMode(2, PFinanceInteractionView(Self)^);
      Ord('4'):
        if FinanceViewMode <> 3 then
          SetFinanceViewMode(3, PFinanceInteractionView(Self)^);
      Ord('5'):
        if FinanceViewMode <> 4 then
          SetFinanceViewMode(4, PFinanceInteractionView(Self)^);
      Ord('6'):
        if FinanceViewMode <> 5 then
          SetFinanceViewMode(5, PFinanceInteractionView(Self)^);
    else
      SCHIRM.THauptschirm(MAP.MainScreenFormPtr).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = VK_F4 then
    begin
      Key := 255;
      CloseFinanceWindow(@PFinanceInteractionView(Self)^);
    end;
end;

{ ADDRESS: MAIN 0x000e3b27 }
procedure WriteFinanceWindowState(var Stream: file; var Window: TFinanceWindowStateView);
begin
  {$I-}
  BlockWrite(Stream, Window.ViewMode, 1);
  BlockWrite(Stream, Window.AccountValues, SizeOf(TFinanceAccountValues));
  BlockWrite(Stream, Window.PressedButton, 1);
{$IFDEF HD_WIN32}
  WriteSavedPoint(Stream, Window.DragOffset);
  WriteSavedPoint(Stream, Window.DragPosition);
{$ELSE}
  BlockWrite(Stream, Window.DragOffset, 4);
  BlockWrite(Stream, Window.DragPosition, 4);
{$ENDIF}
  BlockWrite(Stream, Window.SavedMainMenuItemIndex, 1);
  BlockWrite(Stream, Window.TitleDoubleClick, 1);
  BlockWrite(Stream, Window.HistoryGraphs^, SizeOf(TFinanceHistoryTable));
  {$I+}
end;

{ ADDRESS: MAIN 0x000e3bf8 }
procedure ReadFinanceWindowState(var Stream: file; var Window: TFinanceWindowStateView);
begin
  {$I-}
  BlockRead(Stream, Window.ViewMode, 1);
  BlockRead(Stream, Window.AccountValues, SizeOf(TFinanceAccountValues));
  BlockRead(Stream, Window.PressedButton, 1);
{$IFDEF HD_WIN32}
  ReadSavedPoint(Stream, Window.DragOffset);
  ReadSavedPoint(Stream, Window.DragPosition);
{$ELSE}
  BlockRead(Stream, Window.DragOffset, 4);
  BlockRead(Stream, Window.DragPosition, 4);
{$ENDIF}
  BlockRead(Stream, Window.SavedMainMenuItemIndex, 1);
  BlockRead(Stream, Window.TitleDoubleClick, 1);
  BlockRead(Stream, Window.HistoryGraphs^, SizeOf(TFinanceHistoryTable));
  {$I+}
end;
end.
