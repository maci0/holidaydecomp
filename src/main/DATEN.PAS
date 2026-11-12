unit DATEN;
{ Reconstructed scaffold, holiday.exe code segment 2 (16195 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: MoDatyp/Namen/ereignis/holiday.mid, font tables.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses MPlayer, Controls, Forms, SysUtils;

type
  TRow3 = packed record
    Pair: LongInt;
    Cells: array[0..9] of LongInt;
  end;
  TBoard2 = packed record
    Head: LongInt;
    Mid: array[0..9] of LongInt;
    Rows: array[0..2] of TRow3;
    Tail: array[3..9] of LongInt;
  end;
  PBoard2 = ^TBoard2;
  PWord2 = ^Word;
function Proc2_1D62(N: LongInt): LongInt;
function Proc2_1E05(N: LongInt): LongInt;
procedure Kick2_2;
procedure Proc2_0414;
procedure Proc2_064A;
procedure Proc2_0765;
procedure Proc2_0B02(var A0:file);
procedure Proc2_0D4C(var A0:file);
procedure Proc2_0F96;
function Proc2_0FAA(A0: Word): LongInt;
procedure Proc2_1129(A0, A1: Word);
procedure Proc2_11CD(A0, A1, A2: Word);
procedure Proc2_122F(A0, A1: Word);
procedure Proc2_129E;
procedure Proc2_1432(A0: Pointer; var A1);
function Proc2_14C1(A0, A1, A2, A3: Word; var A4): Boolean;
function Proc2_14F7(A0, A1, A2, A3: Word; var A4): Boolean;
procedure Proc2_152D(A0: Pointer; var A1);
procedure Proc2_1572(A0: Pointer; var A1);
procedure Proc2_15D2(A0, A1: Word);
procedure Proc2_15EA(A0: Pointer; var A1);
procedure Proc2_169D(A0, A1: Word);
procedure Proc2_16B5(A0: Pointer; var A1);
procedure Proc2_1715(A0, A1: Word);
procedure Proc2_172F(A0: Pointer; var A1);
procedure Proc2_17F0(A0, A1: Word);
procedure Proc2_1808(A0, A1: Word);
procedure Proc2_1820(A0, A1: Word);
procedure Proc2_1838(A0: Pointer; var A1);
procedure Proc2_1919(A0, A1: Word);
procedure Proc2_1931(var A0; A1: Byte);
procedure Proc2_19F1(var A0; A1: Byte);
function Proc2_1AE2(N: LongInt;Kind: Byte): LongInt;
function Proc2_1C86(A0: LongInt): LongInt;
function Proc2_1F8F(A0, A1, A2, A3, A4: SmallInt; P1, P2: PWord2): Word;
function Proc2_20E0(A0, A1, A2, A3, A4: SmallInt; P1, P2: PWord2): Word;
function Proc2_2225(A0, A1: TBoard2): TBoard2;
procedure Proc2_23D6(P: PBoard2);
function Proc2_2493(A0: Word): Byte;
procedure Proc2_254D(A0: Word);
procedure Proc2_25DC;
procedure Proc2_26EA;
procedure Proc2_26FA;
procedure Proc2_2820;
procedure Proc2_2970(A0: Word);
procedure Proc2_29CC;
procedure Proc2_2A0C;
procedure Proc2_2A5A;
procedure Proc2_2AC7(A0: ShortInt);
procedure Proc2_2ADE(A0: ShortInt);
procedure Proc2_2AF5;
procedure Proc2_2B3B;
procedure Proc2_2B60;
procedure Proc2_2BC4(A0: Byte);
procedure Proc2_2C20;
procedure Proc2_2C8B;
procedure Proc2_2FA9;
procedure Proc2_2FCE(var A0: file);
procedure Proc2_2FEA(var A0: file);
procedure Proc2_3006(A0: Word; A1, A2, A3, A4: LongInt; A5, A6: Word);
procedure Proc2_3084;
procedure Proc2_36F8(A0: string);
procedure Proc2_3AB4;
procedure Proc2_3E75;
procedure Proc2_3E8A(var A0: file);
procedure Proc2_3EE7(var A0: file);
procedure Refresh2_2;
procedure Stub2B5A;
procedure Stub2CB6;
procedure Stub2E9F;
procedure StubFFFF74;


implementation

uses THINTERG, TDUMMYFO, ABRECHNE, BAUFEN, DATWIN, AUKTION, GFX, KOMPASS, HIGHSCOR, HAUS, DARSTELL,
  START, OPTION, SCHLUSS, GELD, SEG15, MENU, ANIM, SOUND, MAP, UEBERMAP, SEG24, DataVal;

{ ADDRESS: MAIN 0x00021d62 }
function Proc2_1D62(N: LongInt): LongInt;
begin
  if N < 80 then
    Proc2_1D62 := N + 4
  else if N < 200 then
    Proc2_1D62 := N + 8
  else if N < 400 then
    Proc2_1D62 := N + 20
  else if N <= 1560 then
    Proc2_1D62 := N + 40
  else
    Proc2_1D62 := 1600;
end;

{ ADDRESS: MAIN 0x00021e05 }
function Proc2_1E05(N: LongInt): LongInt;
begin
  if N > 400 then
    Proc2_1E05 := N - 40
  else if N > 200 then
    Proc2_1E05 := N - 20
  else if N > 80 then
    Proc2_1E05 := N - 8
  else if N >= 4 then
    Proc2_1E05 := N - 4
  else
    Proc2_1E05 := 0;
end;

procedure Kick2_2;
begin
  StubFFFF74;
  Stub2B5A;
end;

{$F-}
{ ADDRESS: MAIN 0x0002000e }
procedure Proc2_000E;
type
 PString2=^string;
 PByte2=^Byte;
 PLong2=^LongInt;
 PPointer2=^Pointer;
 TGrid=array[0..9,0..9]of Integer;
 PGrid=^TGrid;
 TKeys=array[-1..4]of Byte;
 PKeys=^TKeys;
 TButtons=array[0..2]of Byte;
 PButtons=^TButtons;
var F:Text;C:Char;I,J:Integer;K:ShortInt;
begin
 {$I-}
 AssignFile(F,PString2(@MAP.G4DE2)^+'MoDatyp.dat');
 Reset(F);
 ReadLn(F);
 ReadLn(F,C);
 case C of
  'E':MAP.Pad64BE[0]:=2;
  'A':MAP.Pad64BE[0]:=1;
  'F':MAP.Pad64BE[0]:=3;
 else MAP.Pad64BE[0]:=0;
 end;
 ReadLn(F);
 ReadLn(F,MAP.G64BF);
 ReadLn(F);
 ReadLn(F,PByte2(@MAP.G64C0)^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64C2[$0])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64C2[$4])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64C2[$8])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64C2[$C])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64C2[$10])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64C2[$14])^);
 ReadLn(F);
 ReadLn(F,MAP.L64DA);
 ReadLn(F);
 ReadLn(F,MAP.L64DE);
 ReadLn(F);
 ReadLn(F,MAP.L64E2);
 ReadLn(F);
 ReadLn(F,MAP.L64E6);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64EA[0])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64EA[4])^);
 ReadLn(F);
 ReadLn(F,MAP.L64F2);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64F6[0])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64F6[4])^);
 ReadLn(F);
 ReadLn(F,PLong2(@MAP.Pad64F6[8])^);
 ReadLn(F);
 for I:=0 to 9 do
 begin
  for J:=0 to 9 do Read(F,PGrid(PPointer2(@MAP.Pad64F6[$C])^)^[I,J]);
  ReadLn(F);
 end;
 ReadLn(F);
 ReadLn(F,MAP.Pad64F6[$10]);
 ReadLn(F);
 for I:=-1 to 4 do Read(F,PKeys(@MAP.Pad64F6[$12])^[I]);
 ReadLn(F);
 ReadLn(F);
 for K:=0 to 2 do Read(F,PButtons(@MAP.Pad64F6[$18])^[K]);
 ReadLn(F);
 CloseFile(F);
 {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x00020414 }
procedure Proc2_0414;
type
 TPath2=string[144];PPath2=^TPath2;
 TNames2=array[0..0]of string[20];PNames2=^TNames2;
 PPointer2=^Pointer;
var F:Text;I,N:Integer;Names:array[0..50]of string[12];Line:string;J,Step:Integer;
begin
 {$I-}
 AssignFile(F,PPath2(@MAP.AuktionTxt)^+'MoDatyp.txt');
 Reset(F);
 ReadLn(F);
 for I:=0 to 7 do
  ReadLn(F,PNames2(PPointer2(@MAP.Pad645A[$56])^)^[I]);
 ReadLn(F);
 for I:=0 to 5 do
  ReadLn(F,PNames2(PPointer2(@MAP.Pad645A[$5A])^)^[I]);
 CloseFile(F);
 AssignFile(F,PPath2(@MAP.AuktionTxt)^+'Namen.txt');
 Reset(F);
 ReadLn(F,Line);
 DataVal.D0902[0]:=Line;
 ReadLn(F,Line);
 DataVal.D0902[1]:=Line;
 I:=0;
 repeat
  ReadLn(F,Line);
  Names[I]:=Line;
  Inc(I);
 until Line='';
 N:=I-1;
 CloseFile(F);
 Step:=DataVal.D147A[Random(10)];
 I:=Random(N);
 for J:=2 to 8 do
 begin
  DataVal.D0902[J]:=Names[I];
  I:=(I+Step)mod N;
 end;
 for I:=0 to 7 do DataVal.D0102[I]:=DataVal.D0902[I+1];
 {$I+}
end;

{ ADDRESS: MAIN 0x0002064a }
procedure Proc2_064A;
type
 PPointer2=^Pointer;
 TPointers2=array[0..16]of Pointer;
 PPointers2=^TPointers2;
begin
 GetMem(PPointer2(@MAP.Pad64F6[$C])^,$C8);
 GetMem(PPointer2(@MAP.Pad645A[$56])^,$A8);
 GetMem(PPointer2(@MAP.Pad645A[$5A])^,$7E);
 Proc2_000E;
 Proc2_0414;
 PPointers2(@MAP.Pad645A[$12])^[0] := PPointer2(@MAP.Pad653E[6])^;
 PPointers2(@MAP.Pad645A[$12])^[1] := PPointer2(@MAP.P6516)^;
 PPointers2(@MAP.Pad645A[$12])^[2] := PPointer2(@MAP.Pad6600[0])^;
 PPointers2(@MAP.Pad645A[$12])^[3] := PPointer2(@MAP.P6612)^;
 PPointers2(@MAP.Pad645A[$12])^[4] := PPointer2(@MAP.G6F04)^;
 PPointers2(@MAP.Pad645A[$12])^[5] := PPointer2(@MAP.TileAnchorB[$FC])^;
 PPointers2(@MAP.Pad645A[$12])^[6] := PPointer2(@MAP.G6EE0)^;
 PPointers2(@MAP.Pad645A[$12])^[7] := PPointer2(@MAP.P65FC)^;
 PPointers2(@MAP.Pad645A[$12])^[8] := PPointer2(@MAP.G6620)^;
 PPointers2(@MAP.Pad645A[$12])^[9] := PPointer2(@MAP.G6628)^;
 PPointers2(@MAP.Pad645A[$12])^[10] := nil;
 PPointers2(@MAP.Pad645A[$12])^[11] := nil;
 PPointers2(@MAP.Pad645A[$12])^[12] := PPointer2(@MAP.Pad65C0[0])^;
 PPointers2(@MAP.Pad645A[$12])^[13] := PPointer2(@MAP.P6532)^;
 PPointers2(@MAP.Pad645A[$12])^[14] := PPointer2(@MAP.Pad1751[4])^;
 PPointers2(@MAP.Pad645A[$12])^[15] := PPointer2(@MAP.G6FB4)^;
 PPointers2(@MAP.Pad645A[$12])^[16] := PPointer2(@MAP.G723A)^;
end;

{ ADDRESS: MAIN 0x00020765 }
procedure Proc2_0765;
type
  PPointer2 = ^Pointer;
begin
  FreeMem(PPointer2(@MAP.Pad64F6[$C])^, $C8);
  FreeMem(PPointer2(@MAP.Pad645A[$56])^, $A8);
  FreeMem(PPointer2(@MAP.Pad645A[$5A])^, $7E);
end;

{$F-}
{ ADDRESS: MAIN 0x00020799 }
procedure Proc2_0799(var A0:file);
type TFields=packed record
 Pad:array[0..$1D]of Byte;
 Left,Top,Width,Height:Integer;
 Pad26:array[0..2]of Byte;
 Visible,Enabled:Byte;
 end;PFields=^TFields;
 TControlTable2=array[0..16]of PFields;PControlTable2=^TControlTable2;
var I:ShortInt;W:Integer;B:Byte;
begin
 for I:=0 to 16 do
  if I<>2 then
  begin
   with PControlTable2(@MAP.Pad645A[$12])^[I]^ do
   begin
   W:=0;B:=0;
   if(I<>11)and(I<>10)then W:=Top;
   {$I-} BlockWrite(A0,W,2); {$I+}
   if(I<>11)and(I<>10)then W:=Left;
   {$I-} BlockWrite(A0,W,2); {$I+}
   if(I<>11)and(I<>10)then W:=Width;
   {$I-} BlockWrite(A0,W,2); {$I+}
   if(I<>11)and(I<>10)then W:=Height;
   {$I-} BlockWrite(A0,W,2); {$I+}
   if(I<>11)and(I<>10)then B:=Visible;
   {$I-} BlockWrite(A0,B,1); {$I+}
   if(I<>11)and(I<>10)then B:=Enabled;
   {$I-} BlockWrite(A0,B,1); {$I+}
   end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000208d7 }
procedure Proc2_08D7(var A0:file);
type
 TForms2=array[0..16]of TForm;PForms2=^TForms2;
 PPointer2=^Pointer;
var I:ShortInt;B:Byte;W:Integer;Unused:Pointer;F:TForm;
begin
 for I:=0 to 16 do
  if I<>2 then
  begin
   F:=PForms2(@MAP.Pad645A[$12])^[I];
   {$I-} BlockRead(A0,W,2); {$I+}
   if not(I in DataVal.D148E) then F.Top:=W;
   {$I-} BlockRead(A0,W,2); {$I+}
   if not(I in DataVal.D148E) then F.Left:=W;
   {$I-} BlockRead(A0,W,2); {$I+}
   if not(I in DataVal.D148E) then F.Width:=W;
   {$I-} BlockRead(A0,W,2); {$I+}
   if not(I in DataVal.D148E) then F.Height:=W;
   if(I<>11)and(I<>10)then
   begin
    F.Top:=GFX.Proc6_0F53(LongInt(F.Top),LongInt(Integer(MAP.W54FE))-
      GFX.Proc6_0F19(LongInt(F.Height),16));
    F.Left:=GFX.Proc6_0F53(LongInt(F.Left),LongInt(Integer(MAP.W54FC)-F.Width));
   end;
   {$I-} BlockRead(A0,B,1); {$I+}
   if(I<>11)and(I<>10)then
    if(B<>0)and(I<>2)and(I<>9)and(I<>15)then F.Show
    else if I=15 then
    begin
     if F.Visible then
     begin
      MENU.Proc16_0E92(PPointer2(@MAP.G6FB4)^);
      MENU.Proc16_1B24(Seg(PPointer2(@MAP.G6FB4)^^),Ofs(PPointer2(@MAP.G6FB4)^^));
     end;
    end
    else if I=9 then
     if F.Visible then HAUS.Proc9_077A;
   {$I-} BlockRead(A0,B,1); {$I+}
   if(I<>11)and(I<>10)then F.Enabled:=Boolean(B);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00020b02 }
procedure Proc2_0B02(var A0:file);
type PPointer2=^Pointer;
begin
 {$I-}
 BlockWrite(A0,DataVal.D133C,1);
 BlockWrite(A0,DataVal.D1478[0],1);
 BlockWrite(A0,DataVal.D1478[1],1);
 BlockWrite(A0,DataVal.D1334,8);
 BlockWrite(A0,MAP.G64BF,1);
 BlockWrite(A0,MAP.G64C0,1);
 BlockWrite(A0,MAP.Pad64C2[$0],4);
 BlockWrite(A0,MAP.Pad64C2[$4],4);
 BlockWrite(A0,MAP.Pad64C2[$8],4);
 BlockWrite(A0,MAP.Pad64C2[$C],4);
 BlockWrite(A0,MAP.Pad64C2[$10],4);
 BlockWrite(A0,MAP.Pad64C2[$14],4);
 BlockWrite(A0,MAP.L64DA,4);
 BlockWrite(A0,MAP.L64DE,4);
 BlockWrite(A0,MAP.L64E2,4);
 BlockWrite(A0,MAP.L64E6,4);
 BlockWrite(A0,MAP.Pad64EA[0],4);
 BlockWrite(A0,MAP.L64F2,4);
 BlockWrite(A0,MAP.Pad64F6[0],4);
 BlockWrite(A0,MAP.Pad64F6[4],4);
 BlockWrite(A0,MAP.Pad64F6[8],4);
 BlockWrite(A0,PPointer2(@MAP.Pad64F6[$C])^^,200);
 BlockWrite(A0,MAP.Pad64F6[$10],1);
 BlockWrite(A0,MAP.Pad64F6[$12],6);
 BlockWrite(A0,MAP.Pad64F6[$18],3);
 BlockWrite(A0,PPointer2(@MAP.Pad64F6[$1C])^^,364);
 BlockWrite(A0,MAP.Pad645A,17);
 {$I+}
 Proc2_0799(A0);
end;

{ ADDRESS: MAIN 0x00020d4c }
procedure Proc2_0D4C(var A0:file);
type PPointer2=^Pointer;
begin
 {$I-}
 BlockRead(A0,DataVal.D133C,1);
 BlockRead(A0,DataVal.D1478[0],1);
 BlockRead(A0,DataVal.D1478[1],1);
 BlockRead(A0,DataVal.D1334,8);
 BlockRead(A0,MAP.G64BF,1);
 BlockRead(A0,MAP.G64C0,1);
 BlockRead(A0,MAP.Pad64C2[$0],4);
 BlockRead(A0,MAP.Pad64C2[$4],4);
 BlockRead(A0,MAP.Pad64C2[$8],4);
 BlockRead(A0,MAP.Pad64C2[$C],4);
 BlockRead(A0,MAP.Pad64C2[$10],4);
 BlockRead(A0,MAP.Pad64C2[$14],4);
 BlockRead(A0,MAP.L64DA,4);
 BlockRead(A0,MAP.L64DE,4);
 BlockRead(A0,MAP.L64E2,4);
 BlockRead(A0,MAP.L64E6,4);
 BlockRead(A0,MAP.Pad64EA[0],4);
 BlockRead(A0,MAP.L64F2,4);
 BlockRead(A0,MAP.Pad64F6[0],4);
 BlockRead(A0,MAP.Pad64F6[4],4);
 BlockRead(A0,MAP.Pad64F6[8],4);
 BlockRead(A0,PPointer2(@MAP.Pad64F6[$C])^^,200);
 BlockRead(A0,MAP.Pad64F6[$10],1);
 BlockRead(A0,MAP.Pad64F6[$12],6);
 BlockRead(A0,MAP.Pad64F6[$18],3);
 BlockRead(A0,PPointer2(@MAP.Pad64F6[$1C])^^,364);
 BlockRead(A0,MAP.Pad645A,17);
 {$I+}
 Proc2_08D7(A0);
end;

{ ADDRESS: MAIN 0x00020f96 }
procedure Proc2_0F96;
begin
  DataVal.D1334[0] := 0;
  DataVal.D133C := 0;
  DataVal.D133E := 0;
end;

{ ADDRESS: MAIN 0x00020faa }
function Proc2_0FAA(A0: Word): LongInt;
type
 TMoney2=GELD.TRec1345;
 PMoney2=^TMoney2;
 TState2=packed record Pad:array[0..$2F]of Byte;Value:Byte;end;
 PState2=^TState2;
 TTotal2=function(Player:Byte):LongInt;
 TTotalView2=packed record case Boolean of
  False:(Address:Pointer);True:(Invoke:TTotal2);end;
{ shortcut: retain the reviewed LongInt return until ABRECHNE.Proc1_0C6E is typed. }
var R:LongInt;Total:TTotalView2;
begin
 Total.Address:=@ABRECHNE.Proc1_0C6E;
 R:=GFX.Proc6_0F53(100,GFX.Proc6_0F19(0,
   (GFX.Proc6_0F53(100,GFX.Proc6_0F19(0,LongInt(PState2(MAP.G6F24)^.Value)))+
    GFX.Proc6_0F53(100,GFX.Proc6_0F19(0,
      GELD.Proc14_1345(1,PMoney2(MAP.G6F04)^) div 1800))+
    GFX.Proc6_0F53(100,GFX.Proc6_0F19(0,Total.Invoke(1) div 90000)))div 3));
 if DataVal.D133C<>0 then
  R:=GFX.Proc6_0F53(R div 2,GFX.Proc6_0F19(0,R-10));
 case DataVal.D008C of
  0:R:=GFX.Proc6_0F53(R div 2,GFX.Proc6_0F19(0,R-20));
  1:R:=GFX.Proc6_0F53(R div 2,GFX.Proc6_0F19(0,R-10));
 end;
 Proc2_0FAA:=R;
end;

{ ADDRESS: MAIN 0x00021129 }
procedure Proc2_1129;
type
 PPointer2=^Pointer;
 TGrid2=array[0..0,0..250]of Byte;
 PGrid2=^TGrid2;
 TLookup2=function(A0:Word):Pointer;
 TLookupView2=packed record case Boolean of
 False:(Address:Pointer);True:(Invoke:TLookup2);end;
 TCounter2=packed record Pad:array[0..$353]of Byte;Count:Word;end;
 PCounter2=^TCounter2;
 TScale2=packed record Pad:array[0..$CB]of Byte;Scale:Word;end;
 PScale2=^TScale2;
{ shortcut: use the reviewed pointer return until SCHLUSS.Proc13_2591 is typed. }
var P:Pointer;NativeCall:TLookupView2;
begin
 NativeCall.Address:=@SCHLUSS.Proc13_2591;
 P:=NativeCall.Invoke(GFX.Proc6_1E62(A1,A0));
 Inc(PCounter2(P)^.Count);
 MAP.MapTileMid^[A1,A0]:=$C;
 GFX.Proc6_1D10(A1,A0,$C,0);
 MAP.G5510^[A1,A0]:=
  MAP.G5510^[A1,A0]*PScale2(MAP.Sel10Board)^.Scale+8;
 DARSTELL.Proc10_21F9(A1,A0,1,1);
 UEBERMAP.Proc23_1624(A1,A0,1,1,@MAP.G723A^);
end;

{ ADDRESS: MAIN 0x000211cd }
procedure Proc2_11CD;
type
  TUpper2 = packed record
    Pad: array[0..$23F] of Byte;
    W240: Word;
  end;
  PUpper2 = ^TUpper2;
begin
  MAP.MapTileMid^[A1, A0] := $24;
  MAP.G5510^[A1, A0] := Random(PUpper2(MAP.Sel10Board)^.W240);
  DARSTELL.Proc10_21F9(A1, A0, 1, 1);
  UEBERMAP.Proc23_1624(A1, A0, 1, 1, @MAP.G723A^);
end;

{ ADDRESS: MAIN 0x0002122f }
procedure Proc2_122F;
begin
  MAP.MapTileMid^[A1, A0] := $FF;
  MAP.G5510^[A1, A0] := Random(1);
  MAP.G5514^[A1, A0] := 0;
  DARSTELL.Proc10_21F9(A1, A0, 1, 1);
  UEBERMAP.Proc23_1564(A1, A0, 1, 1, @MAP.G723A^);
end;

{ ADDRESS: MAIN 0x0002129e }
procedure Proc2_129E;
type
 TScale2=packed record Pad:array[0..$CB]of Byte;Scale:Integer;end;
 PScale2=^TScale2;
 TPair2=packed record X,Y:Integer;end;
var Row,Col,I:Integer;P:TPair2;
begin
 for I:=1 to 30 do
 begin
  Row:=Random(250);
  Col:=Random(250);
  if MAP.MapTileMid^[Row,Col]=$C then
  begin
   case Integer(MAP.G5510^[Row,Col]) mod PScale2(MAP.Sel10Board)^.Scale of
    8:Inc(MAP.G5510^[Row,Col]);
    9:MAP.G5510^[Row,Col]:=MAP.G5510^[Row,Col]-9+Random(8);
   else
    if Random(100)<60 then
    begin
     MAP.G5510^[Row,Col]:=Integer(MAP.G5510^[Row,Col]) div PScale2(MAP.Sel10Board)^.Scale;
     MAP.MapTileMid^[Row,Col]:=$FF;
     GFX.Proc6_1DC6(Row,Col,$C,1);
    end;
   end;
   DARSTELL.Proc10_21F9(Row,Col,1,1);
  end
  else if MAP.MapTileMid^[Row,Col]=$FF then
   if MAP.MapTileA^[Row,Col] in DataVal.D13B8 then
    if Random(100)<30 then
    begin
     P.X:=Row;P.Y:=Col;
     Proc2_1129(P.Y,P.X);
    end;
 end;
end;

{ ADDRESS: MAIN 0x00021432 }
procedure Proc2_1432;
type
 TPointerWords2=packed record Lo,Hi:Word;end;
 TItem=packed record
  X,Y,W,H:Integer;
  Pad:array[0..2]of Byte;
  B0B:Byte;
  P0C,P10:Pointer;
  Text:string;
  W114:Word;
 end;
 PItem=^TItem;
begin
 SEG24.Proc24_08CB(TPointerWords2(A0).Hi,TPointerWords2(A0).Lo,Seg(A1),Ofs(A1));
 if PItem(@A1)^.B0B<>0 then
  GFX.Proc6_23D3(A0,PItem(@A1)^.W114,PItem(@A1)^.Y+1,
       (PItem(@A1)^.H-$E) div 2+PItem(@A1)^.X+1,
       PItem(@A1)^.W,0,1,PItem(@A1)^.Text)
 else
  GFX.Proc6_23D3(A0,PItem(@A1)^.W114,PItem(@A1)^.Y,
       (PItem(@A1)^.H-$E) div 2+PItem(@A1)^.X,
       PItem(@A1)^.W,0,1,PItem(@A1)^.Text);
end;

{ ADDRESS: MAIN 0x000214c1 }
function Proc2_14C1;
type TNativeBool2=function(A0,A1,A2,A3:Word;var A4):Boolean;
 TBoolView2=packed record case Boolean of
 False:(Address:Pointer);True:(Invoke:TNativeBool2);end;
{ shortcut: use the reviewed return ABI until SEG24.Proc24_0958 is typed. }
var NativeCall:TBoolView2;
begin
 NativeCall.Address:=@SEG24.Proc24_0958;
 if NativeCall.Invoke(A0,A1,A2,A3,A4)then
 begin
  SOUND.Proc20_30B6(8);
  Proc2_14C1:=True;
 end
 else Proc2_14C1:=False;
end;

{ ADDRESS: MAIN 0x000214f7 }
function Proc2_14F7;
type TNativeBool2=function(A0,A1,A2,A3:Word;var A4):Boolean;
 TBoolView2=packed record case Boolean of
 False:(Address:Pointer);True:(Invoke:TNativeBool2);end;
{ shortcut: use the reviewed return ABI until SEG24.Proc24_0998 is typed. }
var NativeCall:TBoolView2;
begin
 NativeCall.Address:=@SEG24.Proc24_0998;
 if NativeCall.Invoke(A0,A1,A2,A3,A4)then
 begin
  SOUND.Proc20_30B6(10);
  Proc2_14F7:=True;
 end
 else Proc2_14F7:=False;
end;

{ ADDRESS: MAIN 0x0002152d }
procedure Proc2_152D;
type
 TPointerWords2=packed record Lo,Hi:Word;end;
 TItem=packed record
  X,Y,W,H:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  W10B,W10D:Word;
 end;
 PItem=^TItem;
begin
 SEG24.Proc24_0116(TPointerWords2(A0).Hi,TPointerWords2(A0).Lo,Seg(A1),Ofs(A1));
 GFX.Proc6_23D3(A0,PItem(@A1)^.W10D,PItem(@A1)^.Y,PItem(@A1)^.X+2,
      PItem(@A1)^.W,0,PItem(@A1)^.W10B,PItem(@A1)^.Text);
end;

{ ADDRESS: MAIN 0x00021572 }
procedure Proc2_1572;
type
 TPointerWords2=packed record Lo,Hi:Word;end;
 TItem=packed record
  X,Y,W,H:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  W10B,W10D:Word;
  B10F:Byte;
  P110,P114:Pointer;
  W118:Word;
 end;
 PItem=^TItem;
begin
 SEG24.Proc24_05D6(TPointerWords2(A0).Hi,TPointerWords2(A0).Lo,Seg(A1),Ofs(A1));
 GFX.Proc6_23D3(A0,PItem(@A1)^.W10D,PItem(@A1)^.Y+PItem(@A1)^.H+$10,
      (PItem(@A1)^.H-$C) div 2+PItem(@A1)^.X,
      PItem(@A1)^.W-PItem(@A1)^.H-3,0,PItem(@A1)^.W10B,PItem(@A1)^.Text);
end;

{ ADDRESS: MAIN 0x000215d2 }
procedure Proc2_15D2;
begin
  SEG24.Proc24_0725(A0, A1);
  SOUND.Proc20_30B6(9);
end;

{ ADDRESS: MAIN 0x000215ea }
procedure Proc2_15EA;
type
 TPointerWords2=packed record Lo,Hi:Word;end;
 TItem=packed record
  X,Y,W,H:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  W10B,W10D:Word;
  B10F:Byte;
  P110,P114:Pointer;
  W118:Word;
 end;
 PItem=^TItem;
begin
 SEG24.Proc24_05D6(TPointerWords2(A0).Hi,TPointerWords2(A0).Lo,Seg(A1),Ofs(A1));
 if PItem(@A1)^.B10F<>0 then
 GFX.Proc6_23D3(A0,PItem(@A1)^.W118,PItem(@A1)^.Y+PItem(@A1)^.H+$10,
      (PItem(@A1)^.H-$C) div 2+PItem(@A1)^.X,
      PItem(@A1)^.W-PItem(@A1)^.H-3,0,PItem(@A1)^.W10B,PItem(@A1)^.Text)
 else
 GFX.Proc6_23D3(A0,PItem(@A1)^.W10D,PItem(@A1)^.Y+PItem(@A1)^.H+$10,
      (PItem(@A1)^.H-$C) div 2+PItem(@A1)^.X,
      PItem(@A1)^.W-PItem(@A1)^.H-3,0,PItem(@A1)^.W10B,PItem(@A1)^.Text);
end;

{ ADDRESS: MAIN 0x0002169d }
procedure Proc2_169D;
begin
  SEG24.Proc24_0725(A0, A1);
  SOUND.Proc20_30B6(9);
end;

{ ADDRESS: MAIN 0x000216b5 }
procedure Proc2_16B5;
type
 TPointerWords2=packed record Lo,Hi:Word;end;
 TItem=packed record
  X,Y,W,H:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  W10B,W10D:Word;
  B10F:Byte;
  P110,P114:Pointer;
  W118:Word;
 end;
 PItem=^TItem;
begin
 SEG24.Proc24_05D6(TPointerWords2(A0).Hi,TPointerWords2(A0).Lo,Seg(A1),Ofs(A1));
 GFX.Proc6_23D3(A0,PItem(@A1)^.W10D,PItem(@A1)^.Y+PItem(@A1)^.H+$10,
      (PItem(@A1)^.H-$C) div 2+PItem(@A1)^.X,
      PItem(@A1)^.W-PItem(@A1)^.H-3,0,PItem(@A1)^.W10B,PItem(@A1)^.Text);
end;

{ ADDRESS: MAIN 0x00021715 }
procedure Proc2_1715;
begin
  SEG24.Proc24_0725(A0, A1);
  SOUND.Proc20_30B6(9);
end;

{ ADDRESS: MAIN 0x0002172f }
procedure Proc2_172F;
type
 TPointerWords2=packed record Lo,Hi:Word;end;
 TItem=packed record
  X,Y,W,H:Integer;
  Pad:array[0..2]of Byte;
  W0B,W0D:Word;
  B0F,B10:Byte;
  Text:string;
  B111:Byte;
 end;
 PItem=^TItem;
var S:string;
begin
 SEG24.Proc24_19C0(TPointerWords2(A0).Hi,TPointerWords2(A0).Lo,Seg(A1),Ofs(A1));
 if PItem(@A1)^.B0F<>0 then
 begin
  S:=PItem(@A1)^.Text;
  Insert('|',S,PItem(@A1)^.B111+1);
  GFX.Proc6_23D3(A0,PItem(@A1)^.W0D,PItem(@A1)^.Y,
    (PItem(@A1)^.H-$C)div 2+PItem(@A1)^.X,PItem(@A1)^.W,0,1,S);
 end
 else
  GFX.Proc6_23D3(A0,PItem(@A1)^.W0B,PItem(@A1)^.Y,
    (PItem(@A1)^.H-$C)div 2+PItem(@A1)^.X,PItem(@A1)^.W,0,1,PItem(@A1)^.Text);
end;

{ ADDRESS: MAIN 0x000217f0 }
procedure Proc2_17F0;
begin
  SEG24.Proc24_191B(A0, A1);
  SOUND.Proc20_30B6(8);
end;

{ ADDRESS: MAIN 0x00021808 }
procedure Proc2_1808;
begin
  SEG24.Proc24_1922(A0, A1);
  SOUND.Proc20_30B6(10);
end;

{ ADDRESS: MAIN 0x00021820 }
procedure Proc2_1820;
begin
  SEG24.Proc24_1929(A0, A1);
  SOUND.Proc20_30B6(9);
end;

{ ADDRESS: MAIN 0x00021838 }
procedure Proc2_1838(A0: Pointer; var A1);
type
  { One element is enough: the array only exists to make D1 scale by 256, which
    is the size of a string in a record. It starts at 1 so that indexing it
    yields base + (Idx-1)*256 the way the original computes it, shl 8 then an
    add of $FF00, rather than a dec before the shift. }
  TStrVec = array[1..1] of string;
  PStrVec = ^TStrVec;
  TRec1838 = packed record
    F00, F02, F04: Word;
    Pad06: array[0..8] of Byte;
    F0F, F11, F13: Word;
    F15: Integer;
    F17: Pointer;
    F1B: Integer;
    F1D, F1F: Integer;
  end;
  PRec1838 = ^TRec1838;
var
  Idx: Integer;
  G: Word;
begin
  Proc24_04ED(A0, A1);
  G := 0;
  for Idx := PRec1838(@A1)^.F1F to
            Integer(Proc6_0F53(LongInt(PRec1838(@A1)^.F1F + PRec1838(@A1)^.F15 - 1),
                               LongInt(PRec1838(@A1)^.F1D))) do
  begin
    if Idx = PRec1838(@A1)^.F1B then
      Proc6_23D3(A0, PRec1838(@A1)^.F11, PRec1838(@A1)^.F02,
                 G * PRec1838(@A1)^.F13 + PRec1838(@A1)^.F00,
                 PRec1838(@A1)^.F04, 0, 1, PStrVec(PRec1838(@A1)^.F17)^[Idx])
    else
      Proc6_23D3(A0, PRec1838(@A1)^.F0F, PRec1838(@A1)^.F02,
                 G * PRec1838(@A1)^.F13 + PRec1838(@A1)^.F00,
                 PRec1838(@A1)^.F04, 0, 1, PStrVec(PRec1838(@A1)^.F17)^[Idx]);
    Inc(G);
  end;
end;

{ ADDRESS: MAIN 0x00021919 }
procedure Proc2_1919;
begin
  SEG24.Proc24_0552(A0, A1);
  SOUND.Proc20_30B6(9);
end;

{ ADDRESS: MAIN 0x00021931 }
procedure Proc2_1931;
type TCostCall2=function(A0,A1:Byte):LongInt;
 TPayCall2=procedure(N:LongInt;Player:Byte);
 TAnimCall2=procedure(Position,Value:LongInt);
 TCostView2=packed record case Boolean of
 False:(Address:Pointer);True:(Invoke:TCostCall2);end;
 TPayView2=packed record case Boolean of
 False:(Address:Pointer);True:(Invoke:TPayCall2);end;
 TAnimView2=packed record case Boolean of
 False:(Address:Pointer);True:(Invoke:TAnimCall2);end;
 TItem2=packed record B00:Byte;Pad01:array[0..1]of Byte;Position:LongInt;B07:Byte;end;
 PItem2=^TItem2;
{ shortcut: keep the reviewed native ABIs until the foreign declarations are typed. }
var Cost:TCostView2;Pay:TPayView2;AnimationCall:TAnimView2;
begin
 Cost.Address:=@ABRECHNE.Proc1_0660;
 Pay.Address:=@SEG15.Proc15_01E7;
 AnimationCall.Address:=@ANIM.Proc17_0153;
 with PItem2(@A0)^ do
  if SEG15.Proc15_0191(A1)>=Cost.Invoke(B00,B07)then
  begin
   Pay.Invoke(-Cost.Invoke(B00,B07),A1);
   if A1=1 then
   begin
    GELD.Proc14_1419($6A,-Cost.Invoke(B00,B07),@GELD.PFar14L(MAP.G6F04)^);
    AnimationCall.Invoke(Position,Cost.Invoke(B00,B07));
   end;
   B07:=$7F;
  end
  else if A1=1 then GFX.Proc6_232D($E);
end;

{ ADDRESS: MAIN 0x000219f1 }
procedure Proc2_19F1;
type
 TItem=packed record B0:Byte;Position:LongInt;Speed:SmallInt;Kind:Byte;end;
 PItem=^TItem;
 TTemplate=packed record Base:SmallInt;Pad:array[0..17]of Byte;end;
 TTemplates=array[0..0]of TTemplate;
 PTemplates=^TTemplates;
 TLongWords2=packed record Lo,Hi:Word;end;
begin
 if SEG15.Proc15_0191(A1)>=5000 then
 begin
  with PItem(@A0)^ do
  begin
  Speed:=GFX.Proc6_0F53(LongInt(Speed),GFX.Proc6_0F19(LongInt(Speed-10),
    GFX.Proc6_0EE7(LongInt((Speed-PTemplates(MAP.G7372)^[Kind].Base div 4)div 2))+
    LongInt(PTemplates(MAP.G7372)^[Kind].Base div 4)));
  SEG15.Proc15_01E7($FFFF,$EC78,A1);
  if A1=1 then
  begin
   GELD.Proc14_1419($6A,-5000,@GELD.PFar14L(MAP.G6F04)^);
   ANIM.Proc17_0153(TLongWords2(Position).Hi,TLongWords2(Position).Lo,0,$1388);
  end;
  end;
 end
 else if A1=1 then GFX.Proc6_232D($E);
end;

{ ADDRESS: MAIN 0x00021ae2 }
function Proc2_1AE2(N: LongInt;Kind: Byte): LongInt;
type
 TItem2=packed record Pad:array[0..9]of Byte;Kind:Integer;Tail:array[0..7]of Byte;end;
 TItems2=array[0..0]of TItem2;PItems2=^TItems2;
 TValue2=packed record Pad:array[0..7]of Byte;Value:LongInt;Tail:array[0..3]of Byte;end;
 TValues2=array[0..0]of TValue2;PValues2=^TValues2;
var R:LongInt;
begin
 if N<640 then R:=N+40
 else if N<2560 then R:=N+160
 else if N<10240 then R:=N+640
 else if N<40960 then R:=N+2560
 else if N<163840 then R:=N+10240
 else R:=GFX.Proc6_0F53(1000000,N+40960);
 case PItems2(MAP.G7372)^[Kind].Kind of
  9,10,11:R:=GFX.Proc6_0F53(R,PValues2(MAP.G736E)^[Kind].Value);
 else
  if Kind in DataVal.D1418 then
   R:=GFX.Proc6_0F53(R,PValues2(MAP.G736E)^[Kind].Value)
  else R:=GFX.Proc6_0F53(R,PValues2(MAP.G736E)^[Kind].Value*3);
 end;
 Proc2_1AE2:=R;
end;

{ ADDRESS: MAIN 0x00021c86 }
function Proc2_1C86(A0: LongInt): LongInt;
begin
  if A0 > 163840 then
    Proc2_1C86 := A0 - 40960
  else if A0 > 40960 then
    Proc2_1C86 := A0 - 10240
  else if A0 > 10240 then
    Proc2_1C86 := A0 - 2560
  else if A0 > 2560 then
    Proc2_1C86 := A0 - 640
  else if A0 > 640 then
    Proc2_1C86 := A0 - 160
  else
    Proc2_1C86 := Proc6_0F19(0, A0 - 40);
end;

{$F-}
{ ADDRESS: MAIN 0x00021ea5 }
function Proc2_1EA5(A0, A1: Word): Boolean;
begin
  Proc2_1EA5 := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00021efa }
function Proc2_1EFA(A0, A1, A2: Word): Boolean;
begin
  Proc2_1EFA := (Proc6_16A2(A0, A1, A2) <> 0) and Proc2_1EA5(A1, A2);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00021f2d }
function Proc2_1F2D(A0, A1: Word): Boolean;
begin
  Proc2_1F2D := False;
end;
{$F+}

{ ADDRESS: MAIN 0x00021f8f }
function Proc2_1F8F(A0, A1, A2, A3, A4: SmallInt; P1, P2: PWord2): Word;
var
  T, U, V, I: SmallInt;
  Done: Byte;
begin
  T := Proc6_1E62(A1, A2);
  Done := 0;
  I := 1;
  while (Done = 0) and (I <= A0) do
  begin
    U := A1 - I;
    while (Done = 0) and (A3 + I >= U) do
    begin
      if Done = 0 then
      begin
        V := A2 - I;
        if Proc2_1EFA(T, U, V) then
        begin
          Done := 1;
          Proc2_1F8F := I;
        end;
      end;
      if Done = 0 then
      begin
        V := A4 + I;
        if Proc2_1EFA(T, U, V) then
        begin
          Done := 1;
          Proc2_1F8F := I;
        end;
      end;
      if Done = 0 then
        Inc(U);
    end;
    if Done = 0 then
      V := A2 - I + 1;
    while (Done = 0) and (A4 + I - 1 >= V) do
    begin
      if Done = 0 then
      begin
        U := A1 - I;
        if Proc2_1EFA(T, U, V) then
        begin
          Done := 1;
          Proc2_1F8F := I;
        end;
      end;
      if Done = 0 then
      begin
        U := A3 + I;
        if Proc2_1EFA(T, U, V) then
        begin
          Done := 1;
          Proc2_1F8F := I;
        end;
      end;
      if Done = 0 then
        Inc(V);
      end;
    Inc(I);
  end;
  if Done = 0 then
    Proc2_1F8F := $FFFF
  else
  begin
    P1^ := U;
    P2^ := V;
  end;
end;

{ ADDRESS: MAIN 0x000220e0 }
function Proc2_20E0(A0, A1, A2, A3, A4: SmallInt; P1, P2: PWord2): Word;
var
  T, U, V, I: SmallInt;
  Done: Byte;
begin
  T := Proc6_1E62(A1, A2);
  Done := 0;
  I := 1;
  while (Done = 0) and (I <= A0) do
  begin
    U := A1 - I;
    while (Done = 0) and (A3 + I >= U) do
    begin
      if Done = 0 then
      begin
        V := A2 - I;
        if Proc2_1F2D(U, V) then
        begin
          Done := 1;
          Proc2_20E0 := I;
        end;
      end;
      if Done = 0 then
      begin
        V := A4 + I;
        if Proc2_1F2D(U, V) then
        begin
          Done := 1;
          Proc2_20E0 := I;
        end;
      end;
      if Done = 0 then
        Inc(U);
    end;
    if Done = 0 then
    begin
      V := A2 - I + 1;
      while (Done = 0) and (A4 + I - 1 >= V) do
      begin
        if Done = 0 then
        begin
          U := A1 - I;
          if Proc2_1F2D(U, V) then
          begin
            Done := 1;
            Proc2_20E0 := I;
          end;
        end;
        if Done = 0 then
        begin
          U := A3 + I;
          if Proc2_1F2D(U, V) then
          begin
            Done := 1;
            Proc2_20E0 := I;
          end;
        end;
        if Done = 0 then
          Inc(V);
      end;
    end;
    Inc(I);
  end;
  if Done = 0 then
    Proc2_20E0 := $FFFF
  else
  begin
    P1^ := U;
    P2^ := V;
  end;
end;

{ ADDRESS: MAIN 0x00022225 }
function Proc2_2225(A0, A1: TBoard2): TBoard2;
var
  I: Byte;
  J: ShortInt;
begin
  A0.Head := A0.Head + A1.Head;
  for I := 0 to 9 do A0.Mid[I] := A0.Mid[I] + A1.Mid[I];
  for J := 0 to 2 do
  begin
    A0.Rows[J].Pair := A0.Rows[J].Pair + A1.Rows[J].Pair;
    for I := 0 to 9 do
      A0.Rows[J].Cells[I] := A0.Rows[J].Cells[I] + A1.Rows[J].Cells[I];
  end;
  for J := 3 to 9 do A0.Tail[J] := A0.Tail[J] + A1.Tail[J];
  Proc2_2225 := A0;
end;

{ ADDRESS: MAIN 0x000223d6 }
procedure Proc2_23D6(P: PBoard2);
var
  I: Byte;
  J: ShortInt;
begin
  with P^ do
  begin
    Head := 0;
    for I := 0 to 9 do
      Mid[I] := 0;
    for J := 0 to 2 do
    begin
      Rows[J].Pair := 0;
      for I := 0 to 9 do
        Rows[J].Cells[I] := 0;
    end;
    for J := 3 to 9 do
      Tail[J] := 0;
  end;
end;

{ ADDRESS: MAIN 0x00022493 }
function Proc2_2493(A0: Word): Byte;
type
 TItem2=packed record Pad:array[0..9]of Byte;Kind:Integer;Tail:array[0..7]of Byte;end;
 TItems2=array[0..255]of TItem2;
 PItems2=^TItems2;
begin
 case DataVal.D1340[PItems2(MAP.G7372)^[Byte(A0)].Kind] of
  1..2:
   if (PItems2(MAP.G7372)^[Byte(A0)].Kind >= 2) and
      (PItems2(MAP.G7372)^[Byte(A0)].Kind <= 10) then
     Proc2_2493:=DataVal.D134E[PItems2(MAP.G7372)^[Byte(A0)].Kind]
   else if PItems2(MAP.G7372)^[Byte(A0)].Kind = 11 then
     case Byte(A0) of
      28:Proc2_2493:=9;
      32:Proc2_2493:=7;
      33:Proc2_2493:=8;
     else Proc2_2493:=10;
     end
   else Proc2_2493:=10;
 else Proc2_2493:=10;
 end;
end;

{ ADDRESS: MAIN 0x0002254d }
procedure Proc2_254D;
type
 TMapState2=DATWIN.TState4;
 PMapState2=^TMapState2;
 TState2=packed record Pad:array[0..$1FD]of Byte;B1FE:Byte;end;
 PState2=^TState2;
 TImage2=packed record Pad:array[0..$18B]of Byte;Image:TControl;end;
 PImage2=^TImage2;
begin
  ANIM.Proc17_6C8B;
  UEBERMAP.Proc23_1485(UEBERMAP.POver23(MAP.G723A)^);
  DataVal.D007C := ShortInt(A0);
  DATWIN.Proc4_074D(PMapState2(MAP.P6532)^);
  DataVal.D133E := 1;
  DATWIN.Proc4_05A7(MAP.P6532);
  DATWIN.Proc4_04B0(MAP.P6532);
  ANIM.Proc17_7FB1;
  UEBERMAP.Proc23_1349(UEBERMAP.POver23(MAP.G723A)^);
  PImage2(MAP.G723A)^.Image.Refresh;
  if PState2(MAP.P6516)^.B1FE <> 0 then
    BAUFEN.Proc3_29F7(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;

{ ADDRESS: MAIN 0x000225dc }
procedure Proc2_25DC;
type
 TPath2=string[144];
 PPath2=^TPath2;
 PPointer2=^Pointer;
 TStartRec2=START.TRecP;
 PStartRec2=^TStartRec2;
 TControlTable2=array[0..16]of TForm;
 PControlTable2=^TControlTable2;
 TReadMapCall2=procedure(A0:string);
 TReadMapView2=packed record case Boolean of
 False:(Address:Pointer);True:(ReadMap:TReadMapCall2);end;
 { shortcut: use the native string ABI until HAUS.Proc9_2BAE is typed. }
var I:ShortInt;
Reader:TReadMapView2;
begin
 Reader.Address:=@HAUS.Proc9_2BAE;
 Reader.ReadMap(PPath2(@MAP.TileAnchorA[$2C])^+'Last.map');
 for I:=0 to 16 do
  if(I<>11)and(I<>10)then PControlTable2(@MAP.Pad645A[$12])^[I].Hide;
 GFX.Proc6_3974;
 TControl(MAP.P6456).Refresh;
 HAUS.Proc9_2A05;
 GFX.Proc6_38A3;
 THINTERG.THintergrund(MAP.P6456).MusikMediaPlayer.FileName:=PPath2(@MAP.Pad4E8C[$7A])^+'holiday.mid';
 THINTERG.THintergrund(MAP.P6456).MusikMediaPlayer.Open;
 THINTERG.THintergrund(MAP.P6456).MusikMediaPlayer.Play;
 TControl(MAP.P6456).Enabled:=True;
 PPointer2(@MAP.Pad66CA)^:=Pointer(START.TStartform.Create(Application));
 START.Proc11_27E6(PStartRec2(PPointer2(@MAP.Pad66CA)^)^);
 START.Proc11_1A30(Seg(PPointer2(@MAP.Pad66CA)^^),Ofs(PPointer2(@MAP.Pad66CA)^^));
 TControl(PPointer2(@MAP.Pad66CA)^).Enabled:=True;
end;

{ ADDRESS: MAIN 0x000226ea }
procedure Proc2_26EA;
begin
  DATWIN.Proc4_067C(@MAP.P6532^);
end;

{ ADDRESS: MAIN 0x000226fa }
procedure Proc2_26FA;
type
 TMainState2=DATWIN.TState4;
 PMainState2=^TMainState2;
 TMoneyState2=GELD.TFar14L;
 PMoneyState2=^TMoneyState2;
 TWordPair2=packed record Lo,Hi:Word;end;
 TDraw2=procedure(DC:Pointer;var Obj);
 TVmt2=packed record Pad:array[0..$13]of Byte;Draw:TDraw2;end;
 PVmt2=^TVmt2;
 TDrawObj2=packed record Pad:array[0..8]of Byte;Vmt:Word;Tail:array[0..259]of Byte;end;
 TMain2=packed record
  Pad:array[0..$183]of Byte;Image:TControl;
  Pad188:array[0..19]of Byte;DC:Pointer;
  Pad1A0:array[0..619]of Byte;DrawObj:TDrawObj2;
 end;
 PMain2=^TMain2;
 TMoney2=packed record
  Pad:array[0..$17F]of Byte;DC:Pointer;
  Pad184:array[0..$512]of Byte;ToggleObj:TDrawObj2;Flag:Byte;
 end;
 PMoney2=^TMoney2;
 TBuild2=packed record Pad:array[0..$1FD]of Byte;Active:Byte;end;
 PBuild2=^TBuild2;
 TText2=function(Cell:Pointer):string;
 TTextView2=packed record case Boolean of
  False:(Address:Pointer);True:(Invoke:TText2);end;
 TMessage2=procedure(S:string);
 TMessageView2=packed record case Boolean of
  False:(Address:Pointer);True:(Invoke:TMessage2);end;
{ shortcut: retain reviewed native string ABIs until the foreign declarations are typed. }
var TextCall:TTextView2;MessageCall:TMessageView2;
begin
 TextCall.Address:=@GFX.Proc6_0148;
 MessageCall.Address:=@GFX.Proc6_228D;
 if DataVal.D005A[1]=0 then
  THINTERG.THintergrund(MAP.P6456).MusikMediaPlayer.Close
 else THINTERG.THintergrund(MAP.P6456).MusikMediaPlayer.Open;
 UEBERMAP.Proc23_3FAB(UEBERMAP.POver23(MAP.G723A)^);
 if PBuild2(MAP.P6516)^.Active<>0 then
  BAUFEN.Proc3_2A17(Seg(MAP.P6516^),Ofs(MAP.P6516^));
 if TControl(MAP.G6620).Height>0 then
  KOMPASS.Proc7_3256(Seg(MAP.G6620^),Ofs(MAP.G6620^));
 if PMoney2(MAP.G6F04)^.Flag<>DataVal.D0072 then
  SEG24.Proc24_07FA(TWordPair2(PMoney2(MAP.G6F04)^.DC).Hi,
   TWordPair2(PMoney2(MAP.G6F04)^.DC).Lo,
   Seg(PMoney2(MAP.G6F04)^.ToggleObj),Ofs(PMoney2(MAP.G6F04)^.ToggleObj));
 GELD.Proc14_2630(PMoneyState2(MAP.G6F04)^);
 DATWIN.Proc4_074D(PMainState2(MAP.P6532)^);
 DATWIN.Proc4_05A7(MAP.P6532);
 DATWIN.Proc4_04B0(MAP.P6532);
 SEG15.Proc15_01E7(0,0,1);
 MessageCall.Invoke(TextCall.Invoke(MAP.G65D6));
 Proc2_2ADE(3);
 Proc2_2AF5;
 PMain2(MAP.P6532)^.Image.Refresh;
 PVmt2(Ptr(DSeg,PMain2(MAP.P6532)^.DrawObj.Vmt))^.Draw(
  PMain2(MAP.P6532)^.DC,PMain2(MAP.P6532)^.DrawObj);
 TControl(MAP.P6532).BringToFront;
end;

{ ADDRESS: MAIN 0x00022820 }
procedure Proc2_2820;
type
 TMainState2=DATWIN.TState4;
 PMainState2=^TMainState2;
 TMoneyState2=GELD.TFar14L;
 PMoneyState2=^TMoneyState2;
 TWordPair2=packed record Lo,Hi:Word;end;
 TDraw2=procedure(DC:Pointer;var Obj);
 TVmt2=packed record Pad:array[0..$13]of Byte;Draw:TDraw2;end;
 PVmt2=^TVmt2;
 TDrawObj2=packed record Pad:array[0..8]of Byte;Vmt:Word;Tail:array[0..259]of Byte;end;
 TMain2=packed record
  Pad:array[0..$183]of Byte;Image:TControl;
  Pad188:array[0..19]of Byte;DC:Pointer;
  Pad1A0:array[0..619]of Byte;DrawObj:TDrawObj2;
 end;
 PMain2=^TMain2;
 TMoney2=packed record
  Pad:array[0..$17F]of Byte;DC:Pointer;
  Pad184:array[0..$512]of Byte;ToggleObj:TDrawObj2;Flag:Byte;
 end;
 PMoney2=^TMoney2;
 TBuild2=packed record Pad:array[0..$1FD]of Byte;Active:Byte;end;
 PBuild2=^TBuild2;
 TText2=function(Cell:Pointer):string;
 TTextView2=packed record case Boolean of
  False:(Address:Pointer);True:(Invoke:TText2);end;
 TMessage2=procedure(S:string);
 TMessageView2=packed record case Boolean of
  False:(Address:Pointer);True:(Invoke:TMessage2);end;
{ shortcut: retain reviewed native string ABIs until the foreign declarations are typed. }
var TextCall:TTextView2;MessageCall:TMessageView2;
begin
 TextCall.Address:=@GFX.Proc6_0148;
 MessageCall.Address:=@GFX.Proc6_228D;
 BAUFEN.Proc3_35F0(LongInt(MAP.P6330));
 SOUND.Proc20_2453(MAP.P6334);
 if DataVal.D005A[1]=0 then
 begin
  THINTERG.THintergrund(MAP.P6456).MusikMediaPlayer.Rewind;
  THINTERG.THintergrund(MAP.P6456).MusikMediaPlayer.Close;
 end;
 UEBERMAP.Proc23_3FAB(UEBERMAP.POver23(MAP.G723A)^);
 if PBuild2(MAP.P6516)^.Active<>0 then
  BAUFEN.Proc3_2A17(Seg(MAP.P6516^),Ofs(MAP.P6516^));
 if TControl(MAP.G6620).Height>0 then
  KOMPASS.Proc7_3256(Seg(MAP.G6620^),Ofs(MAP.G6620^));
 if PMoney2(MAP.G6F04)^.Flag<>DataVal.D0072 then
  SEG24.Proc24_07FA(TWordPair2(PMoney2(MAP.G6F04)^.DC).Hi,
   TWordPair2(PMoney2(MAP.G6F04)^.DC).Lo,
   Seg(PMoney2(MAP.G6F04)^.ToggleObj),Ofs(PMoney2(MAP.G6F04)^.ToggleObj));
 GELD.Proc14_2630(PMoneyState2(MAP.G6F04)^);
 DATWIN.Proc4_074D(PMainState2(MAP.P6532)^);
 DATWIN.Proc4_05A7(MAP.P6532);
 DATWIN.Proc4_04B0(MAP.P6532);
 SEG15.Proc15_01E7(0,0,1);
 MessageCall.Invoke(TextCall.Invoke(MAP.G65D6));
 Proc2_2ADE(3);
 Proc2_2AF5;
 PMain2(MAP.P6532)^.Image.Refresh;
 TControl(MAP.P6532).Enabled:=True;
 PVmt2(Ptr(DSeg,PMain2(MAP.P6532)^.DrawObj.Vmt))^.Draw(
  PMain2(MAP.P6532)^.DC,PMain2(MAP.P6532)^.DrawObj);
 TControl(MAP.P6532).BringToFront;
 Proc2_29CC;
end;

{ ADDRESS: MAIN 0x00022970 }
procedure Proc2_2970;
type
  TControlTable2 = array[0..16] of TControl;
  PControlTable2 = ^TControlTable2;
var
  I: ShortInt;
begin
  for I := 0 to $10 do
    if (I <> $B) and (I <> $A) then
    begin
      MAP.Pad645A[I] := Byte(PControlTable2(@MAP.Pad645A[$12])^[I].Enabled);
      if I <> ShortInt(A0) then
        PControlTable2(@MAP.Pad645A[$12])^[I].Enabled := False;
    end;
end;

{ ADDRESS: MAIN 0x000229cc }
procedure Proc2_29CC;
type
  TControlTable2 = array[0..16] of TControl;
  PControlTable2 = ^TControlTable2;
var
  I: ShortInt;
begin
  for I := 0 to $10 do
    if (I <> $B) and (I <> $A) then
      PControlTable2(@MAP.Pad645A[$12])^[I].Enabled := Boolean(MAP.Pad645A[I]);
end;

{ ADDRESS: MAIN 0x00022a0c }
procedure Proc2_2A0C;
type
  TEnableState2 = packed record
    Pad: array[0..$1E5] of Byte;
    B1E6: Byte;
  end;
  PEnableState2 = ^TEnableState2;
  TControlTable2 = array[0..16] of TControl;
  PControlTable2 = ^TControlTable2;
  PPointer2 = ^Pointer;
var
  I: ShortInt;
begin
  if (PEnableState2(MAP.P65FC)^.B1E6 = 0) and
     not TControl(PPointer2(@MAP.Pad1751[4])^).Visible then
    for I := 0 to $10 do
      if (I <> $B) and (I <> $A) then
        PControlTable2(@MAP.Pad645A[$12])^[I].Enabled := True;
end;

{ ADDRESS: MAIN 0x00022a5a }
procedure Proc2_2A5A;
type
  TEnableState2 = packed record
    Pad: array[0..$1E5] of Byte;
    B1E6: Byte;
  end;
  PEnableState2 = ^TEnableState2;
  TControlTable2 = array[0..16] of TControl;
  PControlTable2 = ^TControlTable2;
  PPointer2 = ^Pointer;
var
  I: ShortInt;
begin
  if (PEnableState2(MAP.P65FC)^.B1E6 = 0) and
     not TControl(PPointer2(@MAP.Pad1751[4])^).Visible then
  begin
    Application.Restore;
    Application.ProcessMessages;
    for I := 0 to $10 do
      if (I <> $B) and (I <> $A) then
        PControlTable2(@MAP.Pad645A[$12])^[I].BringToFront;
    PControlTable2(@MAP.Pad645A[$12])^[13].BringToFront;
  end;
end;

{ ADDRESS: MAIN 0x00022ac7 }
procedure Proc2_2AC7;
begin
  MAP.Pad651A[A0] := 1;
  Proc2_2AF5;
end;

{ ADDRESS: MAIN 0x00022ade }
procedure Proc2_2ADE;
begin
  MAP.Pad651A[A0] := 0;
  Proc2_2AF5;
end;

{ ADDRESS: MAIN 0x00022af5 }
procedure Proc2_2AF5;
var I: ShortInt;
begin
  for I := 0 to $16 do
    if MAP.Pad651A[I] <> 0 then DARSTELL.Proc10_0002(I) else DARSTELL.Proc10_0074(I);
  DATWIN.THauptschirm(MAP.P6532).ButtonImage.Refresh;
end;

{ ADDRESS: MAIN 0x00022b3b }
procedure Proc2_2B3B;
begin
  Proc2_2ADE($17);
  Proc2_2AF5;
end;

{$F-}
{ ADDRESS: MAIN 0x00022b4c }
procedure Proc2_2B4C(A0: Word);
begin
  Proc2_2ADE(DataVal.D14E6[A0]);
end;
{$F+}

{ ADDRESS: MAIN 0x00022b60 }
procedure Proc2_2B60;
type
 TState=packed record Pad:array[0..$1FD]of Byte;B1FE:Byte;end;
 PState=^TState;
begin
 case Byte(MAP.W6056) of
  9..15,17..20:
   if PState(MAP.P6516)^.B1FE<>0 then
   begin
    MAP.W6056:=22;
    Proc2_2AC7(22);
    BAUFEN.Proc3_2C71(Seg(MAP.P6516^),Ofs(MAP.P6516^));
   end
   else
   begin
    BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
    Proc2_2B4C(MAP.W6056);
   end;
 else
  begin
   MAP.W6056:=22;
   Proc2_2AC7(22);
  end;
 end;
 MAP.G634C:=0;
end;

{ ADDRESS: MAIN 0x00022bc4 }
procedure Proc2_2BC4;
begin
  MAP.W6056 := $16;
  Proc2_2ADE(ShortInt(A0));
  Proc2_2AC7($16);
end;

{$F-}
{ ADDRESS: MAIN 0x00022be1 }
procedure Proc2_2BE1(A0: Word);
type
 PPointer2=^Pointer;
begin
  Proc2_2ADE(DataVal.D14F8[A0]);
  if DataVal.D14F8[A0] = $15 then
    TForm(PPointer2(@MAP.Pad65C0)^).Hide;
  if TControl(MAP.P6516).Visible then
    BAUFEN.Proc3_2C71(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
{$F+}

{ ADDRESS: MAIN 0x00022c20 }
procedure Proc2_2C20;
begin
  BAUFEN.Proc3_3904;
  Proc2_2C8B;
end;

{ ADDRESS: MAIN 0x00022c8b }
procedure Proc2_2C8B;
type
 PPointer2=^Pointer;
 PWord2=^Word;
 TBytes2=array[0..0]of Byte;
 PBytes2=^TBytes2;
 TWordPair2=packed record Lo,Hi:Word;end;
 PWordPair2=^TWordPair2;
begin
 if MAP.B5FBE<>23 then
 begin
  SOUND.Proc20_30B6(9);
  if PBytes2(@MAP.Pad651A)^[ShortInt(MAP.B5FBE)]=1 then
  begin
   Proc2_2ADE(ShortInt(MAP.B5FBE));
   case ShortInt(MAP.B5FBE)of
    0:TForm(PPointer2(@MAP.Pad6600)^).Hide;
    1:HIGHSCOR.Proc8_3BAC(@MAP.G71F2[17]^);
    2:OPTION.Proc12_0E80(Seg(PPointer2(@MAP.Pad6ED4[8])^^),Ofs(PPointer2(@MAP.Pad6ED4[8])^^));
    3:HAUS.Proc9_077A;
    4:GELD.Proc14_2BB4(Seg(MAP.G6F04^),Ofs(MAP.G6F04^));
    5:UEBERMAP.Proc23_3F7F(UEBERMAP.POver23(MAP.G723A)^);
    6:Proc2_2B60;
    7:Proc2_2B60;
    8:Proc2_2B60;
    9:Proc2_2B60;
    10:Proc2_2B60;
    11:Proc2_2B60;
    12:Proc2_2B60;
    13:Proc2_2B60;
    14:Proc2_2B60;
    15:Proc2_2B60;
    16:Proc2_2B60;
    17:begin Proc2_2B60;
MAP.G634C:=0;
end;
    18:Proc2_2B60;
    19:Proc2_2B60;
    20:Proc2_2B60;
    21:begin TForm(PPointer2(@MAP.Pad65C0)^).Hide;
Proc2_2B60;
end;
    22:begin Proc2_2AC7(22);
MAP.W6056:=22;
end;
   end;
  end
  else
  begin
   Proc2_2AC7(ShortInt(MAP.B5FBE));
   if (ShortInt(MAP.B5FBE)>=6)and(ShortInt(MAP.B5FBE)<=22)then Proc2_2BE1(MAP.W6056);
   case ShortInt(MAP.B5FBE)of
    0:TForm(PPointer2(@MAP.Pad6600)^).Show;
    1:begin MAP.G71F2[17]:=Pointer(HIGHSCOR.TPauseform.Create(Application));
HIGHSCOR.Proc8_3A45(Seg(MAP.G71F2[17]^),Ofs(MAP.G71F2[17]^));
end;
    2:begin PPointer2(@MAP.Pad6ED4[8])^:=Pointer(OPTION.TOptionenform.Create(Application));
OPTION.Proc12_0789(Seg(PPointer2(@MAP.Pad6ED4[8])^^),Ofs(PPointer2(@MAP.Pad6ED4[8])^^));
end;
    3:begin MAP.B662E:=0;
HAUS.Proc9_12E9(MAP.W6638);
end;
    4:GELD.Proc14_2B11(0,GELD.PRec300(MAP.G6F04)^);
    5:UEBERMAP.Proc23_4079(@UEBERMAP.POver23(MAP.G723A)^);
    6:MAP.W6056:=6;
    7:MAP.W6056:=7;
    8:MAP.W6056:=8;
    9:begin MAP.W6056:=9;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    10:begin MAP.W6056:=10;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    11:begin MAP.W6056:=11;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    12:begin MAP.W6056:=12;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    13:begin MAP.W6056:=13;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    14:begin MAP.W6056:=14;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    15:begin MAP.W6056:=15;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    16:begin MAP.W6056:=16;
MAP.G6344:=MAP.W605A;
MAP.G6346:=MAP.W605C;
PWordPair2(@MAP.P6348)^.Lo:=MAP.W605A;
PWordPair2(@MAP.P6348)^.Hi:=MAP.W605C;
PWord2(@MAP.Pad6058)^:=1;
end;
    17:begin MAP.W6056:=17;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    18:begin MAP.W6056:=18;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    19:begin MAP.W6056:=19;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    20:begin MAP.W6056:=20;
BAUFEN.Proc3_2B01(Seg(MAP.P6516^),Ofs(MAP.P6516^));
end;
    21:begin MAP.W6056:=21;
TForm(PPointer2(@MAP.Pad65C0)^).Show;
end;
    22:MAP.W6056:=22;
   end;
  end;
 end;
end;

{ ADDRESS: MAIN 0x00022fa9 }
procedure Proc2_2FA9;
var
  I: ShortInt;
begin
  for I := 0 to $17 do MAP.Pad651A[I] := 0;
  MAP.Pad651A[$16] := 1;
end;

{ ADDRESS: MAIN 0x00022fce }
procedure Proc2_2FCE(var A0: file);
begin
  {$I-}
  BlockWrite(A0, MAP.Pad651A, $18);
  {$I+}
end;

{ ADDRESS: MAIN 0x00022fea }
procedure Proc2_2FEA(var A0: file);
begin
  {$I-}
  BlockRead(A0, MAP.Pad651A, $18);
  {$I+}
end;

{ ADDRESS: MAIN 0x00023006 }
procedure Proc2_3006(A0: Word; A1, A2, A3, A4: LongInt; A5, A6: Word);
type
  TRecord2 = packed record
    State: LongInt;
    Pad04: array[0..15] of Byte;
    Value14: LongInt;
    Pad18: array[0..19] of Byte;
    Value2C, Value30: LongInt;
  end;
  TRecordTable2 = array[0..40] of TRecord2;
  PRecordTable2 = ^TRecordTable2;
  PPointer2 = ^Pointer;
  PLong2 = ^LongInt;
begin
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].State := $3FFFC;
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].Value14 := A3;
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].Value2C := A1;
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[ShortInt(A0)].Value30 := PLong2(@A6)^;
end;

{ ADDRESS: MAIN 0x00023084 }
procedure Proc2_3084;
type
 PPointer2 = ^Pointer;PLong2 = ^LongInt;PInteger2 = ^Integer;
 TPair2 = packed record Lo , Hi:Word;end;
 TEvent2 = packed record
  Token , StartTime , EndTime , State , Limit:LongInt;
  Data , Msg1 , Msg2 , Unknown20:TPair2;
  Sound:Byte;Pad25:array[0..2]of Byte;Kind , Unknown2A , W2C , Unknown2E:Word;
  Position:TPair2;
 end;
 TEvents2 = array[0..40]of TEvent2;PEvents2 = ^TEvents2;
var I:ShortInt;P:TPair2;
begin
 Inc(PLong2(@MAP.G653A)^);
 for I := 0 to 40 do
  if PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State = 0 then
  begin
   if (PEvents2(PPointer2(@MAP.Pad6536)^)^[I].StartTime <= PLong2(@MAP.G653A)^) and
      (PEvents2(PPointer2(@MAP.Pad6536)^)^[I].EndTime >= PLong2(@MAP.G653A)^)then
    if THINTERG.Proc0_3D9E(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Token) = True then
    begin
     PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Token := 0;
     PLong2(@P)^ := PLong2(@MAP.W5530)^;
     case PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Kind of
      0:begin
       HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].W2C , 0 , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo ,
   0 , 0 , P.Hi , P.Lo , 0);
       AUKTION.Proc5_08AC(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo);
      end;
      1:begin
       HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].W2C , 0 , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo ,
   0 , 0 , P.Hi , P.Lo , 0);
       PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State := 1;
      end;
      2:if DataVal.D0054[$11] <> 0 then
       begin
        PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State := 1;
        case PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo of
         $2B:begin
          DataVal.D0086[0] := 1;
          SOUND.Proc20_0B49;
          DATWIN.Proc4_04B0(MAP.P6532);
         end;
         6:begin
          DataVal.D0086[1] := 1;
          SOUND.Proc20_0D09;
          PInteger2(@MAP.Pad653E[2])^ := TForm(MAP.P6532).Left;
          PInteger2(@MAP.Pad653E[4])^ := TForm(MAP.P6532).Top;
         end;
         5:begin
          DataVal.D0086[2] := 1;
          SOUND.Proc20_074D(Seg(P) , Ofs(P));
         end;
        end;
        HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].W2C , 0 , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo ,
   0 , 0 , P.Hi , P.Lo , 0);
       end;
      3:begin
       P := PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Position;
       HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].W2C , 0 , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo ,
   0 , 0 , P.Hi , P.Lo , 0);
       PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State := 1;
      end;
      4:begin
       HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].W2C , 0 , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo ,
   0 , 0 , P.Hi , P.Lo , 0);
      end;
      5:begin
       P := PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Position;
       HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].W2C , 0 , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo ,
   0 , 0 , P.Hi , P.Lo , 1);
       PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State := 1;
      end;
      6:begin
       HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo , 0 , 0 , 0 , 0 , 
   0 , 0 , P.Hi , P.Lo , 0);
       SOUND.Proc20_0691(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Sound , 0);
      end;
     end;
    end;
  end
  else
  begin
   Inc(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State);
   if PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State = PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Limit then
    case PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Kind of
     1:begin
      HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg2.Lo , 0 , 0 , 0 , 0 , 
   0 , 0 , MAP.W5532 , MAP.W5530 , 0);
      AUKTION.Proc5_08AC(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg2.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg2.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo);
     end;
     2:if(DataVal.D0086[0] <> 0) or(DataVal.D0086[1] <> 0) or(DataVal.D0086[2] <> 0)then
      begin
       HAUS.Proc9_0A54(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg2.Lo , 0 , 0 , 0 , 0 , 
   0 , 0 , MAP.W5532 , MAP.W5530 , 0);
       case PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo of
        $2B:begin
         DataVal.D0086[0] := 0;
         SOUND.Proc20_0CCE;
         DATWIN.Proc4_04B0(MAP.P6532);
        end;
        6:begin
         DataVal.D0086[1] := 0;
         SOUND.Proc20_0DDC;
         TForm(MAP.P6532).Left := PInteger2(@MAP.Pad653E[2])^;
         TForm(MAP.P6532).Top := PInteger2(@MAP.Pad653E[4])^;
         TForm(MAP.G6628).Top := Integer(MAP.W664C);
         TForm(MAP.G6628).Left := Integer(MAP.W664A);
        end;
        5:begin
         DataVal.D0086[2] := 0;
         SOUND.Proc20_0915;
        end;
       end;
      end;
     3:begin
      AUKTION.Proc5_08AC(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo);
      PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State := 0;
     end;
     5:begin
      AUKTION.Proc5_08AC(PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Hi ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Msg1.Lo ,
   PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Hi , PEvents2(PPointer2(@MAP.Pad6536)^)^[I].Data.Lo);
      PEvents2(PPointer2(@MAP.Pad6536)^)^[I].State := 0;
     end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000236f8 }
procedure Proc2_36F8;
type
 TRecord2=packed record Values:array[0..12]of LongInt;end;
 TRecordTable2=array[0..40]of TRecord2;
 PRecordTable2=^TRecordTable2;
 PPointer2=^Pointer;
var F:Text;I:ShortInt;S:string;
begin
 {$I-}
 AssignFile(F,A0);
 Reset(F);
 for I:=0 to 40 do
 begin
  if not Eof(F) then ReadLn(F,S) else Halt(0);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[0]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[1]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[2]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[3]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[4]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[5]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[6]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[7]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[8]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[9]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[10]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[11]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
 end;
 CloseFile(F);
 {$I+}
end;

{ ADDRESS: MAIN 0x00023ab4 }
procedure Proc2_3AB4;
type
 TRecord2=packed record Values:array[0..12]of LongInt;end;
 TRecordTable2=array[0..40]of TRecord2;
 PRecordTable2=^TRecordTable2;
 PPointer2=^Pointer;
 PString2=^string;
var F:Text;I:ShortInt;S:string;
begin
 {$I-}
 MAP.G653A:=nil;
 GetMem(PPointer2(@MAP.Pad6536)^,$854);
 AssignFile(F,PString2(@MAP.G4DE2)^+'ereignis.dat');
 Reset(F);
 for I:=0 to 40 do
 begin
  if not Eof(F) then ReadLn(F,S) else Halt(0);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[0]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[1]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[2]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[3]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[4]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[5]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[6]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[7]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[8]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[9]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[10]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
  PRecordTable2(PPointer2(@MAP.Pad6536)^)^[I].Values[11]:=StrToInt(Copy(S,1,10));
  Delete(S,1,10);
 end;
 CloseFile(F);
 {$I+}
end;

{ ADDRESS: MAIN 0x00023e75 }
procedure Proc2_3E75;
type
  PPointer2 = ^Pointer;
begin
  FreeMem(PPointer2(@MAP.Pad6536)^, $854);
end;

{ ADDRESS: MAIN 0x00023e8a }
procedure Proc2_3E8A(var A0: file);
type
  PPointer2 = ^Pointer;
begin
  {$I-}
  BlockRead(A0, PPointer2(@MAP.Pad6536)^^, $854);
  BlockRead(A0, MAP.G653A, 4);
  BlockRead(A0, MAP.Pad653E[0], 2);
  BlockRead(A0, MAP.Pad653E[2], 4);
  {$I+}
end;

{ ADDRESS: MAIN 0x00023ee7 }
procedure Proc2_3EE7(var A0: file);
type
  PPointer2 = ^Pointer;
begin
  {$I-}
  BlockWrite(A0, PPointer2(@MAP.Pad6536)^^, $854);
  BlockWrite(A0, MAP.G653A, 4);
  BlockWrite(A0, MAP.Pad653E[0], 2);
  BlockWrite(A0, MAP.Pad653E[2], 4);
  {$I+}
end;

procedure Refresh2_2;
begin
  Stub2E9F;
  Stub2CB6;
end;

procedure Stub2B5A;
begin
end;

procedure Stub2CB6;
begin
end;

procedure Stub2E9F;
begin
end;

procedure StubFFFF74;
begin
end;
{ Synthetic CallersInit2 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
