unit LANCMD;

{ What a LAN guest's player does: it shows at once in the guest's game, and the host's does the same. }
interface
uses LANPLAY;

const
  BuildingActionRepair = 0;
  BuildingActionDecreasePrice = 1;
  BuildingActionIncreasePrice = 2;
  BuildingActionSpeedup = 3;

procedure QueueMapTool;
procedure QueueConstructionLine;
procedure QueueFinanceAction(Button: Byte);
procedure QueueBuildingAction(Action: Byte; Position: LongInt);
{ False if it makes no sense. Refused if the player gets a message instead. Number makes both games draw the same random
  numbers. }
function ApplyLanCommand(const Data: AnsiString; Number: Integer; var Refused: Boolean): Boolean;
{ Does once more what the host's world does not show yet, without sounds, messages and dust. }
procedure RepeatLanCommands(const Actions: array of TLanAction);

implementation

uses Windows, SysUtils, ANIM, AUKTION, BAUMENU, DATEN, DUMMY, GELDMENU, GFX, INFOBOXU, LANCODE, LANWORLD, MAP, MAPCURS,
  SOUND, WAVEFX, WORLDOBJ;

type
  TCommand = packed record
    Operation: AnsiChar;
    Argument: Byte;
    X, Y, EndX, EndY: Byte;
  end;

const
  OpBuild = 'B';
  OpConstructionLine = 'C';
  OpDemolish = 'D';
  OpFinance = 'F';
  OpBuildingAction = 'I';
  OpLowerTerrain = 'L';
  OpRaiseTerrain = 'R';
  OpSabotage = 'S'; { the guest's game does not know what comes of it }
  DustMargin = 5; { ticks }
  CommandSizeCheck = 1 div Ord(SizeOf(TCommand) = 6);

{ Buildings that the menu offers. A company builds some kinds once: they leave its own player's menu then, and the host cannot
  see the guest's. }
function CanSelectBuilding(Kind: Byte): Boolean;
var
  Menu: TBaumenue;
  Mode, Choice, Variant: Integer;
begin
  Result := False;
  if Kind >= GFX.BuildingKindCount then Exit;
  Menu := TBaumenue(MAP.BuildMenuFormPtr);
  for Mode := MAP.MapToolFirstBuild to MAP.MapToolLastBuild do
    if Mode <> MAP.MapToolConstructionLine then
      for Choice := 0 to Menu.ChoiceCounts^[Mode] - 1 do
        for Variant := 0 to 3 do
          if Menu.ChoiceVariants^[Mode, Choice, Variant] = Kind then
          begin
            Result := True;
            Exit;
          end;
end;

{ A guest's game sends nothing else. }
function MakesSense(const Command: TCommand): Boolean;
begin
  with Command do
  begin
    Result := IsValidMapPoint(X, Y) and IsValidMapPoint(EndX, EndY);
    if Result then
      case Operation of
        OpBuild: Result := CanSelectBuilding(Argument) or (Argument < GFX.BuildingKindCount) and
          (GFX.PPlacementTileRuleTable(BuildingAttributesPtr)^[Argument].BuildChoiceExclusionCode = 1);
        OpConstructionLine, OpDemolish, OpLowerTerrain, OpRaiseTerrain: ;
        OpFinance: Result := Argument in [FinanceItemNextRenovation..FinanceItemMoreAdvertising, FinanceItemTakeLoan, FinanceItemRepayLoan];
        OpBuildingAction: Result := Argument in [BuildingActionRepair..BuildingActionSpeedup];
        OpSabotage: Result := Argument < AUKTION.SabotageActionCount;
      else
        Result := False;
      end;
  end;
end;

{ The host's game gets it before this one takes the time to carry it out. }
procedure QueueCommand(Operation: AnsiChar; Argument: Byte; X, Y, EndX, EndY: Integer);
var
  Packet: TCommand;
  Bytes, Number: Integer;
  Encoded: AnsiString;
  Refused: Boolean;
  Info: TInfobox2;
begin
  if not IsValidMapPoint(X, Y) or not IsValidMapPoint(EndX, EndY) then Exit;
  Packet.Operation := Operation;
  Packet.Argument := Argument;
  Packet.X := X;
  Packet.Y := Y;
  Packet.EndX := EndX;
  Packet.EndY := EndY;
  if not MakesSense(Packet) then Exit;
  Bytes := SizeOf(Packet);
  while PByteArray(@Packet)^[Bytes - 1] = 0 do Dec(Bytes); { an operation is never zero }
  SetLength(Encoded, Bytes);
  Move(Packet, Encoded[1], Bytes);
  Number := LANPLAY.SendAction(Encoded, Operation <> OpSabotage);
  if (Number = 0) or (Operation = OpSabotage) then Exit;
  try
    ApplyLanCommand(Encoded, Number, Refused);
    if Refused then LANPLAY.EndAction(Number, True, True);
    LANWORLD.KeepDust(LANPLAY.GuestDelay + DustMargin);
    { The building it shows may be gone. }
    Info := TInfobox2(MAP.InfoBoxFormPtr);
    if (Info.InfoBoxActive <> 0) and (Operation = OpDemolish) then Info.RefreshLanInfoBox;
  except
    on E: Exception do
    begin
      OutputDebugString(PChar('Holiday Island LAN: ' + E.Message));
      LANPLAY.EndAction(Number, False, False);
      LANPLAY.ReturnToHostWorld;
    end;
  end;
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
    MapToolRaiseTerrain, MapToolLowerTerrain:
      begin
        if MAP.ActiveMapToolMode = MapToolRaiseTerrain then Operation := OpRaiseTerrain else Operation := OpLowerTerrain;
        MAPCURS.ReadCursorMapCellAbovePointer(Point);
        if DATEN.MapFacing in [1, 2] then Dec(Point.X);
        if DATEN.MapFacing in [2, 3] then Dec(Point.Y);
      end;
    MAP.MapToolDemolish:
      begin
        Operation := OpDemolish;
        MAPCURS.ReadCursorMapCell(Point);
      end;
    MAP.MapToolFirstBuild..MAP.MapToolConstructionLine - 1,
    MAP.MapToolConstructionLine + 1..MAP.MapToolLastBuild:
      begin
        Operation := OpBuild;
        Argument := MAP.SelectedConstructionKindByte;
        MAPCURS.ReadCursorMapCell(Point);
      end;
    MapToolSabotage:
      begin
        Operation := OpSabotage;
        Argument := Selection.SelectedSabotageItem;
        MAPCURS.ReadCursorMapCell(Point);
      end;
    else Exit;
  end;
  QueueCommand(Operation, Argument, Point.X, Point.Y, 0, 0);
end;

procedure QueueConstructionLine;
begin
  if MAP.DragPreviewActiveFlag = 0 then Exit;
  MAPCURS.UpdateHoveredMapTile;
  QueueCommand(OpConstructionLine, 0, MAP.DragPreviewStartX, MAP.DragPreviewStartY,
    MAP.HoveredTileX, MAP.HoveredTileY);
  MAP.DragPreviewActiveFlag := 0;
end;

procedure QueueFinanceAction(Button: Byte);
begin
  QueueCommand(OpFinance, Button, 0, 0, 0, 0);
end;

procedure QueueBuildingAction(Action: Byte; Position: LongInt);
var
  Point: TSignedMapPoint absolute Position;
begin
  QueueCommand(OpBuildingAction, Action, Point.X, Point.Y, 0, 0);
end;

procedure ShowTileCommandStatus(Status: Word);
begin
  if Status = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(Status);
end;

function Carry(const Data: AnsiString): Boolean;
var
  Packet: TCommand;
  Status: Word;
  Cost, Position: LongInt;
  LastPoint: TConstructionPoint;
begin
  Result := False;
  if (Data = '') or (Length(Data) > SizeOf(Packet)) then Exit;
  FillChar(Packet, SizeOf(Packet), 0);
  Move(Data[1], Packet, Length(Data));
  with Packet do
  begin
    if not MakesSense(Packet) then Exit;
    Position := PackTile(X, Y);
    case Operation of
      OpBuild:
        begin
          if LanCoop and not (LanGuest and LanActsForGuest) and not CanSelectBuilding(Argument) then Status := MAP.StatusNotPossible
          else Status := GFX.ValidateTilePlacement(X, Y, Argument, ActiveCompany, Cost);
          if Status = MAP.StatusSuccess then
          begin
            PlaySoundEffect(SoundKlong);
            WORLDOBJ.PlaceConstruction(Position, Argument, ActiveCompany,
              WORLDOBJ.DirectConstructionCategory, Cost);
          end
          else
            ShowTileCommandStatus(Status);
        end;
      OpConstructionLine:
        begin
          MAP.PointerInput.DragStartTerrainKind := DUMMY.ReadBoundedTerrainBaseKind(X, Y);
          WORLDOBJ.TryPlaceConstructionLine(Y, X, EndY, EndX, LastPoint, ActiveCompany);
        end;
      OpDemolish: WORLDOBJ.DemolishTileOrBuilding(Pointer(Position), ActiveCompany);
      OpFinance: GELDMENU.ApplyLanFinanceAction(Argument);
      OpBuildingAction: INFOBOXU.ApplyLanBuildingAction(Argument, Position);
      OpLowerTerrain, OpRaiseTerrain:
        begin
          if Operation = OpRaiseTerrain then Status := MAP.RaiseTerrainVertexWithCost(X, Y, ActiveCompany, Cost)
          else Status := MAP.LowerTerrainVertexWithCost(X, Y, ActiveCompany, Cost);
          if Status = MAP.StatusSuccess then
          begin
            WORLDOBJ.AdjustActorBalance(-Cost, ActiveCompany);
            GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(
              FinanceAccountPeriodLast, -Cost, ActiveCompany);
            GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
            ANIM.SpawnFloatingValueIndicator(Position, Cost);
            PlaySoundEffect(SoundKlong);
          end
          else
            ShowTileCommandStatus(Status);
        end;
      OpSabotage: SOUND.RequestSabotageAtTile(ActiveCompany, Argument, Y, X);
    end;
  end;
  Result := True;
end;

function ApplyLanCommand(const Data: AnsiString; Number: Integer; var Refused: Boolean): Boolean;
var
  SavedSeed: LongInt;
  Messages: Integer;
begin
  Messages := GFX.StatusTextCount;
  SavedSeed := RandSeed;
  RandSeed := LANCODE.GrowthSeed(-Number);
  try
    Result := Carry(Data);
  finally
    RandSeed := SavedSeed;
  end;
  Refused := GFX.StatusTextCount <> Messages;
end;

procedure RepeatLanCommands(const Actions: array of TLanAction);
var
  I: Integer;
  Refused: Boolean;
  SavedInput: MAP.TPointerInputState;
  SavedDrag: Byte;
  SavedSlots: MAP.TActorStates;
  SavedPreview: array[1..SizeOf(MAP.ToolPreviewStorage)] of Byte;
begin
  if Length(Actions) = 0 then Exit;
  SavedInput := MAP.PointerInput;
  SavedDrag := MAP.DragPreviewActiveFlag;
  SavedSlots := MAP.Slots^;
  Move(MAP.ToolPreviewStorage, SavedPreview, SizeOf(SavedPreview));
  LanActsForGuest := True;
  try
    for I := 0 to High(Actions) do
      if Actions[I].Tried and not Actions[I].Refused then
      try
        ApplyLanCommand(Actions[I].Data, Actions[I].Number, Refused);
      except
        { The host's next world repairs what is left of it. }
        on E: Exception do OutputDebugString(PChar('Holiday Island LAN: ' + E.Message));
      end;
  finally
    LanActsForGuest := False;
    MAP.PointerInput := SavedInput;
    MAP.DragPreviewActiveFlag := SavedDrag;
    MAP.Slots^ := SavedSlots;
    Move(SavedPreview, MAP.ToolPreviewStorage, SizeOf(SavedPreview));
  end;
  GELDMENU.SelectLanFinanceCompany;
end;

end.
