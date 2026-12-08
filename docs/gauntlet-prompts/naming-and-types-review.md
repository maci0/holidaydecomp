Summary: recover evidence-backed identifiers, signatures and layouts
Signals: `src/main/*.PAS`, generator templates, RTTI, forms and managed bindings

Find placeholders, address-based names, opaque fields, raw pointer access and inconsistent names across editions. Trace all producers, consumers, callers, saved-state paths and initialization before proposing a name or type. Check native widths, signedness, array bounds, parameter passing, record packing and published form/RTTI identifiers. Compare both editions and use native strings, fixups, compiler maps and observed usage to distinguish attested facts from inference.

Keep uncertain roles explicit; do not invent meaning merely to eliminate a placeholder. Preview applicable Rebrew rename, type and data operations and use locked writers for managed metadata. Make generator changes at their unique owner and update declarations and references consistently. Rebuild and verify affected editions as specified in the [review index](README.md); document skipped reference-only evidence.
