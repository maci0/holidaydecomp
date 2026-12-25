# Curiosities

Generated from [`curiosities.json`](curiosities.json). Do not edit.

Bugs, unused content and unusual behavior, with evidence for each entry.

## Bugs (1)

### Piranhas reject some buildings in silence

Target a rival building outside the piranha sabotage allowlist and the action does nothing without showing the intended rejection message. The scan leaves its index at six whether it finds a match or runs out of entries, but the message tests for five.

[Sabotage target selection](machines/world/sabotage-target-selection.md) · `src/main/SOUND.PAS:917-945` · recovered Object Pascal source

## Dead code and content (1)

### The beach check that never moves a shark

After spawning a shark, the ambient spawner looks for sand two tiles away and may subtract three from the X coordinate. The next instruction that touches X replaces it with a fresh random draw for the whale spawn.

[Main animation timer tick](machines/ui/ui-main-animation-timer.md) · `src/main/EREIGN.PAS:977-999` · recovered Object Pascal source

## Oddities (8)

### A billion from the keyboard

Ctrl+Alt+Shift+G requests a billion-unit credit for company 1 outside LAN matches. The credit is subject to the usual balance cap and finance lock. It also sets a flag that survives saving and loading. A later scenario victory can still show the ending movie, but it earns no high-score entry.

[Main window keyboard shortcuts](machines/ui/ui-main-shortcuts.md), [Scenario outcome check](machines/economy/scenario-outcome-check.md), [Core game records](machines/storage/core-state-stream.md) · `src/main/SCHIRM.PAS:1851-1860`, `src/main/WORLDOBJ.PAS:160-187`, `src/main/STATEIO.PAS:172`, `src/main/STATEIO.PAS:295`, `src/main/ABRECHNE.PAS:400-417` · recovered Object Pascal source

### Win the auction and get Stonehenge on the build menu

Winning Stonehenge, the Easter Island statues, the Eiffel Tower, or the Statue of Liberty debits the bid and grants a construction choice. For the human bidder the choice goes straight into the build menu.

[Auction settlement](machines/economy/auction-settlement.md) · `src/main/AUKTION.PAS:283-318`, `src/main/AUKTION.PAS:327-337`, `src/main/SOUND.PAS:289-314` · recovered Object Pascal source

### Bankruptcy is tested differently for the player

For company 1, net worth below the negative loan limit only counts as a new bankruptcy if the previous finance total was already negative. Other companies only need to cross the net-worth threshold.

[Scenario outcome check](machines/economy/scenario-outcome-check.md), [Rival bankruptcy and wealth milestones](machines/economy/rival-bankruptcy-watch.md) · `src/main/ABRECHNE.PAS:102-112` · recovered Object Pascal source

### Tourist tiles wander away from their target

When a node has exactly its target number of tourist tiles, the next adjustment can still add one, remove one, or change an existing tile's appearance. At a target of zero, the add roll can even put a tourist tile back.

[Main animation timer tick](machines/ui/ui-main-animation-timer.md) · `src/main/ABRECHNE.PAS:949-1002` · recovered Object Pascal source

### The saboteur can leave because the queue is full

The sabotage charge is taken before the outcome roll and before reserving an event slot. If the roll succeeds but every slot is occupied, the game still keeps the charge and reports that the saboteur left the island.

[Paid sabotage attempt](machines/world/sabotage-attempt.md) · `src/main/SOUND.PAS:858-894` · recovered Object Pascal source

### A landing plane can hurry its own crash bulletin

A plane encountering runway soap during descent can enter a crash animation. When the crash is processed, it cuts the sabotage countdown to one so the next countdown tick can publish the crash bulletin.

[Plane landing, parking and take-off (runway soap)](machines/objects/plane-landing.md), [Paid sabotage attempt](machines/world/sabotage-attempt.md) · `src/main/EREIGN.PAS:1676-1723`, `src/main/EREIGN.PAS:1885-1906`, `src/main/SOUND.PAS:509-532`, `src/main/SOUND.PAS:694-698` · recovered Object Pascal source

### A whale follows the camera facing

Every 28 animation steps, a whale takes a map step selected by the current view facing. If the next tile is outside the interior, occupied in the primary actor layer, or anything other than flat water, the whale disappears.

[Whale actor](machines/objects/whale-actor.md) · `src/main/OBJEKT.PAS:676-725` · recovered Object Pascal source

### An oil spill can fall back to the last random tile

The spill searches for flat water two tiles from sand. If all 1,001 attempts miss, the code still applies the area effect at the last sampled coordinate, which may be on land.

[Oil spill location and cleanup](machines/world/oil-spill-picking.md), [Island disaster (storm surge, earthquake, oil spill)](machines/objects/island-disaster.md) · `src/main/SOUND.PAS:327-366` · recovered Object Pascal source
