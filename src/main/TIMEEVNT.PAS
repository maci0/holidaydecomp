unit TIMEEVNT;
{$F+}
interface
procedure ArmTimedEvent(A0: Word; A1, A2, A3, A4: LongInt; A5, A6: Word);
procedure AdvanceTimedEvents;
procedure LoadTimedEventsFromFile(A0: string);
procedure AllocateAndLoadTimedEvents;
procedure FreeTimedEventsTable;
procedure ReadTimedEventsState(var A0: file);
procedure WriteTimedEventsState(var A0: file);

implementation
{$IFDEF ENGLISH}
{$IFDEF ENGLISH}
uses MPLAYER, CONTROLS, FORMS, SYSUTILS, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM,
  ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL,
  START, LADEN, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, ANIM, SOUND, MAP, UEMAP2,
  SEG24;
{$ELSE}
uses MPlayer, Controls, Forms, SysUtils, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE,
  AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, OPTIONEN,
  HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, MAP, UEMAP2,
  SEG24;
{$ENDIF}

{$ELSE}
uses DATEN, MPlayer, Controls, Forms, SysUtils, SEG24, BACKGROU, DUMMY, ABRECHNE, BAUMENU, SCHIRM,
  ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, MAP,
  UEMAP2;
{$ENDIF}
procedure ArmTimedEvent(A0: Word; A1, A2, A3, A4: LongInt; A5, A6: Word);
type
  TRecord2 = packed record
    State: LongInt;
    Pad04: array[0..15] of Byte;
    Value14: LongInt;
    Pad18: array[0..19] of Byte;
    Value2C, Value30: LongInt;
  end;
  TRecordTable2 = array[0..40] of TRecord2;
  PRecordTable2 = ^TRecordTable2;
  PPointer2 = ^Pointer;
  PLong2 = ^LongInt;
begin
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].State := $3FFFC;
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].Value14 := A3;
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].Value2C := A1;
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].Value30 := PLong2(@A6)^;
end;

procedure AdvanceTimedEvents;
type
 PLongValue = ^LongInt;PIntegerValue = ^Integer;
 TEventWordPair = packed record Lo , Hi:Word;end;
 TTimedEventRecord = packed record
  Token , StartTime , EndTime , State , Limit:LongInt;
  Data , StartMessage , EndMessage , Unknown20:TEventWordPair;
  Sound:Byte;Pad25:array[0..2]of Byte;Kind , Unknown2A , W2C , Unknown2E:Word;
  Position:TEventWordPair;
 end;
 TTimedEventTable = array[0..40]of TTimedEventRecord;PTimedEventTable = ^TTimedEventTable;
var Index:ShortInt;Position:TEventWordPair;
 Events: PTimedEventTable absolute MAP.Pad6536;
 CurrentTick: LongInt absolute MAP.G653A;
begin
 Inc(CurrentTick);
 for Index := 0 to 40 do
  if Events^[Index].State = 0 then
  begin
   if (Events^[Index].StartTime <= CurrentTick) and
      (Events^[Index].EndTime >= CurrentTick)then
    if DUMMY.RandomRollBelowThreshold(Events^[Index].Token) = True then
    begin
     Events^[Index].Token := 0;
     PLongValue(@Position)^ := PLongValue(@MAP.ViewportOriginX)^;
     case Events^[Index].Kind of
      0:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].W2C , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      end;
      1:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].W2C , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       Events^[Index].State := 1;
      end;
      2:if D0054[$11] <> 0 then
       begin
        Events^[Index].State := 1;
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
   Events^[Index].W2C , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       end;
      3:begin
       Position := Events^[Index].Position;
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].W2C , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       Events^[Index].State := 1;
      end;
      4:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].W2C , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
      end;
      5:begin
       Position := Events^[Index].Position;
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].W2C , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , True);
       Events^[Index].State := 1;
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
   Inc(Events^[Index].State);
   if Events^[Index].State = Events^[Index].Limit then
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
      Events^[Index].State := 0;
     end;
     5:begin
      AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      Events^[Index].State := 0;
     end;
    end;
  end;
end;

procedure LoadTimedEventsFromFile;
type
 TRecord2=packed record Values:array[0..12]of LongInt;end;
 TRecordTable2=array[0..40]of TRecord2;
 PRecordTable2=^TRecordTable2;
 PPointer2=^Pointer;
var F:Text;I:ShortInt;S:string;
begin
 {$I-}
 AssignFile(F,A0);
 Reset(F);
 for I:=0 to 40 do
 begin
  if not Eof(F) then ReadLn(F,S) else Halt(0);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[0]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[1]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[2]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[3]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[4]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[5]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[6]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[7]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[8]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[9]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[10]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[11]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
 end;
 CloseFile(F);
 {$I+}
end;

procedure AllocateAndLoadTimedEvents;
type
 TRecord2=packed record Values:array[0..12]of LongInt;end;
 TRecordTable2=array[0..40]of TRecord2;
 PRecordTable2=^TRecordTable2;
 PPointer2=^Pointer;
 PString2=^string;
var F:Text;I:ShortInt;S:string;
begin
 {$I-}
 MAP.G653A:=nil;
 GetMem(PPointer2(@MAP.Pad6536)^,$854);
 AssignFile(F,PString2(@MAP.G4DE2)^+'ereignis.dat');
 Reset(F);
 for I:=0 to 40 do
 begin
  if not Eof(F) then ReadLn(F,S) else Halt(0);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[0]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[1]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[2]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[3]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[4]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[5]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[6]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[7]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[8]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[9]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[10]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[11]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
 end;
 CloseFile(F);
 {$I+}
end;

procedure FreeTimedEventsTable;
type
  PPointer2 = ^Pointer;
begin
  FreeMem(PPointer2(@MAP.Pad6536)^, $854);
end;

procedure ReadTimedEventsState(var A0: file);
type
  PPointer2 = ^Pointer;
begin
  {$I-}
  BlockRead(A0, PPointer2(@MAP.Pad6536)^^, $854);
  BlockRead(A0, MAP.G653A, 4);
  BlockRead(A0, MAP.Pad653E[0], 2);
  BlockRead(A0, MAP.Pad653E[2], 4);
  {$I+}
end;

procedure WriteTimedEventsState(var A0: file);
type
  PPointer2 = ^Pointer;
begin
  {$I-}
  BlockWrite(A0, PPointer2(@MAP.Pad6536)^^, $854);
  BlockWrite(A0, MAP.G653A, 4);
  BlockWrite(A0, MAP.Pad653E[0], 2);
  BlockWrite(A0, MAP.Pad653E[2], 4);
  {$I+}
end;
end.
