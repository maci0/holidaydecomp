unit MIDIPLAY;
{ Reconstruction unit for the English MIDI playback family. }
{$F+}
interface
{$IFDEF ENGLISH}
procedure SetMidiOutputVolume(VolumePercent: LongInt);
procedure UpdateMidiPlayback;
{$IFDEF HD}{$IFDEF HD_WIN32}
procedure KeepMusicPlaying;
{$ENDIF}{$ENDIF}
procedure ResetMidiPlaylist;
procedure CloseMidiPlayer;
procedure StartMusicPlayback;
procedure StopMusicPlayback;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}
implementation
{$IFDEF ENGLISH}
uses {$IFDEF HD}{$IFDEF HD_WIN32}WINDOWS, {$ENDIF}{$ENDIF}MMSYSTEM, MPLAYER, DUMMY, BACKGROU, DATEN, COMMONTX, SCHLUSS, MAP;
{$ELSE}
uses MMSystem, MPlayer, BACKGROU, MAP, DATEN, SCHLUSS;
{$ENDIF}

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00023b21 }
procedure SetMidiOutputVolume(VolumePercent: LongInt);
const
  StereoVolumeHighWordScale = $10000;
var
  MidiResultCode: Word;
begin
  MAP.MidiVolumePercent := VolumePercent;
  MAP.ScaledMidiVolume := MAP.MidiVolumePercent * 655 + (MAP.MidiVolumePercent * 655) * StereoVolumeHighWordScale;
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID,
    MAP.ScaledMidiVolume);
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID + 1,
    MAP.ScaledMidiVolume);
end;

{$IFDEF HD}{$IFDEF HD_WIN32}
const
  MusicCheckInterval = 2000;
  LastTrack = 6;

var
  MusicChecked: LongInt;
  TracksFailed: Integer;

{ Starts the next track when one has ended, instead of UpdateMidiPlayback. The game calls that one from its calendar,
  which stands still for the guest of a LAN game, and gives up music at the first track that does not open. }
procedure KeepMusicPlaying;
var
  Tries: Integer;
  Player: TMediaPlayer;
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
  if (DATEN.MusicOptionsView.Enabled = 0) or (LongInt(GetTickCount) - MusicChecked < MusicCheckInterval) then Exit;
  MusicChecked := GetTickCount;
  Player := THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer;
  if IsMidiPlayerOpen and (Player.Position <> MAP.SavedMusicPosition) then
  begin
    MAP.SavedMusicPosition := Player.Position;
    TracksFailed := 0;
    Exit;
  end;
  Tries := 0;
  repeat
    MAP.SelectedMusicTrack := (MAP.SelectedMusicTrack + 1) mod (LastTrack + 1);
    Inc(Tries);
  until (MAP.MusicTrackEnabledFlags[MAP.SelectedMusicTrack] <> 0) or (Tries > LastTrack);
  CloseOpenMidiPlayer;
  Player.FileName := MAP.MusicDirectoryView.Directory + Playlist.TrackFileNames[MAP.SelectedMusicTrack];
  if TryOpenMidiPlayer then PlayOpenMidiPlayer;
  if IsMidiPlayerOpen then MAP.SavedMusicPosition := -1
  else
  begin
    { Try another track next time, unless none opens. }
    Inc(TracksFailed);
    DATEN.MusicOptionsView.Enabled := Ord(TracksFailed <= LastTrack);
  end;
end;
{$ENDIF}{$ENDIF}

{ ADDRESS: ENGLISH 0x00023baf }
procedure UpdateMidiPlayback;
var
  PreviousTrackIndex: Integer;
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
{$IFDEF HD_WIN32}
{$IFDEF HD}
  Exit;
{$ENDIF}
  if not IsMidiPlayerOpen then Exit;
{$ENDIF}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position = MAP.SavedMusicPosition then
    begin
      PreviousTrackIndex := MAP.SelectedMusicTrack;
      Inc(MAP.SelectedMusicTrack);
      if MAP.SelectedMusicTrack > 6 then MAP.SelectedMusicTrack := 0;
      while (MAP.MusicTrackEnabledFlags[MAP.SelectedMusicTrack] = 0) and (PreviousTrackIndex <> MAP.SelectedMusicTrack) do
      begin
        Inc(MAP.SelectedMusicTrack);
        if MAP.SelectedMusicTrack > 6 then MAP.SelectedMusicTrack := 0;
      end;
{$IFDEF HD_WIN32}
      CloseOpenMidiPlayer;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
        Playlist.TrackFileNames[MAP.SelectedMusicTrack];
      if not TryOpenMidiPlayer then Exit;
      PlayOpenMidiPlayer;
      if not IsMidiPlayerOpen then Exit;
{$ELSE}
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
        Playlist.TrackFileNames[MAP.SelectedMusicTrack];
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
{$ENDIF}
    end;
    MAP.SavedMusicPosition := THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position;
  end;
end;

{ ADDRESS: ENGLISH 0x00023d0f }
procedure ResetMidiPlaylist;
var
  TrackIndex: Integer;
begin
  for TrackIndex := 0 to 6 do MAP.MusicTrackEnabledFlags[TrackIndex] := 1;
  MAP.SelectedMusicTrack := 0;
  MAP.SavedMusicPosition := 12345;
  { The empty test is kept: dropping it changes the generated code. }
  if DATEN.MusicOptionsView.Enabled <> 0 then;
end;

{ ADDRESS: ENGLISH 0x00023d45 }
procedure CloseMidiPlayer;
begin
{$IFDEF HD_WIN32}
  CloseOpenMidiPlayer;
{$ELSE}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x00023d81 }
procedure StartMusicPlayback;
var
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
  if DATEN.MusicOptionsView.Enabled = 0 then
  begin
    MAP.SavedMusicPosition := 12345;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
      Playlist.TrackFileNames[MAP.SelectedMusicTrack];
{$IFDEF HD_WIN32}
    if not TryOpenMidiPlayer then Exit;
    PlayOpenMidiPlayer;
    DATEN.MusicOptionsView.Enabled := Ord(IsMidiPlayerOpen);
{$ELSE}
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    DATEN.MusicOptionsView.Enabled := 1;
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x00023df6 }
procedure StopMusicPlayback;
begin
{$IFDEF HD_WIN32}
  CloseOpenMidiPlayer;
  DATEN.MusicOptionsView.Enabled := 0;
{$ELSE}
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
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
