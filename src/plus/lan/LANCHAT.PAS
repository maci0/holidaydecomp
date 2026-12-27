unit LANCHAT;
{ Chat and notices of a LAN game, at the bottom left of the map. Enter opens the line to type in. }
interface
uses Windows, Classes;

procedure CreateChat(Owner: TComponent);
procedure OpenChat;
procedure CloseChat;
{ From the other player. }
procedure ShowChatText(const Text: AnsiString);
procedure ShowNotice(const English, German: AnsiString);
{ Chat goes on after the end of the match. }
function IsChatInput(const Msg: TMsg): Boolean;

implementation
uses Controls, ExtCtrls, Forms, Graphics, Messages, StdCtrls, SysUtils, DATEN, GFX, PLUSVIEW, LANCURS, LANPLAY, MAP, SCHIRM;

const
  MaxLines = 6;
  ShowTime = 15000; { milliseconds }
  KeyDeleteChar = #127;
  KeyReturnChar = #13;
  KeyEscapeChar = #27;
  CheckInterval = 500;
  BoxWidth = 400;
  LineGap = 3;
  Margin = 4;
  MarkSize = 7;
  TextLeft = Margin + MarkSize + 5;
  InputHeight = 18;
  Background = TColor($00302820);
  NoticeColor = TColor($00A0D8E8);

type
  TLine = record
    Text: AnsiString;
    Mark: TColor; { the player's; clNone for a notice }
    ShownAt: DWORD;
  end;
  TChatBox = class(TCustomControl)
  private
    FInput: TEdit;
    FTimer: TTimer;
    FLines: array of TLine;
    procedure Add(const Text: AnsiString; Mark: TColor);
    procedure Arrange;
    procedure InputKeyPress(Sender: TObject; var Key: Char);
    procedure InputExit(Sender: TObject);
    procedure DropOldLines(Sender: TObject);
    procedure Send;
    procedure WMNCHitTest(var Message: TWMNCHitTest); message WM_NCHITTEST;
  protected
    procedure Paint; override;
  public
    destructor Destroy; override;
  end;

var
  Box: TChatBox;

function Clean(const Text: AnsiString): AnsiString;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(Text) do
    if (Text[I] >= ' ') and (Text[I] <> KeyDeleteChar) and (Length(Result) < LanMaxTextLength) then Result := Result + Text[I];
  Result := Trim(Result);
end;

destructor TChatBox.Destroy;
begin
  Box := nil;
  inherited Destroy;
end;

{ Clicks go to the map below. }
procedure TChatBox.WMNCHitTest(var Message: TWMNCHitTest);
begin
  Message.Result := HTTRANSPARENT;
end;

function TextHeight(Canvas: TCanvas; const Text: AnsiString; Width: Integer): Integer;
var
  Area: TRect;
begin
  Area := Rect(0, 0, Width, 0);
  DrawText(Canvas.Handle, PChar(Text), Length(Text), Area, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
  Result := Area.Bottom;
end;

procedure TChatBox.Arrange;
var
  I, Total: Integer;
  Map: TControl;
begin
  Map := THauptschirm(MainScreenFormPtr).Hauptbild;
  Visible := (Length(FLines) > 0) or FInput.Visible;
  if not Visible then Exit;
  Canvas.Font := Font;
  Total := Margin * UIScale;
  for I := 0 to High(FLines) do
    Inc(Total, TextHeight(Canvas, FLines[I].Text, ClientWidth - (TextLeft + Margin) * UIScale) + LineGap * UIScale);
  if FInput.Visible then
  begin
    FInput.Top := Total;
    Inc(Total, FInput.Height + Margin * UIScale);
  end;
  SetBounds(Left, Map.Top + Map.Height - Margin * UIScale - Total, Width, Total);
  Invalidate;
end;

procedure TChatBox.Paint;
var
  I, Y, Bottom: Integer;
  Area: TRect;
begin
  Canvas.Brush.Color := Background;
  Canvas.FillRect(ClientRect);
  Canvas.Font := Font;
  Y := Margin * UIScale;
  for I := 0 to High(FLines) do
    with FLines[I] do
    begin
      Bottom := Y + TextHeight(Canvas, Text, ClientWidth - (TextLeft + Margin) * UIScale);
      Area := Rect(TextLeft * UIScale, Y, ClientWidth - Margin * UIScale, Bottom);
      if Mark = clNone then Canvas.Font.Color := NoticeColor else Canvas.Font.Color := clWhite;
      Canvas.Brush.Style := bsClear;
      DrawText(Canvas.Handle, PChar(Text), Length(Text), Area, DT_WORDBREAK or DT_NOPREFIX);
      Canvas.Brush.Style := bsSolid;
      if Mark <> clNone then
      begin
        Canvas.Brush.Color := Mark;
        Canvas.FillRect(Bounds(Margin * UIScale, Y + 4 * UIScale, MarkSize * UIScale, MarkSize * UIScale));
      end;
      Y := Bottom + LineGap * UIScale;
    end;
end;

procedure TChatBox.Add(const Text: AnsiString; Mark: TColor);
var
  I: Integer;
begin
  if Length(FLines) = MaxLines then
    for I := 1 to High(FLines) do FLines[I - 1] := FLines[I]
  else SetLength(FLines, Length(FLines) + 1);
  FLines[High(FLines)].Text := Text;
  FLines[High(FLines)].Mark := Mark;
  FLines[High(FLines)].ShownAt := GetTickCount;
  Arrange;
end;

{ While somebody types, all of them stay. }
procedure TChatBox.DropOldLines(Sender: TObject);
var
  I, Old: Integer;
begin
  if FInput.Visible then Exit;
  Old := 0;
  while (Old < Length(FLines)) and (GetTickCount - FLines[Old].ShownAt >= ShowTime) do Inc(Old);
  if Old = 0 then Exit;
  for I := Old to High(FLines) do FLines[I - Old] := FLines[I];
  SetLength(FLines, Length(FLines) - Old);
  Arrange;
end;

procedure TChatBox.Send;
var
  Text: AnsiString;
  Name: string;
  Mark: TColor;
begin
  Text := Clean(FInput.Text);
  if Text = '' then Exit;
  DescribePlayer(1 + Ord(LanGuest), Name, Mark);
  if LANPLAY.SendText(Text) then Add(Name + ': ' + Text, Mark)
  else ShowNotice('Not sent: the other player is not connected.', 'Nicht gesendet: Der andere Spieler ist nicht verbunden.');
end;

{ The character, not the key: the edit would beep at either one. }
procedure TChatBox.InputKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key <> KeyReturnChar) and (Key <> KeyEscapeChar) then Exit;
  if Key = KeyReturnChar then Send;
  Key := #0;
  CloseChat;
end;

procedure TChatBox.InputExit(Sender: TObject);
begin
  CloseChat;
end;

procedure CreateChat(Owner: TComponent);
var
  Map: TControl;
begin
  Map := THauptschirm(MainScreenFormPtr).Hauptbild;
  Box := TChatBox.Create(Owner);
  Box.Visible := False;
  Box.ControlStyle := Box.ControlStyle + [csOpaque];
  Box.SetBounds(Map.Left + Margin * UIScale, Map.Top, GFX.MinInt32(BoxWidth * UIScale, Map.Width - 2 * Margin * UIScale), 1);
  Box.Font.Name := 'Arial';
  Box.Font.Height := -12 * UIScale;
  Box.Parent := THauptschirm(MainScreenFormPtr);
  Box.FInput := TEdit.Create(Box);
  Box.FInput.Visible := False;
  Box.FInput.Parent := Box;
  Box.FInput.BorderStyle := bsNone;
  Box.FInput.AutoSize := False;
  Box.FInput.MaxLength := LanMaxTextLength;
  Box.FInput.SetBounds(Margin * UIScale, 0, Box.ClientWidth - 2 * Margin * UIScale, InputHeight * UIScale);
  Box.FInput.OnKeyPress := Box.InputKeyPress;
  Box.FInput.OnExit := Box.InputExit;
  Box.FTimer := TTimer.Create(Box);
  Box.FTimer.Interval := CheckInterval;
  Box.FTimer.OnTimer := Box.DropOldLines;
end;

procedure OpenChat;
begin
  if (Box = nil) or Box.FInput.Visible then Exit;
  Box.FInput.Text := '';
  Box.FInput.Visible := True;
  Box.Arrange;
  Box.BringToFront;
  Box.FInput.SetFocus;
end;

procedure CloseChat;
begin
  if (Box = nil) or not Box.FInput.Visible then Exit;
  Box.FInput.Visible := False; { calls InputExit, which finds nothing left to do }
  TForm(MainScreenFormPtr).ActiveControl := nil; { otherwise the game's keys would go nowhere }
  Box.Arrange;
end;

{ Flashes the game in the taskbar if the player is elsewhere. }
procedure CallPlayer;
var
  Main: HWND;
begin
  Main := TForm(MainScreenFormPtr).Handle;
  if GetWindowThreadProcessId(GetForegroundWindow, nil) <> GetCurrentThreadId then FlashWindow(Main, True);
end;

procedure ShowChatText(const Text: AnsiString);
var
  Line: AnsiString;
  Name: string;
  Mark: TColor;
begin
  Line := Clean(Text);
  if (Box = nil) or (Line = '') then Exit;
  DescribePlayer(2 - Ord(LanGuest), Name, Mark);
  Box.Add(Name + ': ' + Line, Mark);
  CallPlayer;
end;

procedure ShowNotice(const English, German: AnsiString);
begin
  if Box = nil then Exit;
  if MAP.LocaleMode = MAP.LocaleGerman then Box.Add(German, clNone) else Box.Add(English, clNone);
  CallPlayer;
end;

function IsChatInput(const Msg: TMsg): Boolean;
begin
  Result := (Box <> nil) and ((Box.FInput.Visible and (Msg.hwnd = Box.FInput.Handle)) or
    ((Msg.message = WM_KEYDOWN) and (Msg.wParam = VK_RETURN)));
end;

end.
