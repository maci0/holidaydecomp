unit highscor;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form Thighscoreform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils,
  DATEN, UIBASE;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ENDIF}

type
  THighScoreCategory1Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory3Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory4Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory5Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory6Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  THighScoreCategory8Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory9Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory10Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory11Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory12Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCategory13Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
{$ENDIF}
  THighScoreCategory0Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreBackButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  THighScoreClearButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;

procedure SortAndSaveHighScoreTables(UnusedWindow: Pointer);
procedure HideHighScoreWindow(var Window: THighScoreFormView);
procedure RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt; Window: Pointer);
procedure RedrawHighScoreRows(Window: Pointer);
procedure ReadHighScoreFiles(UnusedWindow: Pointer);
procedure WriteHighScoreFiles(UnusedWindow: Pointer);
procedure ShowHighScoreWindow(var Window: THighScoreFormView);
procedure LoadHighScoreCaptions(UnusedWindow: Pointer);
procedure InitializeHighScoreWindow(var Window: THighScoreFormView);
procedure ReleaseHighScoreWindowBitmaps(Window: PHighScoreFormView);
procedure ReleaseHighScoreResources(UnusedWindow: Pointer);
procedure InitializeHighScoreResources(Window: Pointer);

type
  Thighscoreform = class(TForm)
    Bild: TImage;
  private
    { Observed private fields; original field names are unresolved. }
    ActionButtonBitmap: Graphics.TBitmap;
    PressedActionButtonBitmap: Graphics.TBitmap;
    CategoryToggleBitmap: Graphics.TBitmap;
    SelectedCategoryToggleBitmap: Graphics.TBitmap;
    CloseButton: THighScoreCloseButton;
    BackButton: THighScoreBackButton;
    ClearButton: THighScoreClearButton;
    Category1Toggle: THighScoreCategory1Toggle;
    Category2Toggle: THighScoreCategory2Toggle;
    Category3Toggle: THighScoreCategory3Toggle;
    Category4Toggle: THighScoreCategory4Toggle;
    Category5Toggle: THighScoreCategory5Toggle;
    Category6Toggle: THighScoreCategory6Toggle;
    Category0Toggle: THighScoreCategory0Toggle;
{$IFDEF ENGLISH}
    Category8Toggle: THighScoreCategory8Toggle;
    Category9Toggle: THighScoreCategory9Toggle;
    Category10Toggle: THighScoreCategory10Toggle;
    Category11Toggle: THighScoreCategory11Toggle;
    Category12Toggle: THighScoreCategory12Toggle;
    Category13Toggle: THighScoreCategory13Toggle;
{$ENDIF}
    HighScoreBackgroundBitmap: Graphics.TBitmap;
    ReturnToOptions: Byte;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  end;

{$I HIGHSCOR.INC}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, DIALOGS, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, SOUND, MAP;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, SOUND, MAP;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000d0109 }
{ ADDRESS: MAIN 0x00081853 }
procedure SortAndSaveHighScoreTables(UnusedWindow: Pointer);
var
  SwapScore: LongInt;
  SwapText: string;
  Pass, RowIndex: Integer;
  CategoryIndex: ShortInt;
{$IFDEF HD_WIN32}
  LastCategory: ShortInt;
{$ENDIF}
begin
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then LastCategory := 6
  else LastCategory := 13;
  for CategoryIndex := 0 to LastCategory do
{$ELSE}
  for CategoryIndex := 0 to {$IFDEF ENGLISH}13{$ELSE}6{$ENDIF} do
{$ENDIF}
    for Pass := 0 to 9 do
      for RowIndex := 0 to 8 do
        if PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].RatingScore <
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].RatingScore then
        begin
          SwapScore := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].RatingScore;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].RatingScore :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].RatingScore;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].RatingScore := SwapScore;
          SwapText := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].EntryLabelText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].EntryLabelText :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].EntryLabelText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].EntryLabelText := SwapText;
          SwapText := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].NetWorthText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].NetWorthText :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].NetWorthText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].NetWorthText := SwapText;
          SwapText := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].RecordedDateText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, CategoryIndex].RecordedDateText :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].RecordedDateText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex + 1, CategoryIndex].RecordedDateText := SwapText;
        end;
  WriteHighScoreFiles(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d0412 }
{ ADDRESS: MAIN 0x00081b5c }
procedure HideHighScoreWindow(var Window: THighScoreFormView);
begin
  TControl(MAP.EndingFormPtr).Enabled := True;
  if Thighscoreform(@Window).ReturnToOptions <> 0 then
  begin
    Thighscoreform(@Window).ReturnToOptions := 0;
    TControl(MAP.OptionsFormSlot.FormPtr).Enabled := True;
  end;
  TControl(HighscoreFormPtr).Enabled := False;
  TForm(@Window).Hide;
end;

{ ADDRESS: ENGLISH 0x000d045b }
{ ADDRESS: MAIN 0x00081ba5 }
procedure THighScoreBackButton.Activate;
begin
  HideHighScoreWindow(PHighScoreFormView(HighscoreFormPtr)^);
  ReleaseHighScoreWindowBitmaps(PHighScoreFormView(@PByteValue(HighscoreFormPtr)^));
end;

{ ADDRESS: ENGLISH 0x000d0478 }
{ ADDRESS: MAIN 0x00081bc2 }
procedure THighScoreCloseButton.Activate;
begin
  HideHighScoreWindow(PHighScoreFormView(HighscoreFormPtr)^);
  ReleaseHighScoreWindowBitmaps(PHighScoreFormView(@PByteValue(HighscoreFormPtr)^));
end;

{ ADDRESS: ENGLISH 0x000d0495 }
{ ADDRESS: MAIN 0x00081bdf }
procedure RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt; Window: Pointer);
begin
  SelectedHighScoreCategory := DATEN.ScenarioStateFlags[0];
  PHighScoreTable(MAP.HighScoreTablePtr)^[9, ShortInt(SelectedHighScoreCategory)].RatingScore := Score;
  PHighScoreTable(MAP.HighScoreTablePtr)^[9, ShortInt(SelectedHighScoreCategory)].EntryLabelText := EntryLabel;
  PHighScoreTable(MAP.HighScoreTablePtr)^[9, ShortInt(SelectedHighScoreCategory)].RecordedDateText := RecordedDate;
  PHighScoreTable(MAP.HighScoreTablePtr)^[9, ShortInt(SelectedHighScoreCategory)].NetWorthText := NetWorthText;
  SortAndSaveHighScoreTables(@PByteValue(Window)^);
end;

{ ADDRESS: ENGLISH 0x000d055d }
{ ADDRESS: MAIN 0x00081ca7 }
procedure THighScoreClearButton.Activate;
var
  RowIndex: Integer;
begin
  for RowIndex := 0 to 9 do
  begin
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(SelectedHighScoreCategory)].RatingScore := 0;
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(SelectedHighScoreCategory)].EntryLabelText := '';
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(SelectedHighScoreCategory)].RecordedDateText := '';
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(SelectedHighScoreCategory)].NetWorthText := '';
  end;
  WriteHighScoreFiles(@PByteValue(HighscoreFormPtr)^);
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d05ff }
{ ADDRESS: MAIN 0x00081d49 }
procedure RedrawHighScoreRows(Window: Pointer);
var
  UnusedFrameWord: Word;
  RowIndex: Integer;
begin
{$IFDEF HD}
  WinProcs.BitBlt(LogicalCanvas(Thighscoreform(Window).Bild).Handle, 0, 48, 640, 160,
{$ELSE}
  WinProcs.BitBlt(Thighscoreform(Window).Bild.Canvas.Handle, 0, 48, 640, 160,
{$ENDIF}
    Thighscoreform(Window).HighScoreBackgroundBitmap.Canvas.Handle, 0, 48, SRCCOPY);
  for RowIndex := 0 to 9 do
  begin
    if RowIndex <> 9 then
      GFX.DrawBitmapText(Thighscoreform(Window).Bild, 9, 0, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
        IntToStr(RowIndex + 1))
    else
      GFX.DrawBitmapText(Thighscoreform(Window).Bild, 9, 0, RowIndex * 16 + 48, 128, 0, TextAlignCenter, '...');
    GFX.DrawBitmapText(Thighscoreform(Window).Bild, 9, 128, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].EntryLabelText);
    GFX.DrawBitmapText(Thighscoreform(Window).Bild, 9, 256, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].RecordedDateText);
    GFX.DrawBitmapText(Thighscoreform(Window).Bild, 9, 384, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      IntToStr(PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].RatingScore));
    GFX.DrawBitmapText(Thighscoreform(Window).Bild, 9, 512, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].NetWorthText);
  end;
end;

{ ADDRESS: ENGLISH 0x000d07ee }
{ ADDRESS: MAIN 0x00081f38 }
procedure THighScoreCategory1Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := 1;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d0961 }
{ ADDRESS: MAIN 0x00081ffd }
procedure THighScoreCategory2Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := 2;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d0ad4 }
{ ADDRESS: MAIN 0x000820c2 }
procedure THighScoreCategory3Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := 3;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d0c47 }
{ ADDRESS: MAIN 0x00082187 }
procedure THighScoreCategory4Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := 4;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d0dba }
{ ADDRESS: MAIN 0x0008224c }
procedure THighScoreCategory5Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := 5;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d0f2d }
{ ADDRESS: MAIN 0x00082311 }
procedure THighScoreCategory6Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := 6;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000d10a0 }
procedure THighScoreCategory8Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  SelectedHighScoreCategory := 8;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d1213 }
procedure THighScoreCategory9Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  SelectedHighScoreCategory := 9;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d1386 }
procedure THighScoreCategory10Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  SelectedHighScoreCategory := 10;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d14f9 }
procedure THighScoreCategory11Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  SelectedHighScoreCategory := 11;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d166c }
procedure THighScoreCategory12Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  SelectedHighScoreCategory := 12;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d17df }
procedure THighScoreCategory13Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category0Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  SelectedHighScoreCategory := 13;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000d1952 }
{ ADDRESS: MAIN 0x000823d6 }
procedure THighScoreCategory0Toggle.Activate;
begin
  Thighscoreform(HighscoreFormPtr).Category1Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category2Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category3Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category4Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category5Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category6Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(HighscoreFormPtr).Category8Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category9Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category10Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category11Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category12Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
  Thighscoreform(HighscoreFormPtr).Category13Toggle.ClearSelection(Thighscoreform(HighscoreFormPtr).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := 0;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d1adf }
{ ADDRESS: MAIN 0x000824a8 }
procedure ReadHighScoreFiles(UnusedWindow: Pointer);
var
  ScoreFile: file;
  IoStatus: Integer;
{$IFDEF ENGLISH}
  RowIndex: Integer;
{$ENDIF}
{$IFDEF HD_WIN32}
  SavedFileMode: Byte;
{$ENDIF}
begin
  {$I-}
{$IFDEF HD_WIN32}
  SavedFileMode := FileMode;
  FileMode := fmOpenRead or fmShareDenyWrite;
  try
{$ENDIF}
  Assign(ScoreFile, MAP.MapScenarioSoundPaths.SoundDirectory + 'highscor.wav');
  Reset(ScoreFile, 1);
{$IFDEF ENGLISH}
  BlockRead(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
{$ELSE}
  BlockRead(ScoreFile, PByteValue(MAP.HighScoreTablePtr)^, SizeOf(THighScoreTable));
{$ENDIF}
  IoStatus := IOResult;
  Close(ScoreFile);
{$IFDEF ENGLISH}
  for RowIndex := 0 to 9 do
  begin
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 0] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 0];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 1] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 1];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 2] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 2];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 3] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 3];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 4] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 4];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 5] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 5];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 6] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 6];
  end;
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Assign(ScoreFile, MAP.UpgradeDirectoryPath + 'highsco2.wav');
  Reset(ScoreFile, 1);
  BlockRead(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
  for RowIndex := 0 to 9 do
  begin
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 8] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 1];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 9] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 2];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 10] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 3];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 11] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 4];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 12] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 5];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 13] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 6];
  end;
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
{$IFDEF HD_WIN32}
  finally
    FileMode := SavedFileMode;
  end;
{$ENDIF}
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000d1e08 }
{ ADDRESS: MAIN 0x00082517 }
procedure WriteHighScoreFiles(UnusedWindow: Pointer);
var
  ScoreFile: file;
  IoStatus: Integer;
{$IFDEF ENGLISH}
  RowIndex: Integer;
{$ENDIF}
begin
  {$I-}
{$IFDEF ENGLISH}
  for RowIndex := 0 to 9 do
  begin
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 0] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 0];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 1] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 1];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 2] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 2];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 3] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 3];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 4] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 4];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 5] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 5];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 6] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 6];
  end;
{$ENDIF}
  Assign(ScoreFile, MAP.MapScenarioSoundPaths.SoundDirectory + 'highscor.wav');
  Rewrite(ScoreFile, 1);
{$IFDEF ENGLISH}
  BlockWrite(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
{$ELSE}
  BlockWrite(ScoreFile, PByteValue(MAP.HighScoreTablePtr)^, SizeOf(THighScoreTable));
{$ENDIF}
  IoStatus := IOResult;
  Close(ScoreFile);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  for RowIndex := 0 to 9 do
  begin
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 1] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 8];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 2] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 9];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 3] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 10];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 4] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 11];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 5] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 12];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex, 6] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex, 13];
  end;
  Assign(ScoreFile, MAP.UpgradeDirectoryPath + 'highsco2.wav');
  Rewrite(ScoreFile, 1);
  BlockWrite(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000d2117 }
{ ADDRESS: MAIN 0x00082579 }
procedure ShowHighScoreWindow(var Window: THighScoreFormView);
begin
  InitializeHighScoreWindow(Window);
  TForm(@Window).Top := (Integer(MAP.DisplayHeight) - TForm(@Window).Height) div 2;
  TForm(@Window).Left := (Integer(MAP.DisplayWidth) - TForm(@Window).Width) div 2;
{$IFDEF HD}
  LogicalCanvas(Thighscoreform(@Window).Bild).Draw(0, 0, Thighscoreform(@Window).HighScoreBackgroundBitmap);
{$ELSE}
  Thighscoreform(@Window).Bild.Canvas.Draw(0, 0, Thighscoreform(@Window).HighScoreBackgroundBitmap);
{$ENDIF}
  Thighscoreform(@Window).CloseButton.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).BackButton.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).ClearButton.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category1Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category2Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category3Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category4Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category5Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category6Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category0Toggle.Enable(Thighscoreform(@Window).Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Thighscoreform(@Window).Category8Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category9Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category10Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category11Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category12Toggle.Enable(Thighscoreform(@Window).Bild);
  Thighscoreform(@Window).Category13Toggle.Enable(Thighscoreform(@Window).Bild);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  GFX.DrawBitmapText(Thighscoreform(@Window).Bild, 1, 16, 0, 624, 0, TextAlignCenter,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[0]);
  GFX.DrawBitmapText(Thighscoreform(@Window).Bild, 9, 0,
    {$IFDEF ENGLISH}{$IFDEF HD_WIN32}214 + 6 * Ord(MAP.GermanRetailMedia){$ELSE}214{$ENDIF}{$ELSE}220{$ENDIF},
    640, 0, TextAlignCenter, PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[3]);
  GFX.DrawBitmapText(Thighscoreform(@Window).Bild, 11, 0, 32, 128, 0, TextAlignCenter,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[11]);
  GFX.DrawBitmapText(Thighscoreform(@Window).Bild, 11, 128, 32, 128, 0, TextAlignCenter,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[12]);
  GFX.DrawBitmapText(Thighscoreform(@Window).Bild, 11, 256, 32, 128, 0, TextAlignCenter,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[13]);
  GFX.DrawBitmapText(Thighscoreform(@Window).Bild, 11, 384, 32, 128, 0, TextAlignCenter,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[14]);
  GFX.DrawBitmapText(Thighscoreform(@Window).Bild, 11, 512, 32, 128, 0, TextAlignCenter,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[15]);
  RedrawHighScoreRows(@Window);
  Thighscoreform(@Window).Bild.Refresh;
  TForm(MAP.HighscoreFormPtr).Show;
  TForm(@Window).Enabled := True;
  Thighscoreform(@Window).ReturnToOptions := 0;
end;

{ ADDRESS: ENGLISH 0x000d2493 }
{ ADDRESS: MAIN 0x0008284c }
procedure LoadHighScoreCaptions(UnusedWindow: Pointer);
var
  CaptionFile: Text;
  Line: string;
  IoStatus: Integer;
begin
  {$I-}
  Assign(CaptionFile, PShortString(@MAP.TextFilesDirectory)^ + 'highscor.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[0] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[1] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[2] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[3] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[4] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[5] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[6] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[7] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[8] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[9] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[10] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[11] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[12] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[13] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[14] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[15] := Line;
  IoStatus := IOResult;
  Close(CaptionFile);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Assign(CaptionFile, MAP.UpgradeDirectoryPath + 'highsco2.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[0] := Line;
  ReadLn(CaptionFile, Line);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[1] := Line;
  ReadLn(CaptionFile, Line);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[2] := Line;
  ReadLn(CaptionFile, Line);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[3] := Line;
  ReadLn(CaptionFile, Line);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[4] := Line;
  ReadLn(CaptionFile, Line);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[5] := Line;
  IoStatus := IOResult;
  Close(CaptionFile);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000d29ac }
{ ADDRESS: MAIN 0x00082bf0 }
procedure InitializeHighScoreWindow(var Window: THighScoreFormView);
var
  UnusedFrameWords: array[0..2] of Word;
begin
  SortAndSaveHighScoreTables(@Window);
  Thighscoreform(@Window).HighScoreBackgroundBitmap := Graphics.TBitmap.Create;
  Thighscoreform(@Window).ActionButtonBitmap := Graphics.TBitmap.Create;
  Thighscoreform(@Window).PressedActionButtonBitmap := Graphics.TBitmap.Create;
  Thighscoreform(@Window).CategoryToggleBitmap := Graphics.TBitmap.Create;
  Thighscoreform(@Window).SelectedCategoryToggleBitmap := Graphics.TBitmap.Create;
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
  Thighscoreform(@Window).HighScoreBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'highscor.bmp');
  Thighscoreform(@Window).ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
  Thighscoreform(@Window).PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
  Thighscoreform(@Window).CategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strakn.bmp');
  Thighscoreform(@Window).SelectedCategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'straknpr.bmp');
  end
  else
  begin
{$ENDIF}
  Thighscoreform(@Window).HighScoreBackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'highsco2.bmp');
  Thighscoreform(@Window).ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
  Thighscoreform(@Window).PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
  Thighscoreform(@Window).CategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2.bmp');
  Thighscoreform(@Window).SelectedCategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2p.bmp');
  Thighscoreform(@Window).HighScoreBackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'highsco2.bmp');
  Thighscoreform(@Window).ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
  Thighscoreform(@Window).PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
  Thighscoreform(@Window).CategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2.bmp');
  Thighscoreform(@Window).SelectedCategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2p.bmp');
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
  Thighscoreform(@Window).HighScoreBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'highscor.bmp');
  Thighscoreform(@Window).ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
  Thighscoreform(@Window).PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
  Thighscoreform(@Window).CategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strakn.bmp');
  Thighscoreform(@Window).SelectedCategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'straknpr.bmp');
{$ENDIF}
  PNativeHighScoreCloseButton(@Thighscoreform(@Window).CloseButton)^.Initialize(
    @Thighscoreform(@Window).ActionButtonBitmap, @Thighscoreform(@Window).PressedActionButtonBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[1], 9, 528, 265, 100, 20);
  PNativeHighScoreBackButton(@Thighscoreform(@Window).BackButton)^.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  PNativeHighScoreClearButton(@Thighscoreform(@Window).ClearButton)^.Initialize(
    @Thighscoreform(@Window).ActionButtonBitmap, @Thighscoreform(@Window).PressedActionButtonBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[2], 9, 421, 265, 100, 20);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
  PNativeHighScoreCategory1Toggle(@Thighscoreform(@Window).Category1Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[4], 0, 9, 10, 8, 237, 160, 16);
  PNativeHighScoreCategory2Toggle(@Thighscoreform(@Window).Category2Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[5], 0, 9, 10, 8, 257, 160, 16);
  PNativeHighScoreCategory3Toggle(@Thighscoreform(@Window).Category3Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[6], 0, 9, 10, 8, 277, 160, 16);
  PNativeHighScoreCategory4Toggle(@Thighscoreform(@Window).Category4Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[7], 0, 9, 10, 192, 237, 160, 16);
  PNativeHighScoreCategory5Toggle(@Thighscoreform(@Window).Category5Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[8], 0, 9, 10, 192, 257, 160, 16);
  PNativeHighScoreCategory6Toggle(@Thighscoreform(@Window).Category6Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[9], 0, 9, 10, 192, 277, 160, 16);
  PNativeHighScoreCategory0Toggle(@Thighscoreform(@Window).Category0Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[10], 0, 9, 10, 392, 237, 160, 16);
  end
  else
  begin
{$ENDIF}
  PNativeHighScoreCategory1Toggle(@Thighscoreform(@Window).Category1Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[4], 0, 9, 10, 3, 230, 126, 13);
  PNativeHighScoreCategory2Toggle(@Thighscoreform(@Window).Category2Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[5], 0, 9, 10, 3, 247, 126, 13);
  PNativeHighScoreCategory3Toggle(@Thighscoreform(@Window).Category3Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[6], 0, 9, 10, 3, 264, 126, 13);
  PNativeHighScoreCategory4Toggle(@Thighscoreform(@Window).Category4Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[7], 0, 9, 10, 3, 281, 126, 13);
  PNativeHighScoreCategory5Toggle(@Thighscoreform(@Window).Category5Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[8], 0, 9, 10, 129, 230, 126, 13);
  PNativeHighScoreCategory6Toggle(@Thighscoreform(@Window).Category6Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[9], 0, 9, 10, 129, 247, 126, 13);
  PNativeHighScoreCategory8Toggle(@Thighscoreform(@Window).Category8Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[0], 0, 9, 10, 129, 264, 126, 13);
  PNativeHighScoreCategory9Toggle(@Thighscoreform(@Window).Category9Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[1], 0, 9, 10, 129, 281, 126, 13);
  PNativeHighScoreCategory10Toggle(@Thighscoreform(@Window).Category10Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[2], 0, 9, 10, 265, 230, 126, 13);
  PNativeHighScoreCategory11Toggle(@Thighscoreform(@Window).Category11Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[3], 0, 9, 10, 265, 247, 126, 13);
  PNativeHighScoreCategory12Toggle(@Thighscoreform(@Window).Category12Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[4], 0, 9, 10, 265, 264, 126, 13);
  PNativeHighScoreCategory13Toggle(@Thighscoreform(@Window).Category13Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[5], 0, 9, 10, 265, 281, 126, 13);
  PNativeHighScoreCategory0Toggle(@Thighscoreform(@Window).Category0Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[10], 0, 9, 10, 421, 230, 126, 13);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
  PNativeHighScoreCategory1Toggle(@Thighscoreform(@Window).Category1Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[4], 0, 9, 10, 8, 237, 160, 16);
  PNativeHighScoreCategory2Toggle(@Thighscoreform(@Window).Category2Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[5], 0, 9, 10, 8, 257, 160, 16);
  PNativeHighScoreCategory3Toggle(@Thighscoreform(@Window).Category3Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[6], 0, 9, 10, 8, 277, 160, 16);
  PNativeHighScoreCategory4Toggle(@Thighscoreform(@Window).Category4Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[7], 0, 9, 10, 192, 237, 160, 16);
  PNativeHighScoreCategory5Toggle(@Thighscoreform(@Window).Category5Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[8], 0, 9, 10, 192, 257, 160, 16);
  PNativeHighScoreCategory6Toggle(@Thighscoreform(@Window).Category6Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[9], 0, 9, 10, 192, 277, 160, 16);
  PNativeHighScoreCategory0Toggle(@Thighscoreform(@Window).Category0Toggle)^.Initialize(
    @Thighscoreform(@Window).CategoryToggleBitmap, @Thighscoreform(@Window).SelectedCategoryToggleBitmap,
    PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[10], 0, 9, 10, 392, 237, 160, 16);
{$ENDIF}
  TForm(@Window).Height := 300;
  TForm(@Window).Width := 640;
  Thighscoreform(@Window).Bild.Height := 300;
  Thighscoreform(@Window).Bild.Width := 640;
  Thighscoreform(@Window).Bild.Top := 0;
  Thighscoreform(@Window).Bild.Left := 0;
{$IFDEF HD}
  PrepareScaledBitmap(Thighscoreform(@Window).Bild);
  ScalePanel(TForm(@Window), Thighscoreform(@Window).Bild);
{$ENDIF}
  TForm(@Window).Top := (Integer(MAP.DisplayHeight) - TForm(@Window).Height) div 2;
  TForm(@Window).Left := (Integer(MAP.DisplayWidth) - TForm(@Window).Width) div 2;
  case DATEN.ScenarioIndex of
    0:
      begin
        Thighscoreform(@Window).Category0Toggle.Selected := 1;
        Thighscoreform(@Window).Category0Toggle.Activate;
      end;
    1:
      begin
        Thighscoreform(@Window).Category1Toggle.Selected := 1;
        Thighscoreform(@Window).Category1Toggle.Activate;
      end;
    2:
      begin
        Thighscoreform(@Window).Category2Toggle.Selected := 1;
        Thighscoreform(@Window).Category2Toggle.Activate;
      end;
    3:
      begin
        Thighscoreform(@Window).Category3Toggle.Selected := 1;
        Thighscoreform(@Window).Category3Toggle.Activate;
      end;
    4:
      begin
        Thighscoreform(@Window).Category4Toggle.Selected := 1;
        Thighscoreform(@Window).Category4Toggle.Activate;
      end;
    5:
      begin
        Thighscoreform(@Window).Category5Toggle.Selected := 1;
        Thighscoreform(@Window).Category5Toggle.Activate;
      end;
    6:
      begin
        Thighscoreform(@Window).Category6Toggle.Selected := 1;
        Thighscoreform(@Window).Category6Toggle.Activate;
      end;
{$IFDEF ENGLISH}
    8:
      begin
        Thighscoreform(@Window).Category8Toggle.Selected := 1;
        Thighscoreform(@Window).Category8Toggle.Activate;
      end;
    9:
      begin
        Thighscoreform(@Window).Category9Toggle.Selected := 1;
        Thighscoreform(@Window).Category9Toggle.Activate;
      end;
    10:
      begin
        Thighscoreform(@Window).Category10Toggle.Selected := 1;
        Thighscoreform(@Window).Category10Toggle.Activate;
      end;
    11:
      begin
        Thighscoreform(@Window).Category11Toggle.Selected := 1;
        Thighscoreform(@Window).Category11Toggle.Activate;
      end;
    12:
      begin
        Thighscoreform(@Window).Category12Toggle.Selected := 1;
        Thighscoreform(@Window).Category12Toggle.Activate;
      end;
    13:
      begin
        Thighscoreform(@Window).Category13Toggle.Selected := 1;
        Thighscoreform(@Window).Category13Toggle.Activate;
      end;
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x000d319b }
{ ADDRESS: MAIN 0x0008310a }
procedure ReleaseHighScoreWindowBitmaps(Window: PHighScoreFormView);
begin
  Thighscoreform(Window).HighScoreBackgroundBitmap.Free;
  Thighscoreform(Window).ActionButtonBitmap.Free;
  Thighscoreform(Window).PressedActionButtonBitmap.Free;
  Thighscoreform(Window).CategoryToggleBitmap.Free;
  Thighscoreform(Window).SelectedCategoryToggleBitmap.Free;
end;

{ ADDRESS: ENGLISH 0x000d31ed }
{ ADDRESS: MAIN 0x0008315c }
procedure ReleaseHighScoreResources(UnusedWindow: Pointer);
begin
  FreeMem(MAP.HighScoreCaptionsPtr, SizeOf(TScoreCaptionRows));
  FreeMem(MAP.HighScoreTablePtr, SizeOf(THighScoreTable));
{$IFDEF ENGLISH}
  FreeMem(MAP.LegacyHighScoreTablePtr, SizeOf(TLegacyHighScoreTable));
  FreeMem(MAP.AdditionalHighScoreCaptionsPtr, SizeOf(TAdditionalHighScoreCaptions));
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d3234 }
{ ADDRESS: MAIN 0x00083183 }
procedure InitializeHighScoreResources(Window: Pointer);
begin
  GetMem(MAP.HighScoreCaptionsPtr, SizeOf(TScoreCaptionRows));
  GetMem(MAP.HighScoreTablePtr, SizeOf(THighScoreTable));
{$IFDEF ENGLISH}
  GetMem(MAP.LegacyHighScoreTablePtr, SizeOf(TLegacyHighScoreTable));
  GetMem(MAP.AdditionalHighScoreCaptionsPtr, SizeOf(TAdditionalHighScoreCaptions));
{$ENDIF}
  LoadHighScoreCaptions(@PByteValue(Window)^);
  ReadHighScoreFiles(@PByteValue(Window)^);
end;

{ ADDRESS: ENGLISH 0x000d328b }
{ ADDRESS: MAIN 0x000831bc }
procedure Thighscoreform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (ssLeft in Shift) and
    (CloseButton.HandleMouseDown(X, Y, Bild) or
      BackButton.HandleMouseDown(X, Y, Bild) or
      ClearButton.HandleMouseDown(X, Y, Bild) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category2Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category3Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category4Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category5Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category6Toggle) or
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
      ((not MAP.GermanRetailMedia) and
       (UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category8Toggle) or
{$ELSE}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category8Toggle) or
{$ENDIF}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category9Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category10Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category11Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category12Toggle) or
{$IFDEF HD_WIN32}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category13Toggle))) or
{$ELSE}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category13Toggle) or
{$ENDIF}
{$ENDIF}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Category0Toggle)) then
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000d34f4 }
{ ADDRESS: MAIN 0x00083347 }
procedure Thighscoreform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CloseButton.HandleMouseUp(X, Y, Bild) or
    BackButton.HandleMouseUp(X, Y, Bild) or
    ClearButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;
end.
