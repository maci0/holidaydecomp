#!/usr/bin/env python3
"""`src/main/DATAVAL.PAS`: the data segment's initialised bytes, written back.

The original's DGROUP stores 11,641 bytes of iterated records, expanding to
19,074 initialized bytes. The shared logical image reader expands those records
before this tool applies DS offsets, and this unit writes the game's part,
[GAME_DATA_START, GAME_DATA_END), back as constants so the compiler emits the
same byte sequences and relocated method pointers again. The bytes outside that range belong to DCC's DGROUP
header and to the stock RTL/VCL units, which emit their own. Nothing is invented: every byte
is what the original image contains, and the file describes the method as the
same one `tools/gen_pools.py` and `tools/gen_tables.py` use for the code
segments.

    python3 tools/gen_data.py [--check]
"""

from __future__ import annotations

import argparse
import re
import sys
import struct
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import decompile  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
UNIT = ROOT / "src" / "main" / "DATAVAL.PAS"
CHUNK = 512
#: DCC writes the same 64-byte DGROUP header in both images.
GAME_DATA_START = 0x0040
#: The stock units' typed constants follow the game's (data order is reverse unit
#: initialization, System last). The rebuilt 3,096-byte library block equals the
#: original's [0x3E6A, 0x4A82) outside pointer slots, so the game's end is 0x3E6A.
GAME_DATA_END = 0x3E6A

COMPILER_CONTROL_TYPES = {
    0x2522: ('SCHLUSS.TEndingResumeButton', 'TNativeEndingResumeButton'),
    0x2546: ('SCHLUSS.TEndingScoresButton', 'TNativeEndingScoresButton'),
    0x256A: ('SCHLUSS.TEndingQuitButton', 'TNativeEndingQuitButton'),
    0x258E: ('SCHLUSS.TEndingStartMenuButton', 'TNativeEndingStartMenuButton'),
    0x25B2: ('SCHLUSS.TEndingCloseButton', 'TNativeEndingCloseButton'),
    0x1ADA: ('START.TStartTerrainPresetRowSlider', 'TNativeStartTerrainPresetRowSlider'),
    0x1B02: ('START.TStartTerrainPresetColumnSlider', 'TNativeStartTerrainPresetColumnSlider'),
    0x1B2A: ('START.TStartOpponentCountSlider', 'TNativeStartOpponentCountSlider'),
    0x1B52: ('START.TStartRiverCountSlider', 'TNativeStartRiverCountSlider'),
    0x1C6A: ('START.TStartEconomyLevelSlider', 'TNativeStartEconomyLevelSlider'),
    0x1B7A: ('START.TStartGameButton', 'TNativeStartGameButton'),
    0x1AB6: ('START.TStartAuxiliaryButton', 'TNativeStartAuxiliaryButton'),
    0x1B9E: ('START.TStartScenarioModeButton', 'TNativeStartScenarioModeButton'),
    0x1BC2: ('START.TStartLoadButton', 'TNativeStartLoadButton'),
    0x1BE6: ('START.TStartExitButton', 'TNativeStartExitButton'),
    0x14AE: ('DATEN.TTextInputCallbacks', 'TNativeStartTextInput'),
    0x1C0A: ('START.TStartMode0Toggle', 'TNativeStartMode0Toggle'),
    0x1C2A: ('START.TStartMode1Toggle', 'TNativeStartMode1Toggle'),
    0x1C4A: ('START.TStartMode2Toggle', 'TNativeStartMode2Toggle'),
    0x1D92: ('START.TStartScenario1Toggle', 'TNativeStartScenario1Toggle'),
    0x1DB2: ('START.TStartScenario2Toggle', 'TNativeStartScenario2Toggle'),
    0x1DD2: ('START.TStartScenario3Toggle', 'TNativeStartScenario3Toggle'),
    0x1DF2: ('START.TStartScenario4Toggle', 'TNativeStartScenario4Toggle'),
    0x1E12: ('START.TStartScenario5Toggle', 'TNativeStartScenario5Toggle'),
    0x1E32: ('START.TStartScenario6Toggle', 'TNativeStartScenario6Toggle'),
    0x1C92: ('START.TStartYellowToggle', 'TNativeStartYellowToggle'),
    0x1CB2: ('START.TStartOrangeToggle', 'TNativeStartOrangeToggle'),
    0x1CD2: ('START.TStartRedToggle', 'TNativeStartRedToggle'),
    0x1CF2: ('START.TStartPurpleToggle', 'TNativeStartPurpleToggle'),
    0x1D12: ('START.TStartPinkToggle', 'TNativeStartPinkToggle'),
    0x1D32: ('START.TStartCyanToggle', 'TNativeStartCyanToggle'),
    0x1D52: ('START.TStartBlueToggle', 'TNativeStartBlueToggle'),
    0x1D72: ('START.TStartGreenToggle', 'TNativeStartGreenToggle'),
    0x150A: ('SCHIRM.TMainCompassToggle', 'TNativeMainCompassToggle'),
    0x152A: ('SCHIRM.TMainCloseButton', 'TNativeMainCloseButton'),
    0x154E: ('SCHIRM.TMainMinimizeButton', 'TNativeMainMinimizeButton'),
    0x32A0: ('UBERMENU.TMenuScrollBar', 'TNativeMenuScrollBar'),
    0x32C8: ('UBERMENU.TMenuPurchaseButton', 'TNativeMenuPurchaseButton'),
    0x32EC: ('UBERMENU.TMenuLocateButton', 'TNativeMenuLocateButton'),
    0x3310: ('UBERMENU.TMenuDecreaseButton', 'TNativeMenuDecreaseButton'),
    0x3334: ('UBERMENU.TMenuIncreaseButton', 'TNativeMenuIncreaseButton'),
    0x3358: ('UBERMENU.TMenuCloseButton', 'TNativeMenuCloseButton'),
    0x178A: ('DATMENU.TFileList', 'TNativeFileList'),
    0x17AE: ('DATMENU.TFileListUpButton', 'TNativeFileListUpButton'),
    0x17D2: ('DATMENU.TFileListDownButton', 'TNativeFileListDownButton'),
    0x17F6: ('DATMENU.TFileNameInput', 'TNativeFileNameInput'),
    0x3E4E: ('UIBASE.TBitmapPercentIndicator', 'TNativeProgressPercentIndicator'),
    0x1744: ('GFX.TCalendarState', 'TNativeCalendarState'),
    0x3D5C: ('CREDIT.TCreditCloseButton', 'TNativeCreditCloseButton'),
    0x1492: ('DATEN.TLabelCallbacks', 'TNativeTextLabel'),
    0x18FA: ('KOMPASS.TCompassSouthToggle', 'TNativeCompassSouthToggle'),
    0x191A: ('KOMPASS.TCompassEastToggle', 'TNativeCompassEastToggle'),
    0x193A: ('KOMPASS.TCompassNorthToggle', 'TNativeCompassNorthToggle'),
    0x195A: ('KOMPASS.TCompassWestToggle', 'TNativeCompassWestToggle'),
    0x197A: ('KOMPASS.TCompassCollapseButton', 'TNativeCompassCollapseButton'),
    0x1E52: ('LADEN.TLoaderMapList', 'TNativeLoaderMapList'),
    0x1E76: ('LADEN.TLoaderUpButton', 'TNativeLoaderUpButton'),
    0x1E9A: ('LADEN.TLoaderDownButton', 'TNativeLoaderDownButton'),
    0x1EBE: ('LADEN.TLoaderCancelButton', 'TNativeLoaderCancelButton'),
    0x1EE2: ('LADEN.TLoaderLoadButton', 'TNativeLoaderLoadButton'),
    0x1F06: ('OPTIONEN.TOptionsCloseButton', 'TNativeOptionsCloseButton'),
    0x1F2A: ('OPTIONEN.TOptionsDoneButton', 'TNativeOptionsDoneButton'),
    0x1F4E: ('OPTIONEN.TOptionsScoresButton', 'TNativeOptionsScoresButton'),
    0x1F72: ('OPTIONEN.TOptionsCreditsButton', 'TNativeOptionsCreditsButton'),
    0x1F96: ('OPTIONEN.TOptionsMusicEnabledToggle', 'TNativeOptionsMusicEnabledToggle'),
    0x1FB6: ('OPTIONEN.TOptionsTrack1EnabledToggle', 'TNativeOptionsTrack1EnabledToggle'),
    0x1FD6: ('OPTIONEN.TOptionsTrack2EnabledToggle', 'TNativeOptionsTrack2EnabledToggle'),
    0x1FF6: ('OPTIONEN.TOptionsTrack3EnabledToggle', 'TNativeOptionsTrack3EnabledToggle'),
    0x2016: ('OPTIONEN.TOptionsTrack4EnabledToggle', 'TNativeOptionsTrack4EnabledToggle'),
    0x2036: ('OPTIONEN.TOptionsTrack5EnabledToggle', 'TNativeOptionsTrack5EnabledToggle'),
    0x2056: ('OPTIONEN.TOptionsTrack6EnabledToggle', 'TNativeOptionsTrack6EnabledToggle'),
    0x2076: ('OPTIONEN.TOptionsTrack7EnabledToggle', 'TNativeOptionsTrack7EnabledToggle'),
    0x2096: ('OPTIONEN.TOptionsTrack1SelectionToggle', 'TNativeOptionsTrack1SelectionToggle'),
    0x20B6: ('OPTIONEN.TOptionsTrack2SelectionToggle', 'TNativeOptionsTrack2SelectionToggle'),
    0x20D6: ('OPTIONEN.TOptionsTrack3SelectionToggle', 'TNativeOptionsTrack3SelectionToggle'),
    0x20F6: ('OPTIONEN.TOptionsTrack4SelectionToggle', 'TNativeOptionsTrack4SelectionToggle'),
    0x2116: ('OPTIONEN.TOptionsTrack5SelectionToggle', 'TNativeOptionsTrack5SelectionToggle'),
    0x2136: ('OPTIONEN.TOptionsTrack6SelectionToggle', 'TNativeOptionsTrack6SelectionToggle'),
    0x2156: ('OPTIONEN.TOptionsTrack7SelectionToggle', 'TNativeOptionsTrack7SelectionToggle'),
    0x2176: ('OPTIONEN.TOptionsMidiVolumeSlider', 'TNativeOptionsMidiVolumeSlider'),
    0x21BE: ('OPTIONEN.TOptionsWaveVolumeSlider', 'TNativeOptionsWaveVolumeSlider'),
    0x2206: ('OPTIONEN.TOptionsNewsVolumeSlider', 'TNativeOptionsNewsVolumeSlider'),
    0x232E: ('OPTIONEN.TOptionsGameSpeedSlider', 'TNativeOptionsGameSpeedSlider'),
    0x219E: ('OPTIONEN.TOptionsSoundEffectsEnabledToggle', 'TNativeOptionsSoundEffectsEnabledToggle'),
    0x21E6: ('OPTIONEN.TOptionsNewsAudioEnabledToggle', 'TNativeOptionsNewsAudioEnabledToggle'),
    0x222E: ('OPTIONEN.TOptionsNewsCategory0EnabledToggle', 'TNativeOptionsNewsCategory0EnabledToggle'),
    0x224E: ('OPTIONEN.TOptionsNewsCategory1EnabledToggle', 'TNativeOptionsNewsCategory1EnabledToggle'),
    0x226E: ('OPTIONEN.TOptionsNewsCategory2EnabledToggle', 'TNativeOptionsNewsCategory2EnabledToggle'),
    0x228E: ('OPTIONEN.TOptionsNewsCategory3EnabledToggle', 'TNativeOptionsNewsCategory3EnabledToggle'),
    0x22AE: ('OPTIONEN.TOptionsAutoFinanceDisplayToggle', 'TNativeOptionsAutoFinanceDisplayToggle'),
    0x22CE: ('OPTIONEN.TOptionsAuctionStartPromptToggle', 'TNativeOptionsAuctionStartPromptToggle'),
    0x22EE: ('OPTIONEN.TOptionsContextHintsEnabledToggle', 'TNativeOptionsContextHintsEnabledToggle'),
    0x230E: ('OPTIONEN.TOptionsAnimationsEnabledToggle', 'TNativeOptionsAnimationsEnabledToggle'),
    0x2356: ('OPTIONEN.TOptionsDisastersEnabledToggle', 'TNativeOptionsDisastersEnabledToggle'),
    0x2376: ('OPTIONEN.TOptionsOwnershipOverlayToggle', 'TNativeOptionsOwnershipOverlayToggle'),
    0x2396: ('OPTIONEN.TOptionsDamageOverlayToggle', 'TNativeOptionsDamageOverlayToggle'),
    0x23B6: ('OPTIONEN.TOptionsNoOverlayToggle', 'TNativeOptionsNoOverlayToggle'),
    0x23D6: ('HIGHSCOR.THighScoreCloseButton', 'TNativeHighScoreCloseButton'),
    0x23FA: ('HIGHSCOR.THighScoreBackButton', 'TNativeHighScoreBackButton'),
    0x241E: ('HIGHSCOR.THighScoreClearButton', 'TNativeHighScoreClearButton'),
    0x2442: ('HIGHSCOR.THighScoreCategory1Toggle', 'TNativeHighScoreCategory1Toggle'),
    0x2462: ('HIGHSCOR.THighScoreCategory2Toggle', 'TNativeHighScoreCategory2Toggle'),
    0x2482: ('HIGHSCOR.THighScoreCategory3Toggle', 'TNativeHighScoreCategory3Toggle'),
    0x24A2: ('HIGHSCOR.THighScoreCategory4Toggle', 'TNativeHighScoreCategory4Toggle'),
    0x24C2: ('HIGHSCOR.THighScoreCategory5Toggle', 'TNativeHighScoreCategory5Toggle'),
    0x24E2: ('HIGHSCOR.THighScoreCategory6Toggle', 'TNativeHighScoreCategory6Toggle'),
    0x2502: ('HIGHSCOR.THighScoreCategory0Toggle', 'TNativeHighScoreCategory0Toggle'),
    0x324A: ('GELDMENU.TFinanceMenuButton', 'TNativeFinanceMenuButton'),
    0x326E: ('GELDMENU.TFinanceValueToggle', 'TNativeFinanceValueToggle'),
}

# Logical DS views share the emitted byte pool; they never allocate another copy.
LOGICAL_VIEWS = {
    0x328E: ('FinanceModeNameIndices', 'array[0..5] of ShortInt', 6),
    0x174C: ('CalendarMonthLengths', 'array[0..3, 1..12] of Byte', 48),
    0x0040: ("GameModuleNameChars", "array[0..11] of Char", 12),
    0x0074: ('PlayerColorOrder', 'array[0..7] of Byte', 8),
    0x007E: ('FacingRotationTables', 'DATEN.TFacingRotationTables', 8),
    0x0094: ('InitialPalmTreeChance', 'Word', 2),
    0x0096: ('GameSpeedPeriod', 'LongInt', 4),
    0x009C: ('UnusedHelpSetting', 'Word', 2),
    0x00A2: ('LevelingMinHeightSeedSaveWord', 'Word', 2),
    0x12BC: ('MapImageWidthWord', 'Word', 2),
    0x12BE: ('MapImageHeightWord', 'Word', 2),
    0x1202: ('TerrainSlopeTableOffsets', 'array[0..35] of Byte', 36),
    0x1226: ('SlopeCornerHeightDeltas', 'array[0..18] of array[0..3] of Word', 152),
    0x199E: ('NewsCategoryByMessageKind', 'array[0..89] of Word', 180),
    0x0054: ("GameOptionSaveBytes", "array[0..31] of Byte", 32),
    0x0086: ("TerrainEventFlags", "DATEN.TTerrainEventFlags", 3),
    0x0062: ("WaveAudioInstalled", "Byte", 1),
    0x005A: ("MusicOptionsView", "DATEN.TMusicOptionsState", 2),
    0x0072: ("FinanceToggleSelection", "Byte", 1),
    0x008C: ("EconomyDifficulty", "Word", 2),
    0x00A0: ("RestoreGameWindowsOnActivate", "Byte", 1),
    0x0102: ("PlayerNames", "array[0..7] of string[255]", 2048),
    0x0902: ("TileOwnerDisplayNames", "array[0..8] of string[255]", 2304),
    0x1478: ("ActorCountBytes", "array[0..1] of Byte", 2),
    0x147A: ("PlayerNameSelectionStrides", "array[0..9] of Integer", 20),
    0x1322: ("SelectedMapFileName", "string[12]", 13),
    0x1330: ("StartMenuEconomyLevelSnapshot", "TOptionWords", 4),
    0x1320: ("DeferBackgroundShowToTimer", "Byte", 1),
    0x1334: ("RenovationPeriods", "array[0..7] of Byte", 8),
    0x133C: ("PlayerRatingPenaltyFlag", "Byte", 1),
    0x133E: ("MapOrientationSetFlag", "Byte", 1),
    0x1340: ("ClassCategories", "array[-1..11] of Byte", 13),
    0x13B8: ("CoarseEffectTerrainKinds", "TByteSet", 32),
    0x13D8: ("BuildRouteSlopeKinds", "TByteSet", 32),
    0x13F8: ("RestrictedLineTerrainKinds", "TByteSet", 32),
    0x1358: ("TerrainLikeStructureKinds", "TByteSet", 32),
    0x1378: ("TerrainDisplayStructureKinds", "TByteSet", 32),
    0x1438: ("ResetAmountBuildingKinds", "TByteSet", 32),
    0x1418: ("RevenueRateCappedBuildingKinds", "TByteSet", 32),
    0x148E: ("WindowGeometryRestoreExclusions", "set of 0..16", 3),
    0x14E6: ("ModeActivationButtonIndices", "array[6..22] of ShortInt", 17),
    0x14F8: ("ModeDeactivationButtonIndices", "array[6..22] of ShortInt", 17),
}

#: Cells whose typed view the reading game unit declares as an `absolute` view.
#: DataVal only starts a piece at the native offset; the bytes stay in this pool.
#: Offsets are unique byte-search hits in the original's logical DGROUP.
UNIT_VIEWS = {
    0x134C: ("DataVal.ClassSlotIndices", 12),
    0x34B0: ("EREIGN.SpawnOffsets", 48),
    0x36A0: ("EREIGN.EventSites", 216),
    0x3CF4: ("OBJEKT.TerrainPathPointBounds", 104),     # MAP reads [bx+0x3CF4] rows and row 12 at 0x3D54
    0x3DCE: ("SOUND.ReplayDelayTableBase", 86),       # read as array[0..42] of Word, [di+0x3DCE]
    0x3E24: ("SOUND.SoundLoadedFlags", 42),     # Loaded[1..42], [bx+0x3E23]; ends at the 0x3E4E VMT
}


# Native old-object tables share the pool; relocated slots replace copied fixup bytes.
CONTROL_VMTS = {
    0x1744: ('CalendarStateVMT', 10, ()),
    0x3D5C: ('CreditCloseButtonVMT', 278, (
        'CREDIT.TCreditCloseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x32A0: ('MenuScrollVMT', 62, (
        'UBERMENU.TMenuScrollBar.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x32C8: ('MenuPurchaseButtonVMT', 278, (
        'UBERMENU.TMenuPurchaseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x32EC: ('MenuLocateButtonVMT', 278, (
        'UBERMENU.TMenuLocateButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x3310: ('MenuDecreaseButtonVMT', 278, (
        'UBERMENU.TMenuDecreaseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x3334: ('MenuIncreaseButtonVMT', 278, (
        'UBERMENU.TMenuIncreaseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x3358: ('MenuCloseButtonVMT', 278, (
        'UBERMENU.TMenuCloseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1BE6: ('StartExitButtonVMT', 278, (
        'START.TStartExitButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1DF2: ('StartScenario4ToggleVMT', 282, (
        'START.TStartScenario4Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1FF6: ('OptionsTrack3EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack3EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x21E6: ('OptionsNewsAudioEnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsNewsAudioEnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x14AE: ('StartTextInputVMT', 275, (
        'UIBASE.TBitmapControlBase.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TTextInputCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground',
    )),
    0x1AB6: ('StartAuxiliaryButtonVMT', 278, (
        'START.TStartAuxiliaryButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1ADA: ('StartTerrainPresetRowSliderVMT', 62, (
        'START.TStartTerrainPresetRowSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x1B02: ('StartTerrainPresetColumnSliderVMT', 62, (
        'START.TStartTerrainPresetColumnSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x1B2A: ('StartOpponentCountSliderVMT', 62, (
        'START.TStartOpponentCountSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x1B52: ('StartRiverCountSliderVMT', 62, (
        'START.TStartRiverCountSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x1B7A: ('StartGameButtonVMT', 278, (
        'START.TStartGameButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1B9E: ('StartScenarioModeButtonVMT', 278, (
        'START.TStartScenarioModeButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1C0A: ('StartMode0ToggleVMT', 282, (
        'START.TStartMode0Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1C2A: ('StartMode1ToggleVMT', 282, (
        'START.TStartMode1Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1C4A: ('StartMode2ToggleVMT', 282, (
        'START.TStartMode2Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1C6A: ('StartEconomyLevelSliderVMT', 62, (
        'START.TStartEconomyLevelSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x1C92: ('StartYellowToggleVMT', 280, (
        'START.TStartYellowToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1CB2: ('StartOrangeToggleVMT', 280, (
        'START.TStartOrangeToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1CD2: ('StartRedToggleVMT', 280, (
        'START.TStartRedToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1CF2: ('StartPurpleToggleVMT', 280, (
        'START.TStartPurpleToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1D12: ('StartPinkToggleVMT', 280, (
        'START.TStartPinkToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1D32: ('StartCyanToggleVMT', 280, (
        'START.TStartCyanToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1D52: ('StartBlueToggleVMT', 280, (
        'START.TStartBlueToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1D72: ('StartGreenToggleVMT', 280, (
        'START.TStartGreenToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x1D92: ('StartScenario1ToggleVMT', 282, (
        'START.TStartScenario1Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1DB2: ('StartScenario2ToggleVMT', 282, (
        'START.TStartScenario2Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1DD2: ('StartScenario3ToggleVMT', 282, (
        'START.TStartScenario3Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1E12: ('StartScenario5ToggleVMT', 282, (
        'START.TStartScenario5Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1E32: ('StartScenario6ToggleVMT', 282, (
        'START.TStartScenario6Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange',
    )),
    0x1F06: ('OptionsCloseButtonVMT', 278, (
        'OPTIONEN.TOptionsCloseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1F2A: ('OptionsDoneButtonVMT', 278, (
        'OPTIONEN.TOptionsDoneButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1F4E: ('OptionsScoresButtonVMT', 278, (
        'OPTIONEN.TOptionsScoresButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1F72: ('OptionsCreditsButtonVMT', 278, (
        'OPTIONEN.TOptionsCreditsButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp',
    )),
    0x1F96: ('OptionsMusicEnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsMusicEnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x1FB6: ('OptionsTrack1EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack1EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x1FD6: ('OptionsTrack2EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack2EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x2016: ('OptionsTrack4EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack4EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x2036: ('OptionsTrack5EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack5EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x2056: ('OptionsTrack6EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack6EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x2076: ('OptionsTrack7EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack7EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x2096: ('OptionsTrack1SelectionToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack1SelectionToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x20B6: ('OptionsTrack2SelectionToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack2SelectionToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x20D6: ('OptionsTrack3SelectionToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack3SelectionToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x20F6: ('OptionsTrack4SelectionToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack4SelectionToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x2116: ('OptionsTrack5SelectionToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack5SelectionToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x2136: ('OptionsTrack6SelectionToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack6SelectionToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x2156: ('OptionsTrack7SelectionToggleVMT', 280, (
        'OPTIONEN.TOptionsTrack7SelectionToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x2176: ('OptionsMidiVolumeSliderVMT', 62, (
        'OPTIONEN.TOptionsMidiVolumeSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x219E: ('OptionsSoundEffectsEnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsSoundEffectsEnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x21BE: ('OptionsWaveVolumeSliderVMT', 62, (
        'OPTIONEN.TOptionsWaveVolumeSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x2206: ('OptionsNewsVolumeSliderVMT', 62, (
        'OPTIONEN.TOptionsNewsVolumeSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x222E: ('OptionsNewsCategory0EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsNewsCategory0EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x224E: ('OptionsNewsCategory1EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsNewsCategory1EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x226E: ('OptionsNewsCategory2EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsNewsCategory2EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x228E: ('OptionsNewsCategory3EnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsNewsCategory3EnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x22AE: ('OptionsAutoFinanceDisplayToggleVMT', 280, (
        'OPTIONEN.TOptionsAutoFinanceDisplayToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x22CE: ('OptionsAuctionStartPromptToggleVMT', 280, (
        'OPTIONEN.TOptionsAuctionStartPromptToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x22EE: ('OptionsContextHintsEnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsContextHintsEnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x230E: ('OptionsAnimationsEnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsAnimationsEnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x232E: ('OptionsGameSpeedSliderVMT', 62, (
        'OPTIONEN.TOptionsGameSpeedSlider.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapSlider.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TSliderCallbacks.OnArrowPress',
        'DATEN.TSliderCallbacks.OnRelease', 'DATEN.TSliderCallbacks.OnPageStep',
    )),
    0x2356: ('OptionsDisastersEnabledToggleVMT', 280, (
        'OPTIONEN.TOptionsDisastersEnabledToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange',
    )),
    0x2376: ('OptionsOwnershipOverlayToggleVMT', 280, (
        'OPTIONEN.TOptionsOwnershipOverlayToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x2396: ('OptionsDamageOverlayToggleVMT', 280, (
        'OPTIONEN.TOptionsDamageOverlayToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x23B6: ('OptionsNoOverlayToggleVMT', 280, (
        'OPTIONEN.TOptionsNoOverlayToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange',
    )),
    0x3E4E: ('ProgressPercentIndicatorVMT', 23, (
        'UIBASE.TBitmapControlBase.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'UIBASE.TBitmapPercentIndicator.Draw',
        'UIBASE.TBitmapControl.RestoreBackground',
    )),
    0x324A: ('FinanceMenuButtonVMT', 278, (
        'GELDMENU.TFinanceMenuButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x326E: ('FinanceValueToggleVMT', 280, (
        'GELDMENU.TFinanceValueToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange')),
    0x1492: ('LabelVMT2', 271, (
        'UIBASE.TBitmapControlBase.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TLabelCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground')),
    0x150A: ('MainCompassToggleVMT', 280, (
        'SCHIRM.TMainCompassToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TAlternateToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TAlternateToggleCallbacks.OnStateChange')),
    0x152A: ('MainCloseButtonVMT', 278, (
        'SCHIRM.TMainCloseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x154E: ('MainMinimizeButtonVMT', 278, (
        'SCHIRM.TMainMinimizeButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x178A: ('FileListVMT', 33, (
        'DATMENU.TFileList.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TListCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TListCallbacks.OnSelectionChange',
        'DATMENU.TFileList.HandlePointerEvent')),
    0x17AE: ('FileListUpButtonVMT', 278, (
        'DATMENU.TFileListUpButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x17D2: ('FileListDownButtonVMT', 278, (
        'DATMENU.TFileListDownButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x17F6: ('FileNameInputVMT', 275, (
        'DATMENU.TFileNameInput.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TTextInputCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground')),
    0x18FA: ('CompassSouthToggleVMT', 280, (
        'KOMPASS.TCompassSouthToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange')),
    0x191A: ('CompassEastToggleVMT', 280, (
        'KOMPASS.TCompassEastToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange')),
    0x193A: ('CompassNorthToggleVMT', 280, (
        'KOMPASS.TCompassNorthToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange')),
    0x195A: ('CompassWestToggleVMT', 280, (
        'KOMPASS.TCompassWestToggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TToggleCallbacks.OnStateChange')),
    0x197A: ('CompassCollapseButtonVMT', 278, (
        'KOMPASS.TCompassCollapseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x1BC2: ('StartLoadButtonVMT', 278, (
        'START.TStartLoadButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x1E52: ('LoaderMapListVMT', 33, (
        'LADEN.TLoaderMapList.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TListCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TListCallbacks.OnSelectionChange',
        'LADEN.TLoaderMapList.HandlePointerEvent')),
    0x1E76: ('LoaderUpButtonVMT', 278, (
        'LADEN.TLoaderUpButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x1E9A: ('LoaderDownButtonVMT', 278, (
        'LADEN.TLoaderDownButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x1EBE: ('LoaderCancelButtonVMT', 278, (
        'LADEN.TLoaderCancelButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x1EE2: ('LoaderLoadButtonVMT', 278, (
        'LADEN.TLoaderLoadButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x23D6: ('ScoreCloseButtonVMT', 278, (
        'HIGHSCOR.THighScoreCloseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x23FA: ('ScoreBackButtonVMT', 278, (
        'HIGHSCOR.THighScoreBackButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x241E: ('ScoreClearButtonVMT', 278, (
        'HIGHSCOR.THighScoreClearButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x2442: ('ScoreCategory1VMT', 282, (
        'HIGHSCOR.THighScoreCategory1Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange')),
    0x2462: ('ScoreCategory2VMT', 282, (
        'HIGHSCOR.THighScoreCategory2Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange')),
    0x2482: ('ScoreCategory3VMT', 282, (
        'HIGHSCOR.THighScoreCategory3Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange')),
    0x24A2: ('ScoreCategory4VMT', 282, (
        'HIGHSCOR.THighScoreCategory4Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange')),
    0x24C2: ('ScoreCategory5VMT', 282, (
        'HIGHSCOR.THighScoreCategory5Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange')),
    0x24E2: ('ScoreCategory6VMT', 282, (
        'HIGHSCOR.THighScoreCategory6Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange')),
    0x2502: ('ScoreCategory0VMT', 282, (
        'HIGHSCOR.THighScoreCategory0Toggle.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TExtendedToggleCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TExtendedToggleCallbacks.OnStateChange')),
    0x2522: ('EndingResumeButtonVMT', 278, (
        'SCHLUSS.TEndingResumeButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x2546: ('EndingScoresButtonVMT', 278, (
        'SCHLUSS.TEndingScoresButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x256A: ('EndingQuitButtonVMT', 278, (
        'SCHLUSS.TEndingQuitButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x258E: ('EndingStartMenuButtonVMT', 278, (
        'SCHLUSS.TEndingStartMenuButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
    0x25B2: ('EndingCloseButtonVMT', 278, (
        'SCHLUSS.TEndingCloseButton.Activate', 'UIBASE.TBitmapControl.Enable',
        'UIBASE.TBitmapControl.Disable', 'DATEN.TButtonCallbacks.Draw',
        'UIBASE.TBitmapControl.RestoreBackground', 'DATEN.TButtonCallbacks.HandleMouseDown',
        'DATEN.TButtonCallbacks.HandleMouseUp')),
}

def chunks(image) -> list[tuple[int, bytes]]:
    data = image.data_segment().data[:GAME_DATA_END]
    # Keep complete VMTs together across presentation boundaries.
    found = []
    offset = 0
    while offset < len(data):
        size = 6 * CHUNK if offset == 0x1A00 else 2 * CHUNK if offset == 0x1600 else CHUNK
        found.append((offset, data[offset:offset + size]))
        offset += size
    return found


def _rows(blob) -> str:
    rows = ""
    line = "    "
    for index, byte in enumerate(blob):
        token = f"${byte:02X}" + ("," if index < len(blob) - 1 else "")
        if len(line) + len(token) > 96:
            rows += line.rstrip() + "\n"
            line = "    "
        line += token + " "
    rows += line.rstrip()
    return rows.rstrip()


def _decl(name, blob) -> str:
    return (
        f"{{ data segment offset, {len(blob)} bytes }}\n"
        f"{name}: array[0..{len(blob) - 1}] of Byte = (\n{_rows(blob)});"
    )


def _rows(blob) -> str:
    rows = ""
    line = "    "
    for index, byte in enumerate(blob):
        token = f"${byte:02X}" + ("," if index < len(blob) - 1 else "")
        if len(line) + len(token) > 96:
            rows += line.rstrip() + "\n"
            line = "    "
        line += token + " "
    rows += line.rstrip()
    return rows.rstrip()


def _data_last_index(name: str, size: int) -> str:
    if name == 'FileEndMenuBoundsBytes':
        assert size == 190, (name, size)
        return '{$IFDEF ENGLISH}205{$ELSE}189{$ENDIF}'
    return str(size - 1)


def _decl(name, blob) -> str:
    bound = _data_last_index(name, len(blob))
    if name == 'FileEndMenuBoundsBytes':
        # English adds the Quit button's two bounds rows before the bottom
        # close buttons. The existing tail includes the first 22 ENDE bytes.
        extra_bounds = struct.pack('<hhhh', 8, 158, 85, 176) * 2
        rows = (_rows(blob[:0x88]) + ',\n{$IFDEF ENGLISH}\n'
                + _rows(extra_bounds) + ',\n{$ENDIF}\n' + _rows(blob[0x88:]))
    elif name == 'GameSaveVersionBytes':
        # This is the existing game save-header string, not a release version.
        # Only its first fractional digit differs in the English game.
        rows = (_rows(blob[:3]) + ',\n{$IFDEF ENGLISH}\n'
                + _rows(b'1.100'[2:3]) + ',\n{$ELSE}\n'
                + _rows(blob[3:4]) + ',\n{$ENDIF}\n' + _rows(blob[4:]))
    else:
        rows = _rows(blob)
    return f"{name}: array[0..{bound}] of Byte = (\n{rows});"


#: Carve named cells out of chunks 0 and 13 so game units can address them at
#: their exact DGROUP offsets (round 661). Every piece stays EVEN-length so
#: DCC 8.0's word-aligned typed-constant emission inserts no padding bytes
#: (probe: 124-byte array followed directly by the next item); scalar cells go
#: through a zero-byte `var absolute` alias of a two-byte pair (round 660/661
#: probes: const order = source order, absolute-of-ident accepted, alias adds
#: no data).
#: absolute data-segment offset: (start, length, name, scalar-alias, type),
#: the fifth element naming the alias's type (default ShortInt). Round 713:
#: TerrainGeneratorMode/TerrainPresetRow/TerrainPresetColumn/GeneratedRiverCount land at the index the original occupied, so the
#: identifier pays the +0xCE class like 0x00A2; LevelingMinHeightSeedByte is its byte view;
#: chunk 0x1200's odd start (0x1273) puts G1341 on 0x1341 exactly.
#: Round 718 scope: the class is the whole early DATAVAL block, not only the
#: named views. seg0-24's landing check (107-immediate census) shows every
#: copy-resident spelling paying reference + 0xCE: 27 cells whose reference
#: addresses run from 0x54 (operand 0x122) through the early block, the two
#: buffer heads PlayerNamesFirstBytes and TileOwnerNamesFirstBytes with counts 2048 and 2304, 0x12bc, plus
#: the element spellings, chunk-array views (actor-processing options, EconomyDifficultyBytes,
#: Data0A00[2], Data1400[120]) and pair aliases over the same bytes, MapFacing
#: included. 0x54fa stays out of the class: MAP BSS, exact at the reference.
#: Historical piece names remain, but set views use the logical DS offsets
#: above; linker displacement must not change which bytes back a view.
SPLITS = {
    0x0000: [(0x0040, 12, "GameModuleNameBytes", None),
             (0x004C, 2, "AccountingScoreBytes", "AccountingScoreInput"),
             (0x004E, 6, "GameSaveVersionBytes", None),
             (0x0054, 2, "ActorProcessingOptionBytes", None),
             (0x0056, 2, "ActorUpdateFlags", "ActorFrameEnabled"),
             (0x0058, 2, "MapOverlayFlags", "OwnershipOverlayFlag"),
             (0x005A, 2, "MusicOptionBytes", None),
             (0x005C, 2, "NewsCategoryFlags01", "NewsCategory0Flag"),
             (0x005E, 2, "NewsCategoryFlags23", "NewsCategory2Flag"),
             (0x0060, 6, "GameFeatureFlags", None),
             (0x0066, 2, "NewsAudioAndPauseFlags", "NewsAudioFlag"),
             (0x0068, 6, "EndingScoreState", None),
             (0x006E, 2, "ScenarioStateFlags", "ScenarioIndex"),
             (0x0070, 12, "EndingFinanceColorState", None),
             (0x007C, 2, "MapFacingStorage", "MapFacing"),
             (0x007E, 8, "FacingRotationKeyBytes", None),
             (0x0086, 2, "TerrainEventFlagBytes", "StormSurgeActive"),
             (0x0088, 2, "TerrainEventTailStorage", None),
             (0x008A, 2, "TerrainGeneratorBytes", "TerrainGeneratorMode", "Word"),
             (0x008C, 2, "EconomyDifficultyBytes", None),
             (0x008E, 2, "TerrainPresetRowBytes", "TerrainPresetRow", "Word"),
             (0x0090, 2, "TerrainPresetColumnBytes", "TerrainPresetColumn", "Word"),
             (0x0092, 2, "GeneratedRiverCountBytes", "GeneratedRiverCount", "Word"),
             (0x0094, 2, "InitialPalmTreeChanceBytes", None),
             (0x0096, 2, "GameSpeedPeriodLowBytes", None),
             (0x0098, 2, "GameSpeedPeriodHighBytes", None),
             (0x009A, 2, "StatusMessageTicksBytes", "StatusMessageTicks", "Word"),
             (0x009C, 2, "UnusedHelpSettingBytes", None),
             (0x009E, 2, "ScheduledEventPhaseBytes", "ScheduledEventPhase", "Word"),
             (0x00A0, 2, "WindowActivationRestoreStorage", None),
             (0x00A2, 2, "LevelingMinHeightSeedBytes", "LevelingMinHeightSeedByte"),
             (0x00A4, 94, "RenderOptionStorage", None),
             (0x0102, 254, "PlayerNamesFirstBytes", None)],
    # G1341's odd-index piece pair is removed: it made DCC insert two zero
    # bytes at constants index 0x1277, shifting every DGROUP address past it
    # (measured on the 01:20 image, built[i+2] == ref[i] for 6912/6912 after
    # that index). An exact landing on odd address 0x1341 needs an odd piece
    # start and pads around it; the cell stays held.
    # Prefix cells 0x59/0x5d/0x5f sit at odd indices, so they keep no alias
    # of their own: read them as MapOverlayFlags[1], NewsCategoryFlags01[1], NewsCategoryFlags23[1]
    # (piece base + 1, same +0xCE class as LevelingMinHeightSeedByte). Piece starts stay even.
    # Round 732: the 032E cells spell by element pass on the piece names
    # (0x0054/0x0055 = actor-processing options, 0x0057..0x0087 from the pair
    # bases, 0x0096/0x009A/0x009E = InitialPalmTreeChanceBytes[2]/[6]/[10], 0x00A6 =
    # RenderOptionStorage[2], 0x12BC = SlopeAndDisplayStorage[18]). PlayerNamesFirstBytes and TileOwnerNamesFirstBytes name the two
    # BlockWrite buffers that cross chunk seams: 0x0102 spans five pieces
    # (0x102..0x902), 0x902 spans six (0x902..0x1202), the head is the
    # spelling target, element pass pending seg0-24's probe.
    0x0800: [(0x0902, 254, "TileOwnerNamesFirstBytes", None)],
    0x1000: [(0x1134, 36, "LastOwnerNameMiddleBytes", None),
             (0x1158, 152, "LastOwnerNameLaterBytes", None),
             (0x11F0, 2, "LastOwnerNameTailBytes", None)],
     0x1200: [(0x128A, 32, "SlopeCornerDeltaMiddleBytes", None),
              (0x12AA, 32, "SlopeAndDisplayStorage", None),
              (0x134A, 32, "ClassSlotsAndTerrainKindStorage", None),
              (0x136A, 32, "AdjacentTerrainKindSetStorage", None)],
    0x1600: [(0x1812, 190, "FileEndMenuBoundsBytes", None),
             (0x18D0, 170, "EndMenuBoundsContinuation", None),
             (0x197A, 36, "MouseTable7", None),
             (0x199E, 30, "NewsCategoryTableStartBytes", None),
             (0x19BC, 4, "NewsCategoryWords15And16Bytes", "NewsCategoryWords15And16", "array[0..1] of Word"),
             (0x19C0, 64, "NewsCategoryWords17To48Bytes", None)],
    0x1A00: [(0x1A00, 142, None, None),
             (0x1A8E, 16, "FourColumnFrameRotationBytes", None),
             (0x1A9E, 24, "SixColumnFrameRotationBytes", None)],
}


NAMED_DATA_PIECES = {
    0x0060: "GameFeatureFlagHeadBytes",
    0x0062: "GameFeatureFlagTailBytes",
    0x0070: "EndingAndBalanceFlagBytes",
    0x0072: "FinanceSelectionFlagBytes",
    0x0074: "PlayerColorOrderBytes",
    0x0800: "PlayerNamesTailBytes",
    0x1000: "TileOwnerNamesLateBytes",
    0x11F2: "LastOwnerNameEndBytes",
    0x1200: "LastOwnerNameFinalBytes",
    0x1202: "TerrainSlopeTableOffsetBytes",
    0x1226: "SlopeCornerDeltaHeadBytes",
    0x12AA: "SlopeCornerDeltaTailBytes",
    0x12BC: "MapImageWidthBytes",
    0x12BE: "MapImageHeightAndMenuBytes",
    0x1320: "DeferBackgroundShowToTimerBytes",
    0x1322: "SelectedMapFileNameBytes",
    0x1330: "StartMenuEconomyLevelSnapshotBytes",
    0x1334: "RenovationPeriodBytes",
    0x133C: "PlayerRatingPenaltyFlagBytes",
    0x133E: "MapOrientationSetFlagBytes",
    0x1340: "ClassCategoryHeadBytes",
    0x134A: "ClassCategoryTailBytes",
    0x134C: "ClassSlotIndexBytes",
    0x1358: "TerrainLikeKindSetHeadBytes",
    0x136A: "TerrainLikeKindSetTailBytes",
    0x1378: "TerrainDisplayKindSetHeadBytes",
    0x13B8: "CoarseEffectTerrainKindBytes",
    0x13D8: "BuildRouteSlopeKindBytes",
    0x13F8: "RestrictedLineTerrainKindHeadBytes",
    0x1418: "RevenueRateCappedBuildingKindBytes",
    0x1438: "ScenarioKindSetBytes",
    0x1478: "ActorCountStorage",
    0x147A: "PlayerNameSelectionStrideBytes",
    0x148E: "WindowGeometryRestoreExclusionBytes",
    0x14CA: "BuildMenuCycleKeyBytes",
    0x14E6: "ModeActivationButtonIndexBytes",
    0x14F8: "ModeDeactivationButtonIndexBytes",
    0x1572: "MainControlLayoutRowBytes",
    0x18D0: "EndMenuBoundsContinuationBytes",
    0x25D6: "SavedGameMarkerText",
    0x328E: "FinanceModeAndTaxCycleBytes",
    0x34B0: "SpawnOffsetBackingBytes",
    0x36A0: "EventSiteBackingBytes",
    0x3CF4: "TerrainPathPointBoundsBytes",
    0x3DCE: "SoundReplayDelayHeadBytes",
    0x3E24: "SoundLoadedFlagBytes",
}


def _data_layout(image):
    found = chunks(image)
    decls: list[str] = []
    aliases: list[str] = []
    refs: list[str] = []
    total = 0
    owners: list[tuple[int, int, str]] = []
    vmt_cuts = {edge for address, (_, _, slots) in CONTROL_VMTS.items()
                for edge in (address, address + 8 + 4 * len(slots))}

    def emit(name: str, address: int, blob: bytes) -> None:
        cuts = sorted({0, len(blob)} | {
            view - address for view in (*LOGICAL_VIEWS, *UNIT_VIEWS, *vmt_cuts)
            if address < view < address + len(blob)
        })
        assert all(cut % 2 == 0 for cut in cuts), (name, cuts)
        for first, last in zip(cuts, cuts[1:]):
            part = name if len(cuts) == 2 else f"{name}_L{first:04X}"
            if address + first in UNIT_VIEWS:
                # A piece start keeps its own name: its aliases point at it.
                assert first > 0, (name, hex(address))
            part = NAMED_DATA_PIECES.get(address + first, part)
            if address + first in CONTROL_VMTS:
                view, instance_size, slots = CONTROL_VMTS[address + first]
                part = view + "Storage"
                assert last - first == 8 + 4 * len(slots), (view, first, last)
                assert blob[first:first + 8] == struct.pack(
                    '<HHI', instance_size, -instance_size & 0xFFFF, 0), view
                vmt_type = f'TControlVMT{len(slots)}'
                if address + first in COMPILER_CONTROL_TYPES:
                    # The empty record anchors aliases without duplicating the compiler VMT.
                    part = view + 'Anchor'
                    parent, control = COMPILER_CONTROL_TYPES[address + first]
                    decls.append(f'{part}: packed record end = ();\ntype\n'
                                 f'  P{control[1:]} = ^{control};\n'
                                 f'  {control} = object({parent}) end;\nconst')
                else:
                    decls.append(f'{part}: {vmt_type} = (Size:{instance_size}; '
                                 f'NegativeSize:{-instance_size & 0xFFFF}; Parent:0;\n'
                                 f'    Slots:(' + ',\n      '.join('@' + slot for slot in slots) + '));')
                aliases.append(f'  {view}: {vmt_type} absolute {part};')
                aliases.append(f'  Bytes{view}: array[0..{last - first - 1}] of Byte absolute {part};')
                touch = f'Bytes{view}'
            else:
                decls.append(_decl(part, blob[first:last]))
                touch = part
            owners.append((address + first, last - first, part))
            refs.append(f"  b := {touch}[0];\n  b := {touch}[{_data_last_index(touch, last - first)}];")
        if len(cuts) > 2:
            first_owner = next(owner for start, _, owner in owners if start == address)
            aliases.append(f"  {name}: array[0..{len(blob) - 1}] of Byte absolute {first_owner};")

    for offset, blob in found:
        name = f"Data{offset:04X}"
        pieces = SPLITS.get(offset)
        cursor = max(0, GAME_DATA_START - offset)
        total += len(blob) - cursor
        if not pieces:
            assert cursor == 0, name
            emit(name, offset, blob)
            continue
        for split in pieces:
            start_off, length, piece_name, alias = split[:4]
            alias_type = split[4] if len(split) > 4 else "ShortInt"
            rel = start_off - offset
            assert rel >= cursor, (hex(offset), start_off, cursor)
            if rel > cursor:
                pad_name = f"Pad{name}_{cursor:04X}"
                pad = blob[cursor:rel]
                emit(pad_name, offset + cursor, pad)
            piece = blob[rel : rel + length]
            assert len(piece) % 2 == 0, (piece_name, len(piece))
            if piece_name is None:
                piece_name = f"{name}_{rel:04X}"
            emit(piece_name, start_off, piece)
            if alias:
                aliases.append(f"  {alias}: {alias_type} absolute {piece_name};")
                # DCC 8 rejects Byte() casts of an array (Error 61 on
                # TerrainSlopeTableOffsets), so array aliases read their first element, and
                # only get a Byte() when the leaf element is not a Byte.
                if "array[" in alias_type:
                    index = "".join("[0]" for _ in range(alias_type.count("array[")))
                    leaf = alias_type.rsplit("] of ", 1)[-1].strip()
                    expr = f"{alias}{index}"
                    refs.append(f"  b := {expr};" if leaf == "Byte"
                                else f"  b := Byte({expr});")
                elif "set" not in alias_type.lower():
                    # A set cannot cast to Byte; the piece touch above already
                    # keeps its bytes referenced.
                    refs.append(f"  b := Byte({alias});")
            cursor = rel + length
        if cursor < len(blob):
            pad_name = f"Pad{name}_{cursor:04X}"
            pad = blob[cursor:]
            assert len(pad) % 2 == 0, (pad_name, len(pad))
            emit(pad_name, offset + cursor, pad)
    for address, (name, view_type, size) in LOGICAL_VIEWS.items():
        assert size > 0 and GAME_DATA_START <= address and address + size <= GAME_DATA_END, (
            name, address, size)
        backing = next((start, length, owner) for start, length, owner in owners
                       if start <= address < start + length)
        start, length, owner = backing
        assert start == address, (name, backing)
        covered = address
        for part_start, part_size, _ in owners:
            if covered >= address + size:
                break
            if part_start + part_size <= covered:
                continue
            assert part_start == covered, (name, covered, part_start)
            covered += part_size
        assert covered >= address + size, (name, address, size)
        aliases.append(f"  {{ Logical DS ${address:04X}, {size} byte(s), shared storage. }}")
        aliases.append(f"  {name}: {view_type} absolute {owner};")
    owner1600 = next(owner for start, _, owner in owners if start == 0x1600)
    aliases.append(f"  Data1600: array[0..511] of Byte absolute {owner1600};")
    aliases.append("  ClassSlotIndices: GFX.TClassSlotIndices absolute ClassSlotIndexBytes;")
    aliases.append('  ModeBarGeometry: TModeBarGeometry absolute MapImageHeightAndMenuBytes;')
    aliases.append('  BuildMenuCycleKeys: TBuildMenuCycleKeys absolute BuildMenuCycleKeyBytes;')
    aliases.append('  ConstructionPreviewSprites: TConstructionPreviewSprites absolute TerrainSlopeTableOffsetBytes;')
    for address, (name, _, _) in LOGICAL_VIEWS.items():
        if name == "ResetAmountBuildingKinds":
            scenario_owner = next(owner for start, _, owner in owners if start == address)
            aliases.append("  ScenarioKindSets: packed record ResetAmount, Scenario11Objects: TByteSet; end"
                           f" absolute {scenario_owner};")
    aliases.append("  ActorProcessingOptions: packed record ActorUpdatesEnabled, AnimationsEnabled: Byte; end"
                   " absolute ActorProcessingOptionBytes;")
    aliases.append("  StockInitializedBuildingKinds: TByteSet absolute RevenueRateCappedBuildingKinds;")
    aliases.append("  PackedMapImageDimensions: LongInt absolute MapImageWidthBytes;")
    cells = {owner for _, _, owner in owners}
    for address, (view, size) in UNIT_VIEWS.items():
        assert NAMED_DATA_PIECES[address] in cells and address + size <= GAME_DATA_END, (view, address)
    var_block = ("\n".join(aliases) + "\n") if aliases else ""
    text = (
        "unit DataVal;\n"
        "{ The data segment's initialised bytes, generated by tools/gen_data.py.\n"
        f"  {len(found)} chunks, {total} bytes, read out of the original image and\n"
        "  written back as constants; the reviewed control VMTs use relocated\n"
        "  method pointers. Chunks 0 and 13 carry named pieces (MapFacingStorage/FourColumnFrameRotationBytes/SixColumnFrameRotationBytes)\n"
        "  plus zero-byte `absolute` aliases; typed-constant order is source order\n"
        "  with word alignment (round 660 probes). }\n\n"
        'interface\n\nuses DUMMY, SCHIRM, ENDE, DATEN, UIBASE, SCHLUSS, DATMENU, HIGHSCOR, WASNUN, PAUSE, HELP,\n  INFOBOXU, KOMPASS, LADEN, START, OPTIONEN, UBERMENU, GELDMENU, GFX, CREDIT;\n\n'
        "procedure LoadData;\n\n"
        "type\n"
        "  TByteSet = set of 0..255;\n  TOptionWords = packed record EconomyDifficulty, UnusedOptionWord: Word; end;\n"
        '  TModeButtonBounds = packed record Left, Right: Integer; end;\n'
        '  TModeButtonBoundsTable = array[0..22] of TModeButtonBounds;\n'
        '  TModeBarGeometry = packed record ImageHeight: Word; Bounds: TModeButtonBoundsTable; end;\n'
        '  TBuildMenuCycleKeys = packed record\n'
        '    VisibleRows: array[1..2] of Integer;\n'
        '    PreviousMode, NextMode: array[9..20] of Byte;\n'
        '  end;\n'
        '  TConstructionPreviewSprites = packed record\n'
        '    UnusedPrefix: array[0..8] of Byte;\n'
        '    Base: Byte;\n'
        '  end;\n'
        "  TControlVMT0 = packed record Size, NegativeSize: Word; Parent: LongInt; end;\n"
        "  TControlVMT5 = packed record\n    Size, NegativeSize: Word; Parent: LongInt;\n"
        "    Slots: array[0..4] of Pointer;\n  end;\n"
        "  TControlVMT6 = packed record\n    Size, NegativeSize: Word; Parent: LongInt;\n"
        "    Slots: array[0..5] of Pointer;\n  end;\n"
        "  TControlVMT7 = packed record\n    Size, NegativeSize: Word; Parent: LongInt;\n"
        "    Slots: array[0..6] of Pointer;\n  end;\n"
        "  TControlVMT8 = packed record\n    Size, NegativeSize: Word; Parent: LongInt;\n"
        "    Slots: array[0..7] of Pointer;\n  end;\n\n"
        "const\n  " + "\n  ".join(decls).removesuffix("\nconst") + "\n\n"
        + ("var\n" + var_block + "\n" if aliases else "")
        + "implementation\n\n"
        "{ Compiler calibration entry; not called by the program. }\n"
        "procedure LoadData;\nvar\n  b: Byte;\nbegin\n" + "\n".join(refs) + "\nend;\n\nend.\n"
    )
    return text, total, owners, decls, aliases


def unit_source(image) -> tuple[str, int]:
    """Flat calibration fixture; the program uses distributed_data instead."""
    text, total, *_ = _data_layout(image)
    return text, total


# Compilation dependencies preserve both native code packing and data fixup chains.
DATA_UNIT_ORDER = (
    'STATEIO', 'BACKGROU', 'DUMMY', 'ABRECHNE', 'DATEN', 'BAUMENU',
    'SCHIRM', 'ENDE', 'AUKTION', 'SABOTAGE', 'GFX', 'INFOBOXU', 'DATMENU',
    'KOMPASS', 'MONITOR', 'DARSTELL', 'START', 'LADEN', 'OPTIONEN',
    'HIGHSCOR', 'SCHLUSS', 'GELDMENU', 'WORLDOBJ', 'UBERMENU', 'CREDIT',
    'WASNUN', 'PAUSE', 'HELP', 'ANIM', 'EREIGN', 'OBJEKT', 'SOUND',
    'BAUEN', 'MAP', 'UEMAP2', 'UIBASE',
)


def distributed_data(image):
    """Allocate each native data interval once, beside its control definitions."""
    flat, total, owners, declarations, aliases = _data_layout(image)
    intervals = []
    for address, (parent, _) in sorted(COMPILER_CONTROL_TYPES.items()):
        unit = parent.split('.')[0]
        if not intervals or intervals[-1][1] != unit:
            intervals.append((address, unit))
    assert len(intervals) == len({unit for _, unit in intervals})
    intervals[0] = (GAME_DATA_START, intervals[0][1])
    blocks = {unit: [] for _, unit in intervals}
    mapping = {}
    compatibility_types = []
    compatibility_owners = []
    assert len(owners) == len(declarations)
    for (address, size, name), declaration in zip(owners, declarations):
        unit = next(unit for start, unit in reversed(intervals) if start <= address)
        stop = next((start for start, _ in intervals if start > address), GAME_DATA_END)
        assert address + size <= stop, (name, address, size, stop)
        if address in COMPILER_CONTROL_TYPES:
            parent, control = COMPILER_CONTROL_TYPES[address]
            assert unit == parent.split('.')[0]
            declaration = declaration.replace('object(' + unit + '.', 'object(')
            for typename in (control, 'P' + control[1:]):
                mapping[typename] = unit
                compatibility_types.append(f'  {typename} = {unit}.{typename};')
        blocks[unit].append(declaration)
        mapping[name] = unit
        typename = ('packed record end' if address in COMPILER_CONTROL_TYPES
                    else f'array[0..{_data_last_index(name, size)}] of Byte')
        compatibility_owners.append(f'  {name}: {typename} absolute {unit}.{name};')
    support = flat[flat.index('type\n'):flat.index('\nconst\n')]
    support_names = re.findall(r'^  (\w+)\s*=', support, re.M)
    assert support_names
    for typename in support_names:
        mapping[typename] = 'UIBASE'
    unit_aliases = {}
    dependencies = {}
    for line in aliases:
        if line.lstrip().startswith('{'):
            continue
        match = re.fullmatch(r'\s*(\w+): (.+) absolute (\w+);', line)
        assert match, line
        name, typename, backing = match.groups()
        type_units = re.findall(r'\b([A-Za-z_]\w*)\.', typename)
        assert len(set(type_units)) <= 1, line
        unit = type_units[0].upper() if type_units else mapping[backing]
        assert name not in mapping, name
        mapping[name] = unit
        for support_name in support_names:
            typename = re.sub(r'\b' + support_name + r'\b',
                              support_name if unit == 'UIBASE' else 'UIBASE.' + support_name,
                              typename)
        typename = typename.replace(unit + '.', '')
        target = backing if mapping[backing] == unit else mapping[backing] + '.' + backing
        unit_aliases.setdefault(unit, []).append((name, f'  {name}: {typename} absolute {target};'))
        dependencies.setdefault(unit, set()).update(
            u.upper() for u in re.findall(r'\b([A-Za-z_]\w*)\.', typename + ' ' + target)
            if u.upper() != unit)
    start = flat.index('\ntype\n')
    stop = flat.index('\nvar\n', start)
    compatibility = ('unit DataVal;\n{ Zero-storage compatibility views; allocations live in owner data includes. }\n\n'
                     + flat[flat.index('interface\n'):start] + '\ntype\n'
                     + '\n'.join(f'  {name} = UIBASE.{name};' for name in support_names)
                     + '\n' + '\n'.join(compatibility_types) + '\nvar\n'
                     + '\n'.join(compatibility_owners) + '\n' + flat[stop + len('\nvar\n'):])
    return blocks, mapping, support, unit_aliases, dependencies, compatibility, total


def distribute_sources(files: dict[str, str], image, wrap_uses) -> None:
    """Use owning declarations directly so DCC emits the native relocation chains."""
    blocks, mapping, support, aliases, dependencies, _, _ = distributed_data(image)
    for unit in set(blocks) | set(aliases) | {'UIBASE'}:
        filename = unit + '.PAS'
        source = files[filename]
        assert source.count('\nimplementation\n') == 1, filename
        files[filename] = source.replace('\nimplementation\n',
                                         f'\n{{$I {unit}.INC}}\n\nimplementation\n')
    for filename, source in list(files.items()):
        unit = Path(filename).stem.upper()
        split = source.find('\nimplementation\n')
        split = len(source) if split < 0 else split
        parts = [source[:split], source[split:]]
        needed = [set(dependencies.get(unit, set())), set()]
        for index, text in enumerate(parts):
            def replace_reference(match):
                name = match[1]
                assert name in mapping, (filename, name)
                owner = mapping[name]
                if owner == unit:
                    return name
                needed[index].add(owner)
                return owner + '.' + name
            parts[index] = re.sub(r'\bDataVal\.(\w+)', replace_reference, text, flags=re.I)
        imported = set()
        for index, text in enumerate(parts):
            match = re.search(r'^uses\s+.*?;', text, re.M | re.S | re.I)
            names = [name.strip() for name in match[0][5:-1].replace('\n', ' ').split(',')] if match else []
            names = [name for name in names if name.upper() != 'DATAVAL' and name.upper() not in imported]
            names.extend(sorted(needed[index] - {name.upper() for name in names} - imported - {unit}))
            block = wrap_uses(names) if names else ''
            if match:
                parts[index] = text[:match.start()] + block + text[match.end():]
            elif names:
                assert index == 1, (filename, names)
                parts[index] = text.replace('\nimplementation\n', '\nimplementation\n\n' + block + '\n', 1)
            imported.update(name.upper() for name in names)
        files[filename] = ''.join(parts)
    rank = {unit: index for index, unit in enumerate(DATA_UNIT_ORDER)}
    for current, following in zip(DATA_UNIT_ORDER, DATA_UNIT_ORDER[1:]):
        filename = current + '.PAS'
        interface, implementation = files[filename].split('\nimplementation\n', 1)
        front = re.search(r'^uses\s+.*?;', interface, re.M | re.S | re.I)
        imported = {name.strip().upper() for name in front[0][5:-1].replace('\n', ' ').split(',')} if front else set()
        match = re.search(r'^uses\s+.*?;', implementation, re.M | re.S | re.I)
        names = [name.strip() for name in match[0][5:-1].replace('\n', ' ').split(',')] if match else []
        names = [name for name in names if name.upper() not in imported]
        if following not in imported and following not in {name.upper() for name in names}:
            names.append(following)
        external = [name for name in names if name.upper() not in rank]
        local = sorted((name for name in names if name.upper() in rank), key=lambda name: rank[name.upper()])
        block = wrap_uses([*external, *local])
        if match:
            implementation = implementation[:match.start()] + block + implementation[match.end():]
        else:
            implementation = '\n' + block + '\n' + implementation
        files[filename] = interface + '\nimplementation\n' + implementation
    program = files['HOLIDAY.DPR']
    match = re.search(r'^uses\s+.*?;', program, re.M | re.S)
    assert match
    files['HOLIDAY.DPR'] = (program[:match.start()] + wrap_uses(['Forms', 'WinProcs', *DATA_UNIT_ORDER])
                            + program[match.end():])


def data_includes(blocks, support, aliases) -> dict[str, str]:
    """Extracted bytes stay local, included by their tracked allocation owners."""
    includes = {}
    for unit in sorted(set(blocks) | set(aliases) | {'UIBASE'}):
        text = '{ Local generated data; do not commit. }\n'
        if unit in blocks:
            text += '\nconst\n  ' + '\n  '.join(blocks[unit]).removesuffix('\nconst') + '\n'
        if unit == 'UIBASE':
            text += '\n' + support
        views = [declaration for _, declaration in aliases.get(unit, [])]
        if unit == 'DATEN':
            text += ('\nconst\n  ComputerOpponentCountIndex = 0;\n'
                     '  LastConfiguredActorIndex = 1;\n')
        if unit == 'SCHIRM':
            text += (
                '\ntype\n  TInfoBoxModeLookup = packed record\n'
                '    Prefix: array[0..$17C] of Byte;\n'
                '    ByBuildingClass: array[0..0] of ShortInt;\n'
                '  end;\n'
            )
            views.append('  InfoBoxModeLookup: TInfoBoxModeLookup absolute Data1600;')
        if unit == 'START':
            # The six English additions follow scenario six in native VMT order.
            declarations = []
            extra_views = []
            for scenario in range(8, 14):
                native = f'TNativeStartScenario{scenario}Toggle'
                backing = f'StartScenario{scenario}ToggleVMTAnchor'
                declarations.append(
                    f'const\n  {backing}: packed record end = ();\ntype\n'
                    f'  PNativeStartScenario{scenario}Toggle = ^{native};\n'
                    f'  {native} = object(TStartScenario{scenario}Toggle) end;')
                extra_views.append(
                    f'  StartScenario{scenario}ToggleVMT: UIBASE.TControlVMT6 absolute {backing};')
            text += '\n{$IFDEF ENGLISH}\n' + '\n'.join(declarations) + '\n{$ENDIF}\n'
            views.extend(['{$IFDEF ENGLISH}', *extra_views, '{$ENDIF}'])
        if unit == 'HIGHSCOR':
            # These English-only classes have no MAIN address or byte owner.
            # DCC emits their VMTs in this source order before category zero.
            anchor = '  ScoreCategory0VMTAnchor: packed record end = ();'
            assert text.count(anchor) == 1
            declarations = []
            extra_views = []
            for category in range(8, 14):
                native = f'TNativeHighScoreCategory{category}Toggle'
                backing = f'ScoreCategory{category}VMTAnchor'
                declarations.append(
                    f'  {backing}: packed record end = ();\ntype\n'
                    f'  PNativeHighScoreCategory{category}Toggle = ^{native};\n'
                    f'  {native} = object(THighScoreCategory{category}Toggle) end;\nconst')
                extra_views.append(
                    f'  ScoreCategory{category}VMT: UIBASE.TControlVMT6 absolute {backing};')
            text = text.replace(anchor, '{$IFDEF ENGLISH}\n' + '\n'.join(declarations)
                                + '\n{$ENDIF}\n' + anchor)
            category_zero = '  ScoreCategory0VMT: UIBASE.TControlVMT6 absolute ScoreCategory0VMTAnchor;'
            assert views.count(category_zero) == 1
            position = views.index(category_zero)
            views[position:position] = ['{$IFDEF ENGLISH}', *extra_views, '{$ENDIF}']
        if views:
            text += '\nvar\n' + '\n'.join(views) + '\n'
        if unit == 'DATEN':
            text += (
                '\n'
                'type\n'
                '  TTerrainSlopeHeightTable = array[0..18] of Integer;\n'
                '  TTerrainSlopeHeightView = packed record\n'
                '    LeadWord: Word;\n'
                '    ThirdByte: Byte;\n'
                '    GapByte: Byte;\n'
                '    MidLongInt: LongInt;\n'
                '    Values: TTerrainSlopeHeightTable;\n'
                '  end;\n'
                'const\n'
                '  TerrainSlopeHeightViewSizeCheck = 1 div Ord(SizeOf(TTerrainSlopeHeightView) = 46);\n'
                'var\n'
                '  TerrainSlopeHeights: TTerrainSlopeHeightView absolute RenderOptionStorage;\n'
            )
        if unit == 'SCHIRM':
            text += (
                '\n'
                'type\n'
                '  TMainControlLayoutRow = packed record\n'
                '    HideControl, Left, Top, Width, Height: Integer;\n'
                '  end;\n'
                '  TMainControlLayoutRows = array[0..10] of TMainControlLayoutRow;\n'
                'const\n'
                '  MainControlLayoutSizeCheck = 1 div Ord(SizeOf(TMainControlLayoutRows) = 110);\n'
                'var\n'
                '  MainControlLayoutRows: TMainControlLayoutRows absolute MainControlLayoutRowBytes;\n'
            )
        includes[unit + '.INC'] = text
    return includes


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate local game data includes and DATAVAL.PAS")
    parser.add_argument("--check", action="store_true", help="compare instead of writing")
    args = parser.parse_args()
    blocks, _, support, aliases, _, source, total = distributed_data(decompile.Image(decompile.ORIGINAL))
    outputs = {'DATAVAL.PAS': source, **data_includes(blocks, support, aliases)}
    stale = []
    for name, source in outputs.items():
        path = UNIT.parent / name
        if path.is_file() and path.read_text(encoding="cp1252") == source:
            continue
        stale.append(name)
        if not args.check:
            path.write_text(source, encoding="cp1252")
    if args.check and stale:
        print('stale local data: ' + ', '.join(stale))
        return 1
    print(f"{'checked' if args.check else 'wrote'} {len(outputs)} local data files, {total} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
