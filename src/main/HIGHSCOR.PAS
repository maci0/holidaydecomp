unit highscor;
{ Reconstructed scaffold, holiday.exe code segment 8 (16070 bytes).
  This is form unit for Thighscoreform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form Thighscoreform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils,
  DATEN, SEG24;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  SEG24;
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

procedure SortHighScoreTables(P: Pointer);
procedure HideHighScoreWindow(var Window: TBlk8);
procedure RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt; Window: Pointer);
procedure RedrawHighScoreRows(Window: Pointer);
procedure ReadHighScoreFiles(P: Pointer);
procedure WriteHighScoreFiles(P: Pointer);
procedure ShowHighScoreWindow(var P:TBlk8);
procedure LoadHighScoreCaptions(P: Pointer);
procedure InitializeHighScoreWindow(var Window:TBlk8);
procedure ReleaseHighScoreWindowBitmaps(P: PBlk8);
procedure ReleaseHighScoreResources(P: Pointer);
procedure InitializeHighScoreResources(P: Pointer);


type
  Thighscoreform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
{$IFDEF ENGLISH}
    UnrecoveredState: array[0..4520] of Byte;
{$ELSE}
    UnrecoveredState: array[0..2828] of Byte;
{$ENDIF}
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
var TempScore:LongInt; TempText:string; Pass,I:Integer; C:ShortInt;
begin
{$IFDEF ENGLISH}
  for C := 0 to 13 do
    for Pass := 0 to 9 do
      for I := 0 to 8 do
        if PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].RatingScore <
          PHighScoreTable(MAP.HighScoreTablePtr)^[I+1,C].RatingScore then begin
          TempScore := PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].RatingScore;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].RatingScore := PHighScoreTable(MAP.HighScoreTablePtr)
            ^[I+1,C].RatingScore;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I+1,C].RatingScore := TempScore;
          TempText := PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].EntryLabelText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].EntryLabelText :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[I+1,C].EntryLabelText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I+1,C].EntryLabelText := TempText;
          TempText := PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].NetWorthText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].NetWorthText := PHighScoreTable(MAP.HighScoreTablePtr)
            ^[I+1,C].NetWorthText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I+1,C].NetWorthText := TempText;
          TempText := PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].RecordedDateText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I,C].RecordedDateText :=
            PHighScoreTable(MAP.HighScoreTablePtr)^[I+1,C].RecordedDateText;
          PHighScoreTable(MAP.HighScoreTablePtr)^[I+1,C].RecordedDateText := TempText;
        end;
  WriteHighScoreFiles(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  for C := 0 to 6 do
    for Pass := 0 to 9 do
      for I := 0 to 8 do
        if PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].RatingScore <
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].RatingScore then begin
          TempScore := PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].RatingScore;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].RatingScore :=
            PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].RatingScore;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].RatingScore := TempScore;
          TempText := PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].EntryLabelText;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].EntryLabelText :=
            PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].EntryLabelText;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].EntryLabelText := TempText;
          TempText := PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].NetWorthText;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].NetWorthText :=
            PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].NetWorthText;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].NetWorthText := TempText;
          TempText := PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].RecordedDateText;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I,C].RecordedDateText :=
            PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].RecordedDateText;
          PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I+1,C].RecordedDateText := TempText;
        end;
  WriteHighScoreFiles(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0412 }
{ ADDRESS: MAIN 0x00081b5c }
procedure HideHighScoreWindow(var Window: TBlk8);
begin
  TControl(PPointer8(@MAP.EndingMusicStateView[4])^).Enabled := True;
  if Window.ReturnToOptions <> 0 then begin
    Window.ReturnToOptions := 0;
    TControl(PPointer8(@MAP.Pad6ED4[8])^).Enabled := True;
  end;
  TControl(HighscoreFormPtr).Enabled := False;
  TForm(@Window).Hide;
end;

{ ADDRESS: ENGLISH 0x000d045b }
{ ADDRESS: MAIN 0x00081ba5 }
procedure THighScoreBackButton.Activate;
begin
  HideHighScoreWindow(PBlk8(HighscoreFormPtr)^);
  ReleaseHighScoreWindowBitmaps(PBlk8(@PByte8(HighscoreFormPtr)^));
end;

{ ADDRESS: ENGLISH 0x000d0478 }
{ ADDRESS: MAIN 0x00081bc2 }
procedure THighScoreCloseButton.Activate;
begin
  HideHighScoreWindow(PBlk8(HighscoreFormPtr)^);
  ReleaseHighScoreWindowBitmaps(PBlk8(@PByte8(HighscoreFormPtr)^));
end;

{ ADDRESS: ENGLISH 0x000d0495 }
{ ADDRESS: MAIN 0x00081bdf }
procedure RecordCurrentHighScore(EntryLabel, RecordedDate, NetWorthText: string; Score: LongInt; Window: Pointer);
begin
  SelectedHighScoreCategory := DATEN.Pair006E[0];
  PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].RatingScore := Score;
  PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].EntryLabelText := EntryLabel;
  PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].RecordedDateText :=
    RecordedDate;
  PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[9, ShortInt(SelectedHighScoreCategory)].NetWorthText := NetWorthText;
  SortHighScoreTables(@PByte8(Window)^);
end;

{ ADDRESS: ENGLISH 0x000d055d }
{ ADDRESS: MAIN 0x00081ca7 }
procedure THighScoreClearButton.Activate;
var I: Integer;
begin
  for I := 0 to 9 do begin
    PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I, ShortInt(SelectedHighScoreCategory)].RatingScore := 0;
    PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I, ShortInt(SelectedHighScoreCategory)].EntryLabelText := '';
    PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I, ShortInt(SelectedHighScoreCategory)].RecordedDateText := '';
    PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[I, ShortInt(SelectedHighScoreCategory)].NetWorthText := '';
  end;
  WriteHighScoreFiles(@PByte8(HighscoreFormPtr)^);
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d05ff }
{ ADDRESS: MAIN 0x00081d49 }
procedure RedrawHighScoreRows(Window:Pointer);
var ReservedDC:Word; RowIndex:Integer;
begin
 WinProcs.BitBlt(TImage(POuter8(Window)^.F17C).Canvas.Handle,0,$30,$280,$A0,
  TBitmap(PBlk8(Window)^.HighScoreBackgroundBitmap).Canvas.Handle,0,$30,$00CC0020);
 for RowIndex:=0 to 9 do begin
  if RowIndex<>9 then GFX.DrawBitmapText(POuter8(Window)^.F17C,9,0,RowIndex*16+$30,$80,0,1,IntToStr(RowIndex+1))
  else GFX.DrawBitmapText(POuter8(Window)^.F17C,9,0,RowIndex*16+$30,$80,0,1,'...');
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$80,RowIndex*16+$30,$80,0,1,
   PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[RowIndex,ShortInt(MAP.SelectedHighScoreCategory)].EntryLabelText);
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$100,RowIndex*16+$30,$80,0,1,
   PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[RowIndex,ShortInt(MAP.SelectedHighScoreCategory)].RecordedDateText);
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$180,RowIndex*16+$30,$80,0,1,
   IntToStr(PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[RowIndex,
     ShortInt(MAP.SelectedHighScoreCategory)].RatingScore));
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$200,RowIndex*16+$30,$80,0,1,
   PHighScoreTable(PPointer8(@MAP.HighScoreTablePtr)^)^[RowIndex,ShortInt(MAP.SelectedHighScoreCategory)].NetWorthText);
 end;
end;

{ ADDRESS: ENGLISH 0x000d07ee }
{ ADDRESS: MAIN 0x00081f38 }
procedure THighScoreCategory1Toggle.Activate;
begin
{$IFDEF ENGLISH}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 1;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 1;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0961 }
{ ADDRESS: MAIN 0x00081ffd }
procedure THighScoreCategory2Toggle.Activate;
begin
{$IFDEF ENGLISH}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 2;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 2;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0ad4 }
{ ADDRESS: MAIN 0x000820c2 }
procedure THighScoreCategory3Toggle.Activate;
begin
{$IFDEF ENGLISH}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 3;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 3;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0c47 }
{ ADDRESS: MAIN 0x00082187 }
procedure THighScoreCategory4Toggle.Activate;
begin
{$IFDEF ENGLISH}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 4;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 4;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0dba }
{ ADDRESS: MAIN 0x0008224c }
procedure THighScoreCategory5Toggle.Activate;
begin
{$IFDEF ENGLISH}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 5;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 5;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d0f2d }
{ ADDRESS: MAIN 0x00082311 }
procedure THighScoreCategory6Toggle.Activate;
begin
{$IFDEF ENGLISH}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 6;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 6;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000d10a0 }
procedure THighScoreCategory8Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 8;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d1213 }
procedure THighScoreCategory9Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 9;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d1386 }
procedure THighScoreCategory10Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 10;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d14f9 }
procedure THighScoreCategory11Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 11;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d166c }
procedure THighScoreCategory12Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 12;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: ENGLISH 0x000d17df }
procedure THighScoreCategory13Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 13;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000d1952 }
{ ADDRESS: MAIN 0x000823d6 }
procedure THighScoreCategory0Toggle.Activate;
begin
{$IFDEF ENGLISH}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[7])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[8])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[9])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[10])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[11])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[12])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 0;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ELSE}
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SelectedHighScoreCategory := 0;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d1adf }
{ ADDRESS: MAIN 0x000824a8 }
procedure ReadHighScoreFiles;
{$IFDEF ENGLISH}
var F: file; IoStatus: Integer; I: Integer;
{$ELSE}
var F: file; IoStatus: Integer;
{$ENDIF}
begin
{$IFDEF ENGLISH}
  {$I-}
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Reset(F, 1);
  BlockRead(F, PByte8(MAP.LegacyHighScoreTablePtr)^, $1252);
  IoStatus := IOResult;
  Close(F);
  for I := 0 to 9 do begin
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,0] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,0];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,1] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,1];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,2] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,2];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,3] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,3];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,4] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,4];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,5] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,5];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,6] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,6];
  end;
  Assign(F, PString8(@MAP.UpgradeDirectoryPath)^ + 'highsco2.wav');
  Reset(F, 1);
  BlockRead(F, PByte8(MAP.LegacyHighScoreTablePtr)^, $1252);
  IoStatus := IOResult;
  Close(F);
  for I := 0 to 9 do begin
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,8] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,1];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,9] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,2];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,10] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,3];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,11] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,4];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,12] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,5];
    PHighScoreTable(MAP.HighScoreTablePtr)^[I,13] := PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,6];
  end;
  {$I+}
{$ELSE}
  {$I-}
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Reset(F, 1);
  BlockRead(F, PByte8(PPointer8(@MAP.HighScoreTablePtr)^)^, $1252);
  IoStatus := IOResult;
  Close(F);
  {$I+}
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d1e08 }
{ ADDRESS: MAIN 0x00082517 }
procedure WriteHighScoreFiles;
{$IFDEF ENGLISH}
var F: file; IoStatus: Integer; I: Integer;
{$ELSE}
var F: file; IoStatus: Integer;
{$ENDIF}
begin
{$IFDEF ENGLISH}
  {$I-}
  for I := 0 to 9 do begin
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,0] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,0];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,1] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,1];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,2] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,2];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,3] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,3];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,4] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,4];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,5] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,5];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,6] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,6];
  end;
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Rewrite(F, 1);
  BlockWrite(F, PByte8(MAP.LegacyHighScoreTablePtr)^, $1252);
  IoStatus := IOResult;
  Close(F);
  for I := 0 to 9 do begin
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,1] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,8];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,2] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,9];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,3] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,10];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,4] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,11];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,5] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,12];
    PLegacyHighScoreTable(MAP.LegacyHighScoreTablePtr)^[I,6] := PHighScoreTable(MAP.HighScoreTablePtr)^[I,13];
  end;
  Assign(F, PString8(@MAP.UpgradeDirectoryPath)^ + 'highsco2.wav');
  Rewrite(F, 1);
  BlockWrite(F, PByte8(MAP.LegacyHighScoreTablePtr)^, $1252);
  IoStatus := IOResult;
  Close(F);
  {$I+}
{$ELSE}
  {$I-}
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Rewrite(F, 1);
  BlockWrite(F, PByte8(PPointer8(@MAP.HighScoreTablePtr)^)^, $1252);
  IoStatus := IOResult;
  Close(F);
  {$I+}
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d2117 }
{ ADDRESS: MAIN 0x00082579 }
procedure ShowHighScoreWindow(var P:TBlk8);
begin
{$IFDEF ENGLISH}
 InitializeHighScoreWindow(P);
 TForm(@P).Top:=(Integer(MAP.DisplayHeight)-TForm(@P).Height) div 2;
 TForm(@P).Left:=(Integer(MAP.DisplayWidth)-TForm(@P).Width) div 2;
 TImage(POuter8(@P)^.F17C).Canvas.Draw(0,0,TBitmap(P.HighScoreBackgroundBitmap));
 PScrollVmt8(@PScoreBytes8(@P)^[$190])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$2A6])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$3BC])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$4D2])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$5EC])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$706])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$820])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$93A])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$A54])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$B6E])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$C88])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$DA2])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$EBC])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$FD6])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$10F0])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$120A])^.Enable(POuter8(@P)^.F17C);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,1,16,0,624,0,1,PFileRows8(MAP.HighScoreCaptionsPtr)^[0]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,9,0,214,640,0,1,PFileRows8(MAP.HighScoreCaptionsPtr)^[3]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,0,32,128,0,1,PFileRows8(MAP.HighScoreCaptionsPtr)^[11]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,128,32,128,0,1,PFileRows8(MAP.HighScoreCaptionsPtr)^[12]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,256,32,128,0,1,PFileRows8(MAP.HighScoreCaptionsPtr)^[13]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,384,32,128,0,1,PFileRows8(MAP.HighScoreCaptionsPtr)^[14]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,512,32,128,0,1,PFileRows8(MAP.HighScoreCaptionsPtr)^[15]);
 RedrawHighScoreRows(@POuter8(@P)^);
 TImage(POuter8(@P)^.F17C).Refresh;
 TForm(MAP.HighscoreFormPtr).Show;
 TForm(@P).Enabled:=True;
 P.ReturnToOptions:=0;
{$ELSE}
 InitializeHighScoreWindow(P);
 TForm(@P).Top:=(Integer(MAP.DisplayHeight)-TForm(@P).Height) div 2;
 TForm(@P).Left:=(Integer(MAP.DisplayWidth)-TForm(@P).Width) div 2;
 TImage(POuter8(@P)^.F17C).Canvas.Draw(0,0,TBitmap(P.HighScoreBackgroundBitmap));
 PScrollVmt8(@PScoreBytes8(@P)^[$190])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$2A6])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$3BC])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$4D2])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$5EC])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$706])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$820])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$93A])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$A54])^.Enable(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$B6E])^.Enable(POuter8(@P)^.F17C);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,1,16,0,624,0,1,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[0]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,9,0,220,640,0,1,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[3]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,0,32,128,0,1,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[11]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,128,32,128,0,1,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[12]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,256,32,128,0,1,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[13]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,384,32,128,0,1,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[14]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,512,32,128,0,1,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[15]);
 RedrawHighScoreRows(@POuter8(@P)^);
 TImage(POuter8(@P)^.F17C).Refresh;
 TForm(MAP.HighscoreFormPtr).Show;
 TForm(@P).Enabled:=True;
 P.ReturnToOptions:=0;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d2493 }
{ ADDRESS: MAIN 0x0008284c }
procedure LoadHighScoreCaptions(P: Pointer);
var
  F: Text;
  S: string;
  IoStatus: Integer;
begin
{$IFDEF ENGLISH}
  {$I-}
  Assign(F, PString8(@MAP.AuktionTxt)^ + 'highscor.txt');
  Reset(F);
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[0] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[1] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[2] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[3] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[4] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[5] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[6] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[7] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[8] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[9] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[10] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[11] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[12] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[13] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[14] := S;
  ReadLn(F, S);
  PFileRows8(MAP.HighScoreCaptionsPtr)^[15] := S;
  IoStatus := IOResult;
  Close(F);
  Assign(F, PString8(@MAP.UpgradeDirectoryPath)^ + 'highsco2.txt');
  Reset(F);
  ReadLn(F, S);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[0] := S;
  ReadLn(F, S);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[1] := S;
  ReadLn(F, S);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[2] := S;
  ReadLn(F, S);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[3] := S;
  ReadLn(F, S);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[4] := S;
  ReadLn(F, S);
  PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[5] := S;
  IoStatus := IOResult;
  Close(F);
  {$I+}
{$ELSE}
  {$I-}
  Assign(F, PString8(@MAP.AuktionTxt)^ + 'highscor.txt');
  Reset(F);
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[0] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[1] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[2] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[3] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[4] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[5] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[6] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[7] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[8] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[9] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[10] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[11] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[12] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[13] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[14] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[15] := S;
  IoStatus := IOResult;
  Close(F);
  {$I+}
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d29ac }
{ ADDRESS: MAIN 0x00082bf0 }
procedure InitializeHighScoreWindow(var Window:TBlk8);
var ReservedFrameWords:array[0..2]of Word;
begin
{$IFDEF ENGLISH}
 SortHighScoreTables(@Window);
 Window.HighScoreBackgroundBitmap:=TBitmap.Create;
 Window.F180:=TBitmap.Create;
 Window.PressedActionButtonBitmap:=TBitmap.Create;
 Window.CategoryToggleBitmap:=TBitmap.Create;
 Window.SelectedCategoryToggleBitmap:=TBitmap.Create;
 TBitmap(Window.HighScoreBackgroundBitmap).LoadFromFile(PString8(@MAP.UpgradeDirectoryPath)^+'highsco2.bmp');
 TBitmap(Window.F180).LoadFromFile(MAP.BitmapDirectory+'highbu.bmp');
 TBitmap(Window.PressedActionButtonBitmap).LoadFromFile(MAP.BitmapDirectory+'highbupr.bmp');
 TBitmap(Window.CategoryToggleBitmap).LoadFromFile(PString8(@MAP.UpgradeDirectoryPath)^+'strakn2.bmp');
 TBitmap(Window.SelectedCategoryToggleBitmap).LoadFromFile(PString8(@MAP.UpgradeDirectoryPath)^+'strakn2p.bmp');
 TBitmap(Window.HighScoreBackgroundBitmap).LoadFromFile(PString8(@MAP.UpgradeDirectoryPath)^+'highsco2.bmp');
 TBitmap(Window.F180).LoadFromFile(MAP.BitmapDirectory+'highbu.bmp');
 TBitmap(Window.PressedActionButtonBitmap).LoadFromFile(MAP.BitmapDirectory+'highbupr.bmp');
 TBitmap(Window.CategoryToggleBitmap).LoadFromFile(PString8(@MAP.UpgradeDirectoryPath)^+'strakn2.bmp');
 TBitmap(Window.SelectedCategoryToggleBitmap).LoadFromFile(PString8(@MAP.UpgradeDirectoryPath)^+'strakn2p.bmp');
 PNativeHighScoreCloseButton(@PScoreBytes8(@Window)^[$190])^.Initialize(
  @Window.F180,@Window.PressedActionButtonBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[1],9,528,265,100,20);
 PNativeHighScoreBackButton(@PScoreBytes8(@Window)^[$2A6])^.Initialize(
  @MAP.ShutdownObjects[0],@MAP.ShutdownObjects[1],'',9,0,0,16,16);
 PNativeHighScoreClearButton(@PScoreBytes8(@Window)^[$3BC])^.Initialize(
  @Window.F180,@Window.PressedActionButtonBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[2],9,421,265,
  100,20);
 PNativeHighScoreCategory1Toggle(@PScoreBytes8(@Window)^[$4D2])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[4],0,9,10,
  3,230,126,13);
 PNativeHighScoreCategory2Toggle(@PScoreBytes8(@Window)^[$5EC])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[5],0,9,10,
  3,247,126,13);
 PNativeHighScoreCategory3Toggle(@PScoreBytes8(@Window)^[$706])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[6],0,9,10,
  3,264,126,13);
 PNativeHighScoreCategory4Toggle(@PScoreBytes8(@Window)^[$820])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[7],0,9,10,
  3,281,126,13);
 PNativeHighScoreCategory5Toggle(@PScoreBytes8(@Window)^[$93A])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[8],0,9,10,
  129,230,126,13);
 PNativeHighScoreCategory6Toggle(@PScoreBytes8(@Window)^[$A54])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[9],0,9,10,
  129,247,126,13);
 PNativeHighScoreCategory8Toggle(@PScoreBytes8(@Window)^[$C88])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[0],0,9,10,
  129,264,126,13);
 PNativeHighScoreCategory9Toggle(@PScoreBytes8(@Window)^[$DA2])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[1],0,9,10,
  129,281,126,13);
 PNativeHighScoreCategory10Toggle(@PScoreBytes8(@Window)^[$EBC])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[2],0,9,10,
  265,230,126,13);
 PNativeHighScoreCategory11Toggle(@PScoreBytes8(@Window)^[$FD6])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[3],0,9,10,
  265,247,126,13);
 PNativeHighScoreCategory12Toggle(@PScoreBytes8(@Window)^[$10F0])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[4],0,9,10,
  265,264,126,13);
 PNativeHighScoreCategory13Toggle(@PScoreBytes8(@Window)^[$120A])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,
    PAdditionalHighScoreCaptions(MAP.AdditionalHighScoreCaptionsPtr)^[5],0,9,10,
  265,281,126,13);
 PNativeHighScoreCategory0Toggle(@PScoreBytes8(@Window)^[$B6E])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(MAP.HighScoreCaptionsPtr)^[10],0,9,10,
  421,230,126,13);
 TForm(@Window).Height:=300;TForm(@Window).Width:=640;
 TImage(POuter8(@Window)^.F17C).Height:=300;
 TImage(POuter8(@Window)^.F17C).Width:=640;
 TImage(POuter8(@Window)^.F17C).Top:=0;
 TImage(POuter8(@Window)^.F17C).Left:=0;
 TForm(@Window).Top:=(Integer(MAP.DisplayHeight)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.DisplayWidth)-TForm(@Window).Width) div 2;
 case DATEN.G006E of
  0:begin
   PScoreBytes8(@Window)^[$C7D]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$B6E])^.Activate;
  end;
  1:begin
   PScoreBytes8(@Window)^[$5E1]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$4D2])^.Activate;
  end;
  2:begin
   PScoreBytes8(@Window)^[$6FB]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$5EC])^.Activate;
  end;
  3:begin
   PScoreBytes8(@Window)^[$815]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$706])^.Activate;
  end;
  4:begin
   PScoreBytes8(@Window)^[$92F]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$820])^.Activate;
  end;
  5:begin
   PScoreBytes8(@Window)^[$A49]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$93A])^.Activate;
  end;
  6:begin
   PScoreBytes8(@Window)^[$B63]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$A54])^.Activate;
  end;
  8:begin
   PScoreBytes8(@Window)^[$D97]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$C88])^.Activate;
  end;
  9:begin
   PScoreBytes8(@Window)^[$EB1]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$DA2])^.Activate;
  end;
  10:begin
   PScoreBytes8(@Window)^[$FCB]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$EBC])^.Activate;
  end;
  11:begin
   PScoreBytes8(@Window)^[$10E5]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$FD6])^.Activate;
  end;
  12:begin
   PScoreBytes8(@Window)^[$11FF]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$10F0])^.Activate;
  end;
  13:begin
   PScoreBytes8(@Window)^[$1319]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$120A])^.Activate;
  end;
 end;
{$ELSE}
 SortHighScoreTables(@Window);
 Window.HighScoreBackgroundBitmap:=TBitmap.Create;
 Window.F180:=TBitmap.Create;
 Window.PressedActionButtonBitmap:=TBitmap.Create;
 Window.CategoryToggleBitmap:=TBitmap.Create;
 Window.SelectedCategoryToggleBitmap:=TBitmap.Create;
 TBitmap(Window.HighScoreBackgroundBitmap).LoadFromFile(MAP.BitmapDirectory+'highscor.bmp');
 TBitmap(Window.F180).LoadFromFile(MAP.BitmapDirectory+'highbu.bmp');
 TBitmap(Window.PressedActionButtonBitmap).LoadFromFile(MAP.BitmapDirectory+'highbupr.bmp');
 TBitmap(Window.CategoryToggleBitmap).LoadFromFile(MAP.BitmapDirectory+'strakn.bmp');
 TBitmap(Window.SelectedCategoryToggleBitmap).LoadFromFile(MAP.BitmapDirectory+'straknpr.bmp');
 PNativeHighScoreCloseButton(@PScoreBytes8(@Window)^[$190])^.Initialize(
  @Window.F180,@Window.PressedActionButtonBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[1],9,528,265,100,20);
 PNativeHighScoreBackButton(@PScoreBytes8(@Window)^[$2A6])^.Initialize(
  @MAP.ShutdownObjects[0],@MAP.ShutdownObjects[1],'',9,0,0,16,16);
 PNativeHighScoreClearButton(@PScoreBytes8(@Window)^[$3BC])^.Initialize(
  @Window.F180,@Window.PressedActionButtonBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[2],9,421,265,
  100,20);
 PNativeHighScoreCategory1Toggle(@PScoreBytes8(@Window)^[$4D2])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[4],
    0,9,10,8,
  237,160,16);
 PNativeHighScoreCategory2Toggle(@PScoreBytes8(@Window)^[$5EC])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[5],
    0,9,10,8,
  257,160,16);
 PNativeHighScoreCategory3Toggle(@PScoreBytes8(@Window)^[$706])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[6],
    0,9,10,8,
  277,160,16);
 PNativeHighScoreCategory4Toggle(@PScoreBytes8(@Window)^[$820])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[7],
    0,9,10,
  192,237,160,16);
 PNativeHighScoreCategory5Toggle(@PScoreBytes8(@Window)^[$93A])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[8],
    0,9,10,
  192,257,160,16);
 PNativeHighScoreCategory6Toggle(@PScoreBytes8(@Window)^[$A54])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[9],
    0,9,10,
  192,277,160,16);
 PNativeHighScoreCategory0Toggle(@PScoreBytes8(@Window)^[$B6E])^.Initialize(
  @Window.CategoryToggleBitmap,@Window.SelectedCategoryToggleBitmap,PFileRows8(PPointer8(@MAP.HighScoreCaptionsPtr)^)^[10]
    ,0,9,10,
  392,237,160,16);
 TForm(@Window).Height:=300;TForm(@Window).Width:=640;
 TImage(POuter8(@Window)^.F17C).Height:=300;
 TImage(POuter8(@Window)^.F17C).Width:=640;
 TImage(POuter8(@Window)^.F17C).Top:=0;
 TImage(POuter8(@Window)^.F17C).Left:=0;
 TForm(@Window).Top:=(Integer(MAP.DisplayHeight)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.DisplayWidth)-TForm(@Window).Width) div 2;
 case DATEN.G006E of
  0:begin
   PScoreBytes8(@Window)^[$C7D]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$B6E])^.Activate;
  end;
  1:begin
   PScoreBytes8(@Window)^[$5E1]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$4D2])^.Activate;
  end;
  2:begin
   PScoreBytes8(@Window)^[$6FB]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$5EC])^.Activate;
  end;
  3:begin
   PScoreBytes8(@Window)^[$815]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$706])^.Activate;
  end;
  4:begin
   PScoreBytes8(@Window)^[$92F]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$820])^.Activate;
  end;
  5:begin
   PScoreBytes8(@Window)^[$A49]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$93A])^.Activate;
  end;
  6:begin
   PScoreBytes8(@Window)^[$B63]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$A54])^.Activate;
  end;
 end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d319b }
{ ADDRESS: MAIN 0x0008310a }
procedure ReleaseHighScoreWindowBitmaps(P: PBlk8);
begin
  TObject(P^.HighScoreBackgroundBitmap).Free;
  TObject(P^.F180).Free;
  TObject(P^.PressedActionButtonBitmap).Free;
  TObject(P^.CategoryToggleBitmap).Free;
  TObject(P^.SelectedCategoryToggleBitmap).Free;
end;

{ ADDRESS: ENGLISH 0x000d31ed }
{ ADDRESS: MAIN 0x0008315c }
procedure ReleaseHighScoreResources(P: Pointer);
begin
{$IFDEF ENGLISH}
  FreeMem(MAP.HighScoreCaptionsPtr, $1000);
  FreeMem(MAP.HighScoreTablePtr, $24A4);
  FreeMem(MAP.LegacyHighScoreTablePtr, $1252);
  FreeMem(MAP.AdditionalHighScoreCaptionsPtr, $600);
{$ELSE}
  FreeMem(PPointer8(@MAP.HighScoreCaptionsPtr)^, $1000);
  FreeMem(PPointer8(@MAP.HighScoreTablePtr)^, $1252);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d3234 }
{ ADDRESS: MAIN 0x00083183 }
procedure InitializeHighScoreResources(P: Pointer);
begin
{$IFDEF ENGLISH}
  GetMem(MAP.HighScoreCaptionsPtr, $1000);
  GetMem(MAP.HighScoreTablePtr, $24A4);
  GetMem(MAP.LegacyHighScoreTablePtr, $1252);
  GetMem(MAP.AdditionalHighScoreCaptionsPtr, $600);
  LoadHighScoreCaptions(@PByte8(P)^);
  ReadHighScoreFiles(@PByte8(P)^);
{$ELSE}
  GetMem(PPointer8(@MAP.HighScoreCaptionsPtr)^, $1000);
  GetMem(PPointer8(@MAP.HighScoreTablePtr)^, $1252);
  LoadHighScoreCaptions(@PByte8(P)^);
  ReadHighScoreFiles(@PByte8(P)^);
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d328b }
{ ADDRESS: MAIN 0x000831bc }
procedure Thighscoreform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PButton8 = ^TBitmapButton;
begin
{$IFDEF ENGLISH}
  if (ssLeft in Shift) and
    (PButton8(@PScoreBytes8(Self)^[$190])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$2A6])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$3BC])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$4D2]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$5EC]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$706]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$820]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$93A]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$A54]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$C88]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$DA2]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$EBC]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$FD6]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$10F0]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$120A]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$B6E])) then
    TImage(POuter8(Self)^.F17C).Refresh;
{$ELSE}
  if (ssLeft in Shift) and
    (PButton8(@PScoreBytes8(Self)^[$190])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$2A6])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$3BC])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$4D2]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$5EC]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$706]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$820]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$93A]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$A54]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$B6E])) then
    TImage(POuter8(Self)^.F17C).Refresh;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000d34f4 }
{ ADDRESS: MAIN 0x00083347 }
procedure Thighscoreform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PButton8 = ^TBitmapButton;
begin
  if PButton8(@PScoreBytes8(Self)^[$190])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$2A6])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$3BC])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;
end.
