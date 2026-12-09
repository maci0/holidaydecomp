unit WAVEFX;
{$F+}
interface
procedure SetWaveOutputVolume(Volume: LongInt);
procedure ApplyNewsVolume(UnusedFirstWord, UnusedSecondWord: Word);
procedure DeactivateWaveMixer;
procedure ActivateWaveMixer;
procedure ShutdownWaveMixer;
procedure InitializeWaveMixer;
procedure PlaySoundEffect(EffectIndex: Word);
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);

implementation
{$IFDEF ENGLISH}
uses SYSUTILS, MMSYSTEM, WINPROCS, DUMMY, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM, ENDE, GFX,
  MONITOR, DARSTELL, OPTIONEN, SCHLUSS, GELDMENU, WORLDOBJ, CREDIT, ANIM, SOUND, BAUEN, MAP,
  UEMAP2;
{$ELSE}
uses SOUND, MAP, SysUtils, MMSystem, CREDIT, WinProcs, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU,
  SCHIRM, ENDE, GFX, MONITOR, DARSTELL, SCHLUSS, GELDMENU, WORLDOBJ, ANIM, BAUEN, UEMAP2;
{$ENDIF}

{ Native WAVEMIX imports; function names are descriptive. }
const
  WaveMixFile = 1;
  WaveMixOpenAll = 1;
  WaveMixAll = 1;
function WaveMixActivate(Session, Active: Word): Word; far; external 'WAVEMIX' index 4;
function WaveMixPlay(var P: TWaveMixPlayParams): Word; far; external 'WAVEMIX' index 7;
function WaveMixFreeWave(Session: Word; Wave: LongInt): Word; far; external 'WAVEMIX' index 10;
function WaveMixCloseSession(Session: Word): Word; far; external 'WAVEMIX' index 11;
function WaveMixFlushChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 8;
function WaveMixCloseChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 9;
function WaveMixGetInfo(Info: Pointer): Word; far; external 'WAVEMIX' index 14;
function WaveMixConfigureInit(Config: Pointer): Word; far; external 'WAVEMIX' index 15;
function WaveMixOpenWave(Session: Word; Name: PChar; Instance, FlagsHigh, FlagsLow: Word): LongInt; far;
  external 'WAVEMIX' index 5;
function WaveMixOpenChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 6;

const
  StereoVolumeHighWordScale = $10000;

procedure SetWaveOutputVolume(Volume: LongInt);
var
  WaveResult: Word;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    MAP.WaveEffectsVolume := Volume;
    PWaveMixerPlaybackView(@MAP.TileAnchorB)^.StereoVolume :=
      MAP.WaveEffectsVolume * 655 + (MAP.WaveEffectsVolume * 655) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, PWaveMixerPlaybackView(@MAP.TileAnchorB)^.StereoVolume);
  end;
end;

procedure ApplyNewsVolume(UnusedFirstWord, UnusedSecondWord: Word);
var
  WaveResult: Word;
  UnusedFrameLong: LongInt;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    PWaveMixerPlaybackView(@MAP.TileAnchorB)^.StereoVolume :=
      MAP.NewsVolume * 655 + (MAP.NewsVolume * 655) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, PWaveMixerPlaybackView(@MAP.TileAnchorB)^.StereoVolume);
  end;
end;

procedure DeactivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags[2] <> 0) and PWaveMixerPlaybackView(@MAP.TileAnchorB)^.Active then
  begin
    WaveMixFlushChannel(PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession, 0, 0, WaveMixAll);
    PWaveMixerPlaybackView(@MAP.TileAnchorB)^.Active :=
      WaveMixActivate(PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession, 0) <> 0;
  end;
end;

procedure ActivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags[2] <> 0) and not PWaveMixerPlaybackView(@MAP.TileAnchorB)^.Active then
    PWaveMixerPlaybackView(@MAP.TileAnchorB)^.Active :=
      WaveMixActivate(PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession, 1) = 0;
end;

procedure ShutdownWaveMixer;
label Done;
var
  WaveIndex: Integer;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    SetWaveOutputVolume(MAP.WaveOutputState.SavedOutputVolume);
    if PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession = 0 then goto Done;
    WaveMixCloseChannel(PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession, 0, 0, WaveMixAll);
    for WaveIndex := 1 to MAP.SoundEffectCount do
      if PWaveMixerPlaybackView(@MAP.TileAnchorB)^.Waves[WaveIndex] <> 0 then
        WaveMixFreeWave(PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession,
          PWaveMixerPlaybackView(@MAP.TileAnchorB)^.Waves[WaveIndex]);
    WaveMixCloseSession(PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession);
  Done:
  end;
end;

{$F-}
function GetSoundEffectFilePath(Index: Byte): string;
type
  { Read-only view of the audio directory string filled at startup. }
  PAudioDirectory = ^string;
var
  Name: string;
begin
  case Index of
    1: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'waal.wav';
    2: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'chikli8b.wav';
    3: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'hupe.wav';
    4: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'hupe3.wav';
    5: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'abris18b.wav';
    6: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'elektriz.wav';
    7: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'loewe8b.wav';
    8: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'butthi8b.wav';
    9: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'buttmi8b.wav';
    10: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'buttlo8b.wav';
    11: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'clicla8b.wav';
    12: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'duck8b.wav';
    13: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'auf8b.wav';
    14: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'zu8b.wav';
    15: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'bike38b.wav';
    16: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'brandung.wav';
    17: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'strasb8b.wav';
    18: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'brems8b.wav';
    19: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'hammer.wav';
    20: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'aukha8b.wav';
    21: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'crashku1.wav';
    22: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'exploku1.wav';
    23: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'exploku2.wav';
    24: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'fliegst2.wav';
    25: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'elefant.wav';
    26: Name := PAudioDirectory(@MAP.SpeechDirectoryPaths[0])^ + 'zum1.wav';
    27: Name := PAudioDirectory(@MAP.SpeechDirectoryPaths[0])^ + 'zum2.wav';
    28: Name := PAudioDirectory(@MAP.SpeechDirectoryPaths[0])^ + 'zum3.wav';
    29: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'hublop8b.wav';
    30: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'klaerku.wav';
    31: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'klonga8b.wav';
    32: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'kranku.wav';
    33: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'kreisse.wav';
    34: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'moew2.wav';
    35: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'nebel48b.wav';
    36: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'newskurz.wav';
    37: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'payedit2.wav';
    38: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'pressl.wav';
    39: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'saege.wav';
    40: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'putt.wav';
    41: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'hole-in.wav';
    42: Name := PAudioDirectory(@MAP.MapScenarioSoundPaths.SoundDirectory)^ + 'disco.wav';
  end;
  GetSoundEffectFilePath := Name;
end;
{$F+}

procedure InitializeWaveMixer;
const
  WaveMixConfigChannels = 1;
type
  TWaveMixInfoBuffer = packed record
    Size: Word;
    VersionMajor, VersionMinor: Byte;
    Date: array[0..11] of Char;
    Formats: LongInt;
  end;
  TWaveMixConfigBuffer = packed record
    Size: Word;
    Flags: LongInt;
    Channels, SamplingRate: Word;
  end;
  TSoundEffectLoadedTable = array[1..MAP.SoundEffectCount] of Boolean;
var
  Info: TWaveMixInfoBuffer;
  Config: TWaveMixConfigBuffer;
  Error, WaveIndex: Word;
  { Native unused frame region; original declaration is unresolved. }
  UnusedFrameBytes: array[0..513] of Byte;
  WaveResult: Word;
  FileName: array[0..101] of Char;
  Mixer: TWaveMixerPlaybackView absolute MAP.TileAnchorB;
  LoadedEffects: TSoundEffectLoadedTable absolute SoundLoadedFlags;
begin
  if DATEN.GameFeatureFlags[2] <> 0 then
  begin
    WaveResult := waveOutGetVolume(0, @Mixer.StereoVolume);
    MAP.WaveEffectsVolume := (Mixer.StereoVolume and LowWordMask) div 655;
    MAP.NewsVolume := MAP.WaveEffectsVolume;
    MAP.WaveOutputState.SavedOutputVolume := MAP.WaveEffectsVolume;
    MAP.MidiVolumePercent := MAP.WaveEffectsVolume;
    FillChar(Mixer.Waves[1], MAP.SoundEffectCount * SizeOf(LongInt), 0);
    Mixer.MixSession := 0;
    Info.Size := SizeOf(TWaveMixInfoBuffer);
    if WaveMixGetInfo(@Info) <> 0 then
      MessageBeep(DefaultMessageBeep);
    Config.Size := SizeOf(TWaveMixConfigBuffer);
    Config.Flags := WaveMixConfigChannels;
    Config.Channels := 1;
    Mixer.MixSession := WaveMixConfigureInit(@Config);
    for WaveIndex := 1 to MAP.SoundEffectCount do
    begin
      StrPCopy(@FileName[0], GetSoundEffectFilePath(Byte(WaveIndex)));
      Mixer.Waves[WaveIndex] := WaveMixOpenWave(Mixer.MixSession, @FileName[0], 0, 0, WaveMixFile);
      LoadedEffects[WaveIndex] := Mixer.Waves[WaveIndex] <> 0;
      PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[WaveIndex] := 0;
    end;
    Error := WaveMixOpenChannel(Mixer.MixSession, 0, 0, WaveMixOpenAll);
    if Error <> 0 then
    begin
      MessageBeep(DefaultMessageBeep);
      MessageBeep(DefaultMessageBeep);
    end;
    Mixer.Active := False;
    ActivateWaveMixer;
  end;
end;

procedure PlaySoundEffect(EffectIndex: Word);
const
  WaveMixUseLruChannel = 2;
var
  Playback: TWaveMixPlayParams;
begin
  if (DATEN.GameFeatureFlags[2] <> 0) and (DATEN.GameFeatureFlags[1] <> 0) then
  begin
    if EffectIndex = 43 then EffectIndex := 3;
    if EffectIndex = 44 then EffectIndex := 2;
    if PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[EffectIndex] = 0 then
    begin
      Playback.Size := SizeOf(TWaveMixPlayParams);
      Playback.MixSession := PWaveMixerPlaybackView(@MAP.TileAnchorB)^.MixSession;
      Playback.NotifyWindow := 0;
      Playback.Flags := WaveMixUseLruChannel;
      Playback.Loops := 0;
      Playback.Channel := 0;
      Playback.Wave := PWaveMixerPlaybackView(@MAP.TileAnchorB)^.Waves[EffectIndex];
      WaveMixPlay(Playback);
      PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[EffectIndex] :=
        PSoundReplayDelayTable(@ReplayDelayTableBase)^[EffectIndex];
    end;
  end;
end;

procedure WriteStateHook(var StateFile: file);
begin
  { Native callback intentionally has no operations. }
end;

procedure ReadStateHook(var StateFile: file);
begin
  { Native callback intentionally has no operations. }
end;
end.
