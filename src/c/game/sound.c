/* SOUND.PAS: C routines. */
#include "rtl.h"
#include "win16.h"
#include "data.h"
#include "ui/finance_menu.h"
#include "game/world_objects.h"
#include "game/animation.h"
#include "game/game_data.h"
#include "render/graphics.h"
#include "ui/main_window.h"
#include "ui/overview_map.h"
#include "game/sound.h"

#define SABOTAGE_EVENT_SLOTS 5
#define SABOTAGE_RUNWAY_SOAP 5
#define COMPENSATE_HALF_PRICE(X, Y)                                                                                    \
    EventCompensationAmount =                                                                                          \
        LONG_SUM(LONG_QUOTIENT(2, BuildingPrices[StructureTileKindMap[X][Y]].BasePrice), EventCompensationAmount)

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
/* ADDRESS: MAIN 0x00140346 */
/* FRAME 2 */
void ReplaceActorOwnershipGridValue(uint8_t OldOwner, uint8_t NewOwner)
{
    uint8_t TileX, TileY;
    for (TileX = 0;; TileX++) {
        for (TileY = 0;; TileY++) {
            if (TileOwnerIdMap[TileX][TileY] == OldOwner)
                TileOwnerIdMap[TileX][TileY] = NewOwner;
            if (TileY == 250)
                break;
        }
        if (TileX == 250)
            break;
    }
    RedrawMainMap(MainScreenFormPtr);
    RefreshOverviewChangedArea(1, 1, 249, 249, OverviewMapFormPtr);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001409ea */
/* FRAME 10 */
void ClearActorOwnedMapObjects(uint8_t Actor)
{
    int TileY, TileX, ActorIndex;
    uint8_t SavedSoundEffectsEnabled;
    int Last;
    SavedSoundEffectsEnabled = GameFeatureFlags[1];
    GameFeatureFlags[1] = 0;
    for (TileX = 0;; TileX++) {
        for (TileY = 0;; TileY++) {
            if ((!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY]) ||
                 IN_RANGE(TerrainBaseKindMap[TileX][TileY], FIRST_ROAD_TERRAIN, LAST_RIVER_BRIDGE_TERRAIN)) &&
                TileOwnerIdMap[TileX][TileY] == Actor) {
                DemolishTileOrBuilding((void *)MAKE_LONG(TileX, TileY), 0);
                if (PrimaryActorTileStateMap[TileX][TileY] != 255 || SecondaryActorTileStateMap[TileX][TileY] != 255) {
                    Last = ActorSlotHighWater;
                    ActorIndex = 47;
                    if (ActorIndex <= Last) {
                        for (;; ActorIndex++) {
                            if (Slots[ActorIndex].TileX == (uint16_t)TileX &&
                                Slots[ActorIndex].TileY == (uint16_t)TileY) {
                                RemoveActorSlot(ActorIndex);
                                PrimaryActorTileStateMap[TileX][TileY] = 255;
                                SecondaryActorTileStateMap[TileX][TileY] = 255;
                            }
                            if (ActorIndex == Last)
                                break;
                        }
                    }
                }
            }
            if (TileY == 250)
                break;
        }
        if (TileX == 250)
            break;
    }
    GameFeatureFlags[1] = SavedSoundEffectsEnabled;
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00140b49 */
/* FRAME 8 */
void ApplyStormSurge(void)
{
    int TileY, TileX, ActorIndex, Last;
    EventCompensationEnabled = EndingFinanceColorState[2];
    EventCompensationAmount = 0;
    for (TileX = 0;; TileX++) {
        for (TileY = 0;; TileY++) {
            if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY])) {
                if (GetMinCellHeight(TileX, TileY) <= 1) {
                    if (TileOwnerIdMap[TileX][TileY] == 1)
                        COMPENSATE_HALF_PRICE(TileX, TileY);
                    DemolishTileOrBuilding((void *)MAKE_LONG(TileX, TileY), 0);
                }
                if (GetMinCellHeight(TileX, TileY) <= 1 && (PrimaryActorTileStateMap[TileX][TileY] != 255 ||
                                                            SecondaryActorTileStateMap[TileX][TileY] != 255)) {
                    Last = ActorSlotHighWater;
                    ActorIndex = 47;
                    if (ActorIndex <= Last) {
                        for (;; ActorIndex++) {
                            if (Slots[ActorIndex].TileX == (uint16_t)TileX &&
                                Slots[ActorIndex].TileY == (uint16_t)TileY) {
                                RemoveActorSlot(ActorIndex);
                                PrimaryActorTileStateMap[TileX][TileY] = 255;
                                SecondaryActorTileStateMap[TileX][TileY] = 255;
                            }
                            if (ActorIndex == Last)
                                break;
                        }
                    }
                }
            }
            if (TileY == 250)
                break;
        }
        if (TileX == 250)
            break;
    }
}
#endif
#pragma option -O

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
    EventCompensationAmount = 0;
    EventCompensationEnabled = EndingFinanceColorState[2];
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140d1c */
/* FRAME 6 */
void ApplyEarthquakeDamageBatch(void)
{
    uint16_t SampleIndex, TileY, TileX;
    for (SampleIndex = 1;; SampleIndex++) {
        TileX = Random(250);
        TileY = Random(250);
        if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[TileX][TileY])) {
            if (TileOwnerIdMap[TileX][TileY] == 1)
                COMPENSATE_HALF_PRICE(TileX, TileY);
            ClearTileActorsAndSpawnDemolition(TileY, TileX);
            DemolishTileOrBuilding((void *)MAKE_LONG(TileX, TileY), 0);
        }
        if (SampleIndex == 100)
            break;
    }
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00140e17 */
/* FRAME 8 */
void ShortenRunwaySoapCountdown(int32_t Location)
{
    int EventIndex;
    uint8_t Found;
    TPoint Origin;
    if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[LOW_WORD(Location)][HIGH_WORD(Location)]))
        NormalizeMapPoint(Location, &Origin);
    else
        POINT_BITS(Origin) = Location;
    EventIndex = 1;
    Found = 0;
    for (;;) {
        if (EventIndex > SABOTAGE_EVENT_SLOTS || Found != 0)
            break;
        if (PackedMapPositionsEqual((SabotageEvents - 1)[EventIndex].Location, POINT_BITS(Origin)) &&
            (SabotageEvents - 1)[EventIndex].Kind == SABOTAGE_RUNWAY_SOAP)
            Found = 1;
        else
            EventIndex++;
    }
    if (Found)
        (SabotageEvents - 1)[EventIndex].Delay = 1;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00140ec8 */
/* FRAME 10 */
uint8_t HasSabotageKindAtPosition(int32_t Location, uint8_t Kind)
{
    uint8_t Result;
    int EventIndex;
    uint8_t Found;
    TPoint Origin;
    if (!IN_SET(TerrainLikeStructureKinds, StructureTileKindMap[LOW_WORD(Location)][HIGH_WORD(Location)]))
        NormalizeMapPoint(Location, &Origin);
    else
        POINT_BITS(Origin) = Location;
    EventIndex = 1;
    Found = 0;
    for (;;) {
        if (EventIndex > SABOTAGE_EVENT_SLOTS || Found != 0)
            break;
        if (PackedMapPositionsEqual((SabotageEvents - 1)[EventIndex].Location, POINT_BITS(Origin)) &&
            (SabotageEvents - 1)[EventIndex].Kind == Kind)
            Found = 1;
        EventIndex++;
    }
    Result = Found;
    return Result;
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
/* ADDRESS: MAIN 0x00141000 */
/* FRAME 10 */
void NEAR ClearSabotageTargetAtTile(int Y, int X)
{
    int TileY, TileX;
    uint8_t Kind;
    int LastX, LastY;
    Kind = StructureTileKindMap[X][Y];
    ClearTileActorsAndSpawnDemolition(Y, X);
    DemolishTileOrBuilding((void *)MAKE_LONG(X, Y), 0);
    ClearToolPreviewActorSlots(Y, X);
    if (!IN_SET(TerrainLikeStructureKinds, Kind)) {
        LastX = Footprints[Kind].Width + X - 1;
        TileX = X;
        if (TileX > LastX)
            return;
        for (;; TileX++) {
            LastY = Footprints[Kind].Height + Y - 1;
            TileY = Y;
            if (TileY <= LastY) {
                for (;; TileY++) {
                    SpawnActorAtPosition(MAKE_LONG(TileX, TileY), 219);
                    if (TileY == LastY)
                        break;
                }
            }
            if (TileX == LastX)
                break;
        }
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x001410c6 */
/* FRAME 6 */
void NEAR SpawnSurfChampionshipActors(int Y, int X)
{
    int TargetY, TargetX, AttemptIndex;
    for (AttemptIndex = 1;; AttemptIndex++) {
        if (FindClearFlatWaterTileDistance(15, X, Y, X + 1, Y + 1, (uint16_t *)&TargetX, (uint16_t *)&TargetY) !=
            TILE_DISTANCE_NOT_FOUND) {
            _AX = Random(2);
            if (_AX == 0) {
                if (TrySpawnOriginLinkedActor(MAKE_LONG(X, Y), TargetY, TargetX, 32))
                    PrimaryActorTileStateMap[X][Y]++;
            } else if (_AX == 1) {
                if (TrySpawnOriginLinkedActor(MAKE_LONG(X, Y), TargetY, TargetX, 33))
                    PrimaryActorTileStateMap[X][Y]++;
            }
        }
        if (AttemptIndex == 5)
            break;
    }
}
#endif
#pragma option -O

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

#ifdef SPLICE
/* ADDRESS: MAIN 0x001430b6 */
/* FRAME 18 */
void PlaySoundEffect(uint16_t EffectIndex)
{
    TWaveMixPlayParams Playback;
    if (GameFeatureFlags[2] != 0 && GameFeatureFlags[1] != 0) {
        if (EffectIndex == 43)
            EffectIndex = 3;
        if (EffectIndex == 44)
            EffectIndex = 2;
        if ((SoundReplayCountdowns - 1)[EffectIndex] == 0) {
            Playback.Size = sizeof(TWaveMixPlayParams);
            Playback.MixSession = WaveMixSession;
            Playback.NotifyWindow = 0;
            Playback.Flags = WAVE_MIX_USE_LRU_CHANNEL;
            Playback.Loops = 0;
            Playback.Channel = 0;
            Playback.Wave = WaveHandles[EffectIndex];
            WaveMixPlay(&Playback);
            (SoundReplayCountdowns - 1)[EffectIndex] = SoundReplayDelays[EffectIndex];
        }
    }
}
#endif
