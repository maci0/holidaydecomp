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
  TStartScenarioToggleBase = {$IFDEF EXPANDED}DATEN.TScenarioToggleCallbacks{$ELSE}DATEN.TExtendedToggleCallbacks{$ENDIF};
  TStartScenario1Toggle = object(TStartScenarioToggleBase)
    procedure Activate; virtual;
  end;
  TStartScenario2Toggle = object(TStartScenarioToggleBase)
    procedure Activate; virtual;
  end;
  TStartScenario3Toggle = object(TStartScenarioToggleBase)
    procedure Activate; virtual;
  end;
  TStartScenario4Toggle = object(TStartScenarioToggleBase)
    procedure Activate; virtual;
  end;
  TStartScenario5Toggle = object(TStartScenarioToggleBase)
    procedure Activate; virtual;
  end;
  TStartScenario6Toggle = object(TStartScenarioToggleBase)
    procedure Activate; virtual;
  end;
{$IFDEF EXPANDED}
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
  { What MAP.BackgroundFormPtr points at: +0x184 holds the startup TTimer. Types only, no allocation. }
  PBackgroundFormView = ^TBackgroundFormView;
  TBackgroundFormView = packed record
    FormAndLeadingControls: array[1..VclFormBytes + 8] of Byte;
    StartupTimer: Pointer;                        { 0x184 }
    MusicPlayerAndFilmPanel: array[0..7] of Byte;
    LoadMapFlag: Byte;
    ScenarioModeFlag: Boolean;
  end;
{$IFDEF PLUS}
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
{$IFDEF EXPANDED}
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
{$IFDEF EXPANDED}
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

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, Dialogs, MONITOR, {$ENDIF}
  GFX, INFOBOXU, GAMELOAD, KOMPASS, LADEN, MAP;
{$ELSE}
uses GFX, GAMELOAD, INFOBOXU, KOMPASS, LADEN, MAP;
{$ENDIF}

var
  BackgroundWindow: PBackgroundFormView absolute MAP.BackgroundFormPtr;
  StartForm: TStartform absolute MAP.StartFormPtr;

{ ADDRESS: ENGLISH 0x000b014d }
{ ADDRESS: ERWEITERT 0x000b014d }
{ ADDRESS: MAIN 0x000b014d }
procedure TStartTerrainPresetRowSlider.Activate;
begin
  DATEN.TerrainPresetRow := Word(Value);
end;

{ ADDRESS: ENGLISH 0x000b015e }
{ ADDRESS: ERWEITERT 0x000b015e }
{ ADDRESS: MAIN 0x000b015e }
procedure TStartTerrainPresetColumnSlider.Activate;
begin
  DATEN.TerrainPresetColumn := Word(Value);
end;

{ ADDRESS: ENGLISH 0x000b016f }
{ ADDRESS: ERWEITERT 0x000b016f }
{ ADDRESS: MAIN 0x000b016f }
procedure TStartOpponentCountSlider.Activate;
begin
  DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := Byte(Value);
  DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 1;
  StartForm.OpponentCountLabel.RestoreBackground(
    StartForm.Bild,
    StartForm.BackgroundBitmap);
  StartForm.OpponentCountLabel.Text := IntToStr(DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]);
  StartForm.OpponentCountLabel.Draw(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b01f8 }
{ ADDRESS: ERWEITERT 0x000b01f8 }
{ ADDRESS: MAIN 0x000b01f8 }
procedure TStartRiverCountSlider.Activate;
begin
  DATEN.GeneratedRiverCount := Word(Value);
end;

{ ADDRESS: ENGLISH 0x000b0209 }
{ ADDRESS: ERWEITERT 0x000b0209 }
{ ADDRESS: MAIN 0x000b0209 }
procedure TStartEconomyLevelSlider.Activate;
begin
  DATEN.EconomyDifficulty := Word(Value);
end;

{$IFDEF PLUS}
procedure LimitLanOpponents;
begin
  if DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] > MaxCompanies - DATEN.HumanCompanies then
    DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := MaxCompanies - DATEN.HumanCompanies;
end;

{ A LAN game has no scenarios, so their button chooses between rivals and one company. }
procedure ShowLanMode;
begin
  with StartForm do
  begin
    if DATEN.LanCoop then
      if MAP.LocaleMode = MAP.LocaleGerman then ScenarioModeButton.Text := 'Eine Firma'
      else ScenarioModeButton.Text := 'One company'
    else if MAP.LocaleMode = MAP.LocaleGerman then ScenarioModeButton.Text := 'Zwei Firmen'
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

{ ADDRESS: ENGLISH 0x000b021a }
{ ADDRESS: ERWEITERT 0x000b021a }
{ ADDRESS: MAIN 0x000b021a }
procedure TStartGameButton.Activate;
begin
  DATEN.PlayerNames[0] := StartForm.PlayerNameInput.Text;
  DATEN.TileOwnerDisplayNames[1] := StartForm.PlayerNameInput.Text;
{$IFDEF PLUS}
  if DATEN.LanMatch then InitializeLanCompanies;
{$ENDIF}
  TForm(MAP.StartFormPtr).Hide;
  TTimer(BackgroundWindow^.StartupTimer).Tag := DATEN.StartupStageFinishStartMenu;
  BackgroundWindow^.LoadMapFlag := 0;
  BackgroundWindow^.ScenarioModeFlag := MAP.StartScenarioModeActive = 1;
  TTimer(BackgroundWindow^.StartupTimer).Interval := 1;
  TTimer(BackgroundWindow^.StartupTimer).Enabled := True;
end;

{ ADDRESS: ENGLISH 0x000b02b0 }
{ ADDRESS: ERWEITERT 0x000b02b0 }
{ ADDRESS: MAIN 0x000b02b0 }
procedure TStartAuxiliaryButton.Activate;
begin
end;

{ ADDRESS: ENGLISH 0x000b02cf }
{ ADDRESS: ERWEITERT 0x000b02cf }
{ ADDRESS: MAIN 0x000b02cf }
procedure TStartScenarioModeButton.Activate;
var
  UnusedFrameLong: LongInt;
begin
{$IFDEF PLUS}
  if DATEN.LanMatch then
  begin
    DATEN.LanCoop := not DATEN.LanCoop;
    ShowLanMode;
    with StartForm do
    begin
      OpponentCountSlider.Activate;
      OpponentCountSlider.Draw(Bild);
      ScenarioModeButton.Draw(Bild);
      Bild.Refresh;
    end;
    Exit;
  end;
{$ENDIF}
  with StartForm do
  begin
    if MAP.StartScenarioModeActive = 0 then
    begin
      MAP.StartScenarioModeActive := 1;
      DATEN.ScenarioIndex := DATEN.ScenarioMoney;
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
{$IFDEF PLUS}
      if MAP.GermanRetailMedia then
        BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'startsze.bmp')
      else
        BackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'startsz1.bmp');
      LogicalCanvas(Bild).Draw(0, 0, BackgroundBitmap);
{$ELSE}
      BackgroundBitmap.LoadFromFile(
        {$IFDEF EXPANDED}MAP.UpgradeDirectoryPath + 'startsz1.bmp'{$ELSE}MAP.BitmapDirectory + 'startsze.bmp'{$ENDIF});
      Bild.Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
      ScenarioDescriptionLabel.Enable(Bild);
      Scenario1Toggle.Enable(Bild);
      Scenario2Toggle.Enable(Bild);
      Scenario3Toggle.Enable(Bild);
      Scenario4Toggle.Enable(Bild);
      Scenario5Toggle.Enable(Bild);
      Scenario6Toggle.Enable(Bild);
{$IFDEF EXPANDED}
{$IFDEF PLUS}
      if not MAP.GermanRetailMedia then
{$ENDIF}
      begin
        Scenario8Toggle.Enable(Bild);
        Scenario9Toggle.Enable(Bild);
        Scenario10Toggle.Enable(Bild);
        Scenario11Toggle.Enable(Bild);
        Scenario12Toggle.Enable(Bild);
        Scenario13Toggle.Enable(Bild);
      end;
{$ENDIF}
    end
    else
    begin
      MAP.StartScenarioModeActive := 0;
      DATEN.ScenarioIndex := DATEN.ScenarioRetirement;
      ScenarioDescriptionLabel.Disable(Bild, BackgroundBitmap);
      Scenario1Toggle.Disable(Bild, BackgroundBitmap);
      Scenario2Toggle.Disable(Bild, BackgroundBitmap);
      Scenario3Toggle.Disable(Bild, BackgroundBitmap);
      Scenario4Toggle.Disable(Bild, BackgroundBitmap);
      Scenario5Toggle.Disable(Bild, BackgroundBitmap);
      Scenario6Toggle.Disable(Bild, BackgroundBitmap);
{$IFDEF EXPANDED}
{$IFDEF PLUS}
      if not MAP.GermanRetailMedia then
{$ENDIF}
      begin
        Scenario8Toggle.Disable(Bild, BackgroundBitmap);
        Scenario9Toggle.Disable(Bild, BackgroundBitmap);
        Scenario10Toggle.Disable(Bild, BackgroundBitmap);
        Scenario11Toggle.Disable(Bild, BackgroundBitmap);
        Scenario12Toggle.Disable(Bild, BackgroundBitmap);
        Scenario13Toggle.Disable(Bild, BackgroundBitmap);
      end;
{$ENDIF}
      BackgroundBitmap.Free;
      BackgroundBitmap := TBitmap.Create;
      BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'start1.bmp');
{$IFDEF PLUS}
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

{ ADDRESS: ENGLISH 0x000b0deb }
{ ADDRESS: ERWEITERT 0x000b0deb }
{ ADDRESS: MAIN 0x000b0c7d }
procedure TStartLoadButton.Activate;
{$IFDEF PLUS}
var
  Dialog: TOpenDialog;
{$ENDIF}
begin
{$IFDEF PLUS}
  if DATEN.LanMatch then
  begin
    Dialog := TOpenDialog.Create(nil);
    try
      if MAP.LocaleMode = MAP.LocaleGerman then Dialog.Title := 'LAN-Spiel laden'
      else Dialog.Title := 'Load LAN game';
      Dialog.Filter := 'Holiday Island LAN (*.lan)|*.lan';
      Dialog.DefaultExt := 'lan';
      Dialog.InitialDir := LanSaveFolder;
      Dialog.FileName := NewestLanSave;
      Dialog.Options := [ofFileMustExist, ofPathMustExist, ofNoChangeDir, ofHideReadOnly];
      if Dialog.Execute then
        if IsLanSave(Dialog.FileName) then
        begin
          StartForm.StartGameButton.Activate;
          DATEN.LanResumeFile := Dialog.FileName;
        end
        else if MAP.LocaleMode = MAP.LocaleGerman then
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

{ ADDRESS: ENGLISH 0x000b0e29 }
{ ADDRESS: ERWEITERT 0x000b0e29 }
{ ADDRESS: MAIN 0x000b0cbb }
procedure TStartExitButton.Activate;
begin
  TForm(MAP.StartFormPtr).Hide;
  ReleaseGameResources;
  Application.Terminate;
end;

{ ADDRESS: ENGLISH 0x000b0e4b }
{ ADDRESS: ERWEITERT 0x000b0e4b }
{ ADDRESS: MAIN 0x000b0cdd }
procedure TStartMode0Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := MAP.TerrainGeneratorClosedPath;
  StartForm.Mode1Toggle.ClearSelection(StartForm.Bild);
  StartForm.Mode2Toggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b0e91 }
{ ADDRESS: ERWEITERT 0x000b0e91 }
{ ADDRESS: MAIN 0x000b0d23 }
procedure TStartMode1Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := MAP.TerrainGeneratorScattered;
  StartForm.Mode0Toggle.ClearSelection(StartForm.Bild);
  StartForm.Mode2Toggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b0ed8 }
{ ADDRESS: ERWEITERT 0x000b0ed8 }
{ ADDRESS: MAIN 0x000b0d6a }
procedure TStartMode2Toggle.Activate;
begin
  DATEN.TerrainGeneratorMode := MAP.TerrainGeneratorCentral;
  StartForm.Mode1Toggle.ClearSelection(StartForm.Bild);
  StartForm.Mode0Toggle.ClearSelection(StartForm.Bild);
end;

{$F-}
{ ADDRESS: ENGLISH 0x000b0f1f }
{ ADDRESS: ERWEITERT 0x000b0f1f }
{ ADDRESS: MAIN 0x000b0db1 }
procedure SelectStartColor(SelectedColor: Byte);
var
  OwnerIndex: Byte;
  OwnerColors: DATEN.TOwnerPaletteIndicesView absolute DATEN.EndingFinanceColorState;
begin
  for OwnerIndex := 2 to 8 do
    if OwnerColors.Values[OwnerIndex] = SelectedColor then
    begin
      OwnerColors.Values[OwnerIndex] := DATEN.OwnerColorState.PlayerColorOrder[0];
      DATEN.OwnerColorState.PlayerColorOrder[0] := SelectedColor;
    end;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000b0f5b }
{ ADDRESS: ERWEITERT 0x000b0f5b }
{ ADDRESS: MAIN 0x000b0ded }
procedure TStartYellowToggle.Activate;
begin
  SelectStartColor(1);
  StartForm.OrangeToggle.ClearSelection(StartForm.Bild);
  StartForm.RedToggle.ClearSelection(StartForm.Bild);
  StartForm.PurpleToggle.ClearSelection(StartForm.Bild);
  StartForm.PinkToggle.ClearSelection(StartForm.Bild);
  StartForm.CyanToggle.ClearSelection(StartForm.Bild);
  StartForm.BlueToggle.ClearSelection(StartForm.Bild);
  StartForm.GreenToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b1032 }
{ ADDRESS: ERWEITERT 0x000b1032 }
{ ADDRESS: MAIN 0x000b0ec4 }
procedure TStartOrangeToggle.Activate;
begin
  SelectStartColor(2);
  StartForm.YellowToggle.ClearSelection(StartForm.Bild);
  StartForm.RedToggle.ClearSelection(StartForm.Bild);
  StartForm.PurpleToggle.ClearSelection(StartForm.Bild);
  StartForm.PinkToggle.ClearSelection(StartForm.Bild);
  StartForm.CyanToggle.ClearSelection(StartForm.Bild);
  StartForm.BlueToggle.ClearSelection(StartForm.Bild);
  StartForm.GreenToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b1109 }
{ ADDRESS: ERWEITERT 0x000b1109 }
{ ADDRESS: MAIN 0x000b0f9b }
procedure TStartRedToggle.Activate;
begin
  SelectStartColor(3);
  StartForm.YellowToggle.ClearSelection(StartForm.Bild);
  StartForm.OrangeToggle.ClearSelection(StartForm.Bild);
  StartForm.PurpleToggle.ClearSelection(StartForm.Bild);
  StartForm.PinkToggle.ClearSelection(StartForm.Bild);
  StartForm.CyanToggle.ClearSelection(StartForm.Bild);
  StartForm.BlueToggle.ClearSelection(StartForm.Bild);
  StartForm.GreenToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b11e0 }
{ ADDRESS: ERWEITERT 0x000b11e0 }
{ ADDRESS: MAIN 0x000b1072 }
procedure TStartPurpleToggle.Activate;
begin
  SelectStartColor(4);
  StartForm.YellowToggle.ClearSelection(StartForm.Bild);
  StartForm.OrangeToggle.ClearSelection(StartForm.Bild);
  StartForm.RedToggle.ClearSelection(StartForm.Bild);
  StartForm.PinkToggle.ClearSelection(StartForm.Bild);
  StartForm.CyanToggle.ClearSelection(StartForm.Bild);
  StartForm.BlueToggle.ClearSelection(StartForm.Bild);
  StartForm.GreenToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b12b7 }
{ ADDRESS: ERWEITERT 0x000b12b7 }
{ ADDRESS: MAIN 0x000b1149 }
procedure TStartPinkToggle.Activate;
begin
  SelectStartColor(5);
  StartForm.YellowToggle.ClearSelection(StartForm.Bild);
  StartForm.OrangeToggle.ClearSelection(StartForm.Bild);
  StartForm.RedToggle.ClearSelection(StartForm.Bild);
  StartForm.PurpleToggle.ClearSelection(StartForm.Bild);
  StartForm.CyanToggle.ClearSelection(StartForm.Bild);
  StartForm.BlueToggle.ClearSelection(StartForm.Bild);
  StartForm.GreenToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b138e }
{ ADDRESS: ERWEITERT 0x000b138e }
{ ADDRESS: MAIN 0x000b1220 }
procedure TStartCyanToggle.Activate;
begin
  SelectStartColor(6);
  StartForm.YellowToggle.ClearSelection(StartForm.Bild);
  StartForm.OrangeToggle.ClearSelection(StartForm.Bild);
  StartForm.RedToggle.ClearSelection(StartForm.Bild);
  StartForm.PurpleToggle.ClearSelection(StartForm.Bild);
  StartForm.PinkToggle.ClearSelection(StartForm.Bild);
  StartForm.BlueToggle.ClearSelection(StartForm.Bild);
  StartForm.GreenToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b1465 }
{ ADDRESS: ERWEITERT 0x000b1465 }
{ ADDRESS: MAIN 0x000b12f7 }
procedure TStartBlueToggle.Activate;
begin
  SelectStartColor(7);
  StartForm.YellowToggle.ClearSelection(StartForm.Bild);
  StartForm.OrangeToggle.ClearSelection(StartForm.Bild);
  StartForm.RedToggle.ClearSelection(StartForm.Bild);
  StartForm.PurpleToggle.ClearSelection(StartForm.Bild);
  StartForm.PinkToggle.ClearSelection(StartForm.Bild);
  StartForm.CyanToggle.ClearSelection(StartForm.Bild);
  StartForm.GreenToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b153c }
{ ADDRESS: ERWEITERT 0x000b153c }
{ ADDRESS: MAIN 0x000b13ce }
procedure TStartGreenToggle.Activate;
begin
  SelectStartColor(8);
  StartForm.YellowToggle.ClearSelection(StartForm.Bild);
  StartForm.OrangeToggle.ClearSelection(StartForm.Bild);
  StartForm.RedToggle.ClearSelection(StartForm.Bild);
  StartForm.PurpleToggle.ClearSelection(StartForm.Bild);
  StartForm.PinkToggle.ClearSelection(StartForm.Bild);
  StartForm.CyanToggle.ClearSelection(StartForm.Bild);
  StartForm.BlueToggle.ClearSelection(StartForm.Bild);
end;

{ ADDRESS: ENGLISH 0x000b1613 }
{ ADDRESS: ERWEITERT 0x000b1613 }
{ ADDRESS: MAIN 0x000b14a5 }
procedure TStartScenario1Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioMoney;
  with StartForm do
  begin
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF EXPANDED}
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
{ ADDRESS: ERWEITERT 0x000b1782 }
{ ADDRESS: MAIN 0x000b1584 }
procedure TStartScenario2Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioGuests;
  with StartForm do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF EXPANDED}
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
{ ADDRESS: ERWEITERT 0x000b18f1 }
{ ADDRESS: MAIN 0x000b1663 }
procedure TStartScenario3Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioKing;
  with StartForm do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF EXPANDED}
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
{ ADDRESS: ERWEITERT 0x000b1a60 }
{ ADDRESS: MAIN 0x000b1742 }
procedure TStartScenario4Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioLuxury;
  with StartForm do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF EXPANDED}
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
{ ADDRESS: ERWEITERT 0x000b1bcf }
{ ADDRESS: MAIN 0x000b1821 }
procedure TStartScenario5Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioSurfer;
  with StartForm do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario6Toggle.ClearSelection(Bild);
{$IFDEF EXPANDED}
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
{ ADDRESS: ERWEITERT 0x000b1d3e }
{ ADDRESS: MAIN 0x000b1900 }
procedure TStartScenario6Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioEco;
  with StartForm do
  begin
    Scenario1Toggle.ClearSelection(Bild);
    Scenario2Toggle.ClearSelection(Bild);
    Scenario3Toggle.ClearSelection(Bild);
    Scenario4Toggle.ClearSelection(Bild);
    Scenario5Toggle.ClearSelection(Bild);
{$IFDEF EXPANDED}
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

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x000b1ead }
{ ADDRESS: ERWEITERT 0x000b1ead }
procedure TStartScenario8Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioEastFrisia;
  with StartForm do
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
{ ADDRESS: ERWEITERT 0x000b201c }
procedure TStartScenario9Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioCamper;
  with StartForm do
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
{ ADDRESS: ERWEITERT 0x000b218b }
procedure TStartScenario10Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioBedAndBreakfast;
  with StartForm do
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
{ ADDRESS: ERWEITERT 0x000b22fa }
procedure TStartScenario11Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioPrMiracle;
  with StartForm do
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
{ ADDRESS: ERWEITERT 0x000b2469 }
procedure TStartScenario12Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioHurry;
  with StartForm do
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
{ ADDRESS: ERWEITERT 0x000b25d8 }
procedure TStartScenario13Toggle.Activate;
begin
  DATEN.ScenarioIndex := DATEN.ScenarioChallenge;
  with StartForm do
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

{ ADDRESS: ENGLISH 0x000b2747 }
{ ADDRESS: ERWEITERT 0x000b2747 }
{ ADDRESS: MAIN 0x000b19df }
procedure TStartform.MaperstButtonClick(Sender: TObject);
begin
  Hide;
  TTimer(BackgroundWindow^.StartupTimer).Tag := DATEN.StartupStageGenerateCustomMap;
  TTimer(BackgroundWindow^.StartupTimer).Interval := 1;
  TTimer(BackgroundWindow^.StartupTimer).Enabled := True;
end;

{ ADDRESS: ENGLISH 0x000b2791 }
{ ADDRESS: ERWEITERT 0x000b2791 }
{ ADDRESS: MAIN 0x000b1a29 }
procedure TStartform.SprachButtonClick(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x000b2798 }
{ ADDRESS: ERWEITERT 0x000b2798 }
{ ADDRESS: MAIN 0x000b1a30 }
procedure TStartform.ShowStartWindow;
begin
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
{$IFDEF PLUS}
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
{ ADDRESS: ERWEITERT 0x000b2c38 }
{ ADDRESS: MAIN 0x000b1ed0 }
procedure TStartform.LoadStartWindowText;
var
  CaptionFile: System.Text;
  Line: string;
begin
  {$I-}
  System.Assign(CaptionFile, MAP.TextDirectory + 'Start.txt');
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
  System.Assign(CaptionFile,
    {$IFDEF EXPANDED}MAP.UpgradeDirectoryPath{$ELSE}MAP.TextDirectory{$ENDIF} + 'szenario.txt');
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
{$IFDEF EXPANDED}
{$IFDEF PLUS}
  if not MAP.GermanRetailMedia then
{$ENDIF}
  begin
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
  end;
{$ENDIF}
  System.Close(CaptionFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000b378f }
{ ADDRESS: ERWEITERT 0x000b378f }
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
{$IFDEF EXPANDED}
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
{$IFDEF EXPANDED}
{$IFDEF PLUS}
  if not MAP.GermanRetailMedia then
  begin
    ScenarioToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2.bmp');
    ScenarioToggleSelectedBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2p.bmp');
  end;
{$ELSE}
  ScenarioToggleBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2.bmp');
  ScenarioToggleSelectedBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'strakn2p.bmp');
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
    @ButtonBitmap, @ButtonPressedBitmap, '', GFX.FontBody, 338, 306, 144, 22);
  PNativeStartScenarioModeButton(@ScenarioModeButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', GFX.FontBody, 18, 306, 144, 22);
  PNativeStartLoadButton(@LoadGameButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', GFX.FontBody, 178, 306, 144, 22);
  PNativeStartExitButton(@ExitButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  DATEN.PNativeTextLabel(@FullWidthLabel)^.Initialize('', GFX.TextAlignCenter, GFX.FontTitle, 0, 60, 500, 16);
  DATEN.PNativeTextLabel(@CreditHeaderLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontHighlight, 18, 85, 140, 16);
  DATEN.PNativeTextLabel(@FirstCreditNameLabel)^.Initialize(
    'Moritz Baer', GFX.TextAlignLeft, GFX.FontBody, 172, 28, 140, 24);
  DATEN.PNativeTextLabel(@SecondCreditNameLabel)^.Initialize(
    'Niels Kokkelink', GFX.TextAlignLeft, GFX.FontBody, 172, 52, 140, 24);
  DATEN.PNativeTextLabel(@ThirdCreditNameLabel)^.Initialize(
    'Rainer Michael', GFX.TextAlignLeft, GFX.FontBody, 172, 76, 140, 24);
  DATEN.PNativeTextLabel(@SecondaryWideLabel)^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 0, 104, 425, 15);
  DATEN.PNativeTextLabel(@OpponentCountRowMiddleLabel)^.Initialize(
    '', GFX.TextAlignLeft, GFX.FontBody, 170, 220, 180, 16);
{$IFDEF PLUS}
  if DATEN.LanMatch then LimitLanOpponents;
{$ENDIF}
  DATEN.PNativeTextLabel(@OpponentCountLabel)^.Initialize(
    IntToStr(DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]), GFX.TextAlignCenter,
    GFX.FontBody, 304, 220, 16, 16);
  DATEN.PNativeTextLabel(@TerrainPresetRowLeftLabel)^.Initialize(
    '', GFX.TextAlignLeft, GFX.FontBody, 170, 240, 85, 16);
  DATEN.PNativeTextLabel(@TerrainPresetRowCenterLabel)^.Initialize(
    '', GFX.TextAlignRight, GFX.FontBody, 260, 240, 52, 16);
  DATEN.PNativeTextLabel(@TerrainPresetRowRightLabel)^.Initialize(
    '', GFX.TextAlignLeft, GFX.FontBody, 428, 240, 60, 16);
  DATEN.PNativeTextLabel(@TerrainPresetColumnLeftLabel)^.Initialize(
    '', GFX.TextAlignLeft, GFX.FontBody, 170, 260, 85, 16);
  DATEN.PNativeTextLabel(@TerrainPresetColumnCenterLabel)^.Initialize(
    '', GFX.TextAlignRight, GFX.FontBody, 260, 260, 52, 16);
  DATEN.PNativeTextLabel(@TerrainPresetColumnRightLabel)^.Initialize(
    '', GFX.TextAlignLeft, GFX.FontBody, 428, 260, 60, 16);
  DATEN.PNativeTextLabel(@RiverCountLeftLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 170, 280, 85, 16);
  DATEN.PNativeTextLabel(@RiverCountCenterLabel)^.Initialize('', GFX.TextAlignRight, GFX.FontBody, 260, 280, 52, 16);
  DATEN.PNativeTextLabel(@RiverCountRightLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 428, 280, 60, 16);
  DATEN.PNativeTextLabel(@EconomyLevelCaptionLabel)^.Initialize(
    '', GFX.TextAlignCenter, GFX.FontBody, 300, 174, 140, 16);
  DATEN.PNativeTextLabel(@EconomyLevelCenterLabel)^.Initialize(
    '', GFX.TextAlignRight, GFX.FontBody, 260, 194, 52, 16);
  DATEN.PNativeTextLabel(@EconomyLevelRightLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 428, 194, 60, 16);
  DATEN.PNativeTextLabel(@TerrainGeneratorModeLabel)^.Initialize(
    '', GFX.TextAlignLeft, GFX.FontBody, 18, 220, 118, 16);
  DATEN.PNativeTextLabel(@ColorRowLeftLabel)^.Initialize('', GFX.TextAlignRight, GFX.FontBody, 4, 194, 65, 16);
  DATEN.PNativeTextLabel(@PlayerNameLabel)^.Initialize('', GFX.TextAlignRight, GFX.FontBody, 4, 174, 65, 16);
  PNativeStartMode0Toggle(@Mode0Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    18, 240, 118, 16);
  PNativeStartMode2Toggle(@Mode2Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    18, 280, 118, 16);
  PNativeStartMode1Toggle(@Mode1Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    18, 260, 118, 16);
{$IFDEF PLUS}
  if DATEN.LanMatch and (DATEN.LanPlayerName <> '') then DATEN.TileOwnerDisplayNames[1] := DATEN.LanPlayerName;
{$ENDIF}
  DATEN.PNativeStartTextInput(@PlayerNameInput)^.Initialize(
    12, DATEN.TileOwnerDisplayNames[1], GFX.FontBody, GFX.FontAlert, 74, 174, 156, 16);
  PNativeStartYellowToggle(@YellowToggle)^.Initialize(
    @YellowToggleBitmap, @YellowToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 74, 194, 16, 16);
  PNativeStartOrangeToggle(@OrangeToggle)^.Initialize(
    @OrangeToggleBitmap, @OrangeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 94, 194, 16, 16);
  PNativeStartRedToggle(@RedToggle)^.Initialize(
    @RedToggleBitmap, @RedToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 114, 194, 16, 16);
  PNativeStartPurpleToggle(@PurpleToggle)^.Initialize(
    @PurpleToggleBitmap, @PurpleToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 134, 194, 16, 16);
  PNativeStartPinkToggle(@PinkToggle)^.Initialize(
    @PinkToggleBitmap, @PinkToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 154, 194, 16, 16);
  PNativeStartCyanToggle(@CyanToggle)^.Initialize(
    @CyanToggleBitmap, @CyanToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 174, 194, 16, 16);
  PNativeStartBlueToggle(@BlueToggle)^.Initialize(
    @BlueToggleBitmap, @BlueToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 194, 194, 16, 16);
  PNativeStartGreenToggle(@GreenToggle)^.Initialize(
    @GreenToggleBitmap, @GreenToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 214, 194, 16, 16);
{$IFDEF EXPANDED}
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
  DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Initialize(
    '', GFX.TextAlignCenter, GFX.FontHighlight, 16, 260, 468, 37);
  PNativeStartScenario1Toggle(@Scenario1Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    18, 220, 130, 16);
  PNativeStartScenario2Toggle(@Scenario2Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    18, 240, 130, 16);
  PNativeStartScenario3Toggle(@Scenario3Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    179, 220, 130, 16);
  PNativeStartScenario4Toggle(@Scenario4Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    179, 240, 130, 16);
  PNativeStartScenario5Toggle(@Scenario5Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    339, 220, 130, 16);
  PNativeStartScenario6Toggle(@Scenario6Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    339, 240, 130, 16);
  end
  else
{$ENDIF}
  begin
  DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Initialize(
    '', GFX.TextAlignCenter, GFX.FontHighlight, 16, 269, 468, 30);
  PNativeStartScenario1Toggle(@Scenario1Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    5, 219, 111, 13);
  PNativeStartScenario2Toggle(@Scenario2Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    5, 236, 111, 13);
  PNativeStartScenario3Toggle(@Scenario3Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    5, 253, 111, 13);
  PNativeStartScenario4Toggle(@Scenario4Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    119, 219, 129, 13);
  PNativeStartScenario5Toggle(@Scenario5Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    119, 236, 129, 13);
  PNativeStartScenario6Toggle(@Scenario6Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    119, 253, 129, 13);
  PNativeStartScenario8Toggle(@Scenario8Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    251, 219, 120, 13);
  PNativeStartScenario9Toggle(@Scenario9Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    251, 236, 120, 13);
  PNativeStartScenario10Toggle(@Scenario10Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    251, 253, 120, 13);
  PNativeStartScenario11Toggle(@Scenario11Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    374, 219, 120, 13);
  PNativeStartScenario12Toggle(@Scenario12Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    374, 236, 120, 13);
  PNativeStartScenario13Toggle(@Scenario13Toggle)^.Initialize(
    @ScenarioToggleBitmap, @ScenarioToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    374, 253, 120, 13);
  end;
{$ELSE}
  DATEN.PNativeTextLabel(@ScenarioDescriptionLabel)^.Initialize(
    '', GFX.TextAlignCenter, GFX.FontHighlight, 16, 260, 468, 37);
  PNativeStartScenario1Toggle(@Scenario1Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    18, 220, 130, 16);
  PNativeStartScenario2Toggle(@Scenario2Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    18, 240, 130, 16);
  PNativeStartScenario3Toggle(@Scenario3Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    179, 220, 130, 16);
  PNativeStartScenario4Toggle(@Scenario4Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    179, 240, 130, 16);
  PNativeStartScenario5Toggle(@Scenario5Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    339, 220, 130, 16);
  PNativeStartScenario6Toggle(@Scenario6Toggle)^.Initialize(
    @ModeToggleBitmap, @ModeToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, GFX.FontHighlight,
    339, 240, 130, 16);
{$ENDIF}
  PNativeStartAuxiliaryButton(@AuxiliaryButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', GFX.FontBody, 8, 142, 144, 22);
  Height := 334;
  Width := 500;
  Bild.Height := 334;
  Bild.Width := 500;
  Bild.Top := 0;
  Bild.Left := 0;
{$IFDEF PLUS}
  PrepareScaledBitmap(Bild);
  ScalePanel(Self, Bild);
{$ENDIF}
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
  MAP.StartScenarioModeActive := 0;
  LoadStartWindowText;
{$IFDEF PLUS}
  if DATEN.LanMatch then
    if MAP.LocaleMode = MAP.LocaleGerman then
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
    Maximum := {$IFDEF PLUS}MaxCompanies - DATEN.HumanCompanies{$ELSE}7{$ENDIF};
    Value := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex];
  end;
  case DATEN.TerrainGeneratorMode of
    MAP.TerrainGeneratorClosedPath: Mode0Toggle.Selected := 1;
    MAP.TerrainGeneratorScattered: Mode1Toggle.Selected := 1;
    MAP.TerrainGeneratorCentral: Mode2Toggle.Selected := 1;
  end;
{$IFDEF PLUS}
  if DATEN.LanMatch then ShowLanMode;
{$ENDIF}
  YellowToggle.Selected := 1;
  Scenario1Toggle.Selected := 1;
  ScenarioDescriptionLabel.Text := MAP.StartScenarioDescriptions[0];
end;

{ ADDRESS: ENGLISH 0x000b4ce9 }
{ ADDRESS: ERWEITERT 0x000b4ce9 }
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
{$IFDEF EXPANDED}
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
{ ADDRESS: ERWEITERT 0x000b4ea3 }
{ ADDRESS: MAIN 0x000b3cfd }
procedure TStartform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssLeft in Shift then
    if TerrainPresetColumnSlider.HandleMouseDown(X, Y, Bild) or
      TerrainPresetRowSlider.HandleMouseDown(X, Y, Bild) or
      OpponentCountSlider.HandleMouseDown(X, Y, Bild) or
      EconomyLevelSlider.HandleMouseDown(X, Y, Bild) or
      RiverCountSlider.HandleMouseDown(X, Y, Bild) or
      StartGameButton.HandleMouseDown(X, Y, Bild) or
      AuxiliaryButton.HandleMouseDown(X, Y, Bild) or
      ScenarioModeButton.HandleMouseDown(X, Y, Bild) or
      LoadGameButton.HandleMouseDown(X, Y, Bild) or
      ExitButton.HandleMouseDown(X, Y, Bild) or
      Mode2Toggle.SelectAtPoint(X, Y, Bild) or
      Mode0Toggle.SelectAtPoint(X, Y, Bild) or
      Mode1Toggle.SelectAtPoint(X, Y, Bild) or
      YellowToggle.SelectAtPoint(X, Y, Bild) or
      OrangeToggle.SelectAtPoint(X, Y, Bild) or
      RedToggle.SelectAtPoint(X, Y, Bild) or
      PurpleToggle.SelectAtPoint(X, Y, Bild) or
      PinkToggle.SelectAtPoint(X, Y, Bild) or
      CyanToggle.SelectAtPoint(X, Y, Bild) or
      BlueToggle.SelectAtPoint(X, Y, Bild) or
      GreenToggle.SelectAtPoint(X, Y, Bild) or
      Scenario1Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario2Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario3Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario4Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario5Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario6Toggle.SelectAtPoint(X, Y, Bild) or
{$IFDEF EXPANDED}
      {$IFDEF PLUS}((not MAP.GermanRetailMedia) and ({$ENDIF}Scenario8Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario9Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario10Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario11Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario12Toggle.SelectAtPoint(X, Y, Bild) or
      Scenario13Toggle.SelectAtPoint(X, Y, Bild){$IFDEF PLUS})){$ENDIF} or
{$ENDIF}
      PlayerNameInput.HandlePointer(X, Y, Bild, BackgroundBitmap) then
      Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000b53b3 }
{ ADDRESS: ERWEITERT 0x000b53b3 }
{ ADDRESS: MAIN 0x000b412f }
procedure TStartform.BildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if Shift = [ssLeft] then
    if TerrainPresetColumnSlider.HandleMouseMove(X, Y, Bild) or
      TerrainPresetRowSlider.HandleMouseMove(X, Y, Bild) or
      OpponentCountSlider.HandleMouseMove(X, Y, Bild) or
      RiverCountSlider.HandleMouseMove(X, Y, Bild) or
      EconomyLevelSlider.HandleMouseMove(X, Y, Bild) then
      Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000b547f }
{ ADDRESS: ERWEITERT 0x000b547f }
{ ADDRESS: MAIN 0x000b41fb }
procedure TStartform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if TerrainPresetColumnSlider.HandleMouseUp(X, Y, Bild) or
    TerrainPresetRowSlider.HandleMouseUp(X, Y, Bild) or
    OpponentCountSlider.HandleMouseUp(X, Y, Bild) or
    EconomyLevelSlider.HandleMouseUp(X, Y, Bild) or
    RiverCountSlider.HandleMouseUp(X, Y, Bild) or
    StartGameButton.HandleMouseUp(X, Y, Bild) or
    AuxiliaryButton.HandleMouseUp(X, Y, Bild) or
    ScenarioModeButton.HandleMouseUp(X, Y, Bild) or
    LoadGameButton.HandleMouseUp(X, Y, Bild) or
    ExitButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000b5605 }
{ ADDRESS: ERWEITERT 0x000b5605 }
{ ADDRESS: MAIN 0x000b4381 }
procedure TStartform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
const
  VirtualKeyF4 = 115; { VK_F4; WinTypes is not in scope here }
begin
  if (Shift = [ssAlt]) and (Key = VirtualKeyF4) then
  begin
    Key := MAP.KeyConsumed;
    ReleaseGameResources;
    Application.Terminate;
  end
  else if PlayerNameInput.HandleKeyDown(Key, Byte(Shift), Bild, BackgroundBitmap) then
    Bild.Refresh;
end;
end.
