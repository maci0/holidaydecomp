# Changelog

## Unreleased

- Bump Rebrew from 6.20.0 to 6.38.0.
- Stop executing synthetic `CallersInit` fragments at unit initialization and the `ReachMore` call at program startup.
- Recover additional procedure bodies as non-empty candidates; current counts are in [STATUS.md](STATUS.md).

## 0.2.0 (2026-11-05)

- Add a linked technical knowledge base and a local Obsidian vault setup.
- Track asset-free form models, DFM snapshots and callback address indexes; compile resources from those sources.
- Add Delphi 1-compatible native address comments to bound Pascal implementations.
- Make zero-based analysis indices and one-based NE segment numbers explicit.

## 0.1.2 (2026-11-05)

- Restore the reconstructed Pascal units and Delphi project to Git.
- Preserve reconstructed source during cleanup.
- Add managed Rebrew function/data stores, NE segment metadata and the standard Delphi project instructions.
- Add a decompilation tracker separating candidates, empty stubs, unbound procedures and measured byte overlap.
- Remove publication-specific documentation and checks.

## 0.1.1 (2026-11-05)

- Fix handling of annotated release tags in repository checks.

## 0.1.0 (2026-11-05)

- Initial analysis tooling, Pascal generator and original project logo.
