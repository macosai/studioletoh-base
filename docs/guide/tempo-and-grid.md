# Tempo and grid

Verified on REAPER 7.86 (2026-12-31).

Read the project tempo, the time signature at the cursor, and the cursor's beat position.

## Functions

| Function                                      | What it does                                                           |
| --------------------------------------------- | ---------------------------------------------------------------------- |
| `reaper.GetProjectTimeSignature2(proj)`       | Returns the project tempo in BPM and the time signature numerator.     |
| `reaper.TimeMap_GetTimeSigAtTime(proj, time)` | Returns the numerator, denominator, and tempo at a time in seconds.    |
| `reaper.Master_GetTempo()`                    | Returns the current master tempo in BPM. It takes no project argument. |
| `reaper.GetCursorPosition()`                  | Returns the edit cursor position in seconds.                           |
| `reaper.TimeMap2_timeToBeats(proj, tpos)`     | Converts seconds to beats and measures.                                |

`GetProjectTimeSignature2(0)` reads the project settings only. Its documentation notes that it ignores tempo envelopes, so it can differ from what plays at the cursor. `TimeMap_GetTimeSigAtTime(0, time)` takes a time in seconds and returns the effective numerator, denominator, and tempo at that point.

`Master_GetTempo()` has no project argument. It returns the tempo shown for the master track.

For BPM-to-millisecond math without REAPER, the pure-Lua `letoh.base.timing` module is documented in [docs/API.md](../API.md).

## Pitfalls

- `GetProjectTimeSignature2` ignores tempo envelopes. Use `TimeMap_GetTimeSigAtTime` when the answer has to match playback at a position.
- `TimeMap_GetTimeSigAtTime` returns three values: numerator, denominator, and tempo. Capture all three.
- The second value from `GetProjectTimeSignature2` is the numerator of the project time signature, not the BPM.
- Measure indexes from `TimeMap2_timeToBeats` start at 0.

## Minimal example

```lua
-- examples/guide/tempo-and-grid.lua
-- Reads the project tempo, the time signature at the cursor, and the beat position.
local bpm, bpi = reaper.GetProjectTimeSignature2(0)
local cursor = reaper.GetCursorPosition()
local num, denom, tempo = reaper.TimeMap_GetTimeSigAtTime(0, cursor)
local beats, measures, cml, fullbeats = reaper.TimeMap2_timeToBeats(0, cursor)
local master = reaper.Master_GetTempo()

reaper.ShowConsoleMsg(string.format("project settings: %.2f BPM, %d beats per measure\n", bpm, bpi))
reaper.ShowConsoleMsg(string.format("at cursor (%.3f s): %d/%d, %.2f BPM\n", cursor, num, denom, tempo))
reaper.ShowConsoleMsg(string.format("cursor: measure %d, beat %.3f (full beat %.3f)\n", measures, beats, fullbeats))
reaper.ShowConsoleMsg(string.format("master tempo: %.2f BPM\n", master))
```

## See also

Search for these names in `reascripthelp.html`: `GetProjectTimeSignature2`, `TimeMap_GetTimeSigAtTime`, `Master_GetTempo`, `GetCursorPosition`, `TimeMap2_timeToBeats`.
