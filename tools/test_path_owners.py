"""Check both native path-bank layouts against the actual generated owners."""
from pathlib import Path
import functools
import re
import shutil
import tempfile
import unittest

from rebrew.formats.ne_analysis import internal_far_calls

ROOT = Path(__file__).resolve().parent.parent
REFERENCES = [ROOT / "original/holiday.exe", ROOT / "original/holiday_en.exe"]


@functools.cache
def _fixture(target):
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for source in (ROOT / "src/main").iterdir():
                if source.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(source, work / source.name)
        program = work / "PATHS.DPR"
        program.write_text("""program Paths; {$F+}
uses MAP;
type TDirectoryPath=string[144]; PDirectoryPath=^TDirectoryPath;
var Captured:array[0..19]of Word; StartCaptured:array[0..24]of Word; PathText:string;
 MapsView,ScenarioView,SoundView:PDirectoryPath;
 ViewCaptured:array[0..18] of Word;
 BitmapCaptured:array[0..19]of Word;
 CompleteBitmapCaptured:array[0..71]of Word;
 TextCaptured:array[0..13]of Word;
 AuctionCaptured:array[0..27]of Word;
 SetupCaptured:array[0..15]of Word;
 ResourceCaptured:array[0..19]of Word;
 GridCaptured:array[0..17]of Word;
procedure CaptureGridSlots;
begin
 GridCaptured[0]:=Ofs(MAP.IsometricGridHead);
 GridCaptured[1]:=SizeOf(MAP.IsometricGridHead);
 GridCaptured[2]:=Ofs(MAP.IsometricGridTail);
 GridCaptured[3]:=SizeOf(MAP.IsometricGridTail);
 GridCaptured[4]:=Ofs(MAP.IsometricGrid);
 GridCaptured[5]:=SizeOf(MAP.IsometricGrid);
 GridCaptured[6]:=Ofs(MAP.IsometricGrid[0,0]);
 GridCaptured[7]:=SizeOf(MAP.IsometricGrid[0,0]);
 GridCaptured[8]:=Ofs(MAP.IsometricGrid[0,1]);
 GridCaptured[9]:=SizeOf(MAP.IsometricGrid[0,1]);
 GridCaptured[10]:=Ofs(MAP.IsometricGrid[1,0]);
 GridCaptured[11]:=SizeOf(MAP.IsometricGrid[1,0]);
 GridCaptured[12]:=Ofs(MAP.IsometricGrid[10,60]);
 GridCaptured[13]:=SizeOf(MAP.IsometricGrid[10,60]);
 GridCaptured[14]:=Ofs(MAP.IsometricGrid[10,60].Y);
 GridCaptured[15]:=SizeOf(MAP.IsometricGrid[10,60].Y);
 GridCaptured[16]:=Ofs(MAP.SavedOnlyWord2);
 GridCaptured[17]:=SizeOf(MAP.SavedOnlyWord2);
end;
procedure CaptureResourceSlots;
begin
 ResourceCaptured[0]:=Ofs(MAP.GraphicResourceStorage);
 ResourceCaptured[1]:=SizeOf(MAP.GraphicResourceStorage);
 ResourceCaptured[2]:=Ofs(MAP.GraphicResources);
 ResourceCaptured[3]:=SizeOf(MAP.GraphicResources);
 ResourceCaptured[4]:=Ofs(MAP.GraphicResources.LowQualitySound);
 ResourceCaptured[5]:=SizeOf(MAP.GraphicResources.LowQualitySound);
 ResourceCaptured[6]:=Ofs(MAP.GraphicResources.GraphicPositionsPtr);
 ResourceCaptured[7]:=SizeOf(MAP.GraphicResources.GraphicPositionsPtr);
 ResourceCaptured[8]:=Ofs(MAP.GraphicResources.GroundPositionsPtr);
 ResourceCaptured[9]:=SizeOf(MAP.GraphicResources.GroundPositionsPtr);
 ResourceCaptured[10]:=Ofs(MAP.TerrainPositionPointerStorage);
 ResourceCaptured[11]:=SizeOf(MAP.TerrainPositionPointerStorage);
 ResourceCaptured[12]:=Ofs(MAP.TerrainPositionTables.RoadPositionsPtr);
 ResourceCaptured[13]:=SizeOf(MAP.TerrainPositionTables.RoadPositionsPtr);
 ResourceCaptured[14]:=Ofs(MAP.TerrainPositionTables.RiverPositionsPtr);
 ResourceCaptured[15]:=SizeOf(MAP.TerrainPositionTables.RiverPositionsPtr);
 ResourceCaptured[16]:=Ofs(MAP.BuildingPositionPointerStorage);
 ResourceCaptured[17]:=SizeOf(MAP.BuildingPositionPointerStorage);
 ResourceCaptured[18]:=Ofs(MAP.BuildingPositionsPtr);
 ResourceCaptured[19]:=SizeOf(MAP.BuildingPositionsPtr);
end;
procedure CaptureSetupSlots;
begin
 SetupCaptured[0]:=Ofs(MAP.InstallationDirectoryStorage);
 SetupCaptured[1]:=SizeOf(MAP.InstallationDirectoryStorage);
 SetupCaptured[2]:=Ofs(MAP.InstallationDirectory);
 SetupCaptured[3]:=SizeOf(MAP.InstallationDirectory);
 SetupCaptured[4]:=Ofs(MAP.WaveOutputStateStorage);
 SetupCaptured[5]:=SizeOf(MAP.WaveOutputStateStorage);
 SetupCaptured[6]:=Ofs(MAP.WaveOutputState.SavedOutputVolume);
 SetupCaptured[7]:=SizeOf(MAP.WaveOutputState.SavedOutputVolume);
 SetupCaptured[8]:=Ofs(MAP.PlayerSetupSnapshotStorage);
 SetupCaptured[9]:=SizeOf(MAP.PlayerSetupSnapshotStorage);
 SetupCaptured[10]:=Ofs(MAP.PlayerSetupSnapshot);
 SetupCaptured[11]:=SizeOf(MAP.PlayerSetupSnapshot);
 SetupCaptured[12]:=Ofs(MAP.PlayerSetupSnapshot.PlayerColorOrder);
 SetupCaptured[13]:=SizeOf(MAP.PlayerSetupSnapshot.PlayerColorOrder);
 SetupCaptured[14]:=Ofs(MAP.PlayerSetupSnapshot.PlayerDisplayName);
 SetupCaptured[15]:=SizeOf(MAP.PlayerSetupSnapshot.PlayerDisplayName);
end;
procedure CaptureAuctionSlots;
begin
 AuctionCaptured[0]:=Ofs(MAP.ModeButtonStates);
 AuctionCaptured[1]:=SizeOf(MAP.ModeButtonStates);
 AuctionCaptured[2]:=Ofs(MAP.AuctionStateStorage);
 AuctionCaptured[3]:=SizeOf(MAP.AuctionStateStorage);
 AuctionCaptured[4]:=Ofs(MAP.AuctionDecisions);
 AuctionCaptured[5]:=SizeOf(MAP.AuctionDecisions);
 AuctionCaptured[6]:=Ofs(MAP.AuctionDecisions.BidLimits[1]);
 AuctionCaptured[7]:=SizeOf(MAP.AuctionDecisions.BidLimits[1]);
 AuctionCaptured[8]:=Ofs(MAP.AuctionDecisions.BidLimits[8]);
 AuctionCaptured[9]:=SizeOf(MAP.AuctionDecisions.BidLimits[8]);
 AuctionCaptured[10]:=Ofs(MAP.AuctionDecisions.Selector);
 AuctionCaptured[11]:=SizeOf(MAP.AuctionDecisions.Selector);
 AuctionCaptured[12]:=Ofs(MAP.AuctionDecisions.SelectedSabotageItem);
 AuctionCaptured[13]:=SizeOf(MAP.AuctionDecisions.SelectedSabotageItem);
 AuctionCaptured[14]:=Ofs(MAP.SabotageWindowStorage);
 AuctionCaptured[15]:=SizeOf(MAP.SabotageWindowStorage);
 AuctionCaptured[16]:=Ofs(MAP.GameCalendar);
 AuctionCaptured[17]:=SizeOf(MAP.GameCalendar);
 AuctionCaptured[18]:=Ofs(MAP.AuctionDecisions.SavedOnlyEventWord);
 AuctionCaptured[19]:=SizeOf(MAP.AuctionDecisions.SavedOnlyEventWord);
 AuctionCaptured[20]:=Ofs(MAP.AuctionDecisions.SavedMainWindowPosition);
 AuctionCaptured[21]:=SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition);
 AuctionCaptured[22]:=Ofs(MAP.AuctionDecisions.SavedMainWindowPosition.Left);
 AuctionCaptured[23]:=SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition.Left);
 AuctionCaptured[24]:=Ofs(MAP.AuctionDecisions.SavedMainWindowPosition.Top);
 AuctionCaptured[25]:=SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition.Top);
 AuctionCaptured[26]:=Ofs(MAP.AuctionDecisions.FormPtr);
 AuctionCaptured[27]:=SizeOf(MAP.AuctionDecisions.FormPtr);
end;
procedure CaptureBitmapSlots;
begin
 BitmapCaptured[0]:=Ofs(MAP.SharedBitmapStorage);
 BitmapCaptured[1]:=SizeOf(MAP.SharedBitmapStorage);
 BitmapCaptured[2]:=Ofs(MAP.SharedBitmapSlots);
 BitmapCaptured[3]:=SizeOf(MAP.SharedBitmapSlots);
 BitmapCaptured[4]:=Ofs(MAP.SharedBitmapSlots.ThumbBitmap);
 BitmapCaptured[5]:=SizeOf(MAP.SharedBitmapSlots.ThumbBitmap);
 BitmapCaptured[6]:=Ofs(MAP.SharedBitmapSlots.VerticalTrackBitmap);
 BitmapCaptured[7]:=SizeOf(MAP.SharedBitmapSlots.VerticalTrackBitmap);
 BitmapCaptured[8]:=Ofs(MAP.SharedBitmapSlots.HorizontalTrackBitmap);
 BitmapCaptured[9]:=SizeOf(MAP.SharedBitmapSlots.HorizontalTrackBitmap);
 BitmapCaptured[10]:=Ofs(MAP.SharedBitmapSlots.UpPressedBitmap);
 BitmapCaptured[11]:=SizeOf(MAP.SharedBitmapSlots.UpPressedBitmap);
 BitmapCaptured[12]:=Ofs(MAP.SharedBitmapSlots.DownPressedBitmap);
 BitmapCaptured[13]:=SizeOf(MAP.SharedBitmapSlots.DownPressedBitmap);
 BitmapCaptured[14]:=Ofs(MAP.WaveMixerHintAndCurrencyStorage);
 BitmapCaptured[15]:=SizeOf(MAP.WaveMixerHintAndCurrencyStorage);
 BitmapCaptured[16]:=Ofs(MAP.ContextHintFormSlot);
 BitmapCaptured[17]:=SizeOf(MAP.ContextHintFormSlot);
 BitmapCaptured[18]:=Ofs(MAP.ContextHintFormSlot.FormPointer);
 BitmapCaptured[19]:=SizeOf(MAP.ContextHintFormSlot.FormPointer);
end;
procedure CaptureBindings;
begin
 Captured[0]:=Ofs(MAP.MapScenarioSoundPathStorage); Captured[1]:=SizeOf(MAP.MapScenarioSoundPathStorage);
 Captured[2]:=Ofs(MAP.MapScenarioSoundPathStorage[$2C]); Captured[3]:=Ofs(MAP.MapScenarioSoundPathStorage[$BE]);
 Captured[4]:=Ofs(MAP.MapScenarioSoundPathStorage[$150]);
{$IFDEF EXPANDED}
 Captured[5]:=Ofs(MAP.UpgradeDirectoryPath); Captured[6]:=SizeOf(MAP.UpgradeDirectoryPath);
{$ELSE}
 Captured[5]:=$FFFF; Captured[6]:=$FFFF;
{$ENDIF}
 Captured[7]:=Ofs(MAP.PendingGeneratedMapFileName); Captured[8]:=SizeOf(MAP.PendingGeneratedMapFileName);
 Captured[9]:=Ofs(MAP.SpeechDirectoryPaths[0]); Captured[10]:=Ofs(MAP.SpeechDirectoryPaths[1]);
 Captured[11]:=Ofs(MAP.SpeechDirectoryPaths[2]); Captured[12]:=SizeOf(MAP.SpeechDirectoryPaths);
 Captured[13]:=SizeOf(MAP.SpeechDirectoryPaths[0]); Captured[14]:=Ofs(MAP.SharedButtonBitmaps);
 Captured[15]:=SizeOf(TDirectoryPath);
 Captured[16]:=SizeOf(MapsView^);
 Captured[17]:=SizeOf(ScenarioView^);
 Captured[18]:=SizeOf(SoundView^); Captured[19]:=Ofs(PathText);
end;
procedure CaptureCompleteBitmapSlots;
begin
 CompleteBitmapCaptured[0]:=Ofs(MAP.SharedBitmapStorage);
 CompleteBitmapCaptured[1]:=SizeOf(MAP.SharedBitmapStorage);
 CompleteBitmapCaptured[2]:=Ofs(MAP.SharedBitmapSlots);
 CompleteBitmapCaptured[3]:=SizeOf(MAP.SharedBitmapSlots);
 CompleteBitmapCaptured[4]:=Ofs(MAP.SharedBitmapSlots.BackgroundCanvasDC);
 CompleteBitmapCaptured[5]:=SizeOf(MAP.SharedBitmapSlots.BackgroundCanvasDC);
 CompleteBitmapCaptured[6]:=Ofs(MAP.SharedBitmapSlots.PalmAtlasBitmap);
 CompleteBitmapCaptured[7]:=SizeOf(MAP.SharedBitmapSlots.PalmAtlasBitmap);
 CompleteBitmapCaptured[8]:=Ofs(MAP.SharedBitmapSlots.AircraftAtlasBitmap);
 CompleteBitmapCaptured[9]:=SizeOf(MAP.SharedBitmapSlots.AircraftAtlasBitmap);
 CompleteBitmapCaptured[10]:=Ofs(MAP.SharedBitmapSlots.GroundAtlasBitmap);
 CompleteBitmapCaptured[11]:=SizeOf(MAP.SharedBitmapSlots.GroundAtlasBitmap);
 CompleteBitmapCaptured[12]:=Ofs(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap);
 CompleteBitmapCaptured[13]:=SizeOf(MAP.SharedBitmapSlots.BuildingAtlas1Bitmap);
 CompleteBitmapCaptured[14]:=Ofs(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap);
 CompleteBitmapCaptured[15]:=SizeOf(MAP.SharedBitmapSlots.BuildingAtlas6Bitmap);
 CompleteBitmapCaptured[16]:=Ofs(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap);
 CompleteBitmapCaptured[17]:=SizeOf(MAP.SharedBitmapSlots.BuildingAtlas5Bitmap);
 CompleteBitmapCaptured[18]:=Ofs(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap);
 CompleteBitmapCaptured[19]:=SizeOf(MAP.SharedBitmapSlots.BuildingAtlas9Bitmap);
 CompleteBitmapCaptured[20]:=Ofs(MAP.SharedBitmapSlots.SceneBackgroundBitmap);
 CompleteBitmapCaptured[21]:=SizeOf(MAP.SharedBitmapSlots.SceneBackgroundBitmap);
 CompleteBitmapCaptured[22]:=Ofs(MAP.SharedBitmapSlots.ButtonBitmap);
 CompleteBitmapCaptured[23]:=SizeOf(MAP.SharedBitmapSlots.ButtonBitmap);
 CompleteBitmapCaptured[24]:=Ofs(MAP.SharedBitmapSlots.DisabledButtonBitmap);
 CompleteBitmapCaptured[25]:=SizeOf(MAP.SharedBitmapSlots.DisabledButtonBitmap);
 CompleteBitmapCaptured[26]:=Ofs(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap);
 CompleteBitmapCaptured[27]:=SizeOf(MAP.SharedBitmapSlots.InfoStripBackgroundBitmap);
 CompleteBitmapCaptured[28]:=Ofs(MAP.SharedBitmapSlots.StatusStripBackgroundBitmap);
 CompleteBitmapCaptured[29]:=SizeOf(MAP.SharedBitmapSlots.StatusStripBackgroundBitmap);
 CompleteBitmapCaptured[30]:=Ofs(MAP.SharedBitmapSlots.ThumbBitmap);
 CompleteBitmapCaptured[31]:=SizeOf(MAP.SharedBitmapSlots.ThumbBitmap);
 CompleteBitmapCaptured[32]:=Ofs(MAP.SharedBitmapSlots.VerticalTrackBitmap);
 CompleteBitmapCaptured[33]:=SizeOf(MAP.SharedBitmapSlots.VerticalTrackBitmap);
 CompleteBitmapCaptured[34]:=Ofs(MAP.SharedBitmapSlots.HorizontalTrackBitmap);
 CompleteBitmapCaptured[35]:=SizeOf(MAP.SharedBitmapSlots.HorizontalTrackBitmap);
 CompleteBitmapCaptured[36]:=Ofs(MAP.SharedBitmapSlots.UpPressedBitmap);
 CompleteBitmapCaptured[37]:=SizeOf(MAP.SharedBitmapSlots.UpPressedBitmap);
 CompleteBitmapCaptured[38]:=Ofs(MAP.SharedBitmapSlots.DownPressedBitmap);
 CompleteBitmapCaptured[39]:=SizeOf(MAP.SharedBitmapSlots.DownPressedBitmap);
 CompleteBitmapCaptured[40]:=Ofs(MAP.AdditionalBitmapStorage);
 CompleteBitmapCaptured[41]:=SizeOf(MAP.AdditionalBitmapStorage);
 CompleteBitmapCaptured[42]:=Ofs(MAP.AdditionalBitmapSlots);
 CompleteBitmapCaptured[43]:=SizeOf(MAP.AdditionalBitmapSlots);
 CompleteBitmapCaptured[44]:=Ofs(MAP.AdditionalBitmapSlots.UnusedPrefix);
 CompleteBitmapCaptured[45]:=SizeOf(MAP.AdditionalBitmapSlots.UnusedPrefix);
 CompleteBitmapCaptured[46]:=Ofs(MAP.AdditionalBitmapSlots.GroundAnimationBitmap);
 CompleteBitmapCaptured[47]:=SizeOf(MAP.AdditionalBitmapSlots.GroundAnimationBitmap);
 CompleteBitmapCaptured[48]:=Ofs(MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap);
 CompleteBitmapCaptured[49]:=SizeOf(MAP.AdditionalBitmapSlots.GroundAnimation2Bitmap);
 CompleteBitmapCaptured[50]:=Ofs(MAP.AdditionalBitmapSlots.AutoBitmap);
 CompleteBitmapCaptured[51]:=SizeOf(MAP.AdditionalBitmapSlots.AutoBitmap);
 CompleteBitmapCaptured[52]:=Ofs(MAP.PalmAtlasDC);
 CompleteBitmapCaptured[53]:=SizeOf(MAP.PalmAtlasDC);
 CompleteBitmapCaptured[54]:=Ofs(MAP.BitmapCanvases);
 CompleteBitmapCaptured[55]:=SizeOf(MAP.BitmapCanvases);
 CompleteBitmapCaptured[56]:=Ofs(MAP.BitmapCanvases.GroundAnimation2Canvas);
 CompleteBitmapCaptured[57]:=SizeOf(MAP.BitmapCanvases.GroundAnimation2Canvas);
 CompleteBitmapCaptured[58]:=Ofs(MAP.BitmapCanvases.FlightCanvas);
 CompleteBitmapCaptured[59]:=SizeOf(MAP.BitmapCanvases.FlightCanvas);
 CompleteBitmapCaptured[60]:=Ofs(MAP.BitmapCanvases.MainCanvas);
 CompleteBitmapCaptured[61]:=SizeOf(MAP.BitmapCanvases.MainCanvas);
 CompleteBitmapCaptured[62]:=Ofs(MAP.EndMenuResourceStorage);
 CompleteBitmapCaptured[63]:=SizeOf(MAP.EndMenuResourceStorage);
 CompleteBitmapCaptured[64]:=Ofs(MAP.EndMenuResources);
 CompleteBitmapCaptured[65]:=SizeOf(MAP.EndMenuResources);
 CompleteBitmapCaptured[66]:=Ofs(MAP.EndMenuResources.BackgroundBitmapPtr);
 CompleteBitmapCaptured[67]:=SizeOf(MAP.EndMenuResources.BackgroundBitmapPtr);
 CompleteBitmapCaptured[68]:=Ofs(MAP.EndMenuResources.PressedButtonsBitmapPtr);
 CompleteBitmapCaptured[69]:=SizeOf(MAP.EndMenuResources.PressedButtonsBitmapPtr);
 CompleteBitmapCaptured[70]:=Ofs(MAP.EndMenuResources.PressedControlId);
 CompleteBitmapCaptured[71]:=SizeOf(MAP.EndMenuResources.PressedControlId);
end;
procedure CaptureProjectedViews;
begin
 ViewCaptured[0]:=Ofs(MAP.MapScenarioSoundPathStorage);
 ViewCaptured[1]:=Ofs(MAP.MapScenarioSoundPaths.MapDirectory);
 ViewCaptured[2]:=Ofs(MAP.MapScenarioSoundPaths.ScenarioDirectory);
 ViewCaptured[3]:=Ofs(MAP.MapScenarioSoundPaths.SoundDirectory);
 ViewCaptured[4]:=SizeOf(MAP.MapScenarioSoundPaths);
 ViewCaptured[5]:=SizeOf(MAP.MapScenarioSoundPaths.MapDirectory);
 ViewCaptured[6]:=SizeOf(MAP.MapScenarioSoundPaths.ScenarioDirectory);
 ViewCaptured[7]:=SizeOf(MAP.MapScenarioSoundPaths.SoundDirectory);
 ViewCaptured[8]:=Ofs(MAP.MusicDirectoryStorage);
 ViewCaptured[9]:=Ofs(MAP.MusicDirectoryView.Directory);
 ViewCaptured[10]:=SizeOf(MAP.MusicDirectoryView.Directory);
 ViewCaptured[11]:=Ofs(MAP.BitmapPathTail);
 ViewCaptured[12]:=Ofs(MAP.MovieDirectoryView.Directory);
 ViewCaptured[13]:=SizeOf(MAP.MovieDirectoryView.Directory);
 ViewCaptured[14]:=Ofs(MAP.WindowUiStateStorage);
 ViewCaptured[15]:=Ofs(MAP.WindowUiState.References[0]);
 ViewCaptured[16]:=Ofs(MAP.WindowUiState.References[16]);
 ViewCaptured[17]:=SizeOf(MAP.WindowUiState.References);
 ViewCaptured[18]:=SizeOf(MAP.WindowUiState.References[0]);
end;
procedure CaptureStartBindings;
begin
 StartCaptured[0]:=Ofs(MAP.StartFormPtr); StartCaptured[1]:=SizeOf(MAP.StartFormPtr);
 StartCaptured[2]:=Ofs(MAP.StartNormalModeCaption); StartCaptured[3]:=SizeOf(MAP.StartNormalModeCaption);
 StartCaptured[4]:=Ofs(MAP.StartScenarioModeCaption); StartCaptured[5]:=SizeOf(MAP.StartScenarioModeCaption);
 StartCaptured[6]:=Ofs(MAP.StartScenarioDescriptions); StartCaptured[7]:=SizeOf(MAP.StartScenarioDescriptions);
 StartCaptured[8]:=SizeOf(MAP.StartScenarioDescriptions[0]);
 StartCaptured[9]:=Ofs(MAP.StartScenarioModeActive); StartCaptured[10]:=SizeOf(MAP.StartScenarioModeActive);
 StartCaptured[11]:=Ofs(MAP.LoadGameFormPtr); StartCaptured[12]:=SizeOf(MAP.LoadGameFormPtr);
 StartCaptured[13]:=Ofs(MAP.StartScenarioDescriptions[0]);
 StartCaptured[14]:=Ofs(MAP.StartScenarioDescriptions[1]);
 StartCaptured[15]:=Ofs(MAP.StartScenarioDescriptions[2]);
 StartCaptured[16]:=Ofs(MAP.StartScenarioDescriptions[3]);
 StartCaptured[17]:=Ofs(MAP.StartScenarioDescriptions[4]);
 StartCaptured[18]:=Ofs(MAP.StartScenarioDescriptions[5]);
{$IFDEF EXPANDED}
 StartCaptured[19]:=Ofs(MAP.StartScenarioDescriptions[6]);
 StartCaptured[20]:=Ofs(MAP.StartScenarioDescriptions[7]);
 StartCaptured[21]:=Ofs(MAP.StartScenarioDescriptions[8]);
 StartCaptured[22]:=Ofs(MAP.StartScenarioDescriptions[9]);
 StartCaptured[23]:=Ofs(MAP.StartScenarioDescriptions[10]);
 StartCaptured[24]:=Ofs(MAP.StartScenarioDescriptions[11]);
{$ELSE}
 StartCaptured[19]:=$FFFF; StartCaptured[20]:=$FFFF; StartCaptured[21]:=$FFFF;
 StartCaptured[22]:=$FFFF; StartCaptured[23]:=$FFFF; StartCaptured[24]:=$FFFF;
{$ENDIF}
end;
procedure WriteStartCaptions;
begin
 MAP.StartNormalModeCaption:=PathText;
 MAP.StartScenarioModeCaption:=PathText;
 MAP.StartScenarioDescriptions[0]:=PathText;
 MAP.StartScenarioDescriptions[1]:=PathText;
 MAP.StartScenarioDescriptions[2]:=PathText;
 MAP.StartScenarioDescriptions[3]:=PathText;
 MAP.StartScenarioDescriptions[4]:=PathText;
 MAP.StartScenarioDescriptions[5]:=PathText;
{$IFDEF EXPANDED}
 MAP.StartScenarioDescriptions[6]:=PathText;
 MAP.StartScenarioDescriptions[7]:=PathText;
 MAP.StartScenarioDescriptions[8]:=PathText;
 MAP.StartScenarioDescriptions[9]:=PathText;
 MAP.StartScenarioDescriptions[10]:=PathText;
 MAP.StartScenarioDescriptions[11]:=PathText;
{$ENDIF}
 MAP.StartScenarioModeActive:=1;
 MAP.StartScenarioModeActive:=0;
end;
procedure CaptureSharedTextSlots;
begin
 TextCaptured[0]:=Ofs(MAP.SharedTextPointerStorage);
 TextCaptured[1]:=SizeOf(MAP.SharedTextPointerStorage);
 TextCaptured[2]:=Ofs(MAP.SharedTextPointers);
 TextCaptured[3]:=SizeOf(MAP.SharedTextPointers);
 TextCaptured[4]:=Ofs(MAP.SharedTextPointers.CommonCaptionsPtr);
 TextCaptured[5]:=SizeOf(MAP.SharedTextPointers.CommonCaptionsPtr);
 TextCaptured[6]:=Ofs(MAP.SharedTextPointers.CurrencyTextPtr);
 TextCaptured[7]:=SizeOf(MAP.SharedTextPointers.CurrencyTextPtr);
 TextCaptured[8]:=Ofs(MAP.SharedTextPointers.SabotageHeadingPtr);
 TextCaptured[9]:=SizeOf(MAP.SharedTextPointers.SabotageHeadingPtr);
 TextCaptured[10]:=Ofs(MAP.SharedTextPointers.SabotageCancelPtr);
 TextCaptured[11]:=SizeOf(MAP.SharedTextPointers.SabotageCancelPtr);
 TextCaptured[12]:=Ofs(MAP.SharedTextPointers.SabotageApplyPtr);
 TextCaptured[13]:=SizeOf(MAP.SharedTextPointers.SabotageApplyPtr);
end;
procedure WritePaths;
begin
 PDirectoryPath(@MAP.MapScenarioSoundPathStorage[$2C])^:=PathText;
 PDirectoryPath(@MAP.MapScenarioSoundPathStorage[$BE])^:=PathText;
 PDirectoryPath(@MAP.MapScenarioSoundPathStorage[$150])^:=PathText;
{$IFDEF EXPANDED}
 MAP.UpgradeDirectoryPath:=PathText;
{$ENDIF}
 MAP.PendingGeneratedMapFileName:=PathText;
 MAP.SpeechDirectoryPaths[0]:=PathText;
 MAP.SpeechDirectoryPaths[1]:=PathText;
 MAP.SpeechDirectoryPaths[2]:=PathText;
end;
begin
 CaptureGridSlots; CaptureResourceSlots; CaptureSetupSlots; CaptureAuctionSlots;
 CaptureBitmapSlots; CaptureCompleteBitmapSlots; CaptureBindings;
 CaptureProjectedViews; CaptureSharedTextSlots; CaptureStartBindings; WritePaths; WriteStartCaptions;
end.
""")
        config = load_config(root=ROOT, target=target)
        assert config.compiler_profile == "delphi-1.0"
        assert ("-DENGLISH" in config.cflags.split()) == (target == "english")
        result = compile_ne(program, workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        image, mapping = decompile.Image(result.exe_path), result.map_path.read_text()
    symbols = {}
    for segment, offset, name in re.findall(
            r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
        symbols.setdefault(name, set()).add((int(segment, 16), int(offset, 16)))
    return image, symbols


@unittest.skipUnless(all(path.is_file() for path in REFERENCES) and shutil.which("docker"),
                     "local references and Docker required for isolated native compilation")
class PathOwnerTest(unittest.TestCase):
    def test_actual_owners_keep_both_native_layouts_and_full_string_capacity(self):
        import decompile
        from capstone.x86 import X86_OP_IMM

        layouts = {}
        # Native DS addresses identify the independently evidenced objects;
        # fixture addresses are compared relatively because the root is isolated.
        native = {"main": (0x5090, 0x5272, 0x5304, 0x5395, 0x5426, 0x54B8),
                  "english": (0x5222, 0x5496, 0x5528, 0x55B9, 0x564A, 0x56DC)}
        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)

                def function(name, image=image, symbols=symbols):
                    self.assertEqual(len(symbols.get(name, ())), 1, name)
                    segment, entry = next(iter(symbols[name]))
                    procedure = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
                    return segment, entry, procedure

                segment, _, capture = function("CaptureBindings")
                captured = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], capture)
                            if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(captured), 20)
                base, low_size = captured[:2]
                upgrade, upgrade_size, pending, pending_size = captured[5:9]
                speech = captured[9:12]
                speech_size, element_size, following = captured[12:15]
                self.assertEqual((low_size, pending_size, speech_size, element_size), (482, 145, 435, 145))
                self.assertEqual(captured[15:19], [145] * 4)
                self.assertEqual([address - base for address in captured[2:5]], [0x2C, 0xBE, 0x150])
                self.assertEqual([address - base for address in (pending, *speech, following)],
                                 [address - native[target][0] for address in native[target][1:]])
                self.assertEqual((speech[1] - speech[0], speech[2] - speech[1]), (145, 145))
                self.assertEqual(speech[0] - pending, 146)
                self.assertEqual(following - (speech[2] + 145), 1)
                if target == "english":
                    self.assertEqual((upgrade - base, upgrade_size, pending - upgrade), (482, 145, 146))
                    self.assertNotEqual(upgrade, pending)
                else:
                    self.assertEqual((upgrade, upgrade_size, pending - base), (0xFFFF, 0xFFFF, 482))
                segment, entry, writer = function("WritePaths")
                instructions = decompile.procedure_body(image.segments[segment - 1], writer)
                destinations = [*captured[2:5], *([upgrade] if target == "english" else []), pending, *speech]
                pointer_operands = [i.operands[-1].imm for i in instructions
                                    if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")]
                self.assertEqual(pointer_operands, [value for destination in destinations for value in (captured[19], destination)])
                self.assertEqual([i.operands[0].imm for i in instructions
                                  if i.mnemonic == "push" and i.operands[0].type == X86_OP_IMM], [144] * len(destinations))
                calls = [callee for (owner, site), callee in internal_far_calls(image.native).items()
                         if owner == segment and entry <= site < entry + writer.size]
                self.assertEqual(len(calls), len(destinations))
                self.assertEqual(len(set(calls)), 1)
                segment, _, views = function("CaptureProjectedViews")
                values = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], views)
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(values[:8], [base, *captured[2:5], 482, 145, 145, 145])
                self.assertEqual((values[9] - values[8], values[10]), (0x7A, 145))
                self.assertEqual((values[12] - values[11], values[13]), (0x8E, 145))
                self.assertEqual(values[12] + values[13] - base, 43)
                self.assertEqual((values[15] - values[14], values[16] - values[15], *values[17:]),
                                 (0x12, 64, 68, 4))
                layouts[target] = following - base
        self.assertEqual(layouts, {"main": 1064, "english": 1210})
        self.assertEqual(layouts["english"] - layouts["main"], 146)

    def test_bitmap_slots_keep_native_offsets_and_far_pointer_widths(self):
        import decompile
        from capstone.x86 import X86_OP_IMM

        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)
                (segment, entry), = symbols["CaptureBitmapSlots"]
                (next_segment, end), = symbols["CaptureBindings"]
                self.assertEqual(next_segment, segment)
                self.assertLess(entry, end)
                code = image.segments[segment - 1]
                # Immediate operands can resemble prologues; use the compiler's map bounds.
                instructions = list(decompile.engine().disasm(code.data[entry:end], entry))
                self.assertEqual(instructions[-1].mnemonic, "retf")
                self.assertEqual(instructions[-1].address + instructions[-1].size, end)
                values = [i.operands[-1].imm for i in instructions
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(values), 20)
                scroll_base, hint_base = values[0], values[14]
                self.assertEqual(values[::2], [
                    scroll_base, scroll_base, scroll_base + 0x32, scroll_base + 0x36,
                    scroll_base + 0x3A, scroll_base + 0x3E, scroll_base + 0x42,
                    hint_base, hint_base, hint_base + 0xFC,
                ])
                self.assertEqual(values[1::2], [70, 70, 4, 4, 4, 4, 4, 260, 256, 4])

    def test_all_bitmap_bank_fields_keep_native_offsets_and_widths(self):
        from capstone.x86 import X86_OP_IMM
        import decompile

        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)
                (segment, entry), = symbols["CaptureCompleteBitmapSlots"]
                (next_segment, end), = symbols["CaptureProjectedViews"]
                self.assertEqual(segment, next_segment)
                self.assertLess(entry, end)
                instructions = list(decompile.engine().disasm(image.segments[segment - 1].data[entry:end], entry))
                self.assertEqual(instructions[-1].mnemonic, "retf")
                self.assertEqual(instructions[-1].address + instructions[-1].size, end)
                values = [i.operands[-1].imm for i in instructions
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(values), 72)
                shared, additional, canvases, end_menu = values[0], values[40], values[52], values[62]
                self.assertEqual(values[::2], [
                    shared, shared, shared,
                    *[shared + offset for offset in (2, 6, 10, 14, 18, 22, 26, 30, 34, 38, 42, 46, 50, 54, 58, 62, 66)],
                    additional, additional, additional, additional + 4, additional + 8, additional + 12,
                    canvases, canvases, canvases + 6, canvases + 30, canvases + 34,
                    end_menu, end_menu, end_menu, end_menu + 4, end_menu + 8,
                ])
                self.assertEqual(values[1::2], [70, 70, 2, *([4] * 17), 16, 16, 4, 4, 4, 4,
                                                2, 36, 2, 2, 2, 10, 10, 4, 4, 1])

    def test_shared_text_pointers_reuse_the_twenty_byte_owner(self):
        from capstone.x86 import X86_OP_IMM
        import decompile

        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)
                (segment, entry), = symbols["CaptureSharedTextSlots"]
                (next_segment, end), = symbols["WritePaths"]
                self.assertEqual(segment, next_segment)
                instructions = decompile.engine().disasm(image.segments[segment - 1].data[entry:end], entry)
                values = [i.operands[-1].imm for i in instructions
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(values), 14)
                owner = values[0]
                self.assertEqual(values[::2], [owner, owner, *[owner + offset for offset in (0, 4, 8, 12, 16)]])
                self.assertEqual(values[1::2], [20, 20, 4, 4, 4, 4, 4])

    def test_auction_decisions_keep_native_offsets_and_signed_selection(self):
        from capstone.x86 import X86_OP_IMM
        import decompile

        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)
                (segment, entry), = symbols["CaptureAuctionSlots"]
                (next_segment, end), = symbols["CaptureBitmapSlots"]
                self.assertEqual(segment, next_segment)
                instructions = decompile.engine().disasm(image.segments[segment - 1].data[entry:end], entry)
                values = [i.operands[-1].imm for i in instructions
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(values), 28)
                mode, auction, sabotage = values[0], values[2], values[14]
                self.assertEqual(values[::2], [mode, auction, auction, auction + 16, auction + 44,
                                               auction + 48, auction + 124, sabotage, sabotage + 22,
                                               auction, auction + 2, auction + 2, auction + 4, auction + 6])
                self.assertEqual(values[1::2], [24, 126, 126, 4, 4, 2, 1, 22, 4, 2, 4, 2, 2, 4])

    def test_setup_views_keep_storage_extents_and_string_capacities(self):
        from capstone.x86 import X86_OP_IMM
        import decompile

        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)
                (segment, entry), = symbols["CaptureSetupSlots"]
                (next_segment, end), = symbols["CaptureAuctionSlots"]
                self.assertEqual(segment, next_segment)
                instructions = decompile.engine().disasm(image.segments[segment - 1].data[entry:end], entry)
                values = [i.operands[-1].imm for i in instructions
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(values), 16)
                installation, wave, snapshot = values[0], values[4], values[8]
                self.assertEqual(values[::2], [installation, installation, wave, wave + 4,
                                               snapshot, snapshot, snapshot, snapshot + 8])
                self.assertEqual(values[1::2], [146, 145, 8, 4, 264, 264, 8, 256])

    def test_resource_slots_keep_native_offsets_and_pointer_widths(self):
        from capstone.x86 import X86_OP_IMM
        import decompile

        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)
                (segment, entry), = symbols["CaptureResourceSlots"]
                (next_segment, end), = symbols["CaptureSetupSlots"]
                self.assertEqual(segment, next_segment)
                instructions = decompile.engine().disasm(image.segments[segment - 1].data[entry:end], entry)
                values = [i.operands[-1].imm for i in instructions
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(values), 20)
                graphic, terrain, building = values[0], values[10], values[16]
                self.assertEqual(values[::2], [graphic, graphic, graphic, graphic + 2, graphic + 6,
                                               terrain, terrain, terrain + 4, building, building])
                self.assertEqual(values[1::2], [10, 10, 1, 4, 4, 8, 4, 4, 4, 4])

    def test_isometric_grid_spans_existing_fragments_with_native_strides(self):
        from capstone.x86 import X86_OP_IMM
        import decompile

        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)
                (segment, entry), = symbols["CaptureGridSlots"]
                (next_segment, end), = symbols["CaptureResourceSlots"]
                self.assertEqual(segment, next_segment)
                instructions = decompile.engine().disasm(image.segments[segment - 1].data[entry:end], entry)
                values = [i.operands[-1].imm for i in instructions
                          if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(values), 18)
                base = values[0]
                self.assertEqual(values[::2], [base, base + 610, base, base, base + 4, base + 244,
                                               base + 2680, base + 2682, base + 2684])
                self.assertEqual(values[1::2], [610, 2074, 2684, 4, 4, 4, 4, 2, 2])

    def test_start_caption_owners_keep_native_extents_and_byte_mode(self):
        import decompile
        from capstone.x86 import X86_OP_IMM, X86_OP_MEM

        native = {"main": (0x66CA, 0x66CE, 0x67CE, 0x68CE, 0x6ECE, 0x6ED0),
                  "english": (0x68EE, 0x68F2, 0x69F2, 0x6AF2, 0x76F2, 0x76F4)}
        extents = {}
        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)

                def procedure(name, image=image, symbols=symbols):
                    self.assertEqual(len(symbols.get(name, ())), 1, name)
                    segment, entry = next(iter(symbols[name]))
                    function = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
                    return segment, entry, function

                def captured(name, image=image, procedure=procedure):
                    segment, _, function = procedure(name)
                    return [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], function)
                            if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]

                values = captured("CaptureStartBindings")
                self.assertEqual(len(values), 25)
                form, pointer_size, normal, normal_size, scenario, scenario_size = values[:6]
                descriptions, descriptions_size, description_size, mode, mode_size, following, following_size = values[6:13]
                count = 12 if target == "english" else 6
                self.assertEqual((pointer_size, normal_size, scenario_size, description_size, mode_size, following_size),
                                 (4, 256, 256, 256, 1, 4))
                self.assertEqual(descriptions_size, count * 256)
                self.assertEqual([address - form for address in (normal, scenario, descriptions, mode, following)],
                                 [address - native[target][0] for address in native[target][1:]])
                self.assertEqual((normal, scenario, descriptions), (form + 4, form + 260, form + 516))
                addresses = values[13:13 + count]
                self.assertEqual(addresses, [descriptions + 256 * index for index in range(count)])
                if target == "main":
                    self.assertEqual(values[19:], [0xFFFF] * 6)
                self.assertEqual(mode, descriptions + descriptions_size)
                self.assertEqual(mode - form, 3588 if target == "english" else 2052)
                # Exactly one native alignment byte follows the byte-sized mode;
                # any ghost caption/control bank would move the next real owner.
                self.assertEqual(following, mode + 2)
                self.assertEqual(following % 2, 0)
                extents[target] = following - form
                segment, entry, writer = procedure("WriteStartCaptions")
                instructions = decompile.procedure_body(image.segments[segment - 1], writer)
                source = captured("CaptureBindings")[19]
                destinations = [normal, scenario, *addresses]
                self.assertEqual([i.operands[-1].imm for i in instructions
                                  if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")],
                                 [value for destination in destinations for value in (source, destination)])
                self.assertEqual([i.operands[0].imm for i in instructions
                                  if i.mnemonic == "push" and i.operands[0].type == X86_OP_IMM], [255] * len(destinations))
                stores = [i for i in instructions if i.mnemonic == "mov" and i.operands[0].type == X86_OP_MEM]
                self.assertEqual([(i.operands[0].mem.disp, i.operands[0].size, i.operands[1].imm) for i in stores],
                                 [(mode, 1, 1), (mode, 1, 0)])
                calls = [callee for (owner, site), callee in internal_far_calls(image.native).items()
                         if owner == segment and entry <= site < entry + writer.size]
                self.assertEqual(len(calls), count + 2)
                self.assertEqual(len(set(calls)), 1)
        self.assertEqual(extents, {"main": 2054, "english": 3590})
        self.assertEqual(extents["english"] - extents["main"], 1536)
