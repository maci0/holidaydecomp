unit Start;
{ Reconstructed scaffold, holiday.exe code segment 11 (17387 bytes).
  This is form unit for TStartform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TStartform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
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
  PUnusedSelectionInputView = ^TUnusedSelectionInputView;
  TUnusedStartWindowBytes=array[0..$3581]of Byte;
  PUnusedStartWindowBytes=^TUnusedStartWindowBytes;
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
  PStartControlDispatchView = ^TStartControlDispatchView;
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
    GameTitleInput: TStartControlDispatchView;
    GameTitleInputBytes: array[0..263] of Byte;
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
    GameTitleInput: TStartControlDispatchView;
    GameTitleInputBytes: array[0..263] of Byte;
    EconomyLevelSlider: TStartControlDispatchView;
  end;
{$ENDIF}
  PStartModeControlsView = ^TStartModeControlsView;
  PStartFormSlot = ^Pointer;
  PStartWindowStateView = ^TStartWindowStateView;
  PWordValue = ^Word;
  TPlayerColorOrder = array[0..8] of Byte;
  PPlayerColorOrder = ^TPlayerColorOrder;
procedure ShowStartWindow(var Window: TStartModeControlsView);
procedure LoadStartWindowText(Window: PStartWindowTextView);
procedure InitializeStartWindow(var Window: TStartWindowStateView);
procedure ReleaseStartWindowBitmaps(Window: PStartWindowStateView);


type
  TStartform = class(TForm)
  published
    Bild: TImage;
  private
    { Observed private fields; original field names are unresolved. }
{$IFDEF ENGLISH}
    PadBeforeTerrainSetting1Slider: array[0..111] of Byte;
{$ELSE}
    PadBeforeTerrainSetting1Slider: array[0..103] of Byte;
{$ENDIF}
    TerrainSetting1Slider: TStartControlAnchor;
    PadAfterTerrainSetting1Slider: array[0..60] of Byte;
    TerrainSetting2Slider: TStartControlAnchor;
    PadAfterTerrainSetting2Slider: array[0..60] of Byte;
    OpponentCountSlider: TStartControlAnchor;
    PadAfterOpponentCountSlider: array[0..60] of Byte;
    TerrainIterationsSlider: TStartControlAnchor;
    PadAfterTerrainIterationsSlider: array[0..60] of Byte;
    StartGameButton: TStartControlDispatchView;
    PadAfterStartGameButton: array[0..266] of Byte;
    ScenarioModeButton: TStartControlDispatchView;
    PadAfterScenarioModeButton: array[0..266] of Byte;
    LoadGameButton: TStartControlDispatchView;
    PadAfterLoadGameButton: array[0..266] of Byte;
    ExitButton: TStartControlDispatchView;
    PadAfterExitButton: array[0..6499] of Byte;
    Mode0Toggle: TStartControlAnchor;
    PadAfterMode0Toggle: array[0..280] of Byte;
    Mode2Toggle: TStartControlAnchor;
    PadAfterMode2Toggle: array[0..280] of Byte;
    Mode1Toggle: TStartControlAnchor;
    PadAfterMode1Toggle: array[0..280] of Byte;
    YellowToggle: TStartControlAnchor;
    PadAfterYellowToggle: array[0..278] of Byte;
    OrangeToggle: TStartControlAnchor;
    PadAfterOrangeToggle: array[0..278] of Byte;
    RedToggle: TStartControlAnchor;
    PadAfterRedToggle: array[0..278] of Byte;
    PurpleToggle: TStartControlAnchor;
    PadAfterPurpleToggle: array[0..278] of Byte;
    PinkToggle: TStartControlAnchor;
    PadAfterPinkToggle: array[0..278] of Byte;
    CyanToggle: TStartControlAnchor;
    PadAfterCyanToggle: array[0..278] of Byte;
    BlueToggle: TStartControlAnchor;
    PadAfterBlueToggle: array[0..278] of Byte;
    GreenToggle: TStartControlAnchor;
    PadAfterGreenToggle: array[0..549] of Byte;
    Scenario1Toggle: TStartControlAnchor;
    PadAfterScenario1Toggle: array[0..280] of Byte;
    Scenario2Toggle: TStartControlAnchor;
    PadAfterScenario2Toggle: array[0..280] of Byte;
    Scenario3Toggle: TStartControlAnchor;
    PadAfterScenario3Toggle: array[0..280] of Byte;
    Scenario4Toggle: TStartControlAnchor;
    PadAfterScenario4Toggle: array[0..280] of Byte;
    Scenario5Toggle: TStartControlAnchor;
    PadAfterScenario5Toggle: array[0..280] of Byte;
    Scenario6Toggle: TStartControlAnchor;
    PadAfterScenario6Toggle: array[0..280] of Byte;
{$IFDEF ENGLISH}
    Scenario8Toggle:TStartControlAnchor;
    PadAfterScenario8Toggle:array[0..280]of Byte;
    Scenario9Toggle:TStartControlAnchor;
    PadAfterScenario9Toggle:array[0..280]of Byte;
    Scenario10Toggle:TStartControlAnchor;
    PadAfterScenario10Toggle:array[0..280]of Byte;
    Scenario11Toggle:TStartControlAnchor;
    PadAfterScenario11Toggle:array[0..280]of Byte;
    Scenario12Toggle:TStartControlAnchor;
    PadAfterScenario12Toggle:array[0..280]of Byte;
    Scenario13Toggle:TStartControlAnchor;
    PadAfterScenario13Toggle:array[0..280]of Byte;
{$ENDIF}
    AuxiliaryButton: TStartControlDispatchView;
    PadAfterAuxiliaryButton: array[0..266] of Byte;
    TitleBackdropAnchor: TStartControlAnchor;
    PadAfterTitleBackdropAnchor: array[0..2] of Byte;
    GameTitleInput: TStartControlAnchor;
    PadAfterGameTitleInput: array[0..273] of Byte;
    EconomyLevelSlider: TStartControlAnchor;
  published
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..60] of Byte;
  published
    procedure MaperstButtonClick(Sender: TObject);
    procedure SprachButtonClick(Sender: TObject);
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

{$I START.INC}

implementation

{$IFDEF ENGLISH}
uses GFX, INFOBOXU, GAMELOAD, KOMPASS, LADEN, MAP;
{$ELSE}
uses GFX, INFOBOXU, KOMPASS, LADEN, MAP;
{$ENDIF}


procedure TStartControlDispatchView.Activate;
begin
end;

procedure TStartControlDispatchView.Enable;
begin
end;

procedure TStartControlDispatchView.Disable;
begin
end;

procedure TStartControlDispatchView.RestoreBackground;
begin
end;

procedure TStartControlDispatchView.Draw(Image: Pointer);
begin
end;

function TStartControlDispatchView.HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean;
begin
  HandleMouseDown := False;
end;

function TStartControlDispatchView.HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean;
begin
  HandleMouseUp := False;
end;

{ ADDRESS: MAIN 0x000b014d }
procedure TStartTerrainSetting1Slider.Activate;
begin
  DATEN.TerrainPresetRow := Word(Value);
end;

{ ADDRESS: MAIN 0x000b015e }
procedure TStartTerrainSetting2Slider.Activate;
begin
  DATEN.TerrainPresetColumn := Word(Value);
end;

{ ADDRESS: MAIN 0x000b016f }
procedure TStartOpponentCountSlider.Activate;
begin
 DATEN.Data1400[120]:=Byte(Value);
 DATEN.Data1400[121]:=DATEN.Data1400[120]+1;
 PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^.OpponentCountLabel.RestoreBackground(
  PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage,
  @PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^.BackgroundBitmap);
 PShortString(@PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^.OpponentCountTextBytes)
   ^:=IntToStr(DATEN.Data1400[120]);
 PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)
   ^.OpponentCountLabel.Draw(PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage);
end;

{ ADDRESS: MAIN 0x000b01f8 }
procedure TStartTerrainIterationsSlider.Activate;
begin
  DATEN.GeneratedRiverCount := Word(Value);
end;

{ ADDRESS: MAIN 0x000b0209 }
procedure TStartEconomyLevelSlider.Activate;
begin
  PWordValue(@DATEN.EconomyDifficultyBytes)^ := Word(Value);
end;

{ ADDRESS: MAIN 0x000b021a }
procedure TStartGameButton.Activate;
begin
 PShortString(@DATEN.PlayerNamesFirstBytes)^:=PShortString(@PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)
   ^.GameTitleInputBytes[6])^;
 PShortString(@DATEN.Data0A00[2])^:=PShortString(@PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)
   ^.GameTitleInputBytes[6])^;
 TForm(PStartFormSlot(@MAP.StartFormPtr)^).Hide;
 PTimerTagView(PBackgroundFormView(MAP.BackgroundFormPtr)^.StartupTimer)^.Tag:=1000;
 PBackgroundFormView(MAP.BackgroundFormPtr)^.LoadMapFlag:=0;
 PBackgroundFormView(MAP.BackgroundFormPtr)^.ScenarioModeFlag:=MAP.StartScenarioModeActive=1;
 TTimer(PBackgroundFormView(MAP.BackgroundFormPtr)^.StartupTimer).Interval:=1;
 TTimer(PBackgroundFormView(MAP.BackgroundFormPtr)^.StartupTimer).Enabled:=True;
end;

{ ADDRESS: MAIN 0x000b02b0 }
procedure TStartAuxiliaryButton.Activate;
begin
end;

{ ADDRESS: ENGLISH 0x000b02cf }
{ ADDRESS: MAIN 0x000b02cf }
procedure TStartScenarioModeButton.Activate;
var
  ReservedStackLong: LongInt;
begin
{$IFDEF ENGLISH}
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do
  begin
    if MAP.StartScenarioModeActive = 0 then begin
    MAP.StartScenarioModeActive := 1;
    DATEN.ScenarioIndex := 1;
    OpponentCountRowMiddleLabel.Disable(StartImage, @BackgroundBitmap);
    OpponentCountLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetRowLeftLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetRowCenterLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetRowRightLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetColumnLeftLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetColumnCenterLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetColumnRightLabel.Disable(StartImage, @BackgroundBitmap);
    RiverCountLeftLabel.Disable(StartImage, @BackgroundBitmap);
    RiverCountCenterLabel.Disable(StartImage, @BackgroundBitmap);
    RiverCountRightLabel.Disable(StartImage, @BackgroundBitmap);
    OpponentCountLeftLabel.Disable(StartImage, @BackgroundBitmap);
    Mode0Toggle.Disable(StartImage, @BackgroundBitmap);
    Mode2Toggle.Disable(StartImage, @BackgroundBitmap);
    Mode1Toggle.Disable(StartImage, @BackgroundBitmap);
    TerrainSetting1Slider.Disable(StartImage, @BackgroundBitmap);
    TerrainSetting2Slider.Disable(StartImage, @BackgroundBitmap);
    OpponentCountSlider.Disable(StartImage, @BackgroundBitmap);
    TerrainIterationsSlider.Disable(StartImage, @BackgroundBitmap);
    PShortString(@ScenarioModeCaptionStorage)^ := PShortString(@MAP.StartScenarioModeCaption)^;
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'startsz1.bmp');
    TImage(StartImage).Canvas.Draw(0, 0, BackgroundBitmap);
    ScenarioDescriptionLabel.Enable(StartImage);
    Scenario1Toggle.Enable(StartImage);
    Scenario2Toggle.Enable(StartImage);
    Scenario3Toggle.Enable(StartImage);
    Scenario4Toggle.Enable(StartImage);
    Scenario5Toggle.Enable(StartImage);
    Scenario6Toggle.Enable(StartImage);
    Scenario8Toggle.Enable(StartImage);
    Scenario9Toggle.Enable(StartImage);
    Scenario10Toggle.Enable(StartImage);
    Scenario11Toggle.Enable(StartImage);
    Scenario12Toggle.Enable(StartImage);
    Scenario13Toggle.Enable(StartImage);
  end else begin
    MAP.StartScenarioModeActive := 0;
    DATEN.ScenarioIndex := 0;
    ScenarioDescriptionLabel.Disable(StartImage, @BackgroundBitmap);
    Scenario1Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario2Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario3Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario4Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario5Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario6Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario8Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario9Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario10Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario11Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario12Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario13Toggle.Disable(StartImage, @BackgroundBitmap);
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
    TImage(StartImage).Canvas.Draw(0, 0, BackgroundBitmap);
    OpponentCountRowMiddleLabel.Enable(StartImage);
    OpponentCountLabel.Enable(StartImage);
    TerrainPresetRowLeftLabel.Enable(StartImage);
    TerrainPresetRowCenterLabel.Enable(StartImage);
    TerrainPresetRowRightLabel.Enable(StartImage);
    TerrainPresetColumnLeftLabel.Enable(StartImage);
    TerrainPresetColumnCenterLabel.Enable(StartImage);
    TerrainPresetColumnRightLabel.Enable(StartImage);
    RiverCountLeftLabel.Enable(StartImage);
    RiverCountCenterLabel.Enable(StartImage);
    RiverCountRightLabel.Enable(StartImage);
    OpponentCountLeftLabel.Enable(StartImage);
    Mode0Toggle.Enable(StartImage);
    Mode2Toggle.Enable(StartImage);
    Mode1Toggle.Enable(StartImage);
    TerrainSetting1Slider.Enable(StartImage);
    TerrainSetting2Slider.Enable(StartImage);
    OpponentCountSlider.Enable(StartImage);
    TerrainIterationsSlider.Enable(StartImage);
    PShortString(@ScenarioModeCaptionStorage)^ := PShortString(@MAP.StartNormalModeCaption)^;
  end;
    StartGameButton.Draw(StartImage);
    ScenarioModeButton.Draw(StartImage);
    LoadGameButton.Draw(StartImage);
    ExitButton.Draw(StartImage);
    FullWidthLabel.Draw(StartImage);
    UpperLeftLabel.Draw(StartImage);
    ColorRowLeftLabel.Draw(StartImage);
    GameTitleRowLeftLabel.Draw(StartImage);
    GameTitleInput.Draw(StartImage);
    EconomyLevelSlider.Draw(StartImage);
    GameTitleRowRightLabel.Draw(StartImage);
    ColorRowCenterLabel.Draw(StartImage);
    ColorRowRightLabel.Draw(StartImage);
    YellowToggle.Draw(StartImage);
    OrangeToggle.Draw(StartImage);
    RedToggle.Draw(StartImage);
    PurpleToggle.Draw(StartImage);
    PinkToggle.Draw(StartImage);
    CyanToggle.Draw(StartImage);
    BlueToggle.Draw(StartImage);
    GreenToggle.Draw(StartImage);
  end;
{$ELSE}
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do
  begin
    if MAP.StartScenarioModeActive = 0 then begin
    MAP.StartScenarioModeActive := 1;
    DATEN.ScenarioIndex := 1;
    OpponentCountRowMiddleLabel.Disable(StartImage, @BackgroundBitmap);
    OpponentCountLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetRowLeftLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetRowCenterLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetRowRightLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetColumnLeftLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetColumnCenterLabel.Disable(StartImage, @BackgroundBitmap);
    TerrainPresetColumnRightLabel.Disable(StartImage, @BackgroundBitmap);
    RiverCountLeftLabel.Disable(StartImage, @BackgroundBitmap);
    RiverCountCenterLabel.Disable(StartImage, @BackgroundBitmap);
    RiverCountRightLabel.Disable(StartImage, @BackgroundBitmap);
    OpponentCountLeftLabel.Disable(StartImage, @BackgroundBitmap);
    Mode0Toggle.Disable(StartImage, @BackgroundBitmap);
    Mode2Toggle.Disable(StartImage, @BackgroundBitmap);
    Mode1Toggle.Disable(StartImage, @BackgroundBitmap);
    TerrainSetting1Slider.Disable(StartImage, @BackgroundBitmap);
    TerrainSetting2Slider.Disable(StartImage, @BackgroundBitmap);
    OpponentCountSlider.Disable(StartImage, @BackgroundBitmap);
    TerrainIterationsSlider.Disable(StartImage, @BackgroundBitmap);
    PShortString(@ScenarioModeCaptionStorage)^ := PShortString(@MAP.StartScenarioModeCaption)^;
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'startsze.bmp');
    TImage(StartImage).Canvas.Draw(0, 0, BackgroundBitmap);
    ScenarioDescriptionLabel.Enable(StartImage);
    Scenario1Toggle.Enable(StartImage);
    Scenario2Toggle.Enable(StartImage);
    Scenario3Toggle.Enable(StartImage);
    Scenario4Toggle.Enable(StartImage);
    Scenario5Toggle.Enable(StartImage);
    Scenario6Toggle.Enable(StartImage);
  end else begin
    MAP.StartScenarioModeActive := 0;
    DATEN.ScenarioIndex := 0;
    ScenarioDescriptionLabel.Disable(StartImage, @BackgroundBitmap);
    Scenario1Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario2Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario3Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario4Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario5Toggle.Disable(StartImage, @BackgroundBitmap);
    Scenario6Toggle.Disable(StartImage, @BackgroundBitmap);
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
    TImage(StartImage).Canvas.Draw(0, 0, BackgroundBitmap);
    OpponentCountRowMiddleLabel.Enable(StartImage);
    OpponentCountLabel.Enable(StartImage);
    TerrainPresetRowLeftLabel.Enable(StartImage);
    TerrainPresetRowCenterLabel.Enable(StartImage);
    TerrainPresetRowRightLabel.Enable(StartImage);
    TerrainPresetColumnLeftLabel.Enable(StartImage);
    TerrainPresetColumnCenterLabel.Enable(StartImage);
    TerrainPresetColumnRightLabel.Enable(StartImage);
    RiverCountLeftLabel.Enable(StartImage);
    RiverCountCenterLabel.Enable(StartImage);
    RiverCountRightLabel.Enable(StartImage);
    OpponentCountLeftLabel.Enable(StartImage);
    Mode0Toggle.Enable(StartImage);
    Mode2Toggle.Enable(StartImage);
    Mode1Toggle.Enable(StartImage);
    TerrainSetting1Slider.Enable(StartImage);
    TerrainSetting2Slider.Enable(StartImage);
    OpponentCountSlider.Enable(StartImage);
    TerrainIterationsSlider.Enable(StartImage);
    PShortString(@ScenarioModeCaptionStorage)^ := PShortString(@MAP.StartNormalModeCaption)^;
  end;
    StartGameButton.Draw(StartImage);
    ScenarioModeButton.Draw(StartImage);
    LoadGameButton.Draw(StartImage);
    ExitButton.Draw(StartImage);
    FullWidthLabel.Draw(StartImage);
    UpperLeftLabel.Draw(StartImage);
    ColorRowLeftLabel.Draw(StartImage);
    GameTitleRowLeftLabel.Draw(StartImage);
    GameTitleInput.Draw(StartImage);
    EconomyLevelSlider.Draw(StartImage);
    GameTitleRowRightLabel.Draw(StartImage);
    ColorRowCenterLabel.Draw(StartImage);
    ColorRowRightLabel.Draw(StartImage);
    YellowToggle.Draw(StartImage);
    OrangeToggle.Draw(StartImage);
    RedToggle.Draw(StartImage);
    PurpleToggle.Draw(StartImage);
    PinkToggle.Draw(StartImage);
    CyanToggle.Draw(StartImage);
    BlueToggle.Draw(StartImage);
    GreenToggle.Draw(StartImage);
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000b0c7d }
procedure TStartLoadButton.Activate;
begin
 TControl(PStartFormSlot(@MAP.StartFormPtr)^).Enabled:=False;
 MAP.LoadGameFormPtr:=Pointer(TLadenForm.Create(Application));
 TLadenForm(MAP.LoadGameFormPtr).InitializeMapLoader;
end;

{ ADDRESS: MAIN 0x000b0cbb }
procedure TStartExitButton.Activate;
begin
  TForm(PStartFormSlot(@MAP.StartFormPtr)^).Hide;

{$IFDEF ENGLISH}
GAMELOAD.ReleaseGameResources
{$ELSE}
GFX.ReleaseGameResources
{$ENDIF}
;
  Application.Terminate;
end;

{ ADDRESS: MAIN 0x000b0cdd }
procedure TStartMode0Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := 0;
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.Mode1Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.Mode2Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b0d23 }
procedure TStartMode1Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := 1;
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.Mode0Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.Mode2Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b0d6a }
procedure TStartMode2Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := 2;
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.Mode1Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.Mode0Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{$F-}
{ ADDRESS: MAIN 0x000b0db1 }
procedure SelectStartColor(SelectedColor: Byte);
var
  Index: Byte;
begin
  for Index := 2 to 8 do
    if PPlayerColorOrder(@DATEN.EndingFinanceColorState[3])^[Index] = SelectedColor then begin
      PPlayerColorOrder(@DATEN.EndingFinanceColorState[3])^[Index] := DATEN.EndingFinanceColorState[4];
      DATEN.EndingFinanceColorState[4] := SelectedColor;
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x000b0ded }
procedure TStartYellowToggle.Activate;
begin
  SelectStartColor(1);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b0ec4 }
procedure TStartOrangeToggle.Activate;
begin
  SelectStartColor(2);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b0f9b }
procedure TStartRedToggle.Activate;
begin
  SelectStartColor(3);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b1072 }
procedure TStartPurpleToggle.Activate;
begin
  SelectStartColor(4);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b1149 }
procedure TStartPinkToggle.Activate;
begin
  SelectStartColor(5);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b1220 }
procedure TStartCyanToggle.Activate;
begin
  SelectStartColor(6);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b12f7 }
procedure TStartBlueToggle.Activate;
begin
  SelectStartColor(7);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: MAIN 0x000b13ce }
procedure TStartGreenToggle.Activate;
begin
  SelectStartColor(8);
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
  UIBASE.PBitmapToggle(@PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PStartFormSlot(@MAP.StartFormPtr)^)^.StartImage));
end;

{ ADDRESS: ENGLISH 0x000b1613 }
{ ADDRESS: MAIN 0x000b14a5 }
procedure TStartScenario1Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.ScenarioIndex := 1;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[0])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 1;
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do begin
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[0])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1782 }
{ ADDRESS: MAIN 0x000b1584 }
procedure TStartScenario2Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.ScenarioIndex := 2;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[1])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 2;
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[1])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b18f1 }
{ ADDRESS: MAIN 0x000b1663 }
procedure TStartScenario3Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.ScenarioIndex := 3;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[2])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 3;
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[2])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1a60 }
{ ADDRESS: MAIN 0x000b1742 }
procedure TStartScenario4Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.ScenarioIndex := 4;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[3])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 4;
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[3])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1bcf }
{ ADDRESS: MAIN 0x000b1821 }
procedure TStartScenario5Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.ScenarioIndex := 5;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[4])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 5;
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[4])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1d3e }
{ ADDRESS: MAIN 0x000b1900 }
procedure TStartScenario6Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.ScenarioIndex := 6;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[5])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 6;
  with PStartModeControlsView(PStartFormSlot(@MAP.StartFormPtr)^)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[5])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ENDIF}
end;
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000b1ead }
procedure TStartScenario8Toggle.Activate;
begin
  DATEN.ScenarioIndex := 8;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[6])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b201c }
procedure TStartScenario9Toggle.Activate;
begin
  DATEN.ScenarioIndex := 9;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[7])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b218b }
procedure TStartScenario10Toggle.Activate;
begin
  DATEN.ScenarioIndex := 10;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[8])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b22fa }
procedure TStartScenario11Toggle.Activate;
begin
  DATEN.ScenarioIndex := 11;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[9])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b2469 }
procedure TStartScenario12Toggle.Activate;
begin
  DATEN.ScenarioIndex := 12;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[10])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b25d8 }
procedure TStartScenario13Toggle.Activate;
begin
  DATEN.ScenarioIndex := 13;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(Pointer(StartImage));
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(Pointer(StartImage));
    PShortString(@ScenarioDescriptionTextBytes)^ := PShortString(@MAP.StartScenarioDescriptions[11])^;
    ScenarioDescriptionLabel.RestoreBackground(StartImage, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000b19df }
procedure TStartform.MaperstButtonClick(Sender: TObject);
begin
begin
  Self.Hide;
  PTimerTagView(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer)^.Tag := $000002BC;
  TTimer(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer).Interval := 1;
  TTimer(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer).Enabled := True;
end;
end;

{ ADDRESS: MAIN 0x000b1a29 }
procedure TStartform.SprachButtonClick(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x000b2798 }
{ ADDRESS: MAIN 0x000b1a30 }
procedure ShowStartWindow(var Window: TStartModeControlsView);
begin
 TForm(@Window).Top:=(Integer(MAP.DisplayHeight)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.DisplayWidth)-TForm(@Window).Width) div 2;
 TImage(Window.StartImage).Canvas.Draw(0,0,TBitmap(Window.BackgroundBitmap));
 Window.TerrainSetting1Slider.Enable(Window.StartImage);
 Window.TerrainSetting2Slider.Enable(Window.StartImage);
 Window.OpponentCountSlider.Enable(Window.StartImage);
 Window.TerrainIterationsSlider.Enable(Window.StartImage);
 Window.StartGameButton.Enable(Window.StartImage);
 Window.EconomyLevelSlider.Enable(Window.StartImage);
 Window.GameTitleRowRightLabel.Enable(Window.StartImage);
 Window.ColorRowCenterLabel.Enable(Window.StartImage);
 Window.ColorRowRightLabel.Enable(Window.StartImage);
 Window.ScenarioModeButton.Enable(Window.StartImage);
 Window.LoadGameButton.Enable(Window.StartImage);
 Window.ExitButton.Enable(Window.StartImage);
 Window.FullWidthLabel.Enable(Window.StartImage);
 Window.UpperLeftLabel.Enable(Window.StartImage);
 Window.ColorRowLeftLabel.Enable(Window.StartImage);
 Window.GameTitleRowLeftLabel.Enable(Window.StartImage);
 Window.OpponentCountRowMiddleLabel.Enable(Window.StartImage);
 Window.OpponentCountLabel.Enable(Window.StartImage);
 Window.TerrainPresetRowLeftLabel.Enable(Window.StartImage);
 Window.TerrainPresetRowCenterLabel.Enable(Window.StartImage);
 Window.TerrainPresetRowRightLabel.Enable(Window.StartImage);
 Window.TerrainPresetColumnLeftLabel.Enable(Window.StartImage);
 Window.TerrainPresetColumnCenterLabel.Enable(Window.StartImage);
 Window.TerrainPresetColumnRightLabel.Enable(Window.StartImage);
 Window.RiverCountLeftLabel.Enable(Window.StartImage);
 Window.RiverCountCenterLabel.Enable(Window.StartImage);
 Window.RiverCountRightLabel.Enable(Window.StartImage);
 Window.OpponentCountLeftLabel.Enable(Window.StartImage);
 Window.Mode0Toggle.Enable(Window.StartImage);
 Window.Mode2Toggle.Enable(Window.StartImage);
 Window.Mode1Toggle.Enable(Window.StartImage);
 Window.GameTitleInput.Enable(Window.StartImage);
 Window.YellowToggle.Enable(Window.StartImage);
 Window.OrangeToggle.Enable(Window.StartImage);
 Window.RedToggle.Enable(Window.StartImage);
 Window.PurpleToggle.Enable(Window.StartImage);
 Window.PinkToggle.Enable(Window.StartImage);
 Window.CyanToggle.Enable(Window.StartImage);
 Window.BlueToggle.Enable(Window.StartImage);
 Window.GreenToggle.Enable(Window.StartImage);
 TImage(Window.StartImage).Refresh;
 TForm(PStartFormSlot(@MAP.StartFormPtr)^).Show;
end;

{ ADDRESS: ENGLISH 0x000b2c38 }
{ ADDRESS: MAIN 0x000b1ed0 }
procedure LoadStartWindowText(Window: PStartWindowTextView);
var TextFile: Text; Line: string;
begin
  {$I-}
  Assign(TextFile, PShortString(@MAP.AuktionTxt)^ + 'Start.txt');
  Reset(TextFile);
  ReadLn(TextFile, Line);
  Window^.FullWidthText := Line;
  ReadLn(TextFile, Line);
  Window^.UpperLeftText := Line;
  ReadLn(TextFile, Line);
  Window^.StartGameButtonText := Line;
  ReadLn(TextFile, Line);
  Window^.ColorRowLeftText := Line;
  ReadLn(TextFile, Line);
  Window^.OpponentCountRowMiddleText := Line;
  ReadLn(TextFile, Line);
  Window^.OpponentCountLeftText := Line;
  ReadLn(TextFile, Line);
  Window^.Mode0ToggleText := Line;
  ReadLn(TextFile, Line);
  Window^.Mode1ToggleText := Line;
  ReadLn(TextFile, Line);
  Window^.Mode2ToggleText := Line;
  ReadLn(TextFile, Line);
  Window^.TerrainPresetRowLeftText := Line;
  ReadLn(TextFile, Line);
  Window^.TerrainPresetRowCenterText := Line;
  ReadLn(TextFile, Line);
  Window^.TerrainPresetRowRightText := Line;
  ReadLn(TextFile, Line);
  Window^.TerrainPresetColumnLeftText := Line;
  ReadLn(TextFile, Line);
  Window^.TerrainPresetColumnCenterText := Line;
  ReadLn(TextFile, Line);
  Window^.TerrainPresetColumnRightText := Line;
  ReadLn(TextFile, Line);
  Window^.RiverCountLeftText := Line;
  ReadLn(TextFile, Line);
  Window^.RiverCountCenterText := Line;
  ReadLn(TextFile, Line);
  Window^.RiverCountRightText := Line;
  ReadLn(TextFile, Line);
  Window^.GameTitleRowLeftText := Line;
  ReadLn(TextFile, Line);
  ReadLn(TextFile, Line);
  Window^.AuxiliaryButtonText := Line;
  ReadLn(TextFile, Line);
  Window^.LoadGameButtonText := Line;
  ReadLn(TextFile, Line);
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartNormalModeCaption)^ := Line;
  ReadLn(TextFile, Line);
  Window^.GameTitleRowRightText := Line;
  ReadLn(TextFile, Line);
  Window^.ColorRowCenterText := Line;
  ReadLn(TextFile, Line);
  Window^.ColorRowRightText := Line;
  Close(TextFile);
{$IFDEF ENGLISH}
  Assign(TextFile, PShortString(@MAP.UpgradeDirectoryPath)^ + 'szenario.txt');
{$ELSE}
  Assign(TextFile, PShortString(@MAP.AuktionTxt)^ + 'szenario.txt');
{$ENDIF}
  Reset(TextFile);
  ReadLn(TextFile, Line);
  Window^.Scenario1ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[0])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario2ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[1])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario3ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[2])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario4ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[3])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario5ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[4])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario6ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[5])^ := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioModeCaption)^ := Line;
{$IFDEF ENGLISH}
  ReadLn(TextFile, Line);
  Window^.Scenario8ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[6])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario9ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[7])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario10ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[8])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario11ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[9])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario12ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[10])^ := Line;
  ReadLn(TextFile, Line);
  Window^.Scenario13ToggleText := Line;
  ReadLn(TextFile, Line);
  PShortString(@MAP.StartScenarioDescriptions[11])^ := Line;
{$ENDIF}
  Close(TextFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000b378f }
{ ADDRESS: MAIN 0x000b27e6 }
procedure InitializeStartWindow(var Window: TStartWindowStateView);
type
  TStartSlider = UIBASE.TBitmapSlider;
  PStartSlider = ^TStartSlider;
begin
{$IFDEF ENGLISH}
  Window.BackgroundBitmap := TBitmap.Create;
  Window.SliderDecreaseBitmap := TBitmap.Create;
  Window.SliderIncreaseBitmap := TBitmap.Create;
  Window.SliderDecreasePressedBitmap := TBitmap.Create;
  Window.SliderIncreasePressedBitmap := TBitmap.Create;
  Window.SliderThumbBitmap := TBitmap.Create;
  Window.SliderTrackBitmap := TBitmap.Create;
  Window.ButtonBitmap := TBitmap.Create;
  Window.ButtonPressedBitmap := TBitmap.Create;
  Window.ModeToggleBitmap := TBitmap.Create;
  Window.ModeToggleSelectedBitmap := TBitmap.Create;
  Window.ScenarioToggleBitmap := TBitmap.Create;
  Window.ScenarioToggleSelectedBitmap := TBitmap.Create;
  Window.YellowToggleBitmap := TBitmap.Create;
  Window.OrangeToggleBitmap := TBitmap.Create;
  Window.RedToggleBitmap := TBitmap.Create;
  Window.PurpleToggleBitmap := TBitmap.Create;
  Window.PinkToggleBitmap := TBitmap.Create;
  Window.CyanToggleBitmap := TBitmap.Create;
  Window.BlueToggleBitmap := TBitmap.Create;
  Window.GreenToggleBitmap := TBitmap.Create;
  Window.YellowToggleSelectedBitmap := TBitmap.Create;
  Window.OrangeToggleSelectedBitmap := TBitmap.Create;
  Window.RedToggleSelectedBitmap := TBitmap.Create;
  Window.PurpleToggleSelectedBitmap := TBitmap.Create;
  Window.PinkToggleSelectedBitmap := TBitmap.Create;
  Window.CyanToggleSelectedBitmap := TBitmap.Create;
  Window.BlueToggleSelectedBitmap := TBitmap.Create;
  Window.GreenToggleSelectedBitmap := TBitmap.Create;
  Window.BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
  Window.SliderDecreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrli.bmp');
  Window.SliderIncreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrre.bmp');
  Window.SliderDecreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrlipr.bmp');
  Window.SliderIncreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrrepr.bmp');
  Window.SliderThumbBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrolli.bmp');
  Window.SliderTrackBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrpanel.bmp');
  Window.ButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stkn.bmp');
  Window.ButtonPressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stknpr.bmp');
  Window.ModeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strakn.bmp');
  Window.ModeToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'straknpr.bmp');
  Window.ScenarioToggleBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'strakn2.bmp');
  Window.ScenarioToggleSelectedBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'strakn2p.bmp');
  Window.YellowToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgelb.bmp');
  Window.OrangeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'storan.bmp');
  Window.RedToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strot.bmp');
  Window.PurpleToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stlila.bmp');
  Window.PinkToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strosa.bmp');
  Window.CyanToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stcyan.bmp');
  Window.BlueToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stblau.bmp');
  Window.GreenToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgrue.bmp');
  Window.YellowToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgelbpr.bmp');
  Window.OrangeToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'storanpr.bmp');
  Window.RedToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'strotpr.bmp');
  Window.PurpleToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stlilapr.bmp');
  Window.PinkToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'strosapr.bmp');
  Window.CyanToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stcyanpr.bmp');
  Window.BlueToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stblaupr.bmp');
  Window.GreenToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgruepr.bmp');
  PNativeStartEconomyLevelSlider(@Window.EconomyLevelSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $C2, $60, $10);
  PNativeStartTerrainIterationsSlider(@Window.TerrainIterationsSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $118, $60, $10);
  PNativeStartTerrainSetting2Slider(@Window.TerrainSetting2Slider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $104, $60, $10);
  PNativeStartTerrainSetting1Slider(@Window.TerrainSetting1Slider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $F0, $60, $10);
  PNativeStartOpponentCountSlider(@Window.OpponentCountSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $DC, $60, $10);
  PNativeStartGameButton(@Window.StartGameButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $152, $132, $90, $16);
  PNativeStartScenarioModeButton(@Window.ScenarioModeButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $12, $132, $90, $16);
  PNativeStartLoadButton(@Window.LoadGameButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $B2, $132, $90, $16);
  PNativeStartExitButton(@Window.ExitButton)^.Initialize(
    @MAP.ShutdownObjects, @MAP.ShutdownObjects[1], '', 9, 0, 0, $10, $10);
  DATEN.PNativeTextLabel(@Window.FullWidthLabel)^.Initialize('', 1, 1, 0, $3C, $1F4, $10);
  DATEN.PNativeTextLabel(@Window.UpperLeftLabel)^.Initialize('', 0, $A, $12, $55, $8C, $10);
  DATEN.PNativeTextLabel(@Window.FirstCreditNameLabel)^.Initialize('Moritz Baer', 0, 9, $AC, $1C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.SecondCreditNameLabel)^.Initialize('Niels Kokkelink', 0, 9, $AC, $34, $8C, $18);
  DATEN.PNativeTextLabel(@Window.ThirdCreditNameLabel)^.Initialize('Rainer Michael', 0, 9, $AC, $4C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.SecondaryWideLabel)^.Initialize('', 1, 9, 0, $68, $1A9, $F);
  DATEN.PNativeTextLabel(@Window.OpponentCountRowMiddleLabel)^.Initialize('', 0, 9, $AA, $DC, $B4, $10);
  DATEN.PNativeTextLabel(@Window.OpponentCountLabel)^.Initialize(IntToStr(DATEN.Data1400[120]), 1, 9, $130, $DC,
    $10, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowLeftLabel)^.Initialize('', 0, 9, $AA, $F0, $55, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowCenterLabel)^.Initialize('', 2, 9, $104, $F0, $34, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowRightLabel)^.Initialize('', 0, 9, $1AC, $F0, $3C, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnLeftLabel)^.Initialize('', 0, 9, $AA, $104, $55, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnCenterLabel)^.Initialize('', 2, 9, $104, $104, $34, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnRightLabel)^.Initialize('', 0, 9, $1AC, $104, $3C, $10);
  DATEN.PNativeTextLabel(@Window.RiverCountLeftLabel)^.Initialize('', 0, 9, $AA, $118, $55, $10);
  DATEN.PNativeTextLabel(@Window.RiverCountCenterLabel)^.Initialize('', 2, 9, $104, $118, $34, $10);
  DATEN.PNativeTextLabel(@Window.RiverCountRightLabel)^.Initialize('', 0, 9, $1AC, $118, $3C, $10);
  DATEN.PNativeTextLabel(@Window.GameTitleRowRightLabel)^.Initialize('', 1, 9, $12C, $AE, $8C, $10);
  DATEN.PNativeTextLabel(@Window.ColorRowCenterLabel)^.Initialize('', 2, 9, $104, $C2, $34, $10);
  DATEN.PNativeTextLabel(@Window.ColorRowRightLabel)^.Initialize('', 0, 9, $1AC, $C2, $3C, $10);
  DATEN.PNativeTextLabel(@Window.OpponentCountLeftLabel)^.Initialize('', 0, 9, $12, $DC, $76, $10);
  DATEN.PNativeTextLabel(@Window.ColorRowLeftLabel)^.Initialize('', 2, 9, 4, $C2, $41, $10);
  DATEN.PNativeTextLabel(@Window.GameTitleRowLeftLabel)^.Initialize('', 2, 9, 4, $AE, $41, $10);
  PNativeStartMode0Toggle(@Window.Mode0Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $76, $10);
  PNativeStartMode2Toggle(@Window.Mode2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $118, $76, $10);
  PNativeStartMode1Toggle(@Window.Mode1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $104, $76, $10);
  DATEN.PNativeStartTextInput(@Window.GameTitleInput)^.Initialize(
    $C, PShortString(@DATEN.Data0A00[2])^, 9, $B, $4A, $AE, $9C, $10);
  PNativeStartYellowToggle(@Window.YellowToggle)^.Initialize(
    @Window.YellowToggleBitmap, @Window.YellowToggleSelectedBitmap, '', 0, 9, $4A, $C2, $10, $10);
  PNativeStartOrangeToggle(@Window.OrangeToggle)^.Initialize(
    @Window.OrangeToggleBitmap, @Window.OrangeToggleSelectedBitmap, '', 0, 9, $5E, $C2, $10, $10);
  PNativeStartRedToggle(@Window.RedToggle)^.Initialize(
    @Window.RedToggleBitmap, @Window.RedToggleSelectedBitmap, '', 0, 9, $72, $C2, $10, $10);
  PNativeStartPurpleToggle(@Window.PurpleToggle)^.Initialize(
    @Window.PurpleToggleBitmap, @Window.PurpleToggleSelectedBitmap, '', 0, 9, $86, $C2, $10, $10);
  PNativeStartPinkToggle(@Window.PinkToggle)^.Initialize(
    @Window.PinkToggleBitmap, @Window.PinkToggleSelectedBitmap, '', 0, 9, $9A, $C2, $10, $10);
  PNativeStartCyanToggle(@Window.CyanToggle)^.Initialize(
    @Window.CyanToggleBitmap, @Window.CyanToggleSelectedBitmap, '', 0, 9, $AE, $C2, $10, $10);
  PNativeStartBlueToggle(@Window.BlueToggle)^.Initialize(
    @Window.BlueToggleBitmap, @Window.BlueToggleSelectedBitmap, '', 0, 9, $C2, $C2, $10, $10);
  PNativeStartGreenToggle(@Window.GreenToggle)^.Initialize(
    @Window.GreenToggleBitmap, @Window.GreenToggleSelectedBitmap, '', 0, 9, $D6, $C2, $10, $10);
  DATEN.PNativeTextLabel(@Window.ScenarioDescriptionLabel)^.Initialize('', 1, $A, $10, 269, $1D4, 30);
  PNativeStartScenario1Toggle(@Window.Scenario1Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    5, 219, 111, 13);
  PNativeStartScenario2Toggle(@Window.Scenario2Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    5, 236, 111, 13);
  PNativeStartScenario3Toggle(@Window.Scenario3Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    5, 253, 111, 13);
  PNativeStartScenario4Toggle(@Window.Scenario4Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    119, 219, 129, 13);
  PNativeStartScenario5Toggle(@Window.Scenario5Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    119, 236, 129, 13);
  PNativeStartScenario6Toggle(@Window.Scenario6Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    119, 253, 129, 13);
  PNativeStartScenario8Toggle(@Window.Scenario8Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    251, 219, 120, 13);
  PNativeStartScenario9Toggle(@Window.Scenario9Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    251, 236, 120, 13);
  PNativeStartScenario10Toggle(@Window.Scenario10Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    251, 253, 120, 13);
  PNativeStartScenario11Toggle(@Window.Scenario11Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    374, 219, 120, 13);
  PNativeStartScenario12Toggle(@Window.Scenario12Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    374, 236, 120, 13);
  PNativeStartScenario13Toggle(@Window.Scenario13Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    374, 253, 120, 13);
  PNativeStartAuxiliaryButton(@Window.AuxiliaryButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, 8, $8E, $90, $16);
  TControl(@Window).Height := $14E;
  TControl(@Window).Width := $1F4;
  TControl(Window.StartImage).Height := $14E;
  TControl(Window.StartImage).Width := $1F4;
  TControl(Window.StartImage).Top := 0;
  TControl(Window.StartImage).Left := 0;
  TControl(@Window).Top := (Integer(MAP.DisplayHeight) - TControl(@Window).Height) div 2;
  TControl(@Window).Left := (Integer(MAP.DisplayWidth) - TControl(@Window).Width) div 2;
  MAP.StartScenarioModeActive := 0;
  LoadStartWindowText(PStartWindowTextView(@Window));
  PShortString(@Window.ScenarioModeCaptionStorage)^ := PShortString(@MAP.StartNormalModeCaption)^;
  with PStartSlider(@Window.EconomyLevelSlider)^ do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := PWordValue(@DATEN.EconomyDifficultyBytes)^;
  end;
  with PStartSlider(@Window.TerrainIterationsSlider)^ do
  begin
    Minimum := 0;
    Maximum := 10;
    Value := DATEN.GeneratedRiverCount;
  end;
  with PStartSlider(@Window.TerrainSetting2Slider)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetColumn;
  end;
  with PStartSlider(@Window.TerrainSetting1Slider)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetRow;
  end;
  with PStartSlider(@Window.OpponentCountSlider)^ do
  begin
    Minimum := 0;
    Maximum := 7;
    Value := DATEN.Data1400[120];
  end;
  case DATEN.TerrainGeneratorMode of
    0: Window.Mode0ToggleSelected := 1;
    1: Window.Mode1ToggleSelected := 1;
    2: Window.Mode2ToggleSelected := 1;
  end;
  Window.YellowToggleSelected := 1;
  Window.Scenario1ToggleSelected := 1;
  PShortString(@Window.ScenarioDescriptionTextStorage)^ := PShortString(@MAP.StartScenarioDescriptions[0])^;
{$ELSE}
  Window.BackgroundBitmap := TBitmap.Create;
  Window.SliderDecreaseBitmap := TBitmap.Create;
  Window.SliderIncreaseBitmap := TBitmap.Create;
  Window.SliderDecreasePressedBitmap := TBitmap.Create;
  Window.SliderIncreasePressedBitmap := TBitmap.Create;
  Window.SliderThumbBitmap := TBitmap.Create;
  Window.SliderTrackBitmap := TBitmap.Create;
  Window.ButtonBitmap := TBitmap.Create;
  Window.ButtonPressedBitmap := TBitmap.Create;
  Window.ModeToggleBitmap := TBitmap.Create;
  Window.ModeToggleSelectedBitmap := TBitmap.Create;
  Window.YellowToggleBitmap := TBitmap.Create;
  Window.OrangeToggleBitmap := TBitmap.Create;
  Window.RedToggleBitmap := TBitmap.Create;
  Window.PurpleToggleBitmap := TBitmap.Create;
  Window.PinkToggleBitmap := TBitmap.Create;
  Window.CyanToggleBitmap := TBitmap.Create;
  Window.BlueToggleBitmap := TBitmap.Create;
  Window.GreenToggleBitmap := TBitmap.Create;
  Window.YellowToggleSelectedBitmap := TBitmap.Create;
  Window.OrangeToggleSelectedBitmap := TBitmap.Create;
  Window.RedToggleSelectedBitmap := TBitmap.Create;
  Window.PurpleToggleSelectedBitmap := TBitmap.Create;
  Window.PinkToggleSelectedBitmap := TBitmap.Create;
  Window.CyanToggleSelectedBitmap := TBitmap.Create;
  Window.BlueToggleSelectedBitmap := TBitmap.Create;
  Window.GreenToggleSelectedBitmap := TBitmap.Create;
  Window.BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
  Window.SliderDecreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrli.bmp');
  Window.SliderIncreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrre.bmp');
  Window.SliderDecreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrlipr.bmp');
  Window.SliderIncreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrrepr.bmp');
  Window.SliderThumbBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrolli.bmp');
  Window.SliderTrackBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrpanel.bmp');
  Window.ButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stkn.bmp');
  Window.ButtonPressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stknpr.bmp');
  Window.ModeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strakn.bmp');
  Window.ModeToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'straknpr.bmp');
  Window.YellowToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgelb.bmp');
  Window.OrangeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'storan.bmp');
  Window.RedToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strot.bmp');
  Window.PurpleToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stlila.bmp');
  Window.PinkToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strosa.bmp');
  Window.CyanToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stcyan.bmp');
  Window.BlueToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stblau.bmp');
  Window.GreenToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgrue.bmp');
  Window.YellowToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgelbpr.bmp');
  Window.OrangeToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'storanpr.bmp');
  Window.RedToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'strotpr.bmp');
  Window.PurpleToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stlilapr.bmp');
  Window.PinkToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'strosapr.bmp');
  Window.CyanToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stcyanpr.bmp');
  Window.BlueToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stblaupr.bmp');
  Window.GreenToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgruepr.bmp');
  PNativeStartEconomyLevelSlider(@Window.EconomyLevelSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $C2, $60, $10);
  PNativeStartTerrainIterationsSlider(@Window.TerrainIterationsSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $118, $60, $10);
  PNativeStartTerrainSetting2Slider(@Window.TerrainSetting2Slider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $104, $60, $10);
  PNativeStartTerrainSetting1Slider(@Window.TerrainSetting1Slider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $F0, $60, $10);
  PNativeStartOpponentCountSlider(@Window.OpponentCountSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $DC, $60, $10);
  PNativeStartGameButton(@Window.StartGameButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $152, $132, $90, $16);
  PNativeStartScenarioModeButton(@Window.ScenarioModeButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $12, $132, $90, $16);
  PNativeStartLoadButton(@Window.LoadGameButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $B2, $132, $90, $16);
  PNativeStartExitButton(@Window.ExitButton)^.Initialize(
    @MAP.ShutdownObjects, @MAP.ShutdownObjects[1], '', 9, 0, 0, $10, $10);
  DATEN.PNativeTextLabel(@Window.FullWidthLabel)^.Initialize('', 1, 1, 0, $3C, $1F4, $10);
  DATEN.PNativeTextLabel(@Window.UpperLeftLabel)^.Initialize('', 0, $A, $12, $55, $8C, $10);
  DATEN.PNativeTextLabel(@Window.FirstCreditNameLabel)^.Initialize('Moritz Baer', 0, 9, $AC, $1C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.SecondCreditNameLabel)^.Initialize('Niels Kokkelink', 0, 9, $AC, $34, $8C, $18);
  DATEN.PNativeTextLabel(@Window.ThirdCreditNameLabel)^.Initialize('Rainer Michael', 0, 9, $AC, $4C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.SecondaryWideLabel)^.Initialize('', 1, 9, 0, $68, $1A9, $F);
  DATEN.PNativeTextLabel(@Window.OpponentCountRowMiddleLabel)^.Initialize('', 0, 9, $AA, $DC, $B4, $10);
  DATEN.PNativeTextLabel(@Window.OpponentCountLabel)^.Initialize(IntToStr(DATEN.Data1400[120]), 1, 9, $130, $DC,
    $10, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowLeftLabel)^.Initialize('', 0, 9, $AA, $F0, $55, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowCenterLabel)^.Initialize('', 2, 9, $104, $F0, $34, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowRightLabel)^.Initialize('', 0, 9, $1AC, $F0, $3C, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnLeftLabel)^.Initialize('', 0, 9, $AA, $104, $55, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnCenterLabel)^.Initialize('', 2, 9, $104, $104, $34, $10);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnRightLabel)^.Initialize('', 0, 9, $1AC, $104, $3C, $10);
  DATEN.PNativeTextLabel(@Window.RiverCountLeftLabel)^.Initialize('', 0, 9, $AA, $118, $55, $10);
  DATEN.PNativeTextLabel(@Window.RiverCountCenterLabel)^.Initialize('', 2, 9, $104, $118, $34, $10);
  DATEN.PNativeTextLabel(@Window.RiverCountRightLabel)^.Initialize('', 0, 9, $1AC, $118, $3C, $10);
  DATEN.PNativeTextLabel(@Window.GameTitleRowRightLabel)^.Initialize('', 1, 9, $12C, $AE, $8C, $10);
  DATEN.PNativeTextLabel(@Window.ColorRowCenterLabel)^.Initialize('', 2, 9, $104, $C2, $34, $10);
  DATEN.PNativeTextLabel(@Window.ColorRowRightLabel)^.Initialize('', 0, 9, $1AC, $C2, $3C, $10);
  DATEN.PNativeTextLabel(@Window.OpponentCountLeftLabel)^.Initialize('', 0, 9, $12, $DC, $76, $10);
  DATEN.PNativeTextLabel(@Window.ColorRowLeftLabel)^.Initialize('', 2, 9, 4, $C2, $41, $10);
  DATEN.PNativeTextLabel(@Window.GameTitleRowLeftLabel)^.Initialize('', 2, 9, 4, $AE, $41, $10);
  PNativeStartMode0Toggle(@Window.Mode0Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $76, $10);
  PNativeStartMode2Toggle(@Window.Mode2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $118, $76, $10);
  PNativeStartMode1Toggle(@Window.Mode1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $104, $76, $10);
  DATEN.PNativeStartTextInput(@Window.GameTitleInput)^.Initialize(
    $C, PShortString(@DATEN.Data0A00[2])^, 9, $B, $4A, $AE, $9C, $10);
  PNativeStartYellowToggle(@Window.YellowToggle)^.Initialize(
    @Window.YellowToggleBitmap, @Window.YellowToggleSelectedBitmap, '', 0, 9, $4A, $C2, $10, $10);
  PNativeStartOrangeToggle(@Window.OrangeToggle)^.Initialize(
    @Window.OrangeToggleBitmap, @Window.OrangeToggleSelectedBitmap, '', 0, 9, $5E, $C2, $10, $10);
  PNativeStartRedToggle(@Window.RedToggle)^.Initialize(
    @Window.RedToggleBitmap, @Window.RedToggleSelectedBitmap, '', 0, 9, $72, $C2, $10, $10);
  PNativeStartPurpleToggle(@Window.PurpleToggle)^.Initialize(
    @Window.PurpleToggleBitmap, @Window.PurpleToggleSelectedBitmap, '', 0, 9, $86, $C2, $10, $10);
  PNativeStartPinkToggle(@Window.PinkToggle)^.Initialize(
    @Window.PinkToggleBitmap, @Window.PinkToggleSelectedBitmap, '', 0, 9, $9A, $C2, $10, $10);
  PNativeStartCyanToggle(@Window.CyanToggle)^.Initialize(
    @Window.CyanToggleBitmap, @Window.CyanToggleSelectedBitmap, '', 0, 9, $AE, $C2, $10, $10);
  PNativeStartBlueToggle(@Window.BlueToggle)^.Initialize(
    @Window.BlueToggleBitmap, @Window.BlueToggleSelectedBitmap, '', 0, 9, $C2, $C2, $10, $10);
  PNativeStartGreenToggle(@Window.GreenToggle)^.Initialize(
    @Window.GreenToggleBitmap, @Window.GreenToggleSelectedBitmap, '', 0, 9, $D6, $C2, $10, $10);
  DATEN.PNativeTextLabel(@Window.ScenarioDescriptionLabel)^.Initialize('', 1, $A, $10, $104, $1D4, $25);
  PNativeStartScenario1Toggle(@Window.Scenario1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $DC, $82, $10);
  PNativeStartScenario2Toggle(@Window.Scenario2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $82, $10);
  PNativeStartScenario3Toggle(@Window.Scenario3Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $B3, $DC, $82, $10);
  PNativeStartScenario4Toggle(@Window.Scenario4Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $B3, $F0, $82, $10);
  PNativeStartScenario5Toggle(@Window.Scenario5Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $153, $DC, $82, $10);
  PNativeStartScenario6Toggle(@Window.Scenario6Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $153, $F0, $82, $10);
  PNativeStartAuxiliaryButton(@Window.AuxiliaryButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, 8, $8E, $90, $16);
  TControl(@Window).Height := $14E;
  TControl(@Window).Width := $1F4;
  TControl(Window.StartImage).Height := $14E;
  TControl(Window.StartImage).Width := $1F4;
  TControl(Window.StartImage).Top := 0;
  TControl(Window.StartImage).Left := 0;
  TControl(@Window).Top := (Integer(MAP.DisplayHeight) - TControl(@Window).Height) div 2;
  TControl(@Window).Left := (Integer(MAP.DisplayWidth) - TControl(@Window).Width) div 2;
  MAP.StartScenarioModeActive := 0;
  LoadStartWindowText(PStartWindowTextView(@Window));
  PShortString(@Window.ScenarioModeCaptionStorage)^ := PShortString(@MAP.StartNormalModeCaption)^;
  with PStartSlider(@Window.EconomyLevelSlider)^ do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := PWordValue(@DATEN.EconomyDifficultyBytes)^;
  end;
  with PStartSlider(@Window.TerrainIterationsSlider)^ do
  begin
    Minimum := 0;
    Maximum := 10;
    Value := DATEN.GeneratedRiverCount;
  end;
  with PStartSlider(@Window.TerrainSetting2Slider)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetColumn;
  end;
  with PStartSlider(@Window.TerrainSetting1Slider)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetRow;
  end;
  with PStartSlider(@Window.OpponentCountSlider)^ do
  begin
    Minimum := 0;
    Maximum := 7;
    Value := DATEN.Data1400[120];
  end;
  case DATEN.TerrainGeneratorMode of
    0: Window.Mode0ToggleSelected := 1;
    1: Window.Mode1ToggleSelected := 1;
    2: Window.Mode2ToggleSelected := 1;
  end;
  Window.YellowToggleSelected := 1;
  Window.Scenario1ToggleSelected := 1;
  PShortString(@Window.ScenarioDescriptionTextStorage)^ := PShortString(@MAP.StartScenarioDescriptions[0])^;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b4ce9 }
{ ADDRESS: MAIN 0x000b3b61 }
procedure ReleaseStartWindowBitmaps(Window: PStartWindowStateView);
begin
{$IFDEF ENGLISH}
  Window^.BackgroundBitmap.Free;
  Window^.SliderDecreaseBitmap.Free;
  Window^.SliderIncreaseBitmap.Free;
  Window^.SliderDecreasePressedBitmap.Free;
  Window^.SliderIncreasePressedBitmap.Free;
  Window^.SliderThumbBitmap.Free;
  Window^.SliderTrackBitmap.Free;
  Window^.ButtonBitmap.Free;
  Window^.ButtonPressedBitmap.Free;
  Window^.ModeToggleBitmap.Free;
  Window^.ModeToggleSelectedBitmap.Free;
  Window^.ScenarioToggleBitmap.Free;
  Window^.ScenarioToggleSelectedBitmap.Free;
  Window^.YellowToggleBitmap.Free;
  Window^.OrangeToggleBitmap.Free;
  Window^.RedToggleBitmap.Free;
  Window^.PurpleToggleBitmap.Free;
  Window^.PinkToggleBitmap.Free;
  Window^.CyanToggleBitmap.Free;
  Window^.BlueToggleBitmap.Free;
  Window^.GreenToggleBitmap.Free;
  Window^.YellowToggleSelectedBitmap.Free;
  Window^.OrangeToggleSelectedBitmap.Free;
  Window^.RedToggleSelectedBitmap.Free;
  Window^.PurpleToggleSelectedBitmap.Free;
  Window^.PinkToggleSelectedBitmap.Free;
  Window^.CyanToggleSelectedBitmap.Free;
  Window^.BlueToggleSelectedBitmap.Free;
  Window^.GreenToggleSelectedBitmap.Free;
{$ELSE}
  Window^.BackgroundBitmap.Free;
  Window^.SliderDecreaseBitmap.Free;
  Window^.SliderIncreaseBitmap.Free;
  Window^.SliderDecreasePressedBitmap.Free;
  Window^.SliderIncreasePressedBitmap.Free;
  Window^.SliderThumbBitmap.Free;
  Window^.SliderTrackBitmap.Free;
  Window^.ButtonBitmap.Free;
  Window^.ButtonPressedBitmap.Free;
  Window^.ModeToggleBitmap.Free;
  Window^.ModeToggleSelectedBitmap.Free;
  Window^.YellowToggleBitmap.Free;
  Window^.OrangeToggleBitmap.Free;
  Window^.RedToggleBitmap.Free;
  Window^.PurpleToggleBitmap.Free;
  Window^.PinkToggleBitmap.Free;
  Window^.CyanToggleBitmap.Free;
  Window^.BlueToggleBitmap.Free;
  Window^.GreenToggleBitmap.Free;
  Window^.YellowToggleSelectedBitmap.Free;
  Window^.OrangeToggleSelectedBitmap.Free;
  Window^.RedToggleSelectedBitmap.Free;
  Window^.PurpleToggleSelectedBitmap.Free;
  Window^.PinkToggleSelectedBitmap.Free;
  Window^.CyanToggleSelectedBitmap.Free;
  Window^.BlueToggleSelectedBitmap.Free;
  Window^.GreenToggleSelectedBitmap.Free;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b4ea3 }
{ ADDRESS: MAIN 0x000b3cfd }
procedure TStartform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF ENGLISH}
  if ssLeft in Shift then
  if
    UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or
      UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild), EconomyLevelSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
        TerrainIterationsSlider) or
        StartGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      AuxiliaryButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ScenarioModeButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
        LoadGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ExitButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode2Toggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode0Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        YellowToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), OrangeToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), RedToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        PurpleToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), PinkToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), CyanToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        BlueToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), GreenToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario2Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario3Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario4Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario5Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario6Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario8Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario9Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario10Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario11Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario12Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario13Toggle) or
      UIBASE.HandleTextInputPointer(X, Y, PStartImageView(Bild), TitleBackdropAnchor, GameTitleInput)
  then
    TControl(@PStartImageView(Bild)^).Refresh;
{$ELSE}
  if ssLeft in Shift then
  if
    UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild), EconomyLevelSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
        TerrainIterationsSlider) or StartGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      AuxiliaryButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ScenarioModeButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
        LoadGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ExitButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode2Toggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode0Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), YellowToggle)
        or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), OrangeToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), RedToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), PurpleToggle)
        or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), PinkToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), CyanToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), BlueToggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), GreenToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario2Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario3Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario4Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario5Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario6Toggle) or
      UIBASE.HandleTextInputPointer(X, Y, PStartImageView(Bild), TitleBackdropAnchor, GameTitleInput)
  then
    TControl(@PStartImageView(Bild)^).Refresh;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b53b3 }
{ ADDRESS: MAIN 0x000b412f }
procedure TStartform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [ssLeft] then
    if UIBASE.HandleSliderMouseMove(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      UIBASE.HandleSliderMouseMove(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or
       UIBASE.HandleSliderMouseMove(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      UIBASE.HandleSliderMouseMove(X, Y, PStartImageView(Bild),
         TerrainIterationsSlider) or
       UIBASE.HandleSliderMouseMove(X, Y, PStartImageView(Bild), EconomyLevelSlider) then
      TControl(@PStartImageView(Bild)^).Refresh;
end;

{ ADDRESS: ENGLISH 0x000b547f }
{ ADDRESS: MAIN 0x000b41fb }
procedure TStartform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if
    UIBASE.HandleSliderMouseUp(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      UIBASE.HandleSliderMouseUp(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or UIBASE.HandleSliderMouseUp(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      UIBASE.HandleSliderMouseUp(X, Y, PStartImageView(Bild), EconomyLevelSlider) or
      UIBASE.HandleSliderMouseUp(X, Y, PStartImageView(Bild),
        TerrainIterationsSlider) or StartGameButton.HandleMouseUp(X, Y, PStartImageView(Bild)) or
      AuxiliaryButton.HandleMouseUp(X, Y, PStartImageView(Bild)) or
      ScenarioModeButton.HandleMouseUp(X, Y, PStartImageView(Bild)) or
        LoadGameButton.HandleMouseUp(X, Y, PStartImageView(Bild)) or
      ExitButton.HandleMouseUp(X, Y, PStartImageView(Bild))
  then
    TControl(@PStartImageView(Bild)^).Refresh;
end;

{ ADDRESS: ENGLISH 0x000b5605 }
{ ADDRESS: MAIN 0x000b4381 }
procedure TStartform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
begin
  if (Shift = [ssAlt]) and (Key = $73) then begin
    Key := $00FF;

{$IFDEF ENGLISH}
GAMELOAD.ReleaseGameResources
{$ELSE}
GFX.ReleaseGameResources
{$ENDIF}
;
    Application.Terminate;
  end
  else if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), PStartImageView(Bild), TitleBackdropAnchor, GameTitleInput) then
    TControl(@PStartImageView(Bild)^).Refresh;
end;
end;
end.
