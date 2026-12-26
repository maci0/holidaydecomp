unit MIDIPLAY;
{ Reconstruction unit for the English MIDI playback family. }
{$F+}
interface
{$IFDEF ENGLISH}
procedure SetMidiOutputVolume(VolumePercent: LongInt);
procedure UpdateMidiPlayback;
{$IFDEF PLUS}
procedure KeepMusicPlaying;
{$ENDIF}
procedure ResetMidiPlaylist;
procedure CloseMidiPlayer;
procedure StartMusicPlayback;
procedure StopMusicPlayback;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}
implementation
{$IFDEF ENGLISH}
uses {$IFDEF PLUS}WINDOWS, {$ENDIF}MMSYSTEM, MPLAYER, DUMMY, BACKGROU, DATEN, COMMONTX, SCHLUSS, MAP;

{$IFDEF PLUS}
const
  MusicCheckInterval = 2000;
{$ENDIF}

var
  BackgroundForm: THintergrund absolute MAP.BackgroundFormPtr;
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
{$IFDEF PLUS}
  MusicChecked: LongInt;
  TracksFailed: Integer;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00023b21 }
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
procedure UpdateMidiPlayback;
var
  PreviousTrackIndex: Integer;
begin
{$IFDEF WIN32}
{$IFDEF PLUS}
  Exit;
{$ENDIF}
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
procedure ResetMidiPlaylist;
var
  TrackIndex: Integer;
begin
  for TrackIndex := 0 to MAP.LastMidiTrack do MAP.MusicTrackEnabledFlags[TrackIndex] := 1;
  MAP.SelectedMusicTrack := 0;
  MAP.SavedMusicPosition := 12345;
  { The empty test is kept: dropping it changes the generated code. }
  if DATEN.MusicOptionsView.Enabled <> 0 then;
end;

{ ADDRESS: ENGLISH 0x00023d45 }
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
procedure StartMusicPlayback;
begin
  if DATEN.MusicOptionsView.Enabled = 0 then
  begin
    MAP.SavedMusicPosition := 12345;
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
procedure WriteStateHook(var StateFile: file);
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;

{ ADDRESS: ENGLISH 0x00023e2e }
procedure ReadStateHook(var StateFile: file);
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;
{$ENDIF}
end.
