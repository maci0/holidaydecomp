# Local reference input

Supply your own original executables here. Git ignores original executables and media. See `status.json` for the reference hashes and comparisons.

| File | Edition |
| --- | --- |
| `holiday.exe` | German, 1996 |
| `holiday_en.exe` | English, September 1997 |
| `holiday_erw.exe` | German *Erweiterte Version*, October 1997 |
| `holiday_jp.exe` | English game of the Japanese disc, August 1997 |

`make generate` derives local analysis-only data units from `holiday.exe` and compiles the tracked asset-free form model into local resources. The build does not need it. Raw reference extraction stays in ignored build output; reconstructed code and readable form layouts are tracked.
