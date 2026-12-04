{ Reconstructed original SDK assembler, not verbatim recovered D1 source.
  Provider: pristine Delphi 1 GRAPHICS.DCU implementation members 392/400.
  SDK SHA256: 3a639dbefeac45b7e5e5806721aa7e5c00bd3bde8b282a94cb710a90987c61ce.
  Both full compiled members must retain the pinned 24/26-byte hashes.
  Related vendor Delphi 2 source supports algorithm intent, not Win16 ABI.
  This packet contains only these two SDK primitives; no game assembly. }
{$F-}{$S-}
function GetHashCode(const Buffer; Count: Integer): Word; assembler;
asm
  LES DI, Buffer
  MOV CX, Count
  XOR AX, AX
@@Next:
  ROL AX, 5
  XOR AL, ES:[DI]
  INC DI
  LOOP @@Next
end;
function BlockCompare(const LeftBuffer, RightBuffer; Count: Integer): Boolean; assembler;
asm
  PUSH DS
  LDS SI, LeftBuffer
  LES DI, RightBuffer
  MOV CX, Count
  XOR AX, AX
  CLD
  REPE CMPSB
  JNE @@Done
  INC AX
@@Done:
  POP DS
end;
