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
  TThing412F = packed record
    Pad: array[0..0] of Byte;
  end;
  PThing412F = ^TThing412F;
  TItem412F = packed record
    B: Byte;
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

  TThing23 = class(TObject)
    procedure Slot0; virtual;
    procedure Slot1; virtual;
    procedure Slot2; virtual;
    procedure Slot3; virtual;
    procedure Slot4; virtual;
    procedure Slot5; virtual;
    procedure Slot6; virtual;
    procedure Slot7; virtual;
    procedure Slot8; virtual;
    procedure Slot9; virtual;
    procedure Slot10; virtual;
    procedure Slot11; virtual;
    procedure Slot12; virtual;
  end;
  TS1E8 = packed record
      P0: array[0..35] of Byte;
      W24: LongInt;
      W28: Word;
      W2A: Word;
      W2C: LongInt;
  end;
  TS226 = packed record
      P0: array[0..35] of Byte;
      W24: LongInt;
      W28: Word;
      W2A: Word;
      W2C: LongInt;
  end;
  TS264 = packed record
      P0: array[0..35] of Byte;
      W24: LongInt;
      W28: Word;
      W2A: Word;
      W2C: LongInt;
  end;
  TS3577 = packed record
      P0: array[0..35] of Byte;
      W24: LongInt;
      W28: Word;
      W2A: Word;
      W2C: LongInt;
  end;
  TS2A2 = packed record
      P0: array[0..35] of Byte;
      W24: LongInt;
      W28: Word;
      W2A: Word;
      W2C: LongInt;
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
    S1E8: TS1E8;
    P218: array[0..13] of Byte;
    S226: TS226;
    P256: array[0..13] of Byte;
    S264: TS264;
    P294: array[0..13] of Byte;
    S2A2: TS2A2;
    P2D2: array[0..13] of Byte;
    F2E0: Pointer;
    P2E4: array[0..273] of Byte;
    F3F6: Pointer;
    P3FA: array[0..15] of Byte;
    F40A: Pointer;
    P40E: array[0..253] of Byte;
    F50C: Pointer;
    P510: array[0..273] of Byte;
    F622: Pointer;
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
    F1F91: Pointer;
    P1F95: array[0..266] of Byte;
    F20A0: Byte;
    P20A1: array[0..9] of Byte;
    F20AB: Pointer;
    P20AF: array[0..266] of Byte;
    F21BA: Byte;
    P21BB: array[0..9] of Byte;
    F21C5: Pointer;
    P21C9: array[0..266] of Byte;
    F22D4: Byte;
    P22D5: array[0..9] of Byte;
    F22DF: Pointer;
    P22E3: array[0..266] of Byte;
    F23EE: Byte;
    P23EF: array[0..7] of Byte;
    F23F7: Pointer;
    P23FB: array[0..275] of Byte;
    F250F: Pointer;
    P2513: array[0..275] of Byte;
    F2627: Pointer;
    P262B: array[0..275] of Byte;
    F273F: Pointer;
    P2743: array[0..275] of Byte;
    F2857: Pointer;
    P285B: array[0..275] of Byte;
    F296F: Pointer;
    P2973: array[0..275] of Byte;
    F2A87: Pointer;
    P2A8B: array[0..275] of Byte;
    F2B9F: Pointer;
    P2BA3: array[0..6] of Byte;
    F2BAA: Pointer;
    P2BAE: array[0..255] of Byte;
    F2CAE: Pointer;
    P2CB2: array[0..266] of Byte;
    F2DBD: Byte;
    P2DBE: array[0..9] of Byte;
    F2DC8: Pointer;
    P2DCC: array[0..277] of Byte;
    F2EE2: Pointer;
    P2EE6: array[0..277] of Byte;
    F2FFC: Pointer;
    P3000: array[0..277] of Byte;
    F3116: Pointer;
    P311A: array[0..277] of Byte;
    F3230: Pointer;
    P3234: array[0..277] of Byte;
    Scenario8Toggle: array[0..281]of Byte;
    Scenario9Toggle: array[0..281]of Byte;
    Scenario10Toggle: array[0..281]of Byte;
    Scenario11Toggle: array[0..281]of Byte;
    Scenario12Toggle: array[0..281]of Byte;
    Scenario13Toggle: array[0..281]of Byte;
    F334A: Pointer;
    P334E: array[0..273] of Byte;
    BackgroundBitmap: TBitmap;
    F3464: Pointer;
    P3468: array[0..270] of Byte;
    S3577: TS3577;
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
    S1E8: TS1E8;
    P218: array[0..13] of Byte;
    S226: TS226;
    P256: array[0..13] of Byte;
    S264: TS264;
    P294: array[0..13] of Byte;
    S2A2: TS2A2;
    P2D2: array[0..13] of Byte;
    F2E0: Pointer;
    P2E4: array[0..273] of Byte;
    F3F6: Pointer;
    P3FA: array[0..15] of Byte;
    F40A: Pointer;
    P40E: array[0..253] of Byte;
    F50C: Pointer;
    P510: array[0..273] of Byte;
    F622: Pointer;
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
    F1F91: Pointer;
    P1F95: array[0..266] of Byte;
    F20A0: Byte;
    P20A1: array[0..9] of Byte;
    F20AB: Pointer;
    P20AF: array[0..266] of Byte;
    F21BA: Byte;
    P21BB: array[0..9] of Byte;
    F21C5: Pointer;
    P21C9: array[0..266] of Byte;
    F22D4: Byte;
    P22D5: array[0..9] of Byte;
    F22DF: Pointer;
    P22E3: array[0..266] of Byte;
    F23EE: Byte;
    P23EF: array[0..7] of Byte;
    F23F7: Pointer;
    P23FB: array[0..275] of Byte;
    F250F: Pointer;
    P2513: array[0..275] of Byte;
    F2627: Pointer;
    P262B: array[0..275] of Byte;
    F273F: Pointer;
    P2743: array[0..275] of Byte;
    F2857: Pointer;
    P285B: array[0..275] of Byte;
    F296F: Pointer;
    P2973: array[0..275] of Byte;
    F2A87: Pointer;
    P2A8B: array[0..275] of Byte;
    F2B9F: Pointer;
    P2BA3: array[0..6] of Byte;
    F2BAA: Pointer;
    P2BAE: array[0..255] of Byte;
    F2CAE: Pointer;
    P2CB2: array[0..266] of Byte;
    F2DBD: Byte;
    P2DBE: array[0..9] of Byte;
    F2DC8: Pointer;
    P2DCC: array[0..277] of Byte;
    F2EE2: Pointer;
    P2EE6: array[0..277] of Byte;
    F2FFC: Pointer;
    P3000: array[0..277] of Byte;
    F3116: Pointer;
    P311A: array[0..277] of Byte;
    F3230: Pointer;
    P3234: array[0..277] of Byte;
    F334A: Pointer;
    P334E: array[0..273] of Byte;
    BackgroundBitmap: TBitmap;
    F3464: Pointer;
    P3468: array[0..270] of Byte;
    S3577: TS3577;
  end;
{$ENDIF}
{$IFDEF ENGLISH}
  TStartModeControlsView = record
    Pad0: array[0..379] of Byte;
    F17C: Pointer;
    Pad180: array[0..111] of Byte;
    H1E8: TStartControlDispatchView;
    Pad1F3: array[0..50] of Byte;
    H226: TStartControlDispatchView;
    Pad231: array[0..50] of Byte;
    H264: TStartControlDispatchView;
    Pad26F: array[0..50] of Byte;
    H2A2: TStartControlDispatchView;
    Pad2AD: array[0..50] of Byte;
    H2E0: TStartControlDispatchView;
    Pad2EB: array[0..266] of Byte;
    H3F6: TStartControlDispatchView;
    Pad401: array[0..8] of Byte;
    F40A: Byte;
    Pad40B: array[0..256] of Byte;
    H50C: TStartControlDispatchView;
    Pad517: array[0..266] of Byte;
    H622: TStartControlDispatchView;
    Pad62D: array[0..266] of Byte;
    H738: TStartControlDispatchView;
    Pad743: array[0..259] of Byte;
    H847: TStartControlDispatchView;
    Pad852: array[0..1343] of Byte;
    HD92: TStartControlDispatchView;
    PadD9D: array[0..259] of Byte;
    HEA1: TStartControlDispatchView;
    PadEAC: array[0..259] of Byte;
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
    H1F91: TStartControlDispatchView;
    Pad1F9C: array[0..270] of Byte;
    H20AB: TStartControlDispatchView;
    Pad20B6: array[0..270] of Byte;
    H21C5: TStartControlDispatchView;
    Pad21D0: array[0..270] of Byte;
    H22DF: TStartControlDispatchView;
    Pad22EA: array[0..268] of Byte;
    H23F7: TStartControlDispatchView;
    Pad2402: array[0..268] of Byte;
    H250F: TStartControlDispatchView;
    Pad251A: array[0..268] of Byte;
    H2627: TStartControlDispatchView;
    Pad2632: array[0..268] of Byte;
    H273F: TStartControlDispatchView;
    Pad274A: array[0..268] of Byte;
    H2857: TStartControlDispatchView;
    Pad2862: array[0..268] of Byte;
    H296F: TStartControlDispatchView;
    Pad297A: array[0..268] of Byte;
    H2A87: TStartControlDispatchView;
    Pad2A92: array[0..268] of Byte;
    H2B9F: TStartControlDispatchView;
    Pad2BAA: array[0..259] of Byte;
    H2CAE: TStartControlDispatchView;
    Pad2CB9: array[0..270] of Byte;
    H2DC8: TStartControlDispatchView;
    Pad2DD3: array[0..270] of Byte;
    H2EE2: TStartControlDispatchView;
    Pad2EED: array[0..270] of Byte;
    H2FFC: TStartControlDispatchView;
    Pad3007: array[0..270] of Byte;
    H3116: TStartControlDispatchView;
    Pad3121: array[0..270] of Byte;
    H3230: TStartControlDispatchView;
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
    H3464: TStartControlDispatchView;
    Pad346F: array[0..263] of Byte;
    H3577: TStartControlDispatchView;
  end;
{$ELSE}
  TStartModeControlsView = record
    Pad0: array[0..379] of Byte;
    F17C: Pointer;
    Pad180: array[0..103] of Byte;
    H1E8: TStartControlDispatchView;
    Pad1F3: array[0..50] of Byte;
    H226: TStartControlDispatchView;
    Pad231: array[0..50] of Byte;
    H264: TStartControlDispatchView;
    Pad26F: array[0..50] of Byte;
    H2A2: TStartControlDispatchView;
    Pad2AD: array[0..50] of Byte;
    H2E0: TStartControlDispatchView;
    Pad2EB: array[0..266] of Byte;
    H3F6: TStartControlDispatchView;
    Pad401: array[0..8] of Byte;
    F40A: Byte;
    Pad40B: array[0..256] of Byte;
    H50C: TStartControlDispatchView;
    Pad517: array[0..266] of Byte;
    H622: TStartControlDispatchView;
    Pad62D: array[0..266] of Byte;
    H738: TStartControlDispatchView;
    Pad743: array[0..259] of Byte;
    H847: TStartControlDispatchView;
    Pad852: array[0..1343] of Byte;
    HD92: TStartControlDispatchView;
    PadD9D: array[0..259] of Byte;
    HEA1: TStartControlDispatchView;
    PadEAC: array[0..259] of Byte;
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
    H1F91: TStartControlDispatchView;
    Pad1F9C: array[0..270] of Byte;
    H20AB: TStartControlDispatchView;
    Pad20B6: array[0..270] of Byte;
    H21C5: TStartControlDispatchView;
    Pad21D0: array[0..270] of Byte;
    H22DF: TStartControlDispatchView;
    Pad22EA: array[0..268] of Byte;
    H23F7: TStartControlDispatchView;
    Pad2402: array[0..268] of Byte;
    H250F: TStartControlDispatchView;
    Pad251A: array[0..268] of Byte;
    H2627: TStartControlDispatchView;
    Pad2632: array[0..268] of Byte;
    H273F: TStartControlDispatchView;
    Pad274A: array[0..268] of Byte;
    H2857: TStartControlDispatchView;
    Pad2862: array[0..268] of Byte;
    H296F: TStartControlDispatchView;
    Pad297A: array[0..268] of Byte;
    H2A87: TStartControlDispatchView;
    Pad2A92: array[0..268] of Byte;
    H2B9F: TStartControlDispatchView;
    Pad2BAA: array[0..259] of Byte;
    H2CAE: TStartControlDispatchView;
    Pad2CB9: array[0..270] of Byte;
    H2DC8: TStartControlDispatchView;
    Pad2DD3: array[0..270] of Byte;
    H2EE2: TStartControlDispatchView;
    Pad2EED: array[0..270] of Byte;
    H2FFC: TStartControlDispatchView;
    Pad3007: array[0..270] of Byte;
    H3116: TStartControlDispatchView;
    Pad3121: array[0..270] of Byte;
    H3230: TStartControlDispatchView;
    Pad323B: array[0..548] of Byte;
    BackgroundBitmap: TBitmap;
    H3464: TStartControlDispatchView;
    Pad346F: array[0..263] of Byte;
    H3577: TStartControlDispatchView;
  end;
{$ENDIF}
  PStartModeControlsView = ^TStartModeControlsView;
  PPtr02 = ^Pointer;
  PStartWindowStateView = ^TStartWindowStateView;
  PWord11 = ^Word;
  TPlayerColorOrder = array[0..8] of Byte;
  PPlayerColorOrder = ^TPlayerColorOrder;
procedure Proc11_19DF(A0, A1, A2, A3: Word);
procedure Proc11_1A29(A0, A1, A2, A3: Word);
procedure ShowStartWindow(var Window: TStartModeControlsView);
procedure LoadStartWindowText(P: PStartWindowTextView);
procedure InitializeStartWindow(var Window: TStartWindowStateView);
procedure ReleaseStartWindowBitmaps(P: PStartWindowStateView);
procedure Proc11_412F(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc11_41FB(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc11_4381(A0, A1, A2, A3, A4, A5, A6: Word);
function Far535A(A0: Byte; A1: Pointer): TThing23;
procedure Far15CD(A0, A1: Pointer);
procedure Far2a2B(A0, A1, A2, A3, A4, A5, A6: Word; A7: Pointer);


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
    Item1E8: TItem412F;
    Pad1E9: array[0..60] of Byte;
    Item226: TItem412F;
    Pad227: array[0..60] of Byte;
    Item264: TItem412F;
    Pad265: array[0..60] of Byte;
    Item2A2: TItem412F;
    Pad2A3: array[0..60] of Byte;
    Host2E0: TStartControlDispatchView;
    Pad2EB: array[0..266] of Byte;
    Host3F6: TStartControlDispatchView;
    Pad401: array[0..266] of Byte;
    Host50C: TStartControlDispatchView;
    Pad517: array[0..266] of Byte;
    Host622: TStartControlDispatchView;
    Pad62D: array[0..6499] of Byte;
    Item1F91: TItem412F;
    Pad1F92: array[0..280] of Byte;
    Item20AB: TItem412F;
    Pad20AC: array[0..280] of Byte;
    Item21C5: TItem412F;
    Pad21C6: array[0..280] of Byte;
    Item22DF: TItem412F;
    Pad22E0: array[0..278] of Byte;
    Item23F7: TItem412F;
    Pad23F8: array[0..278] of Byte;
    Item250F: TItem412F;
    Pad2510: array[0..278] of Byte;
    Item2627: TItem412F;
    Pad2628: array[0..278] of Byte;
    Item273F: TItem412F;
    Pad2740: array[0..278] of Byte;
    Item2857: TItem412F;
    Pad2858: array[0..278] of Byte;
    Item296F: TItem412F;
    Pad2970: array[0..278] of Byte;
    Item2A87: TItem412F;
    Pad2A88: array[0..549] of Byte;
    Item2CAE: TItem412F;
    Pad2CAF: array[0..280] of Byte;
    Item2DC8: TItem412F;
    Pad2DC9: array[0..280] of Byte;
    Item2EE2: TItem412F;
    Pad2EE3: array[0..280] of Byte;
    Item2FFC: TItem412F;
    Pad2FFD: array[0..280] of Byte;
    Item3116: TItem412F;
    Pad3117: array[0..280] of Byte;
    Item3230: TItem412F;
    Pad3231: array[0..280] of Byte;
{$IFDEF ENGLISH}
    ItemScenario8:TItem412F;
    PadItemScenario8:array[0..280]of Byte;
    ItemScenario9:TItem412F;
    PadItemScenario9:array[0..280]of Byte;
    ItemScenario10:TItem412F;
    PadItemScenario10:array[0..280]of Byte;
    ItemScenario11:TItem412F;
    PadItemScenario11:array[0..280]of Byte;
    ItemScenario12:TItem412F;
    PadItemScenario12:array[0..280]of Byte;
    ItemScenario13:TItem412F;
    PadItemScenario13:array[0..280]of Byte;
{$ENDIF}
    Host334A: TStartControlDispatchView;
    Pad3355: array[0..266] of Byte;
    Item3460: TItem412F;
    Pad3461: array[0..2] of Byte;
    Item3464: TItem412F;
    Pad3465: array[0..273] of Byte;
    Item3577: TItem412F;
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

uses GFX, INFOBOXU, KOMPASS, LADEN, MAP;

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

function Far535A(A0: Byte; A1: Pointer): TThing23;
begin
end;

procedure Far15CD(A0, A1: Pointer);
begin
end;

procedure TThing23.Slot0;
begin
end;

procedure TThing23.Slot1;
begin
end;

procedure TThing23.Slot2;
begin
end;

procedure TThing23.Slot3;
begin
end;

procedure TThing23.Slot4;
begin
end;

procedure TThing23.Slot5;
begin
end;

procedure TThing23.Slot6;
begin
end;

procedure TThing23.Slot7;
begin
end;

procedure TThing23.Slot8;
begin
end;

procedure TThing23.Slot9;
begin
end;

procedure TThing23.Slot10;
begin
end;

procedure TThing23.Slot11;
begin
end;

procedure TThing23.Slot12;
begin
end;

procedure Far2a2B(A0, A1, A2, A3, A4, A5, A6: Word; A7: Pointer);
begin
end;

{ ADDRESS: MAIN 0x000b014d }
procedure TStartTerrainSetting1Slider.Activate;
begin
  DATEN.G008E := Word(Value);
end;

{ ADDRESS: MAIN 0x000b015e }
procedure TStartTerrainSetting2Slider.Activate;
begin
  DATEN.G0090 := Word(Value);
end;

{ ADDRESS: MAIN 0x000b016f }
procedure TStartOpponentCountSlider.Activate;
begin
 DATEN.Data1400[120]:=Byte(Value);
 DATEN.Data1400[121]:=DATEN.Data1400[120]+1;
 PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.HEA1.RestoreBackground(
  PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.F17C,
  @PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.BackgroundBitmap);
 PString11(@PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.PadEAC)^:=IntToStr(DATEN.Data1400[120]);
 PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.HEA1.Draw(PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.F17C);
end;

{ ADDRESS: MAIN 0x000b01f8 }
procedure TStartTerrainIterationsSlider.Activate;
begin
  DATEN.G0092 := Word(Value);
end;

{ ADDRESS: MAIN 0x000b0209 }
procedure TStartEconomyLevelSlider.Activate;
begin
  PWord11(@DATEN.Data0000_008C)^ := Word(Value);
end;

{ ADDRESS: MAIN 0x000b021a }
procedure TStartGameButton.Activate;
begin
 PString11(@DATEN.Buf0102)^:=PString11(@PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.Pad346F[6])^;
 PString11(@DATEN.Data0A00[2])^:=PString11(@PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^.Pad346F[6])^;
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
    HEA1.Disable(F17C, @BackgroundBitmap);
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
    H1F91.Disable(F17C, @BackgroundBitmap);
    H20AB.Disable(F17C, @BackgroundBitmap);
    H21C5.Disable(F17C, @BackgroundBitmap);
    H1E8.Disable(F17C, @BackgroundBitmap);
    H226.Disable(F17C, @BackgroundBitmap);
    H264.Disable(F17C, @BackgroundBitmap);
    H2A2.Disable(F17C, @BackgroundBitmap);
    PString11(@F40A)^ := PString11(@MAP.StartScenarioModeCaption)^;
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PString11(@MAP.UpgradeDirectoryPath)^ + 'startsz1.bmp');
    TImage(F17C).Canvas.Draw(0, 0, BackgroundBitmap);
    H2B9F.Enable(F17C);
    H2CAE.Enable(F17C);
    H2DC8.Enable(F17C);
    H2EE2.Enable(F17C);
    H2FFC.Enable(F17C);
    H3116.Enable(F17C);
    H3230.Enable(F17C);
    HScenario8.Enable(F17C);
    HScenario9.Enable(F17C);
    HScenario10.Enable(F17C);
    HScenario11.Enable(F17C);
    HScenario12.Enable(F17C);
    HScenario13.Enable(F17C);
  end else begin
    MAP.StartScenarioModeActive := 0;
    DATEN.G006E := 0;
    H2B9F.Disable(F17C, @BackgroundBitmap);
    H2CAE.Disable(F17C, @BackgroundBitmap);
    H2DC8.Disable(F17C, @BackgroundBitmap);
    H2EE2.Disable(F17C, @BackgroundBitmap);
    H2FFC.Disable(F17C, @BackgroundBitmap);
    H3116.Disable(F17C, @BackgroundBitmap);
    H3230.Disable(F17C, @BackgroundBitmap);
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
    HEA1.Enable(F17C);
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
    H1F91.Enable(F17C);
    H20AB.Enable(F17C);
    H21C5.Enable(F17C);
    H1E8.Enable(F17C);
    H226.Enable(F17C);
    H264.Enable(F17C);
    H2A2.Enable(F17C);
    PString11(@F40A)^ := PString11(@MAP.StartNormalModeCaption)^;
  end;
    H2E0.Draw(F17C);
    H3F6.Draw(F17C);
    H50C.Draw(F17C);
    H622.Draw(F17C);
    H738.Draw(F17C);
    H847.Draw(F17C);
    H1A46.Draw(F17C);
    H1B55.Draw(F17C);
    H3464.Draw(F17C);
    H3577.Draw(F17C);
    H1C64.Draw(F17C);
    H1D73.Draw(F17C);
    H1E82.Draw(F17C);
    H22DF.Draw(F17C);
    H23F7.Draw(F17C);
    H250F.Draw(F17C);
    H2627.Draw(F17C);
    H273F.Draw(F17C);
    H2857.Draw(F17C);
    H296F.Draw(F17C);
    H2A87.Draw(F17C);
  end;
{$ELSE}
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do
  begin
    if MAP.StartScenarioModeActive = 0 then begin
    MAP.StartScenarioModeActive := 1;
    DATEN.G006E := 1;
    HD92.Disable(F17C, @BackgroundBitmap);
    HEA1.Disable(F17C, @BackgroundBitmap);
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
    H1F91.Disable(F17C, @BackgroundBitmap);
    H20AB.Disable(F17C, @BackgroundBitmap);
    H21C5.Disable(F17C, @BackgroundBitmap);
    H1E8.Disable(F17C, @BackgroundBitmap);
    H226.Disable(F17C, @BackgroundBitmap);
    H264.Disable(F17C, @BackgroundBitmap);
    H2A2.Disable(F17C, @BackgroundBitmap);
    PString11(@F40A)^ := PString11(@MAP.StartScenarioModeCaption)^;
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'startsze.bmp');
    TImage(F17C).Canvas.Draw(0, 0, BackgroundBitmap);
    H2B9F.Enable(F17C);
    H2CAE.Enable(F17C);
    H2DC8.Enable(F17C);
    H2EE2.Enable(F17C);
    H2FFC.Enable(F17C);
    H3116.Enable(F17C);
    H3230.Enable(F17C);
  end else begin
    MAP.StartScenarioModeActive := 0;
    DATEN.G006E := 0;
    H2B9F.Disable(F17C, @BackgroundBitmap);
    H2CAE.Disable(F17C, @BackgroundBitmap);
    H2DC8.Disable(F17C, @BackgroundBitmap);
    H2EE2.Disable(F17C, @BackgroundBitmap);
    H2FFC.Disable(F17C, @BackgroundBitmap);
    H3116.Disable(F17C, @BackgroundBitmap);
    H3230.Disable(F17C, @BackgroundBitmap);
    BackgroundBitmap.Free;
    BackgroundBitmap := TBitmap.Create;
    BackgroundBitmap.LoadFromFile(PString11(@MAP.G4F98)^ + 'start1.bmp');
    TImage(F17C).Canvas.Draw(0, 0, BackgroundBitmap);
    HD92.Enable(F17C);
    HEA1.Enable(F17C);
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
    H1F91.Enable(F17C);
    H20AB.Enable(F17C);
    H21C5.Enable(F17C);
    H1E8.Enable(F17C);
    H226.Enable(F17C);
    H264.Enable(F17C);
    H2A2.Enable(F17C);
    PString11(@F40A)^ := PString11(@MAP.StartNormalModeCaption)^;
  end;
    H2E0.Draw(F17C);
    H3F6.Draw(F17C);
    H50C.Draw(F17C);
    H622.Draw(F17C);
    H738.Draw(F17C);
    H847.Draw(F17C);
    H1A46.Draw(F17C);
    H1B55.Draw(F17C);
    H3464.Draw(F17C);
    H3577.Draw(F17C);
    H1C64.Draw(F17C);
    H1D73.Draw(F17C);
    H1E82.Draw(F17C);
    H22DF.Draw(F17C);
    H23F7.Draw(F17C);
    H250F.Draw(F17C);
    H2627.Draw(F17C);
    H273F.Draw(F17C);
    H2857.Draw(F17C);
    H296F.Draw(F17C);
    H2A87.Draw(F17C);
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
  GFX.ReleaseGameResources;
  Application.Terminate;
end;

{ ADDRESS: MAIN 0x000b0cdd }
procedure TStartMode0Toggle.Activate;
begin
  DATEN.G008A := 0;
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F21C5)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F20AB)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0d23 }
procedure TStartMode1Toggle.Activate;
begin
  DATEN.G008A := 1;
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F1F91)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F20AB)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0d6a }
procedure TStartMode2Toggle.Activate;
begin
  DATEN.G008A := 2;
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F21C5)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F1F91)^.ClearSelection(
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
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F23F7)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F250F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2627)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F273F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2857)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F296F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2A87)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0ec4 }
procedure TStartOrangeToggle.Activate;
begin
  SelectStartColor(2);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F22DF)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F250F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2627)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F273F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2857)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F296F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2A87)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0f9b }
procedure TStartRedToggle.Activate;
begin
  SelectStartColor(3);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F22DF)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F23F7)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2627)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F273F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2857)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F296F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2A87)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1072 }
procedure TStartPurpleToggle.Activate;
begin
  SelectStartColor(4);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F22DF)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F23F7)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F250F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F273F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2857)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F296F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2A87)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1149 }
procedure TStartPinkToggle.Activate;
begin
  SelectStartColor(5);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F22DF)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F23F7)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F250F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2627)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2857)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F296F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2A87)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1220 }
procedure TStartCyanToggle.Activate;
begin
  SelectStartColor(6);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F22DF)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F23F7)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F250F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2627)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F273F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F296F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2A87)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b12f7 }
procedure TStartBlueToggle.Activate;
begin
  SelectStartColor(7);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F22DF)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F23F7)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F250F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2627)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F273F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2857)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2A87)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b13ce }
procedure TStartGreenToggle.Activate;
begin
  SelectStartColor(8);
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F22DF)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F23F7)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F250F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2627)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F273F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F2857)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
  SEG24.PBitmapToggle(@PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F296F)^.ClearSelection(
    Pointer(PStartWindowStateView(PPtr02(@MAP.StartFormPtr)^)^.F17C));
end;

{ ADDRESS: ENGLISH 0x000b1613 }
{ ADDRESS: MAIN 0x000b14a5 }
procedure TStartScenario1Toggle.Activate;
begin
{$IFDEF ENGLISH}
  DATEN.G006E := 1;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[0])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 1;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[0])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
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
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[1])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 2;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[1])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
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
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[2])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 3;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[2])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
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
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[3])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 4;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[3])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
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
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[4])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 5;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[4])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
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
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[5])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
{$ELSE}
  DATEN.G006E := 6;
  with PStartModeControlsView(PPtr02(@MAP.StartFormPtr)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[5])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
{$ENDIF}
end;
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000b1ead }
procedure TStartScenario8Toggle.Activate;
begin
  DATEN.G006E := 8;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[6])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b201c }
procedure TStartScenario9Toggle.Activate;
begin
  DATEN.G006E := 9;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[7])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b218b }
procedure TStartScenario10Toggle.Activate;
begin
  DATEN.G006E := 10;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[8])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b22fa }
procedure TStartScenario11Toggle.Activate;
begin
  DATEN.G006E := 11;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[9])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b2469 }
procedure TStartScenario12Toggle.Activate;
begin
  DATEN.G006E := 12;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario13)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[10])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
end;

{ ADDRESS: ENGLISH 0x000b25d8 }
procedure TStartScenario13Toggle.Activate;
begin
  DATEN.G006E := 13;
  with PStartModeControlsView(MAP.StartFormPtr)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario9)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario10)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario11)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@HScenario12)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.StartScenarioDescriptions[11])^;
    H2B9F.RestoreBackground(F17C, @BackgroundBitmap);
    H2B9F.Draw(F17C);
  end;
end;
{$ENDIF}

procedure Proc11_19DF;
begin
end;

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

procedure Proc11_1A29;
begin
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
 Window.H1E8.Enable(Window.F17C);
 Window.H226.Enable(Window.F17C);
 Window.H264.Enable(Window.F17C);
 Window.H2A2.Enable(Window.F17C);
 Window.H2E0.Enable(Window.F17C);
 Window.H3577.Enable(Window.F17C);
 Window.H1C64.Enable(Window.F17C);
 Window.H1D73.Enable(Window.F17C);
 Window.H1E82.Enable(Window.F17C);
 Window.H3F6.Enable(Window.F17C);
 Window.H50C.Enable(Window.F17C);
 Window.H622.Enable(Window.F17C);
 Window.H738.Enable(Window.F17C);
 Window.H847.Enable(Window.F17C);
 Window.H1A46.Enable(Window.F17C);
 Window.H1B55.Enable(Window.F17C);
 Window.HD92.Enable(Window.F17C);
 Window.HEA1.Enable(Window.F17C);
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
 Window.H1F91.Enable(Window.F17C);
 Window.H20AB.Enable(Window.F17C);
 Window.H21C5.Enable(Window.F17C);
 Window.H3464.Enable(Window.F17C);
 Window.H22DF.Enable(Window.F17C);
 Window.H23F7.Enable(Window.F17C);
 Window.H250F.Enable(Window.F17C);
 Window.H2627.Enable(Window.F17C);
 Window.H273F.Enable(Window.F17C);
 Window.H2857.Enable(Window.F17C);
 Window.H296F.Enable(Window.F17C);
 Window.H2A87.Enable(Window.F17C);
 TImage(Window.F17C).Refresh;
 TForm(PPtr02(@MAP.StartFormPtr)^).Show;
end;

{ ADDRESS: ENGLISH 0x000b2c38 }
{ ADDRESS: MAIN 0x000b1ed0 }
procedure LoadStartWindowText(P: PStartWindowTextView);
var F: Text; S: string;
begin
  {$I-}
  Assign(F, PString11(@MAP.AuktionTxt)^ + 'Start.txt');
  Reset(F);
  ReadLn(F, S);
  P^.S0743 := S;
  ReadLn(F, S);
  P^.S0852 := S;
  ReadLn(F, S);
  P^.StartGameButtonText := S;
  ReadLn(F, S);
  P^.S1A51 := S;
  ReadLn(F, S);
  P^.S0D9D := S;
  ReadLn(F, S);
  P^.S1942 := S;
  ReadLn(F, S);
  P^.Mode0ToggleText := S;
  ReadLn(F, S);
  P^.Mode1ToggleText := S;
  ReadLn(F, S);
  P^.Mode2ToggleText := S;
  ReadLn(F, S);
  P^.S0FBB := S;
  ReadLn(F, S);
  P^.S10CA := S;
  ReadLn(F, S);
  P^.S11D9 := S;
  ReadLn(F, S);
  P^.S12E8 := S;
  ReadLn(F, S);
  P^.S13F7 := S;
  ReadLn(F, S);
  P^.S1506 := S;
  ReadLn(F, S);
  P^.S1615 := S;
  ReadLn(F, S);
  P^.S1724 := S;
  ReadLn(F, S);
  P^.S1833 := S;
  ReadLn(F, S);
  P^.S1B60 := S;
  ReadLn(F, S);
  ReadLn(F, S);
  P^.AuxiliaryButtonText := S;
  ReadLn(F, S);
  P^.LoadGameButtonText := S;
  ReadLn(F, S);
  ReadLn(F, S);
  PString11(@MAP.StartNormalModeCaption)^ := S;
  ReadLn(F, S);
  P^.S1C6F := S;
  ReadLn(F, S);
  P^.S1D7E := S;
  ReadLn(F, S);
  P^.S1E8D := S;
  Close(F);
{$IFDEF ENGLISH}
  Assign(F, PString11(@MAP.UpgradeDirectoryPath)^ + 'szenario.txt');
{$ELSE}
  Assign(F, PString11(@MAP.AuktionTxt)^ + 'szenario.txt');
{$ENDIF}
  Reset(F);
  ReadLn(F, S);
  P^.Scenario1ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[0])^ := S;
  ReadLn(F, S);
  P^.Scenario2ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[1])^ := S;
  ReadLn(F, S);
  P^.Scenario3ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[2])^ := S;
  ReadLn(F, S);
  P^.Scenario4ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[3])^ := S;
  ReadLn(F, S);
  P^.Scenario5ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[4])^ := S;
  ReadLn(F, S);
  P^.Scenario6ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[5])^ := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioModeCaption)^ := S;
{$IFDEF ENGLISH}
  ReadLn(F, S);
  P^.Scenario8ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[6])^ := S;
  ReadLn(F, S);
  P^.Scenario9ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[7])^ := S;
  ReadLn(F, S);
  P^.Scenario10ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[8])^ := S;
  ReadLn(F, S);
  P^.Scenario11ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[9])^ := S;
  ReadLn(F, S);
  P^.Scenario12ToggleText := S;
  ReadLn(F, S);
  PString11(@MAP.StartScenarioDescriptions[10])^ := S;
  ReadLn(F, S);
  P^.Scenario13ToggleText := S;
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
  PNativeStartEconomyLevelSlider(@Window.S3577)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $C2, $60, $10);
  PNativeStartTerrainIterationsSlider(@Window.S2A2)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $118, $60, $10);
  PNativeStartTerrainSetting2Slider(@Window.S226)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $104, $60, $10);
  PNativeStartTerrainSetting1Slider(@Window.S1E8)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $F0, $60, $10);
  PNativeStartOpponentCountSlider(@Window.S264)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $DC, $60, $10);
  PNativeStartGameButton(@Window.F2E0)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $152, $132, $90, $16);
  PNativeStartScenarioModeButton(@Window.F3F6)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $12, $132, $90, $16);
  PNativeStartLoadButton(@Window.F50C)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $B2, $132, $90, $16);
  PNativeStartExitButton(@Window.F622)^.Initialize(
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
  PNativeStartMode0Toggle(@Window.F1F91)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $76, $10);
  PNativeStartMode2Toggle(@Window.F20AB)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $118, $76, $10);
  PNativeStartMode1Toggle(@Window.F21C5)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $104, $76, $10);
  DATEN.PNativeStartTextInput(@Window.F3464)^.Initialize(
    $C, PString11(@DATEN.Data0A00[2])^, 9, $B, $4A, $AE, $9C, $10);
  PNativeStartYellowToggle(@Window.F22DF)^.Initialize(
    @Window.YellowToggleBitmap, @Window.YellowToggleSelectedBitmap, '', 0, 9, $4A, $C2, $10, $10);
  PNativeStartOrangeToggle(@Window.F23F7)^.Initialize(
    @Window.OrangeToggleBitmap, @Window.OrangeToggleSelectedBitmap, '', 0, 9, $5E, $C2, $10, $10);
  PNativeStartRedToggle(@Window.F250F)^.Initialize(
    @Window.RedToggleBitmap, @Window.RedToggleSelectedBitmap, '', 0, 9, $72, $C2, $10, $10);
  PNativeStartPurpleToggle(@Window.F2627)^.Initialize(
    @Window.PurpleToggleBitmap, @Window.PurpleToggleSelectedBitmap, '', 0, 9, $86, $C2, $10, $10);
  PNativeStartPinkToggle(@Window.F273F)^.Initialize(
    @Window.PinkToggleBitmap, @Window.PinkToggleSelectedBitmap, '', 0, 9, $9A, $C2, $10, $10);
  PNativeStartCyanToggle(@Window.F2857)^.Initialize(
    @Window.CyanToggleBitmap, @Window.CyanToggleSelectedBitmap, '', 0, 9, $AE, $C2, $10, $10);
  PNativeStartBlueToggle(@Window.F296F)^.Initialize(
    @Window.BlueToggleBitmap, @Window.BlueToggleSelectedBitmap, '', 0, 9, $C2, $C2, $10, $10);
  PNativeStartGreenToggle(@Window.F2A87)^.Initialize(
    @Window.GreenToggleBitmap, @Window.GreenToggleSelectedBitmap, '', 0, 9, $D6, $C2, $10, $10);
  DATEN.PNativeTextLabel(@Window.F2B9F)^.Initialize('', 1, $A, $10, 269, $1D4, 30);
  PNativeStartScenario1Toggle(@Window.F2CAE)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    5, 219, 111, 13);
  PNativeStartScenario2Toggle(@Window.F2DC8)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    5, 236, 111, 13);
  PNativeStartScenario3Toggle(@Window.F2EE2)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    5, 253, 111, 13);
  PNativeStartScenario4Toggle(@Window.F2FFC)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    119, 219, 129, 13);
  PNativeStartScenario5Toggle(@Window.F3116)^.Initialize(
    @Window.ScenarioToggleBitmap, @Window.ScenarioToggleSelectedBitmap, '', 0, 9, $A,
    119, 236, 129, 13);
  PNativeStartScenario6Toggle(@Window.F3230)^.Initialize(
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
  PNativeStartAuxiliaryButton(@Window.F334A)^.Initialize(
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
  with PStartSlider(@Window.S3577)^ do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := PWord11(@DATEN.Data0000_008C)^;
  end;
  with PStartSlider(@Window.S2A2)^ do
  begin
    Minimum := 0;
    Maximum := 10;
    Value := DATEN.G0092;
  end;
  with PStartSlider(@Window.S226)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.G0090;
  end;
  with PStartSlider(@Window.S1E8)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.G008E;
  end;
  with PStartSlider(@Window.S264)^ do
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
  PNativeStartEconomyLevelSlider(@Window.S3577)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $C2, $60, $10);
  PNativeStartTerrainIterationsSlider(@Window.S2A2)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $118, $60, $10);
  PNativeStartTerrainSetting2Slider(@Window.S226)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $104, $60, $10);
  PNativeStartTerrainSetting1Slider(@Window.S1E8)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $F0, $60, $10);
  PNativeStartOpponentCountSlider(@Window.S264)^.Initialize(
    @Window.SliderDecreaseBitmap, @Window.SliderIncreaseBitmap,
    @Window.SliderDecreasePressedBitmap, @Window.SliderIncreasePressedBitmap,
    @Window.SliderThumbBitmap, @Window.SliderTrackBitmap, $142, $DC, $60, $10);
  PNativeStartGameButton(@Window.F2E0)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $152, $132, $90, $16);
  PNativeStartScenarioModeButton(@Window.F3F6)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $12, $132, $90, $16);
  PNativeStartLoadButton(@Window.F50C)^.Initialize(
    @Window.ButtonBitmap, @Window.ButtonPressedBitmap, '', 9, $B2, $132, $90, $16);
  PNativeStartExitButton(@Window.F622)^.Initialize(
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
  PNativeStartMode0Toggle(@Window.F1F91)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $76, $10);
  PNativeStartMode2Toggle(@Window.F20AB)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $118, $76, $10);
  PNativeStartMode1Toggle(@Window.F21C5)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $104, $76, $10);
  DATEN.PNativeStartTextInput(@Window.F3464)^.Initialize(
    $C, PString11(@DATEN.Data0A00[2])^, 9, $B, $4A, $AE, $9C, $10);
  PNativeStartYellowToggle(@Window.F22DF)^.Initialize(
    @Window.YellowToggleBitmap, @Window.YellowToggleSelectedBitmap, '', 0, 9, $4A, $C2, $10, $10);
  PNativeStartOrangeToggle(@Window.F23F7)^.Initialize(
    @Window.OrangeToggleBitmap, @Window.OrangeToggleSelectedBitmap, '', 0, 9, $5E, $C2, $10, $10);
  PNativeStartRedToggle(@Window.F250F)^.Initialize(
    @Window.RedToggleBitmap, @Window.RedToggleSelectedBitmap, '', 0, 9, $72, $C2, $10, $10);
  PNativeStartPurpleToggle(@Window.F2627)^.Initialize(
    @Window.PurpleToggleBitmap, @Window.PurpleToggleSelectedBitmap, '', 0, 9, $86, $C2, $10, $10);
  PNativeStartPinkToggle(@Window.F273F)^.Initialize(
    @Window.PinkToggleBitmap, @Window.PinkToggleSelectedBitmap, '', 0, 9, $9A, $C2, $10, $10);
  PNativeStartCyanToggle(@Window.F2857)^.Initialize(
    @Window.CyanToggleBitmap, @Window.CyanToggleSelectedBitmap, '', 0, 9, $AE, $C2, $10, $10);
  PNativeStartBlueToggle(@Window.F296F)^.Initialize(
    @Window.BlueToggleBitmap, @Window.BlueToggleSelectedBitmap, '', 0, 9, $C2, $C2, $10, $10);
  PNativeStartGreenToggle(@Window.F2A87)^.Initialize(
    @Window.GreenToggleBitmap, @Window.GreenToggleSelectedBitmap, '', 0, 9, $D6, $C2, $10, $10);
  DATEN.PNativeTextLabel(@Window.F2B9F)^.Initialize('', 1, $A, $10, $104, $1D4, $25);
  PNativeStartScenario1Toggle(@Window.F2CAE)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $DC, $82, $10);
  PNativeStartScenario2Toggle(@Window.F2DC8)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $12, $F0, $82, $10);
  PNativeStartScenario3Toggle(@Window.F2EE2)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $B3, $DC, $82, $10);
  PNativeStartScenario4Toggle(@Window.F2FFC)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $B3, $F0, $82, $10);
  PNativeStartScenario5Toggle(@Window.F3116)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $153, $DC, $82, $10);
  PNativeStartScenario6Toggle(@Window.F3230)^.Initialize(
    @Window.ModeToggleBitmap, @Window.ModeToggleSelectedBitmap, '', 0, 9, $A, $153, $F0, $82, $10);
  PNativeStartAuxiliaryButton(@Window.F334A)^.Initialize(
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
  with PStartSlider(@Window.S3577)^ do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := PWord11(@DATEN.Data0000_008C)^;
  end;
  with PStartSlider(@Window.S2A2)^ do
  begin
    Minimum := 0;
    Maximum := 10;
    Value := DATEN.G0092;
  end;
  with PStartSlider(@Window.S226)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.G0090;
  end;
  with PStartSlider(@Window.S1E8)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.G008E;
  end;
  with PStartSlider(@Window.S264)^ do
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
procedure ReleaseStartWindowBitmaps(P: PStartWindowStateView);
begin
{$IFDEF ENGLISH}
  P^.BackgroundBitmap.Free;
  P^.SliderDecreaseBitmap.Free;
  P^.SliderIncreaseBitmap.Free;
  P^.SliderDecreasePressedBitmap.Free;
  P^.SliderIncreasePressedBitmap.Free;
  P^.SliderThumbBitmap.Free;
  P^.SliderTrackBitmap.Free;
  P^.ButtonBitmap.Free;
  P^.ButtonPressedBitmap.Free;
  P^.ModeToggleBitmap.Free;
  P^.ModeToggleSelectedBitmap.Free;
  P^.ScenarioToggleBitmap.Free;
  P^.ScenarioToggleSelectedBitmap.Free;
  P^.YellowToggleBitmap.Free;
  P^.OrangeToggleBitmap.Free;
  P^.RedToggleBitmap.Free;
  P^.PurpleToggleBitmap.Free;
  P^.PinkToggleBitmap.Free;
  P^.CyanToggleBitmap.Free;
  P^.BlueToggleBitmap.Free;
  P^.GreenToggleBitmap.Free;
  P^.YellowToggleSelectedBitmap.Free;
  P^.OrangeToggleSelectedBitmap.Free;
  P^.RedToggleSelectedBitmap.Free;
  P^.PurpleToggleSelectedBitmap.Free;
  P^.PinkToggleSelectedBitmap.Free;
  P^.CyanToggleSelectedBitmap.Free;
  P^.BlueToggleSelectedBitmap.Free;
  P^.GreenToggleSelectedBitmap.Free;
{$ELSE}
  P^.BackgroundBitmap.Free;
  P^.SliderDecreaseBitmap.Free;
  P^.SliderIncreaseBitmap.Free;
  P^.SliderDecreasePressedBitmap.Free;
  P^.SliderIncreasePressedBitmap.Free;
  P^.SliderThumbBitmap.Free;
  P^.SliderTrackBitmap.Free;
  P^.ButtonBitmap.Free;
  P^.ButtonPressedBitmap.Free;
  P^.ModeToggleBitmap.Free;
  P^.ModeToggleSelectedBitmap.Free;
  P^.YellowToggleBitmap.Free;
  P^.OrangeToggleBitmap.Free;
  P^.RedToggleBitmap.Free;
  P^.PurpleToggleBitmap.Free;
  P^.PinkToggleBitmap.Free;
  P^.CyanToggleBitmap.Free;
  P^.BlueToggleBitmap.Free;
  P^.GreenToggleBitmap.Free;
  P^.YellowToggleSelectedBitmap.Free;
  P^.OrangeToggleSelectedBitmap.Free;
  P^.RedToggleSelectedBitmap.Free;
  P^.PurpleToggleSelectedBitmap.Free;
  P^.PinkToggleSelectedBitmap.Free;
  P^.CyanToggleSelectedBitmap.Free;
  P^.BlueToggleSelectedBitmap.Free;
  P^.GreenToggleSelectedBitmap.Free;
{$ENDIF}
end;

{ ADDRESS: ENGLISH 0x000b4ea3 }
{ ADDRESS: MAIN 0x000b3cfd }
procedure TStartform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF ENGLISH}
  if ssLeft in Shift then
  if
    SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item226) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item1E8) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item264) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item3577) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item2A2) or
        Host2E0.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host334A.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host3F6.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host50C.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host622.HandleMouseDown(X, Y, PThing412F(Bild)) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item20AB) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item1F91) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item21C5) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild),
        Item22DF) or SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item23F7) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item250F) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild),
        Item2627) or SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item273F) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2857) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild),
        Item296F) or SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2A87) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2CAE) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild),
        Item2DC8) or SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2EE2) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2FFC) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild),
        Item3116) or SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item3230) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), ItemScenario8) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), ItemScenario9) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), ItemScenario10) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), ItemScenario11) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), ItemScenario12) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), ItemScenario13) or
      SEG24.HandleTextInputPointer(X, Y, PThing412F(Bild), Item3460, Item3464)
  then
    TControl(@PThing412F(Bild)^).Refresh;
{$ELSE}
  if ssLeft in Shift then
  if
    SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item226) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item1E8) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item264) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item3577) or
      SEG24.HandleSliderMouseDown(X, Y, PThing412F(Bild), Item2A2) or
      Host2E0.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host334A.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host3F6.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host50C.HandleMouseDown(X, Y, PThing412F(Bild)) or
      Host622.HandleMouseDown(X, Y, PThing412F(Bild)) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item20AB) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item1F91) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item21C5) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item22DF) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item23F7) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item250F) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2627) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item273F) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2857) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item296F) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2A87) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2CAE) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2DC8) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2EE2) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item2FFC) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item3116) or
      SEG24.SelectBitmapToggleAtPoint(X, Y, PThing412F(Bild), Item3230) or
      SEG24.HandleTextInputPointer(X, Y, PThing412F(Bild), Item3460, Item3464)
  then
    TControl(@PThing412F(Bild)^).Refresh;
{$ENDIF}
end;

procedure Proc11_412F;
begin
end;

{ ADDRESS: ENGLISH 0x000b53b3 }
{ ADDRESS: MAIN 0x000b412f }
procedure TStartform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [ssLeft] then
    if SEG24.HandleSliderMouseMove(X, Y, PThing412F(Bild), Item226) or
      SEG24.HandleSliderMouseMove(X, Y, PThing412F(Bild), Item1E8) or
       SEG24.HandleSliderMouseMove(X, Y, PThing412F(Bild), Item264) or
      SEG24.HandleSliderMouseMove(X, Y, PThing412F(Bild), Item2A2) or
       SEG24.HandleSliderMouseMove(X, Y, PThing412F(Bild), Item3577) then
      TControl(@PThing412F(Bild)^).Refresh;
end;

procedure Proc11_41FB;
begin
end;

{ ADDRESS: ENGLISH 0x000b547f }
{ ADDRESS: MAIN 0x000b41fb }
procedure TStartform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if
    SEG24.HandleSliderMouseUp(X, Y, PThing412F(Bild), Item226) or
      SEG24.HandleSliderMouseUp(X, Y, PThing412F(Bild), Item1E8) or
      SEG24.HandleSliderMouseUp(X, Y, PThing412F(Bild), Item264) or
      SEG24.HandleSliderMouseUp(X, Y, PThing412F(Bild), Item3577) or
      SEG24.HandleSliderMouseUp(X, Y, PThing412F(Bild), Item2A2) or
      Host2E0.HandleMouseUp(X, Y, PThing412F(Bild)) or
      Host334A.HandleMouseUp(X, Y, PThing412F(Bild)) or
      Host3F6.HandleMouseUp(X, Y, PThing412F(Bild)) or
      Host50C.HandleMouseUp(X, Y, PThing412F(Bild)) or
      Host622.HandleMouseUp(X, Y, PThing412F(Bild))
  then
    TControl(@PThing412F(Bild)^).Refresh;
end;

procedure Proc11_4381;
begin
end;

{ ADDRESS: ENGLISH 0x000b5605 }
{ ADDRESS: MAIN 0x000b4381 }
procedure TStartform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
begin
  if (Shift = [ssAlt]) and (Key = $73) then begin
    Key := $00FF;
    GFX.ReleaseGameResources;
    Application.Terminate;
  end
  else if SEG24.HandleTextInputKeyDown(Key, Byte(Shift), PThing412F(Bild), Item3460, Item3464) then
    TControl(@PThing412F(Bild)^).Refresh;
end;
end;
end.
