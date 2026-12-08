Summary: distinguish game code from Delphi runtime, VCL, SDK and imported libraries
Signals: `rebrew-project.toml`, toolchain configuration, NE imports, library metadata

Review suspect code and data against available Delphi 1 runtime, VCL, Windows SDK and third-party provider evidence. Establish a specific stock provider and member using signatures, complete-body comparisons, imports and linker maps when available. A name, proximity or partial signature alone does not establish library ownership. Separate linked library definitions from game-owned source and distinguish imports from internal routines.

Do not patch compiler or SDK binaries, duplicate stock code as game code, or retire a game claim without corroboration. Record unavailable libraries and reference images as limitations. If a source or provider change is justified, inspect imports and linkage where references exist and apply the [review index](README.md) verification requirements.
