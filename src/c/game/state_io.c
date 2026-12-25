/* STATEIO.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "data.h"
#include "ui/background.h"
#include "game/state_io.h"
#include "render/hd_view.h"

#define TERRAIN_GRID_BYTES (251 * sizeof(TMapRow))
#define REGION_ID_GRID_BYTES (126 * sizeof(TRegionIdRow))

#ifdef SPLICE
/* ADDRESS: MAIN 0x00000243 */
void WriteTerrainSnapshot(void *StateFile)
{
    BlockWrite(StateFile, TerrainHeightMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TerrainBaseKindMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, StructureTileKindMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TerrainSlopeKindMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TileVisualVariantMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TileOwnerIdMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, TileRatingMap, TERRAIN_GRID_BYTES, 0);
    BlockWrite(StateFile, CoarseMapValues, 126 * 126, 0);
    BlockWrite(StateFile, TileRegionIdHalfMap, REGION_ID_GRID_BYTES, 0);
    BlockWrite(StateFile, &HighestRegionId, 2, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0000032e */
/* The core state in file order, one FIELD(Address, Size) each. The SavedOnly values are only saved and loaded. */
/* options and the terrain generator */
#define CORE_OPTIONS(FIELD)                                                                                            \
    FIELD(&NewsAudioAndPauseFlags[1], 1)                                                                               \
    FIELD(&ScheduledEventPhase, 2)                                                                                     \
    FIELD(&MidiVolumePercent, 4)                                                                                       \
    FIELD(&WaveEffectsVolume, 4)                                                                                       \
    FIELD(&NewsVolume, 4)                                                                                              \
    FIELD(&ActorProcessingOptionBytes[0], 1)                                                                           \
    FIELD(&ActorProcessingOptionBytes[1], 1)                                                                           \
    FIELD(&ActorUpdateFlags[1], 1)                                                                                     \
    FIELD(&MapOverlayFlags[0], 1)                                                                                      \
    FIELD(&MapOverlayFlags[1], 1)                                                                                      \
    FIELD(&MusicSavedOnlyByte, 1)                                                                                      \
    FIELD(&MusicEnabled, 1)                                                                                            \
    FIELD(&GameFeatureFlags[1], 1)                                                                                     \
    FIELD(&GameFeatureFlags[0], 1)                                                                                     \
    FIELD(&NewsCategoryFlags01[0], 1)                                                                                  \
    FIELD(&NewsCategoryFlags01[1], 1)                                                                                  \
    FIELD(&NewsCategoryFlags23[0], 1)                                                                                  \
    FIELD(&NewsCategoryFlags23[1], 1)                                                                                  \
    FIELD(&GameFeatureFlags[3], 1)                                                                                     \
    FIELD(&GameFeatureFlags[4], 1)                                                                                     \
    FIELD(&GameFeatureFlags[5], 1)                                                                                     \
    FIELD(&NewsAudioAndPauseFlags[0], 1)                                                                               \
    FIELD(PlayerColorOrder, 8)                                                                                         \
    FIELD(&MapFacing, 1)                                                                                               \
    FIELD(&StormSurgeActive, 1)                                                                                        \
    FIELD(&EarthquakeActive, 1)                                                                                        \
    FIELD(&TerrainGeneratorMode, 2)                                                                                    \
    FIELD(&TerrainPresetRow, 2)                                                                                        \
    FIELD(&TerrainPresetColumn, 2)                                                                                     \
    FIELD(&GeneratedRiverCount, 2)                                                                                     \
    FIELD(&InitialPalmTreeChance, 2)                                                                                   \
    FIELD(&GameSpeedPeriod, 4)                                                                                         \
    FIELD(&StatusMessageTicks, 2)                                                                                      \
    FIELD(&LevelingMinHeightSeed, 2)                                                                                   \
    FIELD(&SlopeHeightHead, 2)                                                                                         \
    FIELD((uint8_t NEAR *)&SlopeHeightHead + 2, 1)                                                                     \
    FIELD(PlayerNames, 8 * sizeof(PlayerNames[0]))                                                                     \
    FIELD(TileOwnerDisplayNames, 9 * sizeof(TileOwnerDisplayNames[0]))
/* the tile maps and the viewport */
#define CORE_MAPS(FIELD)                                                                                               \
    FIELD(&SabotageTargetSelectionFlag, 1)                                                                             \
    FIELD(TerrainHeightMap, TERRAIN_GRID_BYTES)                                                                        \
    FIELD(TerrainBaseKindMap, TERRAIN_GRID_BYTES)                                                                      \
    FIELD(StructureTileKindMap, TERRAIN_GRID_BYTES)                                                                    \
    FIELD(TerrainSlopeKindMap, TERRAIN_GRID_BYTES)                                                                     \
    FIELD(TileVisualVariantMap, TERRAIN_GRID_BYTES)                                                                    \
    FIELD(TileOwnerIdMap, TERRAIN_GRID_BYTES)                                                                          \
    FIELD(TileRatingMap, TERRAIN_GRID_BYTES)                                                                           \
    FIELD(PrimaryActorTileStateMap, TERRAIN_GRID_BYTES)                                                                \
    FIELD(SecondaryActorTileStateMap, TERRAIN_GRID_BYTES)                                                              \
    FIELD(CoarseMapValues, 126 * 126)                                                                                  \
    FIELD(TileRegionIdHalfMap, REGION_ID_GRID_BYTES)                                                                   \
    FIELD(&HighestRegionId, 2)                                                                                         \
    FIELD(SavedOnlyWord1, 1)                                                                                           \
    FIELD(&PackedViewportOrigin, 4)                                                                                    \
    FIELD(&ViewportParityBias, 2)                                                                                      \
    FIELD(IsometricGrid, sizeof(IsometricGrid))
/* the pointer and the tool */
#define CORE_POINTER(FIELD)                                                                                            \
    FIELD(&SavedOnlyWord2, 1)                                                                                          \
    FIELD(&SavedOnlyWord3, 2)                                                                                          \
    FIELD(&SavedOnlyWord4, 2)                                                                                          \
    FIELD(&SavedOnlyWord5, 2)                                                                                          \
    FIELD(&SavedOnlyWord6, 2)                                                                                          \
    FIELD(&SavedOnlyWord7, 2)                                                                                          \
    FIELD(&MainMenuItemIndex, 1)                                                                                       \
    FIELD(&WindowDragCursor, 4)                                                                                        \
    FIELD(&WindowDragOffset, 4)                                                                                        \
    FIELD(&SavedMapPointBits, 4)                                                                                       \
    FIELD(&SavedOnlyCell, 4)                                                                                           \
    FIELD(&HoldMouseHistory, 1)                                                                                        \
    FIELD(&ActiveMapToolMode, 2)                                                                                       \
    FIELD(&SelectedConstructionKind, 2)                                                                                \
    FIELD(&HoveredTilePosition, 4)                                                                                     \
    FIELD(&SavedOnlyWord8, 2)
/* the renderer's working values */
#define CORE_DRAWING(FIELD)                                                                                            \
    FIELD(&ProjectedPixelX, 2)                                                                                         \
    FIELD(&ProjectedPixelY, 2)                                                                                         \
    FIELD(&SavedOnlyWord9, 2)                                                                                          \
    FIELD(&SavedOnlyWord10, 2)                                                                                         \
    FIELD(&SavedOnlyWord11, 2)                                                                                         \
    FIELD(&SavedOnlyWord12, 2)                                                                                         \
    FIELD(&SavedOnlyWord13, 2)                                                                                         \
    FIELD(&SavedOnlyWord14, 2)                                                                                         \
    FIELD(&SavedOnlyWord15, 2)                                                                                         \
    FIELD(&SavedOnlyWord16, 2)                                                                                         \
    FIELD(&SpriteDescriptorIndex, 2)                                                                                   \
    FIELD(SavedOnlyWord17, 2)                                                                                          \
    FIELD(&SavedOnlyWord18, 2)                                                                                         \
    FIELD(&SavedOnlyWord19, 2)                                                                                         \
    FIELD(&SavedOnlyWord20, 2)                                                                                         \
    FIELD(&ProjectedCornerHeight, 1)                                                                                   \
    FIELD(&ProjectedSlopeKind, 1)                                                                                      \
    FIELD(SavedOnlyWord21, 1)                                                                                          \
    FIELD(&ElevationPixelOffset, 2)                                                                                    \
    FIELD(&RenderedTileImageHeightStorage, 2)                                                                          \
    FIELD(&RenderedObjectSheet, 2)                                                                                     \
    FIELD(&RenderedTilePaintedStorage, 1)                                                                              \
    FIELD(SavedOnlyWord22, 2)                                                                                          \
    FIELD(&SavedOnlyWord23, 2)                                                                                         \
    FIELD(SavedOnlySpan, sizeof(SavedOnlySpan))
/* the rest; the viewport again */
#define CORE_REST(FIELD)                                                                                               \
    FIELD(&ActorUpdateFlags[0], 1)                                                                                     \
    FIELD(&MapImageWidth, 2)                                                                                           \
    FIELD(&MapImageHeight, 2)                                                                                          \
    FIELD(&EconomyDifficulty, 2)                                                                                       \
    FIELD(&DragPreviewStartX, 4)                                                                                       \
    FIELD(&DragPreviewEndX, 4)                                                                                         \
    FIELD(&DragPreviewActiveFlag, 1)                                                                                   \
    FIELD(&PackedViewportOrigin, 4)                                                                                    \
    FIELD(&ViewportParityBias, 2)                                                                                      \
    FIELD(&SavedOnlyWord6, 2)                                                                                          \
    FIELD(&SavedOnlyWord7, 2)                                                                                          \
    FIELD(&ScenarioIndex, 1)                                                                                           \
    FIELD(&ScenarioStateFlags[1], 1)                                                                                   \
    FIELD(&EndingFinanceColorState[1], 1)                                                                              \
    FIELD(&EndingFinanceColorState[2], 1)
#define CORE_STATE(FIELD) CORE_OPTIONS(FIELD) CORE_MAPS(FIELD) CORE_POINTER(FIELD) CORE_DRAWING(FIELD) CORE_REST(FIELD)
#define WRITE_FIELD(Address, Size) BlockWrite(StateFile, Address, Size, 0);
#define READ_FIELD(Address, Size) BlockRead(StateFile, Address, Size, 0);
void WriteCoreGameState(void *StateFile)
{
    CORE_STATE(WRITE_FIELD)
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00000c6a */
void ReadCoreGameState(void *StateFile)
{
    CORE_STATE(READ_FIELD)
}
#endif

#if defined(SPLICE) && defined(HD)
void ConfigureBilingualLaunch(void)
{
    LocaleMode = ReadLaunchOptions();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000017bc */
#define PATH_BYTES 144 /* string[144] */
#define MISSING_DISC_TEXT 0x175B
/* The original looks at the dialog's result although both arms halt. */
#define SHOW_MESSAGE_AND_HALT(Message)                                                                                 \
    TTimer__SetEnabled(0, BackgroundFormPtr->Timer1);                                                                  \
    if (MessageDlg(Message, MT_INFORMATION, MB_OK_SET, 0) == MR_OK) {                                                  \
        Halt(0);                                                                                                       \
    } else                                                                                                             \
        Halt(0)
#define SET_PATH(Directory, Name) PStrStore(Name, Directory, PATH_BYTES)
#define SET_INSTALLED_PATH(Directory, Name)                                                                            \
    PStrStore((PStrLoad(Paths[21], InstallationDirectory), PStrCat(Paths[21], Name), Paths[21]), Directory, PATH_BYTES)
#define SETUP_LINE_IS(Text) (PStrDiffer(SetupLine, Text) == 0)
/* each of the checks in one expression has its own temporary */
#define EXISTS(Temp, Directory, Name)                                                                                  \
    FileExists((PStrLoad(Paths[Temp], Directory), PStrCat(Paths[Temp], Name), Paths[Temp]))
#ifdef ENGLISH
/* the text of the game's language: German, French, or English */
#define CHOOSE_TEXT(German, French, English)                                                                           \
    switch (GAME_LANGUAGE) {                                                                                           \
        case 0:                                                                                                        \
            PStrStore(German, MessageText, 255);                                                                       \
            break;                                                                                                     \
        case 3:                                                                                                        \
            PStrStore(French, MessageText, 255);                                                                       \
            break;                                                                                                     \
        case 1:                                                                                                        \
        case 2:                                                                                                        \
            PStrStore(English, MessageText, 255);                                                                      \
            break;                                                                                                     \
    }
#endif
void LoadAndValidateInstallationPaths(void)
{
    TText SetupFile;
#ifdef ENGLISH
    uint8_t SetupLine[256], MessageText[256], AdditionalEndingMoviesAvailable, Paths[22][256];
#else
    uint8_t SetupLine[256], Paths[22][256];
#endif
    if (FileExists(CODE_LITERAL(0x15A6)) == 0) { /* setup.dat */
#ifdef ENGLISH
        TTimer__SetEnabled(0, BackgroundFormPtr->Timer1);
        CHOOSE_TEXT(CODE_LITERAL(0x15B0), /* Bitte starten Sie zunaechst SETUP.EXE von der HOLIDAY ISLAND CD. */
                    CODE_TEXT("D'abord commencez SETUP.EXE de la CD HOLIDAY ISLAND s'il vous pla\356t."),
                    CODE_TEXT("Please start first SETUP.EXE on the HOLIDAY ISLAND CD."))
        if (MessageDlg(MessageText, MT_INFORMATION, MB_OK_SET, 0) == MR_OK) {
            Halt(0);
        } else
            Halt(0);
#else
        SHOW_MESSAGE_AND_HALT(
            CODE_LITERAL(0x15B0)); /* Bitte starten Sie zunaechst SETUP.EXE von der HOLIDAY ISLAND CD. */
#endif
    }
    AssignText(SetupFile, CODE_LITERAL(0x15A6));
    ResetText(SetupFile);
    READ_LINE(SetupFile, SetupLine);
    PStrStore(SetupLine, InstallationDirectory, PATH_BYTES);
    SET_INSTALLED_PATH(GameDataDirectory, CODE_LITERAL(0x15F0)); /* Data\ */
    SET_INSTALLED_PATH(TextDirectory, CODE_LITERAL(0x15F6));     /* Texte\ */
    SET_PATH(MapDirectory, CODE_LITERAL(0x15FD));                /* Maps\ */
#ifdef ENGLISH
    SET_PATH(UpgradeDirectoryPath, CODE_TEXT("Upgrade\\"));
#endif
#ifdef HD
    if (LocaleMode == 0) { /* a disc with both languages keeps the German texts beside the English ones */
        SET_INSTALLED_PATH(TextDirectory, CODE_TEXT("Deutsch\\"));
        SET_PATH(UpgradeDirectoryPath, CODE_TEXT("Deutsch\\"));
    }
#endif
    SET_INSTALLED_PATH(ScenarioDirectory, CODE_LITERAL(0x1603)); /* Szenario\ */
    SET_PATH(SoundDirectory, CODE_LITERAL(0x160D));              /* Sound\ */
    SET_PATH(MusicDirectory, CODE_LITERAL(0x1614));              /* Musik\ */
    READ_LINE(SetupFile, SetupLine);
#ifdef ENGLISH
    switch (GAME_LANGUAGE) {
        case 0:
            if (SETUP_LINE_IS(CODE_LITERAL(0x161B))) {                   /* '0': the speech stays on the CD */
                SET_PATH(SpeechDirectoryPaths[0], CODE_LITERAL(0x161D)); /* spradeu1\ */
                SET_PATH(SpeechDirectoryPaths[1], CODE_LITERAL(0x1627)); /* spradeu2\ */
                SET_PATH(SpeechDirectoryPaths[2], CODE_LITERAL(0x1631)); /* spradeu3\ */
            } else {
                SET_INSTALLED_PATH(SpeechDirectoryPaths[0], CODE_LITERAL(0x161D));
                SET_INSTALLED_PATH(SpeechDirectoryPaths[1], CODE_LITERAL(0x1627));
                SET_INSTALLED_PATH(SpeechDirectoryPaths[2], CODE_LITERAL(0x1631));
            }
            break;
        default:
            if (SETUP_LINE_IS(CODE_LITERAL(0x161B))) {
                SET_PATH(SpeechDirectoryPaths[0], CODE_TEXT("sprache1\\"));
                SET_PATH(SpeechDirectoryPaths[1], CODE_TEXT("sprache2\\"));
                SET_PATH(SpeechDirectoryPaths[2], CODE_TEXT("sprache3\\"));
            } else {
                SET_INSTALLED_PATH(SpeechDirectoryPaths[0], CODE_TEXT("sprache1\\"));
                SET_INSTALLED_PATH(SpeechDirectoryPaths[1], CODE_TEXT("sprache2\\"));
                SET_INSTALLED_PATH(SpeechDirectoryPaths[2], CODE_TEXT("sprache3\\"));
            }
            break;
    }
#else
    if (SETUP_LINE_IS(CODE_LITERAL(0x161B))) {                   /* '0': the speech stays on the CD */
        SET_PATH(SpeechDirectoryPaths[0], CODE_LITERAL(0x161D)); /* spradeu1\ */
        SET_PATH(SpeechDirectoryPaths[1], CODE_LITERAL(0x1627)); /* spradeu2\ */
        SET_PATH(SpeechDirectoryPaths[2], CODE_LITERAL(0x1631)); /* spradeu3\ */
    } else {
        SET_INSTALLED_PATH(SpeechDirectoryPaths[0], CODE_LITERAL(0x161D));
        SET_INSTALLED_PATH(SpeechDirectoryPaths[1], CODE_LITERAL(0x1627));
        SET_INSTALLED_PATH(SpeechDirectoryPaths[2], CODE_LITERAL(0x1631));
    }
#endif
    READ_LINE(SetupFile, SetupLine);
    if (SETUP_LINE_IS(CODE_LITERAL(0x161B))) {
        SET_PATH(BitmapDirectory, CODE_LITERAL(0x163B)); /* Grafik\ */
    } else {
        SET_INSTALLED_PATH(BitmapDirectory, CODE_LITERAL(0x163B));
    }
    READ_LINE(SetupFile, SetupLine);
    if (SETUP_LINE_IS(CODE_LITERAL(0x1643))) {                    /* 'L': low resolution */
        SET_INSTALLED_PATH(MovieDirectory, CODE_LITERAL(0x1645)); /* Filmlo\ */
    } else {
        SET_INSTALLED_PATH(MovieDirectory, CODE_LITERAL(0x164D)); /* Filmhi\ */
    }
    READ_LINE(SetupFile, SetupLine);
    GameFeatureFlags[2] = PStrDiffer(SetupLine, CODE_LITERAL(0x1655)) != 0; /* 'N': no sound */
    LowQualitySound = 0;
    if (GameFeatureFlags[2] != 0)
        if (SETUP_LINE_IS(CODE_LITERAL(0x1643))) {
            SET_PATH(SoundDirectory, CODE_LITERAL(0x1657)); /* SoundLo\ */
            LowQualitySound = 1;
        }
    CloseText(SetupFile);
#ifdef ENGLISH
    AdditionalEndingMoviesAvailable = 1; /* in the original too */
    AdditionalEndingMoviesAvailable =
        EXISTS(21, MovieDirectory, CODE_TEXT("ABFries.avi")) && EXISTS(20, MovieDirectory, CODE_TEXT("ABCamper.avi")) &&
        EXISTS(19, MovieDirectory, CODE_TEXT("ABBBonly.avi")) &&
        EXISTS(18, MovieDirectory, CODE_TEXT("ABPRWund.avi")) && EXISTS(17, MovieDirectory, CODE_TEXT("ABHurry.avi")) &&
        EXISTS(16, MovieDirectory, CODE_TEXT("ABChalle.avi"));
#endif
    if (!(
#ifdef ENGLISH
            AdditionalEndingMoviesAvailable &&
#endif
            EXISTS(21, GameDataDirectory, CODE_LITERAL(0x1660)) /* Modatyp.dat */ &&
            EXISTS(20, MovieDirectory, CODE_LITERAL(0x166C)) /* abende.avi */ &&
            EXISTS(19, MovieDirectory, CODE_LITERAL(0x1677)) /* abgeld.avi */ &&
            EXISTS(18, MovieDirectory, CODE_LITERAL(0x1682)) /* abking.avi */ &&
            EXISTS(17, MovieDirectory, CODE_LITERAL(0x168D)) /* ableute.avi */ &&
            EXISTS(16, MovieDirectory, CODE_LITERAL(0x1699)) /* abluxus.avi */ &&
            EXISTS(15, MovieDirectory, CODE_LITERAL(0x16A5)) /* aboeko.avi */ &&
            EXISTS(14, MovieDirectory, CODE_LITERAL(0x16B0)) /* abpleite.avi */ &&
            EXISTS(13, MovieDirectory, CODE_LITERAL(0x16BD)) /* absurfer.avi */ &&
            EXISTS(12, MovieDirectory, CODE_LITERAL(0x16CA)) /* haitauch.avi */ &&
            EXISTS(11, MovieDirectory, CODE_LITERAL(0x16D7)) /* miss.avi */ &&
            EXISTS(10, MovieDirectory, CODE_LITERAL(0x16E0)) /* oel.avi */ &&
            EXISTS(9, MovieDirectory, CODE_LITERAL(0x16E8)) /* piranhas.avi */ &&
            EXISTS(8, MovieDirectory, CODE_LITERAL(0x16F5)) /* pleite.avi */ &&
            EXISTS(7, MovieDirectory, CODE_LITERAL(0x1700)) /* ratten.avi */ &&
            EXISTS(6, MovieDirectory, CODE_LITERAL(0x170B)) /* saufbier.avi */ &&
            EXISTS(5, MovieDirectory, CODE_LITERAL(0x1718)) /* spreng.avi */ &&
            EXISTS(4, MovieDirectory, CODE_LITERAL(0x1723)) /* stink.avi */ &&
            EXISTS(3, MovieDirectory, CODE_LITERAL(0x172D)) /* surfwm.avi */ &&
            EXISTS(2, MovieDirectory, CODE_LITERAL(0x1738)) /* tennis.avi */ &&
            EXISTS(1, MovieDirectory, CODE_LITERAL(0x1743)) /* tuschel.avi */ &&
            EXISTS(0, MovieDirectory, CODE_LITERAL(0x174F)) /* abrente.avi */)) {
#ifdef ENGLISH
        TTimer__SetEnabled(0, BackgroundFormPtr->Timer1);
        CHOOSE_TEXT(
            CODE_LITERAL(MISSING_DISC_TEXT),
            CODE_TEXT("Mettre le CDROM HOLIDAY ISLAND dans le lecteur de CD et relancer le jeu s'il vous pla\356t."),
            CODE_TEXT("Please put the HOLIDAY ISLAND CD in the CD-Rom Drive and start HOLIDAY ISLAND again."))
        MessageDlg(MessageText, MT_INFORMATION, MB_OK_SET, 0);
        Halt(0);
#else
        SHOW_MESSAGE_AND_HALT(
            CODE_LITERAL(MISSING_DISC_TEXT)); /* Bitte legen Sie die HOLIDAY ISLAND CD in das CD-Rom Laufwerk ... */
#endif
    }
    SelectedConstructionKindWord = 0;
}
#undef MISSING_DISC_TEXT
#undef SHOW_MESSAGE_AND_HALT
#undef SET_PATH
#undef SET_INSTALLED_PATH
#undef SETUP_LINE_IS
#undef EXISTS
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00001e9b */
void GameResourceShutdownHook(void)
{
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00001ea0 */
void InitializeGameOptions(void)
{
    ActorProcessingOptionBytes[0] = 1;
    ActorProcessingOptionBytes[1] = 1;
    ActorFrameEnabled = 1;
    ActorUpdateFlags[1] = 1;
    MapOverlayFlags[0] = 0;
    MapOverlayFlags[1] = 1;
    MusicSavedOnlyByte = 0;
    MusicEnabled = 1;
    NewsCategoryFlags01[0] = 1;
    NewsCategoryFlags01[1] = 1;
    NewsCategoryFlags23[0] = 1;
    NewsCategoryFlags23[1] = 1;
    GameFeatureFlags[0] = 1;
    GameFeatureFlags[1] = 1;
    GameFeatureFlags[3] = 1;
    GameFeatureFlags[4] = 1;
    GameFeatureFlags[5] = 1;
    NewsAudioAndPauseFlags[1] = 0;
    EndingRatingScore = 0;
    EndingHasRecordedHighScore = 0;
    ScenarioIndex = 0;
    ScenarioStateFlags[1] = 0;
    EndingFinanceColorState[0] = 0;
    EndingFinanceColorState[1] = 0;
    EndingFinanceColorState[2] = 0;
    PlayerColorOrder[0] = 1;
    PlayerColorOrder[1] = 2;
    PlayerColorOrder[2] = 3;
    PlayerColorOrder[3] = 4;
    PlayerColorOrder[4] = 5;
    PlayerColorOrder[5] = 6;
    PlayerColorOrder[6] = 7;
    PlayerColorOrder[7] = 8;
    MapFacing = 0;
    StormSurgeActive = 0;
    EarthquakeActive = 0;
    OilSpillActive = 0;
    TerrainGeneratorMode = 1;
    TerrainPresetRow = 2;
    TerrainPresetColumn = 2;
    GeneratedRiverCount = 5;
    EconomyDifficulty = 0;
    InitialPalmTreeChance = 20;
    GameSpeedPeriod = 4;
    StatusMessageTicks = 0;
    UnusedHelpSetting = 0;
    ScheduledEventPhase = 0;
    RestoreGameWindowsOnActivate = 0;
    LevelingMinHeightSeed = 20;
    SlopeHeightHead.LeadWord = 1;
    SlopeHeightHead.ThirdByte = 0;
    SlopeHeightHead.MidLongInt = 8;
    PackedMapImageDimensions = 405L << 16 | 624; /* height, width */
}
#endif
