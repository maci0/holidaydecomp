# Data ownership and record views

The [data registry](../rebrew-data.toml) has no rows. [Current work](TODO.md) owns that migration. Names in Pascal and old notebooks are working identities, not automatically reviewed storage contracts.

## Storage versus views

A backing allocation owns bytes. A pointer cast, absolute alias, overlapping record view or high word of a LongInt does not allocate another object. Record the backing extent, offsets, width, signedness and lifetime before assigning a semantic type.

DGROUP's stored bytes and loader-zeroed allocation are different domains; see [native format](native-format.md#dgroup-and-mapped-bytes). A DS-relative offset is not a packed instruction address.

## Concrete boundaries

- `MAP.P6532` is a global far-pointer slot; the record reached through it is another object. Do not confuse the address of the slot with the stored pointer.
- `MAP.P6334` is numeric LongInt state in the reviewed volume path despite its P-prefixed name. [The volume finding](findings.md#numeric-volume) explains the arithmetic evidence.
- `ShutdownObjects` is declared in MAP and used by THINTERG's close handler. The array grouping and concrete source owner are reconstruction choices; the native reference addresses and release operations are the underlying evidence.
- An opaque packed record can expose one observed field without establishing the pointee's total allocation size or original class.

[MAP.PAS](../src/main/MAP.PAS) declares all three examples; [THINTERG.PAS](../src/main/THINTERG.PAS) releases `ShutdownObjects` and [SOUND.PAS](../src/main/SOUND.PAS) uses `MAP.P6334`.

## Layout edits

Check every affected caller and view before splitting a pad or changing a field type. Preserve total packed size and known offsets, and verify source/compiled layouts separately. A type used for code generation is not proof of the original declaration.

Do not replace pointer semantics with two unrelated words solely because cleanup bytes agree. Conversely, a four-byte scalar used in arithmetic is not a pointer simply because it occupies the same width.

## DGROUP order

DCC writes a 64-byte DGROUP header, then the typed constants in reverse unit-initialization order (program first, System last), checked with a four-unit toy program. The original's game constants therefore fill [0x0040, 0x3E6A) and the stock units' [0x3E6A, 0x4A82): the rebuilt 3,096-byte library block equals that range outside pointer slots. DATAVAL copies only the game range (`GAME_DATA_START`, `GAME_DATA_END`); the header and library bytes come from DCC and the linked units. A unit that uses DataVal initializes after it, so any typed constant a game unit declares lands ahead of DATAVAL and shifts every DataVal cell by its size.

A cell that DataVal already holds is therefore declared by its reader as a view, `absolute DataVal.Cell<offset>` ([gen_data.py](../tools/gen_data.py) `UNIT_VIEWS`), never as a second typed constant: GFX `NameMap6` at 0x134C (also read by DATEN `2:2493` through `[di+0x134C]`), EREIGN `SpawnOffsets18` at 0x34B0 and `EventSites18` at 0x36A0. Each offset is the unique match of the table's bytes in the original's expanded DGROUP. OBJEKT `G3CF4` (0x3CF4, read by MAP), SOUND `W3DCE` (0x3DCE) and `Pad3E24` (0x3E24, the `Loaded` flags) are views too; they were BSS variables named after these initialized cells.

Uninitialized variables follow in the same unit order from 0x4A82, the end of the initialized image. MAP's block is the first: `MapShift22` holds the 108 native bytes [0x4A82, 0x4AEE) before `G4AEE`, and the records overlaid on it (ABRECHNE's accounting and stream views, the DPR's `ModuleState`) count their pads from 0x4A82. The stock units' BSS begins at 0x737E, right after DATWIN's `P737A` (library segment 26 reads 0x737E natively). Game code reads the library's `Application` (DS 0x74CA) directly; no game unit declares a slot over it.
