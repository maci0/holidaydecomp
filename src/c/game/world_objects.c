/* WORLDOBJ.PAS: C routines. */
#include "rtl.h"
#include "data.h"
#include "ui/game_over.h"
#include "game/world_objects.h"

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
    FreeMem(ActorStatusPtr, 0x88);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000f1684 */
void NEAR RemoveTileRegionContributions(uint8_t TileX, uint8_t TileY, uint8_t TileKind)
{
    SubtractTileFromRegionStatistics(TileX, TileY, TileKind);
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
