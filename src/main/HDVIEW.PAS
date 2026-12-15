unit HDVIEW;
{ Keep physical pixels out of the native control tables. }
interface
uses {$IFDEF HD_WIN32}Windows{$ELSE}WinTypes{$ENDIF},
  Classes, Controls, Forms, ExtCtrls, Graphics;

var
  WindowWidth, WindowHeight, UIScale: Integer;
  SkipIntro, FixTerrainMasks: Boolean;
{$IFDEF MULTIPLAYER}
  LanJoinAddress: string[15];
{$ENDIF}

function ReadLaunchOptions: Byte;
procedure FitStrip(Strip: Graphics.TBitmap; W, L, R: Integer);
procedure ScaleChild(Image: TImage);
procedure RaiseGamePanel(Panel: TForm; Main: TControl);
procedure ScaleImage(Image: TImage);
procedure ScalePanel(Window: TForm; Image: TImage);
{$IFDEF HD}
function LogicalCanvas(Image: TImage): TCanvas;
function BitmapScale(Image: TImage): Integer;
procedure PrepareScaledBitmap(Image: TImage);
{$ENDIF}

{$IFDEF HD_WIN32}
procedure WriteSavedPoint(var Stream: file; const Point: TPoint);
procedure ReadSavedPoint(var Stream: file; var Point: TPoint);
{$ENDIF}

implementation
uses SysUtils{$IFNDEF HD_WIN32}, WinProcs{$ENDIF}{$IFDEF MULTIPLAYER}, DATEN{$ENDIF};

{$IFDEF HD_WIN32}
{ Save files store signed 16-bit coordinates. Keep the caller's pending I/O error. }
{$I-}
procedure WriteSavedPoint(var Stream: file; const Point: TPoint);
begin
  BlockWrite(Stream, Point.X, 2);
  BlockWrite(Stream, Point.Y, 2);
end;

procedure ReadSavedPoint(var Stream: file; var Point: TPoint);
begin
  BlockRead(Stream, Point.X, 2);
  BlockRead(Stream, Point.Y, 2);
  Point.X := SmallInt(Point.X);
  Point.Y := SmallInt(Point.Y);
end;
{$I+}
{$ENDIF}

function ReadLaunchOptions: Byte;
const
  GameTitle = 'Holiday Island'{$IFDEF HD} + ' HD'{$ENDIF}{$IFDEF MULTIPLAYER} + ' Multiplayer'{$ENDIF};
{$IFDEF HD}
  MaxWindowDimension = 8192;
  MaxWindowPixels = LongInt(MaxWindowDimension) * 4320;
{$ENDIF}
var
  I, Language: Integer;
{$IFDEF HD}
  Split: Integer;
  FitScale: Extended;
{$ENDIF}
  Option: string;
  Settings: array[0..255] of Char;

  procedure Usage;
  begin
{$IFDEF HD}
    MessageBox(0, '[/en | /de | /lang] [/size=1280x720] [/scale=1 | /scale=2] [/skipintro]' +
      ' [/original | /fixes]'{$IFDEF MULTIPLAYER} + ' [/host | /join=IPv4 | /solo]'{$ENDIF} +
      #13#10'Sizes start at 640x480, with an 8192-pixel axis and 8192x4320 pixel area limit.',
      GameTitle, MB_OK);
{$ELSE}
    MessageBox(0, '[/en | /de | /lang] [/skipintro]', GameTitle, MB_OK);
{$ENDIF}
    Halt(1);
  end;

{$IFDEF HD}
  function Dimension(Value: string; Minimum, Maximum: Integer): Integer;
  var
    N, Error, J: Integer;
  begin
    if (Length(Value) = 0) or (Length(Value) > 4) then Usage;
    for J := 1 to Length(Value) do
      if not (Value[J] in ['0'..'9']) then Usage;
    Val(Value, N, Error);
    if (Error <> 0) or (N < Minimum) or (N > Maximum) then Usage;
    Dimension := N;
  end;
{$ENDIF}

begin
  StrPCopy(Settings, ExpandFileName('HOLHD.INI'));
  Language := GetPrivateProfileInt('Game', 'Language', 2, Settings);
{$IFDEF HD}
  FixTerrainMasks := True;
  WindowWidth := Screen.Width;
  WindowHeight := Screen.Height;
  if WindowWidth > MaxWindowDimension then WindowWidth := MaxWindowDimension;
  if WindowHeight > MaxWindowDimension then WindowHeight := MaxWindowDimension;
{$ELSE}
  WindowWidth := 640;
  WindowHeight := 480;
{$ENDIF}
  UIScale := 1;
  SkipIntro := False;
{$IFDEF MULTIPLAYER}
  LanMatch := False;
  LanJoinAddress := '';
  ActiveCompany := 1;
{$ENDIF}
  for I := 1 to ParamCount do
  begin
    Option := UpperCase(ParamStr(I));
    if Option = '/DE' then Language := 0
    else if Option = '/EN' then Language := 1
    else if Option = '/LANG' then Language := 2
    else if Option = '/SKIPINTRO' then SkipIntro := True
{$IFDEF MULTIPLAYER}
    else if Option = '/HOST' then LanMatch := True
    else if Option = '/SOLO' then LanMatch := False
    else if Copy(Option, 1, 6) = '/JOIN=' then
    begin
      if (Length(Option) < 13) or (Length(Option) > 21) then Usage;
      LanJoinAddress := Copy(Option, 7, 15);
    end
{$ENDIF}
{$IFDEF HD}
    else if Option = '/ORIGINAL' then FixTerrainMasks := False
    else if Option = '/FIXES' then FixTerrainMasks := True
    else if Copy(Option, 1, 7) = '/SCALE=' then
      UIScale := Dimension(Copy(Option, 8, 255), 1, 2)
    else if Copy(Option, 1, 6) = '/SIZE=' then
    begin
      Split := Pos('X', Option);
      if Split < 8 then Usage;
      WindowWidth := Dimension(Copy(Option, 7, Split - 7), 640, MaxWindowDimension);
      WindowHeight := Dimension(Copy(Option, Split + 1, 255), 480, MaxWindowDimension);
      if LongInt(WindowWidth) * WindowHeight > MaxWindowPixels then Usage;
    end
{$ENDIF}
    else Usage;
  end;
{$IFDEF HD}
{$IFDEF MULTIPLAYER}
  if LanMatch and (LanJoinAddress <> '') then Usage;
  LanGuest := LanJoinAddress <> '';
  if LanGuest then
  begin
    LanMatch := True;
    SkipIntro := True;
  end;
{$ENDIF}
  if WindowWidth > Screen.Width then WindowWidth := Screen.Width;
  if WindowHeight > Screen.Height then WindowHeight := Screen.Height;
  if LongInt(WindowWidth) * WindowHeight > MaxWindowPixels then
  begin
    FitScale := Sqrt(MaxWindowPixels / (LongInt(WindowWidth) * WindowHeight));
    WindowWidth := Trunc(WindowWidth * FitScale);
    WindowHeight := Trunc(WindowHeight * FitScale);
  end;
  if (WindowWidth < 640) or (WindowHeight < 480) then Usage;
  if (WindowWidth < 1280) or (WindowHeight < 960) then UIScale := 1;
  WindowWidth := WindowWidth div UIScale * UIScale;
  WindowHeight := WindowHeight div UIScale * UIScale;
{$ENDIF}
  if (Language <> 0) and (Language <> 1) then
    case MessageBox(0, 'Play in English?'#13#10'W'#228'hlen Sie Nein f'#252'r Deutsch.',
      GameTitle, MB_YESNOCANCEL or MB_ICONQUESTION) of
      IDNO: Language := 0;
      IDYES: Language := 1;
    else
      Halt(0);
    end;
  if Language = 0 then WritePrivateProfileString('Game', 'Language', '0', Settings)
  else WritePrivateProfileString('Game', 'Language', '1', Settings);
  ReadLaunchOptions := Language;
end;

procedure FitStrip(Strip: Graphics.TBitmap; W, L, R: Integer);
var
  Fitted: Graphics.TBitmap;
  SourceDC, DestDC: HDC;
begin
  if W = Strip.Width then Exit;
  Fitted := Graphics.TBitmap.Create;
  try
    Fitted.Width := W;
    Fitted.Height := Strip.Height;
    SourceDC := Strip.Canvas.Handle;
    DestDC := Fitted.Canvas.Handle;
    BitBlt(DestDC, 0, 0, L, Strip.Height, SourceDC, 0, 0, SRCCOPY);
    StretchBlt(DestDC, L, 0, W-L-R, Strip.Height, SourceDC, L, 0, Strip.Width-L-R, Strip.Height, SRCCOPY);
    BitBlt(DestDC, W-R, 0, R, Strip.Height, SourceDC, Strip.Width-R, 0, SRCCOPY);
{$IFDEF HD_WIN32}
    { Rebind the existing canvas to the resized bitmap. }
    Strip.Handle := Fitted.ReleaseHandle;
{$ELSE}
    Strip.Assign(Fitted);
{$ENDIF}
  finally
    Fitted.Free;
  end;
end;

{ Image-owned handlers leave form field offsets and bitmap coordinates unchanged. }
type
{$IFDEF HD}
  TScaledBitmap = class(Graphics.TBitmap)
  protected
    procedure Draw(DestCanvas: TCanvas; const Bounds: TRect); override;
  end;
{$ENDIF}
  TScaledInput = class(TComponent)
  public
    Down, Up: TMouseEvent;
    Move: TMouseMoveEvent;
    procedure MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
  end;

{$IFDEF HD}
function BitmapScale(Image: TImage): Integer;
begin
  if Image.Picture.Graphic is TScaledBitmap then BitmapScale := UIScale
  else BitmapScale := 1;
end;

function LogicalCanvas(Image: TImage): TCanvas;
var
  Canvas: TCanvas;
  DC: HDC;
begin
  Canvas := Image.Canvas;
  if BitmapScale(Image) > 1 then
  begin
    DC := Canvas.Handle;
    if GetMapMode(DC) <> MM_ANISOTROPIC then
    begin
      SetMapMode(DC, MM_ANISOTROPIC);
{$IFDEF HD_WIN32}
      SetWindowExtEx(DC, 1, 1, nil);
      SetViewportExtEx(DC, UIScale, UIScale, nil);
{$ELSE}
      SetWindowExt(DC, 1, 1);
      SetViewportExt(DC, UIScale, UIScale);
{$ENDIF}
      SetStretchBltMode(DC, COLORONCOLOR);
    end;
  end;
  LogicalCanvas := Canvas;
end;

procedure TScaledBitmap.Draw(DestCanvas: TCanvas; const Bounds: TRect);
var
  DC: HDC;
  SavedDC: Integer;
begin
  DC := Canvas.Handle;
  SavedDC := SaveDC(DC);
  if SavedDC <> 0 then SetMapMode(DC, MM_TEXT);
  try
    inherited Draw(DestCanvas, Bounds);
  finally
    if SavedDC <> 0 then RestoreDC(DC, SavedDC);
  end;
end;

procedure PrepareScaledBitmap(Image: TImage);
var
  Bitmap: TScaledBitmap;
  W, H: Integer;
  DC: HDC;
begin
  if UIScale = 1 then Exit;
  W := Image.Width * UIScale;
  H := Image.Height * UIScale;
  if (BitmapScale(Image) > 1) and
    (Image.Picture.Width = W) and (Image.Picture.Height = H) then Exit;
  Bitmap := TScaledBitmap.Create;
  try
    Bitmap.Width := W;
    Bitmap.Height := H;
    DC := Bitmap.Canvas.Handle;
    SetStretchBltMode(DC, COLORONCOLOR);
    if Image.Canvas <> nil then
      StretchBlt(DC, 0, 0, W, H, LogicalCanvas(Image).Handle, 0, 0,
        Image.Width, Image.Height, SRCCOPY);
    Image.Picture.Graphic := Bitmap;
  finally
    Bitmap.Free;
  end;
end;
{$ENDIF}

procedure TScaledInput.MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Down(Sender, Button, Shift, X div UIScale, Y div UIScale);
end;

procedure TScaledInput.MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Up(Sender, Button, Shift, X div UIScale, Y div UIScale);
end;

procedure TScaledInput.MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  Move(Sender, Shift, X div UIScale, Y div UIScale);
end;

procedure ScaleImage(Image: TImage);
var
  Input: TScaledInput;
  I: Integer;
begin
  if UIScale = 1 then Exit;
{$IFDEF HD}
  if BitmapScale(Image) > 1 then
    Image.Stretch := False
  else
{$ENDIF}
  begin
    { Canvas creates the bitmap. }
    if Image.Canvas = nil then Exit;
    Image.Picture.Graphic.Width := Image.Width;
    Image.Picture.Graphic.Height := Image.Height;
    Image.Stretch := True;
  end;
  Image.SetBounds(Image.Left, Image.Top, Image.Width * UIScale, Image.Height * UIScale);
  for I := 0 to Image.ComponentCount - 1 do
    if Image.Components[I] is TScaledInput then Exit;
  Input := TScaledInput.Create(Image);
  Input.Down := Image.OnMouseDown;
  Input.Up := Image.OnMouseUp;
  Input.Move := Image.OnMouseMove;
  if Assigned(Input.Down) then Image.OnMouseDown := Input.MouseDown;
  if Assigned(Input.Up) then Image.OnMouseUp := Input.MouseUp;
  if Assigned(Input.Move) then Image.OnMouseMove := Input.MouseMove;
end;

procedure RaiseGamePanel(Panel: TForm; Main: TControl);
begin
  if Panel.Left + Panel.Width > Main.Left + WindowWidth then
    Panel.Left := Main.Left + WindowWidth - Panel.Width;
  if Panel.Top + Panel.Height > Main.Top + WindowHeight then
    Panel.Top := Main.Top + WindowHeight - Panel.Height;
  if Panel.Left < Main.Left then Panel.Left := Main.Left;
  if Panel.Top < Main.Top then Panel.Top := Main.Top;
  { Native panels start at zero height. Raise them after restoring their bounds. }
  if Panel.Visible then
    SetWindowPos(Panel.Handle, HWND_TOP, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE);
end;

procedure ScaleChild(Image: TImage);
begin
  if UIScale = 1 then Exit;
  Image.Left := Image.Left * UIScale;
  Image.Top := Image.Top * UIScale;
  ScaleImage(Image);
end;

procedure ScalePanel(Window: TForm; Image: TImage);
begin
  Window.Caption := Application.Title;
  if UIScale = 1 then Exit;
  ScaleImage(Image);
  Window.SetBounds((Screen.Width - Image.Width) div 2, (Screen.Height - Image.Height) div 2,
    Image.Width, Image.Height);
end;

end.
