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
  TMenuControlDispatch = packed record
    Pad0: array[0..7] of Byte;
    Activate: procedure(Data:Pointer);
    Enable: procedure(Control,Data:Pointer);
    Pad10: array[0..3]of Byte;
    Draw: procedure(Control,Data:Pointer);
    Pad18: array[0..3]of Byte;
    MouseDown: function(A0, A1: Word; A2, A3: Pointer): Boolean;
    MouseUp: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PMenuControlDispatch = ^TMenuControlDispatch;
  TMenuButtonState = packed record
    Left, Top, Height, Width: Integer;
    Enabled: Byte;
    VmtOffset: Word;
    UnknownData0B: array[0..266] of Byte;
  end;
  PMenuButtonState = ^TMenuButtonState;
  TMenuImageView = packed record
    Pad: array[0..1] of Byte;
  end;
  PMenuImageView = ^TMenuImageView;
  TMenuScrollState=packed record
    Pad0:array[0..$23]of Byte;
    Minimum:LongInt;
    Maximum:LongInt;
    Value:LongInt;
    Pad30:array[0..13]of Byte;
  end;
  TMenuWindowState = packed record
    Pad0:array[0..$21]of Byte;
    Width,Height:Integer;
    Pad26:array[0..$155]of Byte;
    Image: PMenuImageView;
    ScrollUpBitmap: Graphics.TBitmap;
    ScrollUpPressedBitmap: Graphics.TBitmap;
    ScrollDownBitmap: Graphics.TBitmap;
    ScrollDownPressedBitmap: Graphics.TBitmap;
    DecreaseBitmap: Graphics.TBitmap;
    DecreasePressedBitmap: Graphics.TBitmap;
    IncreaseBitmap: Graphics.TBitmap;
    IncreasePressedBitmap: Graphics.TBitmap;
    ScrollLeftBitmap: Graphics.TBitmap;
    ScrollRightBitmap: Graphics.TBitmap;
    MenuButtonBitmap: Graphics.TBitmap;
    MenuButtonPressedBitmap: Graphics.TBitmap;
    CloseBitmap: Graphics.TBitmap;
    ClosePressedBitmap: Graphics.TBitmap;
    MenuOffBitmap: Graphics.TBitmap;
    PurchaseButton, LocateButton, DecreaseButton, IncreaseButton, CloseButton: TMenuButtonState;
    Dragging: Byte;
    Pad72B: array[0..7] of Byte;
    ExpandedHeight: Word;
    Collapsed: Byte;
    BackgroundBitmap:Graphics.TBitmap;
    ScrollBar:TMenuScrollState;
  end;
  PMenuWindowState = ^TMenuWindowState;
  { Call view only: no instance or VMT of this type is constructed. }
  TMenuControlCalls=object
    F0,F1,F2,F3,F4,F5,F6,F7,F8:Byte;
    procedure Activate;virtual;
    procedure Enable(Control:Pointer);virtual;
    procedure Disable(Control,Bitmap:Pointer);virtual;
    procedure Draw(Control:Pointer);virtual;
    procedure RestoreBackground(Control,Bitmap:Pointer);virtual;
    function MouseDown(X,Y:Integer;Control:Pointer):Boolean;virtual;
    function MouseUp(X,Y:Integer;Control:Pointer):Boolean;virtual;
  end;
  PMenuControlCalls=^TMenuControlCalls;

procedure RefreshMenu;
procedure PurchaseSelectedMenuEntry(UnusedReceiverWord0, UnusedReceiverWord1: Word);
procedure LocateSelectedMenuEntry(UnusedReceiverWord0, UnusedReceiverWord1: Word);
procedure DecreaseSelectedMenuValue(UnusedReceiverWord0, UnusedReceiverWord1: Word);
procedure IncreaseSelectedMenuValue(UnusedReceiverWord0, UnusedReceiverWord1: Word);
procedure CloseMenu(UnusedReceiverWord0, UnusedReceiverWord1: Word);
procedure DrawMenuRows(SelectedMode:Word);
procedure MenuScrollChanged(UnusedReceiverWord0, UnusedReceiverWord1: Word);
procedure MenuControlNoOp(UnusedReceiver:Pointer);
procedure Far56CE(A0: Pointer);
procedure HideMenu(Window: Pointer);
procedure ShowMenu(var State:TMenuWindowState);
procedure LoadMenuText(UnusedReceiver:Pointer);
procedure InitializeMenu(var State:TMenuWindowState);
procedure ReleaseMenuResources(Window: Pointer);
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

uses BACKGROU, DUMMY, DATEN, BAUFEN, DATWIN, GFX, SEG15, SOUND, MAP, SEG24, WinTypes, WinProcs,
  DataVal;

procedure TMenuControlCalls.Activate;
begin
end;

procedure TMenuControlCalls.Enable(Control:Pointer);
begin
end;

procedure TMenuControlCalls.Disable(Control,Bitmap:Pointer);
begin
end;

procedure TMenuControlCalls.Draw(Control:Pointer);
begin
end;

procedure TMenuControlCalls.RestoreBackground(Control,Bitmap:Pointer);
begin
end;

function TMenuControlCalls.MouseDown(X,Y:Integer;Control:Pointer):Boolean;
begin
  MouseDown:=False;
end;

function TMenuControlCalls.MouseUp(X,Y:Integer;Control:Pointer):Boolean;
begin
  MouseUp:=False;
end;

{ ADDRESS: MAIN 0x00100123 }
procedure RefreshMenu;
type
  TMenuState16 = packed record
    Pad: array[0..$28] of Byte;
    F29: Byte;
    Pad2A: array[$2A..$17B] of Byte;
    Image: TControl;
  end;
  PMenuState16 = ^TMenuState16;
var
  State: PMenuState16 absolute MenuWindowOffset;
begin
  if State^.F29 <> 0 then
  begin
    DrawMenuRows(MenuMode);
    State^.Image.Refresh;
  end;
end;

{ ADDRESS: MAIN 0x0010014c }
procedure PurchaseSelectedMenuEntry(UnusedReceiverWord0, UnusedReceiverWord1: Word);
type
  TEntry16 = packed record
    LowWord, HighWord: Word;
  end;
  TEntries16 = array[0..0] of TEntry16;
  PEntries16 = ^TEntries16;
var
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PEntries16 absolute MenuEntriesOffset;
begin
  if Index <= Limit then
  begin
    Proc2_1931(Pointer(Entries^[Index]), 1);
    DrawMenuRows(MenuMode);
  end;
end;


{ ADDRESS: MAIN 0x0010017f }
procedure LocateSelectedMenuEntry(UnusedReceiverWord0, UnusedReceiverWord1: Word);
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
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PEntries16 absolute MenuEntriesOffset;
begin
  if Index <= Limit then
    with Entries^[Index]^ do
      Proc4_0787(X3, Y5, @DATWIN.TState4(P6532^));
end;

{ ADDRESS: MAIN 0x001001b2 }
procedure DecreaseSelectedMenuValue;
type
  TEntry16 = packed record
    Pad: array[0..$11] of Byte;
    Value12, Value16: LongInt;
  end;
  PEntry16 = ^TEntry16;
  TEntries16 = array[0..0] of PEntry16;
  PEntries16 = ^TEntries16;
var
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PEntries16 absolute MenuEntriesOffset;
begin
  if Index <= Limit then
  begin
    case MenuMode of
      0, 1:
        with Entries^[Index]^ do
          Value12 := Proc2_1E05(Value12);
    else
      with Entries^[Index]^ do
        Value16 := Proc2_1C86(Value16);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: MAIN 0x00100235 }
procedure IncreaseSelectedMenuValue(UnusedReceiverWord0, UnusedReceiverWord1: Word);
type
  TEntry16 = packed record
    K0: Byte;
    Pad1: array[$1..$11]of Byte;
    F12, F16: LongInt;
  end;
  PEntry16 = ^TEntry16;
  TEntries16 = array[0..0]of PEntry16;
  PEntries16 = ^TEntries16;
var
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PEntries16 absolute MenuEntriesOffset;
begin
  if Index <= Limit then
  begin
    case MenuMode of
      0,1:
        begin
          with Entries^[Index]^ do F12 := Proc2_1D62(F12);
        end;
    else
      with Entries^[Index]^ do F16 := DATEN.Proc2_1AE2(F16, K0);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: MAIN 0x001002bc }
procedure CloseMenu(UnusedReceiverWord0, UnusedReceiverWord1: Word);
type
  PByte16 = ^Byte;
var
  Menu: Pointer absolute MenuWindowOffset;
begin
  HideMenu(@PByte16(Menu)^);
  ReleaseMenuResources(@PByte16(Menu)^);
end;

{ ADDRESS: MAIN 0x001002d9 }
procedure DrawMenuRows(SelectedMode:Word);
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
  TColorView16=packed record
    Prefix:array[0..$17B]of Byte;
    Values:array[Boolean]of Word;
  end;
var
  Colors:TColorView16 absolute DataVal.Data3200;
  Unused:Integer;
  A,B:PNode16;
  Count,Index:Integer;
  Menu:PMenuWindowState absolute MenuWindowOffset;
  Mode:Word absolute MenuMode;
  Selected:Integer absolute MenuSelectedIndex;
  Entries:PEntries16 absolute MenuEntriesOffset;
  Last:Integer absolute MenuLastEntryIndex;
  RootA:PNode16 absolute W6F10;
  RootB:PNode16 absolute W6F14;
begin
  Unused:=0;
  BitBlt(TImage(Menu^.Image).Canvas.Handle,0,47,290,201,
    Menu^.BackgroundBitmap.Canvas.Handle,0,47,$00CC0020);
  BitBlt(TImage(Menu^.Image).Canvas.Handle,200,265,67,16,
    Menu^.BackgroundBitmap.Canvas.Handle,200,67,$00CC0020);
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
  Menu^.ScrollBar.Maximum:=MaxInt32(0,LongInt(Last-11));
  PMenuControlCalls(@Menu^.ScrollBar)^.Draw(Menu^.Image);
  for Count:=0 to 11 do
  begin
    Index:=Count+Menu^.ScrollBar.Value;
    if Index<=Last then
      case Mode of
        0,1:with PNode16(Entries^[Index])^ do
        begin
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],8,Count*16+48,100,0,0,
            PNames16(G7366)^[Kind]);
          BitBlt(TImage(Menu^.Image).Canvas.Handle,108,Count*16+47,32,16,
            Menu^.MenuOffBitmap.Canvas.Handle,
            (9-(((LongInt(Value10)*100 div PKinds16(G7372)^[Kind].Weight)-1) div 10))*32,0,$00CC0020);
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],108,Count*16+48,32,0,1,
            IntToStr(LongInt(Value10)*100 div PKinds16(G7372)^[Kind].Weight));
          BitBlt(TImage(Menu^.Image).Canvas.Handle,180,Count*16+47,32,16,
            Menu^.MenuOffBitmap.Canvas.Handle,
            (9-(((LongInt(State)*100 div 127)-1) div 10))*32,0,$00CC0020);
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],180,Count*16+48,32,0,1,
            IntToStr(LongInt(State)*100 div 127));
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],190,Count*16+48,100,0,2,
            GFX.FormatScaledInteger(LongInt(Value10)*Cost12-PFactors16(G736E)^[Kind].Value));
        end;
      else
        with PNodeB16(Entries^[Index])^ do
        begin
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],8,Count*16+48,100,0,0,
            PNames16(G7366)^[Kind]);
          BitBlt(TImage(Menu^.Image).Canvas.Handle,108,Count*16+47,32,16,
            Menu^.MenuOffBitmap.Canvas.Handle,
            (9-((Integer(Percent15)-1) div 10))*32,0,$00CC0020);
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],108,Count*16+48,32,0,1,
            IntToStr(LongInt(Percent15)));
          BitBlt(TImage(Menu^.Image).Canvas.Handle,180,Count*16+47,32,16,
            Menu^.MenuOffBitmap.Canvas.Handle,
            (9-(((LongInt(State)*100 div 127)-1) div 10))*32,0,$00CC0020);
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],180,Count*16+48,32,0,1,
            IntToStr(LongInt(State)*100 div 127));
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],190,Count*16+48,100,0,2,
            GFX.FormatScaledInteger(LongInt(Percent15)*Cost16 div 100-PFactors16(G736E)^[Kind].Value));
        end;
      end;
  end;
  if Selected<=Last then
    case Mode of
      0,1:with PNode16(Entries^[Selected])^ do
        DrawBitmapText(Menu^.Image,9,200,265,67,0,1,GFX.FormatScaledInteger(Cost12 div 4));
    else
      with PNodeB16(Entries^[Selected])^ do
        DrawBitmapText(Menu^.Image,9,200,265,67,0,1,
          GFX.FormatScaledHundredths(((Cost16*100) div 30) div PKinds16(G7372)^[Kind].Weight));
    end;
end;


{ ADDRESS: MAIN 0x00100be9 }
procedure MenuScrollChanged;
begin
  DrawMenuRows(MenuMode);
end;

{$F-}
{ ADDRESS: MAIN 0x00100bfb }
procedure DrawMenuModeHeader(SelectedMode: Integer);
type
  TMenuHeaderView = packed record
    Pad0: array[0..$17B]of Byte;
    Image: TImage;
    Pad180: array[0..$5B5]of Byte;
    Bitmap: Graphics.TBitmap;
    Pad73A: array[0..$2B]of Byte;
    ScrollValue: LongInt;
  end;
  PMenuHeaderView = ^TMenuHeaderView;
  TBitmaps16 = packed record
    Pad: array[0..$21]of Byte;
    Bitmap6006,Bitmap600A:Graphics.TBitmap;
  end;
  TMenuTextLines = array[0..10]of String[255];
  PMenuTextLines = ^TMenuTextLines;
  TPlayer16 = packed record
    Pad: array[0..3]of Byte;
    Name: PString;
  end;
var
  I: Integer;
  SourceDC: Word;
  Menu: PMenuHeaderView absolute MenuWindowOffset;
  Bitmaps: TBitmaps16 absolute Pad5FE4;
  Texts: PMenuTextLines absolute MenuTextTablePointer;
  Player: TPlayer16 absolute Pad734E;
begin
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
  case SelectedMode of
    0,1: begin
           DrawBitmapText(Menu^.Image,9,180,249,103,0,1,
             Texts^[6]+'_'+Texts^[7]);
         end;
  else
    DrawBitmapText(Menu^.Image,9,180,249,103,0,1,
      GFX.GetMappedCategoryName(Byte(SelectedMode))+'_'+Player.Name^);
  end;
  if SelectedMode < 7 then
  begin
    BitBlt(Menu^.Image.Canvas.Handle,SelectedMode*25+8,286,25,25,
      SourceDC,SelectedMode*25+264,0,$00CC0020);
    Menu^.ScrollValue := 0;
    DrawMenuRows(SelectedMode);
  end
  else
  begin
    BitBlt(Menu^.Image.Canvas.Handle,(SelectedMode-1)*25+8,286,25,25,
      SourceDC,SelectedMode*25+264,0,$00CC0020);
    Menu^.ScrollValue := 0;
    DrawMenuRows(SelectedMode);
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00100e8b }
procedure MenuControlNoOp(UnusedReceiver:Pointer);
begin
end;

procedure Far56CE(A0: Pointer);
begin
end;

{ ADDRESS: MAIN 0x00100e92 }
procedure HideMenu(Window: Pointer);
begin
  TForm(Window).Hide;
end;

{ ADDRESS: MAIN 0x00100ea8 }
procedure ShowMenu(var State:TMenuWindowState);
type
  TMenuTextLines=array[0..10]of String[255];
  PMenuTextLines=^TMenuTextLines;
  TPlayer16=packed record
    Pad:array[0..3]of Byte;
    Name:^String;
  end;
var
  Texts:PMenuTextLines absolute MenuTextTablePointer;
  Player:TPlayer16 absolute Pad734E;
  Mode:Word absolute MenuMode;
  Menu:Pointer absolute MenuWindowOffset;
begin
  InitializeMenu(State);
  TForm(@State).Top:=(Integer(W54FE)-State.Height) div 2;
  TForm(@State).Left:=(Integer(W54FC)-State.Width) div 2;
  TImage(State.Image).Canvas.Draw(0,0,State.BackgroundBitmap);
  PMenuControlCalls(@State.ScrollBar)^.Enable(State.Image);
  PMenuControlCalls(@State.PurchaseButton)^.Enable(State.Image);
  PMenuControlCalls(@State.LocateButton)^.Enable(State.Image);
  PMenuControlCalls(@State.DecreaseButton)^.Enable(State.Image);
  PMenuControlCalls(@State.IncreaseButton)^.Enable(State.Image);
  PMenuControlCalls(@State.CloseButton)^.Enable(State.Image);
  DrawMenuModeHeader(Mode);
  DrawBitmapText(State.Image,1,16,1,320,0,1,Texts^[0]);
  DrawBitmapText(State.Image,9,8,32,100,0,0,Texts^[1]);
  DrawBitmapText(State.Image,9,80,32,70,0,0,Texts^[2]+'_%');
  DrawBitmapText(State.Image,9,170,32,60,0,0,Texts^[3]+'_%');
  DrawBitmapText(State.Image,9,205,32,100,0,2,Texts^[4]+'_'+Player.Name^);
  DrawBitmapText(State.Image,9,180,249,103,0,1,Texts^[6]+'_'+Texts^[7]);
  DrawMenuRows(Mode);
  TControl(State.Image).Refresh;
  TForm(Menu).Show;
end;

{ ADDRESS: MAIN 0x00101141 }
procedure LoadMenuText(UnusedReceiver:Pointer);
type
  TMenuTextLines=array[0..10]of String[255];
  PMenuTextLines=^TMenuTextLines;
var
  F:Text;
  S:String[255];
  FilePath:String[22] absolute AuktionTxt;
  Texts:PMenuTextLines absolute MenuTextTablePointer;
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
procedure InitializeMenu(var State:TMenuWindowState);
type
  TMenuTextLines=array[0..10]of String[255];
  PMenuTextLines=^TMenuTextLines;
var
  Texts:PMenuTextLines absolute MenuTextTablePointer;
  Entries:Pointer absolute MenuEntriesOffset;
  Mode:Integer absolute MenuMode;
  Selection:Integer absolute MenuSelectedIndex;
begin
  Mode:=0;
  Selection:=0;
  GetMem(Texts,$B00);
  GetMem(Entries,$7D4);
  LoadMenuText(@State);
  State.ScrollUpBitmap:=Graphics.TBitmap.Create;
  State.ScrollUpPressedBitmap:=Graphics.TBitmap.Create;
  State.ScrollDownBitmap:=Graphics.TBitmap.Create;
  State.ScrollDownPressedBitmap:=Graphics.TBitmap.Create;
  State.DecreaseBitmap:=Graphics.TBitmap.Create;
  State.DecreasePressedBitmap:=Graphics.TBitmap.Create;
  State.IncreaseBitmap:=Graphics.TBitmap.Create;
  State.IncreasePressedBitmap:=Graphics.TBitmap.Create;
  State.ScrollLeftBitmap:=Graphics.TBitmap.Create;
  State.ScrollRightBitmap:=Graphics.TBitmap.Create;
  State.MenuButtonBitmap:=Graphics.TBitmap.Create;
  State.MenuButtonPressedBitmap:=Graphics.TBitmap.Create;
  State.CloseBitmap:=Graphics.TBitmap.Create;
  State.ClosePressedBitmap:=Graphics.TBitmap.Create;
  State.MenuOffBitmap:=Graphics.TBitmap.Create;
  State.BackgroundBitmap:=Graphics.TBitmap.Create;
  State.BackgroundBitmap.LoadFromFile(PString(@G4F98)^+'menu.bmp');
  State.ScrollUpBitmap.LoadFromFile(PString(@G4F98)^+'menuscu.bmp');
  State.ScrollUpPressedBitmap.LoadFromFile(PString(@G4F98)^+'menuscup.bmp');
  State.ScrollDownBitmap.LoadFromFile(PString(@G4F98)^+'menuscd.bmp');
  State.ScrollDownPressedBitmap.LoadFromFile(PString(@G4F98)^+'menuscdp.bmp');
  State.DecreaseBitmap.LoadFromFile(PString(@G4F98)^+'ibblnk.bmp');
  State.DecreasePressedBitmap.LoadFromFile(PString(@G4F98)^+'ibblnkpr.bmp');
  State.IncreaseBitmap.LoadFromFile(PString(@G4F98)^+'ibbrts.bmp');
  State.IncreasePressedBitmap.LoadFromFile(PString(@G4F98)^+'ibbrtspr.bmp');
  State.ScrollLeftBitmap.LoadFromFile(PString(@G4F98)^+'menuscli.bmp');
  State.ScrollRightBitmap.LoadFromFile(PString(@G4F98)^+'menuscrl.bmp');
  State.MenuButtonBitmap.LoadFromFile(PString(@G4F98)^+'menubu.bmp');
  State.MenuButtonPressedBitmap.LoadFromFile(PString(@G4F98)^+'menubupr.bmp');
  State.CloseBitmap.LoadFromFile(PString(@G4F98)^+'menuexit.bmp');
  State.ClosePressedBitmap.LoadFromFile(PString(@G4F98)^+'menuexpr.bmp');
  State.MenuOffBitmap.LoadFromFile(PString(@G4F98)^+'menuaus.bmp');
  DataVal.MenuInitScroll16.Invoke(@State.ScrollUpBitmap,@State.ScrollDownBitmap,
    @State.ScrollUpPressedBitmap,@State.ScrollDownPressedBitmap,
    @State.ScrollLeftBitmap,@State.ScrollRightBitmap,299,49,16,197,Ofs(DataVal.MenuScrollVMT),@State.ScrollBar);
  State.ScrollBar.Minimum:=0;
  State.ScrollBar.Value:=0;
  DataVal.BitmapButtonConstructor.Invoke(@State.MenuButtonBitmap,@State.MenuButtonPressedBitmap,Texts^[9],9,8,261,80,20,
    Ofs(DataVal.MenuPurchaseButtonVMT),@State.PurchaseButton);
  DataVal.BitmapButtonConstructor.Invoke(@State.MenuButtonBitmap,@State.MenuButtonPressedBitmap,Texts^[10],9,96,261,80,20,
    Ofs(DataVal.MenuLocateButtonVMT),@State.LocateButton);
  DataVal.BitmapButtonConstructor.Invoke(@State.DecreaseBitmap,@State.DecreasePressedBitmap,'',9,182,265,16,16,
    Ofs(DataVal.MenuDecreaseButtonVMT),@State.DecreaseButton);
  DataVal.BitmapButtonConstructor.Invoke(@State.IncreaseBitmap,@State.IncreasePressedBitmap,'',9,267,265,16,16,
    Ofs(DataVal.MenuIncreaseButtonVMT),@State.IncreaseButton);
  DataVal.BitmapButtonConstructor.Invoke(@ShutdownObjects[0],@ShutdownObjects[1],'',9,0,0,16,16,
    Ofs(DataVal.MenuCloseButtonVMT),@State.CloseButton);
  MenuControlNoOp(@State);
  TForm(@State).Height:=320;
  TForm(@State).Width:=320;
  TControl(State.Image).Height:=320;
  TControl(State.Image).Width:=320;
  TControl(State.Image).Top:=0;
  TControl(State.Image).Left:=0;
  TForm(@State).Top:=(Integer(W54FE)-State.Height) div 2;
  TForm(@State).Left:=(Integer(W54FC)-State.Width) div 2;
end;

{ ADDRESS: MAIN 0x00101b24 }
procedure ReleaseMenuResources(Window: Pointer);
type
  TMenuResourceView = packed record
    Pad0: array[0..$17F] of Byte;
    ButtonBitmaps: array[0..14] of TObject;
    Pad1BC: array[$1BC..$735] of Byte;
    BackgroundBitmap: TObject;
  end;
  PMenuResourceView = ^TMenuResourceView;
var
  TextLines: Pointer absolute MenuTextTablePointer;
  Entries: Pointer absolute MenuEntriesOffset;
begin
  FreeMem(TextLines, $B00);
  FreeMem(Entries, $7D4);
  PMenuResourceView(Window)^.ButtonBitmaps[0].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[1].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[2].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[3].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[4].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[5].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[6].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[7].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[8].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[9].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[10].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[11].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[12].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[13].Free;
  PMenuResourceView(Window)^.ButtonBitmaps[14].Free;
  PMenuResourceView(Window)^.BackgroundBitmap.Free;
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
  if IsValidPackedMapPoint(MAP.PLong22(@W605A)^) then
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
type
  TPair16 = packed record LowWord, HighWord: Word; end;
var
  Point: SEG15.TConstructionPoint;
begin
  if G634C <> 0 then
    Proc15_2396(G6346, G6344, TPair16(P6348).HighWord,
      TPair16(P6348).LowWord, Point, 1);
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
  Mode:Integer absolute MenuMode;
  Index:Integer absolute MenuSelectedIndex;
begin
  Press.Address := @HandleSliderMouseDown;
  PMenuWindowState(Self)^.Dragging := 0;
  if ssLeft in Shift then
  begin
    if (X >= 8) and (X <= 283) and (Y >= 287) and (Y <= 312) then
    begin
      Mode := (X-8) div 25;
      if Mode >= 7 then Inc(Mode);
      DrawMenuModeHeader(Mode);
      TControl(PMenuWindowState(Self)^.Image).Refresh;
    end;
    if (X >= 8) and (X <= 300) and (Y >= 48) and (Y <= 240) then
    begin
      Index := ((Y-48) div 16)+PScroll16(Self)^.Value;
      DrawMenuRows(Mode);
      TControl(PMenuWindowState(Self)^.Image).Refresh;
    end;
    if Press.Read(X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.ScrollBar) or
      PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.PurchaseButton.VmtOffset))^.MouseDown(
        X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.PurchaseButton) or
      PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.LocateButton.VmtOffset))^.MouseDown(
        X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.LocateButton) or
      PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.DecreaseButton.VmtOffset))^.MouseDown(
        X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.DecreaseButton) or
      PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.IncreaseButton.VmtOffset))^.MouseDown(
        X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.IncreaseButton) or
      PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.CloseButton.VmtOffset))^.MouseDown(
        X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.CloseButton) then
      TControl(PMenuWindowState(Self)^.Image).Refresh
    else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
    begin
      PMenuWindowState(Self)^.Dragging := 1;
      GetCursorPos(PDrag16(Self)^.Offset);
      PDrag16(Self)^.Offset.X := PDrag16(Self)^.Offset.X-Left;
      PDrag16(Self)^.Offset.Y := PDrag16(Self)^.Offset.Y-Top;
      if PMenuWindowState(Self)^.Collapsed = 0 then
      begin
        PMenuWindowState(Self)^.ExpandedHeight := Height;
        Height := 16;
      end;
      PMenuWindowState(Self)^.Collapsed := Byte(ssDouble in Shift);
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
  Move.Address := @HandleSliderMouseMove;
  if (Shift = [ssLeft]) and Move.Read(X,Y,PMenuWindowState(Self)^.Image,
    @PMenuWindowState(Self)^.ScrollBar) then
    TControl(PMenuWindowState(Self)^.Image).Refresh;
  if (PMenuWindowState(Self)^.Dragging <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(PDrag16(Self)^.Position);
    Left := MinInt32(Integer(W54FC)-Width,
      MaxInt32(0,PDrag16(Self)^.Position.X-PDrag16(Self)^.Offset.X));
    Top := MinInt32(Integer(W54FE)-Height,
      MaxInt32(0,PDrag16(Self)^.Position.Y-PDrag16(Self)^.Offset.Y));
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
  Release.Address := @HandleSliderMouseUp;
  if Release.Read(X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.ScrollBar) or
    PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.PurchaseButton.VmtOffset))^.MouseUp(
      X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.PurchaseButton) or
    PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.LocateButton.VmtOffset))^.MouseUp(
      X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.LocateButton) or
    PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.DecreaseButton.VmtOffset))^.MouseUp(
      X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.DecreaseButton) or
    PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.IncreaseButton.VmtOffset))^.MouseUp(
      X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.IncreaseButton) or
    PMenuControlDispatch(Ptr(DSeg,PMenuWindowState(Self)^.CloseButton.VmtOffset))^.MouseUp(
      X,Y,PMenuWindowState(Self)^.Image,@PMenuWindowState(Self)^.CloseButton) then
    TControl(PMenuWindowState(Self)^.Image).Refresh
  else if (PMenuWindowState(Self)^.Dragging <> 0) and (PMenuWindowState(Self)^.Collapsed = 0) then
    Height := PMenuWindowState(Self)^.ExpandedHeight;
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
  Menu:Pointer absolute MenuWindowOffset;
  Mode:Integer absolute MenuMode;
  Index:Integer absolute MenuSelectedIndex;
  Limit:Integer absolute MenuLastEntryIndex;
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B,$20: HideMenu(@PMenuWindowState(Self)^);
      $52: begin
        PMenuControlDispatch(Ptr(DSeg,
          PMenuWindowState(Self)^.PurchaseButton.VmtOffset))^.Activate(@PMenuWindowState(Self)^.PurchaseButton);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $25: begin
        if Mode=0 then Mode:=11 else Dec(Mode);
        if Mode=7 then Mode:=6;
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $27: begin
        if Mode=11 then Mode:=0 else Inc(Mode);
        if Mode=7 then Mode:=8;
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $26: begin
        if Index>0 then Dec(Index);
        DrawMenuModeHeader(Mode);
        if LongInt(Index)>PScroll16(Menu)^.Value then
        begin
          PScroll16(Menu)^.Value:=MinInt32(LongInt(Index),LongInt(Limit-11));
          PMenuControlDispatch(Ptr(DSeg,PDispatchOffset16(@PMenuWindowState(Menu)^.ScrollBar)^.Value))^.Draw(
            PMenuWindowState(Menu)^.Image,@PMenuWindowState(Menu)^.ScrollBar);
        end;
        DrawMenuRows(Index);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $28: begin
        if Index<Limit then Inc(Index);
        DrawMenuModeHeader(Mode);
        if Index>=11 then
        begin
          PScroll16(Menu)^.Value:=MinInt32(LongInt(Index-11),LongInt(Limit));
          PMenuControlDispatch(Ptr(DSeg,PDispatchOffset16(@PMenuWindowState(Menu)^.ScrollBar)^.Value))^.Draw(
            PMenuWindowState(Menu)^.Image,@PMenuWindowState(Menu)^.ScrollBar);
        end;
        DrawMenuRows(Index);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $BB,$6B: begin
        PMenuControlDispatch(Ptr(DSeg,
          PMenuWindowState(Self)^.IncreaseButton.VmtOffset))^.Activate(@PMenuWindowState(Self)^.IncreaseButton);
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $BD,$6D: begin
        PMenuControlDispatch(Ptr(DSeg,
          PMenuWindowState(Self)^.DecreaseButton.VmtOffset))^.Activate(@PMenuWindowState(Self)^.DecreaseButton);
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $0D: begin
        PMenuControlDispatch(Ptr(DSeg,
          PMenuWindowState(Self)^.LocateButton.VmtOffset))^.Activate(@PMenuWindowState(Self)^.LocateButton);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
    end
  else if (Shift=[ssAlt]) and (Key=$73) then
  begin
    Key:=$FF;
    HideMenu(@PMenuWindowState(Self)^);
  end;
end;
{ Synthetic CallersInit16 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
