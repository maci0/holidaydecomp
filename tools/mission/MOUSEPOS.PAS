unit MOUSEPOS;
{ Test copies only: the pointer position and the clock of the replay, read where the game asks Windows for the real ones.
  Moving the real pointer is not repeatable: Windows can still report an older position after SetCursorPos. }
{$F+}
interface

uses WINTYPES;

var
  Scripted: TPoint;
  ScriptedTime: LongInt;

procedure GetScripted(var Position: TPoint);
function GetScriptedTime: LongInt;

implementation

procedure GetScripted(var Position: TPoint);
begin
  Position := Scripted;
end;

{ One millisecond passes with every question: AUKTION.RaiseAuctionBid asks until 25 have passed. }
function GetScriptedTime: LongInt;
begin
  Inc(ScriptedTime);
  GetScriptedTime := ScriptedTime;
end;

begin
  Scripted.X := 320; { on the title bar }
  Scripted.Y := 0;
end.
