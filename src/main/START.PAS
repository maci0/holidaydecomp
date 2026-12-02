unit START;
{ Reconstructed scaffold, holiday.exe code segment 11 (17387 bytes).
  This is form unit for TStartform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TStartform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN;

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
  TStartScenario1Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario3Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario4Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario5Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  TStartScenario6Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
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
  TStartText11 = packed record
    Pad0000: array[0..$2F3] of Byte;
    S02F4: string;
    Pad03F4: array[0..$12B] of Byte;
    S0520: string;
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
    S1F9C: string;
    Pad209C: array[0..$19] of Byte;
    S20B6: string;
    Pad21B6: array[0..$19] of Byte;
    S21D0: string;
    Pad22D0: array[0..$9E8] of Byte;
    S2CB9: string;
    Pad2DB9: array[0..$19] of Byte;
    S2DD3: string;
    Pad2ED3: array[0..$19] of Byte;
    S2EED: string;
    Pad2FED: array[0..$19] of Byte;
    S3007: string;
    Pad3107: array[0..$19] of Byte;
    S3121: string;
    Pad3221: array[0..$19] of Byte;
    S323B: string;
    Pad333B: array[0..$22] of Byte;
    S335E: string;
  end;
  PStartText11 = ^TStartText11;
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
  TDispatch = object
    F0, F1, F2, F3, F4, F5, F6, F7, F8: Byte;
    procedure Slot1; virtual;
    procedure Slot2(O: Pointer); virtual;
    { Slot2 and Slot3 arities amended with the lead's nod, 2026-11-01:
      11:0x02cf carries 26 slot2 sites and 21 slot4 sites at the identical
      4-push shape, one Pointer argument read in the two-word memory form
      plus the receiver, and 26 slot3 sites at 6 pushes, two Pointers plus
      the receiver. The Word, Word, Pointer reading does not compile: no
      word-typed lvalue exists at +0x17e while +0x17c is the Pointer field
      that slot4 pushes, the same impossibility that forced the Pointer
      reading on 1C1B. The landed eight touch slots 1, 4, 6, 7 only, so
      they are unaffected; slot1 stays no-argument per 2C72 and slot5
      takes two pointers per native 24:011D. }
    procedure Slot3(O1, O2: Pointer); virtual;
    procedure Slot4(O: Pointer); virtual;
    procedure Slot5(O1, O2: Pointer); virtual;
    function Slot6(X, Y: Word; O: Pointer): Boolean; virtual;
    function Slot7(X, Y: Word; O: Pointer): Boolean; virtual;
  end;
  PDispatch = ^TDispatch;
  { What MAP's P6456 points at: data-globals confirmed P6456 spans
    0x6456..0x6459 with Pad645A after it, so no storage changes here:
    +0x184 holds the next Pointer and the second record carries
    L000C at +0x0C. Types only, no allocation. }
  P6456A = ^T6456A;
  T6456A = packed record
    Pad: array[0..387] of Byte;   { 0x000 .. 0x183 }
    Ptr184: Pointer;              { 0x184 }
    Pad188: array[0..7] of Byte;
    B190: Byte;
    B191: Boolean;
  end;
  P6456B = ^T6456B;
  T6456B = packed record
    Pad: array[0..11] of Byte;    { 0x00 .. 0x0B }
    L000C: LongInt;               { 0x0C }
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
  TRecP = packed record
    P0: array[0..33] of Byte;
    F22: Word;
    F24: Word;
    P26: array[0..341] of Byte;
    F17C: Pointer;
    F180: TBitmap;
    F184: TBitmap;
    F188: TBitmap;
    F18C: TBitmap;
    F190: TBitmap;
    F194: TBitmap;
    F198: TBitmap;
    F19C: TBitmap;
    F1A0: TBitmap;
    F1A4: TBitmap;
    F1A8: TBitmap;
    F1AC: TBitmap;
    F1B0: TBitmap;
    F1B4: TBitmap;
    F1B8: TBitmap;
    F1BC: TBitmap;
    F1C0: TBitmap;
    F1C4: TBitmap;
    F1C8: TBitmap;
    F1CC: TBitmap;
    F1D0: TBitmap;
    F1D4: TBitmap;
    F1D8: TBitmap;
    F1DC: TBitmap;
    F1E0: TBitmap;
    F1E4: TBitmap;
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
    F3460: TBitmap;
    F3464: Pointer;
    P3468: array[0..270] of Byte;
    S3577: TS3577;
  end;
  TStartModeControlsView = record
    Pad0: array[0..379] of Byte;
    F17C: Pointer;
    Pad180: array[0..103] of Byte;
    H1E8: TDispatch;
    Pad1F3: array[0..50] of Byte;
    H226: TDispatch;
    Pad231: array[0..50] of Byte;
    H264: TDispatch;
    Pad26F: array[0..50] of Byte;
    H2A2: TDispatch;
    Pad2AD: array[0..50] of Byte;
    H2E0: TDispatch;
    Pad2EB: array[0..266] of Byte;
    H3F6: TDispatch;
    Pad401: array[0..8] of Byte;
    F40A: Byte;
    Pad40B: array[0..256] of Byte;
    H50C: TDispatch;
    Pad517: array[0..266] of Byte;
    H622: TDispatch;
    Pad62D: array[0..266] of Byte;
    H738: TDispatch;
    Pad743: array[0..259] of Byte;
    H847: TDispatch;
    Pad852: array[0..1343] of Byte;
    HD92: TDispatch;
    PadD9D: array[0..259] of Byte;
    HEA1: TDispatch;
    PadEAC: array[0..259] of Byte;
    HFB0: TDispatch;
    PadFBB: array[0..259] of Byte;
    H10BF: TDispatch;
    Pad10CA: array[0..259] of Byte;
    H11CE: TDispatch;
    Pad11D9: array[0..259] of Byte;
    H12DD: TDispatch;
    Pad12E8: array[0..259] of Byte;
    H13EC: TDispatch;
    Pad13F7: array[0..259] of Byte;
    H14FB: TDispatch;
    Pad1506: array[0..259] of Byte;
    H160A: TDispatch;
    Pad1615: array[0..259] of Byte;
    H1719: TDispatch;
    Pad1724: array[0..259] of Byte;
    H1828: TDispatch;
    Pad1833: array[0..259] of Byte;
    H1937: TDispatch;
    Pad1942: array[0..259] of Byte;
    H1A46: TDispatch;
    Pad1A51: array[0..259] of Byte;
    H1B55: TDispatch;
    Pad1B60: array[0..259] of Byte;
    H1C64: TDispatch;
    Pad1C6F: array[0..259] of Byte;
    H1D73: TDispatch;
    Pad1D7E: array[0..259] of Byte;
    H1E82: TDispatch;
    Pad1E8D: array[0..259] of Byte;
    H1F91: TDispatch;
    Pad1F9C: array[0..270] of Byte;
    H20AB: TDispatch;
    Pad20B6: array[0..270] of Byte;
    H21C5: TDispatch;
    Pad21D0: array[0..270] of Byte;
    H22DF: TDispatch;
    Pad22EA: array[0..268] of Byte;
    H23F7: TDispatch;
    Pad2402: array[0..268] of Byte;
    H250F: TDispatch;
    Pad251A: array[0..268] of Byte;
    H2627: TDispatch;
    Pad2632: array[0..268] of Byte;
    H273F: TDispatch;
    Pad274A: array[0..268] of Byte;
    H2857: TDispatch;
    Pad2862: array[0..268] of Byte;
    H296F: TDispatch;
    Pad297A: array[0..268] of Byte;
    H2A87: TDispatch;
    Pad2A92: array[0..268] of Byte;
    H2B9F: TDispatch;
    Pad2BAA: array[0..259] of Byte;
    H2CAE: TDispatch;
    Pad2CB9: array[0..270] of Byte;
    H2DC8: TDispatch;
    Pad2DD3: array[0..270] of Byte;
    H2EE2: TDispatch;
    Pad2EED: array[0..270] of Byte;
    H2FFC: TDispatch;
    Pad3007: array[0..270] of Byte;
    H3116: TDispatch;
    Pad3121: array[0..270] of Byte;
    H3230: TDispatch;
    Pad323B: array[0..548] of Byte;
    F3460: TBitmap;
    H3464: TDispatch;
    Pad346F: array[0..263] of Byte;
    H3577: TDispatch;
  end;
  PStartModeControlsView = ^TStartModeControlsView;
  PPtr02 = ^Pointer;
  PRecP = ^TRecP;
  PWord11 = ^Word;
  TOrder11 = array[0..8] of Byte;
  POrder11 = ^TOrder11;
procedure Proc11_19DF(A0, A1, A2, A3: Word);
procedure Proc11_1A29(A0, A1, A2, A3: Word);
procedure ShowStartWindow(var Window: TStartModeControlsView);
procedure LoadStartWindowText(P: PStartText11);
procedure InitializeStartWindow(var Window: TRecP);
procedure Proc11_3B61(P: PRecP);
procedure Proc11_3CFD(A0, A1, A2, A3, A4, A5, A6, A7: Word);
function Far13B0(A0, A1: Word; A2: Pointer; var A3): Boolean;
function Far15F7(A0, A1: Word; A2: Pointer; var A3): Boolean;
function FarFE3(A0, A1: Word; A2: Pointer; var A3): Boolean;
function Far666(A0, A1: Word; A2: Pointer; var A3): Boolean;
procedure Far125E(A0: Word; var A1: TThing412F);
procedure Far123D(A0: Word; var A1: TThing412F);
procedure Far22C6(var X: TThing412F);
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
    Pad180: array[0..103] of Byte;
    Item1E8: TItem412F;
    Pad1E9: array[0..60] of Byte;
    Item226: TItem412F;
    Pad227: array[0..60] of Byte;
    Item264: TItem412F;
    Pad265: array[0..60] of Byte;
    Item2A2: TItem412F;
    Pad2A3: array[0..60] of Byte;
    Host2E0: TDispatch;
    Pad2EB: array[0..266] of Byte;
    Host3F6: TDispatch;
    Pad401: array[0..266] of Byte;
    Host50C: TDispatch;
    Pad517: array[0..266] of Byte;
    Host622: TDispatch;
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
    Host334A: TDispatch;
    Pad3355: array[0..266] of Byte;
    Item3460: TItem412F;
    Pad3461: array[0..2] of Byte;
    Item3464: TItem412F;
    Pad3465: array[0..273] of Byte;
    Item3577: TItem412F;
    procedure M56CE;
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

implementation

uses OPTION, GFX, KOMPASS, SEG24, MAP, DataVal;

{ ADDRESS: MAIN 0x000b014d }
procedure TStartTerrainSetting1Slider.Activate;
begin
  DataVal.G008E := Word(Value);
end;

{ ADDRESS: MAIN 0x000b015e }
procedure TStartTerrainSetting2Slider.Activate;
begin
  DataVal.G0090 := Word(Value);
end;

{ ADDRESS: MAIN 0x000b016f }
procedure TStartOpponentCountSlider.Activate;
begin
 DataVal.Data1400[120]:=Byte(Value);
 DataVal.Data1400[121]:=DataVal.Data1400[120]+1;
 PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.HEA1.Slot5(
  PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.F17C,
  @PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.F3460);
 PString11(@PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.PadEAC)^:=IntToStr(DataVal.Data1400[120]);
 PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.HEA1.Slot4(PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.F17C);
end;

{ ADDRESS: MAIN 0x000b01f8 }
procedure TStartTerrainIterationsSlider.Activate;
begin
  DataVal.G0092 := Word(Value);
end;

{ ADDRESS: MAIN 0x000b0209 }
procedure TStartEconomyLevelSlider.Activate;
begin
  PWord11(@DataVal.Data0000_008C)^ := Word(Value);
end;

{ ADDRESS: MAIN 0x000b021a }
procedure TStartGameButton.Activate;
begin
 PString11(@DataVal.Buf0102)^:=PString11(@PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.Pad346F[6])^;
 PString11(@DataVal.Data0A00[2])^:=PString11(@PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^.Pad346F[6])^;
 TForm(PPtr02(@MAP.Pad66CA)^).Hide;
 P6456B(P6456A(MAP.P6456)^.Ptr184)^.L000C:=1000;
 P6456A(MAP.P6456)^.B190:=0;
 P6456A(MAP.P6456)^.B191:=MAP.Pad66CA[2052]=1;
 TTimer(P6456A(MAP.P6456)^.Ptr184).Interval:=1;
 TTimer(P6456A(MAP.P6456)^.Ptr184).Enabled:=True;
end;

{ ADDRESS: MAIN 0x000b02b0 }
procedure TStartAuxiliaryButton.Activate;
begin
end;

{ ADDRESS: MAIN 0x000b02cf }
procedure TStartScenarioModeButton.Activate;
var
  ReservedStackLong: LongInt;
begin
  with PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^ do
  begin
    if MAP.Pad66CA[2052] = 0 then begin
    MAP.Pad66CA[2052] := 1;
    DataVal.G006E := 1;
    HD92.Slot3(F17C, @F3460);
    HEA1.Slot3(F17C, @F3460);
    HFB0.Slot3(F17C, @F3460);
    H10BF.Slot3(F17C, @F3460);
    H11CE.Slot3(F17C, @F3460);
    H12DD.Slot3(F17C, @F3460);
    H13EC.Slot3(F17C, @F3460);
    H14FB.Slot3(F17C, @F3460);
    H160A.Slot3(F17C, @F3460);
    H1719.Slot3(F17C, @F3460);
    H1828.Slot3(F17C, @F3460);
    H1937.Slot3(F17C, @F3460);
    H1F91.Slot3(F17C, @F3460);
    H20AB.Slot3(F17C, @F3460);
    H21C5.Slot3(F17C, @F3460);
    H1E8.Slot3(F17C, @F3460);
    H226.Slot3(F17C, @F3460);
    H264.Slot3(F17C, @F3460);
    H2A2.Slot3(F17C, @F3460);
    PString11(@F40A)^ := PString11(@MAP.Pad66CA[260])^;
    F3460.Free;
    F3460 := TBitmap.Create;
    F3460.LoadFromFile(PString11(@MAP.G4F98)^ + 'startsze.bmp');
    TImage(F17C).Canvas.Draw(0, 0, F3460);
    H2B9F.Slot2(F17C);
    H2CAE.Slot2(F17C);
    H2DC8.Slot2(F17C);
    H2EE2.Slot2(F17C);
    H2FFC.Slot2(F17C);
    H3116.Slot2(F17C);
    H3230.Slot2(F17C);
  end else begin
    MAP.Pad66CA[2052] := 0;
    DataVal.G006E := 0;
    H2B9F.Slot3(F17C, @F3460);
    H2CAE.Slot3(F17C, @F3460);
    H2DC8.Slot3(F17C, @F3460);
    H2EE2.Slot3(F17C, @F3460);
    H2FFC.Slot3(F17C, @F3460);
    H3116.Slot3(F17C, @F3460);
    H3230.Slot3(F17C, @F3460);
    F3460.Free;
    F3460 := TBitmap.Create;
    F3460.LoadFromFile(PString11(@MAP.G4F98)^ + 'start1.bmp');
    TImage(F17C).Canvas.Draw(0, 0, F3460);
    HD92.Slot2(F17C);
    HEA1.Slot2(F17C);
    HFB0.Slot2(F17C);
    H10BF.Slot2(F17C);
    H11CE.Slot2(F17C);
    H12DD.Slot2(F17C);
    H13EC.Slot2(F17C);
    H14FB.Slot2(F17C);
    H160A.Slot2(F17C);
    H1719.Slot2(F17C);
    H1828.Slot2(F17C);
    H1937.Slot2(F17C);
    H1F91.Slot2(F17C);
    H20AB.Slot2(F17C);
    H21C5.Slot2(F17C);
    H1E8.Slot2(F17C);
    H226.Slot2(F17C);
    H264.Slot2(F17C);
    H2A2.Slot2(F17C);
    PString11(@F40A)^ := PString11(@MAP.Pad66CA[4])^;
  end;
    H2E0.Slot4(F17C);
    H3F6.Slot4(F17C);
    H50C.Slot4(F17C);
    H622.Slot4(F17C);
    H738.Slot4(F17C);
    H847.Slot4(F17C);
    H1A46.Slot4(F17C);
    H1B55.Slot4(F17C);
    H3464.Slot4(F17C);
    H3577.Slot4(F17C);
    H1C64.Slot4(F17C);
    H1D73.Slot4(F17C);
    H1E82.Slot4(F17C);
    H22DF.Slot4(F17C);
    H23F7.Slot4(F17C);
    H250F.Slot4(F17C);
    H2627.Slot4(F17C);
    H273F.Slot4(F17C);
    H2857.Slot4(F17C);
    H296F.Slot4(F17C);
    H2A87.Slot4(F17C);
  end;
end;

{ ADDRESS: MAIN 0x000b0c7d }
procedure TStartLoadButton.Activate;
begin
 TControl(PPtr02(@MAP.Pad66CA)^).Enabled:=False;
 MAP.G6ED0:=Pointer(TLadenForm.Create(Application));
 TLadenForm(MAP.G6ED0).InitializeMapLoader;
end;

{ ADDRESS: MAIN 0x000b0cbb }
procedure TStartExitButton.Activate;
begin
  TForm(PPtr02(@MAP.Pad66CA)^).Hide;
  GFX.ReleaseGameResources;
  Application.Terminate;
end;

{ ADDRESS: MAIN 0x000b0cdd }
procedure TStartMode0Toggle.Activate;
begin
  DataVal.G008A := 0;
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F21C5)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F20AB)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0d23 }
procedure TStartMode1Toggle.Activate;
begin
  DataVal.G008A := 1;
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F1F91)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F20AB)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0d6a }
procedure TStartMode2Toggle.Activate;
begin
  DataVal.G008A := 2;
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F21C5)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F1F91)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{$F-}
{ ADDRESS: MAIN 0x000b0db1 }
procedure SelectStartColor(SelectedColor: Byte);
var
  Index: Byte;
begin
  for Index := 2 to 8 do
    if POrder11(@DataVal.Pair0070[3])^[Index] = SelectedColor then begin
      POrder11(@DataVal.Pair0070[3])^[Index] := DataVal.Pair0070[4];
      DataVal.Pair0070[4] := SelectedColor;
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x000b0ded }
procedure TStartYellowToggle.Activate;
begin
  SelectStartColor(1);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F23F7)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F250F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2627)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F273F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2857)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F296F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2A87)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0ec4 }
procedure TStartOrangeToggle.Activate;
begin
  SelectStartColor(2);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F22DF)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F250F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2627)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F273F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2857)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F296F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2A87)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b0f9b }
procedure TStartRedToggle.Activate;
begin
  SelectStartColor(3);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F22DF)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F23F7)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2627)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F273F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2857)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F296F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2A87)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1072 }
procedure TStartPurpleToggle.Activate;
begin
  SelectStartColor(4);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F22DF)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F23F7)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F250F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F273F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2857)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F296F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2A87)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1149 }
procedure TStartPinkToggle.Activate;
begin
  SelectStartColor(5);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F22DF)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F23F7)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F250F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2627)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2857)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F296F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2A87)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b1220 }
procedure TStartCyanToggle.Activate;
begin
  SelectStartColor(6);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F22DF)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F23F7)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F250F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2627)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F273F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F296F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2A87)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b12f7 }
procedure TStartBlueToggle.Activate;
begin
  SelectStartColor(7);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F22DF)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F23F7)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F250F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2627)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F273F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2857)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2A87)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b13ce }
procedure TStartGreenToggle.Activate;
begin
  SelectStartColor(8);
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F22DF)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F23F7)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F250F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2627)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F273F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F2857)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
  SEG24.PBitmapToggle(@PRecP(PPtr02(@MAP.Pad66CA)^)^.F296F)^.ClearSelection(Pointer(PRecP(PPtr02(@MAP.Pad66CA)^)^.F17C));
end;

{ ADDRESS: MAIN 0x000b14a5 }
procedure TStartScenario1Toggle.Activate;
begin
  DataVal.G006E := 1;
  with PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^ do begin
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.Pad66CA[516])^;
    H2B9F.Slot5(F17C, @F3460);
    H2B9F.Slot4(F17C);
  end;
end;

{ ADDRESS: MAIN 0x000b1584 }
procedure TStartScenario2Toggle.Activate;
begin
  DataVal.G006E := 2;
  with PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.Pad66CA[772])^;
    H2B9F.Slot5(F17C, @F3460);
    H2B9F.Slot4(F17C);
  end;
end;

{ ADDRESS: MAIN 0x000b1663 }
procedure TStartScenario3Toggle.Activate;
begin
  DataVal.G006E := 3;
  with PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.Pad66CA[1028])^;
    H2B9F.Slot5(F17C, @F3460);
    H2B9F.Slot4(F17C);
  end;
end;

{ ADDRESS: MAIN 0x000b1742 }
procedure TStartScenario4Toggle.Activate;
begin
  DataVal.G006E := 4;
  with PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.Pad66CA[1284])^;
    H2B9F.Slot5(F17C, @F3460);
    H2B9F.Slot4(F17C);
  end;
end;

{ ADDRESS: MAIN 0x000b1821 }
procedure TStartScenario5Toggle.Activate;
begin
  DataVal.G006E := 5;
  with PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3230)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.Pad66CA[1540])^;
    H2B9F.Slot5(F17C, @F3460);
    H2B9F.Slot4(F17C);
  end;
end;

{ ADDRESS: MAIN 0x000b1900 }
procedure TStartScenario6Toggle.Activate;
begin
  DataVal.G006E := 6;
  with PStartModeControlsView(PPtr02(@MAP.Pad66CA)^)^ do begin
    SEG24.PBitmapToggle(@H2CAE)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2DC8)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2EE2)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H2FFC)^.ClearSelection(Pointer(F17C));
    SEG24.PBitmapToggle(@H3116)^.ClearSelection(Pointer(F17C));
    PString11(@Pad2BAA)^ := PString11(@MAP.Pad66CA[1796])^;
    H2B9F.Slot5(F17C, @F3460);
    H2B9F.Slot4(F17C);
  end;
end;

procedure Proc11_19DF;
begin
end;

procedure Proc11_1A29;
begin
end;

{ ADDRESS: MAIN 0x000b1a30 }
procedure ShowStartWindow(var Window: TStartModeControlsView);
begin
 TForm(@Window).Top:=(Integer(MAP.W54FE)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.W54FC)-TForm(@Window).Width) div 2;
 TImage(Window.F17C).Canvas.Draw(0,0,TBitmap(Window.F3460));
 Window.H1E8.Slot2(Window.F17C);
 Window.H226.Slot2(Window.F17C);
 Window.H264.Slot2(Window.F17C);
 Window.H2A2.Slot2(Window.F17C);
 Window.H2E0.Slot2(Window.F17C);
 Window.H3577.Slot2(Window.F17C);
 Window.H1C64.Slot2(Window.F17C);
 Window.H1D73.Slot2(Window.F17C);
 Window.H1E82.Slot2(Window.F17C);
 Window.H3F6.Slot2(Window.F17C);
 Window.H50C.Slot2(Window.F17C);
 Window.H622.Slot2(Window.F17C);
 Window.H738.Slot2(Window.F17C);
 Window.H847.Slot2(Window.F17C);
 Window.H1A46.Slot2(Window.F17C);
 Window.H1B55.Slot2(Window.F17C);
 Window.HD92.Slot2(Window.F17C);
 Window.HEA1.Slot2(Window.F17C);
 Window.HFB0.Slot2(Window.F17C);
 Window.H10BF.Slot2(Window.F17C);
 Window.H11CE.Slot2(Window.F17C);
 Window.H12DD.Slot2(Window.F17C);
 Window.H13EC.Slot2(Window.F17C);
 Window.H14FB.Slot2(Window.F17C);
 Window.H160A.Slot2(Window.F17C);
 Window.H1719.Slot2(Window.F17C);
 Window.H1828.Slot2(Window.F17C);
 Window.H1937.Slot2(Window.F17C);
 Window.H1F91.Slot2(Window.F17C);
 Window.H20AB.Slot2(Window.F17C);
 Window.H21C5.Slot2(Window.F17C);
 Window.H3464.Slot2(Window.F17C);
 Window.H22DF.Slot2(Window.F17C);
 Window.H23F7.Slot2(Window.F17C);
 Window.H250F.Slot2(Window.F17C);
 Window.H2627.Slot2(Window.F17C);
 Window.H273F.Slot2(Window.F17C);
 Window.H2857.Slot2(Window.F17C);
 Window.H296F.Slot2(Window.F17C);
 Window.H2A87.Slot2(Window.F17C);
 TImage(Window.F17C).Refresh;
 TForm(PPtr02(@MAP.Pad66CA)^).Show;
end;

{ ADDRESS: MAIN 0x000b1ed0 }
procedure LoadStartWindowText(P: PStartText11);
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
  P^.S02F4 := S;
  ReadLn(F, S);
  P^.S1A51 := S;
  ReadLn(F, S);
  P^.S0D9D := S;
  ReadLn(F, S);
  P^.S1942 := S;
  ReadLn(F, S);
  P^.S1F9C := S;
  ReadLn(F, S);
  P^.S21D0 := S;
  ReadLn(F, S);
  P^.S20B6 := S;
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
  P^.S335E := S;
  ReadLn(F, S);
  P^.S0520 := S;
  ReadLn(F, S);
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[4])^ := S;
  ReadLn(F, S);
  P^.S1C6F := S;
  ReadLn(F, S);
  P^.S1D7E := S;
  ReadLn(F, S);
  P^.S1E8D := S;
  Close(F);
  Assign(F, PString11(@MAP.AuktionTxt)^ + 'szenario.txt');
  Reset(F);
  ReadLn(F, S);
  P^.S2CB9 := S;
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[516])^ := S;
  ReadLn(F, S);
  P^.S2DD3 := S;
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[772])^ := S;
  ReadLn(F, S);
  P^.S2EED := S;
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[1028])^ := S;
  ReadLn(F, S);
  P^.S3007 := S;
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[1284])^ := S;
  ReadLn(F, S);
  P^.S3121 := S;
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[1540])^ := S;
  ReadLn(F, S);
  P^.S323B := S;
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[1796])^ := S;
  ReadLn(F, S);
  PString11(@MAP.Pad66CA[260])^ := S;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x000b27e6 }
procedure InitializeStartWindow(var Window: TRecP);
type
  TStartSlider = SEG24.TBitmapSlider;
  PStartSlider = ^TStartSlider;
begin
  Window.F3460 := TBitmap.Create;
  Window.F180 := TBitmap.Create;
  Window.F184 := TBitmap.Create;
  Window.F188 := TBitmap.Create;
  Window.F18C := TBitmap.Create;
  Window.F190 := TBitmap.Create;
  Window.F194 := TBitmap.Create;
  Window.F198 := TBitmap.Create;
  Window.F19C := TBitmap.Create;
  Window.F1A0 := TBitmap.Create;
  Window.F1A4 := TBitmap.Create;
  Window.F1A8 := TBitmap.Create;
  Window.F1AC := TBitmap.Create;
  Window.F1B0 := TBitmap.Create;
  Window.F1B4 := TBitmap.Create;
  Window.F1B8 := TBitmap.Create;
  Window.F1BC := TBitmap.Create;
  Window.F1C0 := TBitmap.Create;
  Window.F1C4 := TBitmap.Create;
  Window.F1C8 := TBitmap.Create;
  Window.F1CC := TBitmap.Create;
  Window.F1D0 := TBitmap.Create;
  Window.F1D4 := TBitmap.Create;
  Window.F1D8 := TBitmap.Create;
  Window.F1DC := TBitmap.Create;
  Window.F1E0 := TBitmap.Create;
  Window.F1E4 := TBitmap.Create;
  Window.F3460.LoadFromFile(PString11(@MAP.G4F98)^ + 'start1.bmp');
  Window.F180.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrli.bmp');
  Window.F184.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrre.bmp');
  Window.F188.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrlipr.bmp');
  Window.F18C.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrrepr.bmp');
  Window.F190.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrolli.bmp');
  Window.F194.LoadFromFile(PString11(@MAP.G4F98)^ + 'scrpanel.bmp');
  Window.F198.LoadFromFile(PString11(@MAP.G4F98)^ + 'stkn.bmp');
  Window.F19C.LoadFromFile(PString11(@MAP.G4F98)^ + 'stknpr.bmp');
  Window.F1A0.LoadFromFile(PString11(@MAP.G4F98)^ + 'strakn.bmp');
  Window.F1A4.LoadFromFile(PString11(@MAP.G4F98)^ + 'straknpr.bmp');
  Window.F1A8.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgelb.bmp');
  Window.F1AC.LoadFromFile(PString11(@MAP.G4F98)^ + 'storan.bmp');
  Window.F1B0.LoadFromFile(PString11(@MAP.G4F98)^ + 'strot.bmp');
  Window.F1B4.LoadFromFile(PString11(@MAP.G4F98)^ + 'stlila.bmp');
  Window.F1B8.LoadFromFile(PString11(@MAP.G4F98)^ + 'strosa.bmp');
  Window.F1BC.LoadFromFile(PString11(@MAP.G4F98)^ + 'stcyan.bmp');
  Window.F1C0.LoadFromFile(PString11(@MAP.G4F98)^ + 'stblau.bmp');
  Window.F1C4.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgrue.bmp');
  Window.F1C8.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgelbpr.bmp');
  Window.F1CC.LoadFromFile(PString11(@MAP.G4F98)^ + 'storanpr.bmp');
  Window.F1D0.LoadFromFile(PString11(@MAP.G4F98)^ + 'strotpr.bmp');
  Window.F1D4.LoadFromFile(PString11(@MAP.G4F98)^ + 'stlilapr.bmp');
  Window.F1D8.LoadFromFile(PString11(@MAP.G4F98)^ + 'strosapr.bmp');
  Window.F1DC.LoadFromFile(PString11(@MAP.G4F98)^ + 'stcyanpr.bmp');
  Window.F1E0.LoadFromFile(PString11(@MAP.G4F98)^ + 'stblaupr.bmp');
  Window.F1E4.LoadFromFile(PString11(@MAP.G4F98)^ + 'stgruepr.bmp');
  DataVal.PNativeStartEconomyLevelSlider(@Window.S3577)^.Initialize(
    @Window.F180, @Window.F184, @Window.F188, @Window.F18C, @Window.F190, @Window.F194, $142, $C2, $60, $10);
  DataVal.PNativeStartTerrainIterationsSlider(@Window.S2A2)^.Initialize(
    @Window.F180, @Window.F184, @Window.F188, @Window.F18C, @Window.F190, @Window.F194, $142, $118, $60, $10);
  DataVal.PNativeStartTerrainSetting2Slider(@Window.S226)^.Initialize(
    @Window.F180, @Window.F184, @Window.F188, @Window.F18C, @Window.F190, @Window.F194, $142, $104, $60, $10);
  DataVal.PNativeStartTerrainSetting1Slider(@Window.S1E8)^.Initialize(
    @Window.F180, @Window.F184, @Window.F188, @Window.F18C, @Window.F190, @Window.F194, $142, $F0, $60, $10);
  DataVal.PNativeStartOpponentCountSlider(@Window.S264)^.Initialize(
    @Window.F180, @Window.F184, @Window.F188, @Window.F18C, @Window.F190, @Window.F194, $142, $DC, $60, $10);
  DataVal.PNativeStartGameButton(@Window.F2E0)^.Initialize(
    @Window.F198, @Window.F19C, '', 9, $152, $132, $90, $16);
  DataVal.PNativeStartScenarioModeButton(@Window.F3F6)^.Initialize(
    @Window.F198, @Window.F19C, '', 9, $12, $132, $90, $16);
  DataVal.PNativeStartLoadButton(@Window.F50C)^.Initialize(
    @Window.F198, @Window.F19C, '', 9, $B2, $132, $90, $16);
  DataVal.PNativeStartExitButton(@Window.F622)^.Initialize(
    @MAP.ShutdownObjects, @MAP.ShutdownObjects[1], '', 9, 0, 0, $10, $10);
  DataVal.PNativeTextLabel(@Window.F738)^.Initialize('', 1, 1, 0, $3C, $1F4, $10);
  DataVal.PNativeTextLabel(@Window.F847)^.Initialize('', 0, $A, $12, $55, $8C, $10);
  DataVal.PNativeTextLabel(@Window.F956)^.Initialize('Moritz Baer', 0, 9, $AC, $1C, $8C, $18);
  DataVal.PNativeTextLabel(@Window.FA65)^.Initialize('Niels Kokkelink', 0, 9, $AC, $34, $8C, $18);
  DataVal.PNativeTextLabel(@Window.FB74)^.Initialize('Rainer Michael', 0, 9, $AC, $4C, $8C, $18);
  DataVal.PNativeTextLabel(@Window.FC83)^.Initialize('', 1, 9, 0, $68, $1A9, $F);
  DataVal.PNativeTextLabel(@Window.FD92)^.Initialize('', 0, 9, $AA, $DC, $B4, $10);
  DataVal.PNativeTextLabel(@Window.FEA1)^.Initialize(IntToStr(DataVal.Data1400[120]), 1, 9, $130, $DC, $10, $10);
  DataVal.PNativeTextLabel(@Window.FFB0)^.Initialize('', 0, 9, $AA, $F0, $55, $10);
  DataVal.PNativeTextLabel(@Window.F10BF)^.Initialize('', 2, 9, $104, $F0, $34, $10);
  DataVal.PNativeTextLabel(@Window.F11CE)^.Initialize('', 0, 9, $1AC, $F0, $3C, $10);
  DataVal.PNativeTextLabel(@Window.F12DD)^.Initialize('', 0, 9, $AA, $104, $55, $10);
  DataVal.PNativeTextLabel(@Window.F13EC)^.Initialize('', 2, 9, $104, $104, $34, $10);
  DataVal.PNativeTextLabel(@Window.F14FB)^.Initialize('', 0, 9, $1AC, $104, $3C, $10);
  DataVal.PNativeTextLabel(@Window.F160A)^.Initialize('', 0, 9, $AA, $118, $55, $10);
  DataVal.PNativeTextLabel(@Window.F1719)^.Initialize('', 2, 9, $104, $118, $34, $10);
  DataVal.PNativeTextLabel(@Window.F1828)^.Initialize('', 0, 9, $1AC, $118, $3C, $10);
  DataVal.PNativeTextLabel(@Window.F1C64)^.Initialize('', 1, 9, $12C, $AE, $8C, $10);
  DataVal.PNativeTextLabel(@Window.F1D73)^.Initialize('', 2, 9, $104, $C2, $34, $10);
  DataVal.PNativeTextLabel(@Window.F1E82)^.Initialize('', 0, 9, $1AC, $C2, $3C, $10);
  DataVal.PNativeTextLabel(@Window.F1937)^.Initialize('', 0, 9, $12, $DC, $76, $10);
  DataVal.PNativeTextLabel(@Window.F1A46)^.Initialize('', 2, 9, 4, $C2, $41, $10);
  DataVal.PNativeTextLabel(@Window.F1B55)^.Initialize('', 2, 9, 4, $AE, $41, $10);
  DataVal.PNativeStartMode0Toggle(@Window.F1F91)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $12, $F0, $76, $10);
  DataVal.PNativeStartMode2Toggle(@Window.F20AB)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $12, $118, $76, $10);
  DataVal.PNativeStartMode1Toggle(@Window.F21C5)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $12, $104, $76, $10);
  DataVal.PNativeStartTextInput(@Window.F3464)^.Initialize(
    $C, PString11(@DataVal.Data0A00[2])^, 9, $B, $4A, $AE, $9C, $10);
  DataVal.PNativeStartYellowToggle(@Window.F22DF)^.Initialize(
    @Window.F1A8, @Window.F1C8, '', 0, 9, $4A, $C2, $10, $10);
  DataVal.PNativeStartOrangeToggle(@Window.F23F7)^.Initialize(
    @Window.F1AC, @Window.F1CC, '', 0, 9, $5E, $C2, $10, $10);
  DataVal.PNativeStartRedToggle(@Window.F250F)^.Initialize(
    @Window.F1B0, @Window.F1D0, '', 0, 9, $72, $C2, $10, $10);
  DataVal.PNativeStartPurpleToggle(@Window.F2627)^.Initialize(
    @Window.F1B4, @Window.F1D4, '', 0, 9, $86, $C2, $10, $10);
  DataVal.PNativeStartPinkToggle(@Window.F273F)^.Initialize(
    @Window.F1B8, @Window.F1D8, '', 0, 9, $9A, $C2, $10, $10);
  DataVal.PNativeStartCyanToggle(@Window.F2857)^.Initialize(
    @Window.F1BC, @Window.F1DC, '', 0, 9, $AE, $C2, $10, $10);
  DataVal.PNativeStartBlueToggle(@Window.F296F)^.Initialize(
    @Window.F1C0, @Window.F1E0, '', 0, 9, $C2, $C2, $10, $10);
  DataVal.PNativeStartGreenToggle(@Window.F2A87)^.Initialize(
    @Window.F1C4, @Window.F1E4, '', 0, 9, $D6, $C2, $10, $10);
  DataVal.PNativeTextLabel(@Window.F2B9F)^.Initialize('', 1, $A, $10, $104, $1D4, $25);
  DataVal.PNativeStartScenario1Toggle(@Window.F2CAE)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $12, $DC, $82, $10);
  DataVal.PNativeStartScenario2Toggle(@Window.F2DC8)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $12, $F0, $82, $10);
  DataVal.PNativeStartScenario3Toggle(@Window.F2EE2)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $B3, $DC, $82, $10);
  DataVal.PNativeStartScenario4Toggle(@Window.F2FFC)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $B3, $F0, $82, $10);
  DataVal.PNativeStartScenario5Toggle(@Window.F3116)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $153, $DC, $82, $10);
  DataVal.PNativeStartScenario6Toggle(@Window.F3230)^.Initialize(
    @Window.F1A0, @Window.F1A4, '', 0, 9, $A, $153, $F0, $82, $10);
  DataVal.PNativeStartAuxiliaryButton(@Window.F334A)^.Initialize(
    @Window.F198, @Window.F19C, '', 9, 8, $8E, $90, $16);
  TControl(@Window).Height := $14E;
  TControl(@Window).Width := $1F4;
  TControl(Window.F17C).Height := $14E;
  TControl(Window.F17C).Width := $1F4;
  TControl(Window.F17C).Top := 0;
  TControl(Window.F17C).Left := 0;
  TControl(@Window).Top := (Integer(MAP.W54FE) - TControl(@Window).Height) div 2;
  TControl(@Window).Left := (Integer(MAP.W54FC) - TControl(@Window).Width) div 2;
  MAP.Pad66CA[2052] := 0;
  LoadStartWindowText(PStartText11(@Window));
  PString11(@Window.F40A)^ := PString11(@MAP.Pad66CA[4])^;
  with PStartSlider(@Window.S3577)^ do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := PWord11(@DataVal.Data0000_008C)^;
  end;
  with PStartSlider(@Window.S2A2)^ do
  begin
    Minimum := 0;
    Maximum := 10;
    Value := DataVal.G0092;
  end;
  with PStartSlider(@Window.S226)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DataVal.G0090;
  end;
  with PStartSlider(@Window.S1E8)^ do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DataVal.G008E;
  end;
  with PStartSlider(@Window.S264)^ do
  begin
    Minimum := 0;
    Maximum := 7;
    Value := DataVal.Data1400[120];
  end;
  case DataVal.G008A of
    0: Window.F20A0 := 1;
    1: Window.F22D4 := 1;
    2: Window.F21BA := 1;
  end;
  Window.F23EE := 1;
  Window.F2DBD := 1;
  PString11(@Window.F2BAA)^ := PString11(@MAP.Pad66CA[516])^;
end;

{ ADDRESS: MAIN 0x000b3b61 }
procedure Proc11_3B61(P: PRecP);
begin
  P^.F3460.Free;
  P^.F180.Free;
  P^.F184.Free;
  P^.F188.Free;
  P^.F18C.Free;
  P^.F190.Free;
  P^.F194.Free;
  P^.F198.Free;
  P^.F19C.Free;
  P^.F1A0.Free;
  P^.F1A4.Free;
  P^.F1A8.Free;
  P^.F1AC.Free;
  P^.F1B0.Free;
  P^.F1B4.Free;
  P^.F1B8.Free;
  P^.F1BC.Free;
  P^.F1C0.Free;
  P^.F1C4.Free;
  P^.F1C8.Free;
  P^.F1CC.Free;
  P^.F1D0.Free;
  P^.F1D4.Free;
  P^.F1D8.Free;
  P^.F1DC.Free;
  P^.F1E0.Free;
  P^.F1E4.Free;
end;

procedure Proc11_3CFD;
begin
end;

function Far13B0(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  Far13B0 := False;
end;

function Far15F7(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  Far15F7 := False;
end;

function FarFE3(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  FarFE3 := False;
end;

function Far666(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  Far666 := False;
end;

procedure Far125E(A0: Word; var A1: TThing412F);
begin
end;

procedure Far123D(A0: Word; var A1: TThing412F);
begin
end;

procedure TDispatch.Slot1;
begin
end;

procedure TDispatch.Slot2;
begin
end;

procedure TDispatch.Slot3;
begin
end;

procedure TDispatch.Slot5;
begin
end;

procedure TDispatch.Slot4(O: Pointer);
begin
end;

function TDispatch.Slot6(X, Y: Word; O: Pointer): Boolean;
begin
  Slot6 := False;
end;

function TDispatch.Slot7(X, Y: Word; O: Pointer): Boolean;
begin
  Slot7 := False;
end;

procedure Far22C6(var X: TThing412F);
begin
end;

procedure Proc11_412F;
begin
end;

procedure Proc11_41FB;
begin
end;

procedure Proc11_4381;
begin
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

{ ADDRESS: MAIN 0x000b19df }
procedure TStartform.MaperstButtonClick(Sender: TObject);
begin
begin
  Self.M56CE;
  P6456B(P6456A(P6456)^.Ptr184)^.L000C := $000002BC;
  Far125E(1, PThing412F(P6456A(P6456)^.Ptr184)^);
  Far123D(1, PThing412F(P6456A(P6456)^.Ptr184)^);
end;
end;

{ ADDRESS: MAIN 0x000b1a29 }
procedure TStartform.SprachButtonClick(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x000b3cfd }
procedure TStartform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssLeft in Shift then
  if
    FarFE3(X, Y, PThing412F(Bild), Item226) or
      FarFE3(X, Y, PThing412F(Bild), Item1E8) or
      FarFE3(X, Y, PThing412F(Bild), Item264) or
      FarFE3(X, Y, PThing412F(Bild), Item3577) or
      FarFE3(X, Y, PThing412F(Bild), Item2A2) or
      Host2E0.Slot6(X, Y, PThing412F(Bild)) or
      Host334A.Slot6(X, Y, PThing412F(Bild)) or
      Host3F6.Slot6(X, Y, PThing412F(Bild)) or
      Host50C.Slot6(X, Y, PThing412F(Bild)) or
      Host622.Slot6(X, Y, PThing412F(Bild)) or
      Far666(X, Y, PThing412F(Bild), Item20AB) or
      Far666(X, Y, PThing412F(Bild), Item1F91) or
      Far666(X, Y, PThing412F(Bild), Item21C5) or
      Far666(X, Y, PThing412F(Bild), Item22DF) or
      Far666(X, Y, PThing412F(Bild), Item23F7) or
      Far666(X, Y, PThing412F(Bild), Item250F) or
      Far666(X, Y, PThing412F(Bild), Item2627) or
      Far666(X, Y, PThing412F(Bild), Item273F) or
      Far666(X, Y, PThing412F(Bild), Item2857) or
      Far666(X, Y, PThing412F(Bild), Item296F) or
      Far666(X, Y, PThing412F(Bild), Item2A87) or
      Far666(X, Y, PThing412F(Bild), Item2CAE) or
      Far666(X, Y, PThing412F(Bild), Item2DC8) or
      Far666(X, Y, PThing412F(Bild), Item2EE2) or
      Far666(X, Y, PThing412F(Bild), Item2FFC) or
      Far666(X, Y, PThing412F(Bild), Item3116) or
      Far666(X, Y, PThing412F(Bild), Item3230) or
      SEG24.HandleTextInputPointer(X, Y, PThing412F(Bild), Item3460, Item3464)
  then
    Far22C6(PThing412F(Bild)^);
end;

{ ADDRESS: MAIN 0x000b412f }
procedure TStartform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [ssLeft] then
    if Far13B0(X, Y, PThing412F(Bild), Item226) or Far13B0(X, Y, PThing412F(Bild), Item1E8) or
       Far13B0(X, Y, PThing412F(Bild), Item264) or Far13B0(X, Y, PThing412F(Bild), Item2A2) or
       Far13B0(X, Y, PThing412F(Bild), Item3577) then
      Far22C6(PThing412F(Bild)^);
end;

{ ADDRESS: MAIN 0x000b41fb }
procedure TStartform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if
    Far15F7(X, Y, PThing412F(Bild), Item226) or
      Far15F7(X, Y, PThing412F(Bild), Item1E8) or
      Far15F7(X, Y, PThing412F(Bild), Item264) or
      Far15F7(X, Y, PThing412F(Bild), Item3577) or
      Far15F7(X, Y, PThing412F(Bild), Item2A2) or
      Host2E0.Slot7(X, Y, PThing412F(Bild)) or
      Host334A.Slot7(X, Y, PThing412F(Bild)) or
      Host3F6.Slot7(X, Y, PThing412F(Bild)) or
      Host50C.Slot7(X, Y, PThing412F(Bild)) or
      Host622.Slot7(X, Y, PThing412F(Bild))
  then
    Far22C6(PThing412F(Bild)^);
end;

{ ADDRESS: MAIN 0x000b4381 }
procedure TStartform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
begin
  if (Shift = [ssAlt]) and (Key = $73) then begin
    Key := $00FF;
    GFX.ReleaseGameResources;
    T74CA(Application).M6F58;
  end
  else if SEG24.HandleTextInputKeyDown(Key, Byte(Shift), PThing412F(Bild), Item3460, Item3464) then
    Far22C6(PThing412F(Bild)^);
end;
end;

procedure TStartform.M56CE;
begin
end;
end.
