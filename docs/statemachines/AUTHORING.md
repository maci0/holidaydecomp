# State machine atlas

## Simulator

The hosted simulator opens in the [original game](https://maci0.github.io/holidaydecomp/).
Switch to the [HD / network mod](https://maci0.github.io/holidaydecomp/?edition=mod)
for the shared game and mod additions. Tracked Markdown and SVG diagrams cover
both editions. Machine pages link to each available simulator version.

With Bun and Python 3 installed, run `make atlas-serve` from the repository
root and open <http://127.0.0.1:8000/>. Set `ATLAS_PORT` to use another port.
Open a slice, follow a state into its child machine, and set inputs or fire
events to step through the model. The transition details show source citations
and any calls the model records.

The graph shows the machines and every Pascal procedure behind them. It reads
the calls from the source of each edition: the two retail builds for the
original game, the HD build and its German variant for the mod. A procedure
set as a handler counts as called. Calls through a variable appear only if its
name has one declared type in the unit. Double-click a procedure for its
source. **Machines only** hides the procedures.

`make atlas` regenerates the atlas Markdown and SVGs and builds the static site
in `tools/fsm-atlas/dist`. `make atlas-check` runs the tests, type checker and
atlas validation.

## Machine definitions

Each machine is a JSON file at `data/<slice>/<id>.json`. Use a globally
unique kebab-case ID matching the filename. `holiday-island` is the level 0
root with a null parent. Its level 1 children are `<slice>-overview` for
`app`, `ui`, `economy`, `storage`, `media`, `network`, `objects` and
`world`. Levels 2 through 4 model features, components and individual flags
or counters. Set `parent` to the enclosing machine and `subsystem` to the
slice. Use a state's optional `machine` field to link to a child.

| Field | What to record |
| --- | --- |
| `title`, `summary` | The game behavior modeled and when it advances |
| `kind` | `fsm` for persistent state, `sequence` for phases, `dispatcher` for routing, `lifecycle` for resource ownership, `protocol` for exchanges or `flags` for independent toggles |
| `sources` | Pascal routine and file with `basis: "source"` |
| `variables` | Name, role (`input`, `internal`, `output`), type (`int`, `bool`), integer `init`, optional bounds and value labels, and a `doc` explaining the meaning and units |
| `events` | ID, label and `doc` explaining the stimulus |
| `initial`, `states` | Initial state ID and state definitions with ID, label, game-facing `doc`, and optional `kind`, `entry` or child `machine` |
| `transitions` | `from`, `to`, `doc`, `src` and optional `event`, `guard`, `actions`, `calls` or `returns` |
| `notes` | Model boundaries, edition differences or open questions |

Base the model on `src/main/*.PAS` and `src/main/HOLIDAY.DPR`. Cite each
transition at the relevant line using the exact source basename, for example
`UNIT.PAS:123` or `HOLIDAY.DPR:123`. Validation rejects a line that no build
compiles, and one outside the routines in the machine's `sources`, those of
machines its states link to, routines that call one of these and unit
initialization. Recheck citations after moving Pascal code. Describe what happens in the game in each state and transition's
`doc`.

The JSON files define the full models. The `retail-*.ts` modules under
`tools/fsm-atlas/src/` derive the original game models by adjusting machines
that differ by edition and excluding mod-only machines. The entire network
slice belongs to the mod. When editing an edition-specific state or transition,
check its original game projection too.

## Simulation semantics

The simulator takes the first transition in file order whose event matches
and whose guard is true. It runs its actions and then the destination state's
entry actions. It follows enabled eventless transitions up to a limit of 64.
Choice states use eventless exits. A wildcard `from` matches any non-final
state. A wildcard `to` paired with a wildcard `from` keeps the current state.

Use the simulator's C-style integer expressions in guards and actions. It
supports 32-bit signed arithmetic, comparisons, bitwise and Boolean operators,
the ternary operator, and `min`, `max` and `abs`. Actions assign or update
declared variables. Represent external conditions with input variables or
events. Calls appear in transition details as annotations.

## Source file coverage

Keep one row per scoped Pascal source file in `coverage/<slice>.json`.
A row names the file and a verdict. Use `machine` for a primary source and
`part-of` for a contributor, with the machine ID in `machine`. Use `lookup`
for pure value mappings or `stateless` for code without persistent state or
dispatch, with a rationale in `reason`. Coverage measures the share of scoped
source files classified in the ledger.

From `tools/fsm-atlas`, run `bun run scan` to find likely stateful files and
`bun run validate <slice>` to check a slice. After committing Pascal changes,
`bun run refs` remaps citations in the definitions and the `retail-*.ts`
modules from `refs-rev.txt` to `HEAD` and flags edited lines for manual review.
Run it before changing `refs-rev.txt`; a merge must not advance that file alone. Rebuild the atlas after reviewing those references.
