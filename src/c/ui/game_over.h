/* game_over.h: routines of SCHLUSS.PAS the C calls. */
#ifndef GAME_OVER_H
#define GAME_OVER_H

#include "types.h"
#include "vcl.h"
#include "render/bitmap_controls.h"

/* SCHLUSS.TEndingWindowView, the TSchlussform fields. */
typedef struct TEndingWindowView {
    TFormFields Form;
    void *Bild;        /* TImage */
    void *Panel1;      /* TPanel */
    void *Filmplayer;  /* TMediaPlayer */
    void *Timer1;      /* TTimer */
    void *MusikPlayer; /* TMediaPlayer */
    void *Image1;      /* TImage */
    void *Bitmaps[4];  /* TBitmap */
    TBitmapButton SummaryButtons[5];
    TTextLabel SummaryLabels[8];
    uint8_t MusicWasEnabled, MovieExitMode, FilmPlaying, MusicActive;
} TEndingWindowView;

/* SCHLUSS.TRegionChildCoordinatesView. First-list nodes are FIRST_REGION_CHILD_NODE_BYTES long,
   second-list nodes SECOND_REGION_CHILD_NODE_BYTES; both start with these fields. */
typedef struct TRegionChildNode {
    uint8_t StructureKind, WeightedTargetPercent, DistanceLookupValue;
    uint16_t X, Y;
    uint8_t Condition;
    struct TRegionChildNode *Next;
} TRegionChildNode;
/* the rest of a first-list and of a second-list node, as far as the C reads them */
typedef struct {
    TRegionChildNode Node;
    uint8_t Unread[4];
    int ClassZeroCount;
    int32_t Fee;
    uint8_t ValueRatioScore;
} TFirstRegionChild;
typedef struct {
    TRegionChildNode Node;
    uint8_t Unread[9], AllocatedPercent;
    int32_t Price;
} TSecondRegionChild;
#define FIRST_REGION_CHILD_NODE_BYTES 44
#define SECOND_REGION_CHILD_NODE_BYTES 27

/* SCHLUSS.TRegionChildReference. */
typedef struct TRegionChildReference {
    TRegionChildNode *Child;
    struct TRegionChildReference *Next;
} TRegionChildReference;

/* SCHLUSS.TPlacementNode. */
typedef struct TPlacementNode {
    uint8_t UnreadPrefixByte;
    int CellX, CellY;
    uint16_t TicksRemaining;
    uint8_t Kind, CategoryIndex;
    struct TPlacementNode *Next;
} TPlacementNode;

/* SCHLUSS.TRegionState. */
typedef struct TRegionState {
    int RegionId;
    uint8_t ClassNineOrTenTileCount, TileCountBalancePercent, CompositePercent;
    uint8_t BandCompositePercents[10];
    uint8_t WeightedMeanPercent;
    uint8_t BandScoreInputs[10];
    int32_t RequestedTotal, AllowedTotal;
    uint8_t Boards[4][0xCC]; /* DATEN.TRegionStatistics */
    uint16_t LandTileCount, PalmAndFootprintCount, SecondaryRegionCount;
    TRegionChildReference *FirstChildReferences, *SecondChildReferences;
    struct TRegionState *Next;
} TRegionState;

extern void InitializeEndingWindow(void *Window);
extern void PlayQuitMovie(void *Window);
extern void ShowQuitMovie(void *EndingForm);
extern void CloseEndingWindow(TEndingWindowView *WindowView);
extern void FinishEndingMovie(void *WindowView);
/* REF ARGS */ extern void TSchlussform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self);
extern void AddFirstRegionChild(uint8_t TileX, uint8_t TileY, uint8_t StructureKind);
extern void AddSecondRegionChild(uint8_t TileX, uint8_t TileY, uint8_t StructureKind);
extern void RemoveFirstRegionChildAtTile(uint8_t TileX, uint8_t TileY);
extern void RemoveSecondRegionChildAtTile(uint8_t TileX, uint8_t TileY);
extern void AddPlacementNode(uint8_t TileX, uint8_t TileY, uint8_t StructureKind, uint8_t CategoryIndex);
extern void ResetFirstRegionChildList(void);
extern void ResetSecondRegionChildList(void);
extern void ResetPlacementList(void);
extern void InitializeRegionList(void);
extern void RemovePlacementNode(TPlacementNode *Placement);
/* REF ARGS */ extern void ResetFirstRegionChildReferences(TRegionChildReference **Head);
/* REF ARGS */ extern void ResetSecondRegionChildReferences(TRegionChildReference **Head);
/* REF ARGS 1 */ extern void PrependFirstRegionChildReference(TRegionChildReference **Head,
                                                              TRegionChildNode *ChildNode);
/* REF ARGS 1 */ extern void PrependSecondRegionChildReference(TRegionChildReference **Head,
                                                               TRegionChildNode *ChildNode);
/* REF ARGS 1 */ extern void AppendFirstRegionChildReferences(TRegionChildReference **Head,
                                                              TRegionChildReference *Source);
/* REF ARGS 1 */ extern void AppendSecondRegionChildReferences(TRegionChildReference **Head,
                                                               TRegionChildReference *Source);
extern void FreeFirstRegionChildList(void);
extern void FreeSecondRegionChildList(void);
extern void FreePlacementList(void);
extern void FreeRegionList(void);
extern void NEAR RebuildRegionChildReferences(void);
extern void NEAR ReadFirstRegionChildren(void *F);
extern void NEAR ReadSecondRegionChildren(void *F);
extern void NEAR WriteFirstRegionChildren(void *F);
extern void NEAR WriteSecondRegionChildren(void *F);
extern void NEAR ReadPlacementNodes(void *F);
extern void NEAR WritePlacementNodes(void *F);
extern void NEAR ReadRegionNodes(void *F);
extern void NEAR WriteRegionNodes(void *F);
extern TRegionState *FindRegionById(uint16_t RegionId);
extern uint16_t MergeRegions(uint16_t TargetId, uint16_t SourceId);
extern uint16_t CreateRegion(void);
extern void RemoveRegionAndCompactIds(uint16_t RegionId);
/* REF ARGS 1 */ extern void RemoveFirstRegionChildReference(TRegionChildReference **Head, TRegionChildNode *ChildNode);
/* REF ARGS 1 */ extern void RemoveSecondRegionChildReference(TRegionChildReference **Head,
                                                              TRegionChildNode *ChildNode);
extern void NEAR CountRegionLandAndPalmTiles(void);
extern void ReadRegionState(void *StateFile);
extern void WriteRegionState(void *StateFile);

#endif
