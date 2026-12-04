unit TIMEEVNT;
{$F+}
interface
procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, EventData, Unused4: LongInt; PositionY, PositionX: Word);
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
  START, LADEN, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, ANIM, SOUND, MAP, UEMAP2,
  SEG24;
{$ELSE}
uses DATEN, MPlayer, Controls, Forms, SysUtils, SEG24, BACKGROU, DUMMY, ABRECHNE, BAUMENU, SCHIRM,
  ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, MAP,
  UEMAP2;
{$ENDIF}
procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, EventData, Unused4: LongInt; PositionY, PositionX:
  Word);
type
  TArmedEventView = packed record
    ElapsedTicks: LongInt;
    Pad04: array[0..15] of Byte;
    Data: LongInt;
    Pad18: array[0..19] of Byte;
    NameWordPair, PackedPosition: LongInt;
  end;
  TArmedEventTable = array[0..40] of TArmedEventView;
  PArmedEventTable = ^TArmedEventTable;
  PEventTableSlot = ^Pointer;
  PPackedPosition = ^LongInt;
const ArmedElapsedTicks = $3FFFC;
begin
  PArmedEventTable(PEventTableSlot(@MAP.Pad6536)^)^[ShortInt(EventIndex)].ElapsedTicks := ArmedElapsedTicks;
  PArmedEventTable(PEventTableSlot(@MAP.Pad6536)^)^[ShortInt(EventIndex)].Data := EventData;
  PArmedEventTable(PEventTableSlot(@MAP.Pad6536)^)^[ShortInt(EventIndex)].NameWordPair := FirstNamePair;
  PArmedEventTable(PEventTableSlot(@MAP.Pad6536)^)^[ShortInt(EventIndex)].PackedPosition := PPackedPosition(@PositionX)^;
end;

procedure AdvanceTimedEvents;
type
 PLongValue = ^LongInt;PIntegerValue = ^Integer;
 TEventWordPair = packed record Lo , Hi:Word;end;
 TTimedEventRecord = packed record
  StartThreshold , FirstStartTick , LastStartTick , ElapsedTicks , CompletionTick:LongInt;
  Data , StartMessage , EndMessage , Unknown20:TEventWordPair;
  Sound:Byte;Pad25:array[0..2]of Byte;Kind , Unknown2A , FirstNameIndex , Unknown2E:Word;
  Position:TEventWordPair;
 end;
 TTimedEventTable = array[0..40]of TTimedEventRecord;PTimedEventTable = ^TTimedEventTable;
var Index:ShortInt;Position:TEventWordPair;
 Events: PTimedEventTable absolute MAP.Pad6536;
 CurrentTick: LongInt absolute MAP.EventClockStorage;
begin
 Inc(CurrentTick);
 for Index := 0 to 40 do
  if Events^[Index].ElapsedTicks = 0 then
  begin
   if (Events^[Index].FirstStartTick <= CurrentTick) and
      (Events^[Index].LastStartTick >= CurrentTick)then
    if DUMMY.RandomRollBelowThreshold(Events^[Index].StartThreshold) = True then
    begin
     Events^[Index].StartThreshold := 0;
     PLongValue(@Position)^ := PLongValue(@MAP.ViewportOriginX)^;
     case Events^[Index].Kind of
      0:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      end;
      1:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       Events^[Index].ElapsedTicks := 1;
      end;
      2:if D0054[$11] <> 0 then
       begin
        Events^[Index].ElapsedTicks := 1;
        case Events^[Index].StartMessage.Lo of
         $2B:begin
          D0086[0] := 1;
          SOUND.ApplyLowTerrainDamage;
          SCHIRM.RedrawMainMap(@MAP.MainScreenFormPtr^);
         end;
         6:begin
          D0086[1] := 1;
          SOUND.InitializeRandomTileDamageEvent;
          PIntegerValue(@MAP.Pad653E[2])^ := TForm(MAP.MainScreenFormPtr).Left;
          PIntegerValue(@MAP.Pad653E[4])^ := TForm(MAP.MainScreenFormPtr).Top;
         end;
         5:begin
          D0086[2] := 1;
          SOUND.BeginKind43To45AreaEffect(Position);
         end;
        end;
        MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       end;
      3:begin
       Position := Events^[Index].Position;
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       Events^[Index].ElapsedTicks := 1;
      end;
      4:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
      end;
      5:begin
       Position := Events^[Index].Position;
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , True);
       Events^[Index].ElapsedTicks := 1;
      end;
      6:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo , 0 , 0 , 0 ,
   0 , LongInt(Position) , False);
       SOUND.DispatchBuildingChoiceForActor(Events^[Index].Sound , 0);
      end;
     end;
    end;
  end
  else
  begin
   Inc(Events^[Index].ElapsedTicks);
   if Events^[Index].ElapsedTicks = Events^[Index].CompletionTick then
    case Events^[Index].Kind of
     1:begin
      MONITOR.QueueNewsMessage(Events^[Index].EndMessage.Lo , 0 , 0 , 0 ,
   0 , PLongValue(@MAP.ViewportOriginX)^ , False);
      AUKTION.ScheduleAuction(LongInt(Events^[Index].EndMessage),
   LongInt(Events^[Index].Data));
     end;
     2:if(D0086[0] <> 0) or(D0086[1] <> 0) or(D0086[2] <> 0)then
      begin
       MONITOR.QueueNewsMessage(Events^[Index].EndMessage.Lo , 0 , 0 , 0 ,
   0 , PLongValue(@MAP.ViewportOriginX)^ , False);
       case Events^[Index].StartMessage.Lo of
        $2B:begin
         D0086[0] := 0;
         SOUND.CreditLowTerrainDamageCompensation;
         SCHIRM.RedrawMainMap(@MAP.MainScreenFormPtr^);
        end;
        6:begin
         D0086[1] := 0;
         SOUND.CreditRandomTileDamageCompensation;
         TForm(MAP.MainScreenFormPtr).Left := PIntegerValue(@MAP.Pad653E[2])^;
         TForm(MAP.MainScreenFormPtr).Top := PIntegerValue(@MAP.Pad653E[4])^;
         TForm(MAP.MonitorFormPtr).Top := Integer(MAP.NewsWindowTop);
         TForm(MAP.MonitorFormPtr).Left := Integer(MAP.NewsWindowLeft);
        end;
        5:begin
         D0086[2] := 0;
         SOUND.FinishKind43To45AreaEffect;
        end;
       end;
      end;
     3:begin
      AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      Events^[Index].ElapsedTicks := 0;
     end;
     5:begin
      AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      Events^[Index].ElapsedTicks := 0;
     end;
    end;
  end;
end;

procedure LoadTimedEventsFromFile;
type
 TEventTextRow=packed record Values:array[0..12]of LongInt;end;
 TEventTextRows=array[0..40]of TEventTextRow;
 PEventTextRows=^TEventTextRows;
 PEventTableSlot=^Pointer;
const EventTextFieldWidth = 10;
var EventFile:Text;EventIndex:ShortInt;RowText:string;
begin
 {$I-}
 AssignFile(EventFile,FilePath);
 Reset(EventFile);
 for EventIndex:=0 to 40 do
 begin
  if not Eof(EventFile) then ReadLn(EventFile,RowText) else Halt(0);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[0]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[1]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[2]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[3]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[4]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[5]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[6]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[7]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[8]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[9]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[10]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[11]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
 end;
 CloseFile(EventFile);
 {$I+}
end;

procedure AllocateAndLoadTimedEvents;
type
 TEventTextRow=packed record Values:array[0..12]of LongInt;end;
 TEventTextRows=array[0..40]of TEventTextRow;
 PEventTextRows=^TEventTextRows;
 PEventTableSlot=^Pointer;
 PString2=^string;
const EventTextFieldWidth = 10; TimedEventTableBytes = $854;
var EventFile:Text;EventIndex:ShortInt;RowText:string;
begin
 {$I-}
 MAP.EventClockStorage:=nil;
 GetMem(PEventTableSlot(@MAP.Pad6536)^,TimedEventTableBytes);
 AssignFile(EventFile,MAP.GameDataDirectory+'ereignis.dat');
 Reset(EventFile);
 for EventIndex:=0 to 40 do
 begin
  if not Eof(EventFile) then ReadLn(EventFile,RowText) else Halt(0);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[0]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[1]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[2]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[3]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[4]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[5]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[6]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[7]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[8]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[9]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[10]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(PEventTableSlot(@MAP.Pad6536)^)^[EventIndex].Values[11]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
 end;
 CloseFile(EventFile);
 {$I+}
end;

procedure FreeTimedEventsTable;
type
  PEventTableSlot = ^Pointer;
const TimedEventTableBytes = $854;
begin
  FreeMem(PEventTableSlot(@MAP.Pad6536)^, TimedEventTableBytes);
end;

procedure ReadTimedEventsState(var StateFile: file);
type
  PEventTableSlot = ^Pointer;
const TimedEventTableBytes = $854;
begin
  {$I-}
  BlockRead(StateFile, PEventTableSlot(@MAP.Pad6536)^^, TimedEventTableBytes);
  BlockRead(StateFile, MAP.EventClockStorage, 4);
  BlockRead(StateFile, MAP.Pad653E[0], 2);
  BlockRead(StateFile, MAP.Pad653E[2], 4);
  {$I+}
end;

procedure WriteTimedEventsState(var StateFile: file);
type
  PEventTableSlot = ^Pointer;
const TimedEventTableBytes = $854;
begin
  {$I-}
  BlockWrite(StateFile, PEventTableSlot(@MAP.Pad6536)^^, TimedEventTableBytes);
  BlockWrite(StateFile, MAP.EventClockStorage, 4);
  BlockWrite(StateFile, MAP.Pad653E[0], 2);
  BlockWrite(StateFile, MAP.Pad653E[2], 4);
  {$I+}
end;
end.
