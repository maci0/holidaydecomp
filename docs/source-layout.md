# Source layout and naming

The tracked program units, form classes and support code are reconstructions. Original filenames remain unproven. See the [current unit map](units.md) and [native identity conventions](native-format.md#native-addresses).

## Generator templates

[gen_tree.py](../tools/gen_tree.py) owns generation and native ordering.
Static multiline literals live in [declarations.py](../tools/pascal_templates/declarations.py)
for measured types and variables, and [routines.py](../tools/pascal_templates/routines.py)
for recovered free routines and their evidence. Raw strings preserve Windows
path backslashes; Pascal strings keep their own quoting rules. The generated
units remain the compiler inputs.

Use the anchored patch tool and locked regeneration workflow when changing a
template. The first anchor selects its unique owner across the generator and
static templates. Each patch spec stays within one owner; use separate specs
when a change spans declarations and bodies. Syntax and composed imports are
checked before a file is replaced, including in dry runs.

Private type names describe their consuming subsystem or observed layout.
Published RTTI names, array bounds, signedness and independent storage views
retain their native constraints. A clearer type name does not prove a new
storage owner or prove unknown field meanings.

## Ownership evidence

- Form class names and published callbacks are observed in RTTI/form streams.
- Native class RTTI also retains unit-name fields; [findings](findings.md#native-form-unit-names-2026-12-01) records their differences from the current working filenames.
- Segment membership and relocation edges constrain source grouping.
- Unit filenames and many private record/field names are curated reconstruction choices.
- A declaration, a readable name or a matching byte sequence does not prove original ownership.

Program segment zero is split into STATEIO, BACKGROU and DUMMY in this reconstruction. STATEIO owns the six early routines at 0243..1FCD; its filename is a reconstruction choice. The Backgrou and Dummy identifiers survive in native class RTTI. BACKGROU contains the background form and its preceding routines. DUMMY contains the dummy form, its show/hide helpers and the later grid queries. Grouping the free routines there reproduces native placement; it does not prove their original source ownership. Other units generally follow program segments. REACH, POOLS and TABLES remain isolated support and are unlinked from the program. Local generated data includes supply initialized game-data backing in the declaring units. DATAVAL contains zero-storage compatibility views for isolated probes and remains unlinked. Generated data files are local build inputs, not reconstructed game logic.

MONITOR.PAS uses the native `Monitor` unit identifier from TFernseher type information. Its eight callbacks precede the remaining file routines, restoring all 57 discovered procedure entries in segment nine. This does not prove original filesystem names or ownership of every free routine.

GFX.PAS contains the calendar, drawing and game-resource helpers. CREDIT.PAS
uses the observed `Credit` identifier and owns the credit form and its callbacks.
The form metadata follows the helpers in their shared segment. The dependency
order preserves Dummy and WinProcs in segment zero without additional runtime
calls. The [Credit recovery finding](findings.md#2026-12-02-credit-unit-layout-and-native-memory-release)
records the boundaries, managed file moves and remaining comparison limits.

Segment eight uses five source units in native order: DATMENU, HIGHSCOR,
WASNUN, PAUSE and HELP. Their identifiers retain the observed spelling
`Datmenu`, `highscor`, `Wasnun`, `Pause` and `Help`. Published callbacks and free
procedures are emitted together in native address order. Shared form views live in the type-only DATVIEWS unit, with compatibility
aliases in DATMENU. This preserves interface traversal and does not prove
their original declaration owner. The [five-unit recovery finding](findings.md#five-native-form-units-in-segment-eight-2026-12-02)
records file moves, import precedence and comparison limits.

Segment seven uses INFOBOXU, KOMPASS and LADEN in native order, preserving
the observed identifiers `Infoboxu`, `Kompass` and `Laden`. Their class metadata
and procedures retain native placement. Shared record views live once in
INFOBOXU as a reconstruction choice; compass and loader callback objects are
declared in their own units. The
[three-unit recovery finding](findings.md#native-infobox-compass-and-loader-units-2026-12-02)
records file moves, the stock refresh repair and the literal loader VMT word.

Segment four uses SCHIRM and ENDE, preserving the observed `Schirm` and
`Ende` identifiers. Their published callbacks and free procedures follow native
address order. Shared non-owning views remain declared once in SCHIRM; this is
a reconstruction choice. The [main-window finding](findings.md#native-main-and-exit-window-layout-2026-12-02)
records the callback ABI repairs, stock form call and complete segment checks.

Segment five uses AUKTION and SABOTAGE, preserving the observed `Auktion`
and `Sabotage` identifiers. Class metadata and procedures follow native order;
shared views remain in AUKTION as a reconstruction choice. The
[auction and news finding](findings.md#native-auction-sabotage-and-news-call-bindings-2026-12-02)
records balance forwarding, news string copies, media getter order and the
expanded call-target audit.

UEMAP2.PAS replaces the working UEBERMAP.PAS filename and preserves the native
`Uemap2` identifier. Published callbacks and free procedures follow native
address order. The [overview finding](findings.md#native-overview-unit-order-and-idle-timer-case-2026-12-02)
records the idle timer case and complete segment and call-target checks.

UIBASE owns the reconstructed bitmap-control objects. The identifier is a
curated role name; the original unit name remains unresolved. Native definition
order and stock start-form SDK providers restore its complete stored control
payload and relocation records; the [control recovery finding](findings.md#native-control-layout-and-start-sdk-calls-2026-12-02)
owns that evidence and its limits. START uses the observed `Start` identifier.

START shares each text, constructor-state and mode-control record between
editions. Field-level ENGLISH guards retain the native differences. The
selected field order, widths and literal bounds are identical to the
separate layouts in both profiles.

Its opponent-count readers use the existing ActorCountBytes alias and
named indices shared with session setup and state IO.

START interleaves its published handlers and free procedures in native
order, calling the recovered UIBASE controls and stock form/timer setters.
The [start-window finding](findings.md#native-start-window-controls-and-stock-setters-2026-12-02)
records the removed stand-ins and the remaining loader-class VMT offset.

UBERMENU.PAS restores the observed `ubermenu` identifier for Tumenuform. Its
previous working name MENU collided with the VCL Menu property inside the
native window-state reader's with-scope. DATEN emits its procedures in
native order and names the paired stream operations WriteWindowStates and
RestoreWindowStates. The [window-state recovery finding](findings.md#native-data-unit-order-and-window-state-recovery-2026-12-02)
records the native frame, menu file move, call corrections and comparison scope.

UBERMENU also interleaves free procedures and published handlers in native
address order. Its terrain and construction refresh helpers retain their
native call contracts. The [upper-menu recovery finding](findings.md#native-upper-menu-order-and-terrain-refresh-2026-12-02)
records the removed empty proxies, corrected neighbor-update flow and checked
payload, call and relocation scope.

BAUMENU.PAS uses the observed `Baumenu` identifier for TBaumenue, replacing the
working BAUFEN name. Its published callbacks, private receiver helper and free
procedures share native definition order. The [building-menu recovery finding](findings.md#native-building-menu-unit-and-direct-keyboard-forwarding-2026-12-02)
records the file and binding moves, complete payload checks and direct keyboard
forwarding to the main form.

DARSTELL emits free procedures in managed native order. The linked stock
Printers unit follows it at native offset 33CA within the same segment. The
[rendering recovery finding](findings.md#native-rendering-order-and-stock-printer-ownership-2026-12-02)
records the literal payload and relocation-table comparison, the library
parser classification and the three evidenced renderer names.

ABRECHNE, ANIM and EREIGN emit their free procedures in managed native
order. The [object-slot recovery finding](findings.md#native-logic-order-object-slot-kinds-and-background-restoration-2026-12-02)
owns the twelve-segment audit, slot reset and drawing corrections. MAP declares
the shared TObjectSlotView used by animation, events, sound and auction code;
[data ownership](data-ownership.md#object-slot-view-and-background-rectangles)
records its known fields and the limits of that view.

ANIM and MAP declare equivalent views of the visible-actor sort
table. Moving MAP from ANIM's implementation uses list to its interface and
reusing the MAP types changed the documented executable hashes in both
editions. The cause remains unverified, so the duplicate declarations remain
until the dependency and linker effects can be resolved without a mismatch.

MAP emits free procedures in native definition order. Its map-data loader
retains the nested reader's static link and uses stock text I/O. The
[map recovery finding](findings.md#native-map-order-and-map-data-loading-2026-12-02)
records complete segment and call-target checks.

SCHLUSS.PAS uses the observed `Schluss` identifier and interleaves its
published handlers with free procedures in native order. The
[ending recovery finding](findings.md#native-ending-window-order-and-unit-identity-2026-12-02)
records all sixty entry offsets and the remaining far-call differences.

OPTIONEN.PAS and GELDMENU.PAS replace the working OPTION.PAS and GELD.PAS
filenames. Their identifiers preserve the observed `Optionen` and `Geldmenu`
spellings. Both units interleave published handlers and free procedures in
native order. Callers, compiler calibration, generated data aliases, form
links and managed file bindings use the new names. The
[options and finance finding](findings.md#native-options-and-finance-identities-and-order-2026-12-02)
records the complete segment checks and numeric input correction.

Implementation dependencies place each native successor first, reproducing game code segments 0 through 24 while preserving interface dependencies and existing runtime roots. The native-recovery test checks fresh compiler map scopes and the shared BSS addresses. This ordering constraint does not prove original unit ownership.

## Generator and snapshots

Change [gen_tree.py](../tools/gen_tree.py) through anchored edits with [patch_gen_tree.py](../tools/patch_gen_tree.py), regenerate (requires `original/holiday.exe`), then commit both the generator and the changed `.PAS`/`.DPR` files. For layout-only edits of routine templates, [reformat_templates.py](../tools/reformat_templates.py) writes the patch spec and refuses any change to the Pascal token stream; rebuild both editions and compare them with the originals afterwards. Near declarations, uses order, packed fields and initialization calls can affect code generation. Preserve their measured contracts when reorganizing code.

The generator emits `{ ADDRESS: MAIN 0x... }` above bound implementations ([comment syntax](codegen-patterns.md#comments-and-source-syntax)). Interface declarations and synthetic helpers do not receive duplicate or invented bindings.

[layouts.json](../src/forms/layouts.json) is the form-source owner. DFM files are generated readable snapshots; rebuilding resources uses the same structured model, not a hidden raw reference stream. See [forms](forms.md).

## Rename or move

Inspect callers, target identity, native extent, source ownership and compiler inputs first. Update managed bindings through Rebrew's APIs, regenerate address comments and check every affected source file. A source move earns no new byte verdict.

Do not assign an original type because an offset happens to fit. Keep descriptive names or opaque storage until field width, lifetime and backing ownership are established. [Data ownership](data-ownership.md) owns that review.

The state and sound naming pass identifies nine game procedures by their
serialization or initialization behavior: terrain snapshots, core game state,
animation state, sound event state, installation paths and option defaults.
Serializer parameters use StateFile. Installation path records retain their
native string widths and three-entry speech-directory array.

SOUND uses TWaveMixPlayParams and descriptive import names from the published
WaveMix header and export table. Its Size, MixSession, Channel, Wave,
NotifyWindow and Loops fields retain their existing widths and packed offsets.
The split-word imported signatures also stay intact. This names SDK contracts
used by the game without reconstructing SDK implementation bodies. Published
form names remain unchanged; unresolved gameplay fields still need evidence.

Map-loader routines describe list cleanup, filename insertion and lookup,
directory scanning, list population and window closure. START names its bitmap
release routine, background and slider images, color-toggle images and captions
from their loading, construction and disposal sites. Its state, caption and
timer overlays have descriptive view names. These remain partial views with
the existing widths and field order, not complete native form declarations.

The news slider, its compiler-owned VMT and the NewsVolume global share the
same role name. The options control writes the four-byte value at DS:6338;
SOUND reads it when setting news playback volume. Its pointer-typed serialization
view shares that storage. Reviewed control dispatch slots name their
operations while preserving their existing signatures; OPTIONEN's unresolved
zero-argument Slot5 remains explicit. Published RTTI names are preserved.

Audio routines name news-volume application, mixer activation, shutdown,
initialization, effect-path lookup and effect playback. WaveMixFreeWave and
WaveMixCloseSession retain vendor ordinals 10 and 11. Shorthand implementation
headers retain their declared parameters, including the unused legacy arguments
of ApplyNewsVolume.

Rendering names describe projected-range clipping, redraw rectangles and strips,
table allocation and state streams. LoadRenderTablesFromFile reads the text file
darstell.dat. RedrawMapBetweenPoints forms an inclusive rectangle from two
endpoints. Economy and mode helpers describe their actual state transitions;
ArmTimedEvent updates an existing event template's fields.

Accounting names distinguish weighted region scores, bounded ratios, target-value
interpolation, scenario outcomes, state streams and annual rollover. Domain roles
such as advertising, insurance and particular guest kinds remain unresolved.
Explicit kind numbers remain in names where the value is known but its game role
is not. Offset-driven test helpers resolve current symbols through their stable
managed native identities.

Terrain names distinguish recursive height changes, region labeling, cell slopes,
polygon construction and river-path steps. Cost-aware terrain routines accumulate
or return a cost; the debit belongs to their caller. River-source candidate
searches keep their native stopping conditions, and map initialization retains
its flag-dependent clear-only path.

Animation names describe slot assignment, projection, background storage, sorting,
rendering and lifecycle operations. Numeric kind families remain explicit where
vehicle or other domain roles are unproved. Building routines describe candidate
selection, footprint checks, saved search seeds, auction limits, loan balancing
and task-state steps. LoadActorBuildingRules reads the text file Compbau.dat.
Nested helper names retain their original captured frames and managed addresses.

Event, object, sound-effect and finance routines describe their observed
operations. HasSabotageKindAtPosition takes a kind identifier, and
TriggerPhaseScheduledNodeEvents takes a frame phase; both retain their native
parameter widths. Unknown actor kinds remain numeric.

Map data names distinguish terrain layers, viewport coordinates, form pointers,
audio volumes and building-state tables. ViewportOriginXSigned and
ViewportOriginYSigned remain signed aliases of the corresponding unsigned
words. MidiVolumePercent is a 32-bit integer volume value, and
DragPreviewEnd is a packed pair of tile coordinates. A fresh compiler map
confirms all 47 reviewed data names at their existing DS offsets; the raw and
packaged executable hashes remain unchanged.

Private finance views distinguish actor balances, calculated loan charges,
loan-charge factors and class-zero counts. Actor-status arrays name only the
class-specific totals and disabled flags established by their users; other
score fields remain unresolved. Initial-finance names preserve the existing
difficulty branches, absolute storage views and actor index ranges.

Statistics views distinguish transformation matrices, input and output
indices, remainder carry, tile contributions and class-specific counters.
Sine-wave state names its stored divisors without assigning a period in days.
The unresolved First/Second statistics blocks and F354/F356 fields retain
their explicit names and existing layouts.

The file-menu cache helpers distinguish clearing, prepending, indexed lookup,
directory scanning and list population. The English-only DeleteSelectedMapFile
body uses those canonical helpers and existing MAP-backed views. Its directory
view retains the writer's 144-character limit. No extra storage or retention call
is introduced into the German program. English event consumers use the
reconstructed delete action and matching bounds/caption states. Both complete
builds preserve the native placement; see the
[shared build evidence](game-binaries.md#exact-shared-language-builds).

The drawing helpers distinguish RestoreFileMenuRegionBackground,
RestoreFileMenuButton, DrawPressedFileMenuButton, DrawFileMenuButtonCaption,
DrawPressedFileMenuButtonCaption and DrawFileMenuCaptions. Background restoration
copies cached pixels at matching source/destination coordinates. Pressed drawing
uses the existing pressed images and shifted captions. The initial caption pass
also draws the title; it does not initialize strings or allocate resources.
Published event names and native calling conventions remain unchanged.

Common menu captions use DATEN.TCommonMenuCaptions in the loaders, allocation,
release and readers, including DATMENU. The compile-time count
is 24 for German and 25 for English. LoadCommonTextResources also reads the
unchanged tooltip bank and unresolved file header; InitializeCommonTextResources
and ReleaseCommonTextResources keep all four buffers paired. Variant directory
and bounds evidence belongs to the [game binary inventory](game-binaries.md).

High-score procedures distinguish sorting, recording, file reads/writes,
caption loading, window display, bitmap release and resource initialization or
release. The score-entry fields name the label, recorded date, rating score and
formatted net worth without changing their widths. The English variant keeps
its four heap owners, thirteen controls and two-file compatibility conversion;
[game binaries](game-binaries.md#english-high-score-reconstruction) owns the
behavioral evidence and remaining production limits.

The MIDI playback names follow the observed operations: `UpdateMidiPlayback`
polls the saved position and advances the enabled-track selection when it stops
changing, `ResetMidiPlaylist` enables all seven tracks and resets selection,
and `CloseMidiPlayer` releases the player without clearing the playback flag.
Local view types name the playlist filenames, sampled position, directory and
stereo-volume fields. Padding, field widths, declaration order and published
control names remain intact. The German raw link and packaged file are compared
after these source-only naming edits.
