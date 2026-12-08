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
    procedure Activate;virtual;
  end;
  THighScoreCategory2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory3Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory4Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory5Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory6Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  THighScoreCategory8Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory9Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory10Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory11Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory12Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory13Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
{$ENDIF}
  THighScoreCategory0Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreBackButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreClearButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;

procedure SortHighScoreTables(UnusedWindow: Pointer);
procedure HideHighScoreWindow(var Window: TScoreBitmapView);
procedure RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt; Window: Pointer);
procedure RedrawHighScoreRows(Window: Pointer);
procedure ReadHighScoreFiles(UnusedWindow: Pointer);
procedure WriteHighScoreFiles(UnusedWindow: Pointer);
procedure ShowHighScoreWindow(var Window:TScoreBitmapView);
procedure LoadHighScoreCaptions(UnusedWindow: Pointer);
procedure InitializeHighScoreWindow(var Window:TScoreBitmapView);
procedure ReleaseHighScoreWindowBitmaps(Window: PScoreBitmapView);
procedure ReleaseHighScoreResources(UnusedWindow: Pointer);
procedure InitializeHighScoreResources(Window: Pointer);


type
  Thighscoreform = class(TForm)
    Bild: TImage;
  private
    { Observed private fields; original field names are unresolved. }
    PrimaryBitmap: Graphics.TBitmap;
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
uses WINPROCS, DIALOGS, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, SOUND, MAP;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, SOUND, MAP;
{$ENDIF}


{ ADDRESS: ENGLISH 0x000d0109 }
{ ADDRESS: MAIN 0x00081853 }
procedure SortHighScoreTables;
var TempScore:LongInt; TempText:string; Pass,RowIndex:Integer; CategoryIndex:ShortInt;
begin
{$IFDEF ENGLISH}
  for CategoryIndex := 0 to 13 do
    for Pass := 0 to 9 do
      for RowIndex := 0 to 8 do
        if PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].RatingScore <
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex+1,CategoryIndex].RatingScore then begin
          TempScore := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].RatingScore;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].RatingScore :=
            PHighScoreTable(MAP.HighScoreTablePtr)
            ^[RowIndex+1,CategoryIndex].RatingScore;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex+1,CategoryIndex].RatingScore := TempScore;
          TempText := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].EntryLabelText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].EntryLabelText :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex+1,CategoryIndex].EntryLabelText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex+1,CategoryIndex].EntryLabelText := TempText;
          TempText := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].NetWorthText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].NetWorthText :=
            PHighScoreTable(MAP.HighScoreTablePtr)
            ^[RowIndex+1,CategoryIndex].NetWorthText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex+1,CategoryIndex].NetWorthText := TempText;
          TempText := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].RecordedDateText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,CategoryIndex].RecordedDateText :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex+1,CategoryIndex].RecordedDateText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex+1,CategoryIndex].RecordedDateText := TempText;
        end;
  WriteHighScoreFiles(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  for CategoryIndex := 0 to 6 do
    for Pass := 0 to 9 do
      for RowIndex := 0 to 8 do
        if PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].RatingScore <
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].RatingScore then begin
          TempScore := PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].RatingScore;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].RatingScore :=
            PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].RatingScore;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].RatingScore := TempScore;
          TempText := PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].EntryLabelText;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].EntryLabelText :=
            PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].EntryLabelText;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].EntryLabelText := TempText;
          TempText := PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].NetWorthText;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].NetWorthText :=
            PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].NetWorthText;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].NetWorthText := TempText;
          TempText := PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].RecordedDateText;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,CategoryIndex].RecordedDateText :=
            PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].RecordedDateText;
          PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex+1,CategoryIndex].RecordedDateText := TempText;
        end;
  WriteHighScoreFiles(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0412 }
{ ADDRESS: MAIN 0x00081b5c }
procedure HideHighScoreWindow(var Window: TScoreBitmapView);
begin
  TControl(MAP.EndingFormPtr).Enabled := True;
  if Window.ReturnToOptions <> 0 then begin
    Window.ReturnToOptions := 0;
    TControl(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).Enabled := True;
  end;
  TControl(HighscoreFormPtr).Enabled := False;
  TForm(@Window).Hide;
end;

{ ADDRESS: ENGLISH 0x000d045b }
{ ADDRESS: MAIN 0x00081ba5 }
procedure THighScoreBackButton.Activate;
begin
  HideHighScoreWindow(PScoreBitmapView(HighscoreFormPtr)^);
  ReleaseHighScoreWindowBitmaps(PScoreBitmapView(@PByteValue(HighscoreFormPtr)^));
end;

{ ADDRESS: ENGLISH 0x000d0478 }
{ ADDRESS: MAIN 0x00081bc2 }
procedure THighScoreCloseButton.Activate;
begin
  HideHighScoreWindow(PScoreBitmapView(HighscoreFormPtr)^);
  ReleaseHighScoreWindowBitmaps(PScoreBitmapView(@PByteValue(HighscoreFormPtr)^));
end;

{ ADDRESS: ENGLISH 0x000d0495 }
{ ADDRESS: MAIN 0x00081bdf }
procedure RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt; Window: Pointer);
begin
  SelectedHighScoreCategory := DATEN.ScenarioStateFlags[0];
  PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].RatingScore := Score;
  PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].EntryLabelText :=
    EntryLabel;
  PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].RecordedDateText :=
    RecordedDate;
  PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].NetWorthText :=
    NetWorthText;
  SortHighScoreTables(@PByteValue(Window)^);
end;

{ ADDRESS: ENGLISH 0x000d055d }
{ ADDRESS: MAIN 0x00081ca7 }
procedure THighScoreClearButton.Activate;
var RowIndex: Integer;
begin
  for RowIndex := 0 to 9 do begin
    PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex, ShortInt(SelectedHighScoreCategory)].RatingScore := 0;
    PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex, ShortInt(SelectedHighScoreCategory)].EntryLabelText :=
      '';
    PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex, ShortInt(SelectedHighScoreCategory)].RecordedDateText :=
      '';
    PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex, ShortInt(SelectedHighScoreCategory)].NetWorthText := '';
  end;
  WriteHighScoreFiles(@PByteValue(HighscoreFormPtr)^);
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d05ff }
{ ADDRESS: MAIN 0x00081d49 }
procedure RedrawHighScoreRows(Window:Pointer);
var ReservedDC:Word; RowIndex:Integer;
begin
 WinProcs.BitBlt(TImage(PMenuImageView(Window)^.Image).Canvas.Handle,0,48,640,160,
  TBitmap(PScoreBitmapView(Window)^.HighScoreBackgroundBitmap).Canvas.Handle,0,48,SRCCOPY);
 for RowIndex:=0 to 9 do begin
  if RowIndex<>9 then GFX.DrawBitmapText(PMenuImageView(Window)^.Image,9,0,RowIndex*16+48,128,0,1,IntToStr(RowIndex+1))
  else GFX.DrawBitmapText(PMenuImageView(Window)^.Image,9,0,RowIndex*16+48,128,0,1,'...');
  GFX.DrawBitmapText(PMenuImageView(Window)^.Image,9,128,RowIndex*16+48,128,0,1,
   PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,ShortInt(MAP.SelectedHighScoreCategory)].EntryLabelText);
  GFX.DrawBitmapText(PMenuImageView(Window)^.Image,9,256,RowIndex*16+48,128,0,1,
   PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,ShortInt(MAP.SelectedHighScoreCategory)].RecordedDateText);
  GFX.DrawBitmapText(PMenuImageView(Window)^.Image,9,384,RowIndex*16+48,128,0,1,
   IntToStr(PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,
     ShortInt(MAP.SelectedHighScoreCategory)].RatingScore));
  GFX.DrawBitmapText(PMenuImageView(Window)^.Image,9,512,RowIndex*16+48,128,0,1,
   PHighScoreTable(PPointerSlot(@MAP.HighScoreTablePtr)^)^[RowIndex,ShortInt(MAP.SelectedHighScoreCategory)].NetWorthText);
 end;
end;

{ ADDRESS: ENGLISH 0x000d07ee }
{ ADDRESS: MAIN 0x00081f38 }
procedure THighScoreCategory1Toggle.Activate;
begin
{$IFDEF ENGLISH}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 1;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 1;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0961 }
{ ADDRESS: MAIN 0x00081ffd }
procedure THighScoreCategory2Toggle.Activate;
begin
{$IFDEF ENGLISH}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 2;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 2;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0ad4 }
{ ADDRESS: MAIN 0x000820c2 }
procedure THighScoreCategory3Toggle.Activate;
begin
{$IFDEF ENGLISH}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 3;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 3;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0c47 }
{ ADDRESS: MAIN 0x00082187 }
procedure THighScoreCategory4Toggle.Activate;
begin
{$IFDEF ENGLISH}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 4;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 4;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0dba }
{ ADDRESS: MAIN 0x0008224c }
procedure THighScoreCategory5Toggle.Activate;
begin
{$IFDEF ENGLISH}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 5;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 5;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0f2d }
{ ADDRESS: MAIN 0x00082311 }
procedure THighScoreCategory6Toggle.Activate;
begin
{$IFDEF ENGLISH}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 6;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 6;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000d10a0 }
procedure THighScoreCategory8Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 8;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d1213 }
procedure THighScoreCategory9Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 9;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d1386 }
procedure THighScoreCategory10Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 10;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d14f9 }
procedure THighScoreCategory11Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 11;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d166c }
procedure THighScoreCategory12Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 12;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d17df }
procedure THighScoreCategory13Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 13;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000d1952 }
{ ADDRESS: MAIN 0x000823d6 }
procedure THighScoreCategory0Toggle.Activate;
begin
{$IFDEF ENGLISH}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 0;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ELSE}
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 0;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d1adf }
{ ADDRESS: MAIN 0x000824a8 }
procedure ReadHighScoreFiles;
{$IFDEF ENGLISH}
var ScoreFile: file; IoStatus: Integer; RowIndex: Integer;
{$ELSE}
var ScoreFile: file; IoStatus: Integer;
{$ENDIF}
begin
{$IFDEF ENGLISH}
  {$I-}
  Assign(ScoreFile, PShortString(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'highscor.wav');
  Reset(ScoreFile, 1);
  BlockRead(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
  for RowIndex := 0 to 9 do begin
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,0] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,0];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,1] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,1];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,2] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,2];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,3] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,3];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,4] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,4];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,5] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,5];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,6] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,6];
  end;
  Assign(ScoreFile, PShortString(@MAP.UpgradeDirectoryPath)^ + 'highsco2.wav');
  Reset(ScoreFile, 1);
  BlockRead(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
  for RowIndex := 0 to 9 do begin
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,8] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,1];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,9] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,2];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,10] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)
      ^[RowIndex,3];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,11] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)
      ^[RowIndex,4];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,12] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)
      ^[RowIndex,5];
    PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,13] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)
      ^[RowIndex,6];
  end;
  {$I+}
{$ELSE}
  {$I-}
  Assign(ScoreFile, PShortString(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'highscor.wav');
  Reset(ScoreFile, 1);
  BlockRead(ScoreFile, PByteValue(PPointerSlot(@MAP.HighScoreTablePtr)^)^, SizeOf(THighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
  {$I+}
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d1e08 }
{ ADDRESS: MAIN 0x00082517 }
procedure WriteHighScoreFiles;
{$IFDEF ENGLISH}
var ScoreFile: file; IoStatus: Integer; RowIndex: Integer;
{$ELSE}
var ScoreFile: file; IoStatus: Integer;
{$ENDIF}
begin
{$IFDEF ENGLISH}
  {$I-}
  for RowIndex := 0 to 9 do begin
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,0] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,0];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,1] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,1];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,2] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,2];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,3] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,3];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,4] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,4];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,5] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,5];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,6] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,6];
  end;
  Assign(ScoreFile, PShortString(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'highscor.wav');
  Rewrite(ScoreFile, 1);
  BlockWrite(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
  for RowIndex := 0 to 9 do begin
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,1] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,8];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,2] := PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,9];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,3] :=
      PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,10];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,4] :=
      PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,11];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,5] :=
      PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,12];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[RowIndex,6] :=
      PHighScoreTable(MAP.HighScoreTablePtr)^[RowIndex,13];
  end;
  Assign(ScoreFile, PShortString(@MAP.UpgradeDirectoryPath)^ + 'highsco2.wav');
  Rewrite(ScoreFile, 1);
  BlockWrite(ScoreFile, PByteValue(MAP.LegacyHighScoreTablePtr)^, SizeOf(TLegacyHighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
  {$I+}
{$ELSE}
  {$I-}
  Assign(ScoreFile, PShortString(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'highscor.wav');
  Rewrite(ScoreFile, 1);
  BlockWrite(ScoreFile, PByteValue(PPointerSlot(@MAP.HighScoreTablePtr)^)^, SizeOf(THighScoreTable));
  IoStatus := IOResult;
  Close(ScoreFile);
  {$I+}
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d2117 }
{ ADDRESS: MAIN 0x00082579 }
procedure ShowHighScoreWindow(var Window:TScoreBitmapView);
begin
{$IFDEF ENGLISH}
 InitializeHighScoreWindow(Window);
 TForm(@Window).Top:=(Integer(MAP.DisplayHeight)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.DisplayWidth)-TForm(@Window).Width) div 2;
 TImage(PMenuImageView(@Window)^.Image).Canvas.Draw(0,0,TBitmap(Window.HighScoreBackgroundBitmap));
 PMenuControlDispatchView(@PScoreControlView(@Window)^.CloseButton)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.BackButton)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.ClearButton)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category1Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category2Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category3Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category4Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category5Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category6Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category0Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category8Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category9Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category10Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category11Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category12Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category13Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,1,16,0,624,0,1,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[0]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,9,0,214,640,0,1,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[3]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,0,32,128,0,1,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[11]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,128,32,128,0,1,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[12]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,256,32,128,0,1,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[13]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,384,32,128,0,1,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[14]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,512,32,128,0,1,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[15]);
 RedrawHighScoreRows(@PMenuImageView(@Window)^);
 TImage(PMenuImageView(@Window)^.Image).Refresh;
 TForm(MAP.HighscoreFormPtr).Show;
 TForm(@Window).Enabled:=True;
 Window.ReturnToOptions:=0;
{$ELSE}
 InitializeHighScoreWindow(Window);
 TForm(@Window).Top:=(Integer(MAP.DisplayHeight)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.DisplayWidth)-TForm(@Window).Width) div 2;
 TImage(PMenuImageView(@Window)^.Image).Canvas.Draw(0,0,TBitmap(Window.HighScoreBackgroundBitmap));
 PMenuControlDispatchView(@PScoreControlView(@Window)^.CloseButton)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.BackButton)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.ClearButton)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category1Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category2Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category3Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category4Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category5Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category6Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 PMenuControlDispatchView(@PScoreControlView(@Window)^.Category0Toggle)^.Enable(PMenuImageView(@Window)^.Image);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,1,16,0,624,0,1,PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)
   ^)^[0]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,9,0,220,640,0,1,
   PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[3]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,0,32,128,0,1,
   PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[11]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,128,32,128,0,1,
   PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[12]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,256,32,128,0,1,
   PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[13]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,384,32,128,0,1,
   PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[14]);
 GFX.DrawBitmapText(PMenuImageView(@Window)^.Image,11,512,32,128,0,1,
   PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[15]);
 RedrawHighScoreRows(@PMenuImageView(@Window)^);
 TImage(PMenuImageView(@Window)^.Image).Refresh;
 TForm(MAP.HighscoreFormPtr).Show;
 TForm(@Window).Enabled:=True;
 Window.ReturnToOptions:=0;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d2493 }
{ ADDRESS: MAIN 0x0008284c }
procedure LoadHighScoreCaptions(UnusedWindow: Pointer);
var
  CaptionFile: Text;
  Line: string;
  IoStatus: Integer;
begin
{$IFDEF ENGLISH}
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
  Assign(CaptionFile, PShortString(@MAP.UpgradeDirectoryPath)^ + 'highsco2.txt');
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
  {$I+}
{$ELSE}
  {$I-}
  Assign(CaptionFile, PShortString(@MAP.TextFilesDirectory)^ + 'highscor.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[0] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[1] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[2] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[3] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[4] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[5] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[6] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[7] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[8] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[9] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[10] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[11] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[12] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[13] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[14] := Line;
  ReadLn(CaptionFile, Line);
  PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[15] := Line;
  IoStatus := IOResult;
  Close(CaptionFile);
  {$I+}
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d29ac }
{ ADDRESS: MAIN 0x00082bf0 }
procedure InitializeHighScoreWindow(var Window:TScoreBitmapView);
var ReservedFrameWords:array[0..2]of Word;
begin
{$IFDEF ENGLISH}
 SortHighScoreTables(@Window);
 Window.HighScoreBackgroundBitmap:=TBitmap.Create;
 Window.PrimaryBitmap:=TBitmap.Create;
 Window.PressedActionButtonBitmap:=TBitmap.Create;
 Window.CategoryToggleBitmap:=TBitmap.Create;
 Window.SelectedCategoryToggleBitmap:=TBitmap.Create;
 TBitmap(Window.HighScoreBackgroundBitmap).LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^+'highsco2.bmp');
 TBitmap(Window.PrimaryBitmap).LoadFromFile(MAP.BitmapDirectory+'highbu.bmp');
 TBitmap(Window.PressedActionButtonBitmap).LoadFromFile(MAP.BitmapDirectory+'highbupr.bmp');
 TBitmap(Window.CategoryToggleBitmap).LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^+'strakn2.bmp');
 TBitmap(Window.SelectedCategoryToggleBitmap).LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^+'strakn2p.bmp');
 TBitmap(Window.HighScoreBackgroundBitmap).LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^+'highsco2.bmp');
 TBitmap(Window.PrimaryBitmap).LoadFromFile(MAP.BitmapDirectory+'highbu.bmp');
 TBitmap(Window.PressedActionButtonBitmap).LoadFromFile(MAP.BitmapDirectory+'highbupr.bmp');
 TBitmap(Window.CategoryToggleBitmap).LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^+'strakn2.bmp');
 TBitmap(Window.SelectedCategoryToggleBitmap).LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^+'strakn2p.bmp');
 PNativeHighScoreCloseButton(@PScoreControlView(@Window)^.CloseButton)^.Initialize(
  @Window.PrimaryBitmap,@Window.PressedActionButtonBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[1],9,528,265,100,
    20);
 PNativeHighScoreBackButton(@PScoreControlView(@Window)^.BackButton)^.Initialize(
  @MAP.ShutdownObjects[0],@MAP.ShutdownObjects[1],'',9,0,0,16,16);
 PNativeHighScoreClearButton(@PScoreControlView(@Window)^.ClearButton)^.Initialize(
  @Window.PrimaryBitmap,@Window.PressedActionButtonBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[2],9,421,265,
  100,20);
 PNativeHighScoreCategory1Toggle(@PScoreControlView(@Window)^.Category1Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[4],0,9,10,
  3,230,126,13);
 PNativeHighScoreCategory2Toggle(@PScoreControlView(@Window)^.Category2Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[5],0,9,10,
  3,247,126,13);
 PNativeHighScoreCategory3Toggle(@PScoreControlView(@Window)^.Category3Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[6],0,9,10,
  3,264,126,13);
 PNativeHighScoreCategory4Toggle(@PScoreControlView(@Window)^.Category4Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[7],0,9,10,
  3,281,126,13);
 PNativeHighScoreCategory5Toggle(@PScoreControlView(@Window)^.Category5Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[8],0,9,10,
  129,230,126,13);
 PNativeHighScoreCategory6Toggle(@PScoreControlView(@Window)^.Category6Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[9],0,9,10,
  129,247,126,13);
 PNativeHighScoreCategory8Toggle(@PScoreControlView(@Window)^.Category8Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[0],0,9,10,
  129,264,126,13);
 PNativeHighScoreCategory9Toggle(@PScoreControlView(@Window)^.Category9Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[1],0,9,10,
  129,281,126,13);
 PNativeHighScoreCategory10Toggle(@PScoreControlView(@Window)^.Category10Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[2],0,9,10,
  265,230,126,13);
 PNativeHighScoreCategory11Toggle(@PScoreControlView(@Window)^.Category11Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[3],0,9,10,
  265,247,126,13);
 PNativeHighScoreCategory12Toggle(@PScoreControlView(@Window)^.Category12Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[4],0,9,10,
  265,264,126,13);
 PNativeHighScoreCategory13Toggle(@PScoreControlView(@Window)^.Category13Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[5],0,9,10,
  265,281,126,13);
 PNativeHighScoreCategory0Toggle(@PScoreControlView(@Window)^.Category0Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PScoreCaptionRows(MAP.HighScoreCaptionsPtr)^[10],0,
    9,10,
  421,230,126,13);
 TForm(@Window).Height:=300;TForm(@Window).Width:=640;
 TImage(PMenuImageView(@Window)^.Image).Height:=300;
 TImage(PMenuImageView(@Window)^.Image).Width:=640;
 TImage(PMenuImageView(@Window)^.Image).Top:=0;
 TImage(PMenuImageView(@Window)^.Image).Left:=0;
 TForm(@Window).Top:=(Integer(MAP.DisplayHeight)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.DisplayWidth)-TForm(@Window).Width) div 2;
 case DATEN.ScenarioIndex of
  0:begin
   PScoreControlView(@Window)^.Category0Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category0Toggle)^.Activate;
  end;
  1:begin
   PScoreControlView(@Window)^.Category1Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category1Toggle)^.Activate;
  end;
  2:begin
   PScoreControlView(@Window)^.Category2Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category2Toggle)^.Activate;
  end;
  3:begin
   PScoreControlView(@Window)^.Category3Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category3Toggle)^.Activate;
  end;
  4:begin
   PScoreControlView(@Window)^.Category4Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category4Toggle)^.Activate;
  end;
  5:begin
   PScoreControlView(@Window)^.Category5Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category5Toggle)^.Activate;
  end;
  6:begin
   PScoreControlView(@Window)^.Category6Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category6Toggle)^.Activate;
  end;
  8:begin
   PScoreControlView(@Window)^.Category8Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category8Toggle)^.Activate;
  end;
  9:begin
   PScoreControlView(@Window)^.Category9Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category9Toggle)^.Activate;
  end;
  10:begin
   PScoreControlView(@Window)^.Category10Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category10Toggle)^.Activate;
  end;
  11:begin
   PScoreControlView(@Window)^.Category11Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category11Toggle)^.Activate;
  end;
  12:begin
   PScoreControlView(@Window)^.Category12Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category12Toggle)^.Activate;
  end;
  13:begin
   PScoreControlView(@Window)^.Category13Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category13Toggle)^.Activate;
  end;
 end;
{$ELSE}
 SortHighScoreTables(@Window);
 Window.HighScoreBackgroundBitmap:=TBitmap.Create;
 Window.PrimaryBitmap:=TBitmap.Create;
 Window.PressedActionButtonBitmap:=TBitmap.Create;
 Window.CategoryToggleBitmap:=TBitmap.Create;
 Window.SelectedCategoryToggleBitmap:=TBitmap.Create;
 TBitmap(Window.HighScoreBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory+'highscor.bmp');
 TBitmap(Window.PrimaryBitmap).LoadFromFile(MAP.BitmapDirectory+'highbu.bmp');
 TBitmap(Window.PressedActionButtonBitmap).LoadFromFile(MAP.BitmapDirectory+'highbupr.bmp');
 TBitmap(Window.CategoryToggleBitmap).LoadFromFile(MAP.BitmapDirectory+'strakn.bmp');
 TBitmap(Window.SelectedCategoryToggleBitmap).LoadFromFile(MAP.BitmapDirectory+'straknpr.bmp');
 PNativeHighScoreCloseButton(@PScoreControlView(@Window)^.CloseButton)^.Initialize(
  @Window.PrimaryBitmap,@Window.PressedActionButtonBitmap,PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[1],
    9,528,265,100,20);
 PNativeHighScoreBackButton(@PScoreControlView(@Window)^.BackButton)^.Initialize(
  @MAP.ShutdownObjects[0],@MAP.ShutdownObjects[1],'',9,0,0,16,16);
 PNativeHighScoreClearButton(@PScoreControlView(@Window)^.ClearButton)^.Initialize(
  @Window.PrimaryBitmap,@Window.PressedActionButtonBitmap,PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[2],
    9,421,265,
  100,20);
 PNativeHighScoreCategory1Toggle(@PScoreControlView(@Window)^.Category1Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[4],
    0,9,10,8,
  237,160,16);
 PNativeHighScoreCategory2Toggle(@PScoreControlView(@Window)^.Category2Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[5],
    0,9,10,8,
  257,160,16);
 PNativeHighScoreCategory3Toggle(@PScoreControlView(@Window)^.Category3Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[6],
    0,9,10,8,
  277,160,16);
 PNativeHighScoreCategory4Toggle(@PScoreControlView(@Window)^.Category4Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[7],
    0,9,10,
  192,237,160,16);
 PNativeHighScoreCategory5Toggle(@PScoreControlView(@Window)^.Category5Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[8],
    0,9,10,
  192,257,160,16);
 PNativeHighScoreCategory6Toggle(@PScoreControlView(@Window)^.Category6Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[9],
    0,9,10,
  192,277,160,16);
 PNativeHighScoreCategory0Toggle(@PScoreControlView(@Window)^.Category0Toggle)^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PScoreCaptionRows(PPointerSlot(@MAP.HighScoreCaptionsPtr)^)^[10]
    ,0,9,10,
  392,237,160,16);
 TForm(@Window).Height:=300;TForm(@Window).Width:=640;
 TImage(PMenuImageView(@Window)^.Image).Height:=300;
 TImage(PMenuImageView(@Window)^.Image).Width:=640;
 TImage(PMenuImageView(@Window)^.Image).Top:=0;
 TImage(PMenuImageView(@Window)^.Image).Left:=0;
 TForm(@Window).Top:=(Integer(MAP.DisplayHeight)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.DisplayWidth)-TForm(@Window).Width) div 2;
 case DATEN.ScenarioIndex of
  0:begin
   PScoreControlView(@Window)^.Category0Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category0Toggle)^.Activate;
  end;
  1:begin
   PScoreControlView(@Window)^.Category1Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category1Toggle)^.Activate;
  end;
  2:begin
   PScoreControlView(@Window)^.Category2Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category2Toggle)^.Activate;
  end;
  3:begin
   PScoreControlView(@Window)^.Category3Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category3Toggle)^.Activate;
  end;
  4:begin
   PScoreControlView(@Window)^.Category4Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category4Toggle)^.Activate;
  end;
  5:begin
   PScoreControlView(@Window)^.Category5Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category5Toggle)^.Activate;
  end;
  6:begin
   PScoreControlView(@Window)^.Category6Toggle.Selected:=1;
   PMenuControlDispatchView(@PScoreControlView(@Window)^.Category6Toggle)^.Activate;
  end;
 end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d319b }
{ ADDRESS: MAIN 0x0008310a }
procedure ReleaseHighScoreWindowBitmaps(Window: PScoreBitmapView);
begin
  TObject(Window^.HighScoreBackgroundBitmap).Free;
  TObject(Window^.PrimaryBitmap).Free;
  TObject(Window^.PressedActionButtonBitmap).Free;
  TObject(Window^.CategoryToggleBitmap).Free;
  TObject(Window^.SelectedCategoryToggleBitmap).Free;
end;

{ ADDRESS: ENGLISH 0x000d31ed }
{ ADDRESS: MAIN 0x0008315c }
procedure ReleaseHighScoreResources(UnusedWindow: Pointer);
begin
{$IFDEF ENGLISH}
  FreeMem(MAP.HighScoreCaptionsPtr, SizeOf(TScoreCaptionRows));
  FreeMem(MAP.HighScoreTablePtr, SizeOf(THighScoreTable));
  FreeMem(MAP.LegacyHighScoreTablePtr, SizeOf(TLegacyHighScoreTable));
  FreeMem(MAP.AdditionalHighScoreCaptionsPtr, SizeOf(TAdditionalHighScoreCaptions));
{$ELSE}
  FreeMem(PPointerSlot(@MAP.HighScoreCaptionsPtr)^, SizeOf(TScoreCaptionRows));
  FreeMem(PPointerSlot(@MAP.HighScoreTablePtr)^, SizeOf(THighScoreTable));
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d3234 }
{ ADDRESS: MAIN 0x00083183 }
procedure InitializeHighScoreResources(Window: Pointer);
begin
{$IFDEF ENGLISH}
  GetMem(MAP.HighScoreCaptionsPtr, SizeOf(TScoreCaptionRows));
  GetMem(MAP.HighScoreTablePtr, SizeOf(THighScoreTable));
  GetMem(MAP.LegacyHighScoreTablePtr, SizeOf(TLegacyHighScoreTable));
  GetMem(MAP.AdditionalHighScoreCaptionsPtr, SizeOf(TAdditionalHighScoreCaptions));
  LoadHighScoreCaptions(@PByteValue(Window)^);
  ReadHighScoreFiles(@PByteValue(Window)^);
{$ELSE}
  GetMem(PPointerSlot(@MAP.HighScoreCaptionsPtr)^, SizeOf(TScoreCaptionRows));
  GetMem(PPointerSlot(@MAP.HighScoreTablePtr)^, SizeOf(THighScoreTable));
  LoadHighScoreCaptions(@PByteValue(Window)^);
  ReadHighScoreFiles(@PByteValue(Window)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d328b }
{ ADDRESS: MAIN 0x000831bc }
procedure Thighscoreform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PCustomBitmapButton = ^TBitmapButton;
begin
{$IFDEF ENGLISH}
  if (ssLeft in Shift) and
    (PCustomBitmapButton(@PScoreControlView(Self)^.CloseButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.BackButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.ClearButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category1Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category2Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category3Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category4Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category5Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category6Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category8Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category9Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category10Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category11Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category12Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category13Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category0Toggle)) then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ELSE}
  if (ssLeft in Shift) and
    (PCustomBitmapButton(@PScoreControlView(Self)^.CloseButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.BackButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.ClearButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category1Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category2Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category3Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category4Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category5Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category6Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category0Toggle)) then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d34f4 }
{ ADDRESS: MAIN 0x00083347 }
procedure Thighscoreform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PCustomBitmapButton = ^TBitmapButton;
begin
  if PCustomBitmapButton(@PScoreControlView(Self)^.CloseButton)^.HandleMouseUp(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.BackButton)^.HandleMouseUp(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.ClearButton)^.HandleMouseUp(X, Y, PMenuImageView(Self)^.Image) then
    TImage(PMenuImageView(Self)^.Image).Refresh;
end;
end.
