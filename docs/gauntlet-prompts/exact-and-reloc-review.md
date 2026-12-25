Summary: investigate binary, instruction and relocation agreement
Signals: `layout`, `rebrew-functions.toml`, `src/main/*.PAS`, build and comparison tools

Record current complete-build hashes and target/routine scope. With originals present, use bounded NE comparisons and fixup-backed xrefs to examine code, data, resource, import and relocation diffs separately. Check Delphi 1 word sizes, stack slots, far/near calls, parameter order, registers, packing and compiler-sensitive ordering; check existing findings first.

Distinguish readability improvements from native instruction proof. Matching packaged SHA-256 verifies whole-file equality but gives no per-function or relocation evidence without originals; report that gap and verify checksums. Never fabricate verdicts, alter references or weaken gates. Apply [review index](README.md) verification rules.
