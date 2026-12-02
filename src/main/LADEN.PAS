unit Laden;
{ Reconstructed scaffold, holiday.exe code segment 7 (16296 bytes).
  This is form unit for TLadenForm; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TLadenForm, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, SEG24, INFOBOXU;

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

procedure PopulateMapLoaderList(var A0: TObs7);
procedure QueueSelectedMapLoad(var State: TObs7);
procedure CloseMapLoader(var A0: TObs7);
procedure Proc7_3E24(A0, A1, A2: Word; A3: Byte; A4, A5: Word; A6: PObs7);
procedure Proc7_3EF5(A0, A1, A2, A3, A4, A5: Word; P: POuter7);
procedure Proc7_3F9B(A0, A1: Word; P: PByte7; A4, A5: Word);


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

uses WinProcs, WinTypes, SCHIRM, ENDE, GFX, MONITOR, OPTIONEN, SCHLUSS, SEG15, UBERMENU, SOUND,
  MAP;

{ ADDRESS: MAIN 0x00073682 }
procedure TLoaderMapList.Activate;
type
  PCheck7 = ^TListSelectionView;
begin
  if HasValidListSelection(PCheck7(@Self)^) then
    QueueSelectedMapLoad(PObs7(LoadGameFormPtr)^);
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
      SEG24.PBitmapControlCallView(@TLadenForm(LoadGameFormPtr).DownButton)^.Enable(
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
      SEG24.PBitmapControlCallView(@TLadenForm(LoadGameFormPtr).UpButton)^.Enable(
        Pointer(TLadenForm(LoadGameFormPtr).Bild));
  end;
end;

{ ADDRESS: MAIN 0x00073817 }
procedure TLoaderCancelButton.Activate;
type
  PControl7 = ^TControl;
begin
  PControl7(@MAP.StartFormPtr)^.Enabled := True;
  CloseMapLoader(PObs7(LoadGameFormPtr)^);
end;

{ ADDRESS: MAIN 0x00073836 }
procedure TLoaderLoadButton.Activate;
type
  PCheck7 = ^TListSelectionView;
begin
  if HasValidListSelection(PCheck7(@PObs7(LoadGameFormPtr)^.Sub180)^) then
    QueueSelectedMapLoad(PObs7(LoadGameFormPtr)^);
end;

{$F-}
{ ADDRESS: MAIN 0x0007385b }
procedure ClearMapFileList;
var
  Next: PTextNode7;
  Head: PTextNode7 absolute MAP.Pad6ED4;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeMem(Head, SizeOf(TTextNode7));
    Head := Next;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0007389d }
procedure PrependMapFileName(A0: string);
var
  Node: PTextNode7;
  Head: PTextNode7 absolute MAP.Pad6ED4;
begin
  GetMem(Node, SizeOf(TTextNode7));
  Node^.Next := Head;
  Node^.Text := A0;
  Head := Node;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0007390d }
function GetMapFileNameAt(Index: Integer): string;
const
  Missing = 'Fehler!!';
var
  I: Integer;
  Node: PTextNode7;
  Head: PTextNode7 absolute MAP.Pad6ED4;
begin
  I := 0;
  Node := Head;
  while (I < Index) and (Node <> nil) do
  begin
    Inc(I);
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
  TMapPath7 = string[145];
  PMapPath7 = ^TMapPath7;
var
  Search: TSearchRec;
  Count: Integer;
  Store: TTextStore7 absolute MAP.Pad6ED4;
begin
  ClearMapFileList;
  Count := 0;
  if FindFirst(PMapPath7(@MAP.TileAnchorA[$2C])^ + '*.map', $3F, Search) = 0 then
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
procedure PopulateMapLoaderList(var A0: TObs7);
var
  I: Integer;
  Store: TTextStore7 absolute MAP.Pad6ED4;
begin
  if not Store.Loaded then
  begin
    ScanMapFiles;
    Store.Loaded := True;
  end;
  with A0.Sub180 do
  begin
    for I := 1 to Store.Count do
      Names^[I] := GetMapFileNameAt(I - 1);
    W1D := Store.Count;
    W1F := 1;
  end;
end;

{ ADDRESS: MAIN 0x00073a95 }
procedure QueueSelectedMapLoad(var State: TObs7);
type
  TLoadTimer7 = packed record
    Pad0: array[0..$183] of Byte;
    Timer: TTimer;
  end;
  PLoadTimer7 = ^TLoadTimer7;
begin
  DATEN.SelectedMapFileName := State.Sub180.Names^[State.Sub180.W1B] + '.map';
  TForm(PPointer7(@MAP.StartFormPtr)^).Hide;
  PLoadTimer7(BackgroundFormPtr)^.Timer.Tag := 1000;
  MAP.PTRec6456(BackgroundFormPtr)^.B190 := 1;
  MAP.PTRec6456(BackgroundFormPtr)^.B191 := 0;
  PLoadTimer7(BackgroundFormPtr)^.Timer.Interval := 1;
  PLoadTimer7(BackgroundFormPtr)^.Timer.Enabled := True;
  CloseMapLoader(State);
end;

{ ADDRESS: MAIN 0x00073b46 }
procedure TLadenForm.InitializeMapLoader;
type
  TDirectory7 = string[247];
  PDirectory7 = ^TDirectory7;
  TLoaderCaptions=array[0..7]of String;PLoaderCaptions=^TLoaderCaptions;
var
  Store: TTextStore7 absolute MAP.Pad6ED4;
begin
  BackgroundBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(PDirectory7(@MAP.G4F98)^ + 'datwin2a.bmp');
  PNativeLoaderCancelButton(@CancelButton)^.Initialize(
    @MAP.ShutdownObjects[0], @MAP.ShutdownObjects[1], '', 9, 0, 0, 16, 16);
  PNativeLoaderLoadButton(@LoadButton)^.Initialize(
    @MAP.ShutdownObjects[2], @MAP.ShutdownObjects[3],
    PLoaderCaptions(GFX.PPtr6(@MAP.Pad734E)^)^[7], 9, 34, 186, 78, 17);
  PNativeLoaderMapList(@Selector)^.Initialize(
    @MAP.ShutdownObjects[4], 9, 10, 15, 24, 46, 96, 108);
  PNativeLoaderDownButton(@DownButton)^.Initialize(
    @MAP.ShutdownObjects[5], @MAP.ShutdownObjects[6], '', 9, 57, 159, 28, 17);
  PNativeLoaderUpButton(@UpButton)^.Initialize(
    @MAP.ShutdownObjects[7], @MAP.ShutdownObjects[8], '', 9, 57, 25, 28, 17);
  Store.Loaded := False;
  PopulateMapLoaderList(PObs7(Self)^);
  Height := 210;
  Width := 146;
  Bild.Height := Height;
  Bild.Width := Width;
  Bild.Top := 0;
  Bild.Left := 0;
  Top := Integer(MAP.W54FE) - Height;
  Left := (Integer(MAP.W54FC) - Width) div 2;
  Bild.Canvas.Draw(0, 0, BackgroundBitmap);
  SEG24.PBitmapControlCallView(@Selector)^.Enable(Pointer(Bild));
  if Selector.CanScrollBackward then
    SEG24.PBitmapControlCallView(@UpButton)^.Enable(Pointer(Bild));
  if Selector.CanScrollForward then
    SEG24.PBitmapControlCallView(@DownButton)^.Enable(Pointer(Bild));
  SEG24.PBitmapControlCallView(@LoadButton)^.Enable(Pointer(Bild));
  SEG24.PBitmapControlCallView(@CancelButton)^.Enable(Pointer(Bild));
  Bild.Refresh;
  Show;
  BringToFront;
end;

{ ADDRESS: MAIN 0x00073dfa }
procedure CloseMapLoader(var A0: TObs7);
type
  PClose7 = ^TClose7;
  TClose7 = packed record
    Pad: array[0..$5F8] of Byte;
    Child: TObject;
  end;
begin
  TForm(@A0).Hide;
  PClose7(@A0)^.Child.Free;
  TForm(@A0).Close;
end;

procedure Proc7_3E24(A0, A1, A2: Word; A3: Byte; A4, A5: Word; A6: PObs7);
begin
  if A6^.Sub180.Disp^.H20(A4, A5, A3, A6^.F17C, @A6^.Sub180)
     or A6^.Items[3].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[3])
     or A6^.Items[2].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[2])
     or A6^.Items[1].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[1])
     or A6^.Items[0].Disp^.H1C(A4, A5, A6^.F17C, @A6^.Items[0]) then
    TControl(A6^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00073e24 }
procedure TLadenForm.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if SEG24.PBitmapListCallView(@Selector)^.HandlePointerEvent(X,Y,Byte(Shift),Pointer(Bild))
     or SEG24.PBitmapButton(@CancelButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or SEG24.PBitmapButton(@LoadButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or SEG24.PBitmapButton(@DownButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or SEG24.PBitmapButton(@UpButton)^.HandleMouseDown(X,Y,Pointer(Bild)) then
    Bild.Refresh;

end;

procedure Proc7_3EF5(A0, A1, A2, A3, A4, A5: Word; P: POuter7);
label Tail, Done;
begin
  if P^.Items[2].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[2]) <> 0 then goto Tail;
  if P^.Items[3].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[3]) <> 0 then goto Tail;
  if P^.Items[1].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[1]) <> 0 then goto Tail;
  if P^.Items[0].Disp^.Handler(A4, A5, P^.F17C, @P^.Items[0]) = 0 then goto Done;
Tail:
  TControl(P^.F17C).Refresh;
Done:
end;

{ ADDRESS: MAIN 0x00073ef5 }
procedure TLadenForm.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if SEG24.PBitmapButton(@LoadButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or SEG24.PBitmapButton(@CancelButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or SEG24.PBitmapButton(@DownButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or SEG24.PBitmapButton(@UpButton)^.HandleMouseUp(X,Y,Pointer(Bild)) then
    Bild.Refresh;

end;

procedure Proc7_3F9B(A0, A1: Word; P: PByte7; A4, A5: Word);
begin
  P^ := 2;
end;

{ ADDRESS: MAIN 0x00073f9b }
procedure TLadenForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
{ Synthetic CallersInit7 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
