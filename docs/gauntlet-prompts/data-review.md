Summary: review global ownership, extents, layout and access contracts
Signals: `rebrew-data.toml`, `src/data`, `src/main/*.PAS`, `layout`

Review candidate globals across both editions: actual allocation, declarations, users, native access widths, full extent and initialization. Distinguish real objects from interior views, aliases, compiler literals or unowned spans. Verify record packing, word pairs, signedness, array bounds, serialized widths, initialization and ordering against native evidence and compiler maps (BSS gaps/adjacency prove neither owner nor size).

Use `rebrew data list`, `rebrew data resolve ADDRESS --width N --json`, project evidence and stock providers; update managed metadata only via locked writers. For proposed edits, document backing storage, offset, type, extent and affected editions; compare reference data/relocations only when originals exist. Keep unresolved claims explicit. Apply [review index](README.md) build/verification rules.
