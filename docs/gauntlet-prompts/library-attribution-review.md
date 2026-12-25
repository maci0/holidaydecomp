Summary: distinguish game code from Delphi runtime, VCL, SDK and imported libraries
Signals: `rebrew-project.toml`, toolchain configuration, NE imports, library metadata

Check suspect code/data against Delphi 1 RTL, VCL, Windows SDK and third-party evidence. Identify exact stock providers/members via signatures, complete-body comparisons, imports and link maps (names, proximity or partial signatures are insufficient). Keep linked library definitions separate from game source, and imports separate from internal routines.

Never patch compiler/SDK binaries, duplicate stock code as game code, or retire game claims without corroboration; note missing libraries/references as limitations. For justified changes, verify imports/linkage against references and follow [review index](README.md) verification rules.
