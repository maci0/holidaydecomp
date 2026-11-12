{ Compiler links stock WinProcs.DCU; these declarations own metadata identities. }
function GlobalAllocPtr(Flags: Word; Bytes: LongInt): Pointer; far;
function GlobalReAllocPtr(P: Pointer; Bytes: LongInt; Flags: Word): Pointer; far;
function GlobalFreePtr(P: Pointer): Word; far;
