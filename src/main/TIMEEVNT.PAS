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
{$IFDEF EXPANDED}
uses MPlayer, Controls, Forms, SysUtils, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM,
  ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL,
  START, LADEN, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND, MAP,
  UEMAP2, UIBASE;
{$ELSE}
uses MPlayer, Controls, Forms, SysUtils, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE,
  AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, OPTIONEN,
  HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, MAP, UEMAP2,
  UIBASE;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00050002 }
{ ADDRESS: ERWEITERT 0x00050002 }
{ ADDRESS: MAIN 0x00023006 }
procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, Amount, Unused4: LongInt; PositionY, PositionX: Word);
begin
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].StartThreshold := ArmedStartThreshold;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].Amount := Amount;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].FirstNamePair := FirstNamePair;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].PackedPosition :=
    {$IFDEF WIN32}GFX.PackTile(PositionX, PositionY){$ELSE}MAP.PLongIntValue(@PositionX)^{$ENDIF};
end;

{ ADDRESS: ENGLISH 0x00050080 }
{ ADDRESS: ERWEITERT 0x00050080 }
{ ADDRESS: MAIN 0x00023084 }
procedure AdvanceTimedEvents;
var
  EventIndex: ShortInt;
  Position: MAP.TTimedEventWordPair;
begin
{$IFDEF PLUS}
  if LanMatch then Exit;
{$ENDIF}
  Inc(MAP.EventClockStorage);
  for EventIndex := 0 to MAP.TimedEventCount - 1 do
    if MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks = 0 then
    begin
      if (MAP.TimedEventTablePtr^[EventIndex].FirstStartTick <= MAP.EventClockStorage) and
        (MAP.TimedEventTablePtr^[EventIndex].LastStartTick >= MAP.EventClockStorage) then
        if DUMMY.RandomRollBelowThreshold(MAP.TimedEventTablePtr^[EventIndex].StartThreshold) = True then
        begin
          MAP.TimedEventTablePtr^[EventIndex].StartThreshold := 0;
          Position.Value := MAP.PackedViewportOrigin;
          case MAP.TimedEventTablePtr^[EventIndex].Kind of
            TimedEventImmediateAuction:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[EventIndex].FirstNameIndex, 0, MAP.TimedEventTablePtr^[EventIndex].Amount,
                  0, Position.Value, False);
                AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Value,
                  MAP.TimedEventTablePtr^[EventIndex].Amount);
              end;
            TimedEventDelayedAuction:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[EventIndex].FirstNameIndex, 0, MAP.TimedEventTablePtr^[EventIndex].Amount,
                  0, Position.Value, False);
                MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := 1;
              end;
            TimedEventDisaster:
              if GameFeatureFlags[FeatureDisasters] <> 0 then
              begin
                MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := 1;
                case MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo of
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
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[EventIndex].FirstNameIndex, 0, MAP.TimedEventTablePtr^[EventIndex].Amount,
                  0, Position.Value, False);
              end;
            TimedEventRepeatingAuction:
              begin
                Position := MAP.TimedEventTablePtr^[EventIndex].Position;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[EventIndex].FirstNameIndex, 0, MAP.TimedEventTablePtr^[EventIndex].Amount,
                  0, Position.Value, False);
                MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := 1;
              end;
            TimedEventNewsOnly:
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo,
                MAP.TimedEventTablePtr^[EventIndex].FirstNameIndex, 0, MAP.TimedEventTablePtr^[EventIndex].Amount,
                0, Position.Value, False);
            TimedEventRepeatingUrgentAuction:
              begin
                Position := MAP.TimedEventTablePtr^[EventIndex].Position;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[EventIndex].FirstNameIndex, 0, MAP.TimedEventTablePtr^[EventIndex].Amount,
                  0, Position.Value, True);
                MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := 1;
              end;
            TimedEventUnlockBuilding:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo, 0, 0, 0,
                  0, Position.Value, False);
                SOUND.DispatchBuildingChoiceForActor(MAP.TimedEventTablePtr^[EventIndex].BuildingKind, 0);
              end;
          end;
        end;
    end
    else
    begin
      Inc(MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks);
      if MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks = MAP.TimedEventTablePtr^[EventIndex].CompletionTick then
        case MAP.TimedEventTablePtr^[EventIndex].Kind of
          TimedEventDelayedAuction:
            begin
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].EndMessage.Lo, 0, 0, 0,
                0, MAP.PackedViewportOrigin, False);
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[EventIndex].EndMessage.Value,
                MAP.TimedEventTablePtr^[EventIndex].Amount);
            end;
          TimedEventDisaster:
            if (TerrainEventFlags.StormSurgeActive <> 0) or
              (TerrainEventFlags.EarthquakeActive <> 0) or
              (TerrainEventFlags.OilSpillActive <> 0) then
            begin
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[EventIndex].EndMessage.Lo, 0, 0, 0,
                0, MAP.PackedViewportOrigin, False);
              case MAP.TimedEventTablePtr^[EventIndex].StartMessage.Lo of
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
          TimedEventRepeatingAuction:
            begin
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Value,
                MAP.TimedEventTablePtr^[EventIndex].Amount);
              MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := 0;
            end;
          TimedEventRepeatingUrgentAuction:
            begin
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[EventIndex].StartMessage.Value,
                MAP.TimedEventTablePtr^[EventIndex].Amount);
              MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := 0;
            end;
        end;
    end;
end;

{ ADDRESS: ENGLISH 0x000506f4 }
{ ADDRESS: ERWEITERT 0x000506f4 }
{ ADDRESS: MAIN 0x000236f8 }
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
    MAP.TimedEventTablePtr^[EventIndex].BuildingKindValue := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].KindValue := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstNamePair := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
  end;
  CloseFile(EventFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00050ab0 }
{ ADDRESS: ERWEITERT 0x00050ab0 }
{ ADDRESS: MAIN 0x00023ab4 }
procedure AllocateAndLoadTimedEvents;
var
  EventFile: Text;
  EventIndex: ShortInt;
  RowText: string;
begin
  {$I-}
  MAP.EventClockStorage := 0;
  GetMem(MAP.TimedEventTablePtr, MAP.TimedEventTableBytes);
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
    MAP.TimedEventTablePtr^[EventIndex].BuildingKindValue := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].KindValue := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstNamePair := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
  end;
  CloseFile(EventFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00050e71 }
{ ADDRESS: ERWEITERT 0x00050e71 }
{ ADDRESS: MAIN 0x00023e75 }
procedure FreeTimedEventsTable;
begin
  FreeMem(MAP.TimedEventTablePtr, MAP.TimedEventTableBytes);
end;

{ ADDRESS: ENGLISH 0x00050e86 }
{ ADDRESS: ERWEITERT 0x00050e86 }
{ ADDRESS: MAIN 0x00023e8a }
procedure ReadTimedEventsState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.TimedEventTablePtr^, MAP.TimedEventTableBytes);
  BlockRead(StateFile, MAP.EventClockStorage, SizeOf(MAP.EventClockStorage));
  BlockRead(StateFile, MAP.AuctionDecisions.SavedOnlyEventWord, SizeOf(MAP.AuctionDecisions.SavedOnlyEventWord));
  BlockRead(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition));
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00050ee3 }
{ ADDRESS: ERWEITERT 0x00050ee3 }
{ ADDRESS: MAIN 0x00023ee7 }
procedure WriteTimedEventsState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.TimedEventTablePtr^, MAP.TimedEventTableBytes);
  BlockWrite(StateFile, MAP.EventClockStorage, SizeOf(MAP.EventClockStorage));
  BlockWrite(StateFile, MAP.AuctionDecisions.SavedOnlyEventWord, SizeOf(MAP.AuctionDecisions.SavedOnlyEventWord));
  BlockWrite(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition));
  {$I+}
end;
end.
