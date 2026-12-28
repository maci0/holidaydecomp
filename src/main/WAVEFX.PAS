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

{ Native WAVEMIX imports; function names are descriptive. }
function WaveMixActivate(Session, Active: Word): Word; far; external 'WAVEMIX' index 4;
function WaveMixPlay(var Params: TWaveMixPlayParams): Word; far; external 'WAVEMIX' index 7;
function WaveMixFreeWave(Session: Word; Wave: LongInt): Word; far; external 'WAVEMIX' index 10;
function WaveMixCloseSession(Session: Word): Word; far; external 'WAVEMIX' index 11;
function WaveMixFlushChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 8;
function WaveMixCloseChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 9;
function WaveMixGetInfo(Info: Pointer): Word; far; external 'WAVEMIX' index 14;
function WaveMixConfigureInit(Config: Pointer): Word; far; external 'WAVEMIX' index 15;
function WaveMixOpenWave(Session: Word; Name: PChar; Instance, FlagsHigh, FlagsLow: Word): LongInt; far;
  external 'WAVEMIX' index 5;
function WaveMixOpenChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far; external 'WAVEMIX' index 6;

var
  WaveMixer: TWaveMixerPlaybackView absolute MAP.WaveMixerStorage;

{ ADDRESS: ENGLISH 0x00083128 }
{ ADDRESS: ERWEITERT 0x00083128 }
{ ADDRESS: MAIN 0x00142453 }
procedure SetWaveOutputVolume(Volume: LongInt);
var
  WaveResult: Word;
begin
  if DATEN.GameFeatureFlags[DATEN.FeatureWaveAudioAvailable] <> 0 then
  begin
    MAP.WaveEffectsVolume := Volume;
    WaveMixer.StereoVolume :=
      MAP.WaveEffectsVolume * VolumePercentToWordScale +
      (MAP.WaveEffectsVolume * VolumePercentToWordScale) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, WaveMixer.StereoVolume);
  end;
end;

{ ADDRESS: ENGLISH 0x00083191 }
{ ADDRESS: ERWEITERT 0x00083191 }
{ ADDRESS: MAIN 0x001424bc }
procedure ApplyNewsVolume(UnusedFirstWord, UnusedSecondWord: Word);
var
  WaveResult: Word;
  UnusedFrameLong: LongInt;
begin
  if DATEN.GameFeatureFlags[DATEN.FeatureWaveAudioAvailable] <> 0 then
  begin
    WaveMixer.StereoVolume :=
      MAP.NewsVolume * VolumePercentToWordScale +
      (MAP.NewsVolume * VolumePercentToWordScale) * StereoVolumeHighWordScale;
    WaveResult := waveOutSetVolume(0, WaveMixer.StereoVolume);
  end;
end;

{ ADDRESS: ENGLISH 0x000831ed }
{ ADDRESS: ERWEITERT 0x000831ed }
{ ADDRESS: MAIN 0x00142518 }
procedure DeactivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags[DATEN.FeatureWaveAudioAvailable] <> 0) and
    WaveMixer.Active then
  begin
    WaveMixFlushChannel(WaveMixer.MixSession, 0, 0, WaveMixAll);
    WaveMixer.Active :=
      WaveMixActivate(WaveMixer.MixSession, 0) <> 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00083224 }
{ ADDRESS: ERWEITERT 0x00083224 }
{ ADDRESS: MAIN 0x0014254f }
procedure ActivateWaveMixer;
begin
  if (DATEN.GameFeatureFlags[DATEN.FeatureWaveAudioAvailable] <> 0) and
    not WaveMixer.Active then
    WaveMixer.Active :=
      WaveMixActivate(WaveMixer.MixSession, 1) = 0;
end;

{ ADDRESS: ENGLISH 0x0008324c }
{ ADDRESS: ERWEITERT 0x0008324c }
{ ADDRESS: MAIN 0x00142577 }
procedure ShutdownWaveMixer;
var
  WaveIndex: Integer;
begin
  if DATEN.GameFeatureFlags[DATEN.FeatureWaveAudioAvailable] <> 0 then
  begin
    SetWaveOutputVolume(MAP.WaveOutputState.SavedOutputVolume);
    if WaveMixer.MixSession = 0 then Exit;
    WaveMixCloseChannel(WaveMixer.MixSession, 0, 0, WaveMixAll);
    for WaveIndex := 1 to MAP.SoundEffectCount do
      if WaveMixer.Waves[WaveIndex] <> 0 then
        WaveMixFreeWave(WaveMixer.MixSession,
          WaveMixer.Waves[WaveIndex]);
    WaveMixCloseSession(WaveMixer.MixSession);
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
  if DATEN.GameFeatureFlags[DATEN.FeatureWaveAudioAvailable] <> 0 then
  begin
    WaveResult := waveOutGetVolume(0, @WaveMixer.StereoVolume);
    MAP.WaveEffectsVolume := (WaveMixer.StereoVolume and LowWordMask) div VolumePercentToWordScale;
    MAP.NewsVolume := MAP.WaveEffectsVolume;
    MAP.WaveOutputState.SavedOutputVolume := MAP.WaveEffectsVolume;
    MAP.MidiVolumePercent := MAP.WaveEffectsVolume;
    { kept: the code below overwrites both stores before any read; dropping them changes the generated code. }
    FillChar(WaveMixer.Waves[1], MAP.SoundEffectCount * SizeOf(LongInt), 0);
    WaveMixer.MixSession := 0;
    Info.Size := SizeOf(TWaveMixInfoBuffer);
    if WaveMixGetInfo(@Info) <> 0 then
      MessageBeep(DefaultMessageBeep);
    Config.Size := SizeOf(TWaveMixConfigBuffer);
    Config.Flags := WaveMixConfigChannels;
    Config.Channels := 1;
    WaveMixer.MixSession := WaveMixConfigureInit(@Config);
    for WaveIndex := 1 to MAP.SoundEffectCount do
    begin
      StrPCopy(@FileName[0], GetSoundEffectFilePath(Byte(WaveIndex)));
      WaveMixer.Waves[WaveIndex] := WaveMixOpenWave(WaveMixer.MixSession, @FileName[0], 0, 0, WaveMixFile);
      SoundLoadedFlags[WaveIndex] := WaveMixer.Waves[WaveIndex] <> 0;
      PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[WaveIndex] := 0;
    end;
    Error := WaveMixOpenChannel(WaveMixer.MixSession, 0, 0, WaveMixOpenAll);
    if Error <> 0 then
    begin
      MessageBeep(DefaultMessageBeep);
      MessageBeep(DefaultMessageBeep);
    end;
    WaveMixer.Active := False;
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
  if (DATEN.GameFeatureFlags[DATEN.FeatureWaveAudioAvailable] <> 0) and
    (DATEN.GameFeatureFlags[DATEN.FeatureSoundEffects] <> 0) then
  begin
    if EffectIndex = MAP.SoundEffect3Alias then EffectIndex := SoundHorn;
    if EffectIndex = MAP.SoundEffect2Alias then EffectIndex := SoundChikli;
    if PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[EffectIndex] = 0 then
    begin
      Playback.Size := SizeOf(TWaveMixPlayParams);
      Playback.MixSession := WaveMixer.MixSession;
      Playback.NotifyWindow := 0;
      Playback.Flags := WaveMixUseLruChannel;
      Playback.Loops := 0;
      Playback.Channel := 0;
      Playback.Wave := WaveMixer.Waves[EffectIndex];
      WaveMixPlay(Playback);
      PSoundReplayCountdownTable(@MAP.SoundReplayCountdownAnchor)^[EffectIndex] :=
        SoundReplayDelays[EffectIndex];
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
