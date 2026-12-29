unit PAINT;
{ Shapes, letters and pictures with smooth edges, drawn into memory. GDI has no smooth edges, and its text differs
  between systems. Positions are in pixels from the top left. }

interface

uses Windows, Classes;

type
  TInk = LongWord; { $RRGGBB }
  TInks = array[0..MaxInt div 4 - 1] of TInk;
  PInks = ^TInks;
  { A picture in memory that GDI can use through DC. Everything drawn stays inside Clip. }
  TSheet = class
  private
    FBitmap, FFormer: HBITMAP;
    FRaw: Boolean;
  public
    DC: HDC;
    Inks: PInks; { rows from the top, without gaps }
    Width, Height: Integer;
    Clip: TRect;
    constructor Create(AWidth, AHeight: Integer);
    { Memory-only sheet without a GDI DC or DIBSection, for fast caches and offscreen buffers. }
    constructor CreateRaw(AWidth, AHeight: Integer);
    destructor Destroy; override;
    { Copies Area to the same place. Both sheets have the same size. }
    procedure Take(From: TSheet; const Area: TRect);
    { Copies SrcArea from From to (DstX, DstY). Sheets may have different sizes. }
    procedure TakeFrom(From: TSheet; const SrcArea: TRect; DstX, DstY: Integer);
    { The smallest part of Area that holds every difference, else an empty one. }
    function Difference(From: TSheet; const Area: TRect): TRect;
    procedure Fill(const Area: TRect; Ink: TInk);
    { Shrinks or enlarges the whole picture. }
    procedure Fit(From: TSheet);
  end;
  { x' = A x + C y + X, y' = B x + D y + Y }
  TTurn = record
    A, B, C, D, X, Y: Double;
  end;
  { Closed outlines. Where two overlap in opposite directions there is a hole. Coordinates pass through Turn. }
  TShape = class
  private
    FEdges: array of record X0, Y0, X1, Y1: Single end;
    FCount: Integer;
    FStartX, FStartY, FX, FY: Double; { after Turn }
    procedure Edge(X, Y: Double);
  public
    Turn: TTurn;
    constructor Create;
    procedure Clear; { keeps Turn }
    procedure Move(X, Y: Double);
    procedure Line(X, Y: Double);
    procedure Quad(X1, Y1, X, Y: Double);
    procedure Cubic(X1, Y1, X2, Y2, X, Y: Double);
    { Angles in degrees, clockwise from the right. Draws a line to the start of the arc. }
    procedure Arc(X, Y, Radius, First, Last: Double);
    procedure Close;
    procedure Box(X, Y, W, H, Radius: Double; Hole: Boolean = False);
    procedure Circle(X, Y, Radius: Double; Hole: Boolean = False);
    { A line with round ends. }
    procedure Stroke(X0, Y0, X1, Y1, Wide: Double);
    { The outline in an SVG path of absolute M, L, H, V, Q, C and Z. }
    procedure Path(const Data: string);
    { Alpha 256 is solid. }
    procedure Draw(Sheet: TSheet; Ink: TInk; Alpha: Integer = 256);
  end;
  { A letter as levels from 0 to 255. Left and Top are from its place on the base line. }
  TMask = record
    Left, Top, Width, Height: Integer;
    Levels: array of Byte;
  end;
  PMask = ^TMask;
  { The letters of one size that were needed so far, each at the four quarters of a pixel. }
  TMasks = class
    Size: Double;
    List: array of PMask;
    destructor Destroy; override;
  end;
  { A TrueType font from the program's resources. }
  TFace = class
  private
    FFile: TResourceStream;
    FGlyf, FLoca, FHmtx, FKern: PChar;
    FLong: Boolean;
    FMetrics, FPairs: Integer;
    FGlyphs: array[Char] of Word;
    FMasks: TList; { of TMasks }
    function Data(Glyph: Integer): PChar;
    function MasksOf(Size: Double): TMasks;
    function MaskOf(Masks: TMasks; Glyph, Quarter: Integer): PMask;
    function Advance(Glyph: Integer): Integer;
    function Kerning(Left, Right: Integer): Integer;
    procedure Outline(Shape: TShape; Glyph: Integer; X, Y, Scale: Double);
  public
    Em: Integer;
    constructor Create(const Resource: string);
    destructor Destroy; override;
    { False if Text has letters the font lacks. }
    function Covers(const Text: string): Boolean;
    function Wide(const Text: string; Size: Double): Double;
    { How many of the first letters fit. }
    function Fits(const Text: string; Size, Room: Double): Integer;
    { Y is the base line. }
    procedure Write(Shape: TShape; X, Y, Size: Double; const Text: string);
    { The same at once, from letters that were drawn before. }
    procedure Print(Sheet: TSheet; Ink: TInk; X: Double; Y: Integer; Size: Double; const Text: string);
    { Pre-renders all subpixel masks for Chars at Size. }
    procedure Warm(Size: Double; const Chars: string);
  end;

const
  NoTurn: TTurn = (A: 1; B: 0; C: 0; D: 1; X: 0; Y: 0);

function Scaled(Factor: Double): TTurn;
procedure Stamp(Sheet: TSheet; Ink: TInk; const Mask: TMask; X, Y: Integer);
function Common(const A, B: TRect): TRect;

implementation

uses SysUtils;

{$R-,Q-}

const
  Whole = 256; { of a pixel's height, and of its opacity }
  MB_ERR_INVALID_CHARS = 8;
  Utf8CodePage = 65001;
  Windows1252CodePage = 1252;

var
  { How much each edge changes the pixels from its place to the right end of the row. }
  Cover: array of Integer;
  FirstX, LastX: array of Integer; { of each row }

function Scaled(Factor: Double): TTurn;
begin
  Result := NoTurn;
  Result.A := Factor;
  Result.D := Factor;
end;

const
  RedBlueMask = $FF00FF;
  GreenMask = $FF00;
  ChannelMask = $FF;
  WhiteInk = $FFFFFF;

function Mixed(Under, Ink: TInk; Alpha: Integer): TInk;
begin
  Result :=
    (((Ink and RedBlueMask - Under and RedBlueMask) * LongWord(Alpha)) shr 8 + Under and RedBlueMask) and RedBlueMask or
    (((Ink and GreenMask - Under and GreenMask) * LongWord(Alpha)) shr 8 + Under and GreenMask) and GreenMask;
end;

constructor TSheet.Create(AWidth, AHeight: Integer);
var
  Info: TBitmapInfo;
  Bits: Pointer;
begin
  inherited Create;
  Width := AWidth;
  Height := AHeight;
  Clip := Rect(0, 0, Width, Height);
  FillChar(Info, SizeOf(Info), 0);
  Info.bmiHeader.biSize := SizeOf(Info.bmiHeader);
  Info.bmiHeader.biWidth := Width;
  Info.bmiHeader.biHeight := -Height;
  Info.bmiHeader.biPlanes := 1;
  Info.bmiHeader.biBitCount := 32;
  DC := CreateCompatibleDC(0);
  FBitmap := CreateDIBSection(DC, Info, DIB_RGB_COLORS, Bits, 0, 0);
  if FBitmap = 0 then raise EOutOfMemory.Create('No memory for the window.');
  Inks := Bits;
  FFormer := SelectObject(DC, FBitmap);
end;

constructor TSheet.CreateRaw(AWidth, AHeight: Integer);
begin
  inherited Create;
  Width := AWidth;
  Height := AHeight;
  Clip := Rect(0, 0, Width, Height);
  FRaw := True;
  GetMem(Inks, Width * Height * SizeOf(TInk));
end;

destructor TSheet.Destroy;
begin
  if FRaw then
  begin
    if Inks <> nil then FreeMem(Inks);
  end
  else if DC <> 0 then
  begin
    SelectObject(DC, FFormer);
    DeleteObject(FBitmap);
    DeleteDC(DC);
  end;
  inherited Destroy;
end;

function Common(const A, B: TRect): TRect;
begin
  if not IntersectRect(Result, A, B) then Result := Rect(0, 0, 0, 0);
end;

procedure FillDWords(Dest: Pointer; Count: Integer; Value: LongWord);
asm
  push edi
  mov edi, eax
  mov eax, ecx
  mov ecx, edx
  test ecx, ecx
  jle @done
  cld
  rep stosd
@done:
  pop edi
end;

function FirstDiff(A, B: Pointer; Count: Integer): Integer;
asm
  push esi
  push edi
  mov esi, eax
  mov edi, edx
  mov eax, ecx
  test ecx, ecx
  jle @done
  cld
  repe cmpsd
  je @done
  sub eax, ecx
  dec eax
@done:
  pop edi
  pop esi
end;

function LastDiff(A, B: Pointer; Count: Integer): Integer;
asm
  push esi
  push edi
  test ecx, ecx
  jle @none
  lea esi, [eax + ecx * 4 - 4]
  lea edi, [edx + ecx * 4 - 4]
  std
  repe cmpsd
  cld
  je @none
  mov eax, ecx
  jmp @done
@none:
  mov eax, -1
@done:
  pop edi
  pop esi
end;

procedure BlitRows(Src, Dst: Pointer; DWords, Rows, SrcStride, DstStride: Integer);
asm
  push esi
  push edi
  push ebx
  mov esi, eax
  mov edi, edx
  mov eax, ecx
  mov edx, Rows
  test eax, eax
  jle @done
  test edx, edx
  jle @done
  shl eax, 2
  mov ebx, SrcStride
  sub ebx, eax
  neg eax
  add eax, DstStride
  cld
@row:
  push ecx
  rep movsd
  pop ecx
  add esi, ebx
  add edi, eax
  dec edx
  jnz @row
@done:
  pop ebx
  pop edi
  pop esi
end;

procedure TSheet.Take(From: TSheet; const Area: TRect);
var
  Part: TRect;
begin
  Part := Common(Area, Rect(0, 0, Width, Height));
  if (Part.Left >= Part.Right) or (Part.Top >= Part.Bottom) then Exit;
  if (Part.Left = 0) and (Part.Right = Width) then
  begin
    BlitRows(@From.Inks^[Part.Top * Width], @Inks^[Part.Top * Width],
      (Part.Bottom - Part.Top) * Width, 1, 0, 0);
    Exit;
  end;
  BlitRows(@From.Inks^[Part.Top * Width + Part.Left], @Inks^[Part.Top * Width + Part.Left],
    Part.Right - Part.Left, Part.Bottom - Part.Top, Width * SizeOf(TInk), Width * SizeOf(TInk));
end;

procedure TSheet.TakeFrom(From: TSheet; const SrcArea: TRect; DstX, DstY: Integer);
var
  Src: TRect;
  W, H: Integer;
begin
  Src := SrcArea;
  if Src.Left < 0 then
  begin
    Inc(DstX, -Src.Left);
    Src.Left := 0;
  end;
  if Src.Top < 0 then
  begin
    Inc(DstY, -Src.Top);
    Src.Top := 0;
  end;
  if Src.Right > From.Width then Src.Right := From.Width;
  if Src.Bottom > From.Height then Src.Bottom := From.Height;
  if DstX < 0 then
  begin
    Dec(Src.Left, DstX);
    DstX := 0;
  end;
  if DstY < 0 then
  begin
    Dec(Src.Top, DstY);
    DstY := 0;
  end;
  W := Src.Right - Src.Left;
  H := Src.Bottom - Src.Top;
  if DstX + W > Width then W := Width - DstX;
  if DstY + H > Height then H := Height - DstY;
  if (W <= 0) or (H <= 0) then Exit;
  if (Src.Left = 0) and (DstX = 0) and (W = From.Width) and (W = Width) then
  begin
    BlitRows(@From.Inks^[Src.Top * From.Width], @Inks^[DstY * Width], W * H, 1, 0, 0);
    Exit;
  end;
  BlitRows(@From.Inks^[Src.Top * From.Width + Src.Left], @Inks^[DstY * Width + DstX],
    W, H, From.Width * SizeOf(TInk), Width * SizeOf(TInk));
end;

function TSheet.Difference(From: TSheet; const Area: TRect): TRect;
var
  Part: TRect;
  Y, W, First, Last, RowStart, Tail: Integer;
  Mine, Other: PInks;
begin
  Part := Common(Area, Rect(0, 0, Width, Height));
  Result := Rect(Part.Right, Part.Bottom, Part.Left, Part.Top);
  W := Part.Right - Part.Left;
  if W <= 0 then
  begin
    Result := Rect(0, 0, 0, 0);
    Exit;
  end;
  for Y := Part.Top to Part.Bottom - 1 do
  begin
    RowStart := Y * Width + Part.Left;
    Mine := @Inks^[RowStart];
    Other := @From.Inks^[RowStart];
    First := FirstDiff(Mine, Other, W);
    if First = W then Continue;
    if Part.Left + First < Result.Left then Result.Left := Part.Left + First;
    if Result.Right < Part.Right then
    begin
      Tail := Result.Right;
      if Tail < Part.Left + First then Tail := Part.Left + First;
      Last := LastDiff(@Inks^[Y * Width + Tail], @From.Inks^[Y * Width + Tail], Part.Right - Tail);
      if Last >= 0 then Result.Right := Tail + Last + 1;
    end;
    if Y < Result.Top then Result.Top := Y;
    Result.Bottom := Y + 1;
  end;
  if Result.Left >= Result.Right then Result := Rect(0, 0, 0, 0);
end;

procedure TSheet.Fill(const Area: TRect; Ink: TInk);
var
  Part: TRect;
  Y, Count: Integer;
begin
  Part := Common(Area, Clip);
  Count := Part.Right - Part.Left;
  if (Count <= 0) or (Part.Top >= Part.Bottom) then Exit;
  if (Part.Left = 0) and (Part.Right = Width) then
  begin
    FillDWords(@Inks^[Part.Top * Width], (Part.Bottom - Part.Top) * Width, Ink);
    Exit;
  end;
  for Y := Part.Top to Part.Bottom - 1 do
    FillDWords(@Inks^[Y * Width + Part.Left], Count, Ink);
end;

{ Each new pixel is the average of those it covers, first by columns and then by rows. }
procedure TSheet.Fit(From: TSheet);
const
  One = 4096;
type
  TPart = record First, Count: Integer; Weights: array[0..7] of Integer end;
  TRGB = record Red, Green, Blue: Integer end;
  PRGB = ^TRGB;
var
  Parts: array of TPart;
  Between: array of TRGB;
  I, X, Y, R, G, B, W, SrcW: Integer;
  Ink: TInk;
  SrcRow, DstRow: PInks;
  Mid: PRGB;

  procedure Plan(Old, New: Integer);
  var
    I, J, Left: Integer;
    Start, Stop, Low, High: Double;
  begin
    SetLength(Parts, New);
    for I := 0 to New - 1 do
    begin
      Start := I * Old / New;
      Stop := (I + 1) * Old / New;
      { An enlarged picture is interpolated. }
      if Old < New then
      begin
        Start := (Start + Stop) / 2 - 0.5;
        if Start < 0 then Start := 0;
        if Start > Old - 1 then Start := Old - 1;
        Stop := Start + 1;
      end;
      Parts[I].First := Trunc(Start);
      Parts[I].Count := 0;
      Left := One;
      J := Trunc(Start);
      while (J < Stop - 1E-6) and (J < Old) and (Parts[I].Count < 8) do
      begin
        Low := J;
        if Start > Low then Low := Start;
        High := J + 1;
        if Stop < High then High := Stop;
        Parts[I].Weights[Parts[I].Count] := Round((High - Low) / (Stop - Start) * One);
        Dec(Left, Parts[I].Weights[Parts[I].Count]);
        Inc(Parts[I].Count);
        Inc(J);
      end;
      Inc(Parts[I].Weights[0], Left);
    end;
  end;

begin
  if (From.Width = Width) and (From.Height = Height) then
  begin
    Take(From, Rect(0, 0, Width, Height));
    Exit;
  end;
  SrcW := From.Width;
  SetLength(Between, Width * From.Height);
  Plan(SrcW, Width);
  for Y := 0 to From.Height - 1 do
  begin
    SrcRow := @From.Inks^[Y * SrcW];
    Mid := @Between[Y * Width];
    for X := 0 to Width - 1 do
    begin
      R := 0;
      G := 0;
      B := 0;
      with Parts[X] do
        for I := 0 to Count - 1 do
        begin
          Ink := SrcRow^[First + I];
          W := Weights[I];
          Inc(R, Integer(Ink shr 16 and ChannelMask) * W);
          Inc(G, Integer(Ink shr 8 and ChannelMask) * W);
          Inc(B, Integer(Ink and ChannelMask) * W);
        end;
      Mid^.Red := R shr 4;
      Mid^.Green := G shr 4;
      Mid^.Blue := B shr 4;
      Inc(Mid);
    end;
  end;
  Plan(From.Height, Height);
  for Y := 0 to Height - 1 do
  begin
    DstRow := @Inks^[Y * Width];
    with Parts[Y] do
      for X := 0 to Width - 1 do
      begin
        R := 0;
        G := 0;
        B := 0;
        Mid := @Between[First * Width + X];
        for I := 0 to Count - 1 do
        begin
          W := Weights[I];
          Inc(R, Mid^.Red * W);
          Inc(G, Mid^.Green * W);
          Inc(B, Mid^.Blue * W);
          Inc(Mid, Width);
        end;
        DstRow^[X] := (R shr 20) shl 16 or (G shr 20) shl 8 or B shr 20;
      end;
  end;
end;

constructor TShape.Create;
begin
  inherited Create;
  Turn := NoTurn;
end;

procedure TShape.Clear;
begin
  FCount := 0;
end;

procedure TShape.Edge(X, Y: Double);
begin
  if FCount = Length(FEdges) then SetLength(FEdges, 2 * FCount + 256);
  with FEdges[FCount] do
  begin
    X0 := FX;
    Y0 := FY;
    X1 := X;
    Y1 := Y;
  end;
  Inc(FCount);
  FX := X;
  FY := Y;
end;

procedure TShape.Move(X, Y: Double);
begin
  Close;
  FX := Turn.A * X + Turn.C * Y + Turn.X;
  FY := Turn.B * X + Turn.D * Y + Turn.Y;
  FStartX := FX;
  FStartY := FY;
end;

procedure TShape.Line(X, Y: Double);
begin
  Edge(Turn.A * X + Turn.C * Y + Turn.X, Turn.B * X + Turn.D * Y + Turn.Y);
end;

{ Enough lines that none is off by a tenth of a pixel. }
function Steps(Bend: Double): Integer;
begin
  Result := Trunc(Sqrt(Bend * 2.5)) + 1;
  if Result > 40 then Result := 40;
end;

procedure TShape.Quad(X1, Y1, X, Y: Double);
var
  AX, AY, BX, BY, CX, CY, T, S: Double;
  I, Count: Integer;
begin
  AX := FX;
  AY := FY;
  BX := Turn.A * X1 + Turn.C * Y1 + Turn.X;
  BY := Turn.B * X1 + Turn.D * Y1 + Turn.Y;
  CX := Turn.A * X + Turn.C * Y + Turn.X;
  CY := Turn.B * X + Turn.D * Y + Turn.Y;
  Count := Steps(Abs(AX - 2 * BX + CX) + Abs(AY - 2 * BY + CY));
  for I := 1 to Count - 1 do
  begin
    T := I / Count;
    S := 1 - T;
    Edge(S * S * AX + 2 * S * T * BX + T * T * CX, S * S * AY + 2 * S * T * BY + T * T * CY);
  end;
  Edge(CX, CY);
end;

procedure TShape.Cubic(X1, Y1, X2, Y2, X, Y: Double);
var
  AX, AY, BX, BY, CX, CY, DX, DY, T, S, Bend: Double;
  I, Count: Integer;
begin
  AX := FX;
  AY := FY;
  BX := Turn.A * X1 + Turn.C * Y1 + Turn.X;
  BY := Turn.B * X1 + Turn.D * Y1 + Turn.Y;
  CX := Turn.A * X2 + Turn.C * Y2 + Turn.X;
  CY := Turn.B * X2 + Turn.D * Y2 + Turn.Y;
  DX := Turn.A * X + Turn.C * Y + Turn.X;
  DY := Turn.B * X + Turn.D * Y + Turn.Y;
  Bend := Abs(AX - 2 * BX + CX) + Abs(AY - 2 * BY + CY);
  T := Abs(BX - 2 * CX + DX) + Abs(BY - 2 * CY + DY);
  if T > Bend then Bend := T;
  Count := Steps(3 * Bend);
  for I := 1 to Count - 1 do
  begin
    T := I / Count;
    S := 1 - T;
    Edge(S * S * S * AX + 3 * S * S * T * BX + 3 * S * T * T * CX + T * T * T * DX,
      S * S * S * AY + 3 * S * S * T * BY + 3 * S * T * T * CY + T * T * T * DY);
  end;
  Edge(DX, DY);
end;

procedure TShape.Arc(X, Y, Radius, First, Last: Double);
var
  I, Count: Integer;
  Angle: Double;
begin
  Count := Steps(Radius * Sqrt(Abs(Turn.A * Turn.D - Turn.B * Turn.C)) * 0.6) * Round(1 + Abs(Last - First) / 90);
  for I := 0 to Count do
  begin
    Angle := (First + (Last - First) * I / Count) * Pi / 180;
    Line(X + Radius * Cos(Angle), Y + Radius * Sin(Angle));
  end;
end;

procedure TShape.Close;
begin
  if (FCount > 0) and ((FX <> FStartX) or (FY <> FStartY)) then Edge(FStartX, FStartY);
end;

procedure TShape.Box(X, Y, W, H, Radius: Double; Hole: Boolean);
begin
  if Radius <= 0 then
  begin
    Move(X, Y);
    if Hole then Line(X, Y + H) else Line(X + W, Y);
    Line(X + W, Y + H);
    if Hole then Line(X + W, Y) else Line(X, Y + H);
  end
  else if Hole then
  begin
    Move(X, Y + Radius);
    Arc(X + Radius, Y + H - Radius, Radius, 180, 90);
    Arc(X + W - Radius, Y + H - Radius, Radius, 90, 0);
    Arc(X + W - Radius, Y + Radius, Radius, 0, -90);
    Arc(X + Radius, Y + Radius, Radius, -90, -180);
  end
  else
  begin
    Move(X + Radius, Y);
    Arc(X + W - Radius, Y + Radius, Radius, -90, 0);
    Arc(X + W - Radius, Y + H - Radius, Radius, 0, 90);
    Arc(X + Radius, Y + H - Radius, Radius, 90, 180);
    Arc(X + Radius, Y + Radius, Radius, 180, 270);
  end;
  Close;
end;

procedure TShape.Circle(X, Y, Radius: Double; Hole: Boolean);
begin
  Move(X + Radius, Y);
  if Hole then Arc(X, Y, Radius, 0, -360) else Arc(X, Y, Radius, 0, 360);
  Close;
end;

procedure TShape.Stroke(X0, Y0, X1, Y1, Wide: Double);
var
  Angle: Double;
begin
  if X1 = X0 then
  begin
    if Y1 > Y0 then Angle := 90 else Angle := -90;
  end
  else
  begin
    Angle := ArcTan((Y1 - Y0) / (X1 - X0)) * 180 / Pi;
    if X1 < X0 then Angle := Angle + 180;
  end;
  Move(X1 + Wide / 2 * Cos((Angle - 90) * Pi / 180), Y1 + Wide / 2 * Sin((Angle - 90) * Pi / 180));
  Arc(X1, Y1, Wide / 2, Angle - 90, Angle + 90);
  Arc(X0, Y0, Wide / 2, Angle + 90, Angle + 270);
  Close;
end;

procedure TShape.Path(const Data: string);
var
  At: Integer;
  Command: Char;
  N: array[0..5] of Double;
  X, Y: Double;

  procedure Read(Count: Integer);
  var
    I, First: Integer;
  begin
    for I := 0 to Count - 1 do
    begin
      while (At <= Length(Data)) and (Data[At] in [' ', ',']) do Inc(At);
      First := At;
      if (At <= Length(Data)) and (Data[At] = '-') then Inc(At);
      while (At <= Length(Data)) and (Data[At] in ['0'..'9', '.']) do Inc(At);
      Val(Copy(Data, First, At - First), N[I], First);
    end;
    if Count > 1 then
    begin
      X := N[Count - 2];
      Y := N[Count - 1];
    end;
  end;

begin
  At := 1;
  Command := 'Z';
  X := 0;
  Y := 0;
  while At <= Length(Data) do
  begin
    if Data[At] in ['A'..'Z'] then
    begin
      Command := Data[At];
      Inc(At);
    end
    else if Data[At] in [' ', #10, #13] then
    begin
      Inc(At);
      Continue;
    end;
    case Command of
      'M': begin Read(2); Move(X, Y) end;
      'L': begin Read(2); Line(X, Y) end;
      'H': begin Read(1); X := N[0]; Line(X, Y) end;
      'V': begin Read(1); Y := N[0]; Line(X, Y) end;
      'Q': begin Read(4); Quad(N[0], N[1], X, Y) end;
      'C': begin Read(6); Cubic(N[0], N[1], N[2], N[3], X, Y) end;
      'Z': Close;
    else
      Exit;
    end;
  end;
end;

procedure TShape.Draw(Sheet: TSheet; Ink: TInk; Alpha: Integer);
var
  Left, Top, W, H, Row: Integer;

  { Adds the part of an edge inside one row: from X0 to X1 in 256ths, Dy of the row's 256 downward or, negative,
    upward. }
  procedure Piece(Y, X0, X1, Dy: Integer);
  var
    Cells: PInks;
    First, Last, Cell, Part, Before, After, From, Until_, Swap: Integer;
    Slope: Double;
  begin
    if X1 < X0 then
    begin
      Swap := X0;
      X0 := X1;
      X1 := Swap;
    end;
    First := X0 shr 8;
    Last := X1 shr 8;
    if First < FirstX[Y] then FirstX[Y] := First;
    if Last + 1 > LastX[Y] then LastX[Y] := Last + 1;
    Cells := @Cover[Y * Row];
    if First = Last then
    begin
      Part := X0 and 255 + X1 and 255;
      Inc(Integer(Cells^[First]), Dy * (512 - Part));
      Inc(Integer(Cells^[First + 1]), Dy * Part);
      Exit;
    end;
    Slope := Dy * 512 / (X1 - X0);
    Before := 0;
    From := X0;
    for Cell := First to Last do
    begin
      if Cell = Last then
      begin
        Until_ := X1;
        After := Dy * 512;
      end
      else
      begin
        Until_ := (Cell + 1) shl 8;
        After := Round((Until_ - X0) * Slope);
      end;
      Part := (After - Before) * (From + Until_ - Cell shl 9) div 512;
      Inc(Integer(Cells^[Cell]), After - Before - Part);
      Inc(Integer(Cells^[Cell + 1]), Part);
      Before := After;
      From := Until_;
    end;
  end;

  { Inside the box from left to right. }
  procedure Slanted(X0, Y0, X1, Y1: Double; Down: Integer);
  var
    Y, Last, A, B, From, Until_: Integer;
    Slope: Double;
  begin
    From := Round(Y0 * 256);
    Until_ := Round(Y1 * 256);
    if From >= Until_ then Exit;
    Slope := (X1 - X0) / (Until_ - From);
    Last := (Until_ - 1) shr 8;
    A := Round(X0 * 256);
    for Y := From shr 8 to Last do
    begin
      if Y = Last then B := Round(X1 * 256) else B := Round((X0 + ((Y + 1) shl 8 - From) * Slope) * 256);
      if Y = Last then Piece(Y, A, B, (Until_ - From) * Down)
      else
      begin
        Piece(Y, A, B, ((Y + 1) shl 8 - From) * Down);
        X0 := X0 + ((Y + 1) shl 8 - From) * Slope;
        From := (Y + 1) shl 8;
      end;
      A := B;
    end;
  end;

  { Left of the box an edge counts at its border, right of it not at all. }
  procedure Sides(X0, Y0, X1, Y1: Double; Down: Integer);
  var
    Y: Double;
  begin
    if (X0 >= W) and (X1 >= W) then Exit;
    if (X0 <= 0) and (X1 <= 0) then Slanted(0, Y0, 0, Y1, Down)
    else if (X0 < 0) or (X1 < 0) then
    begin
      Y := Y0 - X0 * (Y1 - Y0) / (X1 - X0);
      if X0 < 0 then
      begin
        Slanted(0, Y0, 0, Y, Down);
        Sides(0, Y, X1, Y1, Down);
      end
      else
      begin
        Sides(X0, Y0, 0, Y, Down);
        Slanted(0, Y, 0, Y1, Down);
      end;
    end
    else if (X0 > W) or (X1 > W) then
    begin
      Y := Y0 + (W - X0) * (Y1 - Y0) / (X1 - X0);
      if X0 > W then Slanted(W, Y, X1, Y1, Down) else Slanted(X0, Y0, W, Y, Down);
    end
    else Slanted(X0, Y0, X1, Y1, Down);
  end;

  procedure Add(X0, Y0, X1, Y1: Double);
  var
    Down: Integer;
    Swap: Double;
  begin
    if Y0 = Y1 then Exit;
    Down := 1;
    if Y0 > Y1 then
    begin
      Down := -1;
      Swap := X0;
      X0 := X1;
      X1 := Swap;
      Swap := Y0;
      Y0 := Y1;
      Y1 := Swap;
    end;
    if (Y1 <= 0) or (Y0 >= H) then Exit;
    if Y0 < 0 then
    begin
      X0 := X0 - Y0 * (X1 - X0) / (Y1 - Y0);
      Y0 := 0;
    end;
    if Y1 > H then
    begin
      X1 := X0 + (H - Y0) * (X1 - X0) / (Y1 - Y0);
      Y1 := H;
    end;
    Sides(X0, Y0, X1, Y1, Down);
  end;

var
  I, X, Y, Sum, Level, Stop: Integer;
  MinX, MinY, MaxX, MaxY: Single;
  Box: TRect;
  Cell: PInteger;
  Dot: ^TInk;
begin
  Close;
  if FCount = 0 then Exit;
  MinX := FEdges[0].X0;
  MaxX := MinX;
  MinY := FEdges[0].Y0;
  MaxY := MinY;
  for I := 0 to FCount - 1 do
    with FEdges[I] do
    begin
      if X0 < MinX then MinX := X0;
      if X0 > MaxX then MaxX := X0;
      if Y0 < MinY then MinY := Y0;
      if Y0 > MaxY then MaxY := Y0;
    end;
  if (MaxX < 0) or (MaxY < 0) or (MinX > Sheet.Width) or (MinY > Sheet.Height) then Exit;
  Box := Common(Sheet.Clip, Rect(Trunc(MinX) - 1, Trunc(MinY) - 1, Trunc(MaxX) + 2, Trunc(MaxY) + 2));
  Left := Box.Left;
  Top := Box.Top;
  W := Box.Right - Left;
  H := Box.Bottom - Top;
  if (W <= 0) or (H <= 0) then Exit;
  Row := W + 2;
  if Length(Cover) < Row * H then SetLength(Cover, Row * H);
  if Length(FirstX) < H then
  begin
    SetLength(FirstX, H);
    SetLength(LastX, H);
  end;
  FillChar(Cover[0], Row * H * SizeOf(Integer), 0);
  for Y := 0 to H - 1 do
  begin
    FirstX[Y] := W;
    LastX[Y] := 0;
  end;
  for I := 0 to FCount - 1 do
    with FEdges[I] do Add(X0 - Left, Y0 - Top, X1 - Left, Y1 - Top);
  for Y := 0 to H - 1 do
  begin
    if FirstX[Y] >= W then Continue;
    Sum := 0;
    Stop := LastX[Y];
    if Stop >= W then Stop := W - 1;
    Cell := @Cover[Y * Row + FirstX[Y]];
    Dot := @Sheet.Inks^[(Top + Y) * Sheet.Width + Left + FirstX[Y]];
    for X := FirstX[Y] to Stop do
    begin
      Inc(Sum, Cell^);
      if Sum <> 0 then
      begin
        Level := Abs(Sum) shr 9;
        if Level > 256 then Level := 256;
        if Alpha < 256 then Level := Level * Alpha shr 8;
        if Level = 256 then Dot^ := Ink else if Level > 0 then Dot^ := Mixed(Dot^, Ink, Level);
      end;
      Inc(Cell);
      Inc(Dot);
    end;
    { The shape goes on beyond the right border. }
    Level := Abs(Sum) shr 9;
    if Level > 256 then Level := 256;
    if Alpha < 256 then Level := Level * Alpha shr 8;
    if Level > 0 then
      for X := Stop + 1 to W - 1 do
      begin
        Dot^ := Mixed(Dot^, Ink, Level);
        Inc(Dot);
      end;
  end;
end;

function Big16(P: PChar): Word;
begin
  Result := Ord(P[0]) shl 8 or Ord(P[1]);
end;

function Signed16(P: PChar): Integer;
begin
  Result := SmallInt(Big16(P));
end;

function Big32(P: PChar): LongWord;
begin
  Result := LongWord(Big16(P)) shl 16 or Big16(P + 2);
end;

destructor TMasks.Destroy;
var
  I: Integer;
begin
  for I := 0 to High(List) do if List[I] <> nil then Dispose(List[I]);
  inherited Destroy;
end;

constructor TFace.Create(const Resource: string);
var
  Base, Map: PChar;
  I, J, Count, Code, First, Delta, Offset: Integer;
  Wide: array[0..1] of WideChar;
  Letter: Char;

  function Table(const Name: string): PChar;
  var
    I: Integer;
  begin
    Result := nil;
    for I := 0 to Big16(Base + 4) - 1 do
      if StrLComp(Base + 12 + 16 * I, PChar(Name), 4) = 0 then Result := Base + Big32(Base + 12 + 16 * I + 8);
  end;

begin
  inherited Create;
  FMasks := TList.Create;
  FFile := TResourceStream.Create(HInstance, Resource, RT_RCDATA);
  Base := FFile.Memory;
  Em := Big16(Table('head') + 18);
  FLong := Big16(Table('head') + 50) <> 0;
  FMetrics := Big16(Table('hhea') + 34);
  FHmtx := Table('hmtx');
  FGlyf := Table('glyf');
  FLoca := Table('loca');
  FKern := Table('kern');
  if FKern <> nil then
  begin
    { One table of sorted pairs. }
    FPairs := Big16(FKern + 10);
    Inc(FKern, 18);
  end;
  Map := Table('cmap');
  for I := 0 to Big16(Map + 2) - 1 do
    if Big16(Map + Big32(Map + 4 + 8 * I + 4)) = 4 then
    begin
      Inc(Map, Big32(Map + 4 + 8 * I + 4));
      Break;
    end;
  Count := Big16(Map + 6) div 2;
  for Letter := ' ' to High(Char) do
  begin
    { Use CP1252 when Windows runs with UTF-8 ACP (65001), where single bytes >= $80 are invalid UTF-8. }
    if GetACP = Utf8CodePage then
    begin
      if MultiByteToWideChar(Windows1252CodePage, MB_ERR_INVALID_CHARS, @Letter, 1, Wide, 2) <> 1 then Continue;
    end
    else if MultiByteToWideChar(CP_ACP, MB_ERR_INVALID_CHARS, @Letter, 1, Wide, 2) <> 1 then Continue;
    Code := Ord(Wide[0]);
    for J := 0 to Count - 1 do
      if Code <= Big16(Map + 14 + 2 * J) then
      begin
        First := Big16(Map + 16 + 2 * Count + 2 * J);
        if Code < First then Break;
        Delta := Big16(Map + 16 + 4 * Count + 2 * J);
        Offset := Big16(Map + 16 + 6 * Count + 2 * J);
        if Offset = 0 then FGlyphs[Letter] := Word(Code + Delta)
        else
        begin
          FGlyphs[Letter] := Big16(Map + 16 + 6 * Count + 2 * J + Offset + 2 * (Code - First));
          if FGlyphs[Letter] <> 0 then FGlyphs[Letter] := Word(FGlyphs[Letter] + Delta);
        end;
        Break;
      end;
  end;
end;

destructor TFace.Destroy;
var
  I: Integer;
begin
  if FMasks <> nil then
    for I := 0 to FMasks.Count - 1 do TObject(FMasks[I]).Free;
  FMasks.Free;
  FFile.Free;
  inherited Destroy;
end;

function TFace.Covers(const Text: string): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 1 to Length(Text) do
    if FGlyphs[Text[I]] = 0 then Result := False;
end;

function TFace.Advance(Glyph: Integer): Integer;
begin
  if Glyph >= FMetrics then Glyph := FMetrics - 1;
  Result := Big16(FHmtx + 4 * Glyph);
end;

function TFace.Kerning(Left, Right: Integer): Integer;
var
  First, Last, Middle: Integer;
  Pair, Found: LongWord;
begin
  Result := 0;
  Pair := LongWord(Left) shl 16 or LongWord(Right);
  First := 0;
  Last := FPairs - 1;
  while First <= Last do
  begin
    Middle := (First + Last) div 2;
    Found := Big32(FKern + 6 * Middle);
    if Found = Pair then
    begin
      Result := Signed16(FKern + 6 * Middle + 4);
      Exit;
    end;
    if Found < Pair then First := Middle + 1 else Last := Middle - 1;
  end;
end;

function TFace.Wide(const Text: string; Size: Double): Double;
var
  I, Units: Integer;
begin
  Units := 0;
  for I := 1 to Length(Text) do
  begin
    Inc(Units, Advance(FGlyphs[Text[I]]));
    if I > 1 then Inc(Units, Kerning(FGlyphs[Text[I - 1]], FGlyphs[Text[I]]));
  end;
  Result := Units * Size / Em;
end;

function TFace.Fits(const Text: string; Size, Room: Double): Integer;
var
  Units, Limit: Integer;
begin
  Units := 0;
  Limit := Trunc(Room * Em / Size);
  Result := 0;
  while Result < Length(Text) do
  begin
    Inc(Units, Advance(FGlyphs[Text[Result + 1]]));
    if Result > 0 then Inc(Units, Kerning(FGlyphs[Text[Result]], FGlyphs[Text[Result + 1]]));
    if Units > Limit then Exit;
    Inc(Result);
  end;
end;

procedure TFace.Write(Shape: TShape; X, Y, Size: Double; const Text: string);
var
  I: Integer;
  Scale: Double;
begin
  Scale := Size / Em;
  for I := 1 to Length(Text) do
  begin
    if I > 1 then X := X + Kerning(FGlyphs[Text[I - 1]], FGlyphs[Text[I]]) * Scale;
    Outline(Shape, FGlyphs[Text[I]], X, Y, Scale);
    X := X + Advance(FGlyphs[Text[I]]) * Scale;
  end;
end;

const
  Quarters = 2;
  { Titles that were made to fit have odd sizes. }
  MaxSizes = 32;

var
  { For drawing one letter. }
  Proof: TSheet;
  ProofShape: TShape;

function TFace.MasksOf(Size: Double): TMasks;
var
  I: Integer;
begin
  for I := 0 to FMasks.Count - 1 do
  begin
    Result := TMasks(FMasks[I]);
    if Abs(Result.Size - Size) < 0.01 then
    begin
      if I < FMasks.Count - 1 then FMasks.Move(I, FMasks.Count - 1);
      Exit;
    end;
  end;
  if FMasks.Count = MaxSizes then
  begin
    TObject(FMasks[0]).Free;
    FMasks.Delete(0);
  end;
  Result := TMasks.Create;
  Result.Size := Size;
  FMasks.Add(Result);
end;

function TFace.MaskOf(Masks: TMasks; Glyph, Quarter: Integer): PMask;
var
  Index, X, Y: Integer;
  Scale: Double;
  Box: PChar;
begin
  Index := Glyph * Quarters + Quarter;
  if Index >= Length(Masks.List) then SetLength(Masks.List, Index + 64 * Quarters);
  Result := Masks.List[Index];
  if Result <> nil then Exit;
  New(Result);
  Masks.List[Index] := Result;
  Result^.Width := 0;
  Result^.Height := 0;
  Box := Data(Glyph);
  if Box = nil then Exit;
  Scale := Masks.Size / Em;
  { A pixel more on every side. }
  Result^.Left := Trunc(Signed16(Box + 2) * Scale + 1000) - 1001;
  Result^.Top := Trunc(1000 - Signed16(Box + 8) * Scale) - 1001;
  Result^.Width := Trunc(Signed16(Box + 6) * Scale + 1000) - 998 - Result^.Left + 1;
  Result^.Height := Trunc(1000 - Signed16(Box + 4) * Scale) - 998 - Result^.Top;
  if (Proof = nil) or (Proof.Width < Result^.Width) or (Proof.Height < Result^.Height) then
  begin
    X := Result^.Width + 32;
    Y := Result^.Height + 32;
    if (Proof <> nil) and (Proof.Width > X) then X := Proof.Width;
    if (Proof <> nil) and (Proof.Height > Y) then Y := Proof.Height;
    Proof.Free;
    Proof := TSheet.CreateRaw(X, Y);
  end;
  if ProofShape = nil then ProofShape := TShape.Create;
  Proof.Clip := Rect(0, 0, Result^.Width, Result^.Height);
  Proof.Fill(Proof.Clip, 0);
  ProofShape.Clear;
  Outline(ProofShape, Glyph, Quarter / Quarters - Result^.Left, -Result^.Top, Scale);
  ProofShape.Draw(Proof, WhiteInk);
  SetLength(Result^.Levels, Result^.Width * Result^.Height);
  for Y := 0 to Result^.Height - 1 do
    for X := 0 to Result^.Width - 1 do Result^.Levels[Y * Result^.Width + X] :=
      Proof.Inks^[Y * Proof.Width + X] and ChannelMask;
end;

procedure Stamp(Sheet: TSheet; Ink: TInk; const Mask: TMask; X, Y: Integer);
var
  Area: TRect;
  Row, Column: Integer;
  RedBlue, Green, Under, Level: LongWord;
  From: ^Byte;
  Dot: ^TInk;
begin
  Inc(X, Mask.Left);
  Inc(Y, Mask.Top);
  Area := Common(Sheet.Clip, Rect(X, Y, X + Mask.Width, Y + Mask.Height));
  if Area.Left >= Area.Right then Exit;
  RedBlue := Ink and RedBlueMask;
  Green := Ink and GreenMask;
  for Row := Area.Top to Area.Bottom - 1 do
  begin
    From := @Mask.Levels[(Row - Y) * Mask.Width + Area.Left - X];
    Dot := @Sheet.Inks^[Row * Sheet.Width + Area.Left];
    for Column := Area.Left to Area.Right - 1 do
    begin
      Level := From^;
      if Level = 255 then Dot^ := Ink
      else if Level > 0 then
      begin
        Inc(Level, Level shr 7);
        Under := Dot^;
        Dot^ := (((RedBlue - Under and RedBlueMask) * Level) shr 8 + Under and RedBlueMask) and RedBlueMask or
          (((Green - Under and GreenMask) * Level) shr 8 + Under and GreenMask) and GreenMask;
      end;
      Inc(From);
      Inc(Dot);
    end;
  end;
end;

procedure TFace.Print(Sheet: TSheet; Ink: TInk; X: Double; Y: Integer; Size: Double; const Text: string);
var
  Masks: TMasks;
  I, Place, Glyph, Former: Integer;
  Scale: Double;
begin
  Masks := MasksOf(Size);
  Scale := Size / Em;
  Former := 0;
  for I := 1 to Length(Text) do
  begin
    Glyph := FGlyphs[Text[I]];
    if I > 1 then X := X + Kerning(Former, Glyph) * Scale;
    { From the left of the sheet, where a letter can begin before it. }
    Place := Round((X + 1000) * Quarters);
    Stamp(Sheet, Ink, MaskOf(Masks, Glyph, Place mod Quarters)^, Place div Quarters - 1000, Y);
    X := X + Advance(Glyph) * Scale;
    Former := Glyph;
  end;
end;

procedure TFace.Warm(Size: Double; const Chars: string);
var
  Masks: TMasks;
  I, Q, Glyph: Integer;
begin
  Masks := MasksOf(Size);
  for I := 1 to Length(Chars) do
  begin
    Glyph := FGlyphs[Chars[I]];
    if Glyph = 0 then Continue;
    for Q := 0 to Quarters - 1 do MaskOf(Masks, Glyph, Q);
  end;
end;

{ Its outline, or nil for an empty one such as a space. }
function TFace.Data(Glyph: Integer): PChar;
var
  First, Next: LongWord;
begin
  if FLong then
  begin
    First := Big32(FLoca + 4 * Glyph);
    Next := Big32(FLoca + 4 * Glyph + 4);
  end
  else
  begin
    First := 2 * Big16(FLoca + 2 * Glyph);
    Next := 2 * Big16(FLoca + 2 * Glyph + 2);
  end;
  if First = Next then Result := nil else Result := FGlyf + First;
end;

procedure TFace.Outline(Shape: TShape; Glyph: Integer; X, Y, Scale: Double);
const
  MaxPoints = 1000;
  { Flags of a point. }
  OnCurve = 1;
  Again = 8;
  { Flags of a part of a combined letter. }
  Words = 1;
  HasScale = 8;
  More = 32;
  HasScales = 64;
  HasTurn = 128;
var
  At, Ends, Rest: PChar;
  Contours, Points, I, Contour, First, Last, Flag, Times, Value, Next: Integer;
  Flags: array[0..MaxPoints - 1] of Byte;
  PX, PY: array[0..MaxPoints - 1] of Integer;
  StartX, StartY, HalfX, HalfY: Double;

  procedure Coordinates(Short, Same: Integer; Vertical: Boolean);
  var
    I: Integer;
  begin
    Value := 0;
    for I := 0 to Points - 1 do
    begin
      if Flags[I] and Short <> 0 then
      begin
        if Flags[I] and Same <> 0 then Inc(Value, Ord(Rest^)) else Dec(Value, Ord(Rest^));
        Inc(Rest);
      end
      else if Flags[I] and Same = 0 then
      begin
        Inc(Value, Signed16(Rest));
        Inc(Rest, 2);
      end;
      if Vertical then PY[I] := Value else PX[I] := Value;
    end;
  end;

begin
  At := Data(Glyph);
  if At = nil then Exit;
  Contours := Signed16(At);
  Inc(At, 10);
  if Contours < 0 then
  begin
    repeat
      Flag := Big16(At);
      Value := Big16(At + 2);
      Inc(At, 4);
      if Flag and Words <> 0 then
      begin
        Outline(Shape, Value, X + Signed16(At) * Scale, Y - Signed16(At + 2) * Scale, Scale);
        Inc(At, 4);
      end
      else
      begin
        Outline(Shape, Value, X + ShortInt(At[0]) * Scale, Y - ShortInt(At[1]) * Scale, Scale);
        Inc(At, 2);
      end;
      { These fonts do not scale the parts. }
      if Flag and HasScale <> 0 then Inc(At, 2);
      if Flag and HasScales <> 0 then Inc(At, 4);
      if Flag and HasTurn <> 0 then Inc(At, 8);
    until Flag and More = 0;
    Exit;
  end;
  Ends := At;
  Points := Big16(Ends + 2 * (Contours - 1)) + 1;
  if Points > MaxPoints then Exit;
  Rest := Ends + 2 * Contours;
  Inc(Rest, 2 + Big16(Rest));
  I := 0;
  while I < Points do
  begin
    Flag := Ord(Rest^);
    Inc(Rest);
    Times := 1;
    if Flag and Again <> 0 then
    begin
      Inc(Times, Ord(Rest^));
      Inc(Rest);
    end;
    while (Times > 0) and (I < Points) do
    begin
      Flags[I] := Flag;
      Inc(I);
      Dec(Times);
    end;
  end;
  Coordinates(2, 16, False);
  Coordinates(4, 32, True);
  First := 0;
  for Contour := 0 to Contours - 1 do
  begin
    Last := Big16(Ends + 2 * Contour);
    { Two control points in a row have a point of the curve between them. }
    if Flags[First] and OnCurve <> 0 then
    begin
      StartX := PX[First];
      StartY := PY[First];
    end
    else
    begin
      StartX := (PX[First] + PX[Last]) / 2;
      StartY := (PY[First] + PY[Last]) / 2;
      if Flags[Last] and OnCurve <> 0 then
      begin
        StartX := PX[Last];
        StartY := PY[Last];
      end;
    end;
    Shape.Move(X + StartX * Scale, Y - StartY * Scale);
    for I := First to Last do
      if Flags[I] and OnCurve <> 0 then Shape.Line(X + PX[I] * Scale, Y - PY[I] * Scale)
      else
      begin
        if I = Last then Next := First else Next := I + 1;
        if (I = Last) then
        begin
          HalfX := StartX;
          HalfY := StartY;
        end
        else if Flags[Next] and OnCurve <> 0 then
        begin
          HalfX := PX[Next];
          HalfY := PY[Next];
        end
        else
        begin
          HalfX := (PX[I] + PX[Next]) / 2;
          HalfY := (PY[I] + PY[Next]) / 2;
        end;
        Shape.Quad(X + PX[I] * Scale, Y - PY[I] * Scale, X + HalfX * Scale, Y - HalfY * Scale);
      end;
    Shape.Close;
    First := Last + 1;
  end;
end;

initialization

finalization
  Proof.Free;
  ProofShape.Free;

end.
