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

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN, SEG24;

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
    Pad0000: array[0..$2FB] of Byte;
    StartGameButtonText: string;
    Pad03F4: array[0..$12B] of Byte;
    LoadGameButtonText: string;
    Pad0620: array[0..$122] of Byte;
    S0743: string;
    Pad0843: array[0..$E] of Byte;
    S0852: string;
    Pad0952: array[0..$44A] of Byte;
    S0D9D: string;
    Pad0E9D: array[0..$11D] of Byte;
    S0FBB: string;
    Pad10BB: array[0..$E] of Byte;
    S10CA: string;
    Pad11CA: array[0..$E] of Byte;
    S11D9: string;
    Pad12D9: array[0..$E] of Byte;
    S12E8: string;
    Pad13E8: array[0..$E] of Byte;
    S13F7: string;
    Pad14F7: array[0..$E] of Byte;
    S1506: string;
    Pad1606: array[0..$E] of Byte;
    S1615: string;
    Pad1715: array[0..$E] of Byte;
    S1724: string;
    Pad1824: array[0..$E] of Byte;
    S1833: string;
    Pad1933: array[0..$E] of Byte;
    S1942: string;
    Pad1A42: array[0..$E] of Byte;
    S1A51: string;
    Pad1B51: array[0..$E] of Byte;
    S1B60: string;
    Pad1C60: array[0..$E] of Byte;
    S1C6F: string;
    Pad1D6F: array[0..$E] of Byte;
    S1D7E: string;
    Pad1E7E: array[0..$E] of Byte;
    S1E8D: string;
    Pad1F8D: array[0..$E] of Byte;
    Mode0ToggleText: string;
    Pad209C: array[0..$19] of Byte;
    Mode2ToggleText: string;
    Pad21B6: array[0..$19] of Byte;
    Mode1ToggleText: string;
    Pad22D0: array[0..$9E8] of Byte;
    Scenario1ToggleText: string;
    Pad2DB9: array[0..$19] of Byte;
    Scenario2ToggleText: string;
    Pad2ED3: array[0..$19] of Byte;
    Scenario3ToggleText: string;
    Pad2FED: array[0..$19] of Byte;
    Scenario4ToggleText: string;
    Pad3107: array[0..$19] of Byte;
    Scenario5ToggleText: string;
    Pad3221: array[0..$19] of Byte;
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
    Pad0000: array[0..$2F3] of Byte;
    StartGameButtonText: string;
    Pad03F4: array[0..$12B] of Byte;
    LoadGameButtonText: string;
    Pad0620: array[0..$122] of Byte;
    S0743: string;
    Pad0843: array[0..$E] of Byte;
    S0852: string;
    Pad0952: array[0..$44A] of Byte;
    S0D9D: string;
    Pad0E9D: array[0..$11D] of Byte;
    S0FBB: string;
    Pad10BB: array[0..$E] of Byte;
    S10CA: string;
    Pad11CA: array[0..$E] of Byte;
    S11D9: string;
    Pad12D9: array[0..$E] of Byte;
    S12E8: string;
    Pad13E8: array[0..$E] of Byte;
    S13F7: string;
    Pad14F7: array[0..$E] of Byte;
    S1506: string;
    Pad1606: array[0..$E] of Byte;
    S1615: string;
    Pad1715: array[0..$E] of Byte;
    S1724: string;
    Pad1824: array[0..$E] of Byte;
    S1833: string;
    Pad1933: array[0..$E] of Byte;
    S1942: string;
    Pad1A42: array[0..$E] of Byte;
    S1A51: string;
    Pad1B51: array[0..$E] of Byte;
    S1B60: string;
    Pad1C60: array[0..$E] of Byte;
    S1C6F: string;
    Pad1D6F: array[0..$E] of Byte;
    S1D7E: string;
    Pad1E7E: array[0..$E] of Byte;
    S1E8D: string;
    Pad1F8D: array[0..$E] of Byte;
    Mode0ToggleText: string;
    Pad209C: array[0..$19] of Byte;
    Mode2ToggleText: string;
    Pad21B6: array[0..$19] of Byte;
    Mode1ToggleText: string;
    Pad22D0: array[0..$9E8] of Byte;
    Scenario1ToggleText: string;
    Pad2DB9: array[0..$19] of Byte;
    Scenario2ToggleText: string;
    Pad2ED3: array[0..$19] of Byte;
    Scenario3ToggleText: string;
    Pad2FED: array[0..$19] of Byte;
    Scenario4ToggleText: string;
    Pad3107: array[0..$19] of Byte;
    Scenario5ToggleText: string;
    Pad3221: array[0..$19] of Byte;
    Scenario6ToggleText: string;
    Pad333B: array[0..$22] of Byte;
    AuxiliaryButtonText: string;
  end;
{$ENDIF}
  PStartWindowTextView = ^TStartWindowTextView;
  PString11 = ^string;
  TSelectionInput11 = packed record
    Pad2C: array[0..$2B] of Byte;
    B2C: Byte;
  end;
  PSelectionInput11 = ^TSelectionInput11;
  TStartBytes11=array[0..$3581]of Byte;
  PStartBytes11=^TStartBytes11;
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
    F0, F1, F2, F3, F4, F5, F6, F7, F8: Byte;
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
    0x6456..0x6459 with Pad645A after it, so no storage changes here:
    +0x184 holds the next Pointer and the second record carries
    Tag at +0x0C. Types only, no allocation. }
  PBackgroundFormView = ^TBackgroundFormView;
  TBackgroundFormView = packed record
    Pad: array[0..387] of Byte;   { 0x000 .. 0x183 }
    StartupTimer: Pointer;              { 0x184 }
    Pad188: array[0..7] of Byte;
    LoadMapFlag: Byte;
    ScenarioModeFlag: Boolean;
  end;
  PTimerTagView = ^TTimerTagView;
  TTimerTagView = packed record
    Pad: array[0..11] of Byte;    { 0x00 .. 0x0B }
    Tag: LongInt;               { 0x0C }
  end;


  TTerrainSetting1SliderView = packed record
      P0: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TTerrainSetting2SliderView = packed record
      P0: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TOpponentCountSliderView = packed record
      P0: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TEconomyLevelSliderView = packed record
      P0: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
  TTerrainIterationsSliderView = packed record
      P0: array[0..35] of Byte;
      Minimum: LongInt;
      MaximumLowWord: Word;
      MaximumHighWord: Word;
      Value: LongInt;
  end;
{$IFDEF ENGLISH}
  TStartWindowStateView = packed record
    P0: array[0..33] of Byte;
    F22: Word;
    F24: Word;
    P26: array[0..341] of Byte;
    F17C: Pointer;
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
    P218: array[0..13] of Byte;
    TerrainSetting2Slider: TTerrainSetting2SliderView;
    P256: array[0..13] of Byte;
    OpponentCountSlider: TOpponentCountSliderView;
    P294: array[0..13] of Byte;
    TerrainIterationsSlider: TTerrainIterationsSliderView;
    P2D2: array[0..13] of Byte;
    StartGameButton: Pointer;
    P2E4: array[0..273] of Byte;
    ScenarioModeButton: Pointer;
    P3FA: array[0..15] of Byte;
    F40A: Pointer;
    P40E: array[0..253] of Byte;
    LoadGameButton: Pointer;
    P510: array[0..273] of Byte;
    ExitButton: Pointer;
    P626: array[0..273] of Byte;
    F738: Pointer;
    P73C: array[0..266] of Byte;
    F847: Pointer;
    P84B: array[0..266] of Byte;
    F956: Pointer;
    P95A: array[0..266] of Byte;
    FA65: Pointer;
    PA69: array[0..266] of Byte;
    FB74: Pointer;
    PB78: array[0..266] of Byte;
    FC83: Pointer;
    PC87: array[0..266] of Byte;
    FD92: Pointer;
    PD96: array[0..266] of Byte;
    FEA1: Pointer;
    PEA5: array[0..266] of Byte;
    FFB0: Pointer;
    PFB4: array[0..266] of Byte;
    F10BF: Pointer;
    P10C3: array[0..266] of Byte;
    F11CE: Pointer;
    P11D2: array[0..266] of Byte;
    F12DD: Pointer;
    P12E1: array[0..266] of Byte;
    F13EC: Pointer;
    P13F0: array[0..266] of Byte;
    F14FB: Pointer;
    P14FF: array[0..266] of Byte;
    F160A: Pointer;
    P160E: array[0..266] of Byte;
    F1719: Pointer;
    P171D: array[0..266] of Byte;
    F1828: Pointer;
    P182C: array[0..266] of Byte;
    F1937: Pointer;
    P193B: array[0..266] of Byte;
    F1A46: Pointer;
    P1A4A: array[0..266] of Byte;
    F1B55: Pointer;
    P1B59: array[0..266] of Byte;
    F1C64: Pointer;
    P1C68: array[0..266] of Byte;
    F1D73: Pointer;
    P1D77: array[0..266] of Byte;
    F1E82: Pointer;
    P1E86: array[0..266] of Byte;
    Mode0Toggle: Pointer;
    P1F95: array[0..266] of Byte;
    F20A0: Byte;
    P20A1: array[0..9] of Byte;
    Mode2Toggle: Pointer;
    P20AF: array[0..266] of Byte;
    F21BA: Byte;
    P21BB: array[0..9] of Byte;
    Mode1Toggle: Pointer;
    P21C9: array[0..266] of Byte;
    F22D4: Byte;
    P22D5: array[0..9] of Byte;
    YellowToggle: Pointer;
    P22E3: array[0..266] of Byte;
    F23EE: Byte;
    P23EF: array[0..7] of Byte;
    OrangeToggle: Pointer;
    P23FB: array[0..275] of Byte;
    RedToggle: Pointer;
    P2513: array[0..275] of Byte;
    PurpleToggle: Pointer;
    P262B: array[0..275] of Byte;
    PinkToggle: Pointer;
    P2743: array[0..275] of Byte;
    CyanToggle: Pointer;
    P285B: array[0..275] of Byte;
    BlueToggle: Pointer;
    P2973: array[0..275] of Byte;
    GreenToggle: Pointer;
    P2A8B: array[0..275] of Byte;
    F2B9F: Pointer;
    P2BA3: array[0..6] of Byte;
    F2BAA: Pointer;
    P2BAE: array[0..255] of Byte;
    Scenario1Toggle: Pointer;
    P2CB2: array[0..266] of Byte;
    F2DBD: Byte;
    P2DBE: array[0..9] of Byte;
    Scenario2Toggle: Pointer;
    P2DCC: array[0..277] of Byte;
    Scenario3Toggle: Pointer;
    P2EE6: array[0..277] of Byte;
    Scenario4Toggle: Pointer;
    P3000: array[0..277] of Byte;
    Scenario5Toggle: Pointer;
    P311A: array[0..277] of Byte;
    Scenario6Toggle: Pointer;
    P3234: array[0..277] of Byte;
    Scenario8Toggle: array[0..281]of Byte;
    Scenario9Toggle: array[0..281]of Byte;
    Scenario10Toggle: array[0..281]of Byte;
    Scenario11Toggle: array[0..281]of Byte;
    Scenario12Toggle: array[0..281]of Byte;
    Scenario13Toggle: array[0..281]of Byte;
    AuxiliaryButton: Pointer;
    P334E: array[0..273] of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: Pointer;
    P3468: array[0..270] of Byte;
    EconomyLevelSlider: TEconomyLevelSliderView;
  end;
{$ELSE}
  TStartWindowStateView = packed record
    P0: array[0..33] of Byte;
    F22: Word;
    F24: Word;
    P26: array[0..341] of Byte;
    F17C: Pointer;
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
    P218: array[0..13] of Byte;
    TerrainSetting2Slider: TTerrainSetting2SliderView;
    P256: array[0..13] of Byte;
    OpponentCountSlider: TOpponentCountSliderView;
    P294: array[0..13] of Byte;
    TerrainIterationsSlider: TTerrainIterationsSliderView;
    P2D2: array[0..13] of Byte;
    StartGameButton: Pointer;
    P2E4: array[0..273] of Byte;
    ScenarioModeButton: Pointer;
    P3FA: array[0..15] of Byte;
    F40A: Pointer;
    P40E: array[0..253] of Byte;
    LoadGameButton: Pointer;
    P510: array[0..273] of Byte;
    ExitButton: Pointer;
    P626: array[0..273] of Byte;
    F738: Pointer;
    P73C: array[0..266] of Byte;
    F847: Pointer;
    P84B: array[0..266] of Byte;
    F956: Pointer;
    P95A: array[0..266] of Byte;
    FA65: Pointer;
    PA69: array[0..266] of Byte;
    FB74: Pointer;
    PB78: array[0..266] of Byte;
    FC83: Pointer;
    PC87: array[0..266] of Byte;
    FD92: Pointer;
    PD96: array[0..266] of Byte;
    FEA1: Pointer;
    PEA5: array[0..266] of Byte;
    FFB0: Pointer;
    PFB4: array[0..266] of Byte;
    F10BF: Pointer;
    P10C3: array[0..266] of Byte;
    F11CE: Pointer;
    P11D2: array[0..266] of Byte;
    F12DD: Pointer;
    P12E1: array[0..266] of Byte;
    F13EC: Pointer;
    P13F0: array[0..266] of Byte;
    F14FB: Pointer;
    P14FF: array[0..266] of Byte;
    F160A: Pointer;
    P160E: array[0..266] of Byte;
    F1719: Pointer;
    P171D: array[0..266] of Byte;
    F1828: Pointer;
    P182C: array[0..266] of Byte;
    F1937: Pointer;
    P193B: array[0..266] of Byte;
    F1A46: Pointer;
    P1A4A: array[0..266] of Byte;
    F1B55: Pointer;
    P1B59: array[0..266] of Byte;
    F1C64: Pointer;
    P1C68: array[0..266] of Byte;
    F1D73: Pointer;
    P1D77: array[0..266] of Byte;
    F1E82: Pointer;
    P1E86: array[0..266] of Byte;
    Mode0Toggle: Pointer;
    P1F95: array[0..266] of Byte;
    F20A0: Byte;
    P20A1: array[0..9] of Byte;
    Mode2Toggle: Pointer;
    P20AF: array[0..266] of Byte;
    F21BA: Byte;
    P21BB: array[0..9] of Byte;
    Mode1Toggle: Pointer;
    P21C9: array[0..266] of Byte;
    F22D4: Byte;
    P22D5: array[0..9] of Byte;
    YellowToggle: Pointer;
    P22E3: array[0..266] of Byte;
    F23EE: Byte;
    P23EF: array[0..7] of Byte;
    OrangeToggle: Pointer;
    P23FB: array[0..275] of Byte;
    RedToggle: Pointer;
    P2513: array[0..275] of Byte;
    PurpleToggle: Pointer;
    P262B: array[0..275] of Byte;
    PinkToggle: Pointer;
    P2743: array[0..275] of Byte;
    CyanToggle: Pointer;
    P285B: array[0..275] of Byte;
    BlueToggle: Pointer;
    P2973: array[0..275] of Byte;
    GreenToggle: Pointer;
    P2A8B: array[0..275] of Byte;
    F2B9F: Pointer;
    P2BA3: array[0..6] of Byte;
    F2BAA: Pointer;
    P2BAE: array[0..255] of Byte;
    Scenario1Toggle: Pointer;
    P2CB2: array[0..266] of Byte;
    F2DBD: Byte;
    P2DBE: array[0..9] of Byte;
    Scenario2Toggle: Pointer;
    P2DCC: array[0..277] of Byte;
    Scenario3Toggle: Pointer;
    P2EE6: array[0..277] of Byte;
    Scenario4Toggle: Pointer;
    P3000: array[0..277] of Byte;
    Scenario5Toggle: Pointer;
    P311A: array[0..277] of Byte;
    Scenario6Toggle: Pointer;
    P3234: array[0..277] of Byte;
    AuxiliaryButton: Pointer;
    P334E: array[0..273] of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: Pointer;
    P3468: array[0..270] of Byte;
    EconomyLevelSlider: TEconomyLevelSliderView;
  end;
{$ENDIF}
{$IFDEF ENGLISH}
  TStartModeControlsView = record
    Pad0: array[0..379] of Byte;
    F17C: Pointer;
    Pad180: array[0..111] of Byte;
    TerrainSetting1Slider: TStartControlDispatchView;
    Pad1F3: array[0..50] of Byte;
    TerrainSetting2Slider: TStartControlDispatchView;
    Pad231: array[0..50] of Byte;
    OpponentCountSlider: TStartControlDispatchView;
    Pad26F: array[0..50] of Byte;
    TerrainIterationsSlider: TStartControlDispatchView;
    Pad2AD: array[0..50] of Byte;
    StartGameButton: TStartControlDispatchView;
    Pad2EB: array[0..266] of Byte;
    ScenarioModeButton: TStartControlDispatchView;
    Pad401: array[0..8] of Byte;
    F40A: Byte;
    Pad40B: array[0..256] of Byte;
    LoadGameButton: TStartControlDispatchView;
    Pad517: array[0..266] of Byte;
    ExitButton: TStartControlDispatchView;
    Pad62D: array[0..266] of Byte;
    H738: TStartControlDispatchView;
    Pad743: array[0..259] of Byte;
    H847: TStartControlDispatchView;
    Pad852: array[0..1343] of Byte;
    HD92: TStartControlDispatchView;
    PadD9D: array[0..259] of Byte;
    OpponentCountLabel: TStartControlDispatchView;
    OpponentCountTextBytes: array[0..259] of Byte;
    HFB0: TStartControlDispatchView;
    PadFBB: array[0..259] of Byte;
    H10BF: TStartControlDispatchView;
    Pad10CA: array[0..259] of Byte;
    H11CE: TStartControlDispatchView;
    Pad11D9: array[0..259] of Byte;
    H12DD: TStartControlDispatchView;
    Pad12E8: array[0..259] of Byte;
    H13EC: TStartControlDispatchView;
    Pad13F7: array[0..259] of Byte;
    H14FB: TStartControlDispatchView;
    Pad1506: array[0..259] of Byte;
    H160A: TStartControlDispatchView;
    Pad1615: array[0..259] of Byte;
    H1719: TStartControlDispatchView;
    Pad1724: array[0..259] of Byte;
    H1828: TStartControlDispatchView;
    Pad1833: array[0..259] of Byte;
    H1937: TStartControlDispatchView;
    Pad1942: array[0..259] of Byte;
    H1A46: TStartControlDispatchView;
    Pad1A51: array[0..259] of Byte;
    H1B55: TStartControlDispatchView;
    Pad1B60: array[0..259] of Byte;
    H1C64: TStartControlDispatchView;
    Pad1C6F: array[0..259] of Byte;
    H1D73: TStartControlDispatchView;
    Pad1D7E: array[0..259] of Byte;
    H1E82: TStartControlDispatchView;
    Pad1E8D: array[0..259] of Byte;
    Mode0Toggle: TStartControlDispatchView;
    Pad1F9C: array[0..270] of Byte;
    Mode2Toggle: TStartControlDispatchView;
    Pad20B6: array[0..270] of Byte;
    Mode1Toggle: TStartControlDispatchView;
    Pad21D0: array[0..270] of Byte;
    YellowToggle: TStartControlDispatchView;
    Pad22EA: array[0..268] of Byte;
    OrangeToggle: TStartControlDispatchView;
    Pad2402: array[0..268] of Byte;
    RedToggle: TStartControlDispatchView;
    Pad251A: array[0..268] of Byte;
    PurpleToggle: TStartControlDispatchView;
    Pad2632: array[0..268] of Byte;
    PinkToggle: TStartControlDispatchView;
    Pad274A: array[0..268] of Byte;
    CyanToggle: TStartControlDispatchView;
    Pad2862: array[0..268] of Byte;
    BlueToggle: TStartControlDispatchView;
    Pad297A: array[0..268] of Byte;
    GreenToggle: TStartControlDispatchView;
    Pad2A92: array[0..268] of Byte;
    ScenarioDescriptionLabel: TStartControlDispatchView;
    ScenarioDescriptionTextBytes: array[0..259] of Byte;
    Scenario1Toggle: TStartControlDispatchView;
    Pad2CB9: array[0..270] of Byte;
    Scenario2Toggle: TStartControlDispatchView;
    Pad2DD3: array[0..270] of Byte;
    Scenario3Toggle: TStartControlDispatchView;
    Pad2EED: array[0..270] of Byte;
    Scenario4Toggle: TStartControlDispatchView;
    Pad3007: array[0..270] of Byte;
    Scenario5Toggle: TStartControlDispatchView;
    Pad3121: array[0..270] of Byte;
    Scenario6Toggle: TStartControlDispatchView;
    Pad323B: array[0..270] of Byte;
    HScenario8: TStartControlDispatchView;
    PadAfterHScenario8:array[0..270]of Byte;
    HScenario9: TStartControlDispatchView;
    PadAfterHScenario9:array[0..270]of Byte;
    HScenario10: TStartControlDispatchView;
    PadAfterHScenario10:array[0..270]of Byte;
    HScenario11: TStartControlDispatchView;
    PadAfterHScenario11:array[0..270]of Byte;
    HScenario12: TStartControlDispatchView;
    PadAfterHScenario12:array[0..270]of Byte;
    HScenario13: TStartControlDispatchView;
    PadAfterHScenario13:array[0..270]of Byte;
    PadAfterScenarioControls:array[0..277]of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: TStartControlDispatchView;
    GameTitleInputBytes: array[0..263] of Byte;
    EconomyLevelSlider: TStartControlDispatchView;
  end;
{$ELSE}
  TStartModeControlsView = record
    Pad0: array[0..379] of Byte;
    F17C: Pointer;
    Pad180: array[0..103] of Byte;
    TerrainSetting1Slider: TStartControlDispatchView;
    Pad1F3: array[0..50] of Byte;
    TerrainSetting2Slider: TStartControlDispatchView;
    Pad231: array[0..50] of Byte;
    OpponentCountSlider: TStartControlDispatchView;
    Pad26F: array[0..50] of Byte;
    TerrainIterationsSlider: TStartControlDispatchView;
    Pad2AD: array[0..50] of Byte;
    StartGameButton: TStartControlDispatchView;
    Pad2EB: array[0..266] of Byte;
    ScenarioModeButton: TStartControlDispatchView;
    Pad401: array[0..8] of Byte;
    F40A: Byte;
    Pad40B: array[0..256] of Byte;
    LoadGameButton: TStartControlDispatchView;
    Pad517: array[0..266] of Byte;
    ExitButton: TStartControlDispatchView;
    Pad62D: array[0..266] of Byte;
    H738: TStartControlDispatchView;
    Pad743: array[0..259] of Byte;
    H847: TStartControlDispatchView;
    Pad852: array[0..1343] of Byte;
    HD92: TStartControlDispatchView;
    PadD9D: array[0..259] of Byte;
    OpponentCountLabel: TStartControlDispatchView;
    OpponentCountTextBytes: array[0..259] of Byte;
    HFB0: TStartControlDispatchView;
    PadFBB: array[0..259] of Byte;
    H10BF: TStartControlDispatchView;
    Pad10CA: array[0..259] of Byte;
    H11CE: TStartControlDispatchView;
    Pad11D9: array[0..259] of Byte;
    H12DD: TStartControlDispatchView;
    Pad12E8: array[0..259] of Byte;
    H13EC: TStartControlDispatchView;
    Pad13F7: array[0..259] of Byte;
    H14FB: TStartControlDispatchView;
    Pad1506: array[0..259] of Byte;
    H160A: TStartControlDispatchView;
    Pad1615: array[0..259] of Byte;
    H1719: TStartControlDispatchView;
    Pad1724: array[0..259] of Byte;
    H1828: TStartControlDispatchView;
    Pad1833: array[0..259] of Byte;
    H1937: TStartControlDispatchView;
    Pad1942: array[0..259] of Byte;
    H1A46: TStartControlDispatchView;
    Pad1A51: array[0..259] of Byte;
    H1B55: TStartControlDispatchView;
    Pad1B60: array[0..259] of Byte;
    H1C64: TStartControlDispatchView;
    Pad1C6F: array[0..259] of Byte;
    H1D73: TStartControlDispatchView;
    Pad1D7E: array[0..259] of Byte;
    H1E82: TStartControlDispatchView;
    Pad1E8D: array[0..259] of Byte;
    Mode0Toggle: TStartControlDispatchView;
    Pad1F9C: array[0..270] of Byte;
    Mode2Toggle: TStartControlDispatchView;
    Pad20B6: array[0..270] of Byte;
    Mode1Toggle: TStartControlDispatchView;
    Pad21D0: array[0..270] of Byte;
    YellowToggle: TStartControlDispatchView;
    Pad22EA: array[0..268] of Byte;
    OrangeToggle: TStartControlDispatchView;
    Pad2402: array[0..268] of Byte;
    RedToggle: TStartControlDispatchView;
    Pad251A: array[0..268] of Byte;
    PurpleToggle: TStartControlDispatchView;
    Pad2632: array[0..268] of Byte;
    PinkToggle: TStartControlDispatchView;
    Pad274A: array[0..268] of Byte;
    CyanToggle: TStartControlDispatchView;
    Pad2862: array[0..268] of Byte;
    BlueToggle: TStartControlDispatchView;
    Pad297A: array[0..268] of Byte;
    GreenToggle: TStartControlDispatchView;
    Pad2A92: array[0..268] of Byte;
    ScenarioDescriptionLabel: TStartControlDispatchView;
    ScenarioDescriptionTextBytes: array[0..259] of Byte;
    Scenario1Toggle: TStartControlDispatchView;
    Pad2CB9: array[0..270] of Byte;
    Scenario2Toggle: TStartControlDispatchView;
    Pad2DD3: array[0..270] of Byte;
    Scenario3Toggle: TStartControlDispatchView;
    Pad2EED: array[0..270] of Byte;
    Scenario4Toggle: TStartControlDispatchView;
    Pad3007: array[0..270] of Byte;
    Scenario5Toggle: TStartControlDispatchView;
    Pad3121: array[0..270] of Byte;
    Scenario6Toggle: TStartControlDispatchView;
    Pad323B: array[0..548] of Byte;
    BackgroundBitmap: TBitmap;
    GameTitleInput: TStartControlDispatchView;
    GameTitleInputBytes: array[0..263] of Byte;
    EconomyLevelSlider: TStartControlDispatchView;
  end;
{$ENDIF}
  PStartModeControlsView = ^TStartModeControlsView;
  PPtr02 = ^Pointer;
  PStartWindowStateView = ^TStartWindowStateView;
  PWord11 = ^Word;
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
    Pad180: array[0..111] of Byte;
{$ELSE}
    Pad180: array[0..103] of Byte;
{$ENDIF}
    TerrainSetting1Slider: TStartControlAnchor;
    Pad1E9: array[0..60] of Byte;
    TerrainSetting2Slider: TStartControlAnchor;
    Pad227: array[0..60] of Byte;
    OpponentCountSlider: TStartControlAnchor;
    Pad265: array[0..60] of Byte;
    TerrainIterationsSlider: TStartControlAnchor;
    Pad2A3: array[0..60] of Byte;
    StartGameButton: TStartControlDispatchView;
    Pad2EB: array[0..266] of Byte;
    ScenarioModeButton: TStartControlDispatchView;
    Pad401: array[0..266] of Byte;
    LoadGameButton: TStartControlDispatchView;
    Pad517: array[0..266] of Byte;
    ExitButton: TStartControlDispatchView;
    Pad62D: array[0..6499] of Byte;
    Mode0Toggle: TStartControlAnchor;
    Pad1F92: array[0..280] of Byte;
    Mode2Toggle: TStartControlAnchor;
    Pad20AC: array[0..280] of Byte;
    Mode1Toggle: TStartControlAnchor;
    Pad21C6: array[0..280] of Byte;
    YellowToggle: TStartControlAnchor;
    Pad22E0: array[0..278] of Byte;
    OrangeToggle: TStartControlAnchor;
    Pad23F8: array[0..278] of Byte;
    RedToggle: TStartControlAnchor;
    Pad2510: array[0..278] of Byte;
    PurpleToggle: TStartControlAnchor;
    Pad2628: array[0..278] of Byte;
    PinkToggle: TStartControlAnchor;
    Pad2740: array[0..278] of Byte;
    CyanToggle: TStartControlAnchor;
    Pad2858: array[0..278] of Byte;
    BlueToggle: TStartControlAnchor;
    Pad2970: array[0..278] of Byte;
    GreenToggle: TStartControlAnchor;
    Pad2A88: array[0..549] of Byte;
    Scenario1Toggle: TStartControlAnchor;
    Pad2CAF: array[0..280] of Byte;
    Scenario2Toggle: TStartControlAnchor;
    Pad2DC9: array[0..280] of Byte;
    Scenario3Toggle: TStartControlAnchor;
    Pad2EE3: array[0..280] of Byte;
    Scenario4Toggle: TStartControlAnchor;
    Pad2FFD: array[0..280] of Byte;
    Scenario5Toggle: TStartControlAnchor;
    Pad3117: array[0..280] of Byte;
    Scenario6Toggle: TStartControlAnchor;
    Pad3231: array[0..280] of Byte;
{$IFDEF ENGLISH}
    ItemScenario8:TStartControlAnchor;
    PadItemScenario8:array[0..280]of Byte;
    ItemScenario9:TStartControlAnchor;
    PadItemScenario9:array[0..280]of Byte;
    ItemScenario10:TStartControlAnchor;
    PadItemScenario10:array[0..280]of Byte;
    ItemScenario11:TStartControlAnchor;
    PadItemScenario11:array[0..280]of Byte;
    ItemScenario12:TStartControlAnchor;
    PadItemScenario12:array[0..280]of Byte;
    ItemScenario13:TStartControlAnchor;
    PadItemScenario13:array[0..280]of Byte;
{$ENDIF}
    AuxiliaryButton: TStartControlDispatchView;
    Pad3355: array[0..266] of Byte;
    TitleBackdropAnchor: TStartControlAnchor;
    Pad3461: array[0..2] of Byte;
    GameTitleInput: TStartControlAnchor;
    Pad3465: array[0..273] of Byte;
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
 PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.OpponentCountLabel.RestoreBackground(
  PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.F17C,
  @PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.BackgroundBitmap);
 PString11(@PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.OpponentCountTextBytes)^:=IntToStr(DATEN.Data1400[120]);
 PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)
   ^.OpponentCountLabel.Draw(PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.F17C);
end;

{ ADDRESS: MAIN 0x000b01f8 }
procedure TStartTerrainIterationsSlider.Activate;
begin
  DATEN.GeneratedRiverCount := Word(Value);
end;

{ ADDRESS: MAIN 0x000b0209 }
procedure TStartEconomyLevelSlider.Activate;
begin
  PWord11(@DATEN.Data0000_008C)^ := Word(Value);
end;

{ ADDRESS: MAIN 0x000b021a }
procedure TStartGameButton.Activate;
begin
 PString11(@DATEN.Buf0102)^:=PString11(@PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.GameTitleInputBytes[6])^;
 PString11(@DATEN.Data0A00[2])^:=PString11(@PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.GameTitleInputBytes[6])^;
 TForm(PPtr02(@MAP.StartFormPtr)^).Hide;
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
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do
  begin
    if MAP.StartScenarioModeActive = 0 then begin
    MAP.StartScenarioModeActive := 1;
    DATEN.G006E := 1;
    HD92.Disable(F17C, @BackgroundBitmap);
    OpponentCountLabel.Disable(F17C, @BackgroundBitmap);
    HFB0.Disable(F17C, @BackgroundBitmap);
    H10BF.Disable(F17C, @BackgroundBitmap);
    H11CE.Disable(F17C, @BackgroundBitmap);
    H12DD.Disable(F17C, @BackgroundBitmap);
    H13EC.Disable(F17C, @BackgroundBitmap);
    H14FB.Disable(F17C, @BackgroundBitmap);
    H160A.Disable(F17C, @BackgroundBitmap);
    H1719.Disable(F17C, @BackgroundBitmap);
    H1828.Disable(F17C, @BackgroundBitmap);
    H1937.Disable(F17C, @BackgroundBitmap);
    Mode0Toggle.Disable(F17C, @BackgroundBitmap);
    Mode2Toggle.Disable(F17C, @BackgroundBitmap);
    Mode1Toggle.Disable(F17C, @BackgroundBitmap);
    TerrainSetting1Slider.Disable(F17C, @BackgroundBitmap);
    TerrainSetting2Slider.Disable(F17C, @BackgroundBitmap);
    OpponentCountSlider.Disable(F17C, @BackgroundBitmap);
    TerrainIterationsSlider.Disable(F17C, @BackgroundBitmap);
    PString11(@F40A)^ := PString11(@MAP.StartScenarioModeCaption)^;
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PString11(@MAP.UpgradeDirectoryPath)^ + 'startsz1.bmp');
    TImage(F17C).Canvas.Draw(0, 0, BackgroundBitmap);
    ScenarioDescriptionLabel.Enable(F17C);
    Scenario1Toggle.Enable(F17C);
    Scenario2Toggle.Enable(F17C);
    Scenario3Toggle.Enable(F17C);
    Scenario4Toggle.Enable(F17C);
    Scenario5Toggle.Enable(F17C);
    Scenario6Toggle.Enable(F17C);
    HScenario8.Enable(F17C);
    HScenario9.Enable(F17C);
    HScenario10.Enable(F17C);
    HScenario11.Enable(F17C);
    HScenario12.Enable(F17C);
    HScenario13.Enable(F17C);
  end else begin
    MAP.StartScenarioModeActive := 0;
    DATEN.G006E := 0;
    ScenarioDescriptionLabel.Disable(F17C, @BackgroundBitmap);
    Scenario1Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario2Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario3Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario4Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario5Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario6Toggle.Disable(F17C, @BackgroundBitmap);
    HScenario8.Disable(F17C, @BackgroundBitmap);
    HScenario9.Disable(F17C, @BackgroundBitmap);
    HScenario10.Disable(F17C, @BackgroundBitmap);
    HScenario11.Disable(F17C, @BackgroundBitmap);
    HScenario12.Disable(F17C, @BackgroundBitmap);
    HScenario13.Disable(F17C, @BackgroundBitmap);
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'start1.bmp');
    TImage(F17C).Canvas.Draw(0, 0, BackgroundBitmap);
    HD92.Enable(F17C);
    OpponentCountLabel.Enable(F17C);
    HFB0.Enable(F17C);
    H10BF.Enable(F17C);
    H11CE.Enable(F17C);
    H12DD.Enable(F17C);
    H13EC.Enable(F17C);
    H14FB.Enable(F17C);
    H160A.Enable(F17C);
    H1719.Enable(F17C);
    H1828.Enable(F17C);
    H1937.Enable(F17C);
    Mode0Toggle.Enable(F17C);
    Mode2Toggle.Enable(F17C);
    Mode1Toggle.Enable(F17C);
    TerrainSetting1Slider.Enable(F17C);
    TerrainSetting2Slider.Enable(F17C);
    OpponentCountSlider.Enable(F17C);
    TerrainIterationsSlider.Enable(F17C);
    PString11(@F40A)^ := PString11(@MAP.StartNormalModeCaption)^;
  end;
    StartGameButton.Draw(F17C);
    ScenarioModeButton.Draw(F17C);
    LoadGameButton.Draw(F17C);
    ExitButton.Draw(F17C);
    H738.Draw(F17C);
    H847.Draw(F17C);
    H1A46.Draw(F17C);
    H1B55.Draw(F17C);
    GameTitleInput.Draw(F17C);
    EconomyLevelSlider.Draw(F17C);
    H1C64.Draw(F17C);
    H1D73.Draw(F17C);
    H1E82.Draw(F17C);
    YellowToggle.Draw(F17C);
    OrangeToggle.Draw(F17C);
    RedToggle.Draw(F17C);
    PurpleToggle.Draw(F17C);
    PinkToggle.Draw(F17C);
    CyanToggle.Draw(F17C);
    BlueToggle.Draw(F17C);
    GreenToggle.Draw(F17C);
  end;
{$ELSE}
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do
  begin
    if MAP.StartScenarioModeActive = 0 then begin
    MAP.StartScenarioModeActive := 1;
    DATEN.G006E := 1;
    HD92.Disable(F17C, @BackgroundBitmap);
    OpponentCountLabel.Disable(F17C, @BackgroundBitmap);
    HFB0.Disable(F17C, @BackgroundBitmap);
    H10BF.Disable(F17C, @BackgroundBitmap);
    H11CE.Disable(F17C, @BackgroundBitmap);
    H12DD.Disable(F17C, @BackgroundBitmap);
    H13EC.Disable(F17C, @BackgroundBitmap);
    H14FB.Disable(F17C, @BackgroundBitmap);
    H160A.Disable(F17C, @BackgroundBitmap);
    H1719.Disable(F17C, @BackgroundBitmap);
    H1828.Disable(F17C, @BackgroundBitmap);
    H1937.Disable(F17C, @BackgroundBitmap);
    Mode0Toggle.Disable(F17C, @BackgroundBitmap);
    Mode2Toggle.Disable(F17C, @BackgroundBitmap);
    Mode1Toggle.Disable(F17C, @BackgroundBitmap);
    TerrainSetting1Slider.Disable(F17C, @BackgroundBitmap);
    TerrainSetting2Slider.Disable(F17C, @BackgroundBitmap);
    OpponentCountSlider.Disable(F17C, @BackgroundBitmap);
    TerrainIterationsSlider.Disable(F17C, @BackgroundBitmap);
    PString11(@F40A)^ := PString11(@MAP.StartScenarioModeCaption)^;
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'startsze.bmp');
    TImage(F17C).Canvas.Draw(0, 0, BackgroundBitmap);
    ScenarioDescriptionLabel.Enable(F17C);
    Scenario1Toggle.Enable(F17C);
    Scenario2Toggle.Enable(F17C);
    Scenario3Toggle.Enable(F17C);
    Scenario4Toggle.Enable(F17C);
    Scenario5Toggle.Enable(F17C);
    Scenario6Toggle.Enable(F17C);
  end else begin
    MAP.StartScenarioModeActive := 0;
    DATEN.G006E := 0;
    ScenarioDescriptionLabel.Disable(F17C, @BackgroundBitmap);
    Scenario1Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario2Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario3Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario4Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario5Toggle.Disable(F17C, @BackgroundBitmap);
    Scenario6Toggle.Disable(F17C, @BackgroundBitmap);
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'start1.bmp');
    TImage(F17C).Canvas.Draw(0, 0, BackgroundBitmap);
    HD92.Enable(F17C);
    OpponentCountLabel.Enable(F17C);
    HFB0.Enable(F17C);
    H10BF.Enable(F17C);
    H11CE.Enable(F17C);
    H12DD.Enable(F17C);
    H13EC.Enable(F17C);
    H14FB.Enable(F17C);
    H160A.Enable(F17C);
    H1719.Enable(F17C);
    H1828.Enable(F17C);
    H1937.Enable(F17C);
    Mode0Toggle.Enable(F17C);
    Mode2Toggle.Enable(F17C);
    Mode1Toggle.Enable(F17C);
    TerrainSetting1Slider.Enable(F17C);
    TerrainSetting2Slider.Enable(F17C);
    OpponentCountSlider.Enable(F17C);
    TerrainIterationsSlider.Enable(F17C);
    PString11(@F40A)^ := PString11(@MAP.StartNormalModeCaption)^;
  end;
    StartGameButton.Draw(F17C);
    ScenarioModeButton.Draw(F17C);
    LoadGameButton.Draw(F17C);
    ExitButton.Draw(F17C);
    H738.Draw(F17C);
    H847.Draw(F17C);
    H1A46.Draw(F17C);
    H1B55.Draw(F17C);
    GameTitleInput.Draw(F17C);
    EconomyLevelSlider.Draw(F17C);
    H1C64.Draw(F17C);
    H1D73.Draw(F17C);
    H1E82.Draw(F17C);
    YellowToggle.Draw(F17C);
    OrangeToggle.Draw(F17C);
    RedToggle.Draw(F17C);
    PurpleToggle.Draw(F17C);
    PinkToggle.Draw(F17C);
    CyanToggle.Draw(F17C);
    BlueToggle.Draw(F17C);
    GreenToggle.Draw(F17C);
  end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x000b0c7d }
procedure TStartLoadButton.Activate;
begin
 TControl(PPtr02(@MAP.StartFormPtr)^).Enabled:=False;
 MAP.LoadGameFormPtr:=Pointer(TLadenForm.Create(Application));
 TLadenForm(MAP.LoadGameFormPtr).InitializeMapLoader;
end;

{ ADDRESS: MAIN 0x000b0cbb }
procedure TStartExitButton.Activate;
begin
  TForm(PPtr02(@MAP.StartFormPtr)^).Hide;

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
  DATEN.G008A := 0;
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.Mode1Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.Mode2Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0d23 }
procedure TStartMode1Toggle.Activate;
begin
  DATEN.G008A := 1;
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.Mode0Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.Mode2Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0d6a }
procedure TStartMode2Toggle.Activate;
begin
  DATEN.G008A := 2;
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.Mode1Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.Mode0Toggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{$F-}
{ ADDRESS: MAIN 0x000b0db1 }
procedure SelectStartColor(SelectedColor: Byte);
var
  Index: Byte;
begin
  for Index := 2 to 8 do
    if PPlayerColorOrder(@DATEN.Pair0070[3])^[Index] = SelectedColor then begin
      PPlayerColorOrder(@DATEN.Pair0070[3])^[Index] := DATEN.Pair0070[4];
      DATEN.Pair0070[4] := SelectedColor;
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x000b0ded }
procedure TStartYellowToggle.Activate;
begin
  SelectStartColor(1);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0ec4 }
procedure TStartOrangeToggle.Activate;
begin
  SelectStartColor(2);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0f9b }
procedure TStartRedToggle.Activate;
begin
  SelectStartColor(3);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1072 }
procedure TStartPurpleToggle.Activate;
begin
  SelectStartColor(4);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1149 }
procedure TStartPinkToggle.Activate;
begin
  SelectStartColor(5);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1220 }
procedure TStartCyanToggle.Activate;
begin
  SelectStartColor(6);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b12f7 }
procedure TStartBlueToggle.Activate;
begin
  SelectStartColor(7);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.GreenToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b13ce }
procedure TStartGreenToggle.Activate;
begin
  SelectStartColor(8);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.YellowToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.OrangeToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.RedToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PurpleToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.PinkToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.CyanToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.BlueToggle)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: ENGLISH 0x000b1613 }
{ ADDRESS: MAIN 0x000b14a5 }
procedure TStartScenario1Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.G006E := 1;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[0])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 1;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[0])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1782 }
{ ADDRESS: MAIN 0x000b1584 }
procedure TStartScenario2Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.G006E := 2;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[1])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 2;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[1])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b18f1 }
{ ADDRESS: MAIN 0x000b1663 }
procedure TStartScenario3Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.G006E := 3;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[2])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 3;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[2])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1a60 }
{ ADDRESS: MAIN 0x000b1742 }
procedure TStartScenario4Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.G006E := 4;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[3])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 4;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[3])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1bcf }
{ ADDRESS: MAIN 0x000b1821 }
procedure TStartScenario5Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.G006E := 5;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[4])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 5;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[4])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b1d3e }
{ ADDRESS: MAIN 0x000b1900 }
procedure TStartScenario6Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.G006E := 6;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[5])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 6;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[5])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
{$ENDIF}
end;
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000b1ead }
procedure TStartScenario8Toggle.Activate;
begin
  DATEN.G006E := 8;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[6])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b201c }
procedure TStartScenario9Toggle.Activate;
begin
  DATEN.G006E := 9;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[7])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b218b }
procedure TStartScenario10Toggle.Activate;
begin
  DATEN.G006E := 10;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[8])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b22fa }
procedure TStartScenario11Toggle.Activate;
begin
  DATEN.G006E := 11;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[9])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b2469 }
procedure TStartScenario12Toggle.Activate;
begin
  DATEN.G006E := 12;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[10])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b25d8 }
procedure TStartScenario13Toggle.Activate;
begin
  DATEN.G006E := 13;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@Scenario1Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario2Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario3Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario4Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario5Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@Scenario6Toggle)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    PString11(@ScenarioDescriptionTextBytes)^ := PString11(@MAP.StartScenarioDescriptions[11])^;
    ScenarioDescriptionLabel.RestoreBackground(F17C, @BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(F17C);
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
 TForm(@Window).Top:=(Integer(MAP.W54FE)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.W54FC)-TForm(@Window).Width) div 2;
 TImage(Window.F17C).Canvas.Draw(0,0,TBitmap(Window.BackgroundBitmap));
 Window.TerrainSetting1Slider.Enable(Window.F17C);
 Window.TerrainSetting2Slider.Enable(Window.F17C);
 Window.OpponentCountSlider.Enable(Window.F17C);
 Window.TerrainIterationsSlider.Enable(Window.F17C);
 Window.StartGameButton.Enable(Window.F17C);
 Window.EconomyLevelSlider.Enable(Window.F17C);
 Window.H1C64.Enable(Window.F17C);
 Window.H1D73.Enable(Window.F17C);
 Window.H1E82.Enable(Window.F17C);
 Window.ScenarioModeButton.Enable(Window.F17C);
 Window.LoadGameButton.Enable(Window.F17C);
 Window.ExitButton.Enable(Window.F17C);
 Window.H738.Enable(Window.F17C);
 Window.H847.Enable(Window.F17C);
 Window.H1A46.Enable(Window.F17C);
 Window.H1B55.Enable(Window.F17C);
 Window.HD92.Enable(Window.F17C);
 Window.OpponentCountLabel.Enable(Window.F17C);
 Window.HFB0.Enable(Window.F17C);
 Window.H10BF.Enable(Window.F17C);
 Window.H11CE.Enable(Window.F17C);
 Window.H12DD.Enable(Window.F17C);
 Window.H13EC.Enable(Window.F17C);
 Window.H14FB.Enable(Window.F17C);
 Window.H160A.Enable(Window.F17C);
 Window.H1719.Enable(Window.F17C);
 Window.H1828.Enable(Window.F17C);
 Window.H1937.Enable(Window.F17C);
 Window.Mode0Toggle.Enable(Window.F17C);
 Window.Mode2Toggle.Enable(Window.F17C);
 Window.Mode1Toggle.Enable(Window.F17C);
 Window.GameTitleInput.Enable(Window.F17C);
 Window.YellowToggle.Enable(Window.F17C);
 Window.OrangeToggle.Enable(Window.F17C);
 Window.RedToggle.Enable(Window.F17C);
 Window.PurpleToggle.Enable(Window.F17C);
 Window.PinkToggle.Enable(Window.F17C);
 Window.CyanToggle.Enable(Window.F17C);
 Window.BlueToggle.Enable(Window.F17C);
 Window.GreenToggle.Enable(Window.F17C);
 TImage(Window.F17C).Refresh;
 TForm(PPtr02(@MAP.StartFormPtr)^).Show;
end;

{ ADDRESS: ENGLISH 0x000b2c38 }
{ ADDRESS: MAIN 0x000b1ed0 }
procedure LoadStartWindowText(Window: PStartWindowTextView);
var F: Text; S: string;
begin
  {$I-}
  Assign(F, PString11(@MAP.AuktionTxt)^ + 'Start.txt');
  Reset(F);
  ReadLn(F, S);
  Window^.S0743 := S;
  ReadLn(F, S);
  Window^.S0852 := S;
  ReadLn(F, S);
  Window^.StartGameButtonText := S;
  ReadLn(F, S);
  Window^.S1A51 := S;
  ReadLn(F, S);
  Window^.S0D9D := S;
  ReadLn(F, S);
  Window^.S1942 := S;
  ReadLn(F, S);
  Window^.Mode0ToggleText := S;
  ReadLn(F, S);
  Window^.Mode1ToggleText := S;
  ReadLn(F, S);
  Window^.Mode2ToggleText := S;
  ReadLn(F, S);
  Window^.S0FBB := S;
  ReadLn(F, S);
  Window^.S10CA := S;
  ReadLn(F, S);
  Window^.S11D9 := S;
  ReadLn(F, S);
  Window^.S12E8 := S;
  ReadLn(F, S);
  Window^.S13F7 := S;
  ReadLn(F, S);
  Window^.S1506 := S;
  ReadLn(F, S);
  Window^.S1615 := S;
  ReadLn(F, S);
  Window^.S1724 := S;
  ReadLn(F, S);
  Window^.S1833 := S;
  ReadLn(F, S);
  Window^.S1B60 := S;
  ReadLn(F, S);
  ReadLn(F, S);
  Window^.AuxiliaryButtonText := S;
  ReadLn(F, S);
  Window^.LoadGameButtonText := S;
  ReadLn(F, S);
  ReadLn(F, S);
  PString11(@MAP.StartNormalModeCaption)^ := S;
  ReadLn(F, S);
  Window^.S1C6F := S;
  ReadLn(F, S);
  Window^.S1D7E := S;
  ReadLn(F, S);
  Window^.S1E8D := S;
  Close(F);
{$IFDEF ENGLISH}
  Assign(F, PString11(@MAP.UpgradeDirectoryPath)^ + 'szenario.txt');
{$ELSE}
  Assign(F, PString11(@MAP.AuktionTxt)^ + 'szenario.txt');
{$ENDIF}
  Reset(F);
  ReadLn(F, S);
  Window^.Scenario1ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[0])^ := S;
  ReadLn(F, S);
  Window^.Scenario2ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[1])^ := S;
  ReadLn(F, S);
  Window^.Scenario3ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[2])^ := S;
  ReadLn(F, S);
  Window^.Scenario4ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[3])^ := S;
  ReadLn(F, S);
  Window^.Scenario5ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[4])^ := S;
  ReadLn(F, S);
  Window^.Scenario6ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[5])^ := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioModeCaption)^ := S;
{$IFDEF ENGLISH}
  ReadLn(F, S);
  Window^.Scenario8ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[6])^ := S;
  ReadLn(F, S);
  Window^.Scenario9ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[7])^ := S;
  ReadLn(F, S);
  Window^.Scenario10ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[8])^ := S;
  ReadLn(F, S);
  Window^.Scenario11ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[9])^ := S;
  ReadLn(F, S);
  Window^.Scenario12ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[10])^ := S;
  ReadLn(F, S);
  Window^.Scenario13ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[11])^ := S;
{$ENDIF}
  Close(F);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000b378f }
{ ADDRESS: MAIN 0x000b27e6 }
procedure InitializeStartWindow(var Window: TStartWindowStateView);
type
  TStartSlider = SEG24.TBitmapSlider;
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
  Window.BackgroundBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'start1.bmp');
  Window.SliderDecreaseBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrli.bmp');
  Window.SliderIncreaseBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrre.bmp');
  Window.SliderDecreasePressedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrlipr.bmp');
  Window.SliderIncreasePressedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrrepr.bmp');
  Window.SliderThumbBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrolli.bmp');
  Window.SliderTrackBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrpanel.bmp');
  Window.ButtonBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stkn.bmp');
  Window.ButtonPressedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stknpr.bmp');
  Window.ModeToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strakn.bmp');
  Window.ModeToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'straknpr.bmp');
  Window.ScenarioToggleBitmap.LoadFromFile(PString11(@MAP.UpgradeDirectoryPath)^ + 'strakn2.bmp');
  Window.ScenarioToggleSelectedBitmap.LoadFromFile(PString11(@MAP.UpgradeDirectoryPath)^ + 'strakn2p.bmp');
  Window.YellowToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgelb.bmp');
  Window.OrangeToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'storan.bmp');
  Window.RedToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strot.bmp');
  Window.PurpleToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stlila.bmp');
  Window.PinkToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strosa.bmp');
  Window.CyanToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stcyan.bmp');
  Window.BlueToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stblau.bmp');
  Window.GreenToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgrue.bmp');
  Window.YellowToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgelbpr.bmp');
  Window.OrangeToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'storanpr.bmp');
  Window.RedToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strotpr.bmp');
  Window.PurpleToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stlilapr.bmp');
  Window.PinkToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strosapr.bmp');
  Window.CyanToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stcyanpr.bmp');
  Window.BlueToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stblaupr.bmp');
  Window.GreenToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgruepr.bmp');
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
  DATEN.PNativeTextLabel(@Window.F738)^.Initialize('', 1, 1, 0, $3C, $1F4, $10);
  DATEN.PNativeTextLabel(@Window.F847)^.Initialize('', 0, $A, $12, $55, $8C, $10);
  DATEN.PNativeTextLabel(@Window.F956)^.Initialize('Moritz Baer', 0, 9, $AC, $1C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.FA65)^.Initialize('Niels Kokkelink', 0, 9, $AC, $34, $8C, $18);
  DATEN.PNativeTextLabel(@Window.FB74)^.Initialize('Rainer Michael', 0, 9, $AC, $4C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.FC83)^.Initialize('', 1, 9, 0, $68, $1A9, $F);
  DATEN.PNativeTextLabel(@Window.FD92)^.Initialize('', 0, 9, $AA, $DC, $B4, $10);
  DATEN.PNativeTextLabel(@Window.FEA1)^.Initialize(IntToStr(DATEN.Data1400[120]), 1, 9, $130, $DC, $10, $10);
  DATEN.PNativeTextLabel(@Window.FFB0)^.Initialize('', 0, 9, $AA, $F0, $55, $10);
  DATEN.PNativeTextLabel(@Window.F10BF)^.Initialize('', 2, 9, $104, $F0, $34, $10);
  DATEN.PNativeTextLabel(@Window.F11CE)^.Initialize('', 0, 9, $1AC, $F0, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F12DD)^.Initialize('', 0, 9, $AA, $104, $55, $10);
  DATEN.PNativeTextLabel(@Window.F13EC)^.Initialize('', 2, 9, $104, $104, $34, $10);
  DATEN.PNativeTextLabel(@Window.F14FB)^.Initialize('', 0, 9, $1AC, $104, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F160A)^.Initialize('', 0, 9, $AA, $118, $55, $10);
  DATEN.PNativeTextLabel(@Window.F1719)^.Initialize('', 2, 9, $104, $118, $34, $10);
  DATEN.PNativeTextLabel(@Window.F1828)^.Initialize('', 0, 9, $1AC, $118, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F1C64)^.Initialize('', 1, 9, $12C, $AE, $8C, $10);
  DATEN.PNativeTextLabel(@Window.F1D73)^.Initialize('', 2, 9, $104, $C2, $34, $10);
  DATEN.PNativeTextLabel(@Window.F1E82)^.Initialize('', 0, 9, $1AC, $C2, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F1937)^.Initialize('', 0, 9, $12, $DC, $76, $10);
  DATEN.PNativeTextLabel(@Window.F1A46)^.Initialize('', 2, 9, 4, $C2, $41, $10);
  DATEN.PNativeTextLabel(@Window.F1B55)^.Initialize('', 2, 9, 4, $AE, $41, $10);
  PNativeStartMode0Toggle(@Window.Mode0Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $76, $10);
  PNativeStartMode2Toggle(@Window.Mode2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $118, $76, $10);
  PNativeStartMode1Toggle(@Window.Mode1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $104, $76, $10);
  DATEN.PNativeStartTextInput(@Window.GameTitleInput)^.Initialize(
    $C, PString11(@DATEN.Data0A00[2])^, 9, $B, $4A, $AE, $9C, $10);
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
  DATEN.PNativeTextLabel(@Window.F2B9F)^.Initialize('', 1, $A, $10, 269, $1D4, 30);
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
  TControl(Window.F17C).Height := $14E;
  TControl(Window.F17C).Width := $1F4;
  TControl(Window.F17C).Top := 0;
  TControl(Window.F17C).Left := 0;
  TControl(@Window).Top := (Integer(MAP.W54FE) - TControl(@Window).Height) div 2;
  TControl(@Window).Left := (Integer(MAP.W54FC) - TControl(@Window).Width) div 2;
  MAP.StartScenarioModeActive := 0;
  LoadStartWindowText(PStartWindowTextView(@Window));
  PString11(@Window.F40A)^ := PString11(@MAP.StartNormalModeCaption)^;
  with PStartSlider(@Window.EconomyLevelSlider)^ do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := PWord11(@DATEN.Data0000_008C)^;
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
  case DATEN.G008A of
    0: Window.F20A0 := 1;
    1: Window.F22D4 := 1;
    2: Window.F21BA := 1;
  end;
  Window.F23EE := 1;
  Window.F2DBD := 1;
  PString11(@Window.F2BAA)^ := PString11(@MAP.StartScenarioDescriptions[0])^;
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
  Window.BackgroundBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'start1.bmp');
  Window.SliderDecreaseBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrli.bmp');
  Window.SliderIncreaseBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrre.bmp');
  Window.SliderDecreasePressedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrlipr.bmp');
  Window.SliderIncreasePressedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrrepr.bmp');
  Window.SliderThumbBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrolli.bmp');
  Window.SliderTrackBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrpanel.bmp');
  Window.ButtonBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stkn.bmp');
  Window.ButtonPressedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stknpr.bmp');
  Window.ModeToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strakn.bmp');
  Window.ModeToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'straknpr.bmp');
  Window.YellowToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgelb.bmp');
  Window.OrangeToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'storan.bmp');
  Window.RedToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strot.bmp');
  Window.PurpleToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stlila.bmp');
  Window.PinkToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strosa.bmp');
  Window.CyanToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stcyan.bmp');
  Window.BlueToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stblau.bmp');
  Window.GreenToggleBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgrue.bmp');
  Window.YellowToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgelbpr.bmp');
  Window.OrangeToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'storanpr.bmp');
  Window.RedToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strotpr.bmp');
  Window.PurpleToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stlilapr.bmp');
  Window.PinkToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'strosapr.bmp');
  Window.CyanToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stcyanpr.bmp');
  Window.BlueToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stblaupr.bmp');
  Window.GreenToggleSelectedBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgruepr.bmp');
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
  DATEN.PNativeTextLabel(@Window.F738)^.Initialize('', 1, 1, 0, $3C, $1F4, $10);
  DATEN.PNativeTextLabel(@Window.F847)^.Initialize('', 0, $A, $12, $55, $8C, $10);
  DATEN.PNativeTextLabel(@Window.F956)^.Initialize('Moritz Baer', 0, 9, $AC, $1C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.FA65)^.Initialize('Niels Kokkelink', 0, 9, $AC, $34, $8C, $18);
  DATEN.PNativeTextLabel(@Window.FB74)^.Initialize('Rainer Michael', 0, 9, $AC, $4C, $8C, $18);
  DATEN.PNativeTextLabel(@Window.FC83)^.Initialize('', 1, 9, 0, $68, $1A9, $F);
  DATEN.PNativeTextLabel(@Window.FD92)^.Initialize('', 0, 9, $AA, $DC, $B4, $10);
  DATEN.PNativeTextLabel(@Window.FEA1)^.Initialize(IntToStr(DATEN.Data1400[120]), 1, 9, $130, $DC, $10, $10);
  DATEN.PNativeTextLabel(@Window.FFB0)^.Initialize('', 0, 9, $AA, $F0, $55, $10);
  DATEN.PNativeTextLabel(@Window.F10BF)^.Initialize('', 2, 9, $104, $F0, $34, $10);
  DATEN.PNativeTextLabel(@Window.F11CE)^.Initialize('', 0, 9, $1AC, $F0, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F12DD)^.Initialize('', 0, 9, $AA, $104, $55, $10);
  DATEN.PNativeTextLabel(@Window.F13EC)^.Initialize('', 2, 9, $104, $104, $34, $10);
  DATEN.PNativeTextLabel(@Window.F14FB)^.Initialize('', 0, 9, $1AC, $104, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F160A)^.Initialize('', 0, 9, $AA, $118, $55, $10);
  DATEN.PNativeTextLabel(@Window.F1719)^.Initialize('', 2, 9, $104, $118, $34, $10);
  DATEN.PNativeTextLabel(@Window.F1828)^.Initialize('', 0, 9, $1AC, $118, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F1C64)^.Initialize('', 1, 9, $12C, $AE, $8C, $10);
  DATEN.PNativeTextLabel(@Window.F1D73)^.Initialize('', 2, 9, $104, $C2, $34, $10);
  DATEN.PNativeTextLabel(@Window.F1E82)^.Initialize('', 0, 9, $1AC, $C2, $3C, $10);
  DATEN.PNativeTextLabel(@Window.F1937)^.Initialize('', 0, 9, $12, $DC, $76, $10);
  DATEN.PNativeTextLabel(@Window.F1A46)^.Initialize('', 2, 9, 4, $C2, $41, $10);
  DATEN.PNativeTextLabel(@Window.F1B55)^.Initialize('', 2, 9, 4, $AE, $41, $10);
  PNativeStartMode0Toggle(@Window.Mode0Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $76, $10);
  PNativeStartMode2Toggle(@Window.Mode2Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $118, $76, $10);
  PNativeStartMode1Toggle(@Window.Mode1Toggle)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $104, $76, $10);
  DATEN.PNativeStartTextInput(@Window.GameTitleInput)^.Initialize(
    $C, PString11(@DATEN.Data0A00[2])^, 9, $B, $4A, $AE, $9C, $10);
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
  DATEN.PNativeTextLabel(@Window.F2B9F)^.Initialize('', 1, $A, $10, $104, $1D4, $25);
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
  TControl(Window.F17C).Height := $14E;
  TControl(Window.F17C).Width := $1F4;
  TControl(Window.F17C).Top := 0;
  TControl(Window.F17C).Left := 0;
  TControl(@Window).Top := (Integer(MAP.W54FE) - TControl(@Window).Height) div 2;
  TControl(@Window).Left := (Integer(MAP.W54FC) - TControl(@Window).Width) div 2;
  MAP.StartScenarioModeActive := 0;
  LoadStartWindowText(PStartWindowTextView(@Window));
  PString11(@Window.F40A)^ := PString11(@MAP.StartNormalModeCaption)^;
  with PStartSlider(@Window.EconomyLevelSlider)^ do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := PWord11(@DATEN.Data0000_008C)^;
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
  case DATEN.G008A of
    0: Window.F20A0 := 1;
    1: Window.F22D4 := 1;
    2: Window.F21BA := 1;
  end;
  Window.F23EE := 1;
  Window.F2DBD := 1;
  PString11(@Window.F2BAA)^ := PString11(@MAP.StartScenarioDescriptions[0])^;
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
    SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or
      SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild), EconomyLevelSlider) or
      SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
        TerrainIterationsSlider) or
        StartGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      AuxiliaryButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ScenarioModeButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
        LoadGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ExitButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode2Toggle) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode0Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode1Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        YellowToggle) or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), OrangeToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), RedToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        PurpleToggle) or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), PinkToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), CyanToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        BlueToggle) or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), GreenToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario1Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario2Toggle) or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario3Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario4Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario5Toggle) or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario6Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), ItemScenario8) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), ItemScenario9) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), ItemScenario10) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), ItemScenario11) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), ItemScenario12) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), ItemScenario13) or
      SEG24.HandleTextInputPointer(X, Y, PStartImageView(Bild), TitleBackdropAnchor, GameTitleInput)
  then
    TControl(@PStartImageView(Bild)^).Refresh;
{$ELSE}
  if ssLeft in Shift then
  if
    SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild), EconomyLevelSlider) or
      SEG24.HandleSliderMouseDown(X, Y, PStartImageView(Bild),
        TerrainIterationsSlider) or StartGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      AuxiliaryButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ScenarioModeButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
        LoadGameButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      ExitButton.HandleMouseDown(X, Y, PStartImageView(Bild)) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode2Toggle) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode0Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Mode1Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), YellowToggle)
        or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), OrangeToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), RedToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), PurpleToggle)
        or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), PinkToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), CyanToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), BlueToggle) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), GreenToggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario1Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario2Toggle) or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario3Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario4Toggle) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild),
        Scenario5Toggle) or SEG24.SelectBitmapToggleAtPoint(X, Y, PStartImageView(Bild), Scenario6Toggle) or
      SEG24.HandleTextInputPointer(X, Y, PStartImageView(Bild), TitleBackdropAnchor, GameTitleInput)
  then
    TControl(@PStartImageView(Bild)^).Refresh;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b53b3 }
{ ADDRESS: MAIN 0x000b412f }
procedure TStartform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [ssLeft] then
    if SEG24.HandleSliderMouseMove(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      SEG24.HandleSliderMouseMove(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or
       SEG24.HandleSliderMouseMove(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      SEG24.HandleSliderMouseMove(X, Y, PStartImageView(Bild),
         TerrainIterationsSlider) or
       SEG24.HandleSliderMouseMove(X, Y, PStartImageView(Bild), EconomyLevelSlider) then
      TControl(@PStartImageView(Bild)^).Refresh;
end;

{ ADDRESS: ENGLISH 0x000b547f }
{ ADDRESS: MAIN 0x000b41fb }
procedure TStartform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if
    SEG24.HandleSliderMouseUp(X, Y, PStartImageView(Bild), TerrainSetting2Slider) or
      SEG24.HandleSliderMouseUp(X, Y, PStartImageView(Bild),
      TerrainSetting1Slider) or SEG24.HandleSliderMouseUp(X, Y, PStartImageView(Bild), OpponentCountSlider) or
      SEG24.HandleSliderMouseUp(X, Y, PStartImageView(Bild), EconomyLevelSlider) or
      SEG24.HandleSliderMouseUp(X, Y, PStartImageView(Bild),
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
  else if SEG24.HandleTextInputKeyDown(Key, Byte(Shift), PStartImageView(Bild), TitleBackdropAnchor, GameTitleInput) then
    TControl(@PStartImageView(Bild)^).Refresh;
end;
end;
end.
