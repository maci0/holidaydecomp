Summary: investigate binary, instruction and relocation agreement
Signals: `layout`, `rebrew-functions.toml`, `src/main/*.PAS`, build and comparison tools

Establish the current complete-build hashes and identify the targets and source routines in scope. Where original images are present, use the project's bounded NE comparison and fixup-backed cross-references to investigate code, data, resource, import and relocation differences separately. Check Delphi 1 word sizes, stack-frame slots, far/near calls, parameter order, register usage, packing and compiler-sensitive ordering. Consult existing findings before repeating an experiment.

For each candidate, distinguish a source-level readability improvement from proof of native instruction correspondence. A matching full-file SHA-256 verifies the packaged executable against the recorded original, but cannot produce per-function or relocation evidence without the original image. When those inputs are missing, report that limitation and continue with independent checksum verification. Never manufacture a verdict, change the reference, or weaken a matching gate. Apply the [review index](README.md) verification requirements.
