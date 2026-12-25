unit HDVIEW;
{ Keep physical pixels out of the native control tables. }
interface
uses {$IFDEF HD_WIN32}Windows{$ELSE}WinTypes{$ENDIF},
  Classes, Controls, Forms, ExtCtrls, Graphics;

var
  WindowWidth, WindowHeight, UIScale: Integer;
  SkipIntro, FixTerrainMasks: Boolean;
{$IFDEF HD_WIN32}
  VSync: Boolean;
  AutoSaveMinutes: Integer; { between automatic saves; 0 for none }
  FrameLimit: Integer; { frames per second; 0 is the screen's rate with VSync and no limit without }
{$ENDIF}
  MapScale: Integer;
{$IFDEF MULTIPLAYER}
  LanJoinAddress: string[15];
  LanHostAddress: string[15]; { of this computer, the only one guests can reach; all if empty }
  LanInvitedAddress: string[15]; { of the guest who may enter unasked, or empty }
{$ENDIF}

function ReadLaunchOptions: Byte;
procedure FitStrip(Strip: Graphics.TBitmap; W, L, R: Integer);
procedure ScaleChild(Image: TImage);
procedure RaiseGamePanel(Panel: TForm; Main: TControl);
procedure ScaleImage(Image: TImage);
procedure ScalePanel(Window: TForm; Image: TImage);
{ Lays the program's own wood to both sides of the row of icons in a window of this width. Icons is the installed
  picture of the row: the wood takes the color of the pieces between its groups. }
procedure LayBoard(Window: TForm; Icons: Graphics.TBitmap; IconsLeft, IconsTop, WindowWidth: Integer);
{$IFDEF HD_WIN32}
{ Keeps the game's panels above its main window. FullScreen: the forms that cover it. }
procedure OwnPanels(Game: TForm; const FullScreen: array of Pointer);
procedure OwnPanel(Panel: TForm);
{ Under Wine, each window would be in the desktop's window switcher, also the closed panels, which are empty but visible.
  Lists only the largest one from now on. Windows does that itself. }
procedure ListOneWindow;
{$ENDIF}
type
  TMapAtlasKind = (GroundMapAtlas, PalmMapAtlas, House1MapAtlas, House5MapAtlas, House6MapAtlas,
    House9MapAtlas, GroundAnimationMapAtlas, GroundAnimation2MapAtlas, AutoMapAtlas, FlightMapAtlas);

function LogicalCanvas(Image: TImage): TCanvas;
function BitmapScale(Image: TImage): Integer;
procedure PrepareScaledBitmap(Image: TImage);
procedure BindMapImage(Image: TImage);
procedure LoadMapAtlas(Kind: TMapAtlasKind; Original: Graphics.TBitmap; FileName: string);
procedure BindMapAtlasHandle(Kind: TMapAtlasKind; SourceDC: HDC);
procedure ReleaseMapAtlases;
procedure MapSpriteBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);
procedure MapSurfaceBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);

implementation
uses SysUtils{$IFNDEF HD_WIN32}, WinProcs{$ENDIF}{$IFDEF MULTIPLAYER}, DATEN{$ENDIF};

function ReadLaunchOptions: Byte;
const
  GameTitle = 'Holiday Island HD';
  MaxWindowDimension = 8192;
{$IFDEF HD_WIN32}
  MaxFrameLimit = 1000;
  MaxAutoSaveMinutes = 24 * 60;
{$ENDIF}
  MaxWindowPixels = LongInt(MaxWindowDimension) * 4320;
var
  I, Language: Integer;
  Split: Integer;
  FitScale: Extended;
  Option: string;
  Settings: array[0..255] of Char;

  procedure Usage;
  begin
    MessageBox(0, '[/en | /de | /lang] [/size=1280x720] [/scale=1 | /scale=2] [/mapscale=1 | /mapscale=2]' +
      ' [/skipintro]' +
{$IFDEF HD_WIN32}
      ' [/fps=0 to /fps=1000] [/vsync | /novsync]' +
{$ENDIF}
      ' [/original | /fixes]' +
{$IFDEF MULTIPLAYER}
      ' [/host | /host=IPv4 [/guest=IPv4] | /join=IPv4 | /solo] ["/name=player"]' +
{$ENDIF}
      #13#10'Sizes start at 640x480, with an 8192-pixel axis and 8192x4320 pixel area limit.',
      GameTitle, MB_OK);
    Halt(1);
  end;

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

begin
  StrPCopy(Settings, ExpandFileName('HOLHD.INI'));
  Language := GetPrivateProfileInt('Game', 'Language', 2, Settings);
  MapScale := 1;
  FixTerrainMasks := True;
{$IFDEF HD_WIN32}
  VSync := GetPrivateProfileInt('Game', 'VSync', 1, Settings) <> 0;
  FrameLimit := GetPrivateProfileInt('Game', 'FPS', 0, Settings);
  if (FrameLimit < 0) or (FrameLimit > MaxFrameLimit) then FrameLimit := 0;
  AutoSaveMinutes := GetPrivateProfileInt('Game', 'AutoSave', 5, Settings);
  if (AutoSaveMinutes < 0) or (AutoSaveMinutes > MaxAutoSaveMinutes) then AutoSaveMinutes := 0;
{$ENDIF}
  WindowWidth := Screen.Width;
  WindowHeight := Screen.Height;
  if WindowWidth > MaxWindowDimension then WindowWidth := MaxWindowDimension;
  if WindowHeight > MaxWindowDimension then WindowHeight := MaxWindowDimension;
  UIScale := 1;
  SkipIntro := False;
{$IFDEF MULTIPLAYER}
  LanMatch := False;
  LanJoinAddress := '';
  LanHostAddress := '';
  LanInvitedAddress := '';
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
    else if Copy(Option, 1, 6) = '/HOST=' then
    begin
      if (Length(Option) < 13) or (Length(Option) > 21) then Usage;
      LanMatch := True;
      LanHostAddress := Copy(Option, 7, 15);
    end
    else if Copy(Option, 1, 6) = '/NAME=' then DATEN.LanPlayerName := DATEN.CleanPlayerName(Copy(ParamStr(I), 7, 255))
    else if Copy(Option, 1, 7) = '/GUEST=' then
    begin
      if (Length(Option) < 14) or (Length(Option) > 22) then Usage;
      LanInvitedAddress := Copy(Option, 8, 15);
    end
    else if Option = '/SOLO' then LanMatch := False
    else if Copy(Option, 1, 6) = '/JOIN=' then
    begin
      if (Length(Option) < 13) or (Length(Option) > 21) then Usage;
      LanJoinAddress := Copy(Option, 7, 15);
    end
{$ENDIF}
{$IFDEF HD_WIN32}
    else if Option = '/VSYNC' then VSync := True
    else if Option = '/NOVSYNC' then VSync := False
    else if Copy(Option, 1, 5) = '/FPS=' then FrameLimit := Dimension(Copy(Option, 6, 255), 0, MaxFrameLimit)
{$ENDIF}
    else if Option = '/ORIGINAL' then FixTerrainMasks := False
    else if Option = '/FIXES' then FixTerrainMasks := True
    else if Copy(Option, 1, 7) = '/SCALE=' then
      UIScale := Dimension(Copy(Option, 8, 255), 1, 2)
    else if Copy(Option, 1, 10) = '/MAPSCALE=' then
      MapScale := Dimension(Copy(Option, 11, 255), 1, 2)
    else if Copy(Option, 1, 6) = '/SIZE=' then
    begin
      Split := Pos('X', Option);
      if Split < 8 then Usage;
      WindowWidth := Dimension(Copy(Option, 7, Split - 7), 640, MaxWindowDimension);
      WindowHeight := Dimension(Copy(Option, Split + 1, 255), 480, MaxWindowDimension);
      if LongInt(WindowWidth) * WindowHeight > MaxWindowPixels then Usage;
    end
    else Usage;
  end;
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

var
  BoardSides: array[1..2] of TImage;

procedure LayBoard(Window: TForm; Icons: Graphics.TBitmap; IconsLeft, IconsTop, WindowWidth: Integer);
const
  { Pictures of tools/render_hd_art.py at both interface scales. They repeat after BoardWidth logical pixels. }
  Names: array[1..2] of PChar = ('WOOD1', 'WOOD2');
  BoardWidth = 1600;
  BoardHeight = 25;
  MeanShade = 128;
  { Wood above and below the ornament between the third and the fourth icon. }
  WoodLeft = 76;
  WoodRight = 86;
  WoodRows: array[1..8] of Byte = (2, 3, 4, 5, 19, 20, 21, 22);
type
  TBoardInfo = record
    Header: TBitmapInfoHeader;
    Shades: array[0..255] of TRGBQuad;
  end;
  PBoard = ^TBoard;
  TBoard = record
    Info: TBoardInfo;
    Pixels: Byte;
  end;
var
  Board: PBoard;
  Tinted: TBoardInfo;
  Resource, Memory: THandle;
  Color, Red, Green, Blue: LongInt;
  Column, Row, Shade, Period, IconsRight: Integer;

  function Tint(Shade: Byte; Mean: LongInt): Byte;
  begin
    Mean := Shade * Mean div MeanShade;
    if Mean > 255 then Mean := 255;
    Tint := Mean;
  end;

  procedure LaySide(Side, Left, Right, Start: Integer);
  var
    X, Width: Integer;
    Bitmap: Graphics.TBitmap;
  begin
    if BoardSides[Side] = nil then
    begin
      BoardSides[Side] := TImage.Create(Window);
      BoardSides[Side].Parent := Window;
    end;
    BoardSides[Side].SetBounds(Left, IconsTop, Right - Left, BoardHeight * UIScale);
    if Right <= Left then Exit;
    { The Win16 build's TPicture.Bitmap is an empty body of src/runtime/GRAPHICS.PAS. }
    Bitmap := Graphics.TBitmap.Create;
    Bitmap.Width := Right - Left;
    Bitmap.Height := BoardHeight * UIScale;
    Start := (Start mod Period + Period) mod Period;
    X := 0;
    while X < Right - Left do
    begin
      Width := Period - Start;
      if Width > Right - Left - X then Width := Right - Left - X;
      StretchDIBits(Bitmap.Canvas.Handle, X, 0, Width, Bitmap.Height, Start, 0, Width, Bitmap.Height,
        @Board^.Pixels, PBitmapInfo(@Tinted)^, DIB_RGB_COLORS, SRCCOPY);
      Inc(X, Width);
      Start := 0;
    end;
    BoardSides[Side].Picture.Graphic := Bitmap;
    Bitmap.Free;
  end;

begin
  Red := 0;
  Green := 0;
  Blue := 0;
  for Row := Low(WoodRows) to High(WoodRows) do
    for Column := WoodLeft to WoodRight do
    begin
      Color := GetPixel(Icons.Canvas.Handle, Column, WoodRows[Row]);
      Inc(Red, GetRValue(Color));
      Inc(Green, GetGValue(Color));
      Inc(Blue, GetBValue(Color));
    end;
  Red := Red div (High(WoodRows) * (WoodRight - WoodLeft + 1));
  Green := Green div (High(WoodRows) * (WoodRight - WoodLeft + 1));
  Blue := Blue div (High(WoodRows) * (WoodRight - WoodLeft + 1));
  Window.Color := RGB(Red, Green, Blue);
  Resource := FindResource(HInstance, Names[UIScale], RT_BITMAP);
  if Resource = 0 then Exit;
  Memory := LoadResource(HInstance, Resource);
  Board := LockResource(Memory);
  if Board = nil then Exit;
  Tinted := Board^.Info;
  for Shade := 0 to 255 do
    with Tinted.Shades[Shade] do
    begin
      rgbRed := Tint(rgbRed, Red);
      rgbGreen := Tint(rgbGreen, Green);
      rgbBlue := Tint(rgbBlue, Blue);
    end;
  { One board, as if it went on where the icons cover it. }
  Period := BoardWidth * UIScale;
  IconsRight := IconsLeft + Icons.Width * UIScale;
  LaySide(1, 0, IconsLeft, Period div 2 - IconsLeft);
  LaySide(2, IconsRight, WindowWidth, Period div 2);
  UnlockResource(Memory);
  FreeResource(Memory);
end;

{ Image-owned handlers leave form field offsets and bitmap coordinates unchanged. }
type
  TScaledBitmap = class(Graphics.TBitmap)
  protected
    procedure Draw(DestCanvas: TCanvas; const Bounds: TRect); override;
  end;
  TScaledInput = class(TComponent)
  public
    Down, Up: TMouseEvent;
    Move: TMouseMoveEvent;
    procedure MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
  end;

type
  TMapAtlas = record
{$IFDEF HD_WIN32}
    Bitmap: Graphics.TBitmap;
{$ELSE}
    Bitmap, PreviousBitmap: HBitmap;
{$ENDIF}
    NativeDC, ScaledDC: HDC;
  end;

var
  MainMapImage: TImage;
  MapAtlases: array[TMapAtlasKind] of TMapAtlas;
  HasMapAtlases: Boolean;

procedure BindMapImage(Image: TImage);
begin
  MainMapImage := Image;
end;

procedure ReleaseMapAtlas(var Atlas: TMapAtlas);
begin
{$IFDEF HD_WIN32}
  Atlas.Bitmap.Free;
{$ELSE}
  with Atlas do
  begin
    if ScaledDC <> 0 then
    begin
      if PreviousBitmap <> 0 then SelectObject(ScaledDC, PreviousBitmap);
      DeleteDC(ScaledDC);
    end;
    if Bitmap <> 0 then DeleteObject(Bitmap);
  end;
{$ENDIF}
  FillChar(Atlas, SizeOf(Atlas), 0);
end;

{$IFNDEF HD_WIN32}
function LoadMapAtlasStrips(Stream: TFileStream; const Header: TBitmapInfoHeader; RowBytes: LongInt;
  var Atlas: TMapAtlas): Boolean;
const
  MaxStripBytes = 32760;
var
  ScreenDC: HDC;
  Strip: TBitmapInfo;
  Buffer: Pointer;
  Width, Rows, Remaining, RowsPerStrip, BufferBytes: Integer;
  StripBytes: LongInt;
begin
  Result := False;
  if (RowBytes > MaxStripBytes) or (Header.biHeight > MaxInt) then Exit;
  Width := Header.biWidth;
  Remaining := Header.biHeight;
  RowsPerStrip := MaxStripBytes div RowBytes;
  if RowsPerStrip > Remaining then RowsPerStrip := Remaining;
  BufferBytes := RowsPerStrip * RowBytes;
  Buffer := nil;
  ScreenDC := GetDC(0);
  if ScreenDC = 0 then Exit;
  try
    Atlas.ScaledDC := CreateCompatibleDC(ScreenDC);
    if Atlas.ScaledDC = 0 then Exit;
    Atlas.Bitmap := CreateCompatibleBitmap(ScreenDC, Width, Remaining);
    if Atlas.Bitmap = 0 then Exit;
    Atlas.PreviousBitmap := SelectObject(Atlas.ScaledDC, Atlas.Bitmap);
    if Atlas.PreviousBitmap = 0 then Exit;
    GetMem(Buffer, BufferBytes);
    Strip.bmiHeader := Header;
    { Bottom-up BMP strips keep each Win16 pixel buffer within a segment. }
    while Remaining > 0 do
    begin
      Rows := RowsPerStrip;
      if Rows > Remaining then Rows := Remaining;
      Dec(Remaining, Rows);
      StripBytes := Rows * RowBytes;
      if Stream.Read(Buffer^, StripBytes) <> StripBytes then Exit;
      Strip.bmiHeader.biHeight := Rows;
      Strip.bmiHeader.biSizeImage := StripBytes;
      if StretchDIBits(Atlas.ScaledDC, 0, Remaining, Width, Rows, 0, 0, Width, Rows,
        Buffer, Strip, DIB_RGB_COLORS, SRCCOPY) <> Rows then Exit;
    end;
    Result := True;
  finally
    if Buffer <> nil then FreeMem(Buffer, BufferBytes);
    ReleaseDC(0, ScreenDC);
    if not Result then ReleaseMapAtlas(Atlas);
  end;
end;
{$ENDIF}

procedure LoadMapAtlas(Kind: TMapAtlasKind; Original: Graphics.TBitmap; FileName: string);
var
  Stream: TFileStream;
  Header: TBitmapFileHeader;
  Info: TBitmapInfoHeader;
  PixelBytes, RowBytes: LongInt;
{$IFDEF HD_WIN32}
  Bitmap: Graphics.TBitmap;
{$ENDIF}
begin
  if (MapScale <> 2) or not FileExists(FileName) then Exit;
{$IFDEF HD_WIN32}
  Bitmap := nil;
{$ENDIF}
  try
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
    try
      if Stream.Read(Header, SizeOf(Header)) <> SizeOf(Header) then Exit;
      if Stream.Read(Info, SizeOf(Info)) <> SizeOf(Info) then Exit;
      if (Header.bfType <> $4D42) or (Header.bfSize <> Stream.Size) or
        (Header.bfOffBits <> Stream.Position) or (Info.biSize <> SizeOf(Info)) or
        (Info.biPlanes <> 1) or (Info.biBitCount <> 24) or (Info.biCompression <> BI_RGB) or
        (Info.biClrUsed <> 0) then Exit;
      if (Info.biWidth <> LongInt(Original.Width) * 2) or
        (Info.biHeight <> LongInt(Original.Height) * 2) or (Info.biWidth <= 0) or (Info.biHeight <= 0) then Exit;
      PixelBytes := Stream.Size - Stream.Position;
      RowBytes := (Info.biWidth * 3 + 3) and not LongInt(3);
      if (PixelBytes div Info.biHeight <> RowBytes) or (PixelBytes mod Info.biHeight <> 0) or
        ((Info.biSizeImage <> 0) and (Info.biSizeImage <> PixelBytes)) then Exit;
{$IFDEF HD_WIN32}
      Stream.Position := 0;
      Bitmap := Graphics.TBitmap.Create;
      Bitmap.LoadFromStream(Stream);
      if Bitmap.Handle <> 0 then
      begin
        MapAtlases[Kind].Bitmap := Bitmap;
        HasMapAtlases := True;
        Bitmap := nil;
      end;
{$ELSE}
      if LoadMapAtlasStrips(Stream, Info, RowBytes, MapAtlases[Kind]) then HasMapAtlases := True;
{$ENDIF}
    finally
      Stream.Free;
    end;
  except
    { This atlas can still be drawn from the native bitmap. }
  end;
{$IFDEF HD_WIN32}
  Bitmap.Free;
{$ENDIF}
end;

procedure BindMapAtlasHandle(Kind: TMapAtlasKind; SourceDC: HDC);
begin
  with MapAtlases[Kind] do
{$IFDEF HD_WIN32}
    if Bitmap <> nil then
    begin
      NativeDC := SourceDC;
      try
        ScaledDC := Bitmap.Canvas.Handle;
      except
        ReleaseMapAtlas(MapAtlases[Kind]);
      end;
    end;
{$ELSE}
    if ScaledDC <> 0 then NativeDC := SourceDC;
{$ENDIF}
end;

procedure ReleaseMapAtlases;
var
  Kind: TMapAtlasKind;
begin
  for Kind := Low(Kind) to High(Kind) do
    ReleaseMapAtlas(MapAtlases[Kind]);
  HasMapAtlases := False;
end;

procedure MapSpriteBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);
var
  Kind: TMapAtlasKind;
begin
  if MapScale = 1 then
    BitBlt(DestDC, X, Y, W, H, SourceDC, SourceX, SourceY, RasterOp)
  else
  begin
    X := X * 2;
    Y := Y * 2;
    if HasMapAtlases then
      for Kind := Low(Kind) to High(Kind) do
        with MapAtlases[Kind] do
          if (NativeDC = SourceDC) and (ScaledDC <> 0) then
            if BitBlt(DestDC, X, Y, W * 2, H * 2, ScaledDC, SourceX * 2, SourceY * 2, RasterOp) then Exit;
    SetStretchBltMode(DestDC, COLORONCOLOR);
    StretchBlt(DestDC, X, Y, W * 2, H * 2, SourceDC, SourceX, SourceY, W, H, RasterOp);
  end;
end;

procedure MapSurfaceBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);
begin
  BitBlt(DestDC, X * MapScale, Y * MapScale, W * MapScale, H * MapScale,
    SourceDC, SourceX * MapScale, SourceY * MapScale, RasterOp);
end;

function BitmapScale(Image: TImage): Integer;
begin
  if Image = MainMapImage then BitmapScale := MapScale
  else if Image.Picture.Graphic is TScaledBitmap then BitmapScale := UIScale
  else BitmapScale := 1;
end;

function LogicalCanvas(Image: TImage): TCanvas;
var
  Canvas: TCanvas;
  DC: HDC;
begin
  Canvas := Image.Canvas;
  if Image.Picture.Graphic is TScaledBitmap then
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
  if BitmapScale(Image) > 1 then
    Image.Stretch := False
  else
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
  if Panel.Left < Main.Left then Panel.Left := Main.Left;
  { Below the row of icons if there is room, so that they stay usable. }
  if Panel.Top < Main.Top + 59 * UIScale then Panel.Top := Main.Top + 59 * UIScale;
  if Panel.Top + Panel.Height > Main.Top + WindowHeight then
    Panel.Top := Main.Top + WindowHeight - Panel.Height;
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

{$IFDEF HD_WIN32}
type
  TWindowList = class
    procedure Update(Sender: TObject);
    procedure HidePanels(Sender: TObject);
    procedure ShowPanels(Sender: TObject);
  end;

var
  GameWindow: TForm; { the owner of the game's panels; nil until OwnPanels }

{ A window stays above its owner, so a click on the map no longer hides an open panel. }
procedure OwnPanel(Panel: TForm);
begin
  if GameWindow <> nil then SetWindowLong(Panel.Handle, GWL_HWNDPARENT, GameWindow.Handle);
end;

procedure OwnPanels(Game: TForm; const FullScreen: array of Pointer);
var
  I, J: Integer;
  Panel: Boolean;
begin
  GameWindow := Game;
  for I := 0 to Screen.FormCount - 1 do
  begin
    Panel := Screen.Forms[I] <> Game;
    for J := Low(FullScreen) to High(FullScreen) do
      if Pointer(Screen.Forms[I]) = FullScreen[J] then Panel := False;
    if Panel then OwnPanel(Screen.Forms[I]);
  end;
end;

{ Windows hides only what the application's own window owns. }
procedure TWindowList.HidePanels(Sender: TObject);
begin
  if GameWindow <> nil then ShowOwnedPopups(GameWindow.Handle, False);
  Update(Sender);
end;

procedure TWindowList.ShowPanels(Sender: TObject);
begin
  if GameWindow <> nil then ShowOwnedPopups(GameWindow.Handle, True);
  Update(Sender);
end;

procedure SetListed(Window: HWND; Listed: Boolean);
var
  Old, New: LongInt;
begin
  Old := GetWindowLong(Window, GWL_EXSTYLE);
  New := Old and not (WS_EX_APPWINDOW or WS_EX_TOOLWINDOW);
  if Listed then New := New or WS_EX_APPWINDOW else New := New or WS_EX_TOOLWINDOW;
  if New = Old then Exit;
  SetWindowLong(Window, GWL_EXSTYLE, New);
  SetWindowPos(Window, 0, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_FRAMECHANGED);
end;

procedure TWindowList.Update(Sender: TObject);
var
  I, Area: Integer;
  Largest, Form: TForm;
begin
  if GetProcAddress(GetModuleHandle('ntdll.dll'), 'wine_get_version') = nil then Exit;
  Largest := nil;
  Area := 0;
  for I := 0 to Screen.FormCount - 1 do
  begin
    Form := Screen.Forms[I];
    if Form.HandleAllocated and Form.Visible and (Form.Width * Form.Height > Area) then
    begin
      Largest := Form;
      Area := Form.Width * Form.Height;
    end;
  end;
  { Questions with a title bar stay as they are. Minimized, the game has only the application's window. }
  if IsIconic(Application.Handle) then Largest := nil;
  SetListed(Application.Handle, Largest = nil);
  for I := 0 to Screen.FormCount - 1 do
    if Screen.Forms[I].HandleAllocated and (Screen.Forms[I].BorderStyle = bsNone) then
      SetListed(Screen.Forms[I].Handle, Screen.Forms[I] = Largest);
end;

procedure ListOneWindow;
var
  List: TWindowList;
begin
  List := TWindowList.Create; { until the game ends }
  Screen.OnActiveFormChange := List.Update;
  Application.OnMinimize := List.HidePanels;
  Application.OnRestore := List.ShowPanels;
  List.Update(nil);
end;
{$ENDIF}

end.
