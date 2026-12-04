unit Laden;
{ Reconstructed Pascal unit for German code segment 7 (16296 bytes).
  Role: form TLadenForm (component count 1).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE, INFOBOXU;

type
  TLoaderUpButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderDownButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderCancelButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderLoadButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderMapList = object(DATEN.TListCallbacks)
    procedure Activate;virtual;
    function HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean;virtual;
  end;

procedure PopulateMapLoaderList(var Loader: TMapLoaderControlState);
procedure QueueSelectedMapLoad(var State: TMapLoaderControlState);
procedure CloseMapLoader(var Loader: TMapLoaderControlState);


type
  TLadenForm = class(TForm)
    Bild: TImage;
  private
    Selector: TLoaderMapList;
    UpButton, DownButton, LoadButton, CancelButton: array[0..$115] of Byte;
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


{ ADDRESS: MAIN 0x00073682 }
procedure TLoaderMapList.Activate;
type
  PMapListSelectionView = ^TListSelectionView;
begin
  if HasValidListSelection(PMapListSelectionView(@Self)^) then
    QueueSelectedMapLoad(PMapLoaderControlState(LoadGameFormPtr)^);
end;

{ ADDRESS: MAIN 0x000736a2 }
function TLoaderMapList.HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean;
begin
  if inherited HandlePointerEvent(PointerX,PointerY,ShiftState,C) then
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
      UIBASE.PBitmapControlCallView(@TLadenForm(LoadGameFormPtr).DownButton)^.Enable(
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
      UIBASE.PBitmapControlCallView(@TLadenForm(LoadGameFormPtr).UpButton)^.Enable(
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
type
  PMapListSelectionView = ^TListSelectionView;
begin
  if HasValidListSelection(PMapListSelectionView(@PMapLoaderControlState(LoadGameFormPtr)^.MapList)^) then
    QueueSelectedMapLoad(PMapLoaderControlState(LoadGameFormPtr)^);
end;

{$F-}
{ ADDRESS: MAIN 0x0007385b }
procedure ClearMapFileList;
var
  FollowingNode: PMapFileNameNode;
  Head: PMapFileNameNode absolute MAP.MapFileCacheAndOptionsStorage;
begin
  while Head <> nil do
  begin
    FollowingNode := Head^.Next;
    FreeMem(Head, SizeOf(TMapFileNameNode));
    Head := FollowingNode;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0007389d }
procedure PrependMapFileName(FileName: string);
var
  FileNameNode: PMapFileNameNode;
  Head: PMapFileNameNode absolute MAP.MapFileCacheAndOptionsStorage;
begin
  GetMem(FileNameNode, SizeOf(TMapFileNameNode));
  FileNameNode^.Next := Head;
  FileNameNode^.Text := FileName;
  Head := FileNameNode;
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
  Head: PMapFileNameNode absolute MAP.MapFileCacheAndOptionsStorage;
begin
  NodeIndex := 0;
  Node := Head;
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
  Store: TMapFileNameCache absolute MAP.MapFileCacheAndOptionsStorage;
begin
  ClearMapFileList;
  Count := 0;
  if FindFirst(PMapLoaderMapPath(@MAP.MapScenarioSoundPaths.MapDirectory)^ + '*.map', $3F, Search) = 0 then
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
  Store.Count := Count;
end;
{$F+}

{ ADDRESS: MAIN 0x00073a13 }
procedure PopulateMapLoaderList(var Loader: TMapLoaderControlState);
var
  RowIndex: Integer;
  Store: TMapFileNameCache absolute MAP.MapFileCacheAndOptionsStorage;
begin
  if not Store.Loaded then
  begin
    ScanMapFiles;
    Store.Loaded := True;
  end;
  with Loader.MapList do
  begin
    for RowIndex := 1 to Store.Count do
      FileNames^[RowIndex] := GetMapFileNameAt(RowIndex - 1);
    ItemCount := Store.Count;
    FirstVisibleIndex := 1;
  end;
end;

{ ADDRESS: MAIN 0x00073a95 }
procedure QueueSelectedMapLoad(var State: TMapLoaderControlState);
type
  TMapLoaderLoadTimer = packed record
    Pad0: array[0..$183] of Byte;
    Timer: TTimer;
  end;
  PMapLoaderLoadTimer = ^TMapLoaderLoadTimer;
begin
  DATEN.SelectedMapFileName := State.MapList.FileNames^[State.MapList.SelectedIndex] + '.map';
  TForm(PPointerSlot(@MAP.StartFormPtr)^).Hide;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Tag := 1000;
  MAP.PBackgroundLoadProgressView(BackgroundFormPtr)^.LoadProgressRequested := 1;
  MAP.PBackgroundLoadProgressView(BackgroundFormPtr)^.UnresolvedByteAfterLoadProgress := 0;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Interval := 1;
  PMapLoaderLoadTimer(BackgroundFormPtr)^.Timer.Enabled := True;
  CloseMapLoader(State);
end;

{ ADDRESS: MAIN 0x00073b46 }
procedure TLadenForm.InitializeMapLoader;
type
  TAssetDirectoryPath = string[247];
  PAssetDirectoryPath = ^TAssetDirectoryPath;
  TLoaderCaptions=array[0..7]of String;PLoaderCaptions=^TLoaderCaptions;
var
  Store: TMapFileNameCache absolute MAP.MapFileCacheAndOptionsStorage;
begin
  BackgroundBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'datwin2a.bmp');
  PNativeLoaderCancelButton(@CancelButton)^.Initialize(
    @MAP.ShutdownObjects[0], @MAP.ShutdownObjects[1], '', 9, 0, 0, 16, 16);
  PNativeLoaderLoadButton(@LoadButton)^.Initialize(
    @MAP.ShutdownObjects[2], @MAP.ShutdownObjects[3],
    PLoaderCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[7], 9, 34, 186, 78, 17);
  PNativeLoaderMapList(@Selector)^.Initialize(
    @MAP.ShutdownObjects[4], 9, 10, 15, 24, 46, 96, 108);
  PNativeLoaderDownButton(@DownButton)^.Initialize(
    @MAP.ShutdownObjects[5], @MAP.ShutdownObjects[6], '', 9, 57, 159, 28, 17);
  PNativeLoaderUpButton(@UpButton)^.Initialize(
    @MAP.ShutdownObjects[7], @MAP.ShutdownObjects[8], '', 9, 57, 25, 28, 17);
  Store.Loaded := False;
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
  UIBASE.PBitmapControlCallView(@Selector)^.Enable(Pointer(Bild));
  if Selector.CanScrollBackward then
    UIBASE.PBitmapControlCallView(@UpButton)^.Enable(Pointer(Bild));
  if Selector.CanScrollForward then
    UIBASE.PBitmapControlCallView(@DownButton)^.Enable(Pointer(Bild));
  UIBASE.PBitmapControlCallView(@LoadButton)^.Enable(Pointer(Bild));
  UIBASE.PBitmapControlCallView(@CancelButton)^.Enable(Pointer(Bild));
  Bild.Refresh;
  Show;
  BringToFront;
end;

{ ADDRESS: MAIN 0x00073dfa }
procedure CloseMapLoader(var Loader: TMapLoaderControlState);
type
  PMapLoaderBitmapView = ^TMapLoaderBitmapView;
  TMapLoaderBitmapView = packed record
    Pad: array[0..$5F8] of Byte;
    BackgroundBitmapObject: TObject;
  end;
begin
  TForm(@Loader).Hide;
  PMapLoaderBitmapView(@Loader)^.BackgroundBitmapObject.Free;
  TForm(@Loader).Close;
end;

{ ADDRESS: MAIN 0x00073e24 }
procedure TLadenForm.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if UIBASE.PBitmapListCallView(@Selector)^.HandlePointerEvent(X,Y,Byte(Shift),Pointer(Bild))
     or UIBASE.PBitmapButton(@CancelButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@LoadButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@DownButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@UpButton)^.HandleMouseDown(X,Y,Pointer(Bild)) then
    Bild.Refresh;

end;

{ ADDRESS: MAIN 0x00073ef5 }
procedure TLadenForm.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if UIBASE.PBitmapButton(@LoadButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@CancelButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@DownButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@UpButton)^.HandleMouseUp(X,Y,Pointer(Bild)) then
    Bild.Refresh;

end;

{ ADDRESS: MAIN 0x00073f9b }
procedure TLadenForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
