# Research history

Pre-split notebooks are privately archived and historical; current results live in [STATUS.md](../STATUS.md), managed metadata and source-hashed receipts.

## Historical notebook owners

| Old notebook (path in the private archive) | Current owner |
| --- | --- |
| `docs/segment-map.md`, `docs/units.md`, `docs/tree.md` | [Native format](native-format.md), [source layout](source-layout.md), [unit map](units.md) |
| `docs/codegen-patterns.md`, `docs/signature-recovery-codegen.md` | [Codegen patterns](codegen-patterns.md), [calling convention](calling-convention.md) |
| `docs/data-segment.md`, `docs/globals.md` | [Data ownership](data-ownership.md) |
| `docs/object-model.md`, `docs/object-types.md`, `docs/game-state.md` | [Game model](game-model.md) |
| `docs/forms.md`, `docs/recovered-methods.md`, close/empty-frame codegen notes | [Forms](forms.md), [finding index](findings.md) |
| `docs/data-files.md`, `docs/media.md`, `docs/map-layer.md` | [Game model](game-model.md) and current source-unit readers |
| `docs/session-state.md`, `docs/roadmap.md`, `docs/provenance.md` | [Current work](TODO.md), [measurement](measurement.md), [decision ledger](provenance.md) |

Legacy comments may reference these archived paths; they do not imply current public files exist there.

## Private archive lookup

External archive `holidaydecomp-private-research-2026-11-05.tar.gz` holds a consolidated Git bundle ending at `eed417509d7795821a9f605c6da53d37831f546a`, deduplicated worker patches and research objects (not a public checkout dependency).

To inspect a notebook, extract the bundle into a separate directory, clone without checkout, and use `git show`; never merge it into this repo (it contains unrelated extracted inputs and old binaries). Promote historical claims into current notes only with verified reference, complete extent, compiler inputs and receipt ([historical evidence](evidence.md#historical-evidence)).
