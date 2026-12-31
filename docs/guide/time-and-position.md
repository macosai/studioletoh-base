# Time and position

Verified on REAPER 7.86 (2026-12-31).

Read an item position and convert it between seconds, beats, and time strings.

## Functions

| Function                                              | What it does                                                                                                     |
| ----------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `reaper.GetMediaItemInfo_Value(item, parmname)`       | Reads item fields such as `D_POSITION` and `D_LENGTH`, both in seconds.                                          |
| `reaper.TimeMap2_timeToBeats(proj, tpos)`             | Converts seconds to beats, measures, and time signature values.                                                  |
| `reaper.TimeMap2_beatsToTime(proj, tpos, measuresIn)` | Converts beats back to seconds.                                                                                  |
| `reaper.format_timestr_pos(tpos, buf, modeoverride)`  | Formats a time as a string. Mode `-1` uses the project default, `2` gives measures.beats, and `3` gives seconds. |
| `reaper.GetProjectTimeOffset(proj, rndframe)`         | Returns the project start time offset in seconds.                                                                |

REAPER keeps positions in three forms: seconds, beats (quarter notes), and formatted time strings. Item `D_POSITION` and `D_LENGTH` are always seconds, whatever the ruler shows.

`TimeMap2_timeToBeats(0, t)` returns five values: beats since the start of the measure, the measure index starting at 0, the measure length in beats, the full beat count since the project start, and the time signature denominator. `TimeMap2_beatsToTime(0, fullbeats)` converts the full beat count back to seconds.

`format_timestr_pos(position, "", -1)` follows the project time format setting. Pass `3` when the string has to be in seconds regardless of that setting.

## Pitfalls

- Items have no beat field. Read `D_POSITION` in seconds and convert it with `TimeMap2_timeToBeats` when you need beats.
- `fullbeats` is the fourth return value, so assign at least four values to reach it. Keeping only the first leaves `fullbeats` as `nil`.
- Measure indexes from `TimeMap2_timeToBeats` start at 0, while the ruler shows measures starting at 1.
- Mode `-1` changes with the project time format setting, so its output differs between projects.

## Minimal example

```lua
-- examples/guide/time-and-position.lua
-- Converts an item position between seconds, beats, and time strings.
local item = reaper.GetSelectedMediaItem(0, 0) or reaper.GetMediaItem(0, 0)
if not item then
  reaper.ShowConsoleMsg("Add a media item first.\n")
  return
end

local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
local beats, measures, cml, fullbeats, cdenom = reaper.TimeMap2_timeToBeats(0, position)
local back = reaper.TimeMap2_beatsToTime(0, fullbeats)

reaper.ShowConsoleMsg(string.format("position: %.3f s\n", position))
reaper.ShowConsoleMsg(string.format("time to beats: %.3f (measure %d, time sig %d/%d)\n", beats, measures, cml, cdenom))
reaper.ShowConsoleMsg(string.format("full beats: %.3f\n", fullbeats))
reaper.ShowConsoleMsg(string.format("beats to time: %.3f s\n", back))
reaper.ShowConsoleMsg(string.format("format (project): %s\n", reaper.format_timestr_pos(position, "", -1)))
reaper.ShowConsoleMsg(string.format("format (seconds): %s\n", reaper.format_timestr_pos(position, "", 3)))
```

## See also

Search for these names in `reascripthelp.html`: `GetMediaItemInfo_Value`, `TimeMap2_timeToBeats`, `TimeMap2_beatsToTime`, `format_timestr_pos`, `GetProjectTimeOffset`.
