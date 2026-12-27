unit LANCURS;
{ Shows each player of a LAN game where the other one points. The pointer travels as a place on the island, so the
  two may look at it from different sides and in different sizes. }
interface
uses Windows, Classes, ExtCtrls, Graphics;

{ Tells the other game where this player points and which part of the island shows. }
procedure ShareCursor(MapImage: TImage);
{ Draws into the map's bitmap. Area is what it covers there in map pixels, empty if nothing. }
procedure DrawOtherCursor(MapImage: TImage; var Area: TRect);
{ Puts back the pixels below. }
procedure EraseOtherCursor(MapImage: TImage);
{ How far to scroll the map until the middle shows where the other player points. False if that is not on the island. }
function FindOtherCursor(var DeltaX, DeltaY: Integer): Boolean;
{ Player 1 is the host's. }
procedure DescribePlayer(Player: Integer; var Name: string; var Color: TColor);

implementation
uses Forms, Math, SysUtils,
  BAUMENU, DARSTELL, DATEN, GFX, MAPRENDER, PLUSVIEW, INFOBOXU, LANCODE, LANPLAY, MAP;

const
  AcrossUnits = 64; { of TLanCursor in one tile }
  TileHalfWidth = 32;
  TileHalfHeight = 16;
  TileFullWidth = TileHalfWidth * 2;
  TileFullHeight = TileHalfHeight * 2;
  HeightStepPixels = 9;
  NameLeft = 11;
  NameTop = 15;
  { Indexed by the color of a company, as on the start window. }
  CompanyColors: array[1..8] of TColor =
    ($0000E8F8, $002090F8, $002020E0, $00B03090, $00C080F8, $00E8D020, $00E05020, $0030B030);

var
  Drawn: Boolean;
  Picture, Mask, Below: TBitmap;
  PictureName: string;
  PictureColor: TColor;
  DrawnLeft, DrawnTop: Integer;

{ Where a place at sea level lies in the view, in map pixels. The middle of a tile has whole numbers. }
procedure ProjectFlat(TileX, TileY: Extended; var X, Y: Extended);
var
  Sum, Difference: Extended;
begin
  Sum := TileX - ViewportOriginXSigned + TileY - ViewportOriginYSigned;
  Difference := TileX - ViewportOriginXSigned - (TileY - ViewportOriginYSigned);
  case Byte(MapFacing) of
    0:
      begin
        X := TileHalfWidth * (Difference + ViewportParityBias);
        Y := TileHalfHeight * Sum;
      end;
    1:
      begin
        X := TileHalfWidth * Sum;
        Y := TileHalfHeight * (20 - Difference - ViewportParityBias);
      end;
    2:
      begin
        X := TileHalfWidth * (20 - Difference - ViewportParityBias);
        Y := TileHalfHeight * (26 - Sum);
      end;
  else
    X := TileHalfWidth * (26 - Sum);
    Y := TileHalfHeight * (Difference + ViewportParityBias);
  end;
  X := X + HDColumnInset * TileHalfWidth;
  Y := Y + HDRowInset * TileHalfHeight - HeightStepPixels; { the game counts heights from one step below the sea }
end;

{ The same from every side: the mean of the tile's corners. }
function HeightAt(X, Y: Integer): Extended;
var
  Left, Top: Integer;
begin
  Left := GFX.MaxInt32(X - 1, 0);
  Top := GFX.MaxInt32(Y - 1, 0);
  Result := (TerrainHeightMap^[X, Y] + TerrainHeightMap^[Left, Y] + TerrainHeightMap^[X, Top] +
    TerrainHeightMap^[Left, Top]) * HeightStepPixels / 4;
end;

{ The place in the middle of the map, and how far the view reaches from there at sea level. }
procedure ShareView;
var
  Across, Down, Sum, Difference, X, Y, NearX, NearY, Beyond: Integer;
  View: TLanView;
  Info: INFOBOXU.TInfobox2;
begin
  Across := HDMapWidth div TileFullWidth - HDColumnInset;
  Down := HDMapHeight div TileFullHeight - HDRowInset;
  case Byte(MapFacing) of
    0:
      begin
        Difference := Across - ViewportParityBias;
        Sum := Down;
      end;
    1:
      begin
        Sum := Across;
        Difference := 20 - ViewportParityBias - Down;
      end;
    2:
      begin
        Difference := 20 - ViewportParityBias - Across;
        Sum := 26 - Down;
      end;
  else
    Sum := 26 - Across;
    Difference := Down - ViewportParityBias;
  end;
  X := ViewportOriginXSigned + (Sum + Difference) div 2;
  Y := ViewportOriginYSigned + (Sum - Difference) div 2;
  NearX := GFX.MaxInt32(0, GFX.MinInt32(X, LanSide - 1));
  NearY := GFX.MaxInt32(0, GFX.MinInt32(Y, LanSide - 1));
  Beyond := Abs(NearX - X) + Abs(NearY - Y);
  View.TileX := NearX;
  View.TileY := NearY;
  if Byte(MapFacing) in [0, 2] then
  begin
    View.Sum := HDMapHeight div TileFullHeight + Beyond;
    View.Difference := HDMapWidth div TileFullWidth + Beyond;
  end
  else
  begin
    View.Sum := HDMapWidth div TileFullWidth + Beyond;
    View.Difference := HDMapHeight div TileFullHeight + Beyond;
  end;
  { A closed window has no height. }
  View.WholeMap := TForm(OverviewMapFormPtr).Height > 0;
  Info := INFOBOXU.TInfobox2(InfoBoxFormPtr);
  View.Everything := (TForm(FinanceMenuFormPtr).Height > 0) or (Info.InfoBoxActive <> 0);
  View.Ratings := (DATEN.MapOverlayFlags[DATEN.MapOverlayRating] <> 0) and (DATEN.OwnershipOverlayFlag = 0);
  LANPLAY.SendView(View);
end;

procedure ShareCursor(MapImage: TImage);
var
  Main: TForm;
  Point: TPoint;
  Cell: GFX.TSignedMapPoint;
  Cursor: TLanCursor;
  X, Y, MiddleX, MiddleY, XStepX, XStepY, YStepX, YStepY, Area: Extended;
  OnMap: Boolean;

  function Across(Tiles: Extended): ShortInt;
  begin
    Result := Round(Max(-127, Min(127, Tiles * AcrossUnits)));
  end;

begin
  if not LANPLAY.Connected then Exit;
  Main := TForm(MapImage.Parent);
  GetCursorPos(Point);
  OnMap := WindowFromPoint(Point) = Main.Handle;
  Point := Main.ScreenToClient(Point);
  OnMap := OnMap and PtInRect(MapImage.BoundsRect, Point);
  FillChar(Cursor, SizeOf(Cursor), 0);
  if OnMap then
  begin
    ReadCursorMapCell(Cell);
    OnMap := (Cell.X >= 0) and (Cell.Y >= 0) and (Cell.X < LanSide) and (Cell.Y < LanSide);
  end;
  if OnMap then
  begin
    ProjectFlat(Cell.X, Cell.Y, MiddleX, MiddleY);
    ProjectFlat(Cell.X + 1, Cell.Y, XStepX, XStepY);
    ProjectFlat(Cell.X, Cell.Y + 1, YStepX, YStepY);
    XStepX := XStepX - MiddleX;
    XStepY := XStepY - MiddleY;
    YStepX := YStepX - MiddleX;
    YStepY := YStepY - MiddleY;
    X := (Point.X - MapImage.Left) / MapScale - MiddleX;
    Y := (Point.Y - MapImage.Top) / MapScale - MiddleY + HeightAt(Cell.X, Cell.Y);
    Area := XStepX * YStepY - XStepY * YStepX;
    if Abs(Area) < 1E-6 then
      OnMap := False
    else
    begin
      Cursor.TileX := Cell.X;
      Cursor.TileY := Cell.Y;
      Cursor.AcrossX := Across((X * YStepY - Y * YStepX) / Area);
      Cursor.AcrossY := Across((Y * XStepX - X * XStepY) / Area);
    end;
  end;
  LANPLAY.SendCursor(Cursor, OnMap);
  ShareView;
end;

{ An arrow in the player's color with the name below. The mask is black where the picture covers the map. }
procedure PaintPicture(const Name: string; Color: TColor);
const
  Arrow: array[0..6] of TPoint = ((X: 0; Y: 0), (X: 0; Y: 16), (X: 4; Y: 12), (X: 7; Y: 18), (X: 10; Y: 17),
    (X: 7; Y: 11), (X: 12; Y: 11));
var
  Points: array[0..6] of TPoint;
  I, X, Y, NameWidth: Integer;

  procedure Prepare(Bitmap: TBitmap; Back: TColor);
  begin
    Bitmap.Width := (NameLeft + 4) * UIScale + NameWidth;
    Bitmap.Height := (NameTop + 18) * UIScale;
    Bitmap.Canvas.Brush.Style := bsSolid;
    Bitmap.Canvas.Brush.Color := Back;
    Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
    Bitmap.Canvas.Pen.Color := clBlack;
    Bitmap.Canvas.Pen.Width := UIScale;
  end;

  procedure Outline(Canvas: TCanvas);
  var
    DX, DY: Integer;
  begin
    Canvas.Polygon(Points);
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Color := clBlack;
    for DX := -1 to 1 do
      for DY := -1 to 1 do Canvas.TextOut(X + DX * UIScale, Y + DY * UIScale, Name);
  end;

begin
  PictureName := Name;
  PictureColor := Color;
  if Picture = nil then
  begin
    Picture := TBitmap.Create;
    Picture.PixelFormat := pf24bit;
    Mask := TBitmap.Create;
    Mask.PixelFormat := pf24bit;
    Below := TBitmap.Create;
    Below.PixelFormat := pf24bit;
  end;
  Picture.Canvas.Font.Name := 'Arial';
  Picture.Canvas.Font.Style := [fsBold];
  Picture.Canvas.Font.Height := -11 * UIScale;
  { Smoothed letters would leave a fringe around the mask. }
  Mask.Canvas.Font := Picture.Canvas.Font;
  NameWidth := Picture.Canvas.TextWidth(Name);
  for I := Low(Arrow) to High(Arrow) do
  begin
    Points[I].X := Arrow[I].X * UIScale;
    Points[I].Y := Arrow[I].Y * UIScale;
  end;
  X := NameLeft * UIScale;
  Y := NameTop * UIScale;
  Prepare(Mask, clWhite);
  Mask.Canvas.Brush.Color := clBlack;
  Outline(Mask.Canvas);
  Prepare(Picture, clBlack);
  Picture.Canvas.Brush.Color := Color;
  Picture.Canvas.Polygon(Points);
  Picture.Canvas.Brush.Style := bsClear;
  Picture.Canvas.Font.Color := clWhite;
  Picture.Canvas.TextOut(X, Y, Name);
  Below.Width := Picture.Width;
  Below.Height := Picture.Height;
end;

procedure DescribePlayer(Player: Integer; var Name: string; var Color: TColor);
var
  Company, ColorIndex: Integer;
begin
  if LanCoop then Company := 1 else Company := Player;
  Name := LanNames[Player];
  if Name = '' then Name := LanCompanyName(Player);
  ColorIndex := OwnerColorState.PlayerColorOrder[Company - 1];
  if (ColorIndex < Low(CompanyColors)) or (ColorIndex > High(CompanyColors)) then
    ColorIndex := Low(CompanyColors);
  Color := CompanyColors[ColorIndex];
end;

function FindOtherCursor(var DeltaX, DeltaY: Integer): Boolean;
var
  Cursor: TLanCursor;
  X, Y: Extended;
begin
  Result := LANPLAY.OtherCursor(Cursor);
  if not Result then Exit;
  ProjectFlat(Cursor.TileX, Cursor.TileY, X, Y);
  DeltaX := Round((X - HDMapWidth div 2) / TileHalfWidth);
  DeltaY := Round((Y - HeightAt(Cursor.TileX, Cursor.TileY) - HDMapHeight div 2) / TileHalfHeight);
end;

procedure DrawOtherCursor(MapImage: TImage; var Area: TRect);
var
  Cursor: TLanCursor;
  X, Y: Extended;
  Name: string;
  Color: TColor;
  Map: HDC;
begin
  Area := Rect(0, 0, 0, 0);
  if not LanMatch or not LANPLAY.OtherCursor(Cursor) then Exit;
  ProjectFlat(Cursor.TileX + Cursor.AcrossX / AcrossUnits, Cursor.TileY + Cursor.AcrossY / AcrossUnits, X, Y);
  DrawnLeft := Round(X * MapScale);
  DrawnTop := Round((Y - HeightAt(Cursor.TileX, Cursor.TileY)) * MapScale);
  DescribePlayer(2 - Ord(LanGuest), Name, Color);
  if (Picture = nil) or (PictureName <> Name) or (PictureColor <> Color) then
    PaintPicture(Name, Color);
  if (DrawnLeft + Picture.Width <= 0) or (DrawnTop + Picture.Height <= 0) or (DrawnLeft >= HDMapWidth * MapScale) or
    (DrawnTop >= HDMapHeight * MapScale) then Exit;
  if MAPRENDER.MapReady then
  begin
    Map := MAPRENDER.FrameDC;
    BitBlt(Map, DrawnLeft, DrawnTop, Mask.Width, Mask.Height, Mask.Canvas.Handle, 0, 0, SRCAND);
    BitBlt(Map, DrawnLeft, DrawnTop, Picture.Width, Picture.Height, Picture.Canvas.Handle, 0, 0, SRCPAINT);
    GdiFlush;
    Drawn := True;
    Area := Rect(DrawnLeft, DrawnTop, DrawnLeft + Picture.Width, DrawnTop + Picture.Height);
    Exit;
  end;
  Map := MapImage.Canvas.Handle;
  BitBlt(Below.Canvas.Handle, 0, 0, Below.Width, Below.Height, Map, DrawnLeft, DrawnTop, SRCCOPY);
  BitBlt(Map, DrawnLeft, DrawnTop, Mask.Width, Mask.Height, Mask.Canvas.Handle, 0, 0, SRCAND);
  BitBlt(Map, DrawnLeft, DrawnTop, Picture.Width, Picture.Height, Picture.Canvas.Handle, 0, 0, SRCPAINT);
  Drawn := True;
  Area := Rect(DrawnLeft div MapScale - 1, DrawnTop div MapScale - 1, (DrawnLeft + Picture.Width) div MapScale + 1,
    (DrawnTop + Picture.Height) div MapScale + 1);
end;

procedure EraseOtherCursor(MapImage: TImage);
begin
  if not Drawn then Exit;
  Drawn := False;
  if MAPRENDER.MapReady then
    MAPRENDER.CopyDibRect(MAPRENDER.FrameSurface^, MAPRENDER.BackingSurface^,
      DrawnLeft, DrawnTop, DrawnLeft + Picture.Width, DrawnTop + Picture.Height)
  else
    BitBlt(MapImage.Canvas.Handle, DrawnLeft, DrawnTop, Below.Width, Below.Height, Below.Canvas.Handle, 0, 0, SRCCOPY);
end;

initialization
finalization
  Picture.Free;
  Mask.Free;
  Below.Free;
end.
