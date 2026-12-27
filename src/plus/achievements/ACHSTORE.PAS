unit ACHSTORE;
{ Local achievement definitions and persistent storage for Holiday Island Plus.
  Kept free of VCL forms so headless checks can verify all 50 rules and INI round-trips. }
interface

const
  AchievementCount = 50;
  TotalAchievementPoints = 500;
  EventBitSurfChampionship = 1;
  EventBitIslandOpen = 2;
  EventBitMissHoliday = 4;
  AllSpecialEventsMask = EventBitSurfChampionship or EventBitIslandOpen or EventBitMissHoliday;
  PalmGoal = 25;
  MasterSaboteurGoal = 5;

type
  TAchievementCategory = (
    acFoundations,
    acScenarios,
    acEconomy,
    acConstruction,
    acLandmarks,
    acSabotage,
    acMastery
  );

  TAchievementId = (
    { Foundations (5) }
    achFirstBuild,
    achIslandArchitect,
    achPalmPlanter,
    achFreshCoat,
    achRushOrder,
    { Scenarios (14) }
    achWinTutorial,
    achWinStandard,
    achWinMoneyMaker,
    achWinTouristTrap,
    achWinMonopolus,
    achWinGoldenIsland,
    achWinSurfersParadise,
    achWinGreenIsland,
    achWinNorthIndies,
    achWinCampersDream,
    achWinBBOnly,
    achWinPRWonder,
    achWinHurryUp,
    achWinChallenge,
    { Economy & Tourism (10) }
    achDebtFree,
    achMillionaire,
    achTenMillionaire,
    achHundredMillionaire,
    achFiveStarReputation,
    achGlobalCampaign,
    achCrowdPleaser,
    achTourismBoom,
    achEcoGuardian,
    achHardVictory,
    { Construction (8) }
    achOpenSkies,
    achJumboHub,
    achHarborMaster,
    achGrandHotelier,
    achHighRoller,
    achGreenInfrastructure,
    achOceanCrossing,
    achThemeParkMogul,
    { Landmarks & Events (6) }
    achGoingOnce,
    achHostileTakeover,
    achWorldWonder,
    achThreeWonders,
    achEventPromoter,
    achGrandSlamHost,
    { Sabotage & Disasters (4) }
    achDirtyTricks,
    achRedHanded,
    achMasterSaboteur,
    achWeatherTheStorm,
    { Mastery & Multiplayer (3) }
    achHighScorer,
    achRivalBankrupt,
    achIslandTogether
  );

  TAchievementDef = record
    Key: string[31];
    Category: TAchievementCategory;
    Points: Word;
    TitleEn, TitleDe: string[47];
    DescEn, DescDe: string[119];
  end;

  TAchievementProgress = record
    Unlocked: array[TAchievementId] of Boolean;
    UnlockedAt: array[TAchievementId] of string[23];
    PalmsPlanted: Integer;
    EventsHostedMask: Word;
    SabotageKindsMask: Word;
  end;

const
  AchievementCountCheck = 1 div Ord(Ord(High(TAchievementId)) + 1 = AchievementCount);

  CategoryNamesEn: array[TAchievementCategory] of string[23] = (
    'Foundations',
    'Scenarios',
    'Economy & Tourism',
    'Construction',
    'Landmarks & Events',
    'Sabotage & Disasters',
    'Mastery & Multiplayer'
  );

  CategoryNamesDe: array[TAchievementCategory] of string[23] = (
    'Grundlagen',
    'Szenarien',
    'Wirtschaft & Tourismus',
    'Bauwesen',
    'Wahrzeichen & Events',
    'Sabotage & Katastrophen',
    'Meisterschaft & LAN'
  );

  Achievements: array[TAchievementId] of TAchievementDef = (
    { 1..5: Foundations }
    (Key: 'first_build'; Category: acFoundations; Points: 5;
      TitleEn: 'First Foundation'; TitleDe: 'Erster Spatenstich';
      DescEn: 'Construct your first building on the island.';
      DescDe: 'Errichten Sie Ihr erstes Geb'#228'ude auf der Insel.'),
    (Key: 'island_architect'; Category: acFoundations; Points: 5;
      TitleEn: 'Island Architect'; TitleDe: 'Inselarchitekt';
      DescEn: 'Reshape the island by raising or lowering terrain.';
      DescDe: 'Formen Sie die Insel durch Anheben oder Absenken des Gel'#228'ndes.'),
    (Key: 'palm_planter'; Category: acFoundations; Points: 5;
      TitleEn: 'Tropical Touch'; TitleDe: 'Palmenpflanzer';
      DescEn: 'Plant 25 palm trees across your games.';
      DescDe: 'Pflanzen Sie insgesamt 25 Palmen.'),
    (Key: 'fresh_coat'; Category: acFoundations; Points: 5;
      TitleEn: 'Spick and Span'; TitleDe: 'Frischer Anstrich';
      DescEn: 'Repair one of your buildings.';
      DescDe: 'Reparieren Sie eines Ihrer Geb'#228'ude.'),
    (Key: 'rush_order'; Category: acFoundations; Points: 5;
      TitleEn: 'Express Delivery'; TitleDe: 'Eilauftrag';
      DescEn: 'Pay to speed up a building under construction.';
      DescDe: 'Beschleunigen Sie eine Baustelle gegen Aufpreis.'),

    { 6..19: Scenarios }
    (Key: 'win_tutorial'; Category: acScenarios; Points: 5;
      TitleEn: 'Island Apprentice'; TitleDe: 'Insel-Lehrling';
      DescEn: 'Complete the Tutorial.';
      DescDe: 'Schlie'#223'en Sie das Tutorial erfolgreich ab.'),
    (Key: 'win_standard'; Category: acScenarios; Points: 25;
      TitleEn: 'Sixty Summers'; TitleDe: 'Sechzig Sommer';
      DescEn: 'Complete the 60-year Standard Game to 2056.';
      DescDe: 'Meistern Sie das 60-j'#228'hrige Standardspiel bis 2056.'),
    (Key: 'win_money_maker'; Category: acScenarios; Points: 15;
      TitleEn: 'Money Maker'; TitleDe: 'Geldscheffler';
      DescEn: 'Win the Money Maker scenario.';
      DescDe: 'Gewinnen Sie das Szenario Geldscheffler.'),
    (Key: 'win_tourist_trap'; Category: acScenarios; Points: 15;
      TitleEn: 'Tourist Trap'; TitleDe: 'Touristenmagnet';
      DescEn: 'Win the Tourist Trap scenario.';
      DescDe: 'Gewinnen Sie das Szenario Touristenmagnet.'),
    (Key: 'win_monopolus'; Category: acScenarios; Points: 15;
      TitleEn: 'Monopolus'; TitleDe: 'Monopolus';
      DescEn: 'Win the Monopolus scenario by bankrupting every rival.';
      DescDe: 'Gewinnen Sie Monopolus und dr'#228'ngen Sie alle Gegner in die Pleite.'),
    (Key: 'win_golden_island'; Category: acScenarios; Points: 15;
      TitleEn: 'Golden Island'; TitleDe: 'Goldene Insel';
      DescEn: 'Win the Golden Island luxury resort scenario.';
      DescDe: 'Gewinnen Sie das Luxus-Szenario Goldene Insel.'),
    (Key: 'win_surfers_paradise'; Category: acScenarios; Points: 15;
      TitleEn: 'Surfers Paradise'; TitleDe: 'Surferparadies';
      DescEn: 'Win the Surfers Paradise scenario.';
      DescDe: 'Gewinnen Sie das Szenario Surferparadies.'),
    (Key: 'win_green_island'; Category: acScenarios; Points: 15;
      TitleEn: 'Green Island'; TitleDe: 'Gr'#252'ne Insel';
      DescEn: 'Win the Green Island eco-resort scenario.';
      DescDe: 'Gewinnen Sie das '#214'ko-Szenario Gr'#252'ne Insel.'),
    (Key: 'win_north_indies'; Category: acScenarios; Points: 15;
      TitleEn: 'North Indies Unifier'; TitleDe: 'Nordindien-Vereiner';
      DescEn: 'Win the North Indies scenario by uniting the islands.';
      DescDe: 'Gewinnen Sie Nordindien, indem Sie die Inseln vereinen.'),
    (Key: 'win_campers_dream'; Category: acScenarios; Points: 15;
      TitleEn: 'Campers Dream'; TitleDe: 'Campertraum';
      DescEn: 'Win the Campers Dream scenario.';
      DescDe: 'Gewinnen Sie das Szenario Campertraum.'),
    (Key: 'win_bb_only'; Category: acScenarios; Points: 15;
      TitleEn: 'No Hotels Needed'; TitleDe: 'Ohne Hotels';
      DescEn: 'Win the B & B Only scenario.';
      DescDe: 'Gewinnen Sie das Szenario ohne Hotels.'),
    (Key: 'win_pr_wonder'; Category: acScenarios; Points: 15;
      TitleEn: 'PR Wonder'; TitleDe: 'PR-Wunder';
      DescEn: 'Win the PR Wonder scenario with all nine World Wonders.';
      DescDe: 'Gewinnen Sie das Szenario PR-Wunder mit allen neun Weltwundern.'),
    (Key: 'win_hurry_up'; Category: acScenarios; Points: 10;
      TitleEn: 'Five-Year Sprint'; TitleDe: 'F'#252'nfjahres-Sprint';
      DescEn: 'Complete the 5-year Hurry Up scenario.';
      DescDe: 'Beenden Sie das 5-j'#228'hrige Kurzspiel Hurry Up.'),
    (Key: 'win_challenge'; Category: acScenarios; Points: 25;
      TitleEn: 'Master of Five Islands'; TitleDe: 'Meister der f'#252'nf Inseln';
      DescEn: 'Win the Challenge scenario across all five islands.';
      DescDe: 'Gewinnen Sie die Herausforderung auf allen f'#252'nf Inseln.'),

    { 20..29: Economy & Tourism }
    (Key: 'debt_free'; Category: acEconomy; Points: 5;
      TitleEn: 'Debt-Free Resort'; TitleDe: 'Schuldenfrei';
      DescEn: 'Repay your bank loan completely.';
      DescDe: 'Zahlen Sie Ihren Bankkredit vollst'#228'ndig zur'#252'ck.'),
    (Key: 'millionaire'; Category: acEconomy; Points: 5;
      TitleEn: 'Resort Millionaire'; TitleDe: 'Insel-Million'#228'r';
      DescEn: 'Reach a company net worth of 1,000,000.';
      DescDe: 'Erreichen Sie ein Firmenverm'#246'gen von 1.000.000.'),
    (Key: 'ten_millionaire'; Category: acEconomy; Points: 10;
      TitleEn: 'Tycoon of the Tropics'; TitleDe: 'Tropen-Tycoon';
      DescEn: 'Reach a company net worth of 10,000,000.';
      DescDe: 'Erreichen Sie ein Firmenverm'#246'gen von 10.000.000.'),
    (Key: 'hundred_millionaire'; Category: acEconomy; Points: 25;
      TitleEn: 'Century Empire'; TitleDe: 'Hundert-Millionen-Imperium';
      DescEn: 'Reach a company net worth of 100,000,000.';
      DescDe: 'Erreichen Sie ein Firmenverm'#246'gen von 100.000.000.'),
    (Key: 'five_star_reputation'; Category: acEconomy; Points: 10;
      TitleEn: 'Five-Star Reputation'; TitleDe: 'F'#252'nf-Sterne-Ruf';
      DescEn: 'Reach a company reputation rating of 95 or higher.';
      DescDe: 'Erreichen Sie eine Firmenbewertung von mindestens 95.'),
    (Key: 'global_campaign'; Category: acEconomy; Points: 5;
      TitleEn: 'Global Ad Blitz'; TitleDe: 'Weltweite Werbekampagne';
      DescEn: 'Set your advertising level to the maximum.';
      DescDe: 'Stellen Sie Ihre Werbestufe auf das Maximum ein.'),
    (Key: 'crowd_pleaser'; Category: acEconomy; Points: 10;
      TitleEn: 'Peak Season'; TitleDe: 'Hochsaison';
      DescEn: 'Attract 5,000 tourists in a single year.';
      DescDe: 'Locken Sie 5.000 Touristen in einem Jahr an.'),
    (Key: 'tourism_boom'; Category: acEconomy; Points: 10;
      TitleEn: 'Tourism Boom'; TitleDe: 'Tourismus-Boom';
      DescEn: 'Attract 50,000 tourists in a single year.';
      DescDe: 'Locken Sie 50.000 Touristen in einem Jahr an.'),
    (Key: 'eco_guardian'; Category: acEconomy; Points: 5;
      TitleEn: 'Eco Guardian'; TitleDe: #214'ko-W'#228'chter';
      DescEn: 'Keep island ecology above 80% with at least 1,000 annual tourists.';
      DescDe: 'Halten Sie den '#214'ko-Wert '#252'ber 80 % bei mindestens 1.000 Touristen.'),
    (Key: 'hard_victory'; Category: acEconomy; Points: 15;
      TitleEn: 'Hard Mode Tycoon'; TitleDe: 'Profi-Tycoon';
      DescEn: 'Win any non-tutorial scenario on Hard difficulty.';
      DescDe: 'Gewinnen Sie ein Szenario (au'#223'er Tutorial) auf Schwierigkeit Schwer.'),

    { 30..37: Construction }
    (Key: 'open_skies'; Category: acConstruction; Points: 5;
      TitleEn: 'Cleared for Takeoff'; TitleDe: 'Starterlaubnis';
      DescEn: 'Build an airport on your island.';
      DescDe: 'Bauen Sie einen Flughafen auf Ihrer Insel.'),
    (Key: 'jumbo_hub'; Category: acConstruction; Points: 10;
      TitleEn: 'International Hub'; TitleDe: 'Gro'#223'flughafen';
      DescEn: 'Build a KFJ / Aerodrom jumbo airport.';
      DescDe: 'Bauen Sie ein Aerodrom (KFJ-Gro'#223'flughafen).'),
    (Key: 'harbor_master'; Category: acConstruction; Points: 5;
      TitleEn: 'Harbor Master'; TitleDe: 'Hafenmeister';
      DescEn: 'Build a harbor on the coast.';
      DescDe: 'Errichten Sie einen Hafen an der K'#252'ste.'),
    (Key: 'grand_hotelier'; Category: acConstruction; Points: 10;
      TitleEn: 'Grand Hotelier'; TitleDe: 'Grand-Hotelier';
      DescEn: 'Own a luxury hotel (Holiday King, Paradise, or Queens Hotel).';
      DescDe: 'Besitzen Sie ein Luxushotel (Bananorama, Paradieso oder Queen''s Hotel).'),
    (Key: 'high_roller'; Category: acConstruction; Points: 5;
      TitleEn: 'High Roller'; TitleDe: 'Gl'#252'cksspiel-Baron';
      DescEn: 'Build a Casino for your guests.';
      DescDe: 'Errichten Sie ein Casino f'#252'r Ihre G'#228'ste.'),
    (Key: 'green_infrastructure'; Category: acConstruction; Points: 5;
      TitleEn: 'Clean Utilities'; TitleDe: 'Saubere Infrastruktur';
      DescEn: 'Own both a Power Plant and a Sewage Plant at the same time.';
      DescDe: 'Besitzen Sie gleichzeitig ein Kraftwerk und eine Kl'#228'ranlage.'),
    (Key: 'ocean_crossing'; Category: acConstruction; Points: 5;
      TitleEn: 'Bridging the Sea'; TitleDe: 'Br'#252'ckenbauer';
      DescEn: 'Build a bridge or ocean bridge.';
      DescDe: 'Bauen Sie eine Br'#252'cke oder Meeresbr'#252'cke.'),
    (Key: 'theme_park_mogul'; Category: acConstruction; Points: 10;
      TitleEn: 'Fun for Everyone'; TitleDe: 'Freizeit-Mogul';
      DescEn: 'Own a Zoo, a Water Park, and a Theatre at the same time.';
      DescDe: 'Besitzen Sie gleichzeitig einen Zoo, einen Wasserpark und ein Theater.'),

    { 38..43: Landmarks & Events }
    (Key: 'going_once'; Category: acLandmarks; Points: 5;
      TitleEn: 'Going Once, Sold!'; TitleDe: 'Zum Ersten, Zum Zweiten, Verkauft!';
      DescEn: 'Win your first auction.';
      DescDe: 'Gewinnen Sie Ihre erste Auktion.'),
    (Key: 'hostile_takeover'; Category: acLandmarks; Points: 10;
      TitleEn: 'Hostile Takeover'; TitleDe: 'Feindliche '#220'bernahme';
      DescEn: 'Buy a competitor''s building or bankrupt resort at auction.';
      DescDe: 'Ersteigern Sie ein Geb'#228'ude oder die Firma eines Konkurrenten.'),
    (Key: 'world_wonder'; Category: acLandmarks; Points: 10;
      TitleEn: 'Wonder Collector'; TitleDe: 'Weltwunder-Sammler';
      DescEn: 'Win a World Wonder at auction.';
      DescDe: 'Ersteigern Sie ein Weltwunder bei einer Auktion.'),
    (Key: 'three_wonders'; Category: acLandmarks; Points: 10;
      TitleEn: 'Seven Seas Landmark'; TitleDe: 'Wahrzeichen-Imperium';
      DescEn: 'Own at least three different World Wonders on your island.';
      DescDe: 'Besitzen Sie mindestens drei verschiedene Weltwunder auf Ihrer Insel.'),
    (Key: 'event_promoter'; Category: acLandmarks; Points: 5;
      TitleEn: 'Main Event Sponsor'; TitleDe: 'Event-Sponsor';
      DescEn: 'Sponsor the Surf Championship, Island Open, or Miss Holiday contest.';
      DescDe: 'Sponsern Sie Surf-WM, Tennis-Turnier oder Miss-Holiday-Wahl.'),
    (Key: 'grand_slam_host'; Category: acLandmarks; Points: 10;
      TitleEn: 'Festival Island'; TitleDe: 'Festival-Insel';
      DescEn: 'Sponsor all three major island events across your games.';
      DescDe: 'Sponsern Sie insgesamt alle drei gro'#223'en Insel-Events.'),

    { 44..47: Sabotage & Disasters }
    (Key: 'dirty_tricks'; Category: acSabotage; Points: 5;
      TitleEn: 'Dirty Tricks'; TitleDe: 'Schmutzige Tricks';
      DescEn: 'Carry out a successful sabotage against a competitor.';
      DescDe: 'F'#252'hren Sie eine erfolgreiche Sabotage gegen einen Konkurrenten durch.'),
    (Key: 'red_handed'; Category: acSabotage; Points: 5;
      TitleEn: 'Caught Red-Handed'; TitleDe: 'Auf frischer Tat';
      DescEn: 'Get caught attempting sabotage.';
      DescDe: 'Lassen Sie sich bei einem Sabotageversuch erwischen.'),
    (Key: 'master_saboteur'; Category: acSabotage; Points: 10;
      TitleEn: 'Shadow Operator'; TitleDe: 'Meister-Saboteur';
      DescEn: 'Succeed with five different types of sabotage across your games.';
      DescDe: 'Seien Sie mit f'#252'nf verschiedenen Sabotagearten erfolgreich.'),
    (Key: 'weather_the_storm'; Category: acSabotage; Points: 10;
      TitleEn: 'Weather the Storm'; TitleDe: 'Sturm erprobt';
      DescEn: 'Survive a storm surge, earthquake, or oil spill without going bankrupt.';
      DescDe: #220'berstehen Sie Sturmflut, Erdbeben oder '#214'lpest ohne Pleite.'),

    { 48..50: Mastery & Multiplayer }
    (Key: 'high_scorer'; Category: acMastery; Points: 10;
      TitleEn: 'Hall of Fame'; TitleDe: 'Ruhmeshalle';
      DescEn: 'Win a scenario with a final rating score of 80 or higher.';
      DescDe: 'Gewinnen Sie ein Szenario mit mindestens 80 Wertungspunkten.'),
    (Key: 'rival_bankrupt'; Category: acMastery; Points: 5;
      TitleEn: 'Out of Business'; TitleDe: 'Konkurrenz pleite';
      DescEn: 'Watch a competitor go bankrupt while your resort stays afloat.';
      DescDe: 'Erleben Sie die Pleite eines Konkurrenten bei stabiler eigener Firma.'),
    (Key: 'island_together'; Category: acMastery; Points: 10;
      TitleEn: 'Two on the Island'; TitleDe: 'Zu zweit auf der Insel';
      DescEn: 'Win a two-player LAN or internet match.';
      DescDe: 'Gewinnen Sie eine Zweispieler-Partie '#252'ber LAN oder Internet.')
  );

function DefaultStorePath: AnsiString;
procedure ClearProgress(var Progress: TAchievementProgress);
procedure LoadProgress(const FileName: AnsiString; var Progress: TAchievementProgress);
function SaveProgress(const FileName: AnsiString; const Progress: TAchievementProgress): Boolean;
function MarkUnlocked(var Progress: TAchievementProgress; Id: TAchievementId; const Stamp: string): Boolean;
function UnlockedCount(const Progress: TAchievementProgress): Integer;
function UnlockedPoints(const Progress: TAchievementProgress): Integer;
function CountBits(Mask: Word): Integer;
function ScenarioAchievement(Scenario: ShortInt; out Id: TAchievementId): Boolean;
function IsWorldWonderKind(Kind: Byte): Boolean;
function IsAirportKind(Kind: Byte): Boolean;
function IsJumboAirportKind(Kind: Byte): Boolean;
function IsHarborKind(Kind: Byte): Boolean;
function IsLuxuryHotelKind(Kind: Byte): Boolean;
function IsBridgeKind(Kind: Byte): Boolean;
function AuctionWonderSelector(Selector: Integer): Boolean;
function AuctionEventBit(Selector: Integer): Word;

implementation

uses Windows, SysUtils, Classes, IniFiles;

const
  UnlockedSection = 'Unlocked';
  StatsSection = 'Stats';

function DefaultStorePath: AnsiString;
var
  AppData: AnsiString;
begin
  AppData := SysUtils.GetEnvironmentVariable('APPDATA');
  if AppData <> '' then
  begin
    Result := IncludeTrailingPathDelimiter(AppData) + 'Holiday Island';
    ForceDirectories(Result);
    Result := Result + '\ACHIEVEMENTS.INI';
  end
  else
    Result := ExpandFileName('ACHIEVEMENTS.INI');
end;

procedure ClearProgress(var Progress: TAchievementProgress);
var
  Id: TAchievementId;
begin
  for Id := Low(TAchievementId) to High(TAchievementId) do
  begin
    Progress.Unlocked[Id] := False;
    Progress.UnlockedAt[Id] := '';
  end;
  Progress.PalmsPlanted := 0;
  Progress.EventsHostedMask := 0;
  Progress.SabotageKindsMask := 0;
end;

procedure LoadProgress(const FileName: AnsiString; var Progress: TAchievementProgress);
var
  Ini: TMemIniFile;
  Id: TAchievementId;
  Stamp: AnsiString;
begin
  ClearProgress(Progress);
  if (FileName = '') or not FileExists(FileName) then Exit;
  try
    Ini := TMemIniFile.Create(FileName);
  except
    on Exception do Exit;
  end;
  try
    Progress.PalmsPlanted := Ini.ReadInteger(StatsSection, 'PalmsPlanted', 0);
    if Progress.PalmsPlanted < 0 then Progress.PalmsPlanted := 0;
    Progress.EventsHostedMask := Word(Ini.ReadInteger(StatsSection, 'EventsHostedMask', 0));
    Progress.SabotageKindsMask := Word(Ini.ReadInteger(StatsSection, 'SabotageKindsMask', 0));
    for Id := Low(TAchievementId) to High(TAchievementId) do
    begin
      Stamp := Ini.ReadString(UnlockedSection, Achievements[Id].Key, '');
      if Stamp <> '' then
      begin
        Progress.Unlocked[Id] := True;
        Progress.UnlockedAt[Id] := Copy(Stamp, 1, 23);
      end;
    end;
  finally
    Ini.Free;
  end;
end;

function SaveProgress(const FileName: AnsiString; const Progress: TAchievementProgress): Boolean;
var
  Ini: TMemIniFile;
  Lines: TStringList;
  Id: TAchievementId;
  Dir, Fresh: AnsiString;
  Attempt: Integer;
begin
  Result := False;
  if FileName = '' then Exit;
  Dir := ExtractFileDir(FileName);
  if (Dir <> '') and not DirectoryExists(Dir) then ForceDirectories(Dir);
  Fresh := FileName + '.' + IntToStr(GetCurrentProcessId) + '.' + IntToStr(GetTickCount) + '.new';
  try
    Ini := TMemIniFile.Create(FileName);
  except
    on Exception do Ini := TMemIniFile.Create('');
  end;
  try
    Ini.WriteInteger(StatsSection, 'PalmsPlanted', Progress.PalmsPlanted);
    Ini.WriteInteger(StatsSection, 'EventsHostedMask', Progress.EventsHostedMask);
    Ini.WriteInteger(StatsSection, 'SabotageKindsMask', Progress.SabotageKindsMask);
    for Id := Low(TAchievementId) to High(TAchievementId) do
      if Progress.Unlocked[Id] then
        Ini.WriteString(UnlockedSection, Achievements[Id].Key, Progress.UnlockedAt[Id]);
    Lines := TStringList.Create;
    try
      Ini.GetStrings(Lines);
      try
        Lines.SaveToFile(Fresh);
      except
        on Exception do
        begin
          SysUtils.DeleteFile(Fresh);
          Exit;
        end;
      end;
    finally
      Lines.Free;
    end;
    for Attempt := 1 to 5 do
    begin
      if MoveFileEx(PChar(Fresh), PChar(FileName), MOVEFILE_REPLACE_EXISTING) then
      begin
        Result := True;
        Exit;
      end;
      if Attempt < 5 then Sleep(15);
    end;
    SysUtils.DeleteFile(Fresh);
  finally
    Ini.Free;
  end;
end;

function MarkUnlocked(var Progress: TAchievementProgress; Id: TAchievementId; const Stamp: string): Boolean;
begin
  Result := not Progress.Unlocked[Id];
  if not Result then Exit;
  Progress.Unlocked[Id] := True;
  if Stamp <> '' then Progress.UnlockedAt[Id] := Stamp
  else Progress.UnlockedAt[Id] := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
end;

function UnlockedCount(const Progress: TAchievementProgress): Integer;
var
  Id: TAchievementId;
begin
  Result := 0;
  for Id := Low(TAchievementId) to High(TAchievementId) do
    if Progress.Unlocked[Id] then Inc(Result);
end;

function UnlockedPoints(const Progress: TAchievementProgress): Integer;
var
  Id: TAchievementId;
begin
  Result := 0;
  for Id := Low(TAchievementId) to High(TAchievementId) do
    if Progress.Unlocked[Id] then Inc(Result, Achievements[Id].Points);
end;

function CountBits(Mask: Word): Integer;
begin
  Result := 0;
  while Mask <> 0 do
  begin
    Inc(Result, Mask and 1);
    Mask := Mask shr 1;
  end;
end;

const
  ScenarioStandard = 0;
  ScenarioMoneyMaker = 1;
  ScenarioTouristTrap = 2;
  ScenarioMonopolus = 3;
  ScenarioGoldenIsland = 4;
  ScenarioSurfersParadise = 5;
  ScenarioGreenIsland = 6;
  ScenarioTutorial = 7;
  ScenarioNorthIndies = 8;
  ScenarioCampersDream = 9;
  ScenarioBBOnly = 10;
  ScenarioPRWonder = 11;
  ScenarioHurryUp = 12;
  ScenarioChallenge = 13;

  { Structure building kind IDs from HAUSDATA.DAT }
  KindEasterStatues = 29;
  KindStonehenge = 30;
  KindEiffelTower = 35;
  KindStatueOfLiberty = 37;
  KindLeaningTower = 60;
  KindSphinx = 108;
  KindPyramid = 110;
  KindBrandenburgGate = 125;
  KindBigBen = 126;

  KindFirstAirportA = 40;
  KindLastAirportA = 51;
  KindFirstAirportB = 81;
  KindLastAirportB = 86;
  KindJumboAirportA = 50;
  KindJumboAirportB = 51;
  KindFirstHarbor = 88;
  KindLastHarbor = 107;
  KindLuxuryHotelA = 39;
  KindLuxuryHotelB = 55;
  KindLuxuryHotelC = 56;
  KindRiverBridge = 11;
  KindOceanBridge = 52;

  { Auction selector IDs }
  SelectorSurfChampionship = 7;
  SelectorIslandOpen = 8;
  SelectorMissHoliday = 85;

function ScenarioAchievement(Scenario: ShortInt; out Id: TAchievementId): Boolean;
begin
  Result := True;
  case Scenario of
    ScenarioStandard: Id := achWinStandard;
    ScenarioMoneyMaker: Id := achWinMoneyMaker;
    ScenarioTouristTrap: Id := achWinTouristTrap;
    ScenarioMonopolus: Id := achWinMonopolus;
    ScenarioGoldenIsland: Id := achWinGoldenIsland;
    ScenarioSurfersParadise: Id := achWinSurfersParadise;
    ScenarioGreenIsland: Id := achWinGreenIsland;
    ScenarioTutorial: Id := achWinTutorial;
    ScenarioNorthIndies: Id := achWinNorthIndies;
    ScenarioCampersDream: Id := achWinCampersDream;
    ScenarioBBOnly: Id := achWinBBOnly;
    ScenarioPRWonder: Id := achWinPRWonder;
    ScenarioHurryUp: Id := achWinHurryUp;
    ScenarioChallenge: Id := achWinChallenge;
  else
    Result := False;
  end;
end;

function IsWorldWonderKind(Kind: Byte): Boolean;
begin
  Result := Kind in [KindEasterStatues, KindStonehenge, KindEiffelTower, KindStatueOfLiberty,
    KindLeaningTower, KindSphinx, KindPyramid, KindBrandenburgGate, KindBigBen];
end;

function IsAirportKind(Kind: Byte): Boolean;
begin
  Result := (Kind in [KindFirstAirportA..KindLastAirportA]) or (Kind in [KindFirstAirportB..KindLastAirportB]);
end;

function IsJumboAirportKind(Kind: Byte): Boolean;
begin
  Result := Kind in [KindJumboAirportA, KindJumboAirportB];
end;

function IsHarborKind(Kind: Byte): Boolean;
begin
  Result := Kind in [KindFirstHarbor..KindLastHarbor];
end;

function IsLuxuryHotelKind(Kind: Byte): Boolean;
begin
  Result := Kind in [KindLuxuryHotelA, KindLuxuryHotelB, KindLuxuryHotelC];
end;

function IsBridgeKind(Kind: Byte): Boolean;
begin
  Result := Kind in [KindRiverBridge, KindOceanBridge];
end;

function AuctionWonderSelector(Selector: Integer): Boolean;
begin
  case Selector of
    1, 10, 13, 16, 19, 51, 54, 57, 60: Result := True;
  else
    Result := False;
  end;
end;

function AuctionEventBit(Selector: Integer): Word;
begin
  case Selector of
    SelectorSurfChampionship: Result := EventBitSurfChampionship;
    SelectorIslandOpen: Result := EventBitIslandOpen;
    SelectorMissHoliday: Result := EventBitMissHoliday;
  else
    Result := 0;
  end;
end;

end.
