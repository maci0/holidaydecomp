unit Datmenu;
{ Reconstructed Pascal unit for German code segment 8 (16070 bytes).
  Role: form TDateimenue (component count 1).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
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
  TScoreBitmapView = DATVIEWS.TScoreBitmapView;
  PScoreBitmapView = DATVIEWS.PScoreBitmapView;
{$ELSE}
  TImageBitmapFormView = packed record
    Pad17C: array[0..$17B] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    Flag: ShortInt;
  end;
  PImageBitmapFormView = ^TImageBitmapFormView;
  TScoreBitmapView = packed record
    Pad180: array[0..$17F] of Byte;
    PrimaryBitmap: Pointer;
    PressedActionButtonBitmap: Pointer;
    CategoryToggleBitmap: Pointer;
    SelectedCategoryToggleBitmap: Pointer;
    Pad190: array[0..$AF7] of Byte;
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PScoreBitmapView = ^TScoreBitmapView;
{$ENDIF}
  TScoreControlView = packed record
    SkippedBeforeControls: array[0..$18F] of Byte;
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
  ScoreControlViewSizeCheck = 1 div Ord(SizeOf(TScoreControlView) = $1329);
{$ELSE}
  ScoreControlViewSizeCheck = 1 div Ord(SizeOf(TScoreControlView) = $C8D);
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
    Pad: array[0..0] of Byte;
  end;
  PProgressImageAnchor = ^TProgressImageAnchor;
  TProgressIndicatorDispatchView = packed record
    Pad0: array[0..19] of Byte;
    Draw: procedure(Receiver, Image: Pointer);
  end;
  PProgressIndicatorDispatchView = ^TProgressIndicatorDispatchView;
  TProgressIndicatorPrefix = packed record
    Pad0: array[0..8] of Byte;
    DispatchStorage: PProgressIndicatorDispatchView;
    Rest: array[0..5] of Byte;
  end;
  TProgressWindowView = packed record
    Pad22: array[0..$21] of Byte;
    MessageDrawWidth: Word;
    UnresolvedWordAfterMessageWidth: Word;
    Pad26: array[0..$155] of Byte;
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
  PWordValue = ^Word;
  PPointerSlot = ^Pointer;
  PFileNameNode = ^TFileNameNode;
  TFileNameNode = packed record
    Text: string;
    Next: PFileNameNode;
  end;
  PFileNameListHead = ^PFileNameNode;
  PShortString = ^string;
  TContextHintRows = array[0..34] of string[30];
  PContextHintRows = ^TContextHintRows;
  { shortcut: one-row native buffer view; bind its extent when the allocator is recovered. }
  TFileMenuNameRows = array[1..1] of string;
  PFileMenuNameRows = ^TFileMenuNameRows;
  TFileListSelectionView = packed record
    Pad0: array[0..$16] of Byte;
    FileNames: PFileMenuNameRows;
    SelectedRowIndex: Word;
    RowCount, FirstVisibleRow: Integer;
  end;
  TFileMenuListView = packed record
    Pad0: array[0..$292] of Byte;
    Scroll: TFileListSelectionView;
  end;
  PFileMenuListView = ^TFileMenuListView;
  { Unconstructed native dispatch view; its reserved methods install no VMT. }
  TMenuControlDispatchView = object
    Pad: array[0..8] of Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    procedure ReservedDisableSlot; virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure RestoreBackground(Image, Bitmap: Pointer); virtual;
  end;
  PMenuControlDispatchView = ^TMenuControlDispatchView;
  TFileMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  { Target-specific bounds view; existing data owns the rectangles. }
  TFileMenuBoundsRows = array[0..DATEN.FileMenuBoundsCount - 1] of TFileMenuBounds;
  PFileMenuBoundsRows = ^TFileMenuBoundsRows;
  { Common caption bank is allocated and loaded by ENDE. }
  TFileMenuText = DATEN.TCommonMenuCaptions;
  PFileMenuText = DATEN.PCommonMenuCaptions;
  TFileMenuNameInputView=packed record Pad0:array[0..$190]of Byte;Text:string;end;
  PFileMenuNameInputView=^TFileMenuNameInputView;
  TFileList = object(DATEN.TListCallbacks)
    procedure Activate;virtual;
    function HandlePointerEvent(PointerX,PointerY:Word; ShiftState:Byte; Image:Pointer):Boolean;virtual;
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
    Pad: array[0..$1F] of Byte;
    Handler: function(UnresolvedLeadingWord, UnresolvedTrailingWord: Word;
      UnresolvedLeadingPointer, UnresolvedTrailingPointer: Pointer): Byte;
  end;
  PUnusedFileMenuDispatchView = ^TUnusedFileMenuDispatchView;
  TFileMenuItemStorageView = packed record
    Pad: array[0..8] of Byte;
    Disp: PUnusedFileMenuDispatchView;
    Rest: array[0..266] of Byte;
  end;
  TMenuImageView = packed record
    Pad0: array[0..$17B] of Byte;
    Image: Pointer;
    Pad180: array[0..15] of Byte;
    Items: array[0..2] of TFileMenuItemStorageView;
  end;
  PMenuImageView = ^TMenuImageView;
  TProgressMessage = string;
  TProgressMessageTable = array[0..3] of TProgressMessage;
  PProgressMessageTable = ^TProgressMessageTable;
  TScoreCaptionRows = array[0..15] of string;
  PScoreCaptionRows = ^TScoreCaptionRows;
  TScoreCategoryToggleStorage = packed record
    Pad: array[0..281] of Byte;
  end;
  TScoreCategoryView = packed record
    Pad17C: array[0..$17B] of Byte;
    ImageBits: LongInt;
    Pad184: array[0..$351] of Byte;
{$IFDEF ENGLISH}
    CategoryToggles: array[0..12] of TScoreCategoryToggleStorage;
{$ELSE}
    CategoryToggles: array[0..6] of TScoreCategoryToggleStorage;
{$ENDIF}
  end;
  PScoreCategoryView = ^TScoreCategoryView;
  TFileListUpButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFileListDownButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFileNameInput = object(DATEN.TTextInputCallbacks)
    procedure Activate;virtual;
  end;

procedure RestoreFileMenuRegionBackground(RegionIndex: ShortInt; Window: PMenuImageView);
procedure DrawPressedFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
procedure DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
procedure RestoreFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
procedure DrawPressedFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
procedure ActivateFileMenuSave(var Window: TFileMenuNameInputView);
procedure LoadSelectedFileMenuGame(var Window: TFileMenuListView);
procedure PopulateFileMenuMapList(Window: PFileMenuListView);
procedure DrawFileMenuCaptions(Window: PMenuImageView);
procedure ResetFileMenuState;
procedure ReadStateHook(var StateFile: file);
procedure WriteStateHook(var StateFile: file);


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

{$I DATMENU.INC}

{$IFDEF ENGLISH}
procedure DeleteSelectedMapFile(var MenuState: TFileMenuListView);
{$ENDIF}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, DIALOGS, SESSION, HELP, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, WAVEFX,
  SOUND, MAP;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

const
  FileNameInputOffset = $180;
  FileNameFocusOffset = $18F;
  FileListUpButtonOffset = $2B4;
  FileListDownButtonOffset = $3CA;

procedure TMenuControlDispatchView.Activate;
begin
end;

procedure TMenuControlDispatchView.Enable;
begin
end;

procedure TMenuControlDispatchView.ReservedDisableSlot;
begin
end;

procedure TMenuControlDispatchView.Draw;
begin
end;

procedure TMenuControlDispatchView.RestoreBackground;
begin
end;

{ ADDRESS: MAIN 0x00080180 }
procedure TFileList.Activate;
begin
  LoadSelectedFileMenuGame(PFileMenuListView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^);
end;

{ ADDRESS: MAIN 0x00080192 }
function TFileList.HandlePointerEvent(PointerX,PointerY:Word; ShiftState:Byte; Image:Pointer):Boolean;
var Selection:TFileListSelectionView absolute Self;
begin
 if inherited HandlePointerEvent(PointerX,PointerY,ShiftState,Image) then begin
  HandlePointerEvent:=True;
  if (Integer(Selection.SelectedRowIndex)<=Selection.RowCount) and (Integer(Selection.SelectedRowIndex)>=1) then
   PFileMenuNameInputView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Text:=
    Selection.FileNames^[Integer(Selection.SelectedRowIndex)];
  PMenuControlDispatchView(@PFileMenuNameInputView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Pad0[FileNameInputOffset])
    ^.RestoreBackground(
   PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image,@MAP.FileMenuState.BackgroundBitmapPtr);
  PMenuControlDispatchView(@PFileMenuNameInputView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Pad0[FileNameInputOffset])
    ^.Draw(
   PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
 end else HandlePointerEvent:=False;
end;

{ ADDRESS: MAIN 0x00080244 }
procedure TFileListUpButton.Activate;
begin
 with PFileMenuListView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do begin
  if UIBASE.PBitmapList(@Pad0[0])^.CanScrollBackward then begin
   Dec(FirstVisibleRow);
   PMenuControlDispatchView(@Pad0[0])^.Draw(Pointer(PImageBitmapFormView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)
     ^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x00080286 }
procedure TFileListDownButton.Activate;
begin
 with PFileMenuListView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do begin
  if UIBASE.PBitmapList(@Pad0[0])^.CanScrollForward then begin
   Inc(FirstVisibleRow);
   PMenuControlDispatchView(@Pad0[0])^.Draw(Pointer(PImageBitmapFormView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)
     ^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x000802c8 }
procedure TFileNameInput.Activate;
begin
  ActivateFileMenuSave(PFileMenuNameInputView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^);
end;

{$F-}
{ ADDRESS: MAIN 0x000802da }
function IsFileMenuRegionHit(PointerX, PointerY: Integer; RegionIndex: ShortInt): Boolean;
begin
 IsFileMenuRegionHit := GFX.PointWithinBounds(PointerX, PointerY,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Right,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Bottom);
end;
{$F+}

{ ADDRESS: MAIN 0x00080327 }
procedure RestoreFileMenuRegionBackground(RegionIndex: ShortInt; Window: PMenuImageView);
var SourceDC,DestDC:Word;
begin
 SourceDC:=TBitmap(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).Canvas.Handle;
 DestDC:=TImage(Window^.Image).Canvas.Handle;
 WinProcs.BitBlt(DestDC,PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Right-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Left+1,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Bottom-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Top+1,
  SourceDC,PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
    PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,$00CC0020);
end;

{ ADDRESS: MAIN 0x000803e5 }
procedure DrawPressedFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
begin
 DrawBitmapText(Window^.Image,9,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left+3,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top+2,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Right-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
  1,1,Caption);
end;

{ ADDRESS: MAIN 0x00080460 }
procedure DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: PMenuImageView);
begin
 DrawBitmapText(Window^.Image,9,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left+2,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top+1,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Right-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Left,
  1,1,Caption);
end;

{ ADDRESS: ENGLISH 0x000804d9 }
{ ADDRESS: MAIN 0x000804d9 }
procedure RestoreFileMenuButton(RegionIndex: ShortInt; Window: PMenuImageView);
begin
{$IFDEF ENGLISH}
 RestoreFileMenuRegionBackground(RegionIndex,@Window^);
 case RegionIndex of
  8: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[7],@Window^);
  10: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[8],@Window^);
  13: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[24],@Window^);
  15: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[9],@Window^);
  17: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[10],@Window^);
  21: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[3],@Window^);
  19: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[4],@Window^);
 end;
{$ELSE}
 RestoreFileMenuRegionBackground(RegionIndex,@Window^);
 case RegionIndex of
  8: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[7],@Window^);
  10: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[8],@Window^);
  13: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[9],@Window^);
  15: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[10],@Window^);
  19: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[3],@Window^);
  17: DrawFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[4],@Window^);
 end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000805c3 }
{ ADDRESS: MAIN 0x000805a4 }
procedure DrawPressedFileMenuButton(RegionIndex:ShortInt; Window:PMenuImageView);
var SourceDC,DestDC:Word;
begin
{$IFDEF ENGLISH}
 DestDC:=TImage(Window^.Image).Canvas.Handle;
 case RegionIndex of
  1:SourceDC:=TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  8,10,15,17,21,19,13:SourceDC:=TBitmap(MAP.ShutdownObjects[3]).Canvas.Handle;
 end;
 WinProcs.BitBlt(DestDC,PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Right-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex]
    .Left+1,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Bottom-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex]
    .Top+1,
  SourceDC,0,0,$00CC0020);
 case RegionIndex of
  8:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[7],@Window^);
  10:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[8],@Window^);
  13:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[24],@Window^);
  15:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[9],@Window^);
  17:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[10],@Window^);
  21:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[3],@Window^);
  19:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[4],@Window^);
 end;
{$ELSE}
 DestDC:=TImage(Window^.Image).Canvas.Handle;
 case RegionIndex of
  1:SourceDC:=TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  8,10,13,15,19,17:SourceDC:=TBitmap(MAP.ShutdownObjects[3]).Canvas.Handle;
 end;
 WinProcs.BitBlt(DestDC,PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Right-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Left+1,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Bottom-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Top+1,
  SourceDC,0,0,$00CC0020);
 case RegionIndex of
  8:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[7],@Window^);
  10:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[8],@Window^);
  13:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[9],@Window^);
  15:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[10],@Window^);
  19:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[3],@Window^);
  17:DrawPressedFileMenuButtonCaption(RegionIndex,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[4],@Window^);
 end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0008077e }
{ ADDRESS: MAIN 0x0008073c }
procedure TDateimenue.DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
 TFileMenuWindowBytes=array[0..$4DF]of Byte;PFileMenuWindowBytes=^TFileMenuWindowBytes;TFileMenuWords=array[0..1]of
   Word;PFileMenuWords=^TFileMenuWords;
 PFileMenuList=^TBitmapList;PCustomBitmapButton=^TBitmapButton;begin
{$IFDEF ENGLISH}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, $1) then
    begin
      MAP.FileMenuState.PressedRegion := $1;
      DrawPressedFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $14) then
    begin
      MAP.FileMenuState.PressedRegion := $14;
      DrawPressedFileMenuButton($13, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $16) then
    begin
      MAP.FileMenuState.PressedRegion := $16;
      DrawPressedFileMenuButton($15, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $12) then
    begin
      MAP.FileMenuState.PressedRegion := $12;
      DrawPressedFileMenuButton($11, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $9) then
    begin
      MAP.FileMenuState.PressedRegion := $9;
      DrawPressedFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $B) then
    begin
      MAP.FileMenuState.PressedRegion := $B;
      DrawPressedFileMenuButton($A, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $E) then
    begin
      MAP.FileMenuState.PressedRegion := $E;
      DrawPressedFileMenuButton($D, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $10) then
    begin
      MAP.FileMenuState.PressedRegion := $10;
      DrawPressedFileMenuButton($F, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.FileMenuState.PressedRegion := 2;
      WinProcs.GetCursorPos(TPoint(MAP.WindowDragOffset));
      TPoint(MAP.WindowDragOffset).X := TPoint(MAP.WindowDragOffset).X -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Left;
      TPoint(MAP.WindowDragOffset).Y := TPoint(MAP.WindowDragOffset).Y -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Top;
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight := $10;
    end;
  if PFileMenuList(@PFileMenuListView(Self)^.Scroll)^.HandlePointerEvent(X, Y, Byte(Shift), PMenuImageView(Self)^.Image)
    or UIBASE.HandleTextInputPointer(X, Y, PMenuImageView(Self)^.Image, MAP.FileMenuState.BackgroundBitmapPtr,
      PFileMenuWindowBytes(Self)^[FileNameInputOffset])
    or PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListDownButtonOffset])^.HandleMouseDown(X, Y,
      PMenuImageView(Self)^.Image)
    or PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListUpButtonOffset])^.HandleMouseDown(X, Y,
      PMenuImageView(Self)^.Image) then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ELSE}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, $1) then
    begin
      MAP.FileMenuState.PressedRegion := $1;
      DrawPressedFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $12) then
    begin
      MAP.FileMenuState.PressedRegion := $12;
      DrawPressedFileMenuButton($11, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $14) then
    begin
      MAP.FileMenuState.PressedRegion := $14;
      DrawPressedFileMenuButton($13, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $10) then
    begin
      MAP.FileMenuState.PressedRegion := $10;
      DrawPressedFileMenuButton($F, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $9) then
    begin
      MAP.FileMenuState.PressedRegion := $9;
      DrawPressedFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $B) then
    begin
      MAP.FileMenuState.PressedRegion := $B;
      DrawPressedFileMenuButton($A, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $E) then
    begin
      MAP.FileMenuState.PressedRegion := $E;
      DrawPressedFileMenuButton($D, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
(8);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.FileMenuState.PressedRegion := 2;
      WinProcs.GetCursorPos(TPoint(MAP.WindowDragOffset));
      TPoint(MAP.WindowDragOffset).X := TPoint(MAP.WindowDragOffset).X -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Left;
      TPoint(MAP.WindowDragOffset).Y := TPoint(MAP.WindowDragOffset).Y -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Top;
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight := $10;
    end;
  if PFileMenuList(@PFileMenuListView(Self)^.Scroll)^.HandlePointerEvent(X, Y, Byte(Shift), PMenuImageView(Self)^.Image)
    or UIBASE.HandleTextInputPointer(X, Y, PMenuImageView(Self)^.Image, MAP.FileMenuState.BackgroundBitmapPtr,
      PFileMenuWindowBytes(Self)^[FileNameInputOffset])
    or PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListDownButtonOffset])^.HandleMouseDown(X, Y,
      PMenuImageView(Self)^.Image)
    or PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListUpButtonOffset])^.HandleMouseDown(X, Y,
      PMenuImageView(Self)^.Image) then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ENDIF}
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
type
 TFileMenuWindowBytes=array[0..$4DF]of Byte;PFileMenuWindowBytes=^TFileMenuWindowBytes;TFileMenuWords=array[0..1]of
   Word;PFileMenuWords=^TFileMenuWords;
 PFileMenuList=^TBitmapList;PCustomBitmapButton=^TBitmapButton;begin
{$IFDEF ENGLISH}
  if Button = mbLeft then
  begin
    if MAP.FileMenuState.PressedRegion = $1 then
    begin
      RestoreFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $1) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $14 then
    begin
      RestoreFileMenuButton($13, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $14) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $16 then
    begin
      RestoreFileMenuButton($15, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $16) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $12 then
    begin
      RestoreFileMenuButton($11, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $12) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $9 then
    begin
      RestoreFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $9) then LoadSelectedFileMenuGame(PFileMenuListView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 0;
    end
    else if MAP.FileMenuState.PressedRegion = $B then
    begin
      RestoreFileMenuButton($A, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $B) then ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 1;
    end
    else if MAP.FileMenuState.PressedRegion = $E then
    begin
      RestoreFileMenuButton($D, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $E) then DeleteSelectedMapFile(PFileMenuListView(Pointer(Self))^);
    end
    else if MAP.FileMenuState.PressedRegion = $10 then
    begin
      RestoreFileMenuButton($F, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

WAVEFX.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $10) then DATEN.ReturnToStartMenu;
    end
    else if MAP.FileMenuState.PressedRegion = 2 then
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight :=
        PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[0].Bottom + 1;
    MAP.FileMenuState.PressedRegion := 0;
  end;
  if PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListDownButtonOffset])^.HandleMouseUp(X, Y,
    PMenuImageView(Self)^.Image)
    or PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListUpButtonOffset])^.HandleMouseUp(X, Y,
      PMenuImageView(Self)^.Image)
      then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ELSE}
  if Button = mbLeft then
  begin
    if MAP.FileMenuState.PressedRegion = $1 then
    begin
      RestoreFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $1) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $12 then
    begin
      RestoreFileMenuButton($11, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $12) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $14 then
    begin
      RestoreFileMenuButton($13, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $14) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $10 then
    begin
      RestoreFileMenuButton($F, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $10) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $9 then
    begin
      RestoreFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $9) then LoadSelectedFileMenuGame(PFileMenuListView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 0;
    end
    else if MAP.FileMenuState.PressedRegion = $B then
    begin
      RestoreFileMenuButton($A, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $B) then ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 1;
    end
    else if MAP.FileMenuState.PressedRegion = $E then
    begin
      RestoreFileMenuButton($D, @PByteValue(Pointer(Self))^);
      TImage(PMenuImageView(Self)^.Image).Refresh;

SOUND.PlaySoundEffect
($A);
      if IsFileMenuRegionHit(X, Y, $E) then DATEN.ReturnToStartMenu;
    end
    else if MAP.FileMenuState.PressedRegion = 2 then
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight :=
        PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[0].Bottom + 1;
    MAP.FileMenuState.PressedRegion := 0;
  end;
  if PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListDownButtonOffset])^.HandleMouseUp(X, Y,
    PMenuImageView(Self)^.Image)
    or PCustomBitmapButton(@PFileMenuWindowBytes(Self)^[FileListUpButtonOffset])^.HandleMouseUp(X, Y,
      PMenuImageView(Self)^.Image)
      then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00080cd3 }
procedure TDateimenue.EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = $0D then begin
    if MAP.FileMenuState.NameEntryAction = 1 then
      ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^)
    else if MAP.FileMenuState.NameEntryAction = 0 then
      LoadSelectedFileMenuGame(PFileMenuListView(Pointer(Self))^);
    Key := $FF;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00080d0f }
function IsValidSaveFileBaseName(Src: string): Boolean;
var
  I: Integer;
begin
  IsValidSaveFileBaseName := True;
  if Length(Src) < 1 then
    IsValidSaveFileBaseName := False
  else if Length(Src) > 8 then
    IsValidSaveFileBaseName := False
  else if not ((((Src[1] >= 'a') and (Src[1] <= 'z')) or
                ((Src[1] >= 'A') and (Src[1] <= 'Z')))) then
    IsValidSaveFileBaseName := False
  else
    for I := 2 to Length(Src) do
      if not ((((Src[I] >= 'a') and (Src[I] <= 'z')) or
               ((Src[I] >= 'A') and (Src[I] <= 'Z')) or
               ((Src[I] >= '0') and (Src[I] <= '9')) or
               (Src[I] = '_'))) then
        IsValidSaveFileBaseName := False;
end;
{$F+}

{ ADDRESS: MAIN 0x00080e03 }
procedure ActivateFileMenuSave(var Window:TFileMenuNameInputView);
begin
 if Window.Pad0[$18F]<>0 then begin
  if IsValidSaveFileBaseName(Window.Text) then begin
   Screen.Cursor:=-11;
   MONITOR.SaveGameToFile(PShortString(@MAP.MapScenarioSoundPaths.MapDirectory)^+Window.Text+'.map');
   MAP.FileMenuState.MapListCached:=0;
   PMenuControlDispatchView(@PFileMenuListView(@Window)^.Scroll)^.RestoreBackground(PMenuImageView(@Window)^.Image,
     @MAP.FileMenuState.BackgroundBitmapPtr);
   PopulateFileMenuMapList(@PFileMenuListView(@Window)^);
   PMenuControlDispatchView(@PFileMenuListView(@Window)^.Scroll)^.Draw(PMenuImageView(@Window)^.Image);
   Screen.Cursor:=0;
{$IFDEF ENGLISH}
  end else
    case MAP.LocaleMode of
      0: MessageDlg('Dateiname ung'#252'ltig',mtError,[mbOK],0);
      3: MessageDlg('Non valable nom de fichier',mtError,[mbOK],0);
      1, 2: MessageDlg('Invalid Filename',mtError,[mbOK],0);
    end;
{$ELSE}
  end else MessageDlg('Dateiname ung'#252'ltig',mtError,[mbOK],0);
{$ENDIF}
 end else begin
  Window.Pad0[$18F]:=1;
  PMenuControlDispatchView(@Window.Pad0[FileNameInputOffset])^.RestoreBackground(PMenuImageView(@Window)^.Image,
    @MAP.FileMenuState.BackgroundBitmapPtr);
  PMenuControlDispatchView(@Window.Pad0[FileNameInputOffset])^.Draw(PMenuImageView(@Window)^.Image);
 end;
 TImage(PMenuImageView(@Window)^.Image).Refresh;
end;

{ ADDRESS: MAIN 0x00080f27 }
procedure LoadSelectedFileMenuGame(var Window:TFileMenuListView);
begin
 if (Integer(Window.Scroll.SelectedRowIndex)<=Window.Scroll.RowCount) and
    (Integer(Window.Scroll.SelectedRowIndex)>=1) then begin
  Screen.Cursor:=-11;
  DATEN.RestoreMainMapScrollbarBackgrounds;
  MONITOR.LoadSavedGame(PShortString(@MAP.MapScenarioSoundPaths.MapDirectory)^+
    Window.Scroll.FileNames^[Integer(Window.Scroll.SelectedRowIndex)]+'.map');
  Screen.Cursor:=0;
  DATEN.RefreshGameWindowState;
  TControl(@Window).BringToFront;
 end;
end;

{$IFDEF ENGLISH}
{$F+}
{ ADDRESS: ENGLISH 0x0008110c }
procedure DeleteSelectedMapFile(var MenuState: TFileMenuListView);
var Prompt: string;
begin
  if (Integer(MenuState.Scroll.SelectedRowIndex) <= MenuState.Scroll.RowCount) and
     (Integer(MenuState.Scroll.SelectedRowIndex) >= 1) then begin
    case MAP.LocaleMode of
      0: Prompt := 'Wirklich loeschen?';
      3: Prompt := 'Vous '#234'tes s'#251'r?';
      1, 2: Prompt := 'Are you sure?';
    end;
    if MessageDlg(Prompt, mtConfirmation, [mbOK, mbCancel], 0) = mrOK then begin
      Screen.Cursor := -11;
      DeleteFile(MAP.MapScenarioSoundPaths.MapDirectory +
        MenuState.Scroll.FileNames^[Integer(MenuState.Scroll.SelectedRowIndex)] + '.map');
      MAP.FileMenuState.MapListCached := 0;
      PMenuControlDispatchView(@MenuState.Scroll)^.RestoreBackground(
        PMenuImageView(@MenuState)^.Image, @MAP.FileMenuState.BackgroundBitmapPtr);
      PopulateFileMenuMapList(@MenuState);
      PMenuControlDispatchView(@MenuState.Scroll)^.Draw(PMenuImageView(@MenuState)^.Image);
      Screen.Cursor := 0;
      PFileMenuNameInputView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Text := '';
      PMenuControlDispatchView(@PFileMenuNameInputView(
        PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Pad0[$180])^.RestoreBackground(
        PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image, @MAP.FileMenuState.BackgroundBitmapPtr);
      TImage(PMenuImageView(@MenuState)^.Image).Refresh;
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
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x00081287 }
{ ADDRESS: MAIN 0x00080fbd }
procedure ClearFileMenuMapCache;
var FollowingNode: PFileNameNode;
begin
  while PFileNameListHead(@MAP.FileMenuState.MapNameHead)^ <> nil do begin
    FollowingNode := PFileNameListHead(@MAP.FileMenuState.MapNameHead)^^.Next;
    FreeMem(PFileNameListHead(@MAP.FileMenuState.MapNameHead)^, $104);
    PFileNameListHead(@MAP.FileMenuState.MapNameHead)^ := FollowingNode;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x000812c9 }
{ ADDRESS: MAIN 0x00080fff }
procedure PrependFileMenuMapName(FileName: string);
var FileNameNode: PFileNameNode;
begin
  GetMem(FileNameNode, $104);
  FileNameNode^.Next := PFileNameListHead(@MAP.FileMenuState.MapNameHead)^;
  FileNameNode^.Text := FileName;
  PFileNameListHead(@MAP.FileMenuState.MapNameHead)^ := FileNameNode;
end;
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x00081339 }
{ ADDRESS: MAIN 0x0008106f }
function GetFileMenuMapNameAt(Index: Integer): string;
var NodeIndex: Integer; Node: PFileNameNode;
begin
  NodeIndex := 0;
  Node := PFileNameListHead(@MAP.FileMenuState.MapNameHead)^;
  while (NodeIndex < Index) and (Node <> nil) do begin
    Inc(NodeIndex);
    Node := Node^.Next;
  end;
  if Node <> nil then GetFileMenuMapNameAt := Node^.Text
  else GetFileMenuMapNameAt := 'Fehler!!';
end;
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x000813af }
{ ADDRESS: MAIN 0x000810e5 }
procedure ScanFileMenuMaps;
var Search: TSearchRec; FileCount: Integer;
begin
  ClearFileMenuMapCache;
  FileCount := 0;
  if FindFirst(PShortString(@MAP.MapScenarioSoundPaths.MapDirectory)^ + '*.map', $3F, Search) = 0 then begin
    Delete(Search.Name, Length(Search.Name) - 3, 4);
    PrependFileMenuMapName(Search.Name);
    FileCount := 1;
    while FindNext(Search) = 0 do begin
      Delete(Search.Name, Length(Search.Name) - 3, 4);
      PrependFileMenuMapName(Search.Name);
      Inc(FileCount);
    end;
  end;
  PWordValue(@MAP.FileMenuState.MapCount)^ := FileCount;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0008143f }
{ ADDRESS: MAIN 0x00081175 }
procedure PopulateFileMenuMapList(Window: PFileMenuListView);
var RowIndex: Integer;
begin
  if MAP.FileMenuState.MapListCached = 0 then begin
    ScanFileMenuMaps;
    MAP.FileMenuState.MapListCached := 1;
  end;
  with Window^.Scroll do begin
    for RowIndex := 1 to Integer(PWordValue(@MAP.FileMenuState.MapCount)^) do
      FileNames^[RowIndex] := GetFileMenuMapNameAt(RowIndex - 1);
    RowCount := Integer(PWordValue(@MAP.FileMenuState.MapCount)^);
    FirstVisibleRow := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x000814bc }
{ ADDRESS: MAIN 0x000811f2 }
procedure DrawFileMenuCaptions(Window: PMenuImageView);
begin
{$IFDEF ENGLISH}
 DrawFileMenuButtonCaption(8,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[7],@Window^);
 DrawFileMenuButtonCaption(10,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[8],@Window^);
 DrawFileMenuButtonCaption(13,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[24],@Window^);
 DrawFileMenuButtonCaption(15,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[9],@Window^);
 DrawFileMenuButtonCaption(17,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[10],@Window^);
 DrawFileMenuButtonCaption(21,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[3],@Window^);
 DrawFileMenuButtonCaption(19,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[4],@Window^);
 DrawBitmapText(Window^.Image,1,PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2].Left,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2].Top+1,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2].Right-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2].Left,
  1,1,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[6]);
{$ELSE}
 DrawFileMenuButtonCaption(8,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[7],@Window^);
 DrawFileMenuButtonCaption(10,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[8],@Window^);
 DrawFileMenuButtonCaption(13,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[9],@Window^);
 DrawFileMenuButtonCaption(15,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[10],@Window^);
 DrawFileMenuButtonCaption(19,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[3],@Window^);
 DrawFileMenuButtonCaption(17,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[4],@Window^);
 DrawBitmapText(Window^.Image,1,PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2].Left,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2].Top+1,
  PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2]
    .Right-PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[2].Left,
  1,1,PFileMenuText(MAP.SharedTextPointers.CommonCaptionsPtr)^[6]);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000812be }
procedure TDateimenue.FormShow;
type
 TFileMenuWindowBytes=array[0..$4DF]of Byte;PFileMenuWindowBytes=^TFileMenuWindowBytes;
var SourceDC,DestDC:Word;
begin
  SCHIRM.PauseMainAnimationTimer;
  HELP.CollapseControlHeight(TControl(@PByteValue(MAP.ContextHintFormSlot.FormPointer)^));
  DATEN.SaveAndDisableOtherWindows(2);
  TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientWidth:=PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[0].Right+1;
  TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight:=PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[0].Bottom+1;
  TImage(PMenuImageView(Self)^.Image).Top:=0;
  TImage(PMenuImageView(Self)^.Image).Left:=0;
  TImage(PMenuImageView(Self)^.Image).Width:=PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[0].Right+1;
  TImage(PMenuImageView(Self)^.Image).Height:=PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[0].Bottom+1;
  PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^:=TBitmap.Create;
{$IFDEF ENGLISH}
  TBitmap(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).LoadFromFile(MAP.UpgradeDirectoryPath+'datwin1d.BMP');
{$ELSE}
  TBitmap(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).LoadFromFile(MAP.BitmapDirectory+'datwin1c.BMP');
{$ENDIF}
  SourceDC:=TBitmap(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).Canvas.Handle;
  DestDC:=TImage(PMenuImageView(Self)^.Image).Canvas.Handle;
  WinProcs.BitBlt(DestDC,0,0,TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientWidth,
   TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight,SourceDC,0,0,$00CC0020);
  DrawFileMenuCaptions(@PMenuImageView(Self)^);
  PNativeFileList(@PFileMenuListView(Self)^.Scroll)^.Initialize(
   @MAP.ShutdownObjects[4],9,10,15,97,46,96,108);
  PNativeFileListDownButton(@PFileMenuWindowBytes(Self)^[FileListDownButtonOffset])^.Initialize(
   @MAP.ShutdownObjects[5],@MAP.ShutdownObjects[6],'',9,130,159,28,17);
  PNativeFileListUpButton(@PFileMenuWindowBytes(Self)^[FileListUpButtonOffset])^.Initialize(
   @MAP.ShutdownObjects[7],@MAP.ShutdownObjects[8],'',9,130,25,28,17);
  PNativeFileNameInput(@PFileMenuWindowBytes(Self)^[FileNameInputOffset])^.Initialize(8,'',9,11,8,90,79,19);
  PMenuControlDispatchView(@PFileMenuWindowBytes(Self)^[FileNameInputOffset])^.Enable(PMenuImageView(Self)^.Image);
  MAP.FileMenuState.MapListCached:=0;
  PopulateFileMenuMapList(@PFileMenuListView(Self)^);
  PMenuControlDispatchView(@PFileMenuListView(Self)^.Scroll)^.Enable(PMenuImageView(Self)^.Image);
  PMenuControlDispatchView(@PFileMenuWindowBytes(Self)^[FileListUpButtonOffset])^.Enable(PMenuImageView(Self)^.Image);
  PMenuControlDispatchView(@PFileMenuWindowBytes(Self)^[FileListDownButtonOffset])^.Enable(PMenuImageView(Self)^.Image);

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(0);
  TImage(PMenuImageView(Self)^.Image).Refresh;
end;

{ ADDRESS: MAIN 0x00081525 }
procedure TDateimenue.FormHide;
begin
  UIBASE.TBitmapList(PFileMenuListView(Self)^.Scroll).Destroy;
  TObject(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).Free;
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
type
 TFileMenuWindowBytes=array[0..$4DF]of Byte;PFileMenuWindowBytes=^TFileMenuWindowBytes;begin
{$IFDEF ENGLISH}
  if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), PMenuImageView(Self)^.Image, MAP.FileMenuState.BackgroundBitmapPtr,
    PFileMenuWindowBytes(Self)^[FileNameInputOffset]) then
    TImage(PMenuImageView(Self)^.Image).Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $20:
        begin
          Hide;
          SCHIRM.ResumeMainAnimationTimer;
        end;
      $0D:
        begin
          PFileMenuWindowBytes(Self)^[FileNameFocusOffset] := 1;
          PMenuControlDispatchView(@PFileMenuWindowBytes(Self)^[FileNameInputOffset])
            ^.RestoreBackground(PMenuImageView(Self)^.Image, @MAP.FileMenuState.BackgroundBitmapPtr);
          PMenuControlDispatchView(@PFileMenuWindowBytes(Self)^[FileNameInputOffset])^.Draw(PMenuImageView(Self)^.Image);
        end;
      $4C: LoadSelectedFileMenuGame(PFileMenuListView(Pointer(Self))^);
      $53: ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^);
      $51:
        begin
          Hide;
          TForm(MAP.EndFormPtr).Show;
        end;
      $44: DeleteSelectedMapFile(PFileMenuListView(Pointer(Self))^);
      $4E: DATEN.ReturnToStartMenu;
      $26:
        with PFileMenuListView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) > 1 then
          begin
            Dec(SelectedRowIndex);
            if Integer(SelectedRowIndex) < FirstVisibleRow then Dec(FirstVisibleRow);
            PMenuControlDispatchView(@Pad0[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
      $28:
        with PFileMenuListView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) < RowCount then
          begin
            Inc(SelectedRowIndex);
            if FirstVisibleRow + UIBASE.PBitmapList(@Pad0[0])^.VisibleCapacity <=
              Integer(SelectedRowIndex) then Inc(FirstVisibleRow);
            PMenuControlDispatchView(@Pad0[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = $73) then
  begin
    Key := $FF;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  TImage(PMenuImageView(Self)^.Image).Refresh;
{$ELSE}
  if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), PMenuImageView(Self)^.Image, MAP.FileMenuState.BackgroundBitmapPtr,
    PFileMenuWindowBytes(Self)^[FileNameInputOffset]) then
    TImage(PMenuImageView(Self)^.Image).Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $20:
        begin
          Hide;
          SCHIRM.ResumeMainAnimationTimer;
        end;
      $0D:
        begin
          PFileMenuWindowBytes(Self)^[FileNameFocusOffset] := 1;
          PMenuControlDispatchView(@PFileMenuWindowBytes(Self)^[FileNameInputOffset])
            ^.RestoreBackground(PMenuImageView(Self)^.Image, @MAP.FileMenuState.BackgroundBitmapPtr);
          PMenuControlDispatchView(@PFileMenuWindowBytes(Self)^[FileNameInputOffset])^.Draw(PMenuImageView(Self)^.Image);
        end;
      $4C: LoadSelectedFileMenuGame(PFileMenuListView(Pointer(Self))^);
      $53: ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^);
      $51:
        begin
          Hide;
          TForm(MAP.EndFormPtr).Show;
        end;
      $4E: DATEN.ReturnToStartMenu;
      $26:
        with PFileMenuListView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) > 1 then
          begin
            Dec(SelectedRowIndex);
            if Integer(SelectedRowIndex) < FirstVisibleRow then Dec(FirstVisibleRow);
            PMenuControlDispatchView(@Pad0[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
      $28:
        with PFileMenuListView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) < RowCount then
          begin
            Inc(SelectedRowIndex);
            if FirstVisibleRow + UIBASE.PBitmapList(@Pad0[0])^.VisibleCapacity <=
              Integer(SelectedRowIndex) then Inc(FirstVisibleRow);
            PMenuControlDispatchView(@Pad0[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = $73) then
  begin
    Key := $FF;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  TImage(PMenuImageView(Self)^.Image).Refresh;
{$ENDIF}
end;
end.
