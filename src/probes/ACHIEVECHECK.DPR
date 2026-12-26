program ACHIEVECHECK;
{ Headless check of the 50 local achievements and INI persistence, run during make win32. }
{$APPTYPE CONSOLE}

uses Windows, SysUtils, ACHSTORE;

procedure Require(Condition: Boolean; const What: string);
begin
  if not Condition then
  begin
    WriteLn('FAILED: ', What);
    Halt(1);
  end;
end;

var
  Id, Other: TAchievementId;
  PointsSum, I, S: Integer;
  ScenarioSeen: array[TAchievementId] of Boolean;
  MappedId: TAchievementId;
  Progress, Loaded: TAchievementProgress;
  TempBuf: array[0..MAX_PATH] of Char;
  TempPath: AnsiString;
begin
  { 1. Exactly 50 achievements, summing to 500 points, unique valid keys, bilingual text. }
  Require(Ord(High(TAchievementId)) + 1 = 50, '50 achievements');
  PointsSum := 0;
  for Id := Low(TAchievementId) to High(TAchievementId) do
  begin
    Require(Length(Achievements[Id].Key) > 0, 'non-empty key');
    for I := 1 to Length(Achievements[Id].Key) do
      Require(Achievements[Id].Key[I] in ['a'..'z', '0'..'9', '_'], 'key charset: ' + Achievements[Id].Key);
    Require(Length(Achievements[Id].TitleEn) > 0, 'TitleEn: ' + Achievements[Id].Key);
    Require(Length(Achievements[Id].TitleDe) > 0, 'TitleDe: ' + Achievements[Id].Key);
    Require(Length(Achievements[Id].DescEn) > 0, 'DescEn: ' + Achievements[Id].Key);
    Require(Length(Achievements[Id].DescDe) > 0, 'DescDe: ' + Achievements[Id].Key);
    Require(Achievements[Id].Points in [5, 10, 15, 25], 'points range: ' + Achievements[Id].Key);
    Inc(PointsSum, Achievements[Id].Points);
    for Other := Low(TAchievementId) to High(TAchievementId) do
      if Other < Id then
        Require(Achievements[Other].Key <> Achievements[Id].Key, 'unique key: ' + Achievements[Id].Key);
    ScenarioSeen[Id] := False;
  end;
  Require(PointsSum = TotalAchievementPoints, 'total points = 500');

  { 2. Every scenario 0..13 maps to a unique scenario achievement. }
  for S := 0 to 13 do
  begin
    Require(ScenarioAchievement(S, MappedId), 'scenario mapped: ' + IntToStr(S));
    Require(not ScenarioSeen[MappedId], 'scenario unique: ' + IntToStr(S));
    ScenarioSeen[MappedId] := True;
  end;
  Require(not ScenarioAchievement(-1, MappedId), 'invalid scenario -1');
  Require(not ScenarioAchievement(14, MappedId), 'invalid scenario 14');

  { 3. Kind and auction helper predicates. }
  Require(IsWorldWonderKind(29) and IsWorldWonderKind(60) and IsWorldWonderKind(126) and not IsWorldWonderKind(73), 'wonders');
  Require(IsAirportKind(40) and IsAirportKind(51) and IsAirportKind(86) and not IsAirportKind(0), 'airports');
  Require(IsJumboAirportKind(50) and IsJumboAirportKind(51) and not IsJumboAirportKind(40), 'jumbo airport');
  Require(IsHarborKind(88) and IsHarborKind(107) and not IsHarborKind(87), 'harbors');
  Require(IsLuxuryHotelKind(39) and IsLuxuryHotelKind(55) and IsLuxuryHotelKind(56) and not IsLuxuryHotelKind(54), 'luxury hotels');
  Require(IsBridgeKind(11) and IsBridgeKind(52) and not IsBridgeKind(12), 'bridges');
  Require(AuctionWonderSelector(13) and AuctionWonderSelector(54) and not AuctionWonderSelector(21), 'auction wonders');
  Require((AuctionEventBit(7) or AuctionEventBit(8) or AuctionEventBit(85)) = AllSpecialEventsMask, 'all event bits');
  Require((CountBits(0) = 0) and (CountBits($1F) = 5) and (CountBits($1FF) = 9), 'bit count');

  { 4. Unlocking, duplicate suppression, and INI persistence round-trip. }
  ClearProgress(Progress);
  Require((UnlockedCount(Progress) = 0) and (UnlockedPoints(Progress) = 0), 'empty progress');
  Require(MarkUnlocked(Progress, achFirstBuild, '2026-12-26 12:00:00'), 'unlock first_build');
  Require(not MarkUnlocked(Progress, achFirstBuild, '2026-12-26 12:01:00'), 'duplicate suppressed');
  Require(Progress.UnlockedAt[achFirstBuild] = '2026-12-26 12:00:00', 'timestamp preserved');
  Require(MarkUnlocked(Progress, achWinStandard, '2026-12-26 13:00:00'), 'unlock win_standard');
  Require((UnlockedCount(Progress) = 2) and (UnlockedPoints(Progress) = 30), 'count and points');

  Progress.PalmsPlanted := 17;
  Progress.EventsHostedMask := 5;
  Progress.SabotageKindsMask := $15;

  GetTempPath(SizeOf(TempBuf), TempBuf);
  TempPath := IncludeTrailingPathDelimiter(AnsiString(TempBuf)) +
    'achievecheck_' + IntToStr(GetCurrentProcessId) + '.ini';
  try
    Require(SaveProgress(TempPath, Progress), 'save progress');
    LoadProgress(TempPath, Loaded);
    Require(Loaded.Unlocked[achFirstBuild] and (Loaded.UnlockedAt[achFirstBuild] = '2026-12-26 12:00:00'), 'loaded first_build');
    Require(Loaded.Unlocked[achWinStandard] and (Loaded.UnlockedAt[achWinStandard] = '2026-12-26 13:00:00'), 'loaded win_standard');
    Require(not Loaded.Unlocked[achIslandTogether], 'unearned stays locked');
    Require((Loaded.PalmsPlanted = 17) and (Loaded.EventsHostedMask = 5) and (Loaded.SabotageKindsMask = $15), 'loaded stats');
    Require((UnlockedCount(Loaded) = 2) and (UnlockedPoints(Loaded) = 30), 'loaded totals');
    { Missing and directory paths must not raise unhandled exceptions. }
    LoadProgress(TempPath + '.missing', Loaded);
    Require(UnlockedCount(Loaded) = 0, 'missing path stays empty');
    LoadProgress(AnsiString(TempBuf), Loaded);
    Require(UnlockedCount(Loaded) = 0, 'directory path ignored safely');
  finally
    SysUtils.DeleteFile(TempPath);
  end;

  WriteLn('ACHIEVECHECK passed (50 achievements, 500 points).');
end.
