unit Laden;
{ Pascal reconstruction of German code segment 7 (16296 bytes).
  Role: form TLadenForm (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE, INFOBOXU;

type
  PMapFileNameNode = ^TMapFileNameNode;
  TMapFileNameNode = packed record
    Text: string[255];
    Next: PMapFileNameNode;
  end;
  TMapFileNameCache = packed record
    Head: PMapFileNameNode;
    Count: Integer;
    Loaded: Boolean;
  end;
  TMapFileNameRows = array[1..255] of string[255];
  PMapFileNameRows = ^TMapFileNameRows;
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
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean; virtual;
  end;

type
  TLadenForm = class(TForm)
    Bild: TImage;
  private
    MapList: TLoaderMapList;
    UpButton: TLoaderUpButton;
    DownButton: TLoaderDownButton;
    LoadButton: TLoaderLoadButton;
    CancelButton: TLoaderCancelButton;
    BackgroundBitmap: Graphics.TBitmap;
  public
    procedure PopulateMapLoaderList;
    procedure QueueSelectedMapLoad;
    { START calls this to open the map loader. }
    procedure InitializeMapLoader;
    procedure CloseMapLoader;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

{$I LADEN.INC}

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, WINTYPES, SCHIRM, ENDE, GFX, MONITOR, WAVEFX, OPTIONEN, SCHLUSS, WORLDOBJ, UBERMENU,
  SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, MONITOR, OPTIONEN, SCHLUSS, WORLDOBJ, UBERMENU, SOUND,
  MAP;
{$ENDIF}

var
  LoadForm: TLadenForm absolute MAP.LoadGameFormPtr;

{ ADDRESS: ENGLISH 0x00082801 }
{ ADDRESS: ERWEITERT 0x00082801 }
{ ADDRESS: MAIN 0x00073682 }
procedure TLoaderMapList.Activate;
begin
  if HasValidSelection then
    LoadForm.QueueSelectedMapLoad;
end;

{ ADDRESS: ENGLISH 0x00082821 }
{ ADDRESS: ERWEITERT 0x00082821 }
{ ADDRESS: MAIN 0x000736a2 }
function TLoaderMapList.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean;
begin
  if inherited HandlePointerEvent(PointerX, PointerY, ShiftState, Image) then
    HandlePointerEvent := True
  else
    HandlePointerEvent := False;
end;

{ ADDRESS: ENGLISH 0x00082854 }
{ ADDRESS: ERWEITERT 0x00082854 }
{ ADDRESS: MAIN 0x000736d5 }
procedure TLoaderUpButton.Activate;
begin
  with LoadForm.MapList do
  begin
    if CanScrollBackward then
    begin
      Dec(FirstVisibleIndex);
      Draw(LoadForm.Bild);
    end;
    if not CanScrollBackward then
      Self.Disable(LoadForm.Bild, LoadForm.BackgroundBitmap);
    if CanScrollForward then
      LoadForm.DownButton.Enable(LoadForm.Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000828f5 }
{ ADDRESS: ERWEITERT 0x000828f5 }
{ ADDRESS: MAIN 0x00073776 }
procedure TLoaderDownButton.Activate;
begin
  with LoadForm.MapList do
  begin
    if CanScrollForward then
    begin
      Inc(FirstVisibleIndex);
      Draw(LoadForm.Bild);
    end;
    if not CanScrollForward then
      Self.Disable(LoadForm.Bild, LoadForm.BackgroundBitmap);
    if CanScrollBackward then
      LoadForm.UpButton.Enable(LoadForm.Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x00082996 }
{ ADDRESS: ERWEITERT 0x00082996 }
{ ADDRESS: MAIN 0x00073817 }
procedure TLoaderCancelButton.Activate;
begin
  TControl(MAP.StartFormPtr).Enabled := True;
  LoadForm.CloseMapLoader;
end;

{ ADDRESS: ENGLISH 0x000829b5 }
{ ADDRESS: ERWEITERT 0x000829b5 }
{ ADDRESS: MAIN 0x00073836 }
procedure TLoaderLoadButton.Activate;
begin
  if LoadForm.MapList.HasValidSelection then
    LoadForm.QueueSelectedMapLoad;
end;

var
{$IFDEF WIN32}
  { The wider cache would overlap the options form pointer. }
  MapFileCache: TMapFileNameCache;
{$ELSE}
  MapFileCache: TMapFileNameCache absolute MAP.MapFileCacheAndOptionsStorage;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x000829da }
{ ADDRESS: ERWEITERT 0x000829da }
{ ADDRESS: MAIN 0x0007385b }
procedure ClearMapFileList;
var
  FollowingNode: PMapFileNameNode;
begin
  while MapFileCache.Head <> nil do
  begin
    FollowingNode := MapFileCache.Head^.Next;
    FreeMem(MapFileCache.Head, SizeOf(TMapFileNameNode));
    MapFileCache.Head := FollowingNode;
  end;
end;

{ ADDRESS: ENGLISH 0x00082a1c }
{ ADDRESS: ERWEITERT 0x00082a1c }
{ ADDRESS: MAIN 0x0007389d }
procedure PrependMapFileName(FileName: string);
var
  FileNameNode: PMapFileNameNode;
begin
  GetMem(FileNameNode, SizeOf(TMapFileNameNode));
  FileNameNode^.Next := MapFileCache.Head;
  FileNameNode^.Text := FileName;
  MapFileCache.Head := FileNameNode;
end;

{ ADDRESS: ENGLISH 0x00082a8c }
{ ADDRESS: ERWEITERT 0x00082a8c }
{ ADDRESS: MAIN 0x0007390d }
function GetMapFileNameAt(FileIndex: Integer): string;
const
  Missing = 'Fehler!!';
var
  NodeIndex: Integer;
  Node: PMapFileNameNode;
begin
  NodeIndex := 0;
  Node := MapFileCache.Head;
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

{ ADDRESS: ENGLISH 0x00082b02 }
{ ADDRESS: ERWEITERT 0x00082b02 }
{ ADDRESS: MAIN 0x00073983 }
procedure ScanMapFiles;
var
  Search: TSearchRec;
  MapFileCount: Integer;
begin
  ClearMapFileList;
  MapFileCount := 0;
  if FindFirst(MAP.MapScenarioSoundPaths.MapDirectory + '*.map', faAnyFile, Search) = 0 then
  begin
    Delete(Search.Name, Length(Search.Name) - 3, 4);
    PrependMapFileName(Search.Name);
    MapFileCount := 1;
    while FindNext(Search) = 0 do
    begin
      Delete(Search.Name, Length(Search.Name) - 3, 4);
      PrependMapFileName(Search.Name);
      Inc(MapFileCount);
    end;
  end;
  MapFileCache.Count := MapFileCount;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00082b92 }
{ ADDRESS: ERWEITERT 0x00082b92 }
{ ADDRESS: MAIN 0x00073a13 }
procedure TLadenForm.PopulateMapLoaderList;
var
  RowIndex: Integer;
begin
  if not MapFileCache.Loaded then
  begin
    ScanMapFiles;
    MapFileCache.Loaded := True;
  end;
  with MapList do
  begin
    for RowIndex := 1 to MapFileCache.Count do
      PMapFileNameRows(Items)^[RowIndex] := GetMapFileNameAt(RowIndex - 1);
    ItemCount := MapFileCache.Count;
    FirstVisibleIndex := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x00082c14 }
{ ADDRESS: ERWEITERT 0x00082c14 }
{ ADDRESS: MAIN 0x00073a95 }
procedure TLadenForm.QueueSelectedMapLoad;
type
  TMapLoaderLoadTimer = packed record
    FormAndLeadingControls: array[1..VclFormBytes + 8] of Byte;
    Timer: TTimer;
  end;
  PMapLoaderLoadTimer = ^TMapLoaderLoadTimer;
begin
  DATEN.SelectedMapFileName :=
    PMapFileNameRows(MapList.Items)^[MapList.SelectedIndex] + '.map';
  TForm(MAP.StartFormPtr).Hide;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Tag := DATEN.StartupStageFinishStartMenu;
  MAP.PBackgroundStartupModeView(BackgroundFormPtr)^.LoadMapFlag := 1;
  MAP.PBackgroundStartupModeView(BackgroundFormPtr)^.ScenarioModeFlag := 0;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Interval := 1;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Enabled := True;
  CloseMapLoader;
end;

{ ADDRESS: ENGLISH 0x00082cc5 }
{ ADDRESS: ERWEITERT 0x00082cc5 }
{ ADDRESS: MAIN 0x00073b46 }
procedure TLadenForm.InitializeMapLoader;
const
  LoaderUpButtonSizeCheck = 1 div Ord(SizeOf(TLoaderUpButton) = ControlButtonBytes);
  LoaderDownButtonSizeCheck = 1 div Ord(SizeOf(TLoaderDownButton) = ControlButtonBytes);
  LoaderLoadButtonSizeCheck = 1 div Ord(SizeOf(TLoaderLoadButton) = ControlButtonBytes);
  LoaderCancelButtonSizeCheck = 1 div Ord(SizeOf(TLoaderCancelButton) = ControlButtonBytes);
begin
  BackgroundBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'datwin2a.bmp');
  PNativeLoaderCancelButton(@CancelButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  PNativeLoaderLoadButton(@LoadButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapButton], @MAP.SharedButtonBitmaps[MAP.SharedBitmapButtonPressed],
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionLoad], GFX.FontBody, 34, 186, 78, 17);
  PNativeLoaderMapList(@MapList)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapList], GFX.FontBody, 10, 15, 24, 46, 96, 108);
  PNativeLoaderDownButton(@DownButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDown],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDownPressed], '', GFX.FontBody, 57, 159, 28, 17);
  PNativeLoaderUpButton(@UpButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUp],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUpPressed], '', GFX.FontBody, 57, 25, 28, 17);
  MapFileCache.Loaded := False;
  PopulateMapLoaderList;
  Height := 210;
  Width := 146;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
{$IFDEF PLUS}
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
{$ELSE}
  Top := Integer(MAP.DisplayHeight) - Height;
{$ENDIF}
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
{$IFDEF PLUS}
  PrepareScaledBitmap(Bild);
  ScalePanel(Self, Bild);
  LogicalCanvas(Bild).Draw(0, 0, BackgroundBitmap);
{$ELSE}
  Bild.Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
  MapList.Enable(Bild);
  if MapList.CanScrollBackward then
    UpButton.Enable(Bild);
  if MapList.CanScrollForward then
    DownButton.Enable(Bild);
  LoadButton.Enable(Bild);
  CancelButton.Enable(Bild);
  Bild.Refresh;
  Show;
  BringToFront;
end;

{ ADDRESS: ENGLISH 0x00082f79 }
{ ADDRESS: ERWEITERT 0x00082f79 }
{ ADDRESS: MAIN 0x00073dfa }
procedure TLadenForm.CloseMapLoader;
begin
  Hide;
  BackgroundBitmap.Free;
  Close;
end;

{ ADDRESS: ENGLISH 0x00082fa3 }
{ ADDRESS: ERWEITERT 0x00082fa3 }
{ ADDRESS: MAIN 0x00073e24 }
procedure TLadenForm.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if MapList.HandlePointerEvent(X, Y, Byte(Shift), Bild) or
    CancelButton.HandleMouseDown(X, Y, Bild) or LoadButton.HandleMouseDown(X, Y, Bild) or
    DownButton.HandleMouseDown(X, Y, Bild) or UpButton.HandleMouseDown(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00083074 }
{ ADDRESS: ERWEITERT 0x00083074 }
{ ADDRESS: MAIN 0x00073ef5 }
procedure TLadenForm.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if LoadButton.HandleMouseUp(X, Y, Bild) or CancelButton.HandleMouseUp(X, Y, Bild) or
    DownButton.HandleMouseUp(X, Y, Bild) or UpButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x0008311a }
{ ADDRESS: ERWEITERT 0x0008311a }
{ ADDRESS: MAIN 0x00073f9b }
procedure TLadenForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
