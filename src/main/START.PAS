unit Start;
{ Pascal reconstruction of German code segment 11 (17387 bytes).
  Role: form TStartform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, UIBASE;

type
  TStartTerrainPresetRowSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TStartTerrainPresetColumnSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TStartOpponentCountSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TStartRiverCountSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TStartEconomyLevelSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TStartGameButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TStartAuxiliaryButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TStartScenarioModeButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TStartLoadButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TStartExitButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TStartMode0Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartMode1Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartMode2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario1Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario1Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario2Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario2Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario3Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario3Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario4Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario4Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario5Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario5Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario6Toggle = object(DATEN.TScenarioToggleCallbacks)
{$ELSE}
  TStartScenario6Toggle = object(DATEN.TExtendedToggleCallbacks)
{$ENDIF}
    procedure Activate; virtual;
  end;
{$IFDEF ENGLISH}
  TStartScenario8Toggle = object(DATEN.TScenarioToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartScenario9Toggle = object(DATEN.TScenarioToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartScenario10Toggle = object(DATEN.TScenarioToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartScenario11Toggle = object(DATEN.TScenarioToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartScenario12Toggle = object(DATEN.TScenarioToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartScenario13Toggle = object(DATEN.TScenarioToggleCallbacks)
    procedure Activate; virtual;
  end;
{$ENDIF}
  TStartYellowToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartOrangeToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartRedToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartPurpleToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartPinkToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartCyanToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartBlueToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TStartGreenToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
{$IFNDEF HD_WIN32}
  TStartWindowTextView = packed record
{$IFDEF ENGLISH}
    PadBeforeStartGameButtonText: array[0..763] of Byte;
{$ELSE}
    PadBeforeStartGameButtonText: array[0..755] of Byte;
{$ENDIF}
    StartGameButtonText: string;
    PadBeforeLoadGameButtonText: array[0..299] of Byte;
    LoadGameButtonText: string;
    PadBeforeFullWidthText: array[0..290] of Byte;
    FullWidthText: string;
    PadBeforeCreditHeaderText: array[0..14] of Byte;
    CreditHeaderText: string;
    PadBeforeOpponentCountRowMiddleText: array[0..1098] of Byte;
    OpponentCountRowMiddleText: string;
    PadBeforeTerrainPresetRowLeftText: array[0..285] of Byte;
    TerrainPresetRowLeftText: string;
    PadBeforeTerrainPresetRowCenterText: array[0..14] of Byte;
    TerrainPresetRowCenterText: string;
    PadBeforeTerrainPresetRowRightText: array[0..14] of Byte;
    TerrainPresetRowRightText: string;
    PadBeforeTerrainPresetColumnLeftText: array[0..14] of Byte;
    TerrainPresetColumnLeftText: string;
    PadBeforeTerrainPresetColumnCenterText: array[0..14] of Byte;
    TerrainPresetColumnCenterText: string;
    PadBeforeTerrainPresetColumnRightText: array[0..14] of Byte;
    TerrainPresetColumnRightText: string;
    PadBeforeRiverCountLeftText: array[0..14] of Byte;
    RiverCountLeftText: string;
    PadBeforeRiverCountCenterText: array[0..14] of Byte;
    RiverCountCenterText: string;
    PadBeforeRiverCountRightText: array[0..14] of Byte;
    RiverCountRightText: string;
    PadBeforeTerrainGeneratorModeText: array[0..14] of Byte;
    TerrainGeneratorModeText: string;
    PadBeforeColorRowLeftText: array[0..14] of Byte;
    ColorRowLeftText: string;
    PadBeforePlayerNameText: array[0..14] of Byte;
    PlayerNameText: string;
    PadBeforeEconomyLevelCaptionText: array[0..14] of Byte;
    EconomyLevelCaptionText: string;
    PadBeforeEconomyLevelCenterText: array[0..14] of Byte;
    EconomyLevelCenterText: string;
    PadBeforeEconomyLevelRightText: array[0..14] of Byte;
    EconomyLevelRightText: string;
    PadBeforeMode0ToggleText: array[0..14] of Byte;
    Mode0ToggleText: string;
    PadBeforeMode2ToggleText: array[0..25] of Byte;
    Mode2ToggleText: string;
    PadBeforeMode1ToggleText: array[0..25] of Byte;
    Mode1ToggleText: string;
    PadBeforeScenario1ToggleText: array[0..2536] of Byte;
    Scenario1ToggleText: string;
    PadBeforeScenario2ToggleText: array[0..25] of Byte;
    Scenario2ToggleText: string;
    PadBeforeScenario3ToggleText: array[0..25] of Byte;
    Scenario3ToggleText: string;
    PadBeforeScenario4ToggleText: array[0..25] of Byte;
    Scenario4ToggleText: string;
    PadBeforeScenario5ToggleText: array[0..25] of Byte;
    Scenario5ToggleText: string;
    PadBeforeScenario6ToggleText: array[0..25] of Byte;
    Scenario6ToggleText: string;
{$IFDEF ENGLISH}
    PadBeforeScenario8ToggleText: array[0..25] of Byte;
    Scenario8ToggleText: string;
    PadBeforeScenario9ToggleText: array[0..25] of Byte;
    Scenario9ToggleText: string;
    PadBeforeScenario10ToggleText: array[0..25] of Byte;
    Scenario10ToggleText: string;
    PadBeforeScenario11ToggleText: array[0..25] of Byte;
    Scenario11ToggleText: string;
    PadBeforeScenario12ToggleText: array[0..25] of Byte;
    Scenario12ToggleText: string;
    PadBeforeScenario13ToggleText: array[0..25] of Byte;
    Scenario13ToggleText: string;
{$ENDIF}
    PadBeforeAuxiliaryButtonText: array[0..34] of Byte;
    AuxiliaryButtonText: string;
  end;
{$ENDIF}
  PShortString = ^string;
  TStartImageView = packed record
    Pad: array[0..0] of Byte;
  end;
  PStartImageView = ^TStartImageView;
  TStartControlAnchor = packed record
    StorageByte: Byte;
  end;
  { The dispatch view the scenario-mode, scenario-toggle and ShowStartWindow bodies call through. Nine field
    bytes put the instance's near VMT pointer at +9; the VMT header is 8 bytes and seven slots of 4. }
  TStartControlDispatchView = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    procedure Disable(Image, Background: Pointer); virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure RestoreBackground(Image, Background: Pointer); virtual;
    function HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
  end;
  { What MAP.BackgroundFormPtr points at: +0x184 holds the startup TTimer. Types only, no allocation. }
  PBackgroundFormView = ^TBackgroundFormView;
  TBackgroundFormView = packed record
    PadBeforeStartupTimer: array[1..VclFormBytes + 8] of Byte;
    StartupTimer: Pointer;                        { 0x184 }
    MusicPlayerAndFilmPanel: array[0..7] of Byte;
    LoadMapFlag: Byte;
    ScenarioModeFlag: Boolean;
  end;

  TTerrainPresetRowSliderView = packed record
    SliderPrefixBeforeMinimum: array[0..35] of Byte;
    Minimum: LongInt;
    MaximumLowWord: Word;
    MaximumHighWord: Word;
    Value: LongInt;
  end;
  TTerrainPresetColumnSliderView = packed record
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
  TRiverCountSliderView = packed record
    SliderPrefixBeforeMinimum: array[0..35] of Byte;
    Minimum: LongInt;
    MaximumLowWord: Word;
    MaximumHighWord: Word;
    Value: LongInt;
  end;
{$IFDEF HD_WIN32}
  TStartWindowStateView = packed record
    FormFields: array[1..VclFormBytes] of Byte;
    StartImage: TImage;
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
{$IFDEF ENGLISH}
    ScenarioToggleBitmap: TBitmap;
    ScenarioToggleSelectedBitmap: TBitmap;
{$ENDIF}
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
    TerrainPresetRowSlider: TStartTerrainPresetRowSlider;
    TerrainPresetColumnSlider: TStartTerrainPresetColumnSlider;
    OpponentCountSlider: TStartOpponentCountSlider;
    RiverCountSlider: TStartRiverCountSlider;
    StartGameButton: TStartGameButton;
    ScenarioModeButton: TStartScenarioModeButton;
    LoadGameButton: TStartLoadButton;
    ExitButton: TStartExitButton;
    FullWidthLabel: DATEN.TLabelCallbacks;
    CreditHeaderLabel: DATEN.TLabelCallbacks;
    FirstCreditNameLabel: DATEN.TLabelCallbacks;
    SecondCreditNameLabel: DATEN.TLabelCallbacks;
    ThirdCreditNameLabel: DATEN.TLabelCallbacks;
    SecondaryWideLabel: DATEN.TLabelCallbacks;
    OpponentCountRowMiddleLabel: DATEN.TLabelCallbacks;
    OpponentCountLabel: DATEN.TLabelCallbacks;
    TerrainPresetRowLeftLabel: DATEN.TLabelCallbacks;
    TerrainPresetRowCenterLabel: DATEN.TLabelCallbacks;
    TerrainPresetRowRightLabel: DATEN.TLabelCallbacks;
    TerrainPresetColumnLeftLabel: DATEN.TLabelCallbacks;
    TerrainPresetColumnCenterLabel: DATEN.TLabelCallbacks;
    TerrainPresetColumnRightLabel: DATEN.TLabelCallbacks;
    RiverCountLeftLabel: DATEN.TLabelCallbacks;
    RiverCountCenterLabel: DATEN.TLabelCallbacks;
    RiverCountRightLabel: DATEN.TLabelCallbacks;
    TerrainGeneratorModeLabel: DATEN.TLabelCallbacks;
    ColorRowLeftLabel: DATEN.TLabelCallbacks;
    PlayerNameLabel: DATEN.TLabelCallbacks;
    EconomyLevelCaptionLabel: DATEN.TLabelCallbacks;
    EconomyLevelCenterLabel: DATEN.TLabelCallbacks;
    EconomyLevelRightLabel: DATEN.TLabelCallbacks;
    Mode0Toggle: TStartMode0Toggle;
    Mode2Toggle: TStartMode2Toggle;
    Mode1Toggle: TStartMode1Toggle;
    YellowToggle: TStartYellowToggle;
    OrangeToggle: TStartOrangeToggle;
    RedToggle: TStartRedToggle;
    PurpleToggle: TStartPurpleToggle;
    PinkToggle: TStartPinkToggle;
    CyanToggle: TStartCyanToggle;
    BlueToggle: TStartBlueToggle;
    GreenToggle: TStartGreenToggle;
    ScenarioDescriptionLabel: DATEN.TLabelCallbacks;
    Scenario1Toggle: TStartScenario1Toggle;
    Scenario2Toggle: TStartScenario2Toggle;
    Scenario3Toggle: TStartScenario3Toggle;
    Scenario4Toggle: TStartScenario4Toggle;
    Scenario5Toggle: TStartScenario5Toggle;
    Scenario6Toggle: TStartScenario6Toggle;
{$IFDEF ENGLISH}
    Scenario8Toggle: TStartScenario8Toggle;
    Scenario9Toggle: TStartScenario9Toggle;
    Scenario10Toggle: TStartScenario10Toggle;
    Scenario11Toggle: TStartScenario11Toggle;
    Scenario12Toggle: TStartScenario12Toggle;
    Scenario13Toggle: TStartScenario13Toggle;
{$ENDIF}
    AuxiliaryButton: TStartAuxiliaryButton;
    BackgroundBitmap: TBitmap;
    PlayerNameInput: DATEN.TTextInputCallbacks;
    EconomyLevelSlider: TStartEconomyLevelSlider;
  end;
  TStartModeControlsView = TStartWindowStateView;
  TStartWindowTextView = TStartWindowStateView;
{$ELSE}
  TStartWindowStateView = packed record
    FormFieldsBeforeWindowWords: array[0..33] of Byte;
    UnusedFirstWindowWord: Word;
    UnusedSecondWindowWord: Word;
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
{$IFDEF ENGLISH}
    ScenarioToggleBitmap: TBitmap;
    ScenarioToggleSelectedBitmap: TBitmap;
{$ENDIF}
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
    TerrainPresetRowSlider: TTerrainPresetRowSliderView;
    TerrainPresetRowSliderRest: array[0..13] of Byte;
    TerrainPresetColumnSlider: TTerrainPresetColumnSliderView;
    TerrainPresetColumnSliderRest: array[0..13] of Byte;
    OpponentCountSlider: TOpponentCountSliderView;
    OpponentCountSliderRest: array[0..13] of Byte;
    RiverCountSlider: TRiverCountSliderView;
    RiverCountSliderRest: array[0..13] of Byte;
    StartGameButton: Pointer;
    StartGameButtonRest: array[0..273] of Byte;
    ScenarioModeButton: Pointer;
    ScenarioModeButtonRest: array[0..273] of Byte;
    LoadGameButton: Pointer;
    LoadGameButtonRest: array[0..273] of Byte;
    ExitButton: Pointer;
    ExitButtonRest: array[0..273] of Byte;
    FullWidthLabel: Pointer;
    FullWidthLabelRest: array[0..266] of Byte;
    CreditHeaderLabel: Pointer;
    CreditHeaderLabelRest: array[0..266] of Byte;
    FirstCreditNameLabel: Pointer;
    FirstCreditNameLabelRest: array[0..266] of Byte;
    SecondCreditNameLabel: Pointer;
    SecondCreditNameLabelRest: array[0..266] of Byte;
    ThirdCreditNameLabel: Pointer;
    ThirdCreditNameLabelRest: array[0..266] of Byte;
    SecondaryWideLabel: Pointer;
    SecondaryWideLabelRest: array[0..266] of Byte;
    OpponentCountRowMiddleLabel: Pointer;
    OpponentCountRowMiddleLabelRest: array[0..266] of Byte;
    OpponentCountLabel: Pointer;
    OpponentCountLabelRest: array[0..266] of Byte;
    TerrainPresetRowLeftLabel: Pointer;
    TerrainPresetRowLeftLabelRest: array[0..266] of Byte;
    TerrainPresetRowCenterLabel: Pointer;
    TerrainPresetRowCenterLabelRest: array[0..266] of Byte;
    TerrainPresetRowRightLabel: Pointer;
    TerrainPresetRowRightLabelRest: array[0..266] of Byte;
    TerrainPresetColumnLeftLabel: Pointer;
    TerrainPresetColumnLeftLabelRest: array[0..266] of Byte;
    TerrainPresetColumnCenterLabel: Pointer;
    TerrainPresetColumnCenterLabelRest: array[0..266] of Byte;
    TerrainPresetColumnRightLabel: Pointer;
    TerrainPresetColumnRightLabelRest: array[0..266] of Byte;
    RiverCountLeftLabel: Pointer;
    RiverCountLeftLabelRest: array[0..266] of Byte;
    RiverCountCenterLabel: Pointer;
    RiverCountCenterLabelRest: array[0..266] of Byte;
    RiverCountRightLabel: Pointer;
    RiverCountRightLabelRest: array[0..266] of Byte;
    TerrainGeneratorModeLabel: Pointer;
    TerrainGeneratorModeLabelRest: array[0..266] of Byte;
    ColorRowLeftLabel: Pointer;
    ColorRowLeftLabelRest: array[0..266] of Byte;
    PlayerNameLabel: Pointer;
    PlayerNameLabelRest: array[0..266] of Byte;
    EconomyLevelCaptionLabel: Pointer;
    EconomyLevelCaptionLabelRest: array[0..266] of Byte;
    EconomyLevelCenterLabel: Pointer;
    EconomyLevelCenterLabelRest: array[0..266] of Byte;
    EconomyLevelRightLabel: Pointer;
    EconomyLevelRightLabelRest: array[0..266] of Byte;
    Mode0Toggle: Pointer;
    Mode0ToggleRest: array[0..277] of Byte;
    Mode2Toggle: Pointer;
    Mode2ToggleRest: array[0..277] of Byte;
    Mode1Toggle: Pointer;
    Mode1ToggleRest: array[0..277] of Byte;
    YellowToggle: Pointer;
    YellowToggleRest: array[0..275] of Byte;
    OrangeToggle: Pointer;
    OrangeToggleRest: array[0..275] of Byte;
    RedToggle: Pointer;
    RedToggleRest: array[0..275] of Byte;
    PurpleToggle: Pointer;
    PurpleToggleRest: array[0..275] of Byte;
    PinkToggle: Pointer;
    PinkToggleRest: array[0..275] of Byte;
    CyanToggle: Pointer;
    CyanToggleRest: array[0..275] of Byte;
    BlueToggle: Pointer;
    BlueToggleRest: array[0..275] of Byte;
    GreenToggle: Pointer;
    GreenToggleRest: array[0..275] of Byte;
    ScenarioDescriptionLabel: Pointer;
    ScenarioDescriptionLabelRest: array[0..266] of Byte;
    Scenario1Toggle: Pointer;
    Scenario1ToggleRest: array[0..277] of Byte;
    Scenario2Toggle: Pointer;
    Scenario2ToggleRest: array[0..277] of Byte;
    Scenario3Toggle: Pointer;
    Scenario3ToggleRest: array[0..277] of Byte;
    Scenario4Toggle: Pointer;
    Scenario4ToggleRest: array[0..277] of Byte;
    Scenario5Toggle: Pointer;
    Scenario5ToggleRest: array[0..277] of Byte;
    Scenario6Toggle: Pointer;
    Scenario6ToggleRest: array[0..277] of Byte;
{$IFDEF ENGLISH}
    Scenario8Toggle: array[0..281] of Byte;
    Scenario9Toggle: array[0..281] of Byte;
    Scenario10Toggle: array[0..281] of Byte;
    Scenario11Toggle: array[0..281] of Byte;
    Scenario12Toggle: array[0..281] of Byte;
    Scenario13Toggle: array[0..281] of Byte;
{$ENDIF}
    AuxiliaryButton: Pointer;
    AuxiliaryButtonRest: array[0..273] of Byte;
    BackgroundBitmap: TBitmap;
    PlayerNameInput: Pointer;
    PlayerNameInputRest: array[0..270] of Byte;
    EconomyLevelSlider: TEconomyLevelSliderView;
  end;
  TStartModeControlsView = record
    FormFields: array[0..379] of Byte;
    StartImage: Pointer;
{$IFDEF ENGLISH}
    BitmapFields: array[0..111] of Byte;
{$ELSE}
    BitmapFields: array[0..103] of Byte;
{$ENDIF}
    TerrainPresetRowSlider: TStartControlDispatchView;
    TerrainPresetRowSliderRest: array[0..50] of Byte;
    TerrainPresetColumnSlider: TStartControlDispatchView;
    TerrainPresetColumnSliderRest: array[0..50] of Byte;
    OpponentCountSlider: TStartControlDispatchView;
    OpponentCountSliderRest: array[0..50] of Byte;
    RiverCountSlider: TStartControlDispatchView;
    RiverCountSliderRest: array[0..50] of Byte;
    StartGameButton: TStartControlDispatchView;
    StartGameButtonRest: array[0..266] of Byte;
    ScenarioModeButton: TStartControlDispatchView;
    ScenarioModeButtonRest: array[0..266] of Byte;
    LoadGameButton: TStartControlDispatchView;
    LoadGameButtonRest: array[0..266] of Byte;
    ExitButton: TStartControlDispatchView;
    ExitButtonRest: array[0..266] of Byte;
    FullWidthLabel: TStartControlDispatchView;
    FullWidthLabelRest: array[0..259] of Byte;
    CreditHeaderLabel: TStartControlDispatchView;
    CreditAndSecondaryWideLabelsRest: array[0..1343] of Byte;
    OpponentCountRowMiddleLabel: TStartControlDispatchView;
    OpponentCountRowMiddleLabelRest: array[0..259] of Byte;
    OpponentCountLabel: TStartControlDispatchView;
    OpponentCountLabelRest: array[0..259] of Byte;
    TerrainPresetRowLeftLabel: TStartControlDispatchView;
    TerrainPresetRowLeftLabelRest: array[0..259] of Byte;
    TerrainPresetRowCenterLabel: TStartControlDispatchView;
    TerrainPresetRowCenterLabelRest: array[0..259] of Byte;
    TerrainPresetRowRightLabel: TStartControlDispatchView;
    TerrainPresetRowRightLabelRest: array[0..259] of Byte;
    TerrainPresetColumnLeftLabel: TStartControlDispatchView;
    TerrainPresetColumnLeftLabelRest: array[0..259] of Byte;
    TerrainPresetColumnCenterLabel: TStartControlDispatchView;
    TerrainPresetColumnCenterLabelRest: array[0..259] of Byte;
    TerrainPresetColumnRightLabel: TStartControlDispatchView;
    TerrainPresetColumnRightLabelRest: array[0..259] of Byte;
    RiverCountLeftLabel: TStartControlDispatchView;
    RiverCountLeftLabelRest: array[0..259] of Byte;
    RiverCountCenterLabel: TStartControlDispatchView;
    RiverCountCenterLabelRest: array[0..259] of Byte;
    RiverCountRightLabel: TStartControlDispatchView;
    RiverCountRightLabelRest: array[0..259] of Byte;
    TerrainGeneratorModeLabel: TStartControlDispatchView;
    TerrainGeneratorModeLabelRest: array[0..259] of Byte;
    ColorRowLeftLabel: TStartControlDispatchView;
    ColorRowLeftLabelRest: array[0..259] of Byte;
    PlayerNameLabel: TStartControlDispatchView;
    PlayerNameLabelRest: array[0..259] of Byte;
    EconomyLevelCaptionLabel: TStartControlDispatchView;
    EconomyLevelCaptionLabelRest: array[0..259] of Byte;
    EconomyLevelCenterLabel: TStartControlDispatchView;
    EconomyLevelCenterLabelRest: array[0..259] of Byte;
    EconomyLevelRightLabel: TStartControlDispatchView;
    EconomyLevelRightLabelRest: array[0..259] of Byte;
    Mode0Toggle: TStartControlDispatchView;
    Mode0ToggleRest: array[0..270] of Byte;
    Mode2Toggle: TStartControlDispatchView;
    Mode2ToggleRest: array[0..270] of Byte;
    Mode1Toggle: TStartControlDispatchView;
    Mode1ToggleRest: array[0..270] of Byte;
    YellowToggle: TStartControlDispatchView;
    YellowToggleRest: array[0..268] of Byte;
    OrangeToggle: TStartControlDispatchView;
    OrangeToggleRest: array[0..268] of Byte;
    RedToggle: TStartControlDispatchView;
    RedToggleRest: array[0..268] of Byte;
    PurpleToggle: TStartControlDispatchView;
    PurpleToggleRest: array[0..268] of Byte;
    PinkToggle: TStartControlDispatchView;
    PinkToggleRest: array[0..268] of Byte;
    CyanToggle: TStartControlDispatchView;
    CyanToggleRest: array[0..268] of Byte;
    BlueToggle: TStartControlDispatchView;
    BlueToggleRest: array[0..268] of Byte;
    GreenToggle: TStartControlDispatchView;
    GreenToggleRest: array[0..268] of Byte;
    ScenarioDescriptionLabel: TStartControlDispatchView;
    ScenarioDescriptionLabelRest: array[0..259] of Byte;
    Scenario1Toggle: TStartControlDispatchView;
    Scenario1ToggleRest: array[0..270] of Byte;
    Scenario2Toggle: TStartControlDispatchView;
    Scenario2ToggleRest: array[0..270] of Byte;
    Scenario3Toggle: TStartControlDispatchView;
    Scenario3ToggleRest: array[0..270] of Byte;
    Scenario4Toggle: TStartControlDispatchView;
    Scenario4ToggleRest: array[0..270] of Byte;
    Scenario5Toggle: TStartControlDispatchView;
    Scenario5ToggleRest: array[0..270] of Byte;
    Scenario6Toggle: TStartControlDispatchView;
    Scenario6ToggleRest: array[0..270] of Byte;
{$IFDEF ENGLISH}
    Scenario8Toggle: TStartControlDispatchView;
    Scenario8ToggleRest: array[0..270] of Byte;
    Scenario9Toggle: TStartControlDispatchView;
    Scenario9ToggleRest: array[0..270] of Byte;
    Scenario10Toggle: TStartControlDispatchView;
    Scenario10ToggleRest: array[0..270] of Byte;
    Scenario11Toggle: TStartControlDispatchView;
    Scenario11ToggleRest: array[0..270] of Byte;
    Scenario12Toggle: TStartControlDispatchView;
    Scenario12ToggleRest: array[0..270] of Byte;
    Scenario13Toggle: TStartControlDispatchView;
    Scenario13ToggleRest: array[0..270] of Byte;
{$ENDIF}
    AuxiliaryButton: array[0..277] of Byte;
    BackgroundBitmap: TBitmap;
    PlayerNameInput: DATEN.TTextInputCallbacks;
    EconomyLevelSlider: TStartControlDispatchView;
  end;
{$ENDIF}
  PStartModeControlsView = ^TStartModeControlsView;
  PStartWindowTextView = ^TStartWindowTextView;
  PStartFormSlot = ^Pointer;
  PStartWindowStateView = ^TStartWindowStateView;
  { Indexed by owner id: element N is DATEN.OwnerColorState.PlayerColorOrder[N - 1]. }
  TOwnerPaletteIndices = array[0..8] of Byte;
  POwnerPaletteIndices = ^TOwnerPaletteIndices;
{$IFDEF MULTIPLAYER}
const
  MaxCompanies = 8;

procedure InitializeLanCompanies;
{$ENDIF}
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
{$IFDEF ENGLISH}
    ScenarioToggleBitmap: TBitmap;
    ScenarioToggleSelectedBitmap: TBitmap;
{$ENDIF}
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
    TerrainPresetRowSlider: TStartTerrainPresetRowSlider;
    TerrainPresetColumnSlider: TStartTerrainPresetColumnSlider;
    OpponentCountSlider: TStartOpponentCountSlider;
    RiverCountSlider: TStartRiverCountSlider;
    StartGameButton: TStartGameButton;
    ScenarioModeButton: TStartScenarioModeButton;
    LoadGameButton: TStartLoadButton;
    ExitButton: TStartExitButton;
    FullWidthLabel: DATEN.TLabelCallbacks;
    CreditHeaderLabel: DATEN.TLabelCallbacks;
    FirstCreditNameLabel: DATEN.TLabelCallbacks;
    SecondCreditNameLabel: DATEN.TLabelCallbacks;
    ThirdCreditNameLabel: DATEN.TLabelCallbacks;
    SecondaryWideLabel: DATEN.TLabelCallbacks;
    OpponentCountRowMiddleLabel: DATEN.TLabelCallbacks;
    OpponentCountLabel: DATEN.TLabelCallbacks;
    TerrainPresetRowLeftLabel: DATEN.TLabelCallbacks;
    TerrainPresetRowCenterLabel: DATEN.TLabelCallbacks;
    TerrainPresetRowRightLabel: DATEN.TLabelCallbacks;
    TerrainPresetColumnLeftLabel: DATEN.TLabelCallbacks;
    TerrainPresetColumnCenterLabel: DATEN.TLabelCallbacks;
    TerrainPresetColumnRightLabel: DATEN.TLabelCallbacks;
    RiverCountLeftLabel: DATEN.TLabelCallbacks;
    RiverCountCenterLabel: DATEN.TLabelCallbacks;
    RiverCountRightLabel: DATEN.TLabelCallbacks;
    TerrainGeneratorModeLabel: DATEN.TLabelCallbacks;
    ColorRowLeftLabel: DATEN.TLabelCallbacks;
    PlayerNameLabel: DATEN.TLabelCallbacks;
    EconomyLevelCaptionLabel: DATEN.TLabelCallbacks;
    EconomyLevelCenterLabel: DATEN.TLabelCallbacks;
    EconomyLevelRightLabel: DATEN.TLabelCallbacks;
    Mode0Toggle: TStartMode0Toggle;
    Mode2Toggle: TStartMode2Toggle;
    Mode1Toggle: TStartMode1Toggle;
    YellowToggle: TStartYellowToggle;
    OrangeToggle: TStartOrangeToggle;
    RedToggle: TStartRedToggle;
    PurpleToggle: TStartPurpleToggle;
    PinkToggle: TStartPinkToggle;
    CyanToggle: TStartCyanToggle;
    BlueToggle: TStartBlueToggle;
    GreenToggle: TStartGreenToggle;
    ScenarioDescriptionLabel: DATEN.TLabelCallbacks;
    Scenario1Toggle: TStartScenario1Toggle;
    Scenario2Toggle: TStartScenario2Toggle;
    Scenario3Toggle: TStartScenario3Toggle;
    Scenario4Toggle: TStartScenario4Toggle;
    Scenario5Toggle: TStartScenario5Toggle;
    Scenario6Toggle: TStartScenario6Toggle;
{$IFDEF ENGLISH}
    Scenario8Toggle: TStartScenario8Toggle;
    Scenario9Toggle: TStartScenario9Toggle;
    Scenario10Toggle: TStartScenario10Toggle;
    Scenario11Toggle: TStartScenario11Toggle;
    Scenario12Toggle: TStartScenario12Toggle;
    Scenario13Toggle: TStartScenario13Toggle;
{$ENDIF}
    AuxiliaryButton: TStartAuxiliaryButton;
    BackgroundBitmap: TBitmap;
    PlayerNameInput: DATEN.TTextInputCallbacks;
    EconomyLevelSlider: TStartEconomyLevelSlider;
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
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  {$IFDEF MULTIPLAYER}Dialogs, MONITOR, {$ENDIF}
  GFX, INFOBOXU, GAMELOAD, KOMPASS, LADEN, MAP;
{$ELSE}
uses GFX, INFOBOXU, KOMPASS, LADEN, MAP;
{$ENDIF}

procedure TStartControlDispatchView.Activate;
begin
end;

procedure TStartControlDispatchView.Enable(Image: Pointer);
begin
end;

procedure TStartControlDispatchView.Disable(Image, Background: Pointer);
begin
end;

procedure TStartControlDispatchView.RestoreBackground(Image, Background: Pointer);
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
procedure TStartTerrainPresetRowSlider.Activate;
begin
  DATEN.TerrainPresetRow := Word(Value);
end;

{ ADDRESS: MAIN 0x000b015e }
procedure TStartTerrainPresetColumnSlider.Activate;
begin
  DATEN.TerrainPresetColumn := Word(Value);
end;

{ ADDRESS: MAIN 0x000b016f }
procedure TStartOpponentCountSlider.Activate;
begin
  DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := Byte(Value);
  DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 1;
  TStartform(MAP.StartFormPtr).OpponentCountLabel.RestoreBackground(
    TStartform(MAP.StartFormPtr).Bild,
    TStartform(MAP.StartFormPtr).BackgroundBitmap);
  TStartform(MAP.StartFormPtr).OpponentCountLabel.Text := IntToStr(DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]);
  TStartform(MAP.StartFormPtr).OpponentCountLabel.Draw(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b01f8 }
procedure TStartRiverCountSlider.Activate;
begin
  DATEN.GeneratedRiverCount := Word(Value);
end;

{ ADDRESS: MAIN 0x000b0209 }
procedure TStartEconomyLevelSlider.Activate;
begin
  DATEN.EconomyDifficulty := Word(Value);
end;

{$IFDEF MULTIPLAYER}
procedure LimitLanOpponents;
begin
  if DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] > MaxCompanies - DATEN.HumanCompanies then
    DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := MaxCompanies - DATEN.HumanCompanies;
end;

{ A LAN game has no scenarios, so their button chooses between rivals and one company. }
procedure ShowLanMode;
begin
  with TStartform(MAP.StartFormPtr) do
  begin
    if DATEN.LanCoop then
      if MAP.LocaleMode = 0 then ScenarioModeButton.Text := 'Eine Firma' else ScenarioModeButton.Text := 'One company'
    else if MAP.LocaleMode = 0 then ScenarioModeButton.Text := 'Zwei Firmen'
    else ScenarioModeButton.Text := 'Two companies';
    OpponentCountSlider.Maximum := MaxCompanies - DATEN.HumanCompanies;
    LimitLanOpponents;
    OpponentCountSlider.Value := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex];
  end;
end;

procedure InitializeLanCompanies;
begin
  DATEN.LanResumeFile := '';
  DATEN.LanOutcome := 0;
  { The guest did not see the start window; it learns its company and the number from the host. }
  if DATEN.LanGuest then DATEN.ActiveCompany := DATEN.HumanCompanies
  else DATEN.ActiveCompany := 1;
  LimitLanOpponents;
  DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] :=
    DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + DATEN.HumanCompanies;
  DATEN.PlayerNames[0] := DATEN.CleanPlayerName(DATEN.TileOwnerDisplayNames[1]);
  if DATEN.PlayerNames[0] = '' then DATEN.PlayerNames[0] := DATEN.LanCompanyName(1);
  DATEN.TileOwnerDisplayNames[1] := DATEN.PlayerNames[0];
  DATEN.LanNames[1] := DATEN.PlayerNames[0];
  DATEN.LanNames[2] := '';
  if DATEN.LanCoop then Exit;
  DATEN.PlayerNames[1] := DATEN.LanCompanyName(2);
  DATEN.TileOwnerDisplayNames[2] := DATEN.PlayerNames[1];
  DATEN.RenovationPeriods[1] := DATEN.RenovationPeriods[0];
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000b021a }
procedure TStartGameButton.Activate;
begin
  DATEN.PlayerNames[0] := TStartform(MAP.StartFormPtr).PlayerNameInput.Text;
  DATEN.TileOwnerDisplayNames[1] := TStartform(MAP.StartFormPtr).PlayerNameInput.Text;
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then InitializeLanCompanies;
{$ENDIF}
  TForm(MAP.StartFormPtr).Hide;
  TTimer(PBackgroundFormView(MAP.BackgroundFormPtr)^.StartupTimer).Tag := 1000;
  PBackgroundFormView(MAP.BackgroundFormPtr)^.LoadMapFlag := 0;
  PBackgroundFormView(MAP.BackgroundFormPtr)^.ScenarioModeFlag := MAP.StartScenarioModeActive = 1;
  TTimer(PBackgroundFormView(MAP.BackgroundFormPtr)^.StartupTimer).Interval := 1;
  TTimer(PBackgroundFormView(MAP.BackgroundFormPtr)^.StartupTimer).Enabled := True;
end;

{ ADDRESS: MAIN 0x000b02b0 }
procedure TStartAuxiliaryButton.Activate;
begin
end;

{ ADDRESS: ENGLISH 0x000b02cf }
{ ADDRESS: MAIN 0x000b02cf }
procedure TStartScenarioModeButton.Activate;
var
  UnusedFrameLong: LongInt;
begin
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then
  begin
    DATEN.LanCoop := not DATEN.LanCoop;
    ShowLanMode;
    with TStartform(MAP.StartFormPtr) do
    begin
      OpponentCountSlider.Activate;
      OpponentCountSlider.Draw(Bild);
      ScenarioModeButton.Draw(Bild);
      Bild.Refresh;
    end;
    Exit;
  end;
{$ENDIF}
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    if MAP.StartScenarioModeActive = 0 then
    begin
      MAP.StartScenarioModeActive := 1;
      DATEN.ScenarioIndex := 1;
      OpponentCountRowMiddleLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      OpponentCountLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetRowLeftLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetRowCenterLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetRowRightLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetColumnLeftLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetColumnCenterLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetColumnRightLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      RiverCountLeftLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      RiverCountCenterLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      RiverCountRightLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainGeneratorModeLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Mode0Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Mode2Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Mode1Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetRowSlider.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      TerrainPresetColumnSlider.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      OpponentCountSlider.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      RiverCountSlider.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      UIBASE.PBitmapButton(@ScenarioModeButton)^.Text := MAP.StartScenarioModeCaption;
      BackgroundBitmap.Free;
      BackgroundBitmap := TBitmap.Create;
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
      BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'startsze.bmp');
  end
  else
  begin
{$ENDIF}
      BackgroundBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'startsz1.bmp');
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
      BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'startsze.bmp');
{$ENDIF}
{$IFDEF HD}
      LogicalCanvas(TImage(StartImage)).Draw(0, 0, BackgroundBitmap);
{$ELSE}
      TImage(StartImage).Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
      ScenarioDescriptionLabel.Enable(StartImage);
      Scenario1Toggle.Enable(StartImage);
      Scenario2Toggle.Enable(StartImage);
      Scenario3Toggle.Enable(StartImage);
      Scenario4Toggle.Enable(StartImage);
      Scenario5Toggle.Enable(StartImage);
      Scenario6Toggle.Enable(StartImage);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
      if not MAP.GermanRetailMedia then
      begin
{$ENDIF}
      Scenario8Toggle.Enable(StartImage);
      Scenario9Toggle.Enable(StartImage);
      Scenario10Toggle.Enable(StartImage);
      Scenario11Toggle.Enable(StartImage);
      Scenario12Toggle.Enable(StartImage);
      Scenario13Toggle.Enable(StartImage);
{$IFDEF HD_WIN32}
      end;
{$ENDIF}
{$ENDIF}
    end
    else
    begin
      MAP.StartScenarioModeActive := 0;
      DATEN.ScenarioIndex := 0;
      ScenarioDescriptionLabel.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario1Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario2Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario3Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario4Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario5Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario6Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
      if not MAP.GermanRetailMedia then
      begin
{$ENDIF}
      Scenario8Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario9Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario10Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario11Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario12Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
      Scenario13Toggle.Disable(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
{$IFDEF HD_WIN32}
      end;
{$ENDIF}
{$ENDIF}
      BackgroundBitmap.Free;
      BackgroundBitmap := TBitmap.Create;
      BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
{$IFDEF HD}
      LogicalCanvas(TImage(StartImage)).Draw(0, 0, BackgroundBitmap);
{$ELSE}
      TImage(StartImage).Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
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
      TerrainGeneratorModeLabel.Enable(StartImage);
      Mode0Toggle.Enable(StartImage);
      Mode2Toggle.Enable(StartImage);
      Mode1Toggle.Enable(StartImage);
      TerrainPresetRowSlider.Enable(StartImage);
      TerrainPresetColumnSlider.Enable(StartImage);
      OpponentCountSlider.Enable(StartImage);
      RiverCountSlider.Enable(StartImage);
      UIBASE.PBitmapButton(@ScenarioModeButton)^.Text := MAP.StartNormalModeCaption;
    end;
    StartGameButton.Draw(StartImage);
    ScenarioModeButton.Draw(StartImage);
    LoadGameButton.Draw(StartImage);
    ExitButton.Draw(StartImage);
    FullWidthLabel.Draw(StartImage);
    CreditHeaderLabel.Draw(StartImage);
    ColorRowLeftLabel.Draw(StartImage);
    PlayerNameLabel.Draw(StartImage);
    PlayerNameInput.Draw(StartImage);
    EconomyLevelSlider.Draw(StartImage);
    EconomyLevelCaptionLabel.Draw(StartImage);
    EconomyLevelCenterLabel.Draw(StartImage);
    EconomyLevelRightLabel.Draw(StartImage);
    YellowToggle.Draw(StartImage);
    OrangeToggle.Draw(StartImage);
    RedToggle.Draw(StartImage);
    PurpleToggle.Draw(StartImage);
    PinkToggle.Draw(StartImage);
    CyanToggle.Draw(StartImage);
    BlueToggle.Draw(StartImage);
    GreenToggle.Draw(StartImage);
  end;
end;

{ ADDRESS: MAIN 0x000b0c7d }
procedure TStartLoadButton.Activate;
{$IFDEF MULTIPLAYER}
var
  Dialog: TOpenDialog;
{$ENDIF}
begin
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then
  begin
    Dialog := TOpenDialog.Create(nil);
    try
      if MAP.LocaleMode = 0 then Dialog.Title := 'LAN-Spiel laden'
      else Dialog.Title := 'Load LAN game';
      Dialog.Filter := 'Holiday Island LAN (*.lan)|*.lan';
      Dialog.DefaultExt := 'lan';
      Dialog.InitialDir := LanSaveFolder;
      Dialog.FileName := NewestLanSave;
      Dialog.Options := [ofFileMustExist, ofPathMustExist, ofNoChangeDir, ofHideReadOnly];
      if Dialog.Execute then
        if IsLanSave(Dialog.FileName) then
        begin
          TStartform(MAP.StartFormPtr).StartGameButton.Activate;
          DATEN.LanResumeFile := Dialog.FileName;
        end
        else if MAP.LocaleMode = 0 then
          MessageDlg('Dieser LAN-Spielstand fehlt, ist besch'#228'digt oder hat ein anderes Format.', mtError, [mbOK], 0)
        else
          MessageDlg('The LAN save is missing, damaged or uses an unsupported format.', mtError, [mbOK], 0);
    finally
      Dialog.Free;
    end;
    Exit;
  end;
{$ENDIF}
  TControl(MAP.StartFormPtr).Enabled := False;
  MAP.LoadGameFormPtr := Pointer(TLadenForm.Create(Application));
  TLadenForm(MAP.LoadGameFormPtr).InitializeMapLoader;
end;

{ ADDRESS: MAIN 0x000b0cbb }
procedure TStartExitButton.Activate;
begin
  TForm(MAP.StartFormPtr).Hide;
  {$IFDEF ENGLISH}GAMELOAD{$ELSE}GFX{$ENDIF}.ReleaseGameResources;
  Application.Terminate;
end;

{ ADDRESS: MAIN 0x000b0cdd }
procedure TStartMode0Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := 0;
  TStartform(MAP.StartFormPtr).Mode1Toggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).Mode2Toggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b0d23 }
procedure TStartMode1Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := 1;
  TStartform(MAP.StartFormPtr).Mode0Toggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).Mode2Toggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b0d6a }
procedure TStartMode2Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := 2;
  TStartform(MAP.StartFormPtr).Mode1Toggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).Mode0Toggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{$F-}
{ ADDRESS: MAIN 0x000b0db1 }
procedure SelectStartColor(SelectedColor: Byte);
var
  OwnerIndex: Byte;
begin
  for OwnerIndex := 2 to 8 do
    if POwnerPaletteIndices(@DATEN.EndingFinanceColorState[3])^[OwnerIndex] = SelectedColor then
    begin
      POwnerPaletteIndices(@DATEN.EndingFinanceColorState[3])^[OwnerIndex] := DATEN.OwnerColorState.PlayerColorOrder[0];
      DATEN.OwnerColorState.PlayerColorOrder[0] := SelectedColor;
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x000b0ded }
procedure TStartYellowToggle.Activate;
begin
  SelectStartColor(1);
  TStartform(MAP.StartFormPtr).OrangeToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).RedToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PurpleToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PinkToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).CyanToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).BlueToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).GreenToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b0ec4 }
procedure TStartOrangeToggle.Activate;
begin
  SelectStartColor(2);
  TStartform(MAP.StartFormPtr).YellowToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).RedToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PurpleToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PinkToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).CyanToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).BlueToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).GreenToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b0f9b }
procedure TStartRedToggle.Activate;
begin
  SelectStartColor(3);
  TStartform(MAP.StartFormPtr).YellowToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).OrangeToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PurpleToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PinkToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).CyanToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).BlueToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).GreenToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b1072 }
procedure TStartPurpleToggle.Activate;
begin
  SelectStartColor(4);
  TStartform(MAP.StartFormPtr).YellowToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).OrangeToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).RedToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PinkToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).CyanToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).BlueToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).GreenToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b1149 }
procedure TStartPinkToggle.Activate;
begin
  SelectStartColor(5);
  TStartform(MAP.StartFormPtr).YellowToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).OrangeToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).RedToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PurpleToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).CyanToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).BlueToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).GreenToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b1220 }
procedure TStartCyanToggle.Activate;
begin
  SelectStartColor(6);
  TStartform(MAP.StartFormPtr).YellowToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).OrangeToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).RedToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PurpleToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PinkToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).BlueToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).GreenToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b12f7 }
procedure TStartBlueToggle.Activate;
begin
  SelectStartColor(7);
  TStartform(MAP.StartFormPtr).YellowToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).OrangeToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).RedToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PurpleToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PinkToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).CyanToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).GreenToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: MAIN 0x000b13ce }
procedure TStartGreenToggle.Activate;
begin
  SelectStartColor(8);
  TStartform(MAP.StartFormPtr).YellowToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).OrangeToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).RedToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PurpleToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).PinkToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).CyanToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
  TStartform(MAP.StartFormPtr).BlueToggle.ClearSelection(TStartform(MAP.StartFormPtr).Bild);
end;

{ ADDRESS: ENGLISH 0x000b1613 }
{ ADDRESS: MAIN 0x000b14a5 }
procedure TStartScenario1Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.ScenarioIndex := 1;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[0];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 1;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[0];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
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
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[1];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 2;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[1];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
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
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[2];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 3;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[2];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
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
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[3];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 4;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[3];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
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
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[4];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 5;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[4];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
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
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[5];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ELSE}
  DATEN.ScenarioIndex := 6;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[5];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
{$ENDIF}
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000b1ead }
procedure TStartScenario8Toggle.Activate;
begin
  DATEN.ScenarioIndex := 8;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[6];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b201c }
procedure TStartScenario9Toggle.Activate;
begin
  DATEN.ScenarioIndex := 9;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[7];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b218b }
procedure TStartScenario10Toggle.Activate;
begin
  DATEN.ScenarioIndex := 10;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[8];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b22fa }
procedure TStartScenario11Toggle.Activate;
begin
  DATEN.ScenarioIndex := 11;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[9];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b2469 }
procedure TStartScenario12Toggle.Activate;
begin
  DATEN.ScenarioIndex := 12;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario13Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[10];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;

{ ADDRESS: ENGLISH 0x000b25d8 }
procedure TStartScenario13Toggle.Activate;
begin
  DATEN.ScenarioIndex := 13;
  with PStartModeControlsView(MAP.StartFormPtr)^ do
  begin
    UIBASE.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario8Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario9Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario10Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario11Toggle)^.ClearSelection(StartImage);
    UIBASE.PBitmapToggle(@Scenario12Toggle)^.ClearSelection(StartImage);
    DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[11];
    ScenarioDescriptionLabel.RestoreBackground(StartImage, {$IFNDEF HD_WIN32}@{$ENDIF}BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(StartImage);
  end;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000b19df }
procedure TStartform.MaperstButtonClick(Sender: TObject);
begin
  Hide;
  TTimer(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer).Tag := 700;
  TTimer(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer).Interval := 1;
  TTimer(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer).Enabled := True;
end;

{ ADDRESS: MAIN 0x000b1a29 }
procedure TStartform.SprachButtonClick(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x000b2798 }
{ ADDRESS: MAIN 0x000b1a30 }
procedure ShowStartWindow(var Window: TStartModeControlsView);
begin
  TForm(@Window).Top := (Integer(MAP.DisplayHeight) - TForm(@Window).Height) div 2;
  TForm(@Window).Left := (Integer(MAP.DisplayWidth) - TForm(@Window).Width) div 2;
{$IFDEF HD}
  LogicalCanvas(TImage(Window.StartImage)).Draw(0, 0, Window.BackgroundBitmap);
{$ELSE}
  TImage(Window.StartImage).Canvas.Draw(0, 0, Window.BackgroundBitmap);
{$ENDIF}
  Window.TerrainPresetRowSlider.Enable(Window.StartImage);
  Window.TerrainPresetColumnSlider.Enable(Window.StartImage);
  Window.OpponentCountSlider.Enable(Window.StartImage);
  Window.RiverCountSlider.Enable(Window.StartImage);
  Window.StartGameButton.Enable(Window.StartImage);
  Window.EconomyLevelSlider.Enable(Window.StartImage);
  Window.EconomyLevelCaptionLabel.Enable(Window.StartImage);
  Window.EconomyLevelCenterLabel.Enable(Window.StartImage);
  Window.EconomyLevelRightLabel.Enable(Window.StartImage);
  Window.ScenarioModeButton.Enable(Window.StartImage);
  Window.LoadGameButton.Enable(Window.StartImage);
  Window.ExitButton.Enable(Window.StartImage);
  Window.FullWidthLabel.Enable(Window.StartImage);
  Window.CreditHeaderLabel.Enable(Window.StartImage);
  Window.ColorRowLeftLabel.Enable(Window.StartImage);
  Window.PlayerNameLabel.Enable(Window.StartImage);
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
  Window.TerrainGeneratorModeLabel.Enable(Window.StartImage);
  Window.Mode0Toggle.Enable(Window.StartImage);
  Window.Mode2Toggle.Enable(Window.StartImage);
  Window.Mode1Toggle.Enable(Window.StartImage);
  Window.PlayerNameInput.Enable(Window.StartImage);
  Window.YellowToggle.Enable(Window.StartImage);
  Window.OrangeToggle.Enable(Window.StartImage);
  Window.RedToggle.Enable(Window.StartImage);
  Window.PurpleToggle.Enable(Window.StartImage);
  Window.PinkToggle.Enable(Window.StartImage);
  Window.CyanToggle.Enable(Window.StartImage);
  Window.BlueToggle.Enable(Window.StartImage);
  Window.GreenToggle.Enable(Window.StartImage);
  TImage(Window.StartImage).Refresh;
  TForm(MAP.StartFormPtr).Show;
end;

{ ADDRESS: ENGLISH 0x000b2c38 }
{ ADDRESS: MAIN 0x000b1ed0 }
procedure LoadStartWindowText(Window: PStartWindowTextView);
var
  CaptionFile: Text;
  Line: string;
begin
  {$I-}
  Assign(CaptionFile, PShortString(@MAP.TextFilesDirectory)^ + 'Start.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}FullWidthLabel.Text{$ELSE}FullWidthText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}CreditHeaderLabel.Text{$ELSE}CreditHeaderText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}StartGameButton.Text{$ELSE}StartGameButtonText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}ColorRowLeftLabel.Text{$ELSE}ColorRowLeftText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}OpponentCountRowMiddleLabel.Text{$ELSE}OpponentCountRowMiddleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}TerrainGeneratorModeLabel.Text{$ELSE}TerrainGeneratorModeText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Mode0Toggle.Text{$ELSE}Mode0ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Mode1Toggle.Text{$ELSE}Mode1ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Mode2Toggle.Text{$ELSE}Mode2ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}TerrainPresetRowLeftLabel.Text{$ELSE}TerrainPresetRowLeftText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}TerrainPresetRowCenterLabel.Text{$ELSE}TerrainPresetRowCenterText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}TerrainPresetRowRightLabel.Text{$ELSE}TerrainPresetRowRightText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}TerrainPresetColumnLeftLabel.Text{$ELSE}TerrainPresetColumnLeftText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}TerrainPresetColumnCenterLabel.Text{$ELSE}TerrainPresetColumnCenterText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}TerrainPresetColumnRightLabel.Text{$ELSE}TerrainPresetColumnRightText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}RiverCountLeftLabel.Text{$ELSE}RiverCountLeftText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}RiverCountCenterLabel.Text{$ELSE}RiverCountCenterText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}RiverCountRightLabel.Text{$ELSE}RiverCountRightText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}PlayerNameLabel.Text{$ELSE}PlayerNameText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}AuxiliaryButton.Text{$ELSE}AuxiliaryButtonText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}LoadGameButton.Text{$ELSE}LoadGameButtonText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  ReadLn(CaptionFile, Line);
  MAP.StartNormalModeCaption := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}EconomyLevelCaptionLabel.Text{$ELSE}EconomyLevelCaptionText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}EconomyLevelCenterLabel.Text{$ELSE}EconomyLevelCenterText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}EconomyLevelRightLabel.Text{$ELSE}EconomyLevelRightText{$ENDIF} := Line;
  Close(CaptionFile);
{$IFDEF ENGLISH}
  Assign(CaptionFile, PShortString(@MAP.UpgradeDirectoryPath)^ + 'szenario.txt');
{$ELSE}
  Assign(CaptionFile, PShortString(@MAP.TextFilesDirectory)^ + 'szenario.txt');
{$ENDIF}
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario1Toggle.Text{$ELSE}Scenario1ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[0] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario2Toggle.Text{$ELSE}Scenario2ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[1] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario3Toggle.Text{$ELSE}Scenario3ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[2] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario4Toggle.Text{$ELSE}Scenario4ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[3] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario5Toggle.Text{$ELSE}Scenario5ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[4] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario6Toggle.Text{$ELSE}Scenario6ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[5] := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioModeCaption := Line;
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario8Toggle.Text{$ELSE}Scenario8ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[6] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario9Toggle.Text{$ELSE}Scenario9ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[7] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario10Toggle.Text{$ELSE}Scenario10ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[8] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario11Toggle.Text{$ELSE}Scenario11ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[9] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario12Toggle.Text{$ELSE}Scenario12ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[10] := Line;
  ReadLn(CaptionFile, Line);
  Window^.{$IFDEF HD_WIN32}Scenario13Toggle.Text{$ELSE}Scenario13ToggleText{$ENDIF} := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[11] := Line;
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  Close(CaptionFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000b378f }
{ ADDRESS: MAIN 0x000b27e6 }
procedure InitializeStartWindow(var Window: TStartWindowStateView);
begin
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
{$IFDEF ENGLISH}
  Window.ScenarioToggleBitmap := TBitmap.Create;
  Window.ScenarioToggleSelectedBitmap := TBitmap.Create;
{$ENDIF}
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
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  Window.ScenarioToggleBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'strakn2.bmp');
  Window.ScenarioToggleSelectedBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'strakn2p.bmp');
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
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
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, 322, 194, 96, 16);
  PNativeStartRiverCountSlider(@Window.RiverCountSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, 322, 280, 96, 16);
  PNativeStartTerrainPresetColumnSlider(@Window.TerrainPresetColumnSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, 322, 260, 96, 16);
  PNativeStartTerrainPresetRowSlider(@Window.TerrainPresetRowSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, 322, 240, 96, 16);
  PNativeStartOpponentCountSlider(@Window.OpponentCountSlider)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, 322, 220, 96, 16);
  PNativeStartGameButton(@Window.StartGameButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, 338, 306, 144, 22);
  PNativeStartScenarioModeButton(@Window.ScenarioModeButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, 18, 306, 144, 22);
  PNativeStartLoadButton(@Window.LoadGameButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, 178, 306, 144, 22);
  PNativeStartExitButton(@Window.ExitButton)^.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  DATEN.PNativeTextLabel(@Window.FullWidthLabel)^.Initialize('', 1, 1, 0, 60, 500, 16);
  DATEN.PNativeTextLabel(@Window.CreditHeaderLabel)^.Initialize('', 0, 10, 18, 85, 140, 16);
  DATEN.PNativeTextLabel(@Window.FirstCreditNameLabel)^.Initialize('Moritz Baer', 0, 9, 172, 28, 140, 24);
  DATEN.PNativeTextLabel(@Window.SecondCreditNameLabel)^.Initialize('Niels Kokkelink', 0, 9, 172, 52, 140, 24);
  DATEN.PNativeTextLabel(@Window.ThirdCreditNameLabel)^.Initialize('Rainer Michael', 0, 9, 172, 76, 140, 24);
  DATEN.PNativeTextLabel(@Window.SecondaryWideLabel)^.Initialize('', 1, 9, 0, 104, 425, 15);
  DATEN.PNativeTextLabel(@Window.OpponentCountRowMiddleLabel)^.Initialize('', 0, 9, 170, 220, 180, 16);
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then LimitLanOpponents;
{$ENDIF}
  DATEN.PNativeTextLabel(@Window.OpponentCountLabel)^.Initialize(
    IntToStr(DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]), 1, 9, 304, 220, 16, 16);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowLeftLabel)^.Initialize('', 0, 9, 170, 240, 85, 16);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowCenterLabel)^.Initialize('', 2, 9, 260, 240, 52, 16);
  DATEN.PNativeTextLabel(@Window.TerrainPresetRowRightLabel)^.Initialize('', 0, 9, 428, 240, 60, 16);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnLeftLabel)^.Initialize('', 0, 9, 170, 260, 85, 16);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnCenterLabel)^.Initialize('', 2, 9, 260, 260, 52, 16);
  DATEN.PNativeTextLabel(@Window.TerrainPresetColumnRightLabel)^.Initialize('', 0, 9, 428, 260, 60, 16);
  DATEN.PNativeTextLabel(@Window.RiverCountLeftLabel)^.Initialize('', 0, 9, 170, 280, 85, 16);
  DATEN.PNativeTextLabel(@Window.RiverCountCenterLabel)^.Initialize('', 2, 9, 260, 280, 52, 16);
  DATEN.PNativeTextLabel(@Window.RiverCountRightLabel)^.Initialize('', 0, 9, 428, 280, 60, 16);
  DATEN.PNativeTextLabel(@Window.EconomyLevelCaptionLabel)^.Initialize('', 1, 9, 300, 174, 140, 16);
  DATEN.PNativeTextLabel(@Window.EconomyLevelCenterLabel)^.Initialize('', 2, 9, 260, 194, 52, 16);
  DATEN.PNativeTextLabel(@Window.EconomyLevelRightLabel)^.Initialize('', 0, 9, 428, 194, 60, 16);
  DATEN.PNativeTextLabel(@Window.TerrainGeneratorModeLabel)^.Initialize('', 0, 9, 18, 220, 118, 16);
  DATEN.PNativeTextLabel(@Window.ColorRowLeftLabel)^.Initialize('', 2, 9, 4, 194, 65, 16);
  DATEN.PNativeTextLabel(@Window.PlayerNameLabel)^.Initialize('', 2, 9, 4, 174, 65, 16);
  PNativeStartMode0Toggle(@Window.Mode0Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 240, 118, 16);
  PNativeStartMode2Toggle(@Window.Mode2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 280, 118, 16);
  PNativeStartMode1Toggle(@Window.Mode1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 260, 118, 16);
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch and (DATEN.LanPlayerName <> '') then DATEN.TileOwnerDisplayNames[1] := DATEN.LanPlayerName;
{$ENDIF}
  DATEN.PNativeStartTextInput(@Window.PlayerNameInput)^.Initialize(
    12, DATEN.TileOwnerDisplayNames[1], 9, 11, 74, 174, 156, 16);
  PNativeStartYellowToggle(@Window.YellowToggle)^.Initialize(
    @Window.YellowToggleBitmap, @Window.YellowToggleSelectedBitmap, '', 0, 9, 74, 194, 16, 16);
  PNativeStartOrangeToggle(@Window.OrangeToggle)^.Initialize(
    @Window.OrangeToggleBitmap, @Window.OrangeToggleSelectedBitmap, '', 0, 9, 94, 194, 16, 16);
  PNativeStartRedToggle(@Window.RedToggle)^.Initialize(
    @Window.RedToggleBitmap, @Window.RedToggleSelectedBitmap, '', 0, 9, 114, 194, 16, 16);
  PNativeStartPurpleToggle(@Window.PurpleToggle)^.Initialize(
    @Window.PurpleToggleBitmap, @Window.PurpleToggleSelectedBitmap, '', 0, 9, 134, 194, 16, 16);
  PNativeStartPinkToggle(@Window.PinkToggle)^.Initialize(
    @Window.PinkToggleBitmap, @Window.PinkToggleSelectedBitmap, '', 0, 9, 154, 194, 16, 16);
  PNativeStartCyanToggle(@Window.CyanToggle)^.Initialize(
    @Window.CyanToggleBitmap, @Window.CyanToggleSelectedBitmap, '', 0, 9, 174, 194, 16, 16);
  PNativeStartBlueToggle(@Window.BlueToggle)^.Initialize(
    @Window.BlueToggleBitmap, @Window.BlueToggleSelectedBitmap, '', 0, 9, 194, 194, 16, 16);
  PNativeStartGreenToggle(@Window.GreenToggle)^.Initialize(
    @Window.GreenToggleBitmap, @Window.GreenToggleSelectedBitmap, '', 0, 9, 214, 194, 16, 16);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
  DATEN.PNativeTextLabel(@Window.ScenarioDescriptionLabel)^.Initialize('', 1, 10, 16, 260, 468, 37);
  PNativeStartScenario1Toggle(@Window.Scenario1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 220, 130, 16);
  PNativeStartScenario2Toggle(@Window.Scenario2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 240, 130, 16);
  PNativeStartScenario3Toggle(@Window.Scenario3Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 220, 130, 16);
  PNativeStartScenario4Toggle(@Window.Scenario4Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 240, 130, 16);
  PNativeStartScenario5Toggle(@Window.Scenario5Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 220, 130, 16);
  PNativeStartScenario6Toggle(@Window.Scenario6Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 240, 130, 16);
  end
  else
  begin
{$ENDIF}
  DATEN.PNativeTextLabel(@Window.ScenarioDescriptionLabel)^.Initialize('', 1, 10, 16, 269, 468, 30);
  PNativeStartScenario1Toggle(@Window.Scenario1Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 5, 219, 111, 13);
  PNativeStartScenario2Toggle(@Window.Scenario2Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 5, 236, 111, 13);
  PNativeStartScenario3Toggle(@Window.Scenario3Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 5, 253, 111, 13);
  PNativeStartScenario4Toggle(@Window.Scenario4Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 119, 219, 129, 13);
  PNativeStartScenario5Toggle(@Window.Scenario5Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 119, 236, 129, 13);
  PNativeStartScenario6Toggle(@Window.Scenario6Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 119, 253, 129, 13);
  PNativeStartScenario8Toggle(@Window.Scenario8Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 251, 219, 120, 13);
  PNativeStartScenario9Toggle(@Window.Scenario9Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 251, 236, 120, 13);
  PNativeStartScenario10Toggle(@Window.Scenario10Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 251, 253, 120, 13);
  PNativeStartScenario11Toggle(@Window.Scenario11Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 374, 219, 120, 13);
  PNativeStartScenario12Toggle(@Window.Scenario12Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 374, 236, 120, 13);
  PNativeStartScenario13Toggle(@Window.Scenario13Toggle)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, 10, 374, 253, 120, 13);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
  DATEN.PNativeTextLabel(@Window.ScenarioDescriptionLabel)^.Initialize('', 1, 10, 16, 260, 468, 37);
  PNativeStartScenario1Toggle(@Window.Scenario1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 220, 130, 16);
  PNativeStartScenario2Toggle(@Window.Scenario2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 240, 130, 16);
  PNativeStartScenario3Toggle(@Window.Scenario3Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 220, 130, 16);
  PNativeStartScenario4Toggle(@Window.Scenario4Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 240, 130, 16);
  PNativeStartScenario5Toggle(@Window.Scenario5Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 220, 130, 16);
  PNativeStartScenario6Toggle(@Window.Scenario6Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 240, 130, 16);
{$ENDIF}
  PNativeStartAuxiliaryButton(@Window.AuxiliaryButton)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, 8, 142, 144, 22);
  TControl(@Window).Height := 334;
  TControl(@Window).Width := 500;
  TControl(Window.StartImage).Height := 334;
  TControl(Window.StartImage).Width := 500;
  TControl(Window.StartImage).Top := 0;
  TControl(Window.StartImage).Left := 0;
{$IFDEF HD}
  PrepareScaledBitmap(TImage(Window.StartImage));
  ScalePanel(TForm(@Window), TImage(Window.StartImage));
{$ENDIF}
  TControl(@Window).Top := (Integer(MAP.DisplayHeight) - TControl(@Window).Height) div 2;
  TControl(@Window).Left := (Integer(MAP.DisplayWidth) - TControl(@Window).Width) div 2;
  MAP.StartScenarioModeActive := 0;
  LoadStartWindowText(PStartWindowTextView(@Window));
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then
    if MAP.LocaleMode = 0 then
    begin
      TStartform(@Window).StartGameButton.Text := '2 Spieler';
      TStartform(@Window).LoadGameButton.Text := 'LAN-Spiel laden';
    end
    else
    begin
      TStartform(@Window).StartGameButton.Text := '2 players';
      TStartform(@Window).LoadGameButton.Text := 'Load LAN game';
    end;
{$ENDIF}
  UIBASE.PBitmapButton(@Window.ScenarioModeButton)^.Text := MAP.StartNormalModeCaption;
  with TStartform(@Window).EconomyLevelSlider do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := DATEN.EconomyDifficulty;
  end;
  with TStartform(@Window).RiverCountSlider do
  begin
    Minimum := 0;
    Maximum := 10;
    Value := DATEN.GeneratedRiverCount;
  end;
  with TStartform(@Window).TerrainPresetColumnSlider do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetColumn;
  end;
  with TStartform(@Window).TerrainPresetRowSlider do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetRow;
  end;
  with TStartform(@Window).OpponentCountSlider do
  begin
    Minimum := 0;
    Maximum := {$IFDEF MULTIPLAYER}MaxCompanies - DATEN.HumanCompanies{$ELSE}7{$ENDIF};
    Value := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex];
  end;
  case DATEN.TerrainGeneratorMode of
    0: TStartform(@Window).Mode0Toggle.Selected := 1;
    1: TStartform(@Window).Mode1Toggle.Selected := 1;
    2: TStartform(@Window).Mode2Toggle.Selected := 1;
  end;
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then ShowLanMode;
{$ENDIF}
  TStartform(@Window).YellowToggle.Selected := 1;
  TStartform(@Window).Scenario1Toggle.Selected := 1;
  DATEN.PNativeTextLabel(@Window.ScenarioDescriptionLabel)^.Text := MAP.StartScenarioDescriptions[0];
end;

{ ADDRESS: ENGLISH 0x000b4ce9 }
{ ADDRESS: MAIN 0x000b3b61 }
procedure ReleaseStartWindowBitmaps(Window: PStartWindowStateView);
begin
  TStartform(Window).BackgroundBitmap.Free;
  TStartform(Window).SliderDecreaseBitmap.Free;
  TStartform(Window).SliderIncreaseBitmap.Free;
  TStartform(Window).SliderDecreasePressedBitmap.Free;
  TStartform(Window).SliderIncreasePressedBitmap.Free;
  TStartform(Window).SliderThumbBitmap.Free;
  TStartform(Window).SliderTrackBitmap.Free;
  TStartform(Window).ButtonBitmap.Free;
  TStartform(Window).ButtonPressedBitmap.Free;
  TStartform(Window).ModeToggleBitmap.Free;
  TStartform(Window).ModeToggleSelectedBitmap.Free;
{$IFDEF ENGLISH}
  TStartform(Window).ScenarioToggleBitmap.Free;
  TStartform(Window).ScenarioToggleSelectedBitmap.Free;
{$ENDIF}
  TStartform(Window).YellowToggleBitmap.Free;
  TStartform(Window).OrangeToggleBitmap.Free;
  TStartform(Window).RedToggleBitmap.Free;
  TStartform(Window).PurpleToggleBitmap.Free;
  TStartform(Window).PinkToggleBitmap.Free;
  TStartform(Window).CyanToggleBitmap.Free;
  TStartform(Window).BlueToggleBitmap.Free;
  TStartform(Window).GreenToggleBitmap.Free;
  TStartform(Window).YellowToggleSelectedBitmap.Free;
  TStartform(Window).OrangeToggleSelectedBitmap.Free;
  TStartform(Window).RedToggleSelectedBitmap.Free;
  TStartform(Window).PurpleToggleSelectedBitmap.Free;
  TStartform(Window).PinkToggleSelectedBitmap.Free;
  TStartform(Window).CyanToggleSelectedBitmap.Free;
  TStartform(Window).BlueToggleSelectedBitmap.Free;
  TStartform(Window).GreenToggleSelectedBitmap.Free;
end;

{ ADDRESS: ENGLISH 0x000b4ea3 }
{ ADDRESS: MAIN 0x000b3cfd }
procedure TStartform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF ENGLISH}
  if ssLeft in Shift then
    if UIBASE.HandleSliderMouseDown(X, Y, Bild, TerrainPresetColumnSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, TerrainPresetRowSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, OpponentCountSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, EconomyLevelSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, RiverCountSlider) or
      StartGameButton.HandleMouseDown(X, Y, Bild) or
      AuxiliaryButton.HandleMouseDown(X, Y, Bild) or
      ScenarioModeButton.HandleMouseDown(X, Y, Bild) or
      LoadGameButton.HandleMouseDown(X, Y, Bild) or
      ExitButton.HandleMouseDown(X, Y, Bild) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Mode2Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Mode0Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Mode1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, YellowToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, OrangeToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, RedToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, PurpleToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, PinkToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, CyanToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, BlueToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, GreenToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario2Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario3Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario4Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario5Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario6Toggle) or
{$IFDEF HD_WIN32}
      ((not MAP.GermanRetailMedia) and
       (UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario8Toggle) or
{$ELSE}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario8Toggle) or
{$ENDIF}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario9Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario10Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario11Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario12Toggle) or
{$IFDEF HD_WIN32}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario13Toggle))) or
{$ELSE}
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario13Toggle) or
{$ENDIF}
      UIBASE.HandleTextInputPointer(X, Y, Bild, BackgroundBitmap, PlayerNameInput) then
      TControl(@PStartImageView(Bild)^).Refresh;
{$ELSE}
  if ssLeft in Shift then
    if UIBASE.HandleSliderMouseDown(X, Y, Bild, TerrainPresetColumnSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, TerrainPresetRowSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, OpponentCountSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, EconomyLevelSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Bild, RiverCountSlider) or
      StartGameButton.HandleMouseDown(X, Y, Bild) or
      AuxiliaryButton.HandleMouseDown(X, Y, Bild) or
      ScenarioModeButton.HandleMouseDown(X, Y, Bild) or
      LoadGameButton.HandleMouseDown(X, Y, Bild) or
      ExitButton.HandleMouseDown(X, Y, Bild) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Mode2Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Mode0Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Mode1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, YellowToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, OrangeToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, RedToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, PurpleToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, PinkToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, CyanToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, BlueToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, GreenToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario1Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario2Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario3Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario4Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario5Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Bild, Scenario6Toggle) or
      UIBASE.HandleTextInputPointer(X, Y, Bild, BackgroundBitmap, PlayerNameInput) then
      TControl(@PStartImageView(Bild)^).Refresh;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b53b3 }
{ ADDRESS: MAIN 0x000b412f }
procedure TStartform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [ssLeft] then
    if UIBASE.HandleSliderMouseMove(X, Y, Bild, TerrainPresetColumnSlider) or
      UIBASE.HandleSliderMouseMove(X, Y, Bild, TerrainPresetRowSlider) or
      UIBASE.HandleSliderMouseMove(X, Y, Bild, OpponentCountSlider) or
      UIBASE.HandleSliderMouseMove(X, Y, Bild, RiverCountSlider) or
      UIBASE.HandleSliderMouseMove(X, Y, Bild, EconomyLevelSlider) then
      TControl(@PStartImageView(Bild)^).Refresh;
end;

{ ADDRESS: ENGLISH 0x000b547f }
{ ADDRESS: MAIN 0x000b41fb }
procedure TStartform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if UIBASE.HandleSliderMouseUp(X, Y, Bild, TerrainPresetColumnSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Bild, TerrainPresetRowSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Bild, OpponentCountSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Bild, EconomyLevelSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Bild, RiverCountSlider) or
    StartGameButton.HandleMouseUp(X, Y, Bild) or
    AuxiliaryButton.HandleMouseUp(X, Y, Bild) or
    ScenarioModeButton.HandleMouseUp(X, Y, Bild) or
    LoadGameButton.HandleMouseUp(X, Y, Bild) or
    ExitButton.HandleMouseUp(X, Y, Bild) then
    TControl(@PStartImageView(Bild)^).Refresh;
end;

{ ADDRESS: ENGLISH 0x000b5605 }
{ ADDRESS: MAIN 0x000b4381 }
procedure TStartform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = [ssAlt]) and (Key = 115) then { Alt+F4; WinTypes is not in scope here }
  begin
    Key := 255;
    {$IFDEF ENGLISH}GAMELOAD{$ELSE}GFX{$ENDIF}.ReleaseGameResources;
    Application.Terminate;
  end
  else if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), Bild, BackgroundBitmap, PlayerNameInput) then
    TControl(@PStartImageView(Bild)^).Refresh;
end;
end.
