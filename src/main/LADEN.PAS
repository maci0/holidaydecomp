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
    function HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean; virtual;
  end;

procedure PopulateMapLoaderList(var Loader: TMapLoaderControlState);
procedure QueueSelectedMapLoad(var State: TMapLoaderControlState);
procedure CloseMapLoader(var Loader: TMapLoaderControlState);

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
    { START calls this to open the map loader. }
    procedure InitializeMapLoader;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

{$I LADEN.INC}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, WINTYPES, SCHIRM, ENDE, GFX, MONITOR, WAVEFX, OPTIONEN, SCHLUSS, WORLDOBJ, UBERMENU,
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
function TLoaderMapList.HandlePointerEvent(PointerX, PointerY: Word; ShiftState: Byte; Image: Pointer): Boolean;
begin
  if inherited HandlePointerEvent(PointerX, PointerY, ShiftState, Image) then
    HandlePointerEvent := True
  else
    HandlePointerEvent := False;
end;

{ ADDRESS: MAIN 0x000736d5 }
procedure TLoaderUpButton.Activate;
begin
  with TLadenForm(LoadGameFormPtr).MapList do
  begin
    if CanScrollBackward then
    begin
      Dec(FirstVisibleIndex);
      Draw(TLadenForm(LoadGameFormPtr).Bild);
    end;
    if not CanScrollBackward then
      Self.Disable(TLadenForm(LoadGameFormPtr).Bild, TLadenForm(LoadGameFormPtr).BackgroundBitmap);
    if CanScrollForward then
      TLadenForm(LoadGameFormPtr).DownButton.Enable(TLadenForm(LoadGameFormPtr).Bild);
  end;
end;

{ ADDRESS: MAIN 0x00073776 }
procedure TLoaderDownButton.Activate;
begin
  with TLadenForm(LoadGameFormPtr).MapList do
  begin
    if CanScrollForward then
    begin
      Inc(FirstVisibleIndex);
      Draw(TLadenForm(LoadGameFormPtr).Bild);
    end;
    if not CanScrollForward then
      Self.Disable(TLadenForm(LoadGameFormPtr).Bild, TLadenForm(LoadGameFormPtr).BackgroundBitmap);
    if CanScrollBackward then
      TLadenForm(LoadGameFormPtr).UpButton.Enable(TLadenForm(LoadGameFormPtr).Bild);
  end;
end;

{ ADDRESS: MAIN 0x00073817 }
procedure TLoaderCancelButton.Activate;
begin
  TControl(MAP.StartFormPtr).Enabled := True;
  CloseMapLoader(PMapLoaderControlState(LoadGameFormPtr)^);
end;

{ ADDRESS: MAIN 0x00073836 }
procedure TLoaderLoadButton.Activate;
begin
  if HasValidListSelection(PMapListSelectionView(@TLadenForm(LoadGameFormPtr).MapList)^) then
    QueueSelectedMapLoad(PMapLoaderControlState(LoadGameFormPtr)^);
end;

var
{$IFDEF HD_WIN32}
  { The wider cache would overlap the options form pointer. }
  MapFileCache: TMapFileNameCache;
{$ELSE}
  MapFileCache: TMapFileNameCache absolute MAP.MapFileCacheAndOptionsStorage;
{$ENDIF}

{$F-}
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
  with TLadenForm(@Loader).MapList do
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
    FormAndLeadingControls: array[1..VclFormBytes + 8] of Byte;
    Timer: TTimer;
  end;
  PMapLoaderLoadTimer = ^TMapLoaderLoadTimer;
begin
  DATEN.SelectedMapFileName :=
    PMapFileNameRows(TLadenForm(@State).MapList.Items)^[TLadenForm(@State).MapList.SelectedIndex] + '.map';
  TForm(MAP.StartFormPtr).Hide;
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
  ButtonBytes = 278 + ControlExtraBytes;
  LoaderUpButtonSizeCheck = 1 div Ord(SizeOf(TLoaderUpButton) = ButtonBytes);
  LoaderDownButtonSizeCheck = 1 div Ord(SizeOf(TLoaderDownButton) = ButtonBytes);
  LoaderLoadButtonSizeCheck = 1 div Ord(SizeOf(TLoaderLoadButton) = ButtonBytes);
  LoaderCancelButtonSizeCheck = 1 div Ord(SizeOf(TLoaderCancelButton) = ButtonBytes);
begin
  BackgroundBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'datwin2a.bmp');
  PNativeLoaderCancelButton(@CancelButton)^.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  PNativeLoaderLoadButton(@LoadButton)^.Initialize(
    @MAP.SharedButtonBitmaps[2], @MAP.SharedButtonBitmaps[3],
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], 9, 34, 186, 78, 17);
  PNativeLoaderMapList(@MapList)^.Initialize(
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
{$IFDEF HD}
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
{$ELSE}
  Top := Integer(MAP.DisplayHeight) - Height;
{$ENDIF}
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
{$IFDEF HD}
  PrepareScaledBitmap(Bild);
  ScalePanel(Self, Bild);
{$IFDEF HD_WIN32}
  OwnPanel(Self);
{$ENDIF}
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
  if MapList.HandlePointerEvent(X, Y, Byte(Shift), Bild) or
    CancelButton.HandleMouseDown(X, Y, Bild) or LoadButton.HandleMouseDown(X, Y, Bild) or
    DownButton.HandleMouseDown(X, Y, Bild) or UpButton.HandleMouseDown(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00073ef5 }
procedure TLadenForm.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if LoadButton.HandleMouseUp(X, Y, Bild) or CancelButton.HandleMouseUp(X, Y, Bild) or
    DownButton.HandleMouseUp(X, Y, Bild) or UpButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00073f9b }
procedure TLadenForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
