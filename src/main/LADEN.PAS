unit Laden;
{ Pascal reconstruction of German code segment 7 (16296 bytes).
  Role: form TLadenForm (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE, INFOBOXU;

type
  TLoaderUpButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TLoaderDownButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TLoaderCancelButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TLoaderLoadButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TLoaderMapList = object(DATEN.TListCallbacks)
    procedure Activate; virtual;
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean; virtual;
  end;

procedure PopulateMapLoaderList(var Loader: TMapLoaderControlState);
procedure QueueSelectedMapLoad(var State: TMapLoaderControlState);
procedure CloseMapLoader(var Loader: TMapLoaderControlState);


type
  TLadenForm = class(TForm)
    Bild: TImage;
  private
    Selector: TLoaderMapList;
    UpButton: TLoaderUpButton;
    DownButton: TLoaderDownButton;
    LoadButton: TLoaderLoadButton;
    CancelButton: TLoaderCancelButton;
    BackgroundBitmap: Graphics.TBitmap;
  public
    { START calls this receiver helper too. }
    procedure InitializeMapLoader;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

{$I LADEN.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, SCHIRM, ENDE, GFX, MONITOR, WAVEFX, OPTIONEN, SCHLUSS, WORLDOBJ, UBERMENU,
  SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, MONITOR, OPTIONEN, SCHLUSS, WORLDOBJ, UBERMENU, SOUND,
  MAP;
{$ENDIF}


type
  PMapListSelectionView = ^TListSelectionView;

{ ADDRESS: MAIN 0x00073682 }
procedure TLoaderMapList.Activate;
begin
  if HasValidListSelection(PMapListSelectionView(@Self)^) then
    QueueSelectedMapLoad(PMapLoaderControlState(LoadGameFormPtr)^);
end;

{ ADDRESS: MAIN 0x000736a2 }
function TLoaderMapList.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; C: Pointer): Boolean;
begin
  if inherited HandlePointerEvent(PointerX, PointerY, ShiftState, C) then
    HandlePointerEvent := True
  else
    HandlePointerEvent := False;
end;

{ ADDRESS: MAIN 0x000736d5 }
procedure TLoaderUpButton.Activate;
begin
  with TLadenForm(LoadGameFormPtr).Selector do
  begin
    if CanScrollBackward then
    begin
      Dec(FirstVisibleIndex);
      Draw(Pointer(TLadenForm(LoadGameFormPtr).Bild));
    end;
    if not CanScrollBackward then
      Self.Disable(Pointer(TLadenForm(LoadGameFormPtr).Bild), TLadenForm(LoadGameFormPtr).BackgroundBitmap);
    if CanScrollForward then
      TLadenForm(LoadGameFormPtr).DownButton.Enable(
        Pointer(TLadenForm(LoadGameFormPtr).Bild));
  end;
end;

{ ADDRESS: MAIN 0x00073776 }
procedure TLoaderDownButton.Activate;
begin
  with TLadenForm(LoadGameFormPtr).Selector do
  begin
    if CanScrollForward then
    begin
      Inc(FirstVisibleIndex);
      Draw(Pointer(TLadenForm(LoadGameFormPtr).Bild));
    end;
    if not CanScrollForward then
      Self.Disable(Pointer(TLadenForm(LoadGameFormPtr).Bild), TLadenForm(LoadGameFormPtr).BackgroundBitmap);
    if CanScrollBackward then
      TLadenForm(LoadGameFormPtr).UpButton.Enable(
        Pointer(TLadenForm(LoadGameFormPtr).Bild));
  end;
end;

{ ADDRESS: MAIN 0x00073817 }
procedure TLoaderCancelButton.Activate;
type
  PMapLoaderControl = ^TControl;
begin
  PMapLoaderControl(@MAP.StartFormPtr)^.Enabled := True;
  CloseMapLoader(PMapLoaderControlState(LoadGameFormPtr)^);
end;

{ ADDRESS: MAIN 0x00073836 }
procedure TLoaderLoadButton.Activate;
begin
  if HasValidListSelection(PMapListSelectionView(@TLadenForm(LoadGameFormPtr).Selector)^) then
    QueueSelectedMapLoad(PMapLoaderControlState(LoadGameFormPtr)^);
end;

var
  MapFileHead: PMapFileNameNode absolute MAP.MapFileCacheAndOptionsStorage;
  MapFileCache: TMapFileNameCache absolute MAP.MapFileCacheAndOptionsStorage;

{$F-}
{ ADDRESS: MAIN 0x0007385b }
procedure ClearMapFileList;
var
  FollowingNode: PMapFileNameNode;
begin
  while MapFileHead <> nil do
  begin
    FollowingNode := MapFileHead^.Next;
    FreeMem(MapFileHead, SizeOf(TMapFileNameNode));
    MapFileHead := FollowingNode;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0007389d }
procedure PrependMapFileName(FileName: string);
var
  FileNameNode: PMapFileNameNode;
begin
  GetMem(FileNameNode, SizeOf(TMapFileNameNode));
  FileNameNode^.Next := MapFileHead;
  FileNameNode^.Text := FileName;
  MapFileHead := FileNameNode;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0007390d }
function GetMapFileNameAt(FileIndex: Integer): string;
const
  Missing = 'Fehler!!';
var
  NodeIndex: Integer;
  Node: PMapFileNameNode;
begin
  NodeIndex := 0;
  Node := MapFileHead;
  while (NodeIndex < FileIndex) and (Node <> nil) do
  begin
    Inc(NodeIndex);
    Node := Node^.Next;
  end;
  if Node <> nil then
    GetMapFileNameAt := Node^.Text
  else
    GetMapFileNameAt := Missing;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00073983 }
procedure ScanMapFiles;
type
  TMapLoaderMapPath = string[145];
  PMapLoaderMapPath = ^TMapLoaderMapPath;
var
  Search: TSearchRec;
  Count: Integer;
begin
  ClearMapFileList;
  Count := 0;
  if FindFirst(PMapLoaderMapPath(@MAP.MapScenarioSoundPaths.MapDirectory)^ + '*.map', faAnyFile, Search) = 0 then
  begin
    Delete(Search.Name, Length(Search.Name) - 3, 4);
    PrependMapFileName(Search.Name);
    Count := 1;
    while FindNext(Search) = 0 do
    begin
      Delete(Search.Name, Length(Search.Name) - 3, 4);
      PrependMapFileName(Search.Name);
      Inc(Count);
    end;
  end;
  MapFileCache.Count := Count;
end;
{$F+}

{ ADDRESS: MAIN 0x00073a13 }
procedure PopulateMapLoaderList(var Loader: TMapLoaderControlState);
var
  RowIndex: Integer;
begin
  if not MapFileCache.Loaded then
  begin
    ScanMapFiles;
    MapFileCache.Loaded := True;
  end;
  with TLadenForm(@Loader).Selector do
  begin
    for RowIndex := 1 to MapFileCache.Count do
      PMapFileNameRows(Items)^[RowIndex] := GetMapFileNameAt(RowIndex - 1);
    ItemCount := MapFileCache.Count;
    FirstVisibleIndex := 1;
  end;
end;

{ ADDRESS: MAIN 0x00073a95 }
procedure QueueSelectedMapLoad(var State: TMapLoaderControlState);
type
  TMapLoaderLoadTimer = packed record
    Pad0: array[0..387] of Byte;
    Timer: TTimer;
  end;
  PMapLoaderLoadTimer = ^TMapLoaderLoadTimer;
begin
  DATEN.SelectedMapFileName := PMapFileNameRows(TLadenForm(@State).Selector.Items)^
    [TLadenForm(@State).Selector.SelectedIndex] + '.map';
  TForm(PPointerSlot(@MAP.StartFormPtr)^).Hide;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Tag := 1000;
  MAP.PBackgroundStartupModeView(BackgroundFormPtr)^.LoadMapFlag := 1;
  MAP.PBackgroundStartupModeView(BackgroundFormPtr)^.ScenarioModeFlag := 0;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Interval := 1;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Enabled := True;
  CloseMapLoader(State);
end;

{ ADDRESS: MAIN 0x00073b46 }
procedure TLadenForm.InitializeMapLoader;
const
  LoaderUpButtonSizeCheck = 1 div Ord(SizeOf(TLoaderUpButton) = 278);
  LoaderDownButtonSizeCheck = 1 div Ord(SizeOf(TLoaderDownButton) = 278);
  LoaderLoadButtonSizeCheck = 1 div Ord(SizeOf(TLoaderLoadButton) = 278);
  LoaderCancelButtonSizeCheck = 1 div Ord(SizeOf(TLoaderCancelButton) = 278);
begin
  BackgroundBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'datwin2a.bmp');
  PNativeLoaderCancelButton(@CancelButton)^.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  PNativeLoaderLoadButton(@LoadButton)^.Initialize(
    @MAP.SharedButtonBitmaps[2], @MAP.SharedButtonBitmaps[3],
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], 9, 34, 186, 78, 17);
  PNativeLoaderMapList(@Selector)^.Initialize(
    @MAP.SharedButtonBitmaps[4], 9, 10, 15, 24, 46, 96, 108);
  PNativeLoaderDownButton(@DownButton)^.Initialize(
    @MAP.SharedButtonBitmaps[5], @MAP.SharedButtonBitmaps[6], '', 9, 57, 159, 28, 17);
  PNativeLoaderUpButton(@UpButton)^.Initialize(
    @MAP.SharedButtonBitmaps[7], @MAP.SharedButtonBitmaps[8], '', 9, 57, 25, 28, 17);
  MapFileCache.Loaded := False;
  PopulateMapLoaderList(PMapLoaderControlState(Self)^);
  Height := 210;
  Width := 146;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
  Top := Integer(MAP.DisplayHeight) - Height;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
  Bild.Canvas.Draw(0, 0, BackgroundBitmap);
  Selector.Enable(Pointer(Bild));
  if Selector.CanScrollBackward then
    UpButton.Enable(Pointer(Bild));
  if Selector.CanScrollForward then
    DownButton.Enable(Pointer(Bild));
  LoadButton.Enable(Pointer(Bild));
  CancelButton.Enable(Pointer(Bild));
  Bild.Refresh;
  Show;
  BringToFront;
end;

{ ADDRESS: MAIN 0x00073dfa }
procedure CloseMapLoader(var Loader: TMapLoaderControlState);
begin
  TForm(@Loader).Hide;
  TLadenForm(@Loader).BackgroundBitmap.Free;
  TForm(@Loader).Close;
end;

{ ADDRESS: MAIN 0x00073e24 }
procedure TLadenForm.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Selector.HandlePointerEvent(X, Y, Byte(Shift), Pointer(Bild))
     or CancelButton.HandleMouseDown(X, Y, Pointer(Bild))
     or LoadButton.HandleMouseDown(X, Y, Pointer(Bild))
     or DownButton.HandleMouseDown(X, Y, Pointer(Bild))
     or UpButton.HandleMouseDown(X, Y, Pointer(Bild)) then
    Bild.Refresh;

end;

{ ADDRESS: MAIN 0x00073ef5 }
procedure TLadenForm.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if LoadButton.HandleMouseUp(X, Y, Pointer(Bild))
     or CancelButton.HandleMouseUp(X, Y, Pointer(Bild))
     or DownButton.HandleMouseUp(X, Y, Pointer(Bild))
     or UpButton.HandleMouseUp(X, Y, Pointer(Bild)) then
    Bild.Refresh;

end;

{ ADDRESS: MAIN 0x00073f9b }
procedure TLadenForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
