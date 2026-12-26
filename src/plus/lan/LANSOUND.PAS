unit LANSOUND;
{ The sounds of a LAN game. Only the host's game knows when something on the island makes a sound, and it plays what its
  own player sees. The guest gets every such sound with its place and does the same. }
interface
uses LANCODE;

{ Asked before a sound at that tile: true if a player may hear it. PlaysHere then decides who does. }
function HeardAt(X, Y: Integer): Boolean;
{ Whether the player at this computer sees the tile HeardAt was asked about last. }
function HeardHere: Boolean;
{ Passes a sound on to the guest. False if this computer stays silent. }
function PlaysHere(Effect: Word): Boolean;
function PlayFromHost(const Sound: TLanSound): Boolean;
{ This computer's sounds wait until PlayHeldSounds. }
procedure HoldSounds;
procedure PlayHeldSounds;
procedure EndHostTick(NewDay: Boolean; Pace: Integer);
{ The host's game counts the time before a sound may play again as it moves the figures. The guest's does it here. }
procedure CountReplayDelays;

var
  GuestHeardIt: Boolean; { the host does what the guest's game has done already, with its sounds }

implementation
uses Windows, DARSTELL, DATEN, GFX, LANPLAY, MAP, SOUND, WAVEFX;

const
  Everywhere = 255;
  RepeatTime = 300; { milliseconds before a sound of the island is sent again }

var
  Place: TLanSound;
  Placed, PlaceVisible: Boolean;
  SentAt: array[1..SoundEffectCount] of DWORD;
  Holding: Boolean;
  Held: array[0..7] of Word;
  HeldCount: Integer;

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

procedure PassOn(Effect: Word);
var
  Now: DWORD;
begin
  if Effect = SoundEffect3Alias then Effect := SoundHorn;
  if Effect = SoundEffect2Alias then Effect := SoundChikli;
  if not Placed then
  begin
    Place.TileX := Everywhere;
    Place.TileY := Everywhere;
  end;
  Now := GetTickCount;
  if not (ActsForGuest and GuestHeardIt) and (Effect >= Low(SentAt)) and (Effect <= High(SentAt)) and
    (not Placed or (Now - SentAt[Effect] >= RepeatTime)) then
  begin
    SentAt[Effect] := Now;
    Place.Effect := Effect;
    LANPLAY.SendSound(Place, Placed);
  end;
  Placed := False;
end;

function PlaysHere(Effect: Word): Boolean;
begin
  if Placed then Result := PlaceVisible else Result := not ActsForGuest;
  if Placed or ActsForGuest then PassOn(Effect);
  if not Result or not Holding then Exit;
  Result := False;
  if HeldCount > High(Held) then Exit;
  Held[HeldCount] := Effect;
  Inc(HeldCount);
end;

procedure HoldSounds;
begin
  Holding := True;
end;

procedure PlayHeldSounds;
var
  I: Integer;
begin
  Holding := False;
  for I := 0 to HeldCount - 1 do WAVEFX.PlaySoundEffect(Held[I]);
  HeldCount := 0;
end;

function PlayFromHost(const Sound: TLanSound): Boolean;
begin
  Result := (Sound.Effect >= 1) and (Sound.Effect <= SoundEffectCount);
  if not Result then Exit;
  if (Sound.TileX = Everywhere) or DARSTELL.IsMapTileVisible(Sound.TileX, Sound.TileY) then
    WAVEFX.PlaySoundEffect(Sound.Effect);
end;

procedure EndHostTick(NewDay: Boolean; Pace: Integer);
begin
  Placed := False;
  LANPLAY.EndHostTick(NewDay, Pace);
end;

procedure CountReplayDelays;
var
  Effect: Integer;
begin
  for Effect := 1 to SoundEffectCount do
    if PSoundReplayCountdownTable(@SoundReplayCountdownAnchor)^[Effect] > 0 then
      Dec(PSoundReplayCountdownTable(@SoundReplayCountdownAnchor)^[Effect]);
end;

end.
