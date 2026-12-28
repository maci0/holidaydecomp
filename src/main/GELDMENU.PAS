unit Geldmenu;
{ Pascal reconstruction of German code segment 14 (15560 bytes).
  Role: form TGeldmenuform (component count 3).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

const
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
  FinancePressedAdvertisingBitmap = 8;
  FinancePressedCloseBitmap = 9;
  FinancePressedRenovationBitmap = 10;
  FinanceValueToggleBitmap = 11;
  FinancePressedValueToggleBitmap = 12;
  FinanceMenuButtonBitmap = 13;
  FinancePressedMenuButtonBitmap = 14;
  FinanceViewAccounts = 0;
  FinanceViewBalance = 1;
  FinanceViewCashBalance = 2;
  FinanceViewNetWorth = 3;
  FinanceViewGuests = 4;
  FinanceViewRatings = 5;
  FinanceItemNextRenovation = 18;
  FinanceItemPrevRenovation = 19;
  FinanceItemLessAdvertising = 20;
  FinanceItemMoreAdvertising = 21;
  FinanceItemTakeLoan = 23;
  FinanceItemRepayLoan = 24;
  FinanceMaxAdvertisingLevel = 7;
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

const
  FinanceTakeLoanLabelIndex = 32;
  FinanceRepayLoanLabelIndex = 33;
  { Period slots: previous $52..$5E rolls from current $5F..$6B; $6C..$6E are live balance/loan/net. }
  FinanceAccountArrayLow = $52;
  FinanceAccountPreviousTotal = $5E;
  FinanceAccountPeriodFirst = $5F;
  FinanceAccountLodgingRevenue = FinanceAccountPeriodFirst;
  FinanceAccountOtherLodgingRevenue = $60;
  FinanceAccountFacilityClass2Revenue = $61;
  FinanceAccountOtherFacilityRevenue = $62;
  FinanceAccountLodgingMaintenance = $63;
  FinanceAccountOtherLodgingMaintenance = $64;
  FinanceAccountFacilityClass2Maintenance = $65;
  FinanceAccountOtherFacilityMaintenance = $66;
  FinanceAccountInvestments = $67;
  FinanceAccountCompanyCharge = $68;
  FinanceAccountLoanInterest = $69;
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
  TFinanceHistoryTable = array[FinanceViewCashBalance..FinanceViewRatings] of TFinanceHistory;
  PFinanceHistoryTable = ^TFinanceHistoryTable;
  TFinanceModeCycle = array[0..5] of Byte;
  TFinanceModeByItem = array[9..14] of Byte;
  TFinanceSelectedItems = array[0..5] of ShortInt;
  TFinanceModeTables = packed record
    MidiPlaylistTail: array[0..49] of Byte; { Tail of SCHLUSS.TMidiPlaylistNamesView plus 1 pad byte. }
    PreviousMode, NextMode: TFinanceModeCycle;
    ModeByItem: TFinanceModeByItem;
    SelectedItem: TFinanceSelectedItems;
  end;
const
  FinanceModeTablesSizeCheck = 1 div Ord(SizeOf(TFinanceModeTables) = 74);

{$IFDEF PLUS}
procedure SelectLanFinanceCompany;
procedure CopyLanFinanceAccounts(var Company1, Company2: TFinanceAccountValues);
procedure ApplyLanFinanceAccounts(const Company1, Company2: TFinanceAccountValues);
procedure ApplyLanFinanceAction(Button: Byte);
function LanPreviousFinanceTotal(Company: Byte): LongInt;
procedure ReadLanFinanceAccounts(var StateFile: file);
procedure WriteLanFinanceAccounts(var StateFile: file);
{$ENDIF}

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
  public
    FinanceHistoryGraphs: PFinanceHistoryTable;
  private
    FinanceMenuButton: TFinanceMenuButton;
    FinancePrimaryCaption, FinanceSecondaryCaption, FinanceValueCaption: DATEN.TLabelCallbacks;
  public
    FinanceItemBounds: PFinanceByteIndexedItemBounds;
    FinanceTitleDoubleClick: Byte;
    FinanceValueToggle: TFinanceValueToggle;
    function HitTestFinanceItem(X, Y: Word; ItemIndex: ShortInt): Byte;
    function SelectFinanceItemImage(ItemIndex: ShortInt): Pointer;
    function SelectBitmap(ItemIndex: ShortInt): Graphics.TBitmap;
    function GetFinanceItemImageDC(ItemIndex: Byte): HDC;
    function GetFinanceItemBackgroundDC(ItemIndex: Byte): HDC;
    procedure RestoreFinanceItemBackground(ItemIndex: ShortInt);
    procedure DrawFinanceText(ItemIndex, Style: ShortInt; Text: string);
    procedure RestoreFinanceReleasedItem(ItemIndex: Byte);
    procedure DrawFinancePressedItem(ItemIndex: ShortInt);
    function SumRecentFinanceHistory(SeriesIndex: Byte): LongInt;
    function GetFinanceAccountValue(AccountIndex: ShortInt): LongInt;
    procedure AddFinanceAccountValue(AccountIndex: ShortInt; Amount: LongInt
      {$IFDEF PLUS}; Actor: Byte = 0{$ENDIF});
    procedure RefreshFinanceAccountTotals;
    procedure DrawFinanceGraphPoint(ColorIndex: Byte; X, Y: Word);
    procedure DrawFinanceGraphLine(ColorIndex: Byte; X1, Y1, X2, Y2: Integer);
    procedure DrawFinanceHistoryGraphs;
    procedure HideFinanceValueControls;
    procedure RefreshFinanceValueCaptions;
    procedure RedrawFinanceWindow;
    procedure DrawFinanceHeading;
    procedure DrawFinanceMenuSelection;
    procedure SetFinanceViewMode(Mode: Byte);
    procedure RecordFinanceHistorySample;
    procedure RefreshFinanceTotalsIfVisible;
    procedure RefreshFinanceSelection;
    procedure ClearFinanceAccountValues;
    procedure RollFinanceAccountValues;
    procedure DrawFinanceAccountValues;
{$IFDEF PLUS}
    procedure DrawFinanceNetLabel;
{$ENDIF}
    procedure DrawFinanceViewLabels;
    procedure RefreshFinanceAccountSummary;
    procedure OpenFinanceView(Mode: Byte);
    procedure ShowFinanceWindow;
    procedure CloseFinanceWindow;
    procedure LoadFinanceWindowData;
    procedure InitializeFinanceWindow;
    procedure ReleaseFinanceWindowResources;
    procedure WriteFinanceWindowState(var Stream: file);
    procedure ReadFinanceWindowState(var Stream: file);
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

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANCMD, LANPLAY, PLUSVIEW, {$ENDIF}
  WINPROCS, SESSION, MODEBAR, ABRECHNE, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, LADEN, WAVEFX, OPTIONEN,
  SCHLUSS, WORLDOBJ, UBERMENU, SOUND, MAP;
{$ELSE}
uses WinProcs, ABRECHNE, MODEBAR, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, LADEN, OPTIONEN, SCHLUSS, WORLDOBJ,
  UBERMENU, SOUND, WAVEFX, MAP;
{$ENDIF}

const
  FinanceItemBoundsCount = 118;
  FinanceItemWindow = 0;
  FinanceItemHeadingFrame = 1;
  FinanceItemBodyFrame = 2;
  FinanceItemMenuFrame = 3;
  FinanceItemHeadingBackground = 4;
  FinanceItemTitleClose = 5;
  FinanceItemTitleDrag = 6;
  FinanceItemHeadingText = 7;
  FinanceItemMenuBackground = 8;
  FinanceItemFirstModeButton = 9;
  FinanceItemLastModeButton = 14;
  FinanceItemMenuClose = 15;
  FinanceItemMenuCloseText = 16;
  FinanceItemBodyBackground = 17;
  FinanceItemAdvertisingLevel = 25;
  FinanceItemAdvertisingCost = 26;
  FinanceItemRenovationPeriod = 27;
  FinanceItemGraphArea = 111;
  FinanceItemGraphTitle = 112;
  FinanceItemGraphMaxLabel = 113;
  FinanceItemGraphMidLabel = 114;
  FinanceItemGraphMinLabel = 115;
  FinanceItemGraphStartDate = 116;
  FinanceItemGraphEndDate = 117;

  FinanceStyleRight = 0;
  FinanceStyleCenter = 1;
  FinanceStyleLeft = 2;
  FinanceStyleTitleCenter = 3;
  FinanceStyleRightRedraw = 4;
  FinanceStyleCenterRedraw = 5;
  FinanceStyleLeftRedraw = 6;
  FinanceStyleAlertRightRedraw = 7;
  FinanceStyleCenterPressed = 8;
  FinanceStyleCenterReleased = 9;
type
  TFinanceAllocatedItemBounds = array[0..FinanceItemBoundsCount - 1] of TFinanceItemBounds;
var
  FinanceMenuForm: TGeldmenuform absolute MAP.FinanceMenuFormPtr;
  FinanceModeTables: TFinanceModeTables absolute SCHLUSS.Data3200;

{ ADDRESS: ENGLISH 0x000f01e8 }
{ ADDRESS: ERWEITERT 0x000f01e8 }
{ ADDRESS: MAIN 0x000e01e8 }
procedure TFinanceMenuButton.Activate;
begin
  UBERMENU.Tumenuform(MAP.MenuFormPtr).ShowMenu;
end;

{ ADDRESS: ENGLISH 0x000f01fc }
{ ADDRESS: ERWEITERT 0x000f01fc }
{ ADDRESS: MAIN 0x000e01fc }
procedure TFinanceValueToggle.Activate;
const
  FinanceValueCaptionSizeCheck = 1 div Ord(SizeOf(DATEN.TLabelCallbacks) = 271 + ControlExtraBytes);
begin
  DATEN.EndingFinanceColorState[DATEN.FinanceAutoCompensationFlag] := Selected;
  FinanceMenuForm.FinanceValueCaption.Text :=
    GFX.FormatScaledInteger(ABRECHNE.ComputeSelectedPropertyValueCharge) + '_' +
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency];
  FinanceMenuForm.FinanceValueCaption.RestoreBackground(
    FinanceMenuForm.BildImage,
    FinanceMenuForm.FinanceBitmaps[FinanceMode0Bitmap]);
  FinanceMenuForm.FinanceValueCaption.Draw(
    FinanceMenuForm.BildImage);
end;

{ ADDRESS: ENGLISH 0x000f0294 }
{ ADDRESS: ERWEITERT 0x000f0294 }
{ ADDRESS: MAIN 0x000e0294 }
function TGeldmenuform.HitTestFinanceItem(X, Y: Word; ItemIndex: ShortInt): Byte;
begin
  HitTestFinanceItem := Byte(GFX.PointWithinBounds(X, Y, FinanceItemBounds^[ItemIndex].Left,
      FinanceItemBounds^[ItemIndex].Top, FinanceItemBounds^[ItemIndex].Right, FinanceItemBounds^[ItemIndex].Bottom));
end;

{ ADDRESS: ENGLISH 0x000f0300 }
{ ADDRESS: ERWEITERT 0x000f0300 }
{ ADDRESS: MAIN 0x000e0300 }
procedure TGeldmenuform.BildimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    if {$IFDEF PLUS}(not LanMatch) and{$ENDIF}
      (FinanceValueToggle.ToggleAtPoint(Word(X), Word(Y), BildImage) <> 0) then
      BildImage.Refresh
    else
      { kept: a one-label case; an if test changes the generated code. }
      case FinanceViewMode of
        FinanceViewAccounts:
          if HitTestFinanceItem(Word(X), Word(Y), FinanceItemTakeLoan) <> 0 then
          begin
            FinancePressedButton := FinanceItemTakeLoan;
            DrawFinancePressedItem(FinanceItemTakeLoan);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), FinanceItemRepayLoan) <> 0 then
          begin
            FinancePressedButton := FinanceItemRepayLoan;
            DrawFinancePressedItem(FinanceItemRepayLoan);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), FinanceItemNextRenovation) <> 0 then
          begin
            FinancePressedButton := FinanceItemNextRenovation;
            DrawFinancePressedItem(FinanceItemNextRenovation);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), FinanceItemPrevRenovation) <> 0 then
          begin
            FinancePressedButton := FinanceItemPrevRenovation;
            DrawFinancePressedItem(FinanceItemPrevRenovation);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), FinanceItemLessAdvertising) <> 0 then
          begin
            FinancePressedButton := FinanceItemLessAdvertising;
            DrawFinancePressedItem(FinanceItemLessAdvertising);
            BildImage.Refresh;
            PlaySoundEffect(SoundButtonHigh);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), FinanceItemMoreAdvertising) <> 0 then
          begin
            FinancePressedButton := FinanceItemMoreAdvertising;
            DrawFinancePressedItem(FinanceItemMoreAdvertising);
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
  RenovationCycles: TRenovationCycles absolute SCHLUSS.Data3200;

{$IFDEF PLUS}
procedure ApplyLanFinanceAction(Button: Byte);
begin
  case Button of
    FinanceItemNextRenovation:
      DATEN.RenovationPeriods[ActiveCompany - 1] := RenovationCycles.Next[DATEN.RenovationPeriods[ActiveCompany - 1]];
    FinanceItemPrevRenovation:
      DATEN.RenovationPeriods[ActiveCompany - 1] := RenovationCycles.Previous[DATEN.RenovationPeriods[ActiveCompany - 1]];
    FinanceItemLessAdvertising:
      with MAP.ActorStatusPtr^ do
        if AdvertisingLevels[ActiveCompany] > 0 then Dec(AdvertisingLevels[ActiveCompany]);
    FinanceItemMoreAdvertising:
      with MAP.ActorStatusPtr^ do
        if AdvertisingLevels[ActiveCompany] < FinanceMaxAdvertisingLevel then Inc(AdvertisingLevels[ActiveCompany]);
    FinanceItemTakeLoan: WORLDOBJ.TryTakeActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
    FinanceItemRepayLoan: WORLDOBJ.TryRepayActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
  end;
  FinanceMenuForm.RefreshFinanceTotalsIfVisible;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000f04d3 }
{ ADDRESS: ERWEITERT 0x000f04d3 }
{ ADDRESS: MAIN 0x000e04d3 }
procedure TGeldmenuform.BildimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
const
  FinanceTermsSizeCheck = 1 div Ord(SizeOf(MAP.TFinanceTerms) = 24);
{$IFDEF PLUS}
var
  ReleasedButton: Byte;
{$ENDIF}
begin
{$IFDEF PLUS}
  if LanMatch and (Button = mbLeft) and (FinanceViewMode = FinanceViewAccounts) and
    (FinancePressedButton in [FinanceItemNextRenovation..FinanceItemMoreAdvertising,
      FinanceItemTakeLoan, FinanceItemRepayLoan]) then
  begin
    ReleasedButton := FinancePressedButton;
    RestoreFinanceReleasedItem(ReleasedButton);
    FinancePressedButton := 0;
    if HitTestFinanceItem(Word(X), Word(Y), ReleasedButton) <> 0 then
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
      FinanceViewAccounts:
        if FinancePressedButton = FinanceItemTakeLoan then
        begin
          RestoreFinanceReleasedItem(FinanceItemTakeLoan);
          if HitTestFinanceItem(Word(X), Word(Y), FinanceItemTakeLoan) <> 0 then
          begin
            WORLDOBJ.TryTakeActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
            RefreshFinanceAccountSummary;
            DrawFinanceAccountValues;
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = FinanceItemRepayLoan then
        begin
          RestoreFinanceReleasedItem(FinanceItemRepayLoan);
          if HitTestFinanceItem(Word(X), Word(Y), FinanceItemRepayLoan) <> 0 then
          begin
            WORLDOBJ.TryRepayActorLoan(MAP.FinanceTerms.AILoanStep, ActiveCompany);
            RefreshFinanceAccountSummary;
            DrawFinanceAccountValues;
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = FinanceItemNextRenovation then
        begin
          RestoreFinanceReleasedItem(FinanceItemNextRenovation);
          if HitTestFinanceItem(Word(X), Word(Y), FinanceItemNextRenovation) <> 0 then
          begin
            DATEN.RenovationPeriods[ActiveCompany - 1] := RenovationCycles.Next[DATEN.RenovationPeriods[ActiveCompany - 1]];
            DrawFinanceText(FinanceItemRenovationPeriod, FinanceStyleCenterRedraw,
              MAP.WindowUiState.RenovationCaptionsPtr^[DATEN.RenovationPeriods[ActiveCompany - 1]]);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = FinanceItemPrevRenovation then
        begin
          RestoreFinanceReleasedItem(FinanceItemPrevRenovation);
          if HitTestFinanceItem(Word(X), Word(Y), FinanceItemPrevRenovation) <> 0 then
          begin
            DATEN.RenovationPeriods[ActiveCompany - 1] :=
              RenovationCycles.Previous[DATEN.RenovationPeriods[ActiveCompany - 1]];
            DrawFinanceText(FinanceItemRenovationPeriod, FinanceStyleCenterRedraw,
              MAP.WindowUiState.RenovationCaptionsPtr^[DATEN.RenovationPeriods[ActiveCompany - 1]]);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = FinanceItemLessAdvertising then
        begin
          RestoreFinanceReleasedItem(FinanceItemLessAdvertising);
          if HitTestFinanceItem(Word(X), Word(Y), FinanceItemLessAdvertising) <> 0 then
          begin
            MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany] :=
              Byte(GFX.MaxInt32(0, Integer(MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]) - 1));
            DrawFinanceText(FinanceItemAdvertisingLevel, FinanceStyleCenterRedraw,
              MAP.WindowUiState.AdvertisingCaptionsPtr^[MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]]);
            DrawFinanceText(FinanceItemAdvertisingCost, FinanceStyleRightRedraw,
              GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(ActiveCompany)) + ' ' +
                MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
          end;
          BildImage.Refresh;
          PlaySoundEffect(SoundButtonLow);
        end
        else if FinancePressedButton = FinanceItemMoreAdvertising then
        begin
          RestoreFinanceReleasedItem(FinanceItemMoreAdvertising);
          if HitTestFinanceItem(Word(X), Word(Y), FinanceItemMoreAdvertising) <> 0 then
          begin
            MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany] :=
              Byte(GFX.MinInt32(FinanceMaxAdvertisingLevel,
                Integer(MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]) + 1));
            DrawFinanceText(FinanceItemAdvertisingLevel, FinanceStyleCenterRedraw,
              MAP.WindowUiState.AdvertisingCaptionsPtr^[MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]]);
            DrawFinanceText(FinanceItemAdvertisingCost, FinanceStyleRightRedraw,
              GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(ActiveCompany)) + ' ' +
                MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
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

{ ADDRESS: ENGLISH 0x000f0820 }
{ ADDRESS: ERWEITERT 0x000f0820 }
{ ADDRESS: MAIN 0x000e0820 }
procedure TGeldmenuform.UeberschriftImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (HitTestFinanceItem(Word(X), Word(Y), FinanceItemTitleClose) <> 0) then
  begin
    FinancePressedButton := FinanceItemTitleClose;
    DrawFinancePressedItem(FinanceItemTitleClose);
    UeberschriftImage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if HitTestFinanceItem(Word(X), Word(Y), FinanceItemTitleDrag) <> 0 then
  begin
    FinancePressedButton := FinanceItemTitleDrag;
    WinProcs.GetCursorPos(FinanceDragOffset);
    FinanceDragOffset.X := FinanceDragOffset.X - TControl(MAP.FinanceMenuFormPtr).Left;
    FinanceDragOffset.Y := FinanceDragOffset.Y - TControl(MAP.FinanceMenuFormPtr).Top;
    TControl(MAP.FinanceMenuFormPtr).Height := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    FinanceTitleDoubleClick := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: ENGLISH 0x000f08e0 }
{ ADDRESS: ERWEITERT 0x000f08e0 }
{ ADDRESS: MAIN 0x000e08e0 }
procedure TGeldmenuform.UeberschriftImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (FinancePressedButton = FinanceItemTitleDrag) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(FinanceDragPosition);
    Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width, GFX.MaxInt32(0, FinanceDragPosition.X - FinanceDragOffset.X));
    Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height, GFX.MaxInt32(0, FinanceDragPosition.Y - FinanceDragOffset.Y));
  end;
end;

{ ADDRESS: ENGLISH 0x000f096d }
{ ADDRESS: ERWEITERT 0x000f096d }
{ ADDRESS: MAIN 0x000e096d }
procedure TGeldmenuform.UeberschriftImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (FinancePressedButton = FinanceItemTitleClose) then
  begin
    RestoreFinanceReleasedItem(FinanceItemTitleClose);
    UeberschriftImage.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if HitTestFinanceItem(Word(X), Word(Y), FinanceItemTitleClose) <> 0 then
      FinanceMenuForm.CloseFinanceWindow;
  end;
  if (FinancePressedButton = FinanceItemTitleDrag) and (FinanceTitleDoubleClick = 0) then
{$IFDEF PLUS}
    TControl(MAP.FinanceMenuFormPtr).Height := (FinanceItemBounds^[FinanceItemWindow].Bottom + 1) * UIScale;
{$ELSE}
    TControl(MAP.FinanceMenuFormPtr).Height := FinanceItemBounds^[FinanceItemWindow].Bottom + 1;
{$ENDIF}
  FinancePressedButton := 0;
end;

{ ADDRESS: ENGLISH 0x000f09f7 }
{ ADDRESS: ERWEITERT 0x000f09f7 }
{ ADDRESS: MAIN 0x000e09f7 }
procedure TGeldmenuform.MenuImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ItemIndex: ShortInt;
begin
  if Button = mbLeft then
    if FinanceMenuButton.HandleMouseDown(X, Y, MenuImage) then
      MenuImage.Refresh
    else if HitTestFinanceItem(Word(X), Word(Y), FinanceItemMenuClose) <> 0 then
    begin
      FinancePressedButton := FinanceItemMenuClose;
      DrawFinancePressedItem(FinanceItemMenuClose);
      MenuImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else
      for ItemIndex := FinanceItemFirstModeButton to FinanceItemLastModeButton do
        if HitTestFinanceItem(Word(X), Word(Y), ItemIndex) <> 0 then
          if FinanceModeTables.ModeByItem[ItemIndex] <> FinanceViewMode then
          begin
            SetFinanceViewMode(FinanceModeTables.ModeByItem[ItemIndex]);
            PlaySoundEffect(SoundButtonMid);
          end;
end;

{ ADDRESS: ENGLISH 0x000f0ad5 }
{ ADDRESS: ERWEITERT 0x000f0ad5 }
{ ADDRESS: MAIN 0x000e0ad5 }
procedure TGeldmenuform.MenuImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  UnusedFrameWord: Integer;
begin
end;

{ ADDRESS: ENGLISH 0x000f0add }
{ ADDRESS: ERWEITERT 0x000f0add }
{ ADDRESS: MAIN 0x000e0add }
procedure TGeldmenuform.MenuImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if FinanceMenuButton.HandleMouseUp(X, Y, MenuImage) then
      MenuImage.Refresh
    else if FinancePressedButton = FinanceItemMenuClose then
    begin
      RestoreFinanceReleasedItem(FinanceItemMenuClose);
      MenuImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if HitTestFinanceItem(Word(X), Word(Y), FinanceItemMenuClose) <> 0 then
        FinanceMenuForm.CloseFinanceWindow;
    end;
    FinancePressedButton := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x000f0b76 }
{ ADDRESS: ERWEITERT 0x000f0b76 }
{ ADDRESS: MAIN 0x000e0b76 }
function TGeldmenuform.SelectFinanceItemImage(ItemIndex: ShortInt): Pointer;
begin
  if (ItemIndex >= 17) and (ItemIndex <= FinanceItemBoundsCount - 1) then
    SelectFinanceItemImage := Pointer(BildImage)
  else if (ItemIndex >= 8) and (ItemIndex <= 16) then
    SelectFinanceItemImage := Pointer(MenuImage)
  else if (ItemIndex >= 4) and (ItemIndex <= 7) then
    SelectFinanceItemImage := Pointer(UeberschriftImage);
end;

{ ADDRESS: ENGLISH 0x000f0be5 }
{ ADDRESS: ERWEITERT 0x000f0be5 }
{ ADDRESS: MAIN 0x000e0be5 }
function TGeldmenuform.SelectBitmap(ItemIndex: ShortInt): Graphics.TBitmap;
begin
  if (ItemIndex >= FinanceItemBodyBackground) and (ItemIndex <= FinanceItemBoundsCount - 1) then
  begin
    case FinanceViewMode of
      FinanceViewAccounts: SelectBitmap := FinanceBitmaps[FinanceMode0Bitmap];
      FinanceViewBalance: SelectBitmap := FinanceBitmaps[FinanceMode1Bitmap];
    else
      SelectBitmap := FinanceBitmaps[FinanceOtherModeBitmap];
    end;
    Exit;
  end;
  if (ItemIndex >= FinanceItemMenuBackground) and (ItemIndex <= FinanceItemMenuCloseText) then
    SelectBitmap := FinanceBitmaps[FinanceMenuBitmap]
  else if (ItemIndex >= FinanceItemHeadingBackground) and (ItemIndex <= FinanceItemHeadingText) then
    SelectBitmap := FinanceBitmaps[FinanceHeadingBitmap];
end;

{ ADDRESS: ENGLISH 0x000f0c8b }
{ ADDRESS: ERWEITERT 0x000f0c8b }
{ ADDRESS: MAIN 0x000e0c8b }
function TGeldmenuform.GetFinanceItemImageDC(ItemIndex: Byte): HDC;
begin
{$IFDEF PLUS}
  GetFinanceItemImageDC := LogicalCanvas(TImage(SelectFinanceItemImage(ItemIndex))).Handle;
{$ELSE}
  GetFinanceItemImageDC := TImage(SelectFinanceItemImage(ItemIndex)).Canvas.Handle;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000f0cbd }
{ ADDRESS: ERWEITERT 0x000f0cbd }
{ ADDRESS: MAIN 0x000e0cbd }
function TGeldmenuform.GetFinanceItemBackgroundDC(ItemIndex: Byte): HDC;
begin
  GetFinanceItemBackgroundDC := SelectBitmap(ItemIndex).Canvas.Handle;
end;

{ ADDRESS: ENGLISH 0x000f0cef }
{ ADDRESS: ERWEITERT 0x000f0cef }
{ ADDRESS: MAIN 0x000e0cef }
procedure TGeldmenuform.RestoreFinanceItemBackground(ItemIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := GetFinanceItemBackgroundDC(ItemIndex);
  DestinationDC := GetFinanceItemImageDC(ItemIndex);
  WinProcs.BitBlt(DestinationDC, FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top,
    FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1,
    FinanceItemBounds^[ItemIndex].Bottom - FinanceItemBounds^[ItemIndex].Top + 1, SourceDC,
    FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x000f0dea }
{ ADDRESS: ERWEITERT 0x000f0dea }
{ ADDRESS: MAIN 0x000e0dea }
procedure TGeldmenuform.DrawFinanceText(ItemIndex, Style: ShortInt; Text: string);
var
  Image: Pointer;
begin
  case Style of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    FinanceStyleRightRedraw, FinanceStyleAlertRightRedraw,
      FinanceStyleCenterRedraw, FinanceStyleLeftRedraw: RestoreFinanceItemBackground(ItemIndex);
  end;
  Image := SelectFinanceItemImage(ItemIndex);
  case Style of
    FinanceStyleLeft, FinanceStyleLeftRedraw:
      GFX.DrawBitmapText(Image, GFX.FontBody, FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top,
        FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1, 0, TextAlignLeft, Text);
    FinanceStyleCenter, FinanceStyleCenterRedraw, FinanceStyleCenterReleased:
      GFX.DrawBitmapText(Image, GFX.FontBody, FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top,
        FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1, 0, TextAlignCenter, Text);
    FinanceStyleTitleCenter:
      GFX.DrawBitmapText(Image, GFX.FontTitle, FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top,
        FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1, 0, TextAlignCenter, Text);
    FinanceStyleRight, FinanceStyleRightRedraw:
      GFX.DrawBitmapText(Image, GFX.FontBody, FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top,
        FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1, 0, TextAlignRight, Text);
    FinanceStyleAlertRightRedraw:
      GFX.DrawBitmapText(Image, GFX.FontAlert, FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top,
        FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1, 0, TextAlignRight, Text);
    FinanceStyleCenterPressed:
      GFX.DrawBitmapText(Image, GFX.FontBody, FinanceItemBounds^[ItemIndex].Left + 1, FinanceItemBounds^[ItemIndex].Top + 1,
        FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1, 0, TextAlignCenter, Text);
  end;
end;

{ ADDRESS: ENGLISH 0x000f1100 }
{ ADDRESS: ERWEITERT 0x000f1100 }
{ ADDRESS: MAIN 0x000e1100 }
procedure TGeldmenuform.RestoreFinanceReleasedItem(ItemIndex: Byte);
begin
  RestoreFinanceItemBackground(ItemIndex);
  case ItemIndex of
    FinanceItemTakeLoan:
      DrawFinanceText(FinanceTakeLoanLabelIndex, FinanceStyleCenterReleased,
        FinanceWindowLabels^[FinanceTakeLoanLabelIndex]);
    FinanceItemRepayLoan:
      DrawFinanceText(FinanceRepayLoanLabelIndex, FinanceStyleCenterReleased,
        FinanceWindowLabels^[FinanceRepayLoanLabelIndex]);
    FinanceItemMenuClose:
      DrawFinanceText(FinanceItemMenuCloseText, FinanceStyleCenterReleased,
        FinanceCloseLabelBank^.CloseLabel);
  end;
end;

{ ADDRESS: ENGLISH 0x000f1178 }
{ ADDRESS: ERWEITERT 0x000f1178 }
{ ADDRESS: MAIN 0x000e1178 }
procedure TGeldmenuform.DrawFinancePressedItem(ItemIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
  DestinationDC := GetFinanceItemImageDC(Byte(ItemIndex));
  case ItemIndex of
    FinanceItemTitleClose: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
    FinanceItemTakeLoan, FinanceItemRepayLoan: SourceDC := FinanceBitmaps[FinancePressedLoanBitmap].Canvas.Handle;
    { kept: these label orders are the native compare order; sorting the labels changes the generated code. }
    FinanceItemLessAdvertising, FinanceItemNextRenovation:
      SourceDC := FinanceBitmaps[FinancePressedAdvertisingBitmap].Canvas.Handle;
    FinanceItemMoreAdvertising, FinanceItemPrevRenovation:
      SourceDC := FinanceBitmaps[FinancePressedRenovationBitmap].Canvas.Handle;
    FinanceItemMenuClose: SourceDC := FinanceBitmaps[FinancePressedCloseBitmap].Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, FinanceItemBounds^[ItemIndex].Left, FinanceItemBounds^[ItemIndex].Top,
    FinanceItemBounds^[ItemIndex].Right - FinanceItemBounds^[ItemIndex].Left + 1,
    FinanceItemBounds^[ItemIndex].Bottom - FinanceItemBounds^[ItemIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case ItemIndex of
    FinanceItemTakeLoan:
      DrawFinanceText(FinanceTakeLoanLabelIndex, FinanceStyleCenterPressed,
        FinanceWindowLabels^[FinanceTakeLoanLabelIndex]);
    FinanceItemRepayLoan:
      DrawFinanceText(FinanceRepayLoanLabelIndex, FinanceStyleCenterPressed,
        FinanceWindowLabels^[FinanceRepayLoanLabelIndex]);
    FinanceItemMenuClose:
      DrawFinanceText(FinanceItemMenuCloseText, FinanceStyleCenterPressed,
        FinanceCloseLabelBank^.CloseLabel);
  end;
end;

{ ADDRESS: ENGLISH 0x000f1345 }
{ ADDRESS: ERWEITERT 0x000f1345 }
{ ADDRESS: MAIN 0x000e1345 }
function TGeldmenuform.SumRecentFinanceHistory(SeriesIndex: Byte): LongInt;
const
  RecentSampleLimit = 12;
var
  SampleIndex: Byte;
  UnusedFrameByte: Byte;
  Total: LongInt;
begin
  with FinanceHistoryGraphs^[FinanceViewGuests] do
  begin
    Total := 0;
    for SampleIndex := 1 to Byte(GFX.MinInt32(LongInt(Count), RecentSampleLimit)) do
      Total := Total + Rows[(Count + First - SampleIndex) mod HistorySampleCapacity, SeriesIndex];
  end;
  SumRecentFinanceHistory := Total;
end;

{ ADDRESS: ENGLISH 0x000f13f1 }
{ ADDRESS: ERWEITERT 0x000f13f1 }
{ ADDRESS: MAIN 0x000e13f1 }
function TGeldmenuform.GetFinanceAccountValue(AccountIndex: ShortInt): LongInt;
begin
  GetFinanceAccountValue := FinanceAccountValues[AccountIndex];
end;

{$IFDEF PLUS}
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
  with FinanceMenuForm do
  begin
    FinanceAccountValues := LanFinanceAccounts[ActiveCompany];
    RefreshFinanceTotalsIfVisible;
  end;
end;

procedure CopyLanFinanceAccounts(var Company1, Company2: TFinanceAccountValues);
begin
  Company1 := LanFinanceAccounts[1];
  Company2 := LanFinanceAccounts[2];
end;

procedure ApplyLanFinanceAccounts(const Company1, Company2: TFinanceAccountValues);
begin
  LanFinanceAccounts[1] := Company1;
  LanFinanceAccounts[2] := Company2;
  SelectLanFinanceCompany;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000f1419 }
{ ADDRESS: ERWEITERT 0x000f1419 }
{ ADDRESS: MAIN 0x000e1419 }
procedure TGeldmenuform.AddFinanceAccountValue(AccountIndex: ShortInt; Amount: LongInt
  {$IFDEF PLUS}; Actor: Byte{$ENDIF});
begin
{$IFDEF PLUS}
  if LanMatch then
  begin
    if Actor = 0 then Actor := ActiveCompany;
    Inc(LanFinanceAccounts[Actor][AccountIndex], Amount);
    if (Actor = ActiveCompany) and not GFX.ActsForGuest then
      FinanceAccountValues[AccountIndex] := LanFinanceAccounts[Actor][AccountIndex];
    Exit;
  end;
{$ENDIF}
  FinanceAccountValues[AccountIndex] := FinanceAccountValues[AccountIndex] + Amount;
end;

{ ADDRESS: ENGLISH 0x000f1452 }
{ ADDRESS: ERWEITERT 0x000f1452 }
{ ADDRESS: MAIN 0x000e1452 }
procedure TGeldmenuform.RefreshFinanceAccountTotals;
var
  AccountIndex: ShortInt;
begin
  FinanceAccountValues[FinanceAccountPeriodTotal] := 0;
  for AccountIndex := FinanceAccountPeriodFirst to FinanceAccountPeriodLast do
    FinanceAccountValues[FinanceAccountPeriodTotal] :=
      FinanceAccountValues[AccountIndex] + FinanceAccountValues[FinanceAccountPeriodTotal];
  RefreshFinanceAccountSummary;
  RedrawFinanceWindow;
end;

{ ADDRESS: ENGLISH 0x000f14b4 }
{ ADDRESS: ERWEITERT 0x000f14b4 }
{ ADDRESS: MAIN 0x000e14b4 }
procedure TGeldmenuform.DrawFinanceGraphPoint(ColorIndex: Byte; X, Y: Word);
var
  DestinationDC, SourceDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(BildImage).Handle;
{$ELSE}
  DestinationDC := BildImage.Canvas.Handle;
{$ENDIF}
  SourceDC := FinanceBitmaps[FinanceGraphColorsBitmap].Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, X, Y, 2, 2, SourceDC, (ColorIndex - 1) * 2, 0, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x000f151b }
{ ADDRESS: ERWEITERT 0x000f151b }
{ ADDRESS: MAIN 0x000e151b }
procedure TGeldmenuform.DrawFinanceGraphLine(ColorIndex: Byte; X1, Y1, X2, Y2: Integer);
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
    DrawFinanceGraphPoint(ColorIndex, X1, Y1);
    for Coordinate := Y1 + 1 to Y2 do
    begin
      Interpolated := Interpolated + Step;
      DrawFinanceGraphPoint(ColorIndex, Round(Interpolated), Coordinate);
    end;
  end
  else
  begin
    Delta := Y2 - Y1;
    Step := Delta / (X2 - X1);
    Interpolated := Y1;
    DrawFinanceGraphPoint(ColorIndex, X1, Y1);
    for Coordinate := X1 + 1 to X2 do
    begin
      Interpolated := Interpolated + Step;
      DrawFinanceGraphPoint(ColorIndex, Coordinate, Round(Interpolated));
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x000f16b7 }
{ ADDRESS: ERWEITERT 0x000f16b7 }
{ ADDRESS: MAIN 0x000e16b7 }
procedure TGeldmenuform.DrawFinanceHistoryGraphs;
type
  TFinanceGraphColors = array[-3..8] of Byte;
var
  Scale, Origin, Span, Bottom, Top: Double;
  Width, Series, Sample: LongInt;
  Colors: TFinanceGraphColors absolute DATEN.EndingFinanceColorState;
begin
  case FinanceViewMode of
    FinanceViewCashBalance..FinanceViewRatings:
      with FinanceHistoryGraphs^[ShortInt(FinanceViewMode)] do
      begin
        Span := MaxValue div 2 - MinValue div 2;
        if Span <> 0 then
        begin
          Bottom := Integer(FinanceItemBounds^[FinanceItemGraphArea].Bottom) - 1;
          Top := Integer(FinanceItemBounds^[FinanceItemGraphArea].Top);
          Scale := (Top - Bottom) / Span / 2;
          Origin := (MaxValue * Bottom - MinValue * Top) / Span / 2;
          Width := Integer(FinanceItemBounds^[FinanceItemGraphArea].Right) - 1 -
            Integer(FinanceItemBounds^[FinanceItemGraphArea].Left);
          for Series := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] downto 1 do
            for Sample := 1 to Count - 1 do
              DrawFinanceGraphLine(Colors[Series],
                Integer(FinanceItemBounds^[FinanceItemGraphArea].Left) + (Sample - 1) * Width div (Count - 1),
                Round(Rows[(First + Sample - 1) mod HistorySampleCapacity, Series] * Scale + Origin),
                Integer(FinanceItemBounds^[FinanceItemGraphArea].Left) + Sample * Width div (Count - 1),
                Round(Rows[(First + Sample) mod HistorySampleCapacity, Series] * Scale + Origin));
        end;
        DrawFinanceText(FinanceItemGraphStartDate, FinanceStyleLeft,
          GFX.PCalendarState(MAP.GameCalendar)^.GetEarlierMonthName(120) + ' ' +
            GFX.PCalendarState(MAP.GameCalendar)^.FormatEarlierYear(10));
        DrawFinanceText(FinanceItemGraphEndDate, FinanceStyleRight,
          GFX.PCalendarState(MAP.GameCalendar)^.GetMonthName + ' ' +
            GFX.PCalendarState(MAP.GameCalendar)^.FormatYear);
        case FinanceViewMode of
          FinanceViewCashBalance, FinanceViewNetWorth:
            begin
              DrawFinanceText(FinanceItemGraphMaxLabel, FinanceStyleLeft, GFX.FormatScaledInteger(MaxValue) + '_' +
                  MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
              DrawFinanceText(FinanceItemGraphMidLabel, FinanceStyleLeft,
                GFX.FormatScaledInteger((MaxValue + MinValue) div 2) + '_' +
                  MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
              DrawFinanceText(FinanceItemGraphMinLabel, FinanceStyleLeft, GFX.FormatScaledInteger(MinValue) + '_' +
                  MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
            end;
          FinanceViewGuests, FinanceViewRatings:
            begin
              DrawFinanceText(FinanceItemGraphMaxLabel, FinanceStyleRight, IntToStr(MaxValue));
              DrawFinanceText(FinanceItemGraphMidLabel, FinanceStyleRight, IntToStr((MaxValue + MinValue) div 2));
              DrawFinanceText(FinanceItemGraphMinLabel, FinanceStyleRight, IntToStr(MinValue));
            end;
        end;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x000f1ba5 }
{ ADDRESS: ERWEITERT 0x000f1ba5 }
{ ADDRESS: MAIN 0x000e1ba5 }
procedure TGeldmenuform.HideFinanceValueControls;
begin
  case FinanceViewMode of
    FinanceViewAccounts: ;
    FinanceViewBalance:
      begin
        if FinanceValueToggle.Enabled <> 0 then
          FinanceValueToggle.Disable(BildImage, FinanceBitmaps[FinanceMode1Bitmap]);
        if FinancePrimaryCaption.Enabled <> 0 then
          FinancePrimaryCaption.Disable(BildImage, FinanceBitmaps[FinanceMode1Bitmap]);
        if FinanceSecondaryCaption.Enabled <> 0 then
          FinanceSecondaryCaption.Disable(BildImage, FinanceBitmaps[FinanceMode1Bitmap]);
        if FinanceValueCaption.Enabled <> 0 then
          FinanceValueCaption.Disable(BildImage, FinanceBitmaps[FinanceMode1Bitmap]);
      end;
  else
    if FinanceValueToggle.Enabled <> 0 then
      FinanceValueToggle.Disable(BildImage, FinanceBitmaps[FinanceOtherModeBitmap]);
    if FinancePrimaryCaption.Enabled <> 0 then
      FinancePrimaryCaption.Disable(BildImage, FinanceBitmaps[FinanceOtherModeBitmap]);
    if FinanceSecondaryCaption.Enabled <> 0 then
      FinanceSecondaryCaption.Disable(BildImage, FinanceBitmaps[FinanceOtherModeBitmap]);
    if FinanceValueCaption.Enabled <> 0 then
      FinanceValueCaption.Disable(BildImage, FinanceBitmaps[FinanceOtherModeBitmap]);
  end;
end;

{ ADDRESS: ENGLISH 0x000f1d1f }
{ ADDRESS: ERWEITERT 0x000f1d1f }
{ ADDRESS: MAIN 0x000e1d1f }
procedure TGeldmenuform.RefreshFinanceValueCaptions;
const
  ToggleSizeCheck = 1 div Ord(SizeOf(TFinanceValueToggle) = 280 + ControlExtraBytes);
begin
  { kept: a one-label case; an if test changes the generated code. }
  case FinanceViewMode of
    FinanceViewAccounts:
      begin
        if FinanceValueToggle.Enabled = 0 then
          FinanceValueToggle.Enable(BildImage);
        FinanceValueToggle.RestoreBackground(BildImage, FinanceBitmaps[FinanceMode0Bitmap]);
        FinanceValueToggle.Draw(BildImage);
        if FinancePrimaryCaption.Enabled = 0 then
          FinancePrimaryCaption.Enable(BildImage);
        FinancePrimaryCaption.RestoreBackground(BildImage, FinanceBitmaps[FinanceMode0Bitmap]);
        FinancePrimaryCaption.Draw(BildImage);
        if FinanceSecondaryCaption.Enabled = 0 then
          FinanceSecondaryCaption.Enable(BildImage);
        FinanceSecondaryCaption.RestoreBackground(BildImage, FinanceBitmaps[FinanceMode0Bitmap]);
        FinanceSecondaryCaption.Draw(BildImage);
        FinanceValueCaption.Text := GFX.FormatScaledInteger(ABRECHNE.ComputeSelectedPropertyValueCharge) + '_' +
          MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency];
        if FinanceValueCaption.Enabled = 0 then
          FinanceValueCaption.Enable(BildImage);
        FinanceValueCaption.RestoreBackground(BildImage, FinanceBitmaps[FinanceMode0Bitmap]);
        FinanceValueCaption.Draw(BildImage);
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x000f1eeb }
{ ADDRESS: ERWEITERT 0x000f1eeb }
{ ADDRESS: MAIN 0x000e1eeb }
procedure TGeldmenuform.RedrawFinanceWindow;
begin
  HideFinanceValueControls;
  RestoreFinanceItemBackground(FinanceItemBodyBackground);
  DrawFinanceViewLabels;
  DrawFinanceAccountValues;
  DrawFinanceHistoryGraphs;
  RefreshFinanceValueCaptions;
  BildImage.Refresh;
end;

{ ADDRESS: ENGLISH 0x000f1f3f }
{ ADDRESS: ERWEITERT 0x000f1f3f }
{ ADDRESS: MAIN 0x000e1f3f }
procedure TGeldmenuform.DrawFinanceHeading;
begin
  RestoreFinanceItemBackground(FinanceItemHeadingBackground);
  DrawFinanceText(FinanceItemHeadingText, FinanceStyleTitleCenter,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionFinanceHeading]);
  BildImage.Refresh;
end;

{ ADDRESS: ENGLISH 0x000f1f79 }
{ ADDRESS: ERWEITERT 0x000f1f79 }
{ ADDRESS: MAIN 0x000e1f79 }
procedure TGeldmenuform.DrawFinanceMenuSelection;
var
  SourceDC, DestinationDC: HDC;
  SelectedItemIndex: ShortInt;
begin
  RestoreFinanceItemBackground(FinanceItemMenuBackground);
  SourceDC := FinanceBitmaps[FinancePressedMenuBitmap].Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(MenuImage).Handle;
{$ELSE}
  DestinationDC := MenuImage.Canvas.Handle;
{$ENDIF}
  SelectedItemIndex := FinanceModeTables.SelectedItem[ShortInt(FinanceViewMode)];
  WinProcs.BitBlt(DestinationDC, FinanceItemBounds^[SelectedItemIndex].Left, FinanceItemBounds^[SelectedItemIndex].Top,
    FinanceItemBounds^[SelectedItemIndex].Right - FinanceItemBounds^[SelectedItemIndex].Left + 1,
    FinanceItemBounds^[SelectedItemIndex].Bottom - FinanceItemBounds^[SelectedItemIndex].Top + 1,
    SourceDC, FinanceItemBounds^[SelectedItemIndex].Left - FinanceItemBounds^[FinanceItemFirstModeButton].Left,
    FinanceItemBounds^[SelectedItemIndex].Top - FinanceItemBounds^[FinanceItemFirstModeButton].Top, SRCCOPY);
  RestoreFinanceReleasedItem(FinanceItemMenuClose);
  FinanceMenuButton.Draw(MenuImage);
  MenuImage.Repaint;
end;

{ ADDRESS: ENGLISH 0x000f20e7 }
{ ADDRESS: ERWEITERT 0x000f20e7 }
{ ADDRESS: MAIN 0x000e20e7 }
procedure TGeldmenuform.SetFinanceViewMode(Mode: Byte);
begin
  FinanceViewMode := Mode;
  RedrawFinanceWindow;
  DrawFinanceMenuSelection;
end;

{ ADDRESS: ENGLISH 0x000f210a }
{ ADDRESS: ERWEITERT 0x000f210a }
{ ADDRESS: MAIN 0x000e210a }
procedure TGeldmenuform.RecordFinanceHistorySample;
var
  ActorIndex: Byte;
begin
  with FinanceHistoryGraphs^[FinanceViewCashBalance] do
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
  with FinanceHistoryGraphs^[FinanceViewNetWorth] do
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
  with FinanceHistoryGraphs^[FinanceViewGuests] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
    begin
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := WORLDOBJ.GetActorGuestCount(ActorIndex);
      MaxValue := ((GFX.MaxInt32(Rows[(First + Count) mod HistorySampleCapacity, ActorIndex], MaxValue) + 1) div 2) * 2;
    end;
    if Count < HistorySampleCapacity then
      Inc(Count)
    else
      First := (First + 1) mod HistorySampleCapacity;
  end;
  with FinanceHistoryGraphs^[FinanceViewRatings] do
  begin
    for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
      Rows[(First + Count) mod HistorySampleCapacity, ActorIndex] := MAP.ActorStatusPtr^.Ratings[ActorIndex];
    if Count < HistorySampleCapacity then
      Inc(Count)
    else
      First := (First + 1) mod HistorySampleCapacity;
  end;
end;

{ ADDRESS: ENGLISH 0x000f2617 }
{ ADDRESS: ERWEITERT 0x000f2617 }
{ ADDRESS: MAIN 0x000e2617 }
procedure TGeldmenuform.RefreshFinanceTotalsIfVisible;
var
  UnusedFrameWord: Word;
begin
{$IFDEF PLUS}
  if GFX.ActsForGuest then Exit;
{$ENDIF}
  if Height > 0 then
    RefreshFinanceAccountTotals;
end;

{ ADDRESS: ENGLISH 0x000f2630 }
{ ADDRESS: ERWEITERT 0x000f2630 }
{ ADDRESS: MAIN 0x000e2630 }
procedure TGeldmenuform.RefreshFinanceSelection;
var
  UnusedFrameWord: Word;
begin
  if Height > 0 then
    RefreshFinanceAccountTotals;
  DrawFinanceMenuSelection;
end;

{ ADDRESS: ENGLISH 0x000f2653 }
{ ADDRESS: ERWEITERT 0x000f2653 }
{ ADDRESS: MAIN 0x000e2653 }
procedure TGeldmenuform.ClearFinanceAccountValues;
var
  PreviousIndex, CurrentIndex: ShortInt;
begin
{$IFDEF PLUS}
  FillChar(LanFinanceAccounts, SizeOf(LanFinanceAccounts), 0);
{$ENDIF}
  PreviousIndex := FinanceAccountArrayLow;
  CurrentIndex := FinanceAccountPeriodFirst;
  while PreviousIndex <= FinanceAccountPreviousTotal do
  begin
    FinanceAccountValues[PreviousIndex] := 0;
    FinanceAccountValues[CurrentIndex] := 0;
    Inc(PreviousIndex);
    Inc(CurrentIndex);
  end;
end;

{ ADDRESS: ENGLISH 0x000f269d }
{ ADDRESS: ERWEITERT 0x000f269d }
{ ADDRESS: MAIN 0x000e269d }
procedure TGeldmenuform.RollFinanceAccountValues;
var
  PreviousIndex, CurrentIndex: ShortInt;
{$IFDEF PLUS}
  Company: Byte;
{$ENDIF}
begin
{$IFDEF PLUS}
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
  RefreshFinanceAccountTotals;
  PreviousIndex := FinanceAccountArrayLow;
  CurrentIndex := FinanceAccountPeriodFirst;
  while PreviousIndex <= FinanceAccountPreviousTotal do
  begin
    FinanceAccountValues[PreviousIndex] := FinanceAccountValues[CurrentIndex];
    FinanceAccountValues[CurrentIndex] := 0;
    Inc(PreviousIndex);
    Inc(CurrentIndex);
  end;
  RefreshFinanceTotalsIfVisible;
end;

{ ADDRESS: ENGLISH 0x000f270f }
{ ADDRESS: ERWEITERT 0x000f270f }
{ ADDRESS: MAIN 0x000e270f }
procedure TGeldmenuform.DrawFinanceAccountValues;
const
{$IFNDEF WIN32}
  RenovationStorageSizeCheck = 1 div Ord(SizeOf(DATEN.PadData1200_00CA) = 128);
{$ENDIF}
  AdvertisingCaptionSizeCheck = 1 div Ord(SizeOf(MAP.TAdvertisingCaptions) = 168);
  RenovationCaptionSizeCheck = 1 div Ord(SizeOf(MAP.TRenovationCaptions) = 126);
var
  ItemIndex: ShortInt;
begin
  case FinanceViewMode of
    FinanceViewAccounts:
      begin
        DrawFinanceText(FinanceItemAdvertisingLevel, FinanceStyleCenterRedraw,
          MAP.WindowUiState.AdvertisingCaptionsPtr^[MAP.ActorStatusPtr^.AdvertisingLevels[ActiveCompany]]);
        DrawFinanceText(FinanceItemAdvertisingCost, FinanceStyleRightRedraw,
          GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(ActiveCompany)) + ' ' +
            MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
        DrawFinanceText(FinanceItemRenovationPeriod, FinanceStyleCenterRedraw,
          MAP.WindowUiState.RenovationCaptionsPtr^[DATEN.RenovationPeriods[ActiveCompany - 1]]);
        for ItemIndex := FinanceAccountBalance to FinanceAccountNet do
          if FinanceAccountValues[ItemIndex] >= 0 then
            DrawFinanceText(ItemIndex, FinanceStyleRightRedraw,
              GFX.FormatScaledInteger(FinanceAccountValues[ItemIndex]))
          else
            DrawFinanceText(ItemIndex, FinanceStyleAlertRightRedraw,
              GFX.FormatScaledInteger(FinanceAccountValues[ItemIndex]));
      end;
    FinanceViewBalance:
      for ItemIndex := FinanceAccountArrayLow to FinanceAccountNet do
        if FinanceAccountValues[ItemIndex] >= 0 then
          DrawFinanceText(ItemIndex, FinanceStyleRightRedraw,
            GFX.FormatScaledInteger(FinanceAccountValues[ItemIndex]))
        else
          DrawFinanceText(ItemIndex, FinanceStyleAlertRightRedraw,
            GFX.FormatScaledInteger(FinanceAccountValues[ItemIndex]));
  end;
end;

{$IFDEF PLUS}
{ Label the bottom-left net-balance row (Balance - Loan) aligned with rows 51 and 52. }
procedure TGeldmenuform.DrawFinanceNetLabel;
var
  BalanceLabel, NetLabel: string;
begin
  BalanceLabel := FinanceWindowLabels^[51];
  if MAP.LocaleMode = MAP.LocaleGerman then NetLabel := 'Gesamt' else NetLabel := 'Total';
  if (Length(BalanceLabel) > 0) and (BalanceLabel[Length(BalanceLabel)] = ':') then
    NetLabel := NetLabel + ':';
  GFX.DrawBitmapText(SelectFinanceItemImage(51), GFX.FontBody, FinanceItemBounds^[51].Left,
    FinanceItemBounds^[FinanceAccountNet].Top,
    FinanceItemBounds^[51].Right - FinanceItemBounds^[51].Left + 1, 0, TextAlignLeft, NetLabel);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000f28d3 }
{ ADDRESS: ERWEITERT 0x000f28d3 }
{ ADDRESS: MAIN 0x000e28d3 }
procedure TGeldmenuform.DrawFinanceViewLabels;
const
  WindowLabelsSizeCheck = 1 div Ord(SizeOf(TFinanceWindowLabels) = 6400);
  ContextHintRowsSizeCheck = 1 div Ord(SizeOf(DATEN.TContextHintRows) = 1085);
var
  ItemIndex: ShortInt;
begin
  case ShortInt(FinanceViewMode) of
    FinanceViewAccounts:
      begin
        { The one-pass loops are kept: plain statements change the generated code. }
        for ItemIndex := 28 to 28 do
          DrawFinanceText(ItemIndex, FinanceStyleLeft, FinanceWindowLabels^[ItemIndex]);
        for ItemIndex := 30 to 30 do
          DrawFinanceText(ItemIndex, FinanceStyleLeft, FinanceWindowLabels^[ItemIndex]);
        for ItemIndex := 29 to 29 do
          DrawFinanceText(ItemIndex, FinanceStyleLeft, FinanceWindowLabels^[ItemIndex]);
        for ItemIndex := 51 to FinanceLastLabelIndex do
          DrawFinanceText(ItemIndex, FinanceStyleLeft, FinanceWindowLabels^[ItemIndex]);
{$IFDEF PLUS}
        DrawFinanceNetLabel;
{$ENDIF}
        for ItemIndex := 79 to 81 do
          DrawFinanceText(ItemIndex, FinanceStyleLeft,
            MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
        for ItemIndex := FinanceTakeLoanLabelIndex to FinanceRepayLoanLabelIndex do
          DrawFinanceText(ItemIndex, FinanceStyleCenter, FinanceWindowLabels^[ItemIndex]);
      end;
    FinanceViewBalance:
      begin
        for ItemIndex := 34 to FinanceLastLabelIndex do
          DrawFinanceText(ItemIndex, FinanceStyleLeft, FinanceWindowLabels^[ItemIndex]);
{$IFDEF PLUS}
        DrawFinanceNetLabel;
{$ENDIF}
        for ItemIndex := 53 to 81 do
          DrawFinanceText(ItemIndex, FinanceStyleLeft,
            MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency]);
      end;
    FinanceViewCashBalance, FinanceViewNetWorth, FinanceViewGuests, FinanceViewRatings:
      DrawFinanceText(FinanceItemGraphTitle, FinanceStyleCenter,
        DATEN.PContextHintRows(MAP.ContextHints)^[FinanceModeNameIndices[ShortInt(FinanceViewMode)]]);
  end;
end;

{ ADDRESS: ENGLISH 0x000f2ab8 }
{ ADDRESS: ERWEITERT 0x000f2ab8 }
{ ADDRESS: MAIN 0x000e2ab8 }
procedure TGeldmenuform.RefreshFinanceAccountSummary;
begin
  FinanceAccountValues[FinanceAccountBalance] := WORLDOBJ.GetActorBalance(ActiveCompany);
  FinanceAccountValues[FinanceAccountLoan] := -WORLDOBJ.GetActorLoanBalance(ActiveCompany);
  FinanceAccountValues[FinanceAccountNet] := WORLDOBJ.GetActorBalance(ActiveCompany) -
    WORLDOBJ.GetActorLoanBalance(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x000f2b11 }
{ ADDRESS: ERWEITERT 0x000f2b11 }
{ ADDRESS: MAIN 0x000e2b11 }
procedure TGeldmenuform.OpenFinanceView(Mode: Byte);
begin
  if Mode <> FinanceViewMode then
    SetFinanceViewMode(Mode);
  ShowFinanceWindow;
end;

{ ADDRESS: ENGLISH 0x000f2b3a }
{ ADDRESS: ERWEITERT 0x000f2b3a }
{ ADDRESS: MAIN 0x000e2b3a }
procedure TGeldmenuform.ShowFinanceWindow;
begin
  INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).HideInfoBox;
  Enabled := True;
  FinanceSavedMainMenuItemIndex := MAP.MainMenuItemIndex;
  FinancePressedButton := FinanceItemBodyBackground;
  RefreshFinanceAccountTotals;
  BringToFront;
{$IFDEF PLUS}
  Height := (FinanceItemBounds^[FinanceItemWindow].Bottom + 1) * UIScale;
  RaiseGamePanel(Self, TControl(MAP.MainScreenFormPtr));
{$ELSE}
  Height := FinanceItemBounds^[FinanceItemWindow].Bottom - 1;
{$ENDIF}
  PlaySoundEffect(SoundWindowOpen);
  if FinanceViewMode = FinanceViewBalance then
    PlaySoundEffect(SoundPayment)
  else
    PlaySoundEffect(SoundWindowOpen);
end;

{ ADDRESS: ENGLISH 0x000f2bb4 }
{ ADDRESS: ERWEITERT 0x000f2bb4 }
{ ADDRESS: MAIN 0x000e2bb4 }
procedure TGeldmenuform.CloseFinanceWindow;
begin
  PlaySoundEffect(SoundWindowClose);
  DeactivateModeButton(ModeButtonFinances);
  Height := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: ENGLISH 0x000f2bfa }
{ ADDRESS: ERWEITERT 0x000f2bfa }
{ ADDRESS: MAIN 0x000e2bfa }
procedure TGeldmenuform.LoadFinanceWindowData;
var
  ItemIndex, CoordinateIndex: ShortInt;
  InputFile: System.Text;
  LineText: string;
begin
  {$I-}
  System.Assign(InputFile, MAP.TextDirectory + 'Geldmenu.txt');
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
    FinanceWindowLabels^[ItemIndex] := LineText;
  end;
  ReadLn(InputFile, LineText);
  FinanceCloseLabelBank^.CloseLabel := LineText;
  System.Close(InputFile);
  System.Assign(InputFile, MAP.GameDataDirectory + 'Geldmenu.dat');
  Reset(InputFile);
  for ItemIndex := 0 to FinanceItemBoundsCount - 1 do
  begin
    if not Eof(InputFile) then
      ReadLn(InputFile)
    else
      Halt(0);
    for CoordinateIndex := 0 to 3 do
      Read(InputFile, FinanceItemBounds^[ItemIndex].Coordinates[CoordinateIndex]);
  end;
  System.Close(InputFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000f2e6c }
{ ADDRESS: ERWEITERT 0x000f2e6c }
{ ADDRESS: MAIN 0x000e2e6c }
procedure TGeldmenuform.InitializeFinanceWindow;
var
  AccountIndex, GraphIndex: ShortInt;
  SampleIndex, SeriesIndex: Integer;
begin
  FinanceViewMode := FinanceViewAccounts;
  GetMem(FinanceItemBounds, SizeOf(TFinanceAllocatedItemBounds));
  GetMem(FinanceWindowLabels, SizeOf(TFinanceWindowLabels));
  GetMem(FinanceCloseLabelBank, SizeOf(TFinanceCloseLabelView));
  GetMem(FinanceHistoryGraphs, SizeOf(TFinanceHistoryTable));
  for GraphIndex := FinanceViewCashBalance to FinanceViewRatings do
    case GraphIndex of
      FinanceViewCashBalance, FinanceViewNetWorth:
        begin
          FinanceHistoryGraphs^[GraphIndex].MinValue := -1;
          FinanceHistoryGraphs^[GraphIndex].MaxValue := 1;
          FinanceHistoryGraphs^[GraphIndex].Count := 1;
          FinanceHistoryGraphs^[GraphIndex].First := 0;
          for SeriesIndex := 1 to 8 do
            for SampleIndex := 0 to HistorySampleCapacity - 1 do
              FinanceHistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
        end;
      FinanceViewGuests:
        begin
          FinanceHistoryGraphs^[GraphIndex].MinValue := 0;
          FinanceHistoryGraphs^[GraphIndex].MaxValue := 2;
          FinanceHistoryGraphs^[GraphIndex].Count := 1;
          FinanceHistoryGraphs^[GraphIndex].First := 0;
          for SeriesIndex := 1 to 8 do
            for SampleIndex := 0 to HistorySampleCapacity - 1 do
              FinanceHistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 0;
        end;
      FinanceViewRatings:
        begin
          FinanceHistoryGraphs^[GraphIndex].MinValue := 1;
          FinanceHistoryGraphs^[GraphIndex].MaxValue := 100;
          FinanceHistoryGraphs^[GraphIndex].Count := 1;
          FinanceHistoryGraphs^[GraphIndex].First := 0;
          for SeriesIndex := 1 to 8 do
            for SampleIndex := 0 to HistorySampleCapacity - 1 do
              FinanceHistoryGraphs^[GraphIndex].Rows[SampleIndex, SeriesIndex] := 50;
        end;
    end;
  LoadFinanceWindowData;
  for AccountIndex := FinanceAccountArrayLow to FinanceAccountPeriodTotal do FinanceAccountValues[AccountIndex] := 0;
  FinanceAccountValues[FinanceAccountBalance] := WORLDOBJ.GetActorBalance(ActiveCompany);
  FinanceAccountValues[FinanceAccountLoan] := -WORLDOBJ.GetActorLoanBalance(ActiveCompany);
  FinanceAccountValues[FinanceAccountNet] := WORLDOBJ.GetActorBalance(ActiveCompany) -
    WORLDOBJ.GetActorLoanBalance(ActiveCompany);
  FinanceBitmaps[FinanceGraphColorsBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceMode0Bitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceMode1Bitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceOtherModeBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceMenuBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceHeadingBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinancePressedLoanBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinancePressedAdvertisingBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinancePressedCloseBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinancePressedRenovationBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinancePressedMenuBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceGraphColorsBitmap].LoadFromFile(MAP.BitmapDirectory + 'spieler.bmp');
  FinanceBitmaps[FinanceMode0Bitmap].LoadFromFile(MAP.BitmapDirectory + 'geldfin.bmp');
  FinanceBitmaps[FinanceMode1Bitmap].LoadFromFile(MAP.BitmapDirectory + 'geldbil.bmp');
  FinanceBitmaps[FinanceOtherModeBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldstat.bmp');
  FinanceBitmaps[FinanceMenuBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldmenu.BMP');
  FinanceBitmaps[FinanceHeadingBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldueb.BMP');
  FinanceBitmaps[FinancePressedLoanBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb1pr.BMP');
  FinanceBitmaps[FinancePressedAdvertisingBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb7pr.BMP');
  FinanceBitmaps[FinancePressedCloseBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb3pr.BMP');
  FinanceBitmaps[FinancePressedRenovationBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb2pr.BMP');
  FinanceBitmaps[FinancePressedMenuBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldmepr.BMP');
  FinanceBitmaps[FinanceMenuButtonBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinancePressedMenuButtonBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceMenuButtonBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb5.BMP');
  FinanceBitmaps[FinancePressedMenuButtonBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldb5pr.BMP');
  PNativeFinanceMenuButton(@FinanceMenuButton)^.Initialize(
    @FinanceBitmaps[FinanceMenuButtonBitmap], @FinanceBitmaps[FinancePressedMenuButtonBitmap],
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionFinanceMenu], GFX.FontBody, 8, 5, 112, 32);
  FinanceBitmaps[FinanceValueToggleBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinancePressedValueToggleBitmap] := Graphics.TBitmap.Create;
  FinanceBitmaps[FinanceValueToggleBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldch.BMP');
  FinanceBitmaps[FinancePressedValueToggleBitmap].LoadFromFile(MAP.BitmapDirectory + 'geldchpr.BMP');
  PNativeFinanceValueToggle(@FinanceValueToggle)^.Initialize(
    @FinanceBitmaps[FinanceValueToggleBitmap], @FinanceBitmaps[FinancePressedValueToggleBitmap],
    FinanceWindowLabels^[31], GFX.TextAlignLeft, GFX.FontBody, 242, 124, 130, 18);
  DATEN.PNativeTextLabel(@FinancePrimaryCaption)^.Initialize(
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionFinancePrimary],
    GFX.TextAlignLeft, GFX.FontBody, 10, 124, 200, 18);
  DATEN.PNativeTextLabel(@FinanceSecondaryCaption)^.Initialize(
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionFinanceSecondary],
    GFX.TextAlignLeft, GFX.FontBody, 20, 145, 190, 18);
  DATEN.PNativeTextLabel(@FinanceValueCaption)^.Initialize('', GFX.TextAlignRight, GFX.FontBody, 266, 145, 104, 18);
  Width := FinanceItemBounds^[FinanceItemWindow].Right + 1;
  Top := 0;
  Left := Integer(MAP.DisplayWidth) - Integer(FinanceItemBounds^[FinanceItemWindow].Right);
  UeberschriftImage.Width := FinanceItemBounds^[FinanceItemHeadingBackground].Right + 1;
  UeberschriftImage.Height := FinanceItemBounds^[FinanceItemHeadingBackground].Bottom + 1;
  UeberschriftImage.Left := FinanceItemBounds^[FinanceItemHeadingFrame].Left;
  UeberschriftImage.Top := FinanceItemBounds^[FinanceItemHeadingFrame].Top;
  BildImage.Width := FinanceItemBounds^[FinanceItemBodyBackground].Right + 1;
  BildImage.Height := FinanceItemBounds^[FinanceItemBodyBackground].Bottom + 1;
  BildImage.Left := FinanceItemBounds^[FinanceItemBodyFrame].Left;
  BildImage.Top := FinanceItemBounds^[FinanceItemBodyFrame].Top;
  MenuImage.Width := FinanceItemBounds^[FinanceItemMenuBackground].Right + 1;
  MenuImage.Height := FinanceItemBounds^[FinanceItemMenuBackground].Bottom + 1;
  MenuImage.Left := FinanceItemBounds^[FinanceItemMenuFrame].Left;
  MenuImage.Top := FinanceItemBounds^[FinanceItemMenuFrame].Top;
{$IFDEF PLUS}
  PrepareScaledBitmap(UeberschriftImage);
  ScaleChild(UeberschriftImage);
  PrepareScaledBitmap(BildImage);
  ScaleChild(BildImage);
  PrepareScaledBitmap(MenuImage);
  ScaleChild(MenuImage);
  Width := Width * UIScale;
  Left := (Screen.Width + PLUSVIEW.WindowWidth) div 2 - Width;
  Top := (Screen.Height - PLUSVIEW.WindowHeight) div 2;
{$ENDIF}
  DrawFinanceHeading;
  RedrawFinanceWindow;
  FinanceMenuButton.Enable(MenuImage);
  DrawFinanceMenuSelection;
  Height := 0;
  Show;
end;

{ ADDRESS: ENGLISH 0x000f38d2 }
{ ADDRESS: ERWEITERT 0x000f38d2 }
{ ADDRESS: MAIN 0x000e38d2 }
procedure TGeldmenuform.ReleaseFinanceWindowResources;
var
  UnusedFrameWord: Word;
begin
  Hide;
  FreeMem(FinanceCloseLabelBank, SizeOf(TFinanceCloseLabelView));
  FreeMem(FinanceWindowLabels, SizeOf(TFinanceWindowLabels));
  FreeMem(FinanceItemBounds, SizeOf(TFinanceAllocatedItemBounds));
  FreeMem(FinanceHistoryGraphs, SizeOf(TFinanceHistoryTable));
  FinanceBitmaps[FinanceGraphColorsBitmap].Free;
  FinanceBitmaps[FinanceMode0Bitmap].Free;
  FinanceBitmaps[FinanceMode1Bitmap].Free;
  FinanceBitmaps[FinanceOtherModeBitmap].Free;
  FinanceBitmaps[FinancePressedMenuBitmap].Free;
  FinanceBitmaps[FinancePressedLoanBitmap].Free;
  FinanceBitmaps[FinancePressedAdvertisingBitmap].Free;
  FinanceBitmaps[FinancePressedCloseBitmap].Free;
  FinanceBitmaps[FinancePressedRenovationBitmap].Free;
end;

{ ADDRESS: ENGLISH 0x000f39bf }
{ ADDRESS: ERWEITERT 0x000f39bf }
{ ADDRESS: MAIN 0x000e39bf }
procedure TGeldmenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
{$IFDEF PLUS}
  if (Key <> VK_RETURN) and SCHIRM.THauptschirm(MAP.MainScreenFormPtr).HandleAddedKey(Key, Shift) then Exit;
{$ENDIF}
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      VK_RETURN, VK_ESCAPE: CloseFinanceWindow;
{$IFDEF PLUS}
      VK_SPACE: CloseFinanceWindow;
{$ELSE}
      VK_SPACE: TControl(MAP.MainScreenFormPtr).BringToFront;
{$ENDIF}
      VK_LEFT: SetFinanceViewMode(FinanceModeTables.PreviousMode[ShortInt(FinanceViewMode)]);
      VK_RIGHT: SetFinanceViewMode(FinanceModeTables.NextMode[ShortInt(FinanceViewMode)]);
      Ord('1'):
        if FinanceViewMode <> FinanceViewAccounts then
          SetFinanceViewMode(FinanceViewAccounts);
      Ord('2'):
        if FinanceViewMode <> FinanceViewBalance then
          SetFinanceViewMode(FinanceViewBalance);
      Ord('3'):
        if FinanceViewMode <> FinanceViewCashBalance then
          SetFinanceViewMode(FinanceViewCashBalance);
      Ord('4'):
        if FinanceViewMode <> FinanceViewNetWorth then
          SetFinanceViewMode(FinanceViewNetWorth);
      Ord('5'):
        if FinanceViewMode <> FinanceViewGuests then
          SetFinanceViewMode(FinanceViewGuests);
      Ord('6'):
        if FinanceViewMode <> FinanceViewRatings then
          SetFinanceViewMode(FinanceViewRatings);
    else
      SCHIRM.THauptschirm(MAP.MainScreenFormPtr).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = VK_F4 then
    begin
      Key := MAP.KeyConsumed;
      CloseFinanceWindow;
    end;
end;

{ ADDRESS: ENGLISH 0x000f3b27 }
{ ADDRESS: ERWEITERT 0x000f3b27 }
{ ADDRESS: MAIN 0x000e3b27 }
procedure TGeldmenuform.WriteFinanceWindowState(var Stream: file);
begin
  {$I-}
  BlockWrite(Stream, FinanceViewMode, 1);
  BlockWrite(Stream, FinanceAccountValues, SizeOf(TFinanceAccountValues));
  BlockWrite(Stream, FinancePressedButton, 1);
{$IFDEF WIN32}
  WriteSavedPoint(Stream, FinanceDragOffset);
  WriteSavedPoint(Stream, FinanceDragPosition);
{$ELSE}
  BlockWrite(Stream, FinanceDragOffset, 4);
  BlockWrite(Stream, FinanceDragPosition, 4);
{$ENDIF}
  BlockWrite(Stream, FinanceSavedMainMenuItemIndex, 1);
  BlockWrite(Stream, FinanceTitleDoubleClick, 1);
  BlockWrite(Stream, FinanceHistoryGraphs^, SizeOf(TFinanceHistoryTable));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000f3bf8 }
{ ADDRESS: ERWEITERT 0x000f3bf8 }
{ ADDRESS: MAIN 0x000e3bf8 }
procedure TGeldmenuform.ReadFinanceWindowState(var Stream: file);
begin
  {$I-}
  BlockRead(Stream, FinanceViewMode, 1);
  BlockRead(Stream, FinanceAccountValues, SizeOf(TFinanceAccountValues));
  BlockRead(Stream, FinancePressedButton, 1);
{$IFDEF WIN32}
  ReadSavedPoint(Stream, FinanceDragOffset);
  ReadSavedPoint(Stream, FinanceDragPosition);
{$ELSE}
  BlockRead(Stream, FinanceDragOffset, 4);
  BlockRead(Stream, FinanceDragPosition, 4);
{$ENDIF}
  BlockRead(Stream, FinanceSavedMainMenuItemIndex, 1);
  BlockRead(Stream, FinanceTitleDoubleClick, 1);
  BlockRead(Stream, FinanceHistoryGraphs^, SizeOf(TFinanceHistoryTable));
  {$I+}
end;
end.
