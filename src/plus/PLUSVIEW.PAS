unit PLUSVIEW;
{ Keep physical pixels out of the native control tables. }
interface
uses Windows,
  Classes, Controls, Forms, ExtCtrls, Graphics;

var
  WindowWidth, WindowHeight, UIScale: Integer;
  SkipIntro, FixTerrainMasks: Boolean;
  VSync, AchievementsEnabled: Boolean;
  AutoSaveMinutes: Integer; { between automatic saves; 0 for none }
  FrameLimit: Integer; { frames per second; 0 is the screen's rate with VSync and no limit without }
  MapScale: Integer;
  LanJoinAddress: string[15];
  LanHostAddress: string[15]; { of this computer, the only one guests can reach; all if empty }
  LanInvitedAddress: string[15]; { of the guest who may enter unasked, or empty }

function LocalText(const English, German: AnsiString): AnsiString;
function ReadLaunchOptions: Byte;
procedure FitStrip(Strip: Graphics.TBitmap; W, L, R: Integer);
procedure ScaleChild(Image: TImage);
procedure RaiseGamePanel(Panel: TForm; Main: TControl);
procedure ScaleImage(Image: TImage);
procedure ScalePanel(Window: TForm; Image: TImage);
{ Lays the program's own wood to both sides of the row of icons in a window of this width. Icons is the installed
  picture of the row: the wood takes the color of the pieces between its groups. }
procedure LayBoard(Window: TForm; Icons: Graphics.TBitmap; IconsLeft, IconsTop, WindowWidth: Integer);
{ Keeps the game's panels above its main window. FullScreen: the forms that cover it. }
procedure OwnPanels(Game, Picture: TForm; const FullScreen: array of Pointer);
{ Under Wine, each window would be in the desktop's window switcher, also the closed panels, which are empty but visible.
  Lists only the largest one from now on. Windows does that itself. }
procedure ListOneWindow;
type
  TMapAtlasKind = (GroundMapAtlas, PalmMapAtlas, House1MapAtlas, House5MapAtlas, House6MapAtlas,
    House9MapAtlas, GroundAnimationMapAtlas, GroundAnimation2MapAtlas, AutoMapAtlas, FlightMapAtlas);

function LogicalCanvas(Image: TImage): TCanvas;
function BitmapScale(Image: TImage): Integer;
{ For a bitmap that is drawn all the time. The VCL frees the others' DCs as often as the game waits for messages. }
function KeptDC(Canvas: TCanvas): HDC;
{ Shows these pixels of its bitmap at once. Refresh paints everything the window has waiting. }
procedure ShowImagePart(Image: TImage; Left, Top, Width, Height: Integer);
procedure PrepareScaledBitmap(Image: TImage);
procedure BindMapImage(Image: TImage);
procedure LoadMapAtlas(Kind: TMapAtlasKind; Original: Graphics.TBitmap; FileName: string);
function MapAtlasBitmap(Kind: TMapAtlasKind): Graphics.TBitmap;
procedure BindMapAtlasHandle(Kind: TMapAtlasKind; SourceDC: HDC);
procedure ReleaseMapAtlases;
procedure MapSpriteBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);
procedure MapSurfaceBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);
procedure BlitScaledUI(Image: TImage; DestX, DestY, W, H: Integer; Source: Graphics.TBitmap; SrcX, SrcY: Integer);
procedure MapPreviewTileBlt(Image: TImage; DestX, DestY, DestW, DestH: Integer; SourceDC: HDC;
  SrcX, SrcY, SrcW, SrcH: Integer; RasterOp: LongInt);
procedure DrawBuildRotateGlyph(Image: TImage; DestX, DestY, W, H: Integer; Source: Graphics.TBitmap; Pressed: Boolean);

implementation
uses SysUtils, DATEN, MAP, MAPRENDER;

function LocalText(const English, German: AnsiString): AnsiString;
begin
  if MAP.LocaleMode = MAP.LocaleGerman then Result := German else Result := English;
end;

function ReadLaunchOptions: Byte;
const
  GameTitle = 'Holiday Island Plus';
  MinWindowWidth = 640;
  MinWindowHeight = 480;
  MaxWindowDimension = 8192;
  MaxWindowHeight4K = 4320;
  MaxFrameLimit = 1000;
  MaxAutoSaveMinutes = 24 * 60;
  DefaultLanguage = 2;
  DefaultAutoSaveMinutes = 5;
  MinScale2Width = 1280;
  MinUIScale2Height = 960;
  MinMapScale2Height = 720;
  MaxWindowPixels = LongInt(MaxWindowDimension) * MaxWindowHeight4K;
var
  I, Language: Integer;
  Split: Integer;
  MapScaleSet: Boolean;
  FitScale: Extended;
  Option: string;
  SettingsPath: AnsiString;
  Settings: PChar;

  procedure Usage;
  var
    Text: AnsiString;
  begin
    Text := '[/en | /de | /lang] [/size=1280x720] [/scale=1 | /scale=2] [/mapscale=1 | /mapscale=2]' +
      ' [/skipintro] [/fps=0 to /fps=1000] [/vsync | /novsync]' +
      ' [/original | /fixes] [/achievements | /noachievements]';
    Text := Text +
      ' [/host | /host=IPv4 [/guest=IPv4] | /join=IPv4 | /solo] ["/name=player"]' +
      #13#10'Sizes start at 640x480, with an 8192-pixel axis and 8192x4320 pixel area limit.';
    MessageBox(0, PChar(Text), GameTitle, MB_OK);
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
  SettingsPath := ExpandFileName('HOLHD.INI');
  Settings := PChar(SettingsPath);
  Language := GetPrivateProfileInt('Game', 'Language', DefaultLanguage, Settings);
  MapScale := 2;
  MapScaleSet := False;
  FixTerrainMasks := True;
  VSync := GetPrivateProfileInt('Game', 'VSync', 1, Settings) <> 0;
  AchievementsEnabled := GetPrivateProfileInt('Game', 'Achievements', 1, Settings) <> 0;
  FrameLimit := GetPrivateProfileInt('Game', 'FPS', 0, Settings);
  if (FrameLimit < 0) or (FrameLimit > MaxFrameLimit) then FrameLimit := 0;
  AutoSaveMinutes := GetPrivateProfileInt('Game', 'AutoSave', DefaultAutoSaveMinutes, Settings);
  if (AutoSaveMinutes < 0) or (AutoSaveMinutes > MaxAutoSaveMinutes) then AutoSaveMinutes := 0;
  WindowWidth := Screen.Width;
  WindowHeight := Screen.Height;
  if WindowWidth > MaxWindowDimension then WindowWidth := MaxWindowDimension;
  if WindowHeight > MaxWindowDimension then WindowHeight := MaxWindowDimension;
  UIScale := 2;
  SkipIntro := False;
  LanMatch := False;
  LanJoinAddress := '';
  LanHostAddress := '';
  LanInvitedAddress := '';
  ActiveCompany := 1;
  for I := 1 to ParamCount do
  begin
    Option := UpperCase(ParamStr(I));
    if Option = '/DE' then Language := MAP.LocaleGerman
    else if Option = '/EN' then Language := MAP.LocaleAmerican
    else if Option = '/LANG' then Language := DefaultLanguage
    else if Option = '/SKIPINTRO' then SkipIntro := True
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
    else if Option = '/VSYNC' then VSync := True
    else if Option = '/NOVSYNC' then VSync := False
    else if Copy(Option, 1, 5) = '/FPS=' then FrameLimit := Dimension(Copy(Option, 6, 255), 0, MaxFrameLimit)
    else if Option = '/ORIGINAL' then FixTerrainMasks := False
    else if Option = '/FIXES' then FixTerrainMasks := True
    else if Option = '/ACHIEVEMENTS' then AchievementsEnabled := True
    else if Option = '/NOACHIEVEMENTS' then AchievementsEnabled := False
    else if Copy(Option, 1, 7) = '/SCALE=' then
      UIScale := Dimension(Copy(Option, 8, 255), 1, 2)
    else if Copy(Option, 1, 10) = '/MAPSCALE=' then
    begin
      MapScale := Dimension(Copy(Option, 11, 255), 1, 2);
      MapScaleSet := True;
    end
    else if Copy(Option, 1, 6) = '/SIZE=' then
    begin
      Split := Pos('X', Option);
      if Split < 8 then Usage;
      WindowWidth := Dimension(Copy(Option, 7, Split - 7), MinWindowWidth, MaxWindowDimension);
      WindowHeight := Dimension(Copy(Option, Split + 1, 255), MinWindowHeight, MaxWindowDimension);
      if LongInt(WindowWidth) * WindowHeight > MaxWindowPixels then Usage;
    end
    else Usage;
  end;
  if LanMatch and (LanJoinAddress <> '') then Usage;
  LanGuest := LanJoinAddress <> '';
  if LanGuest then
  begin
    LanMatch := True;
    SkipIntro := True;
  end;
  if WindowWidth > Screen.Width then WindowWidth := Screen.Width;
  if WindowHeight > Screen.Height then WindowHeight := Screen.Height;
  if LongInt(WindowWidth) * WindowHeight > MaxWindowPixels then
  begin
    FitScale := Sqrt(MaxWindowPixels / (LongInt(WindowWidth) * WindowHeight));
    WindowWidth := Trunc(WindowWidth * FitScale);
    WindowHeight := Trunc(WindowHeight * FitScale);
  end;
  if (WindowWidth < MinWindowWidth) or (WindowHeight < MinWindowHeight) then Usage;
  if (WindowWidth < MinScale2Width) or (WindowHeight < MinUIScale2Height) then UIScale := 1;
  if not MapScaleSet and ((WindowWidth < MinScale2Width) or (WindowHeight < MinMapScale2Height)) then MapScale := 1;
  WindowWidth := WindowWidth div UIScale * UIScale;
  WindowHeight := WindowHeight div UIScale * UIScale;
  if (Language <> MAP.LocaleGerman) and (Language <> MAP.LocaleAmerican) then
    case MessageBox(0, 'Play in English?'#13#10'W'#228'hlen Sie Nein f'#252'r Deutsch.',
      GameTitle, MB_YESNOCANCEL or MB_ICONQUESTION) of
      IDNO: Language := MAP.LocaleGerman;
      IDYES: Language := MAP.LocaleAmerican;
    else
      Halt(0);
    end;
  if Language = MAP.LocaleGerman then WritePrivateProfileString('Game', 'Language', '0', Settings)
  else WritePrivateProfileString('Game', 'Language', '1', Settings);
  ReadLaunchOptions := Language;
end;

procedure FitStrip(Strip: Graphics.TBitmap; W, L, R: Integer);
var
  Fitted: Graphics.TBitmap;
  SourceDC, DestDC: HDC;
begin
  if (W = Strip.Width) or (W < L + R) then Exit;
  Fitted := Graphics.TBitmap.Create;
  try
    if Strip.PixelFormat = pf24bit then Fitted.PixelFormat := pf24bit;
    Fitted.Width := W;
    Fitted.Height := Strip.Height;
    SourceDC := Strip.Canvas.Handle;
    DestDC := Fitted.Canvas.Handle;
    SetStretchBltMode(DestDC, HALFTONE);
    SetBrushOrgEx(DestDC, 0, 0, nil);
    BitBlt(DestDC, 0, 0, L, Strip.Height, SourceDC, 0, 0, SRCCOPY);
    StretchBlt(DestDC, L, 0, W-L-R, Strip.Height, SourceDC, L, 0, Strip.Width-L-R, Strip.Height, SRCCOPY);
    BitBlt(DestDC, W-R, 0, R, Strip.Height, SourceDC, Strip.Width-R, 0, SRCCOPY);
    { Rebind the existing canvas to the resized bitmap. }
    Strip.Handle := Fitted.ReleaseHandle;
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
    try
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
    finally
      Bitmap.Free;
    end;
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
  Red := Red div (Length(WoodRows) * (WoodRight - WoodLeft + 1));
  Green := Green div (Length(WoodRows) * (WoodRight - WoodLeft + 1));
  Blue := Blue div (Length(WoodRows) * (WoodRight - WoodLeft + 1));
  Window.Color := RGB(Red, Green, Blue);
  Resource := FindResource(HInstance, Names[UIScale], RT_BITMAP);
  if Resource = 0 then Exit;
  Memory := LoadResource(HInstance, Resource);
  if Memory = 0 then Exit;
  try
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
  finally
    UnlockResource(Memory);
    FreeResource(Memory);
  end;
end;

{ Image-owned handlers leave form field offsets and bitmap coordinates unchanged. }
type
  TScaledBitmap = class(Graphics.TBitmap)
  protected
    procedure Draw(DestCanvas: TCanvas; const Bounds: TRect); override;
  end;
  TUpscaledBitmap = class(Graphics.TBitmap)
  private
    FCached: Graphics.TBitmap;
    FCachedHash: LongWord;
    FCachedW, FCachedH: Integer;
    function ComputeHash: LongWord;
  protected
    procedure Draw(DestCanvas: TCanvas; const Bounds: TRect); override;
  public
    destructor Destroy; override;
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
    Bitmap: Graphics.TBitmap;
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
  Atlas.Bitmap.Free;
  FillChar(Atlas, SizeOf(Atlas), 0);
end;


procedure LoadMapAtlas(Kind: TMapAtlasKind; Original: Graphics.TBitmap; FileName: string);
const
  BmpSignature = $4D42;
var
  Stream: TFileStream;
  Header: TBitmapFileHeader;
  Info: TBitmapInfoHeader;
  PixelBytes, RowBytes: LongInt;
  Bitmap: Graphics.TBitmap;
begin
  if (MapScale <> 2) or not FileExists(FileName) then Exit;
  Bitmap := nil;
  try
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
    try
      if Stream.Read(Header, SizeOf(Header)) <> SizeOf(Header) then Exit;
      if Stream.Read(Info, SizeOf(Info)) <> SizeOf(Info) then Exit;
      if (Header.bfType <> BmpSignature) or (Header.bfSize <> Stream.Size) or
        (Header.bfOffBits <> Stream.Position) or (Info.biSize <> SizeOf(Info)) or
        (Info.biPlanes <> 1) or (Info.biBitCount <> 24) or (Info.biCompression <> BI_RGB) or
        (Info.biClrUsed <> 0) then Exit;
      if (Info.biWidth <> LongInt(Original.Width) * 2) or
        (Info.biHeight <> LongInt(Original.Height) * 2) or (Info.biWidth <= 0) or (Info.biHeight <= 0) then Exit;
      PixelBytes := Stream.Size - Stream.Position;
      RowBytes := (Info.biWidth * 3 + 3) and not LongInt(3);
      if (PixelBytes div Info.biHeight <> RowBytes) or (PixelBytes mod Info.biHeight <> 0) or
        ((Info.biSizeImage <> 0) and (LongInt(Info.biSizeImage) <> PixelBytes)) then Exit;
      Stream.Position := 0;
      Bitmap := Graphics.TBitmap.Create;
      Bitmap.LoadFromStream(Stream);
      if Bitmap.Handle <> 0 then
      begin
        MapAtlases[Kind].Bitmap := Bitmap;
        HasMapAtlases := True;
        Bitmap := nil;
      end;
    finally
      Stream.Free;
    end;
  except
    { This atlas can still be drawn from the native bitmap. }
  end;
  Bitmap.Free;
end;

function MapAtlasBitmap(Kind: TMapAtlasKind): Graphics.TBitmap;
begin
  Result := MapAtlases[Kind].Bitmap;
end;

procedure BindMapAtlasHandle(Kind: TMapAtlasKind; SourceDC: HDC);
begin
  with MapAtlases[Kind] do
    if Bitmap <> nil then
    begin
      NativeDC := SourceDC;
      try
        ScaledDC := Bitmap.Canvas.Handle;
      except
        ReleaseMapAtlas(MapAtlases[Kind]);
      end;
    end;
end;

procedure ReleaseMapAtlases;
var
  Kind: TMapAtlasKind;
begin
  MAPRENDER.ReleaseAtlases;
  for Kind := Low(Kind) to High(Kind) do
    ReleaseMapAtlas(MapAtlases[Kind]);
  HasMapAtlases := False;
end;

function FindScaledAtlasDC(SourceDC: HDC): HDC;
var
  Kind: TMapAtlasKind;
begin
  Result := 0;
  if not HasMapAtlases then Exit;
  for Kind := Low(Kind) to High(Kind) do
    with MapAtlases[Kind] do
      if (NativeDC = SourceDC) and (ScaledDC <> 0) then
      begin
        Result := ScaledDC;
        Exit;
      end;
end;

procedure MapSpriteBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);
var
  AtlasDC: HDC;
begin
  if MAPRENDER.TryMapSpriteBlt(DestDC, X, Y, W, H, SourceDC, SourceX, SourceY, RasterOp) then Exit;
  if MapScale = 1 then
    BitBlt(DestDC, X, Y, W, H, SourceDC, SourceX, SourceY, RasterOp)
  else
  begin
    X := X * 2;
    Y := Y * 2;
    AtlasDC := FindScaledAtlasDC(SourceDC);
    if (AtlasDC <> 0) and BitBlt(DestDC, X, Y, W * 2, H * 2, AtlasDC, SourceX * 2, SourceY * 2, RasterOp) then Exit;
    SetStretchBltMode(DestDC, COLORONCOLOR);
    StretchBlt(DestDC, X, Y, W * 2, H * 2, SourceDC, SourceX, SourceY, W, H, RasterOp);
  end;
end;

procedure MapSurfaceBlt(DestDC: HDC; X, Y, W, H: Integer; SourceDC: HDC; SourceX, SourceY: Integer;
  RasterOp: LongInt);
begin
  if MAPRENDER.TryMapSurfaceBlt(DestDC, X, Y, W, H, SourceDC, SourceX, SourceY, RasterOp) then Exit;
  BitBlt(DestDC, X * MapScale, Y * MapScale, W * MapScale, H * MapScale,
    SourceDC, SourceX * MapScale, SourceY * MapScale, RasterOp);
end;

type
  PByteArray = ^TByteArray;
  TByteArray = array[0..$3FFFFFFF] of Byte;

function ClampByte256(Value: Integer): Byte;
const
  FixedPoint88Max = 65280;
begin
  if Value <= 0 then Result := 0
  else if Value >= FixedPoint88Max then Result := 255
  else Result := Value shr 8;
end;

{ Separable centered Lanczos-2 2x upscaler (weights [-5, 60, 222, -21] / 256 at +/-0.25). }
procedure Upscale2xLanczos(Source, Dest: Graphics.TBitmap; SrcX, SrcY, W, H, DestX, DestY: Integer);
var
  Src24: Graphics.TBitmap;
  OwnsSrc24: Boolean;
  Tmp: PByteArray;
  TmpStride, BaseX, BaseY: Integer;
  X, Y, C, Xm2, Xm1, Xp1, Xp2, Ym2, Ym1, Yp1, Yp2: Integer;
  SrcRow, TmpRow, RowM2, RowM1, Row0, RowP1, RowP2, DstRow0, DstRow1: PByteArray;
  V0, V1: Integer;
begin
  if (W <= 0) or (H <= 0) or (Source = nil) or (Dest = nil) then Exit;
  if SrcX < 0 then begin Dec(DestX, SrcX * 2); Inc(W, SrcX); SrcX := 0; end;
  if SrcY < 0 then begin Dec(DestY, SrcY * 2); Inc(H, SrcY); SrcY := 0; end;
  if SrcX + W > Source.Width then W := Source.Width - SrcX;
  if SrcY + H > Source.Height then H := Source.Height - SrcY;
  if DestX < 0 then begin Inc(SrcX, (-DestX + 1) div 2); Dec(W, (-DestX + 1) div 2); DestX := 0; end;
  if DestY < 0 then begin Inc(SrcY, (-DestY + 1) div 2); Dec(H, (-DestY + 1) div 2); DestY := 0; end;
  if DestX + W * 2 > Dest.Width then W := (Dest.Width - DestX) div 2;
  if DestY + H * 2 > Dest.Height then H := (Dest.Height - DestY) div 2;
  if (W <= 0) or (H <= 0) then Exit;

  GdiFlush;
  Tmp := nil;
  TmpStride := 0;
  Src24 := nil;
  OwnsSrc24 := (Source.PixelFormat <> pf24bit) or (Source.HandleType <> bmDIB);
  try
    if OwnsSrc24 then
    begin
      Src24 := Graphics.TBitmap.Create;
      Src24.PixelFormat := pf24bit;
      Src24.Width := W;
      Src24.Height := H;
      BitBlt(Src24.Canvas.Handle, 0, 0, W, H, Source.Canvas.Handle, SrcX, SrcY, SRCCOPY);
      GdiFlush;
      BaseX := 0;
      BaseY := 0;
    end
    else
    begin
      Src24 := Source;
      BaseX := SrcX;
      BaseY := SrcY;
    end;

    TmpStride := W * 2 * 3;
    GetMem(Tmp, H * TmpStride);
    { Horizontal pass: W -> 2*W }
    for Y := 0 to H - 1 do
    begin
      SrcRow := Src24.ScanLine[BaseY + Y];
      TmpRow := @Tmp^[Y * TmpStride];
      for X := 0 to W - 1 do
      begin
        Xm2 := X - 2; if Xm2 < 0 then Xm2 := 0;
        Xm1 := X - 1; if Xm1 < 0 then Xm1 := 0;
        Xp1 := X + 1; if Xp1 >= W then Xp1 := W - 1;
        Xp2 := X + 2; if Xp2 >= W then Xp2 := W - 1;
        Xm2 := (BaseX + Xm2) * 3;
        Xm1 := (BaseX + Xm1) * 3;
        Xp1 := (BaseX + Xp1) * 3;
        Xp2 := (BaseX + Xp2) * 3;
        for C := 0 to 2 do
        begin
          V0 := -5 * SrcRow^[Xm2 + C] + 60 * SrcRow^[Xm1 + C] +
                222 * SrcRow^[(BaseX + X) * 3 + C] - 21 * SrcRow^[Xp1 + C] + 128;
          V1 := -21 * SrcRow^[Xm1 + C] + 222 * SrcRow^[(BaseX + X) * 3 + C] +
                60 * SrcRow^[Xp1 + C] - 5 * SrcRow^[Xp2 + C] + 128;
          TmpRow^[X * 6 + C] := ClampByte256(V0);
          TmpRow^[X * 6 + 3 + C] := ClampByte256(V1);
        end;
      end;
    end;

    { Vertical pass: H -> 2*H }
    for Y := 0 to H - 1 do
    begin
      Ym2 := Y - 2; if Ym2 < 0 then Ym2 := 0;
      Ym1 := Y - 1; if Ym1 < 0 then Ym1 := 0;
      Yp1 := Y + 1; if Yp1 >= H then Yp1 := H - 1;
      Yp2 := Y + 2; if Yp2 >= H then Yp2 := H - 1;
      RowM2 := @Tmp^[Ym2 * TmpStride];
      RowM1 := @Tmp^[Ym1 * TmpStride];
      Row0 := @Tmp^[Y * TmpStride];
      RowP1 := @Tmp^[Yp1 * TmpStride];
      RowP2 := @Tmp^[Yp2 * TmpStride];
      DstRow0 := Dest.ScanLine[DestY + Y * 2];
      DstRow1 := Dest.ScanLine[DestY + Y * 2 + 1];
      for X := 0 to TmpStride - 1 do
      begin
        V0 := -5 * RowM2^[X] + 60 * RowM1^[X] + 222 * Row0^[X] - 21 * RowP1^[X] + 128;
        V1 := -21 * RowM1^[X] + 222 * Row0^[X] + 60 * RowP1^[X] - 5 * RowP2^[X] + 128;
        DstRow0^[DestX * 3 + X] := ClampByte256(V0);
        DstRow1^[DestX * 3 + X] := ClampByte256(V1);
      end;
    end;
  finally
    if Tmp <> nil then FreeMem(Tmp, H * TmpStride);
    if OwnsSrc24 then Src24.Free;
  end;
end;

procedure BlitScaledUI(Image: TImage; DestX, DestY, W, H: Integer; Source: Graphics.TBitmap; SrcX, SrcY: Integer);
var
  Dest: Graphics.TBitmap;
begin
  if (UIScale = 2) and (Image.Picture.Graphic is TScaledBitmap) then
  begin
    Dest := Graphics.TBitmap(Image.Picture.Graphic);
    if Dest.PixelFormat <> pf24bit then Dest.PixelFormat := pf24bit;
    Upscale2xLanczos(Source, Dest, SrcX, SrcY, W, H, DestX * 2, DestY * 2);
  end
  else
    BitBlt(LogicalCanvas(Image).Handle, DestX, DestY, W, H, Source.Canvas.Handle, SrcX, SrcY, SRCCOPY);
end;

procedure MapPreviewTileBlt(Image: TImage; DestX, DestY, DestW, DestH: Integer; SourceDC: HDC;
  SrcX, SrcY, SrcW, SrcH: Integer; RasterOp: LongInt);
var
  DestDC: HDC;
  SavedDC: Integer;
  AtlasDC: HDC;
begin
  if (UIScale = 2) and (Image.Picture.Graphic is TScaledBitmap) then
  begin
    DestDC := Image.Canvas.Handle;
    SavedDC := SaveDC(DestDC);
    if SavedDC <> 0 then SetMapMode(DestDC, MM_TEXT);
    try
      AtlasDC := FindScaledAtlasDC(SourceDC);
      SetStretchBltMode(DestDC, COLORONCOLOR);
      if AtlasDC <> 0 then
      begin
        if (DestW = SrcW) and (DestH = SrcH) then
          BitBlt(DestDC, DestX * 2, DestY * 2, SrcW * 2, SrcH * 2, AtlasDC, SrcX * 2, SrcY * 2, RasterOp)
        else
          StretchBlt(DestDC, DestX * 2, DestY * 2, DestW * 2, DestH * 2,
            AtlasDC, SrcX * 2, SrcY * 2, SrcW * 2, SrcH * 2, RasterOp);
      end
      else
        StretchBlt(DestDC, DestX * 2, DestY * 2, DestW * 2, DestH * 2,
          SourceDC, SrcX, SrcY, SrcW, SrcH, RasterOp);
    finally
      if SavedDC <> 0 then RestoreDC(DestDC, SavedDC);
    end;
  end
  else if (DestW = SrcW) and (DestH = SrcH) then
    BitBlt(LogicalCanvas(Image).Handle, DestX, DestY, SrcW, SrcH, SourceDC, SrcX, SrcY, RasterOp)
  else
    StretchBlt(LogicalCanvas(Image).Handle, DestX, DestY, DestW, DestH, SourceDC, SrcX, SrcY, SrcW, SrcH, RasterOp);
end;

{ Draws a crisp supersampled circular rotate arrow on the build-menu rotation button while keeping
  the installed button's exact bevel frame and foreground/background palette (free-data or retail). }
procedure DrawBuildRotateGlyph(Image: TImage; DestX, DestY, W, H: Integer; Source: Graphics.TBitmap; Pressed: Boolean);
var
  Dest: Graphics.TBitmap;
  S, PW, PH, PX, PY, SX, SY, Alpha, InvA, FaceR, FaceG, FaceB, InkR, InkG, InkB: Integer;
  CenterColor, InkColor, C: COLORREF;
  Row: PByteArray;
  CX, CY, FX, FY, DX, DY, Dist, Shift: Single;
  InnerR, OuterR, TipX, TipY, B1X, B1Y, B2X, B2Y, E1, E2, E3: Single;
  Hit, Samples: Integer;
  BestDist, LumDiff: Integer;
  IX, IY, DR, DG, DB, Diff: Integer;
begin
  BlitScaledUI(Image, DestX, DestY, W, H, Source, 0, 0);
  if (W < 14) or (H < 14) then Exit;
  if (UIScale = 2) and (Image.Picture.Graphic is TScaledBitmap) then
  begin
    S := 2;
    Dest := Graphics.TBitmap(Image.Picture.Graphic);
  end
  else
  begin
    S := 1;
    if not (Image.Picture.Graphic is Graphics.TBitmap) then Exit;
    Dest := Graphics.TBitmap(Image.Picture.Graphic);
  end;
  if Dest.PixelFormat <> pf24bit then Dest.PixelFormat := pf24bit;
  GdiFlush;
  PW := W * S;
  PH := H * S;
  if (DestX < 0) or (DestY < 0) or (DestX * S + PW > Dest.Width) or (DestY * S + PH > Dest.Height) then Exit;

  { Sample face color from center of source button and highest-contrast glyph color inside the face. }
  CenterColor := GetPixel(Source.Canvas.Handle, W div 2, H div 2);
  FaceR := GetRValue(CenterColor);
  FaceG := GetGValue(CenterColor);
  FaceB := GetBValue(CenterColor);
  InkColor := CenterColor;
  BestDist := -1;
  for IY := 3 to H - 4 do
    for IX := 3 to W - 4 do
    begin
      C := GetPixel(Source.Canvas.Handle, IX, IY);
      DR := Integer(GetRValue(C)) - FaceR;
      DG := Integer(GetGValue(C)) - FaceG;
      DB := Integer(GetBValue(C)) - FaceB;
      Diff := DR * DR + DG * DG + DB * DB;
      if Diff > BestDist then
      begin
        BestDist := Diff;
        InkColor := C;
      end;
    end;
  if BestDist < 800 then Exit;
  InkR := GetRValue(InkColor);
  InkG := GetGValue(InkColor);
  InkB := GetBValue(InkColor);
  LumDiff := (InkR + InkG + InkB) - (FaceR + FaceG + FaceB);
  if (LumDiff > -40) and (LumDiff < 40) then Exit;

  if Pressed then Shift := 0.45 * S else Shift := 0.0;
  CX := (PW - 1) * 0.5 + Shift;
  CY := (PH - 1) * 0.5 + Shift;
  InnerR := 2.4 * S;
  OuterR := 4.8 * S;
  { Clear the interior face (inside the 2-logical-pixel bevel) and paint a crisp 4x4 SSAA rotate arrow. }
  TipX := CX + 4.9 * S;
  TipY := CY - 1.5 * S;
  B1X := CX + 1.0 * S;
  B1Y := CY - 2.3 * S;
  B2X := CX + 4.6 * S;
  B2Y := CY - 5.6 * S;
  for PY := 2 * S to PH - 2 * S - 1 do
  begin
    Row := Dest.ScanLine[DestY * S + PY];
    for PX := 2 * S to PW - 2 * S - 1 do
    begin
      Hit := 0;
      Samples := 0;
      for SY := 0 to 3 do
        for SX := 0 to 3 do
        begin
          Inc(Samples);
          FX := PX + (SX + 0.5) * 0.25;
          FY := PY + (SY + 0.5) * 0.25;
          DX := FX - CX;
          DY := FY - CY;
          Dist := Sqrt(DX * DX + DY * DY);
          { Clockwise 275-degree arc: open on lower-right, with a bold arrowhead at upper-right. }
          if (Dist >= InnerR) and (Dist <= OuterR) then
          begin
            if (DX > 0) and (DY > -1.3 * S) and (DY < DX * 1.15) then
              { gap before arrow tail }
            else
              Inc(Hit);
          end
          else
          begin
            { Triangle test for arrowhead (Tip, B1, B2) }
            E1 := (FX - B1X) * (TipY - B1Y) - (FY - B1Y) * (TipX - B1X);
            E2 := (FX - B2X) * (B1Y - B2Y) - (FY - B2Y) * (B1X - B2X);
            E3 := (FX - TipX) * (B2Y - TipY) - (FY - TipY) * (B2X - TipX);
            if ((E1 >= 0) and (E2 >= 0) and (E3 >= 0)) or ((E1 <= 0) and (E2 <= 0) and (E3 <= 0)) then
              Inc(Hit);
          end;
        end;
      Alpha := (Hit * 255) div Samples;
      InvA := 255 - Alpha;
      Row^[(DestX * S + PX) * 3] := (FaceB * InvA + InkB * Alpha + 127) div 255;
      Row^[(DestX * S + PX) * 3 + 1] := (FaceG * InvA + InkG * Alpha + 127) div 255;
      Row^[(DestX * S + PX) * 3 + 2] := (FaceR * InvA + InkR * Alpha + 127) div 255;
    end;
  end;
end;

destructor TUpscaledBitmap.Destroy;
begin
  FCached.Free;
  inherited Destroy;
end;

{$IFOPT Q+}{$DEFINE PLUSVIEW_RESTORE_Q}{$Q-}{$ENDIF}
function TUpscaledBitmap.ComputeHash: LongWord;
const
  FnvOffsetBasis = $811C9DC5;
  FnvPrime = $01000193;
var
  Y, X, RowBytes: Integer;
  Row: PByteArray;
  H: LongWord;
begin
  H := FnvOffsetBasis;
  RowBytes := Width * 3;
  for Y := 0 to Height - 1 do
  begin
    Row := ScanLine[Y];
    for X := 0 to RowBytes - 1 do
      H := (H xor Row^[X]) * FnvPrime;
  end;
  Result := H;
end;
{$IFDEF PLUSVIEW_RESTORE_Q}{$UNDEF PLUSVIEW_RESTORE_Q}{$Q+}{$ENDIF}

procedure TUpscaledBitmap.Draw(DestCanvas: TCanvas; const Bounds: TRect);
var
  Hash: LongWord;
begin
  if (UIScale = 2) and (Width > 0) and (Height > 0) and
    (Bounds.Right - Bounds.Left = Width * 2) and (Bounds.Bottom - Bounds.Top = Height * 2) then
  begin
    if PixelFormat <> pf24bit then PixelFormat := pf24bit;
    GdiFlush;
    Hash := ComputeHash;
    if (FCached = nil) or (FCachedW <> Width) or (FCachedH <> Height) or (FCachedHash <> Hash) then
    begin
      if FCached = nil then FCached := Graphics.TBitmap.Create;
      FCached.PixelFormat := pf24bit;
      FCached.Width := Width * 2;
      FCached.Height := Height * 2;
      Upscale2xLanczos(Self, FCached, 0, 0, Width, Height, 0, 0);
      FCachedW := Width;
      FCachedH := Height;
      FCachedHash := Hash;
    end;
    BitBlt(DestCanvas.Handle, Bounds.Left, Bounds.Top, Width * 2, Height * 2,
      FCached.Canvas.Handle, 0, 0, SRCCOPY);
  end
  else
    inherited Draw(DestCanvas, Bounds);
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
      SetWindowExtEx(DC, 1, 1, nil);
      SetViewportExtEx(DC, UIScale, UIScale, nil);
      SetStretchBltMode(DC, HALFTONE);
      SetBrushOrgEx(DC, 0, 0, nil);
    end;
  end;
  LogicalCanvas := Canvas;
end;

function KeptDC(Canvas: TCanvas): HDC;
begin
  if Canvas.LockCount = 0 then Canvas.Lock;
  Result := Canvas.Handle;
end;

procedure ShowImagePart(Image: TImage; Left, Top, Width, Height: Integer);
var
  Window: HWND;
  DC: HDC;
  Scale: Integer;
begin
  if not Image.Visible or not Image.Parent.HandleAllocated then Exit;
  Scale := BitmapScale(Image);
  if Width > Image.Width div Scale - Left then Width := Image.Width div Scale - Left;
  if Height > Image.Height div Scale - Top then Height := Image.Height div Scale - Top;
  Window := Image.Parent.Handle;
  DC := GetDCEx(Window, 0, DCX_CACHE or DCX_CLIPCHILDREN);
  if DC = 0 then Exit;
  StretchBlt(DC, Image.Left + Left * Scale, Image.Top + Top * Scale, Width * Scale, Height * Scale,
    LogicalCanvas(Image).Handle, Left, Top, Width, Height, SRCCOPY);
  ReleaseDC(Window, DC);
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
  Temp: Graphics.TBitmap;
begin
  if UIScale = 1 then Exit;
  W := Image.Width * UIScale;
  H := Image.Height * UIScale;
  if (BitmapScale(Image) > 1) and
    (Image.Picture.Width = W) and (Image.Picture.Height = H) then Exit;
  Bitmap := TScaledBitmap.Create;
  try
    Bitmap.PixelFormat := pf24bit;
    Bitmap.Width := W;
    Bitmap.Height := H;
    if (UIScale = 2) and (BitmapScale(Image) = 1) and (Image.Canvas <> nil) then
    begin
      Temp := Graphics.TBitmap.Create;
      try
        Temp.PixelFormat := pf24bit;
        Temp.Width := Image.Width;
        Temp.Height := Image.Height;
        BitBlt(Temp.Canvas.Handle, 0, 0, Image.Width, Image.Height, Image.Canvas.Handle, 0, 0, SRCCOPY);
        Upscale2xLanczos(Temp, Bitmap, 0, 0, Image.Width, Image.Height, 0, 0);
      finally
        Temp.Free;
      end;
    end
    else
    begin
      DC := Bitmap.Canvas.Handle;
      SetStretchBltMode(DC, HALFTONE);
      SetBrushOrgEx(DC, 0, 0, nil);
      if Image.Canvas <> nil then
        StretchBlt(DC, 0, 0, W, H, LogicalCanvas(Image).Handle, 0, 0,
          Image.Width, Image.Height, SRCCOPY);
    end;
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
  Upscaled: TUpscaledBitmap;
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
    if not (Image.Picture.Graphic is TUpscaledBitmap) then
    begin
      Upscaled := TUpscaledBitmap.Create;
      try
        Upscaled.PixelFormat := pf24bit;
        Upscaled.Width := Image.Width;
        Upscaled.Height := Image.Height;
        BitBlt(Upscaled.Canvas.Handle, 0, 0, Image.Width, Image.Height, Image.Canvas.Handle, 0, 0, SRCCOPY);
        Image.Picture.Graphic := Upscaled;
      finally
        Upscaled.Free;
      end;
    end;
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
const
  MainIconBarHeight = 59;
begin
  if Panel.Left + Panel.Width > Main.Left + WindowWidth then
    Panel.Left := Main.Left + WindowWidth - Panel.Width;
  if Panel.Left < Main.Left then Panel.Left := Main.Left;
  { Below the row of icons if there is room, so that they stay usable. }
  if Panel.Top < Main.Top + MainIconBarHeight * UIScale then Panel.Top := Main.Top + MainIconBarHeight * UIScale;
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

type
  TWindowList = class
    procedure Update(Sender: TObject);
    procedure HidePanels(Sender: TObject);
    procedure ShowPanels(Sender: TObject);
  end;

var
  GameWindow: TForm; { the owner of the game's other windows; nil until OwnPanels }
  StartPicture: TForm; { their owner before a game }
  Unowned: array of TForm; { these two and the others that fill the screen }
  WindowEvents: HHOOK;

function ClassOf(Window: HWND): string;
var
  Name: array[0..63] of Char;
begin
  SetString(Result, Name, GetClassName(Window, Name, SizeOf(Name)));
end;

function IsUnowned(Window: HWND): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 0 to High(Unowned) do
    if Unowned[I].ClassNameIs(ClassOf(Window)) then Exit;
  Result := False;
end;

{ Delphi gives new forms, file dialogs and messages to the application's hidden window. A click on the game would hide
  them, while a window stays above its owner. Wine tells the window manager the owner when it first shows a window. }
procedure FindOwner(Window: HWND; New: Boolean);
var
  Owner: HWND;
  Main: TForm;
begin
  if GetWindow(Window, GW_OWNER) <> Application.Handle then Exit;
  Owner := 0;
  { File dialogs and messages belong to the window that asks. }
  if New and ((ClassOf(Window) = '#32770') or (ClassOf(Window) = 'TMessageForm')) then Owner := GetActiveWindow;
  if GameWindow.Visible then Main := GameWindow else Main := StartPicture;
  if Main.Visible and not IsUnowned(Window) and ((Owner = 0) or IsUnowned(Owner)) then Owner := Main.Handle;
  if Owner <> 0 then SetWindowLong(Window, GWL_HWNDPARENT, Owner);
end;

{ Wine brings a window to the front only if no visible one comes before it, but the collapsed hint, compass and
  details of a building are always visible. So none of the game's windows may stay on top of all others. }
procedure LeaveTop(Window: HWND);
begin
  if GetWindowLong(Window, GWL_EXSTYLE) and WS_EX_TOPMOST <> 0 then
    SetWindowPos(Window, HWND_NOTOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
end;

function WindowEvent(Code: Integer; Window: WPARAM; Details: LPARAM): LRESULT; stdcall;
begin
  if (Code = HCBT_CREATEWND) or (Code = HCBT_ACTIVATE) then FindOwner(Window, Code = HCBT_CREATEWND);
  if Code = HCBT_ACTIVATE then LeaveTop(Window);
  Result := CallNextHookEx(WindowEvents, Code, Window, Details);
end;

procedure OwnPanels(Game, Picture: TForm; const FullScreen: array of Pointer);
var
  I: Integer;
begin
  GameWindow := Game;
  StartPicture := Picture;
  SetLength(Unowned, Length(FullScreen) + 2);
  Unowned[0] := Game;
  Unowned[1] := Picture;
  for I := 0 to High(FullScreen) do Unowned[I + 2] := TForm(FullScreen[I]);
  for I := 0 to Screen.FormCount - 1 do
  begin
    if not IsUnowned(Screen.Forms[I].Handle) then
      SetWindowLong(Screen.Forms[I].Handle, GWL_HWNDPARENT, Game.Handle);
    LeaveTop(Screen.Forms[I].Handle);
  end;
  WindowEvents := SetWindowsHookEx(WH_CBT, WindowEvent, 0, GetCurrentThreadId);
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

var
  WindowList: TWindowList;

procedure ListOneWindow;
begin
  if WindowList = nil then WindowList := TWindowList.Create;
  Screen.OnActiveFormChange := WindowList.Update;
  Application.OnMinimize := WindowList.HidePanels;
  Application.OnRestore := WindowList.ShowPanels;
  WindowList.Update(nil);
end;

initialization
finalization
  if WindowEvents <> 0 then UnhookWindowsHookEx(WindowEvents);
  if WindowList <> nil then
  begin
    if Screen <> nil then Screen.OnActiveFormChange := nil;
    if Application <> nil then
    begin
      Application.OnMinimize := nil;
      Application.OnRestore := nil;
    end;
    FreeAndNil(WindowList);
  end;
end.
