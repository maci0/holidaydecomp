# Data ownership and record views

The [data registry](../rebrew-data.toml) records selected globals, literals and views. See [remaining migration and verification](TODO.md). Pascal and notebook names are working identities. Review storage contracts separately.

## Object slot view and background rectangles

MAP declares TObjectSlotView and its array/pointer aliases over the existing
Slots backing. This is a non-owning forty-byte view. TileX and TileY retain
the native two-word order. The actor projection compares these fields with the
corresponding X and Y viewport origins.
ScreenLeft, ScreenTop, ScreenWidth and ScreenHeight occupy offsets 0C, 0E, 10
and 12 hex. Kind is the byte at 17 hex; LayerValue is the separate byte at 18.
The remaining regions stay opaque. The view adds no allocation and does not
establish the complete heap-bank extent or original declaration owner.

ClearInitialObjectKinds clears Kind in slots zero through 35 and resets the
existing words at DS:6FCE and 6FF2. It preserves LayerValue, which the animation
code later writes to map layers. The previous byte view hid Kind in padding
and the reset incorrectly selected B18. Sound and auction readers/writers now
use Kind explicitly; their compiled operand offsets remain unchanged.

The background restore routines reuse this view for the native screen
rectangles. Their local DC aliases refer to MAP.MainMapCanvasHandle and the
background canvas handle in SharedBitmapStorage. RestoreCount aliases the
existing ToolPreviewState.ActorCount word;
the rejected Pad66CA[1540] expression addressed 6CCE instead of native 6FCE.
Sorted restoration retains the existing six-byte index record and signed loop.
These are typed views and uses, not additional storage owners. The
[recovery finding](findings.md#native-logic-order-object-slot-kinds-and-background-restoration-2026-12-02)
records the native byte, relocation and call-target checks.

## Directory path owners

MapScenarioSoundPathStorage retains its low 482 bytes. MapScenarioSoundPaths names the existing
Maps, scenario and sound strings at offsets 2C, BE and 150 hex. English inserts a separate
145-byte UpgradeDirectoryPath after this region. PendingGeneratedMapFileName
is a distinct string[144] in both targets, followed by SpeechDirectoryPaths,
a three-element string[144] array. The background timer reads the pending
filename; its producer remains unresolved. No initializer is invented.

The speech elements have a packed 145-byte stride. Delphi aligns the separate
strings and the following SharedButtonBitmaps naturally. The complete region is
1064 bytes in German and 1210 in English. Actual-source compiler probes check
all owner addresses relatively, every full string extent and assignment capacity
144. Complete build equality is measured separately in [status](../STATUS.md).

MusicDirectoryView names the string at offset 7A hex in MusicDirectoryStorage.
MovieDirectoryView starts at BitmapPathHead plus 146 bytes: its 145-byte
shortstring spans the final 102 bytes of BitmapPathTail and the first 43 bytes of
MapScenarioSoundPathStorage. Existing wider string reads retain their original casts at the
named field. Neither view allocates storage.

WindowUiState views the existing 96-byte WindowUiStateStorage. Seventeen saved
enabled bytes precede seventeen far references at byte 18. The advertising and
renovation caption pointers follow at bytes 86 and 90; InfoBoxLatched is the
byte at 94. The spare bytes at 17 and 95, nil references and stream order stay
unchanged.

The game's MODATYP.TXT identifies the two caption tables as advertising levels
and renovation schedules. Their eight and six String[20] rows occupy 168 and
126 heap bytes. The finance views therefore use AdvertisingCaptions and
RenovationCaptions, replacing the earlier company and tax interpretations.

EconomyModelState views the unchanged 32-byte EconomyModelStorage. Its first
sixteen bytes retain EconomyStatistics. The following fields name the road
connection divisor, conversions indexed -1 through 4, three decay probabilities
and the existing category-cost table pointer. The one-byte gaps remain explicit.
MODATYP.DAT supplies these field roles; the loader and stream operations retain
their original lower bounds and byte counts.

English also allocates ModuleHandleWord immediately before the unchanged
108-byte ProgramAndAccountingStorage bank. SavedErrorMode is a non-owning Word alias over that
bank's first two bytes. Startup saves SetErrorMode($8001) and restores it after
Application.Run inside the existing module guard. Rejection skips restoration,
as in the native body. Accounting views retain their offsets within ProgramAndAccountingStorage.

ABRECHNE reads and writes 384 bytes at German DGROUP `$4AEE` through its
`AccountingSaveBlockHead` view. The span ends at `$4C6E`. Its last 60 bytes
overlap the start of the 76-byte `AccountingSaveTailAndBoundStorage` record at
`$4C32`. The record ends with four far pointers at offsets 60, 64, 68 and 72. Each points to a separate 152-byte bounds table allocated by ABRECHNE.
The bulk view preserves the existing backing declarations and overlaps.

The accounting phase view places its 12-by-8 LongInt owner ledger at offset 104
from `ProgramAndAccountingStorage`, four bytes before the save-block anchor.
Its first value therefore shares the last four bytes of the accounting header
view. The saved 384-byte span begins with the next ledger value: it includes the
remaining 95 ledger values and the following four bytes. Its first 81 values
are backed by `AccountingSaveBlockHead`; the remaining 60 saved bytes overlap
`AccountingSaveTailAndBoundStorage`. Preserve these boundaries and both views
when changing the declarations or save routines.

The existing six-byte game save header is language-specific: 1.000 in German
and 1.100 in English. Conditional generation changes only its fourth byte and
does not change its extent. These are game-format strings, not release versions.

## Building prices and tile definitions

GFX.TBuildingPriceView names the existing sixteen-byte price row: BasePrice,
MaintenanceCost, RevenueRate and InitialRevenueRate, all LongInts. The field
roles follow the build-menu text labels and their paired value controls.
MONITOR.LoadBuildingPrices reads three values from each Hausprei.dat row and
copies the third into the fourth field. The income label is rent for build
modes 9 and 10 and sales revenue otherwise. The names describe those observed
uses, not recovered original declarations.

The build menu reuses GFX's row definition while retaining its 127-row table
bound. BAUEN keeps its independent interface view and existing 256-row bound,
so no GFX interface dependency is added. MAP owns the pointer slot;
GFX's resource allocator retains the existing 127-by-16-byte heap allocation.

TileRenderDefinitionsPtr replaces the old unit-tagged selector name for the
existing MAP pointer. TTileRenderDefinitionView retains its sixteen-byte stride,
byte-sized footprint views and signed frame period. The two unread bytes before
the frame period remain an explicit opaque span. Other consumers keep their
separate signed or Word-width footprint views; these interpretations are not
merged.

## Canonical gameplay flags

Difficulty initialization and the linked options toggle use the existing
PlayerRatingPenaltyFlag declaration. Map scrolling and redraw decisions use
MapOrientationSetFlag from the same canonical include. These replace interior
byte indexing and a duplicate renderer view; storage and initializer bytes are
unchanged. The overview state keeps its unexposed six-byte saved tail as an
explicitly unresolved span, with the original four-byte and two-byte transfers.

ScenarioKindSets views the existing 64-byte building-kind allocation as two
32-byte sets. Its second set is the membership filter for the English
scenario 11 capacity check. The compiled fixture checks both extents, the
32-byte displacement and the complete native membership bytes.

The six-byte `EndingScoreState` initializer remains owned by `DATEN.INC`.
Initialization, accounting and ending-summary readers use `TEndingScoreStateView`
over that same allocation: a four-byte rating, the recorded-high-score flag and
an unresolved tail byte. The packed size and both byte offsets are checked by
the compiler probe. The view introduces no storage and leaves the tail untouched.

The start-screen input and high-score submission share TSessionLabelView
over Data0A00. Its two leading bytes remain unresolved, and its Text field
uses the existing 255-character short-string consumer type. The 258-byte
view fits the unchanged 512-byte backing. The exact label role remains
unresolved; its default text and constructor input limit are unchanged.

## Control lookup tables

ModeBarGeometry views the existing image-height word and the 23 following
four-byte button bounds across their original backing fragments. The signed
Left and Right fields preserve the native row stride. BuildMenuCycleKeys starts
with two signed visible-row limits for layouts 1 and 2, followed by two
twelve-byte arrow-key maps indexed from 9 through 20. ConstructionPreviewSprites names the existing sprite-base
byte after its nine-byte prefix. All three declarations are views; they allocate
no storage.

## Isometric coordinate grid

IsometricGrid is an eleven-column, sixty-one-row table of signed Integer X/Y
pairs. Its 2,684-byte view spans the existing 610-byte IsometricGridHead and
2,074-byte IsometricGridTail declarations. Both allocations and their order are
preserved. Initialization, actor spawning and state transfers share the view;
rows advance four bytes and columns advance 244 bytes. The following save Word
remains outside the view.

## Actor ledger and shared options storage

ActorLedgerAndWave retains the existing 132-byte backing: four eight-actor
LongInt arrays for balances, loans, loan charges and class-zero counts, followed
by the two Integer sine-wave divisors. State transfers keep the four 32-byte
blocks and two two-byte values in their original order. Private overlapping
index-zero views and their lower bounds remain intact.

MapFileCacheAndOptionsStorage retains its twelve bytes. LADEN uses the first
seven for the map filename list, signed count and loaded flag. The following
byte remains unexposed, and the final four bytes hold the options form pointer.

## Position table resources

GraphicResources views the existing ten-byte root: the low-quality sound byte,
one unresolved byte, and the Gfxpos and Grounpos table pointers. The adjacent
eight-byte TerrainPositionTables view holds the Straspos and Flusspos pointers.
BuildingPositionsPtr views the existing four-byte Hauspos pointer owner.
Allocation and release sizes, table bounds and signed renderer views are
unchanged; the loaders establish the names from their input files.

## Setup and session snapshots

InstallationDirectory views the existing 146-byte backing as String[144],
retaining the unused final byte. Setup reads that root from setup.dat and uses
it to construct the game-data, text, scenario, speech, bitmap and film paths.

WaveOutputState retains its eight-byte allocation and unresolved four-byte
prefix. SavedOutputVolume names the LongInt captured before mixer activation
and restored at shutdown. PlayerSetupSnapshot retains its 264 bytes: eight
player color-order bytes followed by a full String[255] display name. The
background timer saves and restores them around scenario loading. Packed-record
copy casts retain their original forward-copy intrinsic.

## Menu state storage

ModeButtonStates retains the existing twenty-four bytes used by mode-button
activation, redraw and state-file transfers. AuctionStateStorage and
SabotageWindowStorage retain their 126-byte and 22-byte allocations and the
independent scheduling, selection, window and cleanup views over those bytes.
AuctionDecisions exposes the existing actor-indexed LongInt bid limits, the
Word selector bits and the signed sabotage-selection byte. Construction and
event previews use these fields in place of numeric interior projections.
The independent auction window view and all surrounding fields retain their
original allocation, width and order. Its first six bytes retain the unresolved
timed-event Word and the signed main-window position saved during the temporary
terrain event. Timed-event state transfers preserve their separate two-byte
and four-byte chunks. The auction form pointer keeps its following four bytes.

## Shared caption pointers

SharedTextPointerStorage is the existing twenty-byte allocation. Its packed
view holds five far pointers: the common caption table, editable currency text,
and the sabotage heading, cancel caption and apply caption. Common-text startup
allocates the first two; sabotage startup allocates the final three. The loaders
and corresponding release routines retain their original capacities and order.
Local views with typed string pointers still refer to these same slots. Currency
text in the build menu, upper menu, monitor messages and rendered values is named
for its use in monetary labels and suffixes.

## Bitmap banks

SharedBitmapStorage retains its 70 bytes. SharedBitmapSlots views the cached
background canvas handle as a Word, followed by seventeen far bitmap pointers.
The field names follow the native file loads and their drawing uses.
AdditionalBitmapStorage retains its 16 bytes: four unresolved prefix bytes
followed by the groundan, granim2 and auto bitmap pointers.

Both views add no allocation and preserve loading and release order. The local
Word aliases in EREIGN name the first bank directly because Delphi 1 rejects
unit-qualified record fields in an absolute declaration. The
[bitmap probes](../tools/test_path_owners.py) check all field offsets and widths
in both editions.

BitmapCanvases is a 36-byte span over the existing handle declarations from
PalmAtlasDC through MainMapCanvasHandle. Its named Word fields retain the
intervening storage and unresolved words. The span creates no allocation.

EndMenuResources views the unchanged ten-byte EndMenuResourceStorage: the
Exitform background bitmap pointer, BilButPr pressed-buttons bitmap pointer,
pressed control byte and one unresolved byte. Loading, button handling and
both bitmap releases share these fields. No cleanup behavior changes.

LocaleMode names the existing byte selected by MODATYP.DAT's D, A, E or F
country code. Date suffixes, number separators and filename-error messages
share this value. LocaleModeStorage retains its original one-byte allocation.

CurrencyDisplayState names the LongInt factor loaded from Sonstige.txt's
Waehrungsfaktor row. Its 256-byte prefix leaves the existing wave-playback and
context-hint state untouched. The formatters use the same factor and overflow
branches. ModeButtonCanvasHandle is a Word alias over the existing two-byte
ModeButtonCanvasStorage used by toolbar bitmap drawing.

MAP's tile point, byte and word grids, actor frame/state views and byte animation
tables have names that describe their observed uses. Array bounds, element
strides and separate signed or unsigned views retain their native layout.

## Sprite scratch and slope heights

SpriteRenderScratchStorage retains its 60 bytes. The renderer uses the signed
58-byte TSpriteRenderStateView, while SpriteBackgroundScratch views clipping
dimensions as Words and screen coordinates as Integers. These overlapping
views preserve the different native interpretations. Prefixes and unresolved
bytes remain explicit, including the final two bytes outside the renderer view.

DATEN.TerrainSlopeHeights overlays the existing 94-byte RenderOptionStorage.
Its 46-byte view names the eight-byte prefix as LeadWord, ThirdByte, GapByte
and MidLongInt, then nineteen Integer height offsets. Option initialization
and state IO share LeadWord and ThirdByte for the saved three-byte prefix.
Animation and event readers keep their original index expressions and reuse Values.
The original initialized bytes and allocation remain unchanged.

MAP.ConstructionCosts is a packed view of the existing eight-byte
DemolitionAndLineCostStorage. Its two signed LongInt fields name the
demolition and line-placement costs per tile. Economy loading, demolition,
line placement and preview share the fields. State IO still transfers only
the first four bytes for the demolition cost. No storage is added.

## Main layout and file menu views

SCHIRM.MainControlLayoutRows views eleven packed rows of five signed Integers
inside the existing MainControlLayoutRowBytes initializer. It covers 110 of the backing's
142 bytes; the final 32 bytes remain outside the view. The original initializer
and its Data1400 owner are unchanged.

MAP.FileMenuState views all 18 bytes of FileMenuStorage: two far pointers, two action
bytes, a map-name list pointer, a Word count, a cache byte and an unresolved
final byte. File-menu scan and list population write and read MapCount directly.
ToolPreviewState views the existing eight-byte preview allocation as three
Words and two Bytes. PreviewKind is the unsigned Word over PreviewKindStorage;
EREIGN and ANIM share that alias for construction previews and slot resets.
OptionsFormSlot names the far pointer at byte eight of Pad6ED4. These absolute
aliases retain the original field widths and allocate no storage.

DATMENU.TFileMenuControlView uses the existing UIBASE.TTextInput layout for
the embedded file-name editor. Constructors keep their callback provider;
keyboard, pointer, save and delete handlers use its Focused and Text fields.
The same packed view includes the file list and its up/down buttons, covering
the complete 1248-byte form prefix. The layout probe checks the input bytes
and both button pressed flags; handlers no longer project these controls
through local byte arrays.

## Start-screen caption owners

StartFormPtr, StartNormalModeCaption, StartScenarioModeCaption,
StartScenarioDescriptions and StartScenarioModeActive replace the opaque
Pad66CA allocation. Both mode captions and each description occupy 256 bytes.
German has six descriptions; English has twelve. The selected scenario IDs
remain a separate domain: 1 through 6 and 8 through 13, with no ID 7.

The complete band before LoadGameFormPtr remains 2054 bytes in German and
grows to 3590 in English. Its mode flag is one byte, followed by natural
alignment before the next pointer. These are actual storage owners; casts
used by existing callers add no allocation. The extra 1536 English bytes hold
descriptions, not control instances or a separate snapshot bank.

The dual-target compiler probe checks the full owner extents, all description
addresses and strides, string assignment capacities and the following pointer.
Existing German caller checks retain their native addresses. The English
control instances and expanded loader are described in the
[start-screen reconstruction](game-binaries.md#english-start-screen-reconstruction).
The complete English build also matches its reference; see the
[shared build evidence](game-binaries.md#exact-shared-language-builds).

## Scenario building-choice views

SetScenario10BuildingChoiceCount uses the existing pointer in
MAP.Pad70E2 at byte offset 8. InitializeBuildState allocates its 533-byte
backing; native indexed accesses establish thirteen rows with a 41-byte
stride. The helper writes seven to row 10's first byte. Its local
TBuildingChoiceTable is a non-owning view, not another allocation or a claim
that every byte in a row is a count.

ResetBuildMode14Scroll receives the existing build-menu view. Its F1ED pointer
uses the existing Integer array with lower bound 9, so index 14 is the native
word at displacement 10. The reset's broader purpose remains unresolved.
Neither helper changes pointer ownership, storage extents or field widths.

Build-menu mouse, keyboard and collapse handlers share TBuildMenuState with the
menu helpers. The class retains its 127-byte private backing, including the
original unaligned pointer positions exposed by the packed view.

Main-window input handlers use the shared state view for scrollbar flags,
thumb positions and pointer modifiers. The panning anchor exposes signed X/Y
screen coordinates and the same four-byte saved value through a packed union.
The compiler probe checks that union's size and both coordinate offsets.
News-monitor mouse and keyboard callbacks use THauptschirm.Hauptbild through
the existing MainScreenFormPtr. They keep the TControl.Refresh receiver
without repeating the main form image prefix.

## Storage versus views

GameSaveVersionBytes owns the six-byte native save-version string, including
its short-string length byte. The following two-byte ActorProcessingOptionBytes
owner exposes ActorUpdatesEnabled and AnimationsEnabled through the packed
ActorProcessingOptions view. Saving retains both single-byte option writes
and the edition-specific version bytes; this is not the project release version.

MapFacingStorage retains the two-byte native allocation. Only its first byte
is established as the signed MapFacing value; the second remains unresolved.
Event actors, saved-state loading and the orientation setter share the signed
MapFacing alias. Terrain case selectors retain an explicit Byte cast for
their unsigned interpretation.

GameSpeedPeriod is the shared four-byte LongInt view used by timing, the
options slider and saved-state IO. Its low and high byte owners retain
their native two-byte extents and allocation order. Both stream operations
use the complete scalar; runtime code no longer casts the low owner or
writes four bytes through a Word declaration.

WindowActivationRestoreStorage retains its two-byte allocation and initial
contents. RestoreGameWindowsOnActivate names the first byte; the neighboring
byte remains unresolved. Initialization, main-window startup and background
activation use the same Byte alias.

MapImageWidthWord and MapImageHeightWord expose the two native dimension
words. PackedMapImageDimensions is their shared four-byte LongInt view:
width occupies the low word and height the high word. Initialization keeps
one packed store for 624 by 405; state IO keeps its separate two-byte
transfers. The height-save alias is retired, and backing extents stay
unchanged at two bytes for width and twelve for height and menu data.

State IO and option initialization reuse the existing unsigned Word views
for economy difficulty, initial kind-12 chance, status ticks, event phase,
terrain mode, river count, help setting, leveling seed and terrain presets.
Duplicate save-only aliases for those cells are retired. Accounting, actor
finance and START use the same EconomyDifficulty view. Context hints write
UnresolvedHelpSetting. The timer keeps its signed tick view; the leveling
seed keeps a wider unsigned save view beside its signed byte runtime alias.
These state transfers retain their original order and two-byte widths.

FacingRotationTables views the existing eight FacingRotationKeyBytes as
NextFacing and PreviousFacing arrays. The initialized rows map each of the
four facing indices to its next or previous cyclic value. The main-window
keyboard handler indexes these Byte tables directly and retains its
reserved stack word, key pairs and near helper call order. No new storage
or unit dependency is introduced.

MusicOptionsView is a packed two-byte TMusicOptionsState over the unchanged
MusicOptionBytes initializer. Enabled is the Byte used by MIDI playback and
the options toggle. UnresolvedSavedByte retains the preceding byte without
assigning it an unsupported role. State IO transfers each byte separately,
in the original order. Both bytes keep their original defaults.

TerrainEventFlags is a packed three-byte view for low-terrain damage,
random-tile damage and the kind-43–45 area effect. The first two bytes
remain in TerrainEventFlagBytes; the third occupies the first byte of
TerrainEventTailStorage, whose neighboring byte remains unresolved.
Scheduling, initialization and frame updates use the named fields.
State IO still transfers only the original first two bytes separately,
and renderer readers retain their signed StormSurgeActive alias.

MAP.TMapDataGrid is a five-by-five array of Word, fifty bytes in total.
InitializeMapDataGrids allocates eleven such grids into the existing G71F2
pointer slots zero through ten, then LoadMapDataGrids fills them from
Maperste.dat. ReleaseMapDataGrids frees those same eleven allocations.
Later pointer slots also hold temporary map workspaces, so this work does
not assign the entire pointer bank a grid-only type. The nested reader takes
a grid by reference and shares its parent's Text variable; neither the type
aliases nor its captured file reference allocate another grid.

The construction classifier and area queue read the sets at DS:13D8 and
13F8 through the existing logical data backing at PadData1200_018A plus 4E
and 6E. Their former PadData1200_00CA plus 40/60 expressions addressed 130A
and 132A in the current build. These are non-owning views of the initialized
pool, including the contiguous following region, rather than new allocations.
The [construction finding](findings.md#construction-state-machines-and-set-backing-2026-12-02)
records the complete segment comparison and the corrected historical claim.

A backing allocation owns bytes. A pointer cast, absolute alias, overlapping record view or high word of a LongInt does not allocate another object. Record the backing extent, offsets, width, signedness and lifetime before assigning a semantic type.

DGROUP's stored bytes and loader-zeroed allocation are different domains; see [native format](native-format.md#dgroup-and-mapped-bytes). A DS-relative offset is not a packed instruction address.

DataVal's `TerrainLikeStructureKinds`, `TerrainDisplayStructureKinds`, `RevenueRateCappedBuildingKinds` and `ResetAmountBuildingKinds` each view 32 bytes at their recorded offsets in expanded DGROUP. They share the existing constant storage. The former `$CE` displacement compensation selected different bytes; a linker displacement must not change a view's backing. [Native recovery tests](../tools/test_native_recovery.py) check both the logical positions and every byte of these sets.

The `TerrainSlopeTableOffsets`, `SlopeCornerHeightDeltas`, `MapImageHeightWord` and `NewsCategoryByMessageKind` views follow the same logical-offset rule. Their complete extents are 36, 152, 2 and 180 bytes; historical piece names such as `Arr1134` remain storage fragments rather than addresses for these views.

## Variant menu bounds

DATMENU owns Data1812: 190 bytes for German and 206 for English. English
inserts two rectangles with signed Integer coordinates (8,158,85,176) at byte
136. The generator derives those 16 bytes from the coordinates and preserves
the existing tail. MAIN source slicing and owner order stay unchanged;
DataVal provides a matching absolute view with no allocation.

The file-menu table occupies the first 168 or 184 bytes, with 21 or 23 rows.
DATEN.EndMenuBoundsOffset derives the adjacent end-menu base from that row
count. Its eight rows span the final 22 bytes of Data1812 and all 42 bytes of
the following EndMenuBoundsContinuationBytes owner. ENDE readers use the variant base and its
width/height offsets. The complete 64-byte end-menu table is unchanged between
references. The wider EndMenuBoundsContinuation view continues across its existing backing
pieces; it does not become another allocation.

Generator checks compare the complete producer and adjacent table with both
references. The compiler fixture independently captures owner sizes, adjacency
and compatibility aliases before comparing the English tables. This local
layout result does not prove English VMT targets, later data placement,
callback recovery or complete executable equality.

## Concrete boundaries

- `MAP.MainScreenFormPtr` is a global far-pointer slot; the record reached through it is another object. Do not confuse the address of the slot with the stored pointer.
- `MAP.WaveEffectsVolume` is numeric LongInt state in the reviewed volume path, formerly named P6334. [The volume finding](findings.md#numeric-volume) explains the arithmetic evidence.
- `SharedButtonBitmaps` is declared in MAP and used by BACKGROU's close handler. The array grouping and concrete source owner are reconstruction choices; the native reference addresses and release operations are the underlying evidence.
- An opaque packed record can expose one observed field without establishing the pointee's total allocation size or original class.
- GELD's previous-mode, next-mode, item-to-mode and selected-item tables are six-byte fields at DS 0x3232, 0x3238, 0x323E and 0x3244. `FinanceModeTables` is a 74-byte view over DataVal's `Data3200` composite view. The four managed aliases use the owning `Data3200_L0000` literal prefix as backing. The larger composite view does not prove an original semantic allocation boundary.

[MAP.PAS](../src/main/MAP.PAS) declares all three examples; [BACKGROU.PAS](../src/main/BACKGROU.PAS) releases `SharedButtonBitmaps` and [SOUND.PAS](../src/main/SOUND.PAS) uses `MAP.P6334`.

## Layout edits

Check every affected caller and view before splitting a pad or changing a field type. Preserve total packed size and known offsets, and verify source/compiled layouts separately. A type used for code generation is not proof of the original declaration.

Do not replace pointer semantics with two unrelated words solely because cleanup bytes agree. Conversely, a four-byte scalar used in arithmetic is not a pointer simply because it occupies the same width.

## DGROUP order

DCC writes a 64-byte DGROUP header, then the typed constants in reverse unit-initialization order (program first, System last), checked with a four-unit toy program. The original's game constants therefore fill [0x0040, 0x3E6A) and the stock units' [0x3E6A, 0x4A82): the rebuilt 3,096-byte library block equals that range outside pointer slots. DATAVAL emits only the game range (`GAME_DATA_START`, `GAME_DATA_END`); the header and library bytes come from DCC and the linked units. Without the implementation dependency below, the game units' initialized constants precede DataVal and displace its pool.

DataVal imports the recovered owner types through their interfaces; their implementation sections may refer back to the shared pool. GFX follows that pattern instead of importing DataVal in its interface. This is a reconstruction layout constraint; original unit ownership remains unresolved. DataVal has no executable initialization section. MENU’s row colors at DS:337C are a local four-byte view into Data3200, replacing a duplicate pair; two direct formatter calls also remove eight initialized pointer bytes. Direct calls in ABRECHNE’s score-submission and expiry routines remove another five initialized adapters (20 bytes). ABRECHNE’s phase routine calls its six exported accounting/category providers directly, removing 24 initialized bytes; SEG15’s category update routines no longer assign stack function-pointer adapters. KOMPASS also uses direct money, ratio and byte-category exports, eliminating three more initialized pointers (12 bytes). EREIGN calls seven exported native providers directly instead of storing eight initialized function-pointer adapters, removing 32 bytes; its height reader keeps the signed result interpretation and its sound reader passes the existing packed coordinate field. The game range occupies its native offsets. Main-window VMTs at DS:150A, 152A and 154E use typed constants with relocated procedure pointers; DATWIN constructors use zero-storage aliases instead of allocating local copies. These aliases remove 104 duplicate bytes. The native calendar, credit and progress table section records an intermediate 16-byte excess; the current initialized extent is native, as described below. The pool check compares every other byte directly and checks all three complete headers and all 20 slot providers independently of function-window overlap. Raw relocation encoding still differs.

A cell that DataVal already holds is therefore declared by its reader as a view, `absolute DataVal.Cell<offset>` ([gen_data.py](../tools/gen_data.py) `UNIT_VIEWS`), never as a second typed constant: GFX `NameMap6` at 0x134C (also read by DATEN `2:2493` through `[di+0x134C]`), EREIGN `SpawnOffsets18` at 0x34B0 and `EventSites18` at 0x36A0. Each offset is the unique match of the table's bytes in the original's expanded DGROUP. OBJEKT `G3CF4` (0x3CF4, read by MAP), SOUND `W3DCE` (0x3DCE) and `Pad3E24` (0x3E24, the `Loaded` flags) are views too; they were BSS variables named after these initialized cells.

Initialized procedure-pointer adapters also shift DataVal. GELD's obsolete query adapters use the exported functions directly, following the native calls and argument bytes. Its price-caption callback uses SEG24's existing whole-receiver view for the native near-VMT calls; constructing a far pointer to that VMT emits different instructions.

Uninitialized variables follow in the same unit order from 0x4A82, the end of the initialized image. MAP's block is the first: `ProgramAndAccountingStorage` holds the 108 native bytes [0x4A82, 0x4AEE) before `AccountingSaveBlockHead`, and the records overlaid on it (ABRECHNE's accounting and stream views, the DPR's `ModuleState`) count their pads from 0x4A82. The stock units' BSS begins at 0x737E, right after MAP's `ContextHints` (library segment 26 reads 0x737E natively). Game code reads the library's `Application` (DS 0x74CA) directly; no game unit declares a slot over it.

MAP owns the four-byte pointer slots `UnresolvedBuffer` at DS:7376 and `ContextHints` at DS:737A, immediately after `BuildingAttributesPtr`. ENDE in the German edition and COMMONTX in the English edition allocate and free their 1224-byte and 1085-byte heap buffers. The latter holds 35 short strings used by context tips and finance captions; the former's content role remains unresolved. Keeping both slots in MAP preserves the native BSS addresses when game code units follow native segment order. GELDMENU reads `MAP.ContextHints` directly. These source owners are reconstruction choices, not recovered original declarations.

The program no longer calls `LoadData`. The shared backing remains linked
at [0x0040, 0x3E6A). Non-pointer bytes, including VMT headers, agree; relocated
virtual targets are checked independently. DCC omits DataVal's data publics from its
map when the unit has no linked code. Operand checks therefore compile a separate
`DATAREG` probe against the same source, obtain its named views from that fresh
map, and transfer only views inside the unique complete backing shared by both
images. Canonical code and BSS bindings still come from the canonical image's
own fresh map. The calibration helper adds no runtime root or storage to the game.

## Compiler-owned label table

The label table at DS:1492 is emitted by DCC for DataVal's `TNativeTextLabel`,
an empty descendant of `DATEN.TLabelCallbacks`. Its inherited initializer uses
the native direct constructor ABI. `LabelVMT2Anchor` is an empty packed record
with zero size; the `LabelVMT2` and `BytesLabelVMT2` aliases view the following
28-byte compiler table. They allocate no additional storage. The managed row
classifies the table as a compiler literal, rather than a typed-constant object.

The map-only `DATAREG` probe explicitly constructs this type so smart linking
retains the same table as the finance initializer. Its extra construction is
confined to the calibration program. Complete pool and provider checks remain
required before transferring its aliases to the game image. Initialized data
fell by four bytes in the label-only change. The current finance-table layout
is described below.

## Compiler-owned finance tables

The finance menu button and value toggle tables occupy DS:324A and DS:326E,
with 36-byte and 32-byte extents. DataVal emits empty descendants of GELD's
`TFinanceMenuButton` and `TFinanceValueToggle` at these positions; zero-size
anchor records expose the existing table views. The two tables replace both
unrelocated native pointer bytes in the pool and duplicate local finance tables.
The finance initializer calls all five control constructors directly. Its last
private four-byte constructor binding is removed, saving 72 initialized bytes
in total. The shared button binding remains for other callers.

GELD exposes the two callback types through its interface. Its mode-table alias
is private, and DataVal is an implementation dependency. DataVal depends on
GFX in its implementation to keep GFX's existing 44 initialized bytes after
the pool. This is a reconstruction placement constraint, not evidence of the
original unit dependency graph. Initialized data is 19166 bytes, 92 more than
the native image; the game pool still starts at 0040. The complete pool check
covers 107 table headers and 692 relocated virtual targets. The calibration
program retains the compiler-owned tables and asserts zero-size anchors.

## Compiler-owned compass tables

DataVal's CompassSouthToggleVMT, CompassEastToggleVMT, CompassNorthToggleVMT
and CompassWestToggleVMT views occupy native DS:18FA, 191A, 193A and 195A.
Each has a 32-byte compiler VMT for an empty native-layout descendant of the
corresponding KOMPASS direction toggle type. CompassCollapseButtonVMT is the
36-byte collapse-button table at DS:197A. All five replace
manual typed-constant owners without adding storage. Their anchor records have
zero size; the managed rows classify the emitted tables as compiler literals.

This conversion brought `COMPILER_CONTROL_TYPES` to eight compiler-owned table types;
all other reviewed control tables still use typed constants. The compass
initializer constructs its five controls through inherited Pascal constructors.
The calibration program explicitly retains these types, checks their zero-size
anchors and transfers only views in the fully checked shared pool. The pool
still starts at 0040 and initialized data remains 19166 bytes. Native original
unit ownership remains unresolved.

## Compiler-owned loader tables

The selector at DS:1E52 and up/down/cancel/load buttons at DS:1E76, 1E9A, 1EBE
and 1EE2 use compiler-owned tables through zero-size anchor records. The
selector has a 33-byte instance and 36-byte table; each button has a 278-byte
instance and 36-byte table. These five tables replace manual owners in place.
The loader conversion brought the selection map to 13 compiler-owned tables; the full
shared-pool check still covers 107 headers and 692 virtual targets. Initialized
data remains 19166 bytes and the pool begins at 0040.

TLadenForm's Selector field uses the actual TLoaderMapList object instead of
an opaque 33-byte array. Its extent and all following field offsets are unchanged.
The scroll actions use the object's DS-relative VMT operations. The previous
PSub7.Disp far-pointer view was not a valid representation of the native near
VMT offset. The list's two nonvirtual scroll queries belong to TBitmapList;
their complete 27-byte and 34-byte bodies agree with the native image.

## Toggle selection and compass instances

TBitmapToggle.ClearSelection represents native 24:06FE as a nonvirtual instance
method with an image pointer. It does not add a VMT slot, data table or storage.
The compass ModeButtons field uses four actual TBitmapToggle instances, each
280 bytes, replacing equally sized opaque records. MouseControl and the following
fields retain their offsets. The existing TCompassStateView remains a view of
those same instances. Initialized data remains 19166 bytes; this change removes
code and corrects receiver contracts rather than changing data placement.


## Compiler-owned score-category tables

The score window uses named old-object types for all ten controls. Ten empty
DataVal descendants own native compiler tables: the close/back/clear buttons
at DS:23D6, 23FA and 241E, and category toggles at DS:2442, 2462, 2482, 24A2,
24C2, 24E2 and 2502. The category values are 1 through 6, then 0. Button instances
remain 278 bytes and toggle instances 282 bytes. Their zero-size anchors and
alias views do not allocate additional storage. Managed rows classify these
complete tables as compiler literals; native headers and every method provider
are independently checked.

The close-button table initially needed a manual constant and constructor binding
to keep the preceding block linked. InitializeOptionsWindow passed 45 native table
arguments as numeric offsets, leaving the linker without references to those
owners. These arguments use Ofs on their canonical DataVal aliases. They
retain the block through the options code's existing argument packets, allowing
the close table to become compiler-owned and its constructor to be direct. No
startup loader or artificial runtime references are needed. The remaining settings-toggle helper
is unfinished; music toggles, labels, buttons and sliders use native Pascal constructors.

The score conversion brought the selection map to 23 compiler-owned tables. The full pool remains at
DS:0040 and still contains 107 checked headers and 692 checked virtual targets.
Initialized data remains 19162 bytes, 88 above native. Original source-unit
ownership remains unresolved.


## Compiler-owned options buttons

OptionsCloseButtonVMT, OptionsDoneButtonVMT, OptionsScoresButtonVMT and
OptionsCreditsButtonVMT occupy native DS:1F06, 1F2A, 1F4E and 1F72. Empty
DataVal descendants of the corresponding named OPTION callback types emit each
36-byte table for a 278-byte instance. Zero-size anchors preserve the native
positions without duplicate storage. Their four managed rows describe
compiler literals; complete headers and all seven providers are independently
checked. The button conversion brought the selection map to 27 compiler-owned tables.

The eight options labels reuse the existing TNativeTextLabel table at DS:1492.
No label table or constructor-pointer binding is added. All twelve controls now
use inherited Pascal construction. The remaining 14 settings toggles still pass canonical table offsets through
their unfinished helper. The music toggles and four sliders use the
compiler-owned tables described below. The
complete pool stays at DS:0040 with 107 headers and 692 providers; initialized
data remains 19162 bytes. Original source-unit ownership remains unresolved.


## Compiler-owned options sliders

The MIDI-volume, wave-volume, alternate-wave-volume and game-speed controls use
40-byte compiler tables at DS:2176, 21BE, 2206 and 232E. Each empty DataVal
descendant inherits its named OPTION callback type and the shared DATEN slider
callbacks. All four instances remain 62 bytes. Zero-size anchors preserve native
table placement, and managed rows describe the complete compiler literals.
The table headers and eight method providers are independently checked.

The slider callbacks use the inherited LongInt Value field at offset 2C
instead of a generic form-record view. The shared arrow, release and page-step
sound methods override the corresponding native virtual methods. All four
constructors call the existing Pascal slider constructor directly; the OPTION
Far9EB proxy is removed. The slider conversion brought the selection map to 31 compiler-owned tables.
The pool remains at DS:0040 with 107 headers and 692 providers. Initialized data
remains 19162 bytes, 88 above native. Original source-unit ownership is unresolved.


## High-score owners and record layout

The reconstruction keeps these uninitialized storage owners in MAP. Native
writes, reads and allocation calls establish their widths and relative order;
they do not recover the original Pascal unit ownership.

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

DCC supplies the alignment gaps before the caption pointer and selected track.
The next owner is FinanceMenuFormPtr at 6F04 or 7730. EndingMusicStateView is
a 26-byte absolute view, beginning at HighScoreCaptionsPtr in MAIN and
AdditionalHighScoreCaptionsPtr in English. Playback, caption and ending-window
readers use their named owners directly; ending callbacks use typed absolute
aliases of EndingFormPtr.
The native pointer test checks its relationship to the compatibility span.
These views span existing owners and alignment, without a second allocation.

THighScoreEntry is a packed 67-byte record: EntryLabelText at +0 and
RecordedDateText at +21 are string[20], RatingScore at +42 is LongInt, and
NetWorthText at +46 is string[20]. CheckScenarioOutcome supplies DateToStr(Date)
and FormatScaledInteger(ComputeActorNetWorth(1)) for the date and net-worth
fields. The first label's precise game role remains unresolved.

MAIN allocates a 4690-byte ten-by-seven table and 4096 bytes of captions.
English pairs four allocations and frees: 4096 caption bytes, a 9380-byte
ten-by-fourteen current table, a 4690-byte legacy table and 1536 bytes of
additional captions. No extra zero-fill or pointer clearing is introduced.

## Compiler-owned music toggles and track-state views

The music master switch, seven track-enable controls and seven track selectors
use 15 compiler-owned tables at DS:1F96 through 2156, in 32-byte strides.
Each instance remains 280 bytes. The master and enable controls inherit the
alternate toggle callbacks; selectors inherit the standard toggle callbacks.
Zero-size DataVal anchors and alias views preserve placement. Managed rows
record the complete compiler literals, with native headers and all six
providers checked independently. The music conversion brought the selection map to 46 compiler-owned
tables; all 107 headers and 692 virtual providers remain checked.

Playback uses MusicTrackEnabledFlags, SelectedMusicTrack, SavedMusicPosition
and ScaledMidiVolume from their MAP owners. Options routines retain a Word
absolute alias for the selected track; playback keeps the owning Integer
type. Prefix records introduce no additional owners and are no longer
needed by these readers. The linked checks independently calibrate the
owners against the compatibility span and compare every track-flag cell
reference with native code. Complete helper and playback bodies remain
checked. Current image measurements belong to [status](../STATUS.md).

## Remaining options settings tables

Fourteen additional typed settings toggles bring the compiler-owned selection
map to 60 tables. Their named Activate callbacks retain the native alternate
or standard toggle parent. All 45 options controls use direct constructors;
checks cover 1009 argument-preparation instructions and every table/receiver
pair. Native news category numbers and the unresolved difficulty-linked role
remain explicit. No storage extent or pool boundary changes.

## Options form fields and dispatch

The options form declares its 45 control instances with the existing typed
button, toggle, slider and label definitions. Their native extents replace
partial byte fields and compensating padding. Fifteen bitmap references and
a packed 12-byte drag state occupy the same native positions. Published form
field offsets and the complete instance size are checked against the reference.
Control constructors still install the compiler-owned native tables from the
shared DataVal pool; typed form fields introduce no second storage owner.

Options lifecycle methods and the track-selection helper use those same typed
fields directly. The helper addresses its seven selection toggles and bild
through TOptionenform, sharing the existing OptionsFormSlot pointer owner.
Close, done, high-score handoff, animation and overlay callbacks share that
pointer owner. Animation and overlay callbacks use the typed main-window
view and main image. Caption assignments use the native bounded short-string
helper. The shared legacy dispatch view remains for other units and continues
to describe calls through installed native tables.

## Native calendar, credit and progress tables

DataVal emits compiler-owned tables for the calendar at DS:1744 (8 bytes),
the credit close buttons at DS:3D5C (36 bytes) and the progress indicator at
DS:3E4E (28 bytes). Their native instance extents are 10, 278 and 23 bytes.
The calendar header has no virtual slots; its constructor still needs the
existing VMT word. Empty anchor records and absolute aliases add no storage.

The native shared range already contained these bytes. The former GFX credit
literal and compiler calendar table, plus the progress constructor's extra
base table, are removed. Constructors select the compiler-owned tables
at native offsets. The shared map covers 109 headers and 699 providers,
including 63 compiler-owned types. All non-pointer pool bytes and every
provider are checked independently.

DataVal.ClassSlotIndices is the canonical signed view over Cell134C. GFX
exports its type and reads the same view as DATEN; neither reader allocates
another copy. This removes the interface dependency that prevented DataVal
from using GFX's recovered callback and calendar types. Managed data rows
record the alias backing and compiler-literal owners. Original source-unit
ownership remains unresolved.

Initialized data is 19090 bytes against native 19074. The remaining 16 bytes
are exactly four initialized pointers after the game pool: slider, button,
list and text-input constructor adapters. Their complete targets are checked.
MAP.TerrainHeightMap is at 5510 against native 5500. No padding or address compensation
is introduced. Raw whole-file equality remains false.

## File dialog tables and calendar month lengths

The file dialog constructs its list, up/down buttons and name input through
four native Pascal types. Their compiler-owned tables occupy DS:178A,
17AE, 17D2 and 17F6. Native instance extents are 33, 278, 278 and 275 bytes;
slot counts are seven, seven, seven and five. The shared pool includes
67 compiler-owned types. These replace existing table allocations in place.

DataVal.CalendarMonthLengths views the first 48 bytes of the existing
62-byte typed constant at DS:174C. Four rows and one-based month indices
preserve the native DS:174B operand and retain the complete constant.
The former Data1600 reference selected the wrong table. Using the actual
calendar reader retains this block when the neighboring table becomes
compiler-owned; no retention-only runtime call is added.

Initialized data is now 19082 bytes against native 19074. Only the menu's
slider and button constructor adapters remain, eight bytes after the pool.
MAP.TerrainHeightMap is at 5508 against native 5500. Whole-file equality remains false.

## Native initialized-data extent

The menu slider and five buttons use named Pascal object callbacks and
direct constructors. Six compiler-owned tables occupy DS:32A0, 32C8, 32EC,
3310, 3334 and 3358. Their native instance extents are 62 bytes for the
slider and 278 for each button. The shared pool has 109 headers and 699
providers, including 73 compiler-owned types.

The final slider and button constructor-pointer adapters are removed.
Initialized data is now 19074 bytes, equal to the native extent, and
MAP.TerrainHeightMap is at native DS:5500. All non-pointer bytes of the shared pool
retain their native offsets and contents. This does not prove complete
file equality or raw equality of the relocated pointers.

FinanceModeNameIndices is the canonical six-byte signed view at DS:328E,
backed by the existing 18-byte FinanceModeAndTaxCycleBytes literal. The finance caption
reader uses this view directly. Its former broad alias over Data3200 could
let the linker discard the later literal after converting the following
menu table. No storage or retention-only runtime call is added.


<a id="remaining-selector-chain-serialization"></a>

## Native data ownership and selector-chain serialization

The canonical build reproduces the complete data segment literally:
11641 stored bytes, 19074 expanded initialized bytes and all raw relocation
records agree with the German reference. The integration check requires all
three to remain equal, alongside all 25 game code payloads and their relocation
tables. Whole-file equality remains false because five SDK code segments differ.

The 109 compiler-owned control types and adjacent initialized declarations
are distributed among 14 game units. Shared record declarations live in SEG24.
The compiler dependency chain preserves native code packing and emits the
native data relocation order without changing procedure bodies or adding
runtime roots. Physical allocation grouping is a reconstruction choice; it
does not prove the logical owner of every adjacent literal.

Reference-derived constants remain in ignored, generated per-unit includes.
Tracked Pascal contains include directives and direct references to declaring
units. DATAVAL provides zero-storage compatibility aliases for isolated
compiler probes and is unlinked from the program. Managed data rows name the
including declaration unit; aliases retain their backing relationships.

Earlier shared-DataVal builds had 47, then 36 differing selector-chain bytes.
Reordering imports alone left them unchanged. Moving all type definitions
upfront or moving Credit's trailing block alone changed allocation offsets and
broke game code. Those rejected experiments remain local under
`.scratch/vmt-chain-order/`. The successful ownership/dependency change uses
normal Delphi compilation and stock W8LOSS, with no postlink chain rewriting.
The raw linker image retains its pre-optimizer far-pointer fixups and is not
compared as if it already held selector chains.


## Activation base and native VMT fixup order

TBitmapControlBase owns the four geometry words, enabled byte and existing
Activate method. TBitmapControl inherits these and declares Enable, Disable,
Draw and RestoreBackground. The VMT pointer remains at instance offset 9,
Activate remains slot 0, and all descendant field and method-slot offsets stay
unchanged. The seven-byte method at 24:00B3 is now bound to
TBitmapControlBase.Activate through the managed function store.

This inheritance split changes the compiler's VMT fixup ordering without
adding code, initialized data, a constructor call or a retention root.
Logical data differences fall from 47 to 36 bytes, all still selector-chain
links. All 831 selector bindings and the remaining import fixup agree with
the reference. All 25 game-bearing payloads and their 569 raw relocation
records remain literally equal. Native table headers and 699 slot providers
remain covered by the integration checks.

This is a reconstruction hierarchy supported by layout and emitted bytes,
not a recovered original base-type name. An abstract legacy-object method
was rejected by Delphi 1, so the base owns the existing empty implementation;
no replacement method or wrapper was introduced. This inheritance change alone did not resolve chain ordering; the allocation
change above completes data equality. Whole-file equality remains false.
