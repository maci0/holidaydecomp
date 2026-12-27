# Open questions

Generated. Do not edit.

Findings record differences between the shipped program and recovered Pascal. Notes record unresolved behavior and edition differences.

## Findings

- [Annual accounting rollover](machines/economy/accounting-annual-rollover.md) · Rival resorts renovate for free at the new year (ABRECHNE.PAS:2021 charges only the player).
- [Auction lifecycle](machines/economy/auction-lifecycle.md) · Escape, Space, or Alt+F4 during the hammer delay settles the lot twice (AUKTION.PAS:630, 953): CloseAuctionWindow sets Timer1.Tag := 1 without disabling Timer1, so ResolveAuctionWithComputerBid settles once and Timer1Timer settles again.

## Notes and unverified parts

### [Background form startup timer (intro, start window, island build)](machines/app/app-startup-sequencer.md)

- Retail: line numbers cite the {$IFDEF ENGLISH} case (BACKGROU.PAS:206-748). The German retail case (BACKGROU.PAS:749-759) starts at tag 100 (FormShow), loads resources before the logo movie (100 -> 110 at BACKGROU.PAS:749) and goes 420 -> 422 (BACKGROU.PAS:749) instead of 420 -> 100.
- Experimental: under PLUS the /SKIPINTRO switch (PLUSVIEW.PAS:135) jumps 110 -> 100, 424 -> 450 and 1000 -> 1200, skipping both movies, and a LAN guest goes 500 -> 1200 without a start window, and tag 1500 first tries LanResumeFile, terminating on a load exception. WIN32 builds use AVIPlaybackFinished, which also accepts a stop at Length - 1.
- Case 1130/1140 (backdrop reload) has no writer of tag 1130 anywhere in src/main and is unreachable; it is omitted. Case 1225 is empty and is never stored because 1220 overwrites it before returning.
- The start window sets tag 1000 directly; the load dialog in LADEN.PAS sets LoadMapFlag := 1 (LADEN.PAS:253) on the same path. Load dialog internals are out of this slice.

### [Ending window: outcome movie, summary and quit movie](machines/app/app-ending-window.md)

- Retail: the outcome movie for scenarios 8 to 13 (ABFries, ABCamper, ABBBonly, ABPRWund, ABHurry, ABChalle) exists only in the English build (SCHLUSS.PAS:766-771). Retail PlayQuitMovie sets FilmPlaying := 1 without checking MCI errors (SCHLUSS.PAS:697-699).
- Experimental: WIN32 PlayQuitMovie checks Open and Play and calls FinishQuit (Application.Terminate) at once if the movie fails; FinishEndingMovie mode 1 calls FinishQuit instead of Halt(0) (SCHLUSS.PAS:892). WIN32 uses AVIPlaybackFinished in Timer1Timer.
- High score window closing is handled in HIGHSCOR.PAS, outside this slice, so high-scores has no modelled exit.
- SCHLUSS.PAS also holds the region, child and placement linked lists (CreateRegion, MergeRegions, AddPlacementNode and their save/load). Those are data structures with no state variable and are not part of this machine.

### [Exit confirmation menu (TEndeform)](machines/app/app-end-menu.md)

- Region 5 (cancel B, drawn as button 4) behaves exactly like region 1 (ENDE.PAS:203, ENDE.PAS:258); the model folds both into down-cancel.
- FormHide frees the two bitmaps and calls RestoreWindowEnabledStates (ENDE.PAS:359); it runs on every Hide, including the quit path.
- The caller that shows TEndeform is outside this slice. Experimental HD builds scale the drag height by UIScale (ENDE.PAS:223, ENDE.PAS:286).

### [Holiday Island](machines/app/holiday-island.md)

- The steps on this page navigate the atlas. They do not run the game. Source links point to the code behind each topic.
- The reconstructed Win16 editions are the basis for the retail game diagrams. HD display changes and experimental Win32 and LAN behavior apply to the builds that enable them.

### [Holiday Island application flow](machines/app/app-overview.md)

- Retail German and English Win16 builds are the reference. Experimental WIN32 and PLUS builds add a named mutex, /SKIPINTRO, LAN guest start (tag 500 -> 1200) and Application.Terminate in place of Halt(0); child machines list each difference.
- Pause (app-pause-window) is a child of the mode button bar, not a separate phase, because the main screen stays the active session.
- The exit menu is shown from the file menu (DATMENU.PAS:741, DATMENU.PAS:766, DATMENU.PAS:1148) and ShowGameOutcomeMovie is called by game rules; both callers are outside this slice.
- The path from the map generator button (tag 700) loops inside start-window and is shown in app-startup-sequencer.

### [HOLIDAY.DPR program block: single instance, form creation, Run](machines/app/app-program-entry.md)

- Retail: German builds use the second uses list (HOLIDAY.DPR:15) and do not call SetErrorMode; English retail saves SetErrorMode($8001) at HOLIDAY.DPR:66 and restores it at HOLIDAY.DPR:114.
- Experimental: WIN32 names the mutex 'Holiday Island', with a ' Plus' suffix in the Plus edition, or 'Holiday Island Plus LAN Guest' for a LAN guest (HOLIDAY.DPR:51-55). PLUS copies Application.Title into every form caption (HOLIDAY.DPR:99) and calls LANGAME.StopLanGame in the finally block.
- The program ending through SCHLUSS (Halt(0) after the quit movie) does not return through Application.Run in retail; see app-ending-window.

### [Island build progress window (TWasNunForm)](machines/app/app-progress-window.md)

- LoadProgressMessages reads with {$I-} and does not check IOResult (WASNUN.PAS:52-61): a missing WasNun.txt leaves the table entries unset.
- Retail draws the percent bar through PMenuControlDispatchView; experimental WIN32 uses UIBASE.TBitmapPercentIndicator (WASNUN.PAS:131-138).

### [Main screen mode button bar](machines/app/app-mode-button-bar.md)

- The model keeps one tool and a window counter; the real bar stores 23 independent pressed flags in MAP.ModeButtonStates, redrawn by RefreshModeButtonBar (SESSION.PAS:385).
- Release of a tool button calls RestoreBuildOrDefaultMode with the current ActiveMapToolMode (SESSION.PAS:410), which tests 9..15 and 17..20. Item 17 also clears DragPreviewActiveFlag; item 21 hides the sabotage window first.
- Experimental: under PLUS a LAN match refuses the file menu (status text 'Saving is unavailable in LAN play') and ignores items 1 to 3 for company 2 (SESSION.PAS:461-490).
- The pause button's window is detailed in app-pause-window.
- SESSION.PAS also holds economy table loading and window-state save/load (WriteEconomyAndWindowStates, ReadEconomyAndWindowStates); those are file I/O without a state variable and are not modelled.

### [Movie skip key routing through the dummy form](machines/app/app-movie-key-routing.md)

- TDummyForm is created hidden at HOLIDAY.DPR:83. InitializeDummyCloseImage (DUMMY.PAS:44) shows it as a 16-pixel close image at the top-left corner with height 0; its caller is outside this slice.
- Focus moves to the dummy form at tag 1111 (BACKGROU.PAS:489) and in PlayQuitMovie and ShowGameOutcomeMovie; the English logo movie at tag 400 does not set it, so a key there reaches the background form directly.
- The remaining DUMMY.PAS functions (ReadBoundedActorTileState, ReadBoundedStructureTileKind and the other bounded map readers, RandomRollBelowThreshold) are stateless helpers that clamp tile coordinates and read map tables.

### [Pause window](machines/app/app-pause-window.md)

- Retail: German builds call DATEN.DeactivateModeButton, English builds SESSION.DeactivateModeButton (PAUSE.PAS:73); both clear ModeButtonStates[1].
- Experimental: HD builds scale the panel with ScalePanel (PAUSE.PAS:63).
- SaveAndDisableOtherWindows(11) (DATEN.PAS:1499) skips only WindowIndexOptions (10) and WindowIndexPause (11), disabling WindowIndexMainScreen (13) and its mode bar; pause-button-again is therefore unreachable via UI clicks while the pause window is shown.

### [Start window: new island, scenario, load or quit](machines/app/app-start-window.md)

- Retail: English builds offer scenario toggles 1 to 6 and 8 to 13 (TStartform.BildMouseDown, START.PAS:1575); German retail handles only toggles 1 to 6.
- Experimental: under PLUS a LAN match replaces the load dialog with a .lan open dialog (START.PAS:522-546) and Start calls InitializeLanCompanies; those paths are not modelled.
- TStartAuxiliaryButton.Activate and TStartform.SprachButtonClick have empty bodies (START.PAS:354, START.PAS:1014).
- Load dialog exits are cited from LADEN.PAS: cancel at LADEN.PAS:132, load at LADEN.PAS:253, which also clears ScenarioModeFlag (LADEN.PAS:254).

### [Accounting tick](machines/economy/accounting-tick.md)

- Tick counts calls, not days: SCHIRM.PAS:1303-1313 advances the calendar every GameSpeedPeriod * 6 ticks and calls DispatchAccountingTick every GameSpeedPeriod * 1 ticks (GameSpeedPeriod 1..20 from GameSpeedSlider 99..80, default 4), giving exactly 6 calls per day (168..186 calls per 28..31-day month) at every speed so all scheduled phases (1..120) always run.
- The Tick > 12 condition means a month needs at least 13 same-day calls on day 1 to reset; until then Tick keeps counting.
- AccountingClock (DayMark, Tick) is written by WriteAccountingStateToFile and read by ReadAccountingStateFromFile from MONITOR.PAS:1369.

### [Annual accounting rollover](machines/economy/accounting-annual-rollover.md)

- Rival buildings get Condition 127 without paying: only the player's (or, in PLUS, any human company's) balance is charged.
- The renovation period table is indexed by owner id; Win16 reaches it through PadData1200_00CA, WIN32 through RenovationPeriods. The period values come from the cycle tables the finance window steps through (finance-actions).

### [Auction bidding and hammer](machines/economy/auction-hammer.md)

- The bidder variable uses 2 for any rival; the source picks Random(7) + 2.
- In the source the stroke and the rival bid can happen on the same tick: the stroke is tested first (AUKTION.PAS:653), then a rival bid is tried if Timer1 is still off (AUKTION.PAS:686). The model lets a stroke win.
- RaiseAuctionBid animates the bidder's paddle with a busy-wait loop on GetTickCount (25 ms steps) while Timer3 is disabled.
- Rivals do not bid while the player holds a button (PressedRegion <> 0).

### [Auction lifecycle](machines/economy/auction-lifecycle.md)

- The pass and close-box buttons call ResolveAuctionWithComputerBid on mouse-down and CloseAuctionWindow on mouse-up, so the lot can go to a rival even if the player releases outside the button.
- Timer1Timer always calls SettleWinningAuctionBid; CloseAuctionWindow sets Timer1.Tag := 1 (AUKTION.PAS:211) and disables Timer3, never Timer1. FormKeyDown (AUKTION.PAS:953) handles Escape, Space and Alt+F4 without checking Timer1.Enabled (unlike knopfimageMouseDown), calling CloseAuctionWindow and ResolveAuctionWithComputerBid; when Timer1 subsequently fires, it skips CloseAuctionWindow (Tag = 1) and calls SettleWinningAuctionBid a second time on the updated Auction.Bidder and Auction.Amounts[0].
- ResolveAuctionWithComputerBid: Win16 sets Attempt := 100 to stop its loop, WIN32 (experimental) uses Break, because Win32 Delphi forbids assigning the loop variable.
- Bid window scaling under {$IFDEF HD} is experimental only.

### [Auction settlement](machines/economy/auction-settlement.md)

- When Max(Amounts[2..8]) > Amounts[0] on a selector-22 lot and all 101 random offers miss, the loop exits without settling and the else branch (ClearActorOwnedMapObjects, AUKTION.PAS:429) does not run. Because ABRECHNE.PAS:1898 already set BankruptcyEventIssuedBytes[Actor] := 1 before arming liquidation, the bankrupt rival's buildings stay on the map under that retired actor's ID.
- The winner's balance is charged before the lot effect, and the player's charge goes to the Investments finance row.
- Win16 ends the offer loop with Attempt := 100; WIN32 (experimental) uses Break.

### [Finance actions tab](machines/economy/finance-actions.md)

- RenovationCycles is absolute over SCHLUSS.Data3200 (DS 0x3200), so Previous and Next sit at DS 0x3294 and 0x329A. SPANDATA.PAS:28 places GELDMENU.FinanceModeAndTaxCycleBytes at DS 0x328E, which makes them bytes 6..11 and 12..17 of that table: Previous = 5, 1, 1, 2, 3, 4 and Next = 0, 2, 3, 4, 5, 0, indexed by the current period. The modelled actions reproduce both tables exactly for periods 0..5.
- The captions for each period come from MAP.WindowUiState.RenovationCaptionsPtr and are not read here; the period meaning (years between renovations, 0 never) follows from the rollover test in ABRECHNE.PAS:2017.
- The LAN host path (ApplyLanFinanceAction, PLUS only) reads the same tables through its own Cycles view (GELDMENU.PAS:349).
- The loan step size is MAP.FinanceTerms.AILoanStep; the limits applied by TryTakeActorLoan and TryRepayActorLoan live in WORLDOBJ and are not modelled.
- The advertising level feeds ComputeActorCompanyCharge, charged at accounting tick 4.

### [Finance ledger and history](machines/economy/finance-ledger.md)

- History graphs 2..5: balance minus loan balance, ComputeActorNetWorth, class-zero count (max rounded to even), rating. Graphs 2 and 3 keep a symmetric min/max around zero.
- Scenario wins 2 and 6 use SumRecentFinanceHistory over these buffers.
- Window state, including the buffers, is saved by WriteFinanceWindowState and read back from MONITOR.PAS:1379.
- One ring buffer is modelled; the source keeps one count and first per graph, all advanced together.

### [Finance window](machines/economy/finance-window.md)

- Opened from DATEN.PAS:1742 (MAIN) and SESSION.PAS:541 (ENGLISH) as mode button 4; closed from DATEN.PAS:1686 and SESSION.PAS:485 when another mode is chosen.
- Left and Right step through FinanceModeTables.PreviousMode/NextMode and always call SetFinanceViewMode, even to the same tab.
- Keys not handled here go to THauptschirm.FormKeyDown (GELDMENU.PAS:1573).
- What each tab 1..5 draws (graphs, tables) is drawing code not modelled here; the history sampling is in finance-ledger.

### [Holiday Island economy overview](machines/economy/economy-overview.md)

- A map of the parts below it. The accounting tick, an open auction and the finance window can all be active in the game at once; the map follows one at a time.
- Retail means the Win16 MAIN (German) and ENGLISH editions. Code under {$IFDEF PLUS} or {$IFDEF WIN32} belongs to the experimental Plus and Win32 builds of this reconstruction and is not part of either retail EXE.

### [Monthly accounting phases](machines/economy/accounting-month-phases.md)

- Each state groups ticks with related bodies; exact per-tick effects inside a group (for example tick 24, whose loop body is an empty test kept for code generation) are not split out.
- Ledger rows: 0..7 income and cost halves, 8 advertising charge, 9 a period amount booked at tick 4, 10 loan interest, 11 the running settlement total.
- In PLUS builds (experimental) tick 4 also charges the second human company and the finance bookings loop over LocalCompanyCount; tick 100 exits at once in a LAN match. Retail books only owner 1.

### [Rival bankruptcy and wealth milestones](machines/economy/rival-bankruptcy-watch.md)

- ArmTimedEvent lives in DATEN (MAIN) or TIMEEVNT (ENGLISH).
- The milestone tests nest: the higher threshold is checked only in the else branch of a pending lower one, so at most one milestone arms per month.
- The player's own bankruptcy is not handled here; it is a loss condition in scenario-outcome-check.

### [Scenario outcome check](machines/economy/scenario-outcome-check.md)

- Win conditions by ScenarioStateFlags[0] (HasPlayerWonScenario, ABRECHNE.PAS:236): 0 year 2056; 1 net worth >= 50000000; 2 recent finance history sum >= 120000; 3 all seven rivals bankrupt and the player not; 4 class-zero counts above fee 320 >= 4000; 5 surf rental quantity >= 4000; 6 history sum >= 12000 and weighted region score > 70; 7 year >= 2001 or net worth >= 1000000. ENGLISH adds 8..13.
- Loss conditions (HasPlayerLostScenario, ABRECHNE.PAS:279): a fixed year (2017, 2027, 2007, ...) or, for 0, 7 and ENGLISH 10 and 12, the player's bankruptcy (net worth below -LoanLimit and a negative previous-year total), which also sets BankruptcyEventIssuedBytes[1].
- Scenario 0 (free play) wins only in 2056; its loss is bankruptcy.
- The LAN branch is PLUS only (experimental).

### [English MIDI playlist](machines/media/english-midi-playlist.md)

- Retail uses successive MPlayer.Error checks around Stop, Eject, Open and Play. The simulator groups those calls. HD Win32 gates polls on player_open, and the reopen_ok input models whether the player remains open after an attempt. CloseMidiPlayer is a resource cleanup routine and leaves the music option untouched.

### [Game calendar rollover](machines/media/game-calendar-rollover.md)

- The month-length expression matches the four rows in src/data/GFX.INC. The initial date follows successful Monate.txt loading.

### [Graphics, sound and presentation](machines/media/media-overview.md)

- The transition sequence follows the German GFX definitions. The linked atlas blit is an experimental HD detail. Sibling studies cover calendar, MIDI, wave mixer, sound replay, HD glyphs and building events.

### [HD map sprite blit](machines/media/map-atlas-blit.md) (Plus only)

- The atlas loader accepts only validated, uncompressed 24-bit BMPs with exactly twice the original dimensions. The simulator summarizes the atlas scan as whether a matching bound copy succeeds. Win32 loads one bitmap, whereas the Win16 HD branch attempts strips.

### [HD outline text and bitmap fallback](machines/media/hd-outline-text.md) (Plus only)

- The outline drawing input represents character eligibility, metrics, font-width retries and the final text draw result. Win32 additionally checks its converted glyph index.

### [Projected map rectangle redraw](machines/media/map-rect-redraw.md)

- Projection coordinates, viewport geometry and terrain heights are abstracted into the visibility query. HD uses a separate inset and bounds test at DARSTELL.PAS:1052.

### [Venue event countdown](machines/media/building-special-event.md)

- Only documented request kinds are modeled. The source sets Used and Location before branching on BuildingKind. The simulation tracks one slot and treats live tile kind and owner rating as inputs, since external changes can occur before the next tick. Footprint and rating outputs update those inputs until another caller changes them.

### [Wave effect replay gate](machines/media/wave-effect-cooldown.md)

- The model follows one countdown slot. Requests for other effects can change their own slots. The replay delay is a simulation input from the native table. Effect 3 defaults to 50 ticks from src/data/CREDIT.INC. WaveMixPlay has no success check before setting the countdown. The English playback provider is WAVEFX. SOUND provides German playback and EREIGN advances the shared countdown table.

### [Wave mixer lifecycle](machines/media/wave-mixer-lifecycle.md)

- This models the shared Win16 behavior. SOUND provides German implementations and WAVEFX provides English implementations. Sample handles and the nonfatal info/channel beeps are summarized. Shutdown does not clear the saved session handle or Active field. Start and stop events follow the intended resource lifetime.

### [Company control](machines/network/lan-control.md) (Plus only)

- Experimental atlas of the multiplayer source.
- The guest lets the host run the game; while the host's Save LAN dialog is open (Saving = True), GuestMayAct returns False and TGameSide.Act ignores incoming actions until Saving clears. A saved match whose last turn belonged to company two, from 0.27.0 or earlier, continues like any other.

### [Guest snapshot receipt](machines/network/lan-receive.md) (Plus only)

- Experimental atlas of the multiplayer source.
- Start after framing accepted a state message. The simulator takes the verdicts of the coder and of the game as input. ReadPackets handles a false result.
- The guest's clock runs by the tick length that the host measures and sends. It follows the least late of four messages and makes each tick half the shortest measured way there and back before that tick could arrive.

### [Guest world commands](machines/network/lan-command.md) (Plus only)

- Experimental atlas of the multiplayer source.
- Map and finance mutations run in the called game routines. A handled action may return true after reporting a gameplay failure such as a blocked tile.
- RepeatLanCommands runs the open commands again on every world that arrives, without sounds, messages and dust.

### [Guest world validation and install](machines/network/lan-world.md) (Plus only)

- Experimental atlas of the multiplayer source.
- Validation flags summarize checks over snapshot records and grids (allowing rating 0 in Finance History graph 5 even though MinValue initializes to 1). The model follows normal returns. Allocation failures and subsequent UI exceptions are outside this sequence.
- ShowFigures checks and installs the figures of each tick on its own. For buildings that the guest tore down, dust stays and their visitors stay hidden until the host's ticks have caught up.

### [Host action delivery](machines/network/lan-action.md) (Plus only)

- Experimental atlas of the multiplayer source.
- Model one action after PacketIsAllowed accepts its frame. Set FActions and Elapsed to explore the existing rate window. The guest sends an action before its own game carries it out. Queue pressure and length checks live in SendAction. The host counts every action as answered, also an ignored one.

### [Host state publication](machines/network/lan-publish.md) (Plus only)

- Experimental atlas of the multiplayer source.
- The coding is represented by its results. Run one publication attempt at a time.
- A request for an answer, which measures the line, follows each of the first five messages, later at most every ten seconds.
- News and the sounds of what the host's player does leave at once in messages of their own.

### [LAN match outcome](machines/network/lan-outcome.md) (Plus only)

- Experimental atlas of the multiplayer source.
- Players who share a company use DecideCoopOutcome instead: they lose when bankrupt, and in year 2056 they win if no rival is worth more. CloseBankruptRivals ends a bankrupt computer rival without ending the match.
- Net worth and the previous-period totals are inputs supplied by the caller. This model covers one evaluation.

### [LAN multiplayer](machines/network/network-overview.md) (Plus only)

- Experimental atlas of the multiplayer source.
- Events provide entry points into independent submodels. Each listed source line anchors the operation and the navigation does not describe mandatory execution order.

### [LAN peer connection](machines/network/lan-peer.md) (Plus only)

- Experimental atlas of the multiplayer source.
- The initial idle state assumes a peer object exists. The host listener remains available during and after a peer connection. Separate events expose outcomes observed on a timer tick.

### [LAN save envelope](machines/network/lan-save-check.md) (Plus only)

- Experimental atlas of the multiplayer source.
- This model assumes a file opened with one-byte records and represents tag comparison and checksum equality as inputs. Decode and I/O exceptions are outside the model.

### [Sharing the pointer](machines/network/lan-pointer-share.md) (Plus only)

- Experimental atlas of the multiplayer source.
- The place is a tile and 64ths of it, so both players may look at the island from different sides and in different sizes.

### [Showing the other pointer](machines/network/lan-pointer-view.md) (Plus only)

- Experimental atlas of the multiplayer source.
- The picture is painted anew only when the name or the color changes. The place stays when the player turns the map.

### [Sounds of both players](machines/network/lan-sound.md) (Plus only)

- Experimental atlas of the multiplayer source.
- The guest's part runs on the other computer when the message arrives. A sound number outside 1 to 42 drops the connection.

### [Animated actor slot](machines/objects/actor-slot-lifecycle.md)

- kind values 2 and 3 in the simulator are placeholders for 'some timed effect kind' and 'MAP.WhaleActorKind', and 4 and 5 for kinds 7..9 and 17..22; the real kind numbers are table constants.
- Explosion, demolition and kinds 42, 70 advance in the second switch of AdvanceActorSlotState (OBJEKT.PAS:1517), outside the AnimationsEnabled test; tennis (OBJEKT.PAS:667) and the whale are inside it and freeze when animations are off.
- Kinds 43..45 loop their counter instead of being removed (OBJEKT.PAS:1562).
- Vehicles of kinds 7, 8, 9 and the helicopter use a paired slot at index + 100, freed together (ANIM.PAS:1100). Road traffic kinds 17..22 run their own frame table in AdvanceEventActors (EREIGN.PAS:1926); see plane-landing and road-traffic-step.
- The experimental WIN32 build exits the slot search with Break where retail sets the loop variable to the end (ANIM.PAS:233). The experimental PLUS build skips AdvanceEventActors on LAN guests (SCHIRM.PAS:1345).

### [Company bank loan](machines/objects/company-loan.md)

- AdjustActorBalance saturates at MaxLongInt and MinLongInt (WORLDOBJ.PAS:129); the simulator does not model the saturation.
- The difficulty refund in AdjustActorBalance (WORLDOBJ.PAS:146) applies to every negative amount for AI companies, so an AI repaying a loan on EconomyDifficultyNormal (1, refunds Amount div 6) or EconomyDifficultyHard (2, refunds Amount div 3; 0 is EconomyDifficultyEasy with no refund, DATEN.PAS:52-54) keeps part of the cash while the loan drops by the full step.
- While finance_frozen is set the loan still changes but the cash does not (WORLDOBJ.PAS:124), and GetActorBalance reports 100000000 so repayment always passes the cash check.
- Retail uses Actor > 1 for the AI test; the experimental PLUS build uses not IsHumanCompany(Actor).

### [Construction site to finished building](machines/objects/construction-placement.md)

- For AI owners (2..actor count) completion subtracts the building's Capacity from EconomyModelState.CategoryCapacities[Owner, category] (WORLDOBJ.PAS:885); not modelled.
- How long a placement stays pending is decided by the node walk in ABRECHNE.PAS, outside this slice.
- The experimental PLUS build also excludes human companies from the capacity update and redraws the full map in LAN matches (WORLDOBJ.PAS:896).
- Demolition (DemolishTileOrBuilding, WORLDOBJ.PAS:1034) is not modelled here.

### [Island disaster (storm surge, earthquake, oil spill)](machines/objects/island-disaster.md)

- The end branch dispatches on the row's own StartMessage.Lo, and only if any of the three flags is set (TIMEEVNT.PAS:131). Two disasters overlapping is not excluded by this code; the map follows one at a time.
- Retail English links TIMEEVNT under {$IFDEF ENGLISH}; German retail calls DATEN.AdvanceTimedEvents (DATEN.PAS:1858) and DATEN.ArmTimedEvent (DATEN.PAS:1848) instead (SCHIRM.PAS:1298). Both retail copies are behaviorally identical across all 7 timed-event routines; TIMEEVNT adds only the PLUS-only LanMatch early exit.

### [Island objects and events](machines/objects/objects-overview.md)

- This is a map of the parts below it. Parts can be active at the same time in the game; the map follows one at a time.
- Retail editions: German and English. TIMEEVNT is English-only and the SABOTAGE map tools are German-only; WIN32 and PLUS branches belong to the experimental builds.

### [Map click tool dispatch (German build)](machines/objects/map-tool-dispatch.md)

- German retail only ({$IFNDEF ENGLISH}, SABOTAGE.PAS:500). The English build dispatches through MAPTOOLS.ApplySelectedMapTool (SCHIRM.PAS:895), outside this slice.
- The actor is always 1, the human company, in every handler.
- The placement branch passes the cost into PlaceConstruction, which charges it (construction-placement); the simulator does not subtract it here.
- result values 1 and 2 are symbolic stand-ins; MAP.StatusBuildingInWay's numeric value is not used.

### [Plane landing, parking and take-off (runway soap)](machines/objects/plane-landing.md)

- Selector pairs follow the two runway orientations: 26/28/27/29 and 32/33/35/34; skids are 61 (Motion 0, moves -X) and 62 (Motion 2, moves -Y).
- The soap crash calls DemolishTileOrBuilding with actor 0, so the building one tile past the runway end is destroyed without a company paying (EREIGN.PAS:1885).
- EREIGN.PAS:1546 holds the tile-center branch of the descent and climb handling, reached only on frames where CoordinateFrameBanks^[Motion, KindSpecificValue] equals (UnsignedX = 31, UnsignedY = 15) (EREIGN.PAS:1310); it steps elevation by 3 px and transitions 28 -> 27 / 33 -> 35 without a soap check, while all non-center frames take the else branch at EREIGN.PAS:1640 that checks runway variants and SabotageRunwaySoap.
- Removal after departing (selector 30) is not traced in this slice.
- The spawn sets the first selector from the airport's vehicle row, for example 25 with a random choice of two approach offsets (ANIM.PAS:882); planes spawn only in slots 1400..1500 and only with animations on (ANIM.PAS:876).
- Retail and experimental builds share this code; the slot size check (EREIGN.PAS:1245) holds for both.

### [Road vehicle step (kinds 17..22)](machines/objects/road-traffic-step.md)

- Frame table directions 4..7 at a segment end restart a lane state with KindSpecificValue 15 or 14 (EREIGN.PAS:2231); the simulator folds them into the segment-end transition.
- In the waiting state the removal roll in PlayActorSoundWithRemovalChance runs before the sound (ANIM.PAS:2199), and only for vehicles on screen, so off-screen jams never clear this way.
- Origin-linked vehicles release their origin counter on removal (ANIM.PAS:1103).
- The experimental PLUS build skips the whole step on LAN guests (SCHIRM.PAS:1345).

### [Sabotage window (TSabowin)](machines/objects/sabotage-window.md)

- TSabowin exists and is created in both German and English retail builds (HOLIDAY.DPR:9, 92); only the 4 map-click tool handlers at SABOTAGE.PAS:500 sit under {$IFNDEF ENGLISH}, while English retail routes map clicks through MAPTOOLS.ApplySelectedMapTool (SCHIRM.PAS:895).
- SaboimageMouseUp returns early for non-left buttons without clearing PressedControlIndex (SABOTAGE.PAS:202).
- The {$IFDEF HD} branches (scaled canvas, UIScale) belong to the experimental HD builds.

### [Timed island event (ereignis.dat row)](machines/objects/timed-event-row.md)

- Retail English links TIMEEVNT under {$IFDEF ENGLISH}; German retail calls DATEN.AdvanceTimedEvents (DATEN.PAS:1858) and DATEN.ArmTimedEvent (DATEN.PAS:1848) instead (SCHIRM.PAS:1298). Both retail copies are behaviorally identical across all 7 timed-event routines; TIMEEVNT adds only the PLUS-only LanMatch early exit.
- RandomRollBelowThreshold is Random(65000)+1 < Threshold (DUMMY.PAS:98). The armed value 0x3FFFC therefore always wins; threshold 0 never does.
- Kinds 0, 4 and 6 leave ElapsedTicks at 0 with threshold 0, so they stay in waiting but cannot fire again unless re-armed or reloaded.
- LoadTimedEventsFromFile (TIMEEVNT.PAS:176) reads the same row format from another path; the caller is outside this slice.
- Saved games store the whole table, EventClockStorage and the saved window position (TIMEEVNT.PAS:284).

### [Whale actor](machines/objects/whale-actor.md)

- The probe direction is Rotations.Steps[DATEN.MapFacing], so the whale's heading depends on the current view rotation (OBJEKT.PAS:696).
- On removal the code clears the tile state after RemoveActorSlot, using the slot's tile fields that RemoveActorSlot leaves intact (OBJEKT.PAS:687).

### [Core game records](machines/storage/core-state-stream.md)

- These functions borrow an open stream and do not handle its header. SavedOnly fields are zero-initialized and round-tripped only in BlockWrite/BlockRead for binary save-file compatibility; no gameplay code reads them. WIN32 adapts drag points via the saved-point helpers.

### [English game resource lifecycle](machines/storage/game-resources.md)

- The German retail entry points live in GFX. PLUS calls ACHIEVE.OnSessionRelease and StopLanGame on release, clears MAP.GameCalendar after freeing it, and frees two additional bitmap slots which the retail cleanup leaves allocated. Terrain generation and session loading are separate caller operations.

### [Experimental LAN save replacement](machines/storage/lan-save-replacement.md) (Plus only)

- This is conditional PLUS source. The temporary path cleanup executes in the finally block even after a successful move. The model groups write failures at the call boundary.

### [Experimental LAN save restore](machines/storage/lan-save-restore.md) (Plus only)

- This is conditional PLUS source for ForLan = True. Filename validation for probes belongs to IsLanSave. Restoring a LAN save also repopulates LanNames[1..2] from LanPlayerName or saved TileOwnerDisplayNames and resets the achievement watcher baseline. A later read error can occur after game globals have already changed. The model groups exceptions at their I/O boundaries.

### [Files, state and resources](machines/storage/storage-overview.md)

- The events are atlas navigation across independent source entry points. They do not require any shared runtime dispatch or execution order.

### [In-game file menu](machines/storage/file-menu.md)

- Focus is sampled from the filename control for each activation, including direct focus changes. The German retail build omits the English delete handler. The empty persistence hooks consume no bytes.

### [News monitor queue and playback](machines/storage/news-monitor-playback.md)

- The insertion slot is sampled from the source scan. The index-25 branch shifts entries even when slot 25 is empty, so the model preserves the observed scan result as an input. Media-open, timing and completion cues model successful device operations. Mouse and keyboard browse differ: only the keyboard paths stop playing video first. The main animation callback calls the playback updater while the form is visible. WIN32 uses AVIPlaybackFinished for the video completion test.

### [Retail game save stream](machines/storage/retail-save-stream.md)

- Retail I/O checking is disabled. The reader consumes the six-byte prefix without comparing it in this routine. Calls group consecutive records and leave detailed layouts to their source owners.

### [Saved window table restore](machines/storage/window-state-restore.md)

- The English build uses SESSION for the economy block. Window geometry assignment also follows WindowGeometryRestoreExclusions. The simulator models record traversal and flag dispatch. Geometry and actual VCL state live outside it.

### [Terrain map export](machines/storage/terrain-export.md)

- The headers refer to adjacent backing data chunks. This export omits the two actor tile grids present in the full core save stream.

### [Win32 data span initialization](machines/storage/win32-data-spans.md) (Plus only)

- HOLIDAY.DPR includes SPANDATA under WIN32. The retail data segment supplies adjacent chunks directly. The adjacency input aggregates the three checks in their source order.

### [Bitmap button press and activation](machines/ui/ui-bitmap-button.md)

- The hit input is the result of ControlContainsPoint. Widget-specific Activate implementations are opaque callbacks.

### [Build menu](machines/ui/ui-build-menu.md)

- Hit tests and button priority are exposed as a decoded control number. List selection and preview rendering are delegated to Pascal calls. Title drag and list scrolling are outside this model.
- The English retail key handler skips menu item 10 when cycling in scenario 10. HD scaling and panel raising are conditional source paths.

### [Building overview menu](machines/ui/ui-building-overview.md)

- This model covers retail handlers. The experimental PLUS code adds ownership checks and sends guest building actions to the host. Locate remains local.
- Table construction, scrolling and row hit tests provide the selection and mode inputs.

### [Compass panel and map facing](machines/ui/ui-compass.md)

- Map facing can also change elsewhere. The facing input represents the current value when the compass reopens; the selected facing output tracks the displayed choice.
- PLUS adds panel raising and WIN32 changes how the collapse button clears the main compass toggle.

### [Context hint display](machines/ui/ui-context-hints.md)

- The requested kind is an index into the loaded caption table. Callers supply valid indexes. Cursor coordinate clipping is delegated to ShowContextHint.
- HELP sets DATEN.UnusedHelpSetting to 10 on every request (HELP.PAS:87), and STATEIO.PAS:538 initializes it to 0; no code reads it anywhere, so hints have no timer timeout and stay shown until SCHIRM.AnimationsTimerTimer calls CollapseControlHeight (SCHIRM.PAS:1288).

### [Credits window lifetime](machines/ui/ui-credits.md)

- This graph represents one credits instance. Reopening allocates a fresh form. The ENGLISH build loads the background from the upgrade directory and HD conditionally scales the panel.

### [German retail MIDI playlist](machines/ui/ui-midi-playlist.md)

- Media-player operations are recorded as calls. The enabled option stays set when CloseMidiPlayer closes the device. Actual playback success depends on the driver.
- This is the non-English BAUMENU implementation. The English edition uses MIDIPLAY.
- A stopped position sample triggers the same search whether the track ended or the position simply did not advance.

### [High-score display and categories](machines/ui/ui-high-scores.md)

- English is the English retail edition. Its additional category buttons cover 8 through 13. Category 7 has no toggle in this panel.
- The category value starts at zero for simulation. Recording a current high score can change it before this panel is shown.

### [Interface interaction surfaces](machines/ui/ui-overview.md)

- This graph is a navigation index. Returning to the main map in a local panel depends on the child lifecycle. MIDI, bitmap controls and shared text are callable subsystems exposed as source dispatch points.
- Retail English branches use ENGLISH. PLUS paths are conditional experimental functionality.

### [Main animation timer tick](machines/ui/ui-main-animation-timer.md)

- Each timer event runs the automatic phases once. Context hint hit tests, actor and monitor work, and viewport geometry remain calls.
- Retail always takes the non-guest paths. The experimental host may skip the entire tick when LAN simulation is paused. Guests skip simulation counters, node scheduling and earthquake effects while retaining local UI and rendering.
- Status, calendar, accounting and phase counters initialize at zero for simulation. Game speed is supplied as a tick period.

### [Main map vertical scrollbar](machines/ui/ui-vertical-scrollbar.md)

- Press input is the hit result after the left-only Shift check and the arrow/track/thumb boundary tests. Drag movement is delegated to the native helper.
- Retail drag accepts only interior pointer Y positions. HD uses a different position calculation and thumb size.

### [Main window keyboard shortcuts](machines/ui/ui-main-shortcuts.md)

- Key events group aliases; numpad direction keys share the directional pan events. DATEN.FacingRotationTables controls next and previous orientation.
- The experimental PLUS branch blocks the balance shortcut in LAN matches. The non-English build also exposes two timer-interval adjustments under the triple modifier combination.
- HD builds show or hide the performance display on Ctrl+F8.

### [Map tile information box](machines/ui/ui-info-box.md)

- Click events model the information tool with active mode 22. Mouse-up only hides the momentary display while mode 22 is still active.
- Button actions are modeled after the visibility, press and hit checks in INFOBOXU. Form key handling can forward to the monitor when it is visible.

### [Options window and modal children](machines/ui/ui-options.md)

- The modal states summarize enabled-window changes. Saving and restoring enabled states is delegated to DATEN.
- Map overlays are exclusive flags. Audio values and other setting handlers are outside this machine.

### [Shared captions and context hint resources](machines/ui/ui-common-text.md)

- Address annotations in this unit identify the English retail implementation. Source includes a non-English text directory branch.
- Loading uses disabled I/O checking and this code defines no missing-file recovery. The state hooks have empty bodies.

### [Computer company AI task planner](machines/world/ai-planning.md)

- StepNextActorTask increments TaskIteration before selecting actor 2 plus its remainder modulo the computer opponent count. With no opponents it calls no task.
- This model starts at reset task 2. The task dispatcher also handles byte 1 as another building entry and byte 3 as a sell label. The modeled reset-rooted transitions assign neither byte.
- Redevelopment uses a separate random roll and target checks inside the abstract action.

### [Computer company building](machines/world/ai-building.md)

- Starts at the building byte written by ResetActorBuildStates. The budget and helper outcomes come from the game. The outer task interleaves its own actions between invocations.
- State 11 displays the idle text. The modeled routine has no incoming assignment to 11, so this reset-rooted path excludes it.

### [Cursor construction](machines/world/cursor-construction.md)

- The validator computes cost and blocking coordinates from the live map. The simulator abstracts that calculation as an input status.

### [English map tool dispatch](machines/world/map-tool-dispatch-en.md)

- SCHIRM.PAS:895 routes the German build through SABOTAGE and the English build through MAPTOOLS. The next event is a simulator reset between invocations.

### [Oil spill location and cleanup](machines/world/oil-spill-picking.md)

- Win16 forces AttemptIndex to 1000 on a qualifying sample. WIN32 breaks explicitly after the walk. Both apply the area effect at the final walk coordinate or the last sampled coordinate if the search fails.
- Cleanup scans actor slots up to the high-water mark for kinds 43, 44, and 45 and clears their primary tile state. The model abstracts terrain reads, random draws, and property value as inputs.

### [Overview map layers](machines/world/overview-layers.md)

- The layer selection event assumes a qualified menu release. The relief release assumes PressedControl = 4. A release outside the bounds changes no modeled state.
- Ownership, structures, and terrain have distinct relief and slope drawing routines. Coarse values, structure classes and tile ratings share their renderers across both styles. Saved window state can change the initialized fields.

### [Overview map window](machines/world/overview-window.md)

- Closing also plays sound 14 and deactivates main mode button 5. The model starts from fresh initialization and follows the menu close path. Layout resizing and saved window state are outside this lifecycle. HD builds additionally raise the game panel during activation.

### [Paid sabotage attempt](machines/world/sabotage-attempt.md)

- The debit remains on both random failure branches and when the queue is full. The detected penalty can affect the balance independently of this initial debit. Immediate and delayed effects depend on the kind.

### [Paid terrain editing](machines/world/cursor-terrain-edit.md)

- The simulator covers the English MAPTOOLS wrappers for the four defined facings. The paid MAP routines compute map changes, obstruction details, status and cost. The floating indicator uses the cursor cell before the facing offset.

### [River generation](machines/world/river-generation.md)

- GenerateRivers reruns this sequence for each requested attempt. Geometry and random selection stay inside the called routines.

### [Sabotage target selection](machines/world/sabotage-target-selection.md)

- For piranhas the simulator lets the user supply each table comparison and advance with the compare event. Each entry compares the same structure kind against a different allowed kind.
- The request kind is assumed to be from the supported 0–8 range. The retail code can read the cost table before dispatch.

### [Terrain generation](machines/world/terrain-generation.md)

- The simulator treats the terrain grid and random generation routines as opaque calls.

### [World and map](machines/world/world-overview.md)

- The states are atlas navigation through independent game call sites. They do not imply a fixed runtime ordering. The German overview activation is in DATEN.PAS:1743 and the German map tool call goes to SABOTAGE. In multiplayer the main-map click can queue the tool for the host. The REACH support unit is unlinked from the retail program.
