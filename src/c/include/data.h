/* data.h: the game's data segment, ordered by DS offset. */
#ifndef DATA_H
#define DATA_H

#include "types.h"

extern uint8_t NEAR ActorProcessingOptionBytes[2]; /* [1] = AnimationsEnabled */
extern uint8_t NEAR ActorFrameEnabled;             /* DATEN */
extern uint8_t NEAR ActorUpdateFlags[2];           /* DATEN */
extern uint8_t NEAR MusicSavedOnlyByte;            /* DATEN.MusicOptionsView.SavedOnlyByte */
extern int NEAR UnusedHelpSetting;                 /* DATEN */
extern uint8_t NEAR Scenario11Objects[32];         /* DATEN.ScenarioKindSets: a set of building kinds */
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
extern int32_t NEAR EndingRatingScore; /* DATEN.EndingScoreState */
extern uint8_t NEAR EndingHasRecordedHighScore;
extern uint8_t NEAR OwnerPaletteIndices[]; /* @DATEN.EndingFinanceColorState[3] */
extern uint8_t NEAR PlayerColorOrder[];
extern int8_t NEAR MapFacing;
extern uint8_t NEAR NextFacing[4], NEAR PreviousFacing[4]; /* DATEN.FacingRotationTables, by MapFacing */
extern uint8_t NEAR MapFacingStorage[2];                   /* MapFacing */
extern uint16_t NEAR TerrainGeneratorMode;
extern uint16_t NEAR EconomyDifficulty;    /* 0..2 */
extern int32_t NEAR StartMenuEconomyLevel; /* DATEN.StartMenuEconomyLevelSnapshot: the slider's value */
extern uint8_t NEAR ScenarioPlayerColorOrder[8], NEAR ScenarioPlayerName[256]; /* MAP.PlayerSetupSnapshot */
extern uint8_t NEAR PendingGeneratedMapFileName[145];                          /* MAP */
#define PLAYER 1                                                               /* the human company */
extern uint16_t NEAR TerrainPresetRowBytes;
extern uint16_t NEAR TerrainPresetColumnBytes;
extern uint16_t NEAR TerrainPresetRow, TerrainPresetColumn;
extern int16_t NEAR TerrainPathPointBounds[13][4]; /* MAP: lowest X and Y, highest X and Y of each path point */
extern uint8_t NEAR CalendarMonthLengths[4][12];   /* by year mod 4 */
extern TMapPoint NEAR MapCorners[4];               /* OBJEKT.GetNearestMapCorner */
extern uint16_t NEAR GeneratedRiverCountBytes;
extern uint16_t NEAR GeneratedRiverCount;
extern uint8_t NEAR StormSurgeActive, NEAR EarthquakeActive, NEAR OilSpillActive; /* DATEN.TerrainEventFlags */
extern uint16_t NEAR ScheduledEventPhase;
extern int NEAR MapImageWidth, NEAR MapImageHeight; /* DATEN, in pixels */
extern int32_t NEAR PackedMapImageDimensions;       /* DATEN: height, width */
extern int32_t NEAR GameSpeedPeriod;
extern uint16_t NEAR StatusMessageTicks;
extern uint8_t NEAR WindowActivationRestoreStorage[2]; /* RestoreGameWindowsOnActivate */
extern uint8_t NEAR RestoreGameWindowsOnActivate;
extern int NEAR ModeBarBounds[][2]; /* DATEN.ModeBarGeometry.Bounds: Left, Right */
extern uint8_t NEAR DeferBackgroundShowToTimer;
extern uint8_t NEAR RenovationPeriods[];
extern uint8_t NEAR RenovationPreviousPeriod[6], NEAR RenovationNextPeriod[6]; /* SCHLUSS.Data3200, by period */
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
typedef uint8_t TShortCaption[21]; /* string[20] */
/* SCHIRM.TMainControlLayoutRow. */
typedef struct {
    int HideControl, Left, Top, Width, Height;
} TMainControlLayoutRow;
extern TMainControlLayoutRow NEAR MainControlLayoutRows[];
/* rows of MainControlLayoutRows */
#define WINDOW_ROW 0
#define HEADING_IMAGE_ROW 2
#define INFO_STRIP_ROW 4
#define BUTTON_IMAGE_ROW 5
#define MAIN_MAP_IMAGE_ROW 6
#define VERTICAL_SCROLLBAR_ROW 7
#define STATUS_STRIP_ROW 8
#define HORIZONTAL_SCROLLBAR_ROW 9
#define COMPASS_BUTTON_ROW 10
extern int NEAR TitleRowHeight;          /* MainControlLayoutRows[WindowRow].Height */
extern uint16_t NEAR HeadingRowWidth;    /* MainControlLayoutRows[HeadingImageRow].Width */
extern uint8_t NEAR ActorUpdatesEnabled; /* DATEN.ActorProcessingOptions */
extern int8_t NEAR FinanceItemHints[], NEAR OverviewItemHints[],
    NEAR MainMenuItemHints[];                 /* SCHIRM.Data1600 + 27h, 26h, 3Ch: rows of ContextHintRows */
extern uint8_t NEAR PadData1600_0000_L0000[]; /* Tables (SCHIRM.Data1600); SabotageKeyboardOrder at 0x130 */
extern int NEAR AuctionRegionBounds[][4];     /* auction window region bounds: Left, Top, Right, Bottom */
extern int NEAR AuctionRegions[][4];          /* Tables.AuctionRegions: Left, Top, Right, Bottom */
extern int NEAR SaboButtonBounds[][4];        /* Tables.SabotageControlBounds: Left, Top, Right, Bottom */
extern int NEAR SabotageControlBounds[][4];   /* Tables.SabotageControlBounds: Left, Top, Right, Bottom */
extern uint8_t NEAR SabotageRowToItem[];      /* Tables.SabotageRowToItem */
/* the VMTs of the file menu's controls */
extern uint8_t NEAR TNativeFileList_VMT[], NEAR TNativeFileListDownButton_VMT[], NEAR TNativeFileListUpButton_VMT[],
    NEAR TNativeFileNameInput_VMT[];
extern uint8_t NEAR TCalendarState_VMT[]; /* object type reference: the VMT's DS offset */
extern int NEAR FileMenuBounds[][4];      /* file menu region bounds: Left, Top, Right, Bottom */
extern int NEAR FileEndMenuBounds[][4];   /* FileEndMenuBoundsBytes: Left, Top, Right, Bottom */
extern int NEAR EndMenuBounds[][4];       /* FileEndMenuBoundsBytes[EndMenuBoundsOffset]: Left, Top, Right, Bottom */
extern uint8_t NEAR FourColumnFrameRotations[4][4]; /* KOMPASS, one row per map facing */
extern uint8_t NEAR SixColumnFrameRotations[4][6];
extern int NEAR MonitorControlBounds[][4];  /* KOMPASS shared monitor control bounds: Left, Top, Right, Bottom */
extern uint8_t NEAR TrackFileNames[][13];   /* SCHLUSS.Data3000 playlist: string[12] each */
extern int8_t NEAR FinanceSelectedItems[6]; /* FinanceModeTables.SelectedItem, by view mode */
extern uint8_t NEAR FinancePreviousMode[6]; /* FinanceModeTables, by view mode */
extern uint8_t NEAR FinanceNextMode[6];
extern int8_t NEAR FinanceModeNameIndices[6]; /* rows of ContextHintRows, by view mode */
extern uint8_t NEAR FinanceModeByItem[];      /* FinanceModeTables.ModeByItem, indexed by item */
extern uint8_t NEAR Data3C00[];               /* UBERMENU.Data3C00: ANIM ControlData */
extern TPoint NEAR StepDeltas[5];             /* ANIM.ControlData.Deltas */
/* ANIM.TAnimationFrameRange */
typedef struct {
    int LastFrame, InitialFrame;
} TAnimationFrameRange;
extern TAnimationFrameRange NEAR
    CoordinateFrameRanges[16];           /* ANIM.TAnimationMovementData.Ranges in UBERMENU.Data3600 */
extern int NEAR DetourTurns[8][6];       /* ANIM.ControlData: random orders in which an actor tries to turn */
extern TPoint NEAR MotionDeltas[16];     /* ANIM.TAnimationMovementData.MotionDeltas in UBERMENU.Data3600 */
extern uint8_t NEAR CirclingMotions[25]; /* .StateToMotion: the direction of each leg of a plane's circuit */
extern uint8_t NEAR RouteMotions[16];    /* .DirectionToMotion, by the sides the target lies on; 255 none */
extern int NEAR
    OutlineGeometry[][10]; /* UBERMENU.Data3C00 rows: Width, Height, AndX, AndY, XorX, XorY, OffsetX, OffsetY */
extern int32_t NEAR AccountingTick;          /* .Tick */
extern uint16_t NEAR AccountingDayMark;      /* ProgramAndAccountingStorage: TAccountingStateHeaderView.DayMark */
extern int32_t NEAR BaseLowerTarget;         /* .BaseLower */
extern int32_t NEAR BaseUpperTarget;         /* .BaseUpper */
extern int8_t NEAR AccountingCategoryIndex;  /* MAP */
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
extern int32_t NEAR AccountingTotal, AccountingRemainder;
extern int16_t NEAR AccountingLoopIndex, AccountingFootprintX, AccountingFootprintY; /* MAP: loop counters */
extern int16_t NEAR AccountingTileRating;
extern uint8_t NEAR AccountingRatingBandChanged, AccountingValueBandIndex;
extern int32_t NEAR FirstWeightedScore, SecondWeightedScore; /* MAP */
extern int32_t NEAR CategoryBandRemainders[3][10];           /* MAP */
extern int32_t NEAR CategoryRemainders[];                    /* MAP, from category 3 */
extern int32_t NEAR OwnerLedger[12][8];                      /* ABRECHNE.TAccountingLedgerView, owners from 1 */
extern struct TPlacementNode *NEAR PlacementValueCursor;
extern void *NEAR FirstChildAccountingCursor; /* node type depends on the reader */
extern struct TRegionChildReference *NEAR FirstChildReferenceCursor;
extern struct TRegionChildReference *NEAR SecondChildReferenceCursor;
extern void *NEAR SecondChildAccountingCursor;
extern uint8_t NEAR MusicDirectory[]; /* MAP.MusicDirectoryView.Directory: string */
extern uint8_t NEAR BitmapDirectory[];
#define CREATE_BITMAP(Bitmap) Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT)
#define LOAD_BITMAP(Temp, Name, Bitmap) /* a file of BitmapDirectory, its path built in Temp */                        \
    TGraphic__LoadFromFile((PStrLoad(Temp, BitmapDirectory), PStrCat(Temp, Name), Temp), Bitmap)
extern uint8_t NEAR InstallationDirectory[];
#ifdef ENGLISH
extern uint8_t NEAR UpgradeDirectoryPath[];
#endif
extern uint8_t NEAR ScenarioDirectory[]; /* MAP.MapScenarioSoundPaths.ScenarioDirectory */
extern uint8_t NEAR LowQualitySound;     /* MAP.GraphicResources.LowQualitySound */
extern uint8_t NEAR GameDataDirectory[];
extern uint8_t NEAR TextDirectory[];                          /* MAP.TextFilesDirectory */
extern uint8_t NEAR MapDirectory[];                           /* MAP.MapScenarioSoundPaths.MapDirectory */
extern uint8_t NEAR MovieDirectory[];                         /* MAP.MovieDirectoryView.Directory */
extern uint8_t NEAR PlayerNames[][256];                       /* DATEN */
extern uint8_t NEAR TileOwnerDisplayNames[][256];             /* DATEN, by owner */
extern int NEAR PlayerNameSelectionStrides[10];               /* DATEN */
extern uint8_t NEAR CDECL WindowGeometryRestoreExclusions[3]; /* typed const set of window indices */
extern uint8_t NEAR FirstOwnerDisplayName[256];               /* DATEN.TileOwnerDisplayNames[1] */
extern uint8_t NEAR StartScenarioModeActive;                  /* MAP */
extern uint8_t NEAR SelectedMapFileName[13];                  /* DATEN: string[12] */
extern uint8_t NEAR SoundDirectory[];                         /* MAP.MapScenarioSoundPaths.SoundDirectory */
extern uint8_t NEAR SpeechDirectory[];                        /* MAP.SpeechDirectoryPaths[0] */
extern uint8_t NEAR SpeechDirectoryPaths[3][145];             /* one per message template */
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
#define ACTIVE_COMPANY 1 /* DATEN.ActiveCompany, the player */
/* messages of TEXTE/FEHLER.TXT, by line: MAP.Status... */
#define STATUS_BUILDING_IN_WAY 1
#define STATUS_ROAD_IN_WAY 2
#define STATUS_ALREADY_DEEP 3
#define STATUS_MAXIMUM_HEIGHT 4
#define STATUS_NEAR_SOUTH_EAST_EDGE 5
#define STATUS_NEAR_NORTH_EAST_EDGE 6
#define STATUS_NEAR_NORTH_WEST_EDGE 7
#define STATUS_NEAR_SOUTH_WEST_EDGE 8
#define STATUS_TERRAIN_TOO_STEEP 10
#define STATUS_WATER_NOT_BUILDABLE 11
#define STATUS_TERRAIN_TOO_UNEVEN 12
#define STATUS_WATER_TOO_DEEP 13
#define STATUS_PLAYER_CANNOT_AFFORD 14
#define STATUS_BRIDGE_IN_WAY 15
#define STATUS_RIVER_IN_WAY 16
#define STATUS_SAND_ONLY 17
#define STATUS_GRASS_ONLY 18
#define STATUS_SHORE_ONLY 19
#define STATUS_LEVEL_GROUND_REQUIRED 20
#define STATUS_CANNOT_BUILD_HERE 21
#define STATUS_OUTSIDE_MAP 22
#define STATUS_NOT_YOUR_PROPERTY 23
#define STATUS_NOT_POSSIBLE 24
#define STATUS_ALREADY_YOURS 25
#define STATUS_SABOTAGE_NOT_POSSIBLE 26
#define STATUS_PALM_ALREADY_HERE 27
#define STATUS_ACTOR_IN_WAY 28
#define STATUS_SPECTATORS_PROTEST 29
#define STATUS_BRIDGE_NOT_POSSIBLE 31
#define CONSTRUCTION_SITE_TILE_KIND 31
#define TOURIST_TILE_KIND 36   /* MAP.TouristTileKind */
#define LAST_INTERIOR_TILE 249 /* MAP.LastInteriorTileIndex */
#define LAST_MAP_TILE 250      /* MAP.LastMapTileIndex */
#define LAST_HALF_TILE 125     /* MAP.LastHalfTileIndex */
#define EDIT_RADIUS 20         /* MAP.EditRadius */
#define EDIT_GRID_SPAN (2 * EDIT_RADIUS + 1)
#define PALM_TREE_TILE_KIND 12    /* MAP.PalmTreeTileKind */
#define SURF_RENTAL_TILE_KIND 109 /* MAP.SurfRentalTileKind */
#define CAMPING_SITE_TILE_KIND 0  /* MAP.CampingSiteTileKind */
/* Terrain base kinds (MAP); roads, their bridges and rivers run on without gaps. */
#define CONSTRUCTION_SITE 31 /* MAP.ConstructionSiteTileKind */
#define SAND_TERRAIN 0
#define GRASS_TERRAIN 1
#define WATER_TERRAIN 2
#define GRASS_SAND_TERRAIN 4
#define FLAT_SLOPE 16 /* TerrainSlopeKindMap */
#define FIRST_ROAD_TERRAIN 10
#define FIRST_GRASS_ROAD_TERRAIN 25
#define LAST_GRASS_ROAD_TERRAIN 39
#define FIRST_RIVER_BRIDGE_TERRAIN 55
#define LAST_RIVER_BRIDGE_TERRAIN 58
#define LAST_RIVER_TERRAIN 94
#define FIRST_BRIDGE_SPAN_TERRAIN 95
#define LAST_BRIDGE_SPAN_TERRAIN 100
#define TILE_DISTANCE_NOT_FOUND 0xFFFF /* DATEN.TileDistanceNotFound */
/* Scenario indices (DATEN.Scenario*). */
#define SCENARIO_RETIREMENT 0
#define SCENARIO_MONEY 1
#define SCENARIO_GUESTS 2
#define SCENARIO_KING 3
#define SCENARIO_LUXURY 4
#define SCENARIO_SURFER 5
#define SCENARIO_ECO 6
#define SCENARIO_TUTORIAL 7
#define SCENARIO_EAST_FRISIA 8
#define SCENARIO_CAMPER 9
#define SCENARIO_BED_AND_BREAKFAST 10
#define SCENARIO_PR_MIRACLE 11
#define SCENARIO_HURRY 12
#define SCENARIO_CHALLENGE 13
/* Timed event kinds (DATEN.TimedEvent*). */
#define TIMED_EVENT_IMMEDIATE_AUCTION 0
#define TIMED_EVENT_DELAYED_AUCTION 1
#define TIMED_EVENT_DISASTER 2
#define TIMED_EVENT_REPEATING_AUCTION 3
#define TIMED_EVENT_NEWS_ONLY 4
#define TIMED_EVENT_REPEATING_URGENT_AUCTION 5
#define TIMED_EVENT_UNLOCK_BUILDING 6
/* Startup timer stages (DATEN.StartupStage*). */
#define STARTUP_STAGE_INIT_RESOURCES 100
#define STARTUP_STAGE_CONFIGURE_DISPLAY 110
#define STARTUP_STAGE_BEFORE_INTRO 300
#define STARTUP_STAGE_START_INTRO_MOVIE 400
#define STARTUP_STAGE_POLL_INTRO_MOVIE 410
#define STARTUP_STAGE_STOP_INTRO_MOVIE 420
#define STARTUP_STAGE_OPEN_TITLE_MIDI 422
#define STARTUP_STAGE_PLAY_TITLE_MIDI 424
#define STARTUP_STAGE_SHOW_TITLE_SPLASH 430
#define STARTUP_STAGE_WAIT_TITLE_SPLASH 440
#define STARTUP_STAGE_LOAD_MENU_BACKDROP 450
#define STARTUP_STAGE_OPEN_START_MENU 500
#define STARTUP_STAGE_GENERATE_CUSTOM_MAP 700
#define STARTUP_STAGE_FINISH_START_MENU 1000
#define STARTUP_STAGE_START_TITLE_MOVIE 1111
#define STARTUP_STAGE_POLL_TITLE_MOVIE 1113
#define STARTUP_STAGE_STOP_TITLE_MOVIE 1120
#define STARTUP_STAGE_RELOAD_MENU_BACKDROP 1130
#define STARTUP_STAGE_SHOW_MENU_BACKDROP 1140
#define STARTUP_STAGE_SHOW_PROGRESS 1200
#define STARTUP_STAGE_GENERATE_TERRAIN 1210
#define STARTUP_STAGE_LOAD_GAME_RESOURCES 1220
#define STARTUP_STAGE_IDLE_BEFORE_SESSION 1225
#define STARTUP_STAGE_ENTER_GAME 1500
/* Main-screen mode bar buttons and map tools (MAP.ModeButton*, MAP.MapTool*). */
#define MODE_BUTTON_FILE_MENU 0
#define MODE_BUTTON_PAUSE 1
#define MODE_BUTTON_OPTIONS 2
#define MODE_BUTTON_NEWS_MONITOR 3
#define MODE_BUTTON_FINANCES 4
#define MODE_BUTTON_OVERVIEW_MAP 5
#define MAP_TOOL_RAISE_TERRAIN 6
#define MAP_TOOL_LOWER_TERRAIN 7
#define MAP_TOOL_DEMOLISH 8
#define MAP_TOOL_CONSTRUCTION_LINE 16
#define MAP_TOOL_SABOTAGE 21
#define MAP_TOOL_POINTER 22
/* Indices into SharedButtonBitmaps (MAP.SharedBitmap*). */
#define SHARED_BITMAP_CLOSE 0
#define SHARED_BITMAP_CLOSE_PRESSED 1
#define SHARED_BITMAP_BUTTON 2
#define SHARED_BITMAP_BUTTON_PRESSED 3
#define SHARED_BITMAP_LIST 4
#define SHARED_BITMAP_SCROLL_DOWN 5
#define SHARED_BITMAP_SCROLL_DOWN_PRESSED 6
#define SHARED_BITMAP_SCROLL_UP 7
#define SHARED_BITMAP_SCROLL_UP_PRESSED 8
/* Feature, overlay, news, scenario, finance, and window indices (DATEN.*). */
#define FEATURE_CONTEXT_HINTS 0
#define FEATURE_SOUND_EFFECTS 1
#define FEATURE_WAVE_AUDIO_AVAILABLE 2
#define FEATURE_AUCTION_START_PROMPT 3
#define FEATURE_AUTO_FINANCE_DISPLAY 4
#define FEATURE_DISASTERS 5
#define MAP_OVERLAY_OWNERSHIP 0
#define MAP_OVERLAY_RATING 1
#define ECONOMY_DIFFICULTY_EASY 0
#define ECONOMY_DIFFICULTY_NORMAL 1
#define ECONOMY_DIFFICULTY_HARD 2
#define NEWS_AUDIO_ENABLED_FLAG 0
#define GAME_PAUSED_FOR_NEWS_FLAG 1
#define ACTIVE_SCENARIO_INDEX_FLAG 0
#define SCENARIO_CHEAT_USED_FLAG 1
#define FREE_BUILD_MODE_FLAG 0
#define SCENARIO_WON_FLAG 1
#define FINANCE_AUTO_COMPENSATION_FLAG 2
#define WINDOW_INDEX_AUCTION 0
#define WINDOW_INDEX_BUILD_MENU 1
#define WINDOW_INDEX_FILE_MENU 2
#define WINDOW_INDEX_END_MENU 3
#define WINDOW_INDEX_FINANCE_MENU 4
#define WINDOW_INDEX_CONTEXT_HINT 5
#define WINDOW_INDEX_HIGH_SCORE 6
#define WINDOW_INDEX_INFO_BOX 7
#define WINDOW_INDEX_COMPASS 8
#define WINDOW_INDEX_MONITOR 9
#define WINDOW_INDEX_OPTIONS 10
#define WINDOW_INDEX_PAUSE 11
#define WINDOW_INDEX_SABOTAGE 12
#define WINDOW_INDEX_MAIN_SCREEN 13
#define WINDOW_INDEX_ENDING 14
#define WINDOW_INDEX_MENU 15
#define WINDOW_INDEX_OVERVIEW_MAP 16
#define FULL_BUILDING_CONDITION 127 /* MAP.FullBuildingCondition */

/* DARSTELL.TTileRenderDefinitionView: one tile kind's render entry. */
typedef struct {
    int VariantCount;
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
/* GFX.TBuildingSpritePosition */
typedef struct {
    int Height, Width;
    int XorX, XorY, AndX, AndY; /* the image and its mask in the bitmap */
    int Lift, ShiftX;
    int OverlayIndex, Behind, GroundFlag, Occlusion;
} TBuildingSpritePosition;
extern TBuildingSpritePosition *NEAR BuildingSpritePositions; /* MAP.BuildingPositionPointerStorage */
extern uint16_t NEAR BitmapCanvasDCs[];                       /* MAP.BitmapCanvases.Values, by bitmap */
extern uint16_t (*NEAR GroundPositionRows)[6];
extern uint16_t (*NEAR GroundNumberRows)[2];
extern uint16_t (*NEAR GraphicPositionRows)[6];
extern uint16_t (*NEAR RoadPositionRows)[6];
extern uint16_t (*NEAR RiverPositionRows)[6];
/* DARSTELL.TGroundSpritePosition: an image and its mask in the ground bitmap */
typedef struct {
    int Height, SourceX, SourceY, Width, MaskX, MaskY;
} TTerrainSpritePosition;
extern TTerrainSpritePosition *NEAR GroundSprites, *NEAR RoadSprites, *NEAR RiverSprites; /* the same tables */
extern TTerrainSpritePosition *NEAR GraphicSprites;
extern uint8_t NEAR SabotageTargetSelectionFlag;
extern int16_t NEAR DisplayWidth;
extern int16_t NEAR DisplayHeight; /* MAP */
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
extern uint8_t NEAR StructureClassEffectExtent;
extern uint8_t NEAR RoadConnectionConversions[]; /* by road tile distance, from -1 (not found) */
typedef uint16_t TRegionIdRow[251];              /* one region id per 2 x 1 tiles */
extern TRegionIdRow *NEAR TileRegionIdHalfMap;
#define REGION_ID_CELL(X, Y) TileRegionIdHalfMap[(uint16_t)(X) / 2][Y]
extern uint16_t NEAR HighestRegionId;
extern uint16_t ViewportOriginX;
extern int16_t NEAR ViewportOriginXSigned;
extern int32_t NEAR PackedViewportOrigin; /* ViewportOriginX, ViewportOriginY */
extern uint16_t ViewportOriginY;
extern int16_t NEAR ViewportOriginYSigned;
extern int16_t NEAR ViewportParityBias;
extern int16_t NEAR ProjectedTileColumn, ProjectedTileRow, ProjectedPixelX, ProjectedPixelY, ElevationPixelOffset;
extern TGridPoint IsometricGrid[11][61];
extern int8_t NEAR MainMenuItemIndex;
extern HDC NEAR PalmAtlasDC;
extern HDC NEAR HouseAtlasDC;
extern uint16_t NEAR Building6Canvas;
extern uint16_t NEAR GroundAnimation2Canvas;
extern uint16_t NEAR Building5Canvas;
extern uint16_t NEAR AutoCanvas; /* MAP.BitmapCanvases */
extern HDC NEAR GroundAtlasDC;
extern uint16_t NEAR Building9Canvas;
extern uint16_t NEAR GroundAnimationCanvas;
extern uint16_t NEAR FlightCanvas;                                  /* MAP.BitmapCanvases */
extern uint8_t NEAR ProjectedCornerHeight, NEAR ProjectedSlopeKind; /* MAP */
/* DATEN.TerrainSlopeHeights: three constants, then the heights */
typedef struct TSlopeHeightHead {
    uint16_t LeadWord;
    uint8_t ThirdByte, Padding;
    int32_t MidLongInt;
} TSlopeHeightHead;
extern TSlopeHeightHead NEAR SlopeHeightHead;
extern int NEAR TerrainSlopeHeights[]; /* DATEN, in pixels, by slope kind */
extern HDC NEAR MainMapCanvasHandle;
extern HDC NEAR MapBackgroundDC; /* the map without actors: MAP.SharedBitmapSlots */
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
extern HDC NEAR ModeButtonCanvasHandle;
extern struct {
    int X, Y;
} SavedMapPointBits;
extern uint8_t NEAR HoldMouseHistory;
/* MAP, only saved and loaded: values the game no longer uses */
extern uint16_t NEAR SavedOnlyWord2, NEAR SavedOnlyWord3, NEAR SavedOnlyWord4, NEAR SavedOnlyWord5, NEAR SavedOnlyWord6;
extern uint16_t NEAR SavedOnlyWord7, NEAR SavedOnlyWord8, NEAR SavedOnlyWord9, NEAR SavedOnlyWord10,
    NEAR SavedOnlyWord11;
extern uint16_t NEAR SavedOnlyWord12, NEAR SavedOnlyWord13, NEAR SavedOnlyWord14, NEAR SavedOnlyWord15;
extern uint16_t NEAR SavedOnlyWord16, NEAR SavedOnlyWord18, NEAR SavedOnlyWord19, NEAR SavedOnlyWord20;
extern uint16_t NEAR SavedOnlyWord23;
extern uint8_t NEAR SavedOnlyWord1[2], NEAR SavedOnlyWord17[2], NEAR SavedOnlyWord21[2], NEAR SavedOnlyWord22[2];
extern void *NEAR SavedOnlyCell;
extern uint8_t NEAR SavedOnlySpan[671];
extern uint16_t NEAR SpriteDescriptorIndex;
extern int16_t NEAR RenderedTileImageHeightStorage;
extern uint16_t NEAR RenderedObjectSheet; /* MAP */
extern uint16_t NEAR RenderedTilePaintedStorage;
extern uint8_t NEAR RenderedTilePainted; /* its low byte */
extern int16_t NEAR ActiveMapToolMode;
extern uint8_t NEAR SelectedConstructionKindStorage[2]; /* SelectedConstructionKindByte */
extern uint16_t NEAR SelectedConstructionKind;          /* the same as a Word */
extern uint16_t NEAR HoveredTileX;
extern int32_t NEAR HoveredTilePosition; /* HoveredTileX, HoveredTileY packed */
extern uint16_t NEAR HoveredTileY;
extern int32_t NEAR SavedOutputVolume; /* MAP.WaveOutputState */
extern int32_t NEAR WaveEffectsVolume;
extern uint8_t NEAR LocaleMode;  /* MAP: 0 German, 1 and 2 English, 3 as 2 with other separators */
#define GAME_LANGUAGE (uint8_t)1 /* the English release tests a constant */
extern int32_t NEAR NewsVolume;
extern int32_t NEAR MidiVolumePercent;
extern int32_t NEAR ScaledMidiVolume; /* both channels */
extern int32_t NEAR StereoVolume;     /* MAP.WaveMixerHintAndCurrencyStorage, both channels */
extern int16_t NEAR DragPreviewStartX;
extern int16_t NEAR DragPreviewStartY;
extern int NEAR DragPreviewEndX;
extern int NEAR DragPreviewEndY;
extern uint8_t NEAR DragPreviewActiveFlag;
extern struct THintergrund *NEAR BackgroundFormPtr;
extern uint8_t NEAR WindowEnabledStates[];      /* MAP.WindowUiState.EnabledStates */
extern void *NEAR SessionControls[];            /* MAP.WindowUiState.References */
extern int8_t NEAR CDECL InfoBoxModesByClass[]; /* SCHIRM.InfoBoxModeLookup, by building class */
extern uint8_t NEAR InfoBoxLatched;             /* MAP.WindowUiState.InfoBoxLatched */
extern int32_t NEAR BlockedTilePosition;        /* BlockedTileX and BlockedTileY as one LongInt */
extern uint16_t NEAR BlockedTileX;
extern uint16_t NEAR BlockedTileY;
extern TObject NEAR StatisticsMatrix;     /* MAP.EconomyModelState.Statistics.StatisticsMatrix */
extern int (*NEAR StatisticsWeights)[10]; /* StatisticsMatrix^ */
extern int32_t NEAR TerrainRaiseToOneCost, NEAR TerrainRaiseAboveOneCost;
extern int32_t NEAR TerrainLowerToZeroCost, NEAR TerrainLowerAboveZeroCost;
extern int32_t NEAR DemolitionCostPerTile; /* MAP.ConstructionCosts.DemolitionPerTile */
extern int32_t NEAR PalmRemovalCost;
extern int32_t NEAR UnevenGroundCost;      /* MAP.EconomyModelState.Statistics */
extern int32_t NEAR AnnualFixedCharge;     /* MAP.EconomyModelState.Statistics.FixedCharge */
extern uint8_t NEAR RoadConnectionDivisor; /* MAP.EconomyModelState */
extern uint8_t NEAR DecayProbabilities[3]; /* MAP.EconomyModelState */
extern int32_t NEAR StatisticsDivisor;     /* MAP.EconomyModelState.Statistics.StatisticsDivisor */
extern TObject NEAR CategoryCapacities;
extern int32_t (*NEAR ActorCategoryCapacities)[13]; /* CategoryCapacities^, by actor from 2 */
extern struct TBuildMenuState *NEAR BuildMenuFormPtr;
extern uint8_t NEAR ModeButtonStates[24];
extern uint16_t NEAR SelectedConstructionKindWord; /* MAP */
extern struct TPauseform *NEAR PauseFormPtr;       /* MapWorkspacePointers[PauseWindowSlot] */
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
#define TIMED_EVENT_COUNT 41
#define BUILDING_AUCTION_EVENT 9             /* TimedEventTable's row */
extern TTimedEventRow *NEAR TimedEventTable; /* MAP.TimedEventTablePtr */
extern void *NEAR TimedEventTablePtr;
extern int32_t NEAR EventClockStorage;
extern int32_t NEAR EventClock;                        /* EventClockStorage */
extern uint16_t NEAR SavedOnlyEventWord;               /* MAP.AuctionDecisions.SavedOnlyEventWord */
extern uint8_t NEAR AuctionStateStorage[126];          /* SelectionState: SelectedSabotageItem at 124 */
extern uint8_t NEAR SavedMainWindowPosition[4];        /* MAP.AuctionDecisions.SavedMainWindowPosition */
extern TPoint NEAR MainWindowPositionBeforeEarthquake; /* SavedMainWindowPosition */
extern struct TAuktionsform *NEAR AuctionForm;         /* Auction.Form */
extern int NEAR AuctionBidder;                         /* Auction.Bidder */
extern int32_t NEAR AuctionAmount0;                    /* Auction.Amounts[0] */
extern int32_t NEAR AuctionAmounts[9];                 /* Auction.Amounts, by actor from 1 */
extern int32_t NEAR AuctionBidLimits[];                /* MAP.AuctionDecisions.BidLimits */
#define AUCTION_BUILDING 21
#define AUCTION_LIQUIDATION 22                  /* of ACTOR_LIQUIDATION_EVENT */
extern int NEAR AuctionSelector;                /* Auction.Selector */
extern void *NEAR AuctionTitleStripWorkBitmap;  /* Auction.TitleStripWorkBitmap */
extern void *NEAR AuctionButtonStripWorkBitmap; /* Auction.ButtonStripWorkBitmap */
extern HDC NEAR AuctionWorkBitmapDC;            /* Auction.WorkBitmapDC */
extern void *NEAR AuctionBackgroundBitmap;      /* Auction.AuctionBackgroundBitmap */
extern void *NEAR AuctionWorkBitmap;            /* Auction.WorkBitmap */
extern void *NEAR AuctionAnimationBitmap;       /* Auction.AuctionAnimationBitmap */
extern void *NEAR AuctionPanelBitmap;           /* Auction.AuctionPanelBitmap */
extern HDC NEAR AuctionBackgroundCopyDC;        /* Auction.BackgroundCopyDC */
extern HDC NEAR AuctionTransferBlitDC;          /* Auction.BlitSourceDC, TransferBlitDC */
extern HDC NEAR AuctionPanelBitmapDC;           /* Auction.PanelBitmapDC */
extern HDC NEAR AuctionBlitSourceDC;
extern HDC NEAR AuctionImageDC, NEAR AuctionAnimationBitmapDC;
extern TPoint NEAR AuctionStageSpritePositions[7]; /* Tables.StageSpritePositions */
extern TPoint NEAR AuctionSideSpritePositions[4];  /* Tables.SideSpritePositions */
extern uint16_t NEAR AuctionBidderSeat;            /* Auction.BidderSeat */
extern uint8_t NEAR AuctionSavedOnlyByte;          /* Auction.SavedOnlyByte */
extern uint8_t NEAR AuctionPressedRegion;          /* Auction.PressedRegion */
extern uint8_t NEAR AuctionTitleCollapsed;         /* Auction.TitleCollapsed */
extern int32_t NEAR AuctionLastBidAmount;          /* Auction.LastBidAmount */
extern int NEAR AuctionPhase;                      /* Auction.Phase */
extern int32_t NEAR AuctionTickStamp;              /* Auction.TickStamp: GetTickCount at the last call */
extern int32_t NEAR AuctionTicks;                  /* Auction.Ticks */
extern int32_t NEAR AuctionLimit;                  /* Auction.Limit */
extern uint8_t NEAR AuctionActive;                 /* Auction.Active */
typedef uint8_t TAuctionText[31];                  /* string[30] */
extern TAuctionText *NEAR AuctionTexts;
extern uint16_t NEAR AuctionStageSpriteFrame, NEAR AuctionSideSpriteFrame;
extern uint8_t NEAR AuctionStageSpriteAnimating, NEAR AuctionSideSpriteAnimating;
extern TObject NEAR SabotageActions;
#define SABOTAGE_PIRANHAS 0 /* MAP's sabotage kinds */
#define SABOTAGE_BOMB 1
#define SABOTAGE_STINK_BOMB 2
#define SABOTAGE_SHARK_DIVER 3
#define SABOTAGE_RATS 4
#define SABOTAGE_RUNWAY_SOAP 5
#define SABOTAGE_CONSTRUCTION_DELAY 6
#define SABOTAGE_SMEAR_CAMPAIGN 7
#define SABOTAGE_ROAD 8
/* MAP.SabotageActionsPtr rows */
typedef struct {
    uint8_t Name[21], ImageName[13], Description[256], UsableOnText[256];
    int32_t Cost;
    uint16_t AllowedBuildingKinds[6];
} TSabotageAction;
extern TSabotageAction *NEAR SabotageActionTable; /* MAP.SabotageActionsPtr */
extern struct TSabowin *NEAR SabotageFormPtr;     /* PPointerSlot(@MAP.SabotageWindowStorage)^ */
extern struct TSabowin *NEAR SaboForm;            /* SabotageWindowState.Form */
extern void *NEAR SabotageWindowStorage;          /* SabotageWindowState.Form */
extern void *NEAR SaboBackgroundBitmap;           /* SabotageWindowState.BackgroundBitmap */
extern void *NEAR SaboPreviewBitmap;              /* SabotageWindowState.PreviewBitmap */
extern void *NEAR SaboPressedButtonBitmap;        /* SabotageWindowState.PressedButtonBitmap */
extern uint8_t NEAR SabotagePressedControlIndex;  /* SabotageWindowState.PressedControlIndex */
extern TShortCaption *NEAR SabotageDetailTexts;   /* SabotageWindowState.DetailLabels */
extern int8_t NEAR SelectedSabotageItem;          /* SelectionState */
extern TObject NEAR SabotageDetailLabels;         /* SabotageWindowState.DetailLabels */
extern void *NEAR GameCalendar;
extern TObject NEAR FontGlyphColumns;
extern TObject NEAR FontGlyphAdvances;
extern uint8_t *NEAR FontGlyphColumnBytes; /* FontGlyphColumns, by character */
extern uint8_t *NEAR FontGlyphAdvanceBytes;
extern void *NEAR FontBitmap;
extern HDC NEAR FontCanvasHandle;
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
extern struct TNewsMediaName *NEAR NewsMediaNames; /* the same 90 rows, by message kind */
extern uint8_t *NEAR NewsTitleTextPtr;             /* PSharedMonitorHeader */
extern uint8_t NEAR NewsQueueEmptyFlag;            /* MAP */
extern int16_t NEAR NewsWindowLeft;                /* MAP */
extern int16_t NEAR NewsWindowTop;
extern int16_t NEAR SelectedNewsIndex;            /* MAP */
extern struct TNewsQueueEntry *NEAR NewsQueuePtr; /* 26 entries */
extern TObject NEAR NewsTemplateTablePtrs[3];
extern uint8_t NEAR NewsPressedRegion; /* MAP.NewsPressedRegionStorage */
extern void *NEAR NewsWindowBackgroundBitmap;
extern void *NEAR NewsTitleBackgroundBitmap;
extern void *NEAR NewsEntryPhoto; /* MAP.NewsEntryPhotoPtrStorage: TBitmap */
extern HDC NEAR NewsBackDC;       /* MAP.NewsCanvasHandleBytes, third */
extern HDC NEAR NewsTitleSourceDC;
extern HDC NEAR NewsTitleDestDC;               /* MAP.NewsCanvasHandleBytes: Source, Dest */
extern uint8_t NEAR NewsMonitorCloseRequested; /* MAP */
extern uint8_t NEAR NewsMonitorInputReady;
extern int16_t NEAR LatestNewsSlotIndex;            /* MAP */
extern uint16_t NEAR NewsCategoryByMessageKind[90]; /* KOMPASS: 0 to 3 index the news options, 4 always shows */
extern void *NEAR NewsButtonStripBitmap;
extern HDC NEAR NewsButtonStripCanvasHandle; /* MAP.NewsButtonStripCanvasHandleStorage */
extern void *NEAR NewsAnimationBitmap;
extern uint8_t NEAR NewsPlaybackStateBytes[6];
extern HDC NEAR NewsSpriteDC;          /* MONITOR Playback.SpriteCanvasHandle: NewsPlaybackStateBytes[0..1] */
extern int32_t NEAR NewsPlaybackPhase; /* MONITOR Playback.Phase: NewsPlaybackStateBytes[2..5] */
extern uint8_t NEAR NewsAutoPlaybackActive;
extern uint8_t NEAR NewsSpeechStartState; /* MAP.NewsSpeechStartStateBytes[0] */
extern uint8_t NEAR NewsSpeechStartStateBytes[2];
extern int32_t NEAR NewsPlaybackStartTick;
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
extern void *NEAR RenderRatingMarkRectsPtr;
extern void *NEAR RenderOwnerMarkRectsPtr;
/* the render tables as their loader fills them, by map facing (the marks' by zoom level, from 1) */
extern uint8_t (*NEAR RiverRotationRows)[40];
extern uint8_t (*NEAR RoadRotationRows)[45];
extern int (*NEAR RowStepsX)[2], (*NEAR RowStepsY)[2];
extern int (*NEAR ColumnOffsetsX)[2][20], (*NEAR ColumnOffsetsY)[2][20];
extern int (*NEAR RowOffsetsX)[2][27], (*NEAR RowOffsetsY)[2][27];
extern int (*NEAR RatingMarkRectWords)[11][12];                                        /* three rectangles, by rating */
extern int (*NEAR OwnerMarkRectWords)[8][12];                                          /* the same, by owner from 1 */
extern TBuildingSpritePosition (*NEAR RatingMarkRects)[11], (*NEAR OwnerMarkRects)[8]; /* the same tables */
extern int NEAR HalfTileWidths[2]; /* KOMPASS.Data1A00_0000 + 138: how much of a tile's left and right half shows */
extern struct TStartform *NEAR StartFormPtr;
extern uint8_t NEAR StartNormalModeCaption[256]; /* MAP */
extern uint8_t NEAR StartScenarioModeCaption[256];
extern uint8_t NEAR StartScenarioDescriptions[][256]; /* MAP: string[255] per scenario */
extern struct TLadenForm *NEAR LoadGameFormPtr;
extern TMapFileNameNode *NEAR MapFileHead;        /* MapFileCache.Head */
extern uint16_t NEAR MapFileCount;                /* MapFileCache.Count */
extern uint8_t NEAR MapFileListCached;            /* MapFileCache.Loaded */
extern struct TOptionenform *NEAR OptionsFormPtr; /* MAP.OptionsFormSlot.FormPtr */
extern struct Thighscoreform *NEAR HighscoreFormPtr;
#define HIGH_SCORE_ROWS 10
extern THighScoreRow *NEAR HighScoreTablePtr; /* [Row][Category] */
extern int8_t NEAR SelectedHighScoreCategory;
extern TObject NEAR HighScoreCaptionsPtr;
extern TCaption *NEAR HighScoreCaptions; /* the same 16 lines */
#ifdef ENGLISH
extern TLegacyHighScoreRow *NEAR LegacyHighScoreTablePtr;
extern TCaption *NEAR AdditionalHighScoreCaptionsPtr;
#endif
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
    /* lodging and facility capacity totals; field names kept for pas2bcc 1-based array folding */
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
extern int32_t NEAR GuestCounts[];
extern uint8_t NEAR ActorLoanRequestFlags[8];
extern int NEAR PrimaryWaveDivisor;
extern int NEAR SecondaryWaveDivisor;
extern void *NEAR MenuWindowOffset;       /* the menu window slot */
extern struct Tumenuform *NEAR MenuState; /* MenuWindowOffset as PMenuWindowState */
extern uint16_t NEAR MenuMode;
extern int16_t NEAR MenuSelectedIndex;
extern TObject NEAR MenuEntriesPtr;   /* MenuEntries, MENU_ENTRIES_BYTES */
extern TCaption *NEAR MenuTextLines;  /* MAP.MenuTextTablePointer */
extern TObject NEAR MenuTextLinesPtr; /* MAP.MenuTextTablePointer, MENU_TEXT_LINES_BYTES */
extern struct TMenuEntryView **NEAR MenuEntries;
extern int16_t NEAR MenuLastEntryIndex;
extern uint16_t NEAR MenuRowFonts[2]; /* SCHLUSS.Data3200 + 380: a row, the selected row */
extern TObject NEAR CompactActorFrameTablePtr;
extern uint16_t NEAR ToolPreviewActorCount; /* ToolPreviewState.ActorCount */
extern TPoint NEAR ToolPreviewTile;         /* ToolPreviewState.TileX, TileY */
extern uint8_t NEAR ToolPreviewFrame;       /* ToolPreviewState.AnimationFrame */
/* MAP.TActorRuntimeStateView: one 40-byte actor slot. */
typedef struct {
    int TileX, TileY;
    uint16_t PixelOffsetX, PixelOffsetY;
    int KindSpecificSelector;
    uint16_t SpriteIndex;
    uint16_t ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight;
    uint8_t UnusedSlotFlag, SkipOcclusionAndTileCleanup, Visible;
    uint8_t Kind;
    int KindSpecificState; /* the low byte is TObjectSlotView.LayerValue */
    int32_t KindSpecificValue;
    int KindSpecificFirstWord;
    int KindSpecificSecondWord;
    uint16_t OriginTileX, OriginTileY;
    int KindSpecificTailWord;
} TObjectSlotView;
extern TObjectSlotView *NEAR ToolPreviewSlots; /* reserved actor slots */
extern TObjectSlotView *NEAR Slots;            /* MAP.Slots */
extern TObject NEAR ActorFrameTable;
extern int NEAR MotionStartFrames[8]; /* ANIM.ControlData + 100: the frame a ship's or surfer's motion starts at */
extern TPoint NEAR WhaleSteps[4];     /* ANIM.ControlData + 212, by map facing */
extern uint16_t NEAR ActorRouteMask;  /* MAP: the sides a target lies on, an index of RouteMotions */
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
    int Height, Width, SourceX, SourceY, MaskX, MaskY, Unread[4], SheetIndex;
} TAnimationSpriteMetrics;
extern TByteAnimationFrame (*NEAR ActorFrames)[47];      /* ActorFrameTable^ */
extern TAnimationFrame (*NEAR CompactActorFrames)[16];   /* CompactActorFrameTablePtr^ */
extern TAnimationSpriteMetrics *NEAR ActorSpriteMetrics; /* ActorSpriteMetricsTablePtr^ */
extern TAnimationFrame (*NEAR CoordinateFrames)[31];     /* ActorCoordinateFrameTablePtr^ */
extern int NEAR MotionRows[4][16];                       /* a helicopter's row of CoordinateFrames, by map facing */
extern TPoint NEAR FacingOffsets[4][3];                  /* from an actor's tile, by map facing */
extern int NEAR FacingSpriteBases[4][6];                 /* kinds 53 to 58, by map facing */
extern TPoint NEAR StructureOffsets[4][4];               /* structures 104 to 107, by map facing */
extern TPoint NEAR MissHolidayOffsets[4][2];             /* structures 123 and 124, by map facing */
/* EREIGN.TEventSite: where actors meet a structure of kinds 40 to 51, from its origin */
typedef struct {
    uint16_t X, Y, PrimaryDescentVariant, PrimaryAscentVariant, Kind, AlternateX, AlternateY;
    uint16_t AlternateDescentVariant, AlternateAscentVariant;
} TEventSite;
extern TEventSite NEAR EventSites[12];      /* structures 40 to 51 */
extern TPoint NEAR HarborActorOffsets[256]; /* UBERMENU.Data3A00 + 2, by structure kind */
extern uint16_t NEAR ActorSpriteCycle[62];  /* UBERMENU.Data3A00 + 434 */
extern int NEAR SpriteOffsets[4][8];        /* TAnimationLookupSpan, by map facing */
extern int NEAR FacingFrameRows[4][40];
extern int16_t NEAR ActorSpriteHalfWidth; /* MAP, with SpriteHalfHeight */
extern int16_t NEAR SpriteHalfHeight;
extern uint16_t NEAR PreviewKindStorage;
extern TPoint NEAR PreviewOrigin;               /* MAP.PreviewOriginStorage */
extern uint8_t NEAR ConstructionPreviewSprites; /* .Base: the first preview sprite, by slope kind */
extern uint16_t NEAR ActorSlotHighWater;
extern int16_t NEAR InitialEffectTileTravelCount; /* for the next actor of kinds 53 to 58 */
extern int16_t NEAR SpawnedWhaleCount;
extern int16_t NEAR SpawnedSharkCount;
#define ACTOR_SLOT_HIGH_WATER_START 47 /* the scanned actors start here */
extern int16_t NEAR VisibleActorCount;
extern TVisibleActorEntry *NEAR VisibleActorsPtr;
/* MAP.SpriteBackgroundScratch: the sprite being drawn, clipped */
extern int NEAR SpriteScratchClipHeight;
extern int NEAR SpriteScratchClipWidth;
extern uint16_t NEAR SpriteScratchSourceX, NEAR SpriteScratchSourceY;
extern int NEAR SpriteScratchScreenX, NEAR SpriteScratchScreenY;
extern uint16_t NEAR SpriteScratchMaskX, NEAR SpriteScratchMaskY;
/* MAP.SpriteRenderScratchStorage: the structure or slope being drawn over part of a sprite */
typedef struct {
    int SourceX, SourceY, Width, MaskX, MaskY, Top, Left, BaseY, TerrainHeight, Height;
    int Sheet, Pattern, OffsetX, Elevation;
    uint8_t Unused[4];
    uint8_t Kind;
} TSpriteCover;
extern TSpriteCover NEAR Cover;
extern struct TCoverSlope {
    int Height, Width, SourceX, SourceY, MaskX, MaskY, Lift, OffsetX;
} NEAR CoverSlope; /* DATEN.PadData1200_0000 + 12 */
/* UBERMENU.Data3600 + 418: the tiles that may cover a sprite, nearest first, by map facing: map and screen offsets */
typedef struct {
    int X, Y, Column, Row; /* from the tile: the cover's tile, and its place on the map image */
} TCoverOffset;
extern TCoverOffset NEAR CoverOffsets[4][30];
extern int32_t NEAR SpawnOriginPosition;
extern int16_t NEAR SpawnOriginLowWord; /* low word of SpawnOriginPosition */
extern int NEAR PointerMouseX;          /* MAP.PointerInput.MouseX */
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
extern int16_t NEAR OilSpillCenterX;
extern int16_t NEAR OilSpillCenterY;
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
extern uint16_t NEAR LevelingMinHeightSeed;
extern int32_t *NEAR CandidatePointsPtr;  /* MAP.AIConstruction.CandidatePoints^, indexed from 2 */
extern int32_t *NEAR SearchSeedPointsPtr; /* MAP.AIConstruction.SearchSeedPoints^, indexed from 2 */
extern int32_t *NEAR RouteStartPointsPtr; /* MAP.AIConstruction.RouteStartPoints^, indexed from 2 */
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
typedef uint8_t TBuildingChoiceBucket[41];          /* how many building kinds match a rule, and those kinds */
extern TBuildingChoiceBucket *NEAR BuildingChoiceBuckets;
extern void *NEAR MapWorkspacePointers[18];
extern uint8_t (*NEAR EditHeights)[EDIT_GRID_SPAN];    /* MapWorkspacePointers[TerrainEditHeightSlot] */
extern uint8_t (*NEAR EditStructures)[EDIT_GRID_SPAN]; /* MapWorkspacePointers[TerrainEditStructureSlot] */
extern TObject NEAR MapWorkspaceGrids[18];             /* MapWorkspacePointers, as FreeMem arguments */
extern uint16_t (*NEAR TerrainPolygonMask)[101];       /* MapWorkspacePointers[TerrainPolygonMaskSlot] */
extern uint16_t (*NEAR TerrainPolygonBackup)[101];     /* MapWorkspacePointers[TerrainPolygonBackupSlot] */
extern struct TCreditform *NEAR CreditWindowPtr;       /* MapWorkspacePointers[CreditWindowSlot] */
extern struct TOverviewWindowView *NEAR OverviewMapFormPtr;
extern int32_t NEAR WaveHandles[43];        /* wave mixer handles by sound effect, 1..42 used */
extern uint8_t NEAR SoundLoadedFlags[];     /* by sound effect, from 1 */
extern int NEAR SoundReplayCountdowns[42];  /* by sound effect, from 1 */
extern uint16_t NEAR SoundReplayDelays[43]; /* by sound effect, 1..42 used */
extern uint16_t NEAR WaveMixSession;
extern uint8_t NEAR WaveMixerActive;
extern int32_t NEAR CurrencyFactor;                   /* MAP.CurrencyDisplayState.Factor */
extern struct THelpform *NEAR ContextHintFormPointer; /* MAP.ContextHintFormSlot.FormPointer */
extern TCaption *NEAR StatusMessagesPtr;              /* indexed from 1 */
extern TShortCaption *NEAR AdvertisingCaptionsPtr;    /* GELDMENU.CaptionBanks, by level */
extern TShortCaption *NEAR RenovationCaptionsPtr;     /* by period */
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
    int BaseScore;
    uint16_t ClassID, BuildChoiceExclusionCode;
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
    int VariantCount;
    uint16_t QuarterTurnKind;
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
