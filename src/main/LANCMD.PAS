unit LANCMD;

interface

procedure QueueMapTool;
procedure QueueConstructionLine;
procedure QueueFinanceAction(Button: Byte);
procedure QueueBuildingAction(Action: Byte; Position: LongInt);
function ApplyLanCommand(const Action: AnsiString): Boolean;

implementation

uses SysUtils, ANIM, AUKTION, BAUMENU, DATEN, DUMMY, GELDMENU, GFX, INFOBOXU, LANPLAY, MAP, SOUND, WAVEFX, WORLDOBJ;

type
  TCommand = packed record
    Operation: AnsiChar;
    Argument: Byte;
    X, Y, EndX, EndY: Byte;
  end;

const
  CommandSizeCheck = 1 div Ord(SizeOf(TCommand) = 6);

procedure QueueCommand(Operation: AnsiChar; Argument: Byte; X, Y, EndX, EndY: Integer);
var
  Packet: TCommand;
  Bytes: Integer;
  Encoded: AnsiString;
begin
  if not LANPLAY.GuestTurn then Exit;
  if not IsValidMapPoint(X, Y) or not IsValidMapPoint(EndX, EndY) then Exit;
  Packet.Operation := Operation;
  Packet.Argument := Argument;
  Packet.X := X;
  Packet.Y := Y;
  Packet.EndX := EndX;
  Packet.EndY := EndY;
  Bytes := SizeOf(Packet);
  while PByteArray(@Packet)^[Bytes - 1] = 0 do Dec(Bytes); { an operation is never zero }
  SetLength(Encoded, Bytes);
  Move(Packet, Encoded[1], Bytes);
  LANPLAY.SendAction(Encoded);
end;

procedure QueueMapTool;
var
  Point: TSignedMapPoint;
  Operation: AnsiChar;
  Argument: Byte;
  Selection: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
  Argument := 0;
  case MAP.ActiveMapToolMode of
    6, 7:
      begin
        if MAP.ActiveMapToolMode = 6 then Operation := 'R' else Operation := 'L';
        BAUMENU.ReadCursorMapCellAbovePointer(Point);
        if DATEN.MapFacing in [1, 2] then Dec(Point.X);
        if DATEN.MapFacing in [2, 3] then Dec(Point.Y);
      end;
    8:
      begin
        Operation := 'D';
        BAUMENU.ReadCursorMapCell(Point);
      end;
    9..15, 17..20:
      begin
        Operation := 'B';
        Argument := MAP.SelectedConstructionKindByte;
        BAUMENU.ReadCursorMapCell(Point);
      end;
    21:
      begin
        Operation := 'S';
        Argument := Selection.SelectedSabotageItem;
        BAUMENU.ReadCursorMapCell(Point);
      end;
    else Exit;
  end;
  QueueCommand(Operation, Argument, Point.X, Point.Y, 0, 0);
end;

procedure QueueConstructionLine;
begin
  if MAP.DragPreviewActiveFlag = 0 then Exit;
  BAUMENU.UpdateHoveredMapTile;
  QueueCommand('C', 0, MAP.DragPreviewStartX, MAP.DragPreviewStartY,
    MAP.HoveredTileX, MAP.HoveredTileY);
  MAP.DragPreviewActiveFlag := 0;
end;

procedure QueueFinanceAction(Button: Byte);
begin
  QueueCommand('F', Button, 0, 0, 0, 0);
end;

procedure QueueBuildingAction(Action: Byte; Position: LongInt);
var
  Point: TSignedMapPoint absolute Position;
begin
  QueueCommand('I', Action, Point.X, Point.Y, 0, 0);
end;

function CanSelectBuilding(Kind: Byte): Boolean;
var
  Menu: PBuildMenuState;
  Mode, Choice, Variant: Integer;
begin
  Result := False;
  if Kind >= 127 then Exit;
  Menu := PBuildMenuState(MAP.BuildMenuFormPtr);
  for Mode := 9 to 20 do
    if Mode <> 16 then
      for Choice := 0 to Menu^.ChoiceCounts^[Mode] - 1 do
        for Variant := 0 to 3 do
          if Menu^.ChoiceVariants^[Mode, Choice, Variant] = Kind then
          begin
            Result := True;
            Exit;
          end;
end;

procedure ShowTileCommandStatus(Status: Word);
begin
  if Status = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(Status);
end;

function ApplyLanCommand(const Action: AnsiString): Boolean;
var
  Packet: TCommand;
  Status: Word;
  Cost, Position: LongInt;
  LastPoint: TConstructionPoint;
begin
  Result := False;
  if (Action = '') or (Length(Action) > SizeOf(Packet)) then Exit;
  FillChar(Packet, SizeOf(Packet), 0);
  Move(Action[1], Packet, Length(Action));
  with Packet do
  begin
    if not IsValidMapPoint(X, Y) or not IsValidMapPoint(EndX, EndY) then Exit;
    Position := PackTile(X, Y);
    case Operation of
      'B':
        begin
          if not CanSelectBuilding(Argument) then Exit;
          Status := GFX.ValidateTilePlacement(X, Y, Argument, ActiveCompany, Cost);
          if Status = 0 then
          begin
            PlaySoundEffect(31);
            WORLDOBJ.PlaceConstruction(Position, Argument, ActiveCompany, 11, Cost);
          end
          else
            ShowTileCommandStatus(Status);
        end;
      'C':
        begin
          MAP.PointerInput.DragStartTerrainKind := DUMMY.ReadBoundedTerrainBaseKind(X, Y);
          WORLDOBJ.TryPlaceConstructionLine(Y, X, EndY, EndX, LastPoint, ActiveCompany);
        end;
      'D': WORLDOBJ.DemolishTileOrBuilding(Pointer(Position), ActiveCompany);
      'F':
        begin
          if not (Argument in [18..21, 23, 24]) then Exit;
          GELDMENU.ApplyLanFinanceAction(Argument);
        end;
      'I':
        begin
          if Argument > 3 then Exit;
          INFOBOXU.ApplyLanBuildingAction(Argument, Position);
        end;
      'L', 'R':
        begin
          if Operation = 'R' then Status := MAP.RaiseTerrainVertexWithCost(X, Y, ActiveCompany, Cost)
          else Status := MAP.LowerTerrainVertexWithCost(X, Y, ActiveCompany, Cost);
          if Status = 0 then
          begin
            WORLDOBJ.AdjustActorBalance(-Cost, ActiveCompany);
            GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
              PFinanceWindowStateView(MAP.FinanceMenuFormPtr), ActiveCompany);
            GELDMENU.RefreshFinanceTotalsIfVisible(PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
            ANIM.SpawnFloatingValueIndicator(Position, Cost);
            PlaySoundEffect(31);
          end
          else
            ShowTileCommandStatus(Status);
        end;
      'S':
        begin
          if Argument >= AUKTION.SabotageActionCount then Exit;
          SOUND.RequestSabotageAtTile(ActiveCompany, Argument, Y, X);
        end;
      else Exit;
    end;
  end;
  Result := True;
end;

end.
