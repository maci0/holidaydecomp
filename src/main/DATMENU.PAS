unit Datmenu;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form TDateimenue (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ELSE}
uses WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;
{$ENDIF}

type
{$IFDEF ENGLISH}
  TImageBitmapFormView = DATVIEWS.TImageBitmapFormView;
  PImageBitmapFormView = DATVIEWS.PImageBitmapFormView;
  THighScoreFormView = DATVIEWS.THighScoreFormView;
  PHighScoreFormView = DATVIEWS.PHighScoreFormView;
{$ELSE}
  TImageBitmapFormView = packed record
    FormFields: array[0..VclFormBytes - 1] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    HintKind: ShortInt;
  end;
  PImageBitmapFormView = ^TImageBitmapFormView;
  THighScoreFormView = packed record
    FormAndImageFields: array[0..VclFormBytes + 3] of Byte;
    ActionButtonBitmap: Pointer;
    PressedActionButtonBitmap: Pointer;
    CategoryToggleBitmap: Pointer;
    SelectedCategoryToggleBitmap: Pointer;
    ButtonsAndCategoryToggles: array[0..2807 + 10 * ControlExtraBytes] of Byte;
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PHighScoreFormView = ^THighScoreFormView;
{$ENDIF}
  TScoreControlView = packed record
    SkippedBeforeControls: array[1..VclFormBytes + 20] of Byte;
    CloseButton, BackButton, ClearButton: UIBASE.TBitmapButton;
    Category1Toggle, Category2Toggle, Category3Toggle: UIBASE.TExtendedBitmapToggle;
    Category4Toggle, Category5Toggle, Category6Toggle: UIBASE.TExtendedBitmapToggle;
    Category0Toggle: UIBASE.TExtendedBitmapToggle;
{$IFDEF ENGLISH}
    Category8Toggle, Category9Toggle, Category10Toggle: UIBASE.TExtendedBitmapToggle;
    Category11Toggle, Category12Toggle, Category13Toggle: UIBASE.TExtendedBitmapToggle;
{$ENDIF}
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PScoreControlView = ^TScoreControlView;
const
{$IFDEF ENGLISH}
  ScoreControlViewSizeCheck = 1 div Ord(SizeOf(TScoreControlView) = VclFormBytes + 4525 + 16 * ControlExtraBytes);
{$ELSE}
  ScoreControlViewSizeCheck = 1 div Ord(SizeOf(TScoreControlView) = VclFormBytes + 2833 + 10 * ControlExtraBytes);
{$ENDIF}
type
{$IFDEF ENGLISH}
  TProgressImageAnchor = DATVIEWS.TProgressImageAnchor;
  PProgressImageAnchor = DATVIEWS.PProgressImageAnchor;
  TProgressIndicatorDispatchView = DATVIEWS.TProgressIndicatorDispatchView;
  PProgressIndicatorDispatchView = DATVIEWS.PProgressIndicatorDispatchView;
  TProgressIndicatorPrefix = DATVIEWS.TProgressIndicatorPrefix;
  TProgressWindowView = DATVIEWS.TProgressWindowView;
  PProgressWindowView = DATVIEWS.PProgressWindowView;
{$ELSE}
  TProgressImageAnchor = packed record
    OpaqueHead: array[0..0] of Byte;
  end;
  PProgressImageAnchor = ^TProgressImageAnchor;
  TProgressIndicatorDispatchView = packed record
    LeadingDispatchSlots: array[0..19] of Byte;
    Draw: procedure(Receiver, Image: Pointer);
  end;
  PProgressIndicatorDispatchView = ^TProgressIndicatorDispatchView;
  TProgressIndicatorPrefix = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    DispatchStorage: PProgressIndicatorDispatchView;
    Rest: array[0..5] of Byte;
  end;
  TProgressWindowView = packed record
    LeadingFormFields: array[0..33] of Byte;
    MessageDrawWidth: Word;
    UnusedWordAfterMessageWidth: Word;
    FormFieldsAfterMessageWidth: array[0..341] of Byte;
    Image: PProgressImageAnchor;
    Percent: Word;
    MessageText: string;
    MessageBuffer: Pointer;
    BackgroundBitmap: Pointer;
    PercentBaseBitmap, PercentOverlayBitmap: TBitmap;
    PercentIndicator: TProgressIndicatorPrefix;
    IndicatorPercent: LongInt;
  end;
  PProgressWindowView = ^TProgressWindowView;
{$ENDIF}
  PByteValue = ^Byte;
  PPointerSlot = ^Pointer;
  PFileNameNode = ^TFileNameNode;
  TFileNameNode = packed record
    Text: string;
    Next: PFileNameNode;
  end;
  PFileNameListHead = ^PFileNameNode;
  PShortString = ^string;
  { One-row view of the native name buffer; its row count is not recovered. }
  TFileMenuNameRows = array[1..1] of string;
  PFileMenuNameRows = ^TFileMenuNameRows;
  TFileListSelectionView = packed record
{$IFDEF HD_WIN32}
    List: array[0..40] of Byte;
{$ELSE}
    List: array[0..22] of Byte;
{$ENDIF}
    FileNames: PFileMenuNameRows;
    SelectedRowIndex: {$IFDEF HD_WIN32}Integer{$ELSE}Word{$ENDIF};
    RowCount, FirstVisibleRow: Integer;
  end;
  { Unconstructed native dispatch view; its reserved methods install no VMT. }
  TMenuControlDispatchView = object
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    procedure ReservedDisableSlot; virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure RestoreBackground(Image, Bitmap: Pointer); virtual;
  end;
  PMenuControlDispatchView = ^TMenuControlDispatchView;
  TFileMenuBounds = packed record
    Left, Top, Right, Bottom: SmallInt;
  end;
  { Target-specific bounds view; existing data owns the rectangles. }
  TFileMenuBoundsRows = array[0..DATEN.FileMenuBoundsCount - 1] of TFileMenuBounds;
  PFileMenuBoundsRows = ^TFileMenuBoundsRows;
  TFileMenuControlView = packed record
    SkippedBeforeNameInput: array[1..VclFormBytes + 4] of Byte;
    FileNameInput: UIBASE.TTextInput;
    FileListState: TFileListSelectionView;
    FileListUpButton, FileListDownButton: UIBASE.TBitmapButton;
  end;
const
{$IFDEF HD_WIN32}
  FileListSizeCheck = 1 div Ord(SizeOf(TFileListSelectionView) = SizeOf(UIBASE.TBitmapList));
  FileMenuControlSizeCheck = 1 div Ord(SizeOf(TFileMenuControlView) = 1674);
{$ELSE}
  FileMenuControlSizeCheck = 1 div Ord(SizeOf(TFileMenuControlView) = 1248);
{$ENDIF}
type
  PFileMenuControlView = ^TFileMenuControlView;
  TFileList = object(DATEN.TListCallbacks)
    procedure Activate; virtual;
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean; virtual;
  end;
  THighScoreEntry = packed record
    EntryLabelText, RecordedDateText: string[20];
    RatingScore: LongInt;
    NetWorthText: string[20];
  end;
{$IFDEF ENGLISH}
  TLegacyHighScoreTable = array[0..9, 0..6] of THighScoreEntry;
  PLegacyHighScoreTable = ^TLegacyHighScoreTable;
  TAdditionalHighScoreCaptions = array[0..5] of string;
  PAdditionalHighScoreCaptions = ^TAdditionalHighScoreCaptions;
  THighScoreTable = array[0..9, 0..13] of THighScoreEntry;
{$ELSE}
  THighScoreTable = array[0..9, 0..6] of THighScoreEntry;
{$ENDIF}
  PHighScoreTable = ^THighScoreTable;
  TUnusedFileMenuDispatchView = record
    LeadingDispatchSlots: array[0..31] of Byte;
    Handler: function(UnusedLeadingWord, UnusedTrailingWord: Word; UnusedLeadingPointer, UnusedTrailingPointer: Pointer): Byte;
  end;
  PUnusedFileMenuDispatchView = ^TUnusedFileMenuDispatchView;
  TFileMenuItemStorageView = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    Dispatch: PUnusedFileMenuDispatchView;
    Rest: array[0..266] of Byte;
  end;
  TMenuImageView = packed record
    FormFields: array[1..VclFormBytes] of Byte;
    Image: Pointer;
    LeadingMenuBitmaps: array[0..15] of Byte;
    Items: array[0..2] of TFileMenuItemStorageView;
  end;
  PMenuImageView = ^TMenuImageView;
  TProgressMessage = string;
  TProgressMessageTable = array[0..3] of TProgressMessage;
  PProgressMessageTable = ^TProgressMessageTable;
  TScoreCaptionRows = array[0..15] of string;
  PScoreCaptionRows = ^TScoreCaptionRows;
  TFileListUpButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TFileListDownButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TFileNameInput = object(DATEN.TTextInputCallbacks)
    procedure Activate; virtual;
  end;

procedure RestoreFileMenuRegionBackground(RegionIndex: ShortInt; Window: PMenuImageView);
procedure DrawPressedFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
procedure DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
procedure RestoreFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
procedure DrawPressedFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
procedure ActivateFileMenuSave(var Window: TFileMenuControlView);
procedure LoadSelectedFileMenuGame(var Window: TFileMenuControlView);
procedure PopulateFileMenuMapList(Window: PFileMenuControlView);
procedure DrawFileMenuCaptions(Window: PMenuImageView);
procedure ResetFileMenuState;
procedure ReadStateHook(var StateFile: file);
procedure WriteStateHook(var StateFile: file);

type
  TDateimenue = class(TForm)
    Dateimenuebild: TImage;
  private
    FileNameInput: UIBASE.TTextInput;
    FileListState: TFileListSelectionView;
    FileListUpButton, FileListDownButton: UIBASE.TBitmapButton;
  published
    procedure FormShow(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure DateimenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure DateimenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

{$I DATMENU.INC}

{$IFDEF ENGLISH}
procedure DeleteSelectedMapFile(var Window: TFileMenuControlView);
{$ENDIF}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, DIALOGS, SESSION, HELP, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, WAVEFX,
  SOUND, MAP;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

procedure TMenuControlDispatchView.Activate;
begin
end;

procedure TMenuControlDispatchView.Enable(Image: Pointer);
begin
end;

procedure TMenuControlDispatchView.ReservedDisableSlot;
begin
end;

procedure TMenuControlDispatchView.Draw(Image: Pointer);
begin
end;

procedure TMenuControlDispatchView.RestoreBackground(Image, Bitmap: Pointer);
begin
end;

{ ADDRESS: MAIN 0x00080180 }
procedure TFileList.Activate;
begin
  LoadSelectedFileMenuGame(PFileMenuControlView(MAP.FileMenuState.FormPtr)^);
end;

{ ADDRESS: MAIN 0x00080192 }
function TFileList.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean;
var
  Selection: TFileListSelectionView absolute Self;
begin
  if inherited HandlePointerEvent(PointerX, PointerY, ShiftState, Image) then
  begin
    HandlePointerEvent := True;
    if (Integer(Selection.SelectedRowIndex) <= Selection.RowCount) and (Integer(Selection.SelectedRowIndex) >= 1) then
      TDateimenue(MAP.FileMenuState.FormPtr).FileNameInput.Text := Selection.FileNames^[Integer(Selection.SelectedRowIndex)];
    TDateimenue(MAP.FileMenuState.FormPtr).FileNameInput.RestoreBackground(
      TDateimenue(MAP.FileMenuState.FormPtr).Dateimenuebild,
      UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
    TDateimenue(MAP.FileMenuState.FormPtr).FileNameInput.Draw(TDateimenue(MAP.FileMenuState.FormPtr).Dateimenuebild);
  end
  else
    HandlePointerEvent := False;
end;

{ ADDRESS: MAIN 0x00080244 }
procedure TFileListUpButton.Activate;
begin
  with TDateimenue(MAP.FileMenuState.FormPtr).FileListState do
    if UIBASE.PBitmapList(@List[0])^.CanScrollBackward then
    begin
      Dec(FirstVisibleRow);
      UIBASE.PBitmapList(@List[0])^.Draw(TDateimenue(MAP.FileMenuState.FormPtr).Dateimenuebild);
    end;
end;

{ ADDRESS: MAIN 0x00080286 }
procedure TFileListDownButton.Activate;
begin
  with TDateimenue(MAP.FileMenuState.FormPtr).FileListState do
    if UIBASE.PBitmapList(@List[0])^.CanScrollForward then
    begin
      Inc(FirstVisibleRow);
      UIBASE.PBitmapList(@List[0])^.Draw(TDateimenue(MAP.FileMenuState.FormPtr).Dateimenuebild);
    end;
end;

{ ADDRESS: MAIN 0x000802c8 }
procedure TFileNameInput.Activate;
begin
  ActivateFileMenuSave(PFileMenuControlView(MAP.FileMenuState.FormPtr)^);
end;

{$F-}
{ ADDRESS: MAIN 0x000802da }
function IsFileMenuRegionHit(PointerX, PointerY: Integer; RegionIndex: ShortInt): Boolean;
begin
  IsFileMenuRegionHit := GFX.PointWithinBounds(PointerX, PointerY,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Right,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Bottom);
end;
{$F+}

{ ADDRESS: MAIN 0x00080327 }
procedure RestoreFileMenuRegionBackground(RegionIndex: ShortInt; Window: PMenuImageView);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(Window^.Image)).Handle;
{$ELSE}
  DestinationDC := TImage(Window^.Image).Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Right -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left + 1,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Bottom -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top + 1, SourceDC,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000803e5 }
procedure DrawPressedFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
begin
  DrawBitmapText(Window^.Image, 9, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left + 3,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top + 2,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Right -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left{$IFDEF HD} - 3{$ENDIF}, 1, 1, Caption);
end;

{ ADDRESS: MAIN 0x00080460 }
procedure DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
begin
  DrawBitmapText(Window^.Image, 9, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left + 2,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top + 1,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Right -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left{$IFDEF HD} - 3{$ENDIF}, 1, 1, Caption);
end;

{$IFDEF ENGLISH}{$IFDEF HD_WIN32}
{ German retail media loads 6-button datwin1c.BMP (no Delete button; region 17 has no button bitmap).
  Regions 13/14 map to New Game (caption 9) and regions 15/16 map to Quit (caption 10). }
procedure RestoreGermanRetailFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
begin
  RestoreFileMenuRegionBackground(RegionIndex, @Window^);
  case RegionIndex of
    8:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], @Window^);
    10:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[8], @Window^);
    13:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
    15:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
    21:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    19:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
end;

procedure DrawPressedGermanRetailFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(Window^.Image)).Handle;
{$ELSE}
  DestinationDC := TImage(Window^.Image).Canvas.Handle;
{$ENDIF}
  case RegionIndex of
    1: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
    8, 10, 13, 15, 21, 19: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[3]).Canvas.Handle;
  else
    Exit;
  end;
  WinProcs.BitBlt(DestinationDC, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Right -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left + 1,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Bottom -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case RegionIndex of
    8:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], @Window^);
    10:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[8], @Window^);
    13:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
    15:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
    21:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    19:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
end;

procedure DrawGermanRetailFileMenuCaptions(Window: PMenuImageView);
begin
  DrawFileMenuButtonCaption(8, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], @Window^);
  DrawFileMenuButtonCaption(10, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[8], @Window^);
  DrawFileMenuButtonCaption(13, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
  DrawFileMenuButtonCaption(15, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
  DrawFileMenuButtonCaption(21, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
  DrawFileMenuButtonCaption(19, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  DrawBitmapText(Window^.Image, 1, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Top + 1,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Right - PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Left,
    1, 1, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[6]);
end;

procedure HandleGermanRetailFileMenuMouseDown(Window: TDateimenue; X, Y: Integer);
begin
  if IsFileMenuRegionHit(X, Y, 1) then
  begin
    MAP.FileMenuState.PressedRegion := 1;
    DrawPressedFileMenuButton(1, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, 20) then
  begin
    MAP.FileMenuState.PressedRegion := 20;
    DrawPressedFileMenuButton(19, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, 22) then
  begin
    MAP.FileMenuState.PressedRegion := 22;
    DrawPressedFileMenuButton(21, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, 16) then
  begin
    MAP.FileMenuState.PressedRegion := 16;
    DrawPressedFileMenuButton(15, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, 9) then
  begin
    MAP.FileMenuState.PressedRegion := 9;
    DrawPressedFileMenuButton(8, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, 11) then
  begin
    MAP.FileMenuState.PressedRegion := 11;
    DrawPressedFileMenuButton(10, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, 14) then
  begin
    MAP.FileMenuState.PressedRegion := 14;
    DrawPressedFileMenuButton(13, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, 2) then
  begin
    MAP.FileMenuState.PressedRegion := 2;
    WinProcs.GetCursorPos(TPoint(MAP.WindowDragOffset));
    TPoint(MAP.WindowDragOffset).X := TPoint(MAP.WindowDragOffset).X - TForm(MAP.FileMenuState.FormPtr).Left;
    TPoint(MAP.WindowDragOffset).Y := TPoint(MAP.WindowDragOffset).Y - TForm(MAP.FileMenuState.FormPtr).Top;
    TForm(MAP.FileMenuState.FormPtr).ClientHeight := 16{$IFDEF HD} * UIScale{$ENDIF};
  end;
end;

procedure HandleGermanRetailFileMenuMouseUp(Window: TDateimenue; X, Y: Integer);
begin
  if MAP.FileMenuState.PressedRegion = 1 then
  begin
    RestoreFileMenuButton(1, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, 1) then
    begin
      TForm(MAP.FileMenuState.FormPtr).Hide;
      SCHIRM.ResumeMainAnimationTimer;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = 20 then
  begin
    RestoreFileMenuButton(19, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, 20) then
    begin
      TForm(MAP.FileMenuState.FormPtr).Hide;
      SCHIRM.ResumeMainAnimationTimer;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = 22 then
  begin
    RestoreFileMenuButton(21, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, 22) then
    begin
      TForm(MAP.FileMenuState.FormPtr).Hide;
      SCHIRM.ResumeMainAnimationTimer;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = 16 then
  begin
    RestoreFileMenuButton(15, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, 16) then
    begin
      TForm(MAP.FileMenuState.FormPtr).Hide;
      TForm(MAP.EndFormPtr).Show;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = 9 then
  begin
    RestoreFileMenuButton(8, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, 9) then LoadSelectedFileMenuGame(PFileMenuControlView(Window)^);
    MAP.FileMenuState.NameEntryAction := 0;
  end
  else if MAP.FileMenuState.PressedRegion = 11 then
  begin
    RestoreFileMenuButton(10, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, 11) then ActivateFileMenuSave(PFileMenuControlView(Window)^);
    MAP.FileMenuState.NameEntryAction := 1;
  end
  else if MAP.FileMenuState.PressedRegion = 14 then
  begin
    RestoreFileMenuButton(13, @PByteValue(Window)^);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, 14) then DATEN.ReturnToStartMenu;
  end
  else if MAP.FileMenuState.PressedRegion = 2 then
    TForm(MAP.FileMenuState.FormPtr).ClientHeight :=
      (PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[0].Bottom + 1){$IFDEF HD} * UIScale{$ENDIF};
  MAP.FileMenuState.PressedRegion := 0;
end;
{$ENDIF}{$ENDIF}

{ ADDRESS: ENGLISH 0x000804d9 }
{ ADDRESS: MAIN 0x000804d9 }
procedure RestoreFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
begin
{$IFDEF ENGLISH}{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
    RestoreGermanRetailFileMenuButton(RegionIndex, Window);
    Exit;
  end;
{$ENDIF}{$ENDIF}
  RestoreFileMenuRegionBackground(RegionIndex, @Window^);
  case RegionIndex of
    8:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], @Window^);
    10:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[8], @Window^);
{$IFDEF ENGLISH}
    13:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[24], @Window^);
    15:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
    17:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
    21:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    19:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
{$ELSE}
    13:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
    15:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
    19:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    17:
      DrawFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x000805c3 }
{ ADDRESS: MAIN 0x000805a4 }
procedure DrawPressedFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF ENGLISH}{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
    DrawPressedGermanRetailFileMenuButton(RegionIndex, Window);
    Exit;
  end;
{$ENDIF}{$ENDIF}
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TImage(Window^.Image)).Handle;
{$ELSE}
  DestinationDC := TImage(Window^.Image).Canvas.Handle;
{$ENDIF}
{$IFDEF ENGLISH}
  case RegionIndex of
    1: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    8, 10, 15, 17, 21, 19, 13: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[3]).Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Right -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left + 1,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Bottom -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case RegionIndex of
    8:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], @Window^);
    10:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[8], @Window^);
    13:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[24], @Window^);
    15:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
    17:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
    21:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    19:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
{$ELSE}
  case RegionIndex of
    1: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    8, 10, 13, 15, 19, 17: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[3]).Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Right -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Left + 1,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Bottom -
      PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[RegionIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case RegionIndex of
    8:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], @Window^);
    10:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[8], @Window^);
    13:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
    15:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
    19:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    17:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0008077e }
{ ADDRESS: MAIN 0x0008073c }
procedure TDateimenue.DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF ENGLISH}{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
    if Button = mbLeft then HandleGermanRetailFileMenuMouseDown(Self, X, Y);
    if UIBASE.PBitmapList(@FileListState)^.HandlePointerEvent(X, Y, Byte(Shift), Dateimenuebild) or
      UIBASE.HandleTextInputPointer(X, Y, Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr, FileNameInput) or
      FileListDownButton.HandleMouseDown(X, Y, Dateimenuebild) or
      FileListUpButton.HandleMouseDown(X, Y, Dateimenuebild) then
      Dateimenuebild.Refresh;
    Exit;
  end;
{$ENDIF}{$ENDIF}
{$IFDEF ENGLISH}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, 1) then
    begin
      MAP.FileMenuState.PressedRegion := 1;
      DrawPressedFileMenuButton(1, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 20) then
    begin
      MAP.FileMenuState.PressedRegion := 20;
      DrawPressedFileMenuButton(19, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 22) then
    begin
      MAP.FileMenuState.PressedRegion := 22;
      DrawPressedFileMenuButton(21, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 18) then
    begin
      MAP.FileMenuState.PressedRegion := 18;
      DrawPressedFileMenuButton(17, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 9) then
    begin
      MAP.FileMenuState.PressedRegion := 9;
      DrawPressedFileMenuButton(8, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 11) then
    begin
      MAP.FileMenuState.PressedRegion := 11;
      DrawPressedFileMenuButton(10, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 14) then
    begin
      MAP.FileMenuState.PressedRegion := 14;
      DrawPressedFileMenuButton(13, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 16) then
    begin
      MAP.FileMenuState.PressedRegion := 16;
      DrawPressedFileMenuButton(15, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.FileMenuState.PressedRegion := 2;
      WinProcs.GetCursorPos(TPoint(MAP.WindowDragOffset));
      TPoint(MAP.WindowDragOffset).X := TPoint(MAP.WindowDragOffset).X - TForm(MAP.FileMenuState.FormPtr).Left;
      TPoint(MAP.WindowDragOffset).Y := TPoint(MAP.WindowDragOffset).Y - TForm(MAP.FileMenuState.FormPtr).Top;
      TForm(MAP.FileMenuState.FormPtr).ClientHeight := 16{$IFDEF HD} * UIScale{$ENDIF};
    end;
{$ELSE}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, 1) then
    begin
      MAP.FileMenuState.PressedRegion := 1;
      DrawPressedFileMenuButton(1, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 18) then
    begin
      MAP.FileMenuState.PressedRegion := 18;
      DrawPressedFileMenuButton(17, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 20) then
    begin
      MAP.FileMenuState.PressedRegion := 20;
      DrawPressedFileMenuButton(19, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 16) then
    begin
      MAP.FileMenuState.PressedRegion := 16;
      DrawPressedFileMenuButton(15, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 9) then
    begin
      MAP.FileMenuState.PressedRegion := 9;
      DrawPressedFileMenuButton(8, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 11) then
    begin
      MAP.FileMenuState.PressedRegion := 11;
      DrawPressedFileMenuButton(10, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 14) then
    begin
      MAP.FileMenuState.PressedRegion := 14;
      DrawPressedFileMenuButton(13, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.FileMenuState.PressedRegion := 2;
      WinProcs.GetCursorPos(TPoint(MAP.WindowDragOffset));
      TPoint(MAP.WindowDragOffset).X := TPoint(MAP.WindowDragOffset).X - TForm(MAP.FileMenuState.FormPtr).Left;
      TPoint(MAP.WindowDragOffset).Y := TPoint(MAP.WindowDragOffset).Y - TForm(MAP.FileMenuState.FormPtr).Top;
      TForm(MAP.FileMenuState.FormPtr).ClientHeight := 16;
    end;
{$ENDIF}
  if UIBASE.PBitmapList(@FileListState)^.HandlePointerEvent(X, Y, Byte(Shift), Dateimenuebild) or
    UIBASE.HandleTextInputPointer(X, Y, Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr, FileNameInput) or
    FileListDownButton.HandleMouseDown(X, Y, Dateimenuebild) or
    FileListUpButton.HandleMouseDown(X, Y, Dateimenuebild) then
    Dateimenuebild.Refresh;
end;

{ ADDRESS: MAIN 0x000809ca }
procedure TDateimenue.DateimenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
begin
  if MAP.FileMenuState.PressedRegion = 2 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(CursorPos);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
    end;
end;

{ ADDRESS: ENGLISH 0x00080ac7 }
{ ADDRESS: MAIN 0x00080a4c }
procedure TDateimenue.DateimenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF ENGLISH}{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
    if Button = mbLeft then HandleGermanRetailFileMenuMouseUp(Self, X, Y);
    if FileListDownButton.HandleMouseUp(X, Y, Dateimenuebild) or FileListUpButton.HandleMouseUp(X, Y, Dateimenuebild) then
      Dateimenuebild.Refresh;
    Exit;
  end;
{$ENDIF}{$ENDIF}
{$IFDEF ENGLISH}
  if Button = mbLeft then
  begin
    if MAP.FileMenuState.PressedRegion = 1 then
    begin
      RestoreFileMenuButton(1, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 1) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 20 then
    begin
      RestoreFileMenuButton(19, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 20) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 22 then
    begin
      RestoreFileMenuButton(21, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 22) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 18 then
    begin
      RestoreFileMenuButton(17, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 18) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 9 then
    begin
      RestoreFileMenuButton(8, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 9) then LoadSelectedFileMenuGame(PFileMenuControlView(Self)^);
      MAP.FileMenuState.NameEntryAction := 0;
    end
    else if MAP.FileMenuState.PressedRegion = 11 then
    begin
      RestoreFileMenuButton(10, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 11) then ActivateFileMenuSave(PFileMenuControlView(Self)^);
      MAP.FileMenuState.NameEntryAction := 1;
    end
    else if MAP.FileMenuState.PressedRegion = 14 then
    begin
      RestoreFileMenuButton(13, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 14) then DeleteSelectedMapFile(PFileMenuControlView(Self)^);
    end
    else if MAP.FileMenuState.PressedRegion = 16 then
    begin
      RestoreFileMenuButton(15, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 16) then DATEN.ReturnToStartMenu;
    end
    else if MAP.FileMenuState.PressedRegion = 2 then
      TForm(MAP.FileMenuState.FormPtr).ClientHeight :=
        (PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[0].Bottom + 1){$IFDEF HD} * UIScale{$ENDIF};
    MAP.FileMenuState.PressedRegion := 0;
  end;
{$ELSE}
  if Button = mbLeft then
  begin
    if MAP.FileMenuState.PressedRegion = 1 then
    begin
      RestoreFileMenuButton(1, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 1) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 18 then
    begin
      RestoreFileMenuButton(17, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 18) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 20 then
    begin
      RestoreFileMenuButton(19, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 20) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 16 then
    begin
      RestoreFileMenuButton(15, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 16) then
      begin
        TForm(MAP.FileMenuState.FormPtr).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 9 then
    begin
      RestoreFileMenuButton(8, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 9) then LoadSelectedFileMenuGame(PFileMenuControlView(Self)^);
      MAP.FileMenuState.NameEntryAction := 0;
    end
    else if MAP.FileMenuState.PressedRegion = 11 then
    begin
      RestoreFileMenuButton(10, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 11) then ActivateFileMenuSave(PFileMenuControlView(Self)^);
      MAP.FileMenuState.NameEntryAction := 1;
    end
    else if MAP.FileMenuState.PressedRegion = 14 then
    begin
      RestoreFileMenuButton(13, @PByteValue(Self)^);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, 14) then DATEN.ReturnToStartMenu;
    end
    else if MAP.FileMenuState.PressedRegion = 2 then
      TForm(MAP.FileMenuState.FormPtr).ClientHeight := PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[0].Bottom + 1;
    MAP.FileMenuState.PressedRegion := 0;
  end;
{$ENDIF}
  if FileListDownButton.HandleMouseUp(X, Y, Dateimenuebild) or FileListUpButton.HandleMouseUp(X, Y, Dateimenuebild) then
    Dateimenuebild.Refresh;
end;

{ ADDRESS: MAIN 0x00080cd3 }
procedure TDateimenue.EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    if MAP.FileMenuState.NameEntryAction = 1 then
      ActivateFileMenuSave(PFileMenuControlView(Self)^)
    else if MAP.FileMenuState.NameEntryAction = 0 then
      LoadSelectedFileMenuGame(PFileMenuControlView(Self)^);
    Key := 255;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00080d0f }
function IsValidSaveFileBaseName(BaseName: string): Boolean;
var
  CharacterIndex: Integer;
begin
  IsValidSaveFileBaseName := True;
  if Length(BaseName) < 1 then
    IsValidSaveFileBaseName := False
  else if Length(BaseName) > 8 then
    IsValidSaveFileBaseName := False
  else if not (((BaseName[1] >= 'a') and (BaseName[1] <= 'z')) or ((BaseName[1] >= 'A') and (BaseName[1] <= 'Z'))) then
    IsValidSaveFileBaseName := False
  else
    for CharacterIndex := 2 to Length(BaseName) do
      if not (((BaseName[CharacterIndex] >= 'a') and (BaseName[CharacterIndex] <= 'z')) or
        ((BaseName[CharacterIndex] >= 'A') and (BaseName[CharacterIndex] <= 'Z')) or
        ((BaseName[CharacterIndex] >= '0') and (BaseName[CharacterIndex] <= '9')) or
        (BaseName[CharacterIndex] = '_')) then
        IsValidSaveFileBaseName := False;
end;
{$F+}

{ ADDRESS: MAIN 0x00080e03 }
procedure ActivateFileMenuSave(var Window: TFileMenuControlView);
begin
  if Window.FileNameInput.Focused <> 0 then
  begin
    if IsValidSaveFileBaseName(Window.FileNameInput.Text) then
    begin
      Screen.Cursor := crHourGlass;
      MONITOR.SaveGameToFile(PShortString(@MAP.MapScenarioSoundPaths.MapDirectory)^ + Window.FileNameInput.Text + '.map');
      MAP.FileMenuState.MapListCached := 0;
      UIBASE.PBitmapList(@Window.FileListState)^.RestoreBackground(PMenuImageView(@Window)^.Image,
        UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
      PopulateFileMenuMapList(@Window);
      UIBASE.PBitmapList(@Window.FileListState)^.Draw(PMenuImageView(@Window)^.Image);
      Screen.Cursor := crDefault;
    end
    else
{$IFDEF ENGLISH}
      case MAP.LocaleMode of
        0: MessageDlg('Dateiname ung'#252'ltig', mtError, [mbOK], 0);
        3: MessageDlg('Non valable nom de fichier', mtError, [mbOK], 0);
        1, 2: MessageDlg('Invalid Filename', mtError, [mbOK], 0);
      end;
{$ELSE}
      MessageDlg('Dateiname ung'#252'ltig', mtError, [mbOK], 0);
{$ENDIF}
  end
  else
  begin
    Window.FileNameInput.Focused := 1;
    Window.FileNameInput.RestoreBackground(PMenuImageView(@Window)^.Image,
      UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
    Window.FileNameInput.Draw(PMenuImageView(@Window)^.Image);
  end;
  TImage(PMenuImageView(@Window)^.Image).Refresh;
end;

{ ADDRESS: MAIN 0x00080f27 }
procedure LoadSelectedFileMenuGame(var Window: TFileMenuControlView);
begin
  if (Integer(Window.FileListState.SelectedRowIndex) <= Window.FileListState.RowCount) and
    (Integer(Window.FileListState.SelectedRowIndex) >= 1) then
  begin
    Screen.Cursor := crHourGlass;
    DATEN.RestoreMainMapScrollbarBackgrounds;
    MONITOR.LoadSavedGame(PShortString(@MAP.MapScenarioSoundPaths.MapDirectory)^ +
      Window.FileListState.FileNames^[Integer(Window.FileListState.SelectedRowIndex)] + '.map');
    Screen.Cursor := crDefault;
    DATEN.RefreshGameWindowState;
    TControl(@Window).BringToFront;
  end;
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x0008110c }
procedure DeleteSelectedMapFile(var Window: TFileMenuControlView);
var
  Prompt: string;
begin
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then Exit;
{$ENDIF}
  if (Integer(Window.FileListState.SelectedRowIndex) <= Window.FileListState.RowCount) and
    (Integer(Window.FileListState.SelectedRowIndex) >= 1) then
  begin
    case MAP.LocaleMode of
      0: Prompt := 'Wirklich loeschen?';
      3: Prompt := 'Vous '#234'tes s'#251'r?';
      1, 2: Prompt := 'Are you sure?';
    end;
    if MessageDlg(Prompt, mtConfirmation, [mbOK, mbCancel], 0) = mrOK then
    begin
      Screen.Cursor := crHourGlass;
      {$IFDEF HD_WIN32}SysUtils.{$ENDIF}DeleteFile(MAP.MapScenarioSoundPaths.MapDirectory +
        Window.FileListState.FileNames^[Integer(Window.FileListState.SelectedRowIndex)] + '.map');
      MAP.FileMenuState.MapListCached := 0;
      UIBASE.PBitmapList(@Window.FileListState)^.RestoreBackground(TDateimenue(@Window).Dateimenuebild,
        UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
      PopulateFileMenuMapList(@Window);
      UIBASE.PBitmapList(@Window.FileListState)^.Draw(TDateimenue(@Window).Dateimenuebild);
      Screen.Cursor := crDefault;
      TDateimenue(MAP.FileMenuState.FormPtr).FileNameInput.Text := '';
      TDateimenue(MAP.FileMenuState.FormPtr).FileNameInput.RestoreBackground(
        TDateimenue(MAP.FileMenuState.FormPtr).Dateimenuebild,
        UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
      TDateimenue(@Window).Dateimenuebild.Refresh;
    end;
  end;
end;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x00080fb0 }
procedure ClearFileMenuListHead;
begin
  PFileNameListHead(@MAP.FileMenuState.MapNameHead)^ := nil;
end;

{ ADDRESS: ENGLISH 0x00081287 }
{ ADDRESS: MAIN 0x00080fbd }
procedure ClearFileMenuMapCache;
var
  FollowingNode: PFileNameNode;
begin
  while PFileNameListHead(@MAP.FileMenuState.MapNameHead)^ <> nil do
  begin
    FollowingNode := PFileNameListHead(@MAP.FileMenuState.MapNameHead)^^.Next;
    FreeMem(PFileNameListHead(@MAP.FileMenuState.MapNameHead)^, SizeOf(TFileNameNode));
    PFileNameListHead(@MAP.FileMenuState.MapNameHead)^ := FollowingNode;
  end;
end;

{ ADDRESS: ENGLISH 0x000812c9 }
{ ADDRESS: MAIN 0x00080fff }
procedure PrependFileMenuMapName(FileName: string);
var
  FileNameNode: PFileNameNode;
begin
  GetMem(FileNameNode, SizeOf(TFileNameNode));
  FileNameNode^.Next := PFileNameListHead(@MAP.FileMenuState.MapNameHead)^;
  FileNameNode^.Text := FileName;
  PFileNameListHead(@MAP.FileMenuState.MapNameHead)^ := FileNameNode;
end;

{ ADDRESS: ENGLISH 0x00081339 }
{ ADDRESS: MAIN 0x0008106f }
function GetFileMenuMapNameAt(Index: Integer): string;
var
  NodeIndex: Integer;
  Node: PFileNameNode;
begin
  NodeIndex := 0;
  Node := PFileNameListHead(@MAP.FileMenuState.MapNameHead)^;
  while (NodeIndex < Index) and (Node <> nil) do
  begin
    Inc(NodeIndex);
    Node := Node^.Next;
  end;
  if Node <> nil then
    GetFileMenuMapNameAt := Node^.Text
  else
    GetFileMenuMapNameAt := 'Fehler!!';
end;

{ ADDRESS: ENGLISH 0x000813af }
{ ADDRESS: MAIN 0x000810e5 }
procedure ScanFileMenuMaps;
var
  Search: TSearchRec;
  FileCount: Integer;
begin
  ClearFileMenuMapCache;
  FileCount := 0;
  if FindFirst(PShortString(@MAP.MapScenarioSoundPaths.MapDirectory)^ + '*.map', faAnyFile, Search) = 0 then
  begin
    Delete(Search.Name, Length(Search.Name) - 3, 4);
    PrependFileMenuMapName(Search.Name);
    FileCount := 1;
    while FindNext(Search) = 0 do
    begin
      Delete(Search.Name, Length(Search.Name) - 3, 4);
      PrependFileMenuMapName(Search.Name);
      Inc(FileCount);
    end;
  end;
  MAP.FileMenuState.MapCount := FileCount;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0008143f }
{ ADDRESS: MAIN 0x00081175 }
procedure PopulateFileMenuMapList(Window: PFileMenuControlView);
var
  RowIndex: Integer;
begin
  if MAP.FileMenuState.MapListCached = 0 then
  begin
    ScanFileMenuMaps;
    MAP.FileMenuState.MapListCached := 1;
  end;
  with Window^.FileListState do
  begin
    for RowIndex := 1 to Integer(MAP.FileMenuState.MapCount) do
      FileNames^[RowIndex] := GetFileMenuMapNameAt(RowIndex - 1);
    RowCount := Integer(MAP.FileMenuState.MapCount);
    FirstVisibleRow := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x000814bc }
{ ADDRESS: MAIN 0x000811f2 }
procedure DrawFileMenuCaptions(Window: PMenuImageView);
begin
{$IFDEF ENGLISH}{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
    DrawGermanRetailFileMenuCaptions(Window);
    Exit;
  end;
{$ENDIF}{$ENDIF}
  DrawFileMenuButtonCaption(8, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], @Window^);
  DrawFileMenuButtonCaption(10, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[8], @Window^);
{$IFDEF ENGLISH}
  DrawFileMenuButtonCaption(13, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[24], @Window^);
  DrawFileMenuButtonCaption(15, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
  DrawFileMenuButtonCaption(17, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
  DrawFileMenuButtonCaption(21, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
  DrawFileMenuButtonCaption(19, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
{$ELSE}
  DrawFileMenuButtonCaption(13, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[9], @Window^);
  DrawFileMenuButtonCaption(15, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[10], @Window^);
  DrawFileMenuButtonCaption(19, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
  DrawFileMenuButtonCaption(17, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
{$ENDIF}
  DrawBitmapText(Window^.Image, 1, PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Top + 1,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Right - PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[2].Left,
    1, 1, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[6]);
end;

{ ADDRESS: MAIN 0x000812be }
procedure TDateimenue.FormShow(Sender: TObject);
var
  SourceDC, DestinationDC: HDC;
begin
  SCHIRM.PauseMainAnimationTimer;
  HELP.CollapseControlHeight(TControl(@PByteValue(MAP.ContextHintFormSlot.FormPointer)^));
  DATEN.SaveAndDisableOtherWindows(2);
  TForm(MAP.FileMenuState.FormPtr).ClientWidth := PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[0].Right + 1;
  TForm(MAP.FileMenuState.FormPtr).ClientHeight := PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[0].Bottom + 1;
  Dateimenuebild.Top := 0;
  Dateimenuebild.Left := 0;
  Dateimenuebild.Width := PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[0].Right + 1;
  Dateimenuebild.Height := PFileMenuBoundsRows(@FileEndMenuBoundsBytes[0])^[0].Bottom + 1;
  MAP.FileMenuState.BackgroundBitmapPtr := Graphics.TBitmap.Create;
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
  Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).LoadFromFile(MAP.BitmapDirectory + 'datwin1c.BMP');
  end
  else
  begin
{$ENDIF}
  Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).LoadFromFile(MAP.UpgradeDirectoryPath + 'datwin1d.BMP');
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
  Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).LoadFromFile(MAP.BitmapDirectory + 'datwin1c.BMP');
{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(Dateimenuebild).Handle;
{$ELSE}
  DestinationDC := Dateimenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, 0, 0, TForm(MAP.FileMenuState.FormPtr).ClientWidth,
    TForm(MAP.FileMenuState.FormPtr).ClientHeight, SourceDC, 0, 0, SRCCOPY);
{$IFDEF HD}
  PrepareScaledBitmap(Dateimenuebild);
  ScalePanel(Self, Dateimenuebild);
  Left := (Screen.Width - Width) div 2;
  Top := (Screen.Height - Height) div 2;
{$ENDIF}
  DrawFileMenuCaptions(@PMenuImageView(Self)^);
  PNativeFileList(@FileListState)^.Initialize(
    @MAP.SharedButtonBitmaps[4], 9, 10, 15, 97, 46, 96, 108);
  PNativeFileListDownButton(@FileListDownButton)^.Initialize(
    @MAP.SharedButtonBitmaps[5], @MAP.SharedButtonBitmaps[6], '', 9, 130, 159, 28, 17);
  PNativeFileListUpButton(@FileListUpButton)^.Initialize(
    @MAP.SharedButtonBitmaps[7], @MAP.SharedButtonBitmaps[8], '', 9, 130, 25, 28, 17);
  PNativeFileNameInput(@FileNameInput)^.Initialize(8, '', 9, 11, 8, 90, 79, 19);
  FileNameInput.Enable(Dateimenuebild);
  MAP.FileMenuState.MapListCached := 0;
  PopulateFileMenuMapList(@PFileMenuControlView(Self)^);
  UIBASE.PBitmapList(@FileListState)^.Enable(Dateimenuebild);
  FileListUpButton.Enable(Dateimenuebild);
  FileListDownButton.Enable(Dateimenuebild);
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(ModeButtonFileMenu);
  Dateimenuebild.Refresh;
end;

{ ADDRESS: MAIN 0x00081525 }
procedure TDateimenue.FormHide(Sender: TObject);
begin
  UIBASE.TBitmapList(FileListState).Destroy;
  TObject(MAP.FileMenuState.BackgroundBitmapPtr).Free;
  DATEN.RestoreWindowEnabledStates;
end;

{ ADDRESS: MAIN 0x0008154d }
procedure ResetFileMenuState;
begin
  MAP.FileMenuState.PressedRegion := 0;
  MAP.FileMenuState.NameEntryAction := 2;
  MAP.FileMenuState.MapListCached := 0;
  ClearFileMenuListHead;
end;

{ ADDRESS: MAIN 0x00081564 }
procedure ReadStateHook(var StateFile: file);
begin
end;

{ ADDRESS: MAIN 0x0008156b }
procedure WriteStateHook(var StateFile: file);
begin
end;

{ ADDRESS: ENGLISH 0x00081852 }
{ ADDRESS: MAIN 0x00081572 }
procedure TDateimenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr, FileNameInput) then
    Dateimenuebild.Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      VK_ESCAPE, VK_SPACE:
        begin
          Hide;
          SCHIRM.ResumeMainAnimationTimer;
        end;
      VK_RETURN:
        begin
          FileNameInput.Focused := 1;
          FileNameInput.RestoreBackground(Dateimenuebild, UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
          FileNameInput.Draw(Dateimenuebild);
        end;
      Ord('L'): LoadSelectedFileMenuGame(PFileMenuControlView(Self)^);
      Ord('S'): ActivateFileMenuSave(PFileMenuControlView(Self)^);
      Ord('Q'):
        begin
          Hide;
          TForm(MAP.EndFormPtr).Show;
        end;
{$IFDEF ENGLISH}
      Ord('D'): DeleteSelectedMapFile(PFileMenuControlView(Self)^);
{$ENDIF}
      Ord('N'): DATEN.ReturnToStartMenu;
      VK_UP:
        with TDateimenue(MAP.FileMenuState.FormPtr).FileListState do
          if Integer(SelectedRowIndex) > 1 then
          begin
            Dec(SelectedRowIndex);
            if Integer(SelectedRowIndex) < FirstVisibleRow then Dec(FirstVisibleRow);
            UIBASE.PBitmapList(@List[0])^.Draw(TDateimenue(MAP.FileMenuState.FormPtr).Dateimenuebild);
          end;
      VK_DOWN:
        with TDateimenue(MAP.FileMenuState.FormPtr).FileListState do
          if Integer(SelectedRowIndex) < RowCount then
          begin
            Inc(SelectedRowIndex);
            if FirstVisibleRow + UIBASE.PBitmapList(@List[0])^.VisibleCapacity <= Integer(SelectedRowIndex) then
              Inc(FirstVisibleRow);
            UIBASE.PBitmapList(@List[0])^.Draw(TDateimenue(MAP.FileMenuState.FormPtr).Dateimenuebild);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = VK_F4) then
  begin
    Key := 255;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  Dateimenuebild.Refresh;
end;
end.
