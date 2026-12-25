# Working game model

Research subsystem model; full game behavior remains unverified. See [source roles](units.md) and [source/byte findings](findings.md).

## Subsystems

| Area | Working source anchors | What remains incomplete |
| --- | --- | --- |
| Startup, forms and media | STATEIO, BACKGROU, DUMMY, HOLIDAY.DPR | Runtime validation ([runtime scope](build.md#runtime-scope)); missing external media |
| UI and menus | BAUMENU, DATWIN, KOMPASS, HIGHSCOR, START, OPTION, GELD, UBERMENU | Callbacks, private fields and runtime state |
| Rendering and display | GFX, DARSTELL | Complete drawing paths and near/far dispatch receiver types |
| Map and placement | MAP, UEBERMAP, BAUEN | Global ownership, placement rules and full scroll/selection behavior |
| Object and animation steps | ANIM, OBJEKT, EREIGN | Full state transitions and record-variant semantics |
| Finance and auctions | ABRECHNE, AUKTION | Complete accounting and auction control flow |
| Save/load and audio | DATEN, MONITOR, SOUND | File contracts, numeric state and runtime multimedia behavior |

## Historical object model

Earlier research noted a 40-byte placed-object record via DGROUP `0x6FD6`, a 188-byte definition family at `0x6FDA`, and map refs `0x551C`/`0x5520`; reference-tied observations, not complete named classes or an original schema.

The archived object-model notebook ([research history](research-history.md)) relates field accesses and allocation sizes; recheck native extent, record views and ownership before extending, and do not assume fields used by one object kind apply to all kinds.

## Data and assets

`.DAT`/bitmap/audio/movie names and record strides help locate readers/writers without proving parsers or original unit names. The sibling [openholiday project](https://github.com/maci0/openholiday) (Python/web) is a cross-check, not binary proof.

Layouts alone do not reproduce visuals: runtime-loaded images and text stay outside [forms](forms.md).
