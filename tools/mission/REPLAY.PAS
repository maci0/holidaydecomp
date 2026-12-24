unit REPLAY;
{ Test copies only: drives the game's timers itself, one tick at a time, plays REPLAY.TXT and dumps the saved game
  state after every tick. }
{$F+}
interface

procedure InstallReplay;

implementation

uses WINTYPES, WINPROCS, MESSAGES, SYSUTILS, CLASSES, CONTROLS, FORMS, EXTCTRLS, MOUSEPOS, STATEIO, ABRECHNE,
  {$IFDEF ENGLISH}SESSION, MAPTOOLS, TIMEEVNT, WAVEFX, MIDIPLAY, {$ELSE}SABOTAGE, BACKGROU, {$ENDIF}
  BAUMENU, SCHIRM, AUKTION, GFX, MONITOR, DARSTELL, DATMENU, DATEN, SCHLUSS,
  GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND, BAUEN, MAP, UEMAP2;

const
  SectionCount = 25;
  { The runner deletes the dumps it has read. The game waits for it when this many are left. }
  PendingDumps = 60;
  TickMilliseconds = 100; { the interval of the animation timer }
  DrivenTimerCount = 4;
  TicksPerMessage = 20; { Windows sends at most about 100 timer messages a second }

type
  TReplay = class
    Timer: TTimer;
    Driven: array[1..DrivenTimerCount] of TTimer; { the animation timer and those of the auction window }
    Events: array[1..DrivenTimerCount] of TNotifyEvent;
    Waited: array[1..DrivenTimerCount] of LongInt;
    Auctions, Ending: TForm;
    LeaveAuctions: Boolean;
    Tick, NextTick: LongInt;
    Script: Text;
    Finished: Boolean;
    procedure ReadStepTick;
    procedure PlayStep;
    procedure RunTimers;
    procedure Dump;
    procedure Fail(Error: Exception);
    procedure TimerTick(Sender: TObject);
    procedure DropRealInput(var Message: TMsg; var Handled: Boolean);
  end;

  TTrailer = record
    RandomSeed, Tick, PointerX, PointerY, Outcome: LongInt; { Outcome: 0 undecided, 1 won, 2 lost }
    Positions: array[1..SectionCount] of LongInt;
  end;

var
  Player: TReplay;

function FormOf(ClassText: string): TForm;
var
  I: Integer;
begin
  FormOf := nil;
  for I := 0 to Screen.FormCount - 1 do
    if CompareText(Screen.Forms[I].ClassName, ClassText) = 0 then FormOf := Screen.Forms[I];
end;

function DumpName(Tick: LongInt): string;
var
  Digits: string;
begin
  Digits := IntToStr(Tick);
  while Length(Digits) < 7 do Digits := '0' + Digits;
  DumpName := 'T' + Digits + '.BIN';
end;

{ A script line is a tick, a message, a form class and two numbers. The file ends with a tick alone. }
procedure TReplay.ReadStepTick;
begin
  Read(Script, NextTick);
end;

procedure TReplay.PlayStep;
var
  Verb, FormClass: string;
  Separator: Char;
  First, Second: LongInt;
  Form: TForm;
  Target: HWND;

  function Word1: string;
  var
    Text: string;
  begin
    Text := '';
    Read(Script, Separator);
    while Separator <> ' ' do
    begin
      Text := Text + Separator;
      Read(Script, Separator);
    end;
    Word1 := Text;
  end;

begin
  Read(Script, Separator);
  if Separator <> ' ' then
  begin
    Finished := True;
    Exit;
  end;
  Verb := Word1;
  FormClass := Word1;
  ReadLn(Script, First, Second);
  Form := FormOf(FormClass);
  if Form = nil then Halt(2);
  Target := Form.Handle;
  if (Verb <> 'key') and (Verb <> 'random') and (Verb <> 'center') and (Verb <> 'leave') then
  begin
    Scripted.X := First;
    Scripted.Y := Second;
    ClientToScreen(Target, Scripted);
  end;
  if Verb = 'move' then SendMessage(Target, WM_MOUSEMOVE, 0, First + Second * 65536)
  else if Verb = 'down' then SendMessage(Target, WM_LBUTTONDOWN, MK_LBUTTON, First + Second * 65536)
  else if Verb = 'drag' then SendMessage(Target, WM_MOUSEMOVE, MK_LBUTTON, First + Second * 65536)
  else if Verb = 'up' then SendMessage(Target, WM_LBUTTONUP, 0, First + Second * 65536)
  else if Verb = 'key' then
  begin
    SendMessage(Target, WM_KEYDOWN, First, 1);
    SendMessage(Target, WM_KEYUP, First, 1);
  end
  else if Verb = 'random' then RandSeed := First
  else if Verb = 'center' then SCHIRM.RecenterMainMapViewport(First, Second, Form)
  else if Verb = 'leave' then LeaveAuctions := First <> 0
  else Halt(3);
  ReadStepTick;
end;

procedure TReplay.RunTimers;
var
  I: Integer;
begin
  for I := 1 to DrivenTimerCount do
    if not Driven[I].Enabled then Waited[I] := 0
    else
    begin
      Inc(Waited[I], TickMilliseconds);
      if Waited[I] >= LongInt(Driven[I].Interval) then
      begin
        Waited[I] := 0;
        Events[I](Driven[I]);
      end;
    end;
end;

{ The sections and their order are those of MONITOR.SaveGameToFile. }
procedure TReplay.Dump;
var
  StateFile: file;
  Trailer: TTrailer;
  Section: Integer;

  procedure Mark;
  begin
    Inc(Section);
    Trailer.Positions[Section] := FilePos(StateFile);
  end;

begin
  while FileExists(DumpName(Tick - PendingDumps)) do;
  Section := 0;
  Trailer.RandomSeed := RandSeed;
  Trailer.Tick := Tick;
  Trailer.PointerX := Scripted.X;
  Trailer.PointerY := Scripted.Y;
  Trailer.Outcome := 0;
  if Ending.Visible then Trailer.Outcome := 2 - Ord(DATEN.EndingFinanceColorState[1] <> 0);
  AssignFile(StateFile, 'STATE.TMP');
  Rewrite(StateFile, 1);
  STATEIO.WriteCoreGameState(StateFile); Mark;
  SCHLUSS.WriteRegionState(StateFile); Mark;
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.WriteEconomyAndWindowStates(StateFile); Mark;
  ABRECHNE.WriteAccountingStateToFile(StateFile); Mark;
  ANIM.WriteAnimationState(StateFile); Mark;
  AUKTION.WriteAuctionState(StateFile); Mark;
  BAUMENU.WriteBuildMenuState(StateFile, BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^)); Mark;
  {$IFDEF ENGLISH}MAPTOOLS{$ELSE}SABOTAGE{$ENDIF}.WriteStateHook(StateFile); Mark;
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.WriteModeButtonStates(StateFile); Mark;
  BAUEN.WriteBuildState(StateFile); Mark;
  DARSTELL.WriteRenderState(StateFile); Mark;
  DATMENU.WriteStateHook(StateFile); Mark;
  {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.WriteTimedEventsState(StateFile); Mark;
  GELDMENU.WriteFinanceWindowState(StateFile, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^); Mark;
  GFX.WriteGameCalendar(StateFile); Mark;
  BAUMENU.WriteCursorState(StateFile); Mark;
  {$IFDEF ENGLISH}MIDIPLAY{$ELSE}BAUMENU{$ENDIF}.WriteStateHook(StateFile); Mark;
  MONITOR.WriteNewsMonitorState(StateFile); Mark;
  {$IFDEF ENGLISH}SESSION{$ELSE}BACKGROU{$ENDIF}.WriteStateHook(StateFile); Mark;
  SCHIRM.WriteMainWindowState(StateFile, SCHIRM.PMainWindowStateView(MAP.MainScreenFormPtr)^); Mark;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.WriteStateHook(StateFile); Mark;
  WORLDOBJ.WriteFinanceAndStatisticsState(StateFile); Mark;
  UBERMENU.WriteConstructionDragState(StateFile); Mark;
  UEMAP2.WriteOverviewWindowState(StateFile, POverviewWindowView(MAP.OverviewMapFormPtr)^); Mark;
  SOUND.WriteSabotageAndBuildingEventState(StateFile); Mark;
  BlockWrite(StateFile, Trailer, SizeOf(Trailer));
  CloseFile(StateFile);
  RenameFile('STATE.TMP', DumpName(Tick));
end;

{ A tick that was cut short leaves no dump, so say why. }
procedure TReplay.Fail(Error: Exception);
var
  Report: Text;
begin
  AssignFile(Report, 'ERROR.TXT');
  Rewrite(Report);
  WriteLn(Report, 'tick ', Tick, ': ', Error.ClassName, ': ', Error.Message);
  CloseFile(Report);
  Halt(4);
end;

procedure TReplay.TimerTick(Sender: TObject);
var
  I: Integer;
begin
  if Finished or (Tick = 0) and not Driven[1].Enabled then Exit;
  { A tick that runs longer than the interval must not nest another one: that would depend on the machine. }
  Timer.OnTimer := nil;
  try
    for I := 1 to TicksPerMessage do
      if not Finished then
      begin
        Inc(Tick);
        if ScriptedTime < Tick * TickMilliseconds then ScriptedTime := Tick * TickMilliseconds;
        try
          while not Finished and (NextTick = Tick) do PlayStep;
          if LeaveAuctions and Auctions.Visible then SendMessage(Auctions.Handle, WM_KEYDOWN, VK_ESCAPE, 1);
          RunTimers;
          Dump;
        except
          on Error: Exception do Fail(Error);
        end;
      end;
  finally
    Timer.OnTimer := TimerTick;
  end;
end;

{ Only posted messages come here. The script's own are sent. }
procedure TReplay.DropRealInput(var Message: TMsg; var Handled: Boolean);
begin
  Handled := (Tick > 0) and
    ((Message.Message >= WM_MOUSEFIRST) and (Message.Message <= WM_MOUSELAST) or
      (Message.Message >= WM_KEYFIRST) and (Message.Message <= WM_KEYLAST));
end;

procedure InstallReplay;
var
  I: Integer;
begin
  Player := TReplay.Create;
  Player.Auctions := FormOf('TAuktionsform');
  Player.Ending := FormOf('TSchlussform');
  Player.Driven[1] := THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer;
  for I := 1 to 3 do Player.Driven[I + 1] := Player.Auctions.FindComponent('Timer' + IntToStr(I)) as TTimer;
  { Without a handler they send no messages. The game still switches them on and off. }
  for I := 1 to DrivenTimerCount do
  begin
    Player.Events[I] := Player.Driven[I].OnTimer;
    Player.Driven[I].OnTimer := nil;
  end;
  Player.Timer := TTimer.Create(Application);
  Player.Timer.Interval := 1;
  Player.Timer.OnTimer := Player.TimerTick;
  Application.OnMessage := Player.DropRealInput;
  AssignFile(Player.Script, 'REPLAY.TXT');
  Reset(Player.Script);
  Player.ReadStepTick;
end;

end.
