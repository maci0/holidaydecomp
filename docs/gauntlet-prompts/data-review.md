Summary: review global ownership, extents, layout and access contracts
Signals: `rebrew-data.toml`, `src/data`, `src/main/*.PAS`, `layout`

Review each candidate global across both editions. Identify its actual allocation, declarations, users, native access widths, full extent and initialization. Distinguish a real object from an interior view, alias, compiler literal or unowned span. Check record packing, word pairs, signedness, array bounds, serialized widths, initialization and ordering against native evidence and the compiler map. A BSS gap or adjacent symbol does not establish an owner or size.

Use existing `rebrew data list` and `rebrew data resolve ADDRESS --width N --json` where applicable; inspect project evidence and selected stock providers. Use supported locked writers for managed metadata, never direct edits. For a proposed change, explain its backing storage, offset, type, extent and affected editions; compare reference data and relocations only if those images are available. Preserve unresolved claims rather than guessing. Apply the build and verification requirements in the [review index](README.md).
