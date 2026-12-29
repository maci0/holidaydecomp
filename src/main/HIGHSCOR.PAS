unit highscor;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form Thighscoreform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;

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
{$IFDEF EXPANDED}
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
{$IFDEF EXPANDED}
    Category8Toggle: THighScoreCategory8Toggle;
    Category9Toggle: THighScoreCategory9Toggle;
    Category10Toggle: THighScoreCategory10Toggle;
    Category11Toggle: THighScoreCategory11Toggle;
    Category12Toggle: THighScoreCategory12Toggle;
    Category13Toggle: THighScoreCategory13Toggle;
{$ENDIF}
    HighScoreBackgroundBitmap: Graphics.TBitmap;
  public
    ReturnToOptions: Byte;
    procedure SortAndSaveHighScoreTables;
    procedure HideHighScoreWindow;
    procedure RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt);
    procedure RedrawHighScoreRows;
    procedure ReadHighScoreFiles;
    procedure WriteHighScoreFiles;
    procedure ShowHighScoreWindow;
    procedure LoadHighScoreCaptions;
    procedure InitializeHighScoreWindow;
    procedure ReleaseHighScoreWindowBitmaps;
    procedure ReleaseHighScoreResources;
    procedure InitializeHighScoreResources;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  end;

{$I HIGHSCOR.INC}

implementation

uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, SOUND, MAP;

var
  HighscoreForm: Thighscoreform absolute MAP.HighscoreFormPtr;

{ ADDRESS: ENGLISH 0x000d0109 }
{ ADDRESS: ERWEITERT 0x000d0109 }
{ ADDRESS: MAIN 0x00081853 }
procedure Thighscoreform.SortAndSaveHighScoreTables;
var
  SwapScore: LongInt;
  SwapText: string;
  Pass, RowIndex: Integer;
  CategoryIndex: ShortInt;
begin
{$IFDEF PLUS}
  for CategoryIndex := 0 to 13 - 7 * Ord(MAP.GermanRetailMedia) do
{$ELSE}
  for CategoryIndex := 0 to {$IFDEF EXPANDED}13{$ELSE}6{$ENDIF} do
{$ENDIF}
    for Pass := 0 to 9 do
      for RowIndex := 0 to 8 do
        if MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].RatingScore <
          MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].RatingScore then
        begin
          SwapScore := MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].RatingScore;
          MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].RatingScore :=
            MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].RatingScore;
          MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].RatingScore := SwapScore;
          SwapText := MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].EntryLabelText;
          MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].EntryLabelText :=
            MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].EntryLabelText;
          MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].EntryLabelText := SwapText;
          SwapText := MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].NetWorthText;
          MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].NetWorthText :=
            MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].NetWorthText;
          MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].NetWorthText := SwapText;
          SwapText := MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].RecordedDateText;
          MAP.HighScoreTablePtr^[RowIndex, CategoryIndex].RecordedDateText :=
            MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].RecordedDateText;
          MAP.HighScoreTablePtr^[RowIndex + 1, CategoryIndex].RecordedDateText := SwapText;
        end;
  HighscoreForm.WriteHighScoreFiles;
end;

{ ADDRESS: ENGLISH 0x000d0412 }
{ ADDRESS: ERWEITERT 0x000d0412 }
{ ADDRESS: MAIN 0x00081b5c }
procedure Thighscoreform.HideHighScoreWindow;
begin
  TControl(MAP.EndingFormPtr).Enabled := True;
  if ReturnToOptions <> 0 then
  begin
    ReturnToOptions := 0;
    TControl(MAP.OptionsFormPtr).Enabled := True;
  end;
  TControl(HighscoreFormPtr).Enabled := False;
  Hide;
end;

{ ADDRESS: ENGLISH 0x000d045b }
{ ADDRESS: ERWEITERT 0x000d045b }
{ ADDRESS: MAIN 0x00081ba5 }
procedure THighScoreBackButton.Activate;
begin
  HighscoreForm.HideHighScoreWindow;
  HighscoreForm.ReleaseHighScoreWindowBitmaps;
end;

{ ADDRESS: ENGLISH 0x000d0478 }
{ ADDRESS: ERWEITERT 0x000d0478 }
{ ADDRESS: MAIN 0x00081bc2 }
procedure THighScoreCloseButton.Activate;
begin
  HighscoreForm.HideHighScoreWindow;
  HighscoreForm.ReleaseHighScoreWindowBitmaps;
end;

{ ADDRESS: ENGLISH 0x000d0495 }
{ ADDRESS: ERWEITERT 0x000d0495 }
{ ADDRESS: MAIN 0x00081bdf }
procedure Thighscoreform.RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt);
begin
  SelectedHighScoreCategory := DATEN.ScenarioStateFlags.ActiveScenarioIndex;
  MAP.HighScoreTablePtr^[9, ShortInt(SelectedHighScoreCategory)].RatingScore := Score;
  MAP.HighScoreTablePtr^[9, ShortInt(SelectedHighScoreCategory)].EntryLabelText := EntryLabel;
  MAP.HighScoreTablePtr^[9, ShortInt(SelectedHighScoreCategory)].RecordedDateText := RecordedDate;
  MAP.HighScoreTablePtr^[9, ShortInt(SelectedHighScoreCategory)].NetWorthText := NetWorthText;
  SortAndSaveHighScoreTables;
end;

{ ADDRESS: ENGLISH 0x000d055d }
{ ADDRESS: ERWEITERT 0x000d055d }
{ ADDRESS: MAIN 0x00081ca7 }
procedure THighScoreClearButton.Activate;
var
  RowIndex: Integer;
begin
  for RowIndex := 0 to 9 do
  begin
    MAP.HighScoreTablePtr^[RowIndex, ShortInt(SelectedHighScoreCategory)].RatingScore := 0;
    MAP.HighScoreTablePtr^[RowIndex, ShortInt(SelectedHighScoreCategory)].EntryLabelText := '';
    MAP.HighScoreTablePtr^[RowIndex, ShortInt(SelectedHighScoreCategory)].RecordedDateText := '';
    MAP.HighScoreTablePtr^[RowIndex, ShortInt(SelectedHighScoreCategory)].NetWorthText := '';
  end;
  HighscoreForm.WriteHighScoreFiles;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d05ff }
{ ADDRESS: ERWEITERT 0x000d05ff }
{ ADDRESS: MAIN 0x00081d49 }
procedure Thighscoreform.RedrawHighScoreRows;
var
  UnusedFrameWord: Word;
  RowIndex: Integer;
begin
{$IFDEF PLUS}
  WinProcs.BitBlt(LogicalCanvas(Bild).Handle, 0, 48, 640, 160,
{$ELSE}
  WinProcs.BitBlt(Bild.Canvas.Handle, 0, 48, 640, 160,
{$ENDIF}
    HighScoreBackgroundBitmap.Canvas.Handle, 0, 48, SRCCOPY);
  for RowIndex := 0 to 9 do
  begin
    if RowIndex <> 9 then
      GFX.DrawBitmapText(Bild, GFX.FontBody, 0, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
        IntToStr(RowIndex + 1))
    else
      GFX.DrawBitmapText(Bild, GFX.FontBody, 0, RowIndex * 16 + 48, 128, 0, TextAlignCenter, '...');
    GFX.DrawBitmapText(Bild, GFX.FontBody, 128, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      MAP.HighScoreTablePtr^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].EntryLabelText);
    GFX.DrawBitmapText(Bild, GFX.FontBody, 256, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      MAP.HighScoreTablePtr^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].RecordedDateText);
    GFX.DrawBitmapText(Bild, GFX.FontBody, 384, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      IntToStr(MAP.HighScoreTablePtr^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].RatingScore));
    GFX.DrawBitmapText(Bild, GFX.FontBody, 512, RowIndex * 16 + 48, 128, 0, TextAlignCenter,
      MAP.HighScoreTablePtr^[RowIndex, ShortInt(MAP.SelectedHighScoreCategory)].NetWorthText);
  end;
end;

{$IFDEF PLUS}
procedure ClearExtraCategoryToggles;
begin
  if MAP.GermanRetailMedia then Exit;
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000d07ee }
{ ADDRESS: ERWEITERT 0x000d07ee }
{ ADDRESS: MAIN 0x00081f38 }
procedure THighScoreCategory1Toggle.Activate;
begin
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
{$IFDEF PLUS}
  ClearExtraCategoryToggles;
{$ELSE}
{$IFDEF EXPANDED}
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := DATEN.ScenarioMoney;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d0961 }
{ ADDRESS: ERWEITERT 0x000d0961 }
{ ADDRESS: MAIN 0x00081ffd }
procedure THighScoreCategory2Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
{$IFDEF PLUS}
  ClearExtraCategoryToggles;
{$ELSE}
{$IFDEF EXPANDED}
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := DATEN.ScenarioGuests;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d0ad4 }
{ ADDRESS: ERWEITERT 0x000d0ad4 }
{ ADDRESS: MAIN 0x000820c2 }
procedure THighScoreCategory3Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
{$IFDEF PLUS}
  ClearExtraCategoryToggles;
{$ELSE}
{$IFDEF EXPANDED}
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := DATEN.ScenarioKing;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d0c47 }
{ ADDRESS: ERWEITERT 0x000d0c47 }
{ ADDRESS: MAIN 0x00082187 }
procedure THighScoreCategory4Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
{$IFDEF PLUS}
  ClearExtraCategoryToggles;
{$ELSE}
{$IFDEF EXPANDED}
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := DATEN.ScenarioLuxury;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d0dba }
{ ADDRESS: ERWEITERT 0x000d0dba }
{ ADDRESS: MAIN 0x0008224c }
procedure THighScoreCategory5Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
{$IFDEF PLUS}
  ClearExtraCategoryToggles;
{$ELSE}
{$IFDEF EXPANDED}
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := DATEN.ScenarioSurfer;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d0f2d }
{ ADDRESS: ERWEITERT 0x000d0f2d }
{ ADDRESS: MAIN 0x00082311 }
procedure THighScoreCategory6Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
{$IFDEF PLUS}
  ClearExtraCategoryToggles;
{$ELSE}
{$IFDEF EXPANDED}
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := DATEN.ScenarioEco;
  HighscoreForm.RedrawHighScoreRows;
end;

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x000d10a0 }
{ ADDRESS: ERWEITERT 0x000d10a0 }
procedure THighScoreCategory8Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
  SelectedHighScoreCategory := DATEN.ScenarioEastFrisia;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d1213 }
{ ADDRESS: ERWEITERT 0x000d1213 }
procedure THighScoreCategory9Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
  SelectedHighScoreCategory := DATEN.ScenarioCamper;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d1386 }
{ ADDRESS: ERWEITERT 0x000d1386 }
procedure THighScoreCategory10Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
  SelectedHighScoreCategory := DATEN.ScenarioBedAndBreakfast;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d14f9 }
{ ADDRESS: ERWEITERT 0x000d14f9 }
procedure THighScoreCategory11Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
  SelectedHighScoreCategory := DATEN.ScenarioPrMiracle;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d166c }
{ ADDRESS: ERWEITERT 0x000d166c }
procedure THighScoreCategory12Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
  SelectedHighScoreCategory := DATEN.ScenarioHurry;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d17df }
{ ADDRESS: ERWEITERT 0x000d17df }
procedure THighScoreCategory13Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category0Toggle.ClearSelection(HighscoreForm.Bild);
  SelectedHighScoreCategory := DATEN.ScenarioChallenge;
  HighscoreForm.RedrawHighScoreRows;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000d1952 }
{ ADDRESS: ERWEITERT 0x000d1952 }
{ ADDRESS: MAIN 0x000823d6 }
procedure THighScoreCategory0Toggle.Activate;
begin
  HighscoreForm.Category1Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category2Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category3Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category4Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category5Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category6Toggle.ClearSelection(HighscoreForm.Bild);
{$IFDEF PLUS}
  ClearExtraCategoryToggles;
{$ELSE}
{$IFDEF EXPANDED}
  HighscoreForm.Category8Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category9Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category10Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category11Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category12Toggle.ClearSelection(HighscoreForm.Bild);
  HighscoreForm.Category13Toggle.ClearSelection(HighscoreForm.Bild);
{$ENDIF}
{$ENDIF}
  SelectedHighScoreCategory := DATEN.ScenarioRetirement;
  HighscoreForm.RedrawHighScoreRows;
end;

{ ADDRESS: ENGLISH 0x000d1adf }
{ ADDRESS: ERWEITERT 0x000d1adf }
{ ADDRESS: MAIN 0x000824a8 }
procedure Thighscoreform.ReadHighScoreFiles;
var
  ScoreFile: file;
  IoStatus: Integer;
{$IFDEF EXPANDED}
  RowIndex: Integer;
{$ENDIF}
{$IFDEF WIN32}
  SavedFileMode: Byte;
{$ENDIF}
begin
  {$I-}
{$IFDEF WIN32}
  SavedFileMode := FileMode;
  FileMode := fmOpenRead or fmShareDenyWrite;
  try
{$ENDIF}
  System.Assign(ScoreFile, MAP.SoundDirectory + 'highscor.wav');
  Reset(ScoreFile, 1);
{$IFDEF EXPANDED}
  BlockRead(ScoreFile, MAP.LegacyHighScoreTablePtr^, SizeOf(TLegacyHighScoreTable));
{$ELSE}
  BlockRead(ScoreFile, MAP.HighScoreTablePtr^, SizeOf(THighScoreTable));
{$ENDIF}
  IoStatus := IOResult;
  System.Close(ScoreFile);
{$IFDEF EXPANDED}
  for RowIndex := 0 to 9 do
  begin
    MAP.HighScoreTablePtr^[RowIndex, 0] := MAP.LegacyHighScoreTablePtr^[RowIndex, 0];
    MAP.HighScoreTablePtr^[RowIndex, 1] := MAP.LegacyHighScoreTablePtr^[RowIndex, 1];
    MAP.HighScoreTablePtr^[RowIndex, 2] := MAP.LegacyHighScoreTablePtr^[RowIndex, 2];
    MAP.HighScoreTablePtr^[RowIndex, 3] := MAP.LegacyHighScoreTablePtr^[RowIndex, 3];
    MAP.HighScoreTablePtr^[RowIndex, 4] := MAP.LegacyHighScoreTablePtr^[RowIndex, 4];
    MAP.HighScoreTablePtr^[RowIndex, 5] := MAP.LegacyHighScoreTablePtr^[RowIndex, 5];
    MAP.HighScoreTablePtr^[RowIndex, 6] := MAP.LegacyHighScoreTablePtr^[RowIndex, 6];
  end;
{$IFDEF PLUS}
  if not MAP.GermanRetailMedia then
{$ENDIF}
  begin
    System.Assign(ScoreFile, MAP.UpgradeDirectoryPath + 'highsco2.wav');
    Reset(ScoreFile, 1);
    BlockRead(ScoreFile, MAP.LegacyHighScoreTablePtr^, SizeOf(TLegacyHighScoreTable));
    IoStatus := IOResult;
    System.Close(ScoreFile);
    for RowIndex := 0 to 9 do
    begin
      MAP.HighScoreTablePtr^[RowIndex, 8] := MAP.LegacyHighScoreTablePtr^[RowIndex, 1];
      MAP.HighScoreTablePtr^[RowIndex, 9] := MAP.LegacyHighScoreTablePtr^[RowIndex, 2];
      MAP.HighScoreTablePtr^[RowIndex, 10] := MAP.LegacyHighScoreTablePtr^[RowIndex, 3];
      MAP.HighScoreTablePtr^[RowIndex, 11] := MAP.LegacyHighScoreTablePtr^[RowIndex, 4];
      MAP.HighScoreTablePtr^[RowIndex, 12] := MAP.LegacyHighScoreTablePtr^[RowIndex, 5];
      MAP.HighScoreTablePtr^[RowIndex, 13] := MAP.LegacyHighScoreTablePtr^[RowIndex, 6];
    end;
  end;
{$ENDIF}
{$IFDEF WIN32}
  finally
    FileMode := SavedFileMode;
  end;
{$ENDIF}
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000d1e08 }
{ ADDRESS: ERWEITERT 0x000d1e08 }
{ ADDRESS: MAIN 0x00082517 }
procedure Thighscoreform.WriteHighScoreFiles;
var
  ScoreFile: file;
  IoStatus: Integer;
{$IFDEF EXPANDED}
  RowIndex: Integer;
{$ENDIF}
begin
  {$I-}
{$IFDEF EXPANDED}
  for RowIndex := 0 to 9 do
  begin
    MAP.LegacyHighScoreTablePtr^[RowIndex, 0] := MAP.HighScoreTablePtr^[RowIndex, 0];
    MAP.LegacyHighScoreTablePtr^[RowIndex, 1] := MAP.HighScoreTablePtr^[RowIndex, 1];
    MAP.LegacyHighScoreTablePtr^[RowIndex, 2] := MAP.HighScoreTablePtr^[RowIndex, 2];
    MAP.LegacyHighScoreTablePtr^[RowIndex, 3] := MAP.HighScoreTablePtr^[RowIndex, 3];
    MAP.LegacyHighScoreTablePtr^[RowIndex, 4] := MAP.HighScoreTablePtr^[RowIndex, 4];
    MAP.LegacyHighScoreTablePtr^[RowIndex, 5] := MAP.HighScoreTablePtr^[RowIndex, 5];
    MAP.LegacyHighScoreTablePtr^[RowIndex, 6] := MAP.HighScoreTablePtr^[RowIndex, 6];
  end;
{$ENDIF}
  System.Assign(ScoreFile, MAP.SoundDirectory + 'highscor.wav');
  Rewrite(ScoreFile, 1);
{$IFDEF EXPANDED}
  BlockWrite(ScoreFile, MAP.LegacyHighScoreTablePtr^, SizeOf(TLegacyHighScoreTable));
{$ELSE}
  BlockWrite(ScoreFile, MAP.HighScoreTablePtr^, SizeOf(THighScoreTable));
{$ENDIF}
  IoStatus := IOResult;
  System.Close(ScoreFile);
{$IFDEF EXPANDED}
{$IFDEF PLUS}
  if not MAP.GermanRetailMedia then
{$ENDIF}
  begin
    for RowIndex := 0 to 9 do
    begin
      MAP.LegacyHighScoreTablePtr^[RowIndex, 1] := MAP.HighScoreTablePtr^[RowIndex, 8];
      MAP.LegacyHighScoreTablePtr^[RowIndex, 2] := MAP.HighScoreTablePtr^[RowIndex, 9];
      MAP.LegacyHighScoreTablePtr^[RowIndex, 3] := MAP.HighScoreTablePtr^[RowIndex, 10];
      MAP.LegacyHighScoreTablePtr^[RowIndex, 4] := MAP.HighScoreTablePtr^[RowIndex, 11];
      MAP.LegacyHighScoreTablePtr^[RowIndex, 5] := MAP.HighScoreTablePtr^[RowIndex, 12];
      MAP.LegacyHighScoreTablePtr^[RowIndex, 6] := MAP.HighScoreTablePtr^[RowIndex, 13];
    end;
    System.Assign(ScoreFile, MAP.UpgradeDirectoryPath + 'highsco2.wav');
    Rewrite(ScoreFile, 1);
    BlockWrite(ScoreFile, MAP.LegacyHighScoreTablePtr^, SizeOf(TLegacyHighScoreTable));
    IoStatus := IOResult;
    System.Close(ScoreFile);
  end;
{$ENDIF}
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000d2117 }
{ ADDRESS: ERWEITERT 0x000d2117 }
{ ADDRESS: MAIN 0x00082579 }
procedure Thighscoreform.ShowHighScoreWindow;
begin
  InitializeHighScoreWindow;
  Top := (MAP.DisplayHeight - Height) div 2;
  Left := (MAP.DisplayWidth - Width) div 2;
{$IFDEF PLUS}
  LogicalCanvas(Bild).Draw(0, 0, HighScoreBackgroundBitmap);
{$ELSE}
  Bild.Canvas.Draw(0, 0, HighScoreBackgroundBitmap);
{$ENDIF}
  CloseButton.Enable(Bild);
  BackButton.Enable(Bild);
  ClearButton.Enable(Bild);
  Category1Toggle.Enable(Bild);
  Category2Toggle.Enable(Bild);
  Category3Toggle.Enable(Bild);
  Category4Toggle.Enable(Bild);
  Category5Toggle.Enable(Bild);
  Category6Toggle.Enable(Bild);
  Category0Toggle.Enable(Bild);
{$IFDEF EXPANDED}
{$IFDEF PLUS}
  if not MAP.GermanRetailMedia then
{$ENDIF}
  begin
    Category8Toggle.Enable(Bild);
    Category9Toggle.Enable(Bild);
    Category10Toggle.Enable(Bild);
    Category11Toggle.Enable(Bild);
    Category12Toggle.Enable(Bild);
    Category13Toggle.Enable(Bild);
  end;
{$ENDIF}
  GFX.DrawBitmapText(Bild, GFX.FontTitle, 16, 0, MAP.DefaultMapViewportWidth, 0, TextAlignCenter,
    MAP.HighScoreCaptionsPtr^[0]);
  GFX.DrawBitmapText(Bild, GFX.FontBody, 0,
    {$IFDEF PLUS}214 + 6 * Ord(MAP.GermanRetailMedia){$ELSE}{$IFDEF EXPANDED}214{$ELSE}220{$ENDIF}{$ENDIF},
    640, 0, TextAlignCenter, MAP.HighScoreCaptionsPtr^[3]);
  GFX.DrawBitmapText(Bild, GFX.FontAlert, 0, 32, 128, 0, TextAlignCenter,
    MAP.HighScoreCaptionsPtr^[11]);
  GFX.DrawBitmapText(Bild, GFX.FontAlert, 128, 32, 128, 0, TextAlignCenter,
    MAP.HighScoreCaptionsPtr^[12]);
  GFX.DrawBitmapText(Bild, GFX.FontAlert, 256, 32, 128, 0, TextAlignCenter,
    MAP.HighScoreCaptionsPtr^[13]);
  GFX.DrawBitmapText(Bild, GFX.FontAlert, 384, 32, 128, 0, TextAlignCenter,
    MAP.HighScoreCaptionsPtr^[14]);
  GFX.DrawBitmapText(Bild, GFX.FontAlert, 512, 32, 128, 0, TextAlignCenter,
    MAP.HighScoreCaptionsPtr^[15]);
  RedrawHighScoreRows;
  Bild.Refresh;
  TForm(MAP.HighscoreFormPtr).Show;
  Enabled := True;
  ReturnToOptions := 0;
end;

{ ADDRESS: ENGLISH 0x000d2493 }
{ ADDRESS: ERWEITERT 0x000d2493 }
{ ADDRESS: MAIN 0x0008284c }
procedure Thighscoreform.LoadHighScoreCaptions;
var
  CaptionFile: System.Text;
  Line: string;
  IoStatus: Integer;
begin
  {$I-}
  System.Assign(CaptionFile, MAP.TextDirectory + 'highscor.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[0] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[1] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[2] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[3] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[4] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[5] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[6] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[7] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[8] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[9] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[10] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[11] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[12] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[13] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[14] := Line;
  ReadLn(CaptionFile, Line);
  MAP.HighScoreCaptionsPtr^[15] := Line;
  IoStatus := IOResult;
  System.Close(CaptionFile);
{$IFDEF EXPANDED}
{$IFDEF PLUS}
  if not MAP.GermanRetailMedia then
{$ENDIF}
  begin
    System.Assign(CaptionFile, MAP.UpgradeDirectoryPath + 'highsco2.txt');
    Reset(CaptionFile);
    ReadLn(CaptionFile, Line);
    MAP.AdditionalHighScoreCaptionsPtr^[0] := Line;
    ReadLn(CaptionFile, Line);
    MAP.AdditionalHighScoreCaptionsPtr^[1] := Line;
    ReadLn(CaptionFile, Line);
    MAP.AdditionalHighScoreCaptionsPtr^[2] := Line;
    ReadLn(CaptionFile, Line);
    MAP.AdditionalHighScoreCaptionsPtr^[3] := Line;
    ReadLn(CaptionFile, Line);
    MAP.AdditionalHighScoreCaptionsPtr^[4] := Line;
    ReadLn(CaptionFile, Line);
    MAP.AdditionalHighScoreCaptionsPtr^[5] := Line;
    IoStatus := IOResult;
    System.Close(CaptionFile);
  end;
{$ENDIF}
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000d29ac }
{ ADDRESS: ERWEITERT 0x000d29ac }
{ ADDRESS: MAIN 0x00082bf0 }
procedure Thighscoreform.InitializeHighScoreWindow;
var
  UnusedFrameWords: array[0..2] of Word;
begin
  SortAndSaveHighScoreTables;
  HighScoreBackgroundBitmap := Graphics.TBitmap.Create;
  ActionButtonBitmap := Graphics.TBitmap.Create;
  PressedActionButtonBitmap := Graphics.TBitmap.Create;
  CategoryToggleBitmap := Graphics.TBitmap.Create;
  SelectedCategoryToggleBitmap := Graphics.TBitmap.Create;
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
    HighScoreBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'highscor.bmp');
    ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
    PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
    CategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strakn.bmp');
    SelectedCategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'straknpr.bmp');
  end
  else
  begin
    HighScoreBackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'highsco2.bmp');
    ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
    PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
    CategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2.bmp');
    SelectedCategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2p.bmp');
  end;
{$ELSE}
{$IFDEF EXPANDED}
  HighScoreBackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'highsco2.bmp');
  ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
  PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
  CategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2.bmp');
  SelectedCategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2p.bmp');
  { kept: native English binary loads these 5 bitmaps twice. }
  HighScoreBackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'highsco2.bmp');
  ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
  PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
  CategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2.bmp');
  SelectedCategoryToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2p.bmp');
{$ELSE}
  HighScoreBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'highscor.bmp');
  ActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbu.bmp');
  PressedActionButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'highbupr.bmp');
  CategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strakn.bmp');
  SelectedCategoryToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'straknpr.bmp');
{$ENDIF}
{$ENDIF}
  PNativeHighScoreCloseButton(@CloseButton)^.Initialize(
    @ActionButtonBitmap, @PressedActionButtonBitmap,
    MAP.HighScoreCaptionsPtr^[1], GFX.FontBody, 528, 265, 100, 20);
  PNativeHighScoreBackButton(@BackButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  PNativeHighScoreClearButton(@ClearButton)^.Initialize(
    @ActionButtonBitmap, @PressedActionButtonBitmap,
    MAP.HighScoreCaptionsPtr^[2], GFX.FontBody, 421, 265, 100, 20);
{$IFDEF EXPANDED}
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
  PNativeHighScoreCategory1Toggle(@Category1Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[4], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 8, 237, 160, 16);
  PNativeHighScoreCategory2Toggle(@Category2Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[5], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 8, 257, 160, 16);
  PNativeHighScoreCategory3Toggle(@Category3Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[6], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 8, 277, 160, 16);
  PNativeHighScoreCategory4Toggle(@Category4Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[7], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 192, 237, 160, 16);
  PNativeHighScoreCategory5Toggle(@Category5Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[8], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 192, 257, 160, 16);
  PNativeHighScoreCategory6Toggle(@Category6Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[9], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 192, 277, 160, 16);
  PNativeHighScoreCategory0Toggle(@Category0Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[10], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 392, 237, 160, 16);
  end
  else
{$ENDIF}
  begin
  PNativeHighScoreCategory1Toggle(@Category1Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[4], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 3, 230, 126, 13);
  PNativeHighScoreCategory2Toggle(@Category2Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[5], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 3, 247, 126, 13);
  PNativeHighScoreCategory3Toggle(@Category3Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[6], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 3, 264, 126, 13);
  PNativeHighScoreCategory4Toggle(@Category4Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[7], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 3, 281, 126, 13);
  PNativeHighScoreCategory5Toggle(@Category5Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[8], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 129, 230, 126, 13);
  PNativeHighScoreCategory6Toggle(@Category6Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[9], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 129, 247, 126, 13);
  PNativeHighScoreCategory8Toggle(@Category8Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.AdditionalHighScoreCaptionsPtr^[0], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 129, 264, 126, 13);
  PNativeHighScoreCategory9Toggle(@Category9Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.AdditionalHighScoreCaptionsPtr^[1], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 129, 281, 126, 13);
  PNativeHighScoreCategory10Toggle(@Category10Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.AdditionalHighScoreCaptionsPtr^[2], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 265, 230, 126, 13);
  PNativeHighScoreCategory11Toggle(@Category11Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.AdditionalHighScoreCaptionsPtr^[3], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 265, 247, 126, 13);
  PNativeHighScoreCategory12Toggle(@Category12Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.AdditionalHighScoreCaptionsPtr^[4], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 265, 264, 126, 13);
  PNativeHighScoreCategory13Toggle(@Category13Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.AdditionalHighScoreCaptionsPtr^[5], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 265, 281, 126, 13);
  PNativeHighScoreCategory0Toggle(@Category0Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[10], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 421, 230, 126, 13);
  end;
{$ELSE}
  PNativeHighScoreCategory1Toggle(@Category1Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[4], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 8, 237, 160, 16);
  PNativeHighScoreCategory2Toggle(@Category2Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[5], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 8, 257, 160, 16);
  PNativeHighScoreCategory3Toggle(@Category3Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[6], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 8, 277, 160, 16);
  PNativeHighScoreCategory4Toggle(@Category4Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[7], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 192, 237, 160, 16);
  PNativeHighScoreCategory5Toggle(@Category5Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[8], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 192, 257, 160, 16);
  PNativeHighScoreCategory6Toggle(@Category6Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[9], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 192, 277, 160, 16);
  PNativeHighScoreCategory0Toggle(@Category0Toggle)^.Initialize(
    @CategoryToggleBitmap, @SelectedCategoryToggleBitmap,
    MAP.HighScoreCaptionsPtr^[10], GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight, 392, 237, 160, 16);
{$ENDIF}
  Height := 300;
  Width := 640;
  Bild.Height := 300;
  Bild.Width := 640;
  Bild.Top := 0;
  Bild.Left := 0;
{$IFDEF PLUS}
  PrepareScaledBitmap(Bild);
  ScalePanel(Self, Bild);
{$ENDIF}
  Top := (MAP.DisplayHeight - Height) div 2;
  Left := (MAP.DisplayWidth - Width) div 2;
  case DATEN.ScenarioStateFlags.ActiveScenarioIndex of
    DATEN.ScenarioRetirement:
      begin
        Category0Toggle.Selected := 1;
        Category0Toggle.Activate;
      end;
    DATEN.ScenarioMoney:
      begin
        Category1Toggle.Selected := 1;
        Category1Toggle.Activate;
      end;
    DATEN.ScenarioGuests:
      begin
        Category2Toggle.Selected := 1;
        Category2Toggle.Activate;
      end;
    DATEN.ScenarioKing:
      begin
        Category3Toggle.Selected := 1;
        Category3Toggle.Activate;
      end;
    DATEN.ScenarioLuxury:
      begin
        Category4Toggle.Selected := 1;
        Category4Toggle.Activate;
      end;
    DATEN.ScenarioSurfer:
      begin
        Category5Toggle.Selected := 1;
        Category5Toggle.Activate;
      end;
    DATEN.ScenarioEco:
      begin
        Category6Toggle.Selected := 1;
        Category6Toggle.Activate;
      end;
{$IFDEF EXPANDED}
    DATEN.ScenarioEastFrisia:
      begin
        Category8Toggle.Selected := 1;
        Category8Toggle.Activate;
      end;
    DATEN.ScenarioCamper:
      begin
        Category9Toggle.Selected := 1;
        Category9Toggle.Activate;
      end;
    DATEN.ScenarioBedAndBreakfast:
      begin
        Category10Toggle.Selected := 1;
        Category10Toggle.Activate;
      end;
    DATEN.ScenarioPrMiracle:
      begin
        Category11Toggle.Selected := 1;
        Category11Toggle.Activate;
      end;
    DATEN.ScenarioHurry:
      begin
        Category12Toggle.Selected := 1;
        Category12Toggle.Activate;
      end;
    DATEN.ScenarioChallenge:
      begin
        Category13Toggle.Selected := 1;
        Category13Toggle.Activate;
      end;
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x000d319b }
{ ADDRESS: ERWEITERT 0x000d319b }
{ ADDRESS: MAIN 0x0008310a }
procedure Thighscoreform.ReleaseHighScoreWindowBitmaps;
begin
  HighScoreBackgroundBitmap.Free;
  ActionButtonBitmap.Free;
  PressedActionButtonBitmap.Free;
  CategoryToggleBitmap.Free;
  SelectedCategoryToggleBitmap.Free;
end;

{ ADDRESS: ENGLISH 0x000d31ed }
{ ADDRESS: ERWEITERT 0x000d31ed }
{ ADDRESS: MAIN 0x0008315c }
procedure Thighscoreform.ReleaseHighScoreResources;
begin
  FreeMem(MAP.HighScoreCaptionsPtr, SizeOf(TScoreCaptionRows));
  FreeMem(MAP.HighScoreTablePtr, SizeOf(THighScoreTable));
{$IFDEF EXPANDED}
  FreeMem(MAP.LegacyHighScoreTablePtr, SizeOf(TLegacyHighScoreTable));
  FreeMem(MAP.AdditionalHighScoreCaptionsPtr, SizeOf(TAdditionalHighScoreCaptions));
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d3234 }
{ ADDRESS: ERWEITERT 0x000d3234 }
{ ADDRESS: MAIN 0x00083183 }
procedure Thighscoreform.InitializeHighScoreResources;
begin
  GetMem(MAP.HighScoreCaptionsPtr, SizeOf(TScoreCaptionRows));
  GetMem(MAP.HighScoreTablePtr, SizeOf(THighScoreTable));
{$IFDEF EXPANDED}
  GetMem(MAP.LegacyHighScoreTablePtr, SizeOf(TLegacyHighScoreTable));
  GetMem(MAP.AdditionalHighScoreCaptionsPtr, SizeOf(TAdditionalHighScoreCaptions));
{$ENDIF}
  LoadHighScoreCaptions;
  ReadHighScoreFiles;
end;

{ ADDRESS: ENGLISH 0x000d328b }
{ ADDRESS: ERWEITERT 0x000d328b }
{ ADDRESS: MAIN 0x000831bc }
procedure Thighscoreform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (ssLeft in Shift) and
    (CloseButton.HandleMouseDown(X, Y, Bild) or
      BackButton.HandleMouseDown(X, Y, Bild) or
      ClearButton.HandleMouseDown(X, Y, Bild) or
      Category1Toggle.SelectAtPoint(X, Y, Bild) or
      Category2Toggle.SelectAtPoint(X, Y, Bild) or
      Category3Toggle.SelectAtPoint(X, Y, Bild) or
      Category4Toggle.SelectAtPoint(X, Y, Bild) or
      Category5Toggle.SelectAtPoint(X, Y, Bild) or
      Category6Toggle.SelectAtPoint(X, Y, Bild) or
{$IFDEF EXPANDED}
      {$IFDEF PLUS}((not MAP.GermanRetailMedia) and ({$ENDIF}Category8Toggle.SelectAtPoint(X, Y, Bild) or
      Category9Toggle.SelectAtPoint(X, Y, Bild) or
      Category10Toggle.SelectAtPoint(X, Y, Bild) or
      Category11Toggle.SelectAtPoint(X, Y, Bild) or
      Category12Toggle.SelectAtPoint(X, Y, Bild) or
      Category13Toggle.SelectAtPoint(X, Y, Bild){$IFDEF PLUS})){$ENDIF} or
{$ENDIF}
      Category0Toggle.SelectAtPoint(X, Y, Bild)) then
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000d34f4 }
{ ADDRESS: ERWEITERT 0x000d34f4 }
{ ADDRESS: MAIN 0x00083347 }
procedure Thighscoreform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CloseButton.HandleMouseUp(X, Y, Bild) or
    BackButton.HandleMouseUp(X, Y, Bild) or
    ClearButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;
end.
