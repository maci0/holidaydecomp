{ Compiler links stock WinProcs.DCU; these declarations own metadata identities. }
{ ADDRESS: MAIN 0x00003f59 }
function GlobalAllocPtr(Flags: Word; Bytes: LongInt): Pointer; far;
{ ADDRESS: MAIN 0x00003f7b }
function GlobalReAllocPtr(P: Pointer; Bytes: LongInt; Flags: Word): Pointer; far;
{ ADDRESS: MAIN 0x00003fac }
function GlobalFreePtr(P: Pointer): Word; far;
