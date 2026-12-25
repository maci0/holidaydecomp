unit FLAT;
{ The launcher's look: colors, letters, the boarding pass and its controls.

  Positions are in units: the window has 1200 x 648 of them, each Zoom pixels wide. Stage holds the window without its
  controls. A control copies its part of Stage to Desk, draws on it and shows the result in one step, so nothing flickers. }

interface

uses Windows, Messages, Classes, Graphics, Controls, Forms, StdCtrls, PAINT;

const
  ikInk = $05202B;
  ikDeep = $0B3A4C;
  ikLagoon = $12B5B0;
  ikLagoonDeep = $0A6E74;
  ikSun = $FFBF3C;
  ikSunLight = $FFD983;
  ikCoral = $FF6B4A;
  ikCoralLight = $FF8A6E;
  ikCoralDeep = $B8351A;
  ikSand = $FFF1D2;
  ikFoam = $FFFFFF;
  ikSoft = $47626E; { less important text }
  ikLine = $C9BFA4;

  { The pass. Its stub hangs below the perforation. }
  PassLeft = 40;
  PassTop = 164;
  Perforation = 484;
  PassBottom = 620;
  NarrowPass = 456;
  WidePass = 760;
  Padding = 28;

type
  TStyle = (tsTitle, tsValue, tsTab, tsText, tsStrong, tsSmall);
  TFlatKind = (fkTab, fkStub, fkPlain, fkQuiet, fkChoice, fkCheck, fkDrop, fkPick);
  TFlat = class(TCustomControl)
  private
    FHover, FDown, FChecked: Boolean;
    FDetail, FCode: string;
    FPercent: Integer;
    procedure SetChecked(Value: Boolean);
    procedure SetDetail(const Value: string);
    procedure SetCode(const Value: string);
    procedure SetPercent(Value: Integer);
    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure CMDialogKey(var Msg: TCMDialogKey); message CM_DIALOGKEY;
    procedure CMRepaint(var Msg: TMessage); message CM_TEXTCHANGED;
    procedure CMEnabled(var Msg: TMessage); message CM_ENABLEDCHANGED;
    procedure WMEraseBkgnd(var Msg: TMessage); message WM_ERASEBKGND;
    procedure WMSetFocus(var Msg: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Msg: TWMKillFocus); message WM_KILLFOCUS;
    procedure Refresh_;
    procedure PaintStub;
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure Paint; override;
  public
    Kind: TFlatKind;
    X, Y, W, H: Double; { in units }
    constructor Create(AOwner: TComponent); override;
    { Moves the control when these or Zoom have changed. }
    procedure Place(AX, AY, AW, AH: Double);
    procedure Draw; { on the desk, over a copy of the stage }
    property Checked: Boolean read FChecked write SetChecked;
    property Detail: string read FDetail write SetDetail; { a second, smaller line }
    property Code: string read FCode write SetCode; { in the bars on a stub }
    property Percent: Integer read FPercent write SetPercent; { done of a stub's work, or -1 }
    property Hover: Boolean read FHover;
    property Caption;
    property OnClick;
  end;
  TRollKind = (rkMenu, rkRows, rkTalk);
  { A list: a menu below a button, the lobbies on the network, or the chat, whose lines it wraps. }
  TRoll = class(TCustomControl)
  private
    FItems: TStringList; { a second column follows a tab }
    FLines: TStringList; { of a chat }
    FTop, FSelected: Integer; { FTop is the first row shown }
    FDragging: Boolean;
    FOnPick: TNotifyEvent;
    procedure Change(Top, Selected: Integer);
    function Count: Integer;
    function Rows: Integer;
    function RowAt(X, Y: Integer): Integer;
    procedure Wrap(const Text: string);
    procedure Drag(Y: Integer);
    procedure WMGetDlgCode(var Msg: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure WMEraseBkgnd(var Msg: TMessage); message WM_ERASEBKGND;
    procedure WMKillFocus(var Msg: TWMKillFocus); message WM_KILLFOCUS;
    procedure WMSetFocus(var Msg: TWMSetFocus); message WM_SETFOCUS;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure Paint; override;
  public
    Kind: TRollKind;
    X, Y, W, H, RowHigh: Double;
    Checked: Integer; { the current choice of a menu }
    Action: string; { what a click on a row does }
    Cue: string; { shown while there are no rows }
    Closed: DWORD; { when a menu lost the focus }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Place(AX, AY, AW, AH: Double);
    procedure Draw;
    { Keeps the selected row if its text is still there. }
    procedure SetItems(List: TStrings);
    procedure Add(const Text: string);
    procedure Clear;
    procedure Choose(Row: Integer);
    property Items: TStringList read FItems;
    property Selected: Integer read FSelected;
    property OnPick: TNotifyEvent read FOnPick write FOnPick;
  end;
  { A line of text to edit. Without the focus it looks like the rest of the page, and a path shows its last folder. }
  TField = class(TEdit)
  private
    procedure CMEnabled(var Msg: TMessage); message CM_ENABLEDCHANGED;
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Msg: TWMPaint); message WM_PAINT;
    procedure WMSetFocus(var Msg: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Msg: TWMKillFocus); message WM_KILLFOCUS;
  public
    X, Y, W: Double; { of its frame }
    Path: Boolean;
    Cue: string; { an example for an empty field }
    procedure Place(AX, AY, AW: Double);
    procedure Draw;
  end;

const
  FieldHigh = 38;

var
  Zoom: Double = 1;
  Stage, Desk: TSheet;
  { The focus is shown once the keyboard is used. }
  Keyboard: Boolean;

function Px(Units: Double): Integer;
{ Registers the font of the text fields and returns its name, or '' if the system refuses it. }
function LoadFont: string;
function TextHeight(Style: TStyle): Integer; { in pixels, for a text field }
function TextWide(Style: TStyle; const Text: string): Double;
{ Text that does not fit gets dots at its end, or in the middle of a path. }
function Fitting(Style: TStyle; const Text: string; W: Double; Path: Boolean = False): string;
{ One line, W wide if W > 0. Y is its top. }
procedure PrintLine(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y: Double; const Text: string; W: Double = 0; Path: Boolean = False);
{ Wraps the text and returns the height it took, at most Lines lines. }
function PrintBox(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y, W: Double; const Text: string; Lines: Integer = 99): Double;
{ The largest title that fits. }
procedure PrintTitle(Sheet: TSheet; Ink: TInk; X, Y, W: Double; const Text: string);
procedure PrintBlock(Sheet: TSheet; Ink: TInk; X, Y, W, H, Radius: Double);
{ The frame of a text field. }
procedure PrintField(Sheet: TSheet; X, Y, W, H: Double; Focused: Boolean);
{ The pass without its stub, and the shadow of both. }
procedure PrintPass(Sheet: TSheet; W: Double; Torn: Boolean);
{ Drop and Angle move the stub away from its pass. Percent fills it, or is -1. }
procedure PrintStub(Sheet: TSheet; W, Drop, Angle: Double; Fill, Ink: TInk; const Text, Detail, Code: string;
  Percent: Integer; Ring: Boolean);
{ Shows Window and its controls in one step, so that no half-drawn page is ever seen. }
procedure ShowAll(Window: TWinControl);
{ An SVG path from the resources, scaled so that its width of Units becomes W. }
procedure PrintPath(Sheet: TSheet; const Resource: string; X, Y, W: Double);

implementation

uses SysUtils;

const
  LineHeights: array[TStyle] of Double = (54, 28, 26, 22, 22, 18);
  Sizes: array[TStyle] of Double = (54, 24, 21, 15.5, 15.5, 13.57);
  Notch = 12;
  Bite = 3;    { radius of a hole of the perforation }
  Pitch = 11.4; { between two holes }
  Lift = 5; { of a stub under the mouse }
  ShadowDrop = 7;

type
  TFaces = (fcPoster, fcLabel, fcText, fcStrong);

var
  Faces: array[TFaces] of TFace;
  Pen: TShape;

function AddFontMemResourceEx(Data: Pointer; Size: DWORD; Reserved: Pointer; var Count: DWORD): THandle; stdcall;
  external 'gdi32.dll';

function LoadFont: string;
const
  Resources: array[TFaces] of string = ('POSTER', 'LABEL', 'SANS', 'SANSBOLD');
var
  Face: TFaces;
  Count: DWORD;
  Stream: TResourceStream;
begin
  for Face := Low(TFaces) to High(TFaces) do Faces[Face] := TFace.Create(Resources[Face]);
  Pen := TShape.Create;
  Result := 'Holiday Sans';
  Stream := TResourceStream.Create(HInstance, Resources[fcText], RT_RCDATA);
  try
    if AddFontMemResourceEx(Stream.Memory, Stream.Size, nil, Count) = 0 then Result := '';
  finally
    Stream.Free;
  end;
end;

function Px(Units: Double): Integer;
begin
  Result := Round(Units * Zoom);
end;

function FaceOf(Style: TStyle): TFace;
const
  Of_: array[TStyle] of TFaces = (fcPoster, fcLabel, fcLabel, fcText, fcStrong, fcText);
begin
  Result := Faces[Of_[Style]];
end;

{ In pixels. The small letters of text get a whole number of them, which keeps their edges sharp. }
function SizeOf_(Style: TStyle): Double;
const
  SmallLetter = 0.516; { of the size }
begin
  Result := Sizes[Style] * Zoom;
  if Style in [tsText, tsStrong, tsSmall] then Result := Round(Result * SmallLetter) / SmallLetter;
end;

function TextHeight(Style: TStyle): Integer;
begin
  Result := Round(SizeOf_(Style));
end;

{ For letters that the program's fonts lack, such as Greek ones in the name of a folder. }
function OtherFont(Size: Double; Bold: Boolean): HFONT;
const
  Weights: array[Boolean] of Integer = (FW_NORMAL, FW_BOLD);
begin
  Result := CreateFont(-Round(Size), 0, 0, 0, Weights[Bold], 0, 0, 0, DEFAULT_CHARSET, OUT_DEFAULT_PRECIS,
    CLIP_DEFAULT_PRECIS, ANTIALIASED_QUALITY, DEFAULT_PITCH, 'Tahoma');
end;

{ In pixels. }
function WideOf(Face: TFace; const Text: string; Size: Double): Double;
var
  Font: HFONT;
  Extent: TSize;
begin
  if Face.Covers(Text) then Result := Face.Wide(Text, Size)
  else
  begin
    Font := SelectObject(Desk.DC, OtherFont(Size, Face <> Faces[fcText]));
    GetTextExtentPoint32(Desk.DC, PChar(Text), Length(Text), Extent);
    DeleteObject(SelectObject(Desk.DC, Font));
    Result := Extent.cx;
  end;
end;

procedure WriteOn(Sheet: TSheet; Face: TFace; Ink: TInk; X: Double; Base: Integer; Size: Double; const Text: string);
var
  Font: HFONT;
begin
  if Face.Covers(Text) then
  begin
    Pen.Clear;
    Face.Write(Pen, X, Base, Size, Text);
    Pen.Draw(Sheet, Ink);
    Exit;
  end;
  Font := SelectObject(Sheet.DC, OtherFont(Size, Face <> Faces[fcText]));
  SetBkMode(Sheet.DC, TRANSPARENT);
  SetTextAlign(Sheet.DC, TA_BASELINE);
  SetTextColor(Sheet.DC, (Ink and $FF) shl 16 or Ink and $FF00 or Ink shr 16);
  ExtTextOut(Sheet.DC, Round(X), Base, ETO_CLIPPED, @Sheet.Clip, PChar(Text), Length(Text), nil);
  GdiFlush;
  DeleteObject(SelectObject(Sheet.DC, Font));
end;

function TextWide(Style: TStyle; const Text: string): Double;
begin
  Result := WideOf(FaceOf(Style), Text, SizeOf_(Style)) / Zoom;
end;

function Fitting(Style: TStyle; const Text: string; W: Double; Path: Boolean): string;
const
  Dots = '...';
var
  Head, Tail: string;
  Slash: Integer;
begin
  Result := Text;
  if TextWide(Style, Text) <= W then Exit;
  Tail := '';
  Head := Text;
  if Path then
  begin
    { The last folder matters most. }
    Slash := LastDelimiter('\', ExcludeTrailingPathDelimiter(Text));
    if Slash > 1 then
    begin
      Tail := Copy(Text, Slash, MaxInt);
      Head := Copy(Text, 1, Slash - 1);
      if TextWide(Style, Dots + Tail) >= W then
      begin
        Head := Dots + Tail;
        Tail := '';
      end;
    end;
  end;
  while (Head <> '') and (TextWide(Style, Head + Dots + Tail) > W) do Delete(Head, Length(Head), 1);
  Result := TrimRight(Head) + Dots + Tail;
end;

procedure PrintLine(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y: Double; const Text: string; W: Double; Path: Boolean);
const
  Capital = 0.7; { height, of the size }
var
  Shown: string;
begin
  if Text = '' then Exit;
  Shown := Text;
  if W > 0 then Shown := Fitting(Style, Text, W, Path);
  WriteOn(Sheet, FaceOf(Style), Ink, X * Zoom, Round((Y + LineHeights[Style] / 2) * Zoom + Capital * SizeOf_(Style) / 2),
    SizeOf_(Style), Shown);
end;

{ Cuts the first line that fits from Rest. }
function CutLine(Style: TStyle; var Rest: string; W: Double): string;
var
  Stop, Space, Fits: Integer;
begin
  Stop := Pos(#10, Rest);
  if Stop = 0 then Stop := Length(Rest) + 1;
  Result := TrimRight(Copy(Rest, 1, Stop - 1));
  if TextWide(Style, Result) <= W then
  begin
    Delete(Rest, 1, Stop);
    Exit;
  end;
  Fits := 0;
  Space := 0;
  while TextWide(Style, Copy(Rest, 1, Fits + 1)) <= W do
  begin
    Inc(Fits);
    if Rest[Fits] in [' ', '\', '/'] then Space := Fits;
  end;
  if Rest[Fits + 1] = ' ' then Space := Fits + 1;
  { A word that is too long is cut. }
  if Space = 0 then Space := Fits;
  if Space = 0 then Space := 1;
  Result := TrimRight(Copy(Rest, 1, Space));
  Delete(Rest, 1, Space);
end;

function PrintBox(Sheet: TSheet; Style: TStyle; Ink: TInk; X, Y, W: Double; const Text: string; Lines: Integer): Double;
var
  Rest: string;
begin
  Result := 0;
  Rest := Text;
  while Rest <> '' do
  begin
    Dec(Lines);
    if Lines = 0 then
    begin
      PrintLine(Sheet, Style, Ink, X, Y + Result, StringReplace(Rest, #13#10, ' ', [rfReplaceAll]), W);
      Rest := '';
    end
    else PrintLine(Sheet, Style, Ink, X, Y + Result, CutLine(Style, Rest, W));
    Result := Result + LineHeights[Style];
  end;
end;

procedure PrintTitle(Sheet: TSheet; Ink: TInk; X, Y, W: Double; const Text: string);
var
  Size, Wide: Double;
begin
  Size := Sizes[tsTitle] * Zoom;
  Wide := WideOf(Faces[fcPoster], Text, Size);
  if Wide > W * Zoom then Size := Size * W * Zoom / Wide;
  WriteOn(Sheet, Faces[fcPoster], Ink, X * Zoom, Px(Y + 44), Size, Text);
end;

procedure PrintBlock(Sheet: TSheet; Ink: TInk; X, Y, W, H, Radius: Double);
begin
  Pen.Clear;
  Pen.Box(Px(X), Px(Y), Px(X + W) - Px(X), Px(Y + H) - Px(Y), Radius * Zoom);
  Pen.Draw(Sheet, Ink);
end;

{ A block with a line around it, Thick pixels wide. }
procedure Framed(Sheet: TSheet; X, Y, W, H, Radius: Double; Fill, Edge: TInk; Thick: Integer);
var
  L, T, R, B: Integer;
begin
  L := Px(X);
  T := Px(Y);
  R := Px(X + W);
  B := Px(Y + H);
  Pen.Clear;
  Pen.Box(L, T, R - L, B - T, Radius * Zoom);
  Pen.Draw(Sheet, Edge);
  Pen.Clear;
  Pen.Box(L + Thick, T + Thick, R - L - 2 * Thick, B - T - 2 * Thick, Radius * Zoom - Thick);
  Pen.Draw(Sheet, Fill);
end;

function Thin: Integer;
begin
  Result := Px(1.25);
  if Result < 1 then Result := 1;
end;

function Thick: Integer;
begin
  Result := Px(2.5);
  if Result < 2 then Result := 2;
end;

procedure PrintField(Sheet: TSheet; X, Y, W, H: Double; Focused: Boolean);
begin
  if Focused then Framed(Sheet, X, Y, W, H, 4, ikFoam, ikInk, Thick)
  else Framed(Sheet, X, Y, W, H, 4, ikSand, ikDeep, Thin);
end;

{ The torn edge at Y from left to right or back: half circles are bitten out of the paper. Down is 1 for paper above the
  edge and -1 for paper below it. }
procedure TornEdge(W, Y: Double; Down: Integer);
var
  I, Count: Integer;
  First, X: Double;
begin
  Count := Trunc((W - 2 * Notch - Pitch) / Pitch);
  First := PassLeft + (W - (Count - 1) * Pitch) / 2;
  if Down > 0 then
    for I := Count - 1 downto 0 do
    begin
      X := First + I * Pitch;
      Pen.Arc(X, Y, Bite, 0, -180);
    end
  else
    for I := 0 to Count - 1 do
    begin
      X := First + I * Pitch;
      Pen.Arc(X, Y, Bite, 180, 0);
    end;
end;

{ The tabs stand on its upper corners. The wide pass goes on to the right of them. }
procedure TopCorners(W: Double);
const
  Corner = 4;
begin
  Pen.Move(PassLeft, PassTop);
  if W <= NarrowPass then Pen.Line(PassLeft + W, PassTop)
  else Pen.Arc(PassLeft + W - Corner, PassTop + Corner, Corner, -90, 0);
end;

procedure BodyShape(W: Double);
begin
  Pen.Clear;
  Pen.Turn := Scaled(Zoom);
  TopCorners(W);
  Pen.Arc(PassLeft + W, Perforation, Notch, -90, -180);
  TornEdge(W, Perforation, 1);
  Pen.Arc(PassLeft, Perforation, Notch, 0, -90);
  Pen.Close;
  Pen.Turn := NoTurn;
end;

{ Turn has the stub's place. }
procedure StubShape(W: Double);
const
  Corner = 4;
begin
  Pen.Move(PassLeft + Notch, Perforation);
  TornEdge(W, Perforation, -1);
  Pen.Arc(PassLeft + W, Perforation, Notch, 180, 90);
  Pen.Arc(PassLeft + W - Corner, PassBottom - Corner, Corner, 0, 90);
  Pen.Arc(PassLeft + Corner, PassBottom - Corner, Corner, 90, 180);
  Pen.Arc(PassLeft, Perforation, Notch, 90, 0);
  Pen.Close;
end;

const
  ShadowAlpha = 72;

procedure PrintPass(Sheet: TSheet; W: Double; Torn: Boolean);
begin
  Pen.Clear;
  Pen.Turn := Scaled(Zoom);
  Pen.Turn.Y := ShadowDrop * Zoom;
  { The shadows of both parts are one, so that they do not add up. }
  TopCorners(W);
  Pen.Arc(PassLeft + W, Perforation, Notch, -90, -180);
  if not Torn then
  begin
    Pen.Arc(PassLeft + W, Perforation, Notch, -180, -270);
    Pen.Arc(PassLeft + W - 4, PassBottom - 4, 4, 0, 90);
    Pen.Arc(PassLeft + 4, PassBottom - 4, 4, 90, 180);
    Pen.Arc(PassLeft, Perforation, Notch, 90, 0);
  end;
  Pen.Arc(PassLeft, Perforation, Notch, 0, -90);
  Pen.Close;
  Pen.Draw(Sheet, ikInk, ShadowAlpha);
  BodyShape(W);
  Pen.Draw(Sheet, ikFoam);
end;

{ Code 128, set B: bars and gaps in turn, in modules. }
function BarsOf(const Text: string): string;
const
  Patterns: array[0..106] of string[7] = ('212222', '222122', '222221', '121223', '121322', '131222', '122213', '122312',
    '132212', '221213', '221312', '231212', '112232', '122132', '122231', '113222', '123122', '123221', '223211', '221132',
    '221231', '213212', '223112', '312131', '311222', '321122', '321221', '312212', '322112', '322211', '212123', '212321',
    '232121', '111323', '131123', '131321', '112313', '132113', '132311', '211313', '231113', '231311', '112133', '112331',
    '132131', '113123', '113321', '133121', '313121', '211331', '231131', '213113', '213311', '213131', '311123', '311321',
    '331121', '312113', '312311', '332111', '314111', '221411', '431111', '111224', '111422', '121124', '121421', '141122',
    '141221', '112214', '112412', '122114', '122411', '142112', '142211', '241211', '221114', '413111', '241112', '134111',
    '111242', '121142', '121241', '114212', '124112', '124211', '411212', '421112', '421211', '212141', '214121', '412121',
    '111143', '111341', '131141', '114113', '114311', '411113', '411311', '113141', '114131', '311141', '411131', '211412',
    '211214', '211232', '2331112');
  StartB = 104;
  Stop = 106;
var
  I, Sum: Integer;
begin
  Sum := StartB;
  Result := Patterns[StartB];
  for I := 1 to Length(Text) do
  begin
    Inc(Sum, I * (Ord(Text[I]) - 32));
    Result := Result + Patterns[Ord(Text[I]) - 32];
  end;
  Result := Result + Patterns[Sum mod 103] + Patterns[Stop];
end;

procedure PrintStub(Sheet: TSheet; W, Drop, Angle: Double; Fill, Ink: TInk; const Text, Detail, Code: string;
  Percent: Integer; Ring: Boolean);
const
  Largest = 92;
  Module = 2; { width of the thinnest bar }
  BarTop = Perforation + 40;
  BarHigh = 60;
var
  Place: TTurn;
  Bars: string;
  I: Integer;
  X, Room, Size, BarWide, Middle, Edge: Double;
  Clip: TRect;
begin
  { Turns around the left end of the perforation. }
  Place.A := Cos(Angle * Pi / 180) * Zoom;
  Place.B := Sin(Angle * Pi / 180) * Zoom;
  Place.C := -Place.B;
  Place.D := Place.A;
  Place.X := PassLeft * Zoom - (PassLeft * Place.A + Perforation * Place.C);
  Place.Y := (Perforation + Drop) * Zoom - (PassLeft * Place.B + Perforation * Place.D);
  if (Angle = 0) then Place.Y := Round(Place.Y);
  Pen.Clear;
  Pen.Turn := Place;
  if Drop > Lift then
  begin
    Pen.Turn.Y := Place.Y + ShadowDrop * Zoom;
    StubShape(W);
    Pen.Draw(Sheet, ikInk, ShadowAlpha);
    Pen.Clear;
    Pen.Turn := Place;
  end;
  StubShape(W);
  if Percent < 0 then Pen.Draw(Sheet, Fill)
  else
  begin
    Pen.Draw(Sheet, ikSand);
    Clip := Sheet.Clip;
    Edge := (PassLeft + W * Percent / 100) * Zoom;
    if Sheet.Clip.Right > Round(Edge) then Sheet.Clip.Right := Round(Edge);
    Pen.Draw(Sheet, Fill);
    Sheet.Clip := Clip;
  end;
  if Ring then
  begin
    Pen.Clear;
    Pen.Box(PassLeft + 8, Perforation + 10, W - 16, PassBottom - Perforation - 17, 4);
    Pen.Box(PassLeft + 10.5, Perforation + 12.5, W - 21, PassBottom - Perforation - 22, 2, True);
    Pen.Draw(Sheet, ikInk);
  end;
  Room := W - 2 * Padding;
  Bars := '';
  BarWide := 0;
  if Code <> '' then
  begin
    Bars := BarsOf(Code);
    for I := 1 to Length(Bars) do BarWide := BarWide + Module * (Ord(Bars[I]) - Ord('0'));
    { Long words need the place of the bars. }
    if Faces[fcPoster].Wide(Text, 60) > Room - BarWide - Padding then Bars := '' else Room := Room - BarWide - Padding;
  end;
  Size := Largest;
  if Detail <> '' then Size := 66;
  X := Faces[fcPoster].Wide(Text, Size);
  if X > Room then Size := Size * Room / X;
  Middle := (Perforation + PassBottom) / 2 + 4;
  if Detail <> '' then Middle := Middle - 14;
  Pen.Clear;
  Faces[fcPoster].Write(Pen, PassLeft + Padding, Middle + 0.35 * Size, Size, Text);
  Pen.Draw(Sheet, Ink);
  if Detail <> '' then
  begin
    Pen.Clear;
    Faces[fcText].Write(Pen, PassLeft + Padding + 1, Middle + 0.35 * Size + 28, SizeOf_(tsText) / Zoom, Detail);
    Pen.Draw(Sheet, Ink);
  end;
  if Bars <> '' then
  begin
    X := PassLeft + W - Padding - BarWide;
    Pen.Clear;
    for I := 1 to Length(Bars) do
    begin
      if Odd(I) then Pen.Box(X, BarTop, Module * (Ord(Bars[I]) - Ord('0')), BarHigh, 0);
      X := X + Module * (Ord(Bars[I]) - Ord('0'));
    end;
    Pen.Draw(Sheet, Ink);
  end;
  Pen.Turn := NoTurn;
end;

{ Lines of a color, a space and a path. The first line is the picture's left, top and width. }
procedure PrintPath(Sheet: TSheet; const Resource: string; X, Y, W: Double);
var
  Stream: TResourceStream;
  Lines: TStringList;
  Part: string;
  Left, Top, Wide: Double;
  I, Code: Integer;

  function Number: Double;
  begin
    Val(Copy(Part, 1, Pos(' ', Part) - 1), Result, Code);
    Delete(Part, 1, Pos(' ', Part));
  end;

begin
  Lines := TStringList.Create;
  Stream := TResourceStream.Create(HInstance, Resource, RT_RCDATA);
  try
    Lines.LoadFromStream(Stream);
    Part := Lines[0] + ' ';
    Left := Number;
    Top := Number;
    Wide := Number;
    Pen.Turn := Scaled(W / Wide * Zoom);
    Pen.Turn.X := X * Zoom - Left * Pen.Turn.A;
    Pen.Turn.Y := Y * Zoom - Top * Pen.Turn.A;
    for I := 1 to Lines.Count - 1 do
    begin
      Pen.Clear;
      Pen.Path(Copy(Lines[I], 8, MaxInt));
      Pen.Draw(Sheet, StrToIntDef('$' + Copy(Lines[I], 1, 6), 0));
    end;
    Pen.Turn := NoTurn;
  finally
    Stream.Free;
    Lines.Free;
  end;
end;

{ Copies the control's part of the stage to the desk. }
procedure Begin_(Control: TControl);
begin
  Desk.Take(Stage, Control.BoundsRect);
  Desk.Clip := Control.BoundsRect;
end;

procedure End_(Control: TControl; Canvas: TCanvas);
begin
  Desk.Clip := Rect(0, 0, Desk.Width, Desk.Height);
  BitBlt(Canvas.Handle, 0, 0, Control.Width, Control.Height, Desk.DC, Control.Left, Control.Top, SRCCOPY);
end;

constructor TFlat.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csDoubleClicks] + [csOpaque];
  TabStop := True;
  FPercent := -1;
end;

{ Shows the change now, before a slow click handler runs. }
procedure TFlat.Refresh_;
begin
  Invalidate;
  if Showing then Update;
end;

procedure TFlat.Place(AX, AY, AW, AH: Double);
var
  Extra: Integer;
begin
  X := AX;
  Y := AY;
  W := AW;
  H := AH;
  Extra := 0;
  { Room to lift the stub. }
  if Kind = fkStub then Extra := Px(Lift + ShadowDrop);
  SetBounds(Px(X), Px(Y), Px(X + W) - Px(X), Px(Y + H) - Px(Y) + Extra);
end;

procedure TFlat.SetChecked(Value: Boolean);
begin
  if Value = FChecked then Exit;
  FChecked := Value;
  Invalidate;
end;

procedure TFlat.SetDetail(const Value: string);
begin
  if Value = FDetail then Exit;
  FDetail := Value;
  Invalidate;
end;

procedure TFlat.SetCode(const Value: string);
begin
  if Value = FCode then Exit;
  FCode := Value;
  Invalidate;
end;

procedure TFlat.SetPercent(Value: Integer);
begin
  if Value = FPercent then Exit;
  FPercent := Value;
  Invalidate;
end;

procedure TFlat.CMMouseEnter(var Msg: TMessage);
begin
  FHover := True;
  Refresh_;
end;

procedure TFlat.CMMouseLeave(var Msg: TMessage);
begin
  FHover := False;
  Refresh_;
end;

procedure TFlat.CMDialogKey(var Msg: TCMDialogKey);
begin
  { With the mouse the focus does not show, and Enter is for the stub. }
  if Focused and (Keyboard or (Kind = fkStub)) and (Msg.CharCode = VK_RETURN) then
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

procedure TFlat.WMEraseBkgnd(var Msg: TMessage);
begin
  Msg.Result := 1;
end;

procedure TFlat.WMSetFocus(var Msg: TWMSetFocus);
begin
  inherited;
  Invalidate;
end;

procedure TFlat.WMKillFocus(var Msg: TWMKillFocus);
begin
  inherited;
  FDown := False;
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
  FDown := Button = mbLeft;
  if CanFocus then SetFocus;
  if FDown and (Kind in [fkTab, fkChoice, fkDrop]) then
  begin
    { These act at once, as tabs and lists do elsewhere. }
    FDown := False;
    ControlState := ControlState - [csClicked];
    Click;
  end
  else Refresh_;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TFlat.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FDown then
  begin
    FDown := False;
    Refresh_;
  end;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TFlat.PaintStub;
var
  Drop: Double;
  Fill, Ink: TInk;
begin
  Fill := ikCoral;
  Ink := ikInk;
  Drop := 0;
  if not Enabled and (FPercent < 0) then
  begin
    Fill := ikSand;
    Ink := ikSoft;
  end
  else if FHover and Enabled then
  begin
    Drop := Lift;
    if FDown then Drop := 2 else Fill := ikCoralLight;
  end;
  PrintStub(Desk, W, Drop, 0, Fill, Ink, Caption, FDetail, FCode, FPercent, Focused and Keyboard);
end;

procedure TFlat.Paint;
begin
  Begin_(Self);
  Draw;
  End_(Self, Canvas);
end;

procedure TFlat.Draw;
var
  Fill, Edge, Ink: TInk;
  Ring: Boolean;
  Wide, Middle: Double;
  Style: TStyle;

  procedure Tick(X, Y: Double);
  begin
    Pen.Clear;
    Pen.Stroke(Zoom * X, Zoom * Y, Zoom * (X + 3.5), Zoom * (Y + 3.5), Zoom * 2.4);
    Pen.Stroke(Zoom * (X + 3.5), Zoom * (Y + 3.5), Zoom * (X + 10), Zoom * (Y - 4), Zoom * 2.4);
    Pen.Draw(Desk, ikInk);
  end;

begin
  Ring := Focused and Keyboard;
  Middle := Y + H / 2;
  Ink := ikInk;
  case Kind of
    fkStub: PaintStub;
    fkTab:
      begin
        Pen.Clear;
        Pen.Turn := Scaled(Zoom);
        Pen.Move(X, Y + H);
        Pen.Arc(X + 4, Y + 4, 4, 180, 270);
        Pen.Arc(X + W - 4, Y + 4, 4, -90, 0);
        Pen.Line(X + W, Y + H);
        Pen.Close;
        Pen.Turn := NoTurn;
        Fill := ikDeep;
        Ink := ikFoam;
        if FChecked then
        begin
          Fill := ikFoam;
          Ink := ikInk;
        end
        else if FHover then Fill := ikLagoonDeep;
        Pen.Draw(Desk, Fill);
        if FChecked then PrintBlock(Desk, ikCoral, X, Y, W, 4, 0);
        Wide := TextWide(tsTab, Caption);
        PrintLine(Desk, tsTab, Ink, X + (W - Wide) / 2, Y + 7, Caption);
        if Ring then PrintBlock(Desk, Ink, X + (W - Wide) / 2, Y + H - 6, Wide, 2.5, 0);
      end;
    fkPlain, fkQuiet, fkChoice, fkDrop:
      begin
        Fill := ikDeep;
        Edge := ikDeep;
        Style := tsStrong;
        if Kind in [fkPlain, fkQuiet] then
        begin
          if not Enabled then
          begin
            Fill := ikFoam;
            Edge := ikLine;
            Ink := ikSoft;
          end
          else if Kind = fkQuiet then
          begin
            Fill := ikFoam;
            if FDown then Fill := ikSun else if FHover then Fill := ikSunLight;
          end
          else
          begin
            Ink := ikFoam;
            if FDown then Fill := ikInk else if FHover then Fill := ikLagoonDeep;
            Edge := Fill;
          end;
        end
        else
        begin
          Fill := ikSand;
          Style := tsText;
          if FChecked then
          begin
            Fill := ikSun;
            Style := tsStrong;
          end;
          if FHover and Enabled then Fill := ikSunLight;
          if not Enabled then
          begin
            Edge := ikLine;
            if not FChecked then
            begin
              Fill := ikFoam;
              Ink := ikSoft;
            end;
          end;
        end;
        if Ring then
        begin
          Framed(Desk, X, Y, W, H, 4, Fill, ikInk, Thick);
          if Kind = fkPlain then Framed(Desk, X + 4, Y + 4, W - 8, H - 8, 2, Fill, ikSun, Thick);
        end
        else Framed(Desk, X, Y, W, H, 4, Fill, Edge, Thin);
        if Kind = fkDrop then
        begin
          PrintLine(Desk, tsText, Ink, X + 12, Middle - 11, Caption, W - 46, True);
          if Enabled then
          begin
            Pen.Clear;
            Pen.Stroke(Zoom * (X + W - 24), Zoom * (Middle - 2.5), Zoom * (X + W - 18.5), Zoom * (Middle + 3), Zoom * 2.4);
            Pen.Stroke(Zoom * (X + W - 18.5), Zoom * (Middle + 3), Zoom * (X + W - 13), Zoom * (Middle - 2.5), Zoom * 2.4);
            Pen.Draw(Desk, ikInk);
          end;
        end
        else
        begin
          Wide := TextWide(Style, Caption);
          if Wide > W - 12 then Wide := W - 12;
          PrintLine(Desk, Style, Ink, X + (W - Wide) / 2, Middle - 11, Caption, W - 10);
        end;
      end;
    fkCheck:
      begin
        Fill := ikSand;
        if FChecked then Fill := ikSun;
        if FHover and Enabled then Fill := ikSunLight;
        if not Enabled then Ink := ikSoft;
        if Ring then Framed(Desk, X, Middle - 11, 22, 22, 4, Fill, ikInk, Thick)
        else Framed(Desk, X + 1, Middle - 10, 20, 20, 4, Fill, ikDeep, Thin);
        if FChecked then Tick(X + 6, Middle + 0.5);
        PrintLine(Desk, tsText, Ink, X + 32, Middle - 11, Caption, W - 32);
      end;
    fkPick:
      begin
        Fill := ikFoam;
        if FChecked then Fill := ikSand;
        if FHover and Enabled then Fill := ikSunLight;
        if Ring then Framed(Desk, X, Y, W, H, 4, Fill, ikInk, Thick)
        else if FChecked then Framed(Desk, X, Y, W, H, 4, Fill, ikDeep, Thin)
        else Framed(Desk, X, Y, W, H, 4, Fill, ikLine, Thin);
        Pen.Clear;
        Pen.Circle(Zoom * (X + 24), Zoom * Middle, Zoom * 10);
        Pen.Draw(Desk, ikDeep);
        Pen.Clear;
        Pen.Circle(Zoom * (X + 24), Zoom * Middle, Zoom * 10 - Thin);
        Pen.Draw(Desk, ikFoam);
        if FChecked then
        begin
          Pen.Clear;
          Pen.Circle(Zoom * (X + 24), Zoom * Middle, Zoom * 5.5);
          Pen.Draw(Desk, ikCoral);
        end;
        PrintLine(Desk, tsStrong, ikInk, X + 46, Middle - 20, Caption, W - 56);
        PrintLine(Desk, tsSmall, ikSoft, X + 46, Middle + 2, FDetail, W - 56, True);
      end;
  end;
end;

constructor TRoll.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csDoubleClicks] + [csOpaque];
  TabStop := True;
  FItems := TStringList.Create;
  FLines := TStringList.Create;
  FSelected := -1;
  Checked := -1;
  RowHigh := 34;
end;

destructor TRoll.Destroy;
begin
  FItems.Free;
  FLines.Free;
  inherited Destroy;
end;

const
  Rim = 4; { inside a list's frame }
  BarRoom = 14; { for the scroll bar }

procedure TRoll.Place(AX, AY, AW, AH: Double);
var
  I: Integer;
  Changed: Boolean;
begin
  Changed := W <> AW;
  X := AX;
  Y := AY;
  W := AW;
  H := AH;
  SetBounds(Px(X), Px(Y), Px(X + W) - Px(X), Px(Y + H) - Px(Y));
  if (Kind = rkTalk) and Changed then
  begin
    FLines.Clear;
    for I := 0 to FItems.Count - 1 do Wrap(FItems[I]);
  end;
  Change(FTop, FSelected);
end;

function TRoll.Count: Integer;
begin
  if Kind = rkTalk then Result := FLines.Count else Result := FItems.Count;
end;

function TRoll.Rows: Integer;
begin
  Result := Trunc((H - 2 * Rim + 0.01) / RowHigh);
  if Result < 1 then Result := 1;
end;

procedure TRoll.Wrap(const Text: string);
var
  Rest: string;
begin
  Rest := Text;
  repeat FLines.Add(CutLine(tsText, Rest, W - 2 * Rim - 12 - BarRoom)) until Rest = '';
end;

procedure TRoll.Change(Top, Selected: Integer);
begin
  if Selected >= Count then Selected := Count - 1;
  if Top > Count - Rows then Top := Count - Rows;
  if Top < 0 then Top := 0;
  if (Top <> FTop) or (Selected <> FSelected) then
  begin
    FTop := Top;
    FSelected := Selected;
    Invalidate;
  end;
end;

procedure TRoll.SetItems(List: TStrings);
var
  Former: string;
begin
  if List.Text = FItems.Text then Exit;
  Former := '';
  if (FSelected >= 0) and (FSelected < FItems.Count) then Former := FItems[FSelected];
  FItems.Assign(List);
  Change(FTop, FItems.IndexOf(Former));
  Invalidate;
end;

procedure TRoll.Add(const Text: string);
const
  MaxLines = 500;
begin
  FItems.Add(Text);
  Wrap(Text);
  if FItems.Count > MaxLines then FItems.Delete(0);
  while FLines.Count > MaxLines do FLines.Delete(0);
  Change(FLines.Count, FSelected);
  Invalidate;
end;

procedure TRoll.Clear;
begin
  FItems.Clear;
  FLines.Clear;
  Change(0, -1);
  Invalidate;
end;

function TRoll.RowAt(X, Y: Integer): Integer;
begin
  Result := -1;
  if (X < 0) or (Y < Rim * Zoom) or (X >= Width) or (Y >= Height - Rim * Zoom) then Exit;
  Result := FTop + Trunc((Y / Zoom - Rim) / RowHigh);
  if (Result >= Count) or (Result >= FTop + Rows) then Result := -1;
end;

procedure TRoll.WMGetDlgCode(var Msg: TWMGetDlgCode);
begin
  Msg.Result := DLGC_WANTARROWS;
  if Kind = rkMenu then Msg.Result := Msg.Result or DLGC_WANTALLKEYS or DLGC_WANTTAB;
end;

procedure TRoll.WMEraseBkgnd(var Msg: TMessage);
begin
  Msg.Result := 1;
end;

procedure TRoll.WMSetFocus(var Msg: TWMSetFocus);
begin
  inherited;
  Invalidate;
end;

procedure TRoll.WMKillFocus(var Msg: TWMKillFocus);
begin
  inherited;
  if Kind = rkMenu then
  begin
    Hide;
    Closed := GetTickCount;
  end
  else Invalidate;
end;

procedure TRoll.CMMouseLeave(var Msg: TMessage);
begin
  if Kind = rkRows then Change(FTop, -1);
end;

procedure TRoll.KeyDown(var Key: Word; Shift: TShiftState);
var
  Row: Integer;
begin
  Keyboard := True;
  inherited KeyDown(Key, Shift);
  Row := FSelected;
  case Key of
    VK_UP: Dec(Row);
    VK_DOWN: Inc(Row);
    VK_PRIOR: Dec(Row, Rows);
    VK_NEXT: Inc(Row, Rows);
    VK_HOME: Row := 0;
    VK_END: Row := Count - 1;
    VK_RETURN, VK_SPACE:
      begin
        if (FSelected >= 0) and (Kind <> rkTalk) and Assigned(FOnPick) then FOnPick(Self);
        Exit;
      end;
    VK_ESCAPE, VK_TAB:
      begin
        if Kind = rkMenu then FOnPick(nil);
        Exit;
      end;
  else
    Exit;
  end;
  if Kind = rkTalk then
  begin
    { Nothing to select: the keys scroll. }
    if Key in [VK_HOME, VK_END] then Change(Row, -1) else Change(FTop + Row - FSelected, -1);
    Exit;
  end;
  if Row < 0 then Row := 0;
  Choose(Row);
end;

{ Selects the row and shows it. }
procedure TRoll.Choose(Row: Integer);
begin
  if Row >= Count then Row := Count - 1;
  if Row < FTop then Change(Row, Row)
  else if Row >= FTop + Rows then Change(Row - Rows + 1, Row)
  else Change(FTop, Row);
end;

procedure TRoll.Drag(Y: Integer);
begin
  if Count > Rows then Change(Round((Y / Zoom - Rim) / (H - 2 * Rim) * Count - Rows / 2), FSelected);
end;

procedure TRoll.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CanFocus then SetFocus;
  FDragging := (Count > Rows) and (X > Width - BarRoom * Zoom);
  if FDragging then Drag(Y);
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TRoll.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if FDragging then Drag(Y) else if Kind <> rkTalk then Change(FTop, RowAt(X, Y));
  inherited MouseMove(Shift, X, Y);
end;

procedure TRoll.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if FDragging then FDragging := False
  else if (Button = mbLeft) and (Kind <> rkTalk) and (RowAt(X, Y) >= 0) and Assigned(FOnPick) then
  begin
    Change(FTop, RowAt(X, Y));
    FOnPick(Self);
  end;
end;

function TRoll.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Change(FTop - 3 * WheelDelta div WHEEL_DELTA, FSelected);
  Result := True;
end;

procedure TRoll.Paint;
begin
  Begin_(Self);
  Draw;
  End_(Self, Canvas);
end;

procedure TRoll.Draw;
var
  I, Tab: Integer;
  Top, Room, Second, High_: Double;
  First, Rest: string;
  Soft: TInk;
begin
  if Kind = rkMenu then Framed(Desk, X, Y, W, H, 4, ikFoam, ikInk, Thick)
  else if Focused and Keyboard then Framed(Desk, X, Y, W, H, 4, ikFoam, ikInk, Thick)
  else Framed(Desk, X, Y, W, H, 4, ikSand, ikDeep, Thin);
  if (Count = 0) and (Cue <> '') then PrintBox(Desk, tsText, ikSoft, X + Rim + 10, Y + Rim + 6, W - 2 * Rim - 20, Cue);
  Room := W - 2 * Rim;
  if Count > Rows then Room := Room - BarRoom + Rim;
  for I := FTop to FTop + Rows - 1 do
  begin
    if I >= Count then Break;
    Top := Y + Rim + (I - FTop) * RowHigh;
    if Kind = rkTalk then
    begin
      PrintLine(Desk, tsText, ikInk, X + Rim + 8, Top + (RowHigh - 22) / 2, FLines[I]);
      Continue;
    end;
    Soft := ikSoft;
    if I = FSelected then
    begin
      Soft := ikInk;
      PrintBlock(Desk, ikSun, X + Rim, Top, Room, RowHigh, 2);
    end;
    First := FItems[I];
    Rest := '';
    Tab := Pos(#9, First);
    if Tab > 0 then
    begin
      Rest := Copy(First, Tab + 1, MaxInt);
      SetLength(First, Tab - 1);
    end;
    if Kind = rkMenu then
    begin
      if I = Checked then
      begin
        Pen.Clear;
        Pen.Circle(Zoom * (X + Rim + 12), Zoom * (Top + RowHigh / 2), Zoom * 4);
        Pen.Draw(Desk, ikCoral);
      end;
      Second := 0;
      if Rest <> '' then Second := TextWide(tsSmall, Rest) + 20;
      PrintLine(Desk, tsText, ikInk, X + Rim + 26, Top + RowHigh / 2 - 11, First, Room - 34 - Second, True);
      if Rest <> '' then PrintLine(Desk, tsSmall, Soft, X + Rim + Room - Second + 8, Top + RowHigh / 2 - 9, Rest);
    end
    else
    begin
      { A lobby: its host, the address, and what a click does. }
      PrintLine(Desk, tsStrong, ikInk, X + Rim + 10, Top + RowHigh / 2 - 19, First, Room - 110);
      PrintLine(Desk, tsSmall, Soft, X + Rim + 10, Top + RowHigh / 2 + 2, Rest, Room - 110);
      Second := TextWide(tsStrong, Action);
      PrintLine(Desk, tsStrong, ikInk, X + Rim + Room - Second - 12, Top + RowHigh / 2 - 11, Action);
    end;
  end;
  if Count > Rows then
  begin
    High_ := (H - 2 * Rim) * Rows / Count;
    if High_ < 16 then High_ := 16;
    PrintBlock(Desk, ikDeep, X + W - 10, Y + Rim + (H - 2 * Rim - High_) * FTop / (Count - Rows), 5, High_, 2.5);
  end;
end;

const
  FieldLeft = 11;

procedure TField.Place(AX, AY, AW: Double);
begin
  X := AX;
  Y := AY;
  W := AW;
  Font.Height := -TextHeight(tsText);
  SetBounds(Px(X + FieldLeft), Px(Y + 8), Px(W - 2 * FieldLeft), Px(23));
end;

procedure TField.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  { Else a field that appears leaves an empty box on the page before. }
  if Focused then inherited else Msg.Result := 1;
end;

procedure TField.WMPaint(var Msg: TWMPaint);
var
  Info: TPaintStruct;
  DC: HDC;
begin
  if Focused then
  begin
    inherited;
    Exit;
  end;
  DC := BeginPaint(Handle, Info);
  Begin_(Self);
  Draw;
  Desk.Clip := Rect(0, 0, Desk.Width, Desk.Height);
  BitBlt(DC, 0, 0, Width, Height, Desk.DC, Left, Top, SRCCOPY);
  EndPaint(Handle, Info);
end;

procedure TField.Draw;
begin
  if Text = '' then PrintLine(Desk, tsText, ikSoft, X + FieldLeft, Y + FieldHigh / 2 - 11, Cue)
  else if Enabled then
    PrintLine(Desk, tsText, ikInk, X + FieldLeft, Y + FieldHigh / 2 - 11, Text, W - 2 * FieldLeft, Path)
  else PrintLine(Desk, tsText, ikSoft, X + FieldLeft, Y + FieldHigh / 2 - 11, Text, W - 2 * FieldLeft, Path);
end;

procedure ShowAll(Window: TWinControl);
var
  DC: HDC;
  I: Integer;
  Control: TControl;
begin
  { Without DCX_CLIPCHILDREN the controls are part of the window's picture. }
  DC := GetDCEx(Window.Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);
  Desk.Take(Stage, Rect(0, 0, Stage.Width, Stage.Height));
  for I := 0 to Window.ControlCount - 1 do
  begin
    Control := Window.Controls[I];
    if not Control.Visible then Continue;
    { The one with the focus shows a caret and a selection: it paints itself. }
    if (Control is TField) and TField(Control).Focused then
    begin
      with Control.BoundsRect do ExcludeClipRect(DC, Left, Top, Right, Bottom);
      Continue;
    end;
    Desk.Clip := Control.BoundsRect;
    if Control is TFlat then TFlat(Control).Draw
    else if Control is TRoll then TRoll(Control).Draw
    else if Control is TField then TField(Control).Draw;
    ValidateRect(TWinControl(Control).Handle, nil);
  end;
  Desk.Clip := Rect(0, 0, Desk.Width, Desk.Height);
  BitBlt(DC, 0, 0, Desk.Width, Desk.Height, Desk.DC, 0, 0, SRCCOPY);
  ReleaseDC(Window.Handle, DC);
  ValidateRect(Window.Handle, nil);
end;

procedure TField.WMSetFocus(var Msg: TWMSetFocus);
begin
  inherited;
  Invalidate;
end;

procedure TField.WMKillFocus(var Msg: TWMKillFocus);
begin
  inherited;
  Invalidate;
end;

procedure TField.CMEnabled(var Msg: TMessage);
begin
  inherited;
  Invalidate;
end;

initialization

finalization
  Pen.Free;
  Faces[fcPoster].Free;
  Faces[fcLabel].Free;
  Faces[fcText].Free;
  Faces[fcStrong].Free;

end.
