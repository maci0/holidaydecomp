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
{$IFDEF ENGLISH}
uses MMSYSTEM, MPLAYER, DUMMY, BACKGROU, DATEN, COMMONTX, SCHLUSS, MAP;
{$ELSE}
uses MMSystem, MPlayer, BACKGROU, DUMMY, DATEN, SCHLUSS, MAP;
{$ENDIF}

{$ELSE}
uses MMSystem, MPlayer, BACKGROU, MAP, DATEN, SCHLUSS;
{$ENDIF}
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00023b21 }
procedure SetMidiOutputVolume(VolumePercent: LongInt);
type
  TMidiVolumeStateView = packed record
    Pad00: array[0..21] of Byte;
    StereoVolume: LongInt;
  end;
var
  MidiResultCode: Word;
  MidiVolumePercent: LongInt absolute MAP.MidiVolumeBits;
  VolumeState: TMidiVolumeStateView absolute MAP.EndingMusicStateView;
begin
  MidiVolumePercent := VolumePercent;
  VolumeState.StereoVolume := MidiVolumePercent * $028F + (MidiVolumePercent * $028F) * $10000;
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID,
    VolumeState.StereoVolume);
  MidiResultCode := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID + 1,
    VolumeState.StereoVolume);
end;

{ ADDRESS: ENGLISH 0x00023baf }
procedure UpdateMidiPlayback;
type
  TMidiPlaylistNamesView = packed record
    Prefix: array[0..$1D5] of Byte;
    TrackFileNames: array[0..6] of string[12];
  end;
  TMidiPlaybackStateView = packed record
    Prefix: array[0..7] of Byte;
    TrackEnabledFlags: array[0..6] of Byte;
    Pad0F: Byte;
    SelectedTrackIndex: Integer;
    LastPlaybackPosition: LongInt;
  end;
  TMidiDirectoryView = packed record
    Prefix: array[0..$79] of Byte;
    Directory: string[144];
  end;
var
  PreviousTrackIndex: Integer;
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
  PlaybackState: TMidiPlaybackStateView absolute MAP.EndingMusicStateView;
  MusicPath: TMidiDirectoryView absolute MAP.Pad4E8C;
begin
  if DATEN.Pair005A[1] <> 0 then
  begin
    if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position = PlaybackState.LastPlaybackPosition then
    begin
      PreviousTrackIndex := PlaybackState.SelectedTrackIndex;
      Inc(PlaybackState.SelectedTrackIndex);
      if PlaybackState.SelectedTrackIndex > 6 then PlaybackState.SelectedTrackIndex := 0;
      while (PlaybackState.TrackEnabledFlags[PlaybackState.SelectedTrackIndex] = 0) and (PreviousTrackIndex <>
        PlaybackState.SelectedTrackIndex) do
      begin
        Inc(PlaybackState.SelectedTrackIndex);
        if PlaybackState.SelectedTrackIndex > 6 then PlaybackState.SelectedTrackIndex := 0;
      end;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MusicPath.Directory +
        Playlist.TrackFileNames[PlaybackState.SelectedTrackIndex];
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    end;
    PlaybackState.LastPlaybackPosition := THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position;
  end;
end;

{ ADDRESS: ENGLISH 0x00023d0f }
procedure ResetMidiPlaylist;
type
  TMidiPlaylistResetView = packed record
    Pad00: array[0..7] of Byte;
    TrackEnabledFlags: array[0..6] of Byte;
    Pad0F: Byte;
    SelectedTrackIndex: Integer;
    LastPlaybackPosition: LongInt;
    Pad16: array[0..3] of Byte;
  end;
var
  TrackIndex: Integer;
  { EndingMusicStateView begins two bytes after SelectedHighScoreCategory because of word alignment. }
  PlaylistState: TMidiPlaylistResetView absolute MAP.EndingMusicStateView;
begin
  for TrackIndex := 0 to 6 do PlaylistState.TrackEnabledFlags[TrackIndex] := 1;
  PlaylistState.SelectedTrackIndex := 0;
  PlaylistState.LastPlaybackPosition := 12345;
  if DATEN.Pair005A[1] <> 0 then begin end;
end;

{ ADDRESS: ENGLISH 0x00023d45 }
procedure CloseMidiPlayer;
begin
  if DATEN.Pair005A[1] <> 0 then begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
  end;
end;

{ ADDRESS: ENGLISH 0x00023d81 }
procedure StartMusicPlayback;
type
  TMidiPlaylistNamesView = packed record
    Prefix: array[0..$1D5] of Byte;
    TrackFileNames: array[0..6] of string[12];
  end;
  TMidiPlaybackPositionView = packed record
    Prefix: array[0..15] of Byte;
    SelectedTrackIndex: Integer;
    LastPlaybackPosition: LongInt;
  end;
  TMidiDirectoryView = packed record
    Prefix: array[0..$79] of Byte;
    Directory: string[144];
  end;
var
  Playlist: TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
  PlaybackPosition: TMidiPlaybackPositionView absolute MAP.EndingMusicStateView;
  MusicPath: TMidiDirectoryView absolute MAP.Pad4E8C;
begin
  if DATEN.Pair005A[1] = 0 then
  begin
    PlaybackPosition.LastPlaybackPosition := 12345;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MusicPath.Directory +
      Playlist.TrackFileNames[PlaybackPosition.SelectedTrackIndex];
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    DATEN.Pair005A[1] := 1;
  end;
end;

{ ADDRESS: ENGLISH 0x00023df6 }
procedure StopMusicPlayback;
begin
  if DATEN.Pair005A[1] <> 0 then begin
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
    DATEN.Pair005A[1] := 0;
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
