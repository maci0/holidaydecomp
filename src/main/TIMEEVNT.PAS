unit TIMEEVNT;
{$F+}
interface
procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, Amount, Unused4: LongInt; PositionY, PositionX: Word);
procedure AdvanceTimedEvents;
procedure LoadTimedEventsFromFile(FilePath: string);
procedure AllocateAndLoadTimedEvents;
procedure FreeTimedEventsTable;
procedure ReadTimedEventsState(var StateFile: file);
procedure WriteTimedEventsState(var StateFile: file);

implementation
{$IFDEF ENGLISH}
uses MPLAYER, CONTROLS, FORMS, SYSUTILS, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM,
  ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL,
  START, LADEN, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND, MAP,
  UEMAP2, UIBASE;
{$ELSE}
uses DATEN, MPlayer, Controls, Forms, SysUtils, UIBASE, BACKGROU, DUMMY, ABRECHNE, BAUMENU, SCHIRM,
  ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, MAP,
  UEMAP2;
{$ENDIF}

procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, Amount, Unused4: LongInt; PositionY, PositionX: Word);
const
  ArmedStartThreshold = $3FFFC;
begin
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].StartThreshold := ArmedStartThreshold;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].Amount := Amount;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].FirstNamePair := FirstNamePair;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].PackedPosition :=
    {$IFDEF HD_WIN32}GFX.PackTile(PositionX, PositionY){$ELSE}MAP.PLongIntValue(@PositionX)^{$ENDIF};
end;

procedure AdvanceTimedEvents;
var
  Index: ShortInt;
  Position: MAP.TTimedEventWordPair;
begin
{$IFDEF MULTIPLAYER}
  if LanMatch then Exit;
{$ENDIF}
  Inc(MAP.EventClockStorage);
  for Index := 0 to MAP.TimedEventCount - 1 do
    if MAP.TimedEventTablePtr^[Index].ElapsedTicks = 0 then
    begin
      if (MAP.TimedEventTablePtr^[Index].FirstStartTick <= MAP.EventClockStorage) and
        (MAP.TimedEventTablePtr^[Index].LastStartTick >= MAP.EventClockStorage) then
        if DUMMY.RandomRollBelowThreshold(MAP.TimedEventTablePtr^[Index].StartThreshold) = True then
        begin
          MAP.TimedEventTablePtr^[Index].StartThreshold := 0;
          Position.Value := MAP.PackedViewportOrigin;
          case MAP.TimedEventTablePtr^[Index].Kind of
            0:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Amount,
                  0, Position.Value, False);
                AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].StartMessage.Value,
                  MAP.TimedEventTablePtr^[Index].Amount);
              end;
            1:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Amount,
                  0, Position.Value, False);
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
              end;
            2:
              if GameFeatureFlags[FeatureDisasters] <> 0 then
              begin
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
                case MAP.TimedEventTablePtr^[Index].StartMessage.Lo of
                  MAP.NewsStormSurge:
                    begin
                      TerrainEventFlags.StormSurgeActive := 1;
                      SOUND.ApplyStormSurge;
                      SCHIRM.THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
                    end;
                  MAP.NewsEarthquake:
                    begin
                      TerrainEventFlags.EarthquakeActive := 1;
                      SOUND.BeginEarthquake;
                      MAP.AuctionDecisions.SavedMainWindowPosition.Left := TForm(MAP.MainScreenFormPtr).Left;
                      MAP.AuctionDecisions.SavedMainWindowPosition.Top := TForm(MAP.MainScreenFormPtr).Top;
                    end;
                  MAP.NewsOilSpill:
                    begin
                      TerrainEventFlags.OilSpillActive := 1;
                      SOUND.BeginOilSpill(Position);
                    end;
                end;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Amount,
                  0, Position.Value, False);
              end;
            3:
              begin
                Position := MAP.TimedEventTablePtr^[Index].Position;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Amount,
                  0, Position.Value, False);
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
              end;
            4:
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Amount,
                0, Position.Value, False);
            5:
              begin
                Position := MAP.TimedEventTablePtr^[Index].Position;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Amount,
                  0, Position.Value, True);
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
              end;
            6:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo, 0, 0, 0,
                  0, Position.Value, False);
                SOUND.DispatchBuildingChoiceForActor(MAP.TimedEventTablePtr^[Index].BuildingKind, 0);
              end;
          end;
        end;
    end
    else
    begin
      Inc(MAP.TimedEventTablePtr^[Index].ElapsedTicks);
      if MAP.TimedEventTablePtr^[Index].ElapsedTicks = MAP.TimedEventTablePtr^[Index].CompletionTick then
        case MAP.TimedEventTablePtr^[Index].Kind of
          1:
            begin
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].EndMessage.Lo, 0, 0, 0,
                0, MAP.PackedViewportOrigin, False);
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].EndMessage.Value, MAP.TimedEventTablePtr^[Index].Amount);
            end;
          2:
            if (TerrainEventFlags.StormSurgeActive <> 0) or
              (TerrainEventFlags.EarthquakeActive <> 0) or
              (TerrainEventFlags.OilSpillActive <> 0) then
            begin
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].EndMessage.Lo, 0, 0, 0,
                0, MAP.PackedViewportOrigin, False);
              case MAP.TimedEventTablePtr^[Index].StartMessage.Lo of
                MAP.NewsStormSurge:
                  begin
                    TerrainEventFlags.StormSurgeActive := 0;
                    SOUND.CreditStormSurgeCompensation;
                    SCHIRM.THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
                  end;
                MAP.NewsEarthquake:
                  begin
                    TerrainEventFlags.EarthquakeActive := 0;
                    SOUND.CreditEarthquakeCompensation;
                    TForm(MAP.MainScreenFormPtr).Left := MAP.AuctionDecisions.SavedMainWindowPosition.Left;
                    TForm(MAP.MainScreenFormPtr).Top := MAP.AuctionDecisions.SavedMainWindowPosition.Top;
                    TForm(MAP.MonitorFormPtr).Top := Integer(MAP.NewsWindowTop);
                    TForm(MAP.MonitorFormPtr).Left := Integer(MAP.NewsWindowLeft);
                  end;
                MAP.NewsOilSpill:
                  begin
                    TerrainEventFlags.OilSpillActive := 0;
                    SOUND.FinishOilSpill;
                  end;
              end;
            end;
          3:
            begin
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].StartMessage.Value,
                MAP.TimedEventTablePtr^[Index].Amount);
              MAP.TimedEventTablePtr^[Index].ElapsedTicks := 0;
            end;
          5:
            begin
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].StartMessage.Value,
                MAP.TimedEventTablePtr^[Index].Amount);
              MAP.TimedEventTablePtr^[Index].ElapsedTicks := 0;
            end;
        end;
    end;
end;

const
  EventTextFieldWidth = 10;
  TimedEventTableBytes = SizeOf(MAP.TTimedEventRows);

procedure LoadTimedEventsFromFile(FilePath: string);
var
  EventFile: Text;
  EventIndex: ShortInt;
  RowText: string;
begin
  {$I-}
  AssignFile(EventFile, FilePath);
  Reset(EventFile);
  for EventIndex := 0 to MAP.TimedEventCount - 1 do
  begin
    if not Eof(EventFile) then
      ReadLn(EventFile, RowText)
    else
      Halt(0);
    MAP.TimedEventTablePtr^[EventIndex].StartThreshold := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].LastStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].CompletionTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Amount := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].StartMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].EndMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].UnusedMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[9] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[10] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstNamePair := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
  end;
  CloseFile(EventFile);
  {$I+}
end;

procedure AllocateAndLoadTimedEvents;
var
  EventFile: Text;
  EventIndex: ShortInt;
  RowText: string;
begin
  {$I-}
  MAP.EventClockStorage := 0;
  GetMem(MAP.TimedEventTablePtr, TimedEventTableBytes);
  AssignFile(EventFile, MAP.GameDataDirectory + 'ereignis.dat');
  Reset(EventFile);
  for EventIndex := 0 to MAP.TimedEventCount - 1 do
  begin
    if not Eof(EventFile) then
      ReadLn(EventFile, RowText)
    else
      Halt(0);
    MAP.TimedEventTablePtr^[EventIndex].StartThreshold := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].LastStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].CompletionTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Amount := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].StartMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].EndMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].UnusedMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[9] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[10] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstNamePair := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
  end;
  CloseFile(EventFile);
  {$I+}
end;

procedure FreeTimedEventsTable;
begin
  FreeMem(MAP.TimedEventTablePtr, TimedEventTableBytes);
end;

procedure ReadTimedEventsState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.TimedEventTablePtr^, TimedEventTableBytes);
  BlockRead(StateFile, MAP.EventClockStorage, SizeOf(MAP.EventClockStorage));
  BlockRead(StateFile, MAP.AuctionDecisions.SavedOnlyEventWord, SizeOf(MAP.AuctionDecisions.SavedOnlyEventWord));
  BlockRead(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition));
  {$I+}
end;

procedure WriteTimedEventsState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.TimedEventTablePtr^, TimedEventTableBytes);
  BlockWrite(StateFile, MAP.EventClockStorage, SizeOf(MAP.EventClockStorage));
  BlockWrite(StateFile, MAP.AuctionDecisions.SavedOnlyEventWord, SizeOf(MAP.AuctionDecisions.SavedOnlyEventWord));
  BlockWrite(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition));
  {$I+}
end;
end.
