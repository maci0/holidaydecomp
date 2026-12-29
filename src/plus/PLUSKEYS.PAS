unit PLUSKEYS;
{ The keys that Holiday Island Plus adds to those of the original. }
interface
uses Classes;

{ False if the key is none of them. The caller scrolls the map by DeltaX and DeltaY. }
function HandlePlusKey(Key: Word; Shift: TShiftState; var DeltaX, DeltaY: Integer): Boolean;

implementation
uses Windows, Forms, SysUtils, ACHIEVE, DATEN, GFX, PLUSVIEW, LANCHAT, LANCURS, LANGAME;

const
  { DATEN.GameSpeedPeriod at the ends of the slider in the options }
  FastestPeriod = 1;
  SlowestPeriod = 20;
  StatusMessageDurationTicks = 20;
  Plus = 187; { matches UIBASE.VkOemPlus; on every keyboard layout }
  Minus = 189; { matches UIBASE.VkOemMinus }

procedure ChangeSpeed(Faster: Integer);
var
  Speed: string;
begin
  if LanGuest then
  begin
    ShowNotice('Only the host sets the game speed.', 'Nur der Gastgeber stellt das Spieltempo ein.');
    Exit;
  end;
  GameSpeedPeriod := GFX.MaxInt32(FastestPeriod, GFX.MinInt32(SlowestPeriod, GameSpeedPeriod - Faster));
  Speed := Format(' %d / %d', [SlowestPeriod + 1 - GameSpeedPeriod, SlowestPeriod]);
  if LanMatch then
  begin
    LANGAME.TellBothPlayers('Game speed' + Speed, 'Spieltempo' + Speed);
    Exit;
  end;
  GFX.DrawStatusText(PLUSVIEW.LocalText('Game speed' + Speed, 'Spieltempo' + Speed));
  DATEN.StatusMessageTicks := StatusMessageDurationTicks;
end;

procedure ShowKeys;
type
  TRow = record
    English, German: string[63];
  end;
const
  PauseRow = 3; { LAN games have none }
  AchievementsRow = 13;
  SoloRows = 16; { the rest is for LAN games }
  Rows: array[1..19] of TRow = (
    (English: 'F1-F12: terrain, demolish, build'; German: 'F1-F12: Gel'#228'nde, Abriss, Bauen'),
    (English: '1, D: load and save'; German: '1, D: Laden und Speichern'),
    (English: '2, P: pause'; German: '2, P: Pause'),
    (English: '3, O: options'; German: '3, O: Optionen'),
    (English: '4, N: news'; German: '4, N: Nachrichten'),
    (English: '5, G: finances'; German: '5, G: Finanzen'),
    (English: '6, U: island overview'; German: '6, U: '#220'bersicht'),
    (English: 'Arrows: scroll, faster with Ctrl'; German: 'Pfeile: scrollen, schneller mit Strg'),
    (English: 'Wheel: scroll, sideways with Shift'; German: 'Mausrad: scrollen, seitlich mit Umschalt'),
    (English: 'Insert, Delete: turn the map'; German: 'Einfg, Entf: Karte drehen'),
    (English: '+, -: game speed'; German: '+, -: Spieltempo'),
    (English: 'Space: close a window'; German: 'Leertaste: Fenster schlie'#223'en'),
    (English: 'E: achievements'; German: 'E: Erfolge'),
    (English: 'K: this list'; German: 'K: diese Liste'),
    (English: 'Ctrl+F8: frame rate and network'; German: 'Strg+F8: Bildrate und Netzwerk'),
    (English: 'Esc, Q: leave the game'; German: 'Esc, Q: Spiel verlassen'),
    (English: 'Enter, T: write to the other player'; German: 'Eingabe, T: dem anderen Spieler schreiben'),
    (English: 'J: go to where the other player points'; German: 'J: dorthin, wohin der andere Spieler zeigt'),
    (English: 'Ctrl+S: save (host)'; German: 'Strg+S: speichern (Gastgeber)'));
var
  I, Last: Integer;
  Text: AnsiString;
begin
  if LanMatch then Last := High(Rows) else Last := SoloRows;
  Text := '';
  for I := 1 to Last do
    if (not LanMatch or (I <> PauseRow)) and (PLUSVIEW.AchievementsEnabled or (I <> AchievementsRow)) then
      Text := Text + PLUSVIEW.LocalText(Rows[I].English, Rows[I].German) + #13#10;
  Application.MessageBox(PChar(Text), PChar(PLUSVIEW.LocalText('Keys', 'Tasten')), MB_OK);
end;

function HandlePlusKey(Key: Word; Shift: TShiftState; var DeltaX, DeltaY: Integer): Boolean;
begin
  DeltaX := 0;
  DeltaY := 0;
  Result := (Shift = []) or (Shift = [ssShift]);
  if Result then
    case Key of
      VK_ADD, Plus: ChangeSpeed(1);
      VK_SUBTRACT, Minus: ChangeSpeed(-1);
      Ord('E'): if PLUSVIEW.AchievementsEnabled then ACHIEVE.ToggleAchievementWindow else Result := False;
      Ord('K'): ShowKeys;
      VK_RETURN, Ord('T'): if LanMatch then LANCHAT.OpenChat else Result := False;
      Ord('J'):
        if not LanMatch then Result := False
        else if not LANCURS.FindOtherCursor(DeltaX, DeltaY) then
          ShowNotice('The other player does not point at the island.',
            'Der andere Spieler zeigt gerade nicht auf die Insel.');
    else Result := False;
    end;
end;

end.
