# Game binary inventory

The supplied `HOLIDAY` directory has ten EXE/DLL paths and eight unique binaries.
Its `holiday.exe` exactly matches the main target’s German reference. Inspection
left the directory untouched. Reference copies stay untracked in ignored `original/game/`.

All eight unique binaries are Win16 NE images. Stock SDK components are
dependencies to identify and reuse, outside the reversing scope. The main
target's current measurements remain in [status](../STATUS.md).

| Installed path | Bytes | SHA-256 |
| --- | ---: | --- |
| `holiday.exe` | 672992 | `dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07` |
| `holiuvbe.exe` | 18750 | `0c193447355141d7f0cb5c5c4ca60acb5eac3c4403109b4539246b62a75847b7` |
| `pmpro61.dll` | 18890 | `f36e35e9b2cae953b1e78a5f4ba53c56b72336a01614634e20d69096f668dae6` |
| `uninst.exe` | 290592 | `b77aed7c41f8a97dd90dbfc1279dcab32e7080deb6ce75d47b6c1e0612e9d2dd` |
| `vbe/wconfig.exe` | 302080 | `7845f996d38ba11839661ebe0f4108ec9e2a666465a447ad950eac4c5ad96bdf` |
| `wavemix.dll` | 26112 | `bccd6ea5572138fc267899449f9dd6373a4d7768fe5f45ba075092ec24cc46c6` |
| `wavmix16.dll` | 27136 | `1e40eee4846f65343bcfd18ba1b0644b7828666829fbcbeecbc8db8622b63985` |
| `wdir61.dll` | 23696 | `a025593aa6885e65bcdfd7bf8d7d86e64d9697efb32a449e2ef6d60c14020dea` |

`vbe/pmpro61.dll` duplicates the root copy; `vbe/wdir61.dll` duplicates the root
copy. Both duplicate paths remain preserved. The separate English executable
`original/holiday_en.exe` has SHA-256
`cfdda08c46a8500e151421209a6b8e3bed7edca8cd64593135db1f3bc670d7f9`.
The shared conditional source reproduces both reference executables exactly.

## Exact shared language builds

The normal source-only builds produce byte-identical German and English
executables. Run `make build` for German and `./build.sh english` for English.
Both use `src/main/HOLIDAY.DPR`, the tracked language form models, canonical
owner includes, the pinned Delphi compiler and stock W8LOSS. Complete-file
measurements and hashes are recorded in [status.json](../status.json).

English source partitions preserve the native code order through type-only
`DATVIEWS` and the `SESSION`, `TIMEEVNT`, `MAPTOOLS`, `COMMONTX`, `GAMELOAD`,
and `WAVEFX` units. These are reconstruction names. Bodies share source with
the German units and are selected conditionally.

The English ending routine retains 81 bytes of unreachable constant-pool data.
A compiler-eliminated Pascal branch interns six filename strings and an opaque
eleven-byte string. The latter's length byte and payload reproduce twelve pool
tail bytes whose original source meaning is unknown. The branch emits no
runtime instructions. The build reproduces the entire file from these source
constants without changing executable bytes after stock packaging.

## English reference variant

The English image has 26 game-bearing code segments against the German
image's 25. Their payloads total 443002 and 427359 bytes respectively.
English segment 25 corresponds to German SEG24: 7429 of its 7430 bytes agree
at the same offsets, and the only payload difference is the segment marker.
Its five relocation records retain their source sites and addends; the four
internal target selectors increase by one and the import record is unchanged.

All 23 form source-unit names, component trees and event bindings agree, but
every serialized form stream differs. Changes include 22 captions becoming
Holiday Island and DPI/layout properties. WaveMix import fixups move from
German segment 20 to English segment 8, preserving all ten ordinals and their
relative source positions. High-score form ownership also moves between
segments. These facts require separate source grouping and form variants.

The English code contains additional event-table, ending-movie and high-score
asset-name anchors. These are references, not proof that the named assets are
available. Reusing the recovered German source does not prove an English
rebuild or make this a resource-only translation.

The binaries do not establish whether the original developers kept one source
tree or separate edition trees. Shared units, language-specific form resources
and compile-time edition branches can express the observed differences; our
`ENGLISH` define is a reconstruction choice, not a recovered original symbol.
Delphi 1's `LoadStr` and Windows string tables also support separating display
text from code. The [resource API documentation](https://docwiki.embarcadero.com/Libraries/Alexandria/en/System.SysUtils.LoadStr)
describes this localization pattern. Moving Holiday's existing inline strings
into new resources would change its layout, so the primary German reproduction
retains the observed string storage and resource order.

The configured english target uses the ENGLISH metadata namespace and the
pinned Delphi compiler. Its CLI-generated native inventory lives in
src/english/function_structure.json. The shared source root includes src/main;
49 control procedures bind to the existing UIBASE.PAS definitions after checking
their native spans and relocation mapping. Whole-file equality is verified above;
historical fixture results have not been promoted into per-function verdicts.
The inventory also contains SDK candidates;
their enumeration is not SDK implementation recovery or reversing progress.

Eight additional GFX arithmetic and coordinate helpers have complete reviewed
English spans. Six leaf bodies agree literally; two wrappers agree after
accounting for linker operands and resolving their calls to System:14A4 and
IsValidMapPoint. Five automatic extents cut off branches or the final far return;
guarded inventory repairs retain boundary evidence and the reference hash.
The bindings cover complete bodies, without implying that the repacked GFX
segment or English program matches.

The [stock-provider comparison](evidence/english-sysutils-provider.json) attributes
the English SysUtils segment's extra 36 bytes to retained DeleteFile code.
An isolated SDK-only compilation supplies the same complete body after its
near-call displacement is accounted for. The helper's internal call resolves
to the raw-identical StrPLCopy body, and its import resolves to KEYBOARD ordinal
5 in both images. This explains the size increase without establishing whole
SDK segment or executable equality.

The real English call comes from the Datmenu map-deletion helper at 0x0008110C.
It confirms deletion, forms the selected filename with a .map suffix, calls
DeleteFile and refreshes the file list. Its reconstructed body is retained in
DATMENU under the ENGLISH conditional, using the existing MAP-backed views.
The English target defines that symbol; the default German build does not.
Five shared cache helpers have role names and English source bindings.

The shared text-resource lifecycle also has English source bindings: loader
0x00023E42, initializer 0x00023F24 and release 0x00023F80. The caption bank
contains 25 strings in English and 24 in German. Allocation and release use
6400 and 6144 bytes respectively; the separate caption, unresolved buffer and
35 tooltip strings retain their existing sizes and order. The initial LongInt
read from the file remains semantically unresolved.
The compiler fixture checks the complete 226-, 92- and 69-byte bodies, with
independent canonical slot capture and explicit linker operands. SDK calls have
unit and repeated-target provenance here, not a new provider-body equality
claim. These bindings remain unverified source candidates.

English reads Sonstige.txt from Upgrade rather than Texte. The native setup
code assigns the literal Upgrade\ immediately after Maps, without prepending
the installation root. UpgradeDirectoryPath has its own English-only
string[144] allocation before PendingGeneratedMapFileName. The shared speech
paths follow as a packed three-element string array. The [path storage
contract](data-ownership.md#directory-path-owners) distinguishes these owners
and their full native extents.

The conditional file-menu bounds producer supplies all 21 German rows and 23
English rows while preserving its existing owner and the adjacent end-menu
table. The [storage contract](data-ownership.md#variant-menu-bounds) records the
complete extents and compiler checks.

The English mouse-down, mouse-up and key-down variants connect the delete
control and D shortcut to DeleteSelectedMapFile. The same change updates normal,
pressed and initial caption rendering: delete uses caption 24, return-to-start
moves to region 16, and the remaining pressed/released regions follow the
English table. Dragging, initialization, hiding and published RTTI names retain
their existing source. All six complete compiled bodies, 2808 bytes in total,
are checked with independent data captures and explicit direct-call and import
bindings. Virtual-call operands and receiver fields remain unmasked; downstream
VMT provider bodies are unverified. The private 77-byte region hit test is
checked in full too. These are isolated source checks, not production placement
or raw byte verdicts.

The directory writer proves a string[144] view, while the language and file-menu
slots have independently checked counterparts in the existing declarations.
Their address shifts differ by object. This establishes source-view roles,
not a completed English data layout or recovered original allocation owners.
English program grouping and production placement remain incomplete; the
compiler fixture retains the event and drawing paths without adding production
retention calls. The separate [English form model](forms.md) and resource directive
now reproduce all 23 linked form streams and the application icon in an isolated
actual-program compilation. Other English code/data and complete NE resource
layout remain outside that result.

The English startup reconstruction saves SetErrorMode($8001) before the module
query and restores the saved value immediately after Application.Run. Both
calls remain inside their native control flow: a rejected module guard skips
the restore. The module Word and saved-mode Word have separate storage, with
the saved mode sharing the existing accounting prefix. The compiler check
uses the actual program's map and import sites for these two bounded fragments;
it does not verify the complete startup body or English production placement.

## English start-screen reconstruction

The shared Pascal source selects twelve English scenario controls with
IDs 1 through 6 and 8 through 13. Each activation clears the other eleven
controls in native order and copies its description from the dense twelve-slot
bank. The [storage contract](data-ownership.md#start-screen-caption-owners)
keeps description storage separate from inline controls.

Two additional bitmap references and six 282-byte controls enlarge the actual
form instance from 0x35B5 to native English 0x3C59. Published Bild stays at
0x17C. The packed state, mode and text views follow that layout; BACKGROU's
name/options reader uses native offsets 0x3B19 and 0x3C47. Six additional
compiler-owned VMTs follow scenario six, without copied table bytes.

The complete 2520-byte text loader reads Start.txt from the ordinary text
directory and szenario.txt from Upgrade. It preserves 52 reads, including two
discarded lines, and all 50 string destinations. The scenario-mode caption
appears between the first six scenario pairs and the six additions. The
compiler fixture checks every receiver offset, directory, literal and direct
callee operand; the actual form's RTTI size is checked separately.

The joint fixture compares all 21 reconstructed English start-screen bodies:
18833 stored bytes plus one allocated zero byte completing the final key
handler's return. Callback peer order, all twelve typed VMTs, constructor
arguments and event fields remain unmasked. Relocated calls and globals are
checked against independent probes and captures. These are bounded compiler
results, not stored raw EXACT verdicts or complete segment equality.

The actual English program compiles with the native initialized-data extent
of 19474 bytes and minimum-allocation field of 32690. These extents and bounded routine checks
do not establish complete data-byte equality, production grouping or whole
executable equality.

## English scenario callback family

The twelve START scenario selectors use `DATEN.TScenarioToggleCallbacks`, a
reconstruction name for the independently evidenced English family. Its Draw
method uses a five-pixel caption inset. The existing extended-toggle family
retains its sixteen-pixel inset for the three START mode selectors and thirteen
HIGHSCOR categories. Both families remain siblings of the same SEG24 base type,
with no added object fields or new storage owner.

The [callback compiler test](../tools/test_english_scenario_callbacks.py) checks
all four complete methods, totaling 406 bytes, and their native source order.
It also checks all 28 typed VMTs and 56 Draw/state method references, including
all six slots and the 282-byte instance headers. Natural actual-program linkage
establishes reachability; a separate typed capture build establishes aliases and
layout sizes. Existing initialized-data extents, owner includes and public data
placements remain unchanged. The added scenario pair supplies 203 code bytes.
These bounded checks do not establish final English executable placement.

## English background scenario setup

The background timer selects all twelve native scenario setups. IDs 1
through 6 retain the existing scenario/event directories; IDs 8 through 13
read their map and event files from Upgrade. Literal filenames and actor
counters follow the native cases, including Challeng.his and ereign12.dat for
ID 13. No map or event arm is invented for ID 7.

Final actor seed initialization uses the separate native set 1 through 8,
11 and 13. It includes ID 7 and skips 9, 10 and 12. Scenario 10 sets an
existing building-choice count to seven; scenario 11 removes precisely three
building choices; scenario 12 resets the existing build-mode 14 value after
the shared removal helper. The [storage views](data-ownership.md#scenario-building-choice-views)
add no allocation and keep unresolved value meanings explicit.

The English timer also preserves its distinct lifecycle: state 100 advances
to 422, mixer shutdown begins state 110, and state 420 omits the German font
release/reload pair and returns to state 100. The later font pair remains.
Individual seed-case labels preserve the native jump table; a range label
causes Delphi to emit a different branch structure. The shared twelve-choice
helper is named RemoveScenarioBuildingChoices; its German instructions remain
unchanged.

The compiler fixture compares the complete 5806-byte timer and four helpers,
6047 bytes in total, with explicit bindings for 276 direct far calls and
seven near calls. Ten virtual calls remain literal receiver/slot instructions.
It checks 63 canonical data cells, all 52 literal references, eleven class
references and all three thirteen-entry dispatch tables. This establishes
bounded source agreement, not English production placement or whole-file
equality.

## English accounting scenarios

The shared accounting source includes the four additional English scenario
predicates and the six extra cases in each outcome switch. The predicates retain
the native signed totals, field widths, list traversal and 12,016-byte stack
frame. The scenario 11 kind set views the existing 32-byte data owner at 1458;
it adds no storage. Unknown field roles remain explicit in the source.

The [actual-source accounting test](../tools/test_english_accounting.py) checks
seven complete bodies covering 1,874 bytes, including the independently checked
region lookup callee, with named data and call bindings. It checks all 14 targets
in each outcome table. These are translated operand comparisons, with no raw
linked verdict or whole-file equality claim. The English native inventory also
retains reviewed extent history and retires an erroneous entry inside an
instruction in the large region predicate.

## English high-score reconstruction

English high scores retain the legacy seven-column file format in two files.
Sound\highscor.wav supplies columns 0 through 6 of the current table;
Upgrade\highsco2.wav supplies legacy columns 1 through 6 to current columns
8 through 13. Each file stores 4690 bytes. Writing performs the reverse copies
and retains legacy column zero for the second file. Conversion leaves current
column seven unchanged; sorting still visits all fourteen columns.

LoadHighScoreCaptions reads sixteen original captions and six additional ones.
The [storage contract](data-ownership.md#high-score-owners-and-record-layout)
records all four heap owners and the packed entry layout. Constructor source
preserves ten bitmap loads with the native mixed directory choices and order.
The thirteen controls select IDs 1 through 6, 8 through 13 and 0. Their physical
receiver order keeps the original zero control before the six additions, while
English hit testing visits it last. Each activation retains its complete native
peer-clear order.

The English form instance is 0x1329 bytes, with published Bild at 0x17C.
Embedded additions move the background pointer and flag to 0x1324 and 0x1328.
Six additional VMTs are compiler-owned object tables; no original table bytes
or replacement SDK implementations are stored in their place.

The compiler fixture checks complete bodies and explicit operand bindings for
all thirty routines, plus actual class layout. The last mouse-up routine has
129 stored bytes and one zero byte supplied by the segment's declared
allocation, completing its return instruction. Stored-byte agreement and this
allocation-tail check remain separate. These results do not establish complete
English segment layout, SDK provider-body equality or whole executable equality.

## English installation checks

`STATEIO.LoadAndValidateInstallationPaths` retains the native language-code
selection for German, French and English error messages and speech paths.
`AdditionalEndingMoviesAvailable` records six additional ending-movie checks
before the existing twenty-two required assets. The separate `setup.dat` guard,
setup-line choices, path owners and native dialog/Halt behavior remain intact.

The [installation compiler test](../tools/test_english_setup.py) checks the
complete 2,370-byte body and literal 947-byte local constant prefix, every branch,
all 166 SDK calls and independently captured canonical globals. A missing native
entry is admitted with boundary evidence; five discovery heads inside strings or
internal statement paths are retired through the guarded inventory tool. These
source bindings remain candidates without stored raw byte verdicts.

## English main-window input

`Tumenuform.BildMouseDown` preserves the English coordinate bound and clears the
selected index when the menu mode changes. `FormKeyDown` resets selection and
scroll position on left/right mode changes, and clamps both keyboard scroll
calculations to nonnegative values. The German statements remain under the
existing edition conditional; published method names are preserved.

The [menu compiler test](../tools/test_english_ubermenu.py) checks four complete
published handlers and one complete private helper, totaling 1,819 body bytes,
plus both complete switch tables, totaling 44 bytes. It checks canonical globals,
SDK calls, imports, public source callees and literal virtual slots. Other nearby
helper implementations remain outside that complete-body claim. Native extent
repairs preserve the evidence for four formerly truncated entries.

## English return-to-menu and MIDI ownership

`DATEN.ReturnToStartMenu` restores the English CD retry loop before session
resources are rebuilt. It checks `surfwm.avi`, retries after confirmation and
halts on cancellation. It then disables the background form and its image.
The [return compiler test](../tools/test_english_return_menu.py) checks the full
450-byte body, 148-byte local prefix, canonical globals, constructor class
operand and all 27 far calls. The German branch retains its original sequence.

The English edition uses [MIDIPLAY.PAS](../src/main/MIDIPLAY.PAS) for the
MIDI playback family, with the original BAUMENU definitions retained for German.
This is a reconstruction unit name, not a recovered historical filename.
Qualified callers and OPTIONEN's unqualified music calls select the actual
owner directly. There are no forwarding procedures or new data allocations.
Existing owner includes and absolute views stay in their original units.

The [MIDI compiler test](../tools/test_english_midi.py) checks all eight complete
bodies, totaling 788 bytes, their order and 25 explicitly resolved calls. It also
checks the complete linked MPLAYER and SYSTEM providers and their relocation
records against the English reference. Source-partition trials preserve existing
data placements and resource inputs. These bounded tests are separate from the
complete raw-link and packaged-file comparisons. Both complete language builds
now match their references, as recorded above.

## English ending selection

`SCHLUSS.LoadEndingText` reads `Schluss.txt` from the English upgrade directory,
selects among all fourteen native scenario IDs and preserves the distinct ID 7
read path. The ending activation routine retains the original seven movie cases
and adds a second case statement for English scenarios 8 through 13. German
text selection, filenames and control flow remain behind the existing edition
conditional.

The [ending compiler tests](../tools/test_english_endings.py) check the complete
2,233-byte text loader, its 48-byte lexical helper and 42-byte local prefix,
plus the complete 1,121-byte activation body, referenced strings and both movie
case tables. Canonical global captures, separate SDK source-operation probes and
same-invocation public symbols resolve linker operands. Published virtual slots
remain literal. These are bounded compiler comparisons, not stored raw byte
verdicts or English executable equality.

Native extent repairs retain boundary evidence and the reference hash. Sixteen
false internal discovery heads belong to the loader's case and statement paths;
they are retired through the native inventory tool rather than counted as
independent recovered functions. The ending unit retains an 81-byte local
constant gap: six duplicate legacy movie filenames and a twelve-byte region.
A Pascal case disabled at compile time retains that structure in a control build;
the original declaration and table contents remain unresolved. Complete English
ending-unit and executable placement remain unfinished. The German packaged
executable remains identical.

## Stock library providers

Microsoft WaveMix is a supplied multimedia library, outside the reversing
scope. Both installed versions have exact archived binary providers:

- The [Microsoft WaveMix package](https://ftpmirror.your.org/pub/misc/ftp.microsoft.com/developr/drg/Multimedia/WAVEMIX.ZIP)
  contains a `WAVEMIX.DLL` identical to the game's `wavemix.dll`. The archive is
  303481 bytes with SHA-256
  `30a5825bebe3cceef3a161b448ca93fa3c5e23dd784a98bf3ba6ca72373121e9`.
- The [July 1994 WaveMix directory](https://github.com/templeblock/ArchiveGit/tree/f9cf965cb7946faa91b64e95fbcf8ad47f438e8b/Clients/Powerhouse/Wavemix)
  contains a `WAVMIX16.DLL` identical to the game's `wavmix16.dll`. Its source
  records version 2.00, and all 16 entry-table destinations agree exactly
  with the supplied link map and definition file.

Exact archived DLL identity establishes a reusable provider. It is not a
source-rebuild verdict. Downloaded vendor source remains local; no stock-library
reversing targets are configured.

Compiler detection identifies Delphi for the game and uninstaller, Watcom
C/C++ 16-bit for `holiuvbe.exe`, and Borland C++ for `pmpro61.dll`, `wdir61.dll`
and `wconfig.exe`. These are family candidates.
The installed SciTech components stay outside the game reconstruction targets.
The original developer's [published SciTech sources](https://github.com/kendallb/scitech-snap-graphics/tree/197dc366fe6cc455f737bce975e20fafb3454802)
document Win16 WinDirect exports and UVBELib packaging. Their WinDirect target
is WDIR16V2. The precise provider of the installed PM/Pro, WinDirect and
configuration binaries remains unresolved.

| Image | Target decision | Installed evidence |
| --- | --- | --- |
| German and English HOLIDAY | `main`, `english` | Two references for one shared Pascal program |
| HOLIUVBE | `holiuvbe`, rebuilt | Embedded `holiday.exe` and relative VBE directory personalize the launcher. It imports PMPRO61 and embeds SciTech UVBELib Build 52 from September 4, 1996. Rebuilt byte-identically from C source, see below. The launcher `WinMain` is the publisher code; which UVBELib changes are theirs remains unresolved. |
| UNINST | Excluded by project scope | SUNFLOWERS GmbH's 1995 De-Installation resources identify a publisher utility. Delphi runtime strings and standard Win16 imports identify dependencies. |
| WCONFIG | SciTech utility | SciTech copyright and UVBELib Graphics Configuration strings. Imports WDIR61 and PMPRO61. |
| WDIR61 | SciTech runtime | Identifies itself as the 16-bit WinDirect DLL and names `WDIRECT.INI`. The copy beside WCONFIG has the same hash. |
| PMPRO61 | SciTech runtime | Exposes PM and DPMI selector APIs and is imported by both the personalized launcher and SciTech WCONFIG. The copy beside WCONFIG has the same hash. |
| WAVEMIX and WAVMIX16 | Microsoft SDK | Exact archived providers identified above. |

The uninstaller is excluded from reconstruction. Its older inventory is
retained as reference material.

`tools/build_holiuvbe.py` rebuilds `holiuvbe.exe` byte-identically from
`src/holiuvbe/main.c` and `src/holiuvbe/uvbelib.c`, a reconstruction of
SciTech UVBELib 5.3 Build 52. It runs the Win32 tools of the Watcom C/C++ 10.5
CD under `wibo` in the recompile-toolchains `watcom-10.5-win16` image (release
[1.21.0](https://github.com/maci0/recompile-toolchains/releases/tag/v1.21.0)), which
installs the CD's BINNT, BINW, H and LIB286:

```
make holiuvbe
```

`WATCOM_IMAGE` overrides the default image, `rebrew/watcom:10.5-win16`. The
script exits nonzero unless the output SHA-256 equals the original. The
CD is the WinWorld "Watcom C/C++ 10.x" ISO, SHA-256
`e7d8275b71f05c782b69918365c770716bde8f56a08fcdc62fe23dc43d808b9b`. It has
the `LIB286/WIN/CLIBL.LIB` runtime that the compiler-only archives lack. Its
runtime banner and segment sizes (15,980 and 1,784 bytes) match the original.
The 10.6 CD compiles the same bytes.

- `main.c`: `WCC -zq -bt=windows -ml -zW -s -d2 -0`. Compiled output matches.
- `uvbelib.c`: `WCC -zq -bt=windows -ml -zW -s -5 -oaxt`. Every function but
  `UV_install` matches. No source form or switch tried reproduced its register
  allocation, so the script disassembles the object with WDISASM, applies
  eight asserted text patches (`UV_INSTALL_PATCHES`), and reassembles with WASM.
  The reassembly restores three compiler encodings and records: accumulator
  ALU immediates, sign-extended 8-bit immediates, and the `O` far-call COMENT.
  Externals are reordered to the compiler's EXTDEF order, which sets runtime
  module order.
- Link: WLINK with `format windows`, `stack=8k`, `heapsize=1k`, and module
  name `holliday`. PMPRO61 imports (nine by ordinal, `_PM_GETRMVECT` and
  `_PM_SETRMVECT` by name) come from a WLIB import library searched after
  `windows.lib`. Plain `import` directives put PMPRO61 before KERNEL and USER
  in the module reference table.

The target keeps its discovery inventory of 113 candidates in
`src/holiuvbe/function_structure.json`. The
[preserved Watcom 10.6 archive](https://github.com/archaic-toolchains/watcom1x/releases/tag/2026-11-10)
(SHA-256 `c455edf32dc73f29c2b4e0aa5c6988768809641033ef54700725242711b04e29`)
cannot build it: its 726-member manifest has a binnt/wcc.exe loader but no
binw/wcc.exe compiler body and no .lib files.

The linked Delphi runtime follows the same rule: find the matching original
SDK provider rather than reverse its stock implementation. Runtime and file
layout are now reproduced for the complete German EXE; the normal packaged
build is byte-identical. See [status](../STATUS.md) for its measurement and
[the SDK provider](codegen-walls.md) for the source and checks.

Local receipts under `.scratch/game-intake/` preserve the supplied-file
manifest, compiler detection, immutable download URLs and hashes, and the
map comparison. References and research files stay local.
