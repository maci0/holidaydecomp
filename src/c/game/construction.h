/* construction.h: routines of BAUEN.PAS the C calls. */
#ifndef CONSTRUCTION_H
#define CONSTRUCTION_H

#include "types.h"

/* BAUEN.TBuildingChoiceRuleView: 255 allows any score, class or building. */
typedef struct TBuildingChoiceRule {
    uint8_t RequiredBaseScore, AllowedClass1, AllowedClass2, AllowedBuildings[4];
} TBuildingChoiceRule;
#define ANY_BUILDING 255

typedef struct TBuildStepCounters {
    uint8_t Unread0[2], SeedAttempts, Unread3, ConstructionAttempts, Unread5[3];
    uint8_t IslandSearchFailures, Unread9, RoadPointSearchAttempts, Unread11;
} TBuildStepCounters;

extern int32_t NEAR ComputeActorAuctionBidLimit(uint8_t ActorIndex, int32_t Amount);
extern uint8_t NEAR FindActorBuildSeedInRegion(uint8_t ActorIndex, int32_t *Seed);
extern uint8_t NEAR SelectQueuedRouteStart(uint8_t Actor);
extern uint8_t NEAR TryPrepareQueuedBuildPosition(uint8_t Actor);
extern uint8_t NEAR FindActorBuildSiteNearSeed(uint8_t ActorIndex, int32_t *Site);
extern uint8_t NEAR MatchesBuildingChoiceRule(uint8_t BuildingKind, int8_t RuleIndex);
extern uint8_t NEAR ChooseActorBuildCategory(uint8_t Actor);
extern uint16_t NEAR TryActorConstruction(uint8_t Actor);
extern uint8_t NEAR ExtendActorBuildRoute(uint8_t Actor);
extern void NEAR LoadActorBuildingRules(void);
extern void ResetActorBuildStates(void);
extern void InitializeBuildState(void);
extern void ReleaseBuildState(void);
extern void TryTakeActorLoan(int32_t Amount, uint8_t Actor);
extern void TryRepayActorLoan(int32_t Amount, uint8_t Actor);
extern void NEAR AdvanceActorTaskState(uint8_t Actor);

extern void AddBuildingToMatchingChoices(uint8_t BuildingKind);
extern void AssignActorBuildingChoice(uint8_t BuildingKind, uint8_t ActorIndex);
extern void ReadBuildState(void *StateFile);
extern void WriteBuildState(void *StateFile);
extern void NEAR QueueBuildRouteStartsAroundFootprint(uint8_t Kind, int32_t Origin, uint8_t Actor);
extern void InitializeAuctionBidLimits(int32_t Amount);
extern void InitializeActorBuildSeeds(void);
#ifdef ENGLISH
extern void SetScenario10BuildingChoiceCount(void);
#endif
extern void StepNextActorTask(void);

#endif
