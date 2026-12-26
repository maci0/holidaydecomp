# Local achievements

`HOLIDAYPLUS.EXE` tracks 50 local achievements (500 points) across scenarios, economy, construction, auctions, sabotage, disasters, and two-player play.

## Usage and storage

- **Launcher toggle**: **Settings** → **Track achievements (E in game)** (`Achievements` in `LAUNCHER.INI`, enabled by default).
- **Command line / INI**: `/achievements` or `/noachievements` overrides `[Game] Achievements=0|1` in `HOLHD.INI`.
- **In-game**: unlock banners appear in the lower-right corner of the map; press **E** to view progress and filter unlocked or locked entries.
- **Storage**: `%APPDATA%\Holiday Island\ACHIEVEMENTS.INI` (fallback: `ACHIEVEMENTS.INI` in the game folder), written atomically.
- **Rules**: achievements require cheats (`Ctrl+Shift+Alt+G`) and free-build mode to be inactive; solo gameplay achievements do not unlock from LAN guest actions, while `island_together` unlocks for the winning LAN player(s).

## Achievement list (50 achievements, 500 points)

### Foundations (25 pts)

| ID | Title | Pts | Condition |
| --- | --- | ---: | --- |
| `first_build` | First Foundation | 5 | Construct your first building on the island. |
| `island_architect` | Island Architect | 5 | Raise or lower island terrain. |
| `palm_planter` | Tropical Touch | 5 | Plant 25 palm trees across your games. |
| `fresh_coat` | Spick and Span | 5 | Repair one of your buildings. |
| `rush_order` | Express Delivery | 5 | Pay to speed up a building under construction. |

### Scenarios (215 pts)

| ID | Title | Pts | Condition |
| --- | --- | ---: | --- |
| `win_tutorial` | Island Apprentice | 5 | Complete the Tutorial (scenario 7). |
| `win_standard` | Sixty Summers | 25 | Complete the 60-year Standard Game to 2056 (scenario 0). |
| `win_money_maker` | Money Maker | 15 | Win *Money Maker* (scenario 1). |
| `win_tourist_trap` | Tourist Trap | 15 | Win *Tourist Trap* (scenario 2). |
| `win_monopolus` | Monopolus | 15 | Win *Monopolus* (scenario 3). |
| `win_golden_island` | Golden Island | 15 | Win *Golden Island* (scenario 4). |
| `win_surfers_paradise` | Surfers Paradise | 15 | Win *Surfers Paradise* (scenario 5). |
| `win_green_island` | Green Island | 15 | Win *Green Island* (scenario 6). |
| `win_north_indies` | North Indies Unifier | 15 | Win *North Indies* (scenario 8). |
| `win_campers_dream` | Campers Dream | 15 | Win *Campers Dream* (scenario 9). |
| `win_bb_only` | No Hotels Needed | 15 | Win *B & B Only* (scenario 10). |
| `win_pr_wonder` | PR Wonder | 15 | Win *PR Wonder* (scenario 11). |
| `win_hurry_up` | Five-Year Sprint | 10 | Complete *Hurry Up* (scenario 12). |
| `win_challenge` | Master of Five Islands | 25 | Win *Challenge* (scenario 13). |

### Economy & Tourism (100 pts)

| ID | Title | Pts | Condition |
| --- | --- | ---: | --- |
| `debt_free` | Debt-Free Resort | 5 | Repay your bank loan completely. |
| `millionaire` | Resort Millionaire | 5 | Reach a company net worth of 1,000,000. |
| `ten_millionaire` | Tycoon of the Tropics | 10 | Reach a company net worth of 10,000,000. |
| `hundred_millionaire` | Century Empire | 25 | Reach a company net worth of 100,000,000. |
| `five_star_reputation` | Five-Star Reputation | 10 | Reach a company reputation rating of 95 or higher. |
| `global_campaign` | Global Ad Blitz | 5 | Raise your advertising level to the maximum (7). |
| `crowd_pleaser` | Peak Season | 10 | Attract 5,000 tourists in a single year. |
| `tourism_boom` | Tourism Boom | 10 | Attract 50,000 tourists in a single year. |
| `eco_guardian` | Eco Guardian | 5 | Keep island ecology above 80% with at least 1,000 annual tourists. |
| `hard_victory` | Hard Mode Tycoon | 15 | Win any non-tutorial scenario on Hard difficulty. |

### Construction (55 pts)

| ID | Title | Pts | Condition |
| --- | --- | ---: | --- |
| `open_skies` | Cleared for Takeoff | 5 | Build an airport on your island. |
| `jumbo_hub` | International Hub | 10 | Build a KFJ / Aerodrom jumbo airport. |
| `harbor_master` | Harbor Master | 5 | Build a harbor on the coast. |
| `grand_hotelier` | Grand Hotelier | 10 | Own a luxury hotel (Holiday King, Paradise, or Queens Hotel). |
| `high_roller` | High Roller | 5 | Build a Casino. |
| `green_infrastructure` | Clean Utilities | 5 | Own both a Power Plant and a Sewage Plant at the same time. |
| `ocean_crossing` | Bridging the Sea | 5 | Build a bridge or ocean bridge. |
| `theme_park_mogul` | Fun for Everyone | 10 | Own a Zoo, Water Park, and Theatre at the same time. |

### Landmarks & Events (50 pts)

| ID | Title | Pts | Condition |
| --- | --- | ---: | --- |
| `going_once` | Going Once, Sold! | 5 | Win your first auction. |
| `hostile_takeover` | Hostile Takeover | 10 | Buy a rival's building or bankrupt resort at auction. |
| `world_wonder` | Wonder Collector | 10 | Win a World Wonder at auction. |
| `three_wonders` | Seven Seas Landmark | 10 | Own at least three different World Wonders simultaneously. |
| `event_promoter` | Main Event Sponsor | 5 | Sponsor the Surf Championship, Island Open, or Miss Holiday contest. |
| `grand_slam_host` | Festival Island | 10 | Sponsor all three major island events across your games. |

### Sabotage & Disasters (30 pts)

| ID | Title | Pts | Condition |
| --- | --- | ---: | --- |
| `dirty_tricks` | Dirty Tricks | 5 | Carry out a successful sabotage against a competitor. |
| `red_handed` | Caught Red-Handed | 5 | Get caught attempting sabotage. |
| `master_saboteur` | Shadow Operator | 10 | Succeed with five different sabotage types across your games. |
| `weather_the_storm` | Weather the Storm | 10 | Survive a storm surge, earthquake, or oil spill without bankruptcy. |

### Mastery & Multiplayer (25 pts)

| ID | Title | Pts | Condition |
| --- | --- | ---: | --- |
| `high_scorer` | Hall of Fame | 10 | Win a scenario with a final rating score of 80 or higher. |
| `rival_bankrupt` | Out of Business | 5 | Witness a competitor go bankrupt while staying solvent. |
| `island_together` | Two on the Island | 10 | Win a two-player LAN or internet match. |

Implementation lives in [ACHSTORE.PAS](../src/plus/achievements/ACHSTORE.PAS) and [ACHIEVE.PAS](../src/plus/achievements/ACHIEVE.PAS), checked by [ACHIEVECHECK.DPR](../src/probes/ACHIEVECHECK.DPR).
