unit MIDIPLAY;
{ Reconstruction unit for the English MIDI playback family. }
{$F+}
interface
{$IFDEF ENGLISH}
procedure SetMidiOutputVolume(Value: LongInt);
procedure Proc3_367E;
procedure Proc3_37DE;
procedure Proc3_3814;
procedure StartMusicPlayback;
procedure StopMusicPlayback;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}
implementation
{$IFDEF ENGLISH}
uses MMSystem, MPlayer, BACKGROU, DUMMY, DATEN, SCHLUSS, MAP;
{$ELSE}
uses MMSystem, MPlayer, BACKGROU, MAP, DATEN, SCHLUSS;
{$ENDIF}
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00023b21 }
procedure SetMidiOutputVolume(Value: LongInt);
type
  TScaleView3 = packed record
    Pad00: array[0..21] of Byte;
    Value: LongInt;
  end;
var
  Status: Word;
  Volume: LongInt absolute MAP.MidiVolumeBits;
  Scale: TScaleView3 absolute MAP.EndingMusicStateView;
begin
  Volume := Value;
  Scale.Value := Volume * $028F + (Volume * $028F) * $10000;
  Status := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID, Scale.Value);
  Status := MMSystem.midiOutSetVolume(THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.DeviceID + 1, Scale.Value);
end;

{ ADDRESS: ENGLISH 0x00023baf }
procedure Proc3_367E;
type
  TSongView3 = packed record
    Prefix: array[0..$1D5] of Byte;
    Names: array[0..6] of string[12];
  end;
  TMusicState3 = packed record
    Prefix: array[0..7] of Byte;
    Flags: array[0..6] of Byte;
    Pad0F: Byte;
    Index: Integer;
    Position: LongInt;
  end;
  TMusicPath3 = packed record
    Prefix: array[0..$79] of Byte;
    Root: string[144];
  end;
var
  Initial: Integer;
  Songs: TSongView3 absolute SCHLUSS.Data3000;
  State: TMusicState3 absolute MAP.EndingMusicStateView;
  Path: TMusicPath3 absolute MAP.Pad4E8C;
begin
  if DATEN.Pair005A[1] <> 0 then
  begin
    if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position = State.Position then
    begin
      Initial := State.Index;
      Inc(State.Index);
      if State.Index > 6 then State.Index := 0;
      while (State.Flags[State.Index] = 0) and (Initial <> State.Index) do
      begin
        Inc(State.Index);
        if State.Index > 6 then State.Index := 0;
      end;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Eject;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
      THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := Path.Root + Songs.Names[State.Index];
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
      if THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Error = 0 then
        THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
    end;
    State.Position := THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Position;
  end;
end;

{ ADDRESS: ENGLISH 0x00023d0f }
procedure Proc3_37DE;
type
  TReset3 = packed record
    Pad00: array[0..7] of Byte;
    Flags: array[0..6] of Byte;
    Pad0F: Byte;
    W10: Integer;
    L12: LongInt;
    Pad16: array[0..3] of Byte;
  end;
var
  I: Integer;
  { EndingMusicStateView begins two bytes after SelectedHighScoreCategory because of word alignment. }
  State: TReset3 absolute MAP.EndingMusicStateView;
begin
  for I := 0 to 6 do State.Flags[I] := 1;
  State.W10 := 0;
  State.L12 := 12345;
  if DATEN.Pair005A[1] <> 0 then begin end;
end;

{ ADDRESS: ENGLISH 0x00023d45 }
procedure Proc3_3814;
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
  TSongView3 = packed record
    Prefix: array[0..$1D5] of Byte;
    Names: array[0..6] of string[12];
  end;
  TMusicState3 = packed record
    Prefix: array[0..15] of Byte;
    Index: Integer;
    Position: LongInt;
  end;
  TMusicPath3 = packed record
    Prefix: array[0..$79] of Byte;
    Root: string[144];
  end;
var
  Songs: TSongView3 absolute SCHLUSS.Data3000;
  State: TMusicState3 absolute MAP.EndingMusicStateView;
  Path: TMusicPath3 absolute MAP.Pad4E8C;
begin
  if DATEN.Pair005A[1] = 0 then
  begin
    State.Position := 12345;
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := Path.Root + Songs.Names[State.Index];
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
