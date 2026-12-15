/* SOUND.PAS: C routines. */
#include "rtl.h"
#include "win16.h"
#include "data.h"
#include "ui/finance_menu.h"
#include "game/world_objects.h"
#include "game/sound.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140002 */
uint8_t NEAR PackedMapPositionsEqual(int32_t FirstPosition, int32_t SecondPosition)
{
    uint8_t Result;
    if (LOW_WORD(FirstPosition) != LOW_WORD(SecondPosition) || HIGH_WORD(FirstPosition) != HIGH_WORD(SecondPosition))
        _AL = 0;
    else
        _AL = 1;
    Result = _AL;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140cce */
void CreditStormSurgeCompensation(void)
{
    if (EventCompensationEnabled != 0) {
        AdjustActorBalance(EventCompensationAmount, 1);
        AddFinanceAccountValue(0x6A, EventCompensationAmount, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140d09 */
void BeginEarthquake(void)
{
    _AX = 0;
    LOW_WORD(EventCompensationAmount) = _AX;
    HIGH_WORD(EventCompensationAmount) = _AX;
    EventCompensationEnabled = EndingFinanceColorState[2];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140ddc */
void CreditEarthquakeCompensation(void)
{
    if (EventCompensationEnabled != 0) {
        AdjustActorBalance(EventCompensationAmount, 1);
        AddFinanceAccountValue(0x6A, EventCompensationAmount, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140fec */
void FreeSabotageBuffer(void)
{
    FreeMem(SabotageEventSlotsOffset, 0x32);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00142518 */
void DeactivateWaveMixer(void)
{
    if (GameFeatureFlags[2] != 0 && WaveMixerActive != 0) {
        WaveMixFlushChannel(WaveMixSession, 0, 1);
        WaveMixerActive = WaveMixActivate(WaveMixSession, 0) != 0;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0014254f */
void ActivateWaveMixer(void)
{
    if (GameFeatureFlags[2] != 0 && WaveMixerActive == 0)
        WaveMixerActive = WaveMixActivate(WaveMixSession, 1) == 0;
}
#endif

#ifndef ENGLISH /* {$IFNDEF ENGLISH} in SOUND.PAS */
/* ADDRESS: MAIN 0x00143145 */
void WriteStateHook(void *StateFile)
{
}

/* ADDRESS: MAIN 0x0014314c */
void ReadStateHook(void *StateFile)
{
}
#endif
