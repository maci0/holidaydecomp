unit MIDIPLAY;
{ Reconstruction unit for the English MIDI playback family. }
{$F+}
interface
{$IFDEF ENGLISH}
procedure SetMidiOutputVolume(VolumePercent: LongInt);
procedure UpdateMidiPlayback;
procedure ResetMidiPlaylist;
procedure CloseMidiPlayer;
procedure StartMusicPlayback;
procedure StopMusicPlayback;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}
implementation
{$IFDEF ENGLISH}
uses MMSYSTEM, MPLAYER, DUMMY, BACKGROU, DATEN, COMMONTX, SCHLUSS, MAP;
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
  MidiVolumePercent: LongInt absolute MAP.MidiVolumeBits;
begin
  MidiVolumePercent := VolumePercent;
  MAP.ScaledMidiVolume := MidiVolumePercent * 655 + (MidiVolumePercent * 655) *
    StereoVolumeHighWordScale;
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID,
    MAP.ScaledMidiVolume);
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID + 1,
    MAP.ScaledMidiVolume);
end;

{ ADDRESS: ENGLISH 0x00023baf }
procedure UpdateMidiPlayback;
type
  TMidiPlaylistNamesView = packed record
    Prefix: array[0..469] of Byte;
    TrackFileNames: array[0..6] of string[12];
  end;
var
  PreviousTrackIndex: Integer;
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
  if DATEN.MusicOptionsView.Enabled <> 0 then
  begin
    if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position = MAP.SavedMusicPosition then
    begin
      PreviousTrackIndex := MAP.SelectedMusicTrack;
      Inc(MAP.SelectedMusicTrack);
      if MAP.SelectedMusicTrack > 6 then MAP.SelectedMusicTrack := 0;
      while (MAP.MusicTrackEnabledFlags[MAP.SelectedMusicTrack] = 0) and (PreviousTrackIndex <>
        MAP.SelectedMusicTrack) do
      begin
        Inc(MAP.SelectedMusicTrack);
        if MAP.SelectedMusicTrack > 6 then MAP.SelectedMusicTrack := 0;
      end;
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
  if DATEN.MusicOptionsView.Enabled <> 0 then begin end;
end;

{ ADDRESS: ENGLISH 0x00023d45 }
procedure CloseMidiPlayer;
begin
  if DATEN.MusicOptionsView.Enabled <> 0 then begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
  end;
end;

{ ADDRESS: ENGLISH 0x00023d81 }
procedure StartMusicPlayback;
type
  TMidiPlaylistNamesView = packed record
    Prefix: array[0..469] of Byte;
    TrackFileNames: array[0..6] of string[12];
  end;
var
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
  if DATEN.MusicOptionsView.Enabled = 0 then
  begin
    MAP.SavedMusicPosition := 12345;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory +
      Playlist.TrackFileNames[MAP.SelectedMusicTrack];
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    DATEN.MusicOptionsView.Enabled := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x00023df6 }
procedure StopMusicPlayback;
begin
  if DATEN.MusicOptionsView.Enabled <> 0 then begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
    DATEN.MusicOptionsView.Enabled := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00023e27 }
procedure WriteStateHook;
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;

{ ADDRESS: ENGLISH 0x00023e2e }
procedure ReadStateHook;
begin
  { Native body is empty; retain the four-byte far argument cleanup. }
end;

{$ENDIF}
end.
