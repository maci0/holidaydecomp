unit Datmenu;
{ Reconstructed scaffold, holiday.exe code segment 8 (16070 bytes).
  This is form unit for TDateimenue; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TDateimenue, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  SEG24;
{$ELSE}
uses WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, SEG24;
{$ENDIF}


type
{$IFDEF ENGLISH}
  TBitmapForm8 = DATVIEWS.TBitmapForm8;
  PBitmapForm8 = DATVIEWS.PBitmapForm8;
  TBlk8 = DATVIEWS.TBlk8;
  PBlk8 = DATVIEWS.PBlk8;
{$ELSE}
  TBitmapForm8 = packed record
    Pad17C: array[0..$17B] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    Flag: ShortInt;
  end;
  PBitmapForm8 = ^TBitmapForm8;
  TBlk8 = packed record
    Pad180: array[0..$17F] of Byte;
    F180: Pointer;
    PressedActionButtonBitmap: Pointer;
    CategoryToggleBitmap: Pointer;
    SelectedCategoryToggleBitmap: Pointer;
{$IFDEF ENGLISH}
    Pad190: array[0..$1193] of Byte;
{$ELSE}
    Pad190: array[0..$AF7] of Byte;
{$ENDIF}
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PBlk8 = ^TBlk8;
{$ENDIF}
{$IFDEF ENGLISH}
  TScoreBytes8 = array[0..$1328] of Byte;
{$ELSE}
  TScoreBytes8 = array[0..$C8C] of Byte;
{$ENDIF}
  PScoreBytes8 = ^TScoreBytes8;
{$IFDEF ENGLISH}
  TBlob8 = DATVIEWS.TBlob8;
  PBlob8 = DATVIEWS.PBlob8;
  TDisp14 = DATVIEWS.TDisp14;
  PDisp14 = DATVIEWS.PDisp14;
  TSub292 = DATVIEWS.TSub292;
  TRec8 = DATVIEWS.TRec8;
  PRec8 = DATVIEWS.PRec8;
{$ELSE}
  TBlob8 = packed record
    Pad: array[0..0] of Byte;
  end;
  PBlob8 = ^TBlob8;
  TDisp14 = packed record
    Pad0: array[0..19] of Byte;
    H14: procedure(A0, A1: Pointer);
  end;
  PDisp14 = ^TDisp14;
  TSub292 = packed record
    Pad0: array[0..8] of Byte;
    Disp: PDisp14;
    Rest: array[0..5] of Byte;
  end;
  TRec8 = packed record
    Pad22: array[0..$21] of Byte;
    W22: Word;
    W24: Word;
    Pad26: array[0..$155] of Byte;
    F17C: PBlob8;
    W180: Word;
    F182: string;
    Buf: Pointer;
    P286: Pointer;
    Bitmap28A, Bitmap28E: TBitmap;
    Sub292: TSub292;
    L2A5: LongInt;
  end;
  PRec8 = ^TRec8;
{$ENDIF}
  PByte8 = ^Byte;
  PWord8 = ^Word;
  PPointer8 = ^Pointer;
  PFileNameNode = ^TFileNameNode;
  TFileNameNode = packed record
    Text: string;
    Next: PFileNameNode;
  end;
  PFileNameListHead = ^PFileNameNode;
  PString8 = ^string;
  TTipRows8 = array[0..34] of string[30];
  PTipRows8 = ^TTipRows8;
  { shortcut: one-row native buffer view; bind its extent when the allocator is recovered. }
  TStringRows8 = array[1..1] of string;
  PStringRows8 = ^TStringRows8;
  TFileListSelectionView = packed record
    Pad0: array[0..$16] of Byte;
    Rows: PStringRows8;
    SelectedRowIndex: Word;
    Count, Position: Integer;
  end;
  TFileMenuListView = packed record
    Pad0: array[0..$292] of Byte;
    Scroll: TFileListSelectionView;
  end;
  PFileMenuListView = ^TFileMenuListView;
  { Unconstructed native dispatch view; its reserved methods install no VMT. }
  TScrollVmt8 = object
    Pad: array[0..8] of Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    procedure ReservedDisableSlot; virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure RestoreBackground(Image, Bitmap: Pointer); virtual;
  end;
  PScrollVmt8 = ^TScrollVmt8;
  TMenuBounds8 = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  { Target-specific bounds view; existing data owns the rectangles. }
  TMenuBoundsRows8 = array[0..DATEN.FileMenuBoundsCount - 1] of TMenuBounds8;
  PMenuBounds8 = ^TMenuBoundsRows8;
  { Common caption bank is allocated and loaded by ENDE. }
  TMenuText8 = DATEN.TCommonMenuCaptions;
  PMenuText8 = DATEN.PCommonMenuCaptions;
  PFileListSelectionView=^TFileListSelectionView;
  TFileMenuNameInputView=packed record Pad0:array[0..$190]of Byte;Text:string;end;
  PFileMenuNameInputView=^TFileMenuNameInputView;
  TFileList = object(DATEN.TListCallbacks)
    procedure Activate;virtual;
    function HandlePointerEvent(PointerX,PointerY:Word; ShiftState:Byte; C:Pointer):Boolean;virtual;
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
  TDisp8 = record
    Pad: array[0..$1F] of Byte;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Byte;
  end;
  PDisp8 = ^TDisp8;
  TItem8 = packed record
    Pad: array[0..8] of Byte;
    Disp: PDisp8;
    Rest: array[0..266] of Byte;
  end;
  TOuter8 = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: Pointer;
    Pad180: array[0..15] of Byte;
    Items: array[0..2] of TItem8;
  end;
  POuter8 = ^TOuter8;
  TRow8 = string;
  TGrid8 = array[0..3] of TRow8;
  PGrid8 = ^TGrid8;
  TFileRows8 = array[0..15] of string;
  PFileRows8 = ^TFileRows8;
  TRecLad8 = packed record
    Pad: array[0..281] of Byte;
  end;
  THLad8 = packed record
    Pad17C: array[0..$17B] of Byte;
    L17C: LongInt;
    Pad184: array[0..$351] of Byte;
{$IFDEF ENGLISH}
    Items: array[0..12] of TRecLad8;
{$ELSE}
    Items: array[0..6] of TRecLad8;
{$ENDIF}
  end;
  PHLad8 = ^THLad8;
  TFileListUpButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFileListDownButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFileNameInput = object(DATEN.TTextInputCallbacks)
    procedure Activate;virtual;
  end;

procedure RestoreFileMenuRegionBackground(RegionIndex: ShortInt; Window: POuter8);
procedure DrawPressedFileMenuButtonCaption(I: ShortInt; S: string; P: POuter8);
procedure DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: POuter8);
procedure RestoreFileMenuButton(RegionIndex: ShortInt; Window: POuter8);
procedure DrawPressedFileMenuButton(RegionIndex: ShortInt; Window: POuter8);
procedure ActivateFileMenuSave(var Window: TFileMenuNameInputView);
procedure LoadSelectedFileMenuGame(var Window: TFileMenuListView);
procedure PopulateFileMenuMapList(Window: PFileMenuListView);
procedure DrawFileMenuCaptions(Window: POuter8);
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
{$IFDEF ENGLISH}
uses WINPROCS, DIALOGS, SESSION, HELP, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, WAVEFX,
  SOUND, MAP;
{$ELSE}
uses WinProcs, Dialogs, SESSION, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, KOMPASS, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

procedure TScrollVmt8.Activate;
begin
end;

procedure TScrollVmt8.Enable;
begin
end;

procedure TScrollVmt8.ReservedDisableSlot;
begin
end;

procedure TScrollVmt8.Draw;
begin
end;

procedure TScrollVmt8.RestoreBackground;
begin
end;

{ ADDRESS: MAIN 0x00080180 }
procedure TFileList.Activate;
begin
  LoadSelectedFileMenuGame(PFileMenuListView(PPointer8(@MAP.Pad6600)^)^);
end;

{ ADDRESS: MAIN 0x00080192 }
function TFileList.HandlePointerEvent(PointerX,PointerY:Word; ShiftState:Byte; C:Pointer):Boolean;
var R:TFileListSelectionView absolute Self;
begin
 if inherited HandlePointerEvent(PointerX,PointerY,ShiftState,C) then begin
  HandlePointerEvent:=True;
  if (Integer(R.SelectedRowIndex)<=R.Count) and (Integer(R.SelectedRowIndex)>=1) then
   PFileMenuNameInputView(PPointer8(@MAP.Pad6600)^)^.Text:=
    R.Rows^[Integer(R.SelectedRowIndex)];
  PScrollVmt8(@PFileMenuNameInputView(PPointer8(@MAP.Pad6600)^)^.Pad0[$180])^.RestoreBackground(
   POuter8(PPointer8(@MAP.Pad6600)^)^.F17C,@MAP.Pad6600[4]);
  PScrollVmt8(@PFileMenuNameInputView(PPointer8(@MAP.Pad6600)^)^.Pad0[$180])^.Draw(
   POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
 end else HandlePointerEvent:=False;
end;

{ ADDRESS: MAIN 0x00080244 }
procedure TFileListUpButton.Activate;
begin
 with PFileMenuListView(PPointer8(@MAP.Pad6600)^)^.Scroll do begin
  if SEG24.PBitmapList(@Pad0[0])^.CanScrollBackward then begin
   Dec(Position);
   PScrollVmt8(@Pad0[0])^.Draw(Pointer(PBitmapForm8(PPointer8(@MAP.Pad6600)^)^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x00080286 }
procedure TFileListDownButton.Activate;
begin
 with PFileMenuListView(PPointer8(@MAP.Pad6600)^)^.Scroll do begin
  if SEG24.PBitmapList(@Pad0[0])^.CanScrollForward then begin
   Inc(Position);
   PScrollVmt8(@Pad0[0])^.Draw(Pointer(PBitmapForm8(PPointer8(@MAP.Pad6600)^)^.Image));
  end;
 end;
end;

{ ADDRESS: MAIN 0x000802c8 }
procedure TFileNameInput.Activate;
begin
  ActivateFileMenuSave(PFileMenuNameInputView(PPointer8(@MAP.Pad6600)^)^);
end;

{$F-}
{ ADDRESS: MAIN 0x000802da }
function IsFileMenuRegionHit(PointerX, PointerY: Integer; RegionIndex: ShortInt): Boolean;
begin
 IsFileMenuRegionHit := GFX.PointWithinBounds(PointerX, PointerY,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Right,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Bottom);
end;
{$F+}

{ ADDRESS: MAIN 0x00080327 }
procedure RestoreFileMenuRegionBackground(RegionIndex: ShortInt; Window: POuter8);
var SourceDC,DestDC:Word;
begin
 SourceDC:=TBitmap(PPointer8(@MAP.Pad6600[4])^).Canvas.Handle;
 DestDC:=TImage(Window^.F17C).Canvas.Handle;
 WinProcs.BitBlt(DestDC,PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
    PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Right-PMenuBounds8(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Left+1,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Bottom-PMenuBounds8(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Top+1,
  SourceDC,PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
    PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,$00CC0020);
end;

{ ADDRESS: MAIN 0x000803e5 }
procedure DrawPressedFileMenuButtonCaption(I: ShortInt; S: string; P: POuter8);
begin
 DrawBitmapText(P^.F17C,9,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[I].Left+3,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[I].Top+2,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[I].Right-PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[I].Left,
  1,1,S);
end;

{ ADDRESS: MAIN 0x00080460 }
procedure DrawFileMenuButtonCaption(RegionIndex: ShortInt; Caption: string; Window: POuter8);
begin
 DrawBitmapText(Window^.F17C,9,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left+2,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top+1,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Right-PMenuBounds8(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Left,
  1,1,Caption);
end;

{ ADDRESS: ENGLISH 0x000804d9 }
{ ADDRESS: MAIN 0x000804d9 }
procedure RestoreFileMenuButton(RegionIndex: ShortInt; Window: POuter8);
begin
{$IFDEF ENGLISH}
 RestoreFileMenuRegionBackground(RegionIndex,@Window^);
 case RegionIndex of
  8: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@Window^);
  10: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@Window^);
  13: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[24],@Window^);
  15: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@Window^);
  17: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@Window^);
  21: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@Window^);
  19: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@Window^);
 end;
{$ELSE}
 RestoreFileMenuRegionBackground(RegionIndex,@Window^);
 case RegionIndex of
  8: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@Window^);
  10: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@Window^);
  13: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@Window^);
  15: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@Window^);
  19: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@Window^);
  17: DrawFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@Window^);
 end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000805c3 }
{ ADDRESS: MAIN 0x000805a4 }
procedure DrawPressedFileMenuButton(RegionIndex:ShortInt; Window:POuter8);
var SourceDC,DestDC:Word;
begin
{$IFDEF ENGLISH}
 DestDC:=TImage(Window^.F17C).Canvas.Handle;
 case RegionIndex of
  1:SourceDC:=TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  8,10,15,17,21,19,13:SourceDC:=TBitmap(MAP.ShutdownObjects[3]).Canvas.Handle;
 end;
 WinProcs.BitBlt(DestDC,PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Right-PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Left+1,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Bottom-PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex]
    .Top+1,
  SourceDC,0,0,$00CC0020);
 case RegionIndex of
  8:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@Window^);
  10:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@Window^);
  13:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[24],@Window^);
  15:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@Window^);
  17:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@Window^);
  21:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@Window^);
  19:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@Window^);
 end;
{$ELSE}
 DestDC:=TImage(Window^.F17C).Canvas.Handle;
 case RegionIndex of
  1:SourceDC:=TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  8,10,13,15,19,17:SourceDC:=TBitmap(MAP.ShutdownObjects[3]).Canvas.Handle;
 end;
 WinProcs.BitBlt(DestDC,PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Left,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Top,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Right-PMenuBounds8(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Left+1,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[RegionIndex].Bottom-PMenuBounds8(@FileEndMenuBoundsBytes[$0])
    ^[RegionIndex].Top+1,
  SourceDC,0,0,$00CC0020);
 case RegionIndex of
  8:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@Window^);
  10:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@Window^);
  13:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@Window^);
  15:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@Window^);
  19:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@Window^);
  17:DrawPressedFileMenuButtonCaption(RegionIndex,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@Window^);
 end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x0008077e }
{ ADDRESS: MAIN 0x0008073c }
procedure TDateimenue.DateimenuebildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;TWords8=array[0..1]of Word;PWords8=^TWords8;
 PList8=^TBitmapList;PButton8=^TBitmapButton;begin
{$IFDEF ENGLISH}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, $1) then
    begin
      MAP.Pad6600[9] := $1;
      DrawPressedFileMenuButton($1, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $14) then
    begin
      MAP.Pad6600[9] := $14;
      DrawPressedFileMenuButton($13, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $16) then
    begin
      MAP.Pad6600[9] := $16;
      DrawPressedFileMenuButton($15, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $12) then
    begin
      MAP.Pad6600[9] := $12;
      DrawPressedFileMenuButton($11, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $9) then
    begin
      MAP.Pad6600[9] := $9;
      DrawPressedFileMenuButton($8, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $B) then
    begin
      MAP.Pad6600[9] := $B;
      DrawPressedFileMenuButton($A, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $E) then
    begin
      MAP.Pad6600[9] := $E;
      DrawPressedFileMenuButton($D, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $10) then
    begin
      MAP.Pad6600[9] := $10;
      DrawPressedFileMenuButton($F, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.Pad6600[9] := 2;
      WinProcs.GetCursorPos(TPoint(MAP.P6046));
      TPoint(MAP.P6046).X := TPoint(MAP.P6046).X - TForm(PPointer8(@MAP.Pad6600)^).Left;
      TPoint(MAP.P6046).Y := TPoint(MAP.P6046).Y - TForm(PPointer8(@MAP.Pad6600)^).Top;
      TForm(PPointer8(@MAP.Pad6600)^).ClientHeight := $10;
    end;
  if PList8(@PFileMenuListView(Self)^.Scroll)^.HandlePointerEvent(X, Y, Byte(Shift), POuter8(Self)^.F17C)
    or SEG24.HandleTextInputPointer(X, Y, POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180])
    or PButton8(@PBytes(Self)^[$3CA])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
{$ELSE}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, $1) then
    begin
      MAP.Pad6600[9] := $1;
      DrawPressedFileMenuButton($1, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $12) then
    begin
      MAP.Pad6600[9] := $12;
      DrawPressedFileMenuButton($11, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $14) then
    begin
      MAP.Pad6600[9] := $14;
      DrawPressedFileMenuButton($13, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $10) then
    begin
      MAP.Pad6600[9] := $10;
      DrawPressedFileMenuButton($F, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $9) then
    begin
      MAP.Pad6600[9] := $9;
      DrawPressedFileMenuButton($8, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $B) then
    begin
      MAP.Pad6600[9] := $B;
      DrawPressedFileMenuButton($A, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, $E) then
    begin
      MAP.Pad6600[9] := $E;
      DrawPressedFileMenuButton($D, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.Pad6600[9] := 2;
      WinProcs.GetCursorPos(TPoint(MAP.P6046));
      TPoint(MAP.P6046).X := TPoint(MAP.P6046).X - TForm(PPointer8(@MAP.Pad6600)^).Left;
      TPoint(MAP.P6046).Y := TPoint(MAP.P6046).Y - TForm(PPointer8(@MAP.Pad6600)^).Top;
      TForm(PPointer8(@MAP.Pad6600)^).ClientHeight := $10;
    end;
  if PList8(@PFileMenuListView(Self)^.Scroll)^.HandlePointerEvent(X, Y, Byte(Shift), POuter8(Self)^.F17C)
    or SEG24.HandleTextInputPointer(X, Y, POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180])
    or PButton8(@PBytes(Self)^[$3CA])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000809ca }
procedure TDateimenue.DateimenuebildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.P6042;
  DragOffset: TPoint absolute MAP.P6046;
begin
  if MAP.Pad6600[9] = 2 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(CursorPos);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.W54FC) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.W54FE) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
    end;
end;

{ ADDRESS: ENGLISH 0x00080ac7 }
{ ADDRESS: MAIN 0x00080a4c }
procedure TDateimenue.DateimenuebildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;TWords8=array[0..1]of Word;PWords8=^TWords8;
 PList8=^TBitmapList;PButton8=^TBitmapButton;begin
{$IFDEF ENGLISH}
  if Button = mbLeft then
  begin
    if MAP.Pad6600[9] = $1 then
    begin
      RestoreFileMenuButton($1, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $1) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.Pad6600[9] = $14 then
    begin
      RestoreFileMenuButton($13, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $14) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.Pad6600[9] = $16 then
    begin
      RestoreFileMenuButton($15, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $16) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.Pad6600[9] = $12 then
    begin
      RestoreFileMenuButton($11, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $12) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.Pad6600[9] = $9 then
    begin
      RestoreFileMenuButton($8, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $9) then LoadSelectedFileMenuGame(PFileMenuListView(Pointer(Self))^);
      MAP.Pad6600[8] := 0;
    end
    else if MAP.Pad6600[9] = $B then
    begin
      RestoreFileMenuButton($A, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $B) then ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^);
      MAP.Pad6600[8] := 1;
    end
    else if MAP.Pad6600[9] = $E then
    begin
      RestoreFileMenuButton($D, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $E) then DeleteSelectedMapFile(PFileMenuListView(Pointer(Self))^);
    end
    else if MAP.Pad6600[9] = $10 then
    begin
      RestoreFileMenuButton($F, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $10) then DATEN.ReturnToStartMenu;
    end
    else if MAP.Pad6600[9] = 2 then
      TForm(PPointer8(@MAP.Pad6600)^).ClientHeight :=
        PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[0].Bottom + 1;
    MAP.Pad6600[9] := 0;
  end;
  if PButton8(@PBytes(Self)^[$3CA])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
{$ELSE}
  if Button = mbLeft then
  begin
    if MAP.Pad6600[9] = $1 then
    begin
      RestoreFileMenuButton($1, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $1) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.Pad6600[9] = $12 then
    begin
      RestoreFileMenuButton($11, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $12) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.Pad6600[9] = $14 then
    begin
      RestoreFileMenuButton($13, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $14) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.Pad6600[9] = $10 then
    begin
      RestoreFileMenuButton($F, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $10) then
      begin
        TForm(PPointer8(@MAP.Pad6600)^).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.Pad6600[9] = $9 then
    begin
      RestoreFileMenuButton($8, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $9) then LoadSelectedFileMenuGame(PFileMenuListView(Pointer(Self))^);
      MAP.Pad6600[8] := 0;
    end
    else if MAP.Pad6600[9] = $B then
    begin
      RestoreFileMenuButton($A, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $B) then ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^);
      MAP.Pad6600[8] := 1;
    end
    else if MAP.Pad6600[9] = $E then
    begin
      RestoreFileMenuButton($D, @PByte8(Pointer(Self))^);
      TImage(POuter8(Self)^.F17C).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($A);
      if IsFileMenuRegionHit(X, Y, $E) then DATEN.ReturnToStartMenu;
    end
    else if MAP.Pad6600[9] = 2 then
      TForm(PPointer8(@MAP.Pad6600)^).ClientHeight :=
        PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[0].Bottom + 1;
    MAP.Pad6600[9] := 0;
  end;
  if PButton8(@PBytes(Self)^[$3CA])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C)
    or PButton8(@PBytes(Self)^[$2B4])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00080cd3 }
procedure TDateimenue.EditierfensterKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = $0D then begin
    if MAP.Pad6600[8] = 1 then
      ActivateFileMenuSave(PFileMenuNameInputView(Pointer(Self))^)
    else if MAP.Pad6600[8] = 0 then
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
   MONITOR.SaveGameToFile(PString8(@MAP.TileAnchorA[$2C])^+Window.Text+'.map');
   MAP.Pad6600[16]:=0;
   PScrollVmt8(@PFileMenuListView(@Window)^.Scroll)^.RestoreBackground(POuter8(@Window)^.F17C,@MAP.Pad6600[4]);
   PopulateFileMenuMapList(@PFileMenuListView(@Window)^);
   PScrollVmt8(@PFileMenuListView(@Window)^.Scroll)^.Draw(POuter8(@Window)^.F17C);
   Screen.Cursor:=0;
{$IFDEF ENGLISH}
  end else
    case MAP.Pad64BE[0] of
      0: MessageDlg('Dateiname ung'#252'ltig',mtError,[mbOK],0);
      3: MessageDlg('Non valable nom de fichier',mtError,[mbOK],0);
      1, 2: MessageDlg('Invalid Filename',mtError,[mbOK],0);
    end;
{$ELSE}
  end else MessageDlg('Dateiname ung'#252'ltig',mtError,[mbOK],0);
{$ENDIF}
 end else begin
  Window.Pad0[$18F]:=1;
  PScrollVmt8(@Window.Pad0[$180])^.RestoreBackground(POuter8(@Window)^.F17C,@MAP.Pad6600[4]);
  PScrollVmt8(@Window.Pad0[$180])^.Draw(POuter8(@Window)^.F17C);
 end;
 TImage(POuter8(@Window)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00080f27 }
procedure LoadSelectedFileMenuGame(var Window:TFileMenuListView);
begin
 if (Integer(Window.Scroll.SelectedRowIndex)<=Window.Scroll.Count) and
    (Integer(Window.Scroll.SelectedRowIndex)>=1) then begin
  Screen.Cursor:=-11;
  DATEN.RestoreMainMapScrollbarBackgrounds;
  MONITOR.LoadSavedGame(PString8(@MAP.TileAnchorA[$2C])^+
    Window.Scroll.Rows^[Integer(Window.Scroll.SelectedRowIndex)]+'.map');
  Screen.Cursor:=0;
  DATEN.RefreshGameWindowState;
  TControl(@Window).BringToFront;
 end;
end;

{$IFDEF ENGLISH}
{$F+}
{ ADDRESS: ENGLISH 0x0008110c }
procedure DeleteSelectedMapFile(var MenuState: TFileMenuListView);
type
  TMapDirectoryPath = string[144];
  PMapDirectoryPath = ^TMapDirectoryPath;
var Prompt: string;
begin
  if (Integer(MenuState.Scroll.SelectedRowIndex) <= MenuState.Scroll.Count) and
     (Integer(MenuState.Scroll.SelectedRowIndex) >= 1) then begin
    case MAP.Pad64BE[0] of
      0: Prompt := 'Wirklich loeschen?';
      3: Prompt := 'Vous '#234'tes s'#251'r?';
      1, 2: Prompt := 'Are you sure?';
    end;
    if MessageDlg(Prompt, mtConfirmation, [mbOK, mbCancel], 0) = mrOK then begin
      Screen.Cursor := -11;
      DeleteFile(PMapDirectoryPath(@MAP.TileAnchorA[$2C])^ +
        MenuState.Scroll.Rows^[Integer(MenuState.Scroll.SelectedRowIndex)] + '.map');
      MAP.Pad6600[16] := 0;
      PScrollVmt8(@MenuState.Scroll)^.RestoreBackground(POuter8(@MenuState)^.F17C, @MAP.Pad6600[4]);
      PopulateFileMenuMapList(@MenuState);
      PScrollVmt8(@MenuState.Scroll)^.Draw(POuter8(@MenuState)^.F17C);
      Screen.Cursor := 0;
      PFileMenuNameInputView(PPointer8(@MAP.Pad6600)^)^.Text := '';
      PScrollVmt8(@PFileMenuNameInputView(PPointer8(@MAP.Pad6600)^)^.Pad0[$180])^.RestoreBackground(
        POuter8(PPointer8(@MAP.Pad6600)^)^.F17C, @MAP.Pad6600[4]);
      TImage(POuter8(@MenuState)^.F17C).Refresh;
    end;
  end;
end;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x00080fb0 }
procedure ClearFileMenuListHead;
begin
  PFileNameListHead(@MAP.Pad6600[10])^ := nil;
end;
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x00081287 }
{ ADDRESS: MAIN 0x00080fbd }
procedure ClearFileMenuMapCache;
var Next: PFileNameNode;
begin
  while PFileNameListHead(@MAP.Pad6600[10])^ <> nil do begin
    Next := PFileNameListHead(@MAP.Pad6600[10])^^.Next;
    FreeMem(PFileNameListHead(@MAP.Pad6600[10])^, $104);
    PFileNameListHead(@MAP.Pad6600[10])^ := Next;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x000812c9 }
{ ADDRESS: MAIN 0x00080fff }
procedure PrependFileMenuMapName(S: string);
var Node: PFileNameNode;
begin
  GetMem(Node, $104);
  Node^.Next := PFileNameListHead(@MAP.Pad6600[10])^;
  Node^.Text := S;
  PFileNameListHead(@MAP.Pad6600[10])^ := Node;
end;
{$F+}

{$F-}
{ ADDRESS: ENGLISH 0x00081339 }
{ ADDRESS: MAIN 0x0008106f }
function GetFileMenuMapNameAt(Index: Integer): string;
var Count: Integer; Node: PFileNameNode;
begin
  Count := 0;
  Node := PFileNameListHead(@MAP.Pad6600[10])^;
  while (Count < Index) and (Node <> nil) do begin
    Inc(Count);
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
var Info: TSearchRec; Count: Integer;
begin
  ClearFileMenuMapCache;
  Count := 0;
  if FindFirst(PString8(@MAP.TileAnchorA[$2C])^ + '*.map', $3F, Info) = 0 then begin
    Delete(Info.Name, Length(Info.Name) - 3, 4);
    PrependFileMenuMapName(Info.Name);
    Count := 1;
    while FindNext(Info) = 0 do begin
      Delete(Info.Name, Length(Info.Name) - 3, 4);
      PrependFileMenuMapName(Info.Name);
      Inc(Count);
    end;
  end;
  PWord8(@MAP.Pad6600[14])^ := Count;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0008143f }
{ ADDRESS: MAIN 0x00081175 }
procedure PopulateFileMenuMapList(Window: PFileMenuListView);
var RowIndex: Integer;
begin
  if MAP.Pad6600[16] = 0 then begin
    ScanFileMenuMaps;
    MAP.Pad6600[16] := 1;
  end;
  with Window^.Scroll do begin
    for RowIndex := 1 to Integer(PWord8(@MAP.Pad6600[14])^) do
      Rows^[RowIndex] := GetFileMenuMapNameAt(RowIndex - 1);
    Count := Integer(PWord8(@MAP.Pad6600[14])^);
    Position := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x000814bc }
{ ADDRESS: MAIN 0x000811f2 }
procedure DrawFileMenuCaptions(Window: POuter8);
begin
{$IFDEF ENGLISH}
 DrawFileMenuButtonCaption(8,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@Window^);
 DrawFileMenuButtonCaption(10,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@Window^);
 DrawFileMenuButtonCaption(13,PMenuText8(PPointer8(@MAP.Pad734E)^)^[24],@Window^);
 DrawFileMenuButtonCaption(15,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@Window^);
 DrawFileMenuButtonCaption(17,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@Window^);
 DrawFileMenuButtonCaption(21,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@Window^);
 DrawFileMenuButtonCaption(19,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@Window^);
 DrawBitmapText(Window^.F17C,1,PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Left,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Top+1,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Right-PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Left,
  1,1,PMenuText8(PPointer8(@MAP.Pad734E)^)^[6]);
{$ELSE}
 DrawFileMenuButtonCaption(8,PMenuText8(PPointer8(@MAP.Pad734E)^)^[7],@Window^);
 DrawFileMenuButtonCaption(10,PMenuText8(PPointer8(@MAP.Pad734E)^)^[8],@Window^);
 DrawFileMenuButtonCaption(13,PMenuText8(PPointer8(@MAP.Pad734E)^)^[9],@Window^);
 DrawFileMenuButtonCaption(15,PMenuText8(PPointer8(@MAP.Pad734E)^)^[10],@Window^);
 DrawFileMenuButtonCaption(19,PMenuText8(PPointer8(@MAP.Pad734E)^)^[3],@Window^);
 DrawFileMenuButtonCaption(17,PMenuText8(PPointer8(@MAP.Pad734E)^)^[4],@Window^);
 DrawBitmapText(Window^.F17C,1,PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Left,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Top+1,
  PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Right-PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[2].Left,
  1,1,PMenuText8(PPointer8(@MAP.Pad734E)^)^[6]);
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000812be }
procedure TDateimenue.FormShow;
type
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;
var SourceDC,DestDC:Word;
begin
  SCHIRM.PauseMainAnimationTimer;
  HELP.CollapseControlHeight(TControl(@PByte8(PPointer8(@MAP.TileAnchorB[$FC])^)^));
  DATEN.SaveAndDisableOtherWindows(2);
  TForm(PPointer8(@MAP.Pad6600)^).ClientWidth:=PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[0].Right+1;
  TForm(PPointer8(@MAP.Pad6600)^).ClientHeight:=PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[0].Bottom+1;
  TImage(POuter8(Self)^.F17C).Top:=0;
  TImage(POuter8(Self)^.F17C).Left:=0;
  TImage(POuter8(Self)^.F17C).Width:=PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[0].Right+1;
  TImage(POuter8(Self)^.F17C).Height:=PMenuBounds8(@FileEndMenuBoundsBytes[$0])^[0].Bottom+1;
  PPointer8(@MAP.Pad6600[4])^:=TBitmap.Create;
{$IFDEF ENGLISH}
  TBitmap(PPointer8(@MAP.Pad6600[4])^).LoadFromFile(MAP.UpgradeDirectoryPath+'datwin1d.BMP');
{$ELSE}
  TBitmap(PPointer8(@MAP.Pad6600[4])^).LoadFromFile(PString8(@MAP.G4F98)^+'datwin1c.BMP');
{$ENDIF}
  SourceDC:=TBitmap(PPointer8(@MAP.Pad6600[4])^).Canvas.Handle;
  DestDC:=TImage(POuter8(Self)^.F17C).Canvas.Handle;
  WinProcs.BitBlt(DestDC,0,0,TForm(PPointer8(@MAP.Pad6600)^).ClientWidth,
   TForm(PPointer8(@MAP.Pad6600)^).ClientHeight,SourceDC,0,0,$00CC0020);
  DrawFileMenuCaptions(@POuter8(Self)^);
  PNativeFileList(@PFileMenuListView(Self)^.Scroll)^.Initialize(
   @MAP.ShutdownObjects[4],9,10,15,97,46,96,108);
  PNativeFileListDownButton(@PBytes(Self)^[$3CA])^.Initialize(
   @MAP.ShutdownObjects[5],@MAP.ShutdownObjects[6],'',9,130,159,28,17);
  PNativeFileListUpButton(@PBytes(Self)^[$2B4])^.Initialize(
   @MAP.ShutdownObjects[7],@MAP.ShutdownObjects[8],'',9,130,25,28,17);
  PNativeFileNameInput(@PBytes(Self)^[$180])^.Initialize(8,'',9,11,8,90,79,19);
  PScrollVmt8(@PBytes(Self)^[$180])^.Enable(POuter8(Self)^.F17C);
  MAP.Pad6600[16]:=0;
  PopulateFileMenuMapList(@PFileMenuListView(Self)^);
  PScrollVmt8(@PFileMenuListView(Self)^.Scroll)^.Enable(POuter8(Self)^.F17C);
  PScrollVmt8(@PBytes(Self)^[$2B4])^.Enable(POuter8(Self)^.F17C);
  PScrollVmt8(@PBytes(Self)^[$3CA])^.Enable(POuter8(Self)^.F17C);

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(0);
  TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00081525 }
procedure TDateimenue.FormHide;
begin
  SEG24.TBitmapList(PFileMenuListView(Self)^.Scroll).Destroy;
  TObject(PPointer8(@MAP.Pad6600[4])^).Free;
  DATEN.RestoreWindowEnabledStates;
end;

{ ADDRESS: MAIN 0x0008154d }
procedure ResetFileMenuState;
begin
  MAP.Pad6600[9] := 0;
  MAP.Pad6600[8] := 2;
  MAP.Pad6600[16] := 0;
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
 TBytes=array[0..$4DF]of Byte;PBytes=^TBytes;PInt8=^Integer;begin
{$IFDEF ENGLISH}
  if SEG24.HandleTextInputKeyDown(Key, Byte(Shift), POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180]) then
    TImage(POuter8(Self)^.F17C).Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $20:
        begin
          Hide;
          SCHIRM.ResumeMainAnimationTimer;
        end;
      $0D:
        begin
          PBytes(Self)^[$18F] := 1;
          PScrollVmt8(@PBytes(Self)^[$180])^.RestoreBackground(POuter8(Self)^.F17C, @MAP.Pad6600[4]);
          PScrollVmt8(@PBytes(Self)^[$180])^.Draw(POuter8(Self)^.F17C);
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
        with PFileMenuListView(PPointer8(@MAP.Pad6600)^)^.Scroll do
          if Integer(SelectedRowIndex) > 1 then
          begin
            Dec(SelectedRowIndex);
            if Integer(SelectedRowIndex) < Position then Dec(Position);
            PScrollVmt8(@Pad0[0])^.Draw(POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
          end;
      $28:
        with PFileMenuListView(PPointer8(@MAP.Pad6600)^)^.Scroll do
          if Integer(SelectedRowIndex) < Count then
          begin
            Inc(SelectedRowIndex);
            if Position + PInt8(@Pad0[$15])^ <= Integer(SelectedRowIndex) then Inc(Position);
            PScrollVmt8(@Pad0[0])^.Draw(POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = $73) then
  begin
    Key := $FF;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  TImage(POuter8(Self)^.F17C).Refresh;
{$ELSE}
  if SEG24.HandleTextInputKeyDown(Key, Byte(Shift), POuter8(Self)^.F17C, MAP.Pad6600[4], PBytes(Self)^[$180]) then
    TImage(POuter8(Self)^.F17C).Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $20:
        begin
          Hide;
          SCHIRM.ResumeMainAnimationTimer;
        end;
      $0D:
        begin
          PBytes(Self)^[$18F] := 1;
          PScrollVmt8(@PBytes(Self)^[$180])^.RestoreBackground(POuter8(Self)^.F17C, @MAP.Pad6600[4]);
          PScrollVmt8(@PBytes(Self)^[$180])^.Draw(POuter8(Self)^.F17C);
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
        with PFileMenuListView(PPointer8(@MAP.Pad6600)^)^.Scroll do
          if Integer(SelectedRowIndex) > 1 then
          begin
            Dec(SelectedRowIndex);
            if Integer(SelectedRowIndex) < Position then Dec(Position);
            PScrollVmt8(@Pad0[0])^.Draw(POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
          end;
      $28:
        with PFileMenuListView(PPointer8(@MAP.Pad6600)^)^.Scroll do
          if Integer(SelectedRowIndex) < Count then
          begin
            Inc(SelectedRowIndex);
            if Position + PInt8(@Pad0[$15])^ <= Integer(SelectedRowIndex) then Inc(Position);
            PScrollVmt8(@Pad0[0])^.Draw(POuter8(PPointer8(@MAP.Pad6600)^)^.F17C);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = $73) then
  begin
    Key := $FF;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  TImage(POuter8(Self)^.F17C).Refresh;
{$ENDIF}
end;
end.
