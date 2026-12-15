/* construction.h: routines of BAUEN.PAS the C calls. */
#ifndef CONSTRUCTION_H
#define CONSTRUCTION_H

#include "types.h"

extern int32_t NEAR ComputeActorAuctionBidLimit(uint8_t ActorIndex, int32_t Amount);
extern uint8_t NEAR FindActorBuildSeedInRegion(uint8_t ActorIndex, int32_t *Seed);
extern uint8_t NEAR TryPrepareQueuedBuildPosition(uint8_t Actor);
extern void InitializeBuildState(void);
extern void ReleaseBuildState(void);

#endif
