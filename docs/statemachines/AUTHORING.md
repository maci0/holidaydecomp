# State machine atlas

## Simulator

Hosted simulator: [original game](https://maci0.github.io/holidaydecomp/) and [HD / network mod](https://maci0.github.io/holidaydecomp/?edition=mod). Tracked Markdown/SVGs cover both editions and link to each available simulator version.

Local preview (requires Bun and Python 3): run `make atlas-serve` (override port with `ATLAS_PORT`) and open <http://127.0.0.1:8000/>. Browse slices, enter child machines, set inputs, fire events and inspect transition citations/calls.

The graph shows machines and backing Pascal procedures using edition-specific source calls (both retail builds for original; HD and German HD for mod). Assigned handlers count as called; calls through a variable appear only if its name has a single declared type in the unit. Double-click a procedure to view source; **Machines only** hides procedures.

`make atlas` regenerates Markdown/SVGs and builds `tools/fsm-atlas/dist`. `make atlas-check` runs tests, typecheck and validation.

## Machine definitions

Store each machine at `data/<slice>/<id>.json` with a globally unique kebab-case ID matching the filename. Hierarchy: level 0 `holiday-island` (`parent: null`) → level 1 `<slice>-overview` (`app`, `ui`, `economy`, `storage`, `media`, `network`, `objects`, `world`) → levels 2–4 (features, components, flags/counters). Set `parent`, `subsystem`, and optional state `machine` child links.

| Field | What to record |
| --- | --- |
| `title`, `summary` | Modeled game behavior and when it advances |
| `kind` | `fsm` (persistent state), `sequence` (phases), `dispatcher` (routing), `lifecycle` (resource ownership), `protocol` (exchanges), or `flags` (independent toggles) |
| `sources` | Pascal routine and file with `basis: "source"` |
| `variables` | Name, role (`input`, `internal`, `output`), type (`int`, `bool`), integer `init`, optional bounds/value labels, and `doc` (meaning/units) |
| `events` | ID, label and `doc` (stimulus) |
| `initial`, `states` | Initial ID and state list: ID, label, game-facing `doc`, optional `kind`, `entry` or child `machine` |
| `transitions` | `from`, `to`, `doc`, `src` and optional `event`, `guard`, `actions`, `calls` or `returns` |
| `notes` | Model boundaries, edition differences or open questions |

Base models on `src/main/*.PAS` and `src/main/HOLIDAY.DPR`, citing transitions by exact basename (`UNIT.PAS:123` or `HOLIDAY.DPR:123`). Validation rejects lines compiled by no build, or outside the machine's `sources`, linked child machines' sources, callers of either, or unit initialization. Recheck citations after moving Pascal code; write game-facing `doc` for every state and transition.

JSON holds full models; `tools/fsm-atlas/src/retail-*.ts` projects original-game models by adjusting edition-specific machines and excluding mod-only ones (including all of `network`). Check the original projection when editing edition-specific states/transitions.

## Simulation semantics

Takes the first file-order transition matching the event with a true guard, runs its actions then destination `entry` actions, and follows enabled eventless transitions up to 64 steps (choice states use eventless exits). Wildcard `from` matches any non-final state; wildcard `from` + `to` stays in the current state.

Guards/actions use C-style 32-bit signed integer expressions (arithmetic, comparisons, bitwise/Boolean ops, ternary, `min`, `max`, `abs`). Actions update declared variables; represent external conditions with inputs/events. Calls display as annotations.

## Source file coverage

List every scoped Pascal file once in `coverage/<slice>.json` with verdict `machine` (primary) or `part-of` (contributor, with `machine` ID), or `lookup` (pure mapping) / `stateless` (no persistent state/dispatch, with `reason`).

In `tools/fsm-atlas`, `bun run scan` finds likely stateful files and `bun run validate <slice>` checks a slice. After committing Pascal edits, `bun run refs` remaps citations in definitions and `retail-*.ts` from `refs-rev.txt` to `HEAD` and flags edited lines for review; run it before advancing `refs-rev.txt` (never advance `refs-rev.txt` alone in a merge), then rebuild the atlas.
