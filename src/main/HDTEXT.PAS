unit HDTEXT;

interface

uses WinTypes;

type
  TFontByteTable = array[0..255] of Byte;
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
procedure DrawScaledText(Target, Atlas: HDC; Scale, Band, Left, Top, Width: Integer;
  TextAlignment: Word; SingleLine: Boolean; const Text: string;
  const Columns, Advances: TFontByteTable);
const
  TextAlignCenter = 1;
  TextAlignRight = 2;
function MeasureTextLogicalWidth(const Text: string; Scale: Integer;
  const Columns, Advances: TFontByteTable): Integer;

implementation

uses WinProcs;

const
  CellWidth = 12;
  CellHeight = 14;
  FontHeight = 11;
  Baseline = 11;
  MaxFontWidth = 24;
  MaxTextLines = 16;
  TrueTypePitchFlag = 4;
  PreferTrueType = 7;
  AntialiasedQuality = 4;
  InvalidPixel = $FFFFFFFF;

var
  Inks: array[1..11] of TColorRef;
  Fonts: array[1..2, 0..MaxFontWidth] of HFONT;
  GlyphCacheReady: array[1..2] of Boolean;
  OutlineValid: array[1..2, 0..255] of Boolean;
{$IFDEF HD_WIN32}
  WideChars: array[0..255] of WideChar;
{$ENDIF}

function ClampScale(Scale: Integer): Integer;
begin
  if Scale < 1 then ClampScale := 1
  else if Scale > 2 then ClampScale := 2
  else ClampScale := Scale;
end;

function IsOutlineCandidate(Character: Char): Boolean;
begin
  IsOutlineCandidate := Character in ['A'..'Z', 'a'..'z', '0'..'9', '!', '"', '#', '$', '%', '&',
    '''', '(', ')', '*', '+', ',', '-', '.', '/', ':', ';', '<', '=', '>', '?', '@', '[', '\', ']',
    '^', '{', '|', '}', '~', #$A3, #$B0, #$C0..#$FF];
end;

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
  begin
    GlyphCacheReady[Scale] := False;
    for Width := 0 to MaxFontWidth do
      if Fonts[Scale, Width] <> 0 then
      begin
        DeleteObject(Fonts[Scale, Width]);
        Fonts[Scale, Width] := 0;
      end;
  end;
end;

function OutlineFont(Scale, Width: Integer): HFONT;
begin
  Scale := ClampScale(Scale);
  if Width < 0 then Width := 0
  else if Width > MaxFontWidth then Width := MaxFontWidth;
  if Fonts[Scale, Width] = 0 then
    Fonts[Scale, Width] := CreateFont(-FontHeight * Scale, Width, 0, 0, FW_NORMAL, 0, 0, 0, ANSI_CHARSET,
      PreferTrueType, CLIP_DEFAULT_PRECIS, AntialiasedQuality, DEFAULT_PITCH, 'Arial');
  OutlineFont := Fonts[Scale, Width];
end;

procedure EnsureGlyphCache(var Render: TTextRender);
var
  Code: Integer;
{$IFDEF HD_WIN32}
  Ch: Char;
  WideCh: WideChar;
  GlyphIndex: Word;
{$ENDIF}
begin
  if GlyphCacheReady[Render.Scale] then Exit;
  for Code := 0 to 255 do
  begin
    OutlineValid[Render.Scale, Code] := False;
    if IsOutlineCandidate(Chr(Code)) then
    begin
{$IFDEF HD_WIN32}
      Ch := Chr(Code);
      if MultiByteToWideChar(1252, 0, @Ch, 1, @WideCh, 1) = 1 then
        if (GetGlyphIndicesW(Render.Target, @WideCh, 1, @GlyphIndex, 1) <> InvalidPixel) and
          (GlyphIndex <> $FFFF) then
        begin
          WideChars[Code] := WideCh;
          OutlineValid[Render.Scale, Code] := True;
        end;
{$ELSE}
      if (Code >= Render.FirstChar) and (Code <= Render.LastChar) then
        OutlineValid[Render.Scale, Code] := True;
{$ENDIF}
    end;
  end;
{$IFDEF HD_WIN32}
  WideChars[Ord(' ')] := ' ';
{$ENDIF}
  GlyphCacheReady[Render.Scale] := True;
end;

function IsOutlineRunChar(const Render: TTextRender; Character: Char; Glyph: Byte): Boolean;
begin
  if not Render.HasOutline then
    IsOutlineRunChar := False
  else if Character = ' ' then
    IsOutlineRunChar := True
  else
    IsOutlineRunChar := (Glyph <> 0) and OutlineValid[Render.Scale, Ord(Character)];
end;

procedure BeginTextRender(var Render: TTextRender; Target, Atlas: HDC; Scale, Band: Integer);
var
  Font: HFONT;
  Metrics: TTextMetric;
begin
  Render.Target := Target;
  Render.Atlas := Atlas;
  Render.Scale := ClampScale(Scale);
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
  Font := OutlineFont(Render.Scale, 0);
  if Font = 0 then Exit;
  if SelectObject(Target, Font) = 0 then Exit;
  if not GetTextMetrics(Target, Metrics) then Exit;
  if Metrics.tmPitchAndFamily and TrueTypePitchFlag = 0 then Exit;
  Render.AverageWidth := Metrics.tmAveCharWidth;
{$IFNDEF HD_WIN32}
  Render.FirstChar := Metrics.tmFirstChar;
  Render.LastChar := Metrics.tmLastChar;
{$ENDIF}
  EnsureGlyphCache(Render);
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
  Glyph: WideChar;
{$ENDIF}
begin
  DrawOutlineGlyph := False;
  if not OutlineValid[Render.Scale, Ord(Character)] then Exit;
  if Width < Render.Scale + 1 then Exit;
{$IFDEF HD_WIN32}
  Glyph := WideChars[Ord(Character)];
{$ENDIF}
  FontWidth := 0;
  repeat
    Font := OutlineFont(Render.Scale, FontWidth);
    if Font = 0 then Exit;
    if SelectObject(Render.Target, Font) = 0 then Exit;
{$IFDEF HD_WIN32}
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
      NarrowWidth := LongInt(Render.AverageWidth) * Width div Fit;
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

function MeasureOutlineRunPx(var Render: TTextRender; const Text: string; RunStart, RunEnd: Integer): Integer;
var
  I, RunLen: Integer;
  Ext: TSize;
{$IFDEF HD_WIN32}
  WideBuf: array[0..255] of WideChar;
{$ELSE}
  AnsiBuf: array[0..255] of Char;
{$ENDIF}
begin
  RunLen := RunEnd - RunStart + 1;
  if RunLen <= 0 then
  begin
    MeasureOutlineRunPx := 0;
    Exit;
  end;
{$IFDEF HD_WIN32}
  for I := 0 to RunLen - 1 do
    WideBuf[I] := WideChars[Ord(Text[RunStart + I])];
  if GetTextExtentPoint32W(Render.Target, @WideBuf[0], RunLen, Ext) then
    MeasureOutlineRunPx := Ext.cx
  else
    MeasureOutlineRunPx := 0;
{$ELSE}
  for I := 0 to RunLen - 1 do
    AnsiBuf[I] := Text[RunStart + I];
  if GetTextExtentPoint(Render.Target, @AnsiBuf[0], RunLen, Ext) then
    MeasureOutlineRunPx := Ext.cx
  else
    MeasureOutlineRunPx := 0;
{$ENDIF}
end;

function MeasureSpanPx(var Render: TTextRender; const Text: string; StartIdx, EndIdx, FontWidth: Integer;
  const Columns, Advances: TFontByteTable): Integer;
var
  I, RunStart, Total: Integer;
  Font: HFONT;
begin
  Total := 0;
  if StartIdx > EndIdx then
  begin
    MeasureSpanPx := 0;
    Exit;
  end;
  if Render.HasOutline then
  begin
    Font := OutlineFont(Render.Scale, FontWidth);
    if Font <> 0 then SelectObject(Render.Target, Font);
  end;
  I := StartIdx;
  while I <= EndIdx do
  begin
    if IsOutlineRunChar(Render, Text[I], Columns[Ord(Text[I])]) then
    begin
      RunStart := I;
      while (I <= EndIdx) and IsOutlineRunChar(Render, Text[I], Columns[Ord(Text[I])]) do
        Inc(I);
      Inc(Total, MeasureOutlineRunPx(Render, Text, RunStart, I - 1));
    end
    else
    begin
      Inc(Total, Advances[Ord(Text[I])] * Render.Scale);
      Inc(I);
    end;
  end;
  MeasureSpanPx := Total;
end;

procedure DrawSpanPx(var Render: TTextRender; X, Y, FontWidth: Integer; UseClip: Boolean; const Clip: TRect;
  const Text: string; StartIdx, EndIdx: Integer; const Columns, Advances: TFontByteTable);
var
  I, RunStart, RunLen, K: Integer;
  Glyph: Byte;
  Font: HFONT;
  Ext: TSize;
{$IFDEF HD_WIN32}
  WideBuf: array[0..255] of WideChar;
{$ELSE}
  AnsiBuf: array[0..255] of Char;
{$ENDIF}
begin
  if StartIdx > EndIdx then Exit;
  if Render.HasOutline then
  begin
    Font := OutlineFont(Render.Scale, FontWidth);
    if Font <> 0 then SelectObject(Render.Target, Font);
  end;
  I := StartIdx;
  while I <= EndIdx do
  begin
    if IsOutlineRunChar(Render, Text[I], Columns[Ord(Text[I])]) then
    begin
      RunStart := I;
      while (I <= EndIdx) and IsOutlineRunChar(Render, Text[I], Columns[Ord(Text[I])]) do
        Inc(I);
      RunLen := I - RunStart;
{$IFDEF HD_WIN32}
      for K := 0 to RunLen - 1 do
        WideBuf[K] := WideChars[Ord(Text[RunStart + K])];
      if UseClip then
        ExtTextOutW(Render.Target, X, Y + Baseline * Render.Scale, ETO_CLIPPED, @Clip, @WideBuf[0], RunLen, nil)
      else
        ExtTextOutW(Render.Target, X, Y + Baseline * Render.Scale, 0, nil, @WideBuf[0], RunLen, nil);
      if GetTextExtentPoint32W(Render.Target, @WideBuf[0], RunLen, Ext) then
        Inc(X, Ext.cx);
{$ELSE}
      for K := 0 to RunLen - 1 do
        AnsiBuf[K] := Text[RunStart + K];
      if UseClip then
        ExtTextOut(Render.Target, X, Y + Baseline * Render.Scale, ETO_CLIPPED, @Clip, @AnsiBuf[0], RunLen, nil)
      else
        ExtTextOut(Render.Target, X, Y + Baseline * Render.Scale, 0, nil, @AnsiBuf[0], RunLen, nil);
      if GetTextExtentPoint(Render.Target, @AnsiBuf[0], RunLen, Ext) then
        Inc(X, Ext.cx);
{$ENDIF}
    end
    else
    begin
      Glyph := Columns[Ord(Text[I])];
      if Glyph <> 0 then
      begin
        StretchBlt(Render.Target, X, Y, CellWidth * Render.Scale, CellHeight * Render.Scale,
          Render.Atlas, Glyph * CellWidth, 0, CellWidth, CellHeight, SRCAND);
        StretchBlt(Render.Target, X, Y, CellWidth * Render.Scale, CellHeight * Render.Scale,
          Render.Atlas, Glyph * CellWidth, Render.Band * CellHeight, CellWidth, CellHeight, SRCINVERT);
      end;
      Inc(X, Advances[Ord(Text[I])] * Render.Scale);
      Inc(I);
    end;
  end;
end;

procedure DrawScaledText(Target, Atlas: HDC; Scale, Band, Left, Top, Width: Integer;
  TextAlignment: Word; SingleLine: Boolean; const Text: string;
  const Columns, Advances: TFontByteTable);
const
  TextAlignCenter = 1;
  TextAlignRight = 2;
type
  TSpan = record
    StartIdx, EndIdx: Integer;
  end;
var
  Render: TTextRender;
  Lines: array[1..MaxTextLines] of TSpan;
  Len, Pos, LineStart, LineEnd, BestBreak, I, LineCount, L: Integer;
  BoxLeftPx, BoxWidthPx, LineTopPx, LineStepPx, LineW, TargetW, FontWidth, NextW, CurX: Integer;
  Clip: TRect;
  UseClip: Boolean;
begin
  Len := Length(Text);
  if Len <= 0 then Exit;
  BeginTextRender(Render, Target, Atlas, Scale, Band);
  try
    BoxLeftPx := Left * Render.Scale;
    BoxWidthPx := Width * Render.Scale;
    LineTopPx := Top * Render.Scale;
    LineStepPx := CellHeight * Render.Scale;
    LineCount := 0;
    Pos := 1;
    while (Pos <= Len) and (LineCount < MaxTextLines) do
    begin
      LineStart := Pos;
      if SingleLine or (BoxWidthPx <= 0) then
      begin
        Inc(LineCount);
        Lines[LineCount].StartIdx := LineStart;
        Lines[LineCount].EndIdx := Len;
        Pos := Len + 1;
      end
      else if MeasureSpanPx(Render, Text, LineStart, Len, 0, Columns, Advances) <= BoxWidthPx then
      begin
        Inc(LineCount);
        Lines[LineCount].StartIdx := LineStart;
        Lines[LineCount].EndIdx := Len;
        Pos := Len + 1;
      end
      else
      begin
        BestBreak := 0;
        I := LineStart;
        while I <= Len do
        begin
          if Text[I] = ' ' then
          begin
            LineEnd := I - 1;
            while (LineEnd >= LineStart) and (Text[LineEnd] = ' ') do Dec(LineEnd);
            if LineEnd >= LineStart then
            begin
              if MeasureSpanPx(Render, Text, LineStart, LineEnd, 0, Columns, Advances) <= BoxWidthPx then
                BestBreak := I
              else
                Break;
            end;
          end;
          Inc(I);
        end;
        Inc(LineCount);
        if BestBreak > 0 then
        begin
          LineEnd := BestBreak - 1;
          while (LineEnd >= LineStart) and (Text[LineEnd] = ' ') do Dec(LineEnd);
          Lines[LineCount].StartIdx := LineStart;
          Lines[LineCount].EndIdx := LineEnd;
          Pos := BestBreak + 1;
          while (Pos <= Len) and (Text[Pos] = ' ') do Inc(Pos);
        end
        else
        begin
          I := LineStart;
          while (I <= Len) and (Text[I] = ' ') do Inc(I);
          while (I <= Len) and (Text[I] <> ' ') do Inc(I);
          Lines[LineCount].StartIdx := LineStart;
          Lines[LineCount].EndIdx := I - 1;
          if I <= Len then
          begin
            Pos := I + 1;
            while (Pos <= Len) and (Text[Pos] = ' ') do Inc(Pos);
          end
          else
            Pos := Len + 1;
        end;
      end;
    end;
    UseClip := BoxWidthPx > 0;
    for L := 1 to LineCount do
    begin
      LineStart := Lines[L].StartIdx;
      LineEnd := Lines[L].EndIdx;
      if LineStart <= LineEnd then
      begin
        FontWidth := 0;
        LineW := MeasureSpanPx(Render, Text, LineStart, LineEnd, 0, Columns, Advances);
        if Render.HasOutline and (BoxWidthPx > 0) and (LineW > BoxWidthPx) then
        begin
          TargetW := BoxWidthPx;
          if (TextAlignment = TextAlignCenter) and (BoxWidthPx >= 12 * Render.Scale) then
            Dec(TargetW, 2 * Render.Scale)
          else if (TextAlignment = TextAlignRight) and (BoxWidthPx >= 8 * Render.Scale) then
            Dec(TargetW, Render.Scale);
          if TargetW < Render.Scale then TargetW := Render.Scale;
          FontWidth := LongInt(Render.AverageWidth) * TargetW div LineW;
          if FontWidth > MaxFontWidth then FontWidth := MaxFontWidth;
          if FontWidth < Render.Scale then FontWidth := Render.Scale;
          LineW := MeasureSpanPx(Render, Text, LineStart, LineEnd, FontWidth, Columns, Advances);
          while (LineW > TargetW) and (FontWidth > Render.Scale) do
          begin
            Dec(FontWidth);
            LineW := MeasureSpanPx(Render, Text, LineStart, LineEnd, FontWidth, Columns, Advances);
          end;
          while (FontWidth > 0) and (FontWidth < MaxFontWidth) do
          begin
            NextW := MeasureSpanPx(Render, Text, LineStart, LineEnd, FontWidth + 1, Columns, Advances);
            if NextW <= TargetW then
            begin
              Inc(FontWidth);
              LineW := NextW;
            end
            else
              Break;
          end;
        end;
        case TextAlignment of
          TextAlignCenter:
            begin
              CurX := BoxLeftPx + (BoxWidthPx - LineW) div 2;
              if UseClip and (CurX < BoxLeftPx) then CurX := BoxLeftPx;
            end;
          TextAlignRight:
            begin
              CurX := BoxLeftPx + BoxWidthPx - LineW;
              if Render.HasOutline and (BoxWidthPx >= LineW + Render.Scale) then
                Dec(CurX, Render.Scale);
              if UseClip and (CurX < BoxLeftPx) then CurX := BoxLeftPx;
            end;
        else
          CurX := BoxLeftPx;
        end;
        Clip.Left := BoxLeftPx;
        Clip.Top := LineTopPx;
        Clip.Right := BoxLeftPx + BoxWidthPx;
        Clip.Bottom := LineTopPx + LineStepPx;
        DrawSpanPx(Render, CurX, LineTopPx, FontWidth, UseClip, Clip, Text, LineStart, LineEnd, Columns, Advances);
      end;
      Inc(LineTopPx, LineStepPx);
    end;
  finally
    EndTextRender(Render);
  end;
end;

function MeasureTextLogicalWidth(const Text: string; Scale: Integer;
  const Columns, Advances: TFontByteTable): Integer;
var
  Render: TTextRender;
  DC: HDC;
  Font: HFONT;
  Metrics: TTextMetric;
  Px: Integer;
begin
  MeasureTextLogicalWidth := 0;
  if Length(Text) <= 0 then Exit;
  Scale := ClampScale(Scale);
  FillChar(Render, SizeOf(Render), 0);
  Render.Scale := Scale;
  DC := CreateCompatibleDC(0);
  if DC <> 0 then
  begin
    Render.Target := DC;
    SetMapMode(DC, MM_TEXT);
    Font := OutlineFont(Scale, 0);
    if (Font <> 0) and (SelectObject(DC, Font) <> 0) and GetTextMetrics(DC, Metrics) and
      (Metrics.tmPitchAndFamily and TrueTypePitchFlag <> 0) then
    begin
      Render.AverageWidth := Metrics.tmAveCharWidth;
{$IFNDEF HD_WIN32}
      Render.FirstChar := Metrics.tmFirstChar;
      Render.LastChar := Metrics.tmLastChar;
{$ENDIF}
      EnsureGlyphCache(Render);
      Render.HasOutline := True;
    end;
    Px := MeasureSpanPx(Render, Text, 1, Length(Text), 0, Columns, Advances);
    DeleteDC(DC);
  end
  else
    Px := MeasureSpanPx(Render, Text, 1, Length(Text), 0, Columns, Advances);
  MeasureTextLogicalWidth := (Px + Scale - 1) div Scale;
end;

end.
