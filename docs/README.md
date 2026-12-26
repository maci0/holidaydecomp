# Knowledge base

Link to each topic’s sole owner for rules, measurements and findings.

## Start here

| Need | Canonical page |
| --- | --- |
| Project and checked-in source | [Repository README](../README.md) |
| Install and play, alone, on a LAN or over the internet | [Install and play](play.md) |
| Local achievements in Holiday Island Plus | [Local achievements](achievements.md) |
| Current measured progress | [Decompilation status](../STATUS.md) |
| Validation scope and priorities | [Current work](TODO.md) |
| Build and compare | [Build guide](build.md) |
| Build from C | [C build](c-build.md) |
| Resume an investigation | [Investigation guide](investigation.md) |
| Record a new finding | [Finding template](templates/finding.md) |
| Implementation rules | [AGENTS.md](../AGENTS.md) |
| Release notes | [Changelog](../CHANGELOG.md) |

## Workflow

- [Game asset extraction](assets.md) covers CD and folder inputs, manifests, and optional companions. See [soundtrack titles and sources](assets.md#soundtrack-titles-and-sources) for credits and MIDI rights.

| Topic | Canonical page |
| --- | --- |
| Open the repository as a linked notebook | [Obsidian vault](obsidian.md) |
| Logo, colours, type, poster art and how to rebuild them | [Brand](brand.md) |
| Claims, confidence and receipts | [Evidence rules](evidence.md) |
| Compilation, matching and metrics | [Measurement](measurement.md) |
| Independent Pascal checks and runtime limits | [Probe evidence](independent-probe.md) |
| Tools and managed metadata | [Rebrew workflow](workflow.md) |
| Focused reconstruction reviews | [Review prompts](gauntlet-prompts/README.md) |
| Decisions and corrections | [Provenance ledger](provenance.md) |
| Repeated process mistakes | [Workflow traps](workflow-traps.md) |
| Historical notebooks | [Research history](research-history.md) |
| Rebrew design principles (upstream copy) | [Principles](../PRINCIPLES.md) |

## Technical reference

| Question | Canonical page |
| --- | --- |
| What is the target and what does an address mean? | [Native format and addresses](native-format.md) |
| Which executables and stock DLLs shipped with the game? | [Game binary inventory](game-binaries.md) |
| Which unit owns the code? | [Source unit map](units.md) |
| Which ownership and naming claims are inferred? | [Source layout](source-layout.md) |
| Where are the form layouts and event addresses? | [Forms](forms.md) |
| How do Delphi 1 stack slots and calls work? | [Calling convention](calling-convention.md) |
| Which source spellings affect code generation? | [Codegen patterns](codegen-patterns.md) |
| What has already failed or remains blocked? | [Codegen walls](codegen-walls.md) |
| What allocates a global or record? | [Data ownership](data-ownership.md) |
| What game concepts are understood? | [Game model](game-model.md) |
| How does control flow through the game? | [State machine atlas](statemachines/README.md) |
| Which concrete findings can be followed into source? | [Finding index](findings.md) |

## Maintenance

Run `make docs` after changing the unit table or roles in [unit_names.py](../tools/unit_names.py); `make docs-check`, also part of `make check`, checks generated pages, local links and anchors. [Status](../STATUS.md), [function metadata](../rebrew-functions.toml), [data metadata](../rebrew-data.toml) and [form sources](../src/forms/README.md) remain with their owners.
