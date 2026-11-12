unit MENU;
{ Reconstructed scaffold, holiday.exe code segment 16 (15517 bytes).
  This is form unit for Tumenuform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form Tumenuform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  TDisp16 = packed record
    Pad0: array[0..7] of Byte;
    Action: procedure(Data:Pointer);
    Paint: procedure(Control,Data:Pointer);
    Pad10: array[0..3]of Byte;
    Update: procedure(Control,Data:Pointer);
    Pad18: array[0..3]of Byte;
    Press: function(A0, A1: Word; A2, A3: Pointer): Boolean;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PDisp16 = ^TDisp16;
  TItem16 = packed record
    Pad: array[0..8] of Byte;
    Disp: Word;
    Rest: array[0..266] of Byte;
  end;
  PItem16 = ^TItem16;
  TThing16 = packed record
    Pad: array[0..1] of Byte;
  end;
  PThing16 = ^TThing16;
  TScrollState16=packed record
    Pad0:array[0..$23]of Byte;
    Value24:LongInt;
    Value28:LongInt;
    Value2C:LongInt;
    Pad30:array[0..13]of Byte;
  end;
  TOuter16 = packed record
    Pad0:array[0..$21]of Byte;
    Width,Height:Integer;
    Pad26:array[0..$155]of Byte;
    F17C: PThing16;
    Bitmaps:array[0..14]of Graphics.TBitmap;
    Items: array[0..4] of TItem16;
    B72A: Byte;
    Pad72B: array[0..7] of Byte;
    W733: Word;
    B735: Byte;
    Bitmap736:Graphics.TBitmap;
    Obj73A:TScrollState16;
  end;
  POuter16 = ^TOuter16;
  { Call view only: no instance or VMT of this type is constructed. }
  TWidgetCalls16=object
    F0,F1,F2,F3,F4,F5,F6,F7,F8:Byte;
    procedure Slot1;virtual;
    procedure Slot2(Control:Pointer);virtual;
    procedure Slot3(Control,Bitmap:Pointer);virtual;
    procedure Slot4(Control:Pointer);virtual;
    procedure Slot5(Control,Bitmap:Pointer);virtual;
    function Slot6(X,Y:Integer;Control:Pointer):Boolean;virtual;
    function Slot7(X,Y:Integer;Control:Pointer):Boolean;virtual;
  end;
  PWidgetCalls16=^TWidgetCalls16;

procedure Proc16_0123;
procedure Proc16_014C(A0, A1: Word);
procedure Proc16_017F(A0, A1: Word);
procedure Proc16_01B2(A0, A1: Word);
procedure Proc16_0235(A0, A1: Word);
procedure Proc16_02BC(A0, A1: Word);
procedure Proc16_02D9(A0:Word);
procedure Proc16_0BE9(A0, A1: Word);
procedure Proc16_0E8B(A0:Pointer);
procedure Far56CE(A0: Pointer);
procedure Proc16_0E92(A0: Pointer);
procedure Proc16_0EA8(var A0:TOuter16);
procedure Proc16_1141(A0:Pointer);
procedure Proc16_145F(var A0:TOuter16);
procedure Proc16_1B24(A0: Pointer);
function Far15F7(A0, A1: Word; A2, A3: Pointer): Boolean;
procedure Far22C6(var A0);
procedure Far17E1(A0: Word; A1: Pointer);
procedure Far3199(A0, A1: Byte);
function Proc16_2831(A0,A1:Word):Boolean;
function Proc16_29D8(A0, A1: Word): Boolean;
function Proc16_2A82(A0, A1: Word): Boolean;
procedure Proc16_2B0C(A0, A1: Word);
procedure Proc16_302A(A0, A1: Word);
procedure Proc16_3195;
procedure Proc16_31ED;
function Proc16_3216(Owner,SX,SY,EX,EY:Byte; var LastX,LastY:Byte;var NewCount:LongInt):Boolean;
procedure Proc16_3C3C(var A0: File);
procedure Proc16_3C6D(var A0: File);


type
  Tumenuform = class(TForm)
    bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..1527] of Byte;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

uses THINTERG, TDUMMYFO, DATEN, BAUFEN, DATWIN, GFX, SEG15, SOUND, MAP, SEG24, WinTypes, WinProcs,
  DataVal;

procedure TWidgetCalls16.Slot1;
begin
end;

procedure TWidgetCalls16.Slot2(Control:Pointer);
begin
end;

procedure TWidgetCalls16.Slot3(Control,Bitmap:Pointer);
begin
end;

procedure TWidgetCalls16.Slot4(Control:Pointer);
begin
end;

procedure TWidgetCalls16.Slot5(Control,Bitmap:Pointer);
begin
end;

function TWidgetCalls16.Slot6(X,Y:Integer;Control:Pointer):Boolean;
begin
  Slot6:=False;
end;

function TWidgetCalls16.Slot7(X,Y:Integer;Control:Pointer):Boolean;
begin
  Slot7:=False;
end;

{ ADDRESS: MAIN 0x00100123 }
procedure Proc16_0123;
type
  TMenuState16 = packed record
    Pad: array[0..$28] of Byte;
    F29: Byte;
    Pad2A: array[$2A..$17B] of Byte;
    F17C: TControl;
  end;
  PMenuState16 = ^TMenuState16;
var
  State: PMenuState16 absolute G6FB4;
begin
  if State^.F29 <> 0 then
  begin
    Proc16_02D9(G6FB8);
    State^.F17C.Refresh;
  end;
end;

{ ADDRESS: MAIN 0x0010014c }
procedure Proc16_014C(A0, A1: Word);
{ shortcut: legacy three-Word callee needs a with slot; revisit its pointer API. }
type
  TEntry16 = packed record
    LowWord, HighWord: Word;
  end;
  TEntries16 = array[0..0] of TEntry16;
  PEntries16 = ^TEntries16;
var
  Index: Integer absolute G6FBE;
  Limit: Integer absolute G6FC4;
  Entries: PEntries16 absolute G6FC0;
begin
  if Index <= Limit then
  begin
    with Entries^[Index] do
      Proc2_1931(HighWord, LowWord, 1);
    Proc16_02D9(G6FB8);
  end;
end;


{ ADDRESS: MAIN 0x0010017f }
procedure Proc16_017F(A0, A1: Word);
{ shortcut: legacy Word pair reloads the receiver; revisit DATWIN pointer typing. }
type
  PEntry16 = ^TEntry16;
  TEntry16 = packed record
    Pad0: array[0..2]of Byte;
    X3, Y5: Integer;
  end;
  TEntries16 = array[0..0]of PEntry16;
  PEntries16 = ^TEntries16;
var
  Index: Integer absolute G6FBE;
  Limit: Integer absolute G6FC4;
  Entries: PEntries16 absolute G6FC0;
begin
  if Index <= Limit then
    with Entries^[Index]^ do
      Proc4_0787(X3, Y5, Seg(P6532^), Ofs(P6532^));
end;

{ ADDRESS: MAIN 0x001001b2 }
procedure Proc16_01B2;
type
  TEntry16 = packed record
    Pad: array[0..$11] of Byte;
    Value12, Value16: LongInt;
  end;
  PEntry16 = ^TEntry16;
  TEntries16 = array[0..0] of PEntry16;
  PEntries16 = ^TEntries16;
var
  Index: Integer absolute G6FBE;
  Limit: Integer absolute G6FC4;
  Entries: PEntries16 absolute G6FC0;
begin
  if Index <= Limit then
  begin
    case G6FB8 of
      0, 1:
        with Entries^[Index]^ do
          Value12 := Proc2_1E05(Value12);
    else
      with Entries^[Index]^ do
        Value16 := Proc2_1C86(Value16);
    end;
    Proc16_02D9(G6FB8);
  end;
end;

{ ADDRESS: MAIN 0x00100235 }
procedure Proc16_0235(A0, A1: Word);
type
  TEntry16 = packed record
    K0: Byte;
    Pad1: array[$1..$11]of Byte;
    F12, F16: LongInt;
  end;
  PEntry16 = ^TEntry16;
  TEntries16 = array[0..0]of PEntry16;
  PEntries16 = ^TEntries16;
  TAdjust16 = function(N:LongInt;K:Byte):LongInt;
  TBridge16 = packed record
    case Boolean of
      False: (Address:Pointer);
      True: (Read:TAdjust16);
  end;
var
  Saved: PEntry16;
  Bridge: TBridge16;
  Index: Integer absolute G6FBE;
  Limit: Integer absolute G6FC4;
  Entries: PEntries16 absolute G6FC0;
begin
  Bridge.Address := @Proc2_1AE2;
  if Index <= Limit then
  begin
    case G6FB8 of
      0,1:
        begin
          Saved := Entries^[Index];
          Saved^.F12 := Proc2_1D62(Saved^.F12);
        end;
    else
      Saved := Entries^[Index];
      Saved^.F16 := Bridge.Read(Saved^.F16, Saved^.K0);
    end;
    Proc16_02D9(G6FB8);
  end;
end;

{ ADDRESS: MAIN 0x001002bc }
procedure Proc16_02BC(A0, A1: Word);
type
  PByte16 = ^Byte;
var
  Menu: Pointer absolute G6FB4;
begin
  Proc16_0E92(@PByte16(Menu)^);
  Proc16_1B24(@PByte16(Menu)^);
end;

{ ADDRESS: MAIN 0x001002d9 }
procedure Proc16_02D9(A0:Word);
type
  PNode16=^TNode16;
  TNode16=packed record
    Kind:Byte;
    Pad1:array[0..1]of Byte;
    X,Y:Integer;
    State:Byte;
    Next:PNode16;
    PadC:array[0..3]of Byte;
    Value10:Integer;
    Cost12:LongInt;
  end;
  TNodeB16=packed record
    Kind:Byte;
    Pad1:array[0..1]of Byte;
    X,Y:Integer;
    State:Byte;
    Next:PNode16;
    PadC:array[$C..$14]of Byte;
    Percent15:Byte;
    Cost16:LongInt;
  end;
  PNodeB16=^TNodeB16;
  TKind16=packed record
    Pad0:array[0..5]of Byte;
    Weight:Integer;
    Pad8:array[0..1]of Byte;
    Category:Word;
    PadC:array[$C..$13]of Byte;
  end;
  TKinds16=array[0..0]of TKind16;
  PKinds16=^TKinds16;
  TFactor16=packed record
    Pad0:array[0..3]of Byte;
    Value:LongInt;
    Pad8:array[8..15]of Byte;
  end;
  TFactors16=array[0..0]of TFactor16;
  PFactors16=^TFactors16;
  TNames16=array[0..0]of String[255];
  PNames16=^TNames16;
  TEntries16=array[0..0]of Pointer;
  PEntries16=^TEntries16;
  TMoney16=function(Value:LongInt):String;
  TMoneyView16=record
    case Boolean of
      False:(Address:Pointer);
      True:(Invoke:TMoney16);
  end;
const
  Colors:array[Boolean]of Word=(9,7);
  Number:TMoneyView16=(Address:@GFX.Proc6_11A0);
  Money:TMoneyView16=(Address:@GFX.Proc6_13DA);
var
  Unused:Integer;
  A,B:PNode16;
  Count,Index:Integer;
  Menu:POuter16 absolute G6FB4;
  Mode:Word absolute G6FB8;
  Selected:Integer absolute G6FBE;
  Entries:PEntries16 absolute G6FC0;
  Last:Integer absolute G6FC4;
  RootA:PNode16 absolute W6F10;
  RootB:PNode16 absolute W6F14;
begin
  Unused:=0;
  BitBlt(TImage(Menu^.F17C).Canvas.Handle,0,47,290,201,
    Menu^.Bitmap736.Canvas.Handle,0,47,$00CC0020);
  BitBlt(TImage(Menu^.F17C).Canvas.Handle,200,265,67,16,
    Menu^.Bitmap736.Canvas.Handle,200,67,$00CC0020);
  case Mode of
    0,1:begin
      A:=RootA;
      Count:=0;
      while A<>nil do
      begin
        with A^ do
          if (Count<=500) and (G5514^[X,Y]=1) and
            (PKinds16(G7372)^[Kind].Category=Mode) then
          begin
            Entries^[Count]:=A;
            Inc(Count);
          end;
        A:=A^.Next;
      end;
    end;
  else
    B:=RootB;
    Count:=0;
    while B<>nil do
    begin
      with B^ do
        if (Count<=500) and (G5514^[X,Y]=1) and
          (PKinds16(G7372)^[Kind].Category=Mode) then
        begin
          Entries^[Count]:=B;
          Inc(Count);
        end;
      B:=B^.Next;
    end;
  end;
  Last:=Count-1;
  Menu^.Obj73A.Value28:=Proc6_0F19(0,LongInt(Last-11));
  PWidgetCalls16(@Menu^.Obj73A)^.Slot4(Menu^.F17C);
  for Count:=0 to 11 do
  begin
    Index:=Count+Menu^.Obj73A.Value2C;
    if Index<=Last then
      case Mode of
        0,1:with PNode16(Entries^[Index])^ do
        begin
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],8,Count*16+48,100,0,0,
            PNames16(G7366)^[Kind]);
          BitBlt(TImage(Menu^.F17C).Canvas.Handle,108,Count*16+47,32,16,
            Menu^.Bitmaps[14].Canvas.Handle,
            (9-(((LongInt(Value10)*100 div PKinds16(G7372)^[Kind].Weight)-1) div 10))*32,0,$00CC0020);
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],108,Count*16+48,32,0,1,
            IntToStr(LongInt(Value10)*100 div PKinds16(G7372)^[Kind].Weight));
          BitBlt(TImage(Menu^.F17C).Canvas.Handle,180,Count*16+47,32,16,
            Menu^.Bitmaps[14].Canvas.Handle,
            (9-(((LongInt(State)*100 div 127)-1) div 10))*32,0,$00CC0020);
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],180,Count*16+48,32,0,1,
            IntToStr(LongInt(State)*100 div 127));
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],190,Count*16+48,100,0,2,
            Number.Invoke(LongInt(Value10)*Cost12-PFactors16(G736E)^[Kind].Value));
        end;
      else
        with PNodeB16(Entries^[Index])^ do
        begin
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],8,Count*16+48,100,0,0,
            PNames16(G7366)^[Kind]);
          BitBlt(TImage(Menu^.F17C).Canvas.Handle,108,Count*16+47,32,16,
            Menu^.Bitmaps[14].Canvas.Handle,
            (9-((Integer(Percent15)-1) div 10))*32,0,$00CC0020);
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],108,Count*16+48,32,0,1,
            IntToStr(LongInt(Percent15)));
          BitBlt(TImage(Menu^.F17C).Canvas.Handle,180,Count*16+47,32,16,
            Menu^.Bitmaps[14].Canvas.Handle,
            (9-(((LongInt(State)*100 div 127)-1) div 10))*32,0,$00CC0020);
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],180,Count*16+48,32,0,1,
            IntToStr(LongInt(State)*100 div 127));
          Proc6_23D3(Menu^.F17C,Colors[Index=Selected],190,Count*16+48,100,0,2,
            Number.Invoke(LongInt(Percent15)*Cost16 div 100-PFactors16(G736E)^[Kind].Value));
        end;
      end;
  end;
  if Selected<=Last then
    case Mode of
      0,1:with PNode16(Entries^[Selected])^ do
        Proc6_23D3(Menu^.F17C,9,200,265,67,0,1,Number.Invoke(Cost12 div 4));
    else
      with PNodeB16(Entries^[Selected])^ do
        Proc6_23D3(Menu^.F17C,9,200,265,67,0,1,
          Money.Invoke(((Cost16*100) div 30) div PKinds16(G7372)^[Kind].Weight));
    end;
end;


{ ADDRESS: MAIN 0x00100be9 }
procedure Proc16_0BE9;
begin
  Proc16_02D9(G6FB8);
end;

{$F-}
{ ADDRESS: MAIN 0x00100bfb }
procedure Proc16_0BFB(A0: Integer);
type
  TMenu16 = packed record
    Pad0: array[0..$17B]of Byte;
    Image: TImage;
    Pad180: array[0..$5B5]of Byte;
    Bitmap: Graphics.TBitmap;
    Pad73A: array[0..$2B]of Byte;
    ScrollValue: LongInt;
  end;
  PMenu16 = ^TMenu16;
  TBitmaps16 = packed record
    Pad: array[0..$21]of Byte;
    Bitmap6006,Bitmap600A:Graphics.TBitmap;
  end;
  TTexts16 = array[0..10]of String[255];
  PTexts16 = ^TTexts16;
  TPlayer16 = packed record
    Pad: array[0..3]of Byte;
    Name: PString;
  end;
  TName16 = function(I:Byte):String;
  TNameBridge16 = packed record
    case Boolean of
      False:(Address:Pointer);
      True:(Read:TName16);
  end;
var
  I: Integer;
  SourceDC: Word;
  Name: TNameBridge16;
  Menu: PMenu16 absolute G6FB4;
  Bitmaps: TBitmaps16 absolute Pad5FE4;
  Texts: PTexts16 absolute Pad1826;
  Player: TPlayer16 absolute Pad734E;
begin
  Name.Address := @Proc6_0465;
  SourceDC := Bitmaps.Bitmap600A.Canvas.Handle;
  for I := 0 to 10 do
    if I < 7 then
      BitBlt(Menu^.Image.Canvas.Handle,I*25+8,286,25,25,
        SourceDC,I*25+264,0,$00CC0020)
    else
      BitBlt(Menu^.Image.Canvas.Handle,I*25+8,286,25,25,
        SourceDC,(I+1)*25+264,0,$00CC0020);
  SourceDC := Bitmaps.Bitmap6006.Canvas.Handle;
  BitBlt(Menu^.Image.Canvas.Handle,184,249,99,16,
    Menu^.Bitmap.Canvas.Handle,184,249,$00CC0020);
  case A0 of
    0,1: begin
           Proc6_23D3(Menu^.Image,9,180,249,103,0,1,
             Texts^[6]+'_'+Texts^[7]);
         end;
  else
    Proc6_23D3(Menu^.Image,9,180,249,103,0,1,
      Name.Read(Byte(A0))+'_'+Player.Name^);
  end;
  if A0 < 7 then
  begin
    BitBlt(Menu^.Image.Canvas.Handle,A0*25+8,286,25,25,
      SourceDC,A0*25+264,0,$00CC0020);
    Menu^.ScrollValue := 0;
    Proc16_02D9(A0);
  end
  else
  begin
    BitBlt(Menu^.Image.Canvas.Handle,(A0-1)*25+8,286,25,25,
      SourceDC,A0*25+264,0,$00CC0020);
    Menu^.ScrollValue := 0;
    Proc16_02D9(A0);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00100e8b }
procedure Proc16_0E8B(A0:Pointer);
begin
end;

procedure Far56CE(A0: Pointer);
begin
end;

{ ADDRESS: MAIN 0x00100e92 }
procedure Proc16_0E92(A0: Pointer);
begin
  TForm(A0).Hide;
end;

{ ADDRESS: MAIN 0x00100ea8 }
procedure Proc16_0EA8(var A0:TOuter16);
type
  TTexts16=array[0..10]of String[255];
  PTexts16=^TTexts16;
  TPlayer16=packed record
    Pad:array[0..3]of Byte;
    Name:^String;
  end;
var
  Texts:PTexts16 absolute Pad1826;
  Player:TPlayer16 absolute Pad734E;
  Mode:Word absolute G6FB8;
  Menu:Pointer absolute G6FB4;
begin
  Proc16_145F(A0);
  TForm(@A0).Top:=(Integer(W54FE)-A0.Height) div 2;
  TForm(@A0).Left:=(Integer(W54FC)-A0.Width) div 2;
  TImage(A0.F17C).Canvas.Draw(0,0,A0.Bitmap736);
  PWidgetCalls16(@A0.Obj73A)^.Slot2(A0.F17C);
  PWidgetCalls16(@A0.Items[0])^.Slot2(A0.F17C);
  PWidgetCalls16(@A0.Items[1])^.Slot2(A0.F17C);
  PWidgetCalls16(@A0.Items[2])^.Slot2(A0.F17C);
  PWidgetCalls16(@A0.Items[3])^.Slot2(A0.F17C);
  PWidgetCalls16(@A0.Items[4])^.Slot2(A0.F17C);
  Proc16_0BFB(Mode);
  Proc6_23D3(A0.F17C,1,16,1,320,0,1,Texts^[0]);
  Proc6_23D3(A0.F17C,9,8,32,100,0,0,Texts^[1]);
  Proc6_23D3(A0.F17C,9,80,32,70,0,0,Texts^[2]+'_%');
  Proc6_23D3(A0.F17C,9,170,32,60,0,0,Texts^[3]+'_%');
  Proc6_23D3(A0.F17C,9,205,32,100,0,2,Texts^[4]+'_'+Player.Name^);
  Proc6_23D3(A0.F17C,9,180,249,103,0,1,Texts^[6]+'_'+Texts^[7]);
  Proc16_02D9(Mode);
  TControl(A0.F17C).Refresh;
  TForm(Menu).Show;
end;

{ ADDRESS: MAIN 0x00101141 }
procedure Proc16_1141(A0:Pointer);
type
  TTexts16=array[0..10]of String[255];
  PTexts16=^TTexts16;
var
  F:Text;
  S:String[255];
  FilePath:String[22] absolute AuktionTxt;
  Texts:PTexts16 absolute Pad1826;
{$I-}
begin
  Assign(F,FilePath+'umenu.txt');
  Reset(F);
  ReadLn(F,S);
  Texts^[0]:=S;
  ReadLn(F,S);
  Texts^[1]:=S;
  ReadLn(F,S);
  Texts^[2]:=S;
  ReadLn(F,S);
  Texts^[3]:=S;
  ReadLn(F,S);
  Texts^[4]:=S;
  ReadLn(F,S);
  Texts^[5]:=S;
  ReadLn(F,S);
  Texts^[6]:=S;
  ReadLn(F,S);
  Texts^[7]:=S;
  ReadLn(F,S);
  Texts^[8]:=S;
  ReadLn(F,S);
  Texts^[9]:=S;
  ReadLn(F,S);
  Texts^[10]:=S;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0010145f }
procedure Proc16_145F(var A0:TOuter16);
type
  TTexts16=array[0..10]of String[255];
  PTexts16=^TTexts16;
  TMethodRow16=packed record
    Size,NegativeSize,Reserved4,Reserved6:Word;
    Methods:array[0..6]of Pointer;
  end;
  TScrollRow16=packed record
    Size,NegativeSize,Reserved4,Reserved6:Word;
    Methods:array[0..7]of Pointer;
  end;
  TScrollInit16=procedure(B0,B1,B2,B3,B4,B5:Pointer;
    Left,Top,Height,Width:Integer;Vmt:Word;Self:Pointer);
  TButtonInit16=procedure(B0,B1:Pointer;Title:String;Font:Word;
    Left,Top,Height,Width:Integer;Vmt:Word;Self:Pointer);
  TScrollBridge16=packed record
    case Boolean of
      False:(Address:Pointer);
      True:(Invoke:TScrollInit16);
  end;
  TButtonBridge16=packed record
    case Boolean of
      False:(Address:Pointer);
      True:(Invoke:TButtonInit16);
  end;
const
  ScrollInit:TScrollBridge16=(Address:@SEG24.Proc24_09EB);
  ButtonInit:TButtonBridge16=(Address:@SEG24.Proc24_083B);
  ScrollMethods:TScrollRow16=(Size:SizeOf(TScrollState16);NegativeSize:$10000-SizeOf(TScrollState16);
    Reserved4:0;Reserved6:0;
    Methods:(@Proc16_0BE9,@SEG24.Proc24_00BA,@SEG24.Proc24_00E4,
      @SEG24.Proc24_0AEC,@SEG24.Proc24_011D,@DATEN.Proc2_17F0,
      @DATEN.Proc2_1808,@DATEN.Proc2_1820));
  ButtonMethods0:TMethodRow16=(Size:SizeOf(TItem16);NegativeSize:$10000-SizeOf(TItem16);
    Reserved4:0;Reserved6:0;
    Methods:(@Proc16_014C,@SEG24.Proc24_00BA,@SEG24.Proc24_00E4,
      @DATEN.Proc2_1432,@SEG24.Proc24_011D,@DATEN.Proc2_14C1,
      @DATEN.Proc2_14F7));
  ButtonMethods1:TMethodRow16=(Size:SizeOf(TItem16);NegativeSize:$10000-SizeOf(TItem16);
    Reserved4:0;Reserved6:0;
    Methods:(@Proc16_017F,@SEG24.Proc24_00BA,@SEG24.Proc24_00E4,
      @DATEN.Proc2_1432,@SEG24.Proc24_011D,@DATEN.Proc2_14C1,
      @DATEN.Proc2_14F7));
  ButtonMethods2:TMethodRow16=(Size:SizeOf(TItem16);NegativeSize:$10000-SizeOf(TItem16);
    Reserved4:0;Reserved6:0;
    Methods:(@Proc16_01B2,@SEG24.Proc24_00BA,@SEG24.Proc24_00E4,
      @DATEN.Proc2_1432,@SEG24.Proc24_011D,@DATEN.Proc2_14C1,
      @DATEN.Proc2_14F7));
  ButtonMethods3:TMethodRow16=(Size:SizeOf(TItem16);NegativeSize:$10000-SizeOf(TItem16);
    Reserved4:0;Reserved6:0;
    Methods:(@Proc16_0235,@SEG24.Proc24_00BA,@SEG24.Proc24_00E4,
      @DATEN.Proc2_1432,@SEG24.Proc24_011D,@DATEN.Proc2_14C1,
      @DATEN.Proc2_14F7));
  ButtonMethods4:TMethodRow16=(Size:SizeOf(TItem16);NegativeSize:$10000-SizeOf(TItem16);
    Reserved4:0;Reserved6:0;
    Methods:(@Proc16_02BC,@SEG24.Proc24_00BA,@SEG24.Proc24_00E4,
      @DATEN.Proc2_1432,@SEG24.Proc24_011D,@DATEN.Proc2_14C1,
      @DATEN.Proc2_14F7));
var
  Texts:PTexts16 absolute Pad1826;
  Entries:Pointer absolute G6FC0;
  Mode:Integer absolute G6FB8;
  Selection:Integer absolute G6FBE;
begin
  Mode:=0;
  Selection:=0;
  GetMem(Texts,$B00);
  GetMem(Entries,$7D4);
  Proc16_1141(@A0);
  A0.Bitmaps[0]:=Graphics.TBitmap.Create;
  A0.Bitmaps[1]:=Graphics.TBitmap.Create;
  A0.Bitmaps[2]:=Graphics.TBitmap.Create;
  A0.Bitmaps[3]:=Graphics.TBitmap.Create;
  A0.Bitmaps[4]:=Graphics.TBitmap.Create;
  A0.Bitmaps[5]:=Graphics.TBitmap.Create;
  A0.Bitmaps[6]:=Graphics.TBitmap.Create;
  A0.Bitmaps[7]:=Graphics.TBitmap.Create;
  A0.Bitmaps[8]:=Graphics.TBitmap.Create;
  A0.Bitmaps[9]:=Graphics.TBitmap.Create;
  A0.Bitmaps[10]:=Graphics.TBitmap.Create;
  A0.Bitmaps[11]:=Graphics.TBitmap.Create;
  A0.Bitmaps[12]:=Graphics.TBitmap.Create;
  A0.Bitmaps[13]:=Graphics.TBitmap.Create;
  A0.Bitmaps[14]:=Graphics.TBitmap.Create;
  A0.Bitmap736:=Graphics.TBitmap.Create;
  A0.Bitmap736.LoadFromFile(PString(@G4F98)^+'menu.bmp');
  A0.Bitmaps[0].LoadFromFile(PString(@G4F98)^+'menuscu.bmp');
  A0.Bitmaps[1].LoadFromFile(PString(@G4F98)^+'menuscup.bmp');
  A0.Bitmaps[2].LoadFromFile(PString(@G4F98)^+'menuscd.bmp');
  A0.Bitmaps[3].LoadFromFile(PString(@G4F98)^+'menuscdp.bmp');
  A0.Bitmaps[4].LoadFromFile(PString(@G4F98)^+'ibblnk.bmp');
  A0.Bitmaps[5].LoadFromFile(PString(@G4F98)^+'ibblnkpr.bmp');
  A0.Bitmaps[6].LoadFromFile(PString(@G4F98)^+'ibbrts.bmp');
  A0.Bitmaps[7].LoadFromFile(PString(@G4F98)^+'ibbrtspr.bmp');
  A0.Bitmaps[8].LoadFromFile(PString(@G4F98)^+'menuscli.bmp');
  A0.Bitmaps[9].LoadFromFile(PString(@G4F98)^+'menuscrl.bmp');
  A0.Bitmaps[10].LoadFromFile(PString(@G4F98)^+'menubu.bmp');
  A0.Bitmaps[11].LoadFromFile(PString(@G4F98)^+'menubupr.bmp');
  A0.Bitmaps[12].LoadFromFile(PString(@G4F98)^+'menuexit.bmp');
  A0.Bitmaps[13].LoadFromFile(PString(@G4F98)^+'menuexpr.bmp');
  A0.Bitmaps[14].LoadFromFile(PString(@G4F98)^+'menuaus.bmp');
  ScrollInit.Invoke(@A0.Bitmaps[0],@A0.Bitmaps[2],@A0.Bitmaps[1],@A0.Bitmaps[3],
    @A0.Bitmaps[8],@A0.Bitmaps[9],299,49,16,197,Ofs(ScrollMethods),@A0.Obj73A);
  A0.Obj73A.Value24:=0;
  A0.Obj73A.Value2C:=0;
  ButtonInit.Invoke(@A0.Bitmaps[10],@A0.Bitmaps[11],Texts^[9],9,8,261,80,20,
    Ofs(ButtonMethods0),@A0.Items[0]);
  ButtonInit.Invoke(@A0.Bitmaps[10],@A0.Bitmaps[11],Texts^[10],9,96,261,80,20,
    Ofs(ButtonMethods1),@A0.Items[1]);
  ButtonInit.Invoke(@A0.Bitmaps[4],@A0.Bitmaps[5],'',9,182,265,16,16,
    Ofs(ButtonMethods2),@A0.Items[2]);
  ButtonInit.Invoke(@A0.Bitmaps[6],@A0.Bitmaps[7],'',9,267,265,16,16,
    Ofs(ButtonMethods3),@A0.Items[3]);
  ButtonInit.Invoke(@ShutdownObjects[0],@ShutdownObjects[1],'',9,0,0,16,16,
    Ofs(ButtonMethods4),@A0.Items[4]);
  Proc16_0E8B(@A0);
  TForm(@A0).Height:=320;
  TForm(@A0).Width:=320;
  TControl(A0.F17C).Height:=320;
  TControl(A0.F17C).Width:=320;
  TControl(A0.F17C).Top:=0;
  TControl(A0.F17C).Left:=0;
  TForm(@A0).Top:=(Integer(W54FE)-A0.Height) div 2;
  TForm(@A0).Left:=(Integer(W54FC)-A0.Width) div 2;
end;

{ ADDRESS: MAIN 0x00101b24 }
procedure Proc16_1B24(A0: Pointer);
type
  TMenu16 = packed record
    Pad0: array[0..$17F] of Byte;
    Components: array[0..14] of TObject;
    Pad1BC: array[$1BC..$735] of Byte;
    F736: TObject;
  end;
  PMenu16 = ^TMenu16;
var
  Blocks: Pointer absolute Pad1826;
  Entries: Pointer absolute G6FC0;
begin
  FreeMem(Blocks, $B00);
  FreeMem(Entries, $7D4);
  PMenu16(A0)^.Components[0].Free;
  PMenu16(A0)^.Components[1].Free;
  PMenu16(A0)^.Components[2].Free;
  PMenu16(A0)^.Components[3].Free;
  PMenu16(A0)^.Components[4].Free;
  PMenu16(A0)^.Components[5].Free;
  PMenu16(A0)^.Components[6].Free;
  PMenu16(A0)^.Components[7].Free;
  PMenu16(A0)^.Components[8].Free;
  PMenu16(A0)^.Components[9].Free;
  PMenu16(A0)^.Components[10].Free;
  PMenu16(A0)^.Components[11].Free;
  PMenu16(A0)^.Components[12].Free;
  PMenu16(A0)^.Components[13].Free;
  PMenu16(A0)^.Components[14].Free;
  PMenu16(A0)^.F736.Free;
end;

function Far15F7(A0, A1: Word; A2, A3: Pointer): Boolean;
begin
  Far15F7 := False;
end;

procedure Far22C6(var A0);
begin
end;

procedure Far17E1(A0: Word; A1: Pointer);
begin
end;

{$F-}
{ ADDRESS: MAIN 0x001022be }
function Proc16_22BE(A0, A1: Word): Word;
begin
  case Proc0_3E0D(A0, A1) of
    0: Proc16_22BE := 0;
    1: Proc16_22BE := $0F;
    2: Proc16_22BE := $5F;
    3: Proc16_22BE := $5F;
    4, 5: Proc16_22BE := $1E;
  else
    Proc16_22BE := 0;
  end;
end;
{$F+}

procedure Far3199(A0, A1: Byte);
begin
end;

{$F-}
{ ADDRESS: MAIN 0x0010232a }
function Proc16_232A(A0, A1: Word): Word;
var
  N: Word;
  M: Word;
begin
  N := 0;
  if Proc0_3E0D(A0, A1) >= $37 then
  begin
    M := Proc0_3E0D(A0, A1);
    case Proc0_3E0D(A0, A1) of
      $3B:
      begin
        M := $37;
        MapTileMid^[A0, A1] := $0B;
        G5510^[A0, A1] := 0;
      end;
      $3C:
      begin
        M := $39;
        MapTileMid^[A0, A1] := $0B;
        G5510^[A0, A1] := 2;
      end;
      $3D:
      begin
        M := $38;
        MapTileMid^[A0, A1] := $0B;
        G5510^[A0, A1] := 1;
      end;
      $3E:
      begin
        M := $3A;
        MapTileMid^[A0, A1] := $0B;
        G5510^[A0, A1] := 3;
      end;
    end;
    Proc16_232A := M;
  end
  else
  begin
    Far3199(Lo(A0), Lo(A1));
    if ((Proc0_3E0D(A0 + 1, A1) >= $0A) and (Proc0_3E0D(A0 + 1, A1) <= $3A)) or
       ((Proc0_3E0D(A0 + 1, A1) >= $5F) and (Proc0_3E0D(A0 + 1, A1) <= $64)) then
      N := N + 1;
    if ((Proc0_3E0D(A0, A1 + 1) >= $0A) and (Proc0_3E0D(A0, A1 + 1) <= $3A)) or
       ((Proc0_3E0D(A0, A1 + 1) >= $5F) and (Proc0_3E0D(A0, A1 + 1) <= $64)) then
      N := N + 2;
    if ((Proc0_3E0D(A0 - 1, A1) >= $0A) and (Proc0_3E0D(A0 - 1, A1) <= $3A)) or
       ((Proc0_3E0D(A0 - 1, A1) >= $5F) and (Proc0_3E0D(A0 - 1, A1) <= $64)) then
      N := N + 4;
    if ((Proc0_3E0D(A0, A1 - 1) >= $0A) and (Proc0_3E0D(A0, A1 - 1) <= $3A)) or
       ((Proc0_3E0D(A0, A1 - 1) >= $5F) and (Proc0_3E0D(A0, A1 - 1) <= $64)) then
      N := N + 8;
    case N of
      0: M := $0A;
      1: M := $0B;
      2: M := $0A;
      3: M := $13;
      4: M := $0B;
      5: M := $0B;
      6: M := $12;
      7: M := $0D;
      8: M := $0A;
      9: M := $14;
      10: M := $0A;
      11: M := $0E;
      12: M := $11;
      13: M := $0F;
      14: M := $0C;
      15: M := $10;
    end;
    Proc16_232A := Proc16_22BE(A0, A1) + M;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0010261a }
function Proc16_261A(A0, A1: Word): Word;
var
  N: Word;
  M: Word;
begin
  N := 0;
  M := Proc0_3E0D(A0, A1);
  case Proc0_3E8D(A0, A1) of
    $10:
      if (((Proc0_3ED1(A0 + 1, A1) = 4) or (Proc0_3ED1(A0 + 1, A1) = 0) or
           (Proc0_3ED1(A0 + 1, A1) = 2)) and
          (Proc0_3E0D(A0 + 1, A1) >= $5F) and
          (Proc0_3E0D(A0 + 1, A1) <= $64)) or
         (((Proc0_3ED1(A0 - 1, A1) = 4) or (Proc0_3ED1(A0 - 1, A1) = 0) or
           (Proc0_3ED1(A0 - 1, A1) = 2)) and
          (Proc0_3E0D(A0 - 1, A1) >= $5F) and
          (Proc0_3E0D(A0 - 1, A1) <= $64)) then
      begin
        M := $63;
        MapTileMid^[A0, A1] := $34;
        G5510^[A0, A1] := 4;
      end
      else
      begin
        M := $64;
        MapTileMid^[A0, A1] := $34;
        G5510^[A0, A1] := 5;
      end;
    0:
    begin
      M := $5F;
      MapTileMid^[A0, A1] := $34;
      G5510^[A0, A1] := 0;
    end;
    1:
    begin
      M := $60;
      MapTileMid^[A0, A1] := $34;
      G5510^[A0, A1] := 1;
    end;
    2:
    begin
      M := $61;
      MapTileMid^[A0, A1] := $34;
      G5510^[A0, A1] := 2;
    end;
    3:
    begin
      M := $62;
      MapTileMid^[A0, A1] := $34;
      G5510^[A0, A1] := 3;
    end;
  end;
  Proc16_261A := M;
end;
{$F+}

{ ADDRESS: MAIN 0x00102831 }
function Proc16_2831(A0,A1:Word):Boolean;
begin
  if ((Proc0_3DC9(A0,A1)=$FF) or (Proc0_3DC9(A0,A1)=$C)) and
    (Proc0_3E0D(A0,A1)<>3) and (Proc0_3E0D(A0,A1)<>2) and
    ((Pad7044[10]=0) or (Pad7044[10]=1) or (Pad7044[10]=4) or (Pad7044[10]=5) or
     ((Pad7044[10]>=$A) and (Pad7044[10]<=$3A)) or ((Pad7044[10]>=$3B) and (Pad7044[10]<=$3E))) then
  begin
    if Proc0_3E8D(A0,A1)<>$10 then
      case Proc0_3E8D(A0,A1) of
        0:if G6346=A1 then Proc16_2831:=True else Proc16_2831:=False;
        1:if G6344=A0 then Proc16_2831:=True else Proc16_2831:=False;
        2:if G6346=A1 then Proc16_2831:=True else Proc16_2831:=False;
        3:if G6344=A0 then Proc16_2831:=True else Proc16_2831:=False;
      else Proc16_2831:=False;
      end
    else if Proc0_3E0D(A0,A1)>=$3A then
      case Proc0_3E0D(A0,A1) of
        $3B:if G6346=A1 then Proc16_2831:=True else Proc16_2831:=False;
        $3C:if G6346=A1 then Proc16_2831:=True else Proc16_2831:=False;
        $3D:if G6344=A0 then Proc16_2831:=True else Proc16_2831:=False;
        $3E:if G6344=A0 then Proc16_2831:=True else Proc16_2831:=False;
      else Proc16_2831:=False;
      end
    else Proc16_2831:=True;
  end
  else Proc16_2831:=False;
end;

{ ADDRESS: MAIN 0x001029d8 }
function Proc16_29D8(A0, A1: Word): Boolean;
begin
  if ((Proc0_3DC9(A0, A1) = $FF) or (Proc0_3DC9(A0, A1) = $C)) and
     ((Proc0_3E0D(A0, A1) <> 3) and (Proc0_3E0D(A0, A1) <> 2)) then
    if (Proc0_3E8D(A0, A1) = $10) or (Proc0_3E8D(A0, A1) = 0) or
       (Proc0_3E8D(A0, A1) = 1) or (Proc0_3E8D(A0, A1) = 2) or
       (Proc0_3E8D(A0, A1) = 3) then
      Proc16_29D8 := True
    else
      Proc16_29D8 := False
  else
    Proc16_29D8 := False;
end;

{ ADDRESS: MAIN 0x00102a82 }
function Proc16_2A82(A0, A1: Word): Boolean;
begin
  if (Proc0_3E0D(A0, A1) = 3) or (Proc0_3E0D(A0, A1) = 2) then
    if (Proc0_3E8D(A0, A1) = $10) or (Proc0_3E8D(A0, A1) = 0) or
       (Proc0_3E8D(A0, A1) = 1) or (Proc0_3E8D(A0, A1) = 2) or
       (Proc0_3E8D(A0, A1) = 3) then
      Proc16_2A82 := True
    else
      Proc16_2A82 := False
  else
    Proc16_2A82 := False;
end;

{ ADDRESS: MAIN 0x00102b0c }
procedure Proc16_2B0C(A0, A1: Word);
begin
  if Proc16_29D8(A0, A1) then
  begin
    if Proc0_3E8D(A0, A1) = $10 then
    begin
      G5510^[A0, A1] := 0;
      MapTileMid^[A0, A1] := $FF;
      MapTileA^[A0, A1] := Proc16_232A(A0, A1);
    end;
    if Proc0_3E8D(A0, A1) = 0 then
    begin
      G5510^[A0, A1] := 0;
      MapTileMid^[A0, A1] := $FF;
      MapTileA^[A0, A1] := Proc16_22BE(A0, A1) + $15;
    end;
    if Proc0_3E8D(A0, A1) = 1 then
    begin
      G5510^[A0, A1] := 0;
      MapTileMid^[A0, A1] := $FF;
      MapTileA^[A0, A1] := Proc16_22BE(A0, A1) + $16;
    end;
    if Proc0_3E8D(A0, A1) = 2 then
    begin
      G5510^[A0, A1] := 0;
      MapTileMid^[A0, A1] := $FF;
      MapTileA^[A0, A1] := Proc16_22BE(A0, A1) + $17;
    end;
    if Proc0_3E8D(A0, A1) = 3 then
    begin
      G5510^[A0, A1] := 0;
      MapTileMid^[A0, A1] := $FF;
      MapTileA^[A0, A1] := Proc16_22BE(A0, A1) + $18;
    end;
    if (Proc0_3E8D(A0 + 1, A1) = $10) and (Proc0_3E0D(A0 + 1, A1) >= $0A) and
       (Proc0_3E0D(A0 + 1, A1) <= $3A) then
      MapTileA^[A0 + 1, A1] := Proc16_232A(A0 + 1, A1);
    if (Proc0_3E8D(A0 - 1, A1) = $10) and (Proc0_3E0D(A0 - 1, A1) >= $0A) and
       (Proc0_3E0D(A0 - 1, A1) <= $3A) then
      MapTileA^[A0 - 1, A1] := Proc16_232A(A0 - 1, A1);
    if (Proc0_3E8D(A0, A1 + 1) = $10) and (Proc0_3E0D(A0, A1 + 1) >= $0A) and
       (Proc0_3E0D(A0, A1 + 1) <= $3A) then
      MapTileA^[A0, A1 + 1] := Proc16_232A(A0, A1 + 1);
    if (Proc0_3E8D(A0, A1 - 1) = $10) and (Proc0_3E0D(A0, A1 - 1) >= $0A) and
       (Proc0_3E0D(A0, A1 - 1) <= $3A) then
      MapTileA^[A0, A1 - 1] := Proc16_232A(A0, A1 - 1);
    MapTile1^[A0, A1] := $FF;
    MapTile2^[A0, A1] := $FF;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00102e6a }
procedure Proc16_2E6A(A0, A1: Word);
begin
  if Proc16_2A82(A0, A1) then
  begin
    MapTileA^[A0, A1] := Proc16_261A(A0, A1);
    MapTile1^[A0, A1] := $FF;
    MapTile2^[A0, A1] := $FF;
  end
  else
  begin
    if (Proc0_3E8D(A0 + 1, A1) = $10) and (Proc0_3E0D(A0 + 1, A1) >= $0A) and
       (Proc0_3E0D(A0 + 1, A1) <= $3A) then
      MapTileA^[A0 + 1, A1] := Proc16_232A(A0 + 1, A1);
    if (Proc0_3E8D(A0 - 1, A1) = $10) and (Proc0_3E0D(A0 - 1, A1) >= $0A) and
       (Proc0_3E0D(A0 - 1, A1) <= $3A) then
      MapTileA^[A0 - 1, A1] := Proc16_232A(A0 - 1, A1);
    if (Proc0_3E8D(A0, A1 + 1) = $10) and (Proc0_3E0D(A0, A1 + 1) >= $0A) and
       (Proc0_3E0D(A0, A1 + 1) <= $3A) then
      MapTileA^[A0, A1 + 1] := Proc16_232A(A0, A1 + 1);
    if (Proc0_3E8D(A0, A1 - 1) = $10) and (Proc0_3E0D(A0, A1 - 1) >= $0A) and
       (Proc0_3E0D(A0, A1 - 1) <= $3A) then
      MapTileA^[A0, A1 - 1] := Proc16_232A(A0, A1 - 1);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x0010302a }
procedure Proc16_302A(A0, A1: Word);
begin
  if (Proc0_3E8D(A0 + 1, A1) = $10) and (Proc0_3E0D(A0 + 1, A1) >= $0A) and
     (Proc0_3E0D(A0 + 1, A1) <= $3A) then
    MapTileA^[A0 + 1, A1] := Proc16_232A(A0 + 1, A1);
  if (Proc0_3E8D(A0 - 1, A1) = $10) and (Proc0_3E0D(A0 - 1, A1) >= $0A) and
     (Proc0_3E0D(A0 - 1, A1) <= $3A) then
    MapTileA^[A0 - 1, A1] := Proc16_232A(A0 - 1, A1);
  if (Proc0_3E8D(A0, A1 + 1) = $10) and (Proc0_3E0D(A0, A1 + 1) >= $0A) and
     (Proc0_3E0D(A0, A1 + 1) <= $3A) then
    MapTileA^[A0, A1 + 1] := Proc16_232A(A0, A1 + 1);
  if (Proc0_3E8D(A0, A1 - 1) = $10) and (Proc0_3E0D(A0, A1 - 1) >= $0A) and
     (Proc0_3E0D(A0, A1 - 1) <= $3A) then
    MapTileA^[A0, A1 - 1] := Proc16_232A(A0, A1 - 1);
end;

{ ADDRESS: MAIN 0x00103195 }
procedure Proc16_3195;
type
  TPair16 = packed record LowWord, HighWord: Word; end;
  TFlags16 = packed record
    Pad: array[0..9]of Byte;
    First, Second: Byte;
  end;
var
  SavedPoint: TPair16 absolute P6348;
  Flags: TFlags16 absolute Pad7044;
begin
  Proc3_39B3;
  if Proc6_1FC2(W605C, W605A) then
  begin
    G6344 := W605A;
    G6346 := W605C;
    SavedPoint.LowWord := W605A;
    SavedPoint.HighWord := W605C;
    G634C := 1;
    Flags.First := Proc0_3E0D(W605A, W605C);
    Flags.Second := Proc0_3E8D(W605A, W605C);
  end;
end;

{ ADDRESS: MAIN 0x001031ed }
procedure Proc16_31ED;
{ shortcut: legacy output pair reorders LEA and PUSH, revisit the callee var parameter. }
type
  TPair16 = packed record LowWord, HighWord: Word; end;
var
  Point: LongInt;
begin
  if G634C <> 0 then
    Proc15_2396(G6346, G6344, TPair16(P6348).HighWord,
      TPair16(P6348).LowWord, Seg(Point), Ofs(Point), 1);
end;

{ ADDRESS: MAIN 0x00103216 }
function Proc16_3216(Owner,SX,SY,EX,EY:Byte;
  var LastX,LastY:Byte;var NewCount:LongInt):Boolean;
type
  TMode16=packed record
    Pad0:array[0..9]of Byte;
    Value:Byte;
  end;
var
  X,Y:Byte;
  Changed:Boolean;
  StartDirection,EndDirection:Integer;
  Mode:TMode16 absolute Pad7044;
begin
  NewCount:=0;
  DataVal.G0056:=0;
  Changed:=False;
  G6344:=SX;
  G6346:=SY;
  if (Mode.Value<>2) and (Mode.Value<>3) then
  begin
    if Proc16_2831(SX,SY) then
    begin
      X:=SX;
      Y:=SY;
      if Abs(EX-SX)>Abs(EY-SY) then
      begin
        LastY:=SY;
        if SX<EX then
        begin
          while Proc16_2831(X,Y) and (X<=EX) do
          begin
            if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
              ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
            begin
              if G5514^[X,Y]=0 then Inc(NewCount);
              Proc16_2B0C(X,Y);
              G5514^[X,Y]:=Owner;
              Changed:=True;
            end;
            LastX:=X;
            Inc(X);
          end;
        end
        else
        begin
          while Proc16_2831(X,Y) and (X>=EX) do
          begin
            if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
              ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
            begin
              if G5514^[X,Y]=0 then Inc(NewCount);
              Proc16_2B0C(X,Y);
              G5514^[X,Y]:=Owner;
              Changed:=True;
            end;
            LastX:=X;
            Dec(X);
          end;
        end;
      end
      else
      begin
        LastX:=SX;
        if SY<EY then
        begin
          while Proc16_2831(X,Y) and (Y<=EY) do
          begin
            if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
              ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
            begin
              if G5514^[X,Y]=0 then Inc(NewCount);
              Proc16_2B0C(X,Y);
              G5514^[X,Y]:=Owner;
              Changed:=True;
            end;
            LastY:=Y;
            Inc(Y);
          end;
        end
        else
        begin
          while Proc16_2831(X,Y) and (Y>=EY) do
          begin
            if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
              ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
            begin
              if G5514^[X,Y]=0 then Inc(NewCount);
              Proc16_2B0C(X,Y);
              G5514^[X,Y]:=Owner;
              Changed:=True;
            end;
            LastY:=Y;
            Dec(Y);
          end;
        end;
      end;
    end;
  end
  else
  begin
    X:=SX;
    Y:=SY;
    if Abs(EX-SX)>Abs(EY-SY) then
    begin
      if SX<EX then
      begin
        while Proc16_2A82(X,Y) and (X<=EX) do Inc(X);
        Dec(X);
      end
      else
      begin
        while Proc16_2A82(X,Y) and (X>=EX) do Dec(X);
        Inc(X);
      end;
    end
    else
    begin
      if SY<EY then
      begin
        while Proc16_2A82(X,Y) and (Y<=EY) do Inc(Y);
        Dec(Y);
      end
      else
      begin
        while Proc16_2A82(X,Y) and (Y>=EY) do Dec(Y);
        Inc(Y);
      end;
    end;
    StartDirection:=Proc0_3E8D(SX,SY);
    EndDirection:=Proc0_3E8D(X,Y);
    Changed:=False;
    if ((StartDirection=0) and (EndDirection=2)) or
      ((StartDirection=2) and (EndDirection=0)) or
      ((StartDirection=1) and (EndDirection=3)) or
      ((StartDirection=3) and (EndDirection=1)) then
      if Proc16_2A82(SX,SY) then
      begin
        X:=SX;
        Y:=SY;
        if Abs(EX-SX)>Abs(EY-SY) then
        begin
          LastY:=SY;
          if SX<EX then
          begin
            while Proc16_2A82(X,Y) and (X<=EX) do
            begin
              if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
                ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
              begin
                if G5514^[X,Y]=0 then Inc(NewCount);
                Proc16_2E6A(X,Y);
                G5514^[X,Y]:=Owner;
                Changed:=True;
              end;
              LastX:=X;
              Inc(X);
            end;
          end
          else
          begin
            while Proc16_2A82(X,Y) and (X>=EX) do
            begin
              if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
                ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
              begin
                if G5514^[X,Y]=0 then Inc(NewCount);
                Proc16_2E6A(X,Y);
                G5514^[X,Y]:=Owner;
                Changed:=True;
              end;
              LastX:=X;
              Dec(X);
            end;
          end;
        end
        else
        begin
          LastX:=SX;
          if SY<EY then
          begin
            while Proc16_2A82(X,Y) and (Y<=EY) do
            begin
              if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
                ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
              begin
                if G5514^[X,Y]=0 then Inc(NewCount);
                Proc16_2E6A(X,Y);
                G5514^[X,Y]:=Owner;
                Changed:=True;
              end;
              LastY:=Y;
              Inc(Y);
            end;
          end
          else
          begin
            while Proc16_2A82(X,Y) and (Y>=EY) do
            begin
              if ((Proc0_3E0D(X,Y)<10) or (Proc0_3E0D(X,Y)>58)) and
                ((Proc0_3F15(X,Y)=0) or (Owner=Proc0_3F15(X,Y))) then
              begin
                if G5514^[X,Y]=0 then Inc(NewCount);
                Proc16_2E6A(X,Y);
                G5514^[X,Y]:=Owner;
                Changed:=True;
              end;
              LastY:=Y;
              Dec(Y);
            end;
          end;
        end;
      end;
  end;
  if (Owner=1) and Changed then SOUND.Proc20_30B6(17);
  G634C:=0;
  DataVal.G0056:=1;
  Proc16_3216:=Changed;
end;


{ ADDRESS: MAIN 0x00103c3c }
procedure Proc16_3C3C(var A0: File);
type
  TFlags16 = packed record
    Pad: array[0..9] of Byte;
    First, Second: Byte;
  end;
var
  Flags: TFlags16 absolute Pad7044;
{$I-}
begin
  BlockWrite(A0, Flags.First, 1);
  BlockWrite(A0, Flags.Second, 1);
end;
{$I+}

{ ADDRESS: MAIN 0x00103c6d }
procedure Proc16_3C6D(var A0: File);
type
  TFlags16 = packed record
    Pad: array[0..9] of Byte;
    First, Second: Byte;
  end;
var
  Flags: TFlags16 absolute Pad7044;
{$I-}
begin
  BlockRead(A0, Flags.First, 1);
  BlockRead(A0, Flags.Second, 1);
end;
{$I+}

{ ADDRESS: MAIN 0x00101c3b }
procedure Tumenuform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TDrag16 = packed record
    Pad: array[0..$72A]of Byte;
    Offset,Position:TPoint;
  end;
  PDrag16 = ^TDrag16;
  TScroll16 = packed record
    Pad:array[0..$765]of Byte;
    Value:LongInt;
  end;
  PScroll16 = ^TScroll16;
  TPress16 = function(X,Y:Integer;Control,Data:Pointer):Boolean;
  TPressBridge16 = packed record
    case Boolean of
      False:(Address:Pointer);
      True:(Read:TPress16);
  end;
var
  Press:TPressBridge16;
  Mode:Integer absolute G6FB8;
  Index:Integer absolute G6FBE;
begin
  Press.Address := @Proc24_0FE3;
  POuter16(Self)^.B72A := 0;
  if ssLeft in Shift then
  begin
    if (X >= 8) and (X <= 283) and (Y >= 287) and (Y <= 312) then
    begin
      Mode := (X-8) div 25;
      if Mode >= 7 then Inc(Mode);
      Proc16_0BFB(Mode);
      TControl(POuter16(Self)^.F17C).Refresh;
    end;
    if (X >= 8) and (X <= 300) and (Y >= 48) and (Y <= 240) then
    begin
      Index := ((Y-48) div 16)+PScroll16(Self)^.Value;
      Proc16_02D9(Mode);
      TControl(POuter16(Self)^.F17C).Refresh;
    end;
    if Press.Read(X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Obj73A) or
      PDisp16(Ptr(DSeg,POuter16(Self)^.Items[0].Disp))^.Press(
        X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[0]) or
      PDisp16(Ptr(DSeg,POuter16(Self)^.Items[1].Disp))^.Press(
        X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[1]) or
      PDisp16(Ptr(DSeg,POuter16(Self)^.Items[2].Disp))^.Press(
        X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[2]) or
      PDisp16(Ptr(DSeg,POuter16(Self)^.Items[3].Disp))^.Press(
        X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[3]) or
      PDisp16(Ptr(DSeg,POuter16(Self)^.Items[4].Disp))^.Press(
        X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[4]) then
      TControl(POuter16(Self)^.F17C).Refresh
    else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
    begin
      POuter16(Self)^.B72A := 1;
      GetCursorPos(PDrag16(Self)^.Offset);
      PDrag16(Self)^.Offset.X := PDrag16(Self)^.Offset.X-Left;
      PDrag16(Self)^.Offset.Y := PDrag16(Self)^.Offset.Y-Top;
      if POuter16(Self)^.B735 = 0 then
      begin
        POuter16(Self)^.W733 := Height;
        Height := 16;
      end;
      POuter16(Self)^.B735 := Byte(ssDouble in Shift);
    end;
  end;
end;

{ ADDRESS: MAIN 0x00101e54 }
procedure Tumenuform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  TDrag16 = packed record
    Pad: array[0..$72A]of Byte;
    Offset,Position: TPoint;
  end;
  PDrag16 = ^TDrag16;
  TMove16 = function(X,Y:Integer;Control,Data:Pointer):Boolean;
  TMoveBridge16 = packed record
    case Boolean of
      False: (Address:Pointer);
      True: (Read:TMove16);
  end;
var
  Move: TMoveBridge16;
begin
  Move.Address := @Proc24_13B0;
  if (Shift = [ssLeft]) and Move.Read(X,Y,POuter16(Self)^.F17C,
    @POuter16(Self)^.Obj73A) then
    TControl(POuter16(Self)^.F17C).Refresh;
  if (POuter16(Self)^.B72A <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(PDrag16(Self)^.Position);
    Left := Proc6_0F53(Integer(W54FC)-Width,
      Proc6_0F19(0,PDrag16(Self)^.Position.X-PDrag16(Self)^.Offset.X));
    Top := Proc6_0F53(Integer(W54FE)-Height,
      Proc6_0F19(0,PDrag16(Self)^.Position.Y-PDrag16(Self)^.Offset.Y));
  end;
end;

{ ADDRESS: MAIN 0x00101f18 }
procedure Tumenuform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  TRelease16 = function(X,Y:Integer;Control,Data:Pointer):Boolean;
  TReleaseBridge16 = packed record
    case Boolean of
      False: (Address:Pointer);
      True: (Read:TRelease16);
  end;
var
  Release: TReleaseBridge16;
begin
  Release.Address := @Proc24_15F7;
  if Release.Read(X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Obj73A) or
    PDisp16(Ptr(DSeg,POuter16(Self)^.Items[0].Disp))^.Handler(
      X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[0]) or
    PDisp16(Ptr(DSeg,POuter16(Self)^.Items[1].Disp))^.Handler(
      X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[1]) or
    PDisp16(Ptr(DSeg,POuter16(Self)^.Items[2].Disp))^.Handler(
      X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[2]) or
    PDisp16(Ptr(DSeg,POuter16(Self)^.Items[3].Disp))^.Handler(
      X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[3]) or
    PDisp16(Ptr(DSeg,POuter16(Self)^.Items[4].Disp))^.Handler(
      X,Y,POuter16(Self)^.F17C,@POuter16(Self)^.Items[4]) then
    TControl(POuter16(Self)^.F17C).Refresh
  else if (POuter16(Self)^.B72A <> 0) and (POuter16(Self)^.B735 = 0) then
    Height := POuter16(Self)^.W733;
end;

{ ADDRESS: MAIN 0x0010202b }
procedure Tumenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TScroll16 = packed record
    Pad: array[0..$765]of Byte;
    Value:LongInt;
  end;
  PScroll16 = ^TScroll16;
  TDispatchOffset16 = packed record
    Pad:array[0..8]of Byte;
    Value:Word;
  end;
  PDispatchOffset16 = ^TDispatchOffset16;
var
  Menu:Pointer absolute G6FB4;
  Mode:Integer absolute G6FB8;
  Index:Integer absolute G6FBE;
  Limit:Integer absolute G6FC4;
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B,$20: Proc16_0E92(@POuter16(Self)^);
      $52: begin
        PDisp16(Ptr(DSeg,POuter16(Self)^.Items[0].Disp))^.Action(@POuter16(Self)^.Items[0]);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
      $25: begin
        if Mode=0 then Mode:=11 else Dec(Mode);
        if Mode=7 then Mode:=6;
        Proc16_0BFB(Mode);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
      $27: begin
        if Mode=11 then Mode:=0 else Inc(Mode);
        if Mode=7 then Mode:=8;
        Proc16_0BFB(Mode);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
      $26: begin
        if Index>0 then Dec(Index);
        Proc16_0BFB(Mode);
        if LongInt(Index)>PScroll16(Menu)^.Value then
        begin
          PScroll16(Menu)^.Value:=Proc6_0F53(LongInt(Index),LongInt(Limit-11));
          PDisp16(Ptr(DSeg,PDispatchOffset16(@POuter16(Menu)^.Obj73A)^.Value))^.Update(
            POuter16(Menu)^.F17C,@POuter16(Menu)^.Obj73A);
        end;
        Proc16_02D9(Index);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
      $28: begin
        if Index<Limit then Inc(Index);
        Proc16_0BFB(Mode);
        if Index>=11 then
        begin
          PScroll16(Menu)^.Value:=Proc6_0F53(LongInt(Index-11),LongInt(Limit));
          PDisp16(Ptr(DSeg,PDispatchOffset16(@POuter16(Menu)^.Obj73A)^.Value))^.Update(
            POuter16(Menu)^.F17C,@POuter16(Menu)^.Obj73A);
        end;
        Proc16_02D9(Index);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
      $BB,$6B: begin
        PDisp16(Ptr(DSeg,POuter16(Self)^.Items[3].Disp))^.Action(@POuter16(Self)^.Items[3]);
        Proc16_0BFB(Mode);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
      $BD,$6D: begin
        PDisp16(Ptr(DSeg,POuter16(Self)^.Items[2].Disp))^.Action(@POuter16(Self)^.Items[2]);
        Proc16_0BFB(Mode);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
      $0D: begin
        PDisp16(Ptr(DSeg,POuter16(Self)^.Items[1].Disp))^.Action(@POuter16(Self)^.Items[1]);
        TControl(POuter16(Self)^.F17C).Refresh;
      end;
    end
  else if (Shift=[ssAlt]) and (Key=$73) then
  begin
    Key:=$FF;
    Proc16_0E92(@POuter16(Self)^);
  end;
end;
{ Synthetic CallersInit16 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
