# Data ownership and record views

[rebrew-data.toml](../rebrew-data.toml) tracks selected globals, literals and views. Pascal names are working identities; views add no storage and do not prove original unit ownership.

Where storage differs, "German" is the 1996 game and "English" stands for all 1997 games (`EXPANDED`).

## Object slot view and background rectangles

`MAP.TActorRuntimeStateView` (40 B view over `Slots`): unifies unsigned/signed tile coordinates (`TileX`/`TileY`, `SignedTileX`/`SignedTileY`, `TargetPoint`/`OriginPoint`/`PositionPoint`), screen rect (`ScreenLeft`/`ScreenTop`/`ScreenWidth`/`ScreenHeight` at `+0C`, `+0E`, `+10`, `+12`), `Kind` (`+17`), `LayerValue` (`+18`), and signed selector/sprite/state fields across `ANIM`, `EREIGN`, and `OBJEKT`.

`ClearInitialObjectKinds` clears `Kind` in slots 0–35 (fixing an earlier `B18` error that touched `LayerValue`) and resets DS:6FCE and DS:6FF2; sound/auction code uses `Kind` directly. Background restore reuses `TActorRuntimeStateView` with `MAP.MainMapCanvasHandle`, background canvas in `SharedBitmapSlots`, `RestoreCount` aliasing `ToolPreviewState.ActorCount` (replacing wrong `Pad66CA[1540]` at `6CCE` instead of `6FCE`), and the 6 B sorted index record.

## Directory path owners

Nine consecutive `string[144]` globals (`InstallationDirectory`, `GameDataDirectory`, `TextDirectory`, `MusicDirectory`, `BitmapDirectory`, `MovieDirectory`, `MapDirectory`, `ScenarioDirectory`, `SoundDirectory`; stride 146 B under `{$A+}` word alignment). English inserts `UpgradeDirectoryPath`; both follow with `PendingGeneratedMapFileName` (`string[144]`, producer unresolved) and 3×145 B packed `SpeechDirectoryPaths` before `SharedButtonBitmaps`. From `MapDirectory` through `SharedButtonBitmaps`: 1020 B German, 1166 B English ([status](../STATUS.md)).

`WindowUiState` (96 B): 17 enabled bytes, spare byte 17, 17 far refs at 18, `AdvertisingCaptions` (86, 8×`String[20]` = 168 B heap) and `RenovationCaptions` (90, 6×`String[20]` = 126 B heap, named from `MODATYP.TXT`), `InfoBoxLatched` (94), spare byte 95.

`EconomyModelState` (32 B): 16 B `EconomyStatistics`, road divisor, conversions `-1..4`, 3 decay probabilities, category-cost pointer, explicit 1 B gaps (`MODATYP.DAT`).

English allocates `SavedErrorModeWord` after `ModuleHandleWord` (`SetErrorMode($8001)` saved/restored inside module guard), followed by the direct accounting globals (`AccountingTick`..`AccountingCategoryUpperTargets`, 108 B German).

`ABRECHNE` reads/writes 384 B at German DGROUP `$4AEE` via `AccountingOwnerLedgerRows` (`array[0..11, 1..8]` of LongInt, 96 values), followed by four far pointers (`AccountingWeightNumerators`, `AccountingWeightDenominators`, `AccountingPercentLower`, `AccountingPercentUpper`) to 152 B bounds tables.

Save header (6 B): `1.000` German, `1.100` English (4th byte only; format string, not release version).

## Building prices and tile definitions

`UIBASE.TBuildingPriceView` (16 B): `BasePrice`, `MaintenanceCost`, `RevenueRate`, `InitialRevenueRate` (LongInts, plus `Values` variant; `MONITOR.LoadBuildingPrices` reads 3 values from `Hausprei.dat` and copies 3rd→4th; income label is rent for modes 9/10, sales otherwise). `MAP.BuildingPricesPtr` is directly typed (`PBuildingPriceTable`, 127×16 B allocated by `GFX`).

`UIBASE` owns `TTileRenderDefinitionView` (pointed to by `MAP.TileRenderDefinitionsPtr`; 16 B stride, byte footprints, 2 B opaque span, signed frame period), `TPlacementTileRuleView` (`ClassID: SmallInt`), `TMultiTileFootprintView`, `TBuildingSpritePosition`, `TGroundSpritePosition`, and related table pointers used directly by `MAP`.

## Canonical gameplay flags

`PlayerRatingPenaltyFlag` (difficulty/options) and `MapOrientationSetFlag` (scroll/redraw) come from canonical includes; overview state keeps its 6 B unresolved tail (4 B + 2 B transfers). `ResetAmountBuildingKinds` (DS `1438`) and `Scenario11ObjectKinds` (DS `1458`, English scenario-11 filter) are typed 32 B sets in `DATEN.INC`. `TEndingScoreStateView` overlays `DATEN.INC`'s 6 B `EndingScoreState` (4 B rating, recorded-high-score flag, 1 B tail). Start-screen input and high scores share `DATEN.TileOwnerDisplayNames[1]` (255-char player name at DS `0A02`).

## Control lookup tables

Typed constants in `DATEN.INC`: `ModeBarGeometry` (signed `SmallInt` image height + 23×4 B signed Left/Right bounds), `BuildMenuCycleKeys` (2 signed visible-row limits for layouts 1/2 + two 12 B arrow maps indexed `9..20`), `TOwnerColorState` (with `PaletteIndices` variant), and zero-storage `ConstructionPreviewSprites` (sprite-base byte + `TTileDrawParametersView` variant over `TerrainSlopeTableOffsets`).

## Isometric coordinate grid

`IsometricGrid` (`TIsometricCoordinateGrid`: 11 cols × 61 rows of signed Integer X/Y, 2,684 B; row stride 4 B, col stride 244 B); the following save Word stays outside.

## Actor ledger and shared options storage

`ActorLedgerAndWave` (132 B): four 8-actor LongInt arrays (balances, loans, loan charges, class-0 counts; 4×32 B) + two Integer sine-wave divisors (2×2 B), keeping index-0 overlapping views. `MapFileCacheHead`/`MapFileCacheCount`/`MapFileCacheLoaded` (7 B + 1 B alignment for `LADEN`) precede `OptionsFormPtr` (4 B).

## Position table resources

`GraphicResources` (10 B: low-quality sound byte, 1 B unresolved, `Gfxpos`/`Grounpos` pointers), adjacent 8 B `TerrainPositionTables` (`Straspos`/`Flusspos`), and 4 B `BuildingPositionsPtr` (`Hauspos`).

## Setup and session snapshots

`InstallationDirectory` (`String[144]` over 146 B, leaving last byte unused; loaded from `setup.dat`). `WaveOutputState` (8 B: 4 B unresolved prefix + `SavedOutputVolume` LongInt). `PlayerSetupSnapshot` (264 B: 8 player color-order bytes + `String[255]` name; saved/restored around scenario loads via packed-record forward copy).

## Menu state storage

`ModeButtonStates` (24 B); `SavedOnlyEventWord` (2 B) and `SavedMainWindowPosition` (4 B) precede `AuctionDecisions` (120 B `MAP.TAuctionDecisionView`, exposing `FormPtr`, actor-indexed LongInt bid limits `Bids`/`Amounts`, `Selector`/`SignedSelector`, `Graphics.TBitmap` fields, `PAuctionCaptions`, timing fields, and signed sabotage-selection byte; `AUKTION` keeps only form pointer `AuctionForm`) and direct sabotage window globals (`SabotageActionsPtr`..`SabotageDetailLabelsPtr`, 26 B).

## Shared caption pointers

`SharedTextPointers` (20 B = 5 far pointers): common captions and editable currency text (common-text startup), plus sabotage heading, cancel and apply captions (sabotage startup).

## Bitmap banks

- `SharedBitmapSlots` (70 B): cached background DC Word + 17 `Graphics.TBitmap` refs; `AdditionalBitmapSlots` (16 B): 4 B prefix + `groundan`/`granim2`/`auto` `Graphics.TBitmap` refs; standalone bitmap globals and `SharedButtonBitmaps` in `MAP` are typed `Graphics.TBitmap` ([bitmap probes](../tools/test_path_owners.py)).
- `BitmapCanvases`: 36 B span from `PalmAtlasDC` through `MainMapCanvasHandle`.
- `EndMenuResources` (10 B): `Exitform`/`BilButPr` `Graphics.TBitmap` refs, pressed byte, 1 B unresolved.
- `LocaleMode` (1 B, from `MODATYP.DAT` `D`/`A`/`E`/`F`); wave mixer globals (`SoundReplayCountdowns`, `WaveEffectHandles`, `WaveMixSession`, `WaveMixerActive`, `WaveStereoVolume`, 252 B) precede `ContextHintFormPtr` (4 B) and `CurrencyFactor` (LongInt `Waehrungsfaktor` from `Sonstige.txt`); `ModeButtonCanvasHandle` (2 B `HDC`).
- `MAP` tile/byte/word grids, actor views and animation tables keep native bounds, strides and signedness.

## Sprite scratch and slope heights

`SpriteRenderState` (60 B `TSpriteRenderStateView`): signed sprite draw state overlaid with Word clip dimensions, Integer screen coords, and 2 B unresolved tail.

`DATEN.INC` owns `SavedRenderOptionWord` (2 B), `SavedRenderOptionFlag` (1 B, saved/loaded by state IO), `SavedRenderOptionScale` (4 B), `TerrainSlopeHeights` (19 signed Integer offsets at DS `00AC`), `UnusedClassOrderTable` (12 SmallInts), and `ClassToBuildMenuMode` (12 SmallInts at DS `00EA`). `MAP.ConstructionCosts` (8 B): two signed LongInts (demolition + line cost/tile; state IO saves first 4 B).

## Main layout and file menu views

- `SCHIRM.MainControlLayoutRows`: 11×5 signed Integers in `SCHIRM.INC`.
- `MAP.FileMenuState` (18 B `TFileMenuStorageView`): 2 pointers (`BackgroundBitmapPtr: Graphics.TBitmap` + form ptr), 2 action bytes, `MapNameHead: PMapFileNameNode`, Word `MapCount`, cache byte, 1 B unresolved.
- `ToolPreviewState` (8 B: 3 Words + 2 Bytes); `PreviewKind` (Word); `PreviewOrigin` (`TIsometricGridPoint`); `OptionsFormPtr` (4 B).
- `TDateimenue` (`DATMENU.PAS`): declares `FileNameInput` (`UIBASE.TTextInput`), file list, and up/down button fields directly.

## Start-screen caption owners

`StartFormPtr`, `StartNormalModeCaption`, `StartScenarioModeCaption`, `StartScenarioDescriptions` (6×256 B German, 12×256 B English; scenario IDs 1–6, 8–13, no 7) and 1 B `StartScenarioModeActive` replace `Pad66CA` before `LoadGameFormPtr`: 2054 B German, 3590 B English (+1536B descriptions, natural alignment). See [start-screen reconstruction](game-binaries.md#english-start-screen-reconstruction) and [shared build evidence](game-binaries.md#exact-shared-language-builds).

## Scenario building-choice views

`SetScenario10BuildingChoiceCount` uses `MAP.AIQueues` (`AIQueuePtrs.BuildingChoiceBuckets`, 533 B = 13×41 B allocated by `InitializeBuildState`) via `TBuildingChoiceTable` to write 7 at row 10 byte 0. `ResetBuildMode14Scroll` indexes `FirstVisibleChoice^[14]` (lower bound 9; index 14 = offset +10; broader role unresolved).

Build-menu handlers share `TBuildMenuState` (127 B packed private backing). Main-window input uses shared scrollbar/thumb/modifier state with packed X/Y + 4 B panning-anchor union. News-monitor callbacks use `THauptschirm.Hauptbild` via `MainScreenFormPtr`.

## Storage versus views

- `GameSaveVersionBytes` (6 B incl. length) + `ActorProcessingOptions` (2 B: `ActorUpdatesEnabled`, `AnimationsEnabled`).
- `MapFacingStorage` (2 B: signed `MapFacing` + 1 B unresolved; terrain cases cast to `Byte`).
- `GameSpeedPeriod` (4 B LongInt view over separate 2 B low/high owners).
- `WindowActivationRestoreStorage` (2 B: `RestoreGameWindowsOnActivate` + 1 B unresolved).
- `MapImageWidthWord` (2 B) + `MapImageHeightWord` (in 12 B height/menu backing) aliased by 4 B `PackedMapImageDimensions` (624×405; state IO uses separate 2 B transfers).
- Shared unsigned Word views (reused by state IO/options, duplicate aliases retired): economy difficulty, kind-12 chance, status ticks (timer keeps signed view), event phase, terrain mode, river count, `UnusedHelpSetting`, leveling seed (`LevelingMinHeightSeedSaveWord`), terrain presets.
- `FacingRotationTables` (8 B over `FacingRotationKeyBytes`: `NextFacing`/`PreviousFacing`).
- `MusicOptionsView` (2 B `TMusicOptionsState` over `MusicOptionBytes`: `SavedOnlyByte` + `Enabled`, transferred separately).
- `TerrainEventFlags` (3 B: `StormSurgeActive`, `EarthquakeActive`, `OilSpillActive` for kind 43–45; state IO saves first 2 B; renderer keeps signed `StormSurgeActive`).
- `MAP.TMapDataGrid` (5×5 Word = 50 B): `InitializeMapDataGrids`/`LoadMapDataGrids` (`Maperste.dat`)/`ReleaseMapDataGrids` manage 11 grids in `MapWorkspacePointers[ScatterOddsSlot..SecondaryPolygonJitterSlot]` (later slots hold temp workspaces; nested reader captures parent `Text`).
- Construction classifier/queue read DS:13D8 and DS:13F8 via `DATEN.BuildRouteSlopeKinds` (`BuildRouteSlopeKindBytes`) and `DATEN.RestrictedLineTerrainKinds`.

Backing allocations own bytes; casts/aliases/views/high-words do not. Keep DGROUP stored vs loader-zeroed domains separate ([native format](native-format.md#dgroup-and-mapped-bytes)).

DataVal's `TerrainLikeStructureKinds`, `TerrainDisplayStructureKinds`, `RevenueRateCappedBuildingKinds` and `ResetAmountBuildingKinds` (32 B each; [native tests](../tools/test_native_recovery.py)), plus `TerrainSlopeTableOffsets` (36 B), `SlopeCornerHeightDeltas` (152 B), `MapImageHeightWord` (2 B) and `NewsCategoryByMessageKind` (180 B), view expanded DGROUP at logical offsets (rejecting old `$CE` shift / piece-name offsets like `Arr1134`).

## Variant menu bounds

`DATMENU` owns `FileMenuBounds` (DS `1812`: 21 rows = 168 B German; 23 rows = 184 B English, inserting two `(8,158,85,176)` rects = 16 B at byte 136) followed by `EndMenuBounds` (8 rows = 64 B, unchanged across editions).

## Concrete boundaries

- `MAP.MainScreenFormPtr` is the pointer slot, not the pointee form.
- `MAP.WaveEffectsVolume` (formerly `P6334`) is numeric LongInt state.
- `SharedButtonBitmaps` (`MAP`, freed by `BACKGROU`) is a reconstruction array grouping over observed release sites.
- Opaque packed records exposing one field do not prove total pointee size/class.
- `GELDMENU.INC` owns the four 6 B finance-mode tables at DS `0x3232`, `0x3238`, `0x323E`, `0x3244` (`FinanceModeTables`), `FinanceModeNameIndices` (DS `0x328E`), and `RenovationCyclePrevious`/`RenovationCycleNext` (DS `0x3294`, `0x329A`).

See [MAP.PAS](../src/main/MAP.PAS), [BACKGROU.PAS](../src/main/BACKGROU.PAS) and [WAVEFX.PAS](../src/main/WAVEFX.PAS) (`MAP.WaveEffectsVolume`).

## Layout edits

Check all callers/views before splitting pads or changing types; preserve packed size/offsets. Equal width/cleanup bytes do not equate pointers with word pairs or arithmetic LongInts.

## DGROUP order

DCC writes a 64 B header, then typed constants in reverse unit-init order (program first, System last): game `[0x0040, 0x3E6A)`, library `[0x3E6A, 0x4A82)` (3,096 B matching outside pointer slots). `DATAVAL` emits `GAME_DATA_START`..`GAME_DATA_END`. DataVal imports owner interfaces while implementations reference the pool (GFX keeps DataVal out of its interface; DataVal has no init code).

Eliminated duplicate initialized bytes/adapters: `UBERMENU` row colors DS:337C + 2 direct formatters (-8 B), `ABRECHNE` score/expiry (-20 B) and phase direct providers (-24 B; `WORLDOBJ` drops stack adapters), `KOMPASS` (-12 B), `EREIGN` (-32 B), `SCHIRM` main-window VMT aliases at DS:150A/152A/154E (-104 B), `GELDMENU` direct queries + `UIBASE` receiver view for near-VMT calls.

Owning units declare their initialized tables directly as typed Pascal constants (no cross-unit `UNIT_VIEWS` wrappers remain in [gen_data.py](../tools/gen_data.py)): `DATEN.ClassSlotIndices` (`0x134C`, also read by DATEN `2:2493` via `[di+0x134C]`), `ANIM.FacingSpawnOffsets`/`EventSites` (`0x34B0`/`0x36A0`), `OBJEKT.TerrainPathPointBounds` (`0x3CF4`), and `SOUND.OverviewOutlineGeometry`/`SoundReplayDelays`/`SoundLoadedFlags` (`0x3D80`/`0x3DD0`/`0x3E24`).

BSS follows in unit order from `0x4A82`: `MAP.ModuleHandleWord` and accounting globals (`AccountingTick`..`AccountingPercentUpper`) through `BuildingAttributesPtr`, `UnusedTextBuffer` (`DS:7376`, 1224 B heap) and `ContextHints` (`DS:737A`, 1085 B heap = 35 strings; freed/allocated by shared `COMMONTX`; read by `MAP.ContextHints` in GELDMENU). Stock BSS starts at `0x737E`; game reads library `Application` (`DS:74CA`) directly.

`LoadData` is unused. Because DCC omits publics for code-free units, operand checks compile a `DATAREG` calibration probe (no runtime root in game) and transfer only views inside the verified shared pool.

## Compiler-owned label table

DS:1492 (28 B): empty `TNativeTextLabel` descendant of `DATEN.TLabelCallbacks` with zero-size `LabelVMT2Anchor` (`LabelVMT2` view; managed as compiler literal; retained in `DATAREG`; saved 4 B initialized data).

## Compiler-owned finance tables

DS:324A (36 B) and DS:326E (32 B): empty descendants of `GELDMENU.TFinanceMenuButton`/`TFinanceValueToggle` with zero-size anchors; direct calls to all 5 constructors drop the last private 4 B binding (-72 B total). DataVal implementation-uses GFX to keep GFX's 44 B after the pool (historical checkpoint: 19166 B init data, +92B, 107 headers, 692 virtual targets).

## Compiler-owned compass tables

DS:18FA/191A/193A/195A (32 B each: South/East/North/West toggles) and DS:197A (36 B collapse button): 5 empty descendants with zero-size anchors (`COMPILER_CONTROL_TYPES` → 8; pool at `0040`, 19166 B).

## Compiler-owned loader tables

DS:1E52 (36 B table, 33 B `TLoaderMapList` instance) and DS:1E76/1E9A/1EBE/1EE2 (36 B tables, 278 B button instances): 5 empty descendants (`COMPILER_CONTROL_TYPES` → 13; 107 headers, 692 targets, 19166 B). `TLadenForm.Selector` uses `TLoaderMapList` (replacing opaque 33 B array and invalid `PSub7.Disp` far-pointer view); `TBitmapList` owns the 27 B/34 B nonvirtual scroll queries.

## Toggle selection and compass instances

`TBitmapToggle.ClearSelection` (`24:06FE`, nonvirtual, image pointer; no VMT slot/storage). Compass `ModeButtons` uses 4×280 B `TBitmapToggle` instances (`MouseControl` and `TCompassStateView` offsets unchanged; 19166 B).

## Compiler-owned score-category tables

10 empty descendants: close/back/clear buttons at DS:23D6, 23FA, 241E (278 B instances) and category toggles (values 1–6, 0) at DS:2442, 2462, 2482, 24A2, 24C2, 24E2, 2502 (282 B instances). Passing `Ofs` on DataVal aliases for the 45 options arguments in `InitializeOptionsWindow` retains the preceding block without a manual close-button binding (`COMPILER_CONTROL_TYPES` → 23; 19162 B init data, +88 B).

## Compiler-owned options buttons

DS:1F06/1F2A/1F4E/1F72 (36 B tables, 278 B instances: Close/Done/Scores/Credits) → 27 compiler-owned tables (7 providers). 8 options labels reuse `TNativeTextLabel` at DS:1492 (all 12 use inherited Pascal constructors; 19162 B).

## Compiler-owned options sliders

DS:2176/21BE/2206/232E (40 B tables, 62 B instances: MIDI/wave/alt-wave/speed) → 31 compiler-owned tables (8 providers). Callbacks use inherited LongInt `Value` (`+2C`) and override arrow/release/page-step sound methods; direct constructors drop `OPTION` `Far9EB` proxy (19162 B, +88B).

## High-score owners and record layout

Uninitialized `MAP` storage owners (order/widths from native accesses, original unit unproven):

| Owner | Bytes | MAIN DS | English DS |
| --- | ---: | --- | --- |
| HighscoreFormPtr | 4 | 6EE0 | 7704 |
| HighScoreTablePtr | 4 | 6EE4 | 7708 |
| LegacyHighScoreTablePtr | 4 | absent | 770C |
| SelectedHighScoreCategory | 1 | 6EE8 | 7710 |
| HighScoreCaptionsPtr | 4 | 6EEA | 7712 |
| AdditionalHighScoreCaptionsPtr | 4 | absent | 7716 |
| EndingFormPtr | 4 | 6EEE | 771A |
| MusicTrackEnabledFlags | 7 | 6EF2 | 771E |
| SelectedMusicTrack | 2 | 6EFA | 7726 |
| SavedMusicPosition | 4 | 6EFC | 7728 |
| ScaledMidiVolume | 4 | 6F00 | 772C |

DCC adds alignment gaps before caption pointer and selected track; `FinanceMenuFormPtr` follows at `6F04`/`7730`.

`THighScoreEntry` (67 B packed): `+0` `EntryLabelText` (`string[20]`, role unresolved), `+21` `RecordedDateText` (`string[20]`, `DateToStr(Date)`), `+42` `RatingScore` (LongInt), `+46` `NetWorthText` (`string[20]`, `FormatScaledInteger(ComputeActorNetWorth(1))`). Heap allocs/frees: MAIN 4690 B (10×7) + 4096 B captions; English 4096 B + 9380 B (10×14) + 4690 B legacy + 1536 B extra captions.

## Compiler-owned music toggles and track-state views

15 tables at DS:1F96..2156 (32 B stride, 280 B instances: master + 7 enables on alt-toggle, 7 selectors on std-toggle; 6 providers) → 46 compiler-owned tables. Playback reads `MusicTrackEnabledFlags`, `SelectedMusicTrack` (options casts `Word(MAP.SelectedMusicTrack)`), `SavedMusicPosition` and `ScaledMidiVolume` directly from `MAP` ([status](../STATUS.md)).

## Remaining options settings tables

14 typed settings toggles → 60 compiler-owned tables (all 45 options controls directly constructed; 1009 arg-prep instructions verified; native news category numbers and unresolved difficulty role kept explicit).

## Options form fields and dispatch

`TOptionenform` declares all 45 typed controls, 15 bitmap refs and 12 B packed drag state at verified offsets/size; lifecycle/track helpers use `MAP.OptionsFormPtr`, typed main-window view and bounded short-string caption helper (legacy dispatch view retained for other units).

## Native calendar, credit and progress tables

DS:1744 calendar (8 B table, 10 B instance, 0 virtual slots, keeps VMT word), DS:3D5C credit buttons (36 B, 278 B instance), DS:3E4E progress indicator (28 B, 23 B instance) → 63 compiler-owned types (109 headers, 699 providers). `DataVal.ClassSlotIndices` (signed view over `Cell134C`, type exported by GFX) breaks the GFX↔DataVal interface cycle. Historical checkpoint: 19090 B init data vs 19074 B native (+16B = 4 constructor adapters); `MAP.TerrainHeightMap` at `5510` vs `5500`.

## File dialog tables and calendar month lengths

DS:178A/17AE/17D2/17F6 (list 33 B/7 slots, up/down buttons 278 B/7 slots, name input 275 B/5 slots) → 67 compiler-owned types. `DataVal.CalendarMonthLengths` views first 48 B of 62 B DS:174C (4 rows, 1-based month index → DS:174B operand, replacing wrong `Data1600` ref and keeping the constant linked). Checkpoint: 19082 B init data (+8B = menu slider/button adapters); `TerrainHeightMap` at `5508`.

## Native initialized-data extent

DS:32A0/32C8/32EC/3310/3334/3358 (menu slider 62 B + 5 buttons 278 B) → 73 compiler-owned types (109 headers, 699 providers), dropping the last constructor adapters: initialized data matches native 19074 B and `MAP.TerrainHeightMap` reaches native DS:5500. `FinanceModeNameIndices` (6 B signed at DS:328E over 18 B `FinanceModeAndTaxCycleBytes`) prevents smart-linking from stripping the literal.

<a id="remaining-selector-chain-serialization"></a>

## Native data ownership and selector-chain serialization

Canonical build matches the complete data segment literally: 11641 stored bytes, 19074 expanded initialized bytes and all raw relocations (plus all 25 game code payloads and reloc tables; historical note before SDK match: 5 SDK segments differed).

The 109 compiler-owned control types and adjacent initializers are distributed across 14 game units (shared records in `UIBASE`), emitting native packing and data reloc order via normal Delphi compilation + stock W8LOSS (no postlink rewriting; raw linker image keeps pre-optimizer fixups). Reference-derived constants live in per-unit includes; `DATAVAL` stays unlinked for isolated probes. Earlier shared-DataVal builds had 47→36 differing selector-chain bytes (rejected probes in `.scratch/vmt-chain-order/`).

## Activation base and native VMT fixup order

`TBitmapControlBase` owns 4 geometry words, enabled byte and empty `Activate` (`24:00B3`, 7 B, slot 0; Delphi 1 rejected abstract legacy-object methods); `TBitmapControl` inherits it and adds `Enable`, `Disable`, `Draw`, `RestoreBackground` (VMT stays at +9, offsets unchanged). Splitting changed VMT fixup order (47→36 differing chain bytes; all 831 selector bindings, import fixup, 25 game payloads, 569 raw relocs and 699 slot providers matched) without adding code/data; combined with unit distribution above, this completes data equality. Reconstruction hierarchy only (original base name unproven).
