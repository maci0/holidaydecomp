unit LANCURS;
{ Shows each player of a LAN game where the other one points. The pointer travels as a place on the island, so the
  two may look at it from different sides and in different sizes. }
interface
uses Windows, Classes, ExtCtrls;

procedure ShareCursor(MapImage: TImage);
{ Draws into the map's bitmap. Area is what it covers there in map pixels, empty if nothing. }
procedure DrawOtherCursor(MapImage: TImage; var Area: TRect);
{ Puts back the pixels below. }
procedure EraseOtherCursor(MapImage: TImage);

implementation
uses Controls, Forms, Graphics, Math, SysUtils,
  BAUMENU, DARSTELL, DATEN, GFX, HDVIEW, LANCODE, LANPLAY, MAP, PERFVIEW;

const
  AcrossUnits = 64; { of TLanCursor in one tile }
  GlideTime = 40; { milliseconds until about two thirds of the way are done }
  LongestGlide = 12; { tiles; anything further is a new place }
  NameLeft = 11;
  NameTop = 15;
  { Indexed by the color of a company, as on the start window. }
  CompanyColors: array[1..8] of TColor =
    ($0000E8F8, $002090F8, $002020E0, $00B03090, $00C080F8, $00E8D020, $00E05020, $0030B030);

type
  TPlace = record
    X, Y, Height: Extended; { tiles, and map pixels above the sea }
  end;

var
  Shown: TPlace;
  Showing, Drawn: Boolean;
  ShownAt: Extended;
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
        X := 32 * (Difference + ViewportParityBias);
        Y := 16 * Sum;
      end;
    1:
      begin
        X := 32 * Sum;
        Y := 16 * (20 - Difference - ViewportParityBias);
      end;
    2:
      begin
        X := 32 * (20 - Difference - ViewportParityBias);
        Y := 16 * (26 - Sum);
      end;
  else
    X := 32 * (26 - Sum);
    Y := 16 * (Difference + ViewportParityBias);
  end;
  X := X + HDColumnInset * 32;
  Y := Y + HDRowInset * 16 - 9; { the game counts heights from one step below the sea }
end;

{ The same from every side: the mean of the tile's corners. }
function HeightAt(X, Y: Integer): Extended;
var
  Left, Top: Integer;
begin
  Left := GFX.MaxInt32(X - 1, 0);
  Top := GFX.MaxInt32(Y - 1, 0);
  Result := (TerrainHeightMap^[X, Y] + TerrainHeightMap^[Left, Y] + TerrainHeightMap^[X, Top] +
    TerrainHeightMap^[Left, Top]) * 9 / 4;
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
    Cursor.TileX := Cell.X;
    Cursor.TileY := Cell.Y;
    Cursor.AcrossX := Across((X * YStepY - Y * YStepX) / Area);
    Cursor.AcrossY := Across((Y * XStepX - X * XStepY) / Area);
  end;
  LANPLAY.SendCursor(Cursor, OnMap);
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

procedure DrawOtherCursor(MapImage: TImage; var Area: TRect);
var
  Cursor: TLanCursor;
  Target: TPlace;
  Now, Part, X, Y: Extended;
  Company: Integer;
  Color: TColor;
  Map: HDC;
begin
  Area := Rect(0, 0, 0, 0);
  if not LanMatch or not LANPLAY.OtherCursor(Cursor) then
  begin
    Showing := False;
    Exit;
  end;
  Target.X := Cursor.TileX + Cursor.AcrossX / AcrossUnits;
  Target.Y := Cursor.TileY + Cursor.AcrossY / AcrossUnits;
  Target.Height := HeightAt(Cursor.TileX, Cursor.TileY);
  Now := Milliseconds;
  Part := 1;
  if Showing and (Abs(Target.X - Shown.X) + Abs(Target.Y - Shown.Y) < LongestGlide) then
    Part := 1 - Exp((ShownAt - Now) / GlideTime);
  if not Showing then Shown := Target;
  Shown.X := Shown.X + (Target.X - Shown.X) * Part;
  Shown.Y := Shown.Y + (Target.Y - Shown.Y) * Part;
  Shown.Height := Shown.Height + (Target.Height - Shown.Height) * Part;
  ShownAt := Now;
  Showing := True;

  ProjectFlat(Shown.X, Shown.Y, X, Y);
  DrawnLeft := Round(X * MapScale);
  DrawnTop := Round((Y - Shown.Height) * MapScale);
  if LanGuest then Company := 1 else Company := 2;
  Color := CompanyColors[OwnerColorState.PlayerColorOrder[Company - 1]];
  if (Picture = nil) or (PictureName <> TileOwnerDisplayNames[Company]) or (PictureColor <> Color) then
    PaintPicture(TileOwnerDisplayNames[Company], Color);
  if (DrawnLeft + Picture.Width <= 0) or (DrawnTop + Picture.Height <= 0) or (DrawnLeft >= HDMapWidth * MapScale) or
    (DrawnTop >= HDMapHeight * MapScale) then Exit;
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
  BitBlt(MapImage.Canvas.Handle, DrawnLeft, DrawnTop, Below.Width, Below.Height, Below.Canvas.Handle, 0, 0, SRCCOPY);
end;

initialization
finalization
  Picture.Free;
  Mask.Free;
  Below.Free;
end.
