Summary: recover evidence-backed identifiers, signatures and layouts
Signals: `src/main/*.PAS`, RTTI, forms and managed bindings

Find placeholders, address-based names, opaque fields, raw pointer accesses and cross-edition naming drift. Trace all producers, consumers, callers, saves and init before naming/typing. Verify widths, signedness, bounds, parameter passing, packing and published form/RTTI names across both editions using native strings, fixups, maps and usage to separate facts from inference.

Keep uncertain roles explicit; never invent meaning to hide placeholders. Preview Rebrew rename/type/data edits and write managed metadata through locked writers. Edit at the generator owner, update all declarations/refs, and verify per [review index](README.md) (reporting skipped reference-only checks).
