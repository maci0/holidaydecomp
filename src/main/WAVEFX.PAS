unit WAVEFX;
{$F+}
interface
procedure SetWaveOutputVolume(Volume: LongInt);
procedure ApplyNewsVolume(Volume: LongInt);
procedure DeactivateWaveMixer;
procedure ActivateWaveMixer;
procedure ShutdownWaveMixer;
procedure InitializeWaveMixer;
procedure PlaySoundEffect(EffectIndex: Word);
procedure WriteWaveFxStateHook(var StateFile: file);
procedure ReadWaveFxStateHook(var StateFile: file);

implementation
{$IFDEF EXPANDED}
uses {$IFDEF PLUS}LANSOUND, {$ENDIF}
  SysUtils, MMSystem, WinProcs, DUMMY, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM, ENDE, GFX,
  MONITOR, DARSTELL, OPTIONEN, SCHLUSS, GELDMENU, WORLDOBJ, CREDIT, ANIM, SOUND, BAUEN, MAP,
  UEMAP2;
{$ELSE}
uses SysUtils, MMSystem, WinProcs, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, GFX,
  MONITOR, DARSTELL, OPTIONEN, SCHLUSS, GELDMENU, WORLDOBJ, CREDIT, ANIM, SOUND, BAUEN, MAP,
  UEMAP2;
{$ENDIF}

const
  LowWordMask = $FFFF;
  DefaultMessageBeep = $FFFF;
  WaveMixFile = 1;
  WaveMixOpenAll = 1;
  WaveMixAll = 1;
  WaveMixConfigChannels = 1;
  WaveMixUseLruChannel = 2;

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
  TWaveMixPlayParams = packed record
    Size, MixSession, Channel: Word;
    Wave: LongInt;
    NotifyWindow: Word;
    Flags: LongInt;
    Loops: Word;
  end;

{ Native WAVEMIX imports; function names are descriptive. }
function WaveMixActivate(Session, Active: Word): Word; far; external 'WAVEMIX' index 4;
function WaveMixPlay(var Params: TWaveMixPlayParams): Word; far; external 'WAVEMIX' index 7;
function WaveMixFreeWave(Session: Word; Wave: LongInt): Word; far; external 'WAVEMIX' index 10;
function WaveMixCloseSession(Session: Word): Word; far; external 'WAVEMIX' index 11;
function WaveMixFlushChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 8;
function WaveMixCloseChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 9;
function WaveMixGetInfo(var Info: TWaveMixInfoBuffer): Word; far; external 'WAVEMIX' index 14;
function WaveMixConfigureInit(var Config: TWaveMixConfigBuffer): Word; far; external 'WAVEMIX' index 15;
function WaveMixOpenWave(Session: Word; Name: PChar; Instance, FlagsHigh, FlagsLow: Word): LongInt; far;
  external 'WAVEMIX' index 5;
function WaveMixOpenChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 6;

{ ADDRESS: ENGLISH 0x00083128 }
{ ADDRESS: ERWEITERT 0x00083128 }
{ ADDRESS: MAIN 0x00142453 }
procedure SetWaveOutputVolume(Volume: LongInt);
var
  WaveResult: Word;
begin
  if DATEN.GameFeatureFlags.WaveAudioAvailable <> 0 then
  begin
    MAP.WaveEffectsVolume := Volume;
    MAP.WaveStereoVolume :=
      MAP.WaveEffectsVolume * VolumePercentToWordScale +
      (MAP.WaveEffectsVolume * VolumePercentToWordScale) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, MAP.WaveStereoVolume);
  end;
end;

{ ADDRESS: ENGLISH 0x00083191 }
{ ADDRESS: ERWEITERT 0x00083191 }
{ ADDRESS: MAIN 0x001424bc }
procedure ApplyNewsVolume(Volume: LongInt);
var
  WaveResult: Word;
  UnusedFrameLong: LongInt;
begin
  { Volume is unread in the native body, which reads MAP.NewsVolume directly. }
  if DATEN.GameFeatureFlags.WaveAudioAvailable <> 0 then
  begin
    MAP.WaveStereoVolume :=
      MAP.NewsVolume * VolumePercentToWordScale +
      (MAP.NewsVolume * VolumePercentToWordScale) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, MAP.WaveStereoVolume);
  end;
end;

{ ADDRESS: ENGLISH 0x000831ed }
{ ADDRESS: ERWEITERT 0x000831ed }
{ ADDRESS: MAIN 0x00142518 }
procedure DeactivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags.WaveAudioAvailable <> 0) and
    MAP.WaveMixerActive then
  begin
    WaveMixFlushChannel(MAP.WaveMixSession, 0, 0, WaveMixAll);
    MAP.WaveMixerActive :=
      WaveMixActivate(MAP.WaveMixSession, 0) <> 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00083224 }
{ ADDRESS: ERWEITERT 0x00083224 }
{ ADDRESS: MAIN 0x0014254f }
procedure ActivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags.WaveAudioAvailable <> 0) and
    not MAP.WaveMixerActive then
    MAP.WaveMixerActive :=
      WaveMixActivate(MAP.WaveMixSession, 1) = 0;
end;

{ ADDRESS: ENGLISH 0x0008324c }
{ ADDRESS: ERWEITERT 0x0008324c }
{ ADDRESS: MAIN 0x00142577 }
procedure ShutdownWaveMixer;
var
  WaveIndex: Integer;
begin
  if DATEN.GameFeatureFlags.WaveAudioAvailable <> 0 then
  begin
    SetWaveOutputVolume(MAP.WaveOutputState.SavedOutputVolume);
    if MAP.WaveMixSession = 0 then Exit;
    WaveMixCloseChannel(MAP.WaveMixSession, 0, 0, WaveMixAll);
    for WaveIndex := 1 to MAP.SoundEffectCount do
      if MAP.WaveEffectHandles[WaveIndex] <> 0 then
        WaveMixFreeWave(MAP.WaveMixSession,
          MAP.WaveEffectHandles[WaveIndex]);
    WaveMixCloseSession(MAP.WaveMixSession);
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x000834f9 }
{ ADDRESS: ERWEITERT 0x000834f9 }
{ ADDRESS: MAIN 0x00142824 }
function GetSoundEffectFilePath(WaveIndex: Byte): string;
var
  FilePath: string;
begin
  case WaveIndex of
    SoundWhale: FilePath := MAP.SoundDirectory + 'waal.wav';
    SoundChikli: FilePath := MAP.SoundDirectory + 'chikli8b.wav';
    SoundHorn: FilePath := MAP.SoundDirectory + 'hupe.wav';
    SoundHorn3: FilePath := MAP.SoundDirectory + 'hupe3.wav';
    SoundDemolition: FilePath := MAP.SoundDirectory + 'abris18b.wav';
    SoundElectricity: FilePath := MAP.SoundDirectory + 'elektriz.wav';
    SoundLion: FilePath := MAP.SoundDirectory + 'loewe8b.wav';
    SoundButtonHigh: FilePath := MAP.SoundDirectory + 'butthi8b.wav';
    SoundButtonMid: FilePath := MAP.SoundDirectory + 'buttmi8b.wav';
    SoundButtonLow: FilePath := MAP.SoundDirectory + 'buttlo8b.wav';
    SoundClickClack: FilePath := MAP.SoundDirectory + 'clicla8b.wav';
    SoundDuck: FilePath := MAP.SoundDirectory + 'duck8b.wav';
    SoundWindowOpen: FilePath := MAP.SoundDirectory + 'auf8b.wav';
    SoundWindowClose: FilePath := MAP.SoundDirectory + 'zu8b.wav';
    SoundBicycle: FilePath := MAP.SoundDirectory + 'bike38b.wav';
    SoundSurf: FilePath := MAP.SoundDirectory + 'brandung.wav';
    SoundRoadBuild: FilePath := MAP.SoundDirectory + 'strasb8b.wav';
    SoundBrakes: FilePath := MAP.SoundDirectory + 'brems8b.wav';
    SoundHammer: FilePath := MAP.SoundDirectory + 'hammer.wav';
    SoundAuctionGavel: FilePath := MAP.SoundDirectory + 'aukha8b.wav';
    SoundCrash: FilePath := MAP.SoundDirectory + 'crashku1.wav';
    SoundExplosion1: FilePath := MAP.SoundDirectory + 'exploku1.wav';
    SoundExplosion2: FilePath := MAP.SoundDirectory + 'exploku2.wav';
    SoundPlaneTakeoff: FilePath := MAP.SoundDirectory + 'fliegst2.wav';
    SoundElephant: FilePath := MAP.SoundDirectory + 'elefant.wav';
    SoundAuctionGoingOnce: FilePath := MAP.SpeechDirectoryPaths[0] + 'zum1.wav';
    SoundAuctionGoingTwice: FilePath := MAP.SpeechDirectoryPaths[0] + 'zum2.wav';
    SoundAuctionSold: FilePath := MAP.SpeechDirectoryPaths[0] + 'zum3.wav';
    SoundHelicopter: FilePath := MAP.SoundDirectory + 'hublop8b.wav';
    SoundSewagePlant: FilePath := MAP.SoundDirectory + 'klaerku.wav';
    SoundKlong: FilePath := MAP.SoundDirectory + 'klonga8b.wav';
    SoundCrane: FilePath := MAP.SoundDirectory + 'kranku.wav';
    SoundCircularSaw: FilePath := MAP.SoundDirectory + 'kreisse.wav';
    SoundSeagull: FilePath := MAP.SoundDirectory + 'moew2.wav';
    SoundFoghorn: FilePath := MAP.SoundDirectory + 'nebel48b.wav';
    SoundNews: FilePath := MAP.SoundDirectory + 'newskurz.wav';
    SoundPayment: FilePath := MAP.SoundDirectory + 'payedit2.wav';
    SoundJackhammer: FilePath := MAP.SoundDirectory + 'pressl.wav';
    SoundSaw: FilePath := MAP.SoundDirectory + 'saege.wav';
    SoundGolfPutt: FilePath := MAP.SoundDirectory + 'putt.wav';
    SoundGolfHoleInOne: FilePath := MAP.SoundDirectory + 'hole-in.wav';
    SoundDisco: FilePath := MAP.SoundDirectory + 'disco.wav';
  end;
  GetSoundEffectFilePath := FilePath;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00083c33 }
{ ADDRESS: ERWEITERT 0x00083c33 }
{ ADDRESS: MAIN 0x00142f5e }
procedure InitializeWaveMixer;
var
  Info: TWaveMixInfoBuffer;
  Config: TWaveMixConfigBuffer;
  Error, WaveIndex: Word;
  { Native unused frame region; original declaration is unresolved. }
  UnusedFrameBytes: array[0..513] of Byte;
  WaveResult: Word;
  FileName: array[0..101] of Char;
begin
  if DATEN.GameFeatureFlags.WaveAudioAvailable <> 0 then
  begin
    WaveResult := waveOutGetVolume(0, @MAP.WaveStereoVolume);
    MAP.WaveEffectsVolume := (MAP.WaveStereoVolume and LowWordMask) div VolumePercentToWordScale;
    MAP.NewsVolume := MAP.WaveEffectsVolume;
    MAP.WaveOutputState.SavedOutputVolume := MAP.WaveEffectsVolume;
    MAP.MidiVolumePercent := MAP.WaveEffectsVolume;
    { kept: the code below overwrites both stores before any read; dropping them changes the generated code. }
    FillChar(MAP.WaveEffectHandles[1], MAP.SoundEffectCount * SizeOf(LongInt), 0);
    MAP.WaveMixSession := 0;
    Info.Size := SizeOf(TWaveMixInfoBuffer);
    if WaveMixGetInfo(Info) <> 0 then
      MessageBeep(DefaultMessageBeep);
    Config.Size := SizeOf(TWaveMixConfigBuffer);
    Config.Flags := WaveMixConfigChannels;
    Config.Channels := 1;
    MAP.WaveMixSession := WaveMixConfigureInit(Config);
    for WaveIndex := 1 to MAP.SoundEffectCount do
    begin
      StrPCopy(@FileName[0], GetSoundEffectFilePath(Byte(WaveIndex)));
      MAP.WaveEffectHandles[WaveIndex] := WaveMixOpenWave(MAP.WaveMixSession, @FileName[0], 0, 0, WaveMixFile);
      SoundLoadedFlags[WaveIndex] := MAP.WaveEffectHandles[WaveIndex] <> 0;
      MAP.SoundReplayCountdowns[WaveIndex] := 0;
    end;
    Error := WaveMixOpenChannel(MAP.WaveMixSession, 0, 0, WaveMixOpenAll);
    if Error <> 0 then
    begin
      MessageBeep(DefaultMessageBeep);
      MessageBeep(DefaultMessageBeep);
    end;
    MAP.WaveMixerActive := False;
    ActivateWaveMixer;
  end;
end;

{ ADDRESS: ENGLISH 0x00083d8b }
{ ADDRESS: ERWEITERT 0x00083d8b }
{ ADDRESS: MAIN 0x001430b6 }
procedure PlaySoundEffect(EffectIndex: Word);
var
  Playback: TWaveMixPlayParams;
begin
{$IFDEF PLUS}
  if not LANSOUND.PlaysHere(EffectIndex) then Exit;
{$ENDIF}
  if (DATEN.GameFeatureFlags.WaveAudioAvailable <> 0) and
    (DATEN.GameFeatureFlags.SoundEffects <> 0) then
  begin
    if EffectIndex = MAP.SoundEffect3Alias then EffectIndex := SoundHorn;
    if EffectIndex = MAP.SoundEffect2Alias then EffectIndex := SoundChikli;
    if MAP.SoundReplayCountdowns[EffectIndex] = 0 then
    begin
      Playback.Size := SizeOf(TWaveMixPlayParams);
      Playback.MixSession := MAP.WaveMixSession;
      Playback.NotifyWindow := 0;
      Playback.Flags := WaveMixUseLruChannel;
      Playback.Loops := 0;
      Playback.Channel := 0;
      Playback.Wave := MAP.WaveEffectHandles[EffectIndex];
      WaveMixPlay(Playback);
      MAP.SoundReplayCountdowns[EffectIndex] := SoundReplayDelays[EffectIndex];
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00083e1a }
{ ADDRESS: ERWEITERT 0x00083e1a }
{ ADDRESS: MAIN 0x00143145 }
procedure WriteWaveFxStateHook(var StateFile: file);
begin
  { The native callback has no operations. }
end;

{ ADDRESS: ENGLISH 0x00083e21 }
{ ADDRESS: ERWEITERT 0x00083e21 }
{ ADDRESS: MAIN 0x0014314c }
procedure ReadWaveFxStateHook(var StateFile: file);
begin
  { The native callback has no operations. }
end;
end.
