unit ubermenu;
{ Reconstructed Pascal unit for German code segment 16 (15517 bytes).
  Role: form Tumenuform (component count 1).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
  TMenuScrollBar = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TMenuPurchaseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMenuLocateButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMenuDecreaseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMenuIncreaseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMenuCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMenuButtonState = packed record
    Left, Top, Height, Width: Integer;
    Enabled: Byte;
    VmtOffset: Word;
    UnknownData0B: array[0..266] of Byte;
  end;
  TMenuImageView = packed record
    Pad: array[0..1] of Byte;
  end;
  PMenuImageView = ^TMenuImageView;
  TMenuScrollState=packed record
    SliderPrefixBeforeMinimum:array[0..$23]of Byte;
    Minimum:LongInt;
    Maximum:LongInt;
    Value:LongInt;
    SliderTailAfterValue:array[0..13]of Byte;
  end;
  TMenuWindowState = packed record
    Pad0:array[0..$21]of Byte;
    Width,Height:Integer;
    PadBeforeImage:array[0..$155]of Byte;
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
    DragOffset,DragPosition:WinTypes.TPoint;
    ExpandedHeight: Word;
    Collapsed: Byte;
    BackgroundBitmap:Graphics.TBitmap;
    ScrollBar:TMenuScrollState;
  end;
  PMenuWindowState = ^TMenuWindowState;
  { Call view only: no instance or VMT of this type is constructed. }
  TMenuControlCalls=object
    TopLowByte, TopHighByte, LeftLowByte, LeftHighByte: Byte;
    WidthLowByte, WidthHighByte, HeightLowByte, HeightHighByte, Enabled: Byte;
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
procedure DrawMenuRows(SelectedMode:Word);
procedure MenuControlNoOp(UnusedReceiver:Pointer);
procedure HideMenu(Window: Pointer);
procedure ShowMenu(var State:TMenuWindowState);
procedure LoadMenuText(UnusedReceiver:Pointer);
procedure InitializeMenu(var State:TMenuWindowState);
procedure ReleaseMenuResources(Window: Pointer);
function CanExtendConstructionDragLine(TileX,TileY:Word):Boolean;
function CanPlaceConstructionGroundTile(TileX, TileY: Word): Boolean;
function CanPlaceConstructionCrossingTile(TileX, TileY: Word): Boolean;
procedure PlaceConstructionGroundTile(TileX, TileY: Word);
procedure RefreshAdjacentConstructionTiles(TileX, TileY: Word);
procedure BeginConstructionLineDrag;
procedure PlaceSelectedConstructionLine;
function TryPlaceOwnedTileLine(Owner,SX,SY,EX,EY:Byte; var LastX,LastY:Byte;var NewCount:LongInt):Boolean;
procedure WriteConstructionDragState(var Stream: File);
procedure ReadConstructionDragState(var Stream: File);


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

{$I UBERMENU.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, DUMMY, BACKGROU, BAUMENU, SCHIRM, ENDE, GFX, WAVEFX, SCHLUSS, WORLDOBJ, CREDIT,
  SOUND, MAP;
{$ELSE}
uses WinProcs, BACKGROU, DUMMY, BAUMENU, SCHIRM, ENDE, GFX, SCHLUSS, WORLDOBJ, CREDIT, SOUND, MAP;
{$ENDIF}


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
  TMenuRefreshView = packed record
    Pad: array[0..$28] of Byte;
    RefreshGateByte: Byte;
    SkippedBeforeImage: array[$2A..$17B] of Byte;
    Image: TControl;
  end;
  PMenuRefreshView = ^TMenuRefreshView;
var
  State: PMenuRefreshView absolute MenuWindowOffset;
begin
  if State^.RefreshGateByte <> 0 then
  begin
    DrawMenuRows(MenuMode);
    State^.Image.Refresh;
  end;
end;

{ ADDRESS: MAIN 0x0010014c }
procedure TMenuPurchaseButton.Activate;
type
  TMenuEntryPointerWords = packed record
    LowWord, HighWord: Word;
  end;
  TMenuEntryPointerTable = array[0..0] of TMenuEntryPointerWords;
  PMenuEntryPointerTable = ^TMenuEntryPointerTable;
var
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PMenuEntryPointerTable absolute MenuEntriesOffset;
begin
  if Index <= Limit then
  begin
    PurchaseItem(Pointer(Entries^[Index]), 1);
    DrawMenuRows(MenuMode);
  end;
end;


{ ADDRESS: MAIN 0x0010017f }
procedure TMenuLocateButton.Activate;
{ shortcut: legacy Word pair reloads the receiver; revisit DATWIN pointer typing. }
type
  PMenuEntryLocationView = ^TMenuEntryLocationView;
  TMenuEntryLocationView = packed record
    PadBeforeTileX: array[0..2]of Byte;
    TileX, TileY: Integer;
  end;
  TMenuLocationTable = array[0..0]of PMenuEntryLocationView;
  PMenuLocationTable = ^TMenuLocationTable;
var
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PMenuLocationTable absolute MenuEntriesOffset;
begin
  if Index <= Limit then
    with Entries^[Index]^ do
      RecenterMainMapViewport(TileX, TileY, @SCHIRM.TMainWindowStateView(MainScreenFormPtr^));
end;

{ ADDRESS: MAIN 0x001001b2 }
procedure TMenuDecreaseButton.Activate;
type
  TMenuEntryPriceView = packed record
    PadBeforeFee: array[0..$11] of Byte;
    Fee, Price: LongInt;
  end;
  PMenuEntryPriceView = ^TMenuEntryPriceView;
  TMenuPriceTable = array[0..0] of PMenuEntryPriceView;
  PMenuPriceTable = ^TMenuPriceTable;
var
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PMenuPriceTable absolute MenuEntriesOffset;
begin
  if Index <= Limit then
  begin
    case MenuMode of
      0, 1:
        with Entries^[Index]^ do
          Fee := StepFeeDown(Fee);
    else
      with Entries^[Index]^ do
        Price := StepPriceDown(Price);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: MAIN 0x00100235 }
procedure TMenuIncreaseButton.Activate;
type
  TMenuEntryPricingView = packed record
    BuildingKind: Byte;
    PadBeforeFee: array[$1..$11]of Byte;
    Fee, Price: LongInt;
  end;
  PMenuEntryPricingView = ^TMenuEntryPricingView;
  TMenuPricingTable = array[0..0]of PMenuEntryPricingView;
  PMenuPricingTable = ^TMenuPricingTable;
var
  Index: Integer absolute MenuSelectedIndex;
  Limit: Integer absolute MenuLastEntryIndex;
  Entries: PMenuPricingTable absolute MenuEntriesOffset;
begin
  if Index <= Limit then
  begin
    case MenuMode of
      0,1:
        begin
          with Entries^[Index]^ do Fee := StepFeeUp(Fee);
        end;
    else
      with Entries^[Index]^ do Price := DATEN.StepPriceUp(Price, BuildingKind);
    end;
    DrawMenuRows(MenuMode);
  end;
end;

{ ADDRESS: MAIN 0x001002bc }
procedure TMenuCloseButton.Activate;
type
  PByteValue = ^Byte;
var
  Menu: Pointer absolute MenuWindowOffset;
begin
  HideMenu(@PByteValue(Menu)^);
  ReleaseMenuResources(@PByteValue(Menu)^);
end;

{ ADDRESS: MAIN 0x001002d9 }
procedure DrawMenuRows(SelectedMode:Word);
type
  PUpperMenuNode=^TUpperMenuNode;
  TUpperMenuNode=packed record
    Kind:Byte;
    Pad1:array[0..1]of Byte;
    X,Y:Integer;
    State:Byte;
    Next:PUpperMenuNode;
    PadC:array[0..3]of Byte;
    Value10:Integer;
    Cost12:LongInt;
  end;
  TUpperMenuNodeB=packed record
    Kind:Byte;
    Pad1:array[0..1]of Byte;
    X,Y:Integer;
    State:Byte;
    Next:PUpperMenuNode;
    PadC:array[$C..$14]of Byte;
    Percent15:Byte;
    Cost16:LongInt;
  end;
  PUpperMenuNodeB=^TUpperMenuNodeB;
  TUpperMenuKind=packed record
    Pad0:array[0..5]of Byte;
    Weight:Integer;
    Pad8:array[0..1]of Byte;
    Category:Word;
    PadC:array[$C..$13]of Byte;
  end;
  TUpperMenuKinds=array[0..0]of TUpperMenuKind;
  PUpperMenuKinds=^TUpperMenuKinds;
  TUpperMenuFactor=packed record
    Pad0:array[0..3]of Byte;
    Value:LongInt;
    Pad8:array[8..15]of Byte;
  end;
  TUpperMenuFactors=array[0..0]of TUpperMenuFactor;
  PUpperMenuFactors=^TUpperMenuFactors;
  TUpperMenuNames=array[0..0]of String[255];
  PUpperMenuNames=^TUpperMenuNames;
  TUpperMenuEntries=array[0..0]of Pointer;
  PUpperMenuEntries=^TUpperMenuEntries;
  TMenuRowColorView=packed record
    Prefix:array[0..$17B]of Byte;
    Values:array[Boolean]of Word;
  end;
var
  Colors:TMenuRowColorView absolute SCHLUSS.Data3200;
  Unused:Integer;
  A,B:PUpperMenuNode;
  Count,Index:Integer;
  Menu:PMenuWindowState absolute MenuWindowOffset;
  Mode:Word absolute MenuMode;
  Selected:Integer absolute MenuSelectedIndex;
  Entries:PUpperMenuEntries absolute MenuEntriesOffset;
  Last:Integer absolute MenuLastEntryIndex;
  RootA:PUpperMenuNode absolute FirstRegionChildHeadOffset;
  RootB:PUpperMenuNode absolute SecondRegionChildHeadOffset;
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
          if (Count<=500) and (TileOwnerIdMap^[X,Y]=1) and
            (PUpperMenuKinds(BuildingAttributesPtr)^[Kind].Category=Mode) then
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
        if (Count<=500) and (TileOwnerIdMap^[X,Y]=1) and
          (PUpperMenuKinds(BuildingAttributesPtr)^[Kind].Category=Mode) then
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
        0,1:with PUpperMenuNode(Entries^[Index])^ do
        begin
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],8,Count*16+48,100,0,0,
            PUpperMenuNames(BuildingShortNamesPtr)^[Kind]);
          BitBlt(TImage(Menu^.Image).Canvas.Handle,108,Count*16+47,32,16,
            Menu^.MenuOffBitmap.Canvas.Handle,
            (9-(((LongInt(Value10)*100 div PUpperMenuKinds(BuildingAttributesPtr)^[Kind].Weight)-1) div 10))*32,0,
            $00CC0020);
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],108,Count*16+48,32,0,1,
            IntToStr(LongInt(Value10)*100 div PUpperMenuKinds(BuildingAttributesPtr)^[Kind].Weight));
          BitBlt(TImage(Menu^.Image).Canvas.Handle,180,Count*16+47,32,16,
            Menu^.MenuOffBitmap.Canvas.Handle,
            (9-(((LongInt(State)*100 div 127)-1) div 10))*32,0,$00CC0020);
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],180,Count*16+48,32,0,1,
            IntToStr(LongInt(State)*100 div 127));
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],190,Count*16+48,100,0,2,
            GFX.FormatScaledInteger(LongInt(Value10)*Cost12-PUpperMenuFactors(BuildingPricesPtr)^[Kind].Value));
        end;
      else
        with PUpperMenuNodeB(Entries^[Index])^ do
        begin
          DrawBitmapText(Menu^.Image,Colors.Values[Index=Selected],8,Count*16+48,100,0,0,
            PUpperMenuNames(BuildingShortNamesPtr)^[Kind]);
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
            GFX.FormatScaledInteger(LongInt(Percent15)*Cost16 div 100-PUpperMenuFactors(BuildingPricesPtr)^[Kind].Value));
        end;
      end;
  end;
  if Selected<=Last then
    case Mode of
      0,1:with PUpperMenuNode(Entries^[Selected])^ do
        DrawBitmapText(Menu^.Image,9,200,265,67,0,1,GFX.FormatScaledInteger(Cost12 div 4));
    else
      with PUpperMenuNodeB(Entries^[Selected])^ do
        DrawBitmapText(Menu^.Image,9,200,265,67,0,1,
          GFX.FormatScaledHundredths(((Cost16*100) div 30) div PUpperMenuKinds(BuildingAttributesPtr)^[Kind].Weight));
    end;
end;


{ ADDRESS: MAIN 0x00100be9 }
procedure TMenuScrollBar.Activate;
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
  TUpperMenuBitmaps = packed record
    Pad: array[0..$21]of Byte;
    Bitmap6006,Bitmap600A:Graphics.TBitmap;
  end;
  TMenuTextLines = array[0..10]of String[255];
  PMenuTextLines = ^TMenuTextLines;
  TUpperMenuPlayer = packed record
    Pad: array[0..3]of Byte;
    Name: PString;
  end;
var
  I: Integer;
  SourceDC: Word;
  Menu: PMenuHeaderView absolute MenuWindowOffset;
  Bitmaps: TUpperMenuBitmaps absolute SharedBitmapStorage;
  Texts: PMenuTextLines absolute MenuTextTablePointer;
  Player: TUpperMenuPlayer absolute SharedTextPointerStorage;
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
  TUpperMenuPlayer=packed record
    Pad:array[0..3]of Byte;
    Name:^String;
  end;
var
  Texts:PMenuTextLines absolute MenuTextTablePointer;
  Player:TUpperMenuPlayer absolute SharedTextPointerStorage;
  Mode:Word absolute MenuMode;
  Menu:Pointer absolute MenuWindowOffset;
begin
  InitializeMenu(State);
  TForm(@State).Top:=(Integer(DisplayHeight)-State.Height) div 2;
  TForm(@State).Left:=(Integer(DisplayWidth)-State.Width) div 2;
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
  State.BackgroundBitmap.LoadFromFile(BitmapDirectory+'menu.bmp');
  State.ScrollUpBitmap.LoadFromFile(BitmapDirectory+'menuscu.bmp');
  State.ScrollUpPressedBitmap.LoadFromFile(BitmapDirectory+'menuscup.bmp');
  State.ScrollDownBitmap.LoadFromFile(BitmapDirectory+'menuscd.bmp');
  State.ScrollDownPressedBitmap.LoadFromFile(BitmapDirectory+'menuscdp.bmp');
  State.DecreaseBitmap.LoadFromFile(BitmapDirectory+'ibblnk.bmp');
  State.DecreasePressedBitmap.LoadFromFile(BitmapDirectory+'ibblnkpr.bmp');
  State.IncreaseBitmap.LoadFromFile(BitmapDirectory+'ibbrts.bmp');
  State.IncreasePressedBitmap.LoadFromFile(BitmapDirectory+'ibbrtspr.bmp');
  State.ScrollLeftBitmap.LoadFromFile(BitmapDirectory+'menuscli.bmp');
  State.ScrollRightBitmap.LoadFromFile(BitmapDirectory+'menuscrl.bmp');
  State.MenuButtonBitmap.LoadFromFile(BitmapDirectory+'menubu.bmp');
  State.MenuButtonPressedBitmap.LoadFromFile(BitmapDirectory+'menubupr.bmp');
  State.CloseBitmap.LoadFromFile(BitmapDirectory+'menuexit.bmp');
  State.ClosePressedBitmap.LoadFromFile(BitmapDirectory+'menuexpr.bmp');
  State.MenuOffBitmap.LoadFromFile(BitmapDirectory+'menuaus.bmp');
  PNativeMenuScrollBar(@State.ScrollBar)^.Initialize(@State.ScrollUpBitmap,@State.ScrollDownBitmap,
    @State.ScrollUpPressedBitmap,@State.ScrollDownPressedBitmap,
    @State.ScrollLeftBitmap,@State.ScrollRightBitmap,299,49,16,197);
  State.ScrollBar.Minimum:=0;
  State.ScrollBar.Value:=0;
  PNativeMenuPurchaseButton(@State.PurchaseButton)^.Initialize(
    @State.MenuButtonBitmap,@State.MenuButtonPressedBitmap,Texts^[9],9,8,261,80,20);
  PNativeMenuLocateButton(@State.LocateButton)^.Initialize(
    @State.MenuButtonBitmap,@State.MenuButtonPressedBitmap,Texts^[10],9,96,261,80,20);
  PNativeMenuDecreaseButton(@State.DecreaseButton)^.Initialize(
    @State.DecreaseBitmap,@State.DecreasePressedBitmap,'',9,182,265,16,16);
  PNativeMenuIncreaseButton(@State.IncreaseButton)^.Initialize(
    @State.IncreaseBitmap,@State.IncreasePressedBitmap,'',9,267,265,16,16);
  PNativeMenuCloseButton(@State.CloseButton)^.Initialize(
    @ShutdownObjects[0],@ShutdownObjects[1],'',9,0,0,16,16);
  MenuControlNoOp(@State);
  TForm(@State).Height:=320;
  TForm(@State).Width:=320;
  TControl(State.Image).Height:=320;
  TControl(State.Image).Width:=320;
  TControl(State.Image).Top:=0;
  TControl(State.Image).Left:=0;
  TForm(@State).Top:=(Integer(DisplayHeight)-State.Height) div 2;
  TForm(@State).Left:=(Integer(DisplayWidth)-State.Width) div 2;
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

{ ADDRESS: ENGLISH 0x00111c3b }
{ ADDRESS: MAIN 0x00101c3b }
procedure Tumenuform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Mode:Integer absolute MenuMode;
  Index:Integer absolute MenuSelectedIndex;
{$IFDEF ENGLISH}
  PreviousMode:Integer;
{$ENDIF}
begin
  PMenuWindowState(Self)^.Dragging := 0;
  if ssLeft in Shift then
  begin
    if (X >= 8) and (X <= {$IFDEF ENGLISH}282{$ELSE}283{$ENDIF}) and (Y >= 287) and (Y <= 312) then
    begin
{$IFDEF ENGLISH}
      PreviousMode:=Mode;
{$ENDIF}
      Mode := (X-8) div 25;
      if Mode >= 7 then Inc(Mode);
{$IFDEF ENGLISH}
      if PreviousMode<>Mode then Index:=0;
{$ENDIF}
      DrawMenuModeHeader(Mode);
      TControl(PMenuWindowState(Self)^.Image).Refresh;
    end;
    if (X >= 8) and (X <= 300) and (Y >= 48) and (Y <= 240) then
    begin
      Index := ((Y-48) div 16)+PMenuWindowState(Self)^.ScrollBar.Value;
      DrawMenuRows(Mode);
      TControl(PMenuWindowState(Self)^.Image).Refresh;
    end;
    if UIBASE.HandleSliderMouseDown(X,Y,PMenuWindowState(Self)^.Image,PMenuWindowState(Self)^.ScrollBar) or
      TMenuPurchaseButton(PMenuWindowState(Self)^.PurchaseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuLocateButton(PMenuWindowState(Self)^.LocateButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuDecreaseButton(PMenuWindowState(Self)^.DecreaseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuIncreaseButton(PMenuWindowState(Self)^.IncreaseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuCloseButton(PMenuWindowState(Self)^.CloseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) then
      TControl(PMenuWindowState(Self)^.Image).Refresh
    else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
    begin
      PMenuWindowState(Self)^.Dragging := 1;
      GetCursorPos(PMenuWindowState(Self)^.DragOffset);
      PMenuWindowState(Self)^.DragOffset.X := PMenuWindowState(Self)^.DragOffset.X-Left;
      PMenuWindowState(Self)^.DragOffset.Y := PMenuWindowState(Self)^.DragOffset.Y-Top;
      if PMenuWindowState(Self)^.Collapsed = 0 then
      begin
        PMenuWindowState(Self)^.ExpandedHeight := Height;
        Height := 16;
      end;
      PMenuWindowState(Self)^.Collapsed := Byte(ssDouble in Shift);
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x00111e69 }
{ ADDRESS: MAIN 0x00101e54 }
procedure Tumenuform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (Shift = [ssLeft]) and UIBASE.HandleSliderMouseMove(X,Y,PMenuWindowState(Self)^.Image,
    PMenuWindowState(Self)^.ScrollBar) then
    TControl(PMenuWindowState(Self)^.Image).Refresh;
  if (PMenuWindowState(Self)^.Dragging <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(PMenuWindowState(Self)^.DragPosition);
    Left := MinInt32(Integer(DisplayWidth)-Width,
      MaxInt32(0,PMenuWindowState(Self)^.DragPosition.X-PMenuWindowState(Self)^.DragOffset.X));
    Top := MinInt32(Integer(DisplayHeight)-Height,
      MaxInt32(0,PMenuWindowState(Self)^.DragPosition.Y-PMenuWindowState(Self)^.DragOffset.Y));
  end;
end;

{ ADDRESS: ENGLISH 0x00111f2d }
{ ADDRESS: MAIN 0x00101f18 }
procedure Tumenuform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if UIBASE.HandleSliderMouseUp(X,Y,PMenuWindowState(Self)^.Image,PMenuWindowState(Self)^.ScrollBar) or
    TMenuPurchaseButton(PMenuWindowState(Self)^.PurchaseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuLocateButton(PMenuWindowState(Self)^.LocateButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuDecreaseButton(PMenuWindowState(Self)^.DecreaseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuIncreaseButton(PMenuWindowState(Self)^.IncreaseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuCloseButton(PMenuWindowState(Self)^.CloseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) then
    TControl(PMenuWindowState(Self)^.Image).Refresh
  else if (PMenuWindowState(Self)^.Dragging <> 0) and (PMenuWindowState(Self)^.Collapsed = 0) then
    Height := PMenuWindowState(Self)^.ExpandedHeight;
end;

{ ADDRESS: ENGLISH 0x00112040 }
{ ADDRESS: MAIN 0x0010202b }
procedure Tumenuform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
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
        TMenuPurchaseButton(PMenuWindowState(Self)^.PurchaseButton).Activate;
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $25: begin
        if Mode=0 then Mode:=11 else Dec(Mode);
        if Mode=7 then Mode:=6;
{$IFDEF ENGLISH}
        PMenuWindowState(Menu)^.ScrollBar.Value:=0;
        Index:=0;
{$ENDIF}
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $27: begin
        if Mode=11 then Mode:=0 else Inc(Mode);
        if Mode=7 then Mode:=8;
{$IFDEF ENGLISH}
        PMenuWindowState(Menu)^.ScrollBar.Value:=0;
        Index:=0;
{$ENDIF}
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $26: begin
        if Index>0 then Dec(Index);
        DrawMenuModeHeader(Mode);
        if LongInt(Index)>PMenuWindowState(Menu)^.ScrollBar.Value then
        begin
{$IFDEF ENGLISH}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MaxInt32(0,MinInt32(LongInt(Index),LongInt(Limit-11)));
{$ELSE}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MinInt32(LongInt(Index),LongInt(Limit-11));
{$ENDIF}
          TMenuScrollBar(PMenuWindowState(Menu)^.ScrollBar).Draw(PMenuWindowState(Menu)^.Image);
        end;
        DrawMenuRows(Index);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $28: begin
        if Index<Limit then Inc(Index);
        DrawMenuModeHeader(Mode);
        if Index>=11 then
        begin
{$IFDEF ENGLISH}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MaxInt32(0,MinInt32(LongInt(Index-11),LongInt(Limit)));
{$ELSE}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MinInt32(LongInt(Index-11),LongInt(Limit));
{$ENDIF}
          TMenuScrollBar(PMenuWindowState(Menu)^.ScrollBar).Draw(PMenuWindowState(Menu)^.Image);
        end;
        DrawMenuRows(Index);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $BB,$6B: begin
        TMenuIncreaseButton(PMenuWindowState(Self)^.IncreaseButton).Activate;
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $BD,$6D: begin
        TMenuDecreaseButton(PMenuWindowState(Self)^.DecreaseButton).Activate;
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      $0D: begin
        TMenuLocateButton(PMenuWindowState(Self)^.LocateButton).Activate;
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
    end
  else if (Shift=[ssAlt]) and (Key=$73) then
  begin
    Key:=$FF;
    HideMenu(@PMenuWindowState(Self)^);
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00112316 }
{ ADDRESS: MAIN 0x001022be }
function GetConstructionBankOffset(TileX, TileY: Word): Word;
begin
  case ReadBoundedTerrainBaseKind(TileX, TileY) of
    0: GetConstructionBankOffset := 0;
    1: GetConstructionBankOffset := $0F;
    2: GetConstructionBankOffset := $5F;
    3: GetConstructionBankOffset := $5F;
    4, 5: GetConstructionBankOffset := $1E;
  else
    GetConstructionBankOffset := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0010232a }
function SelectConnectedConstructionTile(TileX, TileY: Word): Word;
var
  N: Word;
  M: Word;
begin
  N := 0;
  if ReadBoundedTerrainBaseKind(TileX, TileY) >= $37 then
  begin
    M := ReadBoundedTerrainBaseKind(TileX, TileY);
    case ReadBoundedTerrainBaseKind(TileX, TileY) of
      $3B:
      begin
        M := $37;
        StructureTileKindMap^[TileX, TileY] := $0B;
        TileVisualVariantMap^[TileX, TileY] := 0;
      end;
      $3C:
      begin
        M := $39;
        StructureTileKindMap^[TileX, TileY] := $0B;
        TileVisualVariantMap^[TileX, TileY] := 2;
      end;
      $3D:
      begin
        M := $38;
        StructureTileKindMap^[TileX, TileY] := $0B;
        TileVisualVariantMap^[TileX, TileY] := 1;
      end;
      $3E:
      begin
        M := $3A;
        StructureTileKindMap^[TileX, TileY] := $0B;
        TileVisualVariantMap^[TileX, TileY] := 3;
      end;
    end;
    SelectConnectedConstructionTile := M;
  end
  else
  begin
    MAP.RefreshTerrainTile(Lo(TileX), Lo(TileY));
    if ((ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= $0A) and (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= $3A)) or
       ((ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= $5F) and (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= $64)) then
      N := N + 1;
    if ((ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= $0A) and (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= $3A)) or
       ((ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= $5F) and (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= $64)) then
      N := N + 2;
    if ((ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= $0A) and (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= $3A)) or
       ((ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= $5F) and (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= $64)) then
      N := N + 4;
    if ((ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= $0A) and (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= $3A)) or
       ((ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= $5F) and (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= $64)) then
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
    SelectConnectedConstructionTile := GetConstructionBankOffset(TileX, TileY) + M;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0010261a }
function SelectConstructionCrossingTile(TileX, TileY: Word): Word;
var
  N: Word;
  M: Word;
begin
  N := 0;
  M := ReadBoundedTerrainBaseKind(TileX, TileY);
  case ReadBoundedTerrainSlopeKind(TileX, TileY) of
    $10:
      if (((ReadBoundedTileVisualVariant(TileX + 1, TileY) = 4) or (ReadBoundedTileVisualVariant(TileX + 1, TileY) = 0) or
           (ReadBoundedTileVisualVariant(TileX + 1, TileY) = 2)) and
          (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= $5F) and
          (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= $64)) or
         (((ReadBoundedTileVisualVariant(TileX - 1, TileY) = 4) or (ReadBoundedTileVisualVariant(TileX - 1, TileY) = 0) or
           (ReadBoundedTileVisualVariant(TileX - 1, TileY) = 2)) and
          (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= $5F) and
          (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= $64)) then
      begin
        M := $63;
        StructureTileKindMap^[TileX, TileY] := $34;
        TileVisualVariantMap^[TileX, TileY] := 4;
      end
      else
      begin
        M := $64;
        StructureTileKindMap^[TileX, TileY] := $34;
        TileVisualVariantMap^[TileX, TileY] := 5;
      end;
    0:
    begin
      M := $5F;
      StructureTileKindMap^[TileX, TileY] := $34;
      TileVisualVariantMap^[TileX, TileY] := 0;
    end;
    1:
    begin
      M := $60;
      StructureTileKindMap^[TileX, TileY] := $34;
      TileVisualVariantMap^[TileX, TileY] := 1;
    end;
    2:
    begin
      M := $61;
      StructureTileKindMap^[TileX, TileY] := $34;
      TileVisualVariantMap^[TileX, TileY] := 2;
    end;
    3:
    begin
      M := $62;
      StructureTileKindMap^[TileX, TileY] := $34;
      TileVisualVariantMap^[TileX, TileY] := 3;
    end;
  end;
  SelectConstructionCrossingTile := M;
end;
{$F+}

{ ADDRESS: MAIN 0x00102831 }
function CanExtendConstructionDragLine(TileX,TileY:Word):Boolean;
begin
  if ((ReadBoundedStructureTileKind(TileX,TileY)=$FF) or (ReadBoundedStructureTileKind(TileX,TileY)=$C)) and
    (ReadBoundedTerrainBaseKind(TileX,TileY)<>3) and (ReadBoundedTerrainBaseKind(TileX,TileY)<>2) and
    ((PointerInput.DragStartTerrainKind=0) or
     (PointerInput.DragStartTerrainKind=1) or
     (PointerInput.DragStartTerrainKind=4) or
     (PointerInput.DragStartTerrainKind=5) or
     ((PointerInput.DragStartTerrainKind>=$A) and
       (PointerInput.DragStartTerrainKind<=$3A)) or
     ((PointerInput.DragStartTerrainKind>=$3B) and
       (PointerInput.DragStartTerrainKind<=$3E))) then
  begin
    if ReadBoundedTerrainSlopeKind(TileX,TileY)<>$10 then
      case ReadBoundedTerrainSlopeKind(TileX,TileY) of
        0:if DragPreviewStartY=TileY then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
        1:if DragPreviewStartX=TileX then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
        2:if DragPreviewStartY=TileY then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
        3:if DragPreviewStartX=TileX then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
      else CanExtendConstructionDragLine:=False;
      end
    else if ReadBoundedTerrainBaseKind(TileX,TileY)>=$3A then
      case ReadBoundedTerrainBaseKind(TileX,TileY) of
        $3B:if DragPreviewStartY=TileY then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
        $3C:if DragPreviewStartY=TileY then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
        $3D:if DragPreviewStartX=TileX then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
        $3E:if DragPreviewStartX=TileX then CanExtendConstructionDragLine:=True else CanExtendConstructionDragLine:=False;
      else CanExtendConstructionDragLine:=False;
      end
    else CanExtendConstructionDragLine:=True;
  end
  else CanExtendConstructionDragLine:=False;
end;

{ ADDRESS: MAIN 0x001029d8 }
function CanPlaceConstructionGroundTile(TileX, TileY: Word): Boolean;
begin
  if ((ReadBoundedStructureTileKind(TileX, TileY) = $FF) or (ReadBoundedStructureTileKind(TileX, TileY) = $C)) and
     ((ReadBoundedTerrainBaseKind(TileX, TileY) <> 3) and (ReadBoundedTerrainBaseKind(TileX, TileY) <> 2)) then
    if (ReadBoundedTerrainSlopeKind(TileX, TileY) = $10) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 0) or
       (ReadBoundedTerrainSlopeKind(TileX, TileY) = 1) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 2) or
       (ReadBoundedTerrainSlopeKind(TileX, TileY) = 3) then
      CanPlaceConstructionGroundTile := True
    else
      CanPlaceConstructionGroundTile := False
  else
    CanPlaceConstructionGroundTile := False;
end;

{ ADDRESS: MAIN 0x00102a82 }
function CanPlaceConstructionCrossingTile(TileX, TileY: Word): Boolean;
begin
  if (ReadBoundedTerrainBaseKind(TileX, TileY) = 3) or (ReadBoundedTerrainBaseKind(TileX, TileY) = 2) then
    if (ReadBoundedTerrainSlopeKind(TileX, TileY) = $10) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 0) or
       (ReadBoundedTerrainSlopeKind(TileX, TileY) = 1) or (ReadBoundedTerrainSlopeKind(TileX, TileY) = 2) or
       (ReadBoundedTerrainSlopeKind(TileX, TileY) = 3) then
      CanPlaceConstructionCrossingTile := True
    else
      CanPlaceConstructionCrossingTile := False
  else
    CanPlaceConstructionCrossingTile := False;
end;

{ ADDRESS: MAIN 0x00102b0c }
procedure PlaceConstructionGroundTile(TileX, TileY: Word);
begin
  if CanPlaceConstructionGroundTile(TileX, TileY) then
  begin
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = $10 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := $FF;
      TerrainBaseKindMap^[TileX, TileY] := SelectConnectedConstructionTile(TileX, TileY);
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 0 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := $FF;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + $15;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 1 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := $FF;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + $16;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 2 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := $FF;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + $17;
    end;
    if ReadBoundedTerrainSlopeKind(TileX, TileY) = 3 then
    begin
      TileVisualVariantMap^[TileX, TileY] := 0;
      StructureTileKindMap^[TileX, TileY] := $FF;
      TerrainBaseKindMap^[TileX, TileY] := GetConstructionBankOffset(TileX, TileY) + $18;
    end;
    if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) = $10) and (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= $0A) and
       (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= $3A) then
      TerrainBaseKindMap^[TileX + 1, TileY] := SelectConnectedConstructionTile(TileX + 1, TileY);
    if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) = $10) and (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= $0A) and
       (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= $3A) then
      TerrainBaseKindMap^[TileX - 1, TileY] := SelectConnectedConstructionTile(TileX - 1, TileY);
    if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) = $10) and (ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= $0A) and
       (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= $3A) then
      TerrainBaseKindMap^[TileX, TileY + 1] := SelectConnectedConstructionTile(TileX, TileY + 1);
    if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) = $10) and (ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= $0A) and
       (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= $3A) then
      TerrainBaseKindMap^[TileX, TileY - 1] := SelectConnectedConstructionTile(TileX, TileY - 1);
    PrimaryActorTileStateMap^[TileX, TileY] := $FF;
    SecondaryActorTileStateMap^[TileX, TileY] := $FF;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x00102e6a }
procedure RefreshConstructionTileAndNeighbors(TileX, TileY: Word);
begin
  if CanPlaceConstructionCrossingTile(TileX, TileY) then
  begin
    TerrainBaseKindMap^[TileX, TileY] := SelectConstructionCrossingTile(TileX, TileY);
    PrimaryActorTileStateMap^[TileX, TileY] := $FF;
    SecondaryActorTileStateMap^[TileX, TileY] := $FF;
  end;
  if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) = $10) and (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= $3A) then
    TerrainBaseKindMap^[TileX + 1, TileY] := SelectConnectedConstructionTile(TileX + 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) = $10) and (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= $3A) then
    TerrainBaseKindMap^[TileX - 1, TileY] := SelectConnectedConstructionTile(TileX - 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) = $10) and (ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= $3A) then
    TerrainBaseKindMap^[TileX, TileY + 1] := SelectConnectedConstructionTile(TileX, TileY + 1);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) = $10) and (ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= $3A) then
    TerrainBaseKindMap^[TileX, TileY - 1] := SelectConnectedConstructionTile(TileX, TileY - 1);
end;
{$F+}

{ ADDRESS: MAIN 0x0010302a }
procedure RefreshAdjacentConstructionTiles(TileX, TileY: Word);
begin
  if (ReadBoundedTerrainSlopeKind(TileX + 1, TileY) = $10) and (ReadBoundedTerrainBaseKind(TileX + 1, TileY) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX + 1, TileY) <= $3A) then
    TerrainBaseKindMap^[TileX + 1, TileY] := SelectConnectedConstructionTile(TileX + 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX - 1, TileY) = $10) and (ReadBoundedTerrainBaseKind(TileX - 1, TileY) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX - 1, TileY) <= $3A) then
    TerrainBaseKindMap^[TileX - 1, TileY] := SelectConnectedConstructionTile(TileX - 1, TileY);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY + 1) = $10) and (ReadBoundedTerrainBaseKind(TileX, TileY + 1) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX, TileY + 1) <= $3A) then
    TerrainBaseKindMap^[TileX, TileY + 1] := SelectConnectedConstructionTile(TileX, TileY + 1);
  if (ReadBoundedTerrainSlopeKind(TileX, TileY - 1) = $10) and (ReadBoundedTerrainBaseKind(TileX, TileY - 1) >= $0A) and
     (ReadBoundedTerrainBaseKind(TileX, TileY - 1) <= $3A) then
    TerrainBaseKindMap^[TileX, TileY - 1] := SelectConnectedConstructionTile(TileX, TileY - 1);
end;

{ ADDRESS: MAIN 0x00103195 }
procedure BeginConstructionLineDrag;
type
  TUpperMenuPair = packed record LowWord, HighWord: Word; end;
var
  SavedPoint: TUpperMenuPair absolute DragPreviewEndCoordBits;
begin
  UpdateHoveredMapTile;
  if IsValidPackedMapPoint(MAP.PLongIntValue(@HoveredTileX)^) then
  begin
    DragPreviewStartX := HoveredTileX;
    DragPreviewStartY := HoveredTileY;
    SavedPoint.LowWord := HoveredTileX;
    SavedPoint.HighWord := HoveredTileY;
    DragPreviewActiveFlag := 1;
    PointerInput.DragStartTerrainKind := ReadBoundedTerrainBaseKind(HoveredTileX, HoveredTileY);
    PointerInput.DragStartSlopeKind := ReadBoundedTerrainSlopeKind(HoveredTileX, HoveredTileY);
  end;
end;

{ ADDRESS: MAIN 0x001031ed }
procedure PlaceSelectedConstructionLine;
type
  TUpperMenuPair = packed record LowWord, HighWord: Word; end;
var
  Point: WORLDOBJ.TConstructionPoint;
begin
  if DragPreviewActiveFlag <> 0 then
    TryPlaceConstructionLine(DragPreviewStartY, DragPreviewStartX, TUpperMenuPair(DragPreviewEndCoordBits).HighWord,
      TUpperMenuPair(DragPreviewEndCoordBits).LowWord, Point, 1);
end;

{ ADDRESS: MAIN 0x00103216 }
function TryPlaceOwnedTileLine(Owner,SX,SY,EX,EY:Byte;
  var LastX,LastY:Byte;var NewCount:LongInt):Boolean;
var
  X,Y:Byte;
  Changed:Boolean;
  StartDirection,EndDirection:Integer;
begin
  NewCount:=0;
  DATEN.ActorFrameEnabled:=0;
  Changed:=False;
  DragPreviewStartX:=SX;
  DragPreviewStartY:=SY;
  if (PointerInput.DragStartTerrainKind<>2) and (PointerInput.DragStartTerrainKind<>3) then
  begin
    if CanExtendConstructionDragLine(SX,SY) then
    begin
      X:=SX;
      Y:=SY;
      if Abs(EX-SX)>Abs(EY-SY) then
      begin
        LastY:=SY;
        if SX<EX then
        begin
          while CanExtendConstructionDragLine(X,Y) and (X<=EX) do
          begin
            if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
              ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
            begin
              if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
              PlaceConstructionGroundTile(X,Y);
              TileOwnerIdMap^[X,Y]:=Owner;
              Changed:=True;
            end;
            LastX:=X;
            Inc(X);
          end;
        end
        else
        begin
          while CanExtendConstructionDragLine(X,Y) and (X>=EX) do
          begin
            if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
              ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
            begin
              if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
              PlaceConstructionGroundTile(X,Y);
              TileOwnerIdMap^[X,Y]:=Owner;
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
          while CanExtendConstructionDragLine(X,Y) and (Y<=EY) do
          begin
            if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
              ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
            begin
              if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
              PlaceConstructionGroundTile(X,Y);
              TileOwnerIdMap^[X,Y]:=Owner;
              Changed:=True;
            end;
            LastY:=Y;
            Inc(Y);
          end;
        end
        else
        begin
          while CanExtendConstructionDragLine(X,Y) and (Y>=EY) do
          begin
            if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
              ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
            begin
              if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
              PlaceConstructionGroundTile(X,Y);
              TileOwnerIdMap^[X,Y]:=Owner;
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
        while CanPlaceConstructionCrossingTile(X,Y) and (X<=EX) do Inc(X);
        Dec(X);
      end
      else
      begin
        while CanPlaceConstructionCrossingTile(X,Y) and (X>=EX) do Dec(X);
        Inc(X);
      end;
    end
    else
    begin
      if SY<EY then
      begin
        while CanPlaceConstructionCrossingTile(X,Y) and (Y<=EY) do Inc(Y);
        Dec(Y);
      end
      else
      begin
        while CanPlaceConstructionCrossingTile(X,Y) and (Y>=EY) do Dec(Y);
        Inc(Y);
      end;
    end;
    StartDirection:=ReadBoundedTerrainSlopeKind(SX,SY);
    EndDirection:=ReadBoundedTerrainSlopeKind(X,Y);
    Changed:=False;
    if ((StartDirection=0) and (EndDirection=2)) or
      ((StartDirection=2) and (EndDirection=0)) or
      ((StartDirection=1) and (EndDirection=3)) or
      ((StartDirection=3) and (EndDirection=1)) then
      if CanPlaceConstructionCrossingTile(SX,SY) then
      begin
        X:=SX;
        Y:=SY;
        if Abs(EX-SX)>Abs(EY-SY) then
        begin
          LastY:=SY;
          if SX<EX then
          begin
            while CanPlaceConstructionCrossingTile(X,Y) and (X<=EX) do
            begin
              if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
                ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
              begin
                if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
                RefreshConstructionTileAndNeighbors(X,Y);
                TileOwnerIdMap^[X,Y]:=Owner;
                Changed:=True;
              end;
              LastX:=X;
              Inc(X);
            end;
          end
          else
          begin
            while CanPlaceConstructionCrossingTile(X,Y) and (X>=EX) do
            begin
              if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
                ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
              begin
                if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
                RefreshConstructionTileAndNeighbors(X,Y);
                TileOwnerIdMap^[X,Y]:=Owner;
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
            while CanPlaceConstructionCrossingTile(X,Y) and (Y<=EY) do
            begin
              if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
                ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
              begin
                if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
                RefreshConstructionTileAndNeighbors(X,Y);
                TileOwnerIdMap^[X,Y]:=Owner;
                Changed:=True;
              end;
              LastY:=Y;
              Inc(Y);
            end;
          end
          else
          begin
            while CanPlaceConstructionCrossingTile(X,Y) and (Y>=EY) do
            begin
              if ((ReadBoundedTerrainBaseKind(X,Y)<10) or (ReadBoundedTerrainBaseKind(X,Y)>58)) and
                ((ReadBoundedTileOwnerId(X,Y)=0) or (Owner=ReadBoundedTileOwnerId(X,Y))) then
              begin
                if TileOwnerIdMap^[X,Y]=0 then Inc(NewCount);
                RefreshConstructionTileAndNeighbors(X,Y);
                TileOwnerIdMap^[X,Y]:=Owner;
                Changed:=True;
              end;
              LastY:=Y;
              Dec(Y);
            end;
          end;
        end;
      end;
  end;
  if (Owner=1) and Changed then
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(17);
  DragPreviewActiveFlag:=0;
  DATEN.ActorFrameEnabled:=1;
  TryPlaceOwnedTileLine:=Changed;
end;


{ ADDRESS: MAIN 0x00103c3c }
procedure WriteConstructionDragState(var Stream: File);
{$I-}
begin
  BlockWrite(Stream, PointerInput.DragStartTerrainKind, 1);
  BlockWrite(Stream, PointerInput.DragStartSlopeKind, 1);
end;
{$I+}

{ ADDRESS: MAIN 0x00103c6d }
procedure ReadConstructionDragState(var Stream: File);
{$I-}
begin
  BlockRead(Stream, PointerInput.DragStartTerrainKind, 1);
  BlockRead(Stream, PointerInput.DragStartSlopeKind, 1);
end;
{$I+}
end.
