unit FLAT;
{ The launcher's buttons, frames and font, in the colors of the state machine atlas (tools/fsm-atlas). }

interface

uses Windows, Messages, Classes, Graphics, Controls, Forms, StdCtrls;

const
  clBack = TColor($2B2005);
  clStrip = TColor($372A08);
  clPanel = TColor($42330C);
  clHover = TColor($564413);
  clLine = TColor($5A4818);
  clEdge = TColor($806F2F);
  clText = TColor($DEF4FF);
  clSoft = TColor($E4E6CF);
  clMuted = TColor($B6B58D);
  clOff = TColor($908C6C);
  clGold = TColor($3CBFFF);
  clGoldLight = TColor($7EDCFF);
  clGoldInk = TColor($302406);
  clChosen = TColor($2E392D);

type
  TFlatKind = (fkPlain, fkPrimary, fkTab, fkChoice, fkCheck, fkDrop);
  TFlat = class(TCustomControl)
  private
    FHover, FChecked: Boolean;
    procedure SetChecked(Value: Boolean);
    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure CMDialogKey(var Msg: TCMDialogKey); message CM_DIALOGKEY;
    procedure CMRepaint(var Msg: TMessage); message CM_TEXTCHANGED;
    procedure CMEnabled(var Msg: TMessage); message CM_ENABLEDCHANGED;
    procedure WMSetFocus(var Msg: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Msg: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure Paint; override;
  public
    Kind: TFlatKind;
    constructor Create(AOwner: TComponent); override;
    property Checked: Boolean read FChecked write SetChecked;
    property Caption;
    property Font;
    property OnClick;
  end;
  { A rounded field around an edit or a list, gold while that has the focus. }
  TFrameBox = class(TCustomControl)
  private
    procedure CMFocusChanged(var Msg: TCMFocusChanged); message CM_FOCUSCHANGED;
  protected
    procedure Paint; override;
  end;
  { Its frame shows the focus, so Windows' dotted rectangle stays away. }
  TPlainList = class(TListBox)
  private
    procedure CNDrawItem(var Msg: TWMDrawItem); message CN_DRAWITEM;
  end;
  TProgress = class(TGraphicControl)
  private
    FPercent: Integer;
    procedure SetPercent(Value: Integer);
  protected
    procedure Paint; override;
  public
    property Percent: Integer read FPercent write SetPercent;
  end;

{ A font height that does not depend on the screen's dots per inch, as the window does not either. }
function FontHeight(Points: Integer): Integer;
{ Registers the font inside the program and returns its name, or '' if Windows refuses it. }
function LoadFont: string;

implementation

uses SysUtils;

function AddFontMemResourceEx(Data: Pointer; Size: DWORD; Reserved: Pointer; var Count: DWORD): THandle; stdcall;
  external 'gdi32.dll';

function FontHeight(Points: Integer): Integer;
begin
  Result := -MulDiv(Points, 96, 72);
end;

var
  { The focus frame is drawn once the keyboard is used. }
  Keyboard: Boolean;

function LoadFont: string;
const
  Resources: array[0..1] of string = ('SANS', 'SANSBOLD');
var
  I: Integer;
  Count: DWORD;
  Stream: TResourceStream;
begin
  Result := 'Holiday Sans';
  for I := Low(Resources) to High(Resources) do
  begin
    Stream := TResourceStream.Create(HInstance, Resources[I], RT_RCDATA);
    try
      if AddFontMemResourceEx(Stream.Memory, Stream.Size, nil, Count) = 0 then Result := '';
    finally
      Stream.Free;
    end;
  end;
end;

type
  TDots = array[0..MaxInt div 4 - 1] of TRGBTriple;
  PDots = ^TDots;

const
  { GDI has no smooth edges: shapes are drawn this many times larger and averaged. }
  Fine = 4;

procedure Shrink(Large: TBitmap; Target: TCanvas; Width, Height: Integer);
var
  Small: TBitmap;
  X, Y, I, J, Red, Green, Blue: Integer;
  Rows: array[0..Fine - 1] of PDots;
  Row: PDots;
begin
  Small := TBitmap.Create;
  try
    Small.PixelFormat := pf24bit;
    Small.Width := Width;
    Small.Height := Height;
    for Y := 0 to Height - 1 do
    begin
      for J := 0 to Fine - 1 do Rows[J] := Large.ScanLine[Y * Fine + J];
      Row := Small.ScanLine[Y];
      for X := 0 to Width - 1 do
      begin
        Red := 0;
        Green := 0;
        Blue := 0;
        for J := 0 to Fine - 1 do
          for I := X * Fine to X * Fine + Fine - 1 do
          begin
            Inc(Red, Rows[J]^[I].rgbtRed);
            Inc(Green, Rows[J]^[I].rgbtGreen);
            Inc(Blue, Rows[J]^[I].rgbtBlue);
          end;
        Row^[X].rgbtRed := Red div (Fine * Fine);
        Row^[X].rgbtGreen := Green div (Fine * Fine);
        Row^[X].rgbtBlue := Blue div (Fine * Fine);
      end;
    end;
    Target.Draw(0, 0, Small);
  finally
    Small.Free;
  end;
end;

function NewLarge(Width, Height: Integer; Back: TColor): TBitmap;
begin
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.Width := Width * Fine;
  Result.Height := Height * Fine;
  Result.Canvas.Brush.Color := Back;
  Result.Canvas.FillRect(Rect(0, 0, Result.Width, Result.Height));
end;

{ A filled shape with a border one pixel wide after shrinking. }
procedure Rounded(Canvas: TCanvas; X, Y, W, H, Radius: Integer; Fill, Edge: TColor);
begin
  Canvas.Pen.Style := psClear;
  Canvas.Brush.Color := Edge;
  Canvas.RoundRect(X * Fine, Y * Fine, (X + W) * Fine + 1, (Y + H) * Fine + 1, 2 * Radius * Fine, 2 * Radius * Fine);
  Canvas.Brush.Color := Fill;
  Canvas.RoundRect((X + 1) * Fine, (Y + 1) * Fine, (X + W - 1) * Fine + 1, (Y + H - 1) * Fine + 1,
    2 * (Radius - 1) * Fine, 2 * (Radius - 1) * Fine);
end;

constructor TFlat.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csDoubleClicks] + [csOpaque];
  DoubleBuffered := True;
  TabStop := True;
end;

procedure TFlat.SetChecked(Value: Boolean);
begin
  if Value = FChecked then Exit;
  FChecked := Value;
  Invalidate;
end;

procedure TFlat.CMMouseEnter(var Msg: TMessage);
begin
  FHover := True;
  Invalidate;
end;

procedure TFlat.CMMouseLeave(var Msg: TMessage);
begin
  FHover := False;
  Invalidate;
end;

procedure TFlat.CMDialogKey(var Msg: TCMDialogKey);
begin
  Keyboard := True;
  if Focused and (Msg.CharCode = VK_RETURN) then
  begin
    Msg.Result := 1;
    Click;
  end
  else inherited;
end;

procedure TFlat.CMRepaint(var Msg: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFlat.CMEnabled(var Msg: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFlat.WMSetFocus(var Msg: TWMSetFocus);
begin
  inherited;
  Invalidate;
end;

procedure TFlat.WMKillFocus(var Msg: TWMKillFocus);
begin
  inherited;
  Invalidate;
end;

procedure TFlat.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if Key = VK_SPACE then Click;
end;

procedure TFlat.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Keyboard := False;
  if CanFocus then SetFocus;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TFlat.Paint;
const
  BoxSize = 16;
  Corner = 7;
var
  Area: TRect;
  Fill, Edge, Ink, Back: TColor;
  Align, Middle, Radius: Integer;
  Large: TBitmap;
  Ring: Boolean;
begin
  Area := ClientRect;
  Back := clBack;
  Fill := clHover;
  Edge := clEdge;
  Ink := clText;
  Radius := Corner;
  Middle := Height div 2;
  case Kind of
    fkPrimary:
      begin
        Fill := clGold;
        if FHover then Fill := clGoldLight;
        Edge := Fill;
        Ink := clGoldInk;
        Radius := Middle;
      end;
    fkTab:
      begin
        Back := clStrip;
        if FChecked then Ink := clGoldLight else if not FHover then Ink := clMuted;
      end;
  else
    if FHover then
    begin
      Edge := clGold;
      Ink := clGoldLight;
    end;
    if Kind in [fkChoice, fkDrop] then Fill := clPanel;
    if (Kind = fkChoice) and FChecked then
    begin
      Fill := clChosen;
      Edge := clGold;
      Ink := clGoldLight;
    end;
  end;
  if not Enabled then
  begin
    if not ((Kind = fkChoice) and FChecked) then
    begin
      Fill := Back;
      Edge := clLine;
    end;
    Ink := clOff;
  end;
  Ring := Focused and Keyboard;
  if Ring then if Kind = fkPrimary then Edge := clText else Edge := clGoldLight;
  Large := NewLarge(Width, Height, Back);
  try
    case Kind of
      fkTab:
        begin
          if Ring then Rounded(Large.Canvas, 2, 4, Width - 4, Height - 10, Corner, Back, Edge);
          if FChecked then Rounded(Large.Canvas, 12, Height - 3, Width - 24, 5, 2, clGold, clGold);
        end;
      fkCheck:
        begin
          Fill := clPanel;
          if FChecked and Enabled then Fill := clGold;
          if FChecked and not Ring then Edge := Fill;
          Rounded(Large.Canvas, 1, Middle - BoxSize div 2, BoxSize, BoxSize, 4, Fill, Edge);
          if FChecked then
          begin
            Large.Canvas.Pen.Style := psSolid;
            Large.Canvas.Pen.Color := clGoldInk;
            Large.Canvas.Pen.Width := 2 * Fine;
            Large.Canvas.PolyLine([Point(5 * Fine, Middle * Fine), Point(8 * Fine, (Middle + 3) * Fine),
              Point(13 * Fine, (Middle - 3) * Fine)]);
          end;
        end;
    else
      Rounded(Large.Canvas, 0, 0, Width, Height, Radius, Fill, Edge);
    end;
    if Kind = fkDrop then
    begin
      Large.Canvas.Pen.Style := psSolid;
      if Enabled then Large.Canvas.Pen.Color := clGold else Large.Canvas.Pen.Color := clOff;
      Large.Canvas.Pen.Width := 2 * Fine;
      Large.Canvas.PolyLine([Point((Width - 21) * Fine, (Middle - 2) * Fine), Point((Width - 17) * Fine, (Middle + 2) * Fine),
        Point((Width - 13) * Fine, (Middle - 2) * Fine)]);
    end;
    Shrink(Large, Canvas, Width, Height);
  finally
    Large.Free;
  end;
  Align := DT_CENTER;
  if Kind = fkCheck then
  begin
    Align := DT_LEFT;
    Area.Left := BoxSize + 9;
  end
  else if Kind = fkDrop then
  begin
    Align := DT_LEFT;
    Inc(Area.Left, 12);
    Dec(Area.Right, 28);
  end;
  Canvas.Font := Font;
  Canvas.Font.Color := Ink;
  Canvas.Brush.Style := bsClear;
  DrawText(Canvas.Handle, PChar(Caption), -1, Area,
    Align or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  Canvas.Brush.Style := bsSolid;
end;

procedure TPlainList.CNDrawItem(var Msg: TWMDrawItem);
begin
  Msg.DrawItemStruct^.itemState := Msg.DrawItemStruct^.itemState and not ODS_FOCUS;
  inherited;
end;

procedure TFrameBox.CMFocusChanged(var Msg: TCMFocusChanged);
begin
  inherited;
  Invalidate;
end;

procedure TFrameBox.Paint;
var
  Large: TBitmap;
  Edge: TColor;
begin
  Edge := clLine;
  if (ControlCount > 0) and (Controls[0] is TWinControl) and TWinControl(Controls[0]).Focused then Edge := clGold;
  Large := NewLarge(Width, Height, clBack);
  try
    Rounded(Large.Canvas, 0, 0, Width, Height, 7, clPanel, Edge);
    Shrink(Large, Canvas, Width, Height);
  finally
    Large.Free;
  end;
end;

procedure TProgress.SetPercent(Value: Integer);
begin
  if Value = FPercent then Exit;
  FPercent := Value;
  Repaint;
end;

procedure TProgress.Paint;
begin
  Canvas.Brush.Color := clPanel;
  Canvas.FillRect(ClientRect);
  Canvas.Brush.Color := clGold;
  Canvas.FillRect(Rect(0, 0, Width * FPercent div 100, Height));
end;

end.
