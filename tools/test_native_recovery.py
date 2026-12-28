import functools
import unittest
import re
import struct
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / 'original/holiday.exe'
REBUILT = ROOT / 'bin/main/HOLIDAY.EXE'

@functools.cache
def _native_symbols():
    from rebrew.metadata.functions import load_metadata
    return {(va >> 16, va & 0xFFFF): row['symbol']
            for (module, va), row in load_metadata(ROOT).items()
            if module == 'MAIN' and row.get('symbol')}

@functools.cache
def _segment_routines(segment):
    import pascal_source
    return tuple(pascal_source.segment_routines(segment))

def _german(text):
    """*text* as the German edition compiles it: each one-line `{$IFDEF EXPANDED}` call-owner
    guard replaced by its `{$ELSE}` branch."""
    return re.sub(r'\{\$IFDEF EXPANDED\}[^{\n]*\{\$ELSE\}([^{\n]*)\{\$ENDIF\}', r'\1', text)

def _method(cls, method):
    """(local declarations, statements) of form method *cls.method* in its committed unit."""
    import pascal_source
    import unit_names
    unit = unit_names.form_unit(cls)[1]
    text = next(full for header, full in pascal_source.routines((ROOT / 'src/main' / f'{unit}.PAS').read_text(encoding='latin-1'))
                if re.match(rf'(?i)procedure\s+{cls}\.{method}\b', header))
    words, starts = pascal_source.tokens(text)
    begin = next(at for at, word in enumerate(words)
                 if word == 'begin' and pascal_source.skip_block(words, at) == len(words) - 1)
    return text[:starts[begin]], text[starts[begin]:]

def _image():
    import decompile
    return decompile.Image(ORIGINAL)

@functools.cache
def _credit_image():
    """Credit is created by an unrecovered dynamic caller, not native startup.

    Compile its current declaration separately without creating it in the game.
    """
    import decompile
    import shutil
    import tempfile
    from rebrew.compiler.delphi16 import compile_ne
    with tempfile.TemporaryDirectory(dir=ROOT / '.scratch') as temporary:
        work = Path(temporary)
        for source in (ROOT / 'src/main').iterdir():
            if source.suffix.upper() in {'.PAS', '.RES', '.INC'}:
                shutil.copyfile(source, work / source.name)
        probe = work / 'LAYOUT.DPR'
        probe.write_text('program LAYOUT;\nuses Forms,CREDIT;\n'
                         'var CreditWindow:TCreditform;\nbegin\n'
                         ' Application.CreateForm(TCreditform,CreditWindow);\nend.\n')
        return decompile.Image(compile_ne(probe, workdir=work / 'build', extra_args=['-$S-']).exe_path)

def _game_pool_base(data):
    """Locate the backing and check every byte outside the relocated VMT slots."""
    from gen_data import CONTROL_VMTS
    native = _image().data_segment().data
    anchor = native[0x40:min(CONTROL_VMTS, default=0x3E6A)]
    assert data.count(anchor) == 1, 'game data backing is absent or ambiguous'
    base = data.index(anchor)
    cursor = 0x40
    spans = []
    for address, (_, _, slots) in sorted(CONTROL_VMTS.items()):
        spans.append((cursor, address + 8))
        cursor = address + 8 + 4 * len(slots)
    spans.append((cursor, 0x3E6A))
    for first, last in spans:
        actual = base + first - 0x40
        assert data[actual:actual + last - first] == native[first:last], hex(first)
    return base


@functools.cache
def _linked_symbols():
    """Calibrate operand owners from a fresh map of the exact tested image."""
    import tempfile
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.formats.ne_loader import read_ne_header
    with tempfile.TemporaryDirectory(dir=ROOT / '.scratch') as temporary:
        result = compile_ne(ROOT / 'src/main/HOLIDAY.DPR', workdir=Path(temporary),
                            extra_args=['-$S-', '-GS', '-GD'], map_file=True)
        assert result.exe_path.read_bytes() == REBUILT.read_bytes(), 'rebuilt image is stale'
        mapping = result.map_path.read_text()
    _, header = read_ne_header(REBUILT.read_bytes())
    scopes = [(int(segment, 16) - 1, int(offset, 16), int(length, 16), unit.upper())
              for segment, offset, length, unit in re.findall(
                  r'^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H\s+(\S+)\s+CODE\s*$',
                  mapping, re.M)]
    symbols = {}
    for owner, start, _, unit in scopes:
        symbols.setdefault(f'{unit}.$CODE', set()).add((owner, start))
    for segment, offset, name in re.findall(r'^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$', mapping, re.M):
        address = (int(segment, 16) - 1, int(offset, 16))
        symbols.setdefault(name, set()).add(address)
        for owner, start, length, unit in scopes:
            if address[0] == owner and start <= address[1] < start + length:
                symbols.setdefault(f'{unit}.{name}', set()).add(address)
    if any(name not in symbols for name in (
            'MapFacing', 'CalendarStateVMT', 'CreditCloseButtonVMT',
            'ProgressPercentIndicatorVMT')):
        # A unit with no linked code loses its data publics in DCC's map. Bind
        # its views through a fresh compiler map of the checked backing.
        import decompile
        import shutil
        from gen_data import DATA_UNIT_ORDER, GAME_DATA_START, GAME_DATA_END, distributed_data
        data = decompile.Image(REBUILT).segments[header.autodata_segment - 1].data
        actual_base = _game_pool_base(data)
        with tempfile.TemporaryDirectory(dir=ROOT / '.scratch') as calibration_dir:
            work = Path(calibration_dir)
            for unit in (ROOT / 'src/main').iterdir():
                if unit.suffix.upper() in {'.PAS', '.RES', '.INC'}:
                    shutil.copyfile(unit, work / unit.name)
            # Compatibility views must use the current owning declarations.
            compatibility = distributed_data(decompile.Image(ORIGINAL))[5]
            (work / 'DATAVAL.PAS').write_text(compatibility, encoding='cp1252')
            program = work / 'DATAREG.DPR'
            # Retain the compiler-owned tables used by finance and compass construction.
            program.write_text('program DATAREG;uses Forms,WinProcs,\n'
                               + ',\n'.join((*DATA_UNIT_ORDER, 'DATAVAL'))
                               + ';\nprocedure RetainControlTables;\n'
                               'const AnchorSizeCheck=1 div Ord(SizeOf(LabelVMT2Anchor)=0);\n'
                               ' NativeTableCheck=1 div Ord((SizeOf(CalendarStateVMTAnchor)+\n'
                               '  SizeOf(CreditCloseButtonVMTAnchor)+SizeOf(ProgressPercentIndicatorVMTAnchor))=0);\n'
                               ' MainAnchorCheck=1 div Ord((SizeOf(MainCompassToggleVMTAnchor)+\n'
                               '  SizeOf(MainCloseButtonVMTAnchor)+SizeOf(MainMinimizeButtonVMTAnchor))=0);\n'
                               ' MenuAnchorCheck=1 div Ord(SizeOf(FinanceMenuButtonVMTAnchor)=0);\n'
                               ' ValueAnchorCheck=1 div Ord(SizeOf(FinanceValueToggleVMTAnchor)=0);\n'
                               ' CompassAnchorCheck=1 div Ord((SizeOf(CompassSouthToggleVMTAnchor)+\n'
                               '  SizeOf(CompassEastToggleVMTAnchor)+SizeOf(CompassNorthToggleVMTAnchor)+\n'
                               '  SizeOf(CompassWestToggleVMTAnchor)+SizeOf(CompassCollapseButtonVMTAnchor))=0);\n'
                               ' LoaderAnchorCheck=1 div Ord((SizeOf(LoaderMapListVMTAnchor)+SizeOf(LoaderUpButtonVMTAnchor)+\n'
                               '  SizeOf(LoaderDownButtonVMTAnchor)+SizeOf(LoaderCancelButtonVMTAnchor)+\n'
                               '  SizeOf(LoaderLoadButtonVMTAnchor))=0);\n'
                               ' ScoreAnchorCheck=1 div Ord((\n'
                               '  SizeOf(ScoreCloseButtonVMTAnchor)+\n'
                               '  SizeOf(ScoreBackButtonVMTAnchor)+\n'
                               '  SizeOf(ScoreClearButtonVMTAnchor)+\n'
                               '  SizeOf(ScoreCategory1VMTAnchor)+\n'
                               '  SizeOf(ScoreCategory2VMTAnchor)+\n'
                               '  SizeOf(ScoreCategory3VMTAnchor)+\n'
                               '  SizeOf(ScoreCategory4VMTAnchor)+\n'
                               '  SizeOf(ScoreCategory5VMTAnchor)+\n'
                               '  SizeOf(ScoreCategory6VMTAnchor)+\n'
                               '  SizeOf(ScoreCategory0VMTAnchor))=0);\n'
                               ' OptionsAnchorCheck=1 div Ord((SizeOf(OptionsCloseButtonVMTAnchor)+\n'
                               '  SizeOf(OptionsDoneButtonVMTAnchor)+SizeOf(OptionsScoresButtonVMTAnchor)+\n'
                               '  SizeOf(OptionsCreditsButtonVMTAnchor))=0);\n'
                               ' OptionsSliderAnchorCheck=1 div Ord((\n'
                               '  SizeOf(OptionsMidiVolumeSliderVMTAnchor)+\n'
                               '  SizeOf(OptionsWaveVolumeSliderVMTAnchor)+\n'
                               '  SizeOf(OptionsNewsVolumeSliderVMTAnchor)+\n'
                               '  SizeOf(OptionsGameSpeedSliderVMTAnchor))=0);\n'
                               ' MusicToggleAnchorCheck=1 div Ord((\n'
                               '  SizeOf(OptionsMusicEnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack1EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack2EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack3EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack4EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack5EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack6EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack7EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack1SelectionToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack2SelectionToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack3SelectionToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack4SelectionToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack5SelectionToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack6SelectionToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsTrack7SelectionToggleVMTAnchor))=0);\n'
                               ' SettingsAnchorCheck=1 div Ord((\n'
                               '  SizeOf(OptionsSoundEffectsEnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsNewsAudioEnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsNewsCategory0EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsNewsCategory1EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsNewsCategory2EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsNewsCategory3EnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsAutoFinanceDisplayToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsAuctionStartPromptToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsContextHintsEnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsAnimationsEnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsDisastersEnabledToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsOwnershipOverlayToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsRatingOverlayToggleVMTAnchor)+\n'
                               '  SizeOf(OptionsNoOverlayToggleVMTAnchor))=0);\n'
                               'var FileListProbe:TNativeFileList;FileUpProbe:TNativeFileListUpButton;\n'
                               ' FileDownProbe:TNativeFileListDownButton;FileTextProbe:TNativeFileNameInput;\n'
                               ' LabelProbe:TNativeTextLabel;\n'
                               ' MenuScroll:TNativeMenuScrollBar;MenuRepair:TNativeMenuRepairButton;\n'
                               ' MenuLocate:TNativeMenuLocateButton;MenuDecrease:TNativeMenuDecreaseButton;\n'
                               ' MenuIncrease:TNativeMenuIncreaseButton;MenuClose:TNativeMenuCloseButton;\n'
                               ' CalendarProbe:PNativeCalendarState;\n'
                               ' CreditProbe:TNativeCreditCloseButton;ProgressProbe:TNativeProgressPercentIndicator;\n'
                               ' MainCompass:TNativeMainCompassToggle;\n'
                               ' MainClose:TNativeMainCloseButton;MainMinimize:TNativeMainMinimizeButton;\n'
                               ' MenuProbe:TNativeFinanceMenuButton;\n'
                               ' ValueProbe:TNativeFinanceValueToggle;\n'
                               ' StartYellow:TNativeStartYellowToggle;\n'
                               ' StartOrange:TNativeStartOrangeToggle;\n'
                               ' StartRed:TNativeStartRedToggle;\n'
                               ' StartPurple:TNativeStartPurpleToggle;\n'
                               ' StartPink:TNativeStartPinkToggle;\n'
                               ' StartCyan:TNativeStartCyanToggle;\n'
                               ' StartBlue:TNativeStartBlueToggle;\n'
                               ' StartGreen:TNativeStartGreenToggle;\n'
                               ' StartMode0:TNativeStartMode0Toggle;\n'
                               ' StartMode1:TNativeStartMode1Toggle;\n'
                               ' StartMode2:TNativeStartMode2Toggle;\n'
                               ' StartScenario1:TNativeStartScenario1Toggle;\n'
                               ' StartScenario2:TNativeStartScenario2Toggle;\n'
                               ' StartScenario3:TNativeStartScenario3Toggle;\n'
                               ' StartScenario4:TNativeStartScenario4Toggle;\n'
                               ' StartScenario5:TNativeStartScenario5Toggle;\n'
                               ' StartScenario6:TNativeStartScenario6Toggle;\n'
                               ' StartTerrainPresetRowSlider:TNativeStartTerrainPresetRowSlider;\n'
                               ' StartTerrainPresetColumnSlider:TNativeStartTerrainPresetColumnSlider;\n'
                               ' StartOpponentCountSlider:TNativeStartOpponentCountSlider;\n'
                               ' StartRiverCountSlider:TNativeStartRiverCountSlider;\n'
                               ' StartEconomyLevelSlider:TNativeStartEconomyLevelSlider;\n'
                               ' StartGameButton:TNativeStartGameButton;\n'
                               ' StartAuxiliaryButton:TNativeStartAuxiliaryButton;\n'
                               ' StartScenarioModeButton:TNativeStartScenarioModeButton;\n'
                               ' StartLoadButton:TNativeStartLoadButton;\n'
                               ' StartExitButton:TNativeStartExitButton;\n'
                               ' StartTextInput:TNativeStartTextInput;\n'
                               ' EndingResumeButton:TNativeEndingResumeButton;\n'
                               ' EndingScoresButton:TNativeEndingScoresButton;\n'
                               ' EndingQuitButton:TNativeEndingQuitButton;\n'
                               ' EndingStartMenuButton:TNativeEndingStartMenuButton;\n'
                               ' EndingCloseButton:TNativeEndingCloseButton;\n'
                               ' SouthProbe:TNativeCompassSouthToggle;EastProbe:TNativeCompassEastToggle;\n'
                               ' NorthProbe:TNativeCompassNorthToggle;WestProbe:TNativeCompassWestToggle;\n'
                               ' CollapseProbe:TNativeCompassCollapseButton;\n'
                               ' SelectorProbe:TNativeLoaderMapList;UpProbe:TNativeLoaderUpButton;\n'
                               ' DownProbe:TNativeLoaderDownButton;CancelProbe:TNativeLoaderCancelButton;\n'
                               ' LoadProbe:TNativeLoaderLoadButton;\n'
                               ' OptionsSoundEffectsEnabled:TNativeOptionsSoundEffectsEnabledToggle;\n'
                               ' OptionsNewsAudioEnabled:TNativeOptionsNewsAudioEnabledToggle;\n'
                               ' OptionsNewsCategory0Enabled:TNativeOptionsNewsCategory0EnabledToggle;\n'
                               ' OptionsNewsCategory1Enabled:TNativeOptionsNewsCategory1EnabledToggle;\n'
                               ' OptionsNewsCategory2Enabled:TNativeOptionsNewsCategory2EnabledToggle;\n'
                               ' OptionsNewsCategory3Enabled:TNativeOptionsNewsCategory3EnabledToggle;\n'
                               ' OptionsAutoFinanceDisplay:TNativeOptionsAutoFinanceDisplayToggle;\n'
                               ' OptionsAuctionStartPrompt:TNativeOptionsAuctionStartPromptToggle;\n'
                               ' OptionsContextHintsEnabled:TNativeOptionsContextHintsEnabledToggle;\n'
                               ' OptionsAnimationsEnabled:TNativeOptionsAnimationsEnabledToggle;\n'
                               ' OptionsDisastersEnabled:TNativeOptionsDisastersEnabledToggle;\n'
                               ' OptionsOwnershipOverlay:TNativeOptionsOwnershipOverlayToggle;\n'
                               ' OptionsRatingOverlay:TNativeOptionsRatingOverlayToggle;\n'
                               ' OptionsNoOverlay:TNativeOptionsNoOverlayToggle;\n'
                               ' OptionsMusicEnabled:TNativeOptionsMusicEnabledToggle;\n'
                               ' OptionsTrack1Enabled:TNativeOptionsTrack1EnabledToggle;\n'
                               ' OptionsTrack2Enabled:TNativeOptionsTrack2EnabledToggle;\n'
                               ' OptionsTrack3Enabled:TNativeOptionsTrack3EnabledToggle;\n'
                               ' OptionsTrack4Enabled:TNativeOptionsTrack4EnabledToggle;\n'
                               ' OptionsTrack5Enabled:TNativeOptionsTrack5EnabledToggle;\n'
                               ' OptionsTrack6Enabled:TNativeOptionsTrack6EnabledToggle;\n'
                               ' OptionsTrack7Enabled:TNativeOptionsTrack7EnabledToggle;\n'
                               ' OptionsTrack1Selection:TNativeOptionsTrack1SelectionToggle;\n'
                               ' OptionsTrack2Selection:TNativeOptionsTrack2SelectionToggle;\n'
                               ' OptionsTrack3Selection:TNativeOptionsTrack3SelectionToggle;\n'
                               ' OptionsTrack4Selection:TNativeOptionsTrack4SelectionToggle;\n'
                               ' OptionsTrack5Selection:TNativeOptionsTrack5SelectionToggle;\n'
                               ' OptionsTrack6Selection:TNativeOptionsTrack6SelectionToggle;\n'
                               ' OptionsTrack7Selection:TNativeOptionsTrack7SelectionToggle;\n'
                               ' OptionsMidiVolume:TNativeOptionsMidiVolumeSlider;\n'
                               ' OptionsWaveVolume:TNativeOptionsWaveVolumeSlider;\n'
                               ' OptionsNewsVolume:TNativeOptionsNewsVolumeSlider;\n'
                               ' OptionsGameSpeed:TNativeOptionsGameSpeedSlider;\n'
                               ' OptionsClose:TNativeOptionsCloseButton;\n'
                               ' OptionsDone:TNativeOptionsDoneButton;\n'
                               ' OptionsScores:TNativeOptionsScoresButton;\n'
                               ' OptionsCredits:TNativeOptionsCreditsButton;\n'
                               ' Score0:TNativeHighScoreCloseButton;\n'
                               ' Score1:TNativeHighScoreBackButton;\n'
                               ' Score2:TNativeHighScoreClearButton;\n'
                               ' Score3:TNativeHighScoreCategory1Toggle;\n'
                               ' Score4:TNativeHighScoreCategory2Toggle;\n'
                               ' Score5:TNativeHighScoreCategory3Toggle;\n'
                               ' Score6:TNativeHighScoreCategory4Toggle;\n'
                               ' Score7:TNativeHighScoreCategory5Toggle;\n'
                               ' Score8:TNativeHighScoreCategory6Toggle;\n'
                               ' Score9:TNativeHighScoreCategory0Toggle;\n'
                               "begin LoadData;LabelProbe.Initialize('',0,0,0,0,0,0);\n"
                               " FileListProbe.Initialize(nil,0,0,0,0,0,0,0);\n"
                               " FileUpProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " FileDownProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " FileTextProbe.Initialize(0,'',0,0,0,0,0,0);\n"
                               " MenuScroll.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " MenuRepair.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " MenuLocate.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " MenuDecrease.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " MenuIncrease.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " MenuClose.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " CalendarProbe:=New(PNativeCalendarState,Initialize);\n"
                               " CreditProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " ProgressProbe.Initialize(nil,nil,0,0,0,0);\n"
                               " MainCompass.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " MainClose.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " MainMinimize.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " MenuProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " ValueProbe.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartYellow.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartOrange.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartRed.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartPurple.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartPink.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartCyan.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartBlue.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartGreen.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " StartMode0.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartMode1.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartMode2.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartScenario1.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartScenario2.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartScenario3.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartScenario4.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartScenario5.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartScenario6.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " StartTerrainPresetRowSlider.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " StartTerrainPresetColumnSlider.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " StartOpponentCountSlider.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " StartRiverCountSlider.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " StartEconomyLevelSlider.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " StartGameButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " StartAuxiliaryButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " StartScenarioModeButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " StartLoadButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " StartExitButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " StartTextInput.Initialize(0,'',0,0,0,0,0,0);\n"
                               " EndingResumeButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " EndingScoresButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " EndingQuitButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " EndingStartMenuButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " EndingCloseButton.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " SouthProbe.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " EastProbe.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " NorthProbe.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " WestProbe.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " CollapseProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " SelectorProbe.Initialize(nil,0,0,1,0,0,0,0);\n"
                               " UpProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " DownProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " CancelProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " LoadProbe.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " OptionsSoundEffectsEnabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsNewsAudioEnabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsNewsCategory0Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsNewsCategory1Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsNewsCategory2Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsNewsCategory3Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsAutoFinanceDisplay.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsAuctionStartPrompt.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsContextHintsEnabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsAnimationsEnabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsDisastersEnabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsOwnershipOverlay.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsRatingOverlay.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsNoOverlay.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsMusicEnabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack1Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack2Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack3Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack4Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack5Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack6Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack7Enabled.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack1Selection.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack2Selection.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack3Selection.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack4Selection.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack5Selection.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack6Selection.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsTrack7Selection.Initialize(nil,nil,'',0,0,0,0,0,0);\n"
                               " OptionsMidiVolume.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " OptionsWaveVolume.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " OptionsNewsVolume.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " OptionsGameSpeed.Initialize(nil,nil,nil,nil,nil,nil,0,0,0,0);\n"
                               " OptionsClose.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " OptionsDone.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " OptionsScores.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " OptionsCredits.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " Score0.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " Score1.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " Score2.Initialize(nil,nil,'',0,0,0,0,0);\n"
                               " Score3.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " Score4.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " Score5.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " Score6.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " Score7.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " Score8.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               " Score9.Initialize(nil,nil,'',0,0,0,0,0,0,0);\n"
                               "end;\nbegin RetainControlTables;end.\n")
            probe = compile_ne(program, workdir=work / 'build', extra_args=['-$S-', '-GS', '-GD'],
                               map_file=True)
            probe_image = decompile.Image(probe.exe_path)
            _, probe_header = read_ne_header(probe_image.data)
            probe_data = probe_image.segments[probe_header.autodata_segment - 1].data
            probe_base = _game_pool_base(probe_data)
            for segment, offset, name in re.findall(
                    r'^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$',
                    probe.map_path.read_text(), re.M):
                owner, address = int(segment, 16) - 1, int(offset, 16)
                if (owner == probe_header.autodata_segment - 1
                        and probe_base <= address < probe_base + GAME_DATA_END - GAME_DATA_START and name not in symbols):
                    symbols[name] = {(header.autodata_segment - 1, actual_base + address - probe_base)}
        assert 'MapFacing' in symbols, 'compiler calibration did not expose DataVal views'
    # Pair-chain helpers and the slot clearer are private near definitions.
    for unit, names in (
            ('ABRECHNE', ('FindClearGroundAroundFootprint', 'AddTouristTileNearNode', 'RemoveLastStoredTouristTile', 'RandomizeStoredTouristTileVariant', 'AdjustStoredTouristTileCount',
                         'DispatchAccountingTick', 'AdvancePlacementCountdowns',
                         'RunAccountingPhase', 'RunAnnualAccountingRollover', 'CheckScenarioOutcome')),
            ('WORLDOBJ', ('InitializeConstructionFootprint', 'RefreshRegionNodeDistanceLookupsAroundLine', 'ClearStoredNodeTouristTiles')),
            ('DARSTELL', ('RotateTileFrameIndex', 'RenderMapColumns')),
            ('UBERMENU', ('DrawMenuModeHeader', 'TMenuScrollBar.Activate', 'TMenuRepairButton.Activate',
                      'TMenuLocateButton.Activate', 'TMenuDecreaseButton.Activate',
                      'TMenuIncreaseButton.Activate', 'TMenuCloseButton.Activate',
                      'Tumenuform.MenuControlNoOp', 'Tumenuform.HideMenu', 'Tumenuform.ShowMenu',
                      'Tumenuform.LoadMenuText', 'Tumenuform.InitializeMenu',
                      'Tumenuform.ReleaseMenuResources')),
            ('BAUMENU', ('TBaumenue.HitTestBuildMenuControl', 'TBaumenue.LoadBuildMenuCaptionsAndBounds',
                         'TBaumenue.DrawBuildingPreview', 'TBaumenue.DrawBuildingPreviewBackground',
                         'TBaumenue.RestoreBuildMenuControlBitmap', 'TBaumenue.RestoreBuildRotationButton',
                         'TBaumenue.RestoreBuildMenuRect', 'TBaumenue.DrawBuildMenuControlText',
                         'TBaumenue.DrawBuildMenuButtonLabel', 'TBaumenue.DrawSelectedBuildingDetails',
                         'TBaumenue.DrawBuildChoiceRow', 'TBaumenue.DrawBuildMenuChoiceList',
                         'TBaumenue.DrawBuildMenuModeLabels', 'TBaumenue.RestoreBuildMenuCloseButton',
                         'TBaumenue.ReleaseBuildRotationButton', 'TBaumenue.RestoreBuildMenuKeepToolButton',
                         'TBaumenue.RestoreBuildMenuCancelButton', 'TBaumenue.DrawPressedBuildMenuCloseButton',
                         'TBaumenue.DrawPressedBuildRotationButton', 'TBaumenue.DrawPressedBuildMenuKeepToolButton',
                         'TBaumenue.DrawPressedBuildMenuCancelButton', 'TBaumenue.DrawPressedBuildScrollUpButton',
                         'TBaumenue.RestoreBuildScrollUpButton', 'TBaumenue.DrawPressedBuildScrollDownButton',
                         'TBaumenue.RestoreBuildScrollDownButton', 'TBaumenue.SelectBuildChoiceAtListY',
                         'TBaumenue.AddBuildMenuChoice', 'TBaumenue.RemoveBuildMenuChoice',
                         'TBaumenue.RefreshSelectedBuildingPreview', 'TBaumenue.RefreshBuildMenuForActiveTool',
                         'TBaumenue.ShowBuildMenuForActiveTool', 'TBaumenue.CollapseBuildMenu',
                         'TBaumenue.InitializeBuildMenu', 'TBaumenue.ReleaseBuildMenuTables',
                         'TBaumenue.WriteBuildMenuState', 'TBaumenue.ReadBuildMenuState')),
            ('UEMAP2', ('TUebersichtsmap2.HitTestOverviewControl', 'TUebersichtsmap2.OverviewPixelsToMapCell',
                        'TUebersichtsmap2.ProjectOverviewPixelX', 'TUebersichtsmap2.ProjectOverviewPixelY',
                        'TUebersichtsmap2.BlitOverviewTiles', 'TUebersichtsmap2.DrawOverviewOwnershipRelief',
                        'TUebersichtsmap2.DrawOverviewStructureRelief', 'TUebersichtsmap2.DrawOverviewCoarseValues',
                        'TUebersichtsmap2.DrawOverviewStructureClasses', 'TUebersichtsmap2.DrawOverviewTileRatings',
                        'TUebersichtsmap2.DrawOverviewTerrainRelief', 'TUebersichtsmap2.DrawOverviewStructureSlopes',
                        'TUebersichtsmap2.DrawOverviewOwnershipSlopes', 'TUebersichtsmap2.DrawOverviewTerrainSlopes',
                        'TUebersichtsmap2.DrawOverviewViewportOutline', 'TUebersichtsmap2.EraseOverviewViewportOutline',
                        'TUebersichtsmap2.RefreshOverviewMapArea', 'TUebersichtsmap2.RefreshOverviewTileRatingArea',
                        'TUebersichtsmap2.RefreshOverviewPlacementArea', 'TUebersichtsmap2.RefreshOverviewRemovalArea',
                        'TUebersichtsmap2.RefreshOverviewCoarseValueArea', 'TUebersichtsmap2.RefreshOverviewRouteArea',
                        'TUebersichtsmap2.RefreshOverviewChangedArea', 'TUebersichtsmap2.RefreshOverviewLayers1To4Area',
                        'TUebersichtsmap2.RedrawOverviewMapCellRect', 'TUebersichtsmap2.DrawOverviewPixels',
                        'TUebersichtsmap2.DrawOverviewExposedPixels', 'TUebersichtsmap2.RedrawOverviewPixelRect',
                        'TUebersichtsmap2.RedrawOverviewPixelsWithOutline', 'TUebersichtsmap2.DrawOverviewPixelsForActiveLayer',
                        'TUebersichtsmap2.RedrawWholeOverview', 'TUebersichtsmap2.PanOverviewMap',
                        'TUebersichtsmap2.SyncOverviewScrollThumbs', 'TUebersichtsmap2.InitializeOverviewVerticalScroll',
                        'TUebersichtsmap2.SetOverviewVerticalThumb', 'TUebersichtsmap2.GetOverviewVerticalThumbY',
                        'TUebersichtsmap2.OverviewVerticalThumbYToScrollValue', 'TUebersichtsmap2.DrawOverviewVerticalThumb',
                        'TUebersichtsmap2.EraseOverviewVerticalThumb', 'TUebersichtsmap2.StepOverviewVerticalScroll',
                        'TUebersichtsmap2.StartOverviewVerticalScroll', 'TUebersichtsmap2.StopOverviewVerticalScroll',
                        'TUebersichtsmap2.InitializeOverviewHorizontalScroll', 'TUebersichtsmap2.SetOverviewHorizontalThumb',
                        'TUebersichtsmap2.GetOverviewHorizontalThumbX', 'TUebersichtsmap2.OverviewHorizontalThumbXToScrollValue',
                        'TUebersichtsmap2.DrawOverviewHorizontalThumb', 'TUebersichtsmap2.EraseOverviewHorizontalThumb',
                        'TUebersichtsmap2.StepOverviewHorizontalScroll', 'TUebersichtsmap2.StartOverviewHorizontalScroll',
                        'TUebersichtsmap2.StopOverviewHorizontalScroll', 'TUebersichtsmap2.SelectOverviewLayer',
                        'TUebersichtsmap2.RestoreOverviewControlBitmap', 'TUebersichtsmap2.SetOverviewImageBounds',
                        'TUebersichtsmap2.CopyOverviewImageBackground', 'TUebersichtsmap2.LayoutOverviewControls',
                        'TUebersichtsmap2.ResizeOverviewForLayout', 'TUebersichtsmap2.DrawOverviewCloseCaption',
                        'TUebersichtsmap2.CloseOverviewWindow', 'TUebersichtsmap2.ResetOverviewToLargeLayout',
                        'TUebersichtsmap2.ActivateOverviewWindow', 'TUebersichtsmap2.LoadOverviewCaptionsAndBounds',
                        'TUebersichtsmap2.InitializeOverviewWindow', 'TUebersichtsmap2.ReleaseOverviewWindowAssets',
                        'TUebersichtsmap2.WriteOverviewWindowState', 'TUebersichtsmap2.ReadOverviewWindowState')),
            ('MAPTOOLS', ('TryConstructionAtCursor',)),
            ('OPTIONEN', ('TOptionenform.ShowOptionsWindow', 'TOptionenform.CloseOptionsWindow', 'TOptionenform.LoadOptionsText', 'TOptionenform.InitializeOptionsWindow', 'TOptionenform.ReleaseOptionsBitmaps', 'UpdateMusicTrackEnabled', 'SelectMusicTrack', 'TOptionsSoundEffectsEnabledToggle.Activate', 'TOptionsNewsAudioEnabledToggle.Activate', 'TOptionsNewsCategory0EnabledToggle.Activate', 'TOptionsNewsCategory1EnabledToggle.Activate', 'TOptionsNewsCategory2EnabledToggle.Activate', 'TOptionsNewsCategory3EnabledToggle.Activate', 'TOptionsAutoFinanceDisplayToggle.Activate', 'TOptionsAuctionStartPromptToggle.Activate', 'TOptionsContextHintsEnabledToggle.Activate', 'TOptionsAnimationsEnabledToggle.Activate', 'TOptionsDisastersEnabledToggle.Activate', 'TOptionsOwnershipOverlayToggle.Activate', 'TOptionsRatingOverlayToggle.Activate', 'TOptionsNoOverlayToggle.Activate', 'TOptionsMusicEnabledToggle.Activate', 'TOptionsTrack1EnabledToggle.Activate', 'TOptionsTrack2EnabledToggle.Activate', 'TOptionsTrack3EnabledToggle.Activate', 'TOptionsTrack4EnabledToggle.Activate', 'TOptionsTrack5EnabledToggle.Activate', 'TOptionsTrack6EnabledToggle.Activate', 'TOptionsTrack7EnabledToggle.Activate', 'TOptionsTrack1SelectionToggle.Activate', 'TOptionsTrack2SelectionToggle.Activate', 'TOptionsTrack3SelectionToggle.Activate', 'TOptionsTrack4SelectionToggle.Activate', 'TOptionsTrack5SelectionToggle.Activate', 'TOptionsTrack6SelectionToggle.Activate', 'TOptionsTrack7SelectionToggle.Activate', 'TOptionsMidiVolumeSlider.Activate', 'TOptionsWaveVolumeSlider.Activate', 'TOptionsNewsVolumeSlider.Activate', 'TOptionsGameSpeedSlider.Activate', 'TOptionsCloseButton.Activate', 'TOptionsDoneButton.Activate', 'TOptionsScoresButton.Activate', 'TOptionsCreditsButton.Activate')),
            ('BACKGROU', ('RemoveScenarioBuildingChoices',)),
            ('START', ('TStartYellowToggle.Activate', 'TStartOrangeToggle.Activate', 'TStartRedToggle.Activate', 'TStartPurpleToggle.Activate', 'TStartPinkToggle.Activate', 'TStartCyanToggle.Activate', 'TStartBlueToggle.Activate', 'TStartGreenToggle.Activate', 'SelectStartColor', 'TStartTerrainPresetRowSlider.Activate', 'TStartTerrainPresetColumnSlider.Activate', 'TStartOpponentCountSlider.Activate', 'TStartRiverCountSlider.Activate', 'TStartEconomyLevelSlider.Activate', 'TStartGameButton.Activate', 'TStartAuxiliaryButton.Activate', 'TStartScenarioModeButton.Activate', 'TStartLoadButton.Activate', 'TStartExitButton.Activate', 'TStartMode0Toggle.Activate', 'TStartMode1Toggle.Activate', 'TStartMode2Toggle.Activate', 'TStartScenario1Toggle.Activate', 'TStartScenario2Toggle.Activate', 'TStartScenario3Toggle.Activate', 'TStartScenario4Toggle.Activate', 'TStartScenario5Toggle.Activate', 'TStartScenario6Toggle.Activate', 'TStartform.ShowStartWindow', 'TStartform.LoadStartWindowText', 'TStartform.InitializeStartWindow', 'TStartform.ReleaseStartWindowBitmaps')),
            ('ENDE', ('PointInEndMenuRegion', 'TEndeform.RestoreEndMenuButtonBackground',
                      'TEndeform.DrawPressedEndMenuButtonCaption', 'TEndeform.DrawReleasedEndMenuButtonCaption',
                      'TEndeform.RestoreReleasedEndMenuButton', 'TEndeform.DrawPressedEndMenuButton',
                      'TEndeform.DrawEndMenuCaptions')),
            ('SCHIRM', ('TMainCompassToggle.Activate',
                        'TMainCloseButton.Activate', 'TMainMinimizeButton.Activate',
                        'THauptschirm.RedrawMainMap', 'THauptschirm.ShowInfoBoxAtCursor',
                        'THauptschirm.HideMainInfoBox', 'THauptschirm.IslandInfoButtonHook',
                        'THauptschirm.GlobalInfoButtonHook', 'THauptschirm.RefreshMainMapScrollbars',
                        'THauptschirm.RestoreMapScrollbarBackgrounds', 'THauptschirm.SetViewportOriginFromScrollCoordinates',
                        'THauptschirm.SetRoundedViewportOriginFromScrollCoordinates',
                        'THauptschirm.SetScrollCoordinatesFromViewportOrigin', 'THauptschirm.RecenterMainMapViewport',
                        'THauptschirm.ScrollMainMapViewport', 'THauptschirm.InitializeVerticalMapScrollbar',
                        'THauptschirm.SetVerticalMapScrollbarRange', 'THauptschirm.VerticalMapScrollbarThumbY',
                        'THauptschirm.DrawVerticalMapScrollbarThumb', 'THauptschirm.RestoreVerticalMapScrollbarBackground',
                        'THauptschirm.StepVerticalMapScrollbar', 'THauptschirm.InitializeHorizontalMapScrollbar',
                        'THauptschirm.SetHorizontalMapScrollbarRange', 'THauptschirm.HorizontalMapScrollbarThumbX',
                        'THauptschirm.DrawHorizontalMapScrollbarThumb', 'THauptschirm.RestoreHorizontalMapScrollbarBackground',
                        'THauptschirm.StepHorizontalMapScrollbar', 'THauptschirm.ApplyMainWindowLayout',
                        'THauptschirm.RestoreMainWindowImageStrips', 'THauptschirm.DrawMainWindowHeading',
                        'THauptschirm.InitializeMainWindowControls', 'THauptschirm.ActivateMainWindowAfterStartup',
                        'THauptschirm.WriteMainWindowState', 'THauptschirm.ReadMainWindowState')),
            ('GFX', ('TCalendarState.Initialize',
                     'TCalendarState.AdvanceDay', 'TCalendarState.FormatDate',
                     'TCalendarState.GetEarlierMonthName', 'TCalendarState.FormatEarlierYear',
                     'TCalendarState.GetMonthName', 'TCalendarState.FormatYear',
                     'TCalendarState.GetDay', 'TCalendarState.GetMonth',
                     'TCalendarState.GetYear', 'TCalendarState.WriteDate',
                     'TCalendarState.ReadDate')),
            ('GAMELOAD', ('InitializeGameSubsystems',)),
            ('CREDIT', ('TCreditCloseButton.Activate', 'TCreditform.ShowCredits', 'TCreditform.CloseCredits')),
            ('PAUSE', ('TPauseform.ShowPauseWindow', 'TPauseform.ClosePauseWindow')),
            ('DUMMY', ('TDummyForm.InitializeDummyCloseImage', 'TDummyForm.ReleaseDummyCloseImage')),
            ('WASNUN', ('TWasNunForm.LoadProgressMessages', 'TWasNunForm.InitializeProgressWindow',
                        'TWasNunForm.FreeProgressMessageBuffer', 'TWasNunForm.ShowProgressMessage',
                        'TWasNunForm.UpdateProgressPercent', 'TWasNunForm.DrawProgressWindow',
                        'TWasNunForm.ShowProgressWindow', 'TWasNunForm.HideProgressWindow')),
            ('INFOBOXU', ('TInfobox2.DrawInfoBoxTextRow', 'TInfobox2.DrawInfoBoxReleasedButton',
                          'TInfobox2.DrawInfoBoxPressedButton', 'TInfobox2.PlaceInfoBoxButton',
                          'TInfobox2.DrawInfoGroupHeader', 'TInfobox2.DrawInfoGroupFooter',
                          'TInfobox2.DrawInfoGroup', 'TInfobox2.LoadInfoBoxData',
                          'TInfobox2.InitializeInfoBoxEntryBitmaps', 'TInfobox2.UpdateInfoBoxDescriptor',
                          'TInfobox2.DrawVisibleInfoBoxSections', 'TInfobox2.RedrawInfoBox',
                          'TInfobox2.PositionAndShowInfoBox', 'TInfobox2.ShowAtStoredPosition',
                          'TInfobox2.ShowInfoBoxByCursor', 'TInfobox2.HideInfoBox',
                          'TInfobox2.InitializeInfoBox', 'TInfobox2.FreeInfoBoxResources',
                          'TInfobox2.DispatchInfoBoxAction')),
            ('KOMPASS', ('TKompassform.InitializeCompass',
                         'TKompassform.ReleaseCompassWindowResources',
                         'TKompassform.ExpandCompass',
                         'TKompassform.CollapseCompass',
                         'TKompassform.RefreshCompassModeSelection',
                         'TCompassSouthToggle.Activate', 'TCompassEastToggle.Activate',
                         'TCompassNorthToggle.Activate', 'TCompassWestToggle.Activate',
                         'TCompassCollapseButton.Activate')),
            ('LADEN', ('TLadenForm.PopulateMapLoaderList', 'TLadenForm.QueueSelectedMapLoad',
                         'TLadenForm.InitializeMapLoader', 'TLadenForm.CloseMapLoader',
                         'TLoaderMapList.HandlePointerEvent',
                         'TLoaderMapList.Activate',
                         'TLoaderUpButton.Activate', 'TLoaderDownButton.Activate',
                         'TLoaderCancelButton.Activate', 'TLoaderLoadButton.Activate')),
            ('UIBASE', ('TBitmapList.Destroy',)),
            ('GELDMENU', ('TFinanceMenuButton.Activate', 'TFinanceValueToggle.Activate',
                      'TGeldmenuform.HitTestFinanceItem', 'TGeldmenuform.SelectFinanceItemImage',
                      'TGeldmenuform.SelectBitmap', 'TGeldmenuform.GetFinanceItemImageDC',
                      'TGeldmenuform.GetFinanceItemBackgroundDC',
                      'TGeldmenuform.RestoreFinanceItemBackground', 'TGeldmenuform.DrawFinanceText',
                      'TGeldmenuform.RestoreFinanceReleasedItem', 'TGeldmenuform.DrawFinancePressedItem',
                      'TGeldmenuform.SumRecentFinanceHistory', 'TGeldmenuform.GetFinanceAccountValue',
                      'TGeldmenuform.AddFinanceAccountValue', 'TGeldmenuform.RefreshFinanceAccountTotals',
                      'TGeldmenuform.DrawFinanceGraphPoint', 'TGeldmenuform.DrawFinanceGraphLine',
                      'TGeldmenuform.DrawFinanceHistoryGraphs', 'TGeldmenuform.HideFinanceValueControls',
                      'TGeldmenuform.RefreshFinanceValueCaptions', 'TGeldmenuform.RedrawFinanceWindow',
                      'TGeldmenuform.DrawFinanceHeading', 'TGeldmenuform.DrawFinanceMenuSelection',
                      'TGeldmenuform.SetFinanceViewMode', 'TGeldmenuform.RecordFinanceHistorySample',
                      'TGeldmenuform.RefreshFinanceTotalsIfVisible', 'TGeldmenuform.RefreshFinanceSelection',
                      'TGeldmenuform.ClearFinanceAccountValues', 'TGeldmenuform.RollFinanceAccountValues',
                      'TGeldmenuform.DrawFinanceAccountValues', 'TGeldmenuform.DrawFinanceViewLabels',
                      'TGeldmenuform.RefreshFinanceAccountSummary', 'TGeldmenuform.OpenFinanceView',
                      'TGeldmenuform.ShowFinanceWindow', 'TGeldmenuform.CloseFinanceWindow',
                      'TGeldmenuform.LoadFinanceWindowData', 'TGeldmenuform.InitializeFinanceWindow',
                      'TGeldmenuform.ReleaseFinanceWindowResources', 'TGeldmenuform.WriteFinanceWindowState',
                      'TGeldmenuform.ReadFinanceWindowState')),
            ('SESSION', ('WriteWindowStates', 'RestoreWindowStates')),
            ('MODEBAR', ('ActivateMappedModeButton',)),
            ('DATEN', ('AreMapTileLayersClear', 'IsClearRegionRoadTile', 'IsClearFlatWaterTile',
                       'FindClearRegionRoadTileDistance', 'FindClearFlatWaterTileDistance', 'TButtonCallbacks.Draw', 'TButtonCallbacks.HandleMouseDown',
                       'TButtonCallbacks.HandleMouseUp', 'TSliderCallbacks.OnArrowPress',
                       'TSliderCallbacks.OnRelease', 'TSliderCallbacks.OnPageStep',
                       'TLabelCallbacks.Draw', 'TToggleCallbacks.Draw',
                       'TToggleCallbacks.OnStateChange', 'TAlternateToggleCallbacks.Draw',
                       'TAlternateToggleCallbacks.OnStateChange', 'TTextInputCallbacks.Draw',
                       'TListCallbacks.Draw', 'TListCallbacks.OnSelectionChange',
                       'TExtendedToggleCallbacks.Draw', 'TExtendedToggleCallbacks.OnStateChange')),
            ('DATMENU', ('IsValidSaveFileBaseName', 'TFileList.HandlePointerEvent',
                         'TFileList.Activate', 'TFileListUpButton.Activate',
                         'TFileListDownButton.Activate', 'TFileNameInput.Activate',
                         'TDateimenue.RestoreFileMenuRegionBackground',
                         'TDateimenue.DrawPressedFileMenuButtonCaption',
                         'TDateimenue.DrawFileMenuButtonCaption',
                         'TDateimenue.RestoreFileMenuButton',
                         'TDateimenue.DrawPressedFileMenuButton',
                         'TDateimenue.ActivateFileMenuSave',
                         'TDateimenue.LoadSelectedFileMenuGame',
                         'TDateimenue.PopulateFileMenuMapList',
                         'TDateimenue.DrawFileMenuCaptions')),
            ('HELP', ('THelpform.InitializeContextHintWindow', 'THelpform.ReleaseContextHintBitmap',
                      'THelpform.ShowContextHint', 'THelpform.CollapseControlHeight')),
            ('HIGHSCOR', ('THighScoreCloseButton.Activate',
                         'THighScoreBackButton.Activate',
                         'THighScoreClearButton.Activate',
                         'THighScoreCategory1Toggle.Activate',
                         'THighScoreCategory2Toggle.Activate',
                         'THighScoreCategory3Toggle.Activate',
                         'THighScoreCategory4Toggle.Activate',
                         'THighScoreCategory5Toggle.Activate',
                         'THighScoreCategory6Toggle.Activate',
                         'THighScoreCategory0Toggle.Activate',
                         'Thighscoreform.SortAndSaveHighScoreTables',
                         'Thighscoreform.HideHighScoreWindow',
                         'Thighscoreform.RecordCurrentHighScore',
                         'Thighscoreform.RedrawHighScoreRows',
                         'Thighscoreform.ReadHighScoreFiles',
                         'Thighscoreform.WriteHighScoreFiles',
                         'Thighscoreform.ShowHighScoreWindow',
                         'Thighscoreform.LoadHighScoreCaptions',
                         'Thighscoreform.InitializeHighScoreWindow',
                         'Thighscoreform.ReleaseHighScoreWindowBitmaps',
                         'Thighscoreform.ReleaseHighScoreResources',
                         'Thighscoreform.InitializeHighScoreResources')),
            ('EREIGN', ('MatchesActorEventSite',)),
            ('SCHLUSS', ('RebuildRegionChildReferences', 'ReadLodgingNodes', 'ReadFacilityNodes', 'WriteLodgingNodes', 'WriteFacilityNodes', 'ReadPlacementNodes', 'WritePlacementNodes', 'ReadRegionNodes', 'WriteRegionNodes', 'SkipEndingTextLines', 'TEndingResumeButton.Activate', 'TEndingScoresButton.Activate', 'TEndingQuitButton.Activate', 'TEndingStartMenuButton.Activate', 'TEndingCloseButton.Activate', 'TSchlussform.LoadEndingText', 'TSchlussform.InitializeEndingWindow', 'TSchlussform.FreeEndingWindowBitmaps', 'TSchlussform.PlayQuitMovie', 'TSchlussform.ShowQuitMovie', 'TSchlussform.ShowGameOutcomeMovie', 'TSchlussform.ShowEndingSummary', 'TSchlussform.CloseEndingWindow', 'TSchlussform.FinishEndingMovie')),
            ('BAUEN', ('ComputeRandomizedBidBudget', 'ComputeActorAuctionBidLimit', 'MatchesBuildingChoiceRule', 'TryOffsetBuildCoordinate',
                       'TrySelectActorBuildCategory', 'ChooseActorBuildCategory', 'QueueBuildRouteStartsAroundFootprint', 'TryActorConstruction',
                       'ExtendActorBuildRoute', 'SelectQueuedRouteStart', 'TryPrepareQueuedBuildPosition', 'ClassifyBuildRouteTile',
                       'FindActorStartingIsland', 'FindDifferentIslandForActor', 'BalanceActorLoans', 'LoadActorBuildingRules'))):
        source = (ROOT / 'src/main' / (unit + '.PAS')).read_text()
        implementation = source.index('\nimplementation')
        section = re.split(r'Line numbers for ' + re.escape(unit) + r'\(', mapping,
                           flags=re.I)[1].split('Line numbers for')[0]
        points = [(int(line), int(segment, 16) - 1, int(offset, 16))
                  for line, segment, offset in re.findall(r'(\d+) ([0-9A-F]{4}):([0-9A-F]{4})', section)]
        for name in names:
            declaration = re.search(rf'^([ \t]*)(?:procedure|function|constructor|destructor) {re.escape(name)}\b', source[implementation:], re.M)
            assert declaration is not None
            prefix = '\nbegin\n  if (ActorIndex >=' if name == 'ComputeActorAuctionBidLimit' else f'\n{declaration[1]}begin\n'
            if name == 'DispatchAccountingTick':
                prefix = '\nbegin\n  if PCalendarState(GameCalendar)^.GetDay'
            begin = source.index(prefix, implementation + declaration.start()) + 1
            line = source[:begin].count('\n') + 1
            if name == 'TCalendarState.Initialize':
                line = source[:implementation + declaration.start()].count('\n') + 1
            _, segment, offset = min(point for point in points if point[0] >= line)
            symbols[f'{unit}.{name}'] = {(segment, offset)}
            symbols.setdefault(name, set()).add((segment, offset))
    # These private MAP providers have no public symbols; use their own fresh
    # source-line entries rather than inferring identity from similar opcodes.
    source = (ROOT / 'src/main/MAP.PAS').read_text()
    implementation = source.index('\nimplementation')
    line_section = mapping.split('Line numbers for MAP(')[1].split('Line numbers for')[0]
    points = [(int(line), int(segment, 16) - 1, int(offset, 16))
              for line, segment, offset in re.findall(
                  r'(\d+) ([0-9A-F]{4}):([0-9A-F]{4})', line_section)]
    for name in ('LevelCellCornersToHeight', 'SetDirectionalCellSlope', 'AssignRiverTileGraphic', 'StepCellInCardinalDirection',
                 'ChooseRiverSourceCandidate', 'FlattenRiverSourcePair', 'PlaceRiverSourcePair', 'GenerateSingleRiver',
                 'RaiseTerrainVertexFree', 'LowerTerrainVertexFree', 'LevelVertexToHeightFree', 'LevelVertexToHeightWithCost', 'StepVertexTowardHeightWithCost',
                 'ResetMapLayers', 'UpdateAllTerrainSlopes', 'SwapMapCells', 'RaiseRandomTerrainPolygon',
                 'GenerateClosedPathTerrain', 'ScatterTerrainPolygonsInCircle', 'GenerateCentralTerrain', 'GenerateScatteredTerrain',
                 'GenerateRivers', 'PopulateTerrainVariantsAndPalmTrees', 'SmoothTerrainHeights', 'ApplyInitialCoarseMapEffects',
                 'LoadMapDataGrids', 'ReadMapDataGrid'):
        declaration = re.search(rf'^([ \t]*)(?:function|procedure) {name}\b',
                                source[implementation:], re.M)
        assert declaration is not None
        prefix = '\nbegin\n  Assign(MapFile,' if name == 'LoadMapDataGrids' else f'\n{declaration[1]}begin\n'
        begin = source.index(prefix, implementation + declaration.start()) + 1
        line = source[:begin].count('\n') + 1
        _, segment, offset = min(point for point in points if point[0] >= line)
        symbols[f'MAP.{name}'] = {(segment, offset)}
    # These ANIM helpers are private near routines; use their own definition lines.
    source = (ROOT / 'src/main/ANIM.PAS').read_text()
    implementation = source.index('\nimplementation')
    section = mapping.split('Line numbers for ANIM(')[1].split('Line numbers for')[0]
    points = [(int(line), int(segment, 16) - 1, int(offset, 16))
              for line, segment, offset in re.findall(r'(\d+) ([0-9A-F]{4}):([0-9A-F]{4})', section)]
    for name in ('UpdatePlaneAndShadowSprites', 'RefreshActorsForViewRotation', 'LoadAnimationDataTables', 'SortVisibleActorSlots', 'AssignActorSlotFields'):
        declaration = source.index('procedure ' + name, implementation)
        begin = source.index('\nbegin\n', declaration) + 1
        line = source[:begin].count('\n') + 1
        _, segment, offset = min(point for point in points if point[0] >= line)
        symbols[f'ANIM.{name}'] = {(segment, offset)}
    # The layout helper has a native near ABI and no public map symbol.
    source = (ROOT / 'src/main/SCHIRM.PAS').read_text()
    declaration = source.index('procedure ApplyMainControlLayoutRow(', source.index('\nimplementation'))
    begin = source.index('\nbegin\n', declaration) + 1
    line = source[:begin].count('\n') + 1
    section = re.split(r'Line numbers for SCHIRM\(', mapping, flags=re.I)[1].split('Line numbers for')[0]
    points = [(int(row), int(segment, 16) - 1, int(offset, 16))
              for row, segment, offset in re.findall(r'(\d+) ([0-9A-F]{4}):([0-9A-F]{4})', section)]
    _, segment, offset = min(point for point in points if point[0] >= line)
    symbols['SCHIRM.ApplyMainControlLayoutRow'] = {(segment, offset)}
    # Published entries can follow nested bodies and lack unique public map names.
    import decompile
    import unit_names
    raw = decompile.Image(REBUILT)
    for cls in unit_names.FORM_ORDER:
        unit = unit_names.form_unit(cls)[1]
        if unit + '.$CODE' not in symbols:
            continue
        owner = next(iter(symbols[unit + '.$CODE']))[0]
        for name, entry in decompile.published_methods(raw.segments[owner], cls):
            symbols[unit + '.' + cls + '.' + name] = {(owner, entry)}
    # Object methods are private map entries; identify the reviewed VMT providers
    # and constructors from their own definition lines in the compiled source.
    source = (ROOT / 'src/main/UIBASE.PAS').read_text()
    implementation = source.index('\nimplementation')
    section = mapping.split('Line numbers for UIBASE(')[1].split('Line numbers for')[0]
    points = [(int(line), int(segment, 16) - 1, int(offset, 16))
              for line, segment, offset in re.findall(r'(\d+) ([0-9A-F]{4}):([0-9A-F]{4})', section)]
    methods = [('destructor', 'TBitmapControl.Destroy'),
               ('constructor', 'TBitmapControl.Initialize'), ('constructor', 'TBitmapPercentIndicator.Initialize'),
               ('constructor', 'TBitmapButton.Initialize'), ('constructor', 'TBitmapToggle.Initialize'),
               ('constructor', 'TBitmapSlider.Initialize'), ('constructor', 'TTextLabel.Initialize'),
               ('constructor', 'TTextInput.Initialize'),
               ('constructor', 'TBitmapList.Initialize'), ('constructor', 'TExtendedBitmapToggle.Initialize'),
               ('function', 'TBitmapList.HandlePointerEvent'),
               ('function', 'TBitmapList.CanScrollBackward'), ('function', 'TBitmapList.CanScrollForward'), ('procedure', 'TBitmapButton.Draw'),
               ('function', 'TBitmapButton.HandleMouseDown'), ('function', 'TBitmapButton.HandleMouseUp'),
               ('procedure', 'TBitmapSlider.Draw'),
               ('procedure', 'TBitmapSlider.OnArrowPress'), ('procedure', 'TBitmapSlider.OnRelease'),
               ('procedure', 'TBitmapSlider.OnPageStep'), ('procedure', 'TBitmapControl.Draw'),
               ('procedure', 'TBitmapToggle.Draw'), ('procedure', 'TBitmapToggle.OnStateChange'),
               ('procedure', 'TBitmapControl.MarkEnabled'), ('procedure', 'TBitmapControl.MarkDisabled'),
               ('function', 'TBitmapControl.ContainsPoint'), ('function', 'TBitmapList.HasValidSelection'),
               ('function', 'TBitmapToggle.SelectAtPoint'), ('procedure', 'TBitmapToggle.Select'),
               ('function', 'TBitmapToggle.ToggleAtPoint'), ('procedure', 'TBitmapToggle.Toggle'),
               ('procedure', 'TBitmapSlider.BeginInteraction'), ('procedure', 'TBitmapSlider.FinishInteraction'),
               ('function', 'TBitmapSlider.HandleMouseDown'), ('function', 'TBitmapSlider.HandleMouseMove'),
               ('function', 'TBitmapSlider.HandleMouseUp'), ('function', 'TTextInput.HandleKeyDown'),
               ('function', 'TTextInput.HandlePointer'), ('procedure', 'TTextInput.InsertCharacter'),
               ('procedure', 'TBitmapToggle.ClearSelection'),
               ('procedure', 'TTextInput.Draw'), ('procedure', 'TBitmapList.Draw'),
               ('procedure', 'TBitmapList.OnSelectionChange')]
    methods += [('procedure', name) for name in ('TBitmapControlBase.Activate', 'TBitmapControl.Enable',
                                               'TBitmapControl.Disable', 'TBitmapPercentIndicator.Draw', 'TBitmapControl.RestoreBackground')]
    for kind, name in methods:
        declaration = source.index(f'{kind} {name}', implementation)
        line = source[:declaration].count('\n') + 1
        _, segment, offset = min(point for point in points if point[0] >= line)
        symbols[f'UIBASE.{name}'] = {(segment, offset)}
        symbols.setdefault(name, set()).add((segment, offset))
    # Repeated unqualified names in different units are not unique providers.
    unique = {name: next(iter(addresses)) for name, addresses in symbols.items() if len(addresses) == 1}
    return unique, header.autodata_segment - 1


# Native DS cells and their canonical storage owners; record interiors are views.
_LINKED_DATA = {
    0x6338: ('NewsVolume', 0), 0x633A: ('NewsVolume', 2),
    **{0x6EF2 + offset: ('EndingMusicStateView', 8 + offset) for offset in range(7)},
    0x6EFA: ('EndingMusicStateView', 16),
    0x6ED0: ('LoadGameFormPtr', 0),
    0x6F08: ('PlacementHeadOffset', 0), 0x6F0A: ('PlacementHeadSelector', 0),
    0x6514: ('EconomyModelStorage', 0x1E),
    **{0x70A2 + offset: ('AIConstructionStorage', 0x22 + offset) for offset in range(0, 32, 2)},
    **{base + offset: (name, offset) for base, name in (
        (0x70C6, 'AIBuildStateTablePtr'), (0x70CA, 'AITaskStateTablePtr'), (0x70CE, 'AIChosenCategoryTablePtr'), (0x70D2, 'AIBuildBeforeCoverageFlags'),
        (0x70D6, 'AIInitialRouteFlags'), (0x70DA, 'AIChosenBuildingTablePtr'), (0x70DE, 'AIBuildStepStateTablePtr'),
        (0x70EE, 'AIBuildingRulesTablePtr')) for offset in (0, 2)},
    **{0x70E2 + offset: ('AIQueueAndChoiceStorage', offset) for offset in range(0, 12, 2)},
    0x66CA: ('StartFormPtr', 0),
    0x1341: ('ClassCategories', 1), 0x1322: ('SelectedMapFileName', 0),
    0x70A2: ('AIConstructionStorage', 0x22), 0x70CE: ('AIChosenCategoryTablePtr', 0), 0x70D2: ('AIBuildBeforeCoverageFlags', 0),
    0x5528: ('TileRegionIdHalfMap', 0), 0x552C: ('HighestRegionId', 0),
    0x008E: ('TerrainPresetRow', 0), 0x0090: ('TerrainPresetColumn', 0),
    **{0x71F2 + 4 * index: ('MapWorkspacePointers', 4 * index) for index in range(11)},
    **{0x3CF4 + offset: ('TerrainPathPointBounds', offset) for offset in (0, 2, 4, 6, 96, 98, 100, 102)},
    0x5518: ('TileRatingMap', 0), 0x5524: ('CoarseMapValues', 0),
    0x1202: ('TerrainSlopeTableOffsets', 0), 0x1226: ('SlopeCornerHeightDeltas', 0),
    0x1228: ('SlopeCornerHeightDeltas', 2), 0x122A: ('SlopeCornerHeightDeltas', 4),
    0x5500: ('TerrainHeightMap', 0), 0x64BA: ('BlockedTileX', 0), 0x64BC: ('BlockedTileY', 0),
    0x64E2: ('TerrainLowerToZeroCost', 0), 0x64E4: ('TerrainLowerToZeroCost', 2),
    0x64E6: ('TerrainLowerAboveZeroCost', 0), 0x64E8: ('TerrainLowerAboveZeroCost', 2),
    0x64F2: ('PalmRemovalCost', 0), 0x64F4: ('PalmRemovalCost', 2),
    0x64DA: ('TerrainRaiseToOneCost', 0), 0x64DC: ('TerrainRaiseToOneCost', 2),
    0x64DE: ('TerrainRaiseAboveOneCost', 0), 0x64E0: ('TerrainRaiseAboveOneCost', 2),
    0x721E: ('MapWorkspacePointers', 44), 0x7220: ('MapWorkspacePointers', 46),
    0x7222: ('MapWorkspacePointers', 48), 0x7224: ('MapWorkspacePointers', 50),
    0x7226: ('MapWorkspacePointers', 52), 0x722A: ('MapWorkspacePointers', 56),
    0x7228: ('MapWorkspacePointers', 54), 0x722C: ('MapWorkspacePointers', 58), 0x722E: ('MapWorkspacePointers', 60),
    0x7232: ('MapWorkspacePointers', 64), 0x7234: ('MapWorkspacePointers', 66),
    0x008A: ('TerrainGeneratorMode', 0), 0x0092: ('GeneratedRiverCount', 0), 0x0094: ('InitialPalmTreeChance', 0),
    0x74CA: ('Application', 0),
    0x74CC: ('Application', 2),
    0x4DE2: ('GameDataPathHead', 0), 0x4E74: ('TextFilesDirectory', 0), 0x4F98: ('BitmapPathHead', 0),
    0x54FC: ('DisplayWidth', 0), 0x54FE: ('DisplayHeight', 0),
    0x6632: ('NewsMediaNamesPtr', 2), 0x6634: ('NewsTitleTextPtr', 0), 0x6636: ('NewsTitleTextPtr', 2),
    0x663C: ('NewsQueuePtr', 2), 0x6640: ('NewsTemplateTablePtrs', 2),
    0x664A: ('NewsWindowLeft', 0), 0x664C: ('NewsWindowTop', 0),
    0x6650: ('NewsWindowBackgroundBitmap', 0), 0x6652: ('NewsWindowBackgroundBitmap', 2),
    0x6658: ('NewsTitleBackgroundBitmap', 0), 0x665A: ('NewsTitleBackgroundBitmap', 2),
    0x6662: ('NewsMonitorCloseRequested', 0), 0x6663: ('NewsMonitorInputReady', 0),
    0x6666: ('NewsButtonStripBitmap', 0), 0x6668: ('NewsButtonStripBitmap', 2),
    0x666C: ('NewsAnimationBitmap', 0), 0x666E: ('NewsAnimationBitmap', 2),
    0x007C: ('MapFacing', 0),
    0x64BE: ('LocaleModeStorage', 0), 0x6330: ('MidiVolumePercent', 0), 0x6332: ('MidiVolumePercent', 2),
    0x6456: ('BackgroundFormPtr', 0), 0x6516: ('BuildMenuFormPtr', 0), 0x65D6: ('GameCalendar', 0),
    0x6620: ('CompassFormPtr', 0), 0x653A: ('EventClockStorage', 0), 0x653C: ('EventClockStorage', 2),
    0x6628: ('MonitorFormPtr', 0), 0x662D: ('NewsSpeechOpen', 0), 0x662E: ('NewsCenterOnEvent', 0),
    0x6630: ('NewsMediaNamesPtr', 0), 0x6638: ('SelectedNewsIndex', 0), 0x6664: ('LatestNewsSlotIndex', 0),
    0x6676: ('NewsPlaybackStartTick', 0), 0x6678: ('NewsPlaybackStartTick', 2),
    0x667C: ('NewsQueueEmptyFlag', 0), 0x667D: ('NewsAutoPlaybackActive', 0),
    0x6056: ('ActiveMapToolMode', 0), 0x7342: ('WaveMixerHintAndCurrencyStorage', 252),
    0x663A: ('NewsQueuePtr', 0), 0x663E: ('NewsTemplateTablePtrs', 0),
    0x6058: ('SelectedConstructionKindStorage', 0), 0x736A: ('BuildingLongNamesPtr', 0), 0x7362: ('BuildingCategoryNamesPtr', 0),
    0x54E2: ('GraphicResourceStorage', 6), 0x54E6: ('GroundNumberTablePtr', 0),
    0x54EA: ('TerrainPositionPointerStorage', 0), 0x54EE: ('TerrainPositionPointerStorage', 4), 0x54F6: ('BuildingPositionPointerStorage', 0),
    0x5FC0: ('PalmAtlasDC', 0), 0x5FC2: ('HouseAtlasDC', 0), 0x5FE2: ('MainMapCanvasHandle', 0),
    0x6076: ('SpriteDescriptorIndex', 0), 0x6080: ('ProjectedCornerHeight', 0), 0x6081: ('ProjectedSlopeKind', 0),
    0x6084: ('ElevationPixelOffset', 0), 0x6FEA: ('ActorSpriteMetricsTablePtr', 0),
    0x6FFA: ('ProjectedTileRow', 0), 0x6FFC: ('ProjectedTileColumn', 0),
    **{address: ('SpriteRenderScratchStorage', address - 0x7004) for address in range(0x7004, 0x7040, 2)},
    0x00AC: ('RenderOptionStorage', 8), 0x54DE: ('GraphicResourceStorage', 2),
    0x5530: ('ViewportOriginX', 0), 0x5532: ('ViewportOriginY', 0), 0x5534: ('ViewportParityBias', 0),
    0x5FCE: ('GroundAtlasDC', 0), 0x667E: ('SlopeRotationTablePtr', 0), 0x668A: ('RowStepXTablePtr', 0),
    0x668E: ('RowStepYTablePtr', 0), 0x6692: ('ColumnTileXOffsetsPtr', 0), 0x6696: ('RowTileXOffsetsPtr', 0),
    0x669A: ('ColumnTileYOffsetsPtr', 0), 0x669E: ('RowTileYOffsetsPtr', 0),
    0x0072: ('EndingFinanceColorState', 2),
    0x5514: ('TileOwnerIdMap', 0), 0x723A: ('OverviewMapFormPtr', 0),
    0x6F04: ('FinanceMenuFormPtr', 0),
    0x7050: ('EventCompensationAmount', 0), 0x7052: ('EventCompensationAmount', 2), 0x7054: ('EventCompensationEnabled', 0),
    0x705A: ('SabotageEventSlotsOffset', 0), 0x705C: ('SabotageEventSlotsSelector', 0),
    0x7056: ('OilSpillCenterX', 0), 0x7058: ('OilSpillCenterY', 0),
    0x705E: ('BuildingEventSlotsOffset', 0), 0x6512: ('EconomyModelStorage', 0x1C),
    0x7372: ('BuildingAttributesPtr', 0), 0x6F24: ('ActorStatusPtr', 0),
    0x6042: ('WindowDragCursor', 0), 0x6044: ('WindowDragCursor', 2),
    0x6046: ('WindowDragOffset', 0), 0x6048: ('WindowDragOffset', 2),
    0x6609: ('FileMenuStorage', 9),
    0x6F0C: ('RegionHeadOffset', 0), 0x6F0E: ('RegionHeadSelector', 0),
    0x4A82: ('ProgramAndAccountingStorage', 0),
    0x4A84: ('ProgramAndAccountingStorage', 2), 0x4A86: ('ProgramAndAccountingStorage', 4), 0x4A88: ('ProgramAndAccountingStorage', 6),
    0x6EDC: ('MapFileCacheAndOptionsStorage', 8),
    0x4C8A: ('LodgingAccountingCursor', 0),
    0x656E: ('AuctionStateStorage', 0x30), 0x70D6: ('AIInitialRouteFlags', 0),
    0x64CA: ('FinanceParametersStorage', 8), 0x64CC: ('FinanceParametersStorage', 10),
    0x64CE: ('FinanceParametersStorage', 12), 0x64D0: ('FinanceParametersStorage', 14),
    0x6F27: ('ActorLoanRequestFlags', -1),
    0x4C8E: ('FacilityAccountingCursor', 0),
    0x6FB4: ('MenuWindowOffset', 0), 0x6FB8: ('MenuMode', 0),
    0x6FBE: ('MenuSelectedIndex', 0), 0x6FC0: ('MenuEntriesOffset', 0), 0x6FC2: ('MenuEntriesOffset', 2), 0x6FC4: ('MenuLastEntryIndex', 0),
    0x6006: ('SharedBitmapStorage', 0x22), 0x600A: ('SharedBitmapStorage', 0x26),
    0x6F10: ('LodgingHeadOffset', 0), 0x6F12: ('LodgingHeadSelector', 0),
    0x6F14: ('FacilityHeadOffset', 0), 0x6F16: ('FacilityHeadSelector', 0),
    0x6F18: ('PlacementNodeCount', 0), 0x6F1A: ('LodgingCount', 0), 0x6F1C: ('FacilityCount', 0),
    0x7366: ('BuildingShortNamesPtr', 0), 0x736E: ('BuildingPricesPtr', 0),
    0x337C: ('Data3200', 0x17C),
    0x3C2E: ('Data3C00', 0x2E), 0x3C30: ('Data3C00', 0x30),
    0x6F2C: ('ActorLedgerAndWaveStorage', -4), 0x6F2E: ('ActorLedgerAndWaveStorage', -2),
    0x6F30: ('ActorLedgerAndWaveStorage', 0), 0x6F32: ('ActorLedgerAndWaveStorage', 2),
    0x6FBA: ('MenuTextTablePointer', 0), 0x6FBC: ('MenuTextTablePointer', 2), 0x7352: ('SharedTextPointerStorage', 4),
    0x54F2: ('TileRenderDefinitionsPtr', 0),
    0x5504: ('TerrainBaseKindMap', 0), 0x5508: ('StructureTileKindMap', 0), 0x5510: ('TileVisualVariantMap', 0),
    0x6536: ('TimedEventTableStorage', 0), 0x6548: ('AuctionStateStorage', 0xA),
    0x65BC: ('SabotageActionsPtr', 0), 0x550C: ('TerrainSlopeKindMap', 0),
    0x734E: ('SharedTextPointerStorage', 0),
    0x65E8: ('InfoBoxTablesStorage', 0), 0x65F8: ('InfoBoxTablesStorage', 16),
    0x65F0: ('InfoBoxTablesStorage', 8),
    0x1358: ('TerrainLikeStructureKinds', 0), 0x1378: ('TerrainDisplayStructureKinds', 0),
    0x1418: ('StockInitializedBuildingKinds', 0), 0x1438: ('ResetAmountBuildingKinds', 0),
    0x1479: ('Data1400', 0x79), 0x1458: ('ScenarioKindSets', 32),
    0x65DA: ('FontGlyphColumns', 0), 0x65DE: ('FontGlyphAdvances', 0),
    0x65E2: ('FontBitmap', 0), 0x65E6: ('FontCanvasHandle', 0),
    0x6FF4: ('ActorSlotHighWater', 0), 0x6FD6: ('Slots', 0), 0x551C: ('PrimaryActorTileStateMap', 0),
    0x0061: ('GameFeatureFlags', 1), 0x0062: ('GameFeatureFlags', 2),
    0x6340: ('WaveOutputStateStorage', 4), 0x6342: ('WaveOutputStateStorage', 6),
    0x3DCE: ('ReplayDelayTableBase', 0),
    0x14C5: ('Data1400', 0xC5), 0x14D1: ('Data1400', 0xD1),
    0x5FBE: ('MainMenuItemIndex', 0), 0x6334: ('WaveEffectsVolume', 0), 0x6336: ('WaveEffectsVolume', 2),
    0x651A: ('ModeButtonStates', 0), 0x6532: ('MainScreenFormPtr', 0), 0x662C: ('NewsVideoPlaying', 0),
    0x723C: ('SoundReplayCountdownAnchor', -2),
    0x551E: ('PrimaryActorTileStateMap', 2), 0x5520: ('SecondaryActorTileStateMap', 0), 0x5522: ('SecondaryActorTileStateMap', 2),
    0x6FC6: ('CompactActorFrameTablePtr', 0), 0x6FC8: ('CompactActorFrameTablePtr', 2), 0x6FD8: ('Slots', 2),
    0x6FE6: ('ActorSpriteHalfWidth', 0), 0x6FE8: ('SpriteHalfHeightStorage', 0),
    0x6FDA: ('ActorFrameTable', 0), 0x6FDC: ('ActorFrameTable', 2),
    0x6FDE: ('TransitionRowsStorage', 0), 0x6FE0: ('TransitionRowsStorage', 2),
    0x6FE2: ('ActorCoordinateFrameTablePtr', 0), 0x6FE4: ('ActorCoordinateFrameTablePtr', 2), 0x6FEC: ('ActorSpriteMetricsTablePtr', 2),
    0x6FEE: ('SpawnedWhaleCount', 0), 0x6FF0: ('SpawnedSharkCount', 0),
    0x7000: ('VisibleActorsPtr', 0), 0x7002: ('VisibleActorsPtr', 2),
    0x6600: ('FileMenuStorage', 0), 0x65FC: ('InfoBoxFormPtr', 0), 0x6EE0: ('HighscoreFormPtr', 0),
    0x6EE8: ('SelectedHighScoreCategory', 0), 0x6EE2: ('HighscoreFormPtr', 2),
    0x65D8: ('GameCalendar', 2), 0x6EE4: ('HighScoreTablePtr', 0), 0x6EE6: ('HighScoreTablePtr', 2),
    0x6EEA: ('EndingMusicStateView', 0), 0x6EEC: ('EndingMusicStateView', 2), 0x6EEE: ('EndingMusicStateView', 4),
    0x602A: ('LeftScrollPressedBitmap', 0), 0x602E: ('RightScrollPressedBitmap', 0),
    0x6036: ('AdditionalBitmapStorage', 4), 0x603E: ('AdditionalBitmapStorage', 12),
    **{address: ('SharedBitmapStorage', address - 0x5FE4) for address in
       (0x5FE6, 0x5FEA, 0x5FEE, 0x5FF2, 0x5FF6, 0x5FFA, 0x5FFE,
        0x6002, 0x600E, 0x6016, 0x601A, 0x601E, 0x6022, 0x6026)},
    0x6FFE: ('VisibleActorCount', 0),
    0x6FCC: ('InitialEffectTileTravelCount', 0), 0x7040: ('SpawnOriginLowWord', 0), 0x7042: ('SpawnOriginHighWord', 0),
    0x605A: ('HoveredTileX', 0), 0x605C: ('HoveredTileY', 0),
    0x728E: ('WaveMixerHintAndCurrencyStorage', 72), 0x7290: ('WaveMixerHintAndCurrencyStorage', 74),
    0x733A: ('WaveMixerHintAndCurrencyStorage', 244), 0x733C: ('WaveMixerHintAndCurrencyStorage', 246),
    0x733E: ('WaveMixerHintAndCurrencyStorage', 248), 0x7340: ('WaveMixerHintAndCurrencyStorage', 250),
}


def _far_ordinal_import_sites(image):
    import decompile
    from rebrew.formats import ne_loader
    offset, header = ne_loader.read_ne_header(image.data)
    modules = ne_loader.parse_imports(image.data, offset, header)
    out = {}
    for owner, kind, flags, site, module, ordinal in decompile.relocation_records(image):
        if (kind, flags) != (3, 1):
            continue
        data, seen = image.segments[owner].data, set()
        while site != 0xFFFF and site not in seen:
            assert 0 <= site <= len(data) - 2
            seen.add(site)
            identity = (modules[module - 1].module.upper(), ordinal)
            assert out.setdefault((owner, site), identity) == identity
            site = int.from_bytes(data[site:site + 2], 'little')
    return out


def _internal_selector_sites(image, source_owner=0):
    import decompile
    data, sites = image.segments[source_owner].data, {}
    for owner, kind, flags, site, target, _ in decompile.relocation_records(image):
        if owner != source_owner or (kind, flags) != (2, 0):
            continue
        seen = set()
        while site != 0xFFFF:
            assert 0 <= site <= len(data) - 2 and site not in seen
            seen.add(site)
            assert sites.setdefault(site, target - 1) == target - 1
            site = int.from_bytes(data[site:site + 2], 'little')
    return sites


def _resolved_internal_span(image, start, size, source_owner=0):
    """Compare metadata bytes and internal pointer values, retaining selector identities."""
    import decompile
    data, end = image.segments[source_owner].data, start + size
    assert 0 <= start < end <= len(data)
    output, written = list(data[start:end]), {}
    for owner, kind, flags, site, target, addend in decompile.relocation_records(image):
        if owner != source_owner:
            continue
        assert kind in (2, 3, 5) and flags in (0, 1, 7)
        seen = set()
        while site != 0xFFFF:
            width = 4 if kind == 3 else 2
            assert 0 <= site <= len(data) - width and site not in seen
            seen.add(site)
            if site < end and site + width > start:
                assert start <= site and site + width <= end and flags == 0 and kind in (2, 3)
                assert 1 <= target <= len(image.segments)
                selector = [('segment', target, index) for index in range(2)]
                values = list(struct.pack('<H', addend)) + selector if kind == 3 else selector
                for position, value in enumerate(values, site):
                    assert position not in written or written[position] == value
                    written[position] = value
                    output[position - start] = value
            if flags == 7:
                break
            site = int.from_bytes(data[site:site + 2], 'little')
    return output


def _table_targets(image, base, count):
    """Resolve every complete far-pointer slot in an old-object VMT."""
    import decompile
    data = image.data_segment()
    wanted = {base + 8 + 4 * index for index in range(count)}
    resolved = {}
    for source, kind, flags, site, target, addend in decompile.relocation_records(image):
        if source != data.index or kind not in (2, 3) or flags != 0:
            continue
        seen = set()
        while site != 0xFFFF:
            width = 4 if kind == 3 else 2
            assert 0 <= site <= len(data.data) - width and site not in seen
            seen.add(site)
            field = site if kind == 3 else site - 2
            if field in wanted:
                value = (target - 1, addend if kind == 3 else struct.unpack_from('<H', data.data, field)[0])
                assert 0 <= value[0] < len(image.segments)
                assert resolved.setdefault(field, value) == value
            site = struct.unpack_from('<H', data.data, site)[0]
    assert set(resolved) == wanted, (hex(base), resolved)
    return [resolved[base + 8 + 4 * index] for index in range(count)]


def _data_operand_bytes(instructions):
    return {byte for ins in instructions if ins.disp in _LINKED_DATA
            and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:'))
            for byte in range(ins.address + ins.disp_offset,
                              ins.address + ins.disp_offset + ins.disp_size)}


def _assert_data_operands(instructions, actual):
    symbols, data_segment = _linked_symbols()
    for ins in instructions:
        if ins.disp not in _LINKED_DATA or any(
                reg in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:')):
            continue
        assert ins.disp_size == 2
        symbol, addend = _LINKED_DATA[ins.disp]
        segment, address = symbols[symbol]
        assert segment == data_segment, symbol
        position = ins.address + ins.disp_offset
        assert int.from_bytes(actual[position:position + 2], 'little') == address + addend, symbol


def _rebuilt_data():
    import decompile
    from rebrew.formats import ne_loader
    image = decompile.Image(REBUILT)
    _, header = ne_loader.read_ne_header(image.data)
    return image.segments[header.autodata_segment - 1].data

@unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'local original and rebuilt images required')
class NativeRecoveryTest(unittest.TestCase):

    def test_control_segment_is_literal_native(self) -> None:
        import decompile
        native, raw, packaged = _image(), decompile.Image(REBUILT), decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        _linked_symbols()
        self.assertEqual(packaged.segments[24].data, native.segments[24].data)
        self.assertEqual(len(native.segments[24].data), 7430)
        self.assertEqual(len(raw.segments[24].data), 7431)
        self.assertEqual(raw.segments[24].data[-1], 0)
        for image in (raw, packaged):
            self.assertEqual([f.offset for f in decompile.discover(image.segments[24])],
                             [f.offset for f in decompile.discover(native.segments[24])])
        self.assertEqual(len(decompile.discover(native.segments[24])), 49)

    def test_completed_segments_preserve_literal_payloads_and_relocations(self) -> None:
        import decompile
        native, raw, packaged = _image(), decompile.Image(REBUILT), decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        self.assertEqual(symbols['DARSTELL.$CODE'], (10, 2))
        self.assertEqual(symbols['PRINTERS.$CODE'], (10, 0x33CA))
        for owner, stored, linked, count in ((10, 16036, 16036, 22), (17, 35517, 35518, 13),
                                            (18, 24990, 24990, 12), (19, 14811, 14812, 5),
                                            (24, 7430, 7431, 5)):
            with self.subTest(segment=owner):
                self.assertEqual(packaged.segments[owner].data, native.segments[owner].data)
                self.assertEqual(len(native.segments[owner].data), stored)
                self.assertEqual(len(raw.segments[owner].data), linked)
                relocations = [[record for record in decompile.relocation_records(image) if record[0] == owner]
                               for image in (native, packaged)]
                self.assertEqual(len(relocations[0]), count)
                self.assertEqual(relocations[0], relocations[1])
                tables, properties = [], []
                for image in (native, packaged):
                    segment = image.native.segment_records[owner]
                    properties.append((segment.length, segment.min_allocation, segment.flags))
                    start = segment.file_offset + segment.length
                    tables.append(image.data[start:start + 2 + 8 * count])
                self.assertEqual(properties[0], properties[1])
                self.assertEqual(int.from_bytes(tables[0][:2], 'little'), count)
                self.assertEqual(tables[0], tables[1])

    def test_object_slot_reset_and_background_restores_keep_native_bindings(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, packaged = _image(), decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        for owner, offset, size, unit, name in (
                (17, 0x6C5A, 49, 'ANIM', 'ClearToolPreviewActorSlots'),
                (18, 0x1836, 227, 'EREIGN', 'RestoreObjectBackgroundRects'),
                (18, 0x1919, 256, 'EREIGN', 'RestoreSortedObjectBackgroundRects')):
            self.assertEqual(symbols[unit + '.' + name], (owner, offset))
            self.assertEqual(metadata['MAIN', owner * 65536 + offset]['size'], size)
            self.assertEqual(packaged.segments[owner].at(offset, size), native.segments[owner].at(offset, size))
        self.assertNotIn('procedure Far190B', (ROOT / 'src/main/EREIGN.PAS').read_text())
        self.assertNotIn('procedure Far1A08', (ROOT / 'src/main/EREIGN.PAS').read_text())

    def test_start_controls_keep_native_calls_and_loader_class_binding(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, raw = _image(), decompile.Image(REBUILT)
        packaged = decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        reference, actual = native.segments[11].data, packaged.segments[11].data
        self.assertEqual(len(reference), 17387)
        self.assertEqual(len(actual), len(reference))
        self.assertEqual(len(raw.segments[11].data), 17388)
        self.assertEqual(raw.segments[11].data[-1], 0)
        self.assertEqual([f.offset for f in decompile.discover(packaged.segments[11])],
                         [f.offset for f in decompile.discover(native.segments[11])])
        self.assertEqual(len(decompile.discover(native.segments[11])), 38)
        self.assertEqual(_internal_selector_sites(packaged, 11), _internal_selector_sites(native, 11))
        native_imports, actual_imports = _far_ordinal_import_sites(native), _far_ordinal_import_sites(packaged)
        self.assertEqual({site: target for (owner, site), target in actual_imports.items() if owner == 11},
                         {site: target for (owner, site), target in native_imports.items() if owner == 11})
        # The recovered Laden unit restores the native loader class offset.
        for image in (native, raw, packaged):
            data = image.segments[11].data
            owner = _internal_selector_sites(image, 11)[0xC9C]
            self.assertEqual(owner, 7)
            vmt = struct.unpack_from('<H', data, 0xC99)[0]
            self.assertEqual(vmt, 0x3598)
            class_name = struct.unpack_from('<H', image.segments[owner].data, vmt - 24)[0]
            self.assertEqual(image.segments[owner].at(class_name, 11), b'\x0aTLadenForm')
        fields = set()
        calls = [decompile.internal_call_address_targets(image) for image in (native, raw, packaged)]
        sdk_units = {25: 'MPLAYER', 26: 'BUTTONS', 27: 'EXTCTRLS', 28: 'GRAPHICS',
                     29: 'CONTROLS', 30: 'FORMS', 31: 'CLASSES', 32: 'SYSUTILS', 33: 'SYSTEM'}
        checked = 0
        for (owner, site), target in calls[0].items():
            if owner != 11:
                continue
            if target[0] >= 25:
                expected = (symbols[sdk_units[target[0]] + '.$CODE'][0], target[1])
            else:
                row = metadata['MAIN', target[0] * 65536 + target[1]]
                expected = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
            self.assertEqual(calls[1][owner, site], expected, (hex(site), target))
            self.assertEqual(calls[2][owner, site], expected, (hex(site), target))
            fields.update(range(site + 1, site + 5))
            checked += 1
        self.assertEqual(checked, 474)
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))

    def test_map_data_grids_use_native_text_io_and_nested_reader(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native = _image()
        packaged = decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        for offset, size, name in ((0x5653, 110, 'ReadMapDataGrid'),
                                   (0x56CE, 186, 'LoadMapDataGrids'),
                                   (0x5788, 162, 'InitializeMapDataGrids'),
                                   (0x582A, 170, 'ReleaseMapDataGrids')):
            self.assertEqual(symbols['MAP.' + name], (22, offset))
            row = metadata['MAIN', 22 * 65536 + offset]
            self.assertEqual((row['symbol'], row['size']), (name, size))
        native_calls = decompile.internal_call_address_targets(native)
        actual_calls = decompile.internal_call_address_targets(packaged)
        checked = 0
        for (owner, site), target in native_calls.items():
            if owner == 22 and 0x5653 <= site < 0x5788:
                self.assertEqual(target[0], 33)
                self.assertEqual(actual_calls[owner, site], (symbols['SYSTEM.$CODE'][0], target[1]))
                checked += 1
        self.assertEqual(checked, 10)
        for image in (native, packaged):
            body = image.segments[22].at(0x56CE, 186)
            readers = [instruction for instruction in decompile.engine().disasm(body, 0x56CE)
                       if instruction.mnemonic == 'call']
            self.assertEqual(len(readers), 11)
            self.assertEqual({instruction.op_str for instruction in readers}, {'0x5653'})

    def test_start_key_handler_keeps_native_body_and_stock_sdk_providers(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, raw, packaged = _image(), decompile.Image(REBUILT), decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        owner, _ = symbols['START.$CODE']
        methods = [dict(decompile.published_methods(image.segments[segment], 'TStartform'))
                   for image, segment in ((native, 11), (raw, owner))]
        extents = [{f.offset: f.size for f in decompile.discover(image.segments[segment])}
                   for image, segment in ((native, 11), (raw, owner))]
        entry = methods[1]['FormKeyDown']
        self.assertEqual((methods[0]['FormKeyDown'], extents[0][0x4381], extents[1][entry]), (0x4381, 106, 107))
        self.assertEqual(native.native.segment_records[11].min_allocation, 0x4381 + 107)
        reference = native.segments[11].at(0x4381, 106) + b'\0'
        actual = raw.segments[owner].at(entry, 107)
        calls = [decompile.internal_call_address_targets(image) for image in (native, raw, packaged)]
        sdk_units = {29: 'CONTROLS', 30: 'FORMS'}
        fields = set()
        for site in (0x17, 0x22, 0x4F, 0x62):
            target = calls[0][11, 0x4381 + site]
            if target[0] in sdk_units:
                expected = (symbols[sdk_units[target[0]] + '.$CODE'][0], target[1])
            else:
                row = metadata['MAIN', target[0] * 65536 + target[1]]
                expected = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
            for targets in calls[1:]:
                self.assertEqual(targets[owner, entry + site], expected)
            fields.update(range(site + 1, site + 5))
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual(actual[0x1C:0x22], bytes.fromhex('c43eca740657'))
        target = (symbols['FORMS.$CODE'][0], 0x6F58)
        reference = native.segments[30].at(0x6F58, 14)
        actual = raw.segments[target[0]].at(target[1], 14)
        fields = set(range(6, 10))
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual(_far_ordinal_import_sites(native)[30, 0x6F5E], ('USER', 6))
        self.assertEqual(_far_ordinal_import_sites(raw)[target[0], target[1] + 6], ('USER', 6))
        control = symbols['CONTROLS.$CODE'][0]
        self.assertEqual(raw.segments[control].at(0x22C6, 19), native.segments[29].at(0x22C6, 19))
        for method in ('BildMouseDown', 'BildMouseMove', 'BildMouseUp', 'FormKeyDown'):
            packets = []
            for index, (image, segment) in enumerate(((native, 11), (raw, owner))):
                start = methods[index][method]
                sites = [site for (source, site), dest in calls[index].items()
                         if source == segment and start <= site < start + extents[index][start]
                         and dest == ((29 if index == 0 else control), 0x22C6)]
                self.assertEqual(len(sites), 1, method)
                packets.append(image.segments[segment].at(sites[0] - 10, 10))
            self.assertEqual(packets[1], packets[0], method)
        self.assertTrue((ROOT / 'src/main/START.PAS').read_text().startswith('unit Start;'))

    def test_native_units_restore_complete_segment_layout_and_call_bindings(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, raw, packaged = _image(), decompile.Image(REBUILT), decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        calls = [decompile.internal_call_address_targets(image) for image in (native, raw, packaged)]
        sdk_units = {25: 'MPLAYER', 26: 'BUTTONS', 27: 'EXTCTRLS', 28: 'GRAPHICS',
                     29: 'CONTROLS', 30: 'FORMS', 31: 'CLASSES', 32: 'SYSUTILS', 33: 'SYSTEM'}
        checked_calls = 0
        native_relocations = decompile.relocation_records(native)
        checked_relocations = 0
        for segment in range(25):
            with self.subTest(segment=segment):
                reference, actual = native.segments[segment].data, packaged.segments[segment].data
                self.assertEqual(len(actual), len(reference))
                self.assertEqual([f.offset for f in decompile.discover(packaged.segments[segment])],
                                 [f.offset for f in decompile.discover(native.segments[segment])])
                for (owner, site), target in calls[0].items():
                    if owner != segment:
                        continue
                    self.assertEqual(calls[1][owner, site], calls[2][owner, site])
                    if target[0] >= 25:
                        expected = (symbols[sdk_units[target[0]] + '.$CODE'][0], target[1])
                    elif target[0] == 10 and 0x33CA <= target[1] < 0x3EA4:
                        provider_owner, start = symbols['PRINTERS.$CODE']
                        expected = (provider_owner, start + target[1] - 0x33CA)
                    else:
                        row = metadata['MAIN', target[0] * 65536 + target[1]]
                        expected = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
                    self.assertEqual(calls[2][owner, site], expected, (segment, hex(site), target))
                    checked_calls += 1
                self.assertEqual(actual, reference)
                count = sum(row[0] == segment for row in native_relocations)
                tables, properties = [], []
                for image in (native, packaged):
                    record = image.native.segment_records[segment]
                    properties.append((record.length, record.min_allocation, record.flags))
                    start = record.file_offset + record.length
                    tables.append(image.data[start:start + 2 + 8 * count])
                self.assertEqual(properties[0], properties[1])
                self.assertEqual(int.from_bytes(tables[0][:2], 'little'), count)
                self.assertEqual(tables[0], tables[1])
                checked_relocations += count
        self.assertEqual(checked_calls, 10310)
        self.assertEqual(checked_relocations, 569)
        for unit, identifier, start in (('INFOBOXU', 'Infoboxu', 2),
                                         ('KOMPASS', 'Kompass', 0x28BF),
                                         ('LADEN', 'Laden', 0x3578)):
            self.assertTrue((ROOT / f'src/main/{unit}.PAS').read_text().startswith('unit ' + identifier + ';'))
            self.assertEqual(symbols[unit + '.$CODE'], (7, start))
        for unit, identifier, start in (('SCHIRM', 'Schirm', 2), ('ENDE', 'Ende', 0x3334)):
            self.assertTrue((ROOT / f'src/main/{unit}.PAS').read_text().startswith('unit ' + identifier + ';'))
            self.assertEqual(symbols[unit + '.$CODE'], (4, start))
        for unit, identifier, start in (('AUKTION', 'Auktion', 2), ('SABOTAGE', 'Sabotage', 0x2900)):
            self.assertTrue((ROOT / f'src/main/{unit}.PAS').read_text().startswith('unit ' + identifier + ';'))
            self.assertEqual(symbols[unit + '.$CODE'], (5, start))
        self.assertTrue((ROOT / 'src/main/UEMAP2.PAS').read_text().startswith('unit Uemap2;'))
        self.assertEqual(symbols['UEMAP2.$CODE'], (23, 2))
        self.assertEqual(len(decompile.discover(native.segments[23])), 103)
        self.assertEqual(len(raw.segments[23].data), 21384)
        self.assertEqual(raw.segments[23].data[-1], 0)
        self.assertEqual(len(decompile.discover(native.segments[5])), 56)
        self.assertEqual(len(raw.segments[5].data), 15944)
        self.assertEqual(raw.segments[5].data[-1], 0)
        self.assertEqual(len(decompile.discover(native.segments[4])), 88)
        self.assertEqual(len(raw.segments[4].data), 16213)
        self.assertEqual(raw.segments[4].data[-1], 0)
        self.assertEqual(len(decompile.discover(native.segments[7])), 54)
        self.assertEqual(len(raw.segments[7].data), 16297)
        self.assertEqual(raw.segments[7].data[-1], 0)
        for segment, selector_count, import_count in ((3, 437, 23), (10, 331, 53), (16, 507, 13)):
            selectors = _internal_selector_sites(native, segment)
            self.assertEqual(len(selectors), selector_count)
            self.assertEqual(_internal_selector_sites(packaged, segment), selectors)
            imports = [{site: target for (owner, site), target in _far_ordinal_import_sites(image).items()
                        if owner == segment} for image in (native, raw, packaged)]
            self.assertEqual(len(imports[0]), import_count)
            self.assertEqual(imports[0], imports[1])
            self.assertEqual(imports[0], imports[2])
        self.assertEqual(len(raw.segments[8].data), len(native.segments[8].data) + 1)
        self.assertEqual(raw.segments[8].data[-1], 0)
        for unit, cls, identifier in (('DATMENU', 'TDateimenue', 'Datmenu'), ('HIGHSCOR', 'Thighscoreform', 'highscor'),
                                      ('WASNUN', 'TWasNunForm', 'Wasnun'), ('PAUSE', 'TPauseform', 'Pause'),
                                      ('HELP', 'THelpform', 'Help')):
            source = (ROOT / 'src/main' / (unit + '.PAS')).read_text()
            self.assertTrue(source.startswith('unit ' + identifier + ';'))
            self.assertIn(cls + ' = class(TForm)', source)
        self.assertEqual(len(decompile.discover(native.segments[8])), 72)
        self.assertEqual(symbols['PRINTERS.$CODE'], (10, 0x33CA))
        self.assertEqual(len(raw.segments[10].data), 0x3EA4)
        self.assertEqual(metadata['MAIN', 0xA341C]['kind'], 'LIBRARY')
        self.assertNotIn(('MAIN', 0xA1E9E), metadata)
        self.assertEqual(_far_ordinal_import_sites(native)[10, 0x1E9E], ('GDI', 34))
        self.assertEqual(len(decompile.discover(raw.segments[10])), 39)
        self.assertEqual(len(decompile.discover(packaged.segments[10])), 40)
        source = (ROOT / 'src/main/BAUMENU.PAS').read_text()
        self.assertTrue(source.startswith('unit Baumenu;'))
        self.assertEqual(source.count('procedure TBaumenue.CollapseBuildMenu;'), 1)
        self.assertEqual(len(decompile.discover(native.segments[3])), 60)
        self.assertEqual(len(raw.segments[3].data), len(native.segments[3].data) + 1)
        self.assertEqual(raw.segments[3].data[-1], 0)
        self.assertTrue((ROOT / 'src/main/SCHLUSS.PAS').read_text().startswith('unit Schluss;'))
        self.assertEqual(len(decompile.discover(native.segments[13])), 60)
        self.assertEqual(len(raw.segments[13].data), 13062)
        self.assertEqual(raw.segments[13].data[-1], 0)
        for owner, unit, identifier, stored, entries in ((12, 'OPTIONEN', 'Optionen', 13272, 51),
                                                        (14, 'GELDMENU', 'Geldmenu', 15560, 49)):
            self.assertTrue((ROOT / f'src/main/{unit}.PAS').read_text().startswith('unit ' + identifier + ';'))
            self.assertEqual(len(native.segments[owner].data), stored)
            self.assertEqual(len(decompile.discover(native.segments[owner])), entries)
            self.assertEqual(len(raw.segments[owner].data), stored + 1)
            self.assertEqual(raw.segments[owner].data[-1], 0)

    def test_main_scrollbars_call_stock_refresh_with_native_receiver(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, raw = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        reference_calls = decompile.internal_call_address_targets(native)
        actual_calls = decompile.internal_call_address_targets(raw)
        refresh = (symbols['CONTROLS.$CODE'][0], 0x22C6)
        for start in (0x0CF7, 0x147F):
            row = metadata['MAIN', 0x40000 + start]
            owner, actual_start = symbols['SCHIRM.' + row['symbol']]
            size = row['size']
            self.assertEqual(next(f.size for f in decompile.discover(raw.segments[owner])
                                  if f.offset == actual_start), size)
            expected = bytearray(native.segments[4].at(start, size))
            actual = bytearray(raw.segments[owner].at(actual_start, size))
            sites = sorted((site, target) for (segment, site), target in reference_calls.items()
                           if segment == 4 and start <= site < start + size)
            self.assertEqual(len(sites), 6)
            self.assertEqual(sites[-1][1], (29, 0x22C6))
            for site, target in sites:
                delta = site - start
                destination = refresh if target[0] == 29 else symbols[
                    Path(metadata['MAIN', target[0] * 65536 + target[1]]['file']).stem.upper()
                    + '.' + metadata['MAIN', target[0] * 65536 + target[1]]['symbol']]
                self.assertEqual(actual_calls[owner, actual_start + delta], destination)
                expected[delta + 1:delta + 5] = actual[delta + 1:delta + 5] = bytes(4)
            self.assertEqual(actual, expected)

    def test_window_key_forwarders_call_published_main_handler_directly(self) -> None:
        import decompile
        native, raw = _image(), decompile.Image(REBUILT)
        calls = [decompile.internal_call_address_targets(image) for image in (native, raw)]
        main_entry = dict(decompile.published_methods(raw.segments[4], 'THauptschirm'))['FormKeyDown']
        for owner, cls in ((3, 'TBaumenue'), (7, 'TKompassform'),
                           (14, 'TGeldmenuform'), (23, 'TUebersichtsmap2')):
            packets = []
            for index, image in enumerate((native, raw)):
                start = dict(decompile.published_methods(image.segments[owner], cls))['FormKeyDown']
                function = next(f for f in decompile.discover(image.segments[owner]) if f.offset == start)
                target = (4, 0x2E09) if index == 0 else (4, main_entry)
                sites = [site for (segment, site), destination in calls[index].items()
                         if segment == owner and start <= site < function.end and destination == target]
                self.assertEqual(len(sites), 1, cls)
                # Sender, var Key, Shift and main receiver occupy this full packet.
                packets.append(image.segments[owner].at(sites[0] - 21, 21))
            self.assertEqual(packets[0], packets[1], cls)
        self.assertNotIn('procedure Proc4_2E09', (ROOT / 'src/main/SCHIRM.PAS').read_text())
        self.assertEqual(len(decompile.discover(raw.segments[4])), 88)

    def test_window_state_pair_keeps_native_stream_order_and_near_calls(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, raw = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        for name, start, size in (('WriteWindowStates', 0x0799, 318),
                                   ('RestoreWindowStates', 0x08D7, 555)):
            with self.subTest(routine=name):
                self.assertEqual(symbols['SESSION.' + name], (2, start))
                row = metadata['MAIN', 0x20000 + start]
                self.assertEqual((row['symbol'], row['size']), (name, size))
                self.assertEqual(next(f.size for f in decompile.discover(raw.segments[2])
                                      if f.offset == start), size)
                self.assertEqual(raw.segments[2].at(start + size - 3, 3), bytes.fromhex('c20400'))
        self.assertEqual(raw.segments[2].at(0x08D7, 4), bytes.fromhex('c80c0000'))
        expected_callers = None
        for image in (native, raw):
            callers = {0x0799: [], 0x08D7: []}
            for function in decompile.discover(image.segments[2]):
                for ins in decompile.procedure_body(image.segments[2], function):
                    if ins.mnemonic == 'call' and ins.operands[0].imm in callers:
                        callers[ins.operands[0].imm].append(ins.address)
            self.assertEqual([len(sites) for sites in callers.values()], [1, 1])
            if expected_callers is None:
                expected_callers = callers
            else:
                self.assertEqual(callers, expected_callers)
        self.assertEqual(len(decompile.discover(raw.segments[2])), 73)
        self.assertEqual(len(native.segments[2].data), 16195)
        self.assertEqual(len(raw.segments[2].data), 16196)
        self.assertEqual(raw.segments[2].data[-1], 0)
        self.assertTrue((ROOT / 'src/main/UBERMENU.PAS').read_text().startswith('unit ubermenu;'))

    def test_monitor_class_prefix_and_procedure_entries_keep_native_layout(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['MONITOR.$CODE'][0]
        self.assertEqual(owner, 9)
        reference = _resolved_internal_span(native, 0, 0x1BD, source_owner=9)
        actual = _resolved_internal_span(rebuilt, 0, 0x1BD, source_owner=owner)
        self.assertEqual(actual, reference)
        self.assertEqual(sum(isinstance(v, tuple) for v in actual), 49 * 2)
        self.assertEqual(rebuilt.segments[owner].data[:0x1BD].count(b'\x07Monitor'), 1)
        self.assertEqual(dict(decompile.published_methods(rebuilt.segments[owner], 'TFernseher')),
                         dict(decompile.published_methods(native.segments[9], 'TFernseher')))
        expected = decompile.discover(native.segments[9])
        functions = decompile.discover(rebuilt.segments[owner])
        self.assertEqual(len(expected), 57)
        self.assertEqual([f.offset for f in functions], [f.offset for f in expected])
        self.assertEqual([(a.offset, a.size, b.size) for a, b in zip(expected, functions)
                          if a.size != b.size], [(0x3E2A, 102, 103)])
        self.assertEqual(native.segments[9].data[-2:], b'\xca\x0c')
        self.assertEqual(rebuilt.segments[owner].data[-3:], b'\xca\x0c\x00')
        rows = [row for (module, va), row in load_metadata(ROOT).items()
                if module == 'MAIN' and va >> 16 == 9 and row.get('file')]
        self.assertEqual(len(rows), 57)
        game_rows = [row for row in rows if row['file'] == 'src/main/MONITOR.PAS']
        stock_rows = [row for row in rows if row['file'] == 'library_delphi16_typinfo.h']
        self.assertEqual((len(game_rows), len(stock_rows)), (43, 14))
        self.assertTrue(all(row['kind'] == 'LIBRARY' for row in stock_rows))
        self.assertFalse((ROOT / 'src/main/HAUS.PAS').exists())

    def test_game_units_keep_native_segments_and_shared_bss_addresses(self) -> None:
        import unit_names
        symbols, data_segment = _linked_symbols()
        for index, unit, _, _ in unit_names.SOURCE_UNITS:
            with self.subTest(unit=unit):
                self.assertEqual(symbols[unit.upper() + '.$CODE'][0], index)
        self.assertEqual(symbols['STATEIO.$CODE'][0], 0)
        for name, address in (('ProgramAndAccountingStorage', 0x4A82), ('BuildingAttributesPtr', 0x7372),
                              ('UnusedTextBuffer', 0x7376), ('ContextHints', 0x737A)):
            with self.subTest(storage=name):
                self.assertEqual(symbols[name], (data_segment, address))

    def test_credit_unit_restores_native_metadata_and_entry_offsets(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        self.assertEqual(symbols['GFX.$CODE'], (6, 2))
        self.assertEqual(symbols['CREDIT.$CODE'], (6, 0x3B02))
        expected = _resolved_internal_span(native, 0x3B02, 269, source_owner=6)
        self.assertEqual(sum(isinstance(value, tuple) for value in expected), 84)
        self.assertEqual(expected, _resolved_internal_span(rebuilt, 0x3B02, 269, source_owner=6))
        self.assertEqual(rebuilt.segments[6].at(0x3C06, 9), b'\x06Credit\x00\x00')
        reference, actual = [decompile.discover(image.segments[6]) for image in (native, rebuilt)]
        self.assertEqual(len(reference), 91)
        self.assertEqual([f.offset for f in reference], [f.offset for f in actual])
        self.assertEqual([(a.offset, a.size, b.size) for a, b in zip(reference, actual)
                          if a.size != b.size], [(0x3F80, 13, 14)])
        # The final RETF high byte is supplied by the declared allocation, not the file.
        self.assertEqual(native.segments[6].data[-2:], b'\xca\x0c')
        self.assertEqual(native.native.segment_records[6].min_allocation, 0x3F8E)
        self.assertEqual(rebuilt.segments[6].at(0x3F80, 13), native.segments[6].at(0x3F80, 13))
        rows = [(va, row) for (module, va), row in load_metadata(ROOT).items()
                if module == 'MAIN' and row.get('file') == 'src/main/CREDIT.PAS']
        self.assertEqual({va for va, _ in rows},
                         {0x63C0F, 0x63C42, 0x63E6F, 0x63EC4, 0x63F22, 0x63F80})
        self.assertEqual(dict(rows)[0x63F80]['size'], 13)

    def test_game_data_release_binds_all_thirteen_calls_to_stock_freemem(self) -> None:
        import decompile
        from rebrew.formats.ne_analysis import NeImage
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        system, system_start = symbols['SYSTEM.$CODE']
        self.assertEqual(system_start, 2)
        self.assertEqual(NeImage(ROOT / 'dist/HOLIDAY.EXE').seg_bytes(system), native.segments[33].data)
        reference = native.segments[6].at(0x2E94, 213)
        actual = rebuilt.segments[6].at(0x2E94, 213)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual((len(instructions), sum(i.size for i in instructions)), (56, 213))
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        calls = decompile.internal_call_address_targets(rebuilt)
        checked = 0
        for ins in instructions:
            if ins.mnemonic == 'lcall':
                self.assertEqual(calls[6, 0x2E94 + ins.address], (system, 0x019C))
                fields.update(range(ins.address + 1, ins.address + 5))
                checked += 1
        self.assertEqual(checked, 13)
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))
        _, body = next(row for row in _segment_routines(6)
                       if row[0] == 'procedure ReleaseGameDataTables;')
        self.assertEqual(body.count('FreeMem('), 13)
        self.assertNotIn('Far19C', (ROOT / 'src/main/GFX.PAS').read_text())

    def test_placement_validator_preserves_native_body_tables_and_height_check(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        packaged = decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        self.assertEqual(symbols['GFX.ValidateTilePlacement'], (6, 0x4E3))
        # Both case tables and the complete body agree in the packaged file.
        self.assertEqual(packaged.segments[6].at(0x4C1, 1553), native.segments[6].at(0x4C1, 1553))
        targets = struct.unpack('<17H', native.segments[6].at(0x4C1, 34))
        self.assertTrue(all(0x4E3 <= target < 0xAD2 for target in targets))
        instructions = list(decompile.engine().disasm(native.segments[6].at(0x4E3, 1519), 0x4E3))
        self.assertEqual(sum(ins.size for ins in instructions), 1519)
        metadata = load_metadata(ROOT)
        reference_calls, actual_calls = [decompile.internal_call_address_targets(image)
                                          for image in (native, rebuilt)]
        checked = 0
        for ins in instructions:
            if ins.mnemonic == 'lcall':
                owner, entry = reference_calls[6, ins.address]
                row = metadata['MAIN', owner * 65536 + entry]
                unit = Path(row['file']).stem.upper()
                self.assertEqual(actual_calls[6, ins.address], symbols[unit + '.' + row['symbol']])
                checked += 1
        self.assertEqual(checked, 6)
        for image in (native, rebuilt):
            code = image.segments[6].at(0x4E3, 1519)
            branches = {ins.address: ins for ins in decompile.engine().disasm(code, 0x4E3)}
            for site in (0x6FB, 0x711):
                self.assertEqual((branches[site].mnemonic, branches[site].op_str), ('je', '0x727'))
            self.assertEqual(branches[0x72D].mnemonic, 'lcall')
            self.assertEqual(branches[0x732].mnemonic, 'cmp')

    def test_accounting_tick_uses_native_nested_countdown_link(self) -> None:
        import decompile
        import gen_rebrew_functions
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        near_providers = {0x5212: 'AdvancePlacementCountdowns', 0x4F64: 'RunAnnualAccountingRollover',
                          0x0512: 'CheckScenarioOutcome', 0x1BF7: 'RunAccountingPhase'}
        far_providers = {(6, 0x0382): 'TCalendarState.GetDay', (6, 0x0397): 'TCalendarState.GetMonth',
                         (7, 0x1EE0): 'TInfobox2.HideInfoBox', (15, 0x203D): 'CompleteTimedPlacement'}
        checked_near, checked_far = 0, 0
        generated = {row['va']: row for row in gen_rebrew_functions.rows()}
        for start, size, name in ((0x5212, 245, 'AdvancePlacementCountdowns'),
                                  (0x5307, 152, 'DispatchAccountingTick')):
            with self.subTest(procedure=name):
                self.assertEqual(generated[0x10000 + start]['identity']['symbol'], name)
                owner, entry = symbols['ABRECHNE.' + name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[1].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                data_addresses = {ins.disp for ins in instructions if ins.disp_size
                                  and '[' in ins.op_str and all(register not in ins.op_str
                                      for register in ('bp', 'es:', 'cs:', 'ss:'))}
                self.assertEqual(data_addresses, {0x54F2, 0x65FC, 0x6F08, 0x6F0A} if start == 0x5212
                                 else {0x4A84, 0x4A86, 0x4A88, 0x65D6})
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                for ins in instructions:
                    if ins.mnemonic == 'call':
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        provider = symbols['ABRECHNE.' + near_providers[target]]
                        self.assertEqual(provider[0], owner)
                        position = ins.address + ins.imm_offset
                        displacement = int.from_bytes(actual[position:position + ins.imm_size],
                                                      'little', signed=True)
                        self.assertEqual((entry + ins.address + ins.size + displacement) & 0xFFFF,
                                         provider[1])
                        fields.update(range(position, position + ins.imm_size))
                        checked_near += 1
                    elif ins.mnemonic == 'lcall':
                        identity = native_calls[1, start + ins.address]
                        self.assertEqual(calls[owner, entry + ins.address],
                                         symbols[far_providers[identity]])
                        fields.update(range(ins.address + 1, ins.address + 5))
                        checked_far += 1
                self.assertEqual(bytes(value for at, value in enumerate(actual) if at not in fields),
                                 bytes(value for at, value in enumerate(reference) if at not in fields))
                if start == 0x5307:
                    self.assertEqual(actual[0x16:0x17], b'\x55')
                    self.assertEqual(symbols['ABRECHNE.AdvancePlacementCountdowns'],
                                     (owner, entry - 245))
                else:
                    self.assertEqual(actual[-3:], b'\xc2\x02\x00')
        self.assertEqual((checked_near, checked_far), (4, 7))

    def test_compass_pascal_redraw_preserves_native_bodies_and_providers(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        calls = decompile.internal_call_address_targets(rebuilt)
        native_calls = decompile.internal_call_address_targets(native)
        for start, size, count, name, slots in (
                (0x314F, 244, 75, 'TKompassform.ExpandCompass', [0x0C] + [0x14] * 4),
                (0x3256, 211, 65, 'TKompassform.RefreshCompassModeSelection', [0x14] * 4)):
            with self.subTest(procedure=name):
                owner, entry = symbols['KOMPASS.' + name]
                function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
                self.assertEqual(function.size, size)
                reference = native.segments[7].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual((len(instructions), sum(ins.size for ins in instructions)), (count, size))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                virtual_slots, direct = [], 0
                for ins in instructions:
                    if ins.mnemonic != 'lcall':
                        continue
                    if len(ins.operands) == 1:
                        virtual_slots.append(ins.operands[0].mem.disp)
                    else:
                        unit, offset = native_calls[7, start + ins.address]
                        self.assertEqual(unit, 29)
                        self.assertEqual(calls[owner, entry + ins.address],
                                         (symbols['CONTROLS.$CODE'][0], offset))
                        fields.update(range(ins.address + 1, ins.address + 5))
                        direct += 1
                self.assertEqual((virtual_slots, direct), (slots, 1))
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
                body = next(body for declaration, body in _segment_routines(7)
                            if declaration == 'procedure ' + name + ';')
                self.assertNotRegex(body, r'\basm\b|\binline\s*\(')
        for form in ('TKompassform', 'TLadenForm'):
            for method in ('BildMouseDown', 'BildMouseUp'):
                self.assertNotRegex(_method(form, method)[1],
                                    r'\basm\b|\binline\s*\(')

    def test_compass_collapse_binds_stock_height_setter_and_preserves_callers(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['KOMPASS.' + _native_symbols()[7, 0x3243]]
        function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        self.assertEqual(function.size, 19)
        reference = native.segments[7].at(0x3243, 19)
        actual = rebuilt.segments[owner].at(entry, 19)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual((len(instructions), sum(ins.size for ins in instructions)), (9, 19))
        calls = decompile.internal_call_address_targets(rebuilt)
        provider = (symbols['CONTROLS.$CODE'][0], 0x17E1)
        self.assertEqual(calls[owner, entry + 10], provider)
        self.assertEqual(actual[:11] + actual[15:], reference[:11] + reference[15:])
        self.assertEqual(rebuilt.segments[provider[0]].at(provider[1], 34),
                         native.segments[29].at(0x17E1, 34))
        self.assertEqual(actual[-3:], b'\xca\x04\x00')
        self.assertEqual(rebuilt.segments[provider[0]].at(provider[1] + 31, 3), b'\xca\x06\x00')
        callers = [(unit, site) for (unit, site), target in calls.items() if target == (owner, entry)]
        self.assertEqual(len(callers), 2)
        callers_by_owner = dict(callers)
        for unit, native_unit, native_site in ((symbols['SCHIRM.TMainCompassToggle.Activate'][0], 4, 0x0477),
                                               (owner, 7, 0x2B64)):
            site = callers_by_owner[unit]
            expected = native.segments[native_unit].at(native_site - 6, 11)
            packet = rebuilt.segments[unit].at(site - 6, 11)
            code = list(decompile.engine().disasm(expected, 0))
            _assert_data_operands(code, packet)
            fields = _data_operand_bytes(code) | set(range(7, 11))
            self.assertEqual(bytes(v for at, v in enumerate(packet) if at not in fields),
                             bytes(v for at, v in enumerate(expected) if at not in fields))
            wrong = bytearray(packet)
            wrong[2] ^= 2
            with self.assertRaises(AssertionError):
                _assert_data_operands(code, wrong)

    def test_compass_direction_actions_and_toggle_clear_match_native_protocol(self) -> None:
        from collections import Counter
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        clear = symbols['UIBASE.TBitmapToggle.ClearSelection']
        self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[clear[0]])
                              if f.offset == clear[1]), 39)
        self.assertEqual(rebuilt.segments[clear[0]].at(clear[1], 39), native.segments[24].at(0x06FE, 39))
        providers = {(2, 0x254D): symbols['DATEN.SetMapOrientation'], (24, 0x06FE): clear}
        for start, direction in ((0x29E3, 'South'), (0x2A41, 'East'), (0x2A9F, 'North'), (0x2AFD, 'West')):
            with self.subTest(direction=direction):
                owner, entry = symbols['KOMPASS.TCompass' + direction + 'Toggle.Activate']
                self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry), 94)
                reference = native.segments[7].at(start, 94)
                actual = rebuilt.segments[owner].at(entry, 94)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual((len(instructions), sum(ins.size for ins in instructions)), (28, 94))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                identities = []
                for ins in instructions:
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[7, start + ins.address]
                        identities.append(identity)
                        self.assertEqual(calls[owner, entry + ins.address], providers[identity])
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(identities, [(2, 0x254D)] + [(24, 0x06FE)] * 3)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))
                operand = next(ins for ins in instructions if ins.disp == 0x6620)
                wrong = bytearray(actual)
                position = operand.address + operand.disp_offset
                value = int.from_bytes(wrong[position:position + 2], 'little')
                wrong[position:position + 2] = (value + 2).to_bytes(2, 'little')
                with self.assertRaises(AssertionError):
                    _assert_data_operands(instructions, wrong)
        # Preserve every native caller's number of clear operations, not only the compass calls.
        metadata = load_metadata(ROOT)
        expected = Counter()
        for (owner, site), target in native_calls.items():
            if target != (24, 0x06FE):
                continue
            parents = [(va, row) for (module, va), row in metadata.items()
                       if module == 'MAIN' and va >> 16 == owner and row.get('symbol')
                       and (va & 0xFFFF) <= site < (va & 0xFFFF) + row.get('size', 0)]
            self.assertEqual(len(parents), 1)
            expected[parents[0][0]] += 1
        self.assertEqual((len(expected), sum(expected.values())), (33, 160))
        self.assertEqual(sum(target == clear for target in calls.values()), 160)
        for va, count in expected.items():
            row = metadata['MAIN', va]
            owner, entry = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
            size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
            self.assertEqual(sum(target == clear for (section, site), target in calls.items()
                                 if section == owner and entry <= site < entry + size), count)

    def test_list_scroll_actions_preserve_complete_native_bodies_and_providers(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        providers = {(24, 0x03CC): ('UIBASE.TBitmapList.CanScrollBackward', 27),
                     (24, 0x03E7): ('UIBASE.TBitmapList.CanScrollForward', 34)}
        for segment, start, size, name in (
                (7, 0x36D5, 161, 'LADEN.TLoaderUpButton.Activate'),
                (7, 0x3776, 161, 'LADEN.TLoaderDownButton.Activate'),
                (8, 0x0244, 66, 'DATMENU.TFileListUpButton.Activate'),
                (8, 0x0286, 66, 'DATMENU.TFileListDownButton.Activate')):
            with self.subTest(name=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry), size)
                reference = native.segments[segment].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                count = 0
                for ins in instructions:
                    if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                        target = native_calls[segment, start + ins.address]
                        provider, length = providers[target]
                        linked = calls[owner, entry + ins.address]
                        self.assertEqual(linked, symbols[provider])
                        self.assertEqual(rebuilt.segments[linked[0]].at(linked[1], length),
                                         native.segments[target[0]].at(target[1], length))
                        fields.update(range(ins.address + 1, ins.address + 5))
                        count += 1
                self.assertEqual(count, 3 if segment == 7 else 1)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))
                operand = next(ins for ins in instructions if ins.disp in _LINKED_DATA)
                wrong = bytearray(actual)
                position = operand.address + operand.disp_offset
                value = int.from_bytes(wrong[position:position + 2], 'little')
                wrong[position:position + 2] = (value + 2).to_bytes(2, 'little')
                with self.assertRaises(AssertionError):
                    _assert_data_operands(instructions, wrong)

    def test_info_box_reference_initialization_preserves_complete_native_protocol(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, entry = symbols['INFOBOXU.TInfobox2.InitializeInfoBox']
        function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        self.assertEqual(function.size, 921)
        reference = native.segments[7].at(0x1F69, 921)
        actual = rebuilt.segments[owner].at(entry, 921)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual((len(instructions), sum(ins.size for ins in instructions)), (319, 921))
        self._assert_bitmap_sequence(native, rebuilt, (7, 0x1F69), (owner, entry), 0x28C, 9, symbols)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        game = {0x0E13: 'TInfobox2.LoadInfoBoxData', 0x17F3: 'TInfobox2.InitializeInfoBoxEntryBitmaps'}
        units = {29: 'CONTROLS', 30: 'FORMS', 33: 'SYSTEM'}
        excluded, data_addresses, direct_calls = set(), set(), 0
        self.assertEqual(symbols['InfoBoxTablesStorage'][0], data_owner)
        for ins in instructions:
            if ins.address < 0x28C:
                continue
            if ins.mnemonic == 'lcall':
                unit, offset = native_calls[7, 0x1F69 + ins.address]
                provider = symbols['INFOBOXU.' + game[offset]] if unit == 7 else (
                    symbols[units[unit] + '.$CODE'][0], offset)
                self.assertEqual(calls[owner, entry + ins.address], provider)
                excluded.update(range(ins.address + 1, ins.address + 5))
                direct_calls += 1
            elif ins.disp_size == 2 and '[' in ins.op_str and all(
                    register not in ins.op_str for register in ('bp', 'es:', 'cs:', 'ss:')):
                self.assertIn(ins.disp, range(0x65E8, 0x65FC, 2))
                position = ins.address + ins.disp_offset
                self.assertEqual(int.from_bytes(actual[position:position + 2], 'little'),
                                 symbols['InfoBoxTablesStorage'][1] + ins.disp - 0x65E8)
                excluded.update((position, position + 1))
                data_addresses.add(ins.disp)
        self.assertEqual(direct_calls, 16)
        self.assertEqual(data_addresses, set(range(0x65E8, 0x65FC, 2)))
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at >= 0x28C and at not in excluded),
                         bytes(v for at, v in enumerate(reference) if at >= 0x28C and at not in excluded))
        caller = [(unit, site) for (unit, site), target in calls.items() if target == (owner, entry)]
        self.assertEqual(len(caller), 1)
        unit, site = caller[0]
        self.assertEqual(unit, symbols['GAMELOAD.InitializeGameSubsystems'][0])
        expected = native.segments[6].at(0x37E7 - 6, 11)
        packet = rebuilt.segments[unit].at(site - 6, 11)
        code = list(decompile.engine().disasm(expected, 0))
        _assert_data_operands(code, packet)
        fields = _data_operand_bytes(code) | set(range(7, 11))
        self.assertEqual(bytes(v for at, v in enumerate(packet) if at not in fields),
                         bytes(v for at, v in enumerate(expected) if at not in fields))
        wrong = bytearray(packet)
        wrong[2] ^= 2
        with self.assertRaises(AssertionError):
            _assert_data_operands(code, wrong)
        body = next(body for declaration, body in _segment_routines(7)
                    if declaration == 'procedure TInfobox2.InitializeInfoBox;')
        self.assertNotRegex(body, r'\b(?:asm|inline)\b')
        self.assertIn('LoadInfoBoxData;', body)

    def test_finance_reference_view_preserves_native_initialization_protocol(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, entry = symbols['GELDMENU.TGeldmenuform.InitializeFinanceWindow']
        function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        self.assertEqual(function.size, 2662)
        reference = list(decompile.engine().disasm(native.segments[14].at(0x2E6C, 2662), 0))
        actual = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, 2662), 0))
        self.assertEqual((len(reference), len(actual)), (927, 927))
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        native_selectors = _internal_selector_sites(native, 14)
        selectors = _internal_selector_sites(rebuilt, owner)
        units = {27: 'EXTCTRLS', 28: 'GRAPHICS', 29: 'CONTROLS', 30: 'FORMS', 33: 'SYSTEM'}
        vmt_indices = {628: 0x324A, 708: 0x326E, 725: 0x1492, 742: 0x1492, 758: 0x1492}
        constructors = {634: 'TBitmapButton', 714: 'TBitmapToggle',
                        731: 'TTextLabel', 748: 'TTextLabel', 764: 'TTextLabel'}
        tables = {}
        direct_calls, bitmap_classes, literals, data_operands = 0, 0, 0, 0
        for index, (left, right) in enumerate(zip(reference, actual, strict=True)):
            if index in vmt_indices:
                address = vmt_indices[index]
                self.assertEqual((left.mnemonic, left.op_str), ('mov', f'ax, {address:#x}'))
                self.assertEqual((right.mnemonic, right.reg_name(right.operands[0].reg)), ('mov', 'ax'))
                value = right.operands[1].imm
                self.assertEqual(value, address)
                self.assertEqual(bytes(left.bytes), bytes(right.bytes))
                self.assertEqual(tables.setdefault(address, value), value)
                continue
            if index - 1 in vmt_indices:
                self.assertEqual((left.mnemonic, left.op_str), ('push', 'ax'))
                self.assertEqual((right.mnemonic, right.op_str), ('push', 'ax'))
                continue
            if index in constructors:
                name = 'UIBASE.' + constructors[index] + '.Initialize'
                identity = native_calls[14, 0x2E6C + left.address]
                self.assertEqual(identity, (24, {'TBitmapButton': 0x083B,
                                 'TBitmapToggle': 0x0559, 'TTextLabel': 0x02A2}[constructors[index]]))
                self.assertEqual((right.mnemonic, right.size, len(right.operands)), ('lcall', 5, 2))
                self.assertEqual(calls[owner, entry + right.address], symbols[name])
                direct_calls += 1
                continue
            expected, got = bytearray(left.bytes), bytearray(right.bytes)
            if left.mnemonic == 'lcall' and len(left.operands) == 2:
                unit, offset = native_calls[14, 0x2E6C + left.address]
                provider = (symbols[units[unit] + '.$CODE'][0], offset) if unit in units else symbols[
                    {14: 'GELDMENU', 15: 'WORLDOBJ'}[unit] + '.' +
                    _native_symbols()[unit, offset]]
                self.assertEqual(calls[owner, entry + right.address], provider)
                expected[1:5] = got[1:5]
                direct_calls += 1
            elif left.mnemonic == 'mov' and left.op_str.startswith('dx, 0x'):
                self.assertEqual(native_selectors[0x2E6C + left.address + left.imm_offset], 28)
                self.assertEqual(selectors[entry + right.address + right.imm_offset],
                                 symbols['GRAPHICS.$CODE'][0])
                expected[left.imm_offset:left.imm_offset + 2] = got[right.imm_offset:right.imm_offset + 2]
                bitmap_classes += 1
            elif left.mnemonic == 'mov' and left.op_str.startswith('di, 0x'):
                value, target = left.operands[1].imm, right.operands[1].imm
                if value == 0x4F98:
                    self.assertEqual(target, symbols['BitmapPathHead'][1])
                else:
                    literal = native.segments[14].at(value, native.segments[14].data[value] + 1)
                    self.assertLess(target, entry)
                    self.assertEqual(rebuilt.segments[owner].at(target, len(literal)), literal)
                    if value == 0x2E6B:
                        self.assertEqual(target, entry - 1)
                    literals += 1
                expected[left.imm_offset:left.imm_offset + 2] = got[right.imm_offset:right.imm_offset + 2]
            elif left.disp in _LINKED_DATA and all(register not in left.op_str
                                                   for register in ('bp', 'es:', 'cs:', 'ss:')):
                symbol, addend = _LINKED_DATA[left.disp]
                self.assertEqual(symbols[symbol][0], data_owner)
                self.assertEqual(right.disp, symbols[symbol][1] + addend)
                expected[left.disp_offset:left.disp_offset + 2] = got[right.disp_offset:right.disp_offset + 2]
                data_operands += 1
            self.assertEqual(expected, got, (index, left.op_str, right.op_str))
        self.assertEqual((bitmap_classes, literals, len(tables)), (15, 16, 3))
        self.assertEqual(direct_calls, 79)
        self.assertEqual(data_operands, 4)
        standard = ('UIBASE.TBitmapControl.Enable', 'UIBASE.TBitmapControl.Disable')
        restore = 'UIBASE.TBitmapControl.RestoreBackground'
        providers = {
            0x324A: ('GELDMENU.TFinanceMenuButton.Activate', *standard, 'DATEN.TButtonCallbacks.Draw', restore,
                     'DATEN.TButtonCallbacks.HandleMouseDown', 'DATEN.TButtonCallbacks.HandleMouseUp'),
            0x326E: ('GELDMENU.TFinanceValueToggle.Activate', *standard,
                     'DATEN.TAlternateToggleCallbacks.Draw', restore,
                     'DATEN.TAlternateToggleCallbacks.OnStateChange'),
            0x1492: ('UIBASE.TBitmapControlBase.Activate', *standard, 'DATEN.TLabelCallbacks.Draw', restore),
        }
        for address, names in providers.items():
            self.assertEqual(rebuilt.segments[data_owner].at(tables[address], 8),
                             native.data_segment().at(address, 8))
            self.assertEqual(_table_targets(rebuilt, tables[address], len(names)),
                             [symbols[name] for name in names])

    def test_options_constructor_arguments_bind_native_control_tables(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        constructors = {0x02A2: 'TTextLabel.Initialize', 0x0559: 'TBitmapToggle.Initialize', 0x083B: 'TBitmapButton.Initialize', 0x09EB: 'TBitmapSlider.Initialize'}
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        reference = list(decompile.engine().disasm(native.segments[12].at(0x14F1, 3627), 0))
        def caption(image, section, code, index, kind):
            if kind == 'TBitmapSlider.Initialize':
                return None
            sites = [row.operands[1].imm for at, row in enumerate(code[max(0, index - 36):index],
                                                                  start=max(0, index - 36))
                     if row.mnemonic == 'mov' and row.op_str.startswith('di, 0x')
                     and [(part.mnemonic, part.op_str) for part in code[at + 1:at + 3]]
                     == [('push', 'cs'), ('push', 'di')]]
            self.assertTrue(sites)
            data = image.segments[section].data
            address = sites[-1]
            self.assertLess(address, len(data))
            self.assertLess(address + data[address], len(data))
            return data[address + 1:address + 1 + data[address]].decode('cp1252')
        expected, packets = [], {}
        for index, ins in enumerate(reference):
            target = native_calls.get((12, 0x14F1 + ins.address))
            if target is None or target[0] != 24 or target[1] not in constructors:
                continue
            packet = reference[index - 6:index]
            self.assertEqual([(row.mnemonic, row.op_str) for row in packet[1:]],
                             [('push', 'ax'), ('les', 'di, ptr [bp + 6]'),
                              ('add', f'di, {packet[3].operands[1].imm:#x}'), ('push', 'es'), ('push', 'di')])
            self.assertEqual((packet[0].mnemonic, packet[0].reg_name(packet[0].operands[0].reg)), ('mov', 'ax'))
            expected.append((constructors[target[1]], packet[0].operands[1].imm, packet[3].operands[1].imm,
                             caption(native, 12, reference, index, constructors[target[1]])))
            if target[1] in (0x02A2, 0x0559, 0x083B, 0x09EB):
                count = 23 if target[1] == 0x0559 else (34 if target[1] == 0x09EB else (15 if target[1] == 0x02A2 else
                         (20 if packet[3].operands[1].imm == 0x1C8 else 22)))
                packets[expected[-1][1:3]] = reference[index - count:index]
        self.assertEqual(len(expected), 45)
        self.assertEqual(len({table for _, table, _, _ in expected}), 38)
        owner, entry = symbols['OPTIONEN.TOptionenform.InitializeOptionsWindow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        actual = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, size), 0))
        direct = {symbols['UIBASE.TTextLabel.Initialize']: 'TTextLabel.Initialize',
                  symbols['UIBASE.TBitmapButton.Initialize']: 'TBitmapButton.Initialize',
                  symbols['UIBASE.TBitmapSlider.Initialize']: 'TBitmapSlider.Initialize',
                  symbols['UIBASE.TBitmapToggle.Initialize']: 'TBitmapToggle.Initialize'}
        helpers = direct
        observed, checked = [], 0
        for index, ins in enumerate(actual):
            target = calls.get((owner, entry + ins.address))
            if target not in helpers:
                continue
            packet = actual[index - 6:index]
            register = 'ax'
            self.assertEqual([(row.mnemonic, row.op_str) for row in packet[1:]],
                             [('push', register), ('les', 'di, ptr [bp + 6]'),
                              ('add', f'di, {packet[3].operands[1].imm:#x}'), ('push', 'es'), ('push', 'di')])
            self.assertEqual((packet[0].mnemonic, packet[0].reg_name(packet[0].operands[0].reg)), ('mov', register))
            observed.append((helpers[target], packet[0].operands[1].imm, packet[3].operands[1].imm,
                             caption(rebuilt, owner, actual, index, helpers[target])))
            if target in direct:
                expected_packet = packets[observed[-1][1:3]]
                actual_packet = actual[index - len(expected_packet):index]
                for left, right in zip(expected_packet, actual_packet, strict=True):
                    wanted, got = bytearray(left.bytes), bytearray(right.bytes)
                    if left.mnemonic == 'mov' and left.op_str.startswith('di, 0x'):
                        value, value_at = left.operands[1].imm, right.operands[1].imm
                        if value in (0x54B8, 0x54BC):
                            self.assertEqual(value_at, symbols['SharedButtonBitmaps'][1] + value - 0x54B8)
                        else:
                            native_data, actual_data = native.segments[12].data, rebuilt.segments[owner].data
                            literal = native_data[value:value + native_data[value] + 1]
                            self.assertEqual(actual_data[value_at:value_at + len(literal)], literal)
                        wanted[left.imm_offset:left.imm_offset + 2] = got[right.imm_offset:right.imm_offset + 2]
                    self.assertEqual(wanted, got, (helpers[target], left.op_str, right.op_str))
                    checked += 1

        self.assertEqual(observed, expected)
        self.assertEqual(checked, 1009)
        self.assertEqual(len(observed), 45)
        self.assertEqual(sum(text == '' for _, _, _, text in observed), 34)
        source = (ROOT / 'src/main/OPTIONEN.PAS').read_text()
        for obsolete in ('Far559', 'Far9EB', 'Far83B', 'Far2A2',
                         'Far17E1', 'Far17BF', 'Far179D', 'Far177B'):
            self.assertNotIn('procedure ' + obsolete, source)

    def test_score_window_constructor_preserves_complete_native_protocol(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, entry = symbols['HIGHSCOR.Thighscoreform.InitializeHighScoreWindow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        self.assertEqual(size, 1306)
        body = rebuilt.segments[owner].at(entry, size)
        reference = list(decompile.engine().disasm(native.segments[8].at(0x2BF0, 1306), 0))
        actual = list(decompile.engine().disasm(body, 0))
        self.assertEqual((len(reference), len(actual)), (510, 510))
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        native_selectors = _internal_selector_sites(native, 8)
        selectors = _internal_selector_sites(rebuilt, owner)
        addresses = {0x2BF0 + left.address: entry + right.address
                     for left, right in zip(reference, actual, strict=True)}
        bindings = dict(_LINKED_DATA)
        bindings.update({0x54B8: ('SharedButtonBitmaps', 0), 0x54BC: ('SharedButtonBitmaps', 4)})
        direct, classes, literals, data_operands, case_tables = 0, 0, [], 0, 0
        for index, (left, right) in enumerate(zip(reference, actual, strict=True)):
            expected, got = bytearray(left.bytes), bytearray(right.bytes)
            if left.mnemonic == 'lcall' and len(left.operands) == 2:
                target = native_calls[8, 0x2BF0 + left.address]
                provider = target if target[0] >= 25 else symbols[
                    {8: 'HIGHSCOR', 24: 'UIBASE'}[target[0]] + '.' + _native_symbols()[target]]
                self.assertEqual(calls[owner, entry + right.address], provider)
                expected[1:5] = got[1:5]
                direct += 1
            elif left.mnemonic == 'mov' and 0x2BF0 + left.address + left.imm_offset in native_selectors:
                self.assertEqual((left.reg_name(left.operands[0].reg), native_selectors[
                    0x2BF0 + left.address + left.imm_offset]), ('dx', 28))
                self.assertEqual(selectors[entry + right.address + right.imm_offset], symbols['GRAPHICS.$CODE'][0])
                previous = reference[index - 1]
                self.assertEqual((previous.mnemonic, previous.reg_name(previous.operands[0].reg)), ('mov', 'ax'))
                for image, section, vmt in ((native, 28, previous.operands[1].imm),
                                            (rebuilt, symbols['GRAPHICS.$CODE'][0], actual[index - 1].operands[1].imm)):
                    segment = image.segments[section].data
                    class_at = int.from_bytes(segment[vmt - 24:vmt - 22], 'little')
                    self.assertEqual(segment[class_at:class_at + 8], b'\x07TBitmap')
                expected[left.imm_offset:left.imm_offset + 2] = got[right.imm_offset:right.imm_offset + 2]
                classes += 1
            elif left.mnemonic == 'mov' and left.op_str.startswith('di, 0x'):
                value, target = left.operands[1].imm, right.operands[1].imm
                if index + 1 < len(reference) and reference[index + 1].op_str == 'cs':
                    segment = native.segments[8].data
                    literal = segment[value:value + segment[value] + 1]
                    self.assertLess(target, entry)
                    self.assertEqual(rebuilt.segments[owner].at(target, len(literal)), literal)
                    literals.append(literal[1:].decode('cp1252'))
                    expected[left.imm_offset:left.imm_offset + 2] = got[right.imm_offset:right.imm_offset + 2]
                elif value in bindings:
                    self.assertEqual(target, symbols[bindings[value][0]][1] + bindings[value][1])
                    expected[left.imm_offset:left.imm_offset + 2] = got[right.imm_offset:right.imm_offset + 2]
                    data_operands += 1
            elif left.disp in bindings and all(register not in left.op_str for register in ('bp', 'es:', 'cs:', 'ss:')):
                symbol, addend = bindings[left.disp]
                self.assertEqual(symbols[symbol][0], data_owner)
                self.assertEqual(right.disp, symbols[symbol][1] + addend)
                expected[left.disp_offset:left.disp_offset + 2] = got[right.disp_offset:right.disp_offset + 2]
                data_operands += 1
            elif left.mnemonic == 'jmp' and left.op_str == 'word ptr cs:[bx + 0x2be2]':
                self.assertEqual(right.disp, entry - 14)
                for category in range(7):
                    target = int.from_bytes(native.segments[8].at(0x2BE2 + 2 * category, 2), 'little')
                    self.assertEqual(int.from_bytes(rebuilt.segments[owner].at(right.disp + 2 * category, 2), 'little'),
                                     addresses[target])
                expected[left.disp_offset:left.disp_offset + 2] = got[right.disp_offset:right.disp_offset + 2]
                case_tables += 1
            self.assertEqual(expected, got, (index, left.op_str, right.op_str))
        self.assertEqual((direct, classes, data_operands, case_tables), (34, 5, 18, 1))
        self.assertEqual(literals, ['highscor.bmp', 'highbu.bmp', 'highbupr.bmp', 'strakn.bmp', 'straknpr.bmp', ''])
        # Reject a wrong caption-table binding.
        operand = reference[148]
        self.assertEqual(operand.disp, 0x6EEA)
        _assert_data_operands([operand], body)
        wrong = bytearray(body)
        position = operand.address + operand.disp_offset
        wrong[position] ^= 2
        with self.assertRaises(AssertionError):
            _assert_data_operands([operand], wrong)

    def test_independent_probe_raw_bodies_in_canonical_build(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        spans = [(4, 0x0550, 0x0558)]
        spans += [(6, first, last) for first, last in (
            (0x0382, 0x0397), (0x0397, 0x03AC), (0x03AC, 0x03C1),
            (0x0AF2, 0x0B3D), (0x0C01, 0x0C18), (0x0C18, 0x0C29),
            (0x0EE7, 0x0F19), (0x0F19, 0x0F53), (0x0F53, 0x0F8D),
            (0x0FB2, 0x0FDD), (0x1517, 0x154C), (0x1DAA, 0x1DC6),
            (0x1F93, 0x1FC2))]
        spans += [(23, first, last) for first, last in (
            (0x038D, 0x0422), (0x0422, 0x0443), (0x0443, 0x045F),
            (0x0D18, 0x0D28), (0x0D53, 0x0D63), (0x0DC2, 0x0DD2))]
        for segment, first, last in spans:
            with self.subTest(segment=segment, offset=hex(first)):
                symbol = metadata['MAIN', segment * 0x10000 + first]['symbol']
                owner, offset = symbols[symbol]
                self.assertEqual(rebuilt.segments[owner].at(offset, last - first),
                                 native.segments[segment].at(first, last - first))
        methods = {name: (segment, offset) for segment in rebuilt.segments
                   for name, offset in decompile.published_methods(segment, 'THauptschirm')}
        for name, first in (('InselboxOkbuttonClick', 0x0549),
                            ('GlobalboxOkbuttonClick', 0x0558)):
            segment, offset = methods[name]
            self.assertEqual(segment.at(offset, 7), native.segments[4].at(first, 7))
        # The published callback reaches the native empty helper directly.
        segment, offset = methods['InfoboxGlobalbuttonClick']
        calls = decompile.internal_call_address_targets(rebuilt)
        targets = [(at, target) for (index, at), target in calls.items()
                   if index == segment.index and offset <= at < offset + 17]
        self.assertEqual(len(targets), 1)
        at, (owner, target) = targets[0]
        self.assertEqual(at - offset, 8)
        expected = native.segments[4].at(0x0566, 17)
        actual = segment.at(offset, 17)
        self.assertEqual(actual[:9] + actual[13:], expected[:9] + expected[13:])
        self.assertEqual(rebuilt.segments[owner].at(target, 7), native.segments[4].at(0x055F, 7))

    def test_rotated_index_private_body_and_binding(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        row = load_metadata(ROOT)['MAIN', 0xA0811]
        self.assertEqual((row['file'], row['symbol']), ('src/main/DARSTELL.PAS', 'RotateTileFrameIndex'))
        number, start = _linked_symbols()[0]['RotateTileKindAndFrame']
        segment = rebuilt.segments[number]
        caller = next(function for function in decompile.discover(segment) if function.offset == start)
        calls = [ins for ins in decompile.procedure_body(segment, caller) if ins.bytes[0] == 0xE8]
        self.assertEqual(len(calls), 1)
        target = calls[0].operands[0].imm
        expected = native.segments[10].at(0x0811, 0x08D1 - 0x0811)
        actual = segment.at(target, len(expected))
        instructions = list(decompile.engine().disasm(expected, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(expected))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        self.assertEqual(bytes(value for at, value in enumerate(actual) if at not in fields),
                         bytes(value for at, value in enumerate(expected) if at not in fields))

        symbols, data_owner = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        actual_calls = decompile.internal_call_address_targets(rebuilt)
        provider = symbols['DARSTELL.RotateTileKindAndFrame']
        self.assertEqual(sum(target == (10, 0x0997) for target in native_calls.values()), 5)
        self.assertEqual(sum(target == provider for target in actual_calls.values()), 5)
        bindings = {0x66C0: ('SlopeRotationTablePtr', 0x42), 0x66C1: ('SlopeRotationTablePtr', 0x43),
                    0x702A: ('SpriteRenderScratchStorage', 0x26)}
        packets = ((3, 0x0E4D, 0x0E79, 12, 'BAUMENU.TBaumenue.DrawBuildingPreview'),
                   (10, 0x0E68, 0x1233, 14, 'DARSTELL.RenderMapColumns'),
                   (10, 0x0E68, 0x1FB0, 14, 'DARSTELL.RenderMapColumns'),
                   (17, 0x3A19, 0x4117, 22, 'ANIM.DrawSceneSprite'),
                   (17, 0x3A19, 0x4583, 22, 'ANIM.DrawSceneSprite'))
        far_count = data_count = fixed_count = 0
        for segment, root, start, size, caller in packets:
            owner, entry = symbols[caller]
            at = entry + start - root
            reference = native.segments[segment].at(start, size)
            actual = rebuilt.segments[owner].at(at, size)
            instructions = list(decompile.engine().disasm(reference, 0))
            self.assertEqual(sum(ins.size for ins in instructions), size)
            fields = set()
            for ins in instructions:
                if ins.mnemonic == 'lcall':
                    target = native_calls[segment, start + ins.address]
                    row = load_metadata(ROOT)['MAIN', target[0] * 0x10000 + target[1]]
                    expected = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
                    self.assertEqual(actual_calls[owner, at + ins.address], expected)
                    fields.update(range(ins.address + 1, ins.address + 5))
                    far_count += 1
                value = ins.operands[1].imm if ins.mnemonic == 'mov' and ins.op_str.startswith('di, ') else ins.disp
                if value in bindings:
                    symbol, addend = bindings[value]
                    pointer_owner, pointer = symbols[symbol]
                    self.assertEqual(pointer_owner, data_owner)
                    position = ins.address + (ins.imm_offset if ins.op_str.startswith('di, ') else ins.disp_offset)
                    self.assertEqual(int.from_bytes(actual[position:position + 2], 'little'), pointer + addend)
                    fields.update((position, position + 1))
                    data_count += 1
            self.assertEqual(bytes(value for at, value in enumerate(actual) if at not in fields),
                             bytes(value for at, value in enumerate(reference) if at not in fields))
            fixed_count += size - len(fields)
        self.assertEqual((far_count, data_count, fixed_count), (7, 6, 44))

    def test_actor_grid_replacement_complete_body_and_callees(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, start = symbols['ReplaceActorOwnershipGridValue']
        reference = native.segments[20].at(0x0346, 132)
        actual = rebuilt.segments[owner].at(start, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        operands = _data_operand_bytes(instructions)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(calls), 2)
        targets = decompile.internal_call_address_targets(rebuilt)
        for ins, symbol in zip(calls, ('THauptschirm.RedrawMainMap', 'TUebersichtsmap2.RefreshOverviewChangedArea')):
            self.assertEqual(targets[owner, start + ins.address], symbols[symbol])
            operands.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in operands),
                         bytes(v for i, v in enumerate(reference) if i not in operands))

    def test_sound_accounting_calls_use_native_providers(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        targets = decompile.internal_call_address_targets(rebuilt)
        native_targets = decompile.internal_call_address_targets(native)
        for start in (0x0CCE, 0x0DDC):
            with self.subTest(start=hex(start)):
                owner, entry = symbols[_native_symbols()[20, start]]
                reference = native.segments[20].at(start, 59)
                actual = rebuilt.segments[owner].at(entry, len(reference))
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), len(reference))
                _assert_data_operands(instructions, actual)
                operands = _data_operand_bytes(instructions)
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                self.assertEqual(len(calls), 3)
                for ins, symbol, expected in zip(calls,
                        ('AdjustActorBalance', 'TGeldmenuform.AddFinanceAccountValue', 'TGeldmenuform.RefreshFinanceTotalsIfVisible'),
                        ((15, 0x01E7), (14, 0x1419), (14, 0x2617))):
                    self.assertEqual(native_targets[20, start + ins.address], expected)
                    self.assertEqual(targets[owner, entry + ins.address], symbols[symbol])
                    operands.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in operands),
                                 bytes(v for i, v in enumerate(reference) if i not in operands))

    def test_sound_wander_keeps_result_live_through_division(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['BeginOilSpill']
        reference = native.segments[20].at(0x074D, 456)
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        original_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        metadata = load_metadata(ROOT)
        runtime = {}
        for call in (ins for ins in instructions if ins.mnemonic == 'lcall'):
            expected = original_targets[20, 0x074D + call.address]
            target = targets[owner, entry + call.address]
            if expected[0] < 25:
                row = metadata['MAIN', expected[0] * 0x10000 + expected[1]]
                symbol = f"{Path(row['file']).stem.upper()}.{row['symbol']}"
                self.assertEqual(target, symbols[symbol])
            else:
                self.assertIn(expected, ((33, 0x1D8C), (33, 0x14E1)))
                runtime.setdefault(expected, set()).add(target)
            fields.update(range(call.address + 1, call.address + 5))
        self.assertEqual(set(runtime), {(33, 0x1D8C), (33, 0x14E1)})
        self.assertTrue(all(len(providers) == 1 for providers in runtime.values()))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_ownership_update_direct_getter_and_auction_arguments(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['SOUND.SetBuildingFootprintOwner']
        reference = native.segments[20].at(0x03CA, 695)
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        original_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        metadata = load_metadata(ROOT)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(calls), 5)
        for call in calls:
            expected = original_targets[20, 0x03CA + call.address]
            row = metadata['MAIN', expected[0] * 0x10000 + expected[1]]
            symbol = f"{Path(row['file']).stem.upper()}.{row['symbol']}"
            self.assertEqual(targets[owner, entry + call.address], symbols[symbol])
            fields.update(range(call.address + 1, call.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

        sites = [site for site, target in targets.items() if target == (owner, entry)]
        self.assertEqual(len(sites), 1)
        caller_owner, site = sites[0]
        self.assertIn(caller_owner, {segment for name, (segment, _) in symbols.items()
                                    if name.startswith('AUKTION.')})
        self.assertEqual(original_targets[5, 0x0B1F], (20, 0x03CA))
        reference = native.segments[5].at(0x0B1F - 18, 23)
        actual = rebuilt.segments[caller_owner].at(site - 18, 23)
        instructions = list(decompile.engine().disasm(reference, 0))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions) | set(range(19, 23))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_initialized_game_pool_is_at_native_offsets(self) -> None:
        native, actual = _image().data_segment(), _rebuilt_data()
        self.assertEqual(_game_pool_base(actual), 0x40)
        symbols, data_segment = _linked_symbols()
        for address, size, name in ((0x1202, 36, 'TerrainSlopeTableOffsets'), (0x1226, 152, 'SlopeCornerHeightDeltas'),
                                    (0x12BC, 4, 'PackedMapImageDimensions'), (0x12BE, 2, 'MapImageHeightWord'), (0x199E, 180, 'NewsCategoryByMessageKind')):
            with self.subTest(view=name):
                self.assertEqual(symbols[name], (data_segment, address))
                self.assertEqual(actual[address:address + size], native.at(address, size))
                self.assertNotEqual(native.at(address, size), native.at(address - 0xCE, size))

    def test_main_window_vmts_share_native_pool_storage(self) -> None:
        import decompile
        from gen_data import CONTROL_VMTS
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_segment = _linked_symbols()
        metadata = load_metadata(ROOT)
        from gen_data import COMPILER_CONTROL_TYPES
        self.assertEqual(len(COMPILER_CONTROL_TYPES), 109)
        self.assertEqual(len(CONTROL_VMTS), 109)
        self.assertEqual(sum(len(slots) for _, _, slots in CONTROL_VMTS.values()), 699)
        self.assertEqual(symbols['LabelVMT2Anchor'], (data_segment, 0x1492))
        self.assertEqual(symbols['FinanceMenuButtonVMTAnchor'], (data_segment, 0x324A))
        self.assertEqual(symbols['FinanceValueToggleVMTAnchor'], (data_segment, 0x326E))
        for address, name in ((0x1C92, 'StartYellowToggleVMT'), (0x1CB2, 'StartOrangeToggleVMT'), (0x1CD2, 'StartRedToggleVMT'), (0x1CF2, 'StartPurpleToggleVMT'), (0x1D12, 'StartPinkToggleVMT'), (0x1D32, 'StartCyanToggleVMT'), (0x1D52, 'StartBlueToggleVMT'), (0x1D72, 'StartGreenToggleVMT')):
            self.assertEqual(symbols[name + 'Anchor'], (data_segment, address))
        for address, name in ((0x1C0A, 'StartMode0ToggleVMT'), (0x1C2A, 'StartMode1ToggleVMT'), (0x1C4A, 'StartMode2ToggleVMT'), (0x1D92, 'StartScenario1ToggleVMT'), (0x1DB2, 'StartScenario2ToggleVMT'), (0x1DD2, 'StartScenario3ToggleVMT'), (0x1DF2, 'StartScenario4ToggleVMT'), (0x1E12, 'StartScenario5ToggleVMT'), (0x1E32, 'StartScenario6ToggleVMT')):
            self.assertEqual(symbols[name + 'Anchor'], (data_segment, address))
        for address, name in ((0x1ADA, 'StartTerrainPresetRowSliderVMT'), (0x1B02, 'StartTerrainPresetColumnSliderVMT'), (0x1B2A, 'StartOpponentCountSliderVMT'), (0x1B52, 'StartRiverCountSliderVMT'), (0x1C6A, 'StartEconomyLevelSliderVMT'), (0x1B7A, 'StartGameButtonVMT'), (0x1AB6, 'StartAuxiliaryButtonVMT'), (0x1B9E, 'StartScenarioModeButtonVMT'), (0x1BC2, 'StartLoadButtonVMT'), (0x1BE6, 'StartExitButtonVMT'), (0x14AE, 'StartTextInputVMT')):
            self.assertEqual(symbols[name + 'Anchor'], (data_segment, address))
        for address, name in ((0x2522, 'EndingResumeButtonVMT'), (0x2546, 'EndingScoresButtonVMT'), (0x256A, 'EndingQuitButtonVMT'), (0x258E, 'EndingStartMenuButtonVMT'), (0x25B2, 'EndingCloseButtonVMT')):
            self.assertEqual(symbols[name + 'Anchor'], (data_segment, address))
        for address, name in ((0x150A, 'MainCompassToggleVMT'), (0x152A, 'MainCloseButtonVMT'), (0x154E, 'MainMinimizeButtonVMT'),
                              (0x18FA, 'CompassSouthToggleVMT'), (0x191A, 'CompassEastToggleVMT'),
                              (0x193A, 'CompassNorthToggleVMT'), (0x195A, 'CompassWestToggleVMT'), (0x197A, 'CompassCollapseButtonVMT'),
                              (0x1E52, 'LoaderMapListVMT'), (0x1E76, 'LoaderUpButtonVMT'), (0x1E9A, 'LoaderDownButtonVMT'),
                              (0x1EBE, 'LoaderCancelButtonVMT'), (0x1EE2, 'LoaderLoadButtonVMT')):
            self.assertEqual(symbols[name + 'Anchor'], (data_segment, address))
        for address, name in ((8606, 'OptionsSoundEffectsEnabledToggleVMT'), (8678, 'OptionsNewsAudioEnabledToggleVMT'), (8750, 'OptionsNewsCategory0EnabledToggleVMT'), (8782, 'OptionsNewsCategory1EnabledToggleVMT'), (8814, 'OptionsNewsCategory2EnabledToggleVMT'), (8846, 'OptionsNewsCategory3EnabledToggleVMT'), (8878, 'OptionsAutoFinanceDisplayToggleVMT'), (8910, 'OptionsAuctionStartPromptToggleVMT'), (8942, 'OptionsContextHintsEnabledToggleVMT'), (8974, 'OptionsAnimationsEnabledToggleVMT'), (9046, 'OptionsDisastersEnabledToggleVMT'), (9078, 'OptionsOwnershipOverlayToggleVMT'), (9110, 'OptionsRatingOverlayToggleVMT'), (9142, 'OptionsNoOverlayToggleVMT'), (8086, 'OptionsMusicEnabledToggleVMT'), (8118, 'OptionsTrack1EnabledToggleVMT'), (8150, 'OptionsTrack2EnabledToggleVMT'), (8182, 'OptionsTrack3EnabledToggleVMT'), (8214, 'OptionsTrack4EnabledToggleVMT'), (8246, 'OptionsTrack5EnabledToggleVMT'), (8278, 'OptionsTrack6EnabledToggleVMT'), (8310, 'OptionsTrack7EnabledToggleVMT'), (8342, 'OptionsTrack1SelectionToggleVMT'), (8374, 'OptionsTrack2SelectionToggleVMT'), (8406, 'OptionsTrack3SelectionToggleVMT'), (8438, 'OptionsTrack4SelectionToggleVMT'), (8470, 'OptionsTrack5SelectionToggleVMT'), (8502, 'OptionsTrack6SelectionToggleVMT'), (8534, 'OptionsTrack7SelectionToggleVMT'), (8566, 'OptionsMidiVolumeSliderVMT'), (8638, 'OptionsWaveVolumeSliderVMT'), (8710, 'OptionsNewsVolumeSliderVMT'), (9006, 'OptionsGameSpeedSliderVMT'), (7942, 'OptionsCloseButtonVMT'), (7978, 'OptionsDoneButtonVMT'), (8014, 'OptionsScoresButtonVMT'), (8050, 'OptionsCreditsButtonVMT'), (9174, 'ScoreCloseButtonVMT'), (9210, 'ScoreBackButtonVMT'), (9246, 'ScoreClearButtonVMT'), (9282, 'ScoreCategory1VMT'), (9314, 'ScoreCategory2VMT'), (9346, 'ScoreCategory3VMT'), (9378, 'ScoreCategory4VMT'), (9410, 'ScoreCategory5VMT'), (9442, 'ScoreCategory6VMT'), (9474, 'ScoreCategory0VMT')):
            self.assertEqual(symbols[name + 'Anchor'], (data_segment, address))
        for base, (name, _, slots) in CONTROL_VMTS.items():
            count = len(slots)
            with self.subTest(table=name):
                self.assertEqual(symbols[name], (data_segment, base))
                self.assertEqual(rebuilt.data_segment().at(base, 8), native.data_segment().at(base, 8))
                providers = []
                for owner, entry in _table_targets(native, base, count):
                    row = metadata['MAIN', owner * 0x10000 + entry]
                    providers.append(symbols[Path(row['file']).stem.upper() + '.' + row['symbol']])
                self.assertEqual(_table_targets(rebuilt, base, count), providers)
        # The menu initializer must use the shared tables and the same native constructors.
        owner, entry = symbols['UBERMENU.Tumenuform.InitializeMenu']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        self.assertEqual(size, 1733)
        instructions = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, size), 0))
        tables = (0x32A0, 0x32C8, 0x32EC, 0x3310, 0x3334, 0x3358)
        self.assertEqual([i.operands[-1].imm for i in instructions if i.mnemonic == 'mov'
                          and i.op_str.startswith('ax, ') and i.operands[-1].imm in tables], list(tables))
        calls = decompile.internal_call_address_targets(rebuilt)
        expected = [symbols['UIBASE.TBitmapSlider.Initialize']] + [symbols['UIBASE.TBitmapButton.Initialize']] * 5
        constructors = [calls[owner, entry + ins.address] for ins in instructions
                        if (owner, entry + ins.address) in calls
                        and calls[owner, entry + ins.address] in expected]
        self.assertEqual(constructors, expected)
        self.assertEqual(symbols['TerrainHeightMap'], (data_segment, 0x5500))
        # Native end-screen slot08 retains the display and its initializer.
        calls = decompile.internal_call_address_targets(rebuilt)
        for caller, callee in (('SCHLUSS.TEndingScoresButton.Activate', 'HIGHSCOR.Thighscoreform.ShowHighScoreWindow'),
                               ('HIGHSCOR.Thighscoreform.ShowHighScoreWindow', 'HIGHSCOR.Thighscoreform.InitializeHighScoreWindow'),
                               ('START.TStartLoadButton.Activate', 'LADEN.TLadenForm.InitializeMapLoader')):
            owner, entry = symbols[caller]
            size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
            self.assertIn(symbols[callee], [target for (segment, site), target in calls.items()
                                           if segment == owner and entry <= site < entry + size])

    def test_initialized_data_has_native_extent_without_constructor_adapters(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        data = rebuilt.data_segment()
        self.assertEqual(len(data.data), len(native.data_segment().data))
        symbols, owner = _linked_symbols()
        self.assertEqual(owner, data.index)
        for name, address in (('CalendarStateVMT', 0x1744), ('CreditCloseButtonVMT', 0x3D5C),
                              ('ProgressPercentIndicatorVMT', 0x3E4E), ('ClassSlotIndices', 0x134C),
                              ('TerrainHeightMap', 0x5500)):
            self.assertEqual(symbols[name], (owner, address))
        packaged = decompile.Image(ROOT / 'dist/HOLIDAY.EXE')
        data = packaged.data_segment()
        selectors = _internal_selector_sites(native, native.data_segment().index)
        self.assertEqual(_internal_selector_sites(packaged, data.index), selectors)
        self.assertEqual(data.data, native.data_segment().data)
        from rebrew.formats.ne_analysis import NeImage
        reference_image = NeImage(ORIGINAL)
        packaged_image = NeImage(ROOT / 'dist/HOLIDAY.EXE')
        owner = data.index
        self.assertEqual(packaged_image.seg_bytes(owner), reference_image.seg_bytes(owner))
        self.assertEqual(packaged_image.fixup_records(owner), reference_image.fixup_records(owner))

    def test_finance_mode_tables_share_native_pool_storage(self) -> None:
        import decompile
        from rebrew.metadata.data import load_data_metadata
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_segment = _linked_symbols()
        self.assertEqual(symbols['Data3200'], (data_segment, 0x3200))
        data = load_data_metadata(ROOT)
        parent = data['MAIN', 0x223200]
        self.assertEqual((parent['storage_kind'], parent['size'], parent['file']),
                         ('literal', 74, 'src/main/SCHLUSS.PAS'))
        for address in (0x3232, 0x3238, 0x323E, 0x3244):
            row = data['MAIN', 0x220000 + address]
            self.assertEqual((row['storage_kind'], row['backing'], row['size']), ('alias', 'Data3200_L0000', 6))
            self.assertEqual(rebuilt.data_segment().at(address, 6), native.data_segment().at(address, 6))
        metadata = load_metadata(ROOT)
        discoveries = {}
        for start, addresses, count in ((0x1F79, {0x3244}, 1),
                                        (0x09F7, {0x3235}, 2),
                                        (0x39BF, {0x3232, 0x3238}, 2)):
            with self.subTest(start=hex(start)):
                row = metadata['MAIN', 0xE0000 + start]
                if f"GELDMENU.{row['symbol']}" in symbols:
                    owner, entry = symbols[f"GELDMENU.{row['symbol']}"]
                else:
                    cls, method = row['symbol'].split('.', 1)
                    matches = [(segment.index, offset) for segment in rebuilt.segments
                               for name, offset in decompile.published_methods(segment, cls) if name == method]
                    self.assertEqual(len(matches), 1)
                    owner, entry = matches[0]
                if owner not in discoveries:
                    discoveries[owner] = {f.offset: f.size for f in decompile.discover(rebuilt.segments[owner])}
                reference = native.segments[14].at(start, row['size'])
                actual = rebuilt.segments[owner].at(entry, discoveries[owner][entry])
                expected = [bytes(ins.bytes) for ins in decompile.engine().disasm(reference, 0)
                            if ins.disp in addresses]
                emitted = [bytes(ins.bytes) for ins in decompile.engine().disasm(actual, 0)
                           if ins.disp in addresses]
                self.assertEqual(len(expected), count)
                self.assertEqual(emitted, expected)

    def test_set_views_use_logical_dgroup_bytes(self) -> None:
        native, actual = _image().data_segment(), _rebuilt_data()
        symbols, data_segment = _linked_symbols()
        base = symbols['MapFacing'][1] - 0x7C
        views = {
            0x1358: 'TerrainLikeStructureKinds',
            0x1378: 'TerrainDisplayStructureKinds',
            0x1418: 'StockInitializedBuildingKinds',
            0x1438: 'ResetAmountBuildingKinds',
        }
        for address, name in views.items():
            with self.subTest(address=hex(address), name=name):
                segment, start = symbols[name]
                self.assertEqual(segment, data_segment)
                self.assertEqual(start, base + address)
                self.assertEqual(actual[start:start + 32], native.at(address, 32))
                self.assertNotEqual(native.at(address, 32), native.at(address - 0xCE, 32))

    def test_event_request_and_typed_payment_helper(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['SOUND.RequestSabotageAtTile']
        reference = native.segments[20].at(0x1F65, 970)
        original_calls = [ins for ins in decompile.engine().disasm(reference, 0x1F65)
                          if ins.bytes[0] == 0xE8]
        self.assertEqual(len(original_calls), 9)
        self.assertTrue(all(ins.operands[0].imm == 0x1D5E for ins in original_calls))
        reached = set()
        for call in original_calls:
            position = entry + call.address - 0x1F65
            actual = next(decompile.engine().disasm(rebuilt.segments[owner].at(position, 3), position))
            self.assertEqual(actual.mnemonic, 'call')
            reached.add(actual.operands[0].imm)
        self.assertEqual(len(reached), 1)
        helper = reached.pop()
        metadata = load_metadata(ROOT)
        original_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        for start, size, built_start in ((0x1D5E, 501, helper), (0x1F65, 970, entry)):
            with self.subTest(start=hex(start)):
                reference = native.segments[20].at(start, size)
                actual = rebuilt.segments[owner].at(built_start, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                for call in (ins for ins in instructions if ins.mnemonic == 'lcall'):
                    expected = original_targets[20, start + call.address]
                    target = targets[owner, built_start + call.address]
                    if expected[0] < 25:
                        row = metadata['MAIN', expected[0] * 0x10000 + expected[1]]
                        symbol = f"{Path(row['file']).stem.upper()}.{row['symbol']}"
                        self.assertEqual(target, symbols[symbol])
                    elif expected == (33, 0x1899):
                        self.assertEqual(rebuilt.segments[target[0]].at(target[1], 32),
                                         native.segments[33].at(0x1899, 32))
                    else:
                        self.assertEqual(expected, (33, 0x1D8C))
                        # Complete Random(Word) wrapper; its RNG-helper operand is unresolved.
                        emitted = rebuilt.segments[target[0]].at(target[1], 29)
                        wrapper = native.segments[33].at(0x1D8C, 29)
                        self.assertEqual(emitted[:1] + emitted[3:], wrapper[:1] + wrapper[3:])
                    fields.update(range(call.address + 1, call.address + 5))
                if start == 0x1F65:
                    jump = next(ins for ins in instructions if ins.mnemonic == 'jmp' and ins.disp_size == 2)
                    position = jump.address + jump.disp_offset
                    table = int.from_bytes(actual[position:position + 2], 'little')
                    expected = struct.unpack('<9H', native.segments[20].at(jump.disp, 18))
                    emitted = struct.unpack('<9H', rebuilt.segments[owner].at(table, 18))
                    self.assertEqual(emitted, tuple(entry + value - start for value in expected))
                    fields.update(range(position, position + 2))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_finance_control_actions_preserve_complete_native_bodies(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['GELDMENU.TFinanceMenuButton.Activate']
        # The following caption literal starts immediately after this return.
        reference = native.segments[14].at(0x01E8, 18)
        actual = rebuilt.segments[owner].at(entry, 18)
        self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry), 18)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 8)
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        call, = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(decompile.internal_call_address_targets(native)[14, 0x01E8 + call.address],
                         (16, 0x0EA8))
        self.assertEqual(decompile.internal_call_address_targets(rebuilt)[owner, entry + call.address],
                         symbols['UBERMENU.Tumenuform.ShowMenu'])
        fields.update(range(call.address + 1, call.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))
        owner, entry = symbols['GELDMENU.TFinanceValueToggle.Activate']
        self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry), 152)
        reference = native.segments[14].at(0x01FC, 152)
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        targets = decompile.internal_call_address_targets(rebuilt)
        calls = [ins for ins in instructions if ins.bytes[0] == 0x9A]
        self.assertEqual(len(calls), 5)
        for call, provider in zip(calls[:2], ('ABRECHNE.ComputeSelectedPropertyValueCharge', 'GFX.FormatScaledInteger')):
            self.assertEqual(targets[owner, entry + call.address], symbols[provider])
        for call in calls:
            fields.update(range(call.address + 1, call.address + 5))
        literal = next(ins for ins in instructions if ins.mnemonic == 'mov' and ins.op_str == 'di, 0x1fa')
        position = literal.address + literal.imm_offset
        pool = int.from_bytes(actual[position:position + 2], 'little')
        self.assertEqual(rebuilt.segments[owner].at(pool, 2), native.segments[14].at(0x01FA, 2))
        self.assertEqual(pool - entry, -2)
        fields.update(range(position, position + 2))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_category_updates_preserve_complete_bodies_and_providers(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_segment = _linked_symbols()
        metadata = load_metadata(ROOT)
        original_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        data = {0x54F2: ('TileRenderDefinitionsPtr', 0), 0x5514: ('TileOwnerIdMap', 0),
                0x6F20: ('GlobalStatisticsSlotStorage', 2), 0x7372: ('BuildingAttributesPtr', 0)}
        for start, size in ((0x0EDA, 884), (0x124E, 907)):
            with self.subTest(start=hex(start)):
                reference = native.segments[15].at(start, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                fields = {byte for ins in instructions if ins.disp in data
                          for byte in range(ins.address + ins.disp_offset,
                                            ins.address + ins.disp_offset + ins.disp_size)}
                fields.update(byte for call in calls for byte in range(call.address + 1, call.address + 5))
                pattern = b''.join(b'.' if i in fields else re.escape(bytes([v])) for i, v in enumerate(reference))
                matches = [(segment, match.start()) for segment in rebuilt.segments
                           for match in re.finditer(pattern, segment.data, re.DOTALL)]
                self.assertEqual(len(matches), 1)
                segment, entry = matches[0]
                actual = segment.at(entry, size)
                for ins in instructions:
                    if ins.disp in data:
                        symbol, addend = data[ins.disp]
                        owner, address = symbols[symbol]
                        self.assertEqual(owner, data_segment)
                        self.assertEqual(struct.unpack_from('<H', actual, ins.address + ins.disp_offset)[0], address + addend)
                for call in calls:
                    identity = original_targets[15, start + call.address]
                    self.assertEqual(targets[segment.index, entry + call.address],
                                     symbols[metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']])

    def test_compass_formatters_and_byte_category_use_native_calls(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        queries = {(6, 0x11A0): 'FormatScaledInteger', (6, 0x13DA): 'FormatScaledHundredths',
                   (2, 0x2493): 'GetTileStatisticsCategory'}
        linked = {symbols[name]: identity for identity, name in queries.items()}
        original_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        owner, entry = symbols['TInfobox2.DrawInfoBoxTextRow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        native_size = metadata['MAIN', 0x7014B]['size']
        expected = sorted((offset, target) for (segment, offset), target in original_targets.items()
                          if segment == 7 and 0x014B <= offset < 0x014B + native_size and target in queries)
        actual = sorted((offset, linked[target]) for (segment, offset), target in targets.items()
                        if segment == owner and entry <= offset < entry + size and target in linked)
        self.assertEqual([target for _, target in actual], [target for _, target in expected])
        self.assertEqual(len(actual), 5)
        for (left, target), (right, _) in zip(expected, actual):
            if target == (2, 0x2493):
                self.assertEqual(native.segments[7].at(left - 8, 8),
                                 rebuilt.segments[owner].at(right - 8, 8))
                self.assertEqual(native.segments[7].at(left + 5, 3),
                                 rebuilt.segments[owner].at(right + 5, 3))
        owner, entry = symbols['GetTileStatisticsCategory']
        reference = native.segments[2].at(0x2493, metadata['MAIN', 0x22493]['size'])
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_event_queries_use_exported_native_callees(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        queries = {(16, 0x2831): 'CanExtendConstructionDragLine', (17, 0x4BFA): 'GetRotatedSlopeKind',
                   (10, 0x245B): 'IsMapTileVisible', (0, 0x3E51): 'ReadBoundedMaxCellHeight',
                   (19, 0x00EF): 'GetNearestMapCorner', (20, 0x0EC8): 'HasSabotageKindAtPosition',
                   (17, 0x5386): 'IsNextActorStepBlocked'}
        linked = {symbols[name]: identity for identity, name in queries.items()}
        original_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        count = 0
        for start in (0x0014, 0x2373, 0x2CE5, 0x5293):
            with self.subTest(start=hex(start)):
                row = metadata['MAIN', 0x120000 + start]
                owner, entry = symbols[row['symbol']]
                size = next(f.size for f in decompile.discover(rebuilt.segments[owner])
                            if f.offset == entry)
                expected = sorted((offset, target) for (segment, offset), target in original_targets.items()
                                  if segment == 18 and start <= offset < start + row['size'] and target in queries)
                actual = sorted((offset, linked[target]) for (segment, offset), target in targets.items()
                                if segment == owner and entry <= offset < entry + size and target in linked)
                self.assertEqual([target for _, target in actual], [target for _, target in expected])
                for (left, target), (right, _) in zip(expected, actual):
                    if target == (20, 0x0EC8):
                        # Packed coordinates retain the native high/low-word push order.
                        self.assertEqual(native.segments[18].at(left - 8, 8),
                                         rebuilt.segments[owner].at(right - 8, 8))
                count += len(actual)
        self.assertEqual(count, 44)
        source = (ROOT / 'src/main/EREIGN.PAS').read_text()
        self.assertEqual(source.count('Integer(DUMMY.ReadBoundedMaxCellHeight('), 6)

    def test_finance_cleanup_and_state_io_preserve_native_provider_order(self) -> None:
        import decompile
        rebuilt = decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        calls = decompile.internal_call_address_targets(rebuilt)
        owner, entry = symbols['GELDMENU.TGeldmenuform.ReleaseFinanceWindowResources']
        self.assertEqual(calls[owner,entry+9],(30,0x56CE))
        for site in (30,51,72,93):
            self.assertEqual(calls[owner,entry+site],(33,0x019C))
        for site in (108,123,138,153,168,183,198,213,228):
            self.assertEqual(calls[owner,entry+site],(33,0x20C4))
        self.assertEqual(rebuilt.segments[owner].at(entry+234,3),bytes.fromhex('ca0400'))
        for name,provider in (('TGeldmenuform.WriteFinanceWindowState',0x0CBE),('TGeldmenuform.ReadFinanceWindowState',0x0CB7)):
            with self.subTest(method=name):
                owner, entry = symbols['GELDMENU.'+name]
                for site in (23,48,73,98,123,148,173,200):
                    self.assertEqual(calls[owner,entry+site],(33,provider))
                self.assertEqual(rebuilt.segments[owner].at(entry+206,3),bytes.fromhex('ca0800'))

    def test_finance_text_and_background_use_native_shared_providers(self) -> None:
        import decompile
        rebuilt = decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        calls = decompile.internal_call_address_targets(rebuilt)
        owner, entry = symbols['GELDMENU.TGeldmenuform.DrawFinanceText']
        sites = (0xD0, 0x142, 0x1B4, 0x226, 0x298, 0x30D)
        for site in sites:
            self.assertEqual(calls[owner,entry+site],symbols['GFX.DrawBitmapText'])
        blit_owner, blit_entry = symbols['GELDMENU.TGeldmenuform.RestoreFinanceItemBackground']
        self.assertEqual(_far_ordinal_import_sites(rebuilt)[blit_owner,blit_entry+0xDF],('GDI',34))
        for obsolete in ('Far12DA','FarF2F','FarFA1','Far1013','Far1085','Far10FA','Far1375'):
            self.assertNotIn('GELDMENU.'+obsolete,symbols)

    def test_finance_captions_use_native_control_slots_and_repaint_provider(self) -> None:
        import decompile
        rebuilt = decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['GELDMENU.TGeldmenuform.RefreshFinanceValueCaptions']
        actual = rebuilt.segments[owner].at(entry,460)
        self.assertEqual(actual[-3:],bytes.fromhex('ca0400'))
        instructions = list(decompile.engine().disasm(actual,0))
        virtual = [i for i in instructions if i.mnemonic=='lcall' and i.operands[0].type!=2]
        self.assertEqual([(i.address,i.disp) for i in virtual],
                         [(47,12),(82,24),(108,20),(142,12),(177,24),(203,20),
                          (237,12),(272,24),(298,20),(392,12),(427,24),(453,20)])
        for ins in virtual:
            self.assertEqual(actual[ins.address-4:ins.address],bytes.fromhex('268b7d09'))
            self.assertEqual(bytes(ins.bytes),bytes((0xFF,0x5D,ins.disp)))
        calls = decompile.internal_call_address_targets(rebuilt)
        redraw_owner, redraw_entry = symbols['GELDMENU.TGeldmenuform.RedrawFinanceWindow']
        self.assertEqual(calls[redraw_owner,redraw_entry+0x4B],(29,0x22C6))
        self.assertNotIn('GELDMENU.Far1F73',symbols)

    def test_finance_queries_use_direct_native_calls_and_arguments(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        original_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        queries = {(1, 0x062C): 'ABRECHNE.ComputeSelectedPropertyValueCharge',
                   (15, 0x057A): 'WORLDOBJ.GetActorLoanBalance',
                   (1, 0x0C6E): 'ABRECHNE.ComputeActorNetWorth',
                   (15, 0x014C): 'WORLDOBJ.GetActorGuestCount',
                   (1, 0x05D9): 'ABRECHNE.ComputeActorCompanyCharge'}
        linked = {symbols[name]: identity for identity, name in queries.items()}
        discoveries = {}
        count = 0
        for start in (0x01FC, 0x1D1F, 0x210A, 0x270F, 0x2E6C, 0x04D3):
            with self.subTest(start=hex(start)):
                row = metadata['MAIN', 0xE0000 + start]
                binding = f"GELDMENU.{row['symbol']}"
                if binding in symbols:
                    owner, entry = symbols[binding]
                else:
                    cls, method = row['symbol'].split('.', 1)
                    matches = [(segment.index, offset) for segment in rebuilt.segments
                               for name, offset in decompile.published_methods(segment, cls) if name == method]
                    self.assertEqual(len(matches), 1)
                    owner, entry = matches[0]
                if owner not in discoveries:
                    discoveries[owner] = {f.offset: f.size for f in decompile.discover(rebuilt.segments[owner])}
                size = discoveries[owner][entry]
                expected = sorted((address, target) for (segment, address), target in original_targets.items()
                                  if segment == 14 and start <= address < start + row['size'] and target in queries)
                actual = sorted((address, linked[target]) for (segment, address), target in targets.items()
                                if segment == owner and entry <= address < entry + size and target in linked)
                self.assertTrue(expected)
                self.assertEqual([target for _, target in actual], [target for _, target in expected])
                for (left, target), (right, _) in zip(expected, actual):
                    if target == (1, 0x062C):
                        continue
                    argument_size = 4 if start == 0x210A else 2
                    self.assertEqual(native.segments[14].at(left - argument_size, argument_size),
                                     rebuilt.segments[owner].at(right - argument_size, argument_size))
                count += len(actual)
        self.assertEqual(count, 10)

    def test_date_formatter_and_callers_preserve_complete_native_layouts(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        roots = ((6, 0x0148, 283, 'TCalendarState.FormatDate'), (2, 0x26FA, 294, 'RefreshGameWindowState'),
                 (2, 0x2820, 336, 'ApplyAudioAndRefreshWindows'), (9, 0x0A54, 2197, 'QueueNewsMessage'),
                 (4, 0x1E9B, 1541, 'THauptschirm.AnimationsTimerTimer'))
        for segment, start, size, name in roots:
            with self.subTest(name=name):
                if name.startswith('THauptschirm.'):
                    locations = [(seg.index, offset) for seg in rebuilt.segments
                                 for method, offset in decompile.published_methods(seg, 'THauptschirm')
                                 if method == 'AnimationsTimerTimer']
                    self.assertEqual(len(locations), 1)
                    owner, entry = locations[0]
                else:
                    owner, entry = symbols[name]
                reference = native.segments[segment].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                for ins in instructions:
                    if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                        identity = native_targets.get((segment, start + ins.address))
                        if identity and identity[0] <= 24:
                            provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                            self.assertEqual(targets[owner, entry + ins.address], symbols[provider])
                        if segment == 6:
                            target = targets[owner, entry + ins.address]
                            if identity in ((33, 0x15E7), (33, 0x164C)):
                                length = 36 if identity[1] == 0x15E7 else 44
                                self.assertEqual(rebuilt.segments[target[0]].at(target[1], length),
                                                 native.segments[33].at(identity[1], length))
                            else:
                                self.assertEqual(identity, (32, 0x0764))
                                self.assertEqual(target, symbols['IntToStr'])
                        fields.update(range(ins.address + 1, ins.address + 5))
                    elif ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        prefix = 10 if segment == 9 else 28
                        self.assertIn(ins.disp, (0x0A4A, 0x1E7F, 0x1E89))
                        site = ins.address + ins.disp_offset
                        self.assertEqual(struct.unpack_from('<H', actual, site)[0],
                                         (ins.disp + entry - start) & 0xFFFF)
                        fields.update(range(site, site + ins.disp_size))
                        table = native.segments[segment].at(start - prefix, prefix)
                        built_table = rebuilt.segments[owner].at(entry - prefix, prefix)
                        for offset in range(0, prefix, 2):
                            word = struct.unpack_from('<H', table, offset)[0]
                            self.assertTrue(start <= word < start + size)
                            self.assertEqual(struct.unpack_from('<H', built_table, offset)[0], word + entry - start)
                    elif segment == 6 and ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x'):
                        word = ins.operands[1].imm
                        self.assertTrue(start - 16 <= word < start)
                        site = ins.address + ins.imm_offset
                        self.assertEqual(struct.unpack_from('<H', actual, site)[0], word + entry - start)
                        fields.update(range(site, site + ins.imm_size))
                    elif ins.mnemonic == 'mov' and ((segment == 9 and ins.op_str == 'di, 0xa45')
                                                     or (segment == 4 and ins.op_str == 'di, 0x1e7d')):
                        prefix, literal = (15, b'\x04kein') if segment == 9 else (30, b'\x01 ')
                        site = ins.address + ins.imm_offset
                        self.assertEqual(struct.unpack_from('<H', actual, site)[0], entry - prefix)
                        self.assertEqual(rebuilt.segments[owner].at(entry - prefix, len(literal)), literal)
                        fields.update(range(site, site + ins.imm_size))
                    elif segment == 9 and ins.mnemonic == 'add' and ins.op_str == 'di, 0x5304':
                        site = ins.address + ins.imm_offset
                        self.assertEqual(struct.unpack_from('<H', actual, site)[0], symbols['SpeechDirectoryPaths'][1])
                        fields.update(range(site, site + ins.imm_size))
                if segment == 6:
                    self.assertEqual(rebuilt.segments[owner].at(entry - 16, 16), native.segments[6].at(0x138, 16))
                if segment == 4:
                    phases = struct.unpack('<5H', rebuilt.segments[owner].at(entry - 28, 10))
                    expected = ('AdvanceTimedEvents', 'AdvanceSabotageAndBuildingEvents', 'UpdatePalmTreeGrowth', 'UpdateLodgingNodeTouristTiles', 'UpdatePalmTreeGrowth')
                    self.assertEqual([targets[owner, word] for word in phases], [symbols[value] for value in expected])
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_bitmap_allocation_and_loading_preserve_native_prefixes(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        for segment, start, size, count, name in (
                (12, 0x14F1, 0x43C, 15, 'OPTIONEN.TOptionenform.InitializeOptionsWindow'),
                (11, 0x27E6, 0x79C, 27, 'START.TStartform.InitializeStartWindow')):
            with self.subTest(name=name):
                self._assert_bitmap_sequence(native, rebuilt, (segment, start), symbols[name],
                                             size, count, symbols)
        # The numeric caption uses the same implicit temporary as the filenames.
        owner, entry = symbols['START.TStartform.InitializeStartWindow']
        target_calls = decompile.internal_call_address_targets(rebuilt)
        candidates = [site for (segment, site), target in target_calls.items()
                      if segment == owner and entry <= site < entry + next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
                      and target == symbols['IntToStr']]
        self.assertEqual(len(candidates), 1)
        actual = rebuilt.segments[owner].at(candidates[0] - 15, 20)
        reference = native.segments[11].at(0x27E6 + 0xB03, 20)
        self.assertEqual(actual[:7], reference[:7])
        self.assertEqual(struct.unpack_from('<H', actual, 7)[0], symbols['Data1400'][1] + 120)
        self.assertEqual(actual[9:16], reference[9:16])

    def test_start_window_controls_preserve_native_constructor_packets(self) -> None:
        import collections
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, entry = symbols['START.TStartform.InitializeStartWindow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        native_calls = decompile.internal_call_address_targets(native)
        actual_calls = decompile.internal_call_address_targets(rebuilt)
        packets = []
        for image, segment, start, extent, target in (
                (native, 11, 0x27E6, 4987, {(24, 0x02A2), (24, 0x0559), (24, 0x072C), (24, 0x083B), (24, 0x09EB), (24, 0x1930)}),
                (rebuilt, owner, entry, size, {symbols['UIBASE.TTextLabel.Initialize'], symbols['UIBASE.TBitmapToggle.Initialize'],
                                             symbols['UIBASE.TExtendedBitmapToggle.Initialize'], symbols['UIBASE.TBitmapButton.Initialize'],
                                             symbols['UIBASE.TBitmapSlider.Initialize'], symbols['UIBASE.TTextInput.Initialize']})):
            calls = native_calls if image is native else actual_calls
            instructions = list(decompile.engine().disasm(image.segments[segment].at(start, extent), start))
            found = []
            for index, ins in enumerate(instructions):
                if calls.get((segment, ins.address)) not in target:
                    continue
                previous = [n for n in range(index) if instructions[n].mnemonic == 'lcall']
                self.assertTrue(previous)
                boundary = previous[-1]
                if calls.get((segment, instructions[boundary].address)) == ((32, 0x0764) if image is native else symbols['IntToStr']):
                    boundary = previous[-2]
                first = instructions[boundary].address + instructions[boundary].size
                found.append((first, image.segments[segment].at(first, ins.address + ins.size - first)))
            self.assertEqual(len(found), 52)
            packets.append(found)
        totals, captions = collections.Counter(), []
        providers = {(24, 0x02A2): symbols['UIBASE.TTextLabel.Initialize'],
                     (24, 0x0559): symbols['UIBASE.TBitmapToggle.Initialize'],
                     (24, 0x072C): symbols['UIBASE.TExtendedBitmapToggle.Initialize'],
                     (24, 0x083B): symbols['UIBASE.TBitmapButton.Initialize'],
                     (24, 0x09EB): symbols['UIBASE.TBitmapSlider.Initialize'],
                     (24, 0x1930): symbols['UIBASE.TTextInput.Initialize'],
                     (32, 0x0764): symbols['IntToStr']}
        for (native_start, reference), (actual_start, actual) in zip(*packets):
            self.assertEqual(len(actual), len(reference))
            instructions = list(decompile.engine().disasm(reference, 0))
            fields = set()
            for index, ins in enumerate(instructions):
                if ins.mnemonic == 'lcall':
                    target = native_calls[11, native_start + ins.address]
                    self.assertIn(target, providers)
                    self.assertEqual(actual_calls[owner, actual_start + ins.address], providers[target])
                    fields.update(range(ins.address + 1, ins.address + 5))
                    totals['calls'] += 1
                if (ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x')
                        and instructions[index + 1].op_str == 'cs'):
                    self.assertEqual((instructions[index + 1].mnemonic, instructions[index + 1].op_str), ('push', 'cs'))
                    position = ins.address + ins.imm_offset
                    values = []
                    for image, segment, body in ((native, 11, reference), (rebuilt, owner, actual)):
                        at = int.from_bytes(body[position:position + 2], 'little')
                        data = image.segments[segment].data
                        self.assertLess(at + data[at], len(data))
                        values.append(data[at + 1:at + 1 + data[at]].decode('cp1252'))
                    self.assertEqual(values[1], values[0])
                    captions.append(values[0])
                    fields.update((position, position + 1))
                if ins.disp_size and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:')):
                    self.assertEqual(ins.disp, 0x1478)
                    self.assertEqual(symbols['Data1400'][0], data_owner)
                    position = ins.address + ins.disp_offset
                    self.assertEqual(int.from_bytes(actual[position:position + 2], 'little'), symbols['Data1400'][1] + 120)
                    fields.update((position, position + 1))
                    totals['data'] += 1
            self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                             bytes(v for i, v in enumerate(reference) if i not in fields))
            totals['fixed'] += len(reference) - len(fields)
            totals['bytes'] += len(reference)
        self.assertEqual(captions, [''] * 6 + ['Moritz Baer', 'Niels Kokkelink', 'Rainer Michael'] + [''] * 36)
        self.assertEqual(dict(totals), {'calls': 53, 'data': 1, 'fixed': 2252, 'bytes': 2556})
        self.assertNotIn('START.Far2A2', symbols)
        self.assertNotIn('START.Far559', symbols)
        self.assertNotIn('START.Far72C', symbols)
        for name in ('Far83B', 'Far9EB', 'Far1930'):
            self.assertNotIn('START.' + name, symbols)

    def test_start_window_setup_tail_preserves_native_geometry_and_defaults(self) -> None:
        import decompile
        from capstone.x86 import X86_OP_IMM
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, entry = symbols['START.TStartform.InitializeStartWindow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        reference = native.segments[11].at(0x397E, 483)
        actual = rebuilt.segments[owner].at(entry + size - 483, 483)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 483)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        bindings = {0x54FC: ('DisplayWidth', 0), 0x54FE: ('DisplayHeight', 0),
                    0x6ECE: ('StartScenarioModeActive', 0), 0x66CE: ('StartNormalModeCaption', 0),
                    0x68CE: ('StartScenarioDescriptions', 0), 0x8C: ('EconomyDifficultyBytes', 0),
                    0x8E: ('TerrainPresetRow', 0), 0x90: ('TerrainPresetColumn', 0), 0x92: ('GeneratedRiverCount', 0),
                    0x1478: ('Data1400', 120), 0x8A: ('TerrainGeneratorMode', 0)}
        fields, data_fields, providers = set(), [], []
        for ins in instructions:
            position, address = None, None
            if ins.disp_size == 2 and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:')):
                position, address = ins.address + ins.disp_offset, ins.disp
            elif ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x'):
                position, address = ins.address + ins.imm_offset, ins.operands[1].imm
            if address is not None:
                symbol, bias = bindings[address]
                self.assertEqual(symbols[symbol][0], data_owner)
                fields.update((position, position + 1))
                data_fields.append((position, symbols[symbol][1] + bias))
            if ins.mnemonic == 'lcall':
                self.assertEqual(ins.operands[0].type, X86_OP_IMM)
                identity = native_calls[11, 0x397E + ins.address]
                target = calls[owner, entry + size - 483 + ins.address]
                if identity == (11, 0x1ED0):
                    self.assertEqual(target, symbols['START.TStartform.LoadStartWindowText'])
                else:
                    expected_owner = symbols['CONTROLS.$CODE'][0] if identity[0] == 29 else identity[0]
                    self.assertEqual(target, (expected_owner, identity[1]))
                    length = 34 if identity[0] == 29 else 36
                    self.assertEqual(rebuilt.segments[target[0]].at(target[1], length),
                                     native.segments[identity[0]].at(identity[1], length))
                providers.append(identity)
                fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(providers, [(29, 0x17E1), (29, 0x17BF), (29, 0x17E1), (29, 0x17BF),
                                     (29, 0x179D), (29, 0x177B), (29, 0x179D), (29, 0x177B),
                                     (11, 0x1ED0), (33, 0x15E7), (33, 0x15E7)])
        self.assertEqual((len(data_fields), 483 - len(fields)), (11, 417))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))
        def check_data(body):
            for position, address in data_fields:
                self.assertEqual(int.from_bytes(body[position:position + 2], 'little'), address)
        check_data(actual)
        wrong = bytearray(actual)
        position, address = data_fields[0]
        wrong[position:position + 2] = (address + 2).to_bytes(2, 'little')
        with self.assertRaises(AssertionError):
            check_data(wrong)
        for name in ('START.Far177B', 'START.Far179D', 'START.Far17BF'):
            self.assertNotIn(name, symbols)

    def test_close_bitmap_form_preserves_complete_native_body(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['DUMMY.TDummyForm.InitializeDummyCloseImage']
        self._assert_bitmap_sequence(native, rebuilt, (0, 0x3C01),
                                     (owner, entry), 76, 1, symbols)
        reference = native.segments[0].at(0x3C01, 235)
        actual = rebuilt.segments[owner].at(entry, 235)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        providers = {27: 'EXTCTRLS.Frame3D', 28: 'GRAPHICS.InitGraphics',
                     29: 'CONTROLS.FindControl', 30: 'FORMS.GetParentForm',
                     33: 'SYSTEM.FSafeDivide'}
        fields = {0xB, 0xC, 0x28, 0x29, 0x32, 0x33}
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 235)
        for ins in instructions:
            if ins.mnemonic != 'lcall' or len(ins.operands) != 2:
                continue
            segment, offset = native_calls[0, 0x3C01 + ins.address]
            target = calls[owner, entry + ins.address]
            self.assertEqual(target, (symbols[providers[segment]][0], offset))
            if segment == 29:
                self.assertEqual(rebuilt.segments[target[0]].at(target[1], 34),
                                 native.segments[segment].at(offset, 34))
            fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))
        self.assertEqual(rebuilt.segments[owner].at(entry - 10, 10), b'\x09close.bmp')

    def test_overview_bitmap_loader_preserves_complete_native_body_and_caller(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['TUebersichtsmap2.InitializeOverviewWindow']
        self._assert_bitmap_sequence(native, rebuilt, (23, 0x4538),
                                     (owner, entry), 0x43C, 15, symbols)
        reference = native.segments[23].at(0x4538, 1521)
        actual = rebuilt.segments[owner].at(entry, 1521)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 1521)
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 1521)
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        metadata = load_metadata(ROOT)
        providers = {28: 'GRAPHICS.InitGraphics', 29: 'CONTROLS.FindControl',
                     30: 'FORMS.GetParentForm', 33: 'SYSTEM.FSafeDivide'}
        allocations = []
        for index, ins in enumerate(instructions):
            if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                segment, offset = native_calls[23, 0x4538 + ins.address]
                target = calls[owner, entry + ins.address]
                if segment <= 24:
                    provider = metadata['MAIN', segment * 0x10000 + offset]['symbol']
                    self.assertEqual(target, symbols[provider])
                else:
                    self.assertEqual(target, (symbols[providers[segment]][0], offset))
                    if segment == 29:
                        self.assertEqual(rebuilt.segments[target[0]].at(target[1], 34),
                                         native.segments[segment].at(offset, 34))
                    if (segment, offset) == (33, 0x0182):
                        argument = instructions[index - 1]
                        self.assertEqual(argument.mnemonic, 'push')
                        allocations.append(argument.operands[0].imm)
                fields.update(range(ins.address + 1, ins.address + 5))
            elif ins.mnemonic == 'mov' and ins.op_str.startswith(('di, 0x', 'dx, 0x')):
                # The bitmap-prefix check validates these class and literal operands.
                self.assertLess(ins.address, 0x43C)
                fields.update(range(ins.address + ins.imm_offset,
                                    ins.address + ins.imm_offset + ins.imm_size))
        self.assertEqual(allocations, [0x30, 0x160, 0x100])
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))
        sites = [site for site, target in calls.items() if target == (owner, entry)]
        original_sites = [site for site, target in native_calls.items() if target == (23, 0x4538)]
        self.assertEqual(len(sites), 1)
        self.assertEqual(len(original_sites), 1)
        caller, site = sites[0]
        root_owner, root_entry = symbols['LoadGameResources']
        self.assertEqual(caller, root_owner)
        private = next(f for f in decompile.discover(rebuilt.segments[caller])
                       if f.offset <= site < f.offset + f.size)
        root = next(f for f in decompile.discover(rebuilt.segments[root_owner])
                    if f.offset == root_entry)
        near_calls = [ins.operands[0].imm for ins in decompile.engine().disasm(
                      rebuilt.segments[root_owner].at(root_entry, root.size), root_entry)
                      if ins.mnemonic == 'call']
        self.assertEqual(near_calls[-1], private.offset)
        argument = rebuilt.segments[caller].at(site - 6, 7)
        original_caller, original_site = original_sites[0]
        self.assertEqual(original_caller, 6)
        self.assertTrue(0x36E5 <= original_site < 0x38A3)
        original_argument = native.segments[original_caller].at(original_site - 6, 7)
        self.assertEqual(argument[:2] + argument[4:], original_argument[:2] + original_argument[4:])
        self.assertEqual(struct.unpack_from('<H', argument, 2)[0], symbols['OverviewMapFormPtr'][1])

    def test_house_text_and_bitmap_loader_preserves_complete_native_body(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['LoadNewsMonitorResources']
        reference = native.segments[9].at(0x1FFD, 1184)
        actual = rebuilt.segments[owner].at(entry, 1184)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 1184)
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 1184)
        self.assertEqual(rebuilt.segments[owner].at(entry - 108, 108),
                         native.segments[9].at(0x1F91, 108))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        providers = {28: 'GRAPHICS.InitGraphics', 33: 'SYSTEM.FSafeDivide'}
        literals, allocations, bitmap_roots = [], [], []
        for index, ins in enumerate(instructions):
            if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                segment, offset = native_calls[9, 0x1FFD + ins.address]
                target = calls[owner, entry + ins.address]
                self.assertEqual(target, (symbols[providers[segment]][0], offset))
                if (segment, offset) == (33, 0x0182):
                    argument = instructions[index - 1]
                    self.assertEqual(argument.mnemonic, 'push')
                    allocations.append(argument.operands[0].imm)
                elif (segment, offset) == (28, 0x535A):
                    bitmap_roots.append(ins.address - 11)
                fields.update(range(ins.address + 1, ins.address + 5))
            elif ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x'):
                value = ins.operands[1].imm
                position = ins.address + ins.imm_offset
                if value in _LINKED_DATA:
                    symbol, addend = _LINKED_DATA[value]
                    expected = symbols[symbol][1] + addend
                else:
                    self.assertTrue(0x1F91 <= value < 0x1FFD)
                    expected = value + entry - 0x1FFD
                    literals.append(native.segments[9].at(value + 1, native.segments[9].data[value]))
                self.assertEqual(struct.unpack_from('<H', actual, position)[0], expected)
                fields.update(range(position, position + ins.imm_size))
            elif ins.mnemonic == 'mov' and ins.op_str.startswith('dx, 0x'):
                fields.update(range(ins.address + ins.imm_offset,
                                    ins.address + ins.imm_offset + ins.imm_size))
        self.assertEqual(allocations, [0x5A00, 0x1F, 0xDB6, 0x1CD8])
        self.assertEqual(literals, [b'nachrich.txt', b'filename.dat', b'filmname.dat',
                                   b'sounname.dat', b'kein Datum', b'tvbild.BMP',
                                   b'tvanim.BMP', b'tvknopf.BMP', b'tvleis.BMP'])
        self.assertEqual(len(bitmap_roots), 4)
        for start in bitmap_roots:
            self._assert_bitmap_sequence(native, rebuilt, (9, 0x1FFD + start),
                                         (owner, entry + start), 62, 1, symbols)
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_region_walkers_and_recursive_helpers_preserve_complete_native_bodies(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, parent = symbols['LowerTerrainVertexWithCost']
        # The second walker is private; its complete size and entry prefix are unique.
        prefix = native.segments[22].at(0x2053, 16)
        ranges = [f for f in decompile.discover(rebuilt.segments[owner])
                  if f.size == 650 and rebuilt.segments[owner].at(f.offset, 16) == prefix]
        self.assertEqual(len(ranges), 1)
        pairs = [
                (0x1907, parent, 845, 0x12C7, 1600),
                (0x2053, ranges[0].offset, 650, 0x1C54, 1023)]
        for start, size, child_start in ((0x0130, 192, 0x0002), (0x1290, 55, 0x1162)):
            prefix = native.segments[22].at(start, 12)
            matches = [f for f in decompile.discover(rebuilt.segments[owner])
                       if f.size == size and rebuilt.segments[owner].at(f.offset, 12) == prefix]
            self.assertEqual(len(matches), 1)
            pairs.append((start, matches[0].offset, size, child_start, 302))
        for parent_start, parent, parent_size, child_start, child_size in pairs:
            parent_instructions = list(decompile.engine().disasm(
                                       rebuilt.segments[owner].at(parent, parent_size), parent))
            child_calls = [ins for ins in parent_instructions if ins.mnemonic == 'call']
            self.assertEqual(len(child_calls), 1)
            child = child_calls[0].operands[0].imm & 0xFFFF
            metadata = load_metadata(ROOT)
            self.assertEqual((metadata['MAIN', 0x160000 + child_start]['file'],
                              metadata['MAIN', 0x160000 + child_start]['symbol'],
                              metadata['MAIN', 0x160000 + child_start]['size']),
                             ('src/main/MAP.PAS', _native_symbols()[22, child_start], child_size))
            native_calls = decompile.internal_call_address_targets(native)
            calls = decompile.internal_call_address_targets(rebuilt)
            for start, entry, size, expected_near in ((parent_start, parent, parent_size, 1),
                                                     (child_start, child, child_size, 4)):
                with self.subTest(start=hex(start)):
                    reference = native.segments[22].at(start, size)
                    actual = rebuilt.segments[owner].at(entry, size)
                    instructions = list(decompile.engine().disasm(reference, 0))
                    actual_instructions = list(decompile.engine().disasm(actual, 0))
                    self.assertEqual(sum(ins.size for ins in instructions), size)
                    self.assertEqual(len(actual_instructions), len(instructions))
                    self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                          if f.offset == entry).size, size)
                    _assert_data_operands(instructions, actual)
                    fields = _data_operand_bytes(instructions)
                    near_count, memory_operations = 0, []
                    for index, (ins, compiled) in enumerate(zip(instructions, actual_instructions)):
                        if ins.mnemonic == 'lcall':
                            self.assertEqual(len(ins.operands), 2)
                            segment, offset = native_calls[22, start + ins.address]
                            target = calls[owner, entry + ins.address]
                            if segment <= 24:
                                provider = metadata['MAIN', segment * 0x10000 + offset]['symbol']
                                self.assertEqual(target, symbols[provider])
                            else:
                                self.assertEqual(segment, 33)
                                self.assertIn(offset, (0x0182, 0x019C))
                                self.assertEqual(target, (symbols['SYSTEM.FSafeDivide'][0], offset))
                                argument = instructions[index - 1]
                                self.assertEqual(argument.mnemonic, 'push')
                                memory_operations.append((offset, argument.operands[0].imm))
                            fields.update(range(ins.address + 1, ins.address + 5))
                        elif ins.mnemonic == 'call':
                            near_count += 1
                            self.assertEqual((start + ins.operands[0].imm) & 0xFFFF, child_start)
                            self.assertEqual(compiled.mnemonic, 'call')
                            self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF, child)
                            fields.update(range(ins.address + 1, ins.address + 3))
                    self.assertEqual(near_count, expected_near)
                    self.assertEqual(memory_operations, [(0x182, 0x691), (0x182, 0x691),
                                                         (0x19C, 0x691), (0x19C, 0x691)]
                                     if start == parent_start and parent_start in (0x1907, 0x2053) else [])
                    self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                     bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_component_label_pass_preserves_five_native_bodies_and_switch_table(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['LowerTerrainVertexWithCost'][0]
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}
        prefix = native.segments[22].at(0x29C0, 7)
        parents = [f for f in functions.values()
                   if f.size == 475 and rebuilt.segments[owner].at(f.offset, 7) == prefix]
        self.assertEqual(len(parents), 1)
        parent = parents[0].offset

        def near_targets(entry, size):
            return [ins.operands[0].imm & 0xFFFF for ins in decompile.engine().disasm(
                    rebuilt.segments[owner].at(entry, size), entry) if ins.mnemonic == 'call']

        parent_targets = near_targets(parent, 475)
        self.assertEqual(len(parent_targets), 2)
        self.assertEqual(len(set(parent_targets)), 1)
        middle = parent_targets[0]
        helpers = sorted(set(near_targets(middle, 1533)))
        self.assertEqual(len(helpers), 3)
        locations = {0x29C0: parent, 0x23C3: middle,
                     **dict(zip((0x22DD, 0x233B, 0x239A), helpers))}
        specs = ((0x29C0, 475, 'RebuildLandRegions', 2),
                 (0x23C3, 1533, 'FloodFillLandRegion', 26),
                 (0x22DD, 94, 'PushState', 0), (0x233B, 95, 'PopState', 0),
                 (0x239A, 29, 'EnterCell', 0))
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        table = struct.unpack('<6H', native.segments[22].at(0x23B7, 12))
        actual_table = struct.unpack('<6H', rebuilt.segments[owner].at(middle - 12, 12))
        for original, compiled in zip(table, actual_table):
            self.assertTrue(0x23C3 <= original < 0x23C3 + 1533)
            self.assertEqual(compiled, original + middle - 0x23C3)
        for start, size, name, expected_near in specs:
            with self.subTest(name=name):
                entry = locations[start]
                row = metadata['MAIN', 0x160000 + start]
                self.assertEqual((row['file'], row['symbol'], row['size']),
                                 ('src/main/MAP.PAS', name, size))
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                actual_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(actual_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, memory_operations = 0, []
                for index, (ins, compiled) in enumerate(zip(instructions, actual_instructions)):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertIn(target, locations)
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        segment, offset = native_calls[22, start + ins.address]
                        self.assertEqual(segment, 33)
                        self.assertIn(offset, (0x0182, 0x019C))
                        self.assertEqual(calls[owner, entry + ins.address],
                                         (symbols['SYSTEM.FSafeDivide'][0], offset))
                        argument = instructions[index - 1]
                        self.assertEqual(argument.mnemonic, 'push')
                        memory_operations.append((offset, argument.operands[0].imm))
                        fields.update(range(ins.address + 1, ins.address + 5))
                    elif ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        self.assertEqual((start, ins.disp), (0x23C3, 0x23B7))
                        self.assertEqual(compiled.disp, middle - 12)
                        fields.update(range(ins.address + ins.disp_offset,
                                            ins.address + ins.disp_offset + ins.disp_size))
                self.assertEqual(near_count, expected_near)
                expected_memory = [(0x182, 0x88B9)] * 3 + [(0x19C, 0x88B9)] * 3
                self.assertEqual(memory_operations, expected_memory if start == 0x29C0 else [])
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_direction_picker_preserves_four_complete_bodies(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['LowerTerrainVertexWithCost'][0]
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}
        prefix = native.segments[22].at(0x48D7, 9)
        parents = [f for f in functions.values()
                   if f.size == 422 and rebuilt.segments[owner].at(f.offset, 9) == prefix]
        self.assertEqual(len(parents), 1)
        parent = parents[0].offset

        def near_targets(entry, size):
            return [ins.operands[0].imm & 0xFFFF for ins in decompile.engine().disasm(
                    rebuilt.segments[owner].at(entry, size), entry) if ins.mnemonic == 'call']

        lookups = near_targets(parent, 422)
        self.assertEqual(len(lookups), 4)
        self.assertEqual(len(set(lookups)), 1)
        lookup = lookups[0]
        leaves = near_targets(lookup, 82)
        self.assertEqual(len(leaves), 2)
        locations = {0x48D7: parent, 0x4885: lookup, 0x4786: leaves[0], 0x470C: leaves[1]}
        metadata = load_metadata(ROOT)
        row = metadata['MAIN', 0x164885]
        self.assertEqual((row['file'], row['symbol'], row['size']),
                         ('src/main/MAP.PAS', 'GetRiverCandidateHeightScore', 82))
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for start, size, expected_near in ((0x48D7, 422, 4), (0x4885, 82, 2),
                                          (0x4786, 121, 0), (0x470C, 122, 0)):
            with self.subTest(start=hex(start)):
                entry = locations[start]
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, far_count = 0, 0
                for ins, compiled in zip(instructions, compiled_instructions):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        far_count += 1
                        self.assertEqual(native_calls[22, start + ins.address], (6, 0x0F53))
                        self.assertEqual(calls[owner, entry + ins.address], symbols['MinInt32'])
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(near_count, expected_near)
                self.assertEqual(far_count, 3 if start == 0x48D7 else 0)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_path_entry_step_and_cleanup_preserve_eight_native_bodies(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['LowerTerrainVertexWithCost'][0]
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}

        def locate(start, size):
            prefix = native.segments[22].at(start, 12)
            matches = [f for f in functions.values()
                       if f.size == size and rebuilt.segments[owner].at(f.offset, 12) == prefix]
            self.assertEqual(len(matches), 1)
            return matches[0].offset

        def near_targets(entry, size):
            return [ins.operands[0].imm & 0xFFFF for ins in decompile.engine().disasm(
                    rebuilt.segments[owner].at(entry, size), entry) if ins.mnemonic == 'call']

        step, cleanup = locate(0x4A7D, 365), locate(0x4CB1, 104)
        step_calls, cleanup_calls = near_targets(step, 365), near_targets(cleanup, 104)
        self.assertEqual(len(step_calls), 5)
        self.assertEqual(len(cleanup_calls), 4)
        locations = {0x4A7D: step, 0x4CB1: cleanup, 0x47FF: step_calls[3],
                     0x4BEA: cleanup_calls[0], 0x4C06: cleanup_calls[2], 0x48D7: step_calls[1]}
        self.assertEqual(cleanup_calls[2], cleanup_calls[3])
        self.assertEqual(locations[0x48D7], locate(0x48D7, 422))
        for start in (0x2E03, 0x2E6F, 0x424F, 0x4560, 0x4506, 0x459A, 0x4618, 0x4D19):
            segment, entry = symbols['MAP.' + _native_symbols()[22, start]]
            self.assertEqual(segment, owner)
            locations[start] = entry
        row = load_metadata(ROOT)['MAIN', 0x164C06]
        self.assertEqual((row['file'], row['symbol'], row['size']),
                         ('src/main/MAP.PAS', 'StepToAdjacentRiverTileForErasure', 171))
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for start, size, expected_near, expected_far in (
                (0x4A7D, 365, 5, 2), (0x47FF, 134, 0, 0), (0x4BEA, 28, 0, 0),
                (0x4CB1, 104, 4, 2), (0x4C06, 171, 0, 0),
                (0x459A, 126, 2, 3), (0x4618, 244, 3, 1), (0x4D19, 96, 4, 1)):
            with self.subTest(start=hex(start)):
                entry = locations[start]
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, far_count = 0, 0
                for ins, compiled in zip(instructions, compiled_instructions):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        far_count += 1
                        segment, offset = native_calls[22, start + ins.address]
                        self.assertIn((segment, offset), ((6, 0x1FDB), (6, 0x0F19), (22, 0x3199),
                                                               (6, 0x208D), (6, 0x0F53), (33, 0x1D8C)))
                        target = ((symbols['SYSTEM.FSafeDivide'][0], offset) if segment == 33
                                  else symbols[_native_symbols()[segment, offset]])
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual((near_count, far_count), (expected_near, expected_far))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_height_adjustments_preserve_native_coordinates_heights_and_bodies(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['LowerTerrainVertexWithCost'][0]
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}
        locations = {}
        for start in (0x0E0C, 0x2053, 0x2D70, 0x2E03, 0x2E6F, 0x424F, 0x2B9B, 0x2C83):
            segment, entry = symbols['MAP.' + _native_symbols()[22, start]]
            self.assertEqual(segment, owner)
            locations[start] = entry
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for start, size, expected_calls, expected_far in (
                (0x2D70, 147, 2, 0), (0x2E03, 108, 4, 0),
                (0x2E6F, 449, 16, 0), (0x424F, 695, 0, 0),
                (0x2B9B, 232, 0, 2), (0x2C83, 237, 0, 2)):
            with self.subTest(start=hex(start)):
                entry = locations[start]
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                count, far_count = 0, 0
                for ins, compiled in zip(instructions, compiled_instructions):
                    if ins.mnemonic == 'call':
                        count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        far_count += 1
                        segment, offset = native_calls[22, start + ins.address]
                        self.assertEqual(segment, 22)
                        self.assertIn(offset, (0x069F, 0x1907))
                        self.assertEqual(calls[owner, entry + ins.address], symbols[_native_symbols()[22, offset]])
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual((count, far_count), (expected_calls, expected_far))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_raise_walker_preserves_four_bodies_queue_and_nested_calls(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, parent = symbols['MAP.RaiseTerrainVertexFree']
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}

        def near_targets(entry, size):
            return [ins.operands[0].imm & 0xFFFF for ins in decompile.engine().disasm(
                    rebuilt.segments[owner].at(entry, size), entry) if ins.mnemonic == 'call']

        parent_calls = near_targets(parent, 854)
        self.assertEqual(len(parent_calls), 1)
        middle = parent_calls[0]
        middle_calls = near_targets(middle, 617)
        self.assertEqual(len(middle_calls), 9)
        locations = {0x0E0C: parent, 0x0BA3: middle,
                     0x0B04: middle_calls[0], 0x0ACE: middle_calls[4]}
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for start, size, expected_near, expected_far in (
                (0x0E0C, 854, 1, 12), (0x0BA3, 617, 9, 4),
                (0x0B04, 159, 0, 0), (0x0ACE, 54, 0, 0)):
            with self.subTest(start=hex(start)):
                entry = locations[start]
                row = metadata['MAIN', 0x160000 + start]
                self.assertEqual((row['file'], row['symbol'], row['size']),
                                 ('src/main/MAP.PAS', _native_symbols()[22, start], size))
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, far_count, memory = 0, 0, []
                for index, (ins, compiled) in enumerate(zip(instructions, compiled_instructions)):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        far_count += 1
                        segment, offset = native_calls[22, start + ins.address]
                        if segment == 33:
                            self.assertIn(offset, (0x0182, 0x019C))
                            target = (symbols['SYSTEM.FSafeDivide'][0], offset)
                            argument = instructions[index - 1]
                            self.assertEqual(argument.mnemonic, 'push')
                            memory.append((offset, argument.operands[0].imm))
                        else:
                            self.assertIn((segment, offset), ((6, 0x1F93), (6, 0x0F19),
                                                              (6, 0x0F53), (22, 0x33BC)))
                            target = symbols[_native_symbols()[segment, offset]]
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual((near_count, far_count), (expected_near, expected_far))
                self.assertEqual(memory, [(0x182, 0xA2), (0x182, 0x691), (0x182, 0x691),
                                          (0x19C, 0x691), (0x19C, 0x691), (0x19C, 0xA2)]
                                 if start == 0x0E0C else [])
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_costed_raise_preserves_five_bodies_budget_costs_and_queue(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, parent = symbols['RaiseTerrainVertexWithCost']
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}

        def near_targets(entry, size):
            return [ins.operands[0].imm & 0xFFFF for ins in decompile.engine().disasm(
                    rebuilt.segments[owner].at(entry, size), entry) if ins.mnemonic == 'call']

        parent_calls = near_targets(parent, 1071)
        self.assertEqual(len(parent_calls), 2)
        middle = parent_calls[0]
        middle_calls = near_targets(middle, 677)
        self.assertEqual(len(middle_calls), 9)
        locations = {0x069F: parent, 0x03FA: middle, 0x01F0: parent_calls[1],
                     0x0291: middle_calls[0], 0x025B: middle_calls[4]}
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for start, size, expected_near, expected_far in (
                (0x069F, 1071, 2, 17), (0x03FA, 677, 9, 4),
                (0x0291, 361, 0, 0), (0x025B, 54, 0, 0), (0x01F0, 107, 0, 0)):
            with self.subTest(start=hex(start)):
                entry = locations[start]
                row = metadata['MAIN', 0x160000 + start]
                self.assertEqual((row['file'], row['symbol'], row['size']),
                                 ('src/main/MAP.PAS', _native_symbols()[22, start], size))
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, far_count, memory = 0, 0, []
                for index, (ins, compiled) in enumerate(zip(instructions, compiled_instructions)):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        far_count += 1
                        segment, offset = native_calls[22, start + ins.address]
                        if segment == 33:
                            self.assertIn(offset, (0x0182, 0x019C))
                            target = (symbols['SYSTEM.FSafeDivide'][0], offset)
                            argument = instructions[index - 1]
                            self.assertEqual(argument.mnemonic, 'push')
                            memory.append((offset, argument.operands[0].imm))
                        else:
                            self.assertIn((segment, offset), ((6, 0x1F93), (6, 0x0F19),
                                                              (6, 0x0F53), (22, 0x33BC),
                                                              (15, 0x0191), (15, 0x09F6),
                                                              (10, 0x264D), (23, 0x1504), (17, 0x0324)))
                            target = symbols[_native_symbols()[segment, offset]]
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual((near_count, far_count), (expected_near, expected_far))
                self.assertEqual(memory, [(0x182, 0xA2), (0x182, 0x691), (0x182, 0x691),
                                          (0x19C, 0x691), (0x19C, 0x691), (0x19C, 0xA2)]
                                 if start == 0x069F else [])
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_tile_reset_refresh_and_patterns_preserve_four_native_bodies(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for start, size, expected_far in ((0x3030, 361, 0), (0x3199, 547, 4),
                                          (0x33BC, 400, 1), (0x354C, 466, 2)):
            with self.subTest(start=hex(start)):
                name = _native_symbols()[22, start]
                owner, entry = symbols[name if start in (0x3199, 0x33BC) else f'MAP.{name}']
                functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                far_count = 0
                for ins in instructions:
                    self.assertNotEqual(ins.mnemonic, 'call')
                    if ins.mnemonic == 'lcall':
                        far_count += 1
                        segment, offset = native_calls[22, start + ins.address]
                        self.assertIn((segment, offset), ((6, 0x1F93), (6, 0x208D),
                                                          (6, 0x1FDB), (22, 0x3199)))
                        self.assertEqual(calls[owner, entry + ins.address], symbols[_native_symbols()[segment, offset]])
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(far_count, expected_far)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_random_shape_and_rasterizer_preserve_bodies_and_round_entry(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, parent = symbols['MAP.RaiseRandomTerrainPolygon']
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}

        def near_targets(entry, size):
            return [ins.operands[0].imm & 0xFFFF for ins in decompile.engine().disasm(
                    rebuilt.segments[owner].at(entry, size), entry) if ins.mnemonic == 'call']

        parent_calls = near_targets(parent, 856)
        self.assertEqual(len(parent_calls), 5)
        self.assertEqual(len(set(parent_calls[:4])), 1)
        child = parent_calls[0]
        prefix = native.segments[22].at(0x0130, 12)
        adjusters = [f for f in functions.values()
                     if f.size == 192 and rebuilt.segments[owner].at(f.offset, 12) == prefix]
        self.assertEqual(len(adjusters), 1)
        self.assertEqual(parent_calls[-1], adjusters[0].offset)
        swap_owner, swap = symbols['MAP.SwapMapCells']
        self.assertEqual(swap_owner, owner)
        locations = {0x3904: parent, 0x375A: child, 0x371E: swap, 0x0130: adjusters[0].offset}
        row = load_metadata(ROOT)['MAIN', 0x16375A]
        self.assertEqual((row['file'], row['symbol'], row['size']),
                         ('src/main/MAP.PAS', 'RasterizeTerrainPolygonEdge', 426))
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        system_owner = symbols['SYSTEM.FSafeDivide'][0]
        self.assertEqual(rebuilt.segments[system_owner].at(0xEA0, 4),
                         native.segments[33].at(0xEA0, 4))
        for start, size, expected_near, expected_far in (
                (0x3904, 856, 5, [(6, 0x0F53)] + [(33, 0x1D8C)] * 8),
                (0x375A, 426, 2, [(33, 0x055F), (33, 0x0EA0)] * 2),
                (0x371E, 60, 0, [])):
            with self.subTest(start=hex(start)):
                entry = locations[start]
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, providers = 0, []
                for ins, compiled in zip(instructions, compiled_instructions):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        segment, offset = native_calls[22, start + ins.address]
                        providers.append((segment, offset))
                        target = ((system_owner, offset) if segment == 33
                                  else symbols[_native_symbols()[segment, offset]])
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        if offset == 0x055F:
                            self.assertEqual(target, symbols['SYSTEM.FSafeDivideR'])
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(near_count, expected_near)
                self.assertEqual(providers, expected_far)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_terrain_drivers_preserve_four_bodies_and_math_providers(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['MAP.RaiseRandomTerrainPolygon'][0]
        starts = (0x3C5C, 0x404C, 0x412C, 0x41B5, 0x3904)
        locations = {}
        for start in starts:
            segment, entry = symbols['MAP.' + _native_symbols()[22, start]]
            self.assertEqual(segment, owner)
            locations[start] = entry
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        system_owner = symbols['SYSTEM.FSafeDivide'][0]
        random = (33, 0x1D8C)
        profiles = (
            (0x3C5C, 1008, 3, [random] * 12 + [(33, 0x14A4), (33, 0x14E1), random,
                                             (33, 0x14A4), (33, 0x14E1), random]),
            (0x404C, 224, 1, [(6, 0x0F8D), (6, 0x0F53), (6, 0x0F8D), (6, 0x0F8D)] + [random] * 2),
            (0x412C, 137, 2, [random] * 2), (0x41B5, 154, 1, [random] * 4))
        for start, size, expected_near, expected_far in profiles:
            with self.subTest(start=hex(start)):
                entry = locations[start]
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, providers = 0, []
                for ins, compiled in zip(instructions, compiled_instructions):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        segment, offset = native_calls[22, start + ins.address]
                        providers.append((segment, offset))
                        target = ((system_owner, offset) if segment == 33
                                  else symbols[_native_symbols()[segment, offset]])
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(near_count, expected_near)
                self.assertEqual(providers, expected_far)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_map_pipeline_scatter_smoothing_and_renderer_preserve_native_bodies(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, pipeline = symbols['InitializeMapTerrain']
        functions = {f.offset: f for f in decompile.discover(rebuilt.segments[owner])}
        locations = {0x52D4: pipeline}
        for start in (0x3030, 0x354C, 0x3C5C, 0x41B5, 0x412C, 0x4DAE,
                      0x4D79, 0x4D19, 0x4FD1, 0x52A4):
            segment, entry = symbols['MAP.' + _native_symbols()[22, start]]
            self.assertEqual(segment, owner)
            locations[start] = entry
        for start, size, width in ((0x0130, 192, 12), (0x1290, 55, 12), (0x29C0, 475, 7)):
            prefix = native.segments[22].at(start, width)
            matches = [f for f in functions.values()
                       if f.size == size and rebuilt.segments[owner].at(f.offset, width) == prefix]
            self.assertEqual(len(matches), 1)
            locations[start] = matches[0].offset
        render = locations[0x52A4]
        targets = [ins.operands[0].imm & 0xFFFF for ins in decompile.engine().disasm(
                   rebuilt.segments[owner].at(render, 48), render) if ins.mnemonic == 'call']
        self.assertEqual(len(targets), 1)
        locations[0x517B] = targets[0]
        row = load_metadata(ROOT)['MAIN', 0x16517B]
        self.assertEqual((row['file'], row['symbol'], row['size']),
                         ('src/main/MAP.PAS', 'ApplyInitialCoarseCellEffects', 297))
        scatter = locations[0x4DAE]
        table = struct.unpack('<6H', native.segments[22].at(0x4DA2, 12))
        actual_table = struct.unpack('<6H', rebuilt.segments[owner].at(scatter - 12, 12))
        self.assertEqual(table[:3], (table[0],) * 3)
        self.assertEqual(len(set(table)), 4)
        for original, compiled in zip(table, actual_table):
            self.assertTrue(0x4DAE <= original < 0x4DAE + 547)
            self.assertEqual(compiled, original + scatter - 0x4DAE)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        system_owner = symbols['SYSTEM.FSafeDivide'][0]
        for start, size, expected_near, expected_far in (
                (0x52D4, 298, 11, 15), (0x4DAE, 547, 0, 4), (0x4FD1, 426, 4, 0),
                (0x4D79, 41, 1, 0), (0x52A4, 48, 1, 0), (0x517B, 297, 0, 4)):
            with self.subTest(start=hex(start)):
                entry = locations[start]
                self.assertEqual(functions[entry].size, size)
                reference = native.segments[22].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                near_count, far_count, memory, progress = 0, 0, [], []
                for index, (ins, compiled) in enumerate(zip(instructions, compiled_instructions)):
                    if ins.mnemonic == 'call':
                        near_count += 1
                        target = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual(compiled.mnemonic, 'call')
                        self.assertEqual((entry + compiled.operands[0].imm) & 0xFFFF,
                                         locations[target])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.mnemonic == 'lcall':
                        far_count += 1
                        segment, offset = native_calls[22, start + ins.address]
                        if segment == 33:
                            self.assertIn(offset, (0x0182, 0x019C, 0x1D8C))
                            target = (system_owner, offset)
                            if offset != 0x1D8C:
                                argument = instructions[index - 1]
                                self.assertEqual(argument.mnemonic, 'push')
                                memory.append((offset, argument.operands[0].imm))
                        else:
                            self.assertIn((segment, offset), ((8, 0x3748), (8, 0x376E),
                                                              (6, 0x1DAA), (6, 0x1D10)))
                            target = symbols[_native_symbols()[segment, offset]]
                            if segment == 8:
                                argument = instructions[index - 4]
                                self.assertEqual(argument.mnemonic, 'push')
                                progress.append((offset, argument.operands[0].imm))
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                    elif ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        self.assertEqual((start, ins.disp), (0x4DAE, 0x4DA2))
                        self.assertEqual(compiled.disp, scatter - 12)
                        fields.update(range(ins.address + ins.disp_offset,
                                            ins.address + ins.disp_offset + ins.disp_size))
                self.assertEqual((near_count, far_count), (expected_near, expected_far))
                self.assertEqual(memory, [(0x182, 0x4FB2)] * 2 + [(0x19C, 0x4FB2)] * 2
                                 if start == 0x52D4 else [])
                self.assertEqual(progress, [(0x3748, 3), (0x376E, 100), (0x3748, 1)] +
                                 [(0x376E, value) for value in (5, 26, 32, 48, 51, 70, 74, 100)]
                                 if start == 0x52D4 else [])
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_progress_updates_preserve_timer_label_and_native_redraw_calls(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        library = {
            (33, 0x15E7): (symbols['SYSTEM.FSafeDivide'][0], 0x15E7),
            (27, 0x0E60): (symbols['EXTCTRLS.Frame3D'][0], 0x0E60),
            (28, 0x1B39): (symbols['GRAPHICS.InitGraphics'][0], 0x1B39),
            (29, 0x22C6): (symbols['CONTROLS.FindControl'][0], 0x22C6),
            (30, 0x6D18): (symbols['FORMS.GetParentForm'][0], 0x6D18),
        }
        profiles = (
            (0x3748, 38, [(8, 0x37D8)], 0),
            (0x376E, 106, [(8, 0x37D8), (30, 0x6D18)], 0),
            (0x37D8, 200, [(33, 0x15E7), (27, 0x0E60), (28, 0x1B39),
                           (6, 0x23D3), (29, 0x22C6)], 1))
        for start, size, expected_providers, expected_virtual in profiles:
            with self.subTest(start=hex(start)):
                owner, entry = symbols[_native_symbols()[8, start]]
                function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
                self.assertEqual(function.size, size)
                reference = native.segments[8].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                providers, virtual = [], 0
                for ins, compiled in zip(instructions, compiled_instructions):
                    self.assertNotEqual(ins.mnemonic, 'call')
                    if ins.mnemonic != 'lcall':
                        continue
                    if len(ins.operands) == 1:
                        virtual += 1
                        self.assertEqual((start, ins.address, ins.op_str), (0x37D8, 0x8C, '[di + 0x14]'))
                        self.assertEqual(bytes(compiled.bytes), bytes(ins.bytes))
                        continue
                    identity = native_calls[8, start + ins.address]
                    providers.append(identity)
                    if identity in library:
                        target = library[identity]
                    else:
                        segment, offset = identity
                        self.assertIn(identity, ((8, 0x37D8), (6, 0x23D3)))
                        target = symbols[_native_symbols()[segment, offset]]
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(providers, expected_providers)
                self.assertEqual(virtual, expected_virtual)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_progress_window_lifecycle_and_label_reader_preserve_native_bodies(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_segment = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        system_owner = symbols['SYSTEM.FSafeDivide'][0]
        profiles = (
            (0x34AF, 140, [(33, offset) for offset in
                           (0x15CD, 0x164C, 0x0625, 0x06AC, 0x0A31, 0x08EF, 0x15E7, 0x070B)], 0),
            (0x372C, 28, [(33, 0x019C)], 0),
            (0x38A1, 110, [(8, 0x355F), (27, 0x0E60), (28, 0x1B39),
                           (8, 0x37D8), (30, 0x56E1)], 1),
            (0x390F, 27, [(30, 0x56CE), (8, 0x372C)], 0))
        for start, size, expected_providers, expected_virtual in profiles:
            with self.subTest(start=hex(start)):
                owner, entry = symbols[_native_symbols()[8, start]]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[8].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                compiled_instructions = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(len(instructions), len(compiled_instructions))
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                providers, virtual, literals, paths = [], 0, [], []
                for ins, compiled in zip(instructions, compiled_instructions):
                    if (start == 0x34AF and ins.address == 0x10):
                        self.assertEqual((ins.mnemonic, ins.operands[1].imm), ('mov', 0x4E74))
                        self.assertEqual(symbols['TextFilesDirectory'], (data_segment, compiled.operands[1].imm))
                        fields.update(range(ins.address + ins.imm_offset,
                                            ins.address + ins.imm_offset + ins.imm_size))
                        paths.append(ins.address)
                    elif (start, ins.address) in ((0x34AF, 0x1A), (0x38A1, 0x4F)):
                        self.assertEqual(ins.mnemonic, 'mov')
                        literal, expected = (0x34A4, b'\x0aWasNun.txt') if start == 0x34AF else (0x38A0, b'\x00')
                        self.assertEqual(ins.operands[1].imm, literal)
                        self.assertEqual(native.segments[8].at(literal, len(expected)), expected)
                        self.assertEqual(rebuilt.segments[owner].at(compiled.operands[1].imm, len(expected)), expected)
                        fields.update(range(ins.address + ins.imm_offset,
                                            ins.address + ins.imm_offset + ins.imm_size))
                        literals.append(ins.address)
                    self.assertNotEqual(ins.mnemonic, 'call')
                    if ins.mnemonic != 'lcall':
                        continue
                    if len(ins.operands) == 1:
                        virtual += 1
                        self.assertEqual((start, ins.address, ins.op_str), (0x38A1, 0x4C, '[di + 0xc]'))
                        self.assertEqual(bytes(compiled.bytes), bytes(ins.bytes))
                        continue
                    identity = native_calls[8, start + ins.address]
                    providers.append(identity)
                    segment, offset = identity
                    if segment == 33:
                        target = (system_owner, offset)
                    elif segment in (27, 28, 30):
                        marker = {27: 'EXTCTRLS.Frame3D', 28: 'GRAPHICS.InitGraphics',
                                  30: 'FORMS.GetParentForm'}[segment]
                        target = (symbols[marker][0], offset)
                    else:
                        self.assertEqual(segment, 8)
                        target = symbols[_native_symbols()[8, offset]]
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(providers, expected_providers)
                self.assertEqual(virtual, expected_virtual)
                self.assertEqual(paths, [0x10] if start == 0x34AF else [])
                self.assertEqual(literals, [0x1A] if start == 0x34AF else [0x4F] if start == 0x38A1 else [])
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_progress_constructor_and_percent_vmt_preserve_native_protocol(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['WASNUN.TWasNunForm.InitializeProgressWindow']
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 461)
        self._assert_bitmap_sequence(native, rebuilt, (8, 0x355F + 0x20),
                                     (owner, entry + 0x20), 0xD8, 3, symbols)
        reference = native.segments[8].at(0x355F, 461)
        actual = rebuilt.segments[owner].at(entry, 461)
        instructions = list(decompile.engine().disasm(reference, 0))
        compiled_instructions = list(decompile.engine().disasm(actual, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 461)
        self.assertEqual(len(instructions), len(compiled_instructions))
        vmt_ins = next(ins for ins in compiled_instructions if ins.address == 0x112)
        self.assertEqual(vmt_ins.mnemonic, 'mov')
        vmt = vmt_ins.operands[1].imm
        self.assertEqual(vmt, 0x3E4E)
        self.assertEqual(rebuilt.data_segment().at(vmt, 8), native.data_segment().at(0x3E4E, 8))
        self.assertEqual(native.data_segment().at(0x3E4E, 8), b'\x17\x00\xe9\xff\x00\x00\x00\x00')

        self.assertEqual(_table_targets(native, 0x3E4E, 5),
                         [(24, offset) for offset in (0x00B3, 0x00BA, 0x00E4, 0x01DC, 0x011D)])
        names = ('TBitmapControlBase.Activate', 'TBitmapControl.Enable', 'TBitmapControl.Disable',
                 'TBitmapPercentIndicator.Draw', 'TBitmapControl.RestoreBackground')
        self.assertEqual(_table_targets(rebuilt, vmt, 5), [symbols[f'UIBASE.{name}'] for name in names])
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        providers, virtual = [], 0
        for ins in instructions:
            if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                segment, offset = native_calls[8, 0x355F + ins.address]
                providers.append((segment, offset))
                if segment == 8:
                    self.assertEqual(offset, 0x34AF)
                    target = symbols['WASNUN.TWasNunForm.LoadProgressMessages']
                elif segment == 24:
                    self.assertEqual(offset, 0x0181)
                    target = symbols['UIBASE.TBitmapPercentIndicator.Initialize']
                else:
                    marker = {33: 'SYSTEM.FSafeDivide', 28: 'GRAPHICS.InitGraphics',
                              29: 'CONTROLS.FindControl'}[segment]
                    target = (symbols[marker][0], offset)
                self.assertEqual(calls[owner, entry + ins.address], target)
                fields.update(range(ins.address + 1, ins.address + 5))
            elif ins.mnemonic == 'lcall':
                virtual += 1
                self.assertEqual(ins.op_str, 'es:[di + 0x30]')
            elif 0x20 <= ins.address < 0xF8 and ins.mnemonic == 'mov' and ins.op_str.startswith(('di, 0x', 'dx, 0x')):
                # The bitmap sequence checks every class segment and complete literal.
                fields.update(range(ins.address + ins.imm_offset,
                                    ins.address + ins.imm_offset + ins.imm_size))
            elif ins.address == 0x112:
                self.assertEqual((ins.mnemonic, ins.operands[1].imm), ('mov', 0x3E4E))
                fields.update(range(ins.address + ins.imm_offset,
                                    ins.address + ins.imm_offset + ins.imm_size))
        self.assertEqual(providers, [(33, 0x0182), (8, 0x34AF)] + [(28, 0x535A)] * 3 +
                         [(33, offset) for offset in (0x15CD, 0x164C)] * 3 + [(24, 0x0181)] +
                         [(29, offset) for offset in (0x17E1, 0x17BF, 0x179D, 0x177B)] * 2)
        self.assertEqual(virtual, 3)
        self.assertEqual(bytes(v for index, v in enumerate(actual) if index not in fields),
                         bytes(v for index, v in enumerate(reference) if index not in fields))
        percent_owner, percent = symbols['UIBASE.TBitmapPercentIndicator.Initialize']
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[percent_owner])
                              if f.offset == percent).size, 91)
        reference = native.segments[24].at(0x0181, 91)
        actual = rebuilt.segments[percent_owner].at(percent, 91)
        fields = set()
        providers = []
        for ins in decompile.engine().disasm(reference, 0):
            if ins.mnemonic == 'lcall':
                identity = native_calls[24, 0x0181 + ins.address]
                providers.append(identity)
                target = ((symbols['SYSTEM.FSafeDivide'][0], 0x0468) if identity == (33, 0x0468)
                          else symbols['UIBASE.TBitmapControl.Initialize'])
                self.assertEqual(calls[percent_owner, percent + ins.address], target)
                fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(providers, [(33, 0x0468), (24, 0x0002)])
        self.assertEqual(bytes(v for index, v in enumerate(actual) if index not in fields),
                         bytes(v for index, v in enumerate(reference) if index not in fields))

    def test_segment_zero_units_preserve_native_entries_and_source_owners(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        symbols, _ = _linked_symbols()
        native, rebuilt = _image(), decompile.Image(REBUILT)
        metadata = load_metadata(ROOT)
        for unit, offsets in (
                ('STATEIO', (0x0243, 0x032E, 0x0C6A, 0x17BC, 0x1E9B, 0x1EA0)),
                ('BACKGROU', (0x21A0, 0x3AFF, 0x3B06)),
                ('DUMMY', (0x3C01, 0x3CEC, 0x3D54, 0x3D9E, 0x3DC9, 0x3E0D,
                           0x3E51, 0x3E8D, 0x3ED1, 0x3F15))):
            for offset in offsets:
                symbol = metadata['MAIN', offset]['symbol']
                self.assertEqual(symbols[f'{unit}.{symbol}'], (0, offset))
                self.assertEqual(metadata['MAIN', offset]['file'], f'src/main/{unit}.PAS')
        for cls, unit in (('THintergrund', 'BACKGROU'), ('TDummyForm', 'DUMMY')):
            expected = decompile.published_methods(native.segments[0], cls)
            self.assertEqual(decompile.published_methods(rebuilt.segments[0], cls), expected)
            for method, offset in expected:
                self.assertEqual(metadata['MAIN', offset]['file'], f'src/main/{unit}.PAS')
                self.assertEqual(metadata['MAIN', offset]['symbol'], cls + '.' + method)
        for name, offset in (('GlobalAllocPtr', 0x3F59), ('GlobalReAllocPtr', 0x3F7B),
                             ('GlobalFreePtr', 0x3FAC)):
            self.assertEqual(symbols['WINPROCS.' + name], (0, offset))
            self.assertEqual(metadata['MAIN', offset]['kind'], 'LIBRARY')
        self.assertEqual(rebuilt.native.segment_records[0].min_allocation,
                         native.native.segment_records[0].min_allocation)
        self.assertEqual(len(rebuilt.segments[0].data), len(native.segments[0].data) + 1)
        self.assertEqual(rebuilt.segments[0].data[-1], 0)

    def test_segment_zero_form_metadata_preserves_complete_internal_pointer_values(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        for start, size in ((0x1FCD, 467), (0x3B0D, 234)):
            self.assertEqual(_resolved_internal_span(native, start, size),
                             _resolved_internal_span(rebuilt, start, size))

    def test_scenario_button_refresh_preserves_complete_near_body_and_provider(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        reference, actual = native.segments[0].at(0x21A0, 161), rebuilt.segments[0].at(0x21A0, 161)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 64)
        self.assertEqual(instructions[-1].mnemonic, 'ret')
        self.assertNotIn('procedure RemoveScenarioBuildingChoices;', (ROOT / 'src/main/BACKGROU.PAS').read_text().split('\nimplementation\n')[0])
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        native_calls = decompile.internal_call_address_targets(native)
        actual_calls = decompile.internal_call_address_targets(rebuilt)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(calls), 12)
        for ins in calls:
            self.assertEqual(native_calls[0, 0x21A0 + ins.address], (3, 0x26B9))
            self.assertEqual(actual_calls[0, 0x21A0 + ins.address], symbols['BAUMENU.TBaumenue.RemoveBuildMenuChoice'])
            fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(len(fields), 72)
        self.assertTrue(all(a == b for index, (a, b) in enumerate(zip(reference, actual, strict=True))
                            if index not in fields))

    def test_main_timer_preserves_complete_body_operands_and_providers(self) -> None:
        import decompile
        from capstone.x86 import X86_OP_IMM
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        metadata = load_metadata(ROOT)
        methods = dict(decompile.published_methods(rebuilt.segments[0], 'THintergrund'))
        self.assertEqual(methods, dict(decompile.published_methods(native.segments[0], 'THintergrund')))
        reference = native.segments[0].at(0x2466, 5330)
        actual = rebuilt.segments[0].at(methods['Timer1Timer'], 5330)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 1785)
        self.assertEqual(sum(ins.size for ins in instructions), 5330)
        self.assertEqual(instructions[0].op_str, '0x102, 0')
        bindings = dict(_LINKED_DATA)
        bindings.update({0x4F06: ('MusicDirectoryStorage', 0x7A), 0x502A: ('BitmapPathTail', 0x8E),
                         0x50BC: ('MapScenarioSoundPathStorage', 0x2C), 0x514E: ('MapScenarioSoundPathStorage', 0xBE),
                         0x5272: ('PendingGeneratedMapFileName', 0), 0x634E: ('PlayerSetupSnapshotStorage', 0),
                         0x6356: ('PlayerSetupSnapshotStorage', 8), 0x6624: ('DummyFormPtr', 0),
                         0x66CA: ('StartFormPtr', 0), 0x66CC: ('StartFormPtr', 2),
                         0x6F30: ('ActorLedgerAndWaveStorage', 0), 0x6F32: ('ActorLedgerAndWaveStorage', 2),
                         0x7230: ('MapWorkspacePointers', 62), 0x74CC: ('Application', 2)})
        bindings.update({0x54B8 + offset: ('SharedButtonBitmaps', offset) for offset in range(0, 36, 2)})
        bindings.update({0x64C2 + offset: ('FinanceParametersStorage', offset) for offset in range(16, 24, 2)})
        native_calls = decompile.internal_call_address_targets(native)
        actual_calls = decompile.internal_call_address_targets(rebuilt)
        selectors = [_internal_selector_sites(image) for image in (native, rebuilt)]
        fields, counts, classes = set(), {'stock': 0, 'game': 0, 'data': 0, 'near': 0}, []
        for index, ins in enumerate(instructions):
            site = 0x2466 + ins.address
            if ins.mnemonic == 'lcall' and ins.operands[0].type == X86_OP_IMM:
                target = native_calls[0, site]
                if target[0] >= 25:
                    expected = target
                    counts['stock'] += 1
                else:
                    row = metadata['MAIN', target[0] * 0x10000 + target[1]]
                    key = Path(row['file']).stem.upper() + '.' + row['symbol']
                    expected = symbols[key]
                    counts['game'] += 1
                self.assertEqual(actual_calls[0, site], expected)
                fields.update(range(ins.address + 1, ins.address + 5))
            if ins.mnemonic == 'call':
                self.assertEqual((0x2466 + ins.operands[0].imm) & 0xFFFF, 0x21A0)
                self.assertEqual(symbols['BACKGROU.RemoveScenarioBuildingChoices'], (0, 0x21A0))
                counts['near'] += 1
            if (ins.mnemonic == 'mov' and ins.reg_name(ins.operands[0].reg) == 'dx'
                    and site + ins.imm_offset in selectors[0]):
                previous = instructions[index - 1]
                self.assertEqual(previous.mnemonic, 'mov')
                self.assertEqual(previous.reg_name(previous.operands[0].reg), 'ax')
                offset_at = previous.address + previous.imm_offset
                selector_at = ins.address + ins.imm_offset
                names = []
                for image, body, selector_sites in ((native, reference, selectors[0]),
                                                   (rebuilt, actual, selectors[1])):
                    owner = selector_sites[0x2466 + selector_at]
                    offset = int.from_bytes(body[offset_at:offset_at + 2], 'little')
                    data = image.segments[owner].data
                    self.assertTrue(24 <= offset < len(data))
                    name_at = int.from_bytes(data[offset - 24:offset - 22], 'little')
                    self.assertTrue(0 <= name_at < len(data))
                    length = data[name_at]
                    self.assertTrue(0 < length <= 64 and name_at + length < len(data))
                    names.append(data[name_at + 1:name_at + 1 + length].decode('ascii'))
                self.assertEqual(names[0], names[1])
                classes.append(names[0])
                fields.update((offset_at, offset_at + 1, selector_at, selector_at + 1))
            address, position = None, None
            if ins.disp_size == 2 and ins.disp >= 0x3E6A:
                address, position = ins.disp, ins.address + ins.disp_offset
            elif (ins.mnemonic == 'mov' and ins.reg_name(ins.operands[0].reg) == 'di'
                  and ins.operands[1].type == X86_OP_IMM and ins.operands[1].imm >= 0x3E6A):
                self.assertEqual(ins.imm_size, 2)
                address, position = ins.operands[1].imm, ins.address + ins.imm_offset
            if address is not None:
                symbol, addend = bindings[address]
                owner, expected = symbols[symbol]
                self.assertEqual(owner, data_owner)
                self.assertEqual(int.from_bytes(actual[position:position + 2], 'little'), expected + addend)
                fields.update((position, position + 1))
                counts['data'] += 1
        self.assertEqual(counts, {'stock': 192, 'game': 48, 'data': 178, 'near': 3})
        self.assertEqual(classes, ['TBitmap'] * 9 + ['TStartform', 'TWasNunForm'])
        self.assertEqual(len(fields), 1360)
        self.assertTrue(all(a == b for index, (a, b) in enumerate(zip(reference, actual, strict=True))
                            if index not in fields))

    def test_state_serializers_preserve_native_bodies_buffers_and_runtime(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        bindings = dict(_LINKED_DATA)
        bindings.update({address: (name, 0) for address, name in (
            (0x6338, 'NewsVolume'), (0x54FA, 'SabotageTargetSelectionFlag'), (0x552E, 'SavedOnlyWord1'),
            (0x5536, 'IsometricGridHead'), (0x5FB2, 'SavedOnlyWord2'), (0x5FB4, 'SavedOnlyWord3'),
            (0x5FB6, 'SavedOnlyWord4'), (0x5FB8, 'SavedOnlyWord5'), (0x5FBA, 'SavedOnlyWord6'), (0x5FBC, 'SavedOnlyWord7'),
            (0x604C, 'SavedMapPointBits'), (0x6050, 'SavedOnlyCell'), (0x6054, 'HoldMouseHistory'),
            (0x605E, 'SavedOnlyWord8'), (0x6062, 'ProjectedPixelX'), (0x6064, 'ProjectedPixelY'),
            (0x6066, 'SavedOnlyWord9'), (0x6068, 'SavedOnlyWord10'), (0x606A, 'SavedOnlyWord11'),
            (0x606C, 'SavedOnlyWord12'), (0x606E, 'SavedOnlyWord13'), (0x6070, 'SavedOnlyWord14'),
            (0x6072, 'SavedOnlyWord15'), (0x6074, 'SavedOnlyWord16'), (0x6078, 'SavedOnlyWord17'),
            (0x607A, 'SavedOnlyWord18'), (0x607C, 'SavedOnlyWord19'), (0x607E, 'SavedOnlyWord20'),
            (0x6082, 'SavedOnlyWord21'), (0x6086, 'RenderedTileImageHeightStorage'), (0x6088, 'RenderedObjectSheet'),
            (0x608A, 'RenderedTilePaintedStorage'), (0x608C, 'SavedOnlyWord22'), (0x608E, 'SavedOnlyWord23'),
            (0x6090, 'SavedOnlySpan'), (0x6344, 'DragPreviewStartX'), (0x6348, 'DragPreviewEnd'), (0x634C, 'DragPreviewActiveFlag'))})
        native_targets = decompile.internal_call_address_targets(native)
        actual_targets = decompile.internal_call_address_targets(rebuilt)
        for name, offset, runtime in (('WriteCoreGameState', 0x032E, 0x0CBE),
                                      ('ReadCoreGameState', 0x0C6A, 0x0CB7)):
            with self.subTest(name=name):
                owner, start = symbols['STATEIO.' + name]
                reference = native.segments[0].at(offset, 2364)
                actual = rebuilt.segments[owner].at(start, 2364)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(len(instructions), 1225)
                self.assertEqual(sum(ins.size for ins in instructions), 2364)
                self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '4'))
                excluded, buffers, calls = set(), 0, 0
                for ins in instructions:
                    if ins.mnemonic == 'lcall':
                        self.assertEqual(native_targets[0, offset + ins.address], (33, runtime))
                        self.assertEqual(actual_targets[owner, start + ins.address], (33, runtime))
                        excluded.update(range(ins.address + 1, ins.address + 5))
                        calls += 1
                    elif ins.mnemonic == 'mov' and ins.op_str.startswith('di, '):
                        address, field = ins.operands[1].imm, ins.address + ins.imm_offset
                        self.assertEqual(ins.imm_size, 2)
                        buffers += 1
                    elif ins.mnemonic == 'les' and ins.operands[1].mem.base == 0:
                        address, field = ins.disp, ins.address + ins.disp_offset
                        self.assertEqual(ins.disp_size, 2)
                        buffers += 1
                    else:
                        continue
                    if ins.mnemonic == 'lcall':
                        continue
                    expected = address
                    if address >= 0x3E6A:
                        symbol, addend = bindings[address]
                        segment, expected = symbols[symbol]
                        self.assertEqual(segment, data_owner)
                        expected += addend
                    self.assertEqual(int.from_bytes(actual[field:field + 2], 'little'), expected)
                    excluded.update((field, field + 1))
                self.assertEqual((buffers, calls), (111, 111))
                self.assertTrue(all(a == b for index, (a, b) in enumerate(zip(reference, actual, strict=True))
                                    if index not in excluded))

    def test_program_startup_preserves_complete_native_main_and_form_targets(self) -> None:
        import decompile
        from capstone.x86 import X86_OP_IMM
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        reference, actual = native.segments[0].at(0x0043, 512), rebuilt.segments[0].at(0x0043, 512)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 227)
        self.assertEqual(sum(ins.size for ins in instructions), 512)
        self.assertEqual(rebuilt.segments[0].at(2, 15), native.segments[0].at(2, 15))
        bindings = {0x0040: ('GameModuleNameBytes', 0), 0x6456: ('BackgroundFormPtr', 0),
                    0x6544: ('AuctionStateStorage', 6), 0x6516: ('BuildMenuFormPtr', 0), 0x6600: ('FileMenuStorage', 0),
                    0x6624: ('DummyFormPtr', 0), 0x6612: ('EndFormPtr', 0), 0x6F04: ('FinanceMenuFormPtr', 0),
                    0x7342: ('WaveMixerHintAndCurrencyStorage', 0xFC), 0x6EE0: ('HighscoreFormPtr', 0), 0x65FC: ('InfoBoxFormPtr', 0),
                    0x6620: ('CompassFormPtr', 0), 0x6ED0: ('LoadGameFormPtr', 0), 0x6628: ('MonitorFormPtr', 0),
                    0x65C0: ('SabotageWindowStorage', 0), 0x6532: ('MainScreenFormPtr', 0), 0x6EEE: ('EndingMusicStateView', 4),
                    0x6FB4: ('MenuWindowOffset', 0), 0x723A: ('OverviewMapFormPtr', 0)}
        selectors = [_internal_selector_sites(image) for image in (native, rebuilt)]
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        imports = [_far_ordinal_import_sites(image) for image in (native, rebuilt)]
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        classes, data_addresses, direct, internal = [], 0, 0, []
        for index, ins in enumerate(instructions):
            if ins.mnemonic == 'lcall':
                site = 0x0043 + ins.address
                identity = native_calls.get((0, site))
                if identity is None:
                    self.assertEqual(imports[0][0, site + 1], imports[1][0, site + 1])
                    self.assertIn(imports[0][0, site + 1], (('KERNEL', 47), ('KERNEL', 48)))
                else:
                    internal.append(identity)
                    if identity == (0, 0x17BC):
                        target = symbols['LoadAndValidateInstallationPaths']
                    elif identity == (33, 0x0093):
                        target = (symbols['SYSTEM.FSafeDivide'][0], 0x0093)
                    else:
                        self.assertEqual(identity[0], 30)
                        target = (symbols['FORMS.GetParentForm'][0], identity[1])
                    self.assertEqual(calls[0, site], target)
                fields.update(range(ins.address + 1, ins.address + 5))
                direct += 1
            elif (ins.mnemonic == 'mov' and len(ins.operands) == 2
                  and ins.reg_name(ins.operands[0].reg) == 'di' and ins.operands[1].type == X86_OP_IMM):
                following = instructions[index + 1]
                value, at = ins.operands[1].imm, ins.address + ins.imm_offset
                if value == 2 and following.mnemonic == 'push' and following.op_str == 'cs':
                    continue
                if following.mnemonic == 'mov' and following.reg_name(following.operands[0].reg) == 'ax':
                    selector_at = following.address + following.imm_offset
                    names = []
                    for image, body, sites in ((native, reference, selectors[0]),
                                               (rebuilt, actual, selectors[1])):
                        owner = sites[0x0043 + selector_at]
                        offset = int.from_bytes(body[at:at + 2], 'little')
                        data = image.segments[owner].data
                        # The class reference precedes its short name by 124 bytes;
                        # the checked VMT header points to that exact name.
                        name_at = offset + 124
                        self.assertTrue(148 <= name_at < len(data))
                        length = data[name_at]
                        self.assertTrue(0 < length <= 64 and name_at + length < len(data))
                        self.assertEqual(int.from_bytes(data[name_at - 148:name_at - 146], 'little'), name_at)
                        names.append(data[name_at + 1:name_at + length + 1].decode('latin1'))
                    self.assertEqual(names[0], names[1])
                    classes.append(names[0])
                    fields.update(range(selector_at, selector_at + 2))
                else:
                    symbol, addend = bindings[value]
                    self.assertEqual(symbols[symbol][0], data_owner)
                    self.assertEqual(int.from_bytes(actual[at:at + 2], 'little'), symbols[symbol][1] + addend)
                    data_addresses += 1
                fields.update(range(at, at + 2))
        self.assertEqual((len(classes), data_addresses, direct), (18, 19, 24))
        self.assertEqual(len(set(classes)), 18)
        self.assertEqual(internal, [(30, 0x6AA7), (30, 0x6E7B), (0, 0x17BC)]
                         + [(30, 0x6E7B)] * 17 + [(30, 0x6F16), (33, 0x0093)])
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))

    def test_highscore_mouse_callbacks_preserve_native_virtual_dispatch(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        controls = symbols['CONTROLS.FindControl'][0]
        for method, offset, size, expected in (
                ('BildMouseDown', 0x31BC, 395, [(24, 0x0666)] * 7 + [(29, 0x22C6)]),
                ('BildMouseUp', 0x3347, 130, [(29, 0x22C6)])):
            with self.subTest(method=method):
                matches = [(segment, entry) for segment in rebuilt.segments
                           for name, entry in decompile.published_methods(segment, 'Thighscoreform')
                           if name == method]
                self.assertEqual(len(matches), 1)
                segment, entry = matches[0]
                self.assertEqual(next(f for f in decompile.discover(segment)
                                      if f.offset == entry).size, size)
                reference = native.segments[8].at(offset, size)
                actual = segment.at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual(sum(ins.mnemonic == 'lcall' and len(ins.operands) == 1
                                     for ins in instructions), 3)
                fields, seen = set(), []
                for ins in instructions:
                    if ins.mnemonic != 'lcall' or len(ins.operands) != 2:
                        continue
                    identity = native_calls[8, offset + ins.address]
                    seen.append(identity)
                    target = symbols['UIBASE.TBitmapToggle.SelectAtPoint'] if identity[0] == 24 else (controls, 0x22C6)
                    self.assertEqual(calls[segment.index, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(seen, expected)
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        owner, entry = symbols['UIBASE.TBitmapToggle.SelectAtPoint']
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 97)
        reference, actual = native.segments[24].at(0x0666, 97), rebuilt.segments[owner].at(entry, 97)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.mnemonic == 'lcall' and len(ins.operands) == 1
                             for ins in instructions), 3)
        direct = [ins for ins in instructions if ins.mnemonic == 'lcall' and len(ins.operands) == 2]
        self.assertEqual(len(direct), 1)
        self.assertEqual(native_calls[24, 0x0666 + direct[0].address], (24, 0x006B))
        self.assertEqual(calls[owner, entry + direct[0].address], symbols['UIBASE.TBitmapControl.ContainsPoint'])
        fields = set(range(direct[0].address + 1, direct[0].address + 5))
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))
        owner, entry = symbols['UIBASE.TBitmapControl.ContainsPoint']
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 72)
        self.assertEqual(rebuilt.segments[owner].at(entry, 72), native.segments[24].at(0x006B, 72))
        self.assertEqual(rebuilt.segments[controls].at(0x22C6, 19), native.segments[29].at(0x22C6, 19))

    def test_file_menu_drag_preserves_native_bounds_and_cursor_import(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        matches = [(segment, entry) for segment in rebuilt.segments
                   for name, entry in decompile.published_methods(segment, 'TDateimenue')
                   if name == 'DateimenuebildMouseMove']
        self.assertEqual(len(matches), 1)
        segment, entry = matches[0]
        self.assertEqual(next(f for f in decompile.discover(segment) if f.offset == entry).size, 130)
        reference, actual = native.segments[8].at(0x09CA, 130), segment.at(entry, 130)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 56)
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        self.assertEqual(symbols['WindowDragCursor'][0], data_owner)
        address = instructions[6]
        self.assertEqual((address.mnemonic, address.op_str), ('mov', 'di, 0x6042'))
        at = address.address + address.imm_offset
        self.assertEqual(int.from_bytes(actual[at:at + 2], 'little'), symbols['WindowDragCursor'][1])
        fields.update(range(at, at + 2))
        direct = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(direct), 7)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for ins, identity in zip(direct[1:], ((6, 0x0F19), (6, 0x0F53), (29, 0x177B),
                                            (6, 0x0F19), (6, 0x0F53), (29, 0x179D)), strict=True):
            self.assertEqual(native_calls[8, 0x09CA + ins.address], identity)
            target = ((symbols['CONTROLS.FindControl'][0], identity[1]) if identity[0] == 29
                      else symbols[_native_symbols()[6, identity[1]]])
            self.assertEqual(calls[segment.index, entry + ins.address], target)
        for image, owner, base in ((native, 8, 0x09CA), (rebuilt, segment.index, entry)):
            sites = _far_ordinal_import_sites(image)
            self.assertEqual(sites[owner, base + direct[0].address + 1], ('USER', 17))
        fields.update(at for ins in direct for at in range(ins.address + 1, ins.address + 5))
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))

    def test_construction_callers_preserve_packed_positions_and_byte_queue_values(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        system = symbols['SYSTEM.FSafeDivide'][0]
        roots = ((21, 0x163B, 256, 'BAUEN.TryActorConstruction'),
                 (21, 0x1B0A, 739, 'BAUEN.ExtendActorBuildRoute'),
                 (21, 0x1DED, 343, 'BAUEN.SelectQueuedRouteStart'),
                 (6, 0x0CAF, 113, 'AppendCoordinateQueueEntry'),
                 (15, 0x1D21, 200, 'PlaceConstruction'),
                 (5, 0x3CB1, 116, 'MAPTOOLS.TryConstructionAtCursor'),
                 (6, 0x0D20, 81, 'GetCoordinateQueueEntry'),
                 (6, 0x0D71, 90, 'RemoveCoordinateQueueEntry'),
                 (6, 0x0DCB, 74, 'GetCoordinateQueueCount'),
                 (6, 0x0E15, 45, 'ClearCoordinateQueue'))
        near_providers = {(21, 0x14B2): 'BAUEN.QueueBuildRouteStartsAroundFootprint',
                          (21, 0x0582): 'BAUEN.TryOffsetBuildCoordinate',
                          (15, 0x1B5E): 'WORLDOBJ.InitializeConstructionFootprint'}
        direct_count = near_count = 0
        for segment, start, size, name in roots:
            with self.subTest(procedure=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[segment].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                emitted = list(decompile.engine().disasm(actual, 0))
                self.assertEqual([ins.size for ins in emitted], [ins.size for ins in instructions])
                globals_ = {ins.disp for ins in instructions if ins.disp_size and '[' in ins.op_str
                            and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:'))}
                self.assertTrue(globals_ <= _LINKED_DATA.keys(), globals_ - _LINKED_DATA.keys())
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins, compiled in zip(instructions, emitted, strict=True):
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[segment, start + ins.address]
                        if identity[0] == 33:
                            self.assertEqual(identity[1], 0x1D8C)
                            target = (system, identity[1])
                        else:
                            target = symbols[metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']]
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                        direct_count += 1
                    elif ins.mnemonic == 'call':
                        identity = (segment, (start + ins.operands[0].imm) & 0xFFFF)
                        self.assertEqual((owner, (entry + compiled.operands[0].imm) & 0xFFFF),
                                         symbols[near_providers[identity]])
                        fields.update(range(ins.address + ins.imm_offset,
                                            ins.address + ins.imm_offset + ins.imm_size))
                        near_count += 1
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual((direct_count, near_count), (57, 3))
        self.assertNotRegex((ROOT / 'src/main/BAUEN.PAS').read_text(), r'(?m)^\s*asm\s*$')

    def test_coordinate_queue_lifecycle_and_build_state_use_typed_calls(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        system = symbols['SYSTEM.FSafeDivide'][0]
        buffers = {0x7062: ('AIWaitTicks', 2), 0x7072: ('AIWaitTicks', 18),
                   0x7082: ('AIWaitTicks', 34), 0x7092: ('AIWaitTicks', 50),
                   0x709A: ('AIWaitTicks', 58), 0x70C2: ('AIConstructionStorage', 0x42),
                   0x70F2: ('AIBuildStateText', 0)}
        roots = ((21, 0x3080, 620, 'WriteBuildState'),
                 (21, 0x32EC, 620, 'ReadBuildState'),
                 (21, 0x388B, 481, 'InitializeBuildState'),
                 (21, 0x3A6C, 358, 'ReleaseBuildState'),
                 (6, 0x0C82, 45, 'InitializeCoordinateQueue'),
                 (6, 0x0E42, 45, 'ReleaseCoordinateQueue'),
                 (6, 0x0E6F, 60, 'WriteCoordinateQueue'),
                 (6, 0x0EAB, 60, 'ReadCoordinateQueue'),
                 (6, 0x0AD2, 32, 'InitializeByteBuffer'),
                 (6, 0x0C29, 25, 'ReleaseByteBuffer'),
                 (6, 0x0C42, 32, 'WriteByteBuffer'),
                 (6, 0x0C62, 32, 'ReadByteBuffer'))
        direct_count = near_count = buffer_count = 0
        for segment, start, size, name in roots:
            with self.subTest(procedure=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[segment].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                emitted = list(decompile.engine().disasm(actual, 0))
                self.assertEqual([ins.size for ins in emitted], [ins.size for ins in instructions])
                globals_ = {ins.disp for ins in instructions if ins.disp_size and '[' in ins.op_str
                            and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:'))}
                self.assertTrue(globals_ <= _LINKED_DATA.keys(), globals_ - _LINKED_DATA.keys())
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins, compiled in zip(instructions, emitted, strict=True):
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[segment, start + ins.address]
                        target = ((system, identity[1]) if identity[0] == 33 else
                                  symbols[metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']])
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                        direct_count += 1
                    elif ins.mnemonic == 'call':
                        identity = (start + ins.operands[0].imm) & 0xFFFF
                        self.assertEqual((segment, start), (21, 0x388B))
                        self.assertIn(identity, (0x03A6, 0x37DA))
                        self.assertEqual((owner, (entry + compiled.operands[0].imm) & 0xFFFF),
                                         symbols['BAUEN.' + _native_symbols()[21, identity]])
                        fields.update(range(ins.address + ins.imm_offset,
                                            ins.address + ins.imm_offset + ins.imm_size))
                        near_count += 1
                    elif ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x'):
                        symbol, addend = buffers[ins.operands[-1].imm]
                        self.assertEqual(symbols[symbol][0], data_owner)
                        self.assertEqual(compiled.operands[-1].imm, symbols[symbol][1] + addend)
                        fields.update(range(ins.address + ins.imm_offset,
                                            ins.address + ins.imm_offset + ins.imm_size))
                        buffer_count += 1
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual((direct_count, near_count, buffer_count), (112, 2, 14))

    def test_infobox_actions_and_selected_map_use_native_data_views(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        libraries = {27: 'EXTCTRLS.Frame3D', 30: 'FORMS.GetParentForm', 33: 'SYSTEM.FSafeDivide'}
        total_calls = 0
        for start, size, name in ((0x24D6, 620, 'TInfobox2.DispatchInfoBoxAction'),
                                  (0x3A95, 163, 'TLadenForm.QueueSelectedMapLoad')):
            with self.subTest(procedure=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[7].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                emitted = list(decompile.engine().disasm(actual, 0))
                self.assertEqual([ins.size for ins in emitted], [ins.size for ins in instructions])
                globals_ = {ins.disp for ins in instructions if ins.disp_size and '[' in ins.op_str
                            and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:'))}
                self.assertTrue(globals_ <= _LINKED_DATA.keys(), globals_ - _LINKED_DATA.keys())
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins, compiled in zip(instructions, emitted, strict=True):
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[7, start + ins.address]
                        if identity[0] in libraries:
                            target = (symbols[libraries[identity[0]]][0], identity[1])
                        elif identity == (7, 0x1E83):
                            target = symbols['INFOBOXU.TInfobox2.ShowAtStoredPosition']
                        else:
                            target = symbols[metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']]
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                        total_calls += 1
                    elif ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        self.assertEqual((start, ins.disp), (0x24D6, start - 18))
                        self.assertEqual(compiled.disp, entry - 18)
                        fields.update(range(ins.address + ins.disp_offset,
                                            ins.address + ins.disp_offset + ins.disp_size))
                        table = native.segments[7].at(start - 18, 18)
                        actual_table = rebuilt.segments[owner].at(entry - 18, 18)
                        boundaries = {item.address for item in instructions}
                        for index in range(9):
                            destination = struct.unpack_from('<H', table, index * 2)[0]
                            self.assertIn(destination - start, boundaries)
                            self.assertEqual(struct.unpack_from('<H', actual_table, index * 2)[0] - entry,
                                             destination - start)
                    elif start == 0x3A95 and ins.mnemonic == 'mov' and ins.op_str.startswith('di, '):
                        value = ins.operands[-1].imm
                        if value == start - 5:
                            self.assertEqual(compiled.operands[-1].imm, entry - 5)
                            self.assertEqual(rebuilt.segments[owner].at(entry - 5, 5), b'\x04.map')
                        else:
                            self.assertEqual(value, 0x1322)
                            self.assertEqual(symbols['SelectedMapFileName'][0], data_owner)
                            self.assertEqual(compiled.operands[-1].imm, symbols['SelectedMapFileName'][1])
                        fields.update(range(ins.address + ins.imm_offset,
                                            ins.address + ins.imm_offset + ins.imm_size))
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual(total_calls, 27)

    def test_kind12_tile_update_uses_direct_typed_region_lookup(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['PlacePalmTree']
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 164)
        reference = native.segments[2].at(0x1129, 164)
        actual = rebuilt.segments[owner].at(entry, 164)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 53)
        self.assertEqual([ins.size for ins in decompile.engine().disasm(actual, 0)],
                         [ins.size for ins in instructions])
        globals_ = {ins.disp for ins in instructions if ins.disp_size and '[' in ins.op_str
                    and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:'))}
        self.assertEqual(globals_, {0x5508, 0x5510, 0x54F2, 0x723A})
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        providers = {(6, 0x1E62): 'GetRegionIdAtCell', (13, 0x2591): 'FindRegionById',
                     (6, 0x1D10): 'ApplyTileCoarseMapEffect', (10, 0x21F9): 'RedrawMapRect',
                     (23, 0x1624): 'TUebersichtsmap2.RefreshOverviewChangedArea'}
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        direct = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(direct), 5)
        for ins in direct:
            identity = native_calls[2, 0x1129 + ins.address]
            self.assertEqual(calls[owner, entry + ins.address], symbols[providers[identity]])
            fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                         bytes(v for at, v in enumerate(reference) if at not in fields))

    def test_region_decisions_capture_typed_lookup_results_without_assembly(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        providers = {(6, 0x1E62): 'GetRegionIdAtCell', (13, 0x2591): 'FindRegionById',
                     (6, 0x0F19): 'MaxInt32', (6, 0x0F53): 'MinInt32'}
        system = symbols['SYSTEM.FSafeDivide'][0]
        total_calls = 0
        for offset, size in ((0x0927, 96), (0x0987, 815), (0x207B, 355), (0x21DE, 365)):
            with self.subTest(offset=hex(offset)):
                owner, entry = symbols['BAUEN.' + _native_symbols()[21, offset]]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[21].at(offset, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                emitted = list(decompile.engine().disasm(actual, 0))
                self.assertEqual([ins.size for ins in emitted], [ins.size for ins in instructions])
                globals_ = {ins.disp for ins in instructions if ins.disp_size and '[' in ins.op_str
                            and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:'))}
                self.assertTrue(globals_ <= _LINKED_DATA.keys(), globals_ - _LINKED_DATA.keys())
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins, compiled in zip(instructions, emitted, strict=True):
                    if ins.mnemonic == 'call':
                        self.assertEqual((21, (offset + ins.operands[0].imm) & 0xFFFF), (21, 0x0927))
                        self.assertEqual((owner, (entry + compiled.operands[0].imm) & 0xFFFF),
                                         symbols['BAUEN.TrySelectActorBuildCategory'])
                    if ins.mnemonic != 'lcall':
                        continue
                    identity = native_calls[21, offset + ins.address]
                    if identity[0] == 33:
                        self.assertIn(identity[1], (0x1D8C, 0x14A4, 0x14E1))
                        target = (system, identity[1])
                    else:
                        target = symbols[providers[identity]]
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                    total_calls += 1
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual(total_calls, 56)

    def test_infobox_pointer_lookups_share_the_native_class_categories(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        self.assertEqual(symbols['PlacementHeadSelector'], (data_owner, symbols['PlacementHeadOffset'][1] + 2))
        self.assertEqual(symbols['ClassCategories'], (data_owner, 0x1340))
        self.assertEqual(rebuilt.segments[data_owner].at(0x1340, 13),
                         native.data_segment().at(0x1340, 13))
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        direct_count = 0
        for start, size, count, name in ((0x169A, 262, 89, 'FindClassifiedNodeAtPoint'),
                                        (0x1995, 209, 68, 'FindPlacementContainingPoint')):
            with self.subTest(procedure=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[15].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                emitted = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(len(instructions), count)
                self.assertEqual([ins.size for ins in emitted], [ins.size for ins in instructions])
                globals_ = {ins.disp for ins in instructions if ins.disp_size and '[' in ins.op_str
                            and all(reg not in ins.op_str for reg in ('bp', 'es:', 'cs:', 'ss:'))}
                self.assertTrue(globals_ <= _LINKED_DATA.keys(), globals_ - _LINKED_DATA.keys())
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic != 'lcall':
                        continue
                    self.assertEqual(native_calls[15, start + ins.address], (6, 0x154C))
                    self.assertEqual(calls[owner, entry + ins.address], symbols['NormalizeMapPoint'])
                    fields.update(range(ins.address + 1, ins.address + 5))
                    direct_count += 1
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual(direct_count, 1)

    def test_compass_descriptor_preserves_typed_pointer_lookup_result(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        self.assertEqual(symbols['RegionHeadSelector'], (data_owner, symbols['RegionHeadOffset'][1] + 2))
        providers = {(6, offset): _native_symbols()[6, offset] for offset in (0x1FC2, 0x1E62, 0x1FDB)}
        providers.update({(15, 0x17A0): 'QueryClassifiedNodeValues',
                          (15, 0x169A): 'FindClassifiedNodeAtPoint',
                          (15, 0x1995): 'FindPlacementContainingPoint'})
        providers[13, 0x2591] = 'FindRegionById'
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        checked = 0
        for segment, offset, size, name in ((7, 0x1899, 476, 'TInfobox2.UpdateInfoBoxDescriptor'),
                                            (13, 0x2591, 108, 'FindRegionById')):
            with self.subTest(procedure=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference, actual = native.segments[segment].at(offset, size), rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic != 'lcall':
                        continue
                    identity = native_calls[segment, offset + ins.address]
                    target = ((symbols['SYSTEM.FSafeDivide'][0], identity[1]) if identity[0] == 33
                              else symbols[providers[identity]])
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                    checked += 1
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual(checked, 9)

    def test_packed_bounds_restore_wrapper_and_budget_selection(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        providers = {(6, 0x1F93): 'IsValidMapPoint', (6, 0x1FC2): 'IsValidPackedMapPoint',
                     (15, 0x0191): 'GetActorBalance'}
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        checked = 0
        for segment, offset, size, name in ((6, 0x1FC2, 25, 'IsValidPackedMapPoint'),
                                            (21, 0x0221, 338, 'BAUEN.ComputeActorAuctionBidLimit')):
            with self.subTest(procedure=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[segment].at(offset, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[segment, offset + ins.address]
                        self.assertEqual(calls[owner, entry + ins.address], symbols[providers[identity]])
                        fields.update(range(ins.address + 1, ins.address + 5))
                        checked += 1
                    elif ins.mnemonic == 'call':
                        self.assertEqual((offset + ins.operands[0].imm) & 0xFFFF, 0x0167)
                        displacement = int.from_bytes(actual[ins.address + 1:ins.address + 3],
                                                      'little', signed=True)
                        self.assertEqual((owner, (entry + ins.address + 3 + displacement) & 0xFFFF),
                                         symbols['BAUEN.ComputeRandomizedBidBudget'])
                        fields.update(range(ins.address + 1, ins.address + 3))
                        checked += 1
                self.assertEqual(bytes(v for index, v in enumerate(actual) if index not in fields),
                                 bytes(v for index, v in enumerate(reference) if index not in fields))
        self.assertEqual(checked, 8)

    def test_pair_updates_preserve_native_bodies_and_direct_providers(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        self.assertEqual(symbols['FacilityAccountingCursor'], (data_owner, symbols['LodgingAccountingCursor'][1] + 4))
        providers = {(1, offset): 'ABRECHNE.' + _native_symbols()[1, offset]
                     for offset in (0x1848, 0x19EA, 0x1A52, 0x1A81)}
        providers.update({(2, 0x11CD): 'PlaceTouristTile', (2, 0x122F): 'ClearTouristTileAtPosition',
                          (10, 0x21F9): 'RedrawMapRect', (23, 0x1624): 'TUebersichtsmap2.RefreshOverviewChangedArea',
                          (23, 0x1564): 'TUebersichtsmap2.RefreshOverviewPlacementArea'})
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        checked = 0
        for segment, offset, size, name in (
                (1, 0x19EA, 104, 'ABRECHNE.AddTouristTileNearNode'),
                (1, 0x1A52, 47, 'ABRECHNE.RemoveLastStoredTouristTile'),
                (1, 0x1AEA, 97, 'ABRECHNE.AdjustStoredTouristTileCount'),
                (2, 0x11CD, 98, 'PlaceTouristTile'), (2, 0x122F, 111, 'ClearTouristTileAtPosition'),
                (15, 0x267E, 188, 'WORLDOBJ.ClearStoredNodeTouristTiles')):
            with self.subTest(procedure=name):
                owner, entry = symbols[name]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[segment].at(offset, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[segment, offset + ins.address]
                        target = ((symbols['SYSTEM.FSafeDivide'][0], identity[1])
                                  if identity[0] == 33 else symbols[providers[identity]])
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                        checked += 1
                    elif ins.mnemonic == 'call':
                        identity = (segment, (offset + ins.operands[0].imm) & 0xFFFF)
                        displacement = int.from_bytes(actual[ins.address + 1:ins.address + 3],
                                                      'little', signed=True)
                        self.assertEqual((owner, (entry + ins.address + 3 + displacement) & 0xFFFF),
                                         symbols[providers[identity]])
                        fields.update(range(ins.address + 1, ins.address + 3))
                        checked += 1
                self.assertEqual(bytes(v for index, v in enumerate(actual) if index not in fields),
                                 bytes(v for index, v in enumerate(reference) if index not in fields))
        self.assertEqual(checked, 16)

    def test_construction_budget_and_repayment_restore_direct_debt_getter(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        providers = {(15, offset): _native_symbols()[15, offset]
                     for offset in (0x0191, 0x057A, 0x05C6, 0x061B)}
        providers[6, 0x0F53] = 'MinInt32'
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        checked = 0
        for offset, size, count in ((0x0167, 186, 65), (0x2A60, 126, 45)):
            with self.subTest(offset=hex(offset)):
                owner, entry = symbols['BAUEN.' + _native_symbols()[21, offset]]
                self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry).size, size)
                reference = native.segments[21].at(offset, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(len(instructions), count)
                self.assertEqual(sum(ins.size for ins in instructions), size)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic != 'lcall':
                        continue
                    identity = native_calls[21, offset + ins.address]
                    target = ((symbols['SYSTEM.FSafeDivide'][0], identity[1])
                              if identity[0] == 33 else symbols[providers[identity]])
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                    checked += 1
                self.assertEqual(bytes(v for index, v in enumerate(actual) if index not in fields),
                                 bytes(v for index, v in enumerate(reference) if index not in fields))
        self.assertEqual(checked, 12)

    def test_coordinate_refresh_preserves_native_frame_and_fields(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, entry = symbols['THauptschirm.RefreshMainMapScrollbars']
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 213)
        reference = native.segments[4].at(0x05A7, 213)
        actual = rebuilt.segments[owner].at(entry, 213)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 67)
        self.assertEqual(actual[:3], bytes.fromhex('5589e5'))
        self.assertEqual(actual[-4:], bytes.fromhex('c9ca0400'))
        self.assertEqual(symbols['MapFacing'], (data_owner, 0x007C))
        self.assertEqual(symbols['MapOrientationSetFlagBytes'], (data_owner, 0x133E))
        providers = {(4, offset): _native_symbols()[4, offset]
                     for offset in (0x06F1, 0x0697, 0x0C8B, 0x1413, 0x0BF4, 0x137C)}
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        fields, seen = set(), []
        for ins in instructions:
            if ins.mnemonic != 'lcall':
                continue
            identity = native_calls[4, 0x05A7 + ins.address]
            seen.append(identity)
            self.assertEqual(calls[owner, entry + ins.address], symbols[providers[identity]])
            fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(len(seen), 6)
        self.assertEqual(set(seen), set(providers))
        self.assertEqual(bytes(v for index, v in enumerate(actual) if index not in fields),
                         bytes(v for index, v in enumerate(reference) if index not in fields))

    def test_map_mode_switch_preserves_native_receiver_loads_and_calls(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['DATEN.SetMapOrientation']
        reference = native.segments[2].at(0x254D, 122)
        actual = rebuilt.segments[owner].at(entry, 122)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 41)
        self.assertEqual(sum(ins.size for ins in instructions), 122)
        self.assertEqual(actual[-4:], b'\xc9\xca\x02\x00')
        providers = {
            (17, 0x6C8B): 'ClearToolPreviewActors', (23, 0x1485): 'TUebersichtsmap2.EraseOverviewViewportOutline',
            (4, 0x074D): 'THauptschirm.SetScrollCoordinatesFromViewportOrigin', (4, 0x05A7): 'THauptschirm.RefreshMainMapScrollbars',
            (4, 0x04B0): 'THauptschirm.RedrawMainMap', (17, 0x7FB1): 'RenderAnimationFrame',
            (23, 0x1349): 'TUebersichtsmap2.DrawOverviewViewportOutline', (3, 0x29F7): 'TBaumenue.RefreshSelectedBuildingPreview',
        }
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        seen = []
        for ins in instructions:
            if ins.mnemonic != 'lcall':
                continue
            identity = native_calls[2, 0x254D + ins.address]
            seen.append(identity)
            if identity == (29, 0x22C6):
                target = (symbols['CONTROLS.FindControl'][0], 0x22C6)
                self.assertEqual(rebuilt.segments[target[0]].at(target[1], 19),
                                 native.segments[29].at(0x22C6, 19))
            else:
                target = symbols[providers[identity]]
            self.assertEqual(calls[owner, entry + ins.address], target)
            fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(set(seen), set(providers) | {(29, 0x22C6)})
        self.assertEqual(len(seen), 9)
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_finance_period_copy_preserves_native_receiver_and_cells(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['TGeldmenuform.RollFinanceAccountValues']
        reference = native.segments[14].at(0x269D, 112)
        actual = rebuilt.segments[owner].at(entry, 112)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(len(instructions), 40)
        self.assertEqual(sum(ins.size for ins in instructions), 112)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        fields, seen = set(), []
        for ins in instructions:
            if ins.mnemonic != 'lcall':
                continue
            identity = native_calls[14, 0x269D + ins.address]
            seen.append(identity)
            self.assertIn(identity, ((14, 0x1452), (14, 0x2617)))
            self.assertEqual(calls[owner, entry + ins.address],
                             symbols[_native_symbols()[14, identity[1]]])
            fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(seen, [(14, 0x1452), (14, 0x2617)])
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_animation_private_helpers_preserve_native_bodies_and_near_calls(self) -> None:
        import decompile
        from capstone.x86 import X86_OP_IMM
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        providers = {(18, offset): _native_symbols()[18, offset]
                     for offset in (0x2373, 0x124F, 0x155B, 0x1836, 0x1919)}
        providers.update({(17, offset): _native_symbols()[17, offset]
                          for offset in (0x385D, 0x38C4)})
        roots = ((0x70AB, 1331, 'ANIM.UpdatePlaneAndShadowSprites', 463),
                 (0x7FB1, 181, 'RenderAnimationFrame', 53),
                 (0x80A7, 1509, 'ANIM.LoadAnimationDataTables', 571),
                 (0x868C, 559, 'InitializeAnimationSubsystem', 166))
        near_providers, filenames = [], []
        for offset, size, name, count in roots:
            with self.subTest(name=name):
                owner, entry = symbols[name]
                reference = native.segments[17].at(offset, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(len(instructions), count)
                self.assertEqual(sum(ins.size for ins in instructions), size)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[17, offset + ins.address]
                        if identity[0] == 33:
                            target = (symbols['SYSTEM.FSafeDivide'][0], identity[1])
                        elif identity == (32, 0x0795):
                            target = symbols['SYSUTILS.StrToInt']
                        elif identity == (29, 0x22C6):
                            target = (symbols['CONTROLS.FindControl'][0], 0x22C6)
                            self.assertEqual(rebuilt.segments[target[0]].at(target[1], 19),
                                             native.segments[29].at(0x22C6, 19))
                        else:
                            target = symbols[providers[identity]]
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                    elif ins.mnemonic == 'call':
                        target = (offset + ins.operands[0].imm) & 0xFFFF
                        self.assertIn(target, (0x7A14, 0x80A7))
                        near_providers.append(target)
                        displacement = int.from_bytes(actual[ins.address + 1:ins.address + 3],
                                                      'little', signed=True)
                        self.assertEqual((owner, (entry + ins.address + 3 + displacement) & 0xFFFF),
                                         symbols['ANIM.' + _native_symbols()[17, target]])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif (ins.mnemonic == 'mov' and ins.op_str.startswith('di, ')
                          and ins.operands[1].type == X86_OP_IMM):
                        address = ins.operands[1].imm
                        actual_address = int.from_bytes(actual[ins.address + 1:ins.address + 3], 'little')
                        if address == 0x4DE2:
                            self.assertEqual((data_owner, actual_address), symbols['GameDataPathHead'])
                        else:
                            self.assertEqual(offset, 0x80A7)
                            self.assertIn(address, range(0x8066, 0x80A7, 13))
                            literal = native.segments[17].at(address, 13)
                            self.assertEqual(rebuilt.segments[owner].at(actual_address, 13), literal)
                            filenames.append(literal)
                        fields.update(range(ins.address + 1, ins.address + 3))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))
        self.assertEqual(near_providers, [0x7A14, 0x80A7])
        self.assertEqual(filenames, [b'\x0canimdat1.dat', b'\x0canimdat2.dat',
                                    b'\x0cneintrag.dat', b'\x0canimdat3.dat', b'\x0canimdat4.dat'])
        owner, entry = symbols['ANIM.RefreshActorsForViewRotation']
        function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        self.assertEqual(rebuilt.segments[owner].at(entry + function.size - 2, 2), b'\xc9\xc3')
        helper_calls = [ins for ins in decompile.engine().disasm(
            rebuilt.segments[owner].at(entry, function.size), entry)
            if ins.mnemonic == 'call' and ins.operands[0].type == X86_OP_IMM
            and (ins.operands[0].imm & 0xFFFF) == symbols['ANIM.UpdatePlaneAndShadowSprites'][1]]
        self.assertEqual(len(helper_calls), 1)

    def test_main_layout_preserves_native_near_calls_and_control_setters(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        control_owner = symbols['CONTROLS.FindControl'][0]
        self.assertEqual(symbols['Data1400'], (data_owner, 0x1400))
        self.assertEqual(rebuilt.data_segment().at(0x1572, 110),
                         native.data_segment().at(0x1572, 110))
        near_calls = []
        for offset, size, count, name in ((0x1C79, 112, 40, 'SCHIRM.ApplyMainControlLayoutRow'),
                                          (0x1CE9, 253, 85, 'THauptschirm.ApplyMainWindowLayout')):
            owner, entry = symbols[name]
            reference = native.segments[4].at(offset, size)
            actual = rebuilt.segments[owner].at(entry, size)
            instructions = list(decompile.engine().disasm(reference, 0))
            self.assertEqual(len(instructions), count)
            self.assertEqual(sum(ins.size for ins in instructions), size)
            fields = _data_operand_bytes(instructions)
            _assert_data_operands(instructions, actual)
            for ins in instructions:
                if ins.mnemonic == 'lcall':
                    identity = native_calls[4, offset + ins.address]
                    if identity[0] == 29:
                        self.assertIn(identity[1], (0x177B, 0x179D, 0x17BF, 0x17E1, 0x2258, 0x226B))
                        target = (control_owner, identity[1])
                        if identity[1] != 0x2258:
                            length = 19 if identity[1] == 0x226B else 34
                            self.assertEqual(rebuilt.segments[control_owner].at(identity[1], length),
                                             native.segments[29].at(identity[1], length))
                    else:
                        self.assertIn(identity, ((4, 0x0A55), (4, 0x11DD)))
                        target = symbols[_native_symbols()[4, identity[1]]]
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                elif ins.mnemonic == 'call':
                    self.assertEqual((offset + ins.operands[0].imm) & 0xFFFF, 0x1C79)
                    near_calls.append(offset + ins.address)
                    displacement = int.from_bytes(actual[ins.address + 1:ins.address + 3], 'little', signed=True)
                    self.assertEqual((owner, (entry + ins.address + 3 + displacement) & 0xFFFF),
                                     symbols['SCHIRM.ApplyMainControlLayoutRow'])
                    fields.update(range(ins.address + 1, ins.address + 3))
            self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                             bytes(v for i, v in enumerate(reference) if i not in fields))
        self.assertEqual(near_calls, [0x1D4C, 0x1D5F, 0x1D72, 0x1D85, 0x1DB2, 0x1DDF])
        reference = native.segments[29].at(0x2258, 19)
        actual = rebuilt.segments[control_owner].at(0x2258, 19)
        self.assertEqual(native_calls[29, 0x2262], (29, 0x1C77))
        self.assertEqual(calls[control_owner, 0x2262], (control_owner, 0x1C77))
        self.assertEqual(reference[:11] + reference[15:], actual[:11] + actual[15:])

    def test_shutdown_and_score_buffer_lifecycle_preserve_native_operands(self) -> None:
        import decompile
        from capstone.x86 import X86_OP_IMM
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        system_owner = symbols['SYSTEM.FSafeDivide'][0]
        self.assertEqual(rebuilt.segments[system_owner].at(0x20C4, 27),
                         native.segments[33].at(0x20C4, 27))
        roots = ((6, 0x3974, 398, 134, 42), (8, 0x315C, 39, 12, 2),
                 (8, 0x3183, 57, 20, 4), (8, 0x284C, 856, 315, 54))
        free_calls = 0
        for segment, offset, size, count, call_count in roots:
            owner, entry = symbols[metadata['MAIN', segment * 0x10000 + offset]['symbol']]
            reference = native.segments[segment].at(offset, size)
            actual = rebuilt.segments[owner].at(entry, size)
            instructions = list(decompile.engine().disasm(reference, 0))
            self.assertEqual(len(instructions), count)
            self.assertEqual(sum(ins.size for ins in instructions), size)
            fields = _data_operand_bytes(instructions)
            _assert_data_operands(instructions, actual)
            seen = []
            for ins in instructions:
                if ins.mnemonic == 'lcall':
                    identity = native_calls[segment, offset + ins.address]
                    seen.append(identity)
                    if identity[0] == 33:
                        target = (system_owner, identity[1])
                        free_calls += identity == (33, 0x20C4)
                    elif identity == (30, 0x56CE):
                        target = (symbols['FORMS.GetParentForm'][0], 0x56CE)
                    else:
                        self.assertLessEqual(identity[0], 24)
                        target = symbols[metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']]
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                elif (ins.mnemonic == 'mov' and ins.op_str.startswith('di, ')
                      and ins.operands[1].type == X86_OP_IMM):
                    address = int.from_bytes(actual[ins.address + 1:ins.address + 3], 'little')
                    if ins.operands[1].imm == 0x4E74:
                        self.assertEqual((data_owner, address), symbols['TextFilesDirectory'])
                    else:
                        self.assertEqual((segment, offset, ins.operands[1].imm), (8, 0x284C, 0x283F))
                        self.assertEqual(native.segments[8].at(0x283F, 13), b'\x0chighscor.txt')
                        self.assertEqual(rebuilt.segments[owner].at(address, 13), b'\x0chighscor.txt')
                    fields.update(range(ins.address + 1, ins.address + 3))
            self.assertEqual(len(seen), call_count)
            self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                             bytes(v for i, v in enumerate(reference) if i not in fields))
        self.assertEqual(free_calls, 20)

    def test_end_screen_window_views_use_the_native_pointer_offset(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, slot = symbols['EndingMusicStateView']
        self.assertEqual(owner, data_owner)
        self.assertEqual(symbols['EndingFormPtr'], (data_owner, slot + 4))
        for offset, count in ((0x0180, 2), (0x01B3, 1), (0x01DF, 2), (0x0201, 1),
                              (0x0218, 2), (0x1593, 2), (0x17AD, 1)):
            with self.subTest(offset=hex(offset)):
                function = next(f for f in decompile.discover(native.segments[13]) if f.offset == offset)
                reference = decompile.procedure_body(native.segments[13], function)
                owner, entry = symbols['SCHLUSS.' + _native_symbols()[13, offset]]
                function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
                actual = decompile.procedure_body(rebuilt.segments[owner], function)
                self.assertEqual(sum(ins.disp_size == 2 and ins.disp == 0x6EEE for ins in reference), count)
                self.assertEqual(sum(ins.disp_size == 2 and ins.disp == slot + 4 for ins in actual), count)
                self.assertFalse(any(ins.disp_size == 2 and ins.disp == slot + 5 for ins in actual))

    def test_score_dialog_uses_disjoint_native_buffer_and_window_pointer_cells(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        data_owner, slot = symbols['EndingMusicStateView']
        self.assertEqual(data_owner, rebuilt.data_segment().index)
        self.assertEqual(slot, symbols['SelectedHighScoreCategory'][1] + 2)
        self.assertEqual(symbols['FinanceMenuFormPtr'][1], slot + 26)
        cases = ((0x2579, 7), (0x284C, 16), (0x2BF0, 9), (0x315C, 1), (0x3183, 1))
        total = 0
        for offset, count in cases:
            native_function = next(f for f in decompile.discover(native.segments[8]) if f.offset == offset)
            native_ins = list(decompile.engine().disasm(native.segments[8].at(offset, native_function.size), 0))
            owner, entry = symbols[_native_symbols()[8, offset]]
            function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
            actual = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, function.size), 0))
            self.assertEqual(sum(ins.disp == 0x6EEA for ins in native_ins), count)
            self.assertEqual(sum(ins.disp == slot for ins in actual), count)
            self.assertFalse(any(ins.disp == slot + 1 for ins in actual))
            total += count
        self.assertEqual(total, 34)
        owner, entry = symbols['HIGHSCOR.Thighscoreform.HideHighScoreWindow']
        function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        actual = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, function.size), 0))
        self.assertEqual(sum(ins.disp == slot + 4 for ins in actual), 1)
        self.assertFalse(any(ins.disp == slot + 5 for ins in actual))

    def test_animation_visibility_pair_and_sort_preserve_native_protocol(self) -> None:
        import decompile
        from collections import Counter
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        providers = {(10, 0x245B): 'IsMapTileVisible', (17, 0x000C): 'IsPackedPositionVisible',
                     (17, 0x3496): 'SaveActorBackgroundForDrawing'}
        roots = ((0x000C, 25, 8, 'IsPackedPositionVisible'), (0x385D, 103, 32, 'CollectAndSortVisibleActors'),
                 (0x3727, 310, 123, 'ANIM.SortVisibleActorSlots'))
        far_providers, near_providers = [], []
        for offset, size, count, name in roots:
            with self.subTest(name=name):
                owner, entry = symbols[name]
                reference = native.segments[17].at(offset, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(len(instructions), count)
                self.assertEqual(sum(ins.size for ins in instructions), size)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic == 'lcall':
                        identity = native_calls[17, offset + ins.address]
                        far_providers.append(identity)
                        self.assertEqual(calls[owner, entry + ins.address], symbols[providers[identity]])
                        fields.update(range(ins.address + 1, ins.address + 5))
                    elif ins.mnemonic == 'call':
                        self.assertEqual((offset + ins.operands[0].imm) & 0xFFFF, 0x3727)
                        near_providers.append(offset + ins.address)
                        displacement = int.from_bytes(actual[ins.address + 1:ins.address + 3], 'little', signed=True)
                        self.assertEqual((owner, (entry + ins.address + 3 + displacement) & 0xFFFF),
                                         symbols['ANIM.SortVisibleActorSlots'])
                        fields.update(range(ins.address + 1, ins.address + 3))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))
        self.assertEqual(far_providers, [(10, 0x245B), (17, 0x000C), (17, 0x3496)])
        self.assertEqual(near_providers, [0x38BF])
        expected_packet = (('push', 'word ptr es:[di + 2]'), ('push', 'word ptr es:[di]'))
        # The fifteen spawn-dispatcher sites now call the same provider directly.
        for image, targets, target, expected in (
                (native, native_calls, (17, 0x000C), {17: 16, 18: 8, 19: 10}),
                (rebuilt, calls, symbols['IsPackedPositionVisible'],
                 {symbols['CollectAndSortVisibleActors'][0]: 16, symbols['AdvanceActorEventState'][0]: 8,
                  symbols['GetNearestMapCorner'][0]: 10})):
            sites = {site for site, provider in targets.items() if provider == target}
            self.assertEqual(Counter(owner for owner, _ in sites), expected)
            seen = set()
            for segment in image.segments:
                if not any(owner == segment.index for owner, _ in sites):
                    continue
                for function in decompile.discover(segment):
                    instructions = list(decompile.engine().disasm(
                        segment.at(function.offset, function.size), function.offset))
                    for index, ins in enumerate(instructions):
                        site = (segment.index, ins.address)
                        if site in sites:
                            self.assertGreaterEqual(index, 2)
                            self.assertEqual(tuple((part.mnemonic, part.op_str)
                                                   for part in instructions[index - 2:index]), expected_packet)
                            seen.add(site)
            self.assertEqual(seen, sites)

    def test_spawn_height_calls_preserve_native_arguments_and_signed_arithmetic(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        owner, entry = symbols['SpawnActorAtPosition']
        function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        actual = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, function.size), entry))
        self.assertEqual(actual[0].mnemonic, 'enter')
        self.assertEqual(actual[0].operands[0].imm, 0x0E)
        expected_packet = (('push', 'word ptr [bp + 8]'), ('push', 'word ptr [bp + 0xa]'))
        arithmetic = []
        for image, segment, start, size, targets, provider in (
                (native, 17, 0x0324, 10464, native_calls, (0, 0x3E51)),
                (rebuilt, owner, entry, function.size, calls, symbols['ReadBoundedMaxCellHeight'])):
            instructions = list(decompile.engine().disasm(image.segments[segment].at(start, size), start))
            found = []
            for index, ins in enumerate(instructions):
                if targets.get((segment, ins.address)) != provider:
                    continue
                self.assertEqual(ins.mnemonic, 'lcall')
                self.assertEqual(ins.size, 5)
                self.assertGreaterEqual(index, 2)
                self.assertEqual(tuple((part.mnemonic, part.op_str)
                                       for part in instructions[index - 2:index]), expected_packet)
                found.append(image.segments[segment].at(ins.address + 5, 20))
            self.assertEqual(len(found), 4)
            arithmetic.append(found)
        self.assertEqual(arithmetic[0], arithmetic[1])

    def test_packed_coordinate_getters_and_dispatchers_preserve_complete_native_bodies(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        native_tables, built_tables = decompile.jump_tables(native), decompile.jump_tables(rebuilt)
        roots = ((6, 0x154C, 134, 49, 'NormalizeMapPoint'),
                 (19, 0x00EF, 209, 81, 'GetNearestMapCorner'),
                 (17, 0x0025, 302, 91, 'ANIM.AssignActorSlotFields'),
                 (17, 0x0324, 10464, 3545, 'SpawnActorAtPosition'),
                 (17, 0x7A14, 1231, 405, 'ANIM.RefreshActorsForViewRotation'),
                 (18, 0x2C1F, 198, 63, 'EREIGN.MatchesActorEventSite'),
                 (18, 0x2CE5, 9498, 3030, 'EREIGN.AdvanceActorEventState'),
                 (18, 0x5293, 3851, 1165, 'EREIGN.AdvanceEventActors'))
        table_counts, initializer_calls = [], 0
        for segment, offset, size, count, name in roots:
            with self.subTest(name=name):
                owner, entry = symbols[name]
                function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
                self.assertEqual(function.size, size)
                reference = native.segments[segment].at(offset, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                actual_ins = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(len(instructions), count)
                self.assertEqual(sum(ins.size for ins in instructions), size)
                self.assertEqual([ins.size for ins in instructions], [ins.size for ins in actual_ins])
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                source_tables = {row['site'] - offset: row for row in native_tables
                                 if row['segment'] == segment and row['procedure'] == offset}
                target_tables = {row['site'] - entry: row for row in built_tables
                                 if row['segment'] == owner and row['procedure'] == entry}
                self.assertEqual(set(source_tables), set(target_tables))
                for index, ins in enumerate(instructions):
                    if ins.mnemonic == 'lcall':
                        self.assertEqual(len(ins.operands), 2)
                        identity = native_calls[segment, offset + ins.address]
                        target = ((symbols['SYSTEM.FSafeDivide'][0], identity[1]) if identity[0] == 33
                                  else symbols[_native_symbols()[identity[0], identity[1]]])
                        self.assertEqual(calls[owner, entry + ins.address], target)
                        fields.update(range(ins.address + 1, ins.address + 5))
                    elif ins.mnemonic == 'call':
                        self.assertEqual(ins.size, 3)
                        identity = (offset + ins.operands[0].imm) & 0xFFFF
                        self.assertIn((segment, identity), ((17, 0x0025), (17, 0x70AB), (18, 0x2C1F)))
                        initializer_calls += identity == 0x0025
                        displacement = int.from_bytes(actual[ins.address + 1:ins.address + 3], 'little', signed=True)
                        self.assertEqual((owner, (entry + ins.address + 3 + displacement) & 0xFFFF),
                                         symbols[('ANIM.' if segment == 17 else 'EREIGN.') +
                                                 _native_symbols()[segment, identity]])
                        fields.update(range(ins.address + 1, ins.address + 3))
                    elif ins.address in source_tables:
                        self.assertEqual(ins.mnemonic, 'jmp')
                        source, target = source_tables[ins.address], target_tables[ins.address]
                        self.assertEqual(source['table'], ins.disp)
                        self.assertEqual(target['table'], actual_ins[index].disp)
                        self.assertEqual((source['base'], source['bound'], source['count']),
                                         (target['base'], target['bound'], target['count']))
                        self.assertEqual(len(source['entries']), source['count'])
                        self.assertTrue(all(offset <= point < offset + size for point in source['entries']))
                        self.assertTrue(all(entry <= point < entry + size for point in target['entries']))
                        self.assertEqual([point - offset for point in source['entries']],
                                         [point - entry for point in target['entries']])
                        self.assertEqual(ins.disp_size, 2)
                        table_counts.append(source['count'])
                        fields.update(range(ins.address + ins.disp_offset, ins.address + ins.disp_offset + 2))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))
                if name == 'EREIGN.AdvanceEventActors':
                    operand = next(ins for ins in instructions if ins.disp == 0x723C)
                    wrong = bytearray(actual)
                    at = operand.address + operand.disp_offset
                    wrong[at:at + 2] = (int.from_bytes(wrong[at:at + 2], 'little') + 2).to_bytes(2, 'little')
                    with self.assertRaises(AssertionError):
                        _assert_data_operands(instructions, wrong)
        self.assertEqual(table_counts, [79, 45, 5, 74, 6, 24, 24, 20])
        self.assertEqual(initializer_calls, 39)
        self.assertEqual(sum(target == (17, 0x0324) for target in native_calls.values()), 82)
        self.assertEqual(sum(target == symbols['SpawnActorAtPosition'] for target in calls.values()), 82)
        owner = symbols['SpawnActorAtPosition'][0]
        self.assertEqual(symbols['ANIM.AssignActorSlotFields'], (owner, 0x0025))
        self.assertEqual(symbols['SpawnFloatingValueIndicator'], (owner, 0x0153))
        self.assertEqual(symbols['Data3C00'], (data_owner, 0x3C00))
        self.assertEqual(rebuilt.data_segment().at(0x3CE4, 16), native.data_segment().at(0x3CE4, 16))

    def test_coordinate_getter_calls_preserve_all_native_input_packets(self) -> None:
        import decompile
        from collections import Counter
        from capstone.x86 import X86_OP_MEM
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        for symbol in ('HoveredTileX', 'HoveredTileY', 'PreviewOriginStorage'):
            self.assertEqual(symbols[symbol][0], data_owner)
        absolute_words = {symbols['HoveredTileX'][1]: 0x605A, symbols['HoveredTileY'][1]: 0x605C,
                          symbols['PreviewOriginStorage'][1]: 0x6FF6, symbols['PreviewOriginStorage'][1] + 2: 0x6FF8}
        for identity, name, count, push_count in (((6, 0x154C), 'NormalizeMapPoint', 51, 4),
                                                 ((19, 0x00EF), 'GetNearestMapCorner', 8, 2),
                                                 ((6, 0x1FC2), 'IsValidPackedMapPoint', 14, 2)):
            packets = []
            for image, targets, target in ((native, native_calls, identity),
                                           (rebuilt, calls, symbols[name])):
                sites = {site for site, provider in targets.items() if provider == target}
                self.assertEqual(len(sites), count)
                found, seen = [], set()
                for segment in image.segments:
                    if not any(owner == segment.index for owner, _ in sites):
                        continue
                    for function in decompile.discover(segment):
                        instructions = list(decompile.engine().disasm(
                            segment.at(function.offset, function.size), function.offset))
                        for index, ins in enumerate(instructions):
                            site = (segment.index, ins.address)
                            if site not in sites:
                                continue
                            pushes = [part for part in instructions[max(0, index - 20):index]
                                      if part.mnemonic == 'push']
                            self.assertGreaterEqual(len(pushes), push_count)
                            first, second = pushes[-push_count:][:2]
                            self.assertEqual(first.operands[0].type, X86_OP_MEM)
                            self.assertEqual(second.operands[0].type, X86_OP_MEM)
                            self.assertEqual(first.operands[0].mem.base, second.operands[0].mem.base)
                            self.assertEqual(first.operands[0].mem.segment, second.operands[0].mem.segment)
                            self.assertEqual(first.disp - second.disp, 2)
                            packet = []
                            for part in (first, second):
                                text = part.op_str
                                if image is rebuilt and not part.operands[0].mem.base:
                                    self.assertIn(part.disp, absolute_words)
                                    text = f'word ptr [{absolute_words[part.disp]:#x}]'
                                packet.append(text)
                            found.append(tuple(packet))
                            seen.add(site)
                self.assertEqual(seen, sites)
                packets.append(Counter(found))
            self.assertEqual(packets[0], packets[1])

    def test_random_point_selector_preserves_native_body_and_record_caller(self) -> None:
        import decompile
        from capstone.x86 import X86_OP_IMM
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['LowerTerrainVertexWithCost'][0]
        functions = decompile.discover(rebuilt.segments[owner])
        reference = native.segments[22].at(0x4506, 90)
        matches = [f for f in functions
                   if f.size == 90 and rebuilt.segments[owner].at(f.offset, 12) == reference[:12]]
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        actual = rebuilt.segments[owner].at(entry, 90)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 90)
        fields, providers = set(), []
        for index, ins in enumerate(instructions):
            if ins.mnemonic != 'lcall':
                continue
            identity = native_calls[22, 0x4506 + ins.address]
            providers.append(identity)
            target = calls[owner, entry + ins.address]
            if identity == (33, 0x1D8C):
                self.assertEqual(target, (symbols['SYSTEM.FSafeDivide'][0], 0x1D8C))
                self.assertEqual(instructions[index - 1].op_str, '0xf9')
            else:
                self.assertEqual(identity, (6, 0x208D))
                self.assertEqual(target, symbols['GetMinCellHeight'])
            fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(providers, [(33, 0x1D8C), (33, 0x1D8C), (6, 0x208D)])
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))
        callers = [(f, ins) for f in functions for ins in decompile.engine().disasm(
                   rebuilt.segments[owner].at(f.offset, f.size), f.offset)
                   if ins.mnemonic == 'call' and ins.operands[0].type == X86_OP_IMM
                   and (ins.operands[0].imm & 0xFFFF) == entry]
        self.assertEqual(len(callers), 1)
        caller, call = callers[0]
        self.assertEqual(call.address, caller.offset + 9)
        self.assertEqual(rebuilt.segments[owner].at(caller.offset, 9),
                         native.segments[22].at(0x4D19, 9))

    def test_start_bitmap_reload_paths_preserve_native_frame_and_sequences(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols = dict(_linked_symbols()[0])
        owner, entry = symbols['START.TStartScenarioModeButton.Activate']
        self.assertEqual(rebuilt.segments[owner].at(entry, 4), native.segments[11].at(0x2CF, 4))
        calls = decompile.internal_call_address_targets(rebuilt)
        roots = [site for (segment, site), target in calls.items()
                 if segment == owner and entry <= site < entry + 2478
                 and target == (symbols['GRAPHICS.InitGraphics'][0], 0x535A)]
        self.assertEqual(len(roots), 2)
        for original, actual in zip((0x2CF + 0x2E8, 0x2CF + 0x51F), sorted(roots)):
            self._assert_bitmap_sequence(native, rebuilt, (11, original - 11),
                                         (owner, actual - 11), 72, 1, symbols)

    def _assert_bitmap_sequence(self, native, rebuilt, reference_address, built_address,
                                size, count, symbols) -> None:
        import decompile
        native_owner, start = reference_address
        owner, entry = built_address
        reference = native.segments[native_owner].at(start, size)
        actual = rebuilt.segments[owner].at(entry, size)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), size)
        native_calls = decompile.internal_call_address_targets(native)
        calls = decompile.internal_call_address_targets(rebuilt)
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        constructors, strings, virtual_loads = 0, 0, 0
        # Class-segment fixups share native chains with other segment operands.
        segment_fixups = []
        for image, segment in ((native, native_owner), (rebuilt, owner)):
            resolved = {}
            code = image.segments[segment].data
            for source, kind, flags, head, target, _ in decompile.relocation_records(image):
                if source != segment or kind != 2 or flags:
                    continue
                seen = set()
                while head != 0xFFFF:
                    self.assertNotIn(head, seen)
                    seen.add(head)
                    self.assertLess(head + 1, len(code))
                    resolved[head] = target - 1
                    head = struct.unpack_from('<H', code, head)[0]
            segment_fixups.append(resolved)
        for ins in instructions:
            site = ins.address
            if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                identity = native_calls[native_owner, start + site]
                target = calls[owner, entry + site]
                if identity == (28, 0x535A):
                    constructors += 1
                    self.assertEqual(target, (symbols['GRAPHICS.InitGraphics'][0], 0x535A))
                    constructor = rebuilt.segments[target[0]].at(target[1], 91)
                    original = native.segments[28].at(0x535A, 91)
                    self.assertEqual(constructor[:12], original[:12])
                    self.assertEqual(constructor[0x4E:], original[0x4E:])
                    self.assertEqual(segment_fixups[0][start + site - 4], identity[0])
                    self.assertEqual(segment_fixups[1][entry + site - 4], target[0])
                else:
                    self.assertIn(identity, ((33, 0x15CD), (33, 0x164C)))
                    length = 26 if identity[1] == 0x15CD else 44
                    self.assertEqual(rebuilt.segments[target[0]].at(target[1], length),
                                     native.segments[identity[0]].at(identity[1], length))
                fields.update(range(site + 1, site + 5))
            elif ins.mnemonic == 'mov' and ins.op_str.startswith('dx, 0x'):
                fields.update(range(site + ins.imm_offset, site + ins.imm_offset + ins.imm_size))
            elif ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x'):
                value = ins.operands[1].imm
                operand = site + ins.imm_offset
                expected = struct.unpack_from('<H', actual, operand)[0]
                if value == 0x4F98:
                    self.assertEqual(expected, symbols['BitmapPathHead'][1])
                if value != 0x4F98:
                    strings += 1
                    literal = native.segments[native_owner].at(value, native.segments[native_owner].data[value] + 1)
                    self.assertLess(expected, entry)
                    self.assertEqual(rebuilt.segments[owner].at(expected, len(literal)), literal)
                fields.update(range(operand, operand + ins.imm_size))
            elif ins.mnemonic == 'lcall':
                self.assertEqual(ins.op_str, 'es:[di + 0x30]')
                virtual_loads += 1
        self.assertEqual((constructors, strings, virtual_loads), (count, count, count))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_pause_and_ending_collapse_the_existing_help_control(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls, calls = [decompile.internal_call_address_targets(image)
                               for image in (native, rebuilt)]
        for segment, start, length, site, name in (
                (8, 0x3A45, 20, 15, 'PAUSE.TPauseform.ShowPauseWindow'),
                (13, 0x1016, 66, 61, 'SCHLUSS.TSchlussform.ShowGameOutcomeMovie')):
            with self.subTest(caller=name):
                owner, entry = symbols[name]
                reference = native.segments[segment].at(start, length)
                actual = rebuilt.segments[owner].at(entry, length)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), length)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic != 'lcall':
                        continue
                    target_segment, target_entry = native_calls[segment, start + ins.address]
                    if target_segment == 29:
                        target = (symbols['CONTROLS.$CODE'][0], target_entry)
                        self.assertEqual(rebuilt.segments[target[0]].at(target[1], 16),
                                         native.segments[29].at(target_entry, 16))
                    else:
                        row = metadata['MAIN', target_segment * 65536 + target_entry]
                        target = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(native_calls[segment, start + site], (8, 0x3EAD))
                self.assertEqual(calls[owner, entry + site], symbols['HELP.THelpform.CollapseControlHeight'])
                self.assertEqual(reference[site - 6:site], bytes.fromhex('c43e42730657'))
                self.assertEqual(actual[site - 2:site], bytes.fromhex('0657'))
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
        self.assertEqual(metadata['MAIN', 0x83A45]['symbol'], 'TPauseform.ShowPauseWindow')
        self.assertEqual(metadata['MAIN', 0x83A45]['size'], 359)
        for unit in ('PAUSE', 'SCHLUSS'):
            source = (ROOT / 'src/main' / (unit + '.PAS')).read_text()
            self.assertNotIn('TObj8', source)
            self.assertNotIn('.Probe', source)

    def test_pause_callbacks_and_cleanup_keep_native_bodies_and_far_pointer_packets(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls, calls = [decompile.internal_call_address_targets(image)
                               for image in (native, rebuilt)]
        methods = dict(decompile.published_methods(rebuilt.segments[8], 'TPauseform'))
        checked_calls = 0
        for name, start, length in (('TPauseform.ClosePauseWindow', 0x3BAC, 72),
                                    ('PausebildClick', 0x3BF4, 17),
                                    ('FormKeyDown', 0x3C05, 17)):
            with self.subTest(routine=name):
                owner, entry = symbols['PAUSE.' + name] if name == 'TPauseform.ClosePauseWindow' else (8, methods[name])
                self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry), length)
                reference = native.segments[8].at(start, length)
                actual = rebuilt.segments[owner].at(entry, length)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), length)
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    target = native_calls.get((8, start + ins.address))
                    if target is None:
                        continue
                    target_segment, target_entry = target
                    if target_segment in (30, 33):
                        scope = 'FORMS' if target_segment == 30 else 'SYSTEM'
                        expected = (symbols[scope + '.$CODE'][0], target_entry)
                        self.assertEqual(_resolved_internal_span(rebuilt, target_entry, 16, expected[0]),
                                         _resolved_internal_span(native, target_entry, 16, target_segment))
                    else:
                        row = metadata['MAIN', target_segment * 65536 + target_entry]
                        expected = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
                    self.assertEqual(calls[owner, entry + ins.address], expected)
                    fields.update(range(ins.address + 1, ins.address + 5))
                    checked_calls += 1
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
                if name != 'TPauseform.ClosePauseWindow':
                    self.assertEqual(actual[3:8], bytes.fromhex('c47e060657'))
                    self.assertEqual(calls[owner, entry + 8], symbols['PAUSE.TPauseform.ClosePauseWindow'])
        self.assertEqual(checked_calls, 8)
        row = metadata['MAIN', 0x83BAC]
        self.assertEqual((row['symbol'], row['size']), ('TPauseform.ClosePauseWindow', 72))

    def test_tooltip_hide_uses_native_zero_tail_and_stock_setter(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['THelpform.CollapseControlHeight']
        record = native.native.segment_records[8]
        self.assertEqual(0x3EAD + 25, len(native.segments[8].data))
        self.assertEqual(record.min_allocation, record.length + 1)
        # The NE loader supplies the last zero byte of RETF 4 from the allocation tail.
        reference = native.segments[8].at(0x3EAD, 25) + b'\0'
        actual = rebuilt.segments[owner].at(entry, 26)
        fields = set(range(18, 22))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))
        target = decompile.internal_call_address_targets(rebuilt)[owner, entry + 17]
        self.assertEqual(rebuilt.segments[target[0]].at(target[1], 34), native.segments[29].at(0x17E1, 34))

    def test_house_message_expansion_preserves_body_literals_and_providers(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        reference = native.segments[9].at(0x03C5, 949)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        fields = _data_operand_bytes(instructions)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall' and len(ins.operands) == 2]
        literals = [ins for ins in instructions if ins.mnemonic == 'mov' and ins.op_str == 'di, 0x3c3']
        self.assertEqual(len(literals), 3)
        fields.update(byte for call in calls for byte in range(call.address + 1, call.address + 5))
        fields.update(byte for ins in literals
                      for byte in range(ins.address + ins.imm_offset, ins.address + ins.imm_offset + ins.imm_size))
        pattern = b''.join(b'.' if i in fields else re.escape(bytes([v])) for i, v in enumerate(reference))
        matches = [(segment, match.start()) for segment in rebuilt.segments
                   for match in re.finditer(pattern, segment.data, re.DOTALL)]
        self.assertEqual(len(matches), 1)
        segment, entry = matches[0]
        actual = segment.at(entry, len(reference))
        _assert_data_operands(instructions, actual)
        self.assertEqual(segment.at(entry - 2, 2), b'\x01 ')
        for literal in literals:
            self.assertEqual(struct.unpack_from('<H', actual, literal.address + literal.imm_offset)[0], entry - 2)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        metadata = load_metadata(ROOT)
        providers = []
        for call in calls:
            identity = native_targets.get((9, 0x03C5 + call.address))
            if identity and identity[0] <= 24:
                provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                self.assertEqual(targets[segment.index, entry + call.address], symbols[provider])
                providers.append(identity)
        self.assertEqual(providers, [(6, 0x11A0)] * 2)

    def test_build_details_body_case_table_and_direct_formatters(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['TBaumenue.DrawSelectedBuildingDetails']
        start, size = 0x16C8, 591
        reference = native.segments[3].at(start, size)
        actual = rebuilt.segments[owner].at(entry, size)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), size)
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        metadata = load_metadata(ROOT)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        formatters, tables = 0, 0
        for ins in instructions:
            if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                identity = native_targets[3, start + ins.address]
                if identity[0] <= 24:
                    provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                    self.assertEqual(targets[owner, entry + ins.address], symbols[provider])
                formatters += identity == (6, 0x11A0)
                fields.update(range(ins.address + 1, ins.address + 5))
            elif ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                self.assertEqual(ins.disp, 0x16B0)
                site = ins.address + ins.disp_offset
                self.assertEqual(struct.unpack_from('<H', actual, site)[0], entry - 24)
                fields.update(range(site, site + ins.disp_size))
                tables += 1
        self.assertEqual((formatters, tables), (3, 1))
        table = native.segments[3].at(start - 24, 24)
        actual_table = rebuilt.segments[owner].at(entry - 24, 24)
        for mode in range(12):
            target = struct.unpack_from('<H', table, mode * 2)[0]
            self.assertEqual(target - start, 0xF7 if mode == 7 else 0x26)
            self.assertEqual(struct.unpack_from('<H', actual_table, mode * 2)[0] - entry, target - start)
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_animation_renderer_body_tables_literals_and_game_providers(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['DrawSceneSprite']
        start, size = 0x3A19, 4285
        delta = entry - start
        reference = native.segments[17].at(start, size)
        actual = rebuilt.segments[owner].at(entry, size)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), size)
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        metadata = load_metadata(ROOT)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        table_sites, literal_sites, address_sites = [], [], []
        for ins in instructions:
            if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                identity = native_targets.get((17, start + ins.address))
                if identity and identity[0] <= 24:
                    provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                    self.assertEqual(targets[owner, entry + ins.address], symbols[provider])
                fields.update(range(ins.address + 1, ins.address + 5))
            elif ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                self.assertIn(ins.disp, (0x399F, 0x3A0D))
                site = ins.address + ins.disp_offset
                self.assertEqual(struct.unpack_from('<H', actual, site)[0], (ins.disp + delta) & 0xFFFF)
                fields.update(range(site, site + ins.disp_size))
                table_sites.append(ins.disp)
            elif ins.mnemonic == 'mov' and ins.op_str in ('di, 0x3a17', 'di, 0x702a'):
                site = ins.address + ins.imm_offset
                expected = entry - 2 if ins.op_str == 'di, 0x3a17' else symbols['SpriteRenderScratchStorage'][1] + 0x26
                self.assertEqual(struct.unpack_from('<H', actual, site)[0], expected)
                fields.update(range(site, site + ins.imm_size))
                (literal_sites if ins.op_str == 'di, 0x3a17' else address_sites).append(site)
        self.assertEqual(table_sites, [0x399F, 0x3A0D])
        self.assertEqual((len(literal_sites), len(address_sites)), (1, 2))
        self.assertEqual(rebuilt.segments[owner].at(entry - 2, 2), b'\x01 ')
        prefix = native.segments[17].at(0x399F, 120)
        built_prefix = rebuilt.segments[owner].at(entry - 122, 120)
        for offset in range(0, len(prefix), 2):
            target = struct.unpack_from('<H', prefix, offset)[0]
            self.assertTrue(start <= target < start + size)
            self.assertEqual(struct.unpack_from('<H', built_prefix, offset)[0], (target + delta) & 0xFFFF)
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_terrain_query_callers_preserve_complete_bodies_and_providers(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        for owner, start, size in ((17, 0x4C27, 46), (3, 0x39C2, 971)):
            with self.subTest(owner=owner, start=hex(start)):
                reference = native.segments[owner].at(start, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall' and len(ins.operands) == 2]
                fields = _data_operand_bytes(instructions)
                fields.update(byte for ins in calls for byte in range(ins.address + 1, ins.address + 5))
                pattern = b''.join(b'.' if i in fields else re.escape(bytes([v])) for i, v in enumerate(reference))
                matches = [(segment, match.start()) for segment in rebuilt.segments
                           for match in re.finditer(pattern, segment.data, re.DOTALL)]
                self.assertEqual(len(matches), 1)
                segment, entry = matches[0]
                _assert_data_operands(instructions, segment.at(entry, size))
                for call in calls:
                    identity = native_targets.get((owner, start + call.address))
                    if identity and identity[0] <= 24:
                        provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                        self.assertEqual(targets[segment.index, entry + call.address], symbols[provider])

    def test_menu_rows_preserve_body_color_view_and_formatter_providers(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['DrawMenuRows']
        reference = native.segments[16].at(0x02D9, 2320)
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall' and len(ins.operands) == 2]
        self.assertEqual(len(calls), 74)
        metadata = load_metadata(ROOT)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        formatters = []
        for call in calls:
            identity = native_targets.get((16, 0x02D9 + call.address))
            if identity and identity[0] <= 24:
                provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                self.assertEqual(targets[owner, entry + call.address], symbols[provider])
                if identity in ((6, 0x11A0), (6, 0x13DA)):
                    formatters.append(identity)
            fields.update(range(call.address + 1, call.address + 5))
        self.assertEqual(formatters, [(6, 0x11A0)] * 3 + [(6, 0x13DA)])
        self.assertEqual(sum(ins.disp == 0x337C for ins in instructions), 8)
        self.assertEqual(_rebuilt_data()[0x337C:0x3380], bytes.fromhex('09000700'))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_menu_adjustment_and_repaint_preserve_complete_bodies(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        for start, size in ((0x0235, 135), (0x0BFB, 656)):
            with self.subTest(start=hex(start)):
                reference = native.segments[16].at(start, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                fields = _data_operand_bytes(instructions)
                far_calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                self.assertFalse(any(ins.mnemonic == 'call' for ins in instructions))
                literals = [ins for ins in instructions if ins.mnemonic == 'mov' and ins.op_str == 'di, 0xbf9']
                fields.update(byte for ins in far_calls for byte in range(ins.address + 1, ins.address + 5))
                fields.update(byte for ins in literals
                              for byte in range(ins.address + ins.imm_offset, ins.address + ins.imm_offset + ins.imm_size))
                pattern = b''.join(b'.' if i in fields else re.escape(bytes([v])) for i, v in enumerate(reference))
                matches = [(segment, match.start()) for segment in rebuilt.segments
                           for match in re.finditer(pattern, segment.data, re.DOTALL)]
                self.assertEqual(len(matches), 1)
                segment, entry = matches[0]
                actual = segment.at(entry, size)
                _assert_data_operands(instructions, actual)
                for call in far_calls:
                    identity = native_targets.get((16, start + call.address))
                    if identity and identity[0] <= 24:
                        provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                        self.assertEqual(targets[segment.index, entry + call.address], symbols[provider])
                for literal in literals:
                    self.assertEqual(struct.unpack_from('<H', actual, literal.address + literal.imm_offset)[0], entry - 2)
                    self.assertEqual(segment.at(entry - 2, 2), b'\x01_')

    def test_copy_handlers_preserve_complete_bodies_and_distinct_searches(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        targets = decompile.internal_call_address_targets(rebuilt)
        for start, search in ((0x15DD, 'FindClearRegionRoadTileDistance'), (0x16BE, 'FindClearFlatWaterTileDistance')):
            with self.subTest(start=hex(start)):
                reference = native.segments[1].at(start, 225)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), len(reference))
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                self.assertEqual([call.address for call in calls], [0x69, 0x87, 0xD8])
                fields = _data_operand_bytes(instructions)
                fields.update(byte for call in calls for byte in range(call.address + 1, call.address + 5))
                pattern = b''.join(b'.' if i in fields else re.escape(bytes([v])) for i, v in enumerate(reference))
                matches = [(segment, match.start()) for segment in rebuilt.segments
                           for match in re.finditer(pattern, segment.data, re.DOTALL)
                           if targets.get((segment.index, match.start() + 0x69)) == symbols[search]]
                self.assertEqual(len(matches), 1)
                segment, entry = matches[0]
                _assert_data_operands(instructions, segment.at(entry, len(reference)))
                for call, provider in zip(calls, (search, 'TrySpawnOriginLinkedActor', 'RemoveFirstOriginLinkedActor')):
                    self.assertEqual(targets[segment.index, entry + call.address], symbols[provider])

    def test_score_calculation_bodies_use_direct_result_providers(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_targets = decompile.internal_call_address_targets(native)
        targets = decompile.internal_call_address_targets(rebuilt)
        for segment, start, size, name in ((1, 0x0C6E, 162, 'ComputeActorNetWorth'),
                                           (2, 0x0FAA, 383, 'ComputePlayerRatingScore')):
            with self.subTest(name=name):
                owner, entry = symbols[name]
                reference = native.segments[segment].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                for call in (ins for ins in instructions if ins.mnemonic == 'lcall'):
                    identity = native_targets[segment, start + call.address]
                    if identity[0] <= 24:
                        provider = metadata['MAIN', identity[0] * 0x10000 + identity[1]]['symbol']
                        self.assertEqual(targets[owner, entry + call.address], symbols[provider])
                    fields.update(range(call.address + 1, call.address + 5))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_sound_shutdown_preserves_body_and_native_import_ordinals(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['ShutdownWaveMixer']
        reference = native.segments[20].at(0x2577, 114)
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(calls), 4)
        targets = decompile.internal_call_address_targets(rebuilt)
        self.assertEqual(targets[owner, entry + calls[0].address], symbols['SetWaveOutputVolume'])
        records = {row[3]: row for row in decompile.relocation_records(rebuilt) if row[0] == owner}
        offset, header = ne_loader.read_ne_header(rebuilt.data)
        modules = ne_loader.parse_imports(rebuilt.data, offset, header)
        native_records = {row[3]: row for row in decompile.relocation_records(native) if row[0] == 20}
        native_offset, native_header = ne_loader.read_ne_header(native.data)
        native_modules = ne_loader.parse_imports(native.data, native_offset, native_header)
        for call, ordinal in zip(calls[1:], (9, 10, 11)):
            for record, names in ((records[entry + call.address + 1], modules),
                                  (native_records[0x2577 + call.address + 1], native_modules)):
                self.assertEqual(record[1:3], (3, 1))
                self.assertEqual((names[record[4] - 1].module, record[5]), ('WAVEMIX', ordinal))
        fields.update(byte for call in calls for byte in range(call.address + 1, call.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_sound_cleanup_preserves_signed_loop_and_callees(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['FinishOilSpill']
        reference = native.segments[20].at(0x0915, 213)
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
        providers = ('ScaleCoarseMapDiamondAndRedraw', 'AdjustActorBalance', 'TGeldmenuform.AddFinanceAccountValue',
                     'TGeldmenuform.RefreshFinanceTotalsIfVisible', 'RemoveActorSlot')
        self.assertEqual(len(calls), len(providers))
        targets = decompile.internal_call_address_targets(rebuilt)
        original_targets = decompile.internal_call_address_targets(native)
        for call, symbol, expected in zip(calls, providers,
                ((6, 0x185D), (15, 0x01E7), (14, 0x1419), (14, 0x2617), (17, 0x2DF2))):
            self.assertEqual(original_targets[20, 0x0915 + call.address], expected)
            self.assertEqual(targets[owner, entry + call.address], symbols[symbol])
            fields.update(range(call.address + 1, call.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_sound_slot_enqueue_body_table_and_placement_caller(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        targets = decompile.internal_call_address_targets(rebuilt)
        for segment, start, size, symbol in (
                (20, 0x02AD, 153, 'QueueBuildingSpecialEvent'),
                (15, 0x203D, 315, 'CompleteTimedPlacement'),
                (17, 0x6BAC, 174, 'RemoveConstructionSiteActorsInFootprint')):
            with self.subTest(symbol=symbol):
                owner, entry = symbols[symbol]
                reference = native.segments[segment].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                _assert_data_operands(instructions, actual)
                fields = _data_operand_bytes(instructions)
                if segment == 20:
                    jump = next(ins for ins in instructions if ins.mnemonic == 'jmp'
                                and ins.disp_size == 2)
                    position = jump.address + jump.disp_offset
                    table = int.from_bytes(actual[position:position + 2], 'little')
                    expected = struct.unpack('<12H', native.segments[segment].at(jump.disp, 24))
                    emitted = struct.unpack('<12H', rebuilt.segments[owner].at(table, 24))
                    self.assertEqual(emitted, tuple(entry + target - start for target in expected))
                    fields.update(range(position, position + 2))
                elif segment == 17:
                    calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                    self.assertEqual(len(calls), 1)
                    call = calls[0]
                    self.assertEqual(targets[owner, entry + call.address], symbols['RemoveActorSlot'])
                    fields.update(range(call.address + 1, call.address + 5))
                else:
                    direct = [ins for ins in instructions if ins.mnemonic == 'lcall']
                    providers = ('RemoveConstructionSiteActorsInFootprint', 'QueueBuildingSpecialEvent', None,
                                 'MinInt32', 'RemovePlacementNode')
                    self.assertEqual(len(direct), len(providers))
                    for call, provider in zip(direct, providers):
                        target = targets[owner, entry + call.address]
                        if provider is None:
                            # Both branches of the stock set-membership helper; no operands relocate.
                            self.assertEqual(rebuilt.segments[target[0]].at(target[1], 32),
                                             native.segments[33].at(0x1899, 32))
                        else:
                            self.assertEqual(target, symbols[provider])
                        fields.update(range(call.address + 1, call.address + 5))
                    near = next(ins for ins in instructions if ins.bytes[0] == 0xE8)
                    emitted = next(decompile.engine().disasm(
                        actual[near.address:near.address + near.size], entry + near.address))
                    # Private routines have no public map symbol; compare the complete body.
                    private = native.segments[15].at(0x1DE9, 596)
                    compiled = rebuilt.segments[owner].at(emitted.operands[0].imm, len(private))
                    private_instructions = list(decompile.engine().disasm(private, 0))
                    self.assertEqual(sum(ins.size for ins in private_instructions), len(private))
                    _assert_data_operands(private_instructions, compiled)
                    private_fields = _data_operand_bytes(private_instructions)
                    for ins in private_instructions:
                        if ins.mnemonic in ('call', 'lcall'):
                            private_fields.update(range(ins.address + 1, ins.address + ins.size))
                    self.assertEqual(bytes(v for i, v in enumerate(compiled) if i not in private_fields),
                                     bytes(v for i, v in enumerate(private) if i not in private_fields))
                    fields.update(range(near.address + 1, near.address + near.size))
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))

    def test_sound_release_uses_native_allocator(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        owner, entry = _linked_symbols()[0]['FreeSabotageBuffer']
        reference = native.segments[20].at(0x0FEC, 20)
        actual = rebuilt.segments[owner].at(entry, len(reference))
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(reference))
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(calls), 1)
        call = calls[0]
        self.assertEqual(decompile.internal_call_address_targets(native)[20, 0x0FEC + call.address],
                         (33, 0x019C))
        target_segment, target_offset = decompile.internal_call_address_targets(rebuilt)[
            owner, entry + call.address]
        fields.update(range(call.address + 1, call.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))
        # Complete RTL entry wrapper, including its out-of-line failure branch.
        expected = native.segments[33].at(0x019C, 32)
        emitted = rebuilt.segments[target_segment].at(target_offset, 32)
        branches = {byte for ins in decompile.engine().disasm(expected, 0)
                    if ins.mnemonic in ('call', 'jmp')
                    for byte in range(ins.address + 1, ins.address + ins.size)}
        self.assertEqual(bytes(v for i, v in enumerate(emitted) if i not in branches),
                         bytes(v for i, v in enumerate(expected) if i not in branches))

    def test_play_sound_complete_body_and_record_flags(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        number, start = _linked_symbols()[0]['PlaySoundEffect']
        expected = native.segments[20].at(0x30B6, 0x3145 - 0x30B6)
        actual = rebuilt.segments[number].at(start, len(expected))
        instructions = list(decompile.engine().disasm(expected, 0))
        self.assertEqual(sum(ins.size for ins in instructions), len(expected))
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
        self.assertEqual(len(calls), 1)
        call = calls[0]
        records = {row[3]: row for row in decompile.relocation_records(rebuilt) if row[0] == number}
        imported = records[start + call.address + 1]
        self.assertEqual(imported[1:3], (3, 1))
        ne_offset, header = ne_loader.read_ne_header(rebuilt.data)
        modules = ne_loader.parse_imports(rebuilt.data, ne_offset, header)
        self.assertEqual((modules[imported[4] - 1].module, imported[5]), ('WAVEMIX', 7))
        fields.update(range(call.address + 1, call.address + 5))
        self.assertEqual(bytes(value for at, value in enumerate(actual) if at not in fields),
                         bytes(value for at, value in enumerate(expected) if at not in fields))

    def test_compass_drag_preserves_signed_bounds_and_setters(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        matches = [(section, offset) for section in rebuilt.segments
                   for name, offset in decompile.published_methods(section, 'TKompassform')
                   if name == 'BildMouseMove']
        self.assertEqual(len(matches), 1)
        section, start = matches[0]
        reference = native.segments[7].at(0x346F, 141)
        actual = section.at(start, 141)
        addresses = set()
        for ins in decompile.engine().disasm(reference, 0):
            if ins.mnemonic == 'lcall':
                addresses.update(range(ins.address + 1, ins.address + ins.size))
            if ins.disp in (0x54FC, 0x54FE):
                addresses.update(range(ins.address + ins.disp_offset,
                                       ins.address + ins.disp_offset + ins.disp_size))
        self.assertEqual(bytes(v for at, v in enumerate(reference) if at not in addresses),
                         bytes(v for at, v in enumerate(actual) if at not in addresses))
        calls = [ins for ins in decompile.engine().disasm(actual, start) if ins.mnemonic == 'lcall']
        targets = decompile.internal_call_address_targets(rebuilt)
        for index, segment, offset, size in (
            (1, 6, 0x0F19, 58), (2, 6, 0x0F53, 58), (3, 29, 0x177B, 34),
            (4, 6, 0x0F19, 58), (5, 6, 0x0F53, 58), (6, 29, 0x179D, 34),
        ):
            target_segment, target_offset = targets[section.index, calls[index].address]
            left = native.segments[segment].at(offset, size)
            right = rebuilt.segments[target_segment].at(target_offset, size)
            operands = {at for ins in decompile.engine().disasm(left, 0)
                        if ins.mnemonic in ('call', 'lcall')
                        for at in range(ins.address + 1, ins.address + ins.size)}
            self.assertEqual(bytes(v for at, v in enumerate(left) if at not in operands),
                             bytes(v for at, v in enumerate(right) if at not in operands))

    def test_mouse_callbacks_preserve_near_vmt_dispatch(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        for form, method, offset, size, providers in (
            ('TKompassform', 'BildMouseUp', 0x34FC, 91, ((0x22C6, 19), (0x17E1, 34))),
            ('TKompassform', 'BildMouseDown', 0x3329, 326,
             ((None, None),) * 4 + ((0x22C6, 19), (None, None), (0x17E1, 34))),
            ('TLadenForm', 'BildMouseUp', 0x3EF5, 166, ((0x22C6, 19),)),
            ('TLadenForm', 'BildMouseDown', 0x3E24, 209, ((0x22C6, 19),)),
        ):
            matches = [(section, entry) for section in rebuilt.segments
                       for name, entry in decompile.published_methods(section, form)
                       if name == method]
            self.assertEqual(len(matches), 1, form)
            section, start = matches[0]
            reference = native.segments[7].at(offset, size)
            actual = section.at(start, size)
            instructions = list(decompile.engine().disasm(reference, 0))
            direct = [ins for ins in instructions if ins.bytes[0] == 0x9A]
            self.assertEqual(len(direct), len(providers))
            addresses = {at for ins in direct for at in range(ins.address + 1, ins.address + ins.size)}
            self.assertEqual(bytes(v for at, v in enumerate(reference) if at not in addresses),
                             bytes(v for at, v in enumerate(actual) if at not in addresses))
            # Keep the indirect call's DS addressing, VMT word load and slot bytes unmasked.
            targets = decompile.internal_call_address_targets(rebuilt)
            if form == 'TKompassform' and method == 'BildMouseDown':
                button_targets = {targets[section.index, start + call.address] for call in direct[:4]}
                self.assertEqual(button_targets, {_linked_symbols()[0]['UIBASE.TBitmapToggle.SelectAtPoint']})
            for call, (offset, size) in zip(direct, providers):
                if offset is None:
                    continue
                segment, entry = targets[section.index, start + call.address]
                left = native.segments[29].at(offset, size)
                right = rebuilt.segments[segment].at(entry, size)
                operands = {at for ins in decompile.engine().disasm(left, 0)
                            if ins.bytes[0] == 0x9A
                            for at in range(ins.address + 1, ins.address + ins.size)}
                self.assertEqual(bytes(v for at, v in enumerate(left) if at not in operands),
                                 bytes(v for at, v in enumerate(right) if at not in operands))


        symbols, _ = _linked_symbols()
        owner, entry = symbols['LADEN.TLoaderMapList.HandlePointerEvent']
        self.assertEqual(rebuilt.segments[owner].at(entry + 48, 3), b'\xca\x0e\x00')
        self.assertEqual(native.segments[7].at(0x36A2 + 48, 3), b'\xca\x0e\x00')

    def test_infobox_mouse_callbacks_preserve_native_bodies_and_refresh(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        for method, expected_start, size, renderer_offset, renderer_size, table_uses in (
            ('InfoimageMouseDown', 0x2742, 114, 0x0A44, 186, 2),
            ('InfoimageMouseUp', 0x27B4, 151, 0x098D, 183, 3),
        ):
            with self.subTest(method=method):
                original_start = dict(decompile.published_methods(native.segments[7], 'TInfobox2'))[method]
                self.assertEqual(original_start, expected_start)
                matches = [(section, offset) for section in rebuilt.segments
                           for name, offset in decompile.published_methods(section, 'TInfobox2')
                           if name == method]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                reference = native.segments[7].at(original_start, size)
                actual = section.at(start, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                addresses = {byte for ins in instructions if ins.mnemonic in ('call', 'lcall')
                             for byte in range(ins.address + 1, ins.address + ins.size)}
                table_addresses = []
                for ins in instructions:
                    if ins.disp == 0x65EC:
                        self.assertEqual(ins.disp_size, 2)
                        operand = ins.address + ins.disp_offset
                        addresses.update(range(operand, operand + 2))
                        table_addresses.append(actual[operand:operand + 2])
                self.assertEqual(len(table_addresses), table_uses)
                self.assertEqual(len(set(table_addresses)), 1)
                self.assertEqual(bytes(value for byte, value in enumerate(reference) if byte not in addresses),
                                 bytes(value for byte, value in enumerate(actual) if byte not in addresses))
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                targets = decompile.internal_call_address_targets(rebuilt)
                drawing = targets[section.index, start + calls[0].address]
                drawing_reference = native.segments[7].at(renderer_offset, renderer_size)
                drawing_actual = rebuilt.segments[drawing[0]].at(drawing[1], renderer_size)
                drawing_addresses = set()
                for ins in decompile.engine().disasm(drawing_reference, 0):
                    if ins.mnemonic == 'lcall':
                        drawing_addresses.update(range(ins.address + 1, ins.address + ins.size))
                    if ins.disp == 0x65EC:
                        operand = ins.address + ins.disp_offset
                        drawing_addresses.update(range(operand, operand + 2))
                        self.assertEqual(drawing_actual[operand:operand + 2], table_addresses[0])
                self.assertEqual(bytes(value for byte, value in enumerate(drawing_reference) if byte not in drawing_addresses),
                                 bytes(value for byte, value in enumerate(drawing_actual) if byte not in drawing_addresses))
                refresh = calls[1]
                destination = targets[section.index, start + refresh.address]
                self.assertEqual(rebuilt.segments[destination[0]].at(destination[1], 19),
                                 native.segments[29].at(0x22C6, 19))

    def test_finance_mouse_handlers_preserve_native_bytes(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        for name, offset, size in (('BildimageMouseDown', 0x0300, 465),
                                   ('UeberschriftImageMouseUp', 0x096D, 138),
                                   ('MenuImageMouseUp', 0x0ADD, 153),
                                   ('UeberschriftImageMouseMove', 0x08E0, 141),
                                   ('UeberschriftImageMouseDown', 0x0820, 192),
                                   ('MenuImageMouseDown', 0x09F7, 222),
                                   ('FormKeyDown', 0x39BF, 360)):
            with self.subTest(method=name):
                matches = [(section, address) for section in rebuilt.segments
                           for method, address in decompile.published_methods(section, 'TGeldmenuform')
                           if method == name]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                reference = native.segments[14].at(offset, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(i.size for i in instructions), size)
                calls = [i for i in instructions if i.mnemonic == 'lcall' and i.bytes[0] == 0x9A]
                excluded = {b for i in calls for b in range(i.address + 1, i.address + 5)}
                actual = section.at(start, size)
                for i in instructions:
                    if i.disp in (0x6F04, 0x54FC, 0x54FE) and i.disp_size == 2:
                        pos = i.address + i.disp_offset
                        excluded.update((pos, pos + 1))
                if offset in (0x09F7, 0x39BF):
                    from rebrew.formats import ne_loader
                    _, header = ne_loader.read_ne_header(rebuilt.data)
                    data = rebuilt.segments[header.autodata_segment - 1].data
                    if offset == 0x09F7:
                        tables = {0x3235: (9, bytes.fromhex('000102030405'))}
                    else:
                        tables = {0x3232: (0, bytes.fromhex('050001020304')),
                                  0x3238: (0, bytes.fromhex('010203040500'))}
                    seen = {}
                    for i in instructions:
                        if i.disp in tables and i.disp_size == 2:
                            pos = i.address + i.disp_offset
                            address = int.from_bytes(actual[pos:pos + 2], 'little')
                            if i.disp in seen:
                                self.assertEqual(address, seen[i.disp])
                            seen[i.disp] = address
                            bias, expected = tables[i.disp]
                            self.assertEqual(data[address + bias:address + bias + 6], expected)
                            excluded.update((pos, pos + 1))
                        if offset == 0x39BF and i.disp == 0x6532 and i.disp_size == 2:
                            excluded.update((i.address + i.disp_offset, i.address + i.disp_offset + 1))
                    self.assertEqual(set(seen), set(tables))
                self.assertEqual([(i, b) for i, b in enumerate(reference) if i not in excluded],
                                 [(i, b) for i, b in enumerate(actual) if i not in excluded])
                records = {r[3]: r for r in decompile.relocation_records(rebuilt)
                           if r[0] == section.index}
                for i in calls:
                    target = int.from_bytes(i.bytes[1:3], 'little')
                    if target in (0x22C6, 0x17E1, 0x177B, 0x179D):
                        row = records[start + i.address + 1]
                        extent = 19 if target == 0x22C6 else 34
                        expected = native.segments[29].at(target, extent)
                        built = rebuilt.segments[row[4] - 1].at(row[5], extent)
                        self.assertEqual(built, expected)
                if offset in (0x08E0, 0x0820):
                    from rebrew.formats import ne_loader
                    ne_offset, header = ne_loader.read_ne_header(rebuilt.data)
                    modules = ne_loader.parse_imports(rebuilt.data, ne_offset, header)
                    imported = records[start + (27 if offset == 0x08E0 else 109)]
                    self.assertEqual(imported[1:3], (3, 1))
                    self.assertEqual((modules[imported[4] - 1].module, imported[5]), ('USER', 17))
                if offset == 0x0820:
                    row = records[start + 45]
                    pressed = rebuilt.segments[row[4] - 1].at(row[5], 461)
                    expected = native.segments[14].at(0x1178, 461)
                    code = list(decompile.engine().disasm(expected, 0))
                    excluded = {b for i in code if i.mnemonic == 'lcall'
                                for b in range(i.address + 1, i.address + i.size)}
                    for i in code:
                        if i.disp == 0x54BC and i.disp_size == 2:
                            excluded.update((i.address + i.disp_offset, i.address + i.disp_offset + 1))
                    self.assertEqual([(i, b) for i, b in enumerate(expected) if i not in excluded],
                                     [(i, b) for i, b in enumerate(pressed) if i not in excluded])

    def test_finance_selection_preserves_native_painting(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        methods = [(section, address) for section in rebuilt.segments
                   for method, address in decompile.published_methods(section, 'TGeldmenuform')
                   if method == 'FormKeyDown']
        self.assertEqual(len(methods), 1)
        section, start = methods[0]
        targets = decompile.internal_call_address_targets(rebuilt)
        mode_seg, mode_off = targets[section.index, start + 92]
        mode_code = list(decompile.engine().disasm(rebuilt.segments[mode_seg].at(mode_off, 35), mode_off))
        calls = [i for i in mode_code if i.mnemonic == 'lcall']
        self.assertEqual(len(calls), 2)
        seg, off = targets[mode_seg, calls[-1].address]
        actual = rebuilt.segments[seg].at(off, 366)
        expected = native.segments[14].at(0x1F79, 366)
        code = list(decompile.engine().disasm(expected, 0))
        excluded = {b for i in code if i.mnemonic == 'lcall' and i.bytes[0] == 0x9A
                    for b in range(i.address + 1, i.address + 5)}
        _, header = ne_loader.read_ne_header(rebuilt.data)
        data = rebuilt.segments[header.autodata_segment - 1].data
        lookup = [i for i in code if i.disp == 0x3244 and i.disp_size == 2]
        self.assertEqual(len(lookup), 1)
        pos = lookup[0].address + lookup[0].disp_offset
        address = int.from_bytes(actual[pos:pos + 2], 'little')
        self.assertEqual(data[address:address + 6], bytes(range(9, 15)))
        excluded.update((pos, pos + 1))
        self.assertEqual([(i, b) for i, b in enumerate(expected) if i not in excluded],
                         [(i, b) for i, b in enumerate(actual) if i not in excluded])

    def test_long_formatter_preserves_native_string_result(self) -> None:
        import decompile
        body = list(decompile.engine().disasm(_image().segments[6].at(0x11A0, 570), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0x406, 0'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '4'))
        self.assertEqual(sum(i.op_str == 'di, ptr [bp + 0xa]' for i in body), 4)
        source = (ROOT / 'src/main/GFX.PAS').read_text()
        interface, implementation = source.split('\nimplementation\n', 1)
        signature = 'function FormatScaledInteger(Value: LongInt): string;'
        self.assertIn(signature, interface)
        self.assertEqual(implementation.count(signature), 1)
        self.assertNotIn(signature + '\nbegin\nend;', implementation)

    def test_event_preview_reads_complete_logical_sets(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        _, header = ne_loader.read_ne_header(rebuilt.data)
        data = rebuilt.segments[header.autodata_segment - 1].data
        # These set views cross adjacent generated DATAVAL chunks.
        for base, size, offset in ((0x134A, 64, 14), (0x138A, 142, 110)):
            backing = native.segments[34].at(base, size)
            self.assertEqual(data.count(backing), 1)
            start = data.index(backing)
            self.assertEqual(data[start + offset:start + offset + 32],
                             native.segments[34].at(base + offset, 32))

    def test_worker_events_read_complete_logical_tables(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        _, header = ne_loader.read_ne_header(rebuilt.data)
        data = rebuilt.segments[header.autodata_segment - 1].data
        # The frame view's unused prefix contains menu VMTs. Check the entire
        # shared pool outside relocated slots, plus all 64 sprite and 128 motion bytes.
        self.assertEqual(_game_pool_base(data), 0x40)
        for base, size in ((0x33F0, 192), (0x3600, 512), (0xA4, 94)):
            backing = native.segments[34].at(base, size)
            self.assertEqual(data.count(backing), 1, hex(base))
            self.assertEqual(data[base:base + size], backing)
        body = list(decompile.engine().disasm(native.segments[18].at(0x2CE5, 9498), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0xa, 0'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '2'))
        source = (ROOT / 'src/main/EREIGN.PAS').read_text()
        self.assertIn('GridSizeCheck = 1 div Ord(SizeOf(MAP.TTileByteGrid) = 63001);', source)
        self.assertIn('MAP.PrimaryActorTileStateMap^[', source)

    def test_event_spawn_preserves_native_packed_coordinate(self) -> None:
        import decompile
        body = list(decompile.engine().disasm(_image().segments[18].at(0x1A25, 2358), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0x12, 0'))
        self.assertEqual([(i.mnemonic, i.op_str) for i in body[1:5]],
                         [('mov', 'ax, word ptr [bp + 6]'),
                          ('mov', 'dx, word ptr [bp + 8]'),
                          ('mov', 'word ptr [bp - 8], ax'),
                          ('mov', 'word ptr [bp - 6], dx')])
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '4'))
        source = (ROOT / 'src/main/EREIGN.PAS').read_text()
        self.assertIn('procedure SpawnActorsForTileKind(Coord: LongInt);', source.split('\nimplementation\n', 1)[0])

    def test_event_site_check_preserves_native_near_abi(self) -> None:
        import decompile
        body = list(decompile.engine().disasm(_image().segments[18].at(0x2C1F, 198), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0xc, 0'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('ret', '2'))
        self.assertEqual((body[-3].mnemonic, body[-3].op_str), ('mov', 'al, byte ptr [bp - 1]'))
        source = (ROOT / 'src/main/EREIGN.PAS').read_text()
        interface, implementation = source.split('\nimplementation\n', 1)
        self.assertNotIn('MatchesActorEventSite', interface)
        signature = 'function MatchesActorEventSite(ActorIndex: Word): Boolean;'
        self.assertEqual(implementation.count(signature), 1)
        pos = implementation.index(signature)
        directive = implementation.rfind('{$F', 0, pos)
        self.assertEqual(implementation[directive:directive + 5], '{$F-}')

    def test_name_lookup_preserves_native_string_result(self) -> None:
        import decompile
        native = _image()
        body = list(decompile.engine().disasm(native.segments[6].at(0x0465, 92), 0))
        self.assertEqual((body[2].mnemonic, body[2].op_str), ('cmp', 'byte ptr [bp + 6], 2'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '2'))
        self.assertEqual(sum(i.op_str == 'di, ptr [bp + 8]' for i in body), 2)
        source = (ROOT / 'src/main/GFX.PAS').read_text()
        self.assertIn('function GetMappedCategoryName(ClassID: Byte): string;', source.split('\nimplementation\n', 1)[0])
        self.assertNotIn('procedure GetMappedCategoryName', source)

    def test_bitmap_handle_cache_preserves_native_far_return(self) -> None:
        import decompile
        native = _image()
        function = next(f for f in decompile.discover(native.segments[6], [])
                        if f.offset == 0x1418)
        tail = decompile.procedure_body(native.segments[6], function)[-1]
        self.assertEqual((tail.mnemonic, tail.op_str), ('retf', ''))
        interface = (ROOT / 'src/main/GFX.PAS').read_text().split('\nimplementation\n', 1)[0]
        self.assertIn('procedure CacheBitmapCanvasHandles;', interface)

    def test_calendar_constructor_matches_native_protocol(self) -> None:
        import decompile
        import gen_rebrew_functions
        from rebrew.metadata.functions import load_metadata
        native = _image()
        function = next(f for f in decompile.discover(native.segments[6], [])
                        if f.offset == 0xD)
        instructions = decompile.procedure_body(native.segments[6], function)
        self.assertEqual((instructions[1].mnemonic, instructions[1].op_str), ('mov', 'di, 8'))
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '6'))
        symbol = 'TCalendarState.Initialize'
        self.assertEqual(load_metadata(ROOT)[('MAIN', 0x6000D)]['symbol'], symbol)
        generated = next(row for row in gen_rebrew_functions.rows() if row['va'] == 0x6000D)
        self.assertEqual(generated['identity']['name'], symbol)
        self.assertEqual(generated['identity']['symbol'], symbol)
        source = (ROOT / 'src/main/GFX.PAS').read_text()
        interface, implementation = source.split('\nimplementation\n', 1)
        self.assertNotRegex(interface, r'(?m)^\s*procedure Initialize\s*(?:\(|;)')
        self.assertRegex(interface, r'TCalendarState = object\s+MonthNames: PMonthNameTable;')
        self.assertEqual(implementation.count('constructor ' + symbol + ';'), 1)

    def test_credit_mouse_dispatch_preserves_native_slots(self) -> None:
        import decompile
        native, rebuilt = _image(), _credit_image()
        for method, offset in (('BildMouseDown', 0x3EC4), ('BildMouseUp', 0x3F22)):
            with self.subTest(method=method):
                matches = [(section, address) for section in rebuilt.segments
                           for name, address in decompile.published_methods(section, 'TCreditform')
                           if name == method]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                reference = native.segments[6].at(offset, 94)
                instructions = list(decompile.engine().disasm(reference, 0))
                direct = [ins for ins in instructions if ins.mnemonic == 'lcall'
                          and ins.bytes[0] == 0x9A]
                self.assertEqual(len(direct), 1)
                excluded = {byte for ins in direct
                            for byte in range(ins.address + 1, ins.address + 5)}
                actual = section.at(start, len(reference))
                self.assertEqual([(i, b) for i, b in enumerate(reference) if i not in excluded],
                                 [(i, b) for i, b in enumerate(actual) if i not in excluded])
                records = {row[3]: row for row in decompile.relocation_records(rebuilt)
                           if row[0] == section.index}
                call = records[start + direct[0].address + 1]
                self.assertEqual(call[1:3], (3, 0))
                self.assertEqual(rebuilt.segments[call[4] - 1].at(call[5], 19),
                                 native.segments[29].at(0x22C6, 19))

    def test_grouped_formatter_matches_bound_string_protocol(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native = _image()
        metadata = load_metadata(ROOT)
        source = (ROOT / 'src/main/GFX.PAS').read_text().split('\nimplementation\n', 1)[1]
        functions = {f.offset: f for f in decompile.discover(native.segments[6], [])}
        for offset, return_kind, result_slot in ((0x108B, 'ret', '8'), (0xFDD, 'retf', '0xa')):
            with self.subTest(offset=hex(offset)):
                body = decompile.procedure_body(native.segments[6], functions[offset])
                self.assertEqual((body[-1].mnemonic, body[-1].op_str), (return_kind, '4'))
                self.assertTrue(any(i.mnemonic == 'les' and i.op_str == f'di, ptr [bp + {result_slot}]'
                                    for i in body))
                symbol = metadata[('MAIN', 0x60000 + offset)]['symbol']
                definitions = re.findall(r'(?m)^(procedure|function) (' + re.escape(symbol) + r')\b', source)
                self.assertEqual(definitions, [('function', symbol)])
                header = re.search(r'(?mi)^function ' + re.escape(symbol)
                                   + r'\(([^)]*)\):\s*String;', source)
                self.assertIsNotNone(header)
                self.assertRegex(header[1], r'(?i)^\w+:\s*String$')

    def test_screen_setup_wrapper_preserves_native_near_return(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native = _image()
        functions = {f.offset: f for f in decompile.discover(native.segments[6], [])}
        metadata = load_metadata(ROOT)
        for offset in (0x108B, 0x1AE9, 0x2972, 0x2BDC, 0x2C5F, 0x2CEB, 0x2D80, 0x2E48, 0x2E89, 0x307A, 0x36E5):
            with self.subTest(offset=hex(offset)):
                tail = decompile.procedure_body(native.segments[6], functions[offset])[-1]
                self.assertEqual((tail.mnemonic, tail.op_str), ('ret', {0x108B: '4', 0x1AE9: '0xe'}.get(offset, '')))
                row = metadata[('MAIN', 0x60000 + offset)]
                source = (ROOT / row['file']).read_text()
                interface, implementation = source.split('\nimplementation\n', 1)
                symbol = row['symbol']
                declaration = r'(?mi)^(?:procedure|function) ' + re.escape(symbol) + r'\b'
                self.assertNotRegex(interface, declaration)
                definition = re.search(declaration, implementation)
                self.assertIsNotNone(definition)
                directive = implementation.rfind('{$F', 0, definition.start())
                self.assertEqual(implementation[directive:directive + 5], '{$F-}')

    def test_dateimenue_edit_key_preserves_non_operand_bytes(self) -> None:
        import decompile
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        reference = native.segments[8].at(0x0CD3, 60)
        matches = [(section, offset) for section in rebuilt.segments
                   for method, offset in decompile.published_methods(section, 'TDateimenue')
                   if method == 'EditierfensterKeyDown']
        self.assertEqual(len(matches), 1)
        section, offset = matches[0]
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 60)
        excluded = {byte for ins in instructions if ins.mnemonic == 'lcall'
                    for byte in range(ins.address + 1, ins.address + ins.size)}
        for ins in instructions:
            if ins.disp == 0x6608:
                self.assertEqual(ins.disp_size, 2)
                excluded.update(range(ins.address + ins.disp_offset,
                                      ins.address + ins.disp_offset + 2))
        self.assertEqual(len(excluded), 12)
        actual = section.at(offset, 60)
        self.assertEqual([(i, b) for i, b in enumerate(reference) if i not in excluded],
                         [(i, b) for i, b in enumerate(actual) if i not in excluded])

    def test_track_selection_keeps_deselection_media_order_and_name_extent(self) -> None:
        body = next(b for d, b in _segment_routines(12) if d.startswith('procedure SelectMusicTrack('))
        choices = re.findall(r'if TrackNumber <> ([1-7]) then Track([1-7])SelectionToggle\.ClearSelection\(bild\);', body)
        self.assertEqual(choices, [(str(i), str(i)) for i in range(1, 8)])
        self.assertIn('TrackFileNames: array[0..6] of string[12];', (ROOT / 'src/main/SCHLUSS.PAS').read_text())
        self.assertIn('Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;', body)
        self.assertIn('Playlist.TrackFileNames[TrackNumber - 1];', body)
        self.assertTrue(body.endswith('  else\n    Selected := 0;\nend;'))
        operations = ['Music^.Player.Stop;', 'Music^.Player.Eject;', 'Music^.Player.Close;',
                      'SelectedTrack := TrackNumber - 1;', 'Music^.Player.FileName :=',
                      'Music^.Player.Open;', 'Music^.Player.Play;']
        self.assertEqual([body.index(x) for x in operations], sorted(body.index(x) for x in operations))
        original = _image().data_segment().data
        table = original[0x31D6:0x3231]
        self.assertEqual(len(table), 7 * 13)
        self.assertTrue(all(table[i * 13] <= 12 for i in range(7)))
        self.assertEqual(_rebuilt_data().count(original[0x3000:0x3231]), 1)
        self.assertTrue(all(len(line) <= 126 for line in body.splitlines()))

    def test_house_map_writer_keeps_header_extents_and_file_order(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure SaveTerrainMapToFile('))
        self.assertIn('TMonitorMapHeader = packed array[0..255] of Byte;', body)
        self.assertIn('Headers: TMonitorMapHeaders absolute SCHLUSS.Data2E00;', body)
        self.assertEqual(0x2E00 + 0x1D6, 0x2FD6)
        self.assertEqual(0x2FD6 + 256, 0x30D6)
        operations = ['Assign(StateFile, FileName);', 'Rewrite(StateFile, 1);',
                      'BlockWrite(StateFile, Headers.BeforeMap, SizeOf(TMonitorMapHeader));',
                      'STATEIO.WriteTerrainSnapshot(StateFile);',
                      'BlockWrite(StateFile, Headers.AfterMap, SizeOf(TMonitorMapHeader));', 'Close(StateFile);']
        self.assertEqual([body.index(x) for x in operations], sorted(body.index(x) for x in operations))
        self.assertIn('{$I-}', body)
        original = _image().data_segment().data
        built = _rebuilt_data()
        span = original[0x2E00:0x31D6]
        self.assertEqual(built.count(span), 1, 'complete header span must survive DATAVAL chunk seams')


    def test_house_queue_insert_keeps_shift_fields_and_category_gates(self) -> None:
        import decompile
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure QueueNewsMessage('))
        self.assertIn('(Queue^[SlotIndex].Stamp = -1) or (SlotIndex = LastNewsQueueIndex)',
                      ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('for ShiftIndex := 0 to LastNewsQueueIndex - 1 do', body)
        self.assertIn('Queue^[ShiftIndex].DateText := Queue^[ShiftIndex + 1].DateText;', ' '.join(body.split()).replace('] .', '].'))
        for field in ('Stamp', 'FirstNameIndex', 'SecondNameIndex', 'FirstAmount', 'SecondAmount',
                      'TemplateCode', 'Kind', 'EventPoint', 'PreviousViewportOrigin'):
            self.assertIn(f'Queue^[ShiftIndex].{field} := Queue^[ShiftIndex + 1].{field};', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('Integer(MessageKind * 3) + LongInt(Random(3))', ' '.join(body.split()).replace('] .', '].'))
        self.assertTrue(all(len(line) <= 126 for line in body.splitlines()))
        self.assertNotIn('TGetter9', body)
        self.assertIn('GFX.PCalendarState(MAP.GameCalendar)^.FormatDate', body)
        self.assertEqual(body.count('if CenterOnEvent then'), 4)
        self.assertEqual(body.count(".Sound <> 'kein'"), 5)
        self.assertEqual(body.count('TV.MediaPlayer2.Open;'), 5)
        self.assertEqual(body.count('MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;'), 5)
        self.assertEqual(628 + 3 * 145 + 1, 1064)
        self.assertNotIn('TMonitorCategories', body)
        self.assertIn('case KOMPASS.NewsCategoryByMessageKind[MessageKind] of', body)
        self.assertNotIn('Pad1984:', body)
        original = _image().data_segment().data
        table = original[0x199E:0x1A52]
        self.assertEqual(len(table), 90 * 2)
        self.assertNotEqual(table, original[0x18D0:0x1984])
        self.assertEqual(0x1984 + 26, 0x199E)
        self.assertEqual(_rebuilt_data().count(table), 1)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['MONITOR.QueueNewsMessage']
        rebuilt = decompile.Image(REBUILT)
        function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        actual = decompile.procedure_body(rebuilt.segments[owner], function)
        function = next(f for f in decompile.discover(_image().segments[9]) if f.offset == 0x0A54)
        native = decompile.procedure_body(_image().segments[9], function)
        expected = [bytes(ins.bytes) for ins in native if ins.disp == 0x199E]
        self.assertEqual(len(expected), 1)
        self.assertEqual([bytes(ins.bytes) for ins in actual if ins.disp == 0x199E], expected)


    def test_house_media_timer_preserves_deadlines_and_video_sound_fields(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d == 'procedure UpdateNewsMonitorPlayback;')
        self.assertIn('  MediaNames: PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;', (ROOT / 'src/main/MONITOR.PAS').read_text())
        self.assertIn('  TSharedMonitorMediaName = packed record Image, Video, Sound: string[12]; end;\n'
                      '  TSharedMonitorMediaNames = array[0..89] of TSharedMonitorMediaName;\n',
                      (ROOT / 'src/main/MONITOR.PAS').read_text())
        self.assertIn('WinProcs.GetTickCount - MAP.NewsPlaybackStartTick >= 3000', body)
        self.assertIn('WinProcs.GetTickCount - MAP.NewsPlaybackStartTick >= 6000', body)
        self.assertEqual(body.count(".Video <> 'kein'"), 2)
        self.assertEqual(body.count(".Sound <> 'kein'"), 1)
        self.assertEqual(body.count('WinProcs.BitBlt('), 9)
        self.assertEqual(body.count('PlayMonitorVideo(MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Video);'), 2)
        self.assertEqual(
            ' '.join(body.split()).count(
                '(Playback.Phase <> NewsPlaybackVideoStopped) and (Playback.Phase <> NewsPlaybackManualBrowse) and (MAP.NewsVideoPlaying = 1)'
            ),
            2,
        )
        self.assertEqual(body.count('(TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and (MAP.NewsVideoPlaying = 1)'), 2)

    def test_house_video_start_restores_timer_and_enabled_state(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure PlayMonitorVideo('))
        self.assertIn('if TV.Visible then', body)
        self.assertLess(body.index('SavedTimerEnabled := Main.AnimationsTimer.Enabled;'), body.index('Main.AnimationsTimer.Enabled := False;'))
        self.assertLess(body.index('Main.SetFocus;'), body.index('Main.Enabled := SavedMainEnabled;'))
        self.assertEqual(body.count('Application.ProcessMessages;'), 2)
        self.assertIn('MAP.MovieDirectoryView.Directory + FileName', body)
        self.assertLess(body.index('TV.MediaPlayer1.Open;'), body.index('TV.MediaPlayer1.Play;'))
        self.assertTrue(body.endswith('    Main.AnimationsTimer.Enabled := SavedTimerEnabled;\n  end;\nend;'))

    def test_house_queue_open_preserves_footprint_and_window_gate(self) -> None:
        body = _german(next(b for d, b in _segment_routines(9) if d.startswith('procedure ShowNewsEntry(')))
        self.assertIn('if MAP.NewsQueueEmptyFlag = 0 then', body)
        self.assertIn('GFX.NormalizeMapPoint(Queue^[NewsIndex].EventPoint, Base);', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[StructureKind].Width - 1', body)
        self.assertIn('GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[StructureKind].Height - 1',
                      ' '.join(body.split()).replace('^[ ', '^['))
        self.assertIn('ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@FootprintTile)^, MAP.LongTileHighlightActorKind);', body)
        self.assertLess(body.index('TV.Show;'), body.index('MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;'))
        self.assertTrue(' '.join(body.split()).endswith('else DeactivateModeButton(ModeButtonNewsMonitor); end;'))

    def test_house_button_release_keeps_signed_bounds_and_post_close_recheck(self) -> None:
        body = _german(next(b for d, b in _segment_routines(9) if d.startswith('procedure HandleMonitorImageMouseUp(')))
        self.assertEqual(
            re.findall(r'if IsMonitorControlHit\(X, Y, (\w+)\)', body),
            ['MonitorRegionPreviousNews', 'MonitorRegionNextNews', 'MonitorRegionJumpToEvent', 'MonitorRegionCloseButton'],
        )
        self.assertEqual(body.count('(MAP.NewsMonitorInputReady = 0)'), 4)
        self.assertEqual(body.count('PlaySoundEffect(SoundButtonLow);'), 5)
        self.assertIn('Integer(MAP.SelectedNewsIndex) > 0', body)
        self.assertIn('Integer(MAP.SelectedNewsIndex) < Integer(MAP.LatestNewsSlotIndex)', body)
        self.assertIn('Queue^[MAP.SelectedNewsIndex].PreviousViewportX, Queue^[MAP.SelectedNewsIndex].PreviousViewportY', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('MAP.NewsMonitorInputReady := 1;\n  if MAP.NewsMonitorCloseRequested = 1 then\n    CloseNewsMonitor;\n  if MAP.NewsMonitorCloseRequested = 0 then', body)

    def test_house_button_press_keeps_independent_regions_and_sprite_columns(self) -> None:
        body = _german(next(b for d, b in _segment_routines(9) if d.startswith('procedure HandleMonitorImageMouseDown(')))
        self.assertEqual(
            re.findall(r'if IsMonitorControlHit\(X, Y, (\w+)\)', body),
            ['MonitorRegionPreviousNews', 'MonitorRegionNextNews', 'MonitorRegionJumpToEvent', 'MonitorRegionCloseButton'],
        )
        self.assertEqual(body.count('(MAP.NewsMonitorInputReady = 1)'), 4)
        self.assertEqual(body.count('WinProcs.BitBlt('), 3)
        self.assertEqual(body.count('PlaySoundEffect(SoundButtonHigh);'), 4)
        for column in (36, 72, 108):
            self.assertIn(f'ButtonStripHandle, {column}, 0, SRCCOPY', body)
        self.assertNotIn('else if', body)
        self.assertTrue(body.endswith('  MAP.NewsMonitorInputReady := 0;\nend;'))

    def test_house_title_release_keeps_close_gate_and_latch(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure HandleMonitorTitleMouseUp('))
        self.assertIn(
            'IsMonitorControlHit(X, Y, MonitorRegionTitleClose) and (MAP.NewsMonitorInputReady = 0) and (PressedRegion = MonitorRegionTitleClose)',
            ' '.join(body.split()),
        )
        self.assertIn('if PressedRegion = MonitorRegionTitleBar then\n    TV.ClientHeight := MonitorWindowHeight{$IFDEF PLUS} * UIScale{$ENDIF};', body)
        self.assertIn('Bounds.Regions[MonitorRegionTitleBar].MaxX - Bounds.Regions[MonitorRegionTitleBar].MinX,', body)
        self.assertIn('TSharedMonitorHeader = string[30];', (ROOT / 'src/main/MONITOR.PAS').read_text())
        self.assertIn('PSharedMonitorHeader(MAP.NewsTitleTextPtr)^', body)
        self.assertIn('if MAP.NewsMonitorCloseRequested = 0 then\n    DrawNewsEntry(MAP.SelectedNewsIndex);', body)
        self.assertTrue(body.endswith('  MAP.NewsMonitorInputReady := 1;\nend;'))

    def test_house_queue_renderer_keeps_bitmap_lifetime_and_text_calls(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure DrawNewsEntry('))
        self.assertIn('Photo := Graphics.TBitmap.Create;', body)
        self.assertLess(body.index('Photo.LoadFromFile('), body.index('Photo.Free;'))
        self.assertLess(body.index('Photo.Free;'), body.index('if MAP.NewsCenterOnEvent = 1 then'))
        self.assertIn('  MediaNames: PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;', (ROOT / 'src/main/MONITOR.PAS').read_text())
        self.assertIn('  TSharedMonitorMediaName = packed record Image, Video, Sound: string[12]; end;\n'
                      '  TSharedMonitorMediaNames = array[0..89] of TSharedMonitorMediaName;\n',
                      (ROOT / 'src/main/MONITOR.PAS').read_text())
        self.assertEqual(body.count('WinProcs.BitBlt('), 3)
        self.assertEqual(body.count('GFX.DrawBitmapText('), 2)
        self.assertIn('Queue^[NewsIndex].DateText);', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('FormatNewsMessage(NewsIndex));', body)
        self.assertIn('54, 72, 125, 125', body)
        self.assertIn('TV.tvimage.Refresh;', body)

    def test_house_template_uses_verified_value_formatter_and_marker_consumption(self) -> None:
        import decompile
        image = _image()
        code = image.segments[9].data
        targets = {}
        for segment, atype, rtype, head, target, _ in decompile.relocation_records(image):
            if segment != 9 or atype != 2 or rtype & 7:
                continue
            sites = decompile.chained_head_call_sites(code, head)
            if head >= 3 and code[head - 3] == 0x9a:
                sites = [head - 3] + sites
            for site in sites:
                if site in (0x5ae, 0x5fa):
                    targets[site] = (target - 1, int.from_bytes(code[site + 1:site + 3], 'little'))
        self.assertEqual(targets, {0x5ae: (6, 0x11a0), 0x5fa: (6, 0x11a0)})
        body = next(b for d, b in _segment_routines(9) if d.startswith('function FormatNewsMessage('))
        self.assertNotIn('TValueText9', body)
        self.assertEqual(body.count('GFX.FormatScaledInteger('), 2)
        self.assertNotIn('IntToStr(', body)
        self.assertEqual(body.count('Inc(TemplateCharIndex)'), 8)
        self.assertEqual(body.count("FormattedMessage := FormattedMessage + ' ';"), 3)
        self.assertIn('until Templates[Queue^[NewsIndex].TemplateCode mod 3]^[Queue^[NewsIndex].TemplateCode div 3][TemplateCharIndex] =', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('TileOwnerDisplayNames: array[0..8] of string[255]', (ROOT / 'src/data/DATEN.INC').read_text())
        self.assertIn('TSharedMonitorTemplateTable = array[0..89] of string;', (ROOT / 'src/main/MONITOR.PAS').read_text())
        self.assertIn('Templates: array[0..2] of PSharedMonitorTemplateTable', (ROOT / 'src/main/MONITOR.PAS').read_text())
        self.assertIn('FormatNewsMessage := FormattedMessage;', body)

    def test_house_keyboard_keeps_static_links_and_alt_f4_key_value(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x26f6])
        links = [instructions[n - 1].mnemonic + ' ' + instructions[n - 1].op_str
                 for n, ins in enumerate(instructions) if ins.mnemonic == 'call' and ins.op_str == '0x26b7']
        self.assertEqual(links, ['push bp'] * 4)
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '0xe'))
        locals_ = _method('TFernseher', 'FormKeyDown')[0]
        body = _method('TFernseher', 'FormKeyDown')[1]
        self.assertIn('{$F-}\n  { ADDRESS: ENGLISH 0x000926b7 }\n  { ADDRESS: ERWEITERT 0x000926b7 }\n  { ADDRESS: MAIN 0x000926b7 }\n  procedure StopTV;', locals_)
        self.assertEqual(body.count('StopTV;'), 4)
        self.assertIn('if (Shift = []) or (Shift = [ssShift]) then', body)
        self.assertIn('else if Shift = [ssAlt] then', body)
        self.assertIn('Key := MAP.KeyConsumed;', body)
        self.assertIn('Queue^[MAP.SelectedNewsIndex].PreviousViewportX, Queue^[MAP.SelectedNewsIndex].PreviousViewportY', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY', ' '.join(body.split()).replace('] .', '].'))

    def test_overview_refresh_calls_preserve_native_image_receivers(self) -> None:
        import collections
        import decompile
        symbols, _ = _linked_symbols()
        owner = symbols['UEMAP2.TUebersichtsmap2.RedrawOverviewMapCellRect'][0]
        expected = {0x17C: 4, 0x180: 2, 0x184: 5, 0x188: 8, 0x18C: 15}
        for image, segment in ((_image(), 23), (decompile.Image(REBUILT), owner)):
            receivers = collections.Counter()
            for (source, site), target in decompile.internal_call_address_targets(image).items():
                if source != segment or target != (29, 0x22C6):
                    continue
                packet = image.segments[source].at(site - 7, 7)
                self.assertEqual(packet[:3], bytes.fromhex('26c4bd'))
                self.assertEqual(packet[-2:], bytes.fromhex('0657'))
                receivers[int.from_bytes(packet[3:5], 'little')] += 1
            self.assertEqual(dict(receivers), expected)
        self.assertNotRegex((ROOT / 'src/main/UEMAP2.PAS').read_text(), r'\bFar22C6\b')

    def test_overview_canvas_getters_preserve_native_providers_and_result_packets(self) -> None:
        import collections
        import decompile
        symbols, _ = _linked_symbols()
        owner = symbols['UEMAP2.TUebersichtsmap2.RedrawOverviewMapCellRect'][0]
        expected = {(27, 0x0E60): 17, (28, 0x56AC): 19, (28, 0x1F2E): 36}
        for image, segment in ((_image(), 23), (decompile.Image(REBUILT), owner)):
            providers = collections.Counter()
            for (source, site), target in decompile.internal_call_address_targets(image).items():
                if source != segment or target not in expected:
                    continue
                providers[target] += 1
                if target == (28, 0x1F2E):
                    self.assertEqual(image.segments[source].at(site - 6, 6),
                                     bytes.fromhex('89c78ec20657'))
            self.assertEqual(dict(providers), expected)
        self.assertNotRegex((ROOT / 'src/main/UEMAP2.PAS').read_text(),
                            r'\bFar(?:E60|1F2E|56AC|206A|2ACE|2DD3|31C8|3B41)\b')

    def test_ui_actions_preserve_complete_bodies_and_receiver_abi(self) -> None:
        for name in ('TKompassform.InitializeCompass', 'TLadenForm.InitializeMapLoader'):
            body = next(body for declaration, body in _segment_routines(7)
                        if declaration == 'procedure ' + name + ';')
            self.assertNotRegex(body, r'\basm\b|\binline\s*\(|PushCaption')
        import collections
        import decompile
        from capstone.x86 import X86_OP_IMM
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls = decompile.internal_call_address_targets(native)
        actual_calls = decompile.internal_call_address_targets(rebuilt)
        native_imports, actual_imports = _far_ordinal_import_sites(native), _far_ordinal_import_sites(rebuilt)
        bindings = dict(_LINKED_DATA)
        bindings.update({0x50BC: ('MapScenarioSoundPathStorage', 0x2C), 0x4F06: ('MusicDirectoryStorage', 0x7A),
                         0x646C: ('WindowUiStateStorage', 0x12), 0x74CC: ('Application', 2),
                         0x74CE: ('Screen', 0), 0x66CA: ('StartFormPtr', 0),
                         0x66CC: ('StartFormPtr', 2), 0x6610: ('FileMenuStorage', 16),
                         0x6604: ('FileMenuStorage', 4), 0x6606: ('FileMenuStorage', 6), 0x661E: ('EndMenuResourceStorage', 8),
                         0x6EEE: ('EndingMusicStateView', 4), 0x6600: ('FileMenuStorage', 0),
                         0x6EE2: ('HighscoreFormPtr', 2), 0x6EE8: ('SelectedHighScoreCategory', 0),
                         0x737A: ('ContextHints', 0)})
        bindings.update({0x54B8 + 4 * i: ('SharedButtonBitmaps', 4 * i) for i in range(9)})
        bindings[0x6EDA] = ('MapFileCacheAndOptionsStorage', 6)
        bindings[0x6612] = ('EndFormPtr', 0)
        bindings[0x6ED2] = ('LoadGameFormPtr', 2)
        bindings.update({0x66CA + offset: ('StartScenarioDescriptions', offset - 516)
                         for offset in range(516, 1797, 256)})
        bindings.update({0x6056: ('ActiveMapToolMode', 0), 0x65D6: ('GameCalendar', 0),
                         0x65D8: ('GameCalendar', 2), 0x722E: ('MapWorkspacePointers', 60)})
        bindings[0x13F8] = ('RestrictedLineTerrainKinds', 0)
        bindings.update({0x65E8: ('InfoBoxTablesStorage', 0), 0x65F8: ('InfoBoxTablesStorage', 16),
                         0x65F0: ('InfoBoxTablesStorage', 8), 0x134C: ('ClassSlotIndices', 0)})
        bindings.update({0x65: ('GameOptionSaveBytes', 0x11), 0x86: ('TerrainEventFlags', 0),
                         0x87: ('TerrainEventFlags', 1), 0x88: ('TerrainEventFlags', 2),
                         0x6540: ('AuctionStateStorage', 2), 0x6542: ('AuctionStateStorage', 4)})
        bindings.update({0x7C: ('MapFacing', 0), 0x1A8E: ('FourColumnFrameRotationBytes', 0), 0x1A9E: ('SixColumnFrameRotationBytes', 0)})
        bindings.update({0x6344: ('DragPreviewStartX', 0), 0x6346: ('DragPreviewStartY', 0),
                         0x6348: ('DragPreviewEnd', 0), 0x634A: ('DragPreviewEnd', 2), 0x634C: ('DragPreviewActiveFlag', 0),
                         0x64EE: ('DemolitionAndLineCostStorage', 4), 0x64F0: ('DemolitionAndLineCostStorage', 6),
                         0x65BA: ('AuctionStateStorage', 0x7C), 0x6FCE: ('ToolPreviewStorage', 0),
                         0x6FD0: ('ToolPreviewStorage', 2), 0x6FD2: ('ToolPreviewStorage', 4), 0x6FD4: ('ToolPreviewStorage', 6),
                         0x6FF2: ('PreviewKindStorage', 0), 0x6FF6: ('PreviewOriginStorage', 0),
                         0x6FF8: ('PreviewOriginStorage', 2), 0x704E: ('PointerInputStorage', 10)})
        bindings.update({0x66CE: ('StartNormalModeCaption', 0), 0x67CE: ('StartScenarioModeCaption', 0),
                         0x6ECE: ('StartScenarioModeActive', 0)})
        form_owner = symbols['ENDE.TEndeform.RestoreReleasedEndMenuButton'][0]
        methods = dict(decompile.published_methods(rebuilt.segments[form_owner], 'TEndeform'))
        option_owner = symbols['OPTIONEN.TOptionenform.InitializeOptionsWindow'][0]
        symbols = dict(symbols)
        symbols.update({'OPTIONEN.TOptionenform.' + name: (option_owner, entry)
                        for name, entry in decompile.published_methods(rebuilt.segments[option_owner], 'TOptionenform')})
        file_owner = symbols['DATMENU.TFileList.Activate'][0]
        symbols.update({'DATMENU.TDateimenue.' + name: (file_owner, entry)
                        for name, entry in decompile.published_methods(rebuilt.segments[file_owner], 'TDateimenue')})
        menu_owner = symbols['UBERMENU.Tumenuform.InitializeMenu'][0]
        symbols.update({'UBERMENU.Tumenuform.' + name: (menu_owner, entry)
                        for name, entry in decompile.published_methods(rebuilt.segments[menu_owner], 'Tumenuform')})
        overview_owner = symbols['UEMAP2.TUebersichtsmap2.RedrawOverviewMapCellRect'][0]
        symbols.update({'UEMAP2.TUebersichtsmap2.' + name: (overview_owner, entry)
                        for name, entry in decompile.published_methods(rebuilt.segments[overview_owner], 'TUebersichtsmap2')})
        cases = (
                 (6, 0x23D3, 1413, 463, 'GFX.DrawBitmapText', []),
                 (23, 0x29A2, 1119, 398, 'UEMAP2.TUebersichtsmap2.MenubildMouseDown', []),
                 (23, 0x1504, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewMapArea', []),
                 (23, 0x1534, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewTileRatingArea', []),
                 (23, 0x1564, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewPlacementArea', []),
                 (23, 0x1594, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewRemovalArea', []),
                 (23, 0x15C4, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewCoarseValueArea', []),
                 (23, 0x15F4, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewRouteArea', []),
                 (23, 0x1624, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewChangedArea', []),
                 (23, 0x1654, 48, 19, 'UEMAP2.TUebersichtsmap2.RefreshOverviewLayers1To4Area', []),
                 (18, 0x155B, 731, 236, 'EREIGN.RenderMapToolPreview', []),
                 (4, 0x050B, 18, 8, 'SCHIRM.THauptschirm.HideMainInfoBox', []),
                 (4, 0x067C, 27, 12, 'SCHIRM.THauptschirm.RestoreMapScrollbarBackgrounds', []),
                 (8, 0x1B5C, 73, 27, 'HIGHSCOR.Thighscoreform.HideHighScoreWindow', []),
                 (13, 0X2D49, 188, 61, 'SCHLUSS.RebuildRegionChildReferences', []),
                 (13, 0X2E05, 183, 71, 'SCHLUSS.ReadLodgingNodes', []),
                 (13, 0X2EBC, 183, 71, 'SCHLUSS.ReadFacilityNodes', []),
                 (13, 0X2F73, 110, 45, 'SCHLUSS.WriteLodgingNodes', []),
                 (13, 0X2FE1, 110, 45, 'SCHLUSS.WriteFacilityNodes', []),
                 (13, 0X304F, 129, 50, 'SCHLUSS.ReadPlacementNodes', []),
                 (13, 0X30D0, 110, 45, 'SCHLUSS.WritePlacementNodes', []),
                 (13, 0X313E, 262, 95, 'SCHLUSS.ReadRegionNodes', []),
                 (13, 0X3244, 113, 45, 'SCHLUSS.WriteRegionNodes', []),
                 (13, 0X32B5, 42, 21, 'SCHLUSS.ReadRegionState', []),
                 (13, 0X32DF, 39, 20, 'SCHLUSS.WriteRegionState', []),
                 (7, 0x0B40, 190, 63, 'INFOBOXU.TInfobox2.DrawInfoGroupHeader', []),
                 (7, 0x0C00, 314, 106, 'INFOBOXU.TInfobox2.DrawInfoGroupFooter', [' ', ' ']),
                 (7, 0x0D3A, 181, 67, 'INFOBOXU.TInfobox2.DrawInfoGroup', []),
                 (2, 0x2493, 186, 65, 'DATEN.GetTileStatisticsCategory', []),
                 (2, 0x3084, 1652, 557, 'TIMEEVNT.AdvanceTimedEvents', []),
                 (4, 0x04B0, 12, 5, 'SCHIRM.THauptschirm.RedrawMainMap', []),
                 (10, 0x2700, 14, 8, 'DARSTELL.RenderFullMapView', []),
                 (2, 0x2225, 433, 148, 'DATEN.AddRegionStatistics', []),
                 (2, 0x23D6, 189, 66, 'DATEN.ClearRegionStatistics', []),
                 (13, 0x27A5, 646, 214, 'SCHLUSS.MergeRegions', []),
                 (15, 0x09F6, 778, 308, 'WORLDOBJ.UpdateCellRegionMembership', []),
                 (10, 0x0997, 1233, 424, 'DARSTELL.RotateTileKindAndFrame', []),
                 (16, 0x31ED, 41, 14, 'UBERMENU.PlaceSelectedConstructionLine', []),
                 (15, 0x2396, 744, 299, 'WORLDOBJ.TryPlaceConstructionLine', []),
                 (22, 0x53FE, 597, 227, 'MAP.TryLevelTerrainEdge', []),
                 (21, 0x1F44, 284, 98, 'BAUEN.TryPrepareQueuedBuildPosition', []),
                 (13, 0x09A5, 1141, 465, 'SCHLUSS.TSchlussform.InitializeEndingWindow',
                  ['schlrahm.bmp', 'schlkn.bmp', 'schlknpr.bmp'] + [''] * 13),
                 (11, 0x27E6, 4987, 1995, 'START.TStartform.InitializeStartWindow',
                  ['start1.bmp', 'scrli.bmp', 'scrre.bmp', 'scrlipr.bmp', 'scrrepr.bmp', 'scrolli.bmp', 'scrpanel.bmp', 'stkn.bmp', 'stknpr.bmp', 'strakn.bmp', 'straknpr.bmp', 'stgelb.bmp', 'storan.bmp', 'strot.bmp', 'stlila.bmp', 'strosa.bmp', 'stcyan.bmp', 'stblau.bmp', 'stgrue.bmp', 'stgelbpr.bmp', 'storanpr.bmp', 'strotpr.bmp', 'stlilapr.bmp', 'strosapr.bmp', 'stcyanpr.bmp', 'stblaupr.bmp', 'stgruepr.bmp'] + [''] * 6 + ['Moritz Baer', 'Niels Kokkelink', 'Rainer Michael'] + [''] * 36),
                 (11, 0x014D, 17, 7, 'START.TStartTerrainPresetRowSlider.Activate', []),
                 (11, 0x015E, 17, 7, 'START.TStartTerrainPresetColumnSlider.Activate', []),
                 (11, 0x016F, 137, 47, 'START.TStartOpponentCountSlider.Activate', []),
                 (11, 0x01F8, 17, 7, 'START.TStartRiverCountSlider.Activate', []),
                 (11, 0x0209, 17, 7, 'START.TStartEconomyLevelSlider.Activate', []),
                 (11, 0x021A, 150, 50, 'START.TStartGameButton.Activate', []),
                 (11, 0x02B0, 7, 4, 'START.TStartAuxiliaryButton.Activate', []),
                 (11, 0x0C7D, 62, 24, 'START.TStartLoadButton.Activate', []),
                 (11, 0x0CBB, 34, 13, 'START.TStartExitButton.Activate', []),
                 (11, 0x0CDD, 70, 22, 'START.TStartMode0Toggle.Activate', []),
                 (11, 0x0D23, 71, 21, 'START.TStartMode1Toggle.Activate', []),
                 (11, 0x0D6A, 71, 21, 'START.TStartMode2Toggle.Activate', []),
                 (11, 0x14A5, 223, 70, 'START.TStartScenario1Toggle.Activate', []),
                 (11, 0x1584, 223, 70, 'START.TStartScenario2Toggle.Activate', []),
                 (11, 0x1663, 223, 70, 'START.TStartScenario3Toggle.Activate', []),
                 (11, 0x1742, 223, 70, 'START.TStartScenario4Toggle.Activate', []),
                 (11, 0x1821, 223, 70, 'START.TStartScenario5Toggle.Activate', []),
                 (11, 0x1900, 223, 70, 'START.TStartScenario6Toggle.Activate', []),
                 (11, 0x0DB1, 60, 21, 'START.SelectStartColor', []),
                 (11, 0x0DED, 215, 62, 'START.TStartYellowToggle.Activate', []),
                 (11, 0x0EC4, 215, 62, 'START.TStartOrangeToggle.Activate', []),
                 (11, 0x0F9B, 215, 62, 'START.TStartRedToggle.Activate', []),
                 (11, 0x1072, 215, 62, 'START.TStartPurpleToggle.Activate', []),
                 (11, 0x1149, 215, 62, 'START.TStartPinkToggle.Activate', []),
                 (11, 0x1220, 215, 62, 'START.TStartCyanToggle.Activate', []),
                 (11, 0x12F7, 215, 62, 'START.TStartBlueToggle.Activate', []),
                 (11, 0x13CE, 215, 62, 'START.TStartGreenToggle.Activate', []),
                 (4, 0x2501, 826, 308, 'SCHIRM.THauptschirm.InitializeMainWindowControls',
                  ['kompkn.bmp', 'kompknpr.bmp', '', 'minimize.bmp', 'minimizp.bmp', '', '']),
                 (4, 0x0456, 42, 16, 'SCHIRM.TMainCompassToggle.Activate', []),
                 (4, 0x0480, 30, 11, 'SCHIRM.TMainCloseButton.Activate', []),
                 (4, 0x049E, 18, 8, 'SCHIRM.TMainMinimizeButton.Activate', []),
                 (17, 0x4E18, 311, 109, 'ANIM.MatchesActorStepTerrain', []),
                 (17, 0x6769, 380, 120, 'ANIM.UpdateActorMotionForTerrain', []),
                 (6, 0x16A2, 100, 32, 'GFX.GetRegionRoadOrBridgeFlag', []),
                 (2, 0x1EA5, 85, 29, 'DATEN.AreMapTileLayersClear', []),
                 (2, 0x1EFA, 51, 19, 'DATEN.IsClearRegionRoadTile', []),
                 (2, 0x1F2D, 98, 34, 'DATEN.IsClearFlatWaterTile', []),
                 (2, 0x1F8F, 337, 115, 'DATEN.FindClearRegionRoadTileDistance', []),
                 (2, 0x20E0, 325, 111, 'DATEN.FindClearFlatWaterTileDistance', []),
                 (21, 0x0582, 201, 75, 'BAUEN.TryOffsetBuildCoordinate', []),
                 (2, 0x1931, 192, 74, 'DATEN.RepairBuilding', []),
                 (15, 0x01E7, 639, 223, 'WORLDOBJ.AdjustActorBalance', [' ']),
                 (19, 0x0745, 719, 210, 'OBJEKT.UpdateActorNegativeYOffsets', []),
                 (19, 0x0A14, 719, 210, 'OBJEKT.UpdateActorNegativeXOffsets', []),
                 (13, 0x0288, 1783, 688, 'SCHLUSS.TSchlussform.LoadEndingText', ['Schluss.txt'] + [' '] * 6),
                 (13, 0x023A, 48, 18, 'SCHLUSS.SkipEndingTextLines', []),
                 (23, 0x4079, 282, 107, 'UEMAP2.TUebersichtsmap2.ActivateOverviewWindow', []),
                 (7, 0x30B7, 152, 53, 'KOMPASS.TKompassform.ReleaseCompassWindowResources', []),
                 (4, 0x2909, 532, 256, 'SCHIRM.THauptschirm.WriteMainWindowState', []),
                 (4, 0x2B1D, 532, 256, 'SCHIRM.THauptschirm.ReadMainWindowState', []),
                 (23, 0x4E34, 682, 328, 'UEMAP2.TUebersichtsmap2.WriteOverviewWindowState', []),
                 (23, 0x50DE, 682, 328, 'UEMAP2.TUebersichtsmap2.ReadOverviewWindowState', []),
                 (11, 0x02CF, 2478, 811, 'START.TStartScenarioModeButton.Activate', ['startsze.bmp', 'start1.bmp']),
                 (11, 0x1A30, 1161, 367, 'START.TStartform.ShowStartWindow', []),
                 (18, 0x0014, 4667, 1453, 'EREIGN.UpdateConstructionPreview', []),
                 (14, 0x13F1, 40, 14, 'GELDMENU.TGeldmenuform.GetFinanceAccountValue', []),
                 (14, 0x1419, 57, 22, 'GELDMENU.TGeldmenuform.AddFinanceAccountValue', []),
                 (14, 0x2653, 74, 26, 'GELDMENU.TGeldmenuform.ClearFinanceAccountValues', []),
                 (14, 0x1345, 172, 63, 'GELDMENU.TGeldmenuform.SumRecentFinanceHistory', []),
                 (14, 0x2617, 25, 9, 'GELDMENU.TGeldmenuform.RefreshFinanceTotalsIfVisible', []),
                 (14, 0x2630, 35, 13, 'GELDMENU.TGeldmenuform.RefreshFinanceSelection', []),
                 (14, 0x2B3A, 122, 43, 'GELDMENU.TGeldmenuform.ShowFinanceWindow', []),
                 (14, 0x0294, 108, 36, 'GELDMENU.TGeldmenuform.HitTestFinanceItem', []),
                 (14, 0x1452, 98, 31, 'GELDMENU.TGeldmenuform.RefreshFinanceAccountTotals', []),
                 (14, 0x151B, 400, 173, 'GELDMENU.TGeldmenuform.DrawFinanceGraphLine', []),
                 (14, 0x2AB8, 89, 30, 'GELDMENU.TGeldmenuform.RefreshFinanceAccountSummary', []),
                 (14, 0x14B4, 103, 40, 'GELDMENU.TGeldmenuform.DrawFinanceGraphPoint', []),
                 (14, 0x38D2, 237, 72, 'GELDMENU.TGeldmenuform.ReleaseFinanceWindowResources', []),
                 (14, 0x3B27, 209, 100, 'GELDMENU.TGeldmenuform.WriteFinanceWindowState', []),
                 (14, 0x3BF8, 209, 100, 'GELDMENU.TGeldmenuform.ReadFinanceWindowState', []),
                 (14, 0x0CEF, 231, 84, 'GELDMENU.TGeldmenuform.RestoreFinanceItemBackground', []),
                 (14, 0x0DEA, 790, 295, 'GELDMENU.TGeldmenuform.DrawFinanceText', []),
                 (14, 0x0B76, 111, 34, 'GELDMENU.TGeldmenuform.SelectFinanceItemImage', []),
                 (14, 0x0BE5, 166, 51, 'GELDMENU.TGeldmenuform.SelectBitmap', []),
                 (14, 0x0C8B, 50, 21, 'GELDMENU.TGeldmenuform.GetFinanceItemImageDC', []),
                 (14, 0x0CBD, 50, 21, 'GELDMENU.TGeldmenuform.GetFinanceItemBackgroundDC', []),
                 (14, 0x1D1F, 460, 149, 'GELDMENU.TGeldmenuform.RefreshFinanceValueCaptions', ['_']),
                 (14, 0x1EEB, 84, 34, 'GELDMENU.TGeldmenuform.RedrawFinanceWindow', []),
                 (16, 0x1C3B, 537, 173, 'UBERMENU.Tumenuform.BildMouseDown', []),
                 (16, 0x1E54, 196, 75, 'UBERMENU.Tumenuform.BildMouseMove', []),
                 (16, 0x1F18, 275, 92, 'UBERMENU.Tumenuform.BildMouseUp', []),
                 (16, 0x202B, 647, 217, 'UBERMENU.Tumenuform.FormKeyDown', []),
                 (16, 0x014C, 51, 17, 'UBERMENU.TMenuRepairButton.Activate', []),
                 (16, 0x017F, 51, 17, 'UBERMENU.TMenuLocateButton.Activate', []),
                 (16, 0x01B2, 131, 40, 'UBERMENU.TMenuDecreaseButton.Activate', []),
                 (16, 0x0235, 135, 42, 'UBERMENU.TMenuIncreaseButton.Activate', []),
                 (16, 0x02BC, 29, 12, 'UBERMENU.TMenuCloseButton.Activate', []),
                 (16, 0x0BE9, 16, 6, 'UBERMENU.TMenuScrollBar.Activate', []),
                 (16, 0x145F, 1733, 665, 'UBERMENU.Tumenuform.InitializeMenu',
                  ['menu.bmp', 'menuscu.bmp', 'menuscup.bmp', 'menuscd.bmp', 'menuscdp.bmp',
                   'ibblnk.bmp', 'ibblnkpr.bmp', 'ibbrts.bmp', 'ibbrtspr.bmp', 'menuscli.bmp',
                   'menuscrl.bmp', 'menubu.bmp', 'menubupr.bmp', 'menuexit.bmp', 'menuexpr.bmp',
                   'menuaus.bmp', '', '', '']),
                 (6, 0x00EB, 77, 26, 'GFX.TCalendarState.AdvanceDay', []),
                 (8, 0x0180, 18, 8, 'DATMENU.TFileList.Activate', []),
                 (8, 0x02C8, 18, 8, 'DATMENU.TFileNameInput.Activate', []),
                 (8, 0x12BE, 615, 241, 'DATMENU.TDateimenue.FormShow', ['datwin1c.BMP', '', '', '']),
                 (6, 0x3C0F, 18, 8, 'CREDIT.TCreditCloseButton.Activate', []),
                 (6, 0x3C42, 557, 214, 'CREDIT.TCreditform.ShowCredits', ['credits.bmp', 'stkn.bmp', 'stknpr.bmp', '']),
                 (12, 0x0789, 1776, 525, 'OPTIONEN.TOptionenform.ShowOptionsWindow', []),
                 (12, 0x0E80, 67, 25, 'OPTIONEN.TOptionenform.CloseOptionsWindow', []),
                 (12, 0x0ED0, 1315, 494, 'OPTIONEN.TOptionenform.LoadOptionsText', ['Optionen.txt']),
                 (12, 0x231C, 232, 79, 'OPTIONEN.TOptionenform.ReleaseOptionsBitmaps', []),
                 (12, 0x2C72, 1881, 591, 'OPTIONEN.TOptionenform.FormKeyDown', []),
                 (12, 0x2404, 1516, 491, 'OPTIONEN.TOptionenform.bildMouseDown', []),
                 (12, 0x29F0, 295, 107, 'OPTIONEN.TOptionenform.bildMouseMove', []),
                 (12, 0x2B17, 347, 115, 'OPTIONEN.TOptionenform.bildMouseUp', []),
                 (12, 0x14F1, 3627, 1515, 'OPTIONEN.TOptionenform.InitializeOptionsWindow',
                  ['optionen.bmp', 'optch.bmp', 'optchpr.bmp', 'optra.bmp', 'optrapr.bmp',
                   'optkn.bmp', 'optknpr.bmp', 'opttop.bmp', 'opttoppr.bmp', 'optli.bmp',
                   'optlipr.bmp', 'optre.bmp', 'optrepr.bmp', 'optscrol.bmp', 'optpanel.bmp']
                  + [''] * 5 + ['Anotrian', "Dub'o'What?", "Floatin'", 'Samba do...',
                                 'Ukanchi', 'Cuban Memories', 'Holiday Island'] + [''] * 29),
                 (2, 0x25DC, 270, 96, 'DATEN.ReturnToStartMenu', ['Last.map', 'holiday.mid']),
                 (8, 0x0E03, 287, 102, 'DATMENU.TDateimenue.ActivateFileMenuSave', ['.map', 'Dateiname ungültig']),
                 (8, 0x0F27, 137, 46, 'DATMENU.TDateimenue.LoadSelectedFileMenuGame', ['.map']),
                 (4, 0x395F, 334, 118, 'EndeImageMouseUp', ['Last.map']),
                 (4, 0x3D30, 135, 47, 'FormKeyDown', ['Last.map']),
                 (8, 0x0192, 178, 60, 'DATMENU.TFileList.HandlePointerEvent', []),
                 (7, 0x36A2, 51, 19, 'LADEN.TLoaderMapList.HandlePointerEvent', []),
                 (8, 0x3DC7, 230, 90, 'HELP.THelpform.ShowContextHint', []),
                 (2, 0x1432, 143, 54, 'DATEN.TButtonCallbacks.Draw', []),
                 (2, 0x14C1, 54, 19, 'DATEN.TButtonCallbacks.HandleMouseDown', []),
                 (2, 0x14F7, 54, 19, 'DATEN.TButtonCallbacks.HandleMouseUp', []),
                 (2, 0x17F0, 24, 10, 'DATEN.TSliderCallbacks.OnArrowPress', []),
                 (2, 0x1808, 24, 10, 'DATEN.TSliderCallbacks.OnRelease', []),
                 (2, 0x1820, 24, 10, 'DATEN.TSliderCallbacks.OnPageStep', []),
                 (2, 0x152D, 69, 26, 'DATEN.TLabelCallbacks.Draw', []),
                 (2, 0x1572, 96, 35, 'DATEN.TToggleCallbacks.Draw', []),
                 (2, 0x15D2, 24, 10, 'DATEN.TToggleCallbacks.OnStateChange', []),
                 (2, 0x16B5, 96, 35, 'DATEN.TAlternateToggleCallbacks.Draw', []),
                 (2, 0x1715, 24, 10, 'DATEN.TAlternateToggleCallbacks.OnStateChange', []),
                 (2, 0x172F, 193, 72, 'DATEN.TTextInputCallbacks.Draw', ['|']),
                 (2, 0x1838, 225, 81, 'DATEN.TListCallbacks.Draw', []),
                 (2, 0x1919, 24, 10, 'DATEN.TListCallbacks.OnSelectionChange', []),
                 (2, 0x15EA, 179, 63, 'DATEN.TExtendedToggleCallbacks.Draw', []),
                 (2, 0x169D, 24, 10, 'DATEN.TExtendedToggleCallbacks.OnStateChange', []),
                 (12, 0x04F9, 18, 7, 'OPTIONEN.TOptionsSoundEffectsEnabledToggle.Activate', []),
                 (12, 0x0522, 18, 7, 'OPTIONEN.TOptionsNewsAudioEnabledToggle.Activate', []),
                 (12, 0x054D, 18, 7, 'OPTIONEN.TOptionsNewsCategory0EnabledToggle.Activate', []),
                 (12, 0x055F, 18, 7, 'OPTIONEN.TOptionsNewsCategory1EnabledToggle.Activate', []),
                 (12, 0x0571, 18, 7, 'OPTIONEN.TOptionsNewsCategory2EnabledToggle.Activate', []),
                 (12, 0x0583, 18, 7, 'OPTIONEN.TOptionsNewsCategory3EnabledToggle.Activate', []),
                 (12, 0x0595, 18, 7, 'OPTIONEN.TOptionsAutoFinanceDisplayToggle.Activate', []),
                 (12, 0x05A7, 18, 7, 'OPTIONEN.TOptionsAuctionStartPromptToggle.Activate', []),
                 (12, 0x05B9, 18, 7, 'OPTIONEN.TOptionsContextHintsEnabledToggle.Activate', []),
                 (12, 0x05CB, 78, 25, 'OPTIONEN.TOptionsAnimationsEnabledToggle.Activate', []),
                 (12, 0x0637, 31, 10, 'OPTIONEN.TOptionsDisastersEnabledToggle.Activate', []),
                 (12, 0x0656, 100, 30, 'OPTIONEN.TOptionsOwnershipOverlayToggle.Activate', []),
                 (12, 0x06BA, 100, 30, 'OPTIONEN.TOptionsRatingOverlayToggle.Activate', []),
                 (12, 0x071E, 100, 30, 'OPTIONEN.TOptionsNoOverlayToggle.Activate', []),
                 (12, 0x01FA, 42, 17, 'OPTIONEN.UpdateMusicTrackEnabled', []),
                 (12, 0x02B7, 408, 130, 'OPTIONEN.SelectMusicTrack', []),
                 (12, 0x01DC, 30, 10, 'OPTIONEN.TOptionsMusicEnabledToggle.Activate', []),
                 (12, 0x0224, 21, 10, 'OPTIONEN.TOptionsTrack1EnabledToggle.Activate', []),
                 (12, 0x0239, 21, 10, 'OPTIONEN.TOptionsTrack2EnabledToggle.Activate', []),
                 (12, 0x024E, 21, 10, 'OPTIONEN.TOptionsTrack3EnabledToggle.Activate', []),
                 (12, 0x0263, 21, 10, 'OPTIONEN.TOptionsTrack4EnabledToggle.Activate', []),
                 (12, 0x0278, 21, 10, 'OPTIONEN.TOptionsTrack5EnabledToggle.Activate', []),
                 (12, 0x028D, 21, 10, 'OPTIONEN.TOptionsTrack6EnabledToggle.Activate', []),
                 (12, 0x02A2, 21, 10, 'OPTIONEN.TOptionsTrack7EnabledToggle.Activate', []),
                 (12, 0x044F, 21, 10, 'OPTIONEN.TOptionsTrack1SelectionToggle.Activate', []),
                 (12, 0x0464, 21, 10, 'OPTIONEN.TOptionsTrack2SelectionToggle.Activate', []),
                 (12, 0x0479, 21, 10, 'OPTIONEN.TOptionsTrack3SelectionToggle.Activate', []),
                 (12, 0x048E, 21, 10, 'OPTIONEN.TOptionsTrack4SelectionToggle.Activate', []),
                 (12, 0x04A3, 21, 10, 'OPTIONEN.TOptionsTrack5SelectionToggle.Activate', []),
                 (12, 0x04B8, 21, 10, 'OPTIONEN.TOptionsTrack6SelectionToggle.Activate', []),
                 (12, 0x04CD, 21, 10, 'OPTIONEN.TOptionsTrack7SelectionToggle.Activate', []),
                 (12, 0x04E2, 23, 8, 'OPTIONEN.TOptionsMidiVolumeSlider.Activate', []),
                 (12, 0x050B, 23, 8, 'OPTIONEN.TOptionsWaveVolumeSlider.Activate', []),
                 (12, 0x0534, 25, 9, 'OPTIONEN.TOptionsNewsVolumeSlider.Activate', []),
                 (12, 0x0619, 30, 11, 'OPTIONEN.TOptionsGameSpeedSlider.Activate', []),
                 (12, 0x0151, 18, 8, 'OPTIONEN.TOptionsCloseButton.Activate', []),
                 (12, 0x0163, 18, 8, 'OPTIONEN.TOptionsDoneButton.Activate', []),
                 (12, 0x0175, 54, 20, 'OPTIONEN.TOptionsScoresButton.Activate', []),
                 (8, 0x1BA5, 29, 12, 'HIGHSCOR.THighScoreBackButton.Activate', []),
                 (8, 0x1BC2, 29, 12, 'HIGHSCOR.THighScoreCloseButton.Activate', []),
                 (8, 0x1CA7, 158, 55, 'HIGHSCOR.THighScoreClearButton.Activate', []),
                 (8, 0x1D49, 495, 180, 'HIGHSCOR.Thighscoreform.RedrawHighScoreRows', ['...']),
                 (8, 0x1F38, 197, 57, 'HIGHSCOR.THighScoreCategory1Toggle.Activate', []),
                 (8, 0x1FFD, 197, 57, 'HIGHSCOR.THighScoreCategory2Toggle.Activate', []),
                 (8, 0x20C2, 197, 57, 'HIGHSCOR.THighScoreCategory3Toggle.Activate', []),
                 (8, 0x2187, 197, 57, 'HIGHSCOR.THighScoreCategory4Toggle.Activate', []),
                 (8, 0x224C, 197, 57, 'HIGHSCOR.THighScoreCategory5Toggle.Activate', []),
                 (8, 0x2311, 197, 57, 'HIGHSCOR.THighScoreCategory6Toggle.Activate', []),
                 (8, 0x23D6, 197, 57, 'HIGHSCOR.THighScoreCategory0Toggle.Activate', []),
                 (8, 0x2579, 710, 239, 'HIGHSCOR.Thighscoreform.ShowHighScoreWindow', []),
                 (13, 0x01B3, 44, 18, 'SCHLUSS.TEndingScoresButton.Activate', []),
                 (13, 0x1593, 128, 43, 'SCHLUSS.TSchlussform.CloseEndingWindow', []),
                 (13, 0x0180, 51, 17, 'SCHLUSS.TEndingResumeButton.Activate', []),
                 (13, 0x01DF, 34, 13, 'SCHLUSS.TEndingQuitButton.Activate', []),
                 (13, 0x0201, 23, 9, 'SCHLUSS.TEndingStartMenuButton.Activate', []),
                 (13, 0x0218, 34, 13, 'SCHLUSS.TEndingCloseButton.Activate', []),
                 (13, 0x17AD, 197, 66, 'SCHLUSS.TSchlussform.FinishEndingMovie', []),
                 (6, 0x36E5, 446, 159, 'GAMELOAD.InitializeGameSubsystems', []),
                 (7, 0x2C04, 1203, 464, 'KOMPASS.TKompassform.InitializeCompass',
                  ['komp.bmp', 'kompsu.bmp', 'kompsupr.bmp', 'kompos.bmp', 'kompospr.bmp',
                   'kompno.bmp', 'kompnopr.bmp', 'kompwe.bmp', 'kompwepr.bmp'] + [''] * 5),
                 (7, 0x3B46, 692, 269, 'LADEN.TLadenForm.InitializeMapLoader', ['datwin2a.bmp'] + [''] * 3))
        checked_heads = {
            'GFX.DrawBitmapText': 0x65DE,
            'EREIGN.RenderMapToolPreview': 0x6FD6,
            'SCHLUSS.RebuildRegionChildReferences': 0X6F10,
            'SCHLUSS.ReadLodgingNodes': 0X6F10,
            'SCHLUSS.WriteLodgingNodes': 0X6F10,
            'SCHLUSS.ReadFacilityNodes': 0X6F14,
            'SCHLUSS.WriteFacilityNodes': 0X6F14,
            'SCHLUSS.ReadPlacementNodes': 0X6F08,
            'SCHLUSS.WritePlacementNodes': 0X6F08,
            'SCHLUSS.ReadRegionNodes': 0X6F0C,
            'SCHLUSS.WriteRegionNodes': 0X6F0C,
        }
        switch_tables = (decompile.jump_tables(native), decompile.jump_tables(rebuilt))
        totals = collections.Counter()
        for segment, offset, size, count, name, expected_literals in cases:
            with self.subTest(name=name):
                bitmap_constructor = name in {'START.TStartScenarioModeButton.Activate', 'UBERMENU.Tumenuform.InitializeMenu', 'DATMENU.TDateimenue.FormShow', 'CREDIT.TCreditform.ShowCredits', 'OPTIONEN.TOptionenform.InitializeOptionsWindow',
                                              'KOMPASS.TKompassform.InitializeCompass',
                                              'LADEN.TLadenForm.InitializeMapLoader', 'SCHIRM.THauptschirm.InitializeMainWindowControls', 'START.TStartform.InitializeStartWindow', 'SCHLUSS.TSchlussform.InitializeEndingWindow'}
                owner, entry = symbols[name] if '.' in name else (form_owner, methods[name])
                self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry), size)
                reference = native.segments[segment].at(offset, size)
                if len(reference) != size:
                    self.assertIn(name, ('GELDMENU.TGeldmenuform.ReadFinanceWindowState', 'UEMAP2.TUebersichtsmap2.ReadOverviewWindowState', 'SCHLUSS.WriteRegionState'))
                    source = native.segments[segment]
                    self.assertEqual((len(reference), source.alloc - offset), (size - 1, size))
                    self.assertEqual(native.native.segment_records[segment].min_allocation, offset + size)
                    function = decompile.Function(segment, offset, end=len(source.data))
                    mapped = b''.join(bytes(ins.bytes) for ins in decompile.procedure_body(source, function))
                    self.assertEqual(mapped[:len(reference)], reference)
                    cleanup = 4 if name == 'SCHLUSS.WriteRegionState' else 8
                    self.assertEqual((len(mapped), mapped[-3:]), (size, b'\xca' + cleanup.to_bytes(2, 'little')))
                    totals['mapped_tail'] += len(mapped) - len(reference)
                    reference = mapped
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual((sum(ins.size for ins in instructions), len(instructions)), (size, count))
                fields, literals = set(), []
                selectors = [_internal_selector_sites(native, segment), _internal_selector_sites(rebuilt, owner)]
                for index, ins in enumerate(instructions):
                    if ins.mnemonic == 'lcall' and ins.operands[0].type == X86_OP_IMM:
                        import_site = (segment, offset + ins.address + 1)
                        if import_site in native_imports:
                            self.assertEqual(actual_imports[owner, entry + ins.address + 1], native_imports[import_site])
                            fields.update(range(ins.address + 1, ins.address + 5))
                            totals['import'] += 1
                            continue
                        target = native_calls[segment, offset + ins.address]
                        if target[0] >= 25:
                            expected = target
                        else:
                            row = metadata['MAIN', target[0] * 0x10000 + target[1]]
                            expected = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
                        self.assertEqual(actual_calls[owner, entry + ins.address], expected)
                        if name == 'DATEN.AddRegionStatistics':
                            self.assertEqual(target, (33, 0x148C))
                            helper = native.segments[33].at(0x148C, 24)
                            self.assertEqual(helper[-3:], bytes.fromhex('ca0a00'))
                            self.assertEqual(rebuilt.segments[expected[0]].at(expected[1], 24), helper)
                        fields.update(range(ins.address + 1, ins.address + 5))
                        totals['far'] += 1
                    elif ins.mnemonic == 'call':
                        target = (segment, (offset + ins.operands[0].imm) & 0xFFFF)
                        row = metadata['MAIN', target[0] * 0x10000 + target[1]]
                        wanted = symbols[Path(row['file']).stem.upper() + '.' + row['symbol']]
                        position = ins.address + ins.imm_offset
                        relative = int.from_bytes(actual[position:position + 2], 'little', signed=True)
                        self.assertEqual((owner, (entry + ins.address + ins.size + relative) & 0xFFFF), wanted)
                        fields.update((position, position + 1))
                        totals['near'] += 1
                    if ins.mnemonic == 'mov' and offset + ins.address + ins.imm_offset in selectors[0]:
                        previous = instructions[index - 1]
                        self.assertEqual((previous.mnemonic, previous.reg_name(previous.operands[0].reg)), ('mov', 'ax'))
                        offset_at, selector_at = previous.address + previous.imm_offset, ins.address + ins.imm_offset
                        for image, body, start, sites in ((native, reference, offset, selectors[0]),
                                                          (rebuilt, actual, entry, selectors[1])):
                            vmt_owner = sites[start + selector_at]
                            vmt = int.from_bytes(body[offset_at:offset_at + 2], 'little')
                            data = image.segments[vmt_owner].data
                            self.assertTrue(24 <= vmt < len(data))
                            class_at = int.from_bytes(data[vmt - 24:vmt - 22], 'little')
                            expected_name = (b'\x07TBitmap' if bitmap_constructor else
                                             b'\x0aTLadenForm' if name == 'START.TStartLoadButton.Activate' else b'\x0aTStartform')
                            self.assertEqual(data[class_at:class_at + len(expected_name)], expected_name)
                        expected_owner = (selectors[0][offset + selector_at] if bitmap_constructor
                                          else symbols['LADEN.TLadenForm.InitializeMapLoader'][0] if name == 'START.TStartLoadButton.Activate'
                                          else symbols['START.TStartform.InitializeStartWindow'][0])
                        self.assertEqual(selectors[1][entry + selector_at], expected_owner)
                        fields.update((offset_at, offset_at + 1, selector_at, selector_at + 1))
                        totals['class'] += 1
                    if (name == 'GAMELOAD.InitializeGameSubsystems' and ins.mnemonic == 'mov'
                            and ins.op_str == 'ax, 0x1744'):
                        position = ins.address + ins.imm_offset
                        vmt = int.from_bytes(actual[position:position + 2], 'little')
                        self.assertEqual(vmt, 0x1744)
                        self.assertEqual(rebuilt.data_segment().at(vmt, 8), native.data_segment().at(0x1744, 8))
                        fields.update((position, position + 1))
                        totals['calendar'] += 1
                    if ins.mnemonic == 'jmp' and 'cs:[' in ins.op_str:
                        if name == 'DARSTELL.RotateTileKindAndFrame':
                            expected_count = 33
                            expected_table = {0x168: -198, 0x293: -132, 0x3BE: -66}[ins.address]
                        else:
                            expected_count, expected_table = {
                                'GELDMENU.TGeldmenuform.DrawFinanceText': (10, -20),
                                'EREIGN.UpdateConstructionPreview': (9, -18),
                                'SCHLUSS.TSchlussform.LoadEndingText': (8, -18),
                                'TIMEEVNT.AdvanceTimedEvents': (7, -14),
                            }[name]
                        source = next(row for row in switch_tables[0]
                                      if row['segment'] == segment and row['site'] == offset + ins.address)
                        target = next(row for row in switch_tables[1]
                                      if row['segment'] == owner and row['site'] == entry + ins.address)
                        self.assertEqual((source['base'], source['bound'], source['count']),
                                         (target['base'], target['bound'], target['count']))
                        self.assertEqual(source['count'], expected_count)
                        self.assertEqual((source['table'] - offset, target['table'] - entry),
                                         (expected_table, expected_table))
                        self.assertEqual(source['table'], ins.disp)
                        position = ins.address + ins.disp_offset
                        self.assertEqual(int.from_bytes(actual[position:position + 2], 'little'), target['table'])
                        self.assertTrue(all(offset <= point < offset + size for point in source['entries']))
                        self.assertTrue(all(entry <= point < entry + size for point in target['entries']))
                        self.assertEqual([point - offset for point in source['entries']],
                                         [point - entry for point in target['entries']])
                        fields.update((position, position + 1))
                        totals['case_table'] += source['count']
                    address, position = None, None
                    if ins.disp_size == 2 and (ins.disp >= 0x3E6A or
                            (name == 'ANIM.MatchesActorStepTerrain' and ins.disp in (0x3C2E, 0x3C30)) or
                            (name == 'WORLDOBJ.TryPlaceConstructionLine' and ins.disp == 0x13F8) or
                            (name == 'DARSTELL.RotateTileKindAndFrame' and ins.disp in (0x7C, 0x1A8E, 0x1A9E)) or
                            (name == 'TIMEEVNT.AdvanceTimedEvents' and ins.disp in (0x65, 0x86, 0x87, 0x88)) or
                            (name == 'DATEN.GetTileStatisticsCategory' and ins.disp in (0x1341, 0x134C))):
                        address, position = ins.disp, ins.address + ins.disp_offset
                    elif (ins.mnemonic == 'mov' and ins.reg_name(ins.operands[0].reg) == 'di'
                          and ins.operands[1].type == X86_OP_IMM):
                        position = ins.address + ins.imm_offset
                        if instructions[index + 1].mnemonic == 'push' and instructions[index + 1].op_str == 'cs':
                            texts = []
                            for image, body, code_owner in ((native, reference, segment), (rebuilt, actual, owner)):
                                at = int.from_bytes(body[position:position + 2], 'little')
                                data = image.segments[code_owner].data
                                self.assertLess(at, len(data))
                                length = data[at]
                                self.assertLess(at + length, len(data))
                                texts.append(data[at + 1:at + 1 + length].decode('cp1252'))
                                if name == 'INFOBOXU.TInfobox2.DrawInfoGroupFooter':
                                    self.assertEqual(at, (offset if image is native else entry) - 2)
                                    self.assertEqual(data[at:at + 2], b'\x01 ')
                                if bitmap_constructor and name not in {'OPTIONEN.TOptionenform.InitializeOptionsWindow', 'SCHIRM.THauptschirm.InitializeMainWindowControls', 'START.TStartform.InitializeStartWindow', 'SCHLUSS.TSchlussform.InitializeEndingWindow'} and length == 0:
                                    self.assertEqual(at, (offset if image is native else entry) - 1)
                            self.assertEqual(texts[0], texts[1])
                            literals.append(texts[0])
                            fields.update((position, position + 1))
                        elif ins.operands[1].imm >= 0x3E6A:
                            address = ins.operands[1].imm
                    if address is not None:
                        symbol, addend = bindings[address]
                        target_owner, target = symbols[symbol]
                        self.assertEqual(target_owner, data_owner)
                        self.assertEqual(int.from_bytes(actual[position:position + 2], 'little'), target + addend)
                        fields.update((position, position + 1))
                        totals['data'] += 1
                self.assertEqual(literals, expected_literals)
                totals['literal'] += len(literals)
                self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                                 bytes(v for i, v in enumerate(reference) if i not in fields))
                if (name in checked_heads or name.startswith(('HIGHSCOR.THighScoreCategory', 'OBJEKT.UpdateActorNegative', 'WORLDOBJ.AdjustActorBalance', 'DATEN.AreMapTileLayersClear', 'ANIM.MatchesActorStepTerrain', 'SCHLUSS.TEnding', 'MAP.TryLevelTerrainEdge', 'WORLDOBJ.TryPlaceConstructionLine', 'DARSTELL.RotateTileKindAndFrame', 'SCHLUSS.MergeRegions', 'WORLDOBJ.UpdateCellRegionMembership', 'TIMEEVNT.AdvanceTimedEvents', 'INFOBOXU.TInfobox2.DrawInfoGroup', 'DATEN.GetTileStatisticsCategory'))
                        or (name.startswith('START.TStart') and any(ins.disp == 0x66CA for ins in instructions))
                        or name == 'OPTIONEN.TOptionenform.InitializeOptionsWindow'):
                    address = (checked_heads[name] if name in checked_heads else
                               0x65E8 if name.startswith('INFOBOXU.TInfobox2.DrawInfoGroup') else
                               0x7372 if name == 'DATEN.GetTileStatisticsCategory' else
                               0x6536 if name == 'TIMEEVNT.AdvanceTimedEvents' else
                               0x5528 if name in ('SCHLUSS.MergeRegions', 'WORLDOBJ.UpdateCellRegionMembership') else
                               0x54F2 if name == 'DARSTELL.RotateTileKindAndFrame' else
                               0x5508 if name == 'WORLDOBJ.TryPlaceConstructionLine' else
                               0x5500 if name == 'MAP.TryLevelTerrainEdge' else
                               0x6EEE if name.startswith('SCHLUSS.TEnding') else
                               0x66CA if name.startswith('START.TStart') else
                               0x3C2E if name == 'ANIM.MatchesActorStepTerrain' else
                               0x551C if name == 'DATEN.AreMapTileLayersClear' else
                               0x6F2C if name == 'WORLDOBJ.AdjustActorBalance' else
                               0x6FD6 if name.startswith('OBJEKT.') else
                               0x54FC if name == 'OPTIONEN.TOptionenform.InitializeOptionsWindow' else 0x6EE8)
                    operand = next(ins for ins in instructions if ins.disp == address)
                    position = operand.address + operand.disp_offset
                    wrong = bytearray(actual)
                    value = int.from_bytes(wrong[position:position + 2], 'little')
                    wrong[position:position + 2] = (value + 2).to_bytes(2, 'little')
                    with self.assertRaises(AssertionError):
                        _assert_data_operands(instructions, wrong)
                totals['fixed'] += size - len(fields)
        self.assertEqual(dict(totals), {'far': 1842, 'near': 74, 'data': 1520, 'literal': 219, 'class': 84, 'calendar': 1, 'fixed': 59485, 'import': 13, 'case_table': 133, 'mapped_tail': 3})
        for obsolete in ('DrawBitmapButtonBase', 'HandleButtonMouseDownBase', 'HandleButtonMouseUpBase',
                         'NotifySliderArrowPressBase', 'NotifySliderReleaseBase', 'NotifySliderPageStepBase', 'DrawControlBase',
                         'DrawBitmapToggleBase', 'NotifyToggleStateBase', 'DrawTextInputBase', 'DrawBitmapListBase', 'NotifyListSelectionBase',
                         'HandleListPointerEventBase'):
            self.assertNotIn(obsolete, symbols)
        for caller_name, target_name, native_segment, native_site, data_name, native_data in (
                ('GAMELOAD.ReleaseGameSession', 'KOMPASS.TKompassform.ReleaseCompassWindowResources', 6, 0x3A0B, 'CompassFormPtr', 0x6620),
                ('MODEBAR.ToggleSelectedModeButton', 'UEMAP2.TUebersichtsmap2.ActivateOverviewWindow', 2, 0x2E6D, 'OverviewMapFormPtr', 0x723A)):
            with self.subTest(caller=caller_name):
                caller_owner, caller_entry = symbols[caller_name]
                caller = next(f for f in decompile.discover(rebuilt.segments[caller_owner])
                              if f.offset == caller_entry)
                sites = [site for (owner, site), target in actual_calls.items()
                         if owner == caller_owner and caller_entry <= site < caller_entry + caller.size
                         and target == symbols[target_name]]
                self.assertEqual(len(sites), 1)
                self.assertEqual(native.segments[native_segment].at(native_site - 6, 6),
                                 bytes.fromhex('c43e') + struct.pack('<H', native_data) + bytes.fromhex('0657'))
                self.assertEqual(rebuilt.segments[caller_owner].at(sites[0] - 6, 6),
                                 bytes.fromhex('c43e') + struct.pack('<H', symbols[data_name][1]) + bytes.fromhex('0657'))
        text_calls = [(owner, site) for (owner, site), target in actual_calls.items()
                      if target == symbols['SCHLUSS.TSchlussform.LoadEndingText']]
        self.assertEqual(len(text_calls), 1)
        caller_owner, caller_entry = symbols['SCHLUSS.TSchlussform.InitializeEndingWindow']
        self.assertEqual(text_calls[0][0], caller_owner)
        self.assertGreater(text_calls[0][1], caller_entry)
        self.assertEqual(native.segments[13].at(0x0E00 - 5, 5), bytes.fromhex('c47e060657'))
        self.assertEqual(rebuilt.segments[caller_owner].at(text_calls[0][1] - 5, 5), bytes.fromhex('c47e060657'))
        initializer = symbols['SCHIRM.THauptschirm.InitializeMainWindowControls']
        native_sites = [site for site, target in native_calls.items() if target == (4, 0x2501)]
        actual_sites = [site for site, target in actual_calls.items() if target == initializer]
        self.assertEqual((len(native_sites), len(actual_sites)), (1, 1))
        packets = []
        for image, (code_owner, site) in ((native, native_sites[0]), (rebuilt, actual_sites[0])):
            packets.append(image.segments[code_owner].at(site - 6, 6))
        inputs = list(decompile.engine().disasm(packets[0], 0))
        _assert_data_operands(inputs, packets[1])
        fields = _data_operand_bytes(inputs)
        self.assertEqual(bytes(v for i, v in enumerate(packets[1]) if i not in fields),
                         bytes(v for i, v in enumerate(packets[0]) if i not in fields))
        for obsolete in ('KOMPASS.Far56CE', 'KOMPASS.Far20C4', 'UEMAP2.Far201C', 'UEMAP2.Far17E1', 'ANIM.Far68B9', 'ANIM.Far68F9'):
            self.assertNotIn(obsolete, symbols)
        highscor_owner = symbols['HELP.THelpform.ShowContextHint'][0]
        date_methods = dict(decompile.published_methods(rebuilt.segments[highscor_owner], 'TDateimenue'))
        initializer = next(f for f in decompile.discover(rebuilt.segments[highscor_owner])
                           if f.offset == date_methods['FormShow'])
        instructions = list(decompile.engine().disasm(
            rebuilt.segments[highscor_owner].at(initializer.offset, initializer.size), 0))
        receivers = [index for index, ins in enumerate(instructions)
                     if ins.mnemonic == 'add' and ins.op_str == 'di, 0x293' and index >= 3
                     and instructions[index - 3].mnemonic == 'mov'
                     and instructions[index - 3].operands[1].type == X86_OP_IMM
                     and instructions[index + 3].mnemonic == 'lcall']
        self.assertEqual(len(receivers), 1)
        argument = instructions[receivers[0] - 3]
        self.assertEqual(argument.mnemonic, 'mov')
        self.assertEqual(argument.operands[1].type, X86_OP_IMM)
        vmt = argument.operands[1].imm
        self.assertEqual(rebuilt.data_segment().at(vmt, 8), native.data_segment().at(0x178A, 8))
        providers = []
        for segment, offset in _table_targets(native, 0x178A, 7):
            row = metadata['MAIN', segment * 0x10000 + offset]
            providers.append(symbols[Path(row['file']).stem.upper() + '.' + row['symbol']])
        self.assertEqual(_table_targets(rebuilt, vmt, 7), providers)
        self.assertEqual(providers[-1], symbols['DATMENU.TFileList.HandlePointerEvent'])

        for image, calls, targets, global_slot in (
                (native, native_calls, {(8, 0x0E03): 'save', (8, 0x0F27): 'load'}, 0x6600),
                (rebuilt, actual_calls, {symbols['DATMENU.TDateimenue.ActivateFileMenuSave']: 'save',
                                         symbols['DATMENU.TDateimenue.LoadSelectedFileMenuGame']: 'load'}, symbols['FileMenuStorage'][1])):
            receivers = collections.Counter()
            for (owner, site), target in calls.items():
                if target not in targets:
                    continue
                data = image.segments[owner].data
                if data[site - 5:site] == bytes.fromhex('c47e060657'):
                    receivers[targets[target], 'self'] += 1
                else:
                    self.assertEqual(data[site - 6:site], b'\xc4\x3e' + struct.pack('<H', global_slot) + b'\x06\x57')
                    receivers[targets[target], 'global'] += 1
            self.assertEqual(receivers, {('save', 'self'): 3, ('save', 'global'): 1,
                                         ('load', 'self'): 3, ('load', 'global'): 1})

    def test_pascal_initializers_use_native_hide_and_dimension_setters(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        calls = [decompile.internal_call_address_targets(image) for image in (native, rebuilt)]
        owner, entry = symbols['GELDMENU.TGeldmenuform.InitializeFinanceWindow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        setters = {0x17BF, 0x17E1}
        native_setters = [target[1] for (segment, site), target in sorted(calls[0].items())
                          if segment == 14 and 0x2E6C <= site < 0x38D2
                          and target[0] == 29 and target[1] in setters]
        controls_owner = symbols['CONTROLS.FindControl'][0]
        actual_setters = [target[1] for (segment, site), target in sorted(calls[1].items())
                          if segment == owner and entry <= site < entry + size
                          and target[0] == controls_owner and target[1] in setters]
        self.assertEqual(len(native_setters), 8)
        self.assertEqual(actual_setters, native_setters)
        owner = symbols['HELP.THelpform.CollapseControlHeight'][0]
        methods = dict(decompile.published_methods(rebuilt.segments[owner], 'TDateimenue'))
        entry = methods['FormShow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        actual = [target for (segment, site), target in sorted(calls[1].items())
                  if segment == owner and entry <= site < entry + size]
        self.assertEqual(calls[0][8, 0x12CD], (8, 0x3EAD))
        self.assertEqual(actual[:2], [symbols['SCHIRM.PauseMainAnimationTimer'], symbols['HELP.THelpform.CollapseControlHeight']])

    def test_state_file_controllers_match_complete_bodies_and_named_hook_packets(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_segment = _linked_symbols()
        metadata = load_metadata(ROOT)
        native_calls, calls = [decompile.internal_call_address_targets(image)
                               for image in (native, rebuilt)]
        hook_vas = {0x03AFF, 0x03B06, 0x338F6, 0x338FD, 0x43F47, 0x43F4E,
                    0x53E3A, 0x53E41, 0x81564, 0x8156B, 0x143145, 0x14314C}
        checked_hooks = set()
        game_calls = system_calls = fixed_bytes = 0
        empty = bytes.fromhex('5589e5c9ca0400')
        for start, size, count in ((0x2A19, 405, 158), (0x2BAE, 452, 177)):
            with self.subTest(controller=hex(start)):
                owner, entry = symbols['MONITOR.' + metadata['MAIN', 0x90000 + start]['symbol']]
                self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry), size)
                reference = native.segments[9].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual((len(instructions), sum(i.size for i in instructions)), (count, size))
                addresses = {i.disp for i in instructions if i.disp_size and '[' in i.op_str
                             and not any(r in i.op_str for r in ('bp', 'es:', 'cs:', 'ss:'))}
                self.assertEqual(addresses, {0x6516, 0x6532, 0x6F04, 0x723A})
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic != 'lcall':
                        continue
                    segment, target_entry = native_calls[9, start + ins.address]
                    va = segment * 65536 + target_entry
                    if segment == 33:
                        target = (symbols['SYSTEM.$CODE'][0], target_entry)
                        system_calls += 1
                    else:
                        row = metadata['MAIN', va]
                        unit = Path(row['file']).stem.upper()
                        target = symbols[unit + '.' + row['symbol']]
                        game_calls += 1
                    self.assertEqual(calls[owner, entry + ins.address], target)
                    fields.update(range(ins.address + 1, ins.address + 5))
                    if va not in hook_vas:
                        continue
                    checked_hooks.add(va)
                    self.assertEqual(actual[ins.address - 6:ins.address + 1],
                                     bytes.fromhex('8dbe80fe16579a'))
                    row = metadata['MAIN', va]
                    hook_prefix = 'Read' if start == 0x2A19 else 'Write'
                    hook_name = row['symbol']
                    self.assertTrue(hook_name.startswith(hook_prefix) and hook_name.endswith('StateHook'))
                    self.assertEqual(row['binding_history'][-1]['replacement']['symbol'], hook_prefix + 'StateHook')
                    self.assertEqual(rebuilt.segments[target[0]].at(target[1], 7), empty)
                    self.assertIn(row['size'], (6, 7))
                    self.assertEqual(native.segments[segment].at(target_entry, row['size']), empty[:row['size']])
                    if row['size'] == 6:
                        self.assertEqual(len(native.segments[segment].data), target_entry + 6)
                        self.assertGreaterEqual(native.native.segment_records[segment].min_allocation,
                                                target_entry + 7)
                    self.assertTrue(any(re.fullmatch(rf'procedure {hook_name}\b.*', d, re.S)
                                        for d, _ in _segment_routines(segment)))
                    interface = (ROOT / row['file']).read_text(encoding='latin-1').split('\nimplementation')[0]
                    self.assertIn('\nprocedure ' + hook_name + '(var StateFile: file);', interface)
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
                fixed_bytes += size - len(fields)
        self.assertEqual(checked_hooks, hook_vas)
        self.assertEqual((game_calls, system_calls, fixed_bytes), (52, 12, 585))
        self.assertEqual(data_segment, rebuilt.data_segment().index)
        self.assertEqual(_game_pool_base(rebuilt.data_segment().data), 0x40)
        self.assertEqual(rebuilt.data_segment().at(0x4E, 6), native.data_segment().at(0x4E, 6))

    def test_region_state_file_arguments_preserve_native_stack_packets(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        calls = [decompile.internal_call_address_targets(image) for image in (native, rebuilt)]
        for name, native_entry, native_site, caller in (
                ('ReadRegionState', 0x32B5, 0x2A7A, 'MONITOR.LoadSavedGame'),
                ('WriteRegionState', 0x32DF, 0x2C0E, 'MONITOR.SaveGameToFile')):
            with self.subTest(name=name):
                target = symbols['SCHLUSS.' + name]
                self.assertEqual([site for site, value in calls[0].items() if value == (13, native_entry)],
                                 [(9, native_site)])
                sites = [site for site, value in calls[1].items() if value == target]
                self.assertEqual(len(sites), 1)
                owner, site = sites[0]
                caller_owner, entry = symbols[caller]
                self.assertEqual(owner, caller_owner)
                function = next(f for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
                self.assertTrue(entry <= site - 6 < site + 5 <= entry + function.size)
                expected = native.segments[9].at(native_site - 6, 11)
                actual = rebuilt.segments[owner].at(site - 6, 11)
                self.assertEqual(expected[:7], bytes.fromhex('8dbe80fe16579a'))
                self.assertEqual(actual[:7], expected[:7])

    def test_house_save_sequence_keeps_reopen_append_and_header_bytes(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure SaveGameToFile('))
        self.assertIn('Rewrite(StateFile, 1);\n      BlockWrite(StateFile, DATEN.GameSaveVersionBytes, 6);', body)
        self.assertIn('STATEIO.WriteCoreGameState(StateFile);', body)
        self.assertIn('SCHLUSS.WriteRegionState(StateFile);', body)
        self.assertIn('Close(StateFile);\n    Reset(StateFile, 1);\n    Seek(StateFile, FileSize(StateFile));', body)
        self.assertIn('\n  WriteNewsMonitorState(StateFile);', body)
        self.assertIn('Main.WriteMainWindowState(StateFile);', body)
        self.assertEqual(body.count('Close(StateFile);'), 2)
        self.assertLess(body.index('Seek(StateFile, FileSize(StateFile));'), body.index('\n  WriteNewsMonitorState(StateFile);'))
        self.assertNotIn('BlockRead', body)

    def test_house_load_sequence_keeps_header_and_file_receiver_order(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure LoadSavedGame('))
        self.assertIn('FileName: string', body)
        self.assertIn('Assign(StateFile, FileName);\n  Reset(StateFile, 1);\n  BlockRead(StateFile, Header, 6);', body)
        self.assertIn('STATEIO.ReadCoreGameState(StateFile);', body)
        self.assertIn('SCHLUSS.ReadRegionState(StateFile);', body)
        self.assertIn('\n  ReadNewsMonitorState(StateFile);', body)
        self.assertIn('Main.ReadMainWindowState(StateFile);', body)
        self.assertEqual(body.count('Close(StateFile);'), 1)
        self.assertLess(body.index('\n  ReadNewsMonitorState(StateFile);'), body.index('ReadMainWindowState'))
        self.assertNotIn('Rewrite', body)


    def test_house_image_button_keeps_shared_latch_and_relative_cursor(self) -> None:
        body = next(b for d, b in _segment_routines(9) if d.startswith('procedure HandleMonitorTitleMouseDown('))
        self.assertIn('if MAP.NewsVideoPlaying = 1 then', body)
        self.assertIn('IsMonitorControlHit(X, Y, MonitorRegionTitleClose) and (MAP.NewsMonitorInputReady = 1)', body)
        self.assertIn('IsMonitorControlHit(X, Y, MonitorRegionTitleBar) and (MAP.NewsMonitorInputReady = 1)', body)
        self.assertIn('Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;', body)
        self.assertIn('TV.tvleiimage.Canvas.Handle;', body)
        self.assertIn('WinProcs.GetCursorPos(DragOffset);', body)
        self.assertIn('DragOffset.X := DragOffset.X - TV.Left;', body)
        self.assertIn('DragOffset.Y := DragOffset.Y - TV.Top;', body)
        self.assertIn('TV.ClientHeight := MonitorTitleBarHeight;', body)
        self.assertTrue(body.endswith('  MAP.NewsMonitorInputReady := 0;\nend;'))

    def test_stock_typinfo_source_claims_stay_retired(self) -> None:
        import gen_rebrew_functions
        from rebrew.metadata.functions import load_metadata
        from rebrew.metadata.binding_history import retired_binding
        metadata = load_metadata(ROOT)
        rows = {row['va']: row for row in gen_rebrew_functions.rows()}
        for offset in (0x392d, 0x3a96, 0x3ae1, 0x3b71, 0x3bf1, 0x3c4b,
                       0x3cba, 0x3d32, 0x3dca, 0x3e2a):
            va = 9 * 65536 + offset
            stored = metadata[('MAIN', va)]
            if retired_binding(stored):
                self.assertEqual(rows[va]['identity'], {})
                self.assertTrue(stored['note'].startswith('Stock Delphi 1 TypInfo.'))
                self.assertEqual(rows[va]['fields']['note'], stored['note'])
                self.assertNotIn('file', stored)

    def test_credit_launcher_uses_the_code_vmt_and_existing_pointer_slot(self) -> None:
        import decompile
        image = _image()
        self.assertIn(b'TCreditform', image.segments[6].data[0x3b22:0x3c42])
        record = next(r for r in decompile.relocation_records(image) if r[:4] == (12, 2, 0, 0x1bd))
        self.assertEqual(record[4] - 1, 6)
        body = next(b for d, b in _segment_routines(12) if d.startswith('procedure TOptionsCreditsButton.Activate;'))
        # DS:74CA is Forms.Application, the library's own variable.
        self.assertIn('MAP.MapWorkspacePointers[MAP.CreditWindowSlot] := Pointer(TCreditform.Create(Application));', body)
        self.assertEqual(0x71f2 + 16 * 4, 0x7232)
        self.assertIn('CREDIT.TCreditform(MAP.MapWorkspacePointers[MAP.CreditWindowSlot]).ShowCredits;', body)
        rebuilt = decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['OPTIONEN.TOptionsCreditsButton.Activate']
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 49)
        reference = image.segments[12].at(0x1AB, 49)
        actual = rebuilt.segments[owner].at(entry, 49)
        instructions = list(decompile.engine().disasm(reference, 0))
        fields = _data_operand_bytes(instructions)
        _assert_data_operands(instructions, actual)
        calls = decompile.internal_call_address_targets(rebuilt)
        self.assertEqual(calls[owner, entry + 0x16], (symbols['FORMS.$CODE'][0], 0x24BA))
        self.assertEqual(calls[owner, entry + 0x28], symbols['CREDIT.TCreditform.ShowCredits'])
        for at in (0x16, 0x28):
            fields.update(range(at + 1, at + 5))
        for candidate, code_owner, offset in ((image, 12, 0x1AB), (rebuilt, owner, entry)):
            data = candidate.segments[code_owner].data
            selector = _internal_selector_sites(candidate, code_owner)[offset + 0x12]
            self.assertEqual(selector, 6 if candidate is image else symbols['CREDIT.TCreditform.ShowCredits'][0])
            vmt = struct.unpack_from('<H', data, offset + 0xF)[0]
            class_name = struct.unpack_from('<H', candidate.segments[selector].data, vmt - 24)[0]
            self.assertEqual(candidate.segments[selector].at(class_name, 12), b'\x0bTCreditform')
        fields.update((0xF, 0x10, 0x12, 0x13))
        self.assertEqual(bytes(value for at, value in enumerate(actual) if at not in fields),
                         bytes(value for at, value in enumerate(reference) if at not in fields))

    def test_house_close_keeps_visibility_gate_and_unconditional_sound_tail(self) -> None:
        body = _german(next(b for d, b in _segment_routines(9) if d == 'procedure CloseNewsMonitor;'))
        self.assertIn('if TV.Visible then', body)
        for field in ('tvimage', 'tvleiimage'):
            for dimension in ('Height', 'Width'):
                self.assertIn(f'TV.{field}.{dimension} := 0;', body)
        self.assertIn('TV.ClientWidth := 0;\n    TV.ClientHeight := 0;', body)
        self.assertIn('if MAP.NewsVideoPlaying <> 0 then', body)
        self.assertIn('PlaySoundEffect(SoundWindowClose);', body)
        self.assertIn('end;\n  DATEN.NewsAudioAndPauseFlags[DATEN.GamePausedForNewsFlag] := 0;\n  if DATEN.GameFeatureFlags[DATEN.FeatureSoundEffects] <> 0 then', body)
        self.assertEqual(body.count('SetWaveOutputVolume(MAP.WaveEffectsVolume);'), 2)

    def test_option_close_keeps_native_sequence_and_both_pointer_callers(self) -> None:
        body = _german(next(b for d, b in _segment_routines(12) if d.startswith('procedure TOptionenform.CloseOptionsWindow;')))
        expected = ['Hide;', 'DATEN.RestoreWindowEnabledStates;', 'DeactivateModeButton(ModeButtonOptions);',
                    'ReleaseOptionsBitmaps;', 'SCHIRM.ResumeMainAnimationTimer;',
                    'TForm(MAP.MainScreenFormPtr).SetFocus;', 'Close;']
        self.assertEqual([line.strip() for line in body.splitlines()[2:-1]], expected)
        for offset in (0x151, 0x163):
            body = next(b for d, b in _segment_routines(12) if _native_symbols()[12, offset] in d)
            self.assertIn('MAP.OptionsFormSlot.FormPtr', body)
            self.assertIn('TOptionenform(MAP.OptionsFormSlot.FormPtr).CloseOptionsWindow;', body)
            self.assertNotIn('Pad66CA', body)


    def test_option_animation_controls_keep_flags_and_peer_offsets(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        for offset, flags, peers in ((0x656, (1, 0), (0x2d18, 0x2e30)),
                                     (0x6ba, (0, 1), (0x2c00, 0x2e30)),
                                     (0x71e, (0, 0), (0x2c00, 0x2d18))):
            instructions = decompile.procedure_body(image.segments[12], functions[offset])
            self.assertEqual([i.op_str for i in instructions if i.mnemonic == 'mov' and i.op_str.startswith('byte ptr [0x5')],
                             [f'byte ptr [0x58], {flags[0]}', f'byte ptr [0x59], {flags[1]}'])
            self.assertEqual([i.op_str for i in instructions if i.mnemonic == 'add'],
                             [f'di, {peer:#x}' for peer in peers])
            self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '4'))
        instructions = decompile.procedure_body(image.segments[12], functions[0x5cb])
        self.assertEqual(sum(i.mnemonic == 'cmp' and i.op_str == 'byte ptr [0x55], 0' for i in instructions), 2)
        body = next(b for d, b in _segment_routines(12) if 'TOptionsAnimationsEnabledToggle.Activate' in d)
        if 'ANIM.ShowFilteredActorKinds' in body:
            self.assertIn('DATEN.ActorProcessingOptions.AnimationsEnabled := Selected;', body)
            self.assertIn('ANIM.HideFilteredActorKinds;', body)
            self.assertIn('ANIM.RenderAnimationFrame', body)
            self.assertIn('SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;', body)

    def test_option_music_selector_preserves_receiver_and_literal(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        for ordinal, offset in enumerate((0x44f, 0x464, 0x479, 0x48e, 0x4a3, 0x4b8, 0x4cd), 1):
            instructions = decompile.procedure_body(image.segments[12], functions[offset])
            self.assertEqual((instructions[2].mnemonic, instructions[2].op_str), ('push', str(ordinal)))
            self.assertEqual((instructions[4].mnemonic, instructions[4].op_str), ('add', 'di, 0x10f'))
            self.assertEqual((instructions[7].mnemonic, instructions[7].op_str), ('call', '0x2b7'))
            self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '4'))
            name = _native_symbols()[12, offset]
            decl, body = next(row for row in _segment_routines(12)
                                if name in row[0])
            self.assertIn(f'SelectMusicTrack({ordinal}, Selected);', body)
            self.assertTrue(decl.endswith('.Activate;'))
        helper = decompile.procedure_body(image.segments[12], functions[0x2b7])
        self.assertEqual((helper[-1].mnemonic, helper[-1].op_str), ('ret', '6'))
        self.assertIn('byte ptr es:[di], 0', [i.op_str for i in helper])

    def test_house_reset_sequence_uses_verified_chain_targets(self) -> None:
        import decompile
        image = _image()
        targets = {}
        code = image.segments[9].data
        for segment, atype, rtype, head, target, _ in decompile.relocation_records(image):
            if segment != 9 or atype != 2 or rtype & 7:
                continue
            sites = decompile.chained_head_call_sites(code, head)
            if head >= 3 and code[head - 3] == 0x9a:
                sites = [head - 3] + sites
            for site in sites:
                if site in (0x2a08, 0x2a0d, 0x2a12):
                    targets[site] = (target - 1, int.from_bytes(code[site + 1:site + 3], 'little'))
        self.assertEqual(targets, {0x2a08: (0, 0x1ea0), 0x2a0d: (2, 0xf96), 0x2a12: (17, 2)})
        body = _german(next(body for decl, body in _segment_routines(9)
                            if decl == 'procedure InitializeSessionOptions;'))
        self.assertIn('STATEIO.InitializeGameOptions; ResetSessionFlags; ANIM.ClearMissHolidayActorSpawned;',
                      ' '.join(body.split()))


    def test_house_event_signature_preserves_native_twenty_byte_frame(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0xa54])
        reads = set()
        for ins in instructions:
            match = re.search(r'(byte|word) ptr \[bp \+ (0x[0-9a-f]+|[0-9]+)\]', ins.op_str)
            if match:
                reads.add((int(match[2], 0), match[1]))
        self.assertEqual(reads, {(24, 'word'), (22, 'word'), (20, 'word'),
                                (16, 'word'), (18, 'word'), (12, 'word'),
                                (14, 'word'), (8, 'word'), (10, 'word'), (6, 'byte')})
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '0x14'))
        decl, body = next(row for row in _segment_routines(9)
                            if row[0].startswith('procedure QueueNewsMessage('))
        self.assertIn('MessageKind, FirstNameIndex, SecondNameIndex: Word; '
                      'FirstAmount, SecondAmount, EventPoint: LongInt; CenterOnEvent: Boolean',
                      ' '.join(decl.split()))
        self.assertTrue(body.startswith(decl + '\n'))
        for field, parameter in (('FirstNameIndex', 'FirstNameIndex'), ('SecondNameIndex', 'SecondNameIndex'),
                                 ('FirstAmount', 'FirstAmount'), ('SecondAmount', 'SecondAmount'),
                                 ('EventPoint', 'EventPoint'), ('Kind', 'MessageKind')):
            self.assertIn(f'Queue^[MAP.SelectedNewsIndex].{field} := {parameter};', ' '.join(body.split()).replace('] .', '].'))
        self.assertIn('MAP.NewsCenterOnEvent := Ord(CenterOnEvent);', ' '.join(body.split()).replace('] .', '].'))


    def test_tv_drag_and_keyboard_forwarding_match_complete_native_bodies(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner = symbols['MONITOR.$CODE'][0]
        methods = dict(decompile.published_methods(rebuilt.segments[owner], 'TFernseher'))
        info_owner = symbols['INFOBOXU.$CODE'][0]
        info_methods = dict(decompile.published_methods(rebuilt.segments[info_owner], 'TInfobox2'))
        keyboard = methods['FormKeyDown']
        self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == keyboard), 373)
        native_calls, calls = [decompile.internal_call_address_targets(image)
                               for image in (native, rebuilt)]
        native_imports, imports = [_far_ordinal_import_sites(image) for image in (native, rebuilt)]
        providers = {(9, 0x26F6): (owner, keyboard),
                     (7, 0x1EE0): symbols['TInfobox2.HideInfoBox'],
                     (9, 0x1939): symbols['MONITOR.HandleMonitorTitleMouseDown'],
                     (9, 0x1A4B): symbols['MONITOR.HandleMonitorTitleMouseUp'],
                     (6, 0x0F19): symbols['MaxInt32'], (6, 0x0F53): symbols['MinInt32']}
        for offset in (0x177B, 0x179D, 0x17E1):
            provider = (symbols['CONTROLS.$CODE'][0], offset)
            providers[29, offset] = provider
            self.assertEqual(rebuilt.segments[provider[0]].at(provider[1], 34),
                             native.segments[29].at(offset, 34))
        for offset, name in ((0x0F19, 'MaxInt32'), (0x0F53, 'MinInt32')):
            segment, entry = symbols[name]
            self.assertEqual(rebuilt.segments[segment].at(entry, 58), native.segments[6].at(offset, 58))
        checked_calls = checked_imports = fixed_bytes = 0
        for cls, method, native_owner, start, size, count in (
                ('TFernseher', 'tvleiimageMouseDown', 9, 0x288F, 147, 45),
                ('TFernseher', 'tvleiimageMouseUp', 9, 0x2922, 51, 17),
                ('TFernseher', 'tvleiimageMouseMove', 9, 0x2955, 141, 57),
                ('TInfobox2', 'FormKeyDown', 7, 0x284B, 116, 44)):
            with self.subTest(method=method):
                owner = symbols['MONITOR.$CODE'][0] if cls == 'TFernseher' else info_owner
                entry = (methods if cls == 'TFernseher' else info_methods)[method]
                self.assertEqual(next(f.size for f in decompile.discover(rebuilt.segments[owner])
                                      if f.offset == entry), size)
                reference = native.segments[native_owner].at(start, size)
                actual = rebuilt.segments[owner].at(entry, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual((len(instructions), sum(ins.size for ins in instructions)), (count, size))
                fields = _data_operand_bytes(instructions)
                _assert_data_operands(instructions, actual)
                for ins in instructions:
                    if ins.mnemonic != 'lcall':
                        continue
                    imported = native_imports.get((native_owner, start + ins.address + 1))
                    if imported:
                        self.assertEqual(imported, ('USER', 17))
                        self.assertEqual(imports[owner, entry + ins.address + 1], imported)
                        checked_imports += 1
                    else:
                        target = native_calls[native_owner, start + ins.address]
                        self.assertEqual(calls[owner, entry + ins.address], providers[target])
                        checked_calls += 1
                    fields.update(range(ins.address + 1, ins.address + 5))
                self.assertEqual(bytes(v for at, v in enumerate(actual) if at not in fields),
                                 bytes(v for at, v in enumerate(reference) if at not in fields))
                fixed_bytes += size - len(fields)
                self.assertNotRegex(_method(cls, method)[1],
                                    r'\basm\b|\binline\s*\(')
        self.assertEqual((checked_calls, checked_imports, fixed_bytes), (13, 2, 387))

    def test_house_drag_keeps_cursor_fields_and_longint_clamps(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x2955])
        self.assertIn('byte ptr [bp + 0xe], 8', [ins.op_str for ins in instructions])
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '0xe'))
        body = _method('TFernseher', 'tvleiimageMouseMove')[1]
        self.assertIn('ssLeft in Shift', body)
        self.assertIn('WinProcs.GetCursorPos(TitleDragCursor);', body)
        self.assertEqual(body.count('MaxInt32(0, LongInt('), 2)
        for axis, extent, dimension in (('Left', 'DisplayWidth', 'Width'),
                                         ('Top', 'DisplayHeight', 'Height')):
            clamp = f'{axis} := Integer(MinInt32(LongInt(Integer(MAP.{extent}) - {dimension}),'
            self.assertEqual(body.count(clamp), 1)
        self.assertNotIn('FarF19', body)
        self.assertNotIn('FarF53', body)
        form = (ROOT / 'src/main/MONITOR.PAS').read_text()
        self.assertIn('    TitleDragging: Byte;\n'
                      '    TitleDragAnchor, TitleDragCursor: WinTypes.TPoint;\n'
                      '    TitleExpandedHeight: Integer;\n'
                      '    TitleCollapsed: Byte;\n', form)
        gfx = {f.offset: f for f in decompile.discover(image.segments[6])}
        for offset in (0xf19, 0xf53):
            callee = decompile.procedure_body(image.segments[6], gfx[offset])
            self.assertEqual((callee[-1].mnemonic, callee[-1].op_str), ('retf', '8'))


    def test_house_hit_test_keeps_signed_index_and_native_bounds_words(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x1599])
        self.assertIn('al, byte ptr [bp + 4]', [ins.op_str for ins in instructions])
        addresses = [ins.disp for ins in instructions if ins.mnemonic == 'push' and ins.disp >= 0x1a00]
        self.assertEqual(addresses, [0x1a52, 0x1a54, 0x1a56, 0x1a58])
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('ret', '6'))
        decl, body = next(row for row in _segment_routines(9)
                            if row[0].startswith('function IsMonitorControlHit('))
        self.assertIn('Region: ShortInt): Boolean;', decl)
        shared = (ROOT / 'src/main/MONITOR.PAS').read_text()
        self.assertIn('Bounds: TSharedMonitorControlBounds absolute KOMPASS.Data1A00_0000;', shared)
        self.assertIn('  TSharedMonitorBounds = packed record MinX, MinY, MaxX, MaxY: SmallInt; end;\n'
                      '  TSharedMonitorControlBounds = packed record\n'
                      '    LeadingTableBytes: array[0..81] of Byte;\n'
                      '    Regions: array[0..6] of TSharedMonitorBounds;\n', shared)
        self.assertIn('Bounds.Regions[Region].MinX', body)
        self.assertLessEqual(82 + 7 * 8, 142)


    def test_option_flag_update_keeps_native_byte_cells(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        instructions = decompile.procedure_body(image.segments[12], functions[0x637])
        operands = [ins.op_str for ins in instructions]
        self.assertIn('byte ptr [0x65], al', operands)
        self.assertIn('byte ptr [0x133c], 1', operands)
        self.assertIn('byte ptr es:[di + 0x10f], 0', operands)
        body = next(body for decl, body in _segment_routines(12)
                    if decl.startswith('procedure TOptionsDisastersEnabledToggle.Activate;'))
        self.assertIn('GameFeatureFlags[FeatureDisasters] := Selected;', body)
        self.assertIn('if Selected = 0 then', body)
        self.assertIn('PlayerRatingPenaltyFlag := 1;', body)
        self.assertEqual(0x12ca + 0x72, 0x133c)


    def test_option_control_handoff_keeps_native_byte_and_enabled_calls(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        instructions = decompile.procedure_body(image.segments[12], functions[0x175])
        self.assertIn('byte ptr es:[di + 0xc8c], 1', [ins.op_str for ins in instructions])
        targets = decompile.internal_call_address_targets(image)
        self.assertEqual(targets[(12, 0x17e)], (8, 0x2579))
        self.assertEqual(targets[(12, 0x195)], (29, 0x1cb8))
        self.assertEqual(targets[(12, 0x1a2)], (29, 0x1cb8))
        body = next(body for decl, body in _segment_routines(12)
                    if decl.startswith('procedure TOptionsScoresButton.Activate;'))
        self.assertIn('HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).ShowHighScoreWindow;', body)
        self.assertIn('HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).ReturnToOptions := 1;', body)
        self.assertIn('TControl(MAP.HighscoreFormPtr).Enabled := True;', body)
        self.assertIn('TControl(MAP.OptionsFormSlot.FormPtr).Enabled := False;', body)


    def test_option_pointer_forwarder_keeps_native_stack_contract(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        caller = decompile.procedure_body(image.segments[12], functions[0x163])
        callee = decompile.procedure_body(image.segments[12], functions[0xe80])
        self.assertIn('di, ptr [0x6edc]', [ins.op_str for ins in caller])
        self.assertIn('di, ptr [bp + 6]', [ins.op_str for ins in callee])
        self.assertEqual((callee[-1].mnemonic, callee[-1].op_str), ('retf', '4'))
        body = next(body for decl, body in _segment_routines(12)
                    if decl.startswith('procedure TOptionsDoneButton.Activate;'))
        self.assertIn('MAP.OptionsFormSlot.FormPtr', body)
        self.assertIn('TOptionenform(MAP.OptionsFormSlot.FormPtr).CloseOptionsWindow;', body)
        self.assertEqual(0x6ed4 + 8, 0x6edc)


    def test_house_conditional_stop_preserves_recheck_and_word_cleanup(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x26b7])
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('ret', '2'))
        body = _method('TFernseher', 'FormKeyDown')[0]
        self.assertIn('if MAP.NewsVideoPlaying = 1 then\n    begin\n      StopMonitorVideo;\n      if MAP.NewsSpeechOpen = 1 then', body)
        self.assertIn('TV.MediaPlayer2.Close;', body)
        self.assertIn('MAP.NewsSpeechOpen := 0;', body)


    def test_house_tv_close_keeps_native_component_calls(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x34f])
        fields = [ins.disp for ins in instructions if ins.mnemonic == 'les' and 'es:[' in ins.op_str]
        self.assertEqual(fields, [0x188, 0x184, 0x184, 0x18c])
        body = next(body for decl, body in _segment_routines(9)
                    if decl == 'procedure StopMonitorVideo;')
        self.assertEqual(re.findall(r'TV\.([A-Za-z0-9]+\.[A-Za-z0-9]+);', body),
                         ['Panel1.Hide', 'MediaPlayer1.Eject', 'MediaPlayer1.Close', 'MediaPlayer2.Close'])
        self.assertIn('Playback.Phase := NewsPlaybackVideoStopped;', body)
        self.assertIn('if MAP.NewsSpeechOpen = 1 then', body)
        self.assertIn('SetWaveOutputVolume(MAP.WaveEffectsVolume);', body)


    def test_house_text_loaders_keep_native_copy_and_eof_contracts(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        for offset in (0x358f, 0x36b2, 0x375e, 0x387c):
            body = next(body for decl, body in _segment_routines(9)
                        if decl == f'procedure {_native_symbols()[9, offset]};')
            if 'Move(S,' not in body:
                continue
            instructions = decompile.procedure_body(image.segments[9], functions[offset])
            copies = [index for index, ins in enumerate(instructions)
                      if ins.mnemonic == 'lcall' and ins.op_str.endswith(', 0x15e7')]
            self.assertEqual(body.count('Move(S,'), len(copies))
            self.assertEqual(body.count(', $FF);'), len(copies))
            for index in copies:
                self.assertEqual(instructions[index - 1].op_str, '0xff')
            if offset == 0x387c:
                self.assertIn('for I := 1 to 31 do', body)
                self.assertIn('Halt(0);', body)
                self.assertIn('Delete(S, 1, 3);', body)
            if offset == 0x358f:
                self.assertIn('else if I <= 126 then', body)
                self.assertIn('or (I > 126) then', body)
                for index in (1, 2, 3):
                    self.assertEqual(body.count(f"S[{index}] = '*'"), 2)


    def test_house_numeric_tables_keep_native_value_widths(self) -> None:
        for offset, width, last in ((0x341c, 'LongInt', 2), (0x34ee, 'Word', 9)):
            body = next(body for decl, body in _segment_routines(9)
                        if decl == f'procedure {_native_symbols()[9, offset]};')
            if 'Read(F, Rows^[I, J])' not in body:
                continue
            self.assertIn(f'of {width};', body)
            self.assertIn('for I := 0 to 126 do', body)
            self.assertIn(f'for J := 0 to {last} do', body)
            self.assertIn('UnusedFrameString: string;', body)
            if offset == 0x341c:
                self.assertIn('Rows^[I, 3] := Rows^[I, 2];', body)
        data = _image().segments[33].data
        self.assertEqual(data[0xadb], 0xcb)
        self.assertEqual(data[0x977:0x97a], bytes.fromhex('ca0400'))


    def test_house_text_tables_keep_native_loop_limits(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        offsets = (0x2dff, 0x2ed8, 0x2fbd, 0x3098, 0x3172, 0x3256, 0x3339)
        for offset in offsets:
            body = next(body for decl, body in _segment_routines(9)
                        if decl == f'procedure {_native_symbols()[9, offset]};')
            if 'ReadLn(F, S)' not in body:
                continue
            instructions = decompile.procedure_body(image.segments[9], functions[offset])
            comparisons = [ins.op_str for ins in instructions if ins.mnemonic == 'cmp']
            row = next(int(op.split(', ')[-1], 0) for op in comparisons if op.startswith('word ptr [bp - 2],'))
            column = next(int(op.split(', ')[-1], 0) for op in comparisons
                          if op.startswith(('byte ptr [bp - 3],', 'word ptr [bp - 4],')))
            self.assertIn(f'for I := 0 to {row} do', body)
            self.assertIn(f'for J := 0 to {column} do', body)
            self.assertIn('if not Eof(F) then\n      ReadLn(F, S)', body)
            native_halt = any(ins.mnemonic == 'lcall' and ins.op_str.endswith(', 0x93') for ins in instructions)
            self.assertEqual('Halt(0);' in body, native_halt)
            self.assertIn('StrToInt(Copy(S, 1, 5))', body)
            self.assertIn('Delete(S, 1, 5);', body)

            for index, ins in enumerate(instructions[:-1]):
                if ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x') and instructions[index + 1].op_str == 'cs':
                    start = int(ins.op_str.split(', ')[1], 16)
                    data = image.segments[9].data
                    filename = data[start + 1:start + 1 + data[start]].decode('ascii')
                    self.assertIn("'" + filename + "'", body)
                    break
            else:
                self.fail('native filename literal not found')


    def test_house_file_transfers_keep_native_schema(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        for offset, operation, target in ((0x2524, 'BlockWrite', '0xcbe'),
                                          (0x25ea, 'BlockRead', '0xcb7')):
            decl, body = next(row for row in _segment_routines(9)
                                if row[0].startswith(f'procedure {_native_symbols()[9, offset]}('))
            if operation not in body:
                continue
            instructions = decompile.procedure_body(image.segments[9], functions[offset])
            counts = [int(ins.op_str, 0) for ins in instructions
                      if ins.mnemonic == 'push' and (ins.op_str.isdigit() or ins.op_str.startswith('0x'))]
            self.assertEqual(counts, [2, 1, 2, 0x1cd8, 4, 1, 1, 1, 1])
            self.assertEqual([ins.op_str.split(', ')[-1] for ins in instructions if ins.mnemonic == 'lcall'], [target] * 9)
            self.assertIn('(var StateFile: file);', decl)
            before, _, conditional = body.partition('{$IFDEF WIN32}')
            win32, _, conditional = conditional.partition('{$ELSE}')
            win16, _, after = conditional.partition('{$ENDIF}')
            self.assertEqual(win32.split(), f'{operation}(StateFile, MAP.NewsWindowLeft, 2); '
                                            f'{operation}(StateFile, MAP.NewsWindowTop, 2);'.split())
            native_body = before + win16 + after
            operands = re.findall(operation + r'\(StateFile,.*, (\d+|SizeOf\(TNewsQueueStorage\))\);', native_body)
            self.assertEqual(operands, ['2', '1', '2', 'SizeOf(TNewsQueueStorage)', '4', '1', '1', '1', '1'])
        self.assertEqual(image.segments[33].data[0xcb7:0xcb9], bytes.fromhex('b33f'))
        self.assertEqual(image.segments[33].data[0xcbe:0xcc0], bytes.fromhex('b340'))


    def test_house_release_keeps_native_sizes_and_object_order(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x249d])
        sizes = [int(ins.op_str, 0) for ins in instructions
                 if ins.mnemonic == 'push' and ins.op_str.startswith('0x')]
        self.assertEqual(sizes, [0x5a00, 0xdb6, 0x1cd8, 0x1f])
        body = next(body for decl, body in _segment_routines(9)
                    if decl == 'procedure FreeNewsMonitorResources;')
        self.assertIn('for TemplateIndex := 0 to 2 do', body)
        self.assertEqual(re.findall(r'FreeMem\([^;]+, SizeOf\((\w+)\)\)', body),
                         ['TSharedMonitorTemplateTable', 'TSharedMonitorMediaNames', 'TNewsQueueStorage', 'TSharedMonitorHeader'])
        self.assertEqual(re.findall(r'TObject\(MAP\.([A-Za-z_]\w*)\)\.Free', body),
                         ['NewsWindowBackgroundBitmap', 'NewsTitleBackgroundBitmap', 'NewsButtonStripBitmap', 'NewsAnimationBitmap'])
        rebuilt = decompile.Image(REBUILT)
        symbols, _ = _linked_symbols()
        owner, entry = symbols['FreeNewsMonitorResources']
        reference = image.segments[9].at(0x249D, 135)
        actual = rebuilt.segments[owner].at(entry, 135)
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(next(f for f in decompile.discover(rebuilt.segments[owner])
                              if f.offset == entry).size, 135)
        _assert_data_operands(instructions, actual)
        fields = _data_operand_bytes(instructions)
        native_calls = decompile.internal_call_address_targets(image)
        calls = decompile.internal_call_address_targets(rebuilt)
        for ins in instructions:
            if ins.mnemonic == 'lcall' and len(ins.operands) == 2:
                segment, offset = native_calls[9, 0x249D + ins.address]
                self.assertEqual(segment, 33)
                self.assertIn(offset, (0x019C, 0x20C4))
                self.assertEqual(calls[owner, entry + ins.address],
                                 (symbols['SYSTEM.FSafeDivide'][0], offset))
                fields.update(range(ins.address + 1, ins.address + 5))
        self.assertEqual(bytes(v for i, v in enumerate(actual) if i not in fields),
                         bytes(v for i, v in enumerate(reference) if i not in fields))


    def test_option_track_wrappers_preserve_native_ordinal_and_flag(self) -> None:
        import decompile
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        bodies = {decl.split('(')[0].split()[-1].rstrip(';'): body
                  for decl, body in _segment_routines(12)}
        for offset in (0x224, 0x239, 0x24e, 0x263, 0x278, 0x28d, 0x2a2):
            body = bodies[_native_symbols()[12, offset]]
            instructions = decompile.procedure_body(image.segments[12], functions[offset])
            ordinal = next(ins.op_str for ins in instructions if ins.mnemonic == 'push' and ins.op_str.isdigit())
            self.assertIn(f'UpdateMusicTrackEnabled({ordinal}, Selected);', body)
            self.assertIn('di, 0x10f', [ins.op_str for ins in instructions])
            self.assertIn('0x1fa', [ins.op_str for ins in instructions if ins.mnemonic == 'call'])

    def test_music_track_flags_use_native_cells_in_the_linked_image(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        symbols, data_owner = _linked_symbols()
        owner, entry = symbols['OPTIONEN.UpdateMusicTrackEnabled']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        reference = list(decompile.engine().disasm(native.segments[12].at(0x01FA, 42), 0))
        actual = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, size), 0))
        offsets = {0x6EF2: 8, 0x6EFA: 16}
        self.assertEqual({ins.disp for ins in reference if ins.disp >= 0x6EF0}, set(offsets))
        self.assertEqual(symbols['EndingMusicStateView'][0], data_owner)
        base = symbols['EndingMusicStateView'][1]
        for name, offset in (('MusicTrackEnabledFlags', 8), ('SelectedMusicTrack', 16),
                             ('SavedMusicPosition', 18), ('ScaledMidiVolume', 22)):
            self.assertEqual(symbols[name], (data_owner, base + offset))
        self.assertEqual([ins.disp for ins in actual if ins.disp >= symbols['EndingMusicStateView'][1]],
                         [symbols['EndingMusicStateView'][1] + offsets[ins.disp] for ins in reference if ins.disp in offsets])
        # The options state loader must read the same flag cells as the helpers.
        from collections import Counter
        owner, entry = symbols['OPTIONEN.TOptionenform.ShowOptionsWindow']
        size = next(f.size for f in decompile.discover(rebuilt.segments[owner]) if f.offset == entry)
        native_size = next(f.size for f in decompile.discover(native.segments[12]) if f.offset == 0x0789)
        reference = list(decompile.engine().disasm(native.segments[12].at(0x0789, native_size), 0))
        actual = list(decompile.engine().disasm(rebuilt.segments[owner].at(entry, size), 0))
        wanted = Counter(ins.disp - 0x6EEA for ins in reference if 0x6EF2 <= ins.disp <= 0x6EFA)
        base = symbols['EndingMusicStateView'][1]
        observed = Counter(ins.disp - base for ins in actual if base + 8 <= ins.disp <= base + 16)
        self.assertEqual(set(wanted), set(range(8, 15)) | {16})
        self.assertEqual(observed, wanted)

    def test_option_track_flag_view_matches_native_operands(self) -> None:
        import decompile
        functions = {f.offset: f for f in decompile.discover(_image().segments[12])}
        instructions = decompile.procedure_body(_image().segments[12], functions[0x1fa])
        operands = [ins.op_str for ins in instructions]
        self.assertIn('ax, word ptr [0x6efa]', operands)
        self.assertIn('byte ptr [di + 0x6ef2], dl', operands)
        self.assertEqual(instructions[-1].mnemonic, 'ret')
        self.assertEqual(instructions[-1].op_str, '6')
        body = next(body for decl, body in _segment_routines(12)
                    if decl.startswith('procedure UpdateMusicTrackEnabled('))
        self.assertIn('  SelectedTrack: Word absolute MAP.SelectedMusicTrack;', (ROOT / 'src/main/OPTIONEN.PAS').read_text())
        self.assertIn('TrackNumber - 1 = SelectedTrack', body)
        self.assertIn('MAP.MusicTrackEnabledFlags[TrackNumber - 1] := Enabled;', body)
        self.assertEqual(0x6eea + 8, 0x6ef2)
        self.assertEqual(0x6eea + 8 + 7 + 1, 0x6efa)

    def test_option_flag_callback_uses_building_call_chain(self) -> None:
        data = _image().segments[12].data
        self.assertEqual(data[0x1df:0x1ea], bytes.fromhex('c47e062680bd0f01007407'))
        # Segment-fixup chain: both branches join the existing BAUMENU volume callback.
        self.assertEqual(struct.unpack_from('<H', data, 0x1ed)[0], 0x1f4)
        self.assertEqual(struct.unpack_from('<H', data, 0x1f4)[0], 0x4f3)
        self.assertEqual(struct.unpack_from('<H', data, 0x4f1)[0], 0x35f0)
        body = next(body for decl, body in _segment_routines(12)
                    if decl.startswith('procedure TOptionsMusicEnabledToggle.Activate;'))
        self.assertIn('if Selected <> 0 then\n    StartMusicPlayback\n  else\n    StopMusicPlayback;', body)

    @unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'native and rebuilt binaries required')
    def test_build_menu_keyboard_binds_its_native_receiver_helper(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        matches = [(section, offset) for section in rebuilt.segments for name, offset in decompile.published_methods(section, 'TBaumenue') if name == 'FormKeyDown']
        self.assertEqual(len(matches), 1)
        section, start = matches[0]
        _, native_header = ne_loader.read_ne_header(native.data)
        _, built_header = ne_loader.read_ne_header(rebuilt.data)
        original_data = native.segments[native_header.autodata_segment - 1]
        rebuilt_data = rebuilt.segments[built_header.autodata_segment - 1]
        helper = None
        for offset, size in ((12944, 192), (11377, 46)):
            reference = native.segments[3].at(offset, size)
            instructions = list(decompile.engine().disasm(reference, 0))
            self.assertEqual(sum((ins.size for ins in instructions)), size)
            addresses = {byte for ins in instructions if ins.mnemonic == 'lcall' for byte in range(ins.address + 1, ins.address + 5)}
            for ins in instructions:
                if ins.disp in (5317, 5329):
                    self.assertEqual(ins.disp_size, 2)
                    addresses.update(range(ins.address + ins.disp_offset, ins.address + ins.disp_offset + 2))
            if offset == 11377:
                self.assertIsNotNone(helper)
                section, start = (rebuilt.segments[helper[0]], helper[1])
            actual = section.at(start, size)
            _assert_data_operands(instructions, actual)
            addresses.update(_data_operand_bytes(instructions))
            self.assertEqual([(byte, value) for byte, value in enumerate(reference) if byte not in addresses], [(byte, value) for byte, value in enumerate(actual) if byte not in addresses])
            records = {row[3]: row for row in decompile.relocation_records(rebuilt) if row[0] == section.index}
            for ins in instructions:
                if offset == 12944 and ins.mnemonic == 'lcall' and (ins.operands[1].imm == 11377):
                    record = records[start + ins.address + 1]
                    self.assertEqual(record[1:3], (3, 0))
                    destination = (record[4] - 1, record[5])
                    if helper is None:
                        helper = destination
                    self.assertEqual(destination, helper)
                if ins.disp in (5317, 5329):
                    operand = ins.address + ins.disp_offset
                    address = int.from_bytes(actual[operand:operand + 2], 'little')
                    self.assertEqual(address, _linked_symbols()[0]['Data1400'][1] + ins.disp - 0x1400)
                    # Mode indices 9..20 select these complete tables; the biased
                    # operand base alone overlaps the preceding relocated VMT.
                    lookup = {5317: bytes((20, 9, 10, 11, 12, 13, 14, 15, 15, 17, 18, 19)),
                              5329: bytes((10, 11, 12, 13, 14, 15, 17, 17, 18, 19, 20, 9))}[ins.disp]
                    self.assertEqual(original_data.at(ins.disp + 9, 12), lookup)
                    self.assertEqual(rebuilt_data.at(address + 9, 12), lookup)

    @unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'native and rebuilt binaries required')
    def test_key_and_hide_handlers_preserve_argument_bytes(self) -> None:
        import decompile
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        for owner, name, segment, size in (('TKompassform', 'FormKeyDown', 7, 33), ('TFernseher', 'FormHide', 9, 35)):
            with self.subTest(method=f'{owner}.{name}'):
                start = dict(decompile.published_methods(native.segments[segment], owner))[name]
                reference = native.segments[segment].at(start, size)
                matches = [(section, offset) for section in rebuilt.segments for method, offset in decompile.published_methods(section, owner) if method == name]
                self.assertEqual(len(matches), 1)
                section, offset = matches[0]
                actual = section.at(offset, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum((ins.size for ins in instructions)), size)
                addresses = {byte for ins in instructions if ins.mnemonic in ('call', 'lcall') for byte in range(ins.address + 1, ins.address + ins.size)}
                _assert_data_operands(instructions, actual)
                addresses.update(_data_operand_bytes(instructions))
                self.assertEqual([(byte, value) for byte, value in enumerate(reference) if byte not in addresses], [(byte, value) for byte, value in enumerate(actual) if byte not in addresses])

                # A wrong global must fail even when its initial bytes are also zero.
                fields = [ins for ins in instructions if ins.disp in _LINKED_DATA]
                self.assertTrue(fields)
                wrong = bytearray(actual)
                field = fields[0]
                position = field.address + field.disp_offset
                value = int.from_bytes(wrong[position:position + 2], 'little')
                wrong[position:position + 2] = (value + 1).to_bytes(2, 'little')
                with self.assertRaises(AssertionError):
                    _assert_data_operands(instructions, wrong)

    @unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'native and rebuilt binaries required')
    def test_native_instance_sizes_and_published_field_offsets(self) -> None:
        import decompile

        from native_test_data import form_layout as layout

        native, rebuilt = (_image(), decompile.Image(REBUILT))
        credit = _credit_image()
        for classes in decompile.form_classes_by_segment(native).values():
            for name in classes:
                with self.subTest(form=name):
                    self.assertEqual(layout(native, name), layout(credit if name == "TCreditform" else rebuilt, name))

    @unittest.skipUnless(REBUILT.is_file(), 'rebuilt binary missing')
    def test_volume_and_activation_keep_native_code_and_imports(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        ne_offset, header = ne_loader.read_ne_header(rebuilt.data)
        modules = ne_loader.parse_imports(rebuilt.data, ne_offset, header)
        data = rebuilt.segments[header.autodata_segment - 1]
        for offset, size, gate, expected in ((9299, 105, 6, ('MMSYSTEM', 416)), (9551, 40, 5, ('WAVEMIX', 4))):
            with self.subTest(offset=hex(offset)):
                reference = native.segments[20].at(offset, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum((ins.size for ins in instructions)), size)
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                addresses = {gate, gate + 1} | {byte for ins in calls for byte in range(ins.address + 1, ins.address + 5)}
                addresses.update(_data_operand_bytes(instructions))
                pattern = b''.join((b'.' if byte in addresses else re.escape(bytes([value])) for byte, value in enumerate(reference)))
                matches = [(section, match.start()) for section in rebuilt.segments for match in re.finditer(pattern, section.data, re.DOTALL)]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                actual = section.at(start, size)
                _assert_data_operands(instructions, actual)
                flag = int.from_bytes(actual[gate:gate + 2], 'little')
                _, native_header = ne_loader.read_ne_header(native.data)
                initial = native.segments[native_header.autodata_segment - 1].at(0x60, 6)
                self.assertEqual(data.at(flag - 2, 6), initial)
                records = {row[3]: row for row in decompile.relocation_records(rebuilt) if row[0] == section.index}
                imported = records[start + calls[-1].address + 1]
                self.assertEqual(imported[1:3], (3, 1))
                self.assertEqual((modules[imported[4] - 1].module, imported[5]), expected)
                if offset == 9299:
                    multiplies = [records[start + ins.address + 1] for ins in calls[:-1]]
                    self.assertEqual(len({(row[4], row[5]) for row in multiplies}), 1)
                    self.assertTrue(all((row[1:3] == (3, 0) for row in multiplies)))
                    target = multiplies[0]
                    original_mul = native.segments[33].at(5284, 61)
                    built_mul = rebuilt.segments[target[4] - 1].at(target[5], 61)
                    cpu_segment, cpu_address = _linked_symbols()[0]['Test8086']
                    self.assertEqual(cpu_segment, header.autodata_segment - 1)
                    self.assertEqual(int.from_bytes(built_mul[2:4], 'little'), cpu_address)
                    self.assertEqual(original_mul[:2] + original_mul[4:], built_mul[:2] + built_mul[4:])

    @unittest.skipUnless(REBUILT.is_file(), 'rebuilt binary missing')
    def test_rebuilt_flag_refresh_preserves_instructions_and_bindings(self) -> None:
        import decompile
        rebuilt = decompile.Image(REBUILT)
        for offset, size in ((10974, 23), (10997, 70)):
            with self.subTest(offset=hex(offset)):
                native = _image().segments[2].at(offset, size)
                instructions = list(decompile.engine().disasm(native, 0))
                self.assertEqual(sum((ins.size for ins in instructions)), size)
                call_operands = {byte for ins in instructions if ins.mnemonic == 'lcall' for byte in range(ins.address + 1, ins.address + 5)}
                call_operands.update(_data_operand_bytes(instructions))
                pattern = b''.join((b'.' if byte in call_operands else re.escape(bytes([value])) for byte, value in enumerate(native)))
                matches = [(segment.index, match.start()) for segment in rebuilt.segments for match in re.finditer(pattern, segment.data, re.DOTALL)]
                self.assertEqual(len(matches), 1, matches)
                segment, start = matches[0]
                _assert_data_operands(instructions, rebuilt.segments[segment].at(start, size))

    def test_background_input_timer_transitions(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        targets = decompile.internal_call_address_targets(rebuilt)
        setter_targets = set()
        for method, offset in (("FormKeyDown", 0x3938), ("FilmPanelClick", 0x39B7)):
            with self.subTest(method=method):
                methods = [(section, at) for section in rebuilt.segments
                           for name, at in decompile.published_methods(section, "THintergrund")
                           if name == method]
                self.assertEqual(len(methods), 1)
                section, at = methods[0]
                reference = native.segments[0].at(offset, 127)
                body = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in body), 127)
                calls = [ins for ins in body if ins.mnemonic == "lcall"]
                operands = {byte for ins in calls for byte in range(ins.address + 1, ins.address + 5)}
                actual = section.at(at, 127)
                self.assertEqual(bytes(v for i, v in enumerate(reference) if i not in operands),
                                 bytes(v for i, v in enumerate(actual) if i not in operands))
                for call in calls:
                    target = targets.get((section.index, at + call.address))
                    self.assertIsNotNone(target)
                    setter_targets.add(target)
                    original_setter = native.segments[27].at(0x125E, 33)
                    actual_setter = rebuilt.segments[target[0]].at(target[1], 33)
                    self.assertEqual(original_setter[:25] + original_setter[29:],
                                     actual_setter[:25] + actual_setter[29:])
        self.assertEqual(len(setter_targets), 1)
