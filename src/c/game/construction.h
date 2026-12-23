/* construction.h: routines of BAUEN.PAS the C calls. */
#ifndef CONSTRUCTION_H
#define CONSTRUCTION_H

#include "types.h"

extern int32_t NEAR ComputeActorAuctionBidLimit(uint8_t ActorIndex, int32_t Amount);
extern uint8_t NEAR FindActorBuildSeedInRegion(uint8_t ActorIndex, int32_t *Seed);
extern uint8_t NEAR SelectQueuedRouteStart(uint8_t Actor);
extern uint8_t NEAR TryPrepareQueuedBuildPosition(uint8_t Actor);
extern uint8_t NEAR FindActorBuildSiteNearSeed(uint8_t ActorIndex, int32_t *Site);
extern uint8_t NEAR MatchesBuildingChoiceRule(uint8_t BuildingKind, int8_t RuleIndex);
extern void InitializeBuildState(void);
extern void ReleaseBuildState(void);
extern void TryTakeActorLoan(int32_t Amount, uint8_t Actor);
extern void TryRepayActorLoan(int32_t Amount, uint8_t Actor);

#endif
