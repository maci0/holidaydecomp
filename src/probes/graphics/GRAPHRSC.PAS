unit GRAPHRSC;
{ Isolated recovered Graphics resource probe, not the production provider.
  Prefix/access views do not allocate native owners or claim their full extents. }
{$F+}
interface
uses WinTypes, WinProcs, Classes, Graphics;
type
  TColorEntry = record Value:LongInt; Name:PChar; end;
const
  Colors: array[0..36] of TColorEntry = (
    (Value:clBlack; Name:'clBlack'),
    (Value:clMaroon; Name:'clMaroon'),
    (Value:clGreen; Name:'clGreen'),
    (Value:clOlive; Name:'clOlive'),
    (Value:clNavy; Name:'clNavy'),
    (Value:clPurple; Name:'clPurple'),
    (Value:clTeal; Name:'clTeal'),
    (Value:clGray; Name:'clGray'),
    (Value:clSilver; Name:'clSilver'),
    (Value:clRed; Name:'clRed'),
    (Value:clLime; Name:'clLime'),
    (Value:clYellow; Name:'clYellow'),
    (Value:clBlue; Name:'clBlue'),
    (Value:clFuchsia; Name:'clFuchsia'),
    (Value:clAqua; Name:'clAqua'),
    (Value:clWhite; Name:'clWhite'),
    (Value:clScrollBar; Name:'clScrollBar'),
    (Value:clBackground; Name:'clBackground'),
    (Value:clActiveCaption; Name:'clActiveCaption'),
    (Value:clInactiveCaption; Name:'clInactiveCaption'),
    (Value:clMenu; Name:'clMenu'),
    (Value:clWindow; Name:'clWindow'),
    (Value:clWindowFrame; Name:'clWindowFrame'),
    (Value:clMenuText; Name:'clMenuText'),
    (Value:clWindowText; Name:'clWindowText'),
    (Value:clCaptionText; Name:'clCaptionText'),
    (Value:clActiveBorder; Name:'clActiveBorder'),
    (Value:clInactiveBorder; Name:'clInactiveBorder'),
    (Value:clAppWorkSpace; Name:'clAppWorkSpace'),
    (Value:clHighlight; Name:'clHighlight'),
    (Value:clHighlightText; Name:'clHighlightText'),
    (Value:clBtnFace; Name:'clBtnFace'),
    (Value:clBtnShadow; Name:'clBtnShadow'),
    (Value:clGrayText; Name:'clGrayText'),
    (Value:clBtnText; Name:'clBtnText'),
    (Value:clInactiveCaptionText; Name:'clInactiveCaptionText'),
    (Value:clBtnHighlight; Name:'clBtnHighlight'));
type
  TCanvasStateFlag = (csHandleValid,csFontValid,csPenValid,csBrushValid);
  TCanvasState = set of TCanvasStateFlag;
  PCanvasStateView = ^TCanvasStateView;
  TCanvasStateView = packed record VMT:Pointer; Handle:HDC; State:TCanvasState; end;
  TResourceCanvasProbe = class(TCanvas)
  public procedure DeselectHandles;
  end;
  PColorResourceView = ^TColorResourceView;
  TColorResourceView = record
    Next:PColorResourceView; RefCount:Integer; Handle:Word; HashCode:Word;
    DataHandle:Word; Color:LongInt;
  end;
  TResourceManagerView = class
    ResList:PColorResourceView;
  end;
var
  CanvasList:TList;
  PenManager,BrushManager:TResourceManagerView;
  StockPen:HPen;
  StockBrush:HBrush;
  StockFont:HFont;
function ColorToRGB(Color:TColor):LongInt;
procedure PaletteChanged;
function ColorToIdent(Color:LongInt;var Ident:string):Boolean;
function IdentToColor(const Ident:string;var Color:LongInt):Boolean;
function MemAlloc(Size:LongInt):Pointer;
implementation
uses SysUtils;
procedure TResourceCanvasProbe.DeselectHandles;
begin
  if (PCanvasStateView(Self)^.Handle<>0) and
    (PCanvasStateView(Self)^.State-[csFontValid,csPenValid,csBrushValid]<>PCanvasStateView(Self)^.State) then
  begin
    SelectObject(PCanvasStateView(Self)^.Handle,StockPen);
    SelectObject(PCanvasStateView(Self)^.Handle,StockBrush);
    SelectObject(PCanvasStateView(Self)^.Handle,StockFont);
    PCanvasStateView(Self)^.State:=PCanvasStateView(Self)^.State-[csFontValid,csPenValid,csBrushValid];
  end;
end;
function ColorToRGB;
begin
  Result:=Color;
  if Color<0 then Result:=GetSysColor(-Color-1);
end;
procedure PaletteChanged;
var I:Integer;
  {$F-}
  procedure ClearColor(Resource:PColorResourceView);
  begin
    while Resource<>nil do
    begin
      with Resource^ do
      if (Handle<>0) and (Color<0) then
      begin
        DeleteObject(Handle);
        Handle:=0;
      end;
      Resource:=Resource^.Next;
    end;
  end;
{$F+}
begin
  for I:=0 to CanvasList.Count-1 do
    TResourceCanvasProbe(CanvasList[I]).DeselectHandles;
  ClearColor(PenManager.ResList);
  ClearColor(BrushManager.ResList);
end;
function ColorToIdent;
var I:Integer;
begin
  Result:=False;
  for I:=Low(Colors) to High(Colors) do
  begin
    if Colors[I].Value=Color then
    begin
      Result:=True;
      Ident:=StrPas(Colors[I].Name);
      Exit;
    end;
  end;
end;
function IdentToColor;
var I:Integer; Buffer:array[0..63]of Char;
begin
  Result:=False;
  StrPLCopy(Buffer,Ident,SizeOf(Buffer)-1);
  for I:=Low(Colors) to High(Colors) do
  begin
    if StrIComp(Colors[I].Name,Buffer)=0 then
    begin
      Result:=True;
      Color:=Colors[I].Value;
      Exit;
    end;
  end;
end;
function MemAlloc;
var Mem:THandle;
begin
  if Size<65535 then GetMem(Result,Size)
  else begin
    Mem:=GlobalAlloc(HeapAllocFlags,Size);
    Result:=GlobalLock(Mem);
  end;
end;
end.
