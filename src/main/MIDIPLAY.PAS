unit MIDIPLAY;
{ Shared MIDI music playback and playlist controller. }
{$F+}
interface
procedure SetMidiOutputVolume(VolumePercent: LongInt);
procedure UpdateMidiPlayback;
{$IFDEF PLUS}
procedure KeepMusicPlaying;
{$ENDIF}
procedure ResetMidiPlaylist;
procedure CloseMidiPlayer;
procedure StartMusicPlayback;
procedure StopMusicPlayback;
procedure WriteMidiStateHook(var StateFile: file);
procedure ReadMidiStateHook(var StateFile: file);

implementation
uses {$IFDEF PLUS}WINDOWS, {$ENDIF}MMSYSTEM, MPLAYER, DUMMY, BACKGROU, DATEN,
  {$IFDEF EXPANDED}COMMONTX{$ELSE}MAPCURS{$ENDIF}, SCHLUSS, MAP;

const
  InitialSavedMusicPosition = 12345;

var
  BackgroundForm: THintergrund absolute MAP.BackgroundFormPtr;
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;

{ ADDRESS: ENGLISH 0x00023b21 }
{ ADDRESS: ERWEITERT 0x00023b33 }
{ ADDRESS: MAIN 0x000335f0 }
procedure SetMidiOutputVolume(VolumePercent: LongInt);
var
  MidiResultCode: Word;
begin
  MAP.MidiVolumePercent := VolumePercent;
  MAP.ScaledMidiVolume :=
    MAP.MidiVolumePercent * MAP.VolumePercentToWordScale +
    (MAP.MidiVolumePercent * MAP.VolumePercentToWordScale) * MAP.StereoVolumeHighWordScale;
  MidiResultCode := MMSystem.midiOutSetVolume(BackgroundForm.MusikMediaPlayer.DeviceID,
    MAP.ScaledMidiVolume);
  MidiResultCode := MMSystem.midiOutSetVolume(BackgroundForm.MusikMediaPlayer.DeviceID + 1,
    MAP.ScaledMidiVolume);
end;

{$IFDEF PLUS}
const
  MusicCheckInterval = 2000;

var
  MusicChecked: LongInt;
  TracksFailed: Integer;

{ Starts the next track when one has ended, instead of UpdateMidiPlayback. The game calls that one from its calendar,
  which stands still for the guest of a LAN game, and gives up music at the first track that does not open. }
procedure KeepMusicPlaying;
var
  Tries: Integer;
  Player: TMediaPlayer;
begin
  if (DATEN.MusicOptionsView.Enabled = 0) or (LongInt(GetTickCount) - MusicChecked < MusicCheckInterval) then Exit;
  MusicChecked := GetTickCount;
  Player := BackgroundForm.MusikMediaPlayer;
  if IsMidiPlayerOpen and (Player.Position <> MAP.SavedMusicPosition) then
  begin
    MAP.SavedMusicPosition := Player.Position;
    TracksFailed := 0;
    Exit;
  end;
  Tries := 0;
  repeat
    MAP.SelectedMusicTrack := (MAP.SelectedMusicTrack + 1) mod (MAP.LastMidiTrack + 1);
    Inc(Tries);
  until (MAP.MusicTrackEnabledFlags[MAP.SelectedMusicTrack] <> 0) or (Tries > MAP.LastMidiTrack);
  CloseOpenMidiPlayer;
  Player.FileName := MAP.MusicDirectoryView.Directory + Playlist.TrackFileNames[MAP.SelectedMusicTrack];
  if TryOpenMidiPlayer then PlayOpenMidiPlayer;
  if IsMidiPlayerOpen then MAP.SavedMusicPosition := -1
  else
  begin
    { Try another track next time, unless none opens. }
    Inc(TracksFailed);
    DATEN.MusicOptionsView.Enabled := Ord(TracksFailed <= MAP.LastMidiTrack);
  end;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00023baf }
{ ADDRESS: ERWEITERT 0x00023bc1 }
{ ADDRESS: MAIN 0x0003367e }
procedure UpdateMidiPlayback;
var
  PreviousTrackIndex: Integer;
begin
{$IFDEF PLUS}
  Exit;
{$ENDIF}
{$IFDEF WIN32}
  if not IsMidiPlayerOpen then Exit;
{$ENDIF}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    if BackgroundForm.MusikMediaPlayer.Position = MAP.SavedMusicPosition then
    begin
      PreviousTrackIndex := MAP.SelectedMusicTrack;
      Inc(MAP.SelectedMusicTrack);
      if MAP.SelectedMusicTrack > MAP.LastMidiTrack then MAP.SelectedMusicTrack := 0;
      while (MAP.MusicTrackEnabledFlags[MAP.SelectedMusicTrack] = 0) and (PreviousTrackIndex <> MAP.SelectedMusicTrack) do
      begin
        Inc(MAP.SelectedMusicTrack);
        if MAP.SelectedMusicTrack > MAP.LastMidiTrack then MAP.SelectedMusicTrack := 0;
      end;
{$IFDEF WIN32}
      CloseOpenMidiPlayer;
      BackgroundForm.MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
        Playlist.TrackFileNames[MAP.SelectedMusicTrack];
      if not TryOpenMidiPlayer then Exit;
      PlayOpenMidiPlayer;
      if not IsMidiPlayerOpen then Exit;
{$ELSE}
      if BackgroundForm.MusikMediaPlayer.Error = 0 then
        BackgroundForm.MusikMediaPlayer.Stop;
      if BackgroundForm.MusikMediaPlayer.Error = 0 then
        BackgroundForm.MusikMediaPlayer.Eject;
      BackgroundForm.MusikMediaPlayer.Close;
      BackgroundForm.MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
        Playlist.TrackFileNames[MAP.SelectedMusicTrack];
      if BackgroundForm.MusikMediaPlayer.Error = 0 then
        BackgroundForm.MusikMediaPlayer.Open;
      if BackgroundForm.MusikMediaPlayer.Error = 0 then
        BackgroundForm.MusikMediaPlayer.Play;
{$ENDIF}
    end;
    MAP.SavedMusicPosition := BackgroundForm.MusikMediaPlayer.Position;
  end;
end;

{ ADDRESS: ENGLISH 0x00023d0f }
{ ADDRESS: ERWEITERT 0x00023d21 }
{ ADDRESS: MAIN 0x000337de }
procedure ResetMidiPlaylist;
var
  TrackIndex: Integer;
begin
  for TrackIndex := 0 to MAP.LastMidiTrack do MAP.MusicTrackEnabledFlags[TrackIndex] := 1;
  MAP.SelectedMusicTrack := 0;
  MAP.SavedMusicPosition := InitialSavedMusicPosition;
  { The empty test is kept: dropping it changes the generated code. }
  if DATEN.MusicOptionsView.Enabled <> 0 then;
end;

{ ADDRESS: ENGLISH 0x00023d45 }
{ ADDRESS: ERWEITERT 0x00023d57 }
{ ADDRESS: MAIN 0x00033814 }
procedure CloseMidiPlayer;
begin
{$IFDEF WIN32}
  CloseOpenMidiPlayer;
{$ELSE}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    BackgroundForm.MusikMediaPlayer.Stop;
    BackgroundForm.MusikMediaPlayer.Eject;
    BackgroundForm.MusikMediaPlayer.Close;
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00023d81 }
{ ADDRESS: ERWEITERT 0x00023d93 }
{ ADDRESS: MAIN 0x00033850 }
procedure StartMusicPlayback;
begin
  if DATEN.MusicOptionsView.Enabled = 0 then
  begin
    MAP.SavedMusicPosition := InitialSavedMusicPosition;
    BackgroundForm.MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
      Playlist.TrackFileNames[MAP.SelectedMusicTrack];
{$IFDEF WIN32}
    if not TryOpenMidiPlayer then Exit;
    PlayOpenMidiPlayer;
    DATEN.MusicOptionsView.Enabled := Ord(IsMidiPlayerOpen);
{$ELSE}
    BackgroundForm.MusikMediaPlayer.Open;
    BackgroundForm.MusikMediaPlayer.Play;
    DATEN.MusicOptionsView.Enabled := 1;
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x00023df6 }
{ ADDRESS: ERWEITERT 0x00023e08 }
{ ADDRESS: MAIN 0x000338c5 }
procedure StopMusicPlayback;
begin
{$IFDEF WIN32}
  CloseOpenMidiPlayer;
  DATEN.MusicOptionsView.Enabled := 0;
{$ELSE}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    BackgroundForm.MusikMediaPlayer.Stop;
    BackgroundForm.MusikMediaPlayer.Close;
    DATEN.MusicOptionsView.Enabled := 0;
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00023e27 }
{ ADDRESS: ERWEITERT 0x00023e39 }
{ ADDRESS: MAIN 0x000338f6 }
procedure WriteMidiStateHook(var StateFile: file);
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;

{ ADDRESS: ENGLISH 0x00023e2e }
{ ADDRESS: ERWEITERT 0x00023e40 }
{ ADDRESS: MAIN 0x000338fd }
procedure ReadMidiStateHook(var StateFile: file);
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;
end.
