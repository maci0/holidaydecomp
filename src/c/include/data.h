/* data.h: the game's data segment, ordered by DS offset. */
#ifndef DATA_H
#define DATA_H

#include "types.h"

extern uint8_t NEAR ActorProcessingOptionBytes[2]; /* [1] = AnimationsEnabled */
extern uint8_t NEAR ActorFrameEnabled;             /* DATEN */
extern uint8_t NEAR MapOverlayFlags[];
extern uint8_t NEAR MusicEnabled; /* DATEN.MusicOptionsView.Enabled */
extern uint8_t NEAR NewsCategoryFlags01[2];
extern uint8_t NEAR NewsCategoryFlags23[2];
extern uint8_t NEAR GameFeatureFlags_L0000[2]; /* GameFeatureFlags[0..1] */
extern uint8_t NEAR GameFeatureFlags[];
extern uint8_t NEAR GameFeatureFlags_L0002[4]; /* GameFeatureFlags[2..5] */
extern uint8_t NEAR NewsAudioAndPauseFlags[2];
extern uint8_t NEAR ScenarioIndex; /* DATEN */
extern uint8_t NEAR EndingFinanceColorState[];
extern uint8_t NEAR OwnerPaletteIndices[]; /* @DATEN.EndingFinanceColorState[3] */
extern uint8_t NEAR PlayerColorOrder[];
extern int8_t NEAR MapFacing;
extern uint8_t NEAR MapFacingStorage[2]; /* MapFacing */
extern uint16_t NEAR TerrainGeneratorMode;
extern uint16_t NEAR EconomyDifficulty; /* 0..2 */
#define PLAYER 1                        /* the human company */
extern uint8_t NEAR TerrainPresetRowBytes[2];
extern uint8_t NEAR TerrainPresetColumnBytes[2];
extern uint16_t NEAR TerrainPresetRow, TerrainPresetColumn;
extern int NEAR TerrainPathPointBounds[13][4];   /* MAP: lowest X and Y, highest X and Y of each path point */
extern uint8_t NEAR CalendarMonthLengths[4][12]; /* by year mod 4 */
extern uint16_t NEAR MapCorners[4][2];           /* OBJEKT.GetNearestMapCorner */
extern uint8_t NEAR GeneratedRiverCountBytes[2];
extern int32_t NEAR GameSpeedPeriod;
extern uint16_t NEAR StatusMessageTicks;
extern uint8_t NEAR WindowActivationRestoreStorage[2]; /* RestoreGameWindowsOnActivate */
extern uint8_t NEAR RestoreGameWindowsOnActivate;
extern int NEAR ModeBarBounds[][2]; /* DATEN.ModeBarGeometry.Bounds: Left, Right */
extern uint8_t NEAR DeferBackgroundShowToTimer;
extern uint8_t NEAR RenovationPeriods[];
extern uint8_t NEAR PlayerRatingPenaltyFlag;
extern uint16_t NEAR InitialPalmTreeChance; /* percent */
extern uint8_t NEAR MapOrientationSetFlag;
extern uint16_t NEAR SlopeCornerHeightDeltas[19][4];        /* per slope kind, from the tile's own vertex */
extern uint8_t NEAR CDECL TerrainLikeStructureKinds[32];    /* typed const set */
extern uint8_t NEAR CDECL TerrainDisplayStructureKinds[32]; /* typed const set */
extern uint8_t NEAR CDECL PalmGrowthTerrainKinds[32];       /* typed const set */
extern uint8_t NEAR CDECL BuildRouteSlopeKinds[32];         /* typed const set */
extern uint8_t NEAR CDECL RestrictedLineTerrainKinds[32];   /* typed const set */
extern uint8_t NEAR
    ActorCountBytes[]; /* DATEN; [0x1478] ComputerOpponentCountIndex, [0x1479] LastConfiguredActorIndex */
extern uint8_t NEAR ModeActivationButtonIndexBytes[]; /* ModeActivationButtonIndices[6..22] */
extern uint8_t NEAR ModeDeactivationButtonIndices[];
/* SCHIRM.TMainControlLayoutRow. */
typedef struct {
    int HideControl, Left, Top, Width, Height;
} TMainControlLayoutRow;
extern TMainControlLayoutRow NEAR MainControlLayoutRows[];
extern int NEAR TitleRowHeight;               /* MainControlLayoutRows[WindowRow].Height */
extern uint16_t NEAR HeadingRowWidth;         /* MainControlLayoutRows[HeadingImageRow].Width */
extern uint8_t NEAR PadData1600_0000_L0000[]; /* Tables (SCHIRM.Data1600); SabotageKeyboardOrder at 0x130 */
extern int NEAR AuctionRegionBounds[][4];     /* auction window region bounds: Left, Top, Right, Bottom */
extern int NEAR AuctionRegions[][4];          /* Tables.AuctionRegions: Left, Top, Right, Bottom */
extern int NEAR SaboButtonBounds[][4];        /* Tables.SaboButtonBounds: Left, Top, Right, Bottom */
extern int NEAR SabotageControlBounds[][4];   /* Tables.SabotageControlBounds: Left, Top, Right, Bottom */
extern uint8_t NEAR SabotageRowToItem[];      /* Tables.SabotageRowToItem */
extern uint8_t NEAR TCalendarState_VMT[];     /* object type reference: the VMT's DS offset */
extern int NEAR FileMenuBounds[][4];          /* file menu region bounds: Left, Top, Right, Bottom */
extern int NEAR FileEndMenuBounds[][4];       /* FileEndMenuBoundsBytes: Left, Top, Right, Bottom */
extern int NEAR EndMenuBounds[][4]; /* FileEndMenuBoundsBytes[EndMenuBoundsOffset]: Left, Top, Right, Bottom */
extern uint8_t NEAR FourColumnFrameRotations[4][4]; /* KOMPASS, one row per map facing */
extern uint8_t NEAR SixColumnFrameRotations[4][6];
extern int NEAR MonitorControlBounds[][4]; /* KOMPASS shared monitor control bounds: Left, Top, Right, Bottom */
extern uint8_t NEAR TrackFileNames[][13];  /* SCHLUSS.Data3000 playlist: string[12] each */
extern uint8_t NEAR FinanceModeByItem[];   /* FinanceModeTables.ModeByItem, indexed by item */
extern uint8_t NEAR Data3C00[];            /* UBERMENU.Data3C00: ANIM ControlData */
extern TPoint NEAR StepDeltas[5];          /* ANIM.ControlData.Deltas */
extern TPoint NEAR MotionDeltas[16];       /* ANIM.TAnimationMovementData.MotionDeltas in UBERMENU.Data3600 */
extern int NEAR
    OutlineGeometry[][10]; /* UBERMENU.Data3C00 rows: Width, Height, AndX, AndY, XorX, XorY, OffsetX, OffsetY */
extern int32_t NEAR AccountingTick;          /* .Tick */
extern uint16_t NEAR AccountingDayMark;      /* ProgramAndAccountingStorage: TAccountingStateHeaderView.DayMark */
extern int32_t NEAR BaseLowerTarget;         /* .BaseLower */
extern int32_t NEAR BaseUpperTarget;         /* .BaseUpper */
extern uint8_t NEAR AccountingScoreBytes[];  /* DATEN */
extern uint8_t NEAR AccountingSaveBlock[];   /* ABRECHNE.AccountingSaveBlockHead, 384 bytes */
extern uint8_t NEAR GameSaveVersionBytes[6]; /* DATEN */
extern int32_t NEAR BaseTargetRange;         /* .BaseTargetRange */
extern int32_t NEAR CategoryLowerTargets[];  /* .CategoryLowerTargets, [0..10] */
extern int32_t NEAR CategoryUpperTargets[];  /* .CategoryUpperTargets, [0..10] */
extern int32_t *NEAR
    WeightNumerators; /* AccountingSaveTailAndBoundStorage: TAccountingBoundStorageView, [0..37] each */
extern int32_t *NEAR WeightDenominators;
extern int32_t *NEAR PercentLowerBounds; /* .PercentLower */
extern int32_t *NEAR PercentUpperBounds; /* .PercentUpper */
extern int32_t NEAR AccountingTotal;
extern struct TPlacementNode *NEAR PlacementValueCursor;
extern void *NEAR FirstChildAccountingCursor; /* node type depends on the reader */
extern void *NEAR SecondChildAccountingCursor;
extern uint8_t NEAR MusicDirectory[]; /* MAP.MusicDirectoryView.Directory: string */
extern uint8_t NEAR BitmapDirectory[];
extern uint8_t NEAR GameDataDirectory[];
extern uint8_t NEAR TextDirectory[];   /* MAP.TextFilesDirectory */
extern uint8_t NEAR MapDirectory[];    /* MAP.MapScenarioSoundPaths.MapDirectory */
extern uint8_t NEAR SoundDirectory[];  /* MAP.MapScenarioSoundPaths.SoundDirectory */
extern uint8_t NEAR SpeechDirectory[]; /* MAP.SpeechDirectoryPaths[0] */
extern void *NEAR SharedButtonBitmaps[9];
extern void *NEAR SharedButtonBitmap1; /* MAP.SharedButtonBitmaps[1] */
extern void *NEAR SharedButtonBitmap3; /* MAP.SharedButtonBitmaps[3] */
extern TObject NEAR GraphicPositionsPtr;
extern TObject NEAR GroundPositionsPtr;
extern TObject NEAR GroundNumberTablePtr;
/* MAP.TGroundFrameEntry */
typedef struct {
    uint16_t FrameCount, FirstSprite;
} TGroundFrame;
extern TGroundFrame *NEAR GroundFrames;           /* MAP.GroundNumberTablePtr */
extern uint8_t NEAR TerrainSlopeTableOffsets[36]; /* first ground frame, by terrain kind */
extern TObject NEAR RoadPositionsPtr;
extern TObject NEAR RiverPositionsPtr;
#define CONSTRUCTION_SITE_TILE_KIND 31
#define TOURIST_TILE_KIND 36      /* MAP.TouristTileKind */
#define LAST_INTERIOR_TILE 249    /* MAP.LastInteriorTileIndex */
#define LAST_MAP_TILE 250         /* MAP.LastMapTileIndex */
#define PALM_TREE_TILE_KIND 12    /* MAP.PalmTreeTileKind */
#define SURF_RENTAL_TILE_KIND 109 /* MAP.SurfRentalTileKind */
/* Terrain base kinds (MAP); roads, their bridges and rivers run on without gaps. */
#define SAND_TERRAIN 0
#define GRASS_TERRAIN 1
#define WATER_TERRAIN 2
#define GRASS_SAND_TERRAIN 4
#define FIRST_ROAD_TERRAIN 10
#define FIRST_RIVER_BRIDGE_TERRAIN 55
#define LAST_RIVER_BRIDGE_TERRAIN 58
#define LAST_RIVER_TERRAIN 94
#define FIRST_BRIDGE_SPAN_TERRAIN 95
#define LAST_BRIDGE_SPAN_TERRAIN 100
#define TILE_DISTANCE_NOT_FOUND 0xFFFF /* DATEN.TileDistanceNotFound */

/* DARSTELL.TTileRenderDefinitionView: one tile kind's render entry. */
typedef struct {
    uint16_t VariantCount;
    uint8_t QuarterTurnKind, QuarterTurnKindHighByte;
    int FirstObjectIndex;
    uint8_t FootprintWidth, FootprintWidthHighByte, FootprintHeight, FootprintHeightHighByte;
    int VariantSpan;
    int FramePeriod;
    uint16_t ObjectSheetIndex;
} TTileRenderDefinitionView;
extern TTileRenderDefinitionView *NEAR TileRenderDefinitionsPtr;
extern TObject NEAR BuildingPositionsPtr;
/* the position tables as the loaders fill them: X, Y pairs by view */
extern uint16_t (*NEAR BuildingPositionRows)[12];
extern uint16_t (*NEAR GroundPositionRows)[6];
extern uint16_t (*NEAR GroundNumberRows)[2];
extern uint16_t (*NEAR GraphicPositionRows)[6];
extern uint16_t (*NEAR RoadPositionRows)[6];
extern uint16_t (*NEAR RiverPositionRows)[6];
extern uint8_t NEAR SabotageTargetSelectionFlag;
extern uint16_t NEAR DisplayWidth;
extern uint16_t NEAR DisplayHeight; /* MAP */
/* a 251 x 251 byte map grid, indexed [X][Y] */
typedef uint8_t TMapRow[251];
extern TMapRow *NEAR TerrainHeightMap;
extern TMapRow *NEAR TerrainBaseKindMap;
extern TMapRow *NEAR StructureTileKindMap;
extern TMapRow *NEAR TerrainSlopeKindMap;
extern TMapRow *NEAR TileVisualVariantMap;
extern TMapRow *NEAR TileOwnerIdMap;
extern TMapRow *NEAR TileRatingMap;
extern TMapRow *NEAR PrimaryActorTileStateMap;
extern uint8_t *NEAR ActorTileStateMaps[2]; /* PrimaryActorTileStateMap, SecondaryActorTileStateMap as one array */
extern TMapRow *NEAR SecondaryActorTileStateMap;
typedef uint8_t TCoarseMapRow[126]; /* one value per 2 x 2 tiles */
extern TCoarseMapRow *NEAR CoarseMapValues;
extern uint8_t NEAR CoarseMapEffectExtent;
extern uint8_t NEAR RoadConnectionConversions[]; /* by road tile distance, from -1 (not found) */
typedef uint16_t TRegionIdRow[251];              /* one region id per 2 x 1 tiles */
extern TRegionIdRow *NEAR TileRegionIdHalfMap;
/* TileRegionIdHalfMap[X / 2][Y], the row's offset formed first, as Delphi does, and held in DX */
#ifdef __BORLANDC__
#define REGION_ID_CELL(X, Y) (*(uint16_t *)(_DX = (Y) << 1, (uint8_t *)TileRegionIdHalfMap[(uint16_t)(X) / 2] + _DX))
#else
#define REGION_ID_CELL(X, Y) (TileRegionIdHalfMap[(X) / 2][Y])
#endif
extern uint16_t NEAR HighestRegionId;
extern uint16_t ViewportOriginX;
extern int NEAR ViewportOriginXSigned;
extern int32_t NEAR PackedViewportOrigin; /* ViewportOriginX, ViewportOriginY */
extern uint16_t ViewportOriginY;
extern int NEAR ViewportOriginYSigned;
extern uint16_t NEAR ViewportParityBias;
extern int NEAR ProjectedTileColumn, ProjectedTileRow, ProjectedPixelX, ProjectedPixelY, ElevationPixelOffset;
extern TPoint IsometricGrid[11][61];
extern int8_t NEAR MainMenuItemIndex;
extern uint16_t NEAR PalmAtlasDC;
extern uint16_t NEAR HouseAtlasDC;
extern uint16_t NEAR Building6Canvas;
extern uint16_t NEAR GroundAnimation2Canvas;
extern uint16_t NEAR Building5Canvas;
extern uint16_t NEAR AutoCanvas; /* MAP.BitmapCanvases */
extern uint16_t NEAR GroundAtlasDC;
extern uint16_t NEAR Building9Canvas;
extern uint16_t NEAR GroundAnimationCanvas;
extern uint16_t NEAR FlightCanvas; /* MAP.BitmapCanvases */
extern uint16_t NEAR MainMapCanvasHandle;
extern void *NEAR PalmAtlasBitmap;
extern void *NEAR AircraftAtlasBitmap;
extern void *NEAR GroundAtlasBitmap;
extern void *NEAR BuildingAtlas1Bitmap;
extern void *NEAR BuildingAtlas6Bitmap;
extern void *NEAR BuildingAtlas5Bitmap;
extern void *NEAR BuildingAtlas9Bitmap;
extern void *NEAR SceneBackgroundBitmap;
extern void *NEAR ButtonBitmap; /* MAP.SharedBitmapSlots.ButtonBitmap */
extern void *NEAR DisabledButtonBitmap;
extern void *NEAR InfoStripBackgroundBitmap;   /* MAP.SharedBitmapSlots.InfoStripBackgroundBitmap */
extern void *NEAR StatusStripBackgroundBitmap; /* MAP.SharedBitmapSlots.StatusStripBackgroundBitmap */
extern void *NEAR ThumbBitmap;
extern void *NEAR VerticalTrackBitmap;
extern void *NEAR HorizontalTrackBitmap;
extern void *NEAR UpPressedBitmap;
extern void *NEAR DownPressedBitmap;
extern void *NEAR LeftScrollPressedBitmap;
extern void *NEAR RightScrollPressedBitmap;
extern void *NEAR GroundAnimationBitmap;
extern void *NEAR GroundAnimation2Bitmap; /* bitmap slot at DS:0x603A */
extern void *NEAR AutoBitmap;
extern TPoint NEAR WindowDragCursor;
extern TPoint NEAR WindowDragOffset; /* MAP */
extern uint16_t NEAR ModeButtonCanvasHandle;
extern struct {
    int X, Y;
} SavedMapPointBits;
extern uint8_t NEAR HoldMouseHistory;
extern uint16_t NEAR ActiveMapToolMode;
extern uint8_t NEAR SelectedConstructionKindStorage[2]; /* SelectedConstructionKindByte */
extern uint16_t NEAR SelectedConstructionKind;          /* the same as a Word */
extern uint16_t NEAR HoveredTileX;
extern int32_t NEAR HoveredTilePosition; /* HoveredTileX, HoveredTileY packed */
extern uint16_t NEAR HoveredTileY;
extern int32_t NEAR WaveEffectsVolume;
extern int32_t NEAR NewsVolume;
extern int32_t NEAR MidiVolumePercent;
extern int32_t NEAR ScaledMidiVolume; /* both channels */
extern int32_t NEAR StereoVolume;     /* MAP.WaveMixerHintAndCurrencyStorage, both channels */
extern uint16_t NEAR DragPreviewStartX;
extern uint16_t NEAR DragPreviewStartY;
extern uint16_t NEAR DragPreviewEndX;
extern uint16_t NEAR DragPreviewEndY;
extern uint8_t NEAR DragPreviewActiveFlag;
extern struct THintergrund *NEAR BackgroundFormPtr;
extern uint8_t NEAR WindowEnabledStates[];  /* MAP.WindowUiState.EnabledStates */
extern void *NEAR SessionControls[];        /* MAP.WindowUiState.References */
extern TObject NEAR AdvertisingCaptionsPtr; /* MAP.WindowUiState.AdvertisingCaptionsPtr */
extern TObject NEAR RenovationCaptionsPtr;  /* MAP.WindowUiState.RenovationCaptionsPtr */
extern uint8_t NEAR InfoBoxLatched;         /* MAP.WindowUiState.InfoBoxLatched */
extern uint16_t NEAR BlockedTileX;
extern uint16_t NEAR BlockedTileY;
extern TObject NEAR StatisticsMatrix;     /* MAP.EconomyModelState.Statistics.StatisticsMatrix */
extern int (*NEAR StatisticsWeights)[10]; /* StatisticsMatrix^ */
extern int32_t NEAR StatisticsDivisor;    /* MAP.EconomyModelState.Statistics.StatisticsDivisor */
extern TObject NEAR CategoryCapacities;
extern int32_t (*NEAR ActorCategoryCapacities)[13]; /* CategoryCapacities^, by actor from 2 */
extern struct TBuildMenuState *NEAR BuildMenuFormPtr;
extern uint8_t NEAR ModeButtonStates[24];
extern uint8_t NEAR ModeButtonBarDirty;
extern struct THauptschirm *NEAR MainScreenFormPtr;
/* MAP.TTimedEventRow */
typedef struct {
    int32_t StartThreshold, FirstStartTick, LastStartTick, ElapsedTicks, CompletionTick, Amount;
    int32_t StartMessage, EndMessage, UnusedMessage;
    uint8_t BuildingKind, Pad25[3];
    uint16_t Kind, KindHighWord;
    int32_t FirstNamePair, PackedPosition;
} TTimedEventRow;
extern TTimedEventRow *NEAR TimedEventTable; /* MAP.TimedEventTablePtr */
extern void *NEAR TimedEventTablePtr;
extern uint8_t NEAR EventClockStorage[4];
extern uint16_t NEAR SavedOnlyEventWord;        /* MAP.AuctionDecisions.SavedOnlyEventWord */
extern uint8_t NEAR AuctionStateStorage[126];   /* SelectionState: SelectedSabotageItem at 124 */
extern uint8_t NEAR SavedMainWindowPosition[4]; /* MAP.AuctionDecisions.SavedMainWindowPosition */
extern struct TAuktionsform *NEAR AuctionForm;  /* Auction.Form */
extern int NEAR AuctionBidder;                  /* Auction.Bidder */
extern int32_t NEAR AuctionAmount0;             /* Auction.Amounts[0] */
extern int32_t NEAR AuctionAmounts[9];          /* Auction.Amounts, by actor from 1 */
extern int32_t NEAR AuctionBidLimits[];         /* MAP.AuctionDecisions.BidLimits */
extern int NEAR AuctionSelector;                /* Auction.Selector */
extern void *NEAR AuctionTitleStripWorkBitmap;  /* Auction.TitleStripWorkBitmap */
extern void *NEAR AuctionPanelBitmap;           /* Auction.AuctionPanelBitmap */
extern uint16_t NEAR AuctionBackgroundCopyDC;   /* Auction.BackgroundCopyDC */
extern uint16_t NEAR AuctionTransferBlitDC;     /* Auction.BlitSourceDC, TransferBlitDC */
extern uint16_t NEAR AuctionPanelBitmapDC;      /* Auction.PanelBitmapDC */
extern uint16_t NEAR AuctionBlitSourceDC;
extern uint16_t NEAR AuctionBidderSeat;    /* Auction.BidderSeat */
extern uint8_t NEAR AuctionSavedOnlyByte;  /* Auction.SavedOnlyByte */
extern uint8_t NEAR AuctionPressedRegion;  /* Auction.PressedRegion */
extern uint8_t NEAR AuctionTitleCollapsed; /* Auction.TitleCollapsed */
extern int32_t NEAR AuctionLastBidAmount;  /* Auction.LastBidAmount */
extern int NEAR AuctionPhase;              /* Auction.Phase */
extern int32_t NEAR AuctionTicks;          /* Auction.Ticks */
extern int32_t NEAR AuctionLimit;          /* Auction.Limit */
extern uint8_t NEAR AuctionActive;         /* Auction.Active */
typedef uint8_t TAuctionText[31];          /* string[30] */
extern TAuctionText *NEAR AuctionTexts;
extern uint16_t NEAR AuctionStageSpriteFrame, NEAR AuctionSideSpriteFrame;
extern uint8_t NEAR AuctionStageSpriteAnimating, NEAR AuctionSideSpriteAnimating;
extern TObject NEAR SabotageActions;
/* MAP.SabotageActionsPtr rows, as far as the C reads them */
typedef struct {
    uint8_t Texts[546];
    int32_t Cost;
    uint16_t AllowedBuildingKinds[6];
} TSabotageAction;
extern TSabotageAction *NEAR SabotageActionTable; /* MAP.SabotageActionsPtr */
extern struct TSabowin *NEAR SabotageFormPtr;     /* PPointerSlot(@MAP.SabotageWindowStorage)^ */
extern struct TSabowin *NEAR SaboForm;            /* SabotageWindowState.Form */
extern void *NEAR SabotageWindowStorage;          /* SabotageWindowState.Form */
extern void *NEAR SaboBackgroundBitmap;           /* SabotageWindowState.BackgroundBitmap */
extern void *NEAR SaboPressedButtonBitmap;        /* SabotageWindowState.PressedButtonBitmap */
extern uint8_t NEAR SabotagePressedControlIndex;  /* SabotageWindowState.PressedControlIndex */
extern TObject NEAR SabotageDetailLabels;         /* SabotageWindowState.DetailLabels */
extern void *NEAR GameCalendar;
extern TObject NEAR FontGlyphColumns;
extern TObject NEAR FontGlyphAdvances;
extern uint8_t *NEAR FontGlyphColumnBytes; /* FontGlyphColumns, by character */
extern uint8_t *NEAR FontGlyphAdvanceBytes;
extern void *NEAR FontBitmap;
extern struct TInfoGroupLayout *NEAR InfoBoxGroupLayouts;
extern struct TInfoBoxButton *NEAR InfoBoxButtonTable; /* MAP.InfoBoxTables.Buttons */
typedef uint8_t TInfoGroupButtonMask[9];               /* one flag per button */
extern TInfoGroupButtonMask *NEAR InfoBoxGroupButtonMasks;
extern TObject NEAR InfoBoxModeGroupMasks;
typedef uint8_t TInfoModeGroups[8];                  /* one flag per button group */
extern TInfoModeGroups *NEAR InfoBoxModeGroups;      /* InfoBoxModeGroupMasks */
typedef uint8_t TInfoCategoryName[0x1A];             /* string[25] */
extern TInfoCategoryName *NEAR InfoBoxCategoryNames; /* MAP.InfoBoxTables */
extern struct TInfoBoxState *NEAR InfoBoxFormPtr;
extern struct TDateimenue *NEAR FileMenuForm;         /* MAP.FileMenuState.FormPtr */
extern struct TDateimenue *NEAR FileMenuStateFormPtr; /* MAP.FileMenuState.FormPtr */
extern void *NEAR FileMenuBackgroundBitmapPtr;        /* MAP.FileMenuState.BackgroundBitmapPtr */
extern uint8_t NEAR FileMenuNameEntryAction;
extern uint8_t NEAR FileMenuPressedRegion;
extern TMapFileNameNode *NEAR FileMenuMapNameHead; /* MAP.FileMenuState.MapNameHead */
extern uint8_t NEAR FileMenuMapListCount;
extern uint8_t NEAR TerrainMapHeader[]; /* SCHLUSS.Data2E00 */
extern uint8_t NEAR TerrainMapTrailer[];
extern uint16_t NEAR FileMenuMapCount;        /* MAP.FileMenuState.MapCount */
extern uint8_t NEAR FileMenuMapListCached;    /* MAP.FileMenuState.MapListCached */
extern struct TEndeform *NEAR EndFormPtr;     /* MAP */
extern void *NEAR EndBackgroundBitmapPtr;     /* MAP.EndMenuResources.BackgroundBitmapPtr */
extern void *NEAR EndPressedButtonsBitmapPtr; /* MAP.EndMenuResources.PressedButtonsBitmapPtr */
extern uint8_t NEAR EndMenuPressedControlId;  /* MAP.EndMenuResources.PressedControlId */
extern struct TKompassform *NEAR CompassFormPtr;
extern struct TDummyForm *NEAR DummyFormPtr;
extern struct TFernseher *NEAR MonitorFormPtr;
extern uint8_t NEAR NewsVideoPlaying;
extern uint8_t NEAR NewsSpeechOpen;
extern uint8_t NEAR NewsCenterOnEvent; /* MAP */
extern TObject NEAR NewsMediaNamesPtr;
extern uint8_t *NEAR NewsTitleTextPtr;            /* PSharedMonitorHeader */
extern uint8_t NEAR NewsQueueEmptyFlag;           /* MAP */
extern int NEAR NewsWindowLeft;                   /* MAP, NewsWindowTop follows */
extern uint16_t NEAR SelectedNewsIndex;           /* MAP */
extern struct TNewsQueueEntry *NEAR NewsQueuePtr; /* 26 entries */
extern TObject NEAR NewsTemplateTablePtrs[3];
extern uint8_t NEAR NewsPressedRegion; /* MAP.NewsPressedRegionStorage */
extern void *NEAR NewsWindowBackgroundBitmap;
extern void *NEAR NewsTitleBackgroundBitmap;
extern uint16_t NEAR NewsTitleSourceDC;
extern uint16_t NEAR NewsTitleDestDC;          /* MAP.NewsCanvasHandleBytes: Source, Dest */
extern uint8_t NEAR NewsMonitorCloseRequested; /* MAP */
extern uint8_t NEAR NewsMonitorInputReady;
extern uint16_t NEAR LatestNewsSlotIndex; /* MAP */
extern void *NEAR NewsButtonStripBitmap;
extern uint16_t NEAR NewsButtonStripCanvasHandle; /* MAP.NewsButtonStripCanvasHandleStorage */
extern void *NEAR NewsAnimationBitmap;
extern uint8_t NEAR NewsPlaybackStateBytes[6];
typedef uint8_t TSlopeRotationRow[19]; /* one map facing */
extern TSlopeRotationRow *NEAR SlopeRotationTablePtr;
extern TObject NEAR RotatedRiverTilesPtr;
extern TObject NEAR RotatedRoadTilesPtr;
extern TObject NEAR RowStepXTablePtr;
extern TObject NEAR RowStepYTablePtr;
extern TObject NEAR ColumnTileXOffsetsPtr;
extern TObject NEAR RowTileXOffsetsPtr;
extern TObject NEAR ColumnTileYOffsetsPtr;
extern TObject NEAR RowTileYOffsetsPtr;
extern TObject NEAR RenderRatingMarkRectsPtr;
extern TObject NEAR RenderOwnerMarkRectsPtr;
extern struct TStartform *NEAR StartFormPtr;
extern uint8_t NEAR StartScenarioDescriptions[][256]; /* MAP: string[255] per scenario */
extern struct TLadenForm *NEAR LoadGameFormPtr;
extern TMapFileNameNode *NEAR MapFileHead;        /* MapFileCache.Head */
extern uint16_t NEAR MapFileCount;                /* MapFileCache.Count */
extern uint8_t NEAR MapFileListCached;            /* MapFileCache.Loaded */
extern struct TOptionenform *NEAR OptionsFormPtr; /* MAP.OptionsFormSlot.FormPtr */
extern struct Thighscoreform *NEAR HighscoreFormPtr;
#define HIGH_SCORE_ROWS 10
extern THighScoreRow *NEAR HighScoreTablePtr; /* [Row][Category] */
extern uint8_t NEAR SelectedHighScoreCategory;
extern TObject NEAR HighScoreCaptionsPtr;
extern struct TEndingWindowView *NEAR EndingFormPtr;
extern struct TEndingWindowView *NEAR EndingWindow;
extern uint8_t NEAR MusicTrackEnabledFlags[];
extern uint16_t NEAR SelectedMusicTrack;
extern uint16_t NEAR SelectedTrack;
extern int32_t NEAR SavedMusicPosition;
extern struct TFinanceWindowState *NEAR FinanceMenuFormPtr;
extern struct TPlacementNode *NEAR PlacementHead; /* MAP.PlacementHeadOffset */
extern void *NEAR PlacementHeadOffset;
extern struct TRegionState *NEAR RegionAccountingCursor;
extern int8_t NEAR ScenarioStateFlags[];               /* DATEN; [0] is the scenario being played */
extern uint8_t NEAR StockInitializedBuildingKinds[32]; /* DATEN, sets of building kinds */
extern uint8_t NEAR ResetAmountBuildingKinds[32];
extern uint8_t NEAR RevenueRateCappedBuildingKinds[32];    /* StockInitializedBuildingKinds */
extern struct TRegionState *NEAR RegionHead;               /* MAP.RegionHeadOffset */
extern struct TRegionChildNode *NEAR FirstRegionChildHead; /* MAP.FirstRegionChildHeadOffset */
extern void *NEAR FirstRegionChildHeadOffset;
extern struct TRegionChildNode *NEAR SecondRegionChildHead; /* MAP.SecondRegionChildHeadOffset */
extern void *NEAR SecondRegionChildHeadOffset;
extern uint16_t NEAR PlacementCount;
extern uint16_t NEAR PlacementNodeCount;
extern uint16_t NEAR FirstRegionChildCount;
extern uint16_t NEAR SecondRegionChildCount;
extern TObject NEAR GlobalStatisticsState;
/* MAP.TActorStatusTable: per actor, 1..8. */
typedef struct {
    uint8_t AdvertisingLevels[8];
    int32_t WeightedValueRatioAverages[8];
    uint8_t ClassCapacityRatioScores[8], Ratings[8], UnusedActorValues[8];
    int32_t ClassZeroValueTotals[8], ClassOneOrTwoValueTotals[8];
    uint8_t BankruptcyEventIssued[8];
} TActorStatusTable;
extern struct TGlobalStatisticsView *NEAR GlobalStatistics; /* WORLDOBJ.GlobalStatisticsSlot.State */
extern TActorStatusTable *NEAR ActorStatusPtr;
extern int32_t NEAR RepairCostFactor;        /* MAP.FinanceTerms */
extern int32_t NEAR CompanyChargeMultiplier; /* MAP.FinanceTerms */
extern int32_t NEAR AILoanStep;              /* MAP.FinanceTerms */
extern int32_t NEAR LoanLimit;
extern int32_t NEAR InitialFunds;
extern int32_t NEAR LoanChargeFactor;
extern int32_t NEAR ActorBalances[]; /* MAP.ActorLedgerAndWave.Balances, [1..8] */
extern int32_t NEAR LoanBalances[];
extern int32_t NEAR LoanCharges[];
extern int32_t NEAR ClassZeroCounts[];
extern uint8_t NEAR ActorLoanRequestFlags[8];
extern uint16_t NEAR PrimaryWaveDivisor;
extern uint16_t NEAR SecondaryWaveDivisor;
extern void *NEAR MenuWindowOffset;       /* the menu window slot */
extern struct Tumenuform *NEAR MenuState; /* MenuWindowOffset as PMenuWindowState */
extern uint16_t NEAR MenuMode;
extern int NEAR MenuSelectedIndex;
extern struct TMenuEntryView **NEAR MenuEntries;
extern int NEAR MenuLastEntryIndex;
extern TObject NEAR CompactActorFrameTablePtr;
extern uint16_t NEAR ToolPreviewActorCount; /* ToolPreviewState.ActorCount */
/* MAP.TActorRuntimeStateView: one 40-byte actor slot. */
typedef struct {
    uint16_t TileX, TileY, PixelOffsetX, PixelOffsetY, KindSpecificSelector, SpriteIndex;
    uint16_t ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight;
    uint8_t UnusedSlotFlag, SkipOcclusionAndTileCleanup, Visible;
    uint8_t Kind;
    uint16_t KindSpecificState; /* the low byte is TObjectSlotView.LayerValue */
    int32_t KindSpecificValue;
    uint16_t KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord;
} TObjectSlotView;
extern TObjectSlotView *NEAR ToolPreviewSlots; /* reserved actor slots */
extern TObjectSlotView *NEAR Slots;            /* MAP.Slots */
extern TObject NEAR ActorFrameTable;
extern TObject NEAR TerrainTransitionsPtr;
extern uint8_t (*NEAR NextPathStates)[4]; /* TerrainTransitionsPtr^: road terrain kind, direction */
extern TObject NEAR ActorCoordinateFrameTablePtr;
extern TObject NEAR ActorSpriteMetricsTablePtr;
/* ANIM.TByteAnimationFrame, a road actor's pixel offsets and heading; ANIM.TAnimationFrame, the same as words */
typedef struct {
    uint8_t X, Y, Direction, StepAction;
} TByteAnimationFrame;
typedef struct {
    int X, Y, Direction;
} TAnimationFrame;
typedef struct {
    int Height, Width, Unread[9];
} TAnimationSpriteMetrics;
extern TByteAnimationFrame (*NEAR ActorFrames)[47];      /* ActorFrameTable^ */
extern TAnimationFrame (*NEAR CompactActorFrames)[16];   /* CompactActorFrameTablePtr^ */
extern TAnimationSpriteMetrics *NEAR ActorSpriteMetrics; /* ActorSpriteMetricsTablePtr^ */
extern TAnimationFrame (*NEAR CoordinateFrames)[31];     /* ActorCoordinateFrameTablePtr^ */
extern int NEAR MotionRows[4][16];                       /* a helicopter's row of CoordinateFrames, by map facing */
extern TPoint NEAR FacingOffsets[4][3];                  /* from an actor's tile, by map facing */
extern int NEAR FacingSpriteBases[4][6];                 /* kinds 53 to 58, by map facing */
extern TPoint NEAR StructureOffsets[4][4];               /* structures 104 to 107, by map facing */
extern TPoint NEAR MissHolidayOffsets[4][2];             /* MissHolidayActorOffsets, by map facing */
extern int NEAR SpriteOffsets[4][8];                     /* TAnimationLookupSpan, by map facing */
extern int NEAR FacingFrameRows[4][40];
extern int NEAR ActorSpriteHalfWidth; /* MAP, with SpriteHalfHeight */
extern int NEAR SpriteHalfHeight;
extern uint16_t NEAR PreviewKindStorage;
extern uint16_t NEAR ActorSlotHighWater;
extern uint16_t NEAR SpawnedWhaleCount;
extern uint16_t NEAR SpawnedSharkCount;
#define ACTOR_SLOT_HIGH_WATER_START 47 /* the scanned actors start here */
extern uint16_t NEAR VisibleActorCount;
extern TVisibleActorEntry *NEAR VisibleActorsPtr;
extern uint16_t NEAR SpriteScratchScreenY; /* MAP.SpriteBackgroundScratch.ScreenY */
extern int32_t NEAR SpawnOriginPosition;
extern int NEAR SpawnOriginLowWord; /* low word of SpawnOriginPosition */
extern int NEAR PointerMouseX;      /* MAP.PointerInput.MouseX */
extern int NEAR MouseX;
extern int NEAR PointerMouseY; /* MAP.PointerInput.MouseY */
extern int NEAR MouseY;
extern int NEAR PointerPreviousMouseX;
extern int NEAR PreviousMouseX;
extern int NEAR PointerPreviousMouseY;
extern int NEAR PreviousMouseY;
extern uint8_t NEAR PointerShiftBits;
extern int32_t NEAR LinePlacementCost; /* MAP.ConstructionCosts.LinePlacementPerTile */
extern uint8_t NEAR DragStartTerrainKind;
extern uint8_t NEAR DragStartSlopeKind;
extern int32_t NEAR EventCompensationAmount;
extern uint8_t NEAR EventCompensationEnabled;
extern int NEAR OilSpillCenterX;
extern int NEAR OilSpillCenterY;
extern TObject NEAR SabotageEventSlotsOffset;
/* SOUND.TBuildingEventSlot */
typedef struct {
    uint8_t Kind;
    int32_t Location;
    uint16_t Delay;
    uint8_t Used;
} TBuildingEventSlot;
extern TBuildingEventSlot *NEAR BuildingEvents; /* MAP.BuildingEventSlotsOffset, indexed from 1 */
/* SOUND.TSabotageEventSlot */
typedef struct {
    uint8_t InitiatingActor, TargetOwner, Kind;
    int32_t Location;
    uint16_t Delay;
    uint8_t Used;
} TSabotageEventSlot;
extern TSabotageEventSlot *NEAR SabotageEvents; /* MAP.SabotageEventSlotsOffset, indexed from 1 */
extern int32_t NEAR AITaskIteration;            /* MAP.AIConstruction.TaskIteration */
extern uint8_t NEAR AIBuildStateText[256];
/* MAP.AIWaitTicks as BAUEN.TActorBuildFixedState, each indexed from 1 */
extern uint16_t NEAR AIWaitTicks[8];
extern uint16_t NEAR AIRedevelopmentTicks[8];
extern uint16_t NEAR AILevelingPhases[8];
extern uint8_t NEAR AITargetHeights[8];
extern uint8_t NEAR AISampledTileOwners[8];
extern uint8_t NEAR LevelingMinHeightSeedBytes[2]; /* DATEN */
extern int32_t *NEAR CandidatePointsPtr;           /* MAP.AIConstruction.CandidatePoints^, indexed from 2 */
extern int32_t *NEAR SearchSeedPointsPtr;          /* MAP.AIConstruction.SearchSeedPoints^, indexed from 2 */
extern int32_t *NEAR RouteStartPointsPtr;          /* MAP.AIConstruction.RouteStartPoints^, indexed from 2 */
extern TObject NEAR RouteStartPoints;
extern TObject NEAR RouteStartDirections;
extern TPoint *NEAR RouteStartCoordinates;     /* MAP.AIConstruction.RouteStartPoints^, indexed from 2 */
extern uint8_t *NEAR RouteStartDirectionBytes; /* MAP.AIConstruction.RouteStartDirections^, indexed from 2 */
extern TObject NEAR ConstructionActorWordTables[4];
extern uint16_t *NEAR AITaskWords[4];                    /* ConstructionActorWordTables, each ^ indexed from 2 */
extern struct TBuildingChoiceRule *NEAR AIBuildingRules; /* MAP.AIBuildingRulesTablePtr */
extern uint8_t (*NEAR AIBuildingRuleRows)[7];            /* the same rows as bytes */
extern uint8_t *NEAR AIBuildStateTablePtr;
extern uint8_t *NEAR AITaskStateTablePtr; /* PActorByteTable, indexed from 2 */
extern TObject NEAR AIChosenCategoryTablePtr;
extern uint8_t *NEAR AIChosenCategories; /* AIChosenCategoryTablePtr^, indexed from 2 */
extern TObject NEAR AIBuildBeforeCoverageFlags;
extern uint8_t *NEAR AIBuildBeforeCoverageFlagBytes; /* AIBuildBeforeCoverageFlags^, indexed from 2 */
extern TObject NEAR AIInitialRouteFlags;
extern uint8_t *NEAR AIInitialRouteFlagBytes; /* AIInitialRouteFlags^, indexed from 2 */
extern uint8_t *NEAR AIChosenBuildingTablePtr;
extern TObject NEAR AIBuildStepStateTablePtr;
extern uint8_t (*NEAR AIBuildStepStates)[12];               /* AIBuildStepStateTablePtr^, indexed from 2 */
extern struct TBuildStepCounters *NEAR AIBuildStepCounters; /* likewise */
extern TCoordinateQueue *NEAR FootprintRouteQueues;
extern TCoordinateQueue *NEAR RouteCandidateQueues; /* MAP.AIQueues, indexed from 2 */
extern TObject NEAR BuildingChoiceBuckets;
extern void *NEAR MapWorkspacePointers[18];
extern TObject NEAR MapWorkspaceGrids[18];       /* MapWorkspacePointers, as FreeMem arguments */
extern struct TCreditform *NEAR CreditWindowPtr; /* MapWorkspacePointers[CreditWindowSlot] */
extern struct TOverviewWindowView *NEAR OverviewMapFormPtr;
extern int32_t NEAR WaveHandles[43];            /* wave mixer handles by sound effect, 1..42 used */
extern uint16_t NEAR SoundReplayCountdowns[42]; /* by sound effect, from 1 */
extern uint16_t NEAR SoundReplayDelays[43];     /* by sound effect, 1..42 used */
extern uint16_t NEAR WaveMixSession;
extern uint8_t NEAR WaveMixerActive;
extern int32_t NEAR CurrencyFactor;                   /* MAP.CurrencyDisplayState.Factor */
extern struct THelpform *NEAR ContextHintFormPointer; /* MAP.ContextHintFormSlot.FormPointer */
typedef uint8_t TCaption[256];                        /* string */
extern TCaption *NEAR StatusMessagesPtr;              /* indexed from 1 */
extern TCaption *NEAR CommonCaptionsPtr;              /* MAP.SharedTextPointers.CommonCaptionsPtr */
extern uint8_t *NEAR CurrencyTextPtr;                 /* MAP.SharedTextPointers.CurrencyTextPtr */
extern uint8_t *NEAR SabotageHeadingPtr;              /* MAP.SharedTextPointers */
extern uint8_t *NEAR SabotageCancelPtr;
extern uint8_t *NEAR SabotageApplyPtr;
extern TObject NEAR BuildingCategoryNamesPtr;
extern TCaption *NEAR BuildingCategoryNames; /* BuildingCategoryNamesPtr^ */
extern TObject NEAR BuildingShortNamesPtr;
extern TCaption *NEAR BuildingShortNames; /* MAP.BuildingShortNamesPtr */
extern TObject NEAR BuildingLongNamesPtr;
extern TCaption *NEAR BuildingLongNames; /* BuildingLongNamesPtr^ */
extern TObject NEAR BuildingPricesPtr;
extern TObject NEAR BuildingAttributesPtr;
/* GFX.TPlacementTileRuleView: one structure kind's building rules. */
typedef struct {
    int InitialCountdown, BuildTime;
    uint16_t Category;
    int Capacity;
    uint16_t BaseScore, ClassID, BuildChoiceExclusionCode;
    uint16_t TerrainPlacementRule, SlopePlacementRule;
    int CoarseMapScalePercent;
} TPlacementTileRule;
extern uint16_t (*NEAR BuildingAttributeRows)[10]; /* the same rows as words */
extern TPlacementTileRule *NEAR PlacementRules;    /* MAP.BuildingAttributesPtr */
/* GFX.TBuildingPriceView */
typedef struct {
    int32_t BasePrice, MaintenanceCost, RevenueRate, InitialRevenueRate;
} TBuildingPrice;
extern TBuildingPrice *NEAR BuildingPrices;  /* MAP.BuildingPricesPtr */
extern int32_t (*NEAR BuildingPriceRows)[4]; /* the same rows as LongInts */
/* GFX.TFootprintView */
typedef struct {
    uint16_t VariantCount, QuarterTurnKind;
    int FirstObjectIndex;
    int Width, Height;
    int VariantSpan, FramePeriod;
    uint16_t ObjectSheetIndex;
} TFootprint;
extern TFootprint *NEAR Footprints;       /* MAP.TileRenderDefinitionsPtr */
extern uint16_t (*NEAR FootprintRows)[8]; /* the same rows as words */
extern uint8_t NEAR ClassCategories[13];  /* DATEN, by class id from -1 */
extern int8_t NEAR ClassSlotIndices[12];  /* GFX */
extern TObject NEAR UnusedTextBuffer;
extern TObject NEAR ContextHints;
extern TAuctionText *NEAR ContextHintRows; /* ContextHints^, string[30] each */
extern void *NEAR Application;
extern TObject NEAR ApplicationObject; /* Application, pushed by value as two words */
extern void *NEAR Screen;

#endif
