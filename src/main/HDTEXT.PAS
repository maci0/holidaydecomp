unit HDTEXT;

interface

uses WinTypes;

type
  TTextRender = record
    Target, Atlas: HDC;
    Scale, Band, SavedDC, AverageWidth: Integer;
{$IFNDEF HD_WIN32}
    FirstChar, LastChar: Byte;
{$ENDIF}
    HasOutline: Boolean;
  end;

procedure LoadOutlineInks(Atlas: HDC; SampleGlyph: Byte);
procedure ReleaseOutlineFonts;
procedure BeginTextRender(var Render: TTextRender; Target, Atlas: HDC; Scale, Band: Integer);
procedure RenderGlyph(var Render: TTextRender; X, Y: Integer; Advance, Glyph: Byte; Character: Char);
procedure EndTextRender(var Render: TTextRender);

implementation

uses WinProcs;

const
  CellWidth = 12;
  CellHeight = 14;
  FontHeight = 12;
  Baseline = 11;
  MaxFontWidth = 24;
  TrueTypePitchFlag = 4;
  PreferTrueType = 7;
  AntialiasedQuality = 4;
  InvalidPixel = $FFFFFFFF;

var
  Inks: array[1..11] of TColorRef;
  Fonts: array[1..2, 0..MaxFontWidth] of HFONT;

procedure LoadOutlineInks(Atlas: HDC; SampleGlyph: Byte);
var
  Band, X, Y: Integer;
  Ink: TColorRef;
begin
  for Band := Low(Inks) to High(Inks) do
  begin
    Inks[Band] := InvalidPixel;
    for Y := 0 to CellHeight - 1 do
      for X := SampleGlyph * CellWidth to (SampleGlyph + 1) * CellWidth - 1 do
        if (Inks[Band] = InvalidPixel) and (GetPixel(Atlas, X, Y) = 0) then
        begin
          Ink := GetPixel(Atlas, X, Band * CellHeight + Y);
          if Ink <> InvalidPixel then Inks[Band] := Ink;
        end;
  end;
end;

procedure ReleaseOutlineFonts;
var
  Scale, Width: Integer;
begin
  for Scale := Low(Fonts) to High(Fonts) do
    for Width := 0 to MaxFontWidth do
      if Fonts[Scale, Width] <> 0 then
      begin
        DeleteObject(Fonts[Scale, Width]);
        Fonts[Scale, Width] := 0;
      end;
end;

function OutlineFont(Scale, Width: Integer): HFONT;
begin
  if Fonts[Scale, Width] = 0 then
    Fonts[Scale, Width] := CreateFont(-FontHeight * Scale, Width, 0, 0, FW_NORMAL, 0, 0, 0, ANSI_CHARSET,
      PreferTrueType, CLIP_DEFAULT_PRECIS, AntialiasedQuality, DEFAULT_PITCH, 'Arial');
  OutlineFont := Fonts[Scale, Width];
end;

procedure BeginTextRender(var Render: TTextRender; Target, Atlas: HDC; Scale, Band: Integer);
var
  Font: HFONT;
  Metrics: TTextMetric;
begin
  Render.Target := Target;
  Render.Atlas := Atlas;
  Render.Scale := Scale;
  Render.Band := Band;
  Render.HasOutline := False;
  Render.SavedDC := SaveDC(Target);
  if Render.SavedDC = 0 then
  begin
    Render.Scale := 1;
    Exit;
  end;
  SetMapMode(Target, MM_TEXT);
  SetStretchBltMode(Target, COLORONCOLOR);
  if (Band < Low(Inks)) or (Band > High(Inks)) then Exit;
  if Inks[Band] = InvalidPixel then Exit;
  Font := OutlineFont(Scale, 0);
  if Font = 0 then Exit;
  if SelectObject(Target, Font) = 0 then Exit;
  if not GetTextMetrics(Target, Metrics) then Exit;
  if Metrics.tmPitchAndFamily and TrueTypePitchFlag = 0 then Exit;
  Render.AverageWidth := Metrics.tmAveCharWidth;
{$IFNDEF HD_WIN32}
  Render.FirstChar := Metrics.tmFirstChar;
  Render.LastChar := Metrics.tmLastChar;
{$ENDIF}
  SetBkMode(Target, TRANSPARENT);
  SetTextAlign(Target, TA_LEFT or TA_BASELINE or TA_NOUPDATECP);
  SetTextColor(Target, Inks[Band]);
  Render.HasOutline := True;
end;

function DrawOutlineGlyph(var Render: TTextRender; X, Y, Width: Integer; Character: Char): Boolean;
var
  Bounds: TRect;
  Abc: TABC;
  Fit, Left, FontWidth, NarrowWidth: Integer;
  Font: HFONT;
{$IFDEF HD_WIN32}
  GlyphIndex: Word;
  Glyph: WideChar;
{$ENDIF}
begin
  DrawOutlineGlyph := False;
  if not (Character in ['A'..'Z', 'a'..'z', '0'..'9', '!', '"', '#', '$', '%', '&', '''', '(',
    ')', '*', '+', ',', '-', '.', '/', ':', ';', '=', '?', '@', '[', ']', '|', #$A3, #$B0, #$C0..#$FF]) then Exit;
  if Width < Render.Scale + 1 then Exit;
{$IFDEF HD_WIN32}
  if MultiByteToWideChar(1252, 0, @Character, 1, @Glyph, 1) <> 1 then Exit;
{$ELSE}
  if (Ord(Character) < Render.FirstChar) or (Ord(Character) > Render.LastChar) then Exit;
{$ENDIF}
  FontWidth := 0;
  repeat
    Font := OutlineFont(Render.Scale, FontWidth);
    if Font = 0 then Exit;
    if SelectObject(Render.Target, Font) = 0 then Exit;
{$IFDEF HD_WIN32}
    if (GetGlyphIndicesW(Render.Target, @Glyph, 1, @GlyphIndex, 1) = InvalidPixel) or
      (GlyphIndex = $FFFF) then Exit;
    if not GetCharABCWidthsW(Render.Target, Ord(Glyph), Ord(Glyph), Abc) then Exit;
{$ELSE}
    if not GetCharABCWidths(Render.Target, Ord(Character), Ord(Character), Abc) then Exit;
{$ENDIF}
    Fit := Abc.abcB;
    if (Fit > 0) and (Fit <= Width) then
    begin
      Bounds.Left := X;
      Bounds.Top := Y;
      Bounds.Right := X + Width;
      Bounds.Bottom := Y + CellHeight * Render.Scale;
      Left := X + (Width - Fit) div 2 - Abc.abcA;
{$IFDEF HD_WIN32}
      DrawOutlineGlyph := ExtTextOutW(Render.Target, Left, Y + Baseline * Render.Scale, ETO_CLIPPED,
        @Bounds, @Glyph, 1, nil);
{$ELSE}
      DrawOutlineGlyph := ExtTextOut(Render.Target, Left, Y + Baseline * Render.Scale, ETO_CLIPPED,
        @Bounds, @Character, 1, nil);
{$ENDIF}
      Exit;
    end;
    if Fit = 0 then Exit;
    if FontWidth <> 0 then Dec(FontWidth)
    else
    begin
      NarrowWidth := Render.AverageWidth * Width div Fit;
      if NarrowWidth > MaxFontWidth then Exit;
      FontWidth := NarrowWidth;
    end;
  until FontWidth < Render.Scale;
end;

procedure RenderGlyph(var Render: TTextRender; X, Y: Integer; Advance, Glyph: Byte; Character: Char);
begin
  X := X * Render.Scale;
  Y := Y * Render.Scale;
  if Render.HasOutline and (Glyph <> 0) and
    DrawOutlineGlyph(Render, X, Y, Advance * Render.Scale, Character) then Exit;
  StretchBlt(Render.Target, X, Y, CellWidth * Render.Scale, CellHeight * Render.Scale,
    Render.Atlas, Glyph * CellWidth, 0, CellWidth, CellHeight, SRCAND);
  StretchBlt(Render.Target, X, Y, CellWidth * Render.Scale, CellHeight * Render.Scale,
    Render.Atlas, Glyph * CellWidth, Render.Band * CellHeight, CellWidth, CellHeight, SRCINVERT);
end;

procedure EndTextRender(var Render: TTextRender);
begin
  if Render.SavedDC <> 0 then RestoreDC(Render.Target, Render.SavedDC);
end;

end.
