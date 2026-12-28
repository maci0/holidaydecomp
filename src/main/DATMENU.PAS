unit Datmenu;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form TDateimenue (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
  PFileNameNode = ^TFileNameNode;
  TFileNameNode = packed record
    Text: string;
    Next: PFileNameNode;
  end;
  { One-row view of the native name buffer; its row count is not recovered. }
  TFileMenuNameRows = array[1..1] of string;
  PFileMenuNameRows = ^TFileMenuNameRows;
  TFileMenuBounds = packed record
    Left, Top, Right, Bottom: SmallInt;
  end;
  { Target-specific bounds view; existing data owns the rectangles. }
  TFileMenuBoundsRows = array[0..DATEN.FileMenuBoundsCount - 1] of TFileMenuBounds;
  TFileList = object(DATEN.TListCallbacks)
    procedure Activate; virtual;
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean; virtual;
  end;
  THighScoreEntry = packed record
    EntryLabelText, RecordedDateText: string[20];
    RatingScore: LongInt;
    NetWorthText: string[20];
  end;
{$IFDEF EXPANDED}
  TLegacyHighScoreTable = array[0..9, 0..6] of THighScoreEntry;
  PLegacyHighScoreTable = ^TLegacyHighScoreTable;
  TAdditionalHighScoreCaptions = array[0..5] of string;
  PAdditionalHighScoreCaptions = ^TAdditionalHighScoreCaptions;
  THighScoreTable = array[0..9, 0..13] of THighScoreEntry;
{$ELSE}
  THighScoreTable = array[0..9, 0..6] of THighScoreEntry;
{$ENDIF}
  PHighScoreTable = ^THighScoreTable;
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

procedure ResetFileMenuState;
procedure ReadFileMenuStateHook(var StateFile: file);
procedure WriteFileMenuStateHook(var StateFile: file);

type
  TDateimenue = class(TForm)
    Dateimenuebild: TImage;
  public
    FileNameInput: UIBASE.TTextInput;
    FileList: UIBASE.TBitmapList;
    FileListUpButton, FileListDownButton: UIBASE.TBitmapButton;
    procedure RestoreFileMenuRegionBackground(RegionIndex: ShortInt);
    procedure DrawPressedFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string);
    procedure DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string);
    procedure RestoreFileMenuButton(RegionIndex: ShortInt);
    procedure DrawPressedFileMenuButton(RegionIndex: ShortInt);
    procedure ActivateFileMenuSave;
    procedure LoadSelectedFileMenuGame;
    procedure PopulateFileMenuMapList;
    procedure DrawFileMenuCaptions;
{$IFDEF EXPANDED}
    procedure DeleteSelectedMapFile;
{$ENDIF}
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

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, DIALOGS, SESSION, MODEBAR, HELP, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, WAVEFX,
  SOUND, MAP;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, MODEBAR, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, HELP, SOUND, WAVEFX, MAP;
{$ENDIF}

const
  FileMenuRegionWindow = 0;
  FileMenuRegionClose = 1;
  FileMenuRegionTitleBar = 2;
  FileMenuRegionLoad = 8;
  FileMenuRegionLoadHit = 9;
  FileMenuRegionSave = 10;
  FileMenuRegionSaveHit = 11;
{$IFDEF EXPANDED}
  FileMenuRegionDelete = 13;
  FileMenuRegionDeleteHit = 14;
  FileMenuRegionNewGame = 15;
  FileMenuRegionNewGameHit = 16;
  FileMenuRegionQuit = 17;
  FileMenuRegionQuitHit = 18;
  FileMenuRegionCancel = 19;
  FileMenuRegionCancelHit = 20;
  FileMenuRegionConfirm = 21;
  FileMenuRegionConfirmHit = 22;
{$ELSE}
  FileMenuRegionNewGame = 13;
  FileMenuRegionNewGameHit = 14;
  FileMenuRegionQuit = 15;
  FileMenuRegionQuitHit = 16;
  FileMenuRegionCancel = 17;
  FileMenuRegionCancelHit = 18;
  FileMenuRegionConfirm = 19;
  FileMenuRegionConfirmHit = 20;
{$ENDIF}
{$IFDEF PLUS}
  GermanFileMenuRegionNewGame = 13;
  GermanFileMenuRegionNewGameHit = 14;
  GermanFileMenuRegionQuit = 15;
  GermanFileMenuRegionQuitHit = 16;
  GermanFileMenuRegionCancel = 19;
  GermanFileMenuRegionCancelHit = 20;
  GermanFileMenuRegionConfirm = 21;
  GermanFileMenuRegionConfirmHit = 22;
{$ENDIF}
  FileMenuActionLoad = 0;
  FileMenuActionSave = 1;
  FileMenuActionNone = 2;

var
  FileMenuForm: TDateimenue absolute MAP.FileMenuStorage;
  FileMenuBounds: TFileMenuBoundsRows absolute FileEndMenuBoundsBytes;
  DragOffset: TPoint absolute MAP.WindowDragOffset;

{ ADDRESS: ENGLISH 0x00080180 }
{ ADDRESS: ERWEITERT 0x00080180 }
{ ADDRESS: MAIN 0x00080180 }
procedure TFileList.Activate;
begin
  FileMenuForm.LoadSelectedFileMenuGame;
end;

{ ADDRESS: ENGLISH 0x00080192 }
{ ADDRESS: ERWEITERT 0x00080192 }
{ ADDRESS: MAIN 0x00080192 }
function TFileList.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean;
begin
  if inherited HandlePointerEvent(PointerX, PointerY, ShiftState, Image) then
  begin
    HandlePointerEvent := True;
    if (SelectedIndex <= ItemCount) and (SelectedIndex >= 1) then
      FileMenuForm.FileNameInput.Text := PFileMenuNameRows(Items)^[SelectedIndex];
    FileMenuForm.FileNameInput.RestoreBackground(
      FileMenuForm.Dateimenuebild,
      UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
    FileMenuForm.FileNameInput.Draw(FileMenuForm.Dateimenuebild);
  end
  else
    HandlePointerEvent := False;
end;

{ ADDRESS: ENGLISH 0x00080244 }
{ ADDRESS: ERWEITERT 0x00080244 }
{ ADDRESS: MAIN 0x00080244 }
procedure TFileListUpButton.Activate;
begin
  with FileMenuForm.FileList do
    if CanScrollBackward then
    begin
      Dec(FirstVisibleIndex);
      Draw(FileMenuForm.Dateimenuebild);
    end;
end;

{ ADDRESS: ENGLISH 0x00080286 }
{ ADDRESS: ERWEITERT 0x00080286 }
{ ADDRESS: MAIN 0x00080286 }
procedure TFileListDownButton.Activate;
begin
  with FileMenuForm.FileList do
    if CanScrollForward then
    begin
      Inc(FirstVisibleIndex);
      Draw(FileMenuForm.Dateimenuebild);
    end;
end;

{ ADDRESS: ENGLISH 0x000802c8 }
{ ADDRESS: ERWEITERT 0x000802c8 }
{ ADDRESS: MAIN 0x000802c8 }
procedure TFileNameInput.Activate;
begin
  FileMenuForm.ActivateFileMenuSave;
end;

{$F-}
{ ADDRESS: ENGLISH 0x000802da }
{ ADDRESS: ERWEITERT 0x000802da }
{ ADDRESS: MAIN 0x000802da }
function IsFileMenuRegionHit(PointerX, PointerY: Integer; RegionIndex: ShortInt): Boolean;
begin
  IsFileMenuRegionHit := GFX.PointWithinBounds(PointerX, PointerY,
    FileMenuBounds[RegionIndex].Left,
    FileMenuBounds[RegionIndex].Top,
    FileMenuBounds[RegionIndex].Right,
    FileMenuBounds[RegionIndex].Bottom);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00080327 }
{ ADDRESS: ERWEITERT 0x00080327 }
{ ADDRESS: MAIN 0x00080327 }
procedure TDateimenue.RestoreFileMenuRegionBackground(RegionIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Dateimenuebild).Handle;
{$ELSE}
  DestinationDC := Dateimenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, FileMenuBounds[RegionIndex].Left,
    FileMenuBounds[RegionIndex].Top,
    FileMenuBounds[RegionIndex].Right -
      FileMenuBounds[RegionIndex].Left + 1,
    FileMenuBounds[RegionIndex].Bottom -
      FileMenuBounds[RegionIndex].Top + 1, SourceDC,
    FileMenuBounds[RegionIndex].Left,
    FileMenuBounds[RegionIndex].Top, SRCCOPY);
end;

{ ADDRESS: ENGLISH 0x000803e5 }
{ ADDRESS: ERWEITERT 0x000803e5 }
{ ADDRESS: MAIN 0x000803e5 }
procedure TDateimenue.DrawPressedFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string);
begin
  DrawBitmapText(Dateimenuebild, GFX.FontBody, FileMenuBounds[RegionIndex].Left + 3,
    FileMenuBounds[RegionIndex].Top + 2,
    FileMenuBounds[RegionIndex].Right -
      FileMenuBounds[RegionIndex].Left{$IFDEF PLUS} - 3{$ENDIF}, 1, TextAlignCenter, Caption);
end;

{ ADDRESS: ENGLISH 0x00080460 }
{ ADDRESS: ERWEITERT 0x00080460 }
{ ADDRESS: MAIN 0x00080460 }
procedure TDateimenue.DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string);
begin
  DrawBitmapText(Dateimenuebild, GFX.FontBody, FileMenuBounds[RegionIndex].Left + 2,
    FileMenuBounds[RegionIndex].Top + 1,
    FileMenuBounds[RegionIndex].Right -
      FileMenuBounds[RegionIndex].Left{$IFDEF PLUS} - 3{$ENDIF}, 1, TextAlignCenter, Caption);
end;

{$IFDEF PLUS}
{ German retail media loads 6-button datwin1c.BMP (no Delete button; region 17 has no button bitmap).
  Regions 13/14 map to New Game (caption 9) and regions 15/16 map to Quit (caption 10). }
procedure RestoreGermanRetailFileMenuButton(RegionIndex: ShortInt; Window: TDateimenue);
begin
  Window.RestoreFileMenuRegionBackground(RegionIndex);
  case RegionIndex of
    FileMenuRegionLoad:
      Window.DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionLoad]);
    FileMenuRegionSave:
      Window.DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionSave]);
    GermanFileMenuRegionNewGame:
      Window.DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionNewGame]);
    GermanFileMenuRegionQuit:
      Window.DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionQuit]);
    GermanFileMenuRegionConfirm:
      Window.DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
    GermanFileMenuRegionCancel:
      Window.DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  end;
end;

procedure DrawPressedGermanRetailFileMenuButton(RegionIndex: ShortInt; Window: TDateimenue);
var
  SourceDC, DestinationDC: HDC;
begin
  DestinationDC := LogicalCanvas(Window.Dateimenuebild).Handle;
  case RegionIndex of
    FileMenuRegionClose: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
    FileMenuRegionLoad, FileMenuRegionSave, GermanFileMenuRegionNewGame,
    GermanFileMenuRegionQuit, GermanFileMenuRegionConfirm, GermanFileMenuRegionCancel:
      SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapButtonPressed]).Canvas.Handle;
  else
    Exit;
  end;
  WinProcs.BitBlt(DestinationDC, FileMenuBounds[RegionIndex].Left,
    FileMenuBounds[RegionIndex].Top,
    FileMenuBounds[RegionIndex].Right -
      FileMenuBounds[RegionIndex].Left + 1,
    FileMenuBounds[RegionIndex].Bottom -
      FileMenuBounds[RegionIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case RegionIndex of
    FileMenuRegionLoad:
      Window.DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionLoad]);
    FileMenuRegionSave:
      Window.DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionSave]);
    GermanFileMenuRegionNewGame:
      Window.DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionNewGame]);
    GermanFileMenuRegionQuit:
      Window.DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionQuit]);
    GermanFileMenuRegionConfirm:
      Window.DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
    GermanFileMenuRegionCancel:
      Window.DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  end;
end;

procedure DrawGermanRetailFileMenuCaptions(Window: TDateimenue);
begin
  Window.DrawFileMenuButtonCaption(FileMenuRegionLoad,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionLoad]);
  Window.DrawFileMenuButtonCaption(FileMenuRegionSave,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionSave]);
  Window.DrawFileMenuButtonCaption(GermanFileMenuRegionNewGame,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionNewGame]);
  Window.DrawFileMenuButtonCaption(GermanFileMenuRegionQuit,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionQuit]);
  Window.DrawFileMenuButtonCaption(GermanFileMenuRegionConfirm,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
  Window.DrawFileMenuButtonCaption(GermanFileMenuRegionCancel,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  DrawBitmapText(Window.Dateimenuebild, GFX.FontTitle, FileMenuBounds[FileMenuRegionTitleBar].Left,
    FileMenuBounds[FileMenuRegionTitleBar].Top + 1,
    FileMenuBounds[FileMenuRegionTitleBar].Right - FileMenuBounds[FileMenuRegionTitleBar].Left,
    1, TextAlignCenter, MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionFileMenuTitle]);
end;

procedure HandleGermanRetailFileMenuMouseDown(Window: TDateimenue; X, Y: Integer);
begin
  if IsFileMenuRegionHit(X, Y, FileMenuRegionClose) then
  begin
    MAP.FileMenuState.PressedRegion := FileMenuRegionClose;
    Window.DrawPressedFileMenuButton(FileMenuRegionClose);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionCancelHit) then
  begin
    MAP.FileMenuState.PressedRegion := GermanFileMenuRegionCancelHit;
    Window.DrawPressedFileMenuButton(GermanFileMenuRegionCancel);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionConfirmHit) then
  begin
    MAP.FileMenuState.PressedRegion := GermanFileMenuRegionConfirmHit;
    Window.DrawPressedFileMenuButton(GermanFileMenuRegionConfirm);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionQuitHit) then
  begin
    MAP.FileMenuState.PressedRegion := GermanFileMenuRegionQuitHit;
    Window.DrawPressedFileMenuButton(GermanFileMenuRegionQuit);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, FileMenuRegionLoadHit) then
  begin
    MAP.FileMenuState.PressedRegion := FileMenuRegionLoadHit;
    Window.DrawPressedFileMenuButton(FileMenuRegionLoad);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, FileMenuRegionSaveHit) then
  begin
    MAP.FileMenuState.PressedRegion := FileMenuRegionSaveHit;
    Window.DrawPressedFileMenuButton(FileMenuRegionSave);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionNewGameHit) then
  begin
    MAP.FileMenuState.PressedRegion := GermanFileMenuRegionNewGameHit;
    Window.DrawPressedFileMenuButton(GermanFileMenuRegionNewGame);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end
  else if IsFileMenuRegionHit(X, Y, FileMenuRegionTitleBar) then
  begin
    MAP.FileMenuState.PressedRegion := FileMenuRegionTitleBar;
    WinProcs.GetCursorPos(DragOffset);
    DragOffset.X := DragOffset.X - FileMenuForm.Left;
    DragOffset.Y := DragOffset.Y - FileMenuForm.Top;
    FileMenuForm.ClientHeight := 16 * UIScale;
  end;
end;

procedure HandleGermanRetailFileMenuMouseUp(Window: TDateimenue; X, Y: Integer);
begin
  if MAP.FileMenuState.PressedRegion = FileMenuRegionClose then
  begin
    Window.RestoreFileMenuButton(FileMenuRegionClose);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, FileMenuRegionClose) then
    begin
      FileMenuForm.Hide;
      SCHIRM.ResumeMainAnimationTimer;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = GermanFileMenuRegionCancelHit then
  begin
    Window.RestoreFileMenuButton(GermanFileMenuRegionCancel);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionCancelHit) then
    begin
      FileMenuForm.Hide;
      SCHIRM.ResumeMainAnimationTimer;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = GermanFileMenuRegionConfirmHit then
  begin
    Window.RestoreFileMenuButton(GermanFileMenuRegionConfirm);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionConfirmHit) then
    begin
      FileMenuForm.Hide;
      SCHIRM.ResumeMainAnimationTimer;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = GermanFileMenuRegionQuitHit then
  begin
    Window.RestoreFileMenuButton(GermanFileMenuRegionQuit);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionQuitHit) then
    begin
      FileMenuForm.Hide;
      TForm(MAP.EndFormPtr).Show;
    end;
  end
  else if MAP.FileMenuState.PressedRegion = FileMenuRegionLoadHit then
  begin
    Window.RestoreFileMenuButton(FileMenuRegionLoad);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, FileMenuRegionLoadHit) then Window.LoadSelectedFileMenuGame;
    MAP.FileMenuState.NameEntryAction := FileMenuActionLoad;
  end
  else if MAP.FileMenuState.PressedRegion = FileMenuRegionSaveHit then
  begin
    Window.RestoreFileMenuButton(FileMenuRegionSave);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, FileMenuRegionSaveHit) then Window.ActivateFileMenuSave;
    MAP.FileMenuState.NameEntryAction := FileMenuActionSave;
  end
  else if MAP.FileMenuState.PressedRegion = GermanFileMenuRegionNewGameHit then
  begin
    Window.RestoreFileMenuButton(GermanFileMenuRegionNewGame);
    Window.Dateimenuebild.Refresh;
    PlaySoundEffect(SoundButtonLow);
    if IsFileMenuRegionHit(X, Y, GermanFileMenuRegionNewGameHit) then DATEN.ReturnToStartMenu;
  end
  else if MAP.FileMenuState.PressedRegion = FileMenuRegionTitleBar then
    FileMenuForm.ClientHeight :=
      (FileMenuBounds[FileMenuRegionWindow].Bottom + 1) * UIScale;
  MAP.FileMenuState.PressedRegion := 0;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000804d9 }
{ ADDRESS: ERWEITERT 0x000804d9 }
{ ADDRESS: MAIN 0x000804d9 }
procedure TDateimenue.RestoreFileMenuButton(RegionIndex: ShortInt);
begin
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
    RestoreGermanRetailFileMenuButton(RegionIndex, Self);
    Exit;
  end;
{$ENDIF}
  RestoreFileMenuRegionBackground(RegionIndex);
  case RegionIndex of
    FileMenuRegionLoad:
      DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionLoad]);
    FileMenuRegionSave:
      DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionSave]);
{$IFDEF EXPANDED}
    FileMenuRegionDelete:
      DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionDelete]);
{$ENDIF}
    FileMenuRegionNewGame:
      DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionNewGame]);
    FileMenuRegionQuit:
      DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionQuit]);
    FileMenuRegionConfirm:
      DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
    FileMenuRegionCancel:
      DrawFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  end;
end;

{ ADDRESS: ENGLISH 0x000805c3 }
{ ADDRESS: ERWEITERT 0x000805c3 }
{ ADDRESS: MAIN 0x000805a4 }
procedure TDateimenue.DrawPressedFileMenuButton(RegionIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
    DrawPressedGermanRetailFileMenuButton(RegionIndex, Self);
    Exit;
  end;
  DestinationDC := LogicalCanvas(Dateimenuebild).Handle;
{$ELSE}
  DestinationDC := Dateimenuebild.Canvas.Handle;
{$ENDIF}
  case RegionIndex of
    FileMenuRegionClose: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    FileMenuRegionLoad, FileMenuRegionSave, FileMenuRegionNewGame, FileMenuRegionQuit,
    FileMenuRegionConfirm, FileMenuRegionCancel{$IFDEF EXPANDED}, FileMenuRegionDelete{$ENDIF}:
      SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapButtonPressed]).Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC, FileMenuBounds[RegionIndex].Left,
    FileMenuBounds[RegionIndex].Top,
    FileMenuBounds[RegionIndex].Right -
      FileMenuBounds[RegionIndex].Left + 1,
    FileMenuBounds[RegionIndex].Bottom -
      FileMenuBounds[RegionIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case RegionIndex of
    FileMenuRegionLoad:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionLoad]);
    FileMenuRegionSave:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionSave]);
{$IFDEF EXPANDED}
    FileMenuRegionDelete:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionDelete]);
{$ENDIF}
    FileMenuRegionNewGame:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionNewGame]);
    FileMenuRegionQuit:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionQuit]);
    FileMenuRegionConfirm:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
    FileMenuRegionCancel:
      DrawPressedFileMenuButtonCaption(RegionIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  end;
end;

{ ADDRESS: ENGLISH 0x0008077e }
{ ADDRESS: ERWEITERT 0x0008077e }
{ ADDRESS: MAIN 0x0008073c }
procedure TDateimenue.DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
    if Button = mbLeft then HandleGermanRetailFileMenuMouseDown(Self, X, Y);
    if FileList.HandlePointerEvent(X, Y, Byte(Shift), Dateimenuebild) or
      FileNameInput.HandlePointer(X, Y, Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr) or
      FileListDownButton.HandleMouseDown(X, Y, Dateimenuebild) or
      FileListUpButton.HandleMouseDown(X, Y, Dateimenuebild) then
      Dateimenuebild.Refresh;
    Exit;
  end;
{$ENDIF}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, FileMenuRegionClose) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionClose;
      DrawPressedFileMenuButton(FileMenuRegionClose);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionCancelHit) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionCancelHit;
      DrawPressedFileMenuButton(FileMenuRegionCancel);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionConfirmHit) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionConfirmHit;
      DrawPressedFileMenuButton(FileMenuRegionConfirm);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionQuitHit) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionQuitHit;
      DrawPressedFileMenuButton(FileMenuRegionQuit);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionLoadHit) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionLoadHit;
      DrawPressedFileMenuButton(FileMenuRegionLoad);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionSaveHit) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionSaveHit;
      DrawPressedFileMenuButton(FileMenuRegionSave);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
{$IFDEF EXPANDED}
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionDeleteHit) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionDeleteHit;
      DrawPressedFileMenuButton(FileMenuRegionDelete);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
{$ENDIF}
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionNewGameHit) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionNewGameHit;
      DrawPressedFileMenuButton(FileMenuRegionNewGame);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if IsFileMenuRegionHit(X, Y, FileMenuRegionTitleBar) then
    begin
      MAP.FileMenuState.PressedRegion := FileMenuRegionTitleBar;
      WinProcs.GetCursorPos(DragOffset);
      DragOffset.X := DragOffset.X - FileMenuForm.Left;
      DragOffset.Y := DragOffset.Y - FileMenuForm.Top;
      FileMenuForm.ClientHeight := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    end;
  if FileList.HandlePointerEvent(X, Y, Byte(Shift), Dateimenuebild) or
    FileNameInput.HandlePointer(X, Y, Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr) or
    FileListDownButton.HandleMouseDown(X, Y, Dateimenuebild) or
    FileListUpButton.HandleMouseDown(X, Y, Dateimenuebild) then
    Dateimenuebild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00080a45 }
{ ADDRESS: ERWEITERT 0x00080a45 }
{ ADDRESS: MAIN 0x000809ca }
procedure TDateimenue.DateimenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
begin
  if MAP.FileMenuState.PressedRegion = FileMenuRegionTitleBar then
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
{ ADDRESS: ERWEITERT 0x00080ac7 }
{ ADDRESS: MAIN 0x00080a4c }
procedure TDateimenue.DateimenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
    if Button = mbLeft then HandleGermanRetailFileMenuMouseUp(Self, X, Y);
    if FileListDownButton.HandleMouseUp(X, Y, Dateimenuebild) or FileListUpButton.HandleMouseUp(X, Y, Dateimenuebild) then
      Dateimenuebild.Refresh;
    Exit;
  end;
{$ENDIF}
  if Button = mbLeft then
  begin
    if MAP.FileMenuState.PressedRegion = FileMenuRegionClose then
    begin
      RestoreFileMenuButton(FileMenuRegionClose);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionClose) then
      begin
        FileMenuForm.Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionCancelHit then
    begin
      RestoreFileMenuButton(FileMenuRegionCancel);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionCancelHit) then
      begin
        FileMenuForm.Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionConfirmHit then
    begin
      RestoreFileMenuButton(FileMenuRegionConfirm);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionConfirmHit) then
      begin
        FileMenuForm.Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionQuitHit then
    begin
      RestoreFileMenuButton(FileMenuRegionQuit);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionQuitHit) then
      begin
        FileMenuForm.Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionLoadHit then
    begin
      RestoreFileMenuButton(FileMenuRegionLoad);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionLoadHit) then LoadSelectedFileMenuGame;
      MAP.FileMenuState.NameEntryAction := FileMenuActionLoad;
    end
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionSaveHit then
    begin
      RestoreFileMenuButton(FileMenuRegionSave);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionSaveHit) then ActivateFileMenuSave;
      MAP.FileMenuState.NameEntryAction := FileMenuActionSave;
    end
{$IFDEF EXPANDED}
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionDeleteHit then
    begin
      RestoreFileMenuButton(FileMenuRegionDelete);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionDeleteHit) then DeleteSelectedMapFile;
    end
{$ENDIF}
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionNewGameHit then
    begin
      RestoreFileMenuButton(FileMenuRegionNewGame);
      Dateimenuebild.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if IsFileMenuRegionHit(X, Y, FileMenuRegionNewGameHit) then DATEN.ReturnToStartMenu;
    end
    else if MAP.FileMenuState.PressedRegion = FileMenuRegionTitleBar then
      FileMenuForm.ClientHeight :=
        (FileMenuBounds[FileMenuRegionWindow].Bottom + 1){$IFDEF PLUS} * UIScale{$ENDIF};
    MAP.FileMenuState.PressedRegion := 0;
  end;
  if FileListDownButton.HandleMouseUp(X, Y, Dateimenuebild) or FileListUpButton.HandleMouseUp(X, Y, Dateimenuebild) then
    Dateimenuebild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00080d93 }
{ ADDRESS: ERWEITERT 0x00080d93 }
{ ADDRESS: MAIN 0x00080cd3 }
procedure TDateimenue.EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    if MAP.FileMenuState.NameEntryAction = FileMenuActionSave then
      ActivateFileMenuSave
    else if MAP.FileMenuState.NameEntryAction = FileMenuActionLoad then
      LoadSelectedFileMenuGame;
    Key := MAP.KeyConsumed;
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00080dcf }
{ ADDRESS: ERWEITERT 0x00080dcf }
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

{ ADDRESS: ENGLISH 0x00080eef }
{ ADDRESS: ERWEITERT 0x00080eef }
{ ADDRESS: MAIN 0x00080e03 }
procedure TDateimenue.ActivateFileMenuSave;
begin
  if FileNameInput.Focused <> 0 then
  begin
    if IsValidSaveFileBaseName(FileNameInput.Text) then
    begin
      Screen.Cursor := crHourGlass;
      SaveGameToFile(MAP.MapScenarioSoundPaths.MapDirectory + FileNameInput.Text + '.map');
      MAP.FileMenuState.MapListCached := 0;
      FileList.RestoreBackground(Dateimenuebild, UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
      PopulateFileMenuMapList;
      FileList.Draw(Dateimenuebild);
      Screen.Cursor := crDefault;
    end
    else
{$IFDEF EXPANDED}
      case MAP.LocaleMode of
        MAP.LocaleGerman: MessageDlg('Dateiname ung'#252'ltig', mtError, [mbOK], 0);
        MAP.LocaleFrench: MessageDlg('Non valable nom de fichier', mtError, [mbOK], 0);
        MAP.LocaleAmerican, MAP.LocaleBritish: MessageDlg('Invalid Filename', mtError, [mbOK], 0);
      end;
{$ELSE}
      MessageDlg('Dateiname ung'#252'ltig', mtError, [mbOK], 0);
{$ENDIF}
  end
  else
  begin
    FileNameInput.Focused := 1;
    FileNameInput.RestoreBackground(Dateimenuebild, UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
    FileNameInput.Draw(Dateimenuebild);
  end;
  Dateimenuebild.Refresh;
end;

{ ADDRESS: ENGLISH 0x0008104e }
{ ADDRESS: ERWEITERT 0x0008104e }
{ ADDRESS: MAIN 0x00080f27 }
procedure TDateimenue.LoadSelectedFileMenuGame;
begin
  if (FileList.SelectedIndex <= FileList.ItemCount) and (FileList.SelectedIndex >= 1) then
  begin
    Screen.Cursor := crHourGlass;
    DATEN.RestoreMainMapScrollbarBackgrounds;
    LoadSavedGame(MAP.MapScenarioSoundPaths.MapDirectory +
      PFileMenuNameRows(FileList.Items)^[FileList.SelectedIndex] + '.map');
    Screen.Cursor := crDefault;
    DATEN.RefreshGameWindowState;
    BringToFront;
  end;
end;

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x0008110c }
{ ADDRESS: ERWEITERT 0x0008110c }
procedure TDateimenue.DeleteSelectedMapFile;
var
  Prompt: string;
begin
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then Exit;
{$ENDIF}
  if (FileList.SelectedIndex <= FileList.ItemCount) and (FileList.SelectedIndex >= 1) then
  begin
    case MAP.LocaleMode of
      MAP.LocaleGerman: Prompt := 'Wirklich loeschen?';
      MAP.LocaleFrench: Prompt := 'Vous '#234'tes s'#251'r?';
      MAP.LocaleAmerican, MAP.LocaleBritish: Prompt := 'Are you sure?';
    end;
    if MessageDlg(Prompt, mtConfirmation, [mbOK, mbCancel], 0) = mrOK then
    begin
      Screen.Cursor := crHourGlass;
      {$IFDEF WIN32}SysUtils.{$ENDIF}DeleteFile(MAP.MapScenarioSoundPaths.MapDirectory +
        PFileMenuNameRows(FileList.Items)^[FileList.SelectedIndex] + '.map');
      MAP.FileMenuState.MapListCached := 0;
      FileList.RestoreBackground(Dateimenuebild, UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
      PopulateFileMenuMapList;
      FileList.Draw(Dateimenuebild);
      Screen.Cursor := crDefault;
      FileMenuForm.FileNameInput.Text := '';
      FileMenuForm.FileNameInput.RestoreBackground(
        FileMenuForm.Dateimenuebild,
        UIBASE.PBitmapReference(@MAP.FileMenuState.BackgroundBitmapPtr)^);
      Dateimenuebild.Refresh;
    end;
  end;
end;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x0008127a }
{ ADDRESS: ERWEITERT 0x0008127a }
{ ADDRESS: MAIN 0x00080fb0 }
procedure ClearFileMenuListHead;
begin
  MAP.FileMenuState.MapNameHead := nil;
end;

{ ADDRESS: ENGLISH 0x00081287 }
{ ADDRESS: ERWEITERT 0x00081287 }
{ ADDRESS: MAIN 0x00080fbd }
procedure ClearFileMenuMapCache;
var
  FollowingNode: PFileNameNode;
begin
  while MAP.FileMenuState.MapNameHead <> nil do
  begin
    FollowingNode := PFileNameNode(MAP.FileMenuState.MapNameHead)^.Next;
    FreeMem(MAP.FileMenuState.MapNameHead, SizeOf(TFileNameNode));
    MAP.FileMenuState.MapNameHead := FollowingNode;
  end;
end;

{ ADDRESS: ENGLISH 0x000812c9 }
{ ADDRESS: ERWEITERT 0x000812c9 }
{ ADDRESS: MAIN 0x00080fff }
procedure PrependFileMenuMapName(FileName: string);
var
  FileNameNode: PFileNameNode;
begin
  GetMem(FileNameNode, SizeOf(TFileNameNode));
  FileNameNode^.Next := PFileNameNode(MAP.FileMenuState.MapNameHead);
  FileNameNode^.Text := FileName;
  MAP.FileMenuState.MapNameHead := FileNameNode;
end;

{ ADDRESS: ENGLISH 0x00081339 }
{ ADDRESS: ERWEITERT 0x00081339 }
{ ADDRESS: MAIN 0x0008106f }
function GetFileMenuMapNameAt(Index: Integer): string;
var
  NodeIndex: Integer;
  Node: PFileNameNode;
begin
  NodeIndex := 0;
  Node := PFileNameNode(MAP.FileMenuState.MapNameHead);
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
{ ADDRESS: ERWEITERT 0x000813af }
{ ADDRESS: MAIN 0x000810e5 }
procedure ScanFileMenuMaps;
var
  Search: TSearchRec;
  FileCount: Integer;
begin
  ClearFileMenuMapCache;
  FileCount := 0;
  if FindFirst(MAP.MapScenarioSoundPaths.MapDirectory + '*.map', faAnyFile, Search) = 0 then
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
{ ADDRESS: ERWEITERT 0x0008143f }
{ ADDRESS: MAIN 0x00081175 }
procedure TDateimenue.PopulateFileMenuMapList;
var
  RowIndex: Integer;
begin
  if MAP.FileMenuState.MapListCached = 0 then
  begin
    ScanFileMenuMaps;
    MAP.FileMenuState.MapListCached := 1;
  end;
  with FileList do
  begin
    for RowIndex := 1 to Integer(MAP.FileMenuState.MapCount) do
      PFileMenuNameRows(Items)^[RowIndex] := GetFileMenuMapNameAt(RowIndex - 1);
    ItemCount := Integer(MAP.FileMenuState.MapCount);
    FirstVisibleIndex := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x000814bc }
{ ADDRESS: ERWEITERT 0x000814bc }
{ ADDRESS: MAIN 0x000811f2 }
procedure TDateimenue.DrawFileMenuCaptions;
begin
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
    DrawGermanRetailFileMenuCaptions(Self);
    Exit;
  end;
{$ENDIF}
  DrawFileMenuButtonCaption(FileMenuRegionLoad,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionLoad]);
  DrawFileMenuButtonCaption(FileMenuRegionSave,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionSave]);
{$IFDEF EXPANDED}
  DrawFileMenuButtonCaption(FileMenuRegionDelete,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionDelete]);
{$ENDIF}
  DrawFileMenuButtonCaption(FileMenuRegionNewGame,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionNewGame]);
  DrawFileMenuButtonCaption(FileMenuRegionQuit,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionQuit]);
  DrawFileMenuButtonCaption(FileMenuRegionConfirm,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
  DrawFileMenuButtonCaption(FileMenuRegionCancel,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  DrawBitmapText(Dateimenuebild, GFX.FontTitle, FileMenuBounds[FileMenuRegionTitleBar].Left,
    FileMenuBounds[FileMenuRegionTitleBar].Top + 1,
    FileMenuBounds[FileMenuRegionTitleBar].Right - FileMenuBounds[FileMenuRegionTitleBar].Left,
    1, TextAlignCenter, MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionFileMenuTitle]);
end;

{ ADDRESS: ENGLISH 0x0008159e }
{ ADDRESS: ERWEITERT 0x0008159e }
{ ADDRESS: MAIN 0x000812be }
procedure TDateimenue.FormShow(Sender: TObject);
var
  SourceDC, DestinationDC: HDC;
begin
  SCHIRM.PauseMainAnimationTimer;
  HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).CollapseControlHeight;
  DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexFileMenu);
  FileMenuForm.ClientWidth := FileMenuBounds[FileMenuRegionWindow].Right + 1;
  FileMenuForm.ClientHeight := FileMenuBounds[FileMenuRegionWindow].Bottom + 1;
  Dateimenuebild.Top := 0;
  Dateimenuebild.Left := 0;
  Dateimenuebild.Width := FileMenuBounds[FileMenuRegionWindow].Right + 1;
  Dateimenuebild.Height := FileMenuBounds[FileMenuRegionWindow].Bottom + 1;
  MAP.FileMenuState.BackgroundBitmapPtr := Graphics.TBitmap.Create;
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
    Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).LoadFromFile(MAP.BitmapDirectory + 'datwin1c.BMP')
  else
    Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).LoadFromFile(MAP.UpgradeDirectoryPath + 'datwin1d.BMP');
{$ELSE}
  Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).LoadFromFile(
    {$IFDEF EXPANDED}MAP.UpgradeDirectoryPath + 'datwin1d.BMP'{$ELSE}MAP.BitmapDirectory + 'datwin1c.BMP'{$ENDIF});
{$ENDIF}
  SourceDC := Graphics.TBitmap(MAP.FileMenuState.BackgroundBitmapPtr).Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(Dateimenuebild).Handle;
{$ELSE}
  DestinationDC := Dateimenuebild.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, 0, 0, FileMenuForm.ClientWidth,
    FileMenuForm.ClientHeight, SourceDC, 0, 0, SRCCOPY);
{$IFDEF PLUS}
  PrepareScaledBitmap(Dateimenuebild);
  ScalePanel(Self, Dateimenuebild);
  Left := (Screen.Width - Width) div 2;
  Top := (Screen.Height - Height) div 2;
{$ENDIF}
  DrawFileMenuCaptions;
  PNativeFileList(@FileList)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapList], GFX.FontBody, GFX.FontHighlight, 15, 97, 46, 96, 108);
  PNativeFileListDownButton(@FileListDownButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDown],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDownPressed], '', GFX.FontBody, 130, 159, 28, 17);
  PNativeFileListUpButton(@FileListUpButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUp],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUpPressed], '', GFX.FontBody, 130, 25, 28, 17);
  PNativeFileNameInput(@FileNameInput)^.Initialize(8, '', GFX.FontBody, GFX.FontAlert, 8, 90, 79, 19);
  FileNameInput.Enable(Dateimenuebild);
  MAP.FileMenuState.MapListCached := 0;
  PopulateFileMenuMapList;
  FileList.Enable(Dateimenuebild);
  FileListUpButton.Enable(Dateimenuebild);
  FileListDownButton.Enable(Dateimenuebild);
  DeactivateModeButton(ModeButtonFileMenu);
  Dateimenuebild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00081805 }
{ ADDRESS: ERWEITERT 0x00081805 }
{ ADDRESS: MAIN 0x00081525 }
procedure TDateimenue.FormHide(Sender: TObject);
begin
  FileList.Destroy;
  TObject(MAP.FileMenuState.BackgroundBitmapPtr).Free;
  DATEN.RestoreWindowEnabledStates;
end;

{ ADDRESS: ENGLISH 0x0008182d }
{ ADDRESS: ERWEITERT 0x0008182d }
{ ADDRESS: MAIN 0x0008154d }
procedure ResetFileMenuState;
begin
  MAP.FileMenuState.PressedRegion := 0;
  MAP.FileMenuState.NameEntryAction := FileMenuActionNone;
  MAP.FileMenuState.MapListCached := 0;
  ClearFileMenuListHead;
end;

{ ADDRESS: ENGLISH 0x00081844 }
{ ADDRESS: ERWEITERT 0x00081844 }
{ ADDRESS: MAIN 0x00081564 }
procedure ReadFileMenuStateHook(var StateFile: file);
begin
end;

{ ADDRESS: ENGLISH 0x0008184b }
{ ADDRESS: ERWEITERT 0x0008184b }
{ ADDRESS: MAIN 0x0008156b }
procedure WriteFileMenuStateHook(var StateFile: file);
begin
end;

{ ADDRESS: ENGLISH 0x00081852 }
{ ADDRESS: ERWEITERT 0x00081852 }
{ ADDRESS: MAIN 0x00081572 }
procedure TDateimenue.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if FileNameInput.HandleKeyDown(Key, Byte(Shift), Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr) then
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
      Ord('L'): LoadSelectedFileMenuGame;
      Ord('S'): ActivateFileMenuSave;
      Ord('Q'):
        begin
          Hide;
          TForm(MAP.EndFormPtr).Show;
        end;
{$IFDEF EXPANDED}
      Ord('D'): DeleteSelectedMapFile;
{$ENDIF}
      Ord('N'): DATEN.ReturnToStartMenu;
      VK_UP:
        with FileMenuForm.FileList do
          if SelectedIndex > 1 then
          begin
            Dec(SelectedIndex);
            if SelectedIndex < FirstVisibleIndex then Dec(FirstVisibleIndex);
            Draw(FileMenuForm.Dateimenuebild);
          end;
      VK_DOWN:
        with FileMenuForm.FileList do
          if SelectedIndex < ItemCount then
          begin
            Inc(SelectedIndex);
            if FirstVisibleIndex + VisibleCapacity <= SelectedIndex then
              Inc(FirstVisibleIndex);
            Draw(FileMenuForm.Dateimenuebild);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = VK_F4) then
  begin
    Key := MAP.KeyConsumed;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  Dateimenuebild.Refresh;
end;
end.
