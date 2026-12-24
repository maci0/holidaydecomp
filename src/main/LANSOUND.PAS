unit LANSOUND;
{ The sounds of a LAN game. Only the host's game knows when something on the island makes a sound, and it plays what its
  own player sees. The guest gets every such sound with its place and does the same. }
interface
uses LANPLAY;

{ Asked before a sound at that tile: true if a player may hear it. PlaysHere then decides who does. }
function HeardAt(X, Y: Integer): Boolean;
{ Whether the player at this computer sees the tile HeardAt was asked about last. }
function HeardHere: Boolean;
{ Passes a sound on to the guest. False if this computer stays silent. }
function PlaysHere(Effect: Word): Boolean;
function PlayFromHost(const Sound: TLanSound): Boolean;
procedure EndHostTick;
procedure PlayGuestTick;

implementation
uses Windows, DARSTELL, DATEN, GFX, MAP, SOUND, WAVEFX;

const
  Everywhere = 255;
  RepeatTime = 300; { milliseconds before a sound of the island is sent again }

var
  Place: TLanSound;
  Placed, PlaceVisible: Boolean;
  SentAt: array[1..SoundEffectCount] of DWORD;

function HeardAt(X, Y: Integer): Boolean;
begin
  PlaceVisible := DARSTELL.IsMapTileVisible(X, Y);
  Placed := LanMatch and not LanGuest and LANPLAY.Connected and (X >= 0) and (Y >= 0) and (X < Everywhere) and (Y < Everywhere);
  if Placed then
  begin
    Place.TileX := X;
    Place.TileY := Y;
  end;
  Result := Placed or PlaceVisible;
end;

function HeardHere: Boolean;
begin
  Result := PlaceVisible;
end;

function PlaysHere(Effect: Word): Boolean;
var
  Now: DWORD;
begin
  Result := True;
  if not Placed and not ActsForGuest then Exit;
  Result := Placed and PlaceVisible;
  if Effect = SoundEffect3Alias then Effect := 3;
  if Effect = SoundEffect2Alias then Effect := 2;
  if not Placed then
  begin
    Place.TileX := Everywhere;
    Place.TileY := Everywhere;
  end;
  Now := GetTickCount;
  if (Effect >= Low(SentAt)) and (Effect <= High(SentAt)) and (not Placed or (Now - SentAt[Effect] >= RepeatTime)) then
  begin
    SentAt[Effect] := Now;
    Place.Effect := Effect;
    LANPLAY.SendSound(Place);
  end;
  Placed := False;
end;

function PlayFromHost(const Sound: TLanSound): Boolean;
begin
  Result := (Sound.Effect >= 1) and (Sound.Effect <= SoundEffectCount);
  if not Result then Exit;
  if (Sound.TileX = Everywhere) or DARSTELL.IsMapTileVisible(Sound.TileX, Sound.TileY) then
    WAVEFX.PlaySoundEffect(Sound.Effect);
end;

procedure EndHostTick;
begin
  Placed := False;
  LANPLAY.EndHostTick;
end;

{ The host's game counts the time before a sound may play again as it moves the figures. }
procedure PlayGuestTick;
var
  Effect: Integer;
begin
  for Effect := 1 to SoundEffectCount do
    if PSoundReplayCountdownTable(@SoundReplayCountdownAnchor)^[Effect] > 0 then
      Dec(PSoundReplayCountdownTable(@SoundReplayCountdownAnchor)^[Effect]);
  LANPLAY.PlayGuestTick;
end;

end.
