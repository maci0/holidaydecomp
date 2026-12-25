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
  PShortString = ^string;
  { What MAP.BackgroundFormPtr points at: +0x184 holds the startup TTimer. Types only, no allocation. }
  PBackgroundFormView = ^TBackgroundFormView;
  TBackgroundFormView = packed record
    FormAndLeadingControls: array[1..VclFormBytes + 8] of Byte;
    StartupTimer: Pointer;                        { 0x184 }
    MusicPlayerAndFilmPanel: array[0..7] of Byte;
    LoadMapFlag: Byte;
    ScenarioModeFlag: Boolean;
  end;
  { Indexed by owner id: element N is DATEN.OwnerColorState.PlayerColorOrder[N - 1]. }
  TOwnerPaletteIndices = array[0..8] of Byte;
  POwnerPaletteIndices = ^TOwnerPaletteIndices;
{$IFDEF MULTIPLAYER}
const
  MaxCompanies = 8;

procedure InitializeLanCompanies;
{$ENDIF}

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
  public
    PlayerNameInput: DATEN.TTextInputCallbacks;
    EconomyLevelSlider: TStartEconomyLevelSlider;
    procedure ShowStartWindow;
    procedure LoadStartWindowText;
    procedure InitializeStartWindow;
    procedure ReleaseStartWindowBitmaps;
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
  with TStartform(MAP.StartFormPtr) do
  begin
    if MAP.StartScenarioModeActive = 0 then
    begin
      MAP.StartScenarioModeActive := 1;
      DATEN.ScenarioIndex := 1;
      OpponentCountRowMiddleLabel.Disable(Bild, BackgroundBitmap);
      OpponentCountLabel.Disable(Bild, BackgroundBitmap);
      TerrainPresetRowLeftLabel.Disable(Bild, BackgroundBitmap);
      TerrainPresetRowCenterLabel.Disable(Bild, BackgroundBitmap);
      TerrainPresetRowRightLabel.Disable(Bild, BackgroundBitmap);
      TerrainPresetColumnLeftLabel.Disable(Bild, BackgroundBitmap);
      TerrainPresetColumnCenterLabel.Disable(Bild, BackgroundBitmap);
      TerrainPresetColumnRightLabel.Disable(Bild, BackgroundBitmap);
      RiverCountLeftLabel.Disable(Bild, BackgroundBitmap);
      RiverCountCenterLabel.Disable(Bild, BackgroundBitmap);
      RiverCountRightLabel.Disable(Bild, BackgroundBitmap);
      TerrainGeneratorModeLabel.Disable(Bild, BackgroundBitmap);
      Mode0Toggle.Disable(Bild, BackgroundBitmap);
      Mode2Toggle.Disable(Bild, BackgroundBitmap);
      Mode1Toggle.Disable(Bild, BackgroundBitmap);
      TerrainPresetRowSlider.Disable(Bild, BackgroundBitmap);
      TerrainPresetColumnSlider.Disable(Bild, BackgroundBitmap);
      OpponentCountSlider.Disable(Bild, BackgroundBitmap);
      RiverCountSlider.Disable(Bild, BackgroundBitmap);
      ScenarioModeButton.Text := MAP.StartScenarioModeCaption;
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
      LogicalCanvas(Bild).Draw(0, 0, BackgroundBitmap);
{$ELSE}
      Bild.Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
      ScenarioDescriptionLabel.Enable(Bild);
      Scenario1Toggle.Enable(Bild);
      Scenario2Toggle.Enable(Bild);
      Scenario3Toggle.Enable(Bild);
      Scenario4Toggle.Enable(Bild);
      Scenario5Toggle.Enable(Bild);
      Scenario6Toggle.Enable(Bild);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
      if not MAP.GermanRetailMedia then
      begin
{$ENDIF}
      Scenario8Toggle.Enable(Bild);
      Scenario9Toggle.Enable(Bild);
      Scenario10Toggle.Enable(Bild);
      Scenario11Toggle.Enable(Bild);
      Scenario12Toggle.Enable(Bild);
      Scenario13Toggle.Enable(Bild);
{$IFDEF HD_WIN32}
      end;
{$ENDIF}
{$ENDIF}
    end
    else
    begin
      MAP.StartScenarioModeActive := 0;
      DATEN.ScenarioIndex := 0;
      ScenarioDescriptionLabel.Disable(Bild, BackgroundBitmap);
      Scenario1Toggle.Disable(Bild, BackgroundBitmap);
      Scenario2Toggle.Disable(Bild, BackgroundBitmap);
      Scenario3Toggle.Disable(Bild, BackgroundBitmap);
      Scenario4Toggle.Disable(Bild, BackgroundBitmap);
      Scenario5Toggle.Disable(Bild, BackgroundBitmap);
      Scenario6Toggle.Disable(Bild, BackgroundBitmap);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
      if not MAP.GermanRetailMedia then
      begin
{$ENDIF}
      Scenario8Toggle.Disable(Bild, BackgroundBitmap);
      Scenario9Toggle.Disable(Bild, BackgroundBitmap);
      Scenario10Toggle.Disable(Bild, BackgroundBitmap);
      Scenario11Toggle.Disable(Bild, BackgroundBitmap);
      Scenario12Toggle.Disable(Bild, BackgroundBitmap);
      Scenario13Toggle.Disable(Bild, BackgroundBitmap);
{$IFDEF HD_WIN32}
      end;
{$ENDIF}
{$ENDIF}
      BackgroundBitmap.Free;
      BackgroundBitmap := TBitmap.Create;
      BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
{$IFDEF HD}
      LogicalCanvas(Bild).Draw(0, 0, BackgroundBitmap);
{$ELSE}
      Bild.Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
      OpponentCountRowMiddleLabel.Enable(Bild);
      OpponentCountLabel.Enable(Bild);
      TerrainPresetRowLeftLabel.Enable(Bild);
      TerrainPresetRowCenterLabel.Enable(Bild);
      TerrainPresetRowRightLabel.Enable(Bild);
      TerrainPresetColumnLeftLabel.Enable(Bild);
      TerrainPresetColumnCenterLabel.Enable(Bild);
      TerrainPresetColumnRightLabel.Enable(Bild);
      RiverCountLeftLabel.Enable(Bild);
      RiverCountCenterLabel.Enable(Bild);
      RiverCountRightLabel.Enable(Bild);
      TerrainGeneratorModeLabel.Enable(Bild);
      Mode0Toggle.Enable(Bild);
      Mode2Toggle.Enable(Bild);
      Mode1Toggle.Enable(Bild);
      TerrainPresetRowSlider.Enable(Bild);
      TerrainPresetColumnSlider.Enable(Bild);
      OpponentCountSlider.Enable(Bild);
      RiverCountSlider.Enable(Bild);
      ScenarioModeButton.Text := MAP.StartNormalModeCaption;
    end;
    StartGameButton.Draw(Bild);
    ScenarioModeButton.Draw(Bild);
    LoadGameButton.Draw(Bild);
    ExitButton.Draw(Bild);
    FullWidthLabel.Draw(Bild);
    CreditHeaderLabel.Draw(Bild);
    ColorRowLeftLabel.Draw(Bild);
    PlayerNameLabel.Draw(Bild);
    PlayerNameInput.Draw(Bild);
    EconomyLevelSlider.Draw(Bild);
    EconomyLevelCaptionLabel.Draw(Bild);
    EconomyLevelCenterLabel.Draw(Bild);
    EconomyLevelRightLabel.Draw(Bild);
    YellowToggle.Draw(Bild);
    OrangeToggle.Draw(Bild);
    RedToggle.Draw(Bild);
    PurpleToggle.Draw(Bild);
    PinkToggle.Draw(Bild);
    CyanToggle.Draw(Bild);
    BlueToggle.Draw(Bild);
    GreenToggle.Draw(Bild);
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
  DATEN.ScenarioIndex := 1;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF ENGLISH}
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
{$ENDIF}
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[0];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b1782 }
{ ADDRESS: MAIN 0x000b1584 }
procedure TStartScenario2Toggle.Activate;
begin
  DATEN.ScenarioIndex := 2;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF ENGLISH}
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
{$ENDIF}
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[1];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b18f1 }
{ ADDRESS: MAIN 0x000b1663 }
procedure TStartScenario3Toggle.Activate;
begin
  DATEN.ScenarioIndex := 3;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF ENGLISH}
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
{$ENDIF}
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[2];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b1a60 }
{ ADDRESS: MAIN 0x000b1742 }
procedure TStartScenario4Toggle.Activate;
begin
  DATEN.ScenarioIndex := 4;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF ENGLISH}
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
{$ENDIF}
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[3];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b1bcf }
{ ADDRESS: MAIN 0x000b1821 }
procedure TStartScenario5Toggle.Activate;
begin
  DATEN.ScenarioIndex := 5;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF ENGLISH}
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
{$ENDIF}
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[4];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b1d3e }
{ ADDRESS: MAIN 0x000b1900 }
procedure TStartScenario6Toggle.Activate;
begin
  DATEN.ScenarioIndex := 6;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
{$IFDEF ENGLISH}
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
{$ENDIF}
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[5];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000b1ead }
procedure TStartScenario8Toggle.Activate;
begin
  DATEN.ScenarioIndex := 8;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[6];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b201c }
procedure TStartScenario9Toggle.Activate;
begin
  DATEN.ScenarioIndex := 9;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
    Scenario8Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[7];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b218b }
procedure TStartScenario10Toggle.Activate;
begin
  DATEN.ScenarioIndex := 10;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[8];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b22fa }
procedure TStartScenario11Toggle.Activate;
begin
  DATEN.ScenarioIndex := 11;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[9];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b2469 }
procedure TStartScenario12Toggle.Activate;
begin
  DATEN.ScenarioIndex := 12;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario13Toggle.ClearSelection(Bild);
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[10];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
  end;
end;

{ ADDRESS: ENGLISH 0x000b25d8 }
procedure TStartScenario13Toggle.Activate;
begin
  DATEN.ScenarioIndex := 13;
  with TStartform(MAP.StartFormPtr) do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
    Scenario8Toggle.ClearSelection(Bild);
    Scenario9Toggle.ClearSelection(Bild);
    Scenario10Toggle.ClearSelection(Bild);
    Scenario11Toggle.ClearSelection(Bild);
    Scenario12Toggle.ClearSelection(Bild);
    ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[11];
    ScenarioDescriptionLabel.RestoreBackground(Bild, BackgroundBitmap);
    ScenarioDescriptionLabel.Draw(Bild);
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
procedure TStartform.ShowStartWindow;
begin
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
{$IFDEF HD}
  LogicalCanvas(Bild).Draw(0, 0, BackgroundBitmap);
{$ELSE}
  Bild.Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
  TerrainPresetRowSlider.Enable(Bild);
  TerrainPresetColumnSlider.Enable(Bild);
  OpponentCountSlider.Enable(Bild);
  RiverCountSlider.Enable(Bild);
  StartGameButton.Enable(Bild);
  EconomyLevelSlider.Enable(Bild);
  EconomyLevelCaptionLabel.Enable(Bild);
  EconomyLevelCenterLabel.Enable(Bild);
  EconomyLevelRightLabel.Enable(Bild);
  ScenarioModeButton.Enable(Bild);
  LoadGameButton.Enable(Bild);
  ExitButton.Enable(Bild);
  FullWidthLabel.Enable(Bild);
  CreditHeaderLabel.Enable(Bild);
  ColorRowLeftLabel.Enable(Bild);
  PlayerNameLabel.Enable(Bild);
  OpponentCountRowMiddleLabel.Enable(Bild);
  OpponentCountLabel.Enable(Bild);
  TerrainPresetRowLeftLabel.Enable(Bild);
  TerrainPresetRowCenterLabel.Enable(Bild);
  TerrainPresetRowRightLabel.Enable(Bild);
  TerrainPresetColumnLeftLabel.Enable(Bild);
  TerrainPresetColumnCenterLabel.Enable(Bild);
  TerrainPresetColumnRightLabel.Enable(Bild);
  RiverCountLeftLabel.Enable(Bild);
  RiverCountCenterLabel.Enable(Bild);
  RiverCountRightLabel.Enable(Bild);
  TerrainGeneratorModeLabel.Enable(Bild);
  Mode0Toggle.Enable(Bild);
  Mode2Toggle.Enable(Bild);
  Mode1Toggle.Enable(Bild);
  PlayerNameInput.Enable(Bild);
  YellowToggle.Enable(Bild);
  OrangeToggle.Enable(Bild);
  RedToggle.Enable(Bild);
  PurpleToggle.Enable(Bild);
  PinkToggle.Enable(Bild);
  CyanToggle.Enable(Bild);
  BlueToggle.Enable(Bild);
  GreenToggle.Enable(Bild);
  Bild.Refresh;
  TForm(MAP.StartFormPtr).Show;
end;

{ ADDRESS: ENGLISH 0x000b2c38 }
{ ADDRESS: MAIN 0x000b1ed0 }
procedure TStartform.LoadStartWindowText;
var
  CaptionFile: System.Text;
  Line: string;
begin
  {$I-}
  System.Assign(CaptionFile, PShortString(@MAP.TextFilesDirectory)^ + 'Start.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  FullWidthLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  CreditHeaderLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  StartGameButton.Text := Line;
  ReadLn(CaptionFile, Line);
  ColorRowLeftLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  OpponentCountRowMiddleLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  TerrainGeneratorModeLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  Mode0Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  Mode1Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  Mode2Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  TerrainPresetRowLeftLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  TerrainPresetRowCenterLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  TerrainPresetRowRightLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  TerrainPresetColumnLeftLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  TerrainPresetColumnCenterLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  TerrainPresetColumnRightLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  RiverCountLeftLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  RiverCountCenterLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  RiverCountRightLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  PlayerNameLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  ReadLn(CaptionFile, Line);
  AuxiliaryButton.Text := Line;
  ReadLn(CaptionFile, Line);
  LoadGameButton.Text := Line;
  ReadLn(CaptionFile, Line);
  ReadLn(CaptionFile, Line);
  MAP.StartNormalModeCaption := Line;
  ReadLn(CaptionFile, Line);
  EconomyLevelCaptionLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  EconomyLevelCenterLabel.Text := Line;
  ReadLn(CaptionFile, Line);
  EconomyLevelRightLabel.Text := Line;
  System.Close(CaptionFile);
{$IFDEF ENGLISH}
  System.Assign(CaptionFile, PShortString(@MAP.UpgradeDirectoryPath)^ + 'szenario.txt');
{$ELSE}
  System.Assign(CaptionFile, PShortString(@MAP.TextFilesDirectory)^ + 'szenario.txt');
{$ENDIF}
  Reset(CaptionFile);
  ReadLn(CaptionFile, Line);
  Scenario1Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[0] := Line;
  ReadLn(CaptionFile, Line);
  Scenario2Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[1] := Line;
  ReadLn(CaptionFile, Line);
  Scenario3Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[2] := Line;
  ReadLn(CaptionFile, Line);
  Scenario4Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[3] := Line;
  ReadLn(CaptionFile, Line);
  Scenario5Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[4] := Line;
  ReadLn(CaptionFile, Line);
  Scenario6Toggle.Text := Line;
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
  Scenario8Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[6] := Line;
  ReadLn(CaptionFile, Line);
  Scenario9Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[7] := Line;
  ReadLn(CaptionFile, Line);
  Scenario10Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[8] := Line;
  ReadLn(CaptionFile, Line);
  Scenario11Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[9] := Line;
  ReadLn(CaptionFile, Line);
  Scenario12Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[10] := Line;
  ReadLn(CaptionFile, Line);
  Scenario13Toggle.Text := Line;
  ReadLn(CaptionFile, Line);
  MAP.StartScenarioDescriptions[11] := Line;
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  System.Close(CaptionFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000b378f }
{ ADDRESS: MAIN 0x000b27e6 }
procedure TStartform.InitializeStartWindow;
begin
  BackgroundBitmap := TBitmap.Create;
  SliderDecreaseBitmap := TBitmap.Create;
  SliderIncreaseBitmap := TBitmap.Create;
  SliderDecreasePressedBitmap := TBitmap.Create;
  SliderIncreasePressedBitmap := TBitmap.Create;
  SliderThumbBitmap := TBitmap.Create;
  SliderTrackBitmap := TBitmap.Create;
  ButtonBitmap := TBitmap.Create;
  ButtonPressedBitmap := TBitmap.Create;
  ModeToggleBitmap := TBitmap.Create;
  ModeToggleSelectedBitmap := TBitmap.Create;
{$IFDEF ENGLISH}
  ScenarioToggleBitmap := TBitmap.Create;
  ScenarioToggleSelectedBitmap := TBitmap.Create;
{$ENDIF}
  YellowToggleBitmap := TBitmap.Create;
  OrangeToggleBitmap := TBitmap.Create;
  RedToggleBitmap := TBitmap.Create;
  PurpleToggleBitmap := TBitmap.Create;
  PinkToggleBitmap := TBitmap.Create;
  CyanToggleBitmap := TBitmap.Create;
  BlueToggleBitmap := TBitmap.Create;
  GreenToggleBitmap := TBitmap.Create;
  YellowToggleSelectedBitmap := TBitmap.Create;
  OrangeToggleSelectedBitmap := TBitmap.Create;
  RedToggleSelectedBitmap := TBitmap.Create;
  PurpleToggleSelectedBitmap := TBitmap.Create;
  PinkToggleSelectedBitmap := TBitmap.Create;
  CyanToggleSelectedBitmap := TBitmap.Create;
  BlueToggleSelectedBitmap := TBitmap.Create;
  GreenToggleSelectedBitmap := TBitmap.Create;
  BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
  SliderDecreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrli.bmp');
  SliderIncreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrre.bmp');
  SliderDecreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrlipr.bmp');
  SliderIncreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrrepr.bmp');
  SliderThumbBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrolli.bmp');
  SliderTrackBitmap.LoadFromFile(MAP.BitmapDirectory + 'scrpanel.bmp');
  ButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stkn.bmp');
  ButtonPressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stknpr.bmp');
  ModeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strakn.bmp');
  ModeToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'straknpr.bmp');
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if not MAP.GermanRetailMedia then
  begin
{$ENDIF}
  ScenarioToggleBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'strakn2.bmp');
  ScenarioToggleSelectedBitmap.LoadFromFile(PShortString(@MAP.UpgradeDirectoryPath)^ + 'strakn2p.bmp');
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ENDIF}
  YellowToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgelb.bmp');
  OrangeToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'storan.bmp');
  RedToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strot.bmp');
  PurpleToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stlila.bmp');
  PinkToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'strosa.bmp');
  CyanToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stcyan.bmp');
  BlueToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stblau.bmp');
  GreenToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgrue.bmp');
  YellowToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgelbpr.bmp');
  OrangeToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'storanpr.bmp');
  RedToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'strotpr.bmp');
  PurpleToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stlilapr.bmp');
  PinkToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'strosapr.bmp');
  CyanToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stcyanpr.bmp');
  BlueToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stblaupr.bmp');
  GreenToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'stgruepr.bmp');
  PNativeStartEconomyLevelSlider(@EconomyLevelSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap,
    @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 322, 194, 96, 16);
  PNativeStartRiverCountSlider(@RiverCountSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap,
    @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 322, 280, 96, 16);
  PNativeStartTerrainPresetColumnSlider(@TerrainPresetColumnSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap,
    @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 322, 260, 96, 16);
  PNativeStartTerrainPresetRowSlider(@TerrainPresetRowSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap,
    @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 322, 240, 96, 16);
  PNativeStartOpponentCountSlider(@OpponentCountSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap,
    @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 322, 220, 96, 16);
  PNativeStartGameButton(@StartGameButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', 9, 338, 306, 144, 22);
  PNativeStartScenarioModeButton(@ScenarioModeButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', 9, 18, 306, 144, 22);
  PNativeStartLoadButton(@LoadGameButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', 9, 178, 306, 144, 22);
  PNativeStartExitButton(@ExitButton)^.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  DATEN.PNativeTextLabel(@FullWidthLabel)^.Initialize('', 1, 1, 0, 60, 500, 16);
  DATEN.PNativeTextLabel(@CreditHeaderLabel)^.Initialize('', 0, 10, 18, 85, 140, 16);
  DATEN.PNativeTextLabel(@FirstCreditNameLabel)^.Initialize('Moritz Baer', 0, 9, 172, 28, 140, 24);
  DATEN.PNativeTextLabel(@SecondCreditNameLabel)^.Initialize('Niels Kokkelink', 0, 9, 172, 52, 140, 24);
  DATEN.PNativeTextLabel(@ThirdCreditNameLabel)^.Initialize('Rainer Michael', 0, 9, 172, 76, 140, 24);
  DATEN.PNativeTextLabel(@SecondaryWideLabel)^.Initialize('', 1, 9, 0, 104, 425, 15);
  DATEN.PNativeTextLabel(@OpponentCountRowMiddleLabel)^.Initialize('', 0, 9, 170, 220, 180, 16);
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then LimitLanOpponents;
{$ENDIF}
  DATEN.PNativeTextLabel(@OpponentCountLabel)^.Initialize(
    IntToStr(DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]), 1, 9, 304, 220, 16, 16);
  DATEN.PNativeTextLabel(@TerrainPresetRowLeftLabel)^.Initialize('', 0, 9, 170, 240, 85, 16);
  DATEN.PNativeTextLabel(@TerrainPresetRowCenterLabel)^.Initialize('', 2, 9, 260, 240, 52, 16);
  DATEN.PNativeTextLabel(@TerrainPresetRowRightLabel)^.Initialize('', 0, 9, 428, 240, 60, 16);
  DATEN.PNativeTextLabel(@TerrainPresetColumnLeftLabel)^.Initialize('', 0, 9, 170, 260, 85, 16);
  DATEN.PNativeTextLabel(@TerrainPresetColumnCenterLabel)^.Initialize('', 2, 9, 260, 260, 52, 16);
  DATEN.PNativeTextLabel(@TerrainPresetColumnRightLabel)^.Initialize('', 0, 9, 428, 260, 60, 16);
  DATEN.PNativeTextLabel(@RiverCountLeftLabel)^.Initialize('', 0, 9, 170, 280, 85, 16);
  DATEN.PNativeTextLabel(@RiverCountCenterLabel)^.Initialize('', 2, 9, 260, 280, 52, 16);
  DATEN.PNativeTextLabel(@RiverCountRightLabel)^.Initialize('', 0, 9, 428, 280, 60, 16);
  DATEN.PNativeTextLabel(@EconomyLevelCaptionLabel)^.Initialize('', 1, 9, 300, 174, 140, 16);
  DATEN.PNativeTextLabel(@EconomyLevelCenterLabel)^.Initialize('', 2, 9, 260, 194, 52, 16);
  DATEN.PNativeTextLabel(@EconomyLevelRightLabel)^.Initialize('', 0, 9, 428, 194, 60, 16);
  DATEN.PNativeTextLabel(@TerrainGeneratorModeLabel)^.Initialize('', 0, 9, 18, 220, 118, 16);
  DATEN.PNativeTextLabel(@ColorRowLeftLabel)^.Initialize('', 2, 9, 4, 194, 65, 16);
  DATEN.PNativeTextLabel(@PlayerNameLabel)^.Initialize('', 2, 9, 4, 174, 65, 16);
  PNativeStartMode0Toggle(@Mode0Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 240, 118, 16);
  PNativeStartMode2Toggle(@Mode2Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 280, 118, 16);
  PNativeStartMode1Toggle(@Mode1Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 260, 118, 16);
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch and (DATEN.LanPlayerName <> '') then DATEN.TileOwnerDisplayNames[1] := DATEN.LanPlayerName;
{$ENDIF}
  DATEN.PNativeStartTextInput(@PlayerNameInput)^.Initialize(
    12, DATEN.TileOwnerDisplayNames[1], 9, 11, 74, 174, 156, 16);
  PNativeStartYellowToggle(@YellowToggle)^.Initialize(
    @YellowToggleBitmap, @YellowToggleSelectedBitmap, '', 0, 9, 74, 194, 16, 16);
  PNativeStartOrangeToggle(@OrangeToggle)^.Initialize(
    @OrangeToggleBitmap, @OrangeToggleSelectedBitmap, '', 0, 9, 94, 194, 16, 16);
  PNativeStartRedToggle(@RedToggle)^.Initialize(
    @RedToggleBitmap, @RedToggleSelectedBitmap, '', 0, 9, 114, 194, 16, 16);
  PNativeStartPurpleToggle(@PurpleToggle)^.Initialize(
    @PurpleToggleBitmap, @PurpleToggleSelectedBitmap, '', 0, 9, 134, 194, 16, 16);
  PNativeStartPinkToggle(@PinkToggle)^.Initialize(
    @PinkToggleBitmap, @PinkToggleSelectedBitmap, '', 0, 9, 154, 194, 16, 16);
  PNativeStartCyanToggle(@CyanToggle)^.Initialize(
    @CyanToggleBitmap, @CyanToggleSelectedBitmap, '', 0, 9, 174, 194, 16, 16);
  PNativeStartBlueToggle(@BlueToggle)^.Initialize(
    @BlueToggleBitmap, @BlueToggleSelectedBitmap, '', 0, 9, 194, 194, 16, 16);
  PNativeStartGreenToggle(@GreenToggle)^.Initialize(
    @GreenToggleBitmap, @GreenToggleSelectedBitmap, '', 0, 9, 214, 194, 16, 16);
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
  DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Initialize('', 1, 10, 16, 260, 468, 37);
  PNativeStartScenario1Toggle(@Scenario1Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 220, 130, 16);
  PNativeStartScenario2Toggle(@Scenario2Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 240, 130, 16);
  PNativeStartScenario3Toggle(@Scenario3Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 220, 130, 16);
  PNativeStartScenario4Toggle(@Scenario4Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 240, 130, 16);
  PNativeStartScenario5Toggle(@Scenario5Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 220, 130, 16);
  PNativeStartScenario6Toggle(@Scenario6Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 240, 130, 16);
  end
  else
  begin
{$ENDIF}
  DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Initialize('', 1, 10, 16, 269, 468, 30);
  PNativeStartScenario1Toggle(@Scenario1Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 5, 219, 111, 13);
  PNativeStartScenario2Toggle(@Scenario2Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 5, 236, 111, 13);
  PNativeStartScenario3Toggle(@Scenario3Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 5, 253, 111, 13);
  PNativeStartScenario4Toggle(@Scenario4Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 119, 219, 129, 13);
  PNativeStartScenario5Toggle(@Scenario5Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 119, 236, 129, 13);
  PNativeStartScenario6Toggle(@Scenario6Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 119, 253, 129, 13);
  PNativeStartScenario8Toggle(@Scenario8Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 251, 219, 120, 13);
  PNativeStartScenario9Toggle(@Scenario9Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 251, 236, 120, 13);
  PNativeStartScenario10Toggle(@Scenario10Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 251, 253, 120, 13);
  PNativeStartScenario11Toggle(@Scenario11Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 374, 219, 120, 13);
  PNativeStartScenario12Toggle(@Scenario12Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 374, 236, 120, 13);
  PNativeStartScenario13Toggle(@Scenario13Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', 0, 9, 10, 374, 253, 120, 13);
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
  DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Initialize('', 1, 10, 16, 260, 468, 37);
  PNativeStartScenario1Toggle(@Scenario1Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 220, 130, 16);
  PNativeStartScenario2Toggle(@Scenario2Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 18, 240, 130, 16);
  PNativeStartScenario3Toggle(@Scenario3Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 220, 130, 16);
  PNativeStartScenario4Toggle(@Scenario4Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 179, 240, 130, 16);
  PNativeStartScenario5Toggle(@Scenario5Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 220, 130, 16);
  PNativeStartScenario6Toggle(@Scenario6Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', 0, 9, 10, 339, 240, 130, 16);
{$ENDIF}
  PNativeStartAuxiliaryButton(@AuxiliaryButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', 9, 8, 142, 144, 22);
  Height := 334;
  Width := 500;
  Bild.Height := 334;
  Bild.Width := 500;
  Bild.Top := 0;
  Bild.Left := 0;
{$IFDEF HD}
  PrepareScaledBitmap(Bild);
  ScalePanel(Self, Bild);
{$ENDIF}
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
  MAP.StartScenarioModeActive := 0;
  LoadStartWindowText;
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then
    if MAP.LocaleMode = 0 then
    begin
      StartGameButton.Text := '2 Spieler';
      LoadGameButton.Text := 'LAN-Spiel laden';
    end
    else
    begin
      StartGameButton.Text := '2 players';
      LoadGameButton.Text := 'Load LAN game';
    end;
{$ENDIF}
  ScenarioModeButton.Text := MAP.StartNormalModeCaption;
  with EconomyLevelSlider do
  begin
    Minimum := 0;
    Maximum := 2;
    Value := DATEN.EconomyDifficulty;
  end;
  with RiverCountSlider do
  begin
    Minimum := 0;
    Maximum := 10;
    Value := DATEN.GeneratedRiverCount;
  end;
  with TerrainPresetColumnSlider do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetColumn;
  end;
  with TerrainPresetRowSlider do
  begin
    Minimum := 0;
    Maximum := 4;
    Value := DATEN.TerrainPresetRow;
  end;
  with OpponentCountSlider do
  begin
    Minimum := 0;
    Maximum := {$IFDEF MULTIPLAYER}MaxCompanies - DATEN.HumanCompanies{$ELSE}7{$ENDIF};
    Value := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex];
  end;
  case DATEN.TerrainGeneratorMode of
    0: Mode0Toggle.Selected := 1;
    1: Mode1Toggle.Selected := 1;
    2: Mode2Toggle.Selected := 1;
  end;
{$IFDEF MULTIPLAYER}
  if DATEN.LanMatch then ShowLanMode;
{$ENDIF}
  YellowToggle.Selected := 1;
  Scenario1Toggle.Selected := 1;
  ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[0];
end;

{ ADDRESS: ENGLISH 0x000b4ce9 }
{ ADDRESS: MAIN 0x000b3b61 }
procedure TStartform.ReleaseStartWindowBitmaps;
begin
  BackgroundBitmap.Free;
  SliderDecreaseBitmap.Free;
  SliderIncreaseBitmap.Free;
  SliderDecreasePressedBitmap.Free;
  SliderIncreasePressedBitmap.Free;
  SliderThumbBitmap.Free;
  SliderTrackBitmap.Free;
  ButtonBitmap.Free;
  ButtonPressedBitmap.Free;
  ModeToggleBitmap.Free;
  ModeToggleSelectedBitmap.Free;
{$IFDEF ENGLISH}
  ScenarioToggleBitmap.Free;
  ScenarioToggleSelectedBitmap.Free;
{$ENDIF}
  YellowToggleBitmap.Free;
  OrangeToggleBitmap.Free;
  RedToggleBitmap.Free;
  PurpleToggleBitmap.Free;
  PinkToggleBitmap.Free;
  CyanToggleBitmap.Free;
  BlueToggleBitmap.Free;
  GreenToggleBitmap.Free;
  YellowToggleSelectedBitmap.Free;
  OrangeToggleSelectedBitmap.Free;
  RedToggleSelectedBitmap.Free;
  PurpleToggleSelectedBitmap.Free;
  PinkToggleSelectedBitmap.Free;
  CyanToggleSelectedBitmap.Free;
  BlueToggleSelectedBitmap.Free;
  GreenToggleSelectedBitmap.Free;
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
      Bild.Refresh;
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
      Bild.Refresh;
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
      Bild.Refresh;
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
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000b5605 }
{ ADDRESS: MAIN 0x000b4381 }
procedure TStartform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
const
  VirtualKeyF4 = 115; { VK_F4; WinTypes is not in scope here }
begin
  if (Shift = [ssAlt]) and (Key = VirtualKeyF4) then
  begin
    Key := 255;
    {$IFDEF ENGLISH}GAMELOAD{$ELSE}GFX{$ENDIF}.ReleaseGameResources;
    Application.Terminate;
  end
  else if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), Bild, BackgroundBitmap, PlayerNameInput) then
    Bild.Refresh;
end;
end.
