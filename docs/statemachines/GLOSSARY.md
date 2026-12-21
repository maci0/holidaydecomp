# Glossary

Generated from [`glossary.json`](glossary.json). Do not edit.

Terms used in the game and its source.

| Term | Meaning |
| --- | --- |
| Accounting tick | A scheduled call that processes a phase of game accounting or advances placement countdowns when the day changes. |
| Action | An assignment that runs when the transition is taken or a state is entered. |
| Active company | The company whose finances and construction choices are shown in the local interface. |
| Actor | A company taking actions such as building or paying costs, or a moving simulation object in animation and event code. |
| Choice state | A decision point that takes the first eligible outgoing transition immediately. |
| Conditional compilation | A Pascal directive such as IFDEF that selects code for an edition or build, such as ENGLISH or MULTIPLAYER. |
| Dispatcher | Code that selects which handler to run based on a mode, event or phase. |
| Event | A stimulus such as a click, timer tick or incoming message that the model can respond to. |
| Form | A Delphi window or dialog with controls and event handlers. |
| Guard | A condition that must be true before a transition can be taken. |
| Input | A value the model reads, such as a setting or the result of a routine it calls. |
| Internal value | A value the model keeps between steps, such as a counter or the phase of a routine. |
| LAN guest | The player connected to the host in the experimental Win32 HD build. |
| LAN host | The machine that runs the multiplayer simulation in the experimental Win32 HD build. |
| Native evidence | A reference to the shipped program’s machine code or data. |
| Output | A value the model writes for the surrounding code to use. |
| Packed record | A Pascal record with fields laid out without alignment padding, used for fixed-format data and storage views. |
| Source evidence | A reference to reconstructed Pascal source. A line on a transition points to the relevant statement. |
| State | A named situation in a diagram. A transition describes when the model leaves it. |
| Tile | One cell of the island map. A building’s footprint can cover several tiles. |
| Unit | A Pascal source module. In this project, .PAS files define units and HOLIDAY.DPR defines the program. |
| Viewport | The visible portion of the island map in the main window. |
