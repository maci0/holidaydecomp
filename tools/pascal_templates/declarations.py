"""Measured Pascal type and variable declarations, keyed by native segment."""

MEASURED_TYPES: dict[int, str] = {
    5: r"""type
  TAuctionCaptions = array[0..11] of string[30];
  PAuctionCaptions = ^TAuctionCaptions;
  TAuctionSchedulingView = packed record
    Prefix: array[0..5] of Byte;
    Form: Pointer;
    Gap6548: Word;
    Amounts: array[0..0] of LongInt;
    Gap654E: array[0..31] of Byte;
    Selector: Integer;
    Gap6570: array[0..43] of Byte;
    Snapshot: LongInt;
    Gap65A0: array[0..15] of Byte;
    Texts: PAuctionCaptions;
  end;
  TSabotageCleanupView = packed record
    Form: Pointer;
    BackgroundBitmap: TBitmap;
    Gap65C8: LongInt;
    PressedButtonBitmap: TBitmap;
    Gap65D0: Word;
    DetailLabels: Pointer;
  end;
  TSabotageCaptionCleanupView = packed record
    Prefix: array[0..7] of Byte;
    SabotageHeadingText, SabotageCancelButtonText, SabotageApplyButtonText: Pointer;
  end;
  TAuctionRegionBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;

  PShortString = ^string;
  PByteValue = ^Byte;
  TPackedMapPointArgument = packed record
    case Byte of
      0: (X,Y:Integer);
      1: (Value:Pointer);
  end;
  TAuctionStateView = packed record
    Prefix: array[0..5] of Byte;
    Form: Pointer;                         {6544}
    Bidder: Integer;                            {6548}
    Amounts: array[0..8] of LongInt;            {654A..656D}
    Selector: Integer;                         {656E}
    WorkBitmap, AuctionBackgroundBitmap, TitleStripWorkBitmap, AuctionPanelBitmap, ButtonStripWorkBitmap: Graphics.TBitmap;
    WorkBitmapDC, BackgroundCopyDC, AuctionImageDC, TransferBlitDC, PanelBitmapDC: Word;
    BlitSourceDC: Word;
    AuctionAnimationBitmap: Graphics.TBitmap;
    AnimationBitmapDC: Word;
    BidderSeat: Word;
    UnresolvedSavedByte, PressedRegion: Byte;
    DoubleClickFlag,Gap659B:Byte;
    Snapshot: LongInt;                         {659C}
    Phase: Integer;                            {65A0}
    Ticks, Limit, TickStamp: LongInt;           {65A2,65A6,65AA}
    Active: Boolean;                           {65AE}
    Gap65AF: Byte;
    Texts: PAuctionCaptions;                          {65B0}
    StageSpriteFrame, SideSpriteFrame: Word;
    StageSpriteAnimating, SideSpriteAnimating: Boolean;
    SelectedSabotageItem:ShortInt;
    Gap65BB:Byte;
  end;
  TSabotageDetailLabels = array[0..1] of string[20];
  PSabotageDetailLabels = ^TSabotageDetailLabels;
  TSabotageWindowView = packed record
    Form:Pointer;
    BackgroundBitmap,PreviewBitmap,PressedButtonBitmap:Graphics.TBitmap;
    PressedControlIndex,Gap65D1:Byte;
    DetailLabels:PSabotageDetailLabels;
  end;
  TAuctionSabotageCaptionView = packed record
    Prefix:array[0..3] of Byte;
    Currency,SabotageHeadingText,SabotageCancelButtonText,SabotageApplyButtonText:PShortString;
  end;
  TSabotageListEntry = packed record
    Name:string[20];
    ImageName:string[12];
    Description,Description2:string;
    Cost:LongInt;
    Values:array[0..5] of Integer;
  end;
  TSabotageListEntries = array[0..8] of TSabotageListEntry;
  PSabotageListEntries = ^TSabotageListEntries;
  TAuctionItemBitmapNames = array[0..0] of string[38];
  PAuctionItemBitmapNames = ^TAuctionItemBitmapNames;
  TAuctionBidderSeatMap = packed record
    Prefix:array[0..2] of Byte;
    Values:array[0..8] of Byte;
  end;
  TAuctionBidderNames = array[0..8] of string;
  TAuctionSabotageTablesView = packed record
    Prefix:array[0..$53] of Byte;
    AuctionRegions:array[0..6] of TAuctionRegionBounds;
    StageSpritePositions:array[0..6] of TPoint;
    SideSpritePositions:array[0..3] of TPoint;
    SabotageControlBounds:array[0..14] of TAuctionRegionBounds;
    SabotageKeyboardOrder:array[0..9] of Byte;
    SabotageRowToItem:array[0..8] of Byte;
  end;
  PAuctionSettlementEventView = ^TAuctionSettlementEventView;
  TAuctionSettlementEventView = packed record
    case Byte of
      0:(Prefix200:array[0..$1FF] of Byte;
         ScheduleGateValue,BuildingPosition:LongInt;
         Gap208:array[0..$2B] of Byte;
         LiquidationOwner:Word);
      1:(PrefixW200:array[0..$1FF] of Byte;
         PreviousBuildingOwner,Gap202,PositionLowWord,PositionHighWord:Word);
  end;
""",
    18: r"""type
  TEventSite = packed record
    X, Y: Word;
    { Variants gate the decreasing and increasing height-counter paths. }
    PrimaryDescentVariant, PrimaryAscentVariant: Word;
    Kind, AltX, AltY: Word;
    AlternateDescentVariant, AlternateAscentVariant: Word;
  end;
  TEventSiteTable = array[0..11] of TEventSite;
const
  EventSitesSizeCheck = 1 div Ord(SizeOf(TEventSiteTable) = 216);
var
  EventSites: TEventSiteTable absolute DataVal.EventSiteBackingBytes;
type
  TSpawnOffset = packed record X1, Y1, X2, Y2, X3, Y3: Integer; end;
  TSpawnOffsetTable = array[0..3] of TSpawnOffset;
const
  SpawnOffsetsSizeCheck = 1 div Ord(SizeOf(TSpawnOffsetTable) = 48);
var
  SpawnOffsets: TSpawnOffsetTable absolute DataVal.SpawnOffsetBackingBytes;""",
    3: r"""type
  { Native building modes use indices 9 through 20. }
  TBuildMenuHitCell = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TBuildMenuHitTable = array[1..2, 0..31] of TBuildMenuHitCell;
  PBuildMenuHitTable = ^TBuildMenuHitTable;
  TBuildMenuStrings = array[0..9] of string[255];
  PBuildMenuStrings = ^TBuildMenuStrings;
  TBuildMenuModeBytes = array[9..20] of Byte;
  PBuildMenuModeBytes = ^TBuildMenuModeBytes;
  TBuildMenuModeWords = array[9..20] of Integer;
  PBuildMenuModeWords = ^TBuildMenuModeWords;
  { Prefix view only; the original form allocation extent remains unverified. }
  TBuildMenuHit = packed record
    Pad000: array[0..$17B] of Byte;
    MenuImage: TImage;
    ChoiceCounts: PBuildMenuModeBytes;
    ChoiceVariants: Pointer;
    MenuBitmaps: array[0..8] of TObject;
    BuildMode: Byte;
    MainMenuItem: Byte;
    SelectedChoice: TBuildMenuModeWords;
    SelectableCount: TBuildMenuModeWords;
    ChoiceRotation: TBuildMenuModeBytes;
    CanRotateChoice: Byte;
    PressedControl: Byte;
    LayoutIndex: Byte;
    FirstVisibleChoice: PBuildMenuModeWords;
    ControlCaptions: PBuildMenuStrings;
    ModeCaptions: Pointer;
    TitleDoubleClick: Byte;
    ControlBounds: PBuildMenuHitTable;
    ActiveToolLayoutShown: Byte;
  end;
  PBuildMenuHit = ^TBuildMenuHit;
""",
    11: r"""type
  TStartTerrainSetting1Slider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TStartTerrainSetting2Slider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TStartOpponentCountSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TStartTerrainIterationsSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TStartEconomyLevelSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TStartGameButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TStartAuxiliaryButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenarioModeButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TStartLoadButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TStartExitButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TStartMode0Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartMode1Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartMode2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario1Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario1Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario2Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario2Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario3Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario3Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario4Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario4Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario5Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario5Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario6Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario6Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario8Toggle=object(DATEN.TScenarioToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario9Toggle=object(DATEN.TScenarioToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario10Toggle=object(DATEN.TScenarioToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario11Toggle=object(DATEN.TScenarioToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario12Toggle=object(DATEN.TScenarioToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario13Toggle=object(DATEN.TScenarioToggleCallbacks)
    procedure Activate;virtual;
  end;
{$ENDIF}
  TStartYellowToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartOrangeToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartRedToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartPurpleToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartPinkToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartCyanToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartBlueToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartGreenToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  TStartWindowTextView = packed record
    PadBeforeStartGameButtonText: array[0..$2FB] of Byte;
    StartGameButtonText: string;
    PadBeforeLoadGameButtonText: array[0..$12B] of Byte;
    LoadGameButtonText: string;
    PadBeforeFullWidthText: array[0..$122] of Byte;
    FullWidthText: string;
    PadBeforeUpperLeftText: array[0..$E] of Byte;
    UpperLeftText: string;
    PadBeforeOpponentCountRowMiddleText: array[0..$44A] of Byte;
    OpponentCountRowMiddleText: string;
    PadBeforeTerrainPresetRowLeftText: array[0..$11D] of Byte;
    TerrainPresetRowLeftText: string;
    PadBeforeTerrainPresetRowCenterText: array[0..$E] of Byte;
    TerrainPresetRowCenterText: string;
    PadBeforeTerrainPresetRowRightText: array[0..$E] of Byte;
    TerrainPresetRowRightText: string;
    PadBeforeTerrainPresetColumnLeftText: array[0..$E] of Byte;
    TerrainPresetColumnLeftText: string;
    PadBeforeTerrainPresetColumnCenterText: array[0..$E] of Byte;
    TerrainPresetColumnCenterText: string;
    PadBeforeTerrainPresetColumnRightText: array[0..$E] of Byte;
    TerrainPresetColumnRightText: string;
    PadBeforeRiverCountLeftText: array[0..$E] of Byte;
    RiverCountLeftText: string;
    PadBeforeRiverCountCenterText: array[0..$E] of Byte;
    RiverCountCenterText: string;
    PadBeforeRiverCountRightText: array[0..$E] of Byte;
    RiverCountRightText: string;
    PadBeforeOpponentCountLeftText: array[0..$E] of Byte;
    OpponentCountLeftText: string;
    PadBeforeColorRowLeftText: array[0..$E] of Byte;
    ColorRowLeftText: string;
    PadBeforeGameTitleRowLeftText: array[0..$E] of Byte;
    GameTitleRowLeftText: string;
    PadBeforeGameTitleRowRightText: array[0..$E] of Byte;
    GameTitleRowRightText: string;
    PadBeforeColorRowCenterText: array[0..$E] of Byte;
    ColorRowCenterText: string;
    PadBeforeColorRowRightText: array[0..$E] of Byte;
    ColorRowRightText: string;
    PadBeforeMode0ToggleText: array[0..$E] of Byte;
    Mode0ToggleText: string;
    PadBeforeMode2ToggleText: array[0..$19] of Byte;
    Mode2ToggleText: string;
    PadBeforeMode1ToggleText: array[0..$19] of Byte;
    Mode1ToggleText: string;
    PadBeforeScenario1ToggleText: array[0..$9E8] of Byte;
    Scenario1ToggleText: string;
    PadBeforeScenario2ToggleText: array[0..$19] of Byte;
    Scenario2ToggleText: string;
    PadBeforeScenario3ToggleText: array[0..$19] of Byte;
    Scenario3ToggleText: string;
    PadBeforeScenario4ToggleText: array[0..$19] of Byte;
    Scenario4ToggleText: string;
    PadBeforeScenario5ToggleText: array[0..$19] of Byte;
    Scenario5ToggleText: string;
    PadBeforeScenario6ToggleText: array[0..$19] of Byte;
    Scenario6ToggleText: string;
    PadBeforeScenario8Text: array[0..$19] of Byte;
    Scenario8ToggleText: string;
    PadBeforeScenario9Text: array[0..$19] of Byte;
    Scenario9ToggleText: string;
    PadBeforeScenario10Text: array[0..$19] of Byte;
    Scenario10ToggleText: string;
    PadBeforeScenario11Text: array[0..$19] of Byte;
    Scenario11ToggleText: string;
    PadBeforeScenario12Text: array[0..$19] of Byte;
    Scenario12ToggleText: string;
    PadBeforeScenario13Text: array[0..$19] of Byte;
    Scenario13ToggleText: string;
    PadAfterScenario13Text: array[0..$22] of Byte;
    AuxiliaryButtonText: string;
  end;
{$ELSE}
  TStartWindowTextView = packed record
    PadBeforeStartGameButtonText: array[0..$2F3] of Byte;
    StartGameButtonText: string;
    PadBeforeLoadGameButtonText: array[0..$12B] of Byte;
    LoadGameButtonText: string;
    PadBeforeFullWidthText: array[0..$122] of Byte;
    FullWidthText: string;
    PadBeforeUpperLeftText: array[0..$E] of Byte;
    UpperLeftText: string;
    PadBeforeOpponentCountRowMiddleText: array[0..$44A] of Byte;
    OpponentCountRowMiddleText: string;
    PadBeforeTerrainPresetRowLeftText: array[0..$11D] of Byte;
    TerrainPresetRowLeftText: string;
    PadBeforeTerrainPresetRowCenterText: array[0..$E] of Byte;
    TerrainPresetRowCenterText: string;
    PadBeforeTerrainPresetRowRightText: array[0..$E] of Byte;
    TerrainPresetRowRightText: string;
    PadBeforeTerrainPresetColumnLeftText: array[0..$E] of Byte;
    TerrainPresetColumnLeftText: string;
    PadBeforeTerrainPresetColumnCenterText: array[0..$E] of Byte;
    TerrainPresetColumnCenterText: string;
    PadBeforeTerrainPresetColumnRightText: array[0..$E] of Byte;
    TerrainPresetColumnRightText: string;
    PadBeforeRiverCountLeftText: array[0..$E] of Byte;
    RiverCountLeftText: string;
    PadBeforeRiverCountCenterText: array[0..$E] of Byte;
    RiverCountCenterText: string;
    PadBeforeRiverCountRightText: array[0..$E] of Byte;
    RiverCountRightText: string;
    PadBeforeOpponentCountLeftText: array[0..$E] of Byte;
    OpponentCountLeftText: string;
    PadBeforeColorRowLeftText: array[0..$E] of Byte;
    ColorRowLeftText: string;
    PadBeforeGameTitleRowLeftText: array[0..$E] of Byte;
    GameTitleRowLeftText: string;
    PadBeforeGameTitleRowRightText: array[0..$E] of Byte;
    GameTitleRowRightText: string;
    PadBeforeColorRowCenterText: array[0..$E] of Byte;
    ColorRowCenterText: string;
    PadBeforeColorRowRightText: array[0..$E] of Byte;
    ColorRowRightText: string;
    PadBeforeMode0ToggleText: array[0..$E] of Byte;
    Mode0ToggleText: string;
    PadBeforeMode2ToggleText: array[0..$19] of Byte;
    Mode2ToggleText: string;
    PadBeforeMode1ToggleText: array[0..$19] of Byte;
    Mode1ToggleText: string;
    PadBeforeScenario1ToggleText: array[0..$9E8] of Byte;
    Scenario1ToggleText: string;
    PadBeforeScenario2ToggleText: array[0..$19] of Byte;
    Scenario2ToggleText: string;
    PadBeforeScenario3ToggleText: array[0..$19] of Byte;
    Scenario3ToggleText: string;
    PadBeforeScenario4ToggleText: array[0..$19] of Byte;
    Scenario4ToggleText: string;
    PadBeforeScenario5ToggleText: array[0..$19] of Byte;
    Scenario5ToggleText: string;
    PadBeforeScenario6ToggleText: array[0..$19] of Byte;
    Scenario6ToggleText: string;
    PadBeforeAuxiliaryButtonText: array[0..$22] of Byte;
    AuxiliaryButtonText: string;
  end;
{$ENDIF}
  PStartWindowTextView = ^TStartWindowTextView;
  PShortString = ^string;
  TUnusedSelectionInputView = packed record
    SkippedBeforeUnresolvedByte: array[0..$2B] of Byte;
    UnresolvedSelectionByte: Byte;
  end;
  TUnusedStartWindowBytes=array[0..$3581]of Byte;
  TStartImageView = packed record
    Pad: array[0..0] of Byte;
  end;
  PStartImageView = ^TStartImageView;
  TStartControlAnchor = packed record
    StorageByte: Byte;
  end;  { The dispatch object the mouse and key bodies call through. Nine field
    bytes put the instance's near VMT pointer at +9; the VMT header is 8 bytes
    and seven slots of 4. Nothing in our build writes that pointer: the
    instances never run, so an unreferenced VMT costs no data (probe). }
  TStartControlDispatchView = object
    TopLowByte, TopHighByte, LeftLowByte, LeftHighByte: Byte;
    WidthLowByte, WidthHighByte, HeightLowByte, HeightHighByte, Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    { Enable and Draw take one Pointer; Disable takes two.
      RestoreBackground takes two Pointers in this view. }
    procedure Disable(Image, Background: Pointer); virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure RestoreBackground(Image, Background: Pointer); virtual;
    function HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
  end;
  { What MAP's BackgroundFormPtr points at: data-globals confirmed BackgroundFormPtr spans
    0x6456..0x6459 with WindowUiStateStorage after it, so no storage changes here:
    +0x184 holds the next Pointer and the second record carries
    Tag at +0x0C. Types only, no allocation. }
  PBackgroundFormView = ^TBackgroundFormView;
  TBackgroundFormView = packed record
    PadBeforeStartupTimer: array[0..387] of Byte;   { 0x000 .. 0x183 }
    StartupTimer: Pointer;              { 0x184 }
    PadAfterStartupTimer: array[0..7] of Byte;
    LoadMapFlag: Byte;
    ScenarioModeFlag: Boolean;
  end;
  PTimerTagView = ^TTimerTagView;
  TTimerTagView = packed record
    PadBeforeTag: array[0..11] of Byte;    { 0x00 .. 0x0B }
    Tag: LongInt;               { 0x0C }
  end;


  TTerrainSetting1SliderView = packed record
      SliderPrefixBeforeMinimum: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TTerrainSetting2SliderView = packed record
      SliderPrefixBeforeMinimum: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TOpponentCountSliderView = packed record
      SliderPrefixBeforeMinimum: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TEconomyLevelSliderView = packed record
      SliderPrefixBeforeMinimum: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TTerrainIterationsSliderView = packed record
      SliderPrefixBeforeMinimum: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
{$IFDEF ENGLISH}
  TStartWindowStateView = packed record
    OpaqueFormPrefix: array[0..33] of Byte;
    UnresolvedFirstWindowWord: Word;
    UnresolvedSecondWindowWord: Word;
    PadBeforeStartImage: array[0..341] of Byte;
    StartImage: Pointer;
    SliderDecreaseBitmap: TBitmap;
    SliderIncreaseBitmap: TBitmap;
    SliderDecreasePressedBitmap: TBitmap;
    SliderIncreasePressedBitmap: TBitmap;
    SliderThumbBitmap: TBitmap;
    SliderTrackBitmap: TBitmap;
    ButtonBitmap: TBitmap;
    ButtonPressedBitmap: TBitmap;
    ModeToggleBitmap: TBitmap;
    ModeToggleSelectedBitmap: TBitmap;
    ScenarioToggleBitmap: TBitmap;
    ScenarioToggleSelectedBitmap: TBitmap;
    YellowToggleBitmap: TBitmap;
    OrangeToggleBitmap: TBitmap;
    RedToggleBitmap: TBitmap;
    PurpleToggleBitmap: TBitmap;
    PinkToggleBitmap: TBitmap;
    CyanToggleBitmap: TBitmap;
    BlueToggleBitmap: TBitmap;
    GreenToggleBitmap: TBitmap;
    YellowToggleSelectedBitmap: TBitmap;
    OrangeToggleSelectedBitmap: TBitmap;
    RedToggleSelectedBitmap: TBitmap;
    PurpleToggleSelectedBitmap: TBitmap;
    PinkToggleSelectedBitmap: TBitmap;
    CyanToggleSelectedBitmap: TBitmap;
    BlueToggleSelectedBitmap: TBitmap;
    GreenToggleSelectedBitmap: TBitmap;
    TerrainSetting1Slider: TTerrainSetting1SliderView;
    PadAfterTerrainSetting1Slider: array[0..13] of Byte;
    TerrainSetting2Slider: TTerrainSetting2SliderView;
    PadAfterTerrainSetting2Slider: array[0..13] of Byte;
    OpponentCountSlider: TOpponentCountSliderView;
    PadAfterOpponentCountSlider: array[0..13] of Byte;
    TerrainIterationsSlider: TTerrainIterationsSliderView;
    PadAfterTerrainIterationsSlider: array[0..13] of Byte;
    StartGameButton: Pointer;
    PadAfterStartGameButton: array[0..273] of Byte;
    ScenarioModeButton: Pointer;
    PadAfterScenarioModeButton: array[0..15] of Byte;
    ScenarioModeCaptionStorage: Pointer;
    PadAfterScenarioModeCaptionStorage: array[0..253] of Byte;
    LoadGameButton: Pointer;
    PadAfterLoadGameButton: array[0..273] of Byte;
    ExitButton: Pointer;
    PadAfterExitButton: array[0..273] of Byte;
    FullWidthLabel: Pointer;
    PadAfterFullWidthLabel: array[0..266] of Byte;
    UpperLeftLabel: Pointer;
    PadAfterUpperLeftLabel: array[0..266] of Byte;
    FirstCreditNameLabel: Pointer;
    PadAfterFirstCreditNameLabel: array[0..266] of Byte;
    SecondCreditNameLabel: Pointer;
    PadAfterSecondCreditNameLabel: array[0..266] of Byte;
    ThirdCreditNameLabel: Pointer;
    PadAfterThirdCreditNameLabel: array[0..266] of Byte;
    SecondaryWideLabel: Pointer;
    PadAfterSecondaryWideLabel: array[0..266] of Byte;
    OpponentCountRowMiddleLabel: Pointer;
    PadAfterOpponentCountRowMiddleLabel: array[0..266] of Byte;
    OpponentCountLabel: Pointer;
    PadAfterOpponentCountLabel: array[0..266] of Byte;
    TerrainPresetRowLeftLabel: Pointer;
    PadAfterTerrainPresetRowLeftLabel: array[0..266] of Byte;
    TerrainPresetRowCenterLabel: Pointer;
    PadAfterTerrainPresetRowCenterLabel: array[0..266] of Byte;
    TerrainPresetRowRightLabel: Pointer;
    PadAfterTerrainPresetRowRightLabel: array[0..266] of Byte;
    TerrainPresetColumnLeftLabel: Pointer;
    PadAfterTerrainPresetColumnLeftLabel: array[0..266] of Byte;
    TerrainPresetColumnCenterLabel: Pointer;
    PadAfterTerrainPresetColumnCenterLabel: array[0..266] of Byte;
    TerrainPresetColumnRightLabel: Pointer;
    PadAfterTerrainPresetColumnRightLabel: array[0..266] of Byte;
    RiverCountLeftLabel: Pointer;
    PadAfterRiverCountLeftLabel: array[0..266] of Byte;
    RiverCountCenterLabel: Pointer;
    PadAfterRiverCountCenterLabel: array[0..266] of Byte;
    RiverCountRightLabel: Pointer;
    PadAfterRiverCountRightLabel: array[0..266] of Byte;
    OpponentCountLeftLabel: Pointer;
    PadAfterOpponentCountLeftLabel: array[0..266] of Byte;
    ColorRowLeftLabel: Pointer;
    PadAfterColorRowLeftLabel: array[0..266] of Byte;
    GameTitleRowLeftLabel: Pointer;
    PadAfterGameTitleRowLeftLabel: array[0..266] of Byte;
    GameTitleRowRightLabel: Pointer;
    PadAfterGameTitleRowRightLabel: array[0..266] of Byte;
    ColorRowCenterLabel: Pointer;
    PadAfterColorRowCenterLabel: array[0..266] of Byte;
    ColorRowRightLabel: Pointer;
    PadAfterColorRowRightLabel: array[0..266] of Byte;
    Mode0Toggle: Pointer;
    PadAfterMode0Toggle: array[0..266] of Byte;
    Mode0ToggleSelected: Byte;
    PadAfterMode0ToggleSelected: array[0..9] of Byte;
    Mode2Toggle: Pointer;
    PadAfterMode2Toggle: array[0..266] of Byte;
    Mode2ToggleSelected: Byte;
    PadAfterMode2ToggleSelected: array[0..9] of Byte;
    Mode1Toggle: Pointer;
    PadAfterMode1Toggle: array[0..266] of Byte;
    Mode1ToggleSelected: Byte;
    PadAfterMode1ToggleSelected: array[0..9] of Byte;
    YellowToggle: Pointer;
    PadAfterYellowToggle: array[0..266] of Byte;
    YellowToggleSelected: Byte;
    PadAfterYellowToggleSelected: array[0..7] of Byte;
    OrangeToggle: Pointer;
    PadAfterOrangeToggle: array[0..275] of Byte;
    RedToggle: Pointer;
    PadAfterRedToggle: array[0..275] of Byte;
    PurpleToggle: Pointer;
    PadAfterPurpleToggle: array[0..275] of Byte;
    PinkToggle: Pointer;
    PadAfterPinkToggle: array[0..275] of Byte;
    CyanToggle: Pointer;
    PadAfterCyanToggle: array[0..275] of Byte;
    BlueToggle: Pointer;
    PadAfterBlueToggle: array[0..275] of Byte;
    GreenToggle: Pointer;
    PadAfterGreenToggle: array[0..275] of Byte;
    ScenarioDescriptionLabel: Pointer;
    PadAfterScenarioDescriptionLabel: array[0..6] of Byte;
    ScenarioDescriptionTextStorage: Pointer;
    PadAfterScenarioDescriptionTextStorage: array[0..255] of Byte;
    Scenario1Toggle: Pointer;
    PadAfterScenario1Toggle: array[0..266] of Byte;
    Scenario1ToggleSelected: Byte;
    PadAfterScenario1ToggleSelected: array[0..9] of Byte;
    Scenario2Toggle: Pointer;
    PadAfterScenario2Toggle: array[0..277] of Byte;
    Scenario3Toggle: Pointer;
    PadAfterScenario3Toggle: array[0..277] of Byte;
    Scenario4Toggle: Pointer;
    PadAfterScenario4Toggle: array[0..277] of Byte;
    Scenario5Toggle: Pointer;
    PadAfterScenario5Toggle: array[0..277] of Byte;
    Scenario6Toggle: Pointer;
    PadAfterScenario6Toggle: array[0..277] of Byte;
    Scenario8Toggle: array[0..281]of Byte;
    Scenario9Toggle: array[0..281]of Byte;
    Scenario10Toggle: array[0..281]of Byte;
    Scenario11Toggle: array[0..281]of Byte;
    Scenario12Toggle: array[0..281]of Byte;
    Scenario13Toggle: array[0..281]of Byte;
    AuxiliaryButton: Pointer;
    PadAfterAuxiliaryButton: array[0..273] of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: Pointer;
    PadAfterGameTitleInput: array[0..270] of Byte;
    EconomyLevelSlider: TEconomyLevelSliderView;
  end;
{$ELSE}
  TStartWindowStateView = packed record
    OpaqueFormPrefix: array[0..33] of Byte;
    UnresolvedFirstWindowWord: Word;
    UnresolvedSecondWindowWord: Word;
    PadBeforeStartImage: array[0..341] of Byte;
    StartImage: Pointer;
    SliderDecreaseBitmap: TBitmap;
    SliderIncreaseBitmap: TBitmap;
    SliderDecreasePressedBitmap: TBitmap;
    SliderIncreasePressedBitmap: TBitmap;
    SliderThumbBitmap: TBitmap;
    SliderTrackBitmap: TBitmap;
    ButtonBitmap: TBitmap;
    ButtonPressedBitmap: TBitmap;
    ModeToggleBitmap: TBitmap;
    ModeToggleSelectedBitmap: TBitmap;
    YellowToggleBitmap: TBitmap;
    OrangeToggleBitmap: TBitmap;
    RedToggleBitmap: TBitmap;
    PurpleToggleBitmap: TBitmap;
    PinkToggleBitmap: TBitmap;
    CyanToggleBitmap: TBitmap;
    BlueToggleBitmap: TBitmap;
    GreenToggleBitmap: TBitmap;
    YellowToggleSelectedBitmap: TBitmap;
    OrangeToggleSelectedBitmap: TBitmap;
    RedToggleSelectedBitmap: TBitmap;
    PurpleToggleSelectedBitmap: TBitmap;
    PinkToggleSelectedBitmap: TBitmap;
    CyanToggleSelectedBitmap: TBitmap;
    BlueToggleSelectedBitmap: TBitmap;
    GreenToggleSelectedBitmap: TBitmap;
    TerrainSetting1Slider: TTerrainSetting1SliderView;
    PadAfterTerrainSetting1Slider: array[0..13] of Byte;
    TerrainSetting2Slider: TTerrainSetting2SliderView;
    PadAfterTerrainSetting2Slider: array[0..13] of Byte;
    OpponentCountSlider: TOpponentCountSliderView;
    PadAfterOpponentCountSlider: array[0..13] of Byte;
    TerrainIterationsSlider: TTerrainIterationsSliderView;
    PadAfterTerrainIterationsSlider: array[0..13] of Byte;
    StartGameButton: Pointer;
    PadAfterStartGameButton: array[0..273] of Byte;
    ScenarioModeButton: Pointer;
    PadAfterScenarioModeButton: array[0..15] of Byte;
    ScenarioModeCaptionStorage: Pointer;
    PadAfterScenarioModeCaptionStorage: array[0..253] of Byte;
    LoadGameButton: Pointer;
    PadAfterLoadGameButton: array[0..273] of Byte;
    ExitButton: Pointer;
    PadAfterExitButton: array[0..273] of Byte;
    FullWidthLabel: Pointer;
    PadAfterFullWidthLabel: array[0..266] of Byte;
    UpperLeftLabel: Pointer;
    PadAfterUpperLeftLabel: array[0..266] of Byte;
    FirstCreditNameLabel: Pointer;
    PadAfterFirstCreditNameLabel: array[0..266] of Byte;
    SecondCreditNameLabel: Pointer;
    PadAfterSecondCreditNameLabel: array[0..266] of Byte;
    ThirdCreditNameLabel: Pointer;
    PadAfterThirdCreditNameLabel: array[0..266] of Byte;
    SecondaryWideLabel: Pointer;
    PadAfterSecondaryWideLabel: array[0..266] of Byte;
    OpponentCountRowMiddleLabel: Pointer;
    PadAfterOpponentCountRowMiddleLabel: array[0..266] of Byte;
    OpponentCountLabel: Pointer;
    PadAfterOpponentCountLabel: array[0..266] of Byte;
    TerrainPresetRowLeftLabel: Pointer;
    PadAfterTerrainPresetRowLeftLabel: array[0..266] of Byte;
    TerrainPresetRowCenterLabel: Pointer;
    PadAfterTerrainPresetRowCenterLabel: array[0..266] of Byte;
    TerrainPresetRowRightLabel: Pointer;
    PadAfterTerrainPresetRowRightLabel: array[0..266] of Byte;
    TerrainPresetColumnLeftLabel: Pointer;
    PadAfterTerrainPresetColumnLeftLabel: array[0..266] of Byte;
    TerrainPresetColumnCenterLabel: Pointer;
    PadAfterTerrainPresetColumnCenterLabel: array[0..266] of Byte;
    TerrainPresetColumnRightLabel: Pointer;
    PadAfterTerrainPresetColumnRightLabel: array[0..266] of Byte;
    RiverCountLeftLabel: Pointer;
    PadAfterRiverCountLeftLabel: array[0..266] of Byte;
    RiverCountCenterLabel: Pointer;
    PadAfterRiverCountCenterLabel: array[0..266] of Byte;
    RiverCountRightLabel: Pointer;
    PadAfterRiverCountRightLabel: array[0..266] of Byte;
    OpponentCountLeftLabel: Pointer;
    PadAfterOpponentCountLeftLabel: array[0..266] of Byte;
    ColorRowLeftLabel: Pointer;
    PadAfterColorRowLeftLabel: array[0..266] of Byte;
    GameTitleRowLeftLabel: Pointer;
    PadAfterGameTitleRowLeftLabel: array[0..266] of Byte;
    GameTitleRowRightLabel: Pointer;
    PadAfterGameTitleRowRightLabel: array[0..266] of Byte;
    ColorRowCenterLabel: Pointer;
    PadAfterColorRowCenterLabel: array[0..266] of Byte;
    ColorRowRightLabel: Pointer;
    PadAfterColorRowRightLabel: array[0..266] of Byte;
    Mode0Toggle: Pointer;
    PadAfterMode0Toggle: array[0..266] of Byte;
    Mode0ToggleSelected: Byte;
    PadAfterMode0ToggleSelected: array[0..9] of Byte;
    Mode2Toggle: Pointer;
    PadAfterMode2Toggle: array[0..266] of Byte;
    Mode2ToggleSelected: Byte;
    PadAfterMode2ToggleSelected: array[0..9] of Byte;
    Mode1Toggle: Pointer;
    PadAfterMode1Toggle: array[0..266] of Byte;
    Mode1ToggleSelected: Byte;
    PadAfterMode1ToggleSelected: array[0..9] of Byte;
    YellowToggle: Pointer;
    PadAfterYellowToggle: array[0..266] of Byte;
    YellowToggleSelected: Byte;
    PadAfterYellowToggleSelected: array[0..7] of Byte;
    OrangeToggle: Pointer;
    PadAfterOrangeToggle: array[0..275] of Byte;
    RedToggle: Pointer;
    PadAfterRedToggle: array[0..275] of Byte;
    PurpleToggle: Pointer;
    PadAfterPurpleToggle: array[0..275] of Byte;
    PinkToggle: Pointer;
    PadAfterPinkToggle: array[0..275] of Byte;
    CyanToggle: Pointer;
    PadAfterCyanToggle: array[0..275] of Byte;
    BlueToggle: Pointer;
    PadAfterBlueToggle: array[0..275] of Byte;
    GreenToggle: Pointer;
    PadAfterGreenToggle: array[0..275] of Byte;
    ScenarioDescriptionLabel: Pointer;
    PadAfterScenarioDescriptionLabel: array[0..6] of Byte;
    ScenarioDescriptionTextStorage: Pointer;
    PadAfterScenarioDescriptionTextStorage: array[0..255] of Byte;
    Scenario1Toggle: Pointer;
    PadAfterScenario1Toggle: array[0..266] of Byte;
    Scenario1ToggleSelected: Byte;
    PadAfterScenario1ToggleSelected: array[0..9] of Byte;
    Scenario2Toggle: Pointer;
    PadAfterScenario2Toggle: array[0..277] of Byte;
    Scenario3Toggle: Pointer;
    PadAfterScenario3Toggle: array[0..277] of Byte;
    Scenario4Toggle: Pointer;
    PadAfterScenario4Toggle: array[0..277] of Byte;
    Scenario5Toggle: Pointer;
    PadAfterScenario5Toggle: array[0..277] of Byte;
    Scenario6Toggle: Pointer;
    PadAfterScenario6Toggle: array[0..277] of Byte;
    AuxiliaryButton: Pointer;
    PadAfterAuxiliaryButton: array[0..273] of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: Pointer;
    PadAfterGameTitleInput: array[0..270] of Byte;
    EconomyLevelSlider: TEconomyLevelSliderView;
  end;
{$ENDIF}
{$IFDEF ENGLISH}
  TStartModeControlsView = record
    OpaqueFormPrefix: array[0..379] of Byte;
    StartImage: Pointer;
    PadAfterStartImage: array[0..111] of Byte;
    TerrainSetting1Slider: TStartControlDispatchView;
    PadAfterTerrainSetting1Slider: array[0..50] of Byte;
    TerrainSetting2Slider: TStartControlDispatchView;
    PadAfterTerrainSetting2Slider: array[0..50] of Byte;
    OpponentCountSlider: TStartControlDispatchView;
    PadAfterOpponentCountSlider: array[0..50] of Byte;
    TerrainIterationsSlider: TStartControlDispatchView;
    PadAfterTerrainIterationsSlider: array[0..50] of Byte;
    StartGameButton: TStartControlDispatchView;
    PadAfterStartGameButton: array[0..266] of Byte;
    ScenarioModeButton: TStartControlDispatchView;
    PadAfterScenarioModeButton: array[0..8] of Byte;
    ScenarioModeCaptionStorage: Byte;
    PadAfterScenarioModeCaptionStorage: array[0..256] of Byte;
    LoadGameButton: TStartControlDispatchView;
    PadAfterLoadGameButton: array[0..266] of Byte;
    ExitButton: TStartControlDispatchView;
    PadAfterExitButton: array[0..266] of Byte;
    FullWidthLabel: TStartControlDispatchView;
    PadAfterFullWidthLabel: array[0..259] of Byte;
    UpperLeftLabel: TStartControlDispatchView;
    PadAfterUpperLeftLabel: array[0..1343] of Byte;
    OpponentCountRowMiddleLabel: TStartControlDispatchView;
    PadAfterOpponentCountRowMiddleLabel: array[0..259] of Byte;
    OpponentCountLabel: TStartControlDispatchView;
    OpponentCountTextBytes: array[0..259] of Byte;
    TerrainPresetRowLeftLabel: TStartControlDispatchView;
    PadAfterTerrainPresetRowLeftLabel: array[0..259] of Byte;
    TerrainPresetRowCenterLabel: TStartControlDispatchView;
    PadAfterTerrainPresetRowCenterLabel: array[0..259] of Byte;
    TerrainPresetRowRightLabel: TStartControlDispatchView;
    PadAfterTerrainPresetRowRightLabel: array[0..259] of Byte;
    TerrainPresetColumnLeftLabel: TStartControlDispatchView;
    PadAfterTerrainPresetColumnLeftLabel: array[0..259] of Byte;
    TerrainPresetColumnCenterLabel: TStartControlDispatchView;
    PadAfterTerrainPresetColumnCenterLabel: array[0..259] of Byte;
    TerrainPresetColumnRightLabel: TStartControlDispatchView;
    PadAfterTerrainPresetColumnRightLabel: array[0..259] of Byte;
    RiverCountLeftLabel: TStartControlDispatchView;
    PadAfterRiverCountLeftLabel: array[0..259] of Byte;
    RiverCountCenterLabel: TStartControlDispatchView;
    PadAfterRiverCountCenterLabel: array[0..259] of Byte;
    RiverCountRightLabel: TStartControlDispatchView;
    PadAfterRiverCountRightLabel: array[0..259] of Byte;
    OpponentCountLeftLabel: TStartControlDispatchView;
    PadAfterOpponentCountLeftLabel: array[0..259] of Byte;
    ColorRowLeftLabel: TStartControlDispatchView;
    PadAfterColorRowLeftLabel: array[0..259] of Byte;
    GameTitleRowLeftLabel: TStartControlDispatchView;
    PadAfterGameTitleRowLeftLabel: array[0..259] of Byte;
    GameTitleRowRightLabel: TStartControlDispatchView;
    PadAfterGameTitleRowRightLabel: array[0..259] of Byte;
    ColorRowCenterLabel: TStartControlDispatchView;
    PadAfterColorRowCenterLabel: array[0..259] of Byte;
    ColorRowRightLabel: TStartControlDispatchView;
    PadAfterColorRowRightLabel: array[0..259] of Byte;
    Mode0Toggle: TStartControlDispatchView;
    PadAfterMode0Toggle: array[0..270] of Byte;
    Mode2Toggle: TStartControlDispatchView;
    PadAfterMode2Toggle: array[0..270] of Byte;
    Mode1Toggle: TStartControlDispatchView;
    PadAfterMode1Toggle: array[0..270] of Byte;
    YellowToggle: TStartControlDispatchView;
    PadAfterYellowToggle: array[0..268] of Byte;
    OrangeToggle: TStartControlDispatchView;
    PadAfterOrangeToggle: array[0..268] of Byte;
    RedToggle: TStartControlDispatchView;
    PadAfterRedToggle: array[0..268] of Byte;
    PurpleToggle: TStartControlDispatchView;
    PadAfterPurpleToggle: array[0..268] of Byte;
    PinkToggle: TStartControlDispatchView;
    PadAfterPinkToggle: array[0..268] of Byte;
    CyanToggle: TStartControlDispatchView;
    PadAfterCyanToggle: array[0..268] of Byte;
    BlueToggle: TStartControlDispatchView;
    PadAfterBlueToggle: array[0..268] of Byte;
    GreenToggle: TStartControlDispatchView;
    PadAfterGreenToggle: array[0..268] of Byte;
    ScenarioDescriptionLabel: TStartControlDispatchView;
    ScenarioDescriptionTextBytes: array[0..259] of Byte;
    Scenario1Toggle: TStartControlDispatchView;
    PadAfterScenario1Toggle: array[0..270] of Byte;
    Scenario2Toggle: TStartControlDispatchView;
    PadAfterScenario2Toggle: array[0..270] of Byte;
    Scenario3Toggle: TStartControlDispatchView;
    PadAfterScenario3Toggle: array[0..270] of Byte;
    Scenario4Toggle: TStartControlDispatchView;
    PadAfterScenario4Toggle: array[0..270] of Byte;
    Scenario5Toggle: TStartControlDispatchView;
    PadAfterScenario5Toggle: array[0..270] of Byte;
    Scenario6Toggle: TStartControlDispatchView;
    PadAfterScenario6Toggle: array[0..270] of Byte;
    Scenario8Toggle: TStartControlDispatchView;
    PadAfterHScenario8:array[0..270]of Byte;
    Scenario9Toggle: TStartControlDispatchView;
    PadAfterHScenario9:array[0..270]of Byte;
    Scenario10Toggle: TStartControlDispatchView;
    PadAfterHScenario10:array[0..270]of Byte;
    Scenario11Toggle: TStartControlDispatchView;
    PadAfterHScenario11:array[0..270]of Byte;
    Scenario12Toggle: TStartControlDispatchView;
    PadAfterHScenario12:array[0..270]of Byte;
    Scenario13Toggle: TStartControlDispatchView;
    PadAfterHScenario13:array[0..270]of Byte;
    PadAfterScenarioControls:array[0..277]of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: DATEN.TTextInputCallbacks;
    EconomyLevelSlider: TStartControlDispatchView;
  end;
{$ELSE}
  TStartModeControlsView = record
    OpaqueFormPrefix: array[0..379] of Byte;
    StartImage: Pointer;
    PadAfterStartImage: array[0..103] of Byte;
    TerrainSetting1Slider: TStartControlDispatchView;
    PadAfterTerrainSetting1Slider: array[0..50] of Byte;
    TerrainSetting2Slider: TStartControlDispatchView;
    PadAfterTerrainSetting2Slider: array[0..50] of Byte;
    OpponentCountSlider: TStartControlDispatchView;
    PadAfterOpponentCountSlider: array[0..50] of Byte;
    TerrainIterationsSlider: TStartControlDispatchView;
    PadAfterTerrainIterationsSlider: array[0..50] of Byte;
    StartGameButton: TStartControlDispatchView;
    PadAfterStartGameButton: array[0..266] of Byte;
    ScenarioModeButton: TStartControlDispatchView;
    PadAfterScenarioModeButton: array[0..8] of Byte;
    ScenarioModeCaptionStorage: Byte;
    PadAfterScenarioModeCaptionStorage: array[0..256] of Byte;
    LoadGameButton: TStartControlDispatchView;
    PadAfterLoadGameButton: array[0..266] of Byte;
    ExitButton: TStartControlDispatchView;
    PadAfterExitButton: array[0..266] of Byte;
    FullWidthLabel: TStartControlDispatchView;
    PadAfterFullWidthLabel: array[0..259] of Byte;
    UpperLeftLabel: TStartControlDispatchView;
    PadAfterUpperLeftLabel: array[0..1343] of Byte;
    OpponentCountRowMiddleLabel: TStartControlDispatchView;
    PadAfterOpponentCountRowMiddleLabel: array[0..259] of Byte;
    OpponentCountLabel: TStartControlDispatchView;
    OpponentCountTextBytes: array[0..259] of Byte;
    TerrainPresetRowLeftLabel: TStartControlDispatchView;
    PadAfterTerrainPresetRowLeftLabel: array[0..259] of Byte;
    TerrainPresetRowCenterLabel: TStartControlDispatchView;
    PadAfterTerrainPresetRowCenterLabel: array[0..259] of Byte;
    TerrainPresetRowRightLabel: TStartControlDispatchView;
    PadAfterTerrainPresetRowRightLabel: array[0..259] of Byte;
    TerrainPresetColumnLeftLabel: TStartControlDispatchView;
    PadAfterTerrainPresetColumnLeftLabel: array[0..259] of Byte;
    TerrainPresetColumnCenterLabel: TStartControlDispatchView;
    PadAfterTerrainPresetColumnCenterLabel: array[0..259] of Byte;
    TerrainPresetColumnRightLabel: TStartControlDispatchView;
    PadAfterTerrainPresetColumnRightLabel: array[0..259] of Byte;
    RiverCountLeftLabel: TStartControlDispatchView;
    PadAfterRiverCountLeftLabel: array[0..259] of Byte;
    RiverCountCenterLabel: TStartControlDispatchView;
    PadAfterRiverCountCenterLabel: array[0..259] of Byte;
    RiverCountRightLabel: TStartControlDispatchView;
    PadAfterRiverCountRightLabel: array[0..259] of Byte;
    OpponentCountLeftLabel: TStartControlDispatchView;
    PadAfterOpponentCountLeftLabel: array[0..259] of Byte;
    ColorRowLeftLabel: TStartControlDispatchView;
    PadAfterColorRowLeftLabel: array[0..259] of Byte;
    GameTitleRowLeftLabel: TStartControlDispatchView;
    PadAfterGameTitleRowLeftLabel: array[0..259] of Byte;
    GameTitleRowRightLabel: TStartControlDispatchView;
    PadAfterGameTitleRowRightLabel: array[0..259] of Byte;
    ColorRowCenterLabel: TStartControlDispatchView;
    PadAfterColorRowCenterLabel: array[0..259] of Byte;
    ColorRowRightLabel: TStartControlDispatchView;
    PadAfterColorRowRightLabel: array[0..259] of Byte;
    Mode0Toggle: TStartControlDispatchView;
    PadAfterMode0Toggle: array[0..270] of Byte;
    Mode2Toggle: TStartControlDispatchView;
    PadAfterMode2Toggle: array[0..270] of Byte;
    Mode1Toggle: TStartControlDispatchView;
    PadAfterMode1Toggle: array[0..270] of Byte;
    YellowToggle: TStartControlDispatchView;
    PadAfterYellowToggle: array[0..268] of Byte;
    OrangeToggle: TStartControlDispatchView;
    PadAfterOrangeToggle: array[0..268] of Byte;
    RedToggle: TStartControlDispatchView;
    PadAfterRedToggle: array[0..268] of Byte;
    PurpleToggle: TStartControlDispatchView;
    PadAfterPurpleToggle: array[0..268] of Byte;
    PinkToggle: TStartControlDispatchView;
    PadAfterPinkToggle: array[0..268] of Byte;
    CyanToggle: TStartControlDispatchView;
    PadAfterCyanToggle: array[0..268] of Byte;
    BlueToggle: TStartControlDispatchView;
    PadAfterBlueToggle: array[0..268] of Byte;
    GreenToggle: TStartControlDispatchView;
    PadAfterGreenToggle: array[0..268] of Byte;
    ScenarioDescriptionLabel: TStartControlDispatchView;
    ScenarioDescriptionTextBytes: array[0..259] of Byte;
    Scenario1Toggle: TStartControlDispatchView;
    PadAfterScenario1Toggle: array[0..270] of Byte;
    Scenario2Toggle: TStartControlDispatchView;
    PadAfterScenario2Toggle: array[0..270] of Byte;
    Scenario3Toggle: TStartControlDispatchView;
    PadAfterScenario3Toggle: array[0..270] of Byte;
    Scenario4Toggle: TStartControlDispatchView;
    PadAfterScenario4Toggle: array[0..270] of Byte;
    Scenario5Toggle: TStartControlDispatchView;
    PadAfterScenario5Toggle: array[0..270] of Byte;
    Scenario6Toggle: TStartControlDispatchView;
    PadAfterScenario6Toggle: array[0..548] of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: DATEN.TTextInputCallbacks;
    EconomyLevelSlider: TStartControlDispatchView;
  end;
{$ENDIF}
  PStartModeControlsView = ^TStartModeControlsView;
  PStartFormSlot = ^Pointer;
  PStartWindowStateView = ^TStartWindowStateView;
  PWordValue = ^Word;
  TPlayerColorOrder = array[0..8] of Byte;
  PPlayerColorOrder = ^TPlayerColorOrder;""",
    12: r"""type
  TOptionsDragState = packed record
    Active:Byte;
    OriginX,OriginY,CurrentX,CurrentY,SavedHeight:Integer;
    Latched:Byte;
  end;
  TOptionsSoundEffectsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsAudioEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory0EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory1EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory2EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory3EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsAutoFinanceDisplayToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsAuctionStartPromptToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsContextHintsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsAnimationsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsDifficultyLinkedToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsOwnershipOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsDamageOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNoOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsMusicEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack1EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack2EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack3EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack4EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack5EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack6EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack7EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack1SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack2SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack3SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack4SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack5SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack6SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack7SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsMidiVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsWaveVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsGameSpeedSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsDoneButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsScoresButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsCreditsButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;

  { View for the existing control-call sites. Recovered constructors install
    the native near VMT pointer at +9. This declaration supplies partial call
    signatures; its local stubs are not native providers. }
  TControlDispatchView = object
    TopLowByte, TopHighByte, LeftLowByte, LeftHighByte: Byte;
    WidthLowByte, WidthHighByte, HeightLowByte, HeightHighByte, Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    { Enable and Draw take one Pointer; Disable takes two.
      The reserved RestoreBackground lane retains its unresolved zero-argument signature. }
    procedure Disable(Image, Background: Pointer); virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure ReservedRestoreBackgroundSlot; virtual;
    function HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
  end;
  PControlDispatchView = ^TControlDispatchView;
""",
    4: r"""type
  TMainCompassToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TMainCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TMainMinimizeButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
type
  TVerticalScrollbarImageView = packed record
    Pad: array[0..35] of Byte;      { 0x00 .. 0x23 }
    ImageHeight: Integer;                   { 0x24 .. 0x25 }
  end;
  PVerticalScrollbarImageView = ^TVerticalScrollbarImageView;
  THorizontalScrollbarImageView = packed record
    Pad: array[0..33] of Byte;      { 0x00 .. 0x21 }
    ImageWidth: Integer;                   { 0x22 .. 0x23 }
  end;
  PHorizontalScrollbarImageView = ^THorizontalScrollbarImageView;
  { What TMainWindowStateView.AnimationTimer points at: only the word at +0x1c is read, by
    4:0x2e09 before its MaxInt32 and MinInt32 calls; extent unknown. }
  TAnimationTimerIntervalView = packed record
    Pad: array[0..27] of Byte;      { 0x00 .. 0x1b }
    IntervalWord: Word;                      { 0x1c .. 0x1d }
  end;
  PAnimationTimerIntervalView = ^TAnimationTimerIntervalView;
  { What MAP.EndFormPtr points at, read by 4:0x2e09 (Byte at +0x180) and by
    the mode-2 arm of that ladder; extent unknown, nothing allocated. }
  TEndMenuQuitStateView = packed record
    Pad: array[0..383] of Byte;     { 0x000 .. 0x17f }
    QuitInProgress: Byte;                     { 0x180 }
  end;
  PEndMenuQuitStateView = ^TEndMenuQuitStateView;
  { The dispatch key object behind 4:0x2e09's A2: only the first word is
    read, as the case selector; extent unknown. }
  TKeyWordView = packed record
    KeyCode: Word;                       { 0x00 .. 0x01 }
  end;
  PKeyWordView = ^TKeyWordView;  { What MAP.OverviewMapFormPtr points at. Only the far pointer at +0x18c is read,
    by 4:0x0cf7 before its Far22C6 call, so the object's own extent is
    not established and nothing here is allocated. }
  TOverviewRefreshTarget = packed record
    Pad: array[0..0] of Byte;
  end;
  POverviewRefreshTarget = ^TOverviewRefreshTarget;
  TOverviewRefreshTargetView = packed record
    Pad: array[0..395] of Byte;      { 0x00 .. 0x18b }
    RefreshControl: POverviewRefreshTarget;                 { 0x18c .. 0x18f }
  end;
  POverviewRefreshTargetView = ^TOverviewRefreshTargetView;
  { Borrowed main-form view for the observed timer reference at +0x190. }
  TMainWindowTimerView = packed record
    Pad: array[0..399] of Byte;      { 0x000 .. 0x18f }
    AnimationTimer: Pointer;                   { 0x190 .. 0x193 }
  end;
  PMainWindowTimerView = ^TMainWindowTimerView;
  { Four object references released by the close wrapper. }
  TMainWindowBitmapView = packed record
    SkippedBeforeButtonBitmaps: array[0..423] of Byte;    { 0x000 .. 0x1a7 }
    CompassBitmap, PressedCompassBitmap, MinimizeBitmap, PressedMinimizeBitmap: TObject;  { 0x1a8 .. 0x1b7 }
  end;
  TMapPanAnchor = packed record
    case Byte of
      0: (Bits: LongInt);
      1: (X, Y: Integer);
  end;
  { The twenty-one BlockRead/BlockWrite field addresses of 4:0x2909 and 4:0x2b1d. }
  { Each pad lands on the offset the call site adds to the record base. }
  TMainWindowStateView = packed record
    SkippedBeforeUnresolvedFormByte: array[0..270] of Byte;      { 0x000 .. 0x10e }
    UnresolvedFormByte: Byte;                       { 0x10f }
    SkippedBeforeScrollImages: array[0..119] of Byte;    { 0x110 .. 0x187 }
    VerticalScrollbarImage: PVerticalScrollbarImageView;                  { 0x188 .. 0x18b }
    HorizontalScrollbarImage: PHorizontalScrollbarImageView;                  { 0x18c .. 0x18f }
    AnimationTimer: PAnimationTimerIntervalView;               { 0x190 .. 0x193 }
    SkippedInfoAndStatusImages: array[0..7] of Byte;      { 0x194 .. 0x19b }
    CompassButtonImage: Pointer;                  { 0x19c .. 0x19f }
    CloseButtonImage: Pointer;                  { 0x1a0 .. 0x1a3 }
    MinimizeButtonImage: Pointer;                  { 0x1a4 .. 0x1a7 }
    ButtonBitmapBytes: array[0..15] of Byte;     { 0x1a8 .. 0x1b7 }
    HorizontalThumbGrabOffset: Integer;                    { 0x1b8 .. 0x1b9 }
    VerticalThumbGrabOffset: Integer;                    { 0x1ba .. 0x1bb }
    VerticalMaximum, VerticalMinimum, VerticalPosition: Integer;        { 0x1bc .. 0x1c1 }
    HorizontalMaximum, HorizontalMinimum, HorizontalPosition: Integer;        { 0x1c2 .. 0x1c7 }
    PreviousThumbOffset: LongInt;                    { 0x1c8 .. 0x1cb }
    HorizontalThumbDragging, VerticalThumbDragging, LeftArrowPressed, RightArrowPressed: Byte;     { 0x1cc .. 0x1cf }
    UpArrowPressed, DownArrowPressed: Byte;                 { 0x1d0 .. 0x1d1 }
    MapPanAnchor: TMapPanAnchor;
    AccountingTicks, CalendarTicks: Word;                 { 0x1d6 .. 0x1d9 }
    TitleDoubleClick: Byte;                       { 0x1da }
    MinimizeButtonStorage: array[0..277] of Byte;    { 0x1db .. 0x2f0 }
    CloseButtonStorage: array[0..277] of Byte;    { 0x2f1 .. 0x406 }
    HasPointerShiftState: Byte;                       { 0x407 }
    ScrollCoordinateX: Integer;                    { 0x408 .. 0x409 }
    ScrollCoordinateY: Integer;                    { 0x40a .. 0x40b }
    CompassToggleStorage: array[0..270] of Byte;    { 0x40c .. 0x51a }
    UnresolvedSavedTailByte: Byte;                       { 0x51b }
  end;
  PMainWindowStateView = ^TMainWindowStateView;
  { Reconstruction-only opaque view for 4:0x32C0 KleinbildMouseDown,
    never allocated in our build: prefix 420B to the stored far
    pointer at +0x1A4, pointer 4B, gap 51B (0x1DB-0x1A8) to the
    receiver at +0x1DB. Total before Disp = 420+4+51 = 475
    = 0x1DB. Receiver is a synthetic nine-byte nonvirtual
    ancestor (Activate to RestoreBackground plus Hit as the sixth virtual) so
    the call emits VMT+9 and slot 0x1C; original class/ancestor/
    VMT slot identity is unknown, and extent beyond receiver
    plus Hit read is unestablished. No VMT install, constructor
    or storage is created. Tail 29:22C6 proven as Controls Refresh
    (19 bytes, 9 instructions, VMT slot 48, retf4); the actual
    declaring base is TControl, the lowest VCL base checked. }
  TMainButtonDispatchBase = object
    TopLowByte, TopHighByte, LeftLowByte, LeftHighByte: Byte;
    WidthLowByte, WidthHighByte, HeightLowByte, HeightHighByte, Enabled: Byte;
  end;
  TMainButtonDispatch = object(TMainButtonDispatchBase)
    procedure Activate; virtual;
    procedure Enable(Component: Pointer); virtual;
    procedure Disable; virtual;
    procedure Draw; virtual;
    procedure RestoreBackground; virtual;
    function HandleMouseDown(X, Y: Word; Image: Pointer): Boolean; virtual;
    function HandleMouseUp(X, Y: Word; Image: Pointer): Boolean; virtual;
  end;
  TMainMinimizeControlView = packed record
    SkippedBeforeMinimizeImage: array[0..419] of Byte;      { 0x000 .. 0x1A3 }
    MinimizeImage: Pointer;        { 0x1A4 .. 0x1A7 }
    SkippedBeforeMinimizeButton: array[0..50] of Byte;     { 0x1A8 .. 0x1DA }
    MinimizeButton: TMainButtonDispatch;           { 0x1DB }
  end;
  PMainMinimizeControlView = ^TMainMinimizeControlView;

  { Non-owning close-button view: stored pointer $1A0, inline receiver $2F1. }
  TMainCloseControlView = packed record
    SkippedBeforeCloseImage: array[0..415] of Byte;
    CloseImage: Pointer;
    SkippedBeforeCloseButton: array[0..332] of Byte;
    CloseButton: TMainButtonDispatch;
  end;
  PMainCloseControlView = ^TMainCloseControlView;
""",
    1: r"""type
  TAccountingBandRow = packed record
    Total: LongInt;
    Bands: array[0..9] of LongInt;
  end;
  TAccountingBoard = packed record
    Total: LongInt;
    Bands: array[0..9] of LongInt;
    CategoryRows: array[0..2] of TAccountingBandRow;
    CategoryValues: array[3..9] of LongInt;
  end;
  PAccountingBoard = ^TAccountingBoard;""",
    2: r"""const
{$IFDEF ENGLISH}
  CommonMenuCaptionCount = 25;
  FileMenuBoundsCount = 23;
{$ELSE}
  CommonMenuCaptionCount = 24;
  FileMenuBoundsCount = 21;
{$ENDIF}
  EndMenuBoundsOffset = FileMenuBoundsCount * 8;
type
  TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;
  PCommonMenuCaptions = ^TCommonMenuCaptions;
  TSessionLabelView = packed record
    UnresolvedPrefixBytes: array[0..1] of Byte;
    Text: string;
  end;
const
  SessionLabelViewSizeCheck = 1 div Ord(SizeOf(TSessionLabelView) = 258);
type
  TEndingScoreStateView = packed record
    RatingScore: LongInt;
    HasRecordedHighScore, UnresolvedTailByte: Byte;
  end;
const
  EndingScoreStateSizeCheck = 1 div Ord(SizeOf(TEndingScoreStateView) = 6);
type
  { Callback providers for shared native control tables. }
  TLabelCallbacks = object(UIBASE.TTextLabel)
    procedure Draw(C:Pointer);virtual;
  end;
  TToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
  TAlternateToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
  TTextInputCallbacks = object(UIBASE.TTextInput)
    procedure Draw(C:Pointer);virtual;
  end;
  TListCallbacks = object(UIBASE.TBitmapList)
    procedure Draw(C:Pointer);virtual;
    procedure OnSelectionChange;virtual;
  end;
  TExtendedToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
{$IFDEF ENGLISH}
  { Scenario selectors use the native narrow caption inset; no fields added. }
  TScenarioToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
{$ENDIF}
  TSliderCallbacks = object(UIBASE.TBitmapSlider)
    procedure OnArrowPress;virtual;
    procedure OnRelease;virtual;
    procedure OnPageStep;virtual;
  end;
  TButtonCallbacks = object(UIBASE.TBitmapButton)
    procedure Draw(C:Pointer);virtual;
    function HandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean;virtual;
    function HandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean;virtual;
  end;
  TRegionStatisticsRow = packed record
    Pair: LongInt;
    Cells: array[0..9] of LongInt;
  end;
  TRegionStatistics = packed record
    Head: LongInt;
    Mid: array[0..9] of LongInt;
    Rows: array[0..2] of TRegionStatisticsRow;
    Tail: array[3..9] of LongInt;
  end;
  PRegionStatistics = ^TRegionStatistics;
  PWordValue = ^Word;""",
    6: r"""type
  TCreditCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TCreditWindowStateView = packed record
    Pad0: array[0..$17B] of Byte;
    Image: TImage;
    BackgroundBitmap, ButtonBitmap, PressedButtonBitmap: Graphics.TBitmap;
    CloseButton, CornerCloseButton: TCreditCloseButton;
  end;
  PCreditWindowStateView = ^TCreditWindowStateView;
  PByteValue = ^Byte;
  PBytePointerSlot = ^PByteValue;

  TCoordinateQueue = packed record
    Values: PChar;
    XCoordinates: PChar;
    YCoordinates: PChar;
  end;
  PCoordinateQueue = ^TCoordinateQueue;
  TMonthName = String[15];
  TMonthNameTable = array[1..12] of TMonthName;
  PMonthNameTable = ^TMonthNameTable;
  TStatusMessageTable = array[1..31] of String;
  PStatusMessageTable = ^TStatusMessageTable;
  { The cursor record the three field getters 0382/0397/03AC read: +4 and +5
    are the two Byte counters 0x00EB advances, +6 the Word page they report. }
  TCalendarFieldsView = packed record
    MonthNamePointerByte0, MonthNamePointerByte1, MonthNamePointerByte2, MonthNamePointerByte3: Byte;
    Day, Month: Byte;
    Year: Word;
  end;
  PCalendarFieldsView = ^TCalendarFieldsView;
  TCoordinateQueuePointers = packed record
    Values, XCoordinates, YCoordinates: Pointer;
  end;
  PCoordinateQueuePointers = ^TCoordinateQueuePointers;
  { NormalizeMapPoint indexes a 16-byte stride record whose +6 and +6+4 fields are
    Words: neither DARSTELL's TTileRenderDefinitionView (Bytes there) nor MAP's TMapTilePoint fits, so
    GFX keeps its own; the Words are Integer because the body divides by them
    signed (cdq/idiv, not xor dx,dx/div). }
  TMultiTileFootprintView = packed record
    UnreadPrefix: array[0..5] of Byte;
    Width: Integer;
    HeightLowByte, HeightHighByte: Byte;
    VariantSpan: Integer;
    UnreadSuffix: array[0..3] of Byte;
  end;
  TMultiTileFootprintTable = array[0..255] of TMultiTileFootprintView;
  PMultiTileFootprintTable = ^TMultiTileFootprintTable;
  { The two-Word record NormalizeMapPoint writes through its var parameter: same shape
    as MAP's TMapTilePoint, kept local so the interface needs no new uses edge. }
  TMapPoint = packed record
    X: Word;
    Y: Word;
  end;
  { The cell GetEarlierCalendarMonthName walks: Ptr at +0 is loaded with les di, and B4/B5/W6
    sit at +4/+5/+6 exactly as in TCalendarFieldsView. The grid is 16-byte stride: the
    element size is what shl ax,4 scales by, TCalendarTextView fills the first 8 bytes,
    and the second 8 are never touched by GetEarlierCalendarMonthName or TCalendarState.Initialize. }
  TCalendarTextView = packed record
    MonthNames: Pointer;
    Day, Month: Byte;
    Year: Word;
  end;
  PCalendarTextView=^TCalendarTextView;
  { The embedded credit controls have a native near VMT pointer at +9.
    The callbacks use OPTIONEN.PControlDispatchView for the dispatch calls. }
  TCreditPressDispatchView = packed record
    Pad: array[0..$1B] of Byte;
    Handler: function(PointerX, PointerY: Word; PointerArgument1, PointerArgument2: Pointer): Boolean;
  end;
  PCreditPressDispatchView = ^TCreditPressDispatchView;
  TCreditReleaseDispatchView = packed record
    Pad: array[0..$1F] of Byte;
    Handler: function(PointerX, PointerY: Word; PointerArgument1, PointerArgument2: Pointer): Boolean;
  end;
  PCreditReleaseDispatchView = ^TCreditReleaseDispatchView;
  TCreditImageOpaqueView = packed record
    Pad: array[0..1] of Byte;
  end;
  PCreditImageOpaqueView = ^TCreditImageOpaqueView;
  TCreditPressButtonView = packed record
    Pad: array[0..8] of Byte;
    Dispatch: PCreditPressDispatchView;
    Rest: array[0..264] of Byte;
  end;
  TCreditReleaseButtonView = packed record
    Pad: array[0..8] of Byte;
    Dispatch: PCreditReleaseDispatchView;
    Rest: array[0..264] of Byte;
  end;
  TCreditMouseDownView = packed record
    Pad0: array[0..$17B] of Byte;
    Image: PCreditImageOpaqueView;
    Pad180: array[0..$B] of Byte;
    CloseButton: TCreditPressButtonView;
    CornerCloseButton: TCreditPressButtonView;
  end;
  PCreditMouseDownView = ^TCreditMouseDownView;
  TCreditMouseUpView = packed record
    Pad0: array[0..$17B] of Byte;
    Image: PCreditImageOpaqueView;
    Pad180: array[0..$B] of Byte;
    CloseButton: TCreditReleaseButtonView;
    CornerCloseButton: TCreditReleaseButtonView;
  end;
  PCreditMouseUpView = ^TCreditMouseUpView;
  PPointerSlot = ^Pointer;
  { Native 16-byte footprint view; signed dimensions at +6 and +8. }
  TFootprintView = packed record
    UnknownPrefix: array[0..5] of Byte;
    Width, Height: Integer;
    UnknownTail: array[0..5] of Byte;
  end;
  TFootprintViews = array[0..0] of TFootprintView;
  PFootprintViews = ^TFootprintViews;
  { The 20-byte tile rule record behind MAP.BuildingAttributesPtr:
    127 records, terrain rule at +$E and slope rule at +$10 for the two
    placement checks, and coarse-map scale at +$12. }
  TPlacementTileRuleView = packed record
    Pad0: array[0..$d] of Byte;
    TerrainPlacementRule, SlopePlacementRule: Word;
    CoarseMapScalePercent: Integer;
  end;
  TPlacementTileRuleTable = array[0..0] of TPlacementTileRuleView;
  PPlacementTileRuleTable = ^TPlacementTileRuleTable;
  { The 16-byte record behind MAP.BuildingPricesPtr: ValidateTilePlacement reads and writes
    the LongInt at +0 through its var parameter, shl ax,4 stride.
    BAUEN uses a separate view of the same 16-byte record. }
  TBuildingPriceView = packed record
    BasePrice, MaintenanceCost, RevenueRate, InitialRevenueRate: LongInt;
  end;
  TBuildingPriceTable = array[0..0] of TBuildingPriceView;
  PBuildingPriceTable = ^TBuildingPriceTable;
  { The native object has eight data bytes followed by its constructor VMT word. }
  TCalendarState = object
    MonthNames: PMonthNameTable;
    Day, Month: Byte;
    Year: Word;
    constructor Initialize;
  end;
  TSignedMapPoint = packed record
    X, Y: Integer;
  end;
  TGlyphByteTable = array[0..0] of Byte;
  PGlyphByteTable = ^TGlyphByteTable;
  TClassSlotIndices = array[0..11] of ShortInt;""",
    9: r"""type
  PWordValue = ^Word;

  PPointerSlot = ^Pointer;
  { 9:0x0A54 and 9:0x1FFD share this record: 0x11c = 284 bytes, ten header Words at 0x00..0x12 with 0x00
    and 0x02 the $FFFF empty sentinel, a 255-byte field at 0x14, one pad byte at 0x113, then the eight
    tail bytes 0x114..0x11b, so 20 + 255 + 1 + 8 = 284. Initialisation is per caller and not per type.
    1FFD clears only 0x00..0x12 and FillChars 0x14 for 255 bytes, and never reads the array at all:
    every es:[di + ...] in that body is a store, and its four es:[di] reads are the VMT loads through
    0x6650, 0x666c, 0x6666 and 0x6658, not through 0x663a. 0A54 writes the tail at rel 0x1a0, 0x1a5,
    0x1cd, 0x1d2, 0x2e8, 0x2ed, 0x304 and 0x309 and reads it at rel 0x18b, 0x190, 0x1b8, 0x1bd, 0x344,
    0x355, 0x469, 0x47a, 0x58e, 0x59f, 0x6b3 and 0x6c4, so the split is safe: 0x113 is touched by
    neither body, and every tail read in 0A54 sees either loader zero or a value 0A54 itself stored on
    an earlier call, which is the state the original also has. The one ordering that does matter is the
    head: 0A54 tests 0x00 and 0x02 against $FFFF at rel 0x1e and 0x25, so 1FFD's clear must already have
    run. It does, because 1FFD's only caller is GFX 6:0x36E5 while 0A54's 46 sites sit in DATEN, AUKTION
    and SOUND. }
  TMonitorWordPair = array[0..1] of Word;
  TNewsQueueStorageEntry = packed record
    TimestampWords: TMonitorWordPair;
    FirstNameIndex, SecondNameIndex: Integer;
    FirstAmountBits: Pointer;
    SecondAmountBits: Pointer;
    TemplateCode, MessageKind: Integer;
    DateTextBytes: array[0..254] of Byte;
    Pad113: Byte;
    EventPositionBits: Pointer;
    ReturnViewportOriginBits: Pointer;
  end;
  TNewsQueueStorage = array[0..25] of TNewsQueueStorageEntry;
  PNewsQueueStorage = ^TNewsQueueStorage;
  TTVDragStateView = packed record
    UnknownPrefix: array[0..$1D] of Byte;
    WindowLeft, WindowTop, WindowWidth, WindowHeight: Integer;
    UnknownControlFields: array[0..$169] of Byte;
    Dragging: Byte;
    Anchor, Cursor: TPoint;
    ExpandedHeight: Integer;
    Collapsed: Byte;
  end;
  PTVDragStateView = ^TTVDragStateView;
""",
    10: r"""type
  PCharPointerSlot = ^PChar;
  TTileKindView = packed record
    Kind: Byte;
  end;
  PTileKindView = ^TTileKindView;
  TTileRenderDefinitionView = packed record
    VariantCountLowByte, VariantCountHighByte, QuarterTurnKind, UnresolvedKindByte3, UnresolvedKindByte4,
      UnresolvedKindByte5: Byte;
    FootprintWidth, UnresolvedWidthNeighbor, FootprintHeight, UnresolvedHeightNeighbor: Byte;
    UnresolvedBeforeFramePeriod: array[0..1] of Byte;
    FramePeriod: Integer;
    Rest: array[0..1] of Byte;
  end;
  TTileRenderDefinitions = array[0..255] of TTileRenderDefinitionView;
  PTileRenderDefinitions = ^TTileRenderDefinitions;""",
    13: r"""type
  TEndingResumeButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TEndingScoresButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TEndingReplayButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TEndingStartMenuButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TEndingCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  PRegionChildReference = ^TRegionChildReference;
  TRegionChildReference = packed record
    Data: Pointer;
    Next: Pointer;
  end;
  PRegionChildLinkView = ^TRegionChildLinkView;
  TRegionChildLinkView = packed record
    Opaque: array[0..7] of Byte;
    Next: PRegionChildLinkView;
  end;
  PPlacementLinkView = ^TPlacementLinkView;
  TPlacementLinkView = packed record
    Opaque: array[0..8] of Byte;
    Next: PPlacementLinkView;
  end;
  PRegionState = ^TRegionState;
  TRegionState = packed record
    RegionId: Integer;
    ClassNineOrTenTileCount, TileCountBalancePercent, CompositePercent: Byte;
    BandCompositePercents: array[0..9] of Byte;
    WeightedMeanPercent: Byte;
    BandScoreInputs: array[0..9] of Byte;
    RequestedTotal, AllowedTotal: LongInt;
    Board22: DATEN.TRegionStatistics;
    BoardEE: DATEN.TRegionStatistics;
    Board1BA: DATEN.TRegionStatistics;
    Board286: DATEN.TRegionStatistics;
    LandTileCount, Kind12AndFootprintCount, SecondaryRegionCount: Word;
    First: PRegionChildReference;
    Second: PRegionChildReference;
    Next: PRegionState;
  end;
  PPointerSlot = ^Pointer;
  TEndingBitmapView = packed record
    Pad: array[0..$193] of Byte;
    SummaryBitmap: TObject;
    MovieFrameBitmap: TObject;
    SummaryButtonBitmap: TObject;
    PressedSummaryButtonBitmap: TObject;
  end;
  PEndingBitmapView = ^TEndingBitmapView;
  TEndingSummaryButtonView = packed record
    Dispatch: OPTIONEN.TControlDispatchView;
    Pressed: Byte;
    NormalBitmap, PressedBitmap: Pointer;
    Text: string;
    FontIndex: Word;
  end;
  TEndingSummaryLabelView = packed record
    Dispatch: OPTIONEN.TControlDispatchView;
    Text: string;
    TextAlignment, FontIndex: Word;
  end;
  TEndingWindowView = packed record
    Opaque: array[0..$17B] of Byte;
    Bild: TImage;
    Panel1: TPanel;
    Filmplayer: TMediaPlayer;
    Timer1: TTimer;
    MusikPlayer: TMediaPlayer;
    Image1: TImage;
    Bitmaps: array[0..3] of TBitmap;
    SummaryButtons: array[1..5] of TEndingSummaryButtonView;
    SummaryLabels: array[1..8] of TEndingSummaryLabelView;
    MusicWasEnabled, MovieExitMode, FilmPlaying, MusicActive: Byte;
  end;
  PEndingWindowView = ^TEndingWindowView;""",
    14: r"""type
  TFinanceMenuButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFinanceValueToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TFinanceImageView = record
    Filler: array[0..379] of Byte;
    HeadingImage: Pointer;
    Image: Pointer;
    MenuImage: Pointer;
  end;
  PFinanceImageView = ^TFinanceImageView;
  TFinanceItemBounds = packed record
    Left: Word;
    Top: Word;
    Right: Word;
    Bottom: Word;
  end;
  PFinanceItemBoundsTable = ^TFinanceItemBoundsTable;
  TFinanceItemBoundsTable = array[0..255] of TFinanceItemBounds;
  TFinanceItemLabelView = packed record
    Pad: array[0..$3FF] of Byte;
    TakeLoanLabel: String;
    RepayLoanLabel: String;
  end;
  PFinanceItemLabelView = ^TFinanceItemLabelView;
  TFinanceCloseLabelView = packed record
    CloseLabel: String;
  end;
  PFinanceCloseLabelView = ^TFinanceCloseLabelView;
  TFinanceItemTableView = packed record
    Pad: array[0..$188] of Byte;
    ItemLabels: PFinanceItemLabelView;
    CloseLabelBank: PFinanceCloseLabelView;
    PadB: array[0..$500] of Byte;
    Items: PFinanceItemBoundsTable;
  end;
  PFinanceItemTableView = ^TFinanceItemTableView;
  TFinanceInteractionView = packed record
    Pad0: array[0..$17F] of Byte;
    Image: TImage;
    Pad1: array[0..3] of Byte;
    ViewMode: Byte;
    Pad2: array[0..$7B] of Byte;
    PressedButton: Byte;
    Pad3: array[0..$490] of Byte;
    ValueToggleStorage: Byte;
  end;
  PFinanceInteractionView = ^TFinanceInteractionView;
  TFinanceBackgroundBitmapView = object
    Pad0: array[1..392] of Byte;
    Mode: Byte;
    Pad189: array[1..138] of Byte;
    Mode0Bitmap, Mode1Bitmap, OtherModeBitmap, MenuBitmap, HeadingBitmap: Graphics.TBitmap;
    function SelectBitmap(ItemIndex: ShortInt): Graphics.TBitmap;
  end;
  TFinanceAdvertisingCaptions = array[0..7] of String[20];
  PFinanceAdvertisingCaptions = ^TFinanceAdvertisingCaptions;
  TFinanceRenovationCaptions = array[0..5] of String[20];
  PFinanceRenovationCaptions = ^TFinanceRenovationCaptions;
  TFinanceCaptionBanks = packed record
    Pad: array[0..$55] of Byte;
    AdvertisingCaptions: PFinanceAdvertisingCaptions; RenovationCaptions: PFinanceRenovationCaptions; Tail: Word;
  end;
  TFinanceRenovationModeView = packed record
    Pad: array[0..$69] of Byte; Current: Byte; Tail: array[0..20] of Byte;
  end;
  TFinanceAccountValues = array[$52..$6E] of LongInt;
  TFinanceCurrentStats = packed record Pad: array[0..$190] of Byte; Values: TFinanceAccountValues; end;
  PFinanceCurrentStats = ^TFinanceCurrentStats;

  TFinanceHistory = packed record
    Rows: array[0..119, 1..8] of LongInt;
    MaxValue, MinValue: LongInt;
    Count, First: Byte;
  end;
  TFinanceHistoryTable = array[2..5] of TFinanceHistory;
  PFinanceHistoryTable = ^TFinanceHistoryTable;
  TFinanceModeCycle = array[0..5] of Byte;
  TFinanceModeByItem = array[9..14] of Byte;
  TFinanceSelectedItems = array[0..5] of ShortInt;
  TFinanceModeTables = packed record
    UnrecoveredModeTablePrefix: array[0..$31] of Byte;
    PreviousMode, NextMode: TFinanceModeCycle;
    ModeByItem: TFinanceModeByItem;
    SelectedItem: TFinanceSelectedItems;
  end;
const
  FinanceModeTablesSizeCheck = 1 div Ord(SizeOf(TFinanceModeTables) = $4A);

type
  TFinanceWindowStateView = packed record
    Pad: array[0..$17B] of Byte;
    Heading, Image, Menu: TImage;
    ViewMode: Byte; WindowLabels, ShortLabel: Pointer;
    AccountValues: TFinanceAccountValues;
    PressedButton: Byte; DragOffset, DragPosition: WinTypes.TPoint; SavedMainMenuItemIndex: Byte;
    Bitmaps: array[0..14] of Graphics.TBitmap;
    HistoryGraphs: PFinanceHistoryTable;
    MenuButton: TFinanceMenuButton;
    PrimaryCaption, SecondaryCaption, ValueCaption: DATEN.TLabelCallbacks;
    ItemBounds: PFinanceItemBoundsTable; TitleDoubleClick: Byte; ValueToggle: TFinanceValueToggle;
  end;
  PFinanceWindowStateView = ^TFinanceWindowStateView;
const
  FinanceWindowStateSizeCheck = 1 div Ord(SizeOf(TFinanceWindowStateView) = $7AF);
""",
    15: "type\n  TConstructionPoint = packed record X,Y:SmallInt;end;",
    16: r"""type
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
""",
    17: r"""type
  TSortedActorEntry = packed record
    ActorIndex: Word;
    Pad: Word;
    Key: SmallInt;
  end;
  TSortedActorEntries = array[0..0] of TSortedActorEntry;
  PSortedActorEntries = ^TSortedActorEntries;
  TMapImageReceiver = packed record
    Pad: array[0..0] of Byte;
  end;
  PMapImageReceiver = ^TMapImageReceiver;
  TAnimationMapWindowView = packed record
    Pad: array[0..$183] of Byte;
    MapImage: PMapImageReceiver;
  end;
  PAnimationMapWindowView = ^TAnimationMapWindowView;
  TSignedActorSlotView = packed record
    TileX, TileY: SmallInt;
    OffsetX, OffsetY, KindSpecificSelector, SpriteIndex: Word;
    Pad: array[0..7] of Byte;
    UnknownFlag14, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    KindSpecificState: Word;
    KindSpecificValue: LongInt;
    KindSpecificWord1E, KindSpecificWord20, OriginTileX, OriginTileY, KindSpecificWord26: Word;
  end;
  TSignedActorSlots = array[0..0] of TSignedActorSlotView;
  PSignedActorSlots = ^TSignedActorSlots;  { Non-owning typed view of logical DataVal.Data3C00, bytes 0..66. }
  TAnimationDirectionDelta = packed record X, Y: Integer; end;
  { Non-owning typed view of logical UBERMENU.Data3C00, bytes 0..66. }
  TAnimationControlView = packed record
    Prefix: array[0..$2D] of Byte;
    Deltas: array[0..4] of TAnimationDirectionDelta;
    Flag42: Byte;
  end;
  { Typed span of the existing contiguous logical initialized copy, 3200..361F. }
  TAnimationLookupSpan = packed record
    Prefix: array[0..$17F] of Byte;
    Terrain51: array[0..3, $68..$6B] of TAnimationDirectionDelta;
    Sprite53: array[0..3, 53..58] of Integer;
    Direction8: array[0..3, 0..7] of Integer;
    Direction16: array[0..3, 0..15] of Integer;
    Coordinate3: array[0..3, 0..2] of TAnimationDirectionDelta;
    Frame40: array[0..3, 0..39] of Integer;
  end;
  TAnimationSpriteDimensions = packed record
    Height, Width: Integer;
    Rest: array[0..17] of Byte;
  end;
  TAnimationSpriteDimensionTable = array[0..682] of TAnimationSpriteDimensions;
  PAnimationSpriteDimensionTable = ^TAnimationSpriteDimensionTable;
  TAnimationByteFrameGrid = packed array[0..39, 0..46, 0..3] of Byte;
  PAnimationByteFrameGrid = ^TAnimationByteFrameGrid;
  TAnimationFrame = packed record X, Y, Direction: Integer; end;
  TAnimationFrames = array[0..7, 0..15] of TAnimationFrame;
  PAnimationFrames = ^TAnimationFrames;
  TCoordinateFrameBanks = array[0..15, 0..30] of TAnimationFrame;
  PCoordinateFrameBanks = ^TCoordinateFrameBanks;
  TActorPositionSlot = packed record Position: LongInt; Tail: array[0..35] of Byte; end;
  TActorPositionSlots = array[0..1600] of TActorPositionSlot;
  PActorPositionSlots = ^TActorPositionSlots;
  { DS read span for signed orientation and every byte-valued terrain result. }
  TAnimationCoordinateSpan = packed record
    Prefix: array[0..$57] of Byte;
    Cells: array[-128..127, 0..1] of TAnimationDirectionDelta;
    Overflow: array[0..1015] of Byte;
  end;
  TAnimationSpriteWords = array[0..682, 0..10] of Integer;
  PAnimationSpriteWords = ^TAnimationSpriteWords;
  TAnimationByteRows = array[0..100, 0..3] of Byte;
  PAnimationByteRows = ^TAnimationByteRows;
  TAnimationFrameRange = packed record LastFrame, InitialFrame: Integer; end;
  TAnimationFrameRangeSpan = packed record
    Prefix: array[0..$1F] of Byte;
    Rows: array[0..15] of TAnimationFrameRange;
  end;
""",
    7: r"""type
  TLoaderUpButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderDownButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderCancelButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderLoadButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TCompassSouthToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassEastToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassNorthToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassWestToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TCompassCollapseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TLoaderMapList = object(DATEN.TListCallbacks)
    procedure Activate;virtual;
    function HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean;virtual;
  end;
  TCompassDragState = packed record
    Active: Byte;
    OriginX, OriginY, CurrentX, CurrentY: Integer;
    SavedHeight: Integer;
    Latched: Byte;
  end;
  TCompassModeButtonState = packed record
    Pad: array[0..$10E] of Byte;
    Selected: Byte;
    Tail: array[0..7] of Byte;
  end;
  TCompassStateView = packed record
    Pad: array[0..$17B] of Byte;
    Image: TImage;
    Pad180: array[0..$23] of Byte;
    Buttons: array[0..3] of TCompassModeButtonState;
  end;
  PMapFileNameNode = ^TMapFileNameNode;
  TMapFileNameNode = packed record
    Text: string[255];
    Next: PMapFileNameNode;
  end;
  TMapFileNameCache = packed record
    Head: PMapFileNameNode;
    Count: Integer;
    Loaded: Boolean;
  end;
  TMapFileNameRows = array[1..255] of string[255];
  PMapFileNameRows = ^TMapFileNameRows;
  TInfoBoxButton = packed record
    Left, Width, Height: Integer;
    Text: string[30];
    ReleasedBitmapIndex, PressedBitmapIndex: ShortInt;
    Visible, Pressed: Byte;
    Top: Integer;
  end;
  TInfoBoxButtonTable = array[0..127] of TInfoBoxButton;
  PInfoBoxButtonTable = ^TInfoBoxButtonTable;
  TInfoGroupLayout = packed record
    MinimumWindowWidth, HeightAdvance: Integer;
    HasHeader: Byte;
    Text: string[50];
    HeaderLeft, HeaderWidth: Integer;
    HasFooter: Byte;
    FooterLeft, FooterWidth: Integer;
  end;
  TInfoGroupLayouts = array[0..0] of TInfoGroupLayout;
  PInfoGroupLayouts = ^TInfoGroupLayouts;
  PPointerSlot = ^Pointer;
  PIntegerValue = ^Integer;
  TInfoBoxTextRowLayout = packed record
    HeightAdvance, LeadingTextLeft, LeadingTextRight, ValueTextLeft, ValueTextRight, TrailingTextLeft,
      TrailingTextRight, Spare, MinimumWindowWidth: Integer;
  end;
  TInfoBoxTextRowLayouts = array[0..16] of TInfoBoxTextRowLayout;
  PInfoBoxTextRowLayouts = ^TInfoBoxTextRowLayouts;
  TInfoBoxTextAlignments = array[0..16, 0..2] of Word;
  PInfoBoxTextAlignments = ^TInfoBoxTextAlignments;
  TInfoBoxRowTextPairs = array[0..16, 0..1] of string[255];
  PInfoBoxRowTextPairs = ^TInfoBoxRowTextPairs;
  TInfoBoxTerrainLabels = array[0..9] of string[255];
  PInfoBoxTerrainLabels = ^TInfoBoxTerrainLabels;
  TInfoBoxBuildingView = packed record
    Kind, Age: Byte;
    Pad2: array[0..15] of Byte;
    Fee, Price: LongInt;
  end;
  PInfoBoxBuildingView = ^TInfoBoxBuildingView;
  TInfoBoxPlacementView = packed record
    Pad0: array[0..4] of Byte;
    TicksRemaining: Integer;
    Kind: Byte;
  end;
  PInfoBoxPlacementView = ^TInfoBoxPlacementView;
  TInfoBoxRegionView = packed record
    Pad0: array[0..3] of Byte;
    CompositePercent: Byte;
    Pad5: array[0..$E8] of Byte;
    LEE: LongInt;
    PadF2: array[0..$25F] of Byte;
    LandTileCount: Word;
  end;
  PInfoBoxRegionView = ^TInfoBoxRegionView;
  TInfoBoxState = object
    Pad1D: array[1..30] of Byte;
    StoredLeft: Word;
    StoredTop: Word;
    Pad22: array[1..346] of Byte;
    Image: TImage;
    UseStoredScreenPosition: Byte;
    RowVisibilityMasks: Pointer;
    TextRows: PInfoBoxTextRowLayouts;
    WidthRef, HeightRef: PIntegerValue;
    TextPairs: PInfoBoxRowTextPairs;
    TextAlignments: PInfoBoxTextAlignments;
    Labels: PInfoBoxTerrainLabels;
    StoredHeight, StoredWidth: Integer;
    Kind, Terrain, TerrainGroup, DisplayMode, UnreadDisplayByte, Rate: Byte;
    Money: LongInt;
    Pad1AB: array[0..3] of Byte;
    Capacity: Integer;
    UnreadBeforePlacement: Byte;
    Special: PInfoBoxPlacementView;
    Building: PInfoBoxBuildingView;
    Region: PInfoBoxRegionView;
    Bitmaps: array[0..8] of Graphics.TBitmap;
    PackedMapPoint: LongInt;
    InfoBoxActive: Byte;
    procedure SetFlag;
  end;
  PByteValue = ^Byte;

  TControlDispatchSlotsView = packed record
    UnreadDispatchBytes: array[0..35] of Byte;
  end;
  PControlDispatchSlotsView = ^TControlDispatchSlotsView;
  TEmbeddedControlListView = packed record
    Pad0: array[0..8] of Byte;
    Dispatch: PControlDispatchSlotsView;
    Pad1: array[0..9] of Byte;
    FileNames: PMapFileNameRows;
    SelectedIndex, ItemCount: Integer;
    FirstVisibleIndex: Word;
  end;
  TMapLoaderButtonStorage = packed record
    Pad0: array[0..8] of Byte;
    Dispatch: PControlDispatchSlotsView;
    Rest: array[0..264] of Byte;
  end;
  TFormImageAnchor = packed record
    Pad: array[0..0] of Byte;
  end;
  PFormImageAnchor = ^TFormImageAnchor;
  PMapLoaderControlState = ^TMapLoaderControlState;
  TMapLoaderControlState = packed record
    Pad0: array[0..$17B] of Byte;
    Image: PFormImageAnchor;
    MapList: TEmbeddedControlListView;
    Buttons: array[0..3] of TMapLoaderButtonStorage;
    Sub5F9: TEmbeddedControlListView;
  end;
  PMainCompassControlView = ^TMainCompassControlView;
  TMainCompassControlView = packed record
    Pad0: array[0..$19B] of Byte;
    CompassImage: PFormImageAnchor;
    Pad1A0: array[0..619] of Byte;
    CompassToggle: TEmbeddedControlListView;
  end;
""",
    8: r"""type
  THighScoreCategory1Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory3Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory4Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory5Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory6Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
{$IFDEF ENGLISH}
  THighScoreCategory8Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory9Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory10Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory11Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory12Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory13Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
{$ENDIF}
  THighScoreCategory0Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreBackButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreClearButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TImageBitmapFormView = packed record
    Pad17C: array[0..$17B] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    Flag: ShortInt;
  end;
  PImageBitmapFormView = ^TImageBitmapFormView;
  TScoreBitmapView = packed record
    Pad180: array[0..$17F] of Byte;
    PrimaryBitmap: Pointer;
    PressedActionButtonBitmap: Pointer;
    CategoryToggleBitmap: Pointer;
    SelectedCategoryToggleBitmap: Pointer;
{$IFDEF ENGLISH}
    Pad190: array[0..$1193] of Byte;
{$ELSE}
    Pad190: array[0..$AF7] of Byte;
{$ENDIF}
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PScoreBitmapView = ^TScoreBitmapView;
  TScoreControlView = packed record
    SkippedBeforeControls: array[0..$18F] of Byte;
    CloseButton, BackButton, ClearButton: UIBASE.TBitmapButton;
    Category1Toggle, Category2Toggle, Category3Toggle: UIBASE.TExtendedBitmapToggle;
    Category4Toggle, Category5Toggle, Category6Toggle: UIBASE.TExtendedBitmapToggle;
    Category0Toggle: UIBASE.TExtendedBitmapToggle;
{$IFDEF ENGLISH}
    Category8Toggle, Category9Toggle, Category10Toggle: UIBASE.TExtendedBitmapToggle;
    Category11Toggle, Category12Toggle, Category13Toggle: UIBASE.TExtendedBitmapToggle;
{$ENDIF}
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PScoreControlView = ^TScoreControlView;
const
{$IFDEF ENGLISH}
  ScoreControlViewSizeCheck = 1 div Ord(SizeOf(TScoreControlView) = $1329);
{$ELSE}
  ScoreControlViewSizeCheck = 1 div Ord(SizeOf(TScoreControlView) = $C8D);
{$ENDIF}
type
  TProgressImageAnchor = packed record
    Pad: array[0..0] of Byte;
  end;
  PProgressImageAnchor = ^TProgressImageAnchor;
  TProgressIndicatorDispatchView = packed record
    Pad0: array[0..19] of Byte;
    Draw: procedure(Receiver, Image: Pointer);
  end;
  PProgressIndicatorDispatchView = ^TProgressIndicatorDispatchView;
  TProgressIndicatorPrefix = packed record
    Pad0: array[0..8] of Byte;
    DispatchStorage: PProgressIndicatorDispatchView;
    Rest: array[0..5] of Byte;
  end;
  TProgressWindowView = packed record
    Pad22: array[0..$21] of Byte;
    MessageDrawWidth: Word;
    UnresolvedWordAfterMessageWidth: Word;
    Pad26: array[0..$155] of Byte;
    Image: PProgressImageAnchor;
    Percent: Word;
    MessageText: string;
    MessageBuffer: Pointer;
    BackgroundBitmap: Pointer;
    PercentBaseBitmap, PercentOverlayBitmap: TBitmap;
    PercentIndicator: TProgressIndicatorPrefix;
    IndicatorPercent: LongInt;
  end;
  PProgressWindowView = ^TProgressWindowView;
  PByteValue = ^Byte;
  PWordValue = ^Word;
  PPointerSlot = ^Pointer;
  PFileNameNode = ^TFileNameNode;
  TFileNameNode = packed record
    Text: string;
    Next: PFileNameNode;
  end;
  PFileNameListHead = ^PFileNameNode;
  PShortString = ^string;
  TContextHintRows = array[0..34] of string[30];
  PContextHintRows = ^TContextHintRows;
  { shortcut: one-row native buffer view; bind its extent when the allocator is recovered. }
  TFileMenuNameRows = array[1..1] of string;
  PFileMenuNameRows = ^TFileMenuNameRows;
  TFileListSelectionView = packed record
    Pad0: array[0..$16] of Byte;
    FileNames: PFileMenuNameRows;
    SelectedRowIndex: Word;
    RowCount, FirstVisibleRow: Integer;
  end;
  { Unconstructed native dispatch view; its reserved methods install no VMT. }
  TMenuControlDispatchView = object
    Pad: array[0..8] of Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    procedure ReservedDisableSlot; virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure RestoreBackground(Image, Bitmap: Pointer); virtual;
  end;
  PMenuControlDispatchView = ^TMenuControlDispatchView;
  TFileMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  { Target-specific bounds view; existing data owns the rectangles. }
  TFileMenuBoundsRows = array[0..DATEN.FileMenuBoundsCount - 1] of TFileMenuBounds;
  PFileMenuBoundsRows = ^TFileMenuBoundsRows;
  { Common caption bank is allocated and loaded by ENDE. }
  TFileMenuText = DATEN.TCommonMenuCaptions;
  PFileMenuText = DATEN.PCommonMenuCaptions;
  TFileMenuControlView = packed record
    SkippedBeforeNameInput: array[0..$17F] of Byte;
    NameInput: UIBASE.TTextInput;
    Scroll: TFileListSelectionView;
    UpButton, DownButton: UIBASE.TBitmapButton;
  end;
const
  FileMenuControlSizeCheck = 1 div Ord(SizeOf(TFileMenuControlView) = $4E0);
type
  PFileMenuControlView=^TFileMenuControlView;
  TFileList = object(DATEN.TListCallbacks)
    procedure Activate;virtual;
    function HandlePointerEvent(PointerX,PointerY:Word; ShiftState:Byte; Image:Pointer):Boolean;virtual;
  end;
  THighScoreEntry = packed record
    EntryLabelText, RecordedDateText: string[20];
    RatingScore: LongInt;
    NetWorthText: string[20];
  end;
{$IFDEF ENGLISH}
  TLegacyHighScoreTable = array[0..9, 0..6] of THighScoreEntry;
  PLegacyHighScoreTable = ^TLegacyHighScoreTable;
  TAdditionalHighScoreCaptions = array[0..5] of string;
  PAdditionalHighScoreCaptions = ^TAdditionalHighScoreCaptions;
  THighScoreTable = array[0..9, 0..13] of THighScoreEntry;
{$ELSE}
  THighScoreTable = array[0..9, 0..6] of THighScoreEntry;
{$ENDIF}
  PHighScoreTable = ^THighScoreTable;
  TUnusedFileMenuDispatchView = record
    Pad: array[0..$1F] of Byte;
    Handler: function(UnresolvedLeadingWord, UnresolvedTrailingWord: Word;
      UnresolvedLeadingPointer, UnresolvedTrailingPointer: Pointer): Byte;
  end;
  PUnusedFileMenuDispatchView = ^TUnusedFileMenuDispatchView;
  TFileMenuItemStorageView = packed record
    Pad: array[0..8] of Byte;
    Disp: PUnusedFileMenuDispatchView;
    Rest: array[0..266] of Byte;
  end;
  TMenuImageView = packed record
    Pad0: array[0..$17B] of Byte;
    Image: Pointer;
    Pad180: array[0..15] of Byte;
    Items: array[0..2] of TFileMenuItemStorageView;
  end;
  PMenuImageView = ^TMenuImageView;
  TProgressMessage = string;
  TProgressMessageTable = array[0..3] of TProgressMessage;
  PProgressMessageTable = ^TProgressMessageTable;
  TScoreCaptionRows = array[0..15] of string;
  PScoreCaptionRows = ^TScoreCaptionRows;
  TScoreCategoryToggleStorage = packed record
    Pad: array[0..281] of Byte;
  end;
  TScoreCategoryView = packed record
    Pad17C: array[0..$17B] of Byte;
    ImageBits: LongInt;
    Pad184: array[0..$351] of Byte;
{$IFDEF ENGLISH}
    CategoryToggles: array[0..12] of TScoreCategoryToggleStorage;
{$ELSE}
    CategoryToggles: array[0..6] of TScoreCategoryToggleStorage;
{$ENDIF}
  end;
  PScoreCategoryView = ^TScoreCategoryView;
  TFileListUpButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFileListDownButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TFileNameInput = object(DATEN.TTextInputCallbacks)
    procedure Activate;virtual;
  end;
""",
    20: r"""const
  SabotageEventSlotCount = 5;
  BuildingEventSlotCount = 3;
type
  TBuildingEventSlot = packed record
    Kind: Byte;
    case Byte of
      0: (Location: LongInt; Delay: Word; Used: Byte);
      1: (LocationLowWord, LocationHighWord: Word);
  end;
  TBuildingEventSlots = array[1..BuildingEventSlotCount] of TBuildingEventSlot;
  PBuildingEventSlots = ^TBuildingEventSlots;
  TSabotageEventSlot = packed record
    InitiatingActor, TargetOwner, Kind: Byte;
    Location: LongInt;
    Delay: Word;
    Used: Byte;
  end;
  TSabotageEventSlots = array[1..SabotageEventSlotCount] of TSabotageEventSlot;
  PSabotageEventSlots = ^TSabotageEventSlots;
  TPlacementLowHighWordPair = packed record
    Lo: Word;
    Hi: Word;
  end;
  TSoundReplayCountdownTable = array[1..42] of Word;
  PSoundReplayCountdownTable = ^TSoundReplayCountdownTable;
  TSoundReplayDelayTable = array[0..42] of Word;
  PSoundReplayDelayTable = ^TSoundReplayDelayTable;
  TWaveMixPlayParams = packed record
    Size, MixSession, Channel: Word;
    Wave: LongInt;
    NotifyWindow: Word;
    Flags: LongInt;
    Loops: Word;
  end;
  PLongIntValue = ^LongInt;
  TWaveMixerPlaybackView = packed record
    Pad: array[0..71] of Byte;
    Waves: array[0..42] of LongInt;
    MixSession: Word;
    Active: Boolean;
    Pad733D: Byte;
    StereoVolume: LongInt;
  end;
  PWaveMixerPlaybackView = ^TWaveMixerPlaybackView;""",
    21: r"""type
  TBuildCoordinate = packed record
    X: Integer;
    Y: Integer;
  end;
  TActorByteTable = array[2..384] of Byte;
  PActorByteTable = ^TActorByteTable;
  TConstructionGuard = array[-127..255] of Byte;
  PConstructionGuard = ^TConstructionGuard;
  TBuildingEventPriceView = packed record
    BasePrice, MaintenanceCost, RevenueRate, InitialRevenueRate: LongInt;
  end;
  TBuildingEventPriceTable = array[0..255] of TBuildingEventPriceView;
  PBuildingEventPriceTable = ^TBuildingEventPriceTable;
  TDemolitionCoordinateView = packed record
    case Word of
      0: (Coordinate: TBuildCoordinate);
      1: (PackedCoordinate: Pointer);
  end;
  TBuildStepCounters = packed record
    UnreadPrefix: array[0..1] of Byte;
    SeedAttempts: Byte;
    UnreadAfterSeedAttempts: Byte;
    ConstructionAttempts: Byte;
    UnreadBeforeIslandFailures: array[0..2] of Byte;
    IslandSearchFailures: Byte;
    UnreadBeforeRoadSearchAttempts: Byte;
    RoadPointSearchAttempts: Byte;
    UnreadSuffix: Byte;
  end;
  TActorBuildStepCounters = array[2..257] of TBuildStepCounters;
  PActorBuildStepCounters = ^TActorBuildStepCounters;
  TBuildSearchBudgetView = packed record
    UnreadPrefix: array[0..9] of Byte;
    SearchBudgetFactor: Integer;
    UnreadSuffix: array[0..3] of Byte;
  end;
  TBuildSearchBudgetTable = array[0..255] of TBuildSearchBudgetView;
  PBuildSearchBudgetTable = ^TBuildSearchBudgetTable;""",
    22: r"""type

  TLowHighWordPair = packed record
    Lo: Word;
    Hi: Word;
  end;
  TMapTilePoint = packed record
    X: Word;
    Y: Word;
  end;
  PMapTilePoint = ^TMapTilePoint;
  TMapByteValues = array[0..0] of Byte;
  PMapByteValues = ^TMapByteValues;
  TTileByteGrid = array[0..0, 0..250] of Byte;
  PTileByteGrid = ^TTileByteGrid;
  TTileWordGrid = array[0..0, 0..250] of Word;
  PTileWordGrid = ^TTileWordGrid;
  TActorTileStateView = packed record
    TileX, TileY: Word;
    Pad: array[0..19] of Byte;
    TileState: Word;
    Rest: array[0..13] of Byte;
  end;
  TActorTiles = array[0..0] of TActorTileStateView;
  PActorTiles = ^TActorTiles;
  TObjectSlotView = packed record
    Coordinate0, Coordinate1: Word;
    Prefix04: array[0..7] of Byte;
    ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
    Prefix14: array[0..2] of Byte;
    Kind, LayerValue: Byte;
    Tail: array[0..14] of Byte;
  end;
  TObjectSlotViews = array[0..0] of TObjectSlotView;
  PObjectSlotViews = ^TObjectSlotViews;
  TCoarseMapValues = array[0..0, 0..125] of Byte;
  PCoarseMapValues = ^TCoarseMapValues;
  TActorFrameStateView = packed record
    TileX, TileY: Word;
    Pad: array[0..19] of Byte;
    FrameRow, FrameIndex: Word;
    Rest: array[0..11] of Byte;
  end;
  PActorFrames = ^TActorFrames;
  TActorFrames = array[0..0] of TActorFrameStateView;
  TByteAnimationFrame = packed record PixelOffsetX, PixelOffsetY, Direction, StepAction: Byte; end;
  TByteAnimationFrameRow = array[0..46] of TByteAnimationFrame;
  TByteAnimationFrameTable = array[0..0] of TByteAnimationFrameRow;
  PByteAnimationFrameTable = ^TByteAnimationFrameTable;
  TActorRuntimeStateView = packed record
    TileX, TileY, PixelOffsetX, PixelOffsetY, KindSpecificSelector, SpriteIndex: Word;
    Pad: array[0..7] of Byte;
    UnresolvedByteBeforeOcclusion, SkipOcclusionAndTileCleanup, Visible, Kind: Byte;
    KindSpecificState: Word;
    KindSpecificValue: LongInt;
    KindSpecificFirstWord, KindSpecificSecondWord, OriginTileX, OriginTileY, KindSpecificTailWord: Word;
  end;
  TActorStates = array[0..0] of TActorRuntimeStateView;
  PActorStates = ^TActorStates;
  PLongIntValue = ^LongInt;
  TMapDataGrid = array[0..4, 0..4] of Word;
  PMapDataGrid = ^TMapDataGrid;
  PByteValue = ^Byte;
  TLowHighWordPairs = array[0..63] of TLowHighWordPair;
  PLowHighWordPairs = ^TLowHighWordPairs;
  TLocalWordGrid = array[-50..50, -50..50] of Word;
  PWordGrid = ^TLocalWordGrid;
  TLocalByteMask = record
    Cells: array[-20..20, -20..20] of Byte;
  end;
  PLocalByteMask = ^TLocalByteMask;
  PWordValue = ^Word;
  TByteTilePoint = packed record
    CellX: Byte;
    CellY: Byte;
  end;
  TByteTilePoints = array[0..0] of TByteTilePoint;
  PByteTilePoints = ^TByteTilePoints;
  TBackgroundLoadProgressView = packed record
    Pad: array[0..399] of Byte;
    LoadProgressRequested: Byte;
    UnresolvedByteAfterLoadProgress: Byte;
  end;
  PBackgroundLoadProgressView = ^TBackgroundLoadProgressView;
  TCompassOpaqueItem = packed record
    Pad: array[0..279] of Byte;
  end;
  TCompassButtonArrayView = packed record
    Pad17C: array[0..$17B] of Byte;
    UnresolvedLongAfterHeader: LongInt;
    Pad180: array[0..$23] of Byte;
    Items: array[0..3] of TCompassOpaqueItem;
  end;
  PCompassButtonArrayView = ^TCompassButtonArrayView;
  TActorSortEntry = packed record
    ActorIndex: Word;
    Pad: Word;
    Key: SmallInt;
  end;
  TActorSortEntries = array[0..0] of TActorSortEntry;
  PActorSortEntries = ^TActorSortEntries;
  TUnresolvedLongValueTableView = packed record
    Head: array[0..$23] of Byte;
    UnresolvedWordAfterHeader: SmallInt;
    Tail: array[0..34] of Byte;
    Items: array[0..255] of LongInt;
  end;
  PUnresolvedLongValueTableView = ^TUnresolvedLongValueTableView;
  TGameDirectoryPath = string[144];
  TMapScenarioSoundPaths = packed record
    Prefix: array[0..43] of Byte;
    MapDirectory: TGameDirectoryPath;
    MapDirectoryTail: Byte;
    ScenarioDirectory: TGameDirectoryPath;
    ScenarioDirectoryTail: Byte;
    SoundDirectory: TGameDirectoryPath;
    SoundDirectoryTail: Byte;
  end;
  TMusicDirectoryView = packed record
    Prefix: array[0..121] of Byte;
    Directory: TGameDirectoryPath;
  end;
  { The movie path crosses into the prefix of TileAnchorA. }
  TMovieDirectoryView = packed record
    Prefix: array[0..145] of Byte;
    Directory: TGameDirectoryPath;
  end;
  TWindowUiStateView = packed record
    EnabledStates: array[0..16] of Byte;
    UnresolvedAfterEnabledStates: Byte;
    References: array[0..16] of Pointer;
    AdvertisingCaptionsPtr, RenovationCaptionsPtr: Pointer;
    InfoBoxLatched, UnresolvedTail: Byte;
  end;
  TEventClockWordPair = array[0..1] of Word;""",
    23: r"""type
  TOverviewScrollTimerTag = packed record
    Pad: array[0..11] of Byte;
    Direction: Word;
    More: Word;
  end;
  POverviewScrollTimerTag = ^TOverviewScrollTimerTag;
  TOverviewVerticalTimerView = packed record
    Pad: array[0..$18f] of Byte;
    Timer: POverviewScrollTimerTag;
  end;
  POverviewVerticalTimerView = ^TOverviewVerticalTimerView;
  TOverviewHorizontalTimerView = packed record
    Pad: array[0..$193] of Byte;
    Timer: POverviewScrollTimerTag;
  end;
  POverviewHorizontalTimerView = ^TOverviewHorizontalTimerView;
  TOverviewControlBounds = packed record Left, Top, Right, Bottom: Word; end;
  TOverviewLayoutBounds = array[0..1, 0..21] of TOverviewControlBounds;
  POverviewLayoutBounds = ^TOverviewLayoutBounds;
  TOverviewLayerAtlasBounds = array[16..21] of TOverviewControlBounds;
  POverviewLayerAtlasBounds = ^TOverviewLayerAtlasBounds;
  POverviewPointerSlot = ^Pointer;

  TOverviewMapImageBounds = packed record
    Pad: array[0..$21] of Byte;
    Width: Integer;
    Height: Integer;
  end;
  POverviewMapImageBounds = ^TOverviewMapImageBounds;
  TOverviewLayerMask = set of 0..7;
  TOverviewBuildingClassView = packed record
    Pad: array[0..9] of Byte;
    StructureClass: Word;
    Rest: array[0..7] of Byte;
  end;
  TOverviewBuildingClassTable = array[0..126] of TOverviewBuildingClassView;
  POverviewBuildingClassTable = ^TOverviewBuildingClassTable;
  TOverviewFormState = packed record
    SelectedLayerControl: ShortInt;
    LayerIndex: ShortInt;
    ActiveControl: Byte;
    MapImageWidth: Integer;
    MapImageHeight: Integer;
    ReliefEnabled: Byte;
    UnresolvedFirstSavedWord: Word;
    UnresolvedSecondSavedWord: Word;
    UnresolvedSavedByte: Byte;
    DraggingVerticalThumb: Byte;
    ScrollUpPressed: Byte;
    ScrollDownPressed: Byte;
    PressedLayerAtlasBounds: POverviewLayerAtlasBounds;
    HeadingCaption: Pointer;
    MapScrollPixelX: Word;
    MapScrollPixelY: Word;
    HeadingDragOffsetBytes: array[0..7] of Byte;
    HorizontalThumbGrabX: Integer;
    VerticalThumbGrabY: Word;
    VerticalScrollMaximum, VerticalScrollMinimum: Integer;
    VerticalScrollValue: Word;
    HorizontalScrollMaximum: Integer;
    HorizontalScrollMinimum: Integer;
    HorizontalScrollValue: Integer;
    UnresolvedSavedTailBytes: array[0..5] of Byte;
    MapTileAtlas: TBitmap;
    ViewportOutlineBitmap: TBitmap;
    LargeHeadingBitmap: TBitmap;
    SmallHeadingBitmap: TBitmap;
    LargePressedHeadingBitmap: TBitmap;
    SmallPressedHeadingBitmap: TBitmap;
    SlopeToggleBitmap: TBitmap;
    ReliefToggleBitmap: TBitmap;
    PressedSlopeToggleBitmap: TBitmap;
    PressedReliefToggleBitmap: TBitmap;
    LargeMenuBitmap: TBitmap;
    SmallMenuBitmap: TBitmap;
    PressedMenuAtlas: TBitmap;
    LargeVerticalScrollBitmap: TBitmap;
    SmallVerticalScrollBitmap: TBitmap;
    LayoutControlBounds: POverviewLayoutBounds;
    HeadingDoubleClick: Byte;
    LayoutIndex: ShortInt;
  end;
  TOverviewWindowView = packed record
    Pad000: array[0..$23] of Byte;
    WindowHeight: Integer;
    Pad26: array[0..$155] of Byte;
    HeadingImage: TImage;
    ReliefToggleImage: Pointer;
    VerticalScrollImage: Pointer;
    MenuImage: Pointer;
    MapImage: POverviewMapImageBounds;
    Pad190: array[0..7] of Byte;
    SelectedLayerControl: ShortInt;
    LayerIndex: ShortInt;
    ActiveControl: Byte;
    MapImageWidth: Integer;
    MapImageHeight: Integer;
    ReliefEnabled: Byte;
    UnresolvedFirstSavedWord: Word;
    UnresolvedSecondSavedWord: Word;
    UnresolvedSavedByte: Byte;
    DraggingVerticalThumb: Byte;
    ScrollUpPressed: Byte;
    ScrollDownPressed: Byte;
    PressedLayerAtlasBounds: POverviewLayerAtlasBounds;
    HeadingCaption: Pointer;
    MapScrollPixelX: Word;
    MapScrollPixelY: Word;
    HeadingDragOffsetBytes: array[0..7] of Byte;
    HorizontalThumbGrabX: Integer;
    VerticalThumbGrabY: Word;
    VerticalScrollMaximum, VerticalScrollMinimum: Integer;
    VerticalScrollValue: Integer;
    HorizontalScrollMaximum: Integer;
    HorizontalScrollMinimum: Integer;
    HorizontalScrollValue: Integer;
    UnresolvedSavedTailBytes: array[0..5] of Byte;
    MapTileAtlas: TBitmap;
    ViewportOutlineBitmap: TBitmap;
    LargeHeadingBitmap: TBitmap;
    SmallHeadingBitmap: TBitmap;
    LargePressedHeadingBitmap: TBitmap;
    SmallPressedHeadingBitmap: TBitmap;
    SlopeToggleBitmap: TBitmap;
    ReliefToggleBitmap: TBitmap;
    PressedSlopeToggleBitmap: TBitmap;
    PressedReliefToggleBitmap: TBitmap;
    LargeMenuBitmap: TBitmap;
    SmallMenuBitmap: TBitmap;
    PressedMenuAtlas: TBitmap;
    LargeVerticalScrollBitmap: TBitmap;
    SmallVerticalScrollBitmap: TBitmap;
    LayoutControlBounds: POverviewLayoutBounds;
    HeadingDoubleClick: Byte;
    LayoutIndex: ShortInt;
  end;
  POverviewWindowView = ^TOverviewWindowView;
  TOverviewAtlasLookup = function(CellX, CellY: Word): Word;
  TMainViewportProjectionView = packed record
    Pad: array[0..$407] of Byte;
    ScrollCoordinateX: Integer;
    ScrollCoordinateY: Integer;
  end;
  PMainViewportProjectionView = ^TMainViewportProjectionView;
  { Non-owning view of logical DataVal.Data3C00 through 3DCF. }
  TOverviewOutlineGeometry = packed record
    Prefix: array[0..$17F] of Byte;
    Rows: array[0..3, 0..9] of Integer;
  end;
""",
    24: r"""type

  TBooleanControlBoundsView = packed record
    Top: Integer;
    Left: Integer;
    Width: Integer;
    Height: Integer;
    Enabled: Boolean;
  end;
  TControlBoundsView = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
  end;
  TListSelectionView = packed record
    ListPrefixBeforeSelection: array[0..$1A] of Byte;
    SelectedIndex: Integer;
    ItemCount: Integer;
  end;
  { Whole receiver view: VMT at +9; never instantiate this support type. }
  PBitmapControlCallView = ^TBitmapControlCallView;
  TBitmapControlCallView = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(C: Pointer); virtual;
    procedure Disable(C: Pointer; var Back: TBitmap); virtual;
    procedure Draw(C: Pointer); virtual;
    procedure RestoreBackground(C: Pointer; var Back: TBitmap); virtual;
  end;
  TBitmapToggleCallView = object(TBitmapControlCallView)
    TextLabelFields: array[0..$103] of Byte;
    Selected: Byte;
    procedure OnStateChange; virtual;
  end;
  TBitmapButtonCallView = object(TBitmapControlCallView)
    Pressed: Byte;
  end;
  TTextInputStateView = object(TBitmapControlCallView)
    FontIndexBytes: array[0..3] of Byte;
    Focused: Byte;
  end;
  TBitmapSliderCallView = object(TBitmapControlCallView)
    Horizontal: Byte;
    Images: array[0..5] of Pointer;
    Minimum, Maximum, Value, Step, Page: LongInt;
    InteractionState: Byte;
    PointerX, PointerY: Integer;
    Changed: Byte;
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
  end;
  PBitmapListCallView = ^TBitmapListCallView;
  TBitmapListCallView = object(TBitmapControlCallView)
    BackgroundBitmap: Pointer;
    NormalFontIndex, SelectedFontIndex, RowHeight, VisibleCapacity: Integer;
    Items: Pointer;
    SelectedIndex, ItemCount, FirstVisibleIndex: Integer;
    procedure OnSelectionChange; virtual;
    function HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;Control:Pointer):Boolean; virtual;
  end;
  TTextInputCallView = object(TBitmapControlCallView)
    InactiveFontIndex, ActiveFontIndex: Word;
    Focused, UnknownStateByte: Byte;
    Text: string;
    Cursor, MaxLength: Byte;
  end;
  PBitmapReference = ^TBitmap;
  { Owning types: direct construction follows reviewed VMT providers per family. }
  POwnedBitmapReference = ^TBitmap;
  TBitmapControlBase = object
   Top,Left,Width,Height:Integer;
   Enabled:Byte;
    procedure Activate; virtual;
  end;
  TBitmapControl = object(TBitmapControlBase)
    procedure Enable(C:Pointer); virtual;
    procedure Disable(C:Pointer;var Back:TBitmap); virtual;
    procedure Draw(C:Pointer); virtual;
    procedure RestoreBackground(C:Pointer;var Back:TBitmap); virtual;
    destructor Destroy;
    constructor Initialize(InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer;
      InitiallyEnabled:Byte);
  end;
  TTextLabel = object(TBitmapControl)
   Text:string;
   TextAlignment,FontIndex:Word;
    constructor Initialize(Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialLeft:Integer;
      InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  TBitmapPercentIndicator = object(TBitmapControl)
   BaseBitmap,OverlayBitmap:POwnedBitmapReference;
   Percent:LongInt;
    procedure Draw(C:Pointer); virtual;
    constructor Initialize(BaseBitmapRef:POwnedBitmapReference; OverlayBitmapRef:POwnedBitmapReference;
      InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  PBitmapToggle = ^TBitmapToggle;
  TBitmapToggle = object(TTextLabel)
   Selected:Byte;
   NormalBitmap,SelectedBitmap:POwnedBitmapReference;
    procedure Draw(C:Pointer); virtual;
    procedure OnStateChange; virtual;
    constructor Initialize(NormalBitmapRef:POwnedBitmapReference; SelectedBitmapRef:POwnedBitmapReference;
      Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialLeft:Integer; InitialTop:Integer;
      InitialWidth:Integer; InitialHeight:Integer);
    procedure ClearSelection(C:Pointer);
  end;
  TExtendedBitmapToggle = object(TBitmapToggle)
   SelectedFontIndex:Word;
    constructor Initialize(NormalBitmapRef:POwnedBitmapReference; SelectedBitmapRef:POwnedBitmapReference;
      Caption:string; InitialTextAlignment:Word; InitialFontIndex:Word; InitialSelectedFontIndex:Word;
      InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  TTextInput = object(TBitmapControl)
   InactiveFontIndex,ActiveFontIndex:Word;
   Focused,UnknownStateByte:Byte;
   Text:string;
   Cursor,MaxLength:Byte;
    procedure Draw(C:Pointer); virtual;
    constructor Initialize(MaximumLength:Byte; InitialText:string; InitialInactiveFontIndex:Word;
      InitialActiveFontIndex:Word; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer;
      InitialHeight:Integer);
  end;
  PBitmapButton = ^TBitmapButton;
  TBitmapButton = object(TBitmapControl)
   Pressed:Byte;
   NormalBitmap,PressedBitmap:POwnedBitmapReference;
   Text:string;
   FontIndex:Word;
    procedure Draw(C:Pointer); virtual;
    function HandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean; virtual;
    function HandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean; virtual;
    constructor Initialize(NormalBitmapRef:POwnedBitmapReference; PressedBitmapRef:POwnedBitmapReference;
      Caption:string; InitialFontIndex:Word; InitialLeft:Integer; InitialTop:Integer; InitialWidth:Integer;
      InitialHeight:Integer);
  end;
  TBitmapSlider = object(TBitmapControl)
   Horizontal:Byte;
   Images:array[0..5]of POwnedBitmapReference;
   Minimum,Maximum,Value,Step,Page:LongInt;
   InteractionState:Byte;
   PointerX,PointerY:Integer;
   Changed:Byte;
    procedure Draw(C:Pointer); virtual;
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
    constructor Initialize(DecreaseBitmapRef:POwnedBitmapReference; IncreaseBitmapRef:POwnedBitmapReference;
      DecreasePressedBitmapRef:POwnedBitmapReference; IncreasePressedBitmapRef:POwnedBitmapReference;
      ThumbBitmapRef:POwnedBitmapReference; TrackBitmapRef:POwnedBitmapReference; InitialLeft:Integer;
      InitialTop:Integer; InitialWidth:Integer; InitialHeight:Integer);
  end;
  PBitmapList = ^TBitmapList;
  TBitmapList = object(TBitmapControl)
   BackgroundBitmap:POwnedBitmapReference;
   NormalFontIndex,SelectedFontIndex,RowHeight,VisibleCapacity:Integer;
   Items:Pointer;
   SelectedIndex,ItemCount,FirstVisibleIndex:Integer;
    procedure Draw(C:Pointer); virtual;
    procedure OnSelectionChange; virtual;
    function HandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean; virtual;
    destructor Destroy;
    constructor Initialize(BackgroundBitmapRef:POwnedBitmapReference; InitialNormalFontIndex:Integer;
      InitialSelectedFontIndex:Integer; InitialRowHeight:Integer; InitialLeft:Integer; InitialTop:Integer;
      InitialWidth:Integer; InitialHeight:Integer);
    function CanScrollBackward:Boolean;
    function CanScrollForward:Boolean;
  end;
  TBitmapControlBaseMethods = object(TBitmapControl)
    procedure CallBaseActivate;
    procedure CallBaseEnable(C:Pointer);
    procedure CallBaseDisable(C:Pointer;var Back:TBitmap);
    procedure CallBaseDraw(C:Pointer);
    procedure CallBaseRestoreBackground(C:Pointer;var Back:TBitmap);
  end;
  TPercentIndicatorBaseMethods = object(TBitmapPercentIndicator)
    procedure CallBaseDraw(C:Pointer);
  end;
  TBitmapToggleBaseMethods = object(TBitmapToggle)
    procedure CallBaseDraw(C:Pointer);
    procedure CallBaseOnStateChange;
  end;
  PBitmapToggleBaseMethods = ^TBitmapToggleBaseMethods;
  TTextInputBaseMethods = object(TTextInput)
    procedure CallBaseDraw(C:Pointer);
  end;
  TBitmapButtonBaseMethods = object(TBitmapButton)
    procedure CallBaseDraw(C:Pointer);
    function CallBaseHandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean;
    function CallBaseHandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean;
  end;
  TBitmapSliderBaseMethods = object(TBitmapSlider)
    procedure CallBaseOnArrowPress;
    procedure CallBaseOnRelease;
    procedure CallBaseOnPageStep;
  end;
  PBitmapSliderBaseMethods = ^TBitmapSliderBaseMethods;
  TBitmapListBaseMethods = object(TBitmapList)
    procedure CallBaseDraw(C:Pointer);
    procedure CallBaseOnSelectionChange;
    function CallBaseHandlePointerEvent(PointerX,PointerY:Word;ShiftState:Byte;C:Pointer):Boolean;
  end;
  PBitmapListBaseMethods = ^TBitmapListBaseMethods;
""",
}

MEASURED_VARS: dict[int, str] = {
    4: "",
    19: r"""var
  TerrainPathPointBounds: array[0..12, 0..3] of Integer absolute DataVal.TerrainPathPointBoundsBytes;
""",
    23: "",
    9: r"""var
  UnresolvedMonitorSpanFirstWord: Word;
  Pad3D96: array[0..5] of Byte;
  UnresolvedMonitorSpanLastWord: Word;""",
    5: r"""var
  Pad3D9E: array[0..17] of Byte;
  UnresolvedAuctionWord: Word;
  Pad3DB2: array[0..27] of Byte;""",
    20: r"""var
  ReplayDelayTableBase: Word absolute DataVal.SoundReplayDelayHeadBytes;
  Pad3E24: array[0..41] of Byte absolute DataVal.SoundLoadedFlagBytes;""",
    22: r"""type
  TPointerInputState = packed record
    MouseX, MouseY, PreviousMouseX, PreviousMouseY: Integer;
    ShiftBits, UnresolvedByte: Byte;
    DragStartTerrainKind, DragStartSlopeKind: Byte;
  end;
  TAIConstructionView = packed record
    Prefix: array[0..33] of Byte;
    CandidatePoints, SearchSeedPoints: Pointer;
    RouteStartPoints, RouteStartDirections: Pointer;
    UnresolvedActorWordTables: array[0..3] of Pointer;
    TaskIteration: LongInt;
  end;
  TFinanceTerms = packed record
    RepairCostFactor, CompanyChargeMultiplier, AILoanStep: LongInt;
    LoanLimit, LoanChargeFactor, InitialFunds: LongInt;
  end;
  TEconomyStatisticsView = packed record
    UnevenGroundCost, FixedCharge, StatisticsDivisor: LongInt;
    StatisticsMatrix: Pointer;
  end;
  TEconomyModelStateView = packed record
    Statistics: TEconomyStatisticsView;
    RoadConnectionDivisor, UnresolvedBeforeConversions: Byte;
    RoadConnectionConversions: array[-1..4] of Byte;
    DecayProbabilities: array[0..2] of Byte;
    UnresolvedBeforeCategoryCosts: Byte;
    CategoryCosts: Pointer;
  end;
  TAICategoryCostView = packed record
    Prefix: array[0..27] of Byte;
    Table: Pointer;
  end;
  TAIQueueView = packed record
    FootprintRouteQueues, RouteCandidateQueues, BuildingChoiceBuckets: Pointer;
  end;
  TInfoBoxTablePointers = packed record
    GroupLayouts: Pointer;
    Buttons: Pointer;
    GroupButtonMasks: Pointer;
    ModeGroupMasks: Pointer;
    CategoryNames: Pointer;
  end;
const
  PointerInputStateSize = 1 div Ord(SizeOf(TPointerInputState) = 12);
  AIConstructionViewSize = 1 div Ord(SizeOf(TAIConstructionView) = 70);
  AIQueueViewSize = 1 div Ord(SizeOf(TAIQueueView) = 12);
  InfoBoxTablePointersSize = 1 div Ord(SizeOf(TInfoBoxTablePointers) = 20);
  ScatterOddsSlot = 0;
  ScatterRadiusSlot = 1;
  CentralRadiusSlot = 2;
  CentralOddsSlot = 3;
  OffsetCentralOddsSlot = 4;
  PrimaryPolygonCountSlot = 5;
  SecondaryPolygonCountSlot = 6;
  PrimaryPolygonRadiusSlot = 7;
  SecondaryPolygonRadiusSlot = 8;
  PrimaryPolygonJitterSlot = 9;
  SecondaryPolygonJitterSlot = 10;
  TerrainEditHeightSlot = 11;
  TerrainEditStructureSlot = 12;
  TerrainPolygonMaskSlot = 13;
  TerrainPolygonBackupSlot = 14;
  TerrainProgressSlot = 15;
  CreditWindowSlot = 16;
  PauseWindowSlot = 17;
type
  TSpriteRenderStateView = packed record
    Prefix: array[0..5] of Byte;
    MaskX, MaskY, Width, SourceX, SourceY, Top, Left, BaseY, Height, DrawHeight: Integer;
    Sheet, Pattern, OffsetX, Elevation: Integer;
    UnresolvedBeforeKind: array[0..3] of Byte;
    Kind: Byte;
    UnresolvedAfterKind: Byte;
    ClipHeight, ClipWidth, ClipMaskX, ClipMaskY, ClipSourceX, ClipSourceY: Integer;
    UnresolvedBeforeClipPosition: array[0..1] of Byte;
    ClipX, ClipY: Integer;
  end;
  TSpriteBackgroundScratchView = packed record
    Prefix: array[0..39] of Byte;
    ClipHeight, ClipWidth, ClipMaskX, ClipMaskY: Word;
    SkippedBeforeScreen: array[0..5] of Byte;
    ScreenX, ScreenY: Integer;
    UnresolvedTail: array[0..1] of Byte;
  end;
  TBitmapCanvasHandles = packed record
    PalmCanvas, HouseCanvas, Building6Canvas, GroundAnimation2Canvas: Word;
    Building5Canvas, AutoCanvas, UnresolvedBeforeGroundCanvas, GroundCanvas: Word;
    UnresolvedBeforeBuilding9Canvas, Building9Canvas, UnresolvedAfterBuilding9Canvas: Word;
    GroundAnimationCanvas: Word;
    UnresolvedBeforeFlightCanvas: array[0..2] of Word;
    FlightCanvas, UnresolvedBeforeMainCanvas, MainCanvas: Word;
  end;
  TEndMenuResourceState = packed record
    BackgroundBitmapPtr, PressedButtonsBitmapPtr: Pointer;
    PressedControlId, UnresolvedTail: Byte;
  end;
  TSavedWindowPosition = packed record
    Left, Top: Integer;
  end;
  TAuctionDecisionView = packed record
    UnresolvedTimedEventWord: Word;
    SavedMainWindowPosition: TSavedWindowPosition;
    FormPtr: Pointer;
    SkippedBeforeBidLimits: array[0..5] of Byte;
    BidLimits: array[1..8] of LongInt;
    SelectorBits: Word;
    SkippedBeforeSabotageItem: array[0..73] of Byte;
    SelectedSabotageItem: ShortInt;
    SkippedTailByte: Byte;
  end;
  TWaveOutputStateView = packed record
    UnresolvedPrefix: array[0..3] of Byte;
    SavedOutputVolume: LongInt;
  end;
  TPlayerSetupSnapshotView = packed record
    PlayerColorOrder: array[0..7] of Byte;
    PlayerDisplayName: string[255];
  end;
  TGraphicResourceStateView = packed record
    LowQualitySound, UnresolvedAfterSoundQuality: Byte;
    GraphicPositionsPtr, GroupPositionsPtr: Pointer;
  end;
  TTerrainPositionPointers = packed record
    RoadPositionsPtr, RiverPositionsPtr: Pointer;
  end;
  TActorLedgerAndWaveView = packed record
    Balances, LoanBalances, LoanCharges, ClassZeroCounts: array[1..8] of LongInt;
    PrimaryWaveDivisor, SecondaryWaveDivisor: Integer;
  end;
  TIsometricGridPoint = packed record
    X, Y: Integer;
  end;
  TIsometricCoordinateGrid = array[0..10, 0..60] of TIsometricGridPoint;
  TSharedTextPointerView = packed record
    CommonCaptionsPtr, CurrencyTextPtr: Pointer;
    SabotageHeadingPtr, SabotageCancelPtr, SabotageApplyPtr: Pointer;
  end;
  TSharedBitmapSlots = packed record
    BackgroundCanvasDC: Word;
    PalmAtlasBitmap, AircraftAtlasBitmap, GroundAtlasBitmap: Pointer;
    BuildingAtlas1Bitmap, BuildingAtlas6Bitmap, BuildingAtlas5Bitmap, BuildingAtlas9Bitmap: Pointer;
    SceneBackgroundBitmap, ButtonBitmap, DisabledButtonBitmap: Pointer;
    InfoStripBackgroundBitmap, StatusStripBackgroundBitmap: Pointer;
    ThumbBitmap, VerticalTrackBitmap, HorizontalTrackBitmap: Pointer;
    UpPressedBitmap, DownPressedBitmap: Pointer;
  end;
  TAdditionalBitmapSlots = packed record
    UnresolvedPrefix: array[0..3] of Byte;
    GroundAnimationBitmap, GroundAnimation2Bitmap, AutoBitmap: Pointer;
  end;
  TCurrencyDisplayState = packed record
    Prefix: array[0..255] of Byte;
    Factor: LongInt;
  end;
  TContextHintFormSlot = packed record
    SkippedBeforeForm: array[0..$FB] of Byte;
    FormPointer: Pointer;
  end;
  TFileMenuStorageView = packed record
    FormPtr, BackgroundBitmapPtr: Pointer;
    NameEntryAction, PressedRegion: Byte;
    MapNameHead: Pointer;
    MapCount: Word;
    MapListCached, UnresolvedTailByte: Byte;
  end;
  TToolPreviewStorageView = packed record
    ActorCount, TileX, TileY: Word;
    AnimationFrame, UnresolvedTailByte: Byte;
  end;
  TOptionsFormSlotView = packed record
    Prefix: array[0..7] of Byte;
    FormPtr: Pointer;
  end;
const
  AuctionDecisionViewSizeCheck = 1 div Ord(SizeOf(TAuctionDecisionView) = 126);
  ActorLedgerAndWaveSizeCheck = 1 div Ord(SizeOf(TActorLedgerAndWaveView) = 132);
  PlayerSetupSnapshotSizeCheck = 1 div Ord(SizeOf(TPlayerSetupSnapshotView) = 264);
  WaveOutputStateSizeCheck = 1 div Ord(SizeOf(TWaveOutputStateView) = 8);
  GraphicResourceStateSizeCheck = 1 div Ord(SizeOf(TGraphicResourceStateView) = 10);
  TerrainPositionPointersSizeCheck = 1 div Ord(SizeOf(TTerrainPositionPointers) = 8);
  IsometricCoordinateGridSizeCheck = 1 div Ord(SizeOf(TIsometricCoordinateGrid) = 2684);
  FileMenuStorageSizeCheck = 1 div Ord(SizeOf(TFileMenuStorageView) = 18);
  SharedBitmapStorageSizeCheck = 1 div Ord(SizeOf(TSharedBitmapSlots) = 70);
  SpriteRenderStateSizeCheck = 1 div Ord(SizeOf(TSpriteRenderStateView) = 58);
  WindowUiStateSizeCheck = 1 div Ord(SizeOf(TWindowUiStateView) = 96);
  BitmapCanvasHandlesSizeCheck = 1 div Ord(SizeOf(TBitmapCanvasHandles) = 36);
  EndMenuResourceStateSizeCheck = 1 div Ord(SizeOf(TEndMenuResourceState) = 10);
  EconomyModelStateSizeCheck = 1 div Ord(SizeOf(TEconomyModelStateView) = 32);
  SpriteBackgroundScratchSizeCheck = 1 div Ord(SizeOf(TSpriteBackgroundScratchView) = 60);
  AdditionalBitmapStorageSizeCheck = 1 div Ord(SizeOf(TAdditionalBitmapSlots) = 16);

var
{$IFDEF ENGLISH}
  ModuleHandleWord: Word;
{$ENDIF}
  ProgramAndAccountingStorage: array[0..107] of Byte;
  AccountingSaveBlockHead: Word;
  OwnerLedgerRow0Actor1HighWord: Word;
  Pad0C54: array[0..27] of Byte;
  OwnerLedgerRow1Actor1LowWord: Word;
  OwnerLedgerRow1Actor1HighWord: Word;
  Pad0C74: array[0..27] of Byte;
  OwnerLedgerRow2Actor1LowWord: Word;
  OwnerLedgerRow2Actor1HighWord: Word;
  Pad0C94: array[0..27] of Byte;
  OwnerLedgerRow3Actor1LowWord: Word;
  OwnerLedgerRow3Actor1HighWord: Word;
  Pad0CB4: array[0..27] of Byte;
  OwnerLedgerRow4Actor1LowWord: Word;
  OwnerLedgerRow4Actor1HighWord: Word;
  Pad0CD4: array[0..27] of Byte;
  OwnerLedgerRow5Actor1LowWord: Word;
  OwnerLedgerRow5Actor1HighWord: Word;
  Pad0CF4: array[0..27] of Byte;
  OwnerLedgerRow6Actor1LowWord: Word;
  OwnerLedgerRow6Actor1HighWord: Word;
  Pad0D14: array[0..27] of Byte;
  OwnerLedgerRow7Actor1LowWord: Word;
  OwnerLedgerRow7Actor1HighWord: Word;
  Pad0D34: array[0..27] of Byte;
  OwnerLedgerRow8Actor1LowWord: Word;
  OwnerLedgerRow8Actor1HighWord: Word;
  Pad0D54: array[0..27] of Byte;
  OwnerLedgerRow9Actor1LowWord: Word;
  OwnerLedgerRow9Actor1HighWord: Word;
  Pad0D74: array[0..27] of Byte;
  OwnerLedgerRow10Actor1LowWord: Word;
  OwnerLedgerRow10Actor1HighWord: Word;
  AccountingSaveTailAndBoundStorage: array[0..75] of Byte;
  RegionAccountingCursorOffset: Word;
  RegionAccountingCursorSelector: Word;
  FirstChildReferenceCursorOffset: Word;
  FirstChildReferenceCursorSelector: Word;
  RegionScoreLinkCursorOffset: Word;
  RegionScoreLinkCursorSelector: Word;
  FirstChildAccountingCursorOffset: Word;
  FirstChildAccountingCursorSelector: Word;
  SecondChildAccountingCursorOffset: Word;
  SecondChildAccountingCursorSelector: Word;
  PlacementValueCursorStorage: array[0..3] of Byte;
  AccountingTotalLowWord: Word;
  AccountingTotalHighWord: Word;
  Pad0DFC: array[0..3] of Byte;
  AccountingRemainderLowWord: Word;
  AccountingRemainderHighWord: Word;
  Pad0E04: array[0..3] of Byte;
  AccountingValueBandStorage: Byte;
  Pad0E09: Byte;
  AccountingLoopIndexStorage: Word;
  AccountingFootprintXStorage: Word;
  AccountingFootprintYStorage: Word;
  AccountingCategoryIndexStorage: Byte;
  CategoryBandRemaindersStorage: array[0..2, 0..9] of LongInt;
  CategoryRemaindersStorage: array[3..9] of LongInt;
  AccountingTileRatingStorage: Word;
  AccountingRatingChangedStorage: Word;
  FirstWeightedScoreLowWord: Word;
  FirstWeightedScoreHighWord: Word;
  SecondWeightedScoreLowWord: Word;
  SecondWeightedScoreHighWord: Word;
  FirstWeightedScore: LongInt absolute FirstWeightedScoreLowWord;
  SecondWeightedScore: LongInt absolute SecondWeightedScoreLowWord;
  InstallationDirectoryStorage: array[0..145] of Byte;
  InstallationDirectory: string[144] absolute InstallationDirectoryStorage;
  GameDataPathHead: array[0..0] of Char;
  GameDataPathTail: array[0..143] of Byte;
  GameDataPathSpan: array[0..145] of Byte absolute GameDataPathHead;
  GameDataDirectory: string[144] absolute GameDataPathHead;
  AuktionTxt: array[0..22] of Char;
  Pad4E8B: Byte;
  Pad4E8C: array[0..267] of Byte;
  MusicDirectoryView: TMusicDirectoryView absolute Pad4E8C;
  BitmapPathHead: array[0..3] of Char;
  Pad4F9C: array[0..243] of Byte;
  GraphicsPathSpan: array[0..247] of Byte absolute BitmapPathHead;
  BitmapDirectory: string[144] absolute BitmapPathHead;
  MovieDirectoryView: TMovieDirectoryView absolute BitmapPathHead;
  TileAnchorA: array[0..481] of Byte;
  MapScenarioSoundPaths: TMapScenarioSoundPaths absolute TileAnchorA;
{$IFDEF ENGLISH}
  UpgradeDirectoryPath: string[144];
{$ENDIF}
  PendingGeneratedMapFileName: string[144];
  SpeechDirectoryPaths: array[0..2] of string[144];
  ShutdownObjects: array[0..8] of TObject;
  GraphicResourceStorage: array[0..9] of Byte;
  GraphicResources: TGraphicResourceStateView absolute GraphicResourceStorage;
  GroundNumberTablePtr: Pointer;
  TerrainPositionPointerStorage: array[0..7] of Byte;
  TerrainPositionTables: TTerrainPositionPointers absolute TerrainPositionPointerStorage;
  TileRenderDefinitionsPtr: Pointer;
  BuildingPositionPointerStorage: array[0..3] of Byte;
  BuildingPositionsPtr: Pointer absolute BuildingPositionPointerStorage;
  SabotageTargetSelectionFlag: Byte;
  UnresolvedByteAfterSabotageFlag: Byte;
  DisplayWidth: Word;
  DisplayHeight: Word;
  TerrainHeightMap: PTileByteGrid;
  TerrainBaseKindMap: PTileByteGrid;
  StructureTileKindMap: PTileByteGrid;
  TerrainSlopeKindMap: PTileByteGrid;
  TileVisualVariantMap: PTileByteGrid;
  TileOwnerIdMap: PTileByteGrid;
  TileRatingMap: PTileByteGrid;
  PrimaryActorTileStateMap: PTileByteGrid;
  SecondaryActorTileStateMap: PTileByteGrid;
  CoarseMapValues: PCoarseMapValues;
  TileRegionIdHalfMap: PTileWordGrid;
  HighestRegionId: Word;
  Pad552E: array[0..1] of Byte;
  ViewportOriginX: Word;
  ViewportOriginXSigned: Integer absolute ViewportOriginX;
  ViewportOriginY: Word;
  ViewportOriginYSigned: Integer absolute ViewportOriginY;
  ViewportParityBias: Word;
  IsometricGridHead: array[0..609] of Byte;
  IsometricGridTail: array[0..2073] of Byte;
  IsometricGrid: TIsometricCoordinateGrid absolute IsometricGridHead;
  UnknownMapSaveWord5FB2: Word;
  UnknownMapSaveWord5FB4: Word;
  UnknownMapSaveWord5FB6: Word;
  UnknownMapSaveWord5FB8: Word;
  UnknownMapSaveWord5FBA: Word;
  UnknownMapSaveWord5FBC: Word;
  MainMenuItemWord: Word;
  MainMenuItemIndex: Byte absolute MainMenuItemWord;
  PalmAtlasDC: Word;
  HouseAtlasDC: Word;
  Pad5FC4: array[0..9] of Byte;
  GroundAtlasDC: Word;
  Pad5FD0: array[0..17] of Byte;
  MainMapCanvasHandle: Word;
  BitmapCanvases: TBitmapCanvasHandles absolute PalmAtlasDC;
  SharedBitmapStorage: array[0..69] of Byte;
  SharedBitmapSlots: TSharedBitmapSlots absolute SharedBitmapStorage;
  LeftScrollPressedBitmap: Pointer;
  RightScrollPressedBitmap: Pointer;
  AdditionalBitmapStorage: array[0..15] of Byte;
  AdditionalBitmapSlots: TAdditionalBitmapSlots absolute AdditionalBitmapStorage;
  WindowDragCursor: Pointer;
  WindowDragOffset: Pointer;
  ModeButtonCanvasStorage: array[0..1] of Byte;
  ModeButtonCanvasHandle: Word absolute ModeButtonCanvasStorage;
  SavedMapPointBits: Pointer;
  UnknownMapSaveCell6050: Pointer;
  HoldMouseHistory: Byte;
  UnresolvedByteAfterMouseHistory: Byte;
  ActiveMapToolMode: Word;
  SelectedConstructionKindStorage: array[0..1] of Byte;
  SelectedConstructionKindWord: Word absolute SelectedConstructionKindStorage;
  HoveredTileX: Word;
  HoveredTileY: Word;
  UnknownMapSaveWord605E: Word;
  Pad6060: array[0..1] of Byte;
  ProjectedPixelX: Word;
  ProjectedPixelY: Word;
  UnknownMapSaveWord6066: Word;
  UnknownMapSaveWord6068: Word;
  UnknownMapSaveWord606A: Word;
  UnknownMapSaveWord606C: Word;
  UnknownMapSaveWord606E: Word;
  UnknownMapSaveWord6070: Word;
  UnknownMapSaveWord6072: Word;
  UnknownMapSaveWord6074: Word;
  SpriteDescriptorIndex: Word;
  Pad6078: array[0..1] of Byte;
  UnknownMapSaveWord607A: Word;
  UnknownMapSaveWord607C: Word;
  UnknownMapSaveWord607E: Word;
  ProjectedCornerHeight: Byte;
  ProjectedTileVariant: Byte;
  Pad6082: array[0..1] of Byte;
  ElevationPixelOffset: Word;
  RenderedTileImageHeightStorage: Word;
  RenderedObjectSheet: Word;
  RenderedTilePaintedStorage: Word;
  Pad608C: array[0..1] of Byte;
  UnknownMapSaveWord608E: Word;
  UnknownMapSaveSpan6090: array[0..670] of Byte;
  UnresolvedByteAfterMapSaveSpan: Byte;
  MidiVolumeBits: Pointer;
  WaveEffectsVolume: LongInt;
  NewsVolume: LongInt;
  NewsVolumePointerView: Pointer absolute NewsVolume;
  WaveOutputStateStorage: array[0..7] of Byte;
  WaveOutputState: TWaveOutputStateView absolute WaveOutputStateStorage;
  DragPreviewStartX: Word;
  DragPreviewStartY: Word;
  DragPreviewEndCoordBits: Pointer;
  DragPreviewActiveFlag: Byte;
  PlayerSetupSnapshotStorage: array[0..263] of Byte;
  PlayerSetupSnapshot: TPlayerSetupSnapshotView absolute PlayerSetupSnapshotStorage;
  BackgroundFormPtr: Pointer;
  WindowUiStateStorage: array[0..95] of Byte;
  WindowUiState: TWindowUiStateView absolute WindowUiStateStorage;
  BlockedTileX: Word;
  BlockedTileY: Word;
  LocaleModeStorage: array[0..0] of Byte;
  LocaleMode: Byte absolute LocaleModeStorage;
  CoarseMapEffectExtent: Byte;
  StructureOverviewPadding: Word;
  FinanceParametersStorage: array[0..23] of Byte;
  FinanceTerms: TFinanceTerms absolute FinanceParametersStorage;
  TerrainRaiseToOneCost: LongInt;
  TerrainRaiseAboveOneCost: LongInt;
  TerrainLowerToZeroCost: LongInt;
  TerrainLowerAboveZeroCost: LongInt;
  DemolitionAndLineCostStorage: array[0..7] of Byte;
  TerrainEditKind12RemovalCost: LongInt;
  EconomyModelStorage: array[0..31] of Byte;
  EconomyModelState: TEconomyModelStateView absolute EconomyModelStorage;
  EconomyStatistics: TEconomyStatisticsView absolute EconomyModelStorage;
  AICategoryCosts: TAICategoryCostView absolute EconomyModelStorage;
  BuildMenuFormPtr: Pointer;
  ModeButtonStates: array[0..23] of Byte;
  MainScreenFormPtr: Pointer;
  TimedEventTableStorage: array[0..3] of Byte;
  TimedEventTablePtr: Pointer absolute TimedEventTableStorage;
  EventClockStorage: Pointer;
  EventClockWords: TEventClockWordPair absolute EventClockStorage;
  AuctionStateStorage: array[0..125] of Byte;
  AuctionDecisions: TAuctionDecisionView absolute AuctionStateStorage;
  SabotageActionsPtr: Pointer;
  SabotageWindowStorage: array[0..21] of Byte;
  GameCalendar: Pointer;
  FontGlyphColumns: Pointer;
  FontGlyphAdvances: Pointer;
  FontBitmap: Pointer;
  FontCanvasHandle: Word;
  InfoBoxTablesStorage: array[0..19] of Byte;
  InfoBoxTables: TInfoBoxTablePointers absolute InfoBoxTablesStorage;
  InfoBoxFormPtr: Pointer;
  FileMenuStorage: array[0..17] of Byte;
  FileMenuState: TFileMenuStorageView absolute FileMenuStorage;
  EndFormPtr: Pointer;
  EndMenuResourceStorage: array[0..9] of Byte;
  EndMenuResources: TEndMenuResourceState absolute EndMenuResourceStorage;
  CompassFormPtr: PCompassButtonArrayView;
  DummyFormPtr: Pointer;
  MonitorFormPtr: Pointer;
  NewsVideoPlaying: Byte;
  NewsSpeechOpen: Byte;
  NewsCenterOnEvent: Byte;
  Pad662F: Byte;
  NewsMediaNamesPtr: Pointer;
  NewsTitleTextPtr: Pointer;
  SelectedNewsIndex: Word;
  NewsQueuePtr: Pointer;
  NewsTemplateTablePtrs: array[0..2] of Pointer;
  NewsWindowLeft: Word;
  NewsWindowTop: Word;
  NewsPressedRegionStorage: array[0..1] of Byte;
  NewsWindowBackgroundBitmap: Pointer;
  NewsEntryPhotoPtrStorage: array[0..3] of Byte;
  NewsTitleBackgroundBitmap: Pointer;
  NewsCanvasHandleBytes: array[0..5] of Byte;
  NewsMonitorCloseRequested: Byte;
  NewsMonitorInputReady: Byte;
  LatestNewsSlotIndex: Word;
  NewsButtonStripBitmap: Pointer;
  NewsButtonStripCanvasHandleStorage: array[0..1] of Byte;
  NewsAnimationBitmap: Pointer;
  NewsPlaybackStateBytes: array[0..5] of Byte;
  NewsPlaybackStartTickLowWord: Word;
  NewsPlaybackStartTickHighWord: Word;
  NewsSpeechStartStateBytes: array[0..1] of Byte;
  NewsQueueEmptyFlag: Byte;
  NewsAutoPlaybackActive: Byte;
  SlopeRotationTablePtr: Pointer;
  RotatedUpperGroundTilesPtr: Pointer;
  RotatedLowerGroundTilesPtr: Pointer;
  RowStepXTablePtr: Pointer;
  RowStepYTablePtr: Pointer;
  ColumnTileXOffsetsPtr: Pointer;
  RowTileXOffsetsPtr: Pointer;
  ColumnTileYOffsetsPtr: Pointer;
  RowTileYOffsetsPtr: Pointer;
  RenderSpanWidth: Word;
  RenderHalfWidth: Word;
  RenderObjectElevation: Word;
  RenderRowParity: Word;
  RenderColumnParity: Word;
  RenderExtraRowIndex: Word;
  RenderColumnIndex: Word;
  RenderScreenX: Word;
  RenderScreenY: Word;
  RenderDestinationY: Word;
  RenderLimitY: Word;
  RenderWorldX: Word;
  RenderWorldY: Word;
  RenderGroundMaskPending: Byte;
  RenderTerrainElevation: Byte;
  RenderSlopeKind: Byte;
  RenderGroundKind: Byte;
  RenderStructureKind: Byte;
  RenderTileVariant: Byte;
  RenderDamageRectsPtr: Pointer;
  RenderOwnerMarkRectsPtr: Pointer;
  StartFormPtr: Pointer;
  StartNormalModeCaption: string;
  StartScenarioModeCaption: string;
{$IFDEF ENGLISH}
  StartScenarioDescriptions: array[0..11] of string;
{$ELSE}
  StartScenarioDescriptions: array[0..5] of string;
{$ENDIF}
  StartScenarioModeActive: Byte;
  LoadGameFormPtr: Pointer;
  MapFileCacheAndOptionsStorage: array[0..11] of Byte;
  OptionsFormSlot: TOptionsFormSlotView absolute MapFileCacheAndOptionsStorage;
  HighscoreFormPtr: Pointer;
  HighScoreTablePtr: Pointer;
{$IFDEF ENGLISH}
  LegacyHighScoreTablePtr: Pointer;
{$ENDIF}
  SelectedHighScoreCategory: Byte;
  HighScoreCaptionsPtr: Pointer;
{$IFDEF ENGLISH}
  AdditionalHighScoreCaptionsPtr: Pointer;
{$ENDIF}
  EndingFormPtr: Pointer;
  MusicTrackEnabledFlags: array[0..6] of Byte;
  SelectedMusicTrack: Integer;
  SavedMusicPosition: LongInt;
  ScaledMidiVolume: LongInt;
  { Compatibility view spanning caption, ending-form and music storage. }
{$IFDEF ENGLISH}
  EndingMusicStateView: array[0..25] of Byte absolute AdditionalHighScoreCaptionsPtr;
{$ELSE}
  EndingMusicStateView: array[0..25] of Byte absolute HighScoreCaptionsPtr;
{$ENDIF}
  FinanceMenuFormPtr: PUnresolvedLongValueTableView;
  PlacementHeadOffset: Word;
  PlacementHeadSelector: Word;
  RegionHeadOffset: Word;
  RegionHeadSelector: Word;
  FirstRegionChildHeadOffset: Word;
  FirstRegionChildHeadSelector: Word;
  SecondRegionChildHeadOffset: Word;
  SecondRegionChildHeadSelector: Word;
  PlacementNodeCount: Word;
  FirstRegionChildCount: Word;
  SecondRegionChildCount: Word;
  GlobalStatisticsSlotStorage: array[0..5] of Byte;
  ActorStatusPtr: Pointer;
  ActorLoanRequestFlags: array[0..7] of Byte;
  ActorLedgerAndWaveStorage: array[0..131] of Byte;
  ActorLedgerAndWave: TActorLedgerAndWaveView absolute ActorLedgerAndWaveStorage;
  MenuWindowOffset: Word;
  MenuWindowSelector: array[0..1] of Byte;
  MenuMode: Word;
  MenuTextTablePointer: array[0..3] of Byte;
  MenuSelectedIndex: Word;
  MenuEntriesOffset: Word;
  Pad182E: array[0..1] of Byte;
  MenuLastEntryIndex: Word;
  CompactActorFrameTablePtr: Pointer;
  ActorRouteMask: Word;
  InitialEffectTileTravelCount: Word;
  ToolPreviewStorage: array[0..7] of Byte;
  ToolPreviewState: TToolPreviewStorageView absolute ToolPreviewStorage;
  Slots: PObjectSlotViews;
  Table: PByteAnimationFrameTable;
  TransitionRowsStorage: array[0..3] of Byte;
  ActorCoordinateFrameTablePtr: Pointer;
  ActorSpriteHalfWidth: Word;
  SpriteHalfHeightStorage: array[0..1] of Byte;
  ActorSpriteMetricsTablePtr: Pointer;
  SpawnedKind2Count: Word;
  SpawnedKind3Count: Word;
  PreviewKindStorage: array[0..1] of Byte;
  ActorSlotHighWater: Word;
  PreviewOriginStorage: array[0..3] of Byte;
  ProjectedTileRow: Word;
  ProjectedTileColumn: Word;
  VisibleActorCount: SmallInt;
  VisibleActorsPtr: PActorSortEntries;
  SpriteRenderScratchStorage: array[0..59] of Byte;
  SpriteBackgroundScratch: TSpriteBackgroundScratchView absolute SpriteRenderScratchStorage;
  SpawnOriginLowWord: Word;
  SpawnOriginHighWord: Word;
  PointerInputStorage: array[0..11] of Byte;
  PointerInput: TPointerInputState absolute PointerInputStorage;
  EventCompensationLowWord: Word;
  EventCompensationHighWord: Word;
  EventCompensationEnabled: Byte;
  UnresolvedByteAfterCompensationFlag: Byte;
  AreaEffectCenterX: Word;
  AreaEffectCenterY: Word;
  SabotageEventSlotsOffset: Word;
  SabotageEventSlotsSelector: Word;
  BuildingEventSlotsOffset: Word;
  AIWaitTicks: array[0..7] of Word;
  AIRedevelopmentTicks: array[0..7] of Word;
  AIConstructionStorage: array[0..69] of Byte;
  AIConstruction: TAIConstructionView absolute AIConstructionStorage;
  AIBuildStateTablePtr: Pointer;
  AITaskStateTablePtr: Pointer;
  AIChosenCategoryTablePtr: Pointer;
  AIBuildBeforeCoverageFlags: Pointer;
  AIInitialRouteFlags: Pointer;
  AIChosenBuildingTablePtr: Pointer;
  AIBuildStepStateTablePtr: Pointer;
  AIQueueAndChoiceStorage: array[0..11] of Byte;
  AIQueues: TAIQueueView absolute AIQueueAndChoiceStorage;
  AIBuildingRulesTablePtr: Pointer;
  AIBuildStateText: string[255];
  MapWorkspacePointers: array[0..17] of Pointer;
  OverviewMapFormPtr: Pointer;
  SwapP22A: TMapTilePoint;
  SwapP22B: TMapTilePoint;
  TileAnchorB: array[0..259] of Byte;
  ContextHintFormSlot: TContextHintFormSlot absolute TileAnchorB;
  CurrencyDisplayState: TCurrencyDisplayState absolute TileAnchorB;
  StatusMessagesPtr: Pointer;
  SharedTextPointerStorage: array[0..19] of Byte;
  SharedTextPointers: TSharedTextPointerView absolute SharedTextPointerStorage;
  BuildingCategoryNamesPtr: Pointer;
  BuildingShortNamesPtr: Pointer;
  BuildingLongNamesPtr: Pointer;
  BuildingPricesPtr: Pointer;
  BuildingAttributesPtr: Pointer;
  { ADDRESS: MAIN 0x00227376 }
  UnresolvedBuffer: Pointer;
  { ADDRESS: MAIN 0x0022737A }
  ContextHints: Pointer;
""",
    17: r"""var
  SortAnchor17: array[0..15] of Byte;
""",
    6: r"""var
  MonateText6: string;
""",
}
