/* WORLDOBJ.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "render/graphics.h"
#include "render/map_render.h"
#include "ui/overview_map.h"
#include "game/animation.h"
#include "ui/game_over.h"
#include "game/world_objects.h"

/* The span of tiles whose road distance a line from Start to End can change, clipped to the map; the
   constants are the original's, added one by one. */
#define LAST_TILE_NEAR(Start, End)                                                                                     \
    (int)MaxInt32(MinInt32(250, LONG_DIFFERENCE(1, LONG_SUM(5, MaxInt32(Start, End)))), 0)
#define FIRST_TILE_NEAR(Start, End)                                                                                    \
    (int)MinInt32(MaxInt32(0, LONG_DIFFERENCE(4, LONG_SUM(1, LONG_DIFFERENCE(5, MinInt32(Start, End))))), 250)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f014c */
int32_t GetActorClassZeroCount(uint8_t Actor)
{
    int32_t Result;
    Result = ClassZeroCounts[Actor];
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0172 */
/* DI UNSAVED */
void SetActorClassZeroCount(int32_t Count, uint8_t Actor)
{
    _CX = LOW_WORD(Count);
    _BX = HIGH_WORD(Count);
    _DI = (uint16_t)Actor << 2;
    *(uint16_t NEAR *)((uint8_t NEAR *)ClassZeroCounts + _DI) = _CX;
    *(uint16_t NEAR *)((uint8_t NEAR *)ClassZeroCounts + 2 + _DI) = _BX;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0191 */
/* FRAME 4 */
int32_t GetActorBalance(uint8_t Actor)
{
    int32_t Result;
    if (EndingFinanceColorState[0] == 0) {
        if (Actor >= 1 && Actor <= ActorCountBytes[1]) /* [LastConfiguredActorIndex] */
            Result = ActorBalances[Actor];
        else
            Result = 100000000L;
    } else
        Result = 100000000L;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0466 */
/* the charge per interest period on Actor's loan */
#define UPDATE_LOAN_CHARGE(Actor) LoanCharges[Actor] = LoanBalances[Actor] / 24 * LoanChargeFactor / 50
void SetActorLoanBalance(int32_t Amount, uint8_t Actor)
{
    LoanBalances[Actor] = Amount;
    UPDATE_LOAN_CHARGE(Actor);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f04ce */
void NEAR AdjustActorLoanBalance(int32_t Amount, uint8_t Actor)
{
    LoanBalances[Actor] = LoanBalances[Actor] + Amount;
    if (LoanBalances[Actor] < 0)
        LoanBalances[Actor] = 0;
    UPDATE_LOAN_CHARGE(Actor);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f057a */
int32_t GetActorLoanBalance(uint8_t Actor)
{
    int32_t Result;
    Result = LoanBalances[Actor];
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f05a0 */
int32_t GetActorLoanInterestCharge(uint8_t Actor)
{
    int32_t Result;
    Result = LoanCharges[Actor];
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f05c6 */
void TryTakeActorLoan(int32_t Amount, uint8_t Actor)
{
    if (LoanLimit - Amount >= GetActorLoanBalance(Actor)) {
        AdjustActorBalance(Amount, Actor);
        AdjustActorLoanBalance(Amount, Actor);
    } else
        ActorLoanRequestFlags[Actor - 1] = 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f061b */
void TryRepayActorLoan(int32_t Amount, uint8_t Actor)
{
    if (GetActorBalance(Actor) >= Amount && GetActorLoanBalance(Actor) > 0) {
        AdjustActorBalance(-Amount, Actor);
        AdjustActorLoanBalance(-Amount, Actor);
        ActorLoanRequestFlags[Actor - 1] = 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f075f */
void NEAR RandomizeSineWaveDivisors(void)
{
    PrimaryWaveDivisor = Random(2000) + 2000;
    SecondaryWaveDivisor = Random(200) + 300;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f0903 */
void NEAR FreeGlobalStatisticsState(void)
{
    FreeMem(GlobalStatisticsState, 0x19B);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f09e1 */
void NEAR FreeActorStatusTable(void)
{
    FreeMem(*(TObject NEAR *)&ActorStatusPtr, sizeof(TActorStatusTable));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1684 */
void NEAR RemoveTileRegionContributions(uint8_t TileX, uint8_t TileY, uint8_t TileKind)
{
    SubtractTileFromRegionStatistics(TileX, TileY, TileKind);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f169a */
/* FRAME 14 */
TRegionChildNode *FindClassifiedNodeAtPoint(int TileY, int TileX)
{
    TRegionChildNode *Result, *Current;
    uint8_t Found;
    TPoint Point;
    Found = 0;
    NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Point);
    _AL = (ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID];
    if (_AL == 0) {
        Current = FirstRegionChildHead;
        for (;;) {
            if (Current == 0 || Found != 0)
                break;
            if (Current->X == Point.X && Current->Y == Point.Y) {
                Result = Current;
                Found = 1;
            } else
                Current = Current->Next;
        }
    } else if (_AL == 1 || _AL == 2) {
        Current = SecondRegionChildHead;
        for (;;) {
            if (Current == 0 || Found != 0)
                break;
            if (Current->X == Point.X && Current->Y == Point.Y) {
                Result = Current;
                Found = 1;
            } else
                Current = Current->Next;
        }
    }
    return Result;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1a66 */
/* FRAME 14 */
void NEAR SetClassifiedNodeDistanceLookupAtPoint(int TileY, int TileX, uint8_t DistanceLookupValue)
{
    TRegionChildNode *FirstChild, *SecondChild;
    uint8_t Found;
    TPoint Point;
    Found = 0;
    NormalizeMapPoint(MAKE_LONG(TileX, TileY), &Point);
    _AL = (ClassCategories + 1)[PlacementRules[StructureTileKindMap[Point.X][Point.Y]].ClassID];
    if (_AL == 0) {
        FirstChild = FirstRegionChildHead;
        for (;;) {
            if (FirstChild == 0 || Found != 0)
                break;
            if (FirstChild->X == Point.X && FirstChild->Y == Point.Y) {
                FirstChild->DistanceLookupValue = DistanceLookupValue;
                Found = 1;
            }
            FirstChild = FirstChild->Next;
        }
    } else if (_AL == 1 || _AL == 2) {
        SecondChild = SecondRegionChildHead;
        for (;;) {
            if (SecondChild == 0 || Found != 0)
                break;
            if (SecondChild->X == Point.X && SecondChild->Y == Point.Y) {
                SecondChild->DistanceLookupValue = DistanceLookupValue;
                Found = 1;
            }
            SecondChild = SecondChild->Next;
        }
    }
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1b5e */
/* FRAME 8 */
void NEAR InitializeConstructionFootprint(uint8_t Kind, int OriginY, int OriginX, uint8_t Actor, int8_t CategoryIndex)
{
    TRegionState *Region;
    uint8_t TileX, TileY, LastTileX, LastTileY;
    Region = FindRegionById(GetRegionIdAtCell(OriginX, OriginY));
    LastTileX = (uint8_t)(_AX = Footprints[Kind].Width + OriginX - 1);
    TileX = OriginX;
    if (TileX <= LastTileX) {
        for (;; TileX++) {
            LastTileY = (uint8_t)(_AX = Footprints[Kind].Height + OriginY - 1);
            TileY = OriginY;
            if (TileY <= LastTileY) {
                for (;; TileY++) {
                    if (StructureTileKindMap[TileX][TileY] == 12) {
                        Region->PalmAndFootprintCount--;
                        ApplyTileCoarseMapEffect(TileX, TileY, 12, 1);
                    }
                    StructureTileKindMap[TileX][TileY] = 31;
                    ApplyTileCoarseMapEffect(TileX, TileY, 31, 0);
                    _CL = Random(Footprints[31].VariantCount);
                    TileVisualVariantMap[TileX][TileY] = _CL;
                    _CL = Actor;
                    TileOwnerIdMap[TileX][TileY] = _CL;
                    if (TileY == LastTileY)
                        break;
                }
            }
            if (TileX == LastTileX)
                break;
        }
    }
    RedrawMapRect(OriginX, OriginY, Footprints[Kind].Width, Footprints[Kind].Height);
    RefreshOverviewChangedArea(OriginX, OriginY, Footprints[Kind].Width + OriginX - 1,
                               Footprints[Kind].Height + OriginY - 1, OverviewMapFormPtr);
    RegisterPendingPlacement(OriginX, OriginY, Kind, CategoryIndex);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f2178 */
/* FRAME 12 */
void NEAR RefreshRegionNodeDistanceLookupsAroundLine(int StartX, int StartY, int EndX, int EndY)
{
    int TileY, TileX;
    TRegionState *Region;
    int LastX, LastY;
    Region = FindRegionById(GetRegionIdAtCell(StartX, StartY));
    if (DragStartTerrainKind != WATER_TERRAIN && DragStartTerrainKind != 3)
        Region->SecondaryRegionCount = (uint16_t)LONG_SUM(
            1, LONG_SUM(MaxInt32(__abs__(StartX - EndX), __abs__(StartY - EndY)), Region->SecondaryRegionCount));
    LastX = LAST_TILE_NEAR(StartX, EndX);
    TileX = FIRST_TILE_NEAR(StartX, EndX);
    if (TileX > LastX)
        return;
    for (;; TileX++) {
        LastY = LAST_TILE_NEAR(StartY, EndY);
        TileY = FIRST_TILE_NEAR(StartY, EndY);
        if (TileY <= LastY) {
            for (;; TileY++) {
                if (StructureTileKindMap[TileX][TileY] < 127 && TileVisualVariantMap[TileX][TileY] == 0)
                    SetClassifiedNodeDistanceLookupAtPoint(
                        TileY, TileX,
                        (RoadConnectionConversions + 1)[FindEligibleRegionTileDistance(
                            TileX, TileY, Footprints[StructureTileKindMap[TileX][TileY]].Width + TileX - 1,
                            Footprints[StructureTileKindMap[TileX][TileY]].Height + TileY - 1)]);
                if (TileY == LastY)
                    break;
            }
        }
        if (TileX == LastX)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f273a */
void NEAR RemoveLinkedActorsForSelectedKinds(uint16_t TileY, uint16_t TileX)
{
    _AL = StructureTileKindMap[TileX][TileY];
    if (_AL == 26 || _AL == 10 || _AL == 27 || _AL == 109)
        RemoveOriginLinkedActors(TileY, TileX);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f33c6 */
void ReleaseRegionAndActorState(void)
{
    FreeActorStatusTable();
    FreeGlobalStatisticsState();
    FreeRegionList();
    FreePlacementList();
    FreeFirstRegionChildList();
    FreeSecondRegionChildList();
}
#endif
