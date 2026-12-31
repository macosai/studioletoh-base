# MIDI

Verified on REAPER 7.86 (2026-12-31).

List the notes in the active MIDI take and read their positions and values.

## Functions

| Function                                                                                                                | What it does                                             |
| ----------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `reaper.TakeIsMIDI(take)`                                                                                               | Returns true when the take is a MIDI take.               |
| `reaper.MIDI_CountEvts(take)`                                                                                           | Returns `retval, notecnt, ccevtcnt, textsyxevtcnt`.      |
| `reaper.MIDI_GetNote(take, noteidx)`                                                                                    | Returns eight values for one note.                       |
| `reaper.MIDI_SetNote(take, noteidx, selectedIn, mutedIn, startppqposIn, endppqposIn, chanIn, pitchIn, velIn, noSortIn)` | Changes one note. Pass `nil` to leave a field unchanged. |
| `reaper.MIDI_InsertNote(take, selected, muted, startppqpos, endppqpos, chan, pitch, vel, noSortIn)`                     | Inserts one note.                                        |
| `reaper.MIDI_Sort(take)`                                                                                                | Sorts the events in the take.                            |
| `reaper.MIDI_GetPPQPosFromProjTime(take, projtime)`                                                                     | Converts a project time in seconds to PPQ.               |
| `reaper.MIDI_GetProjTimeFromPPQPos(take, ppqpos)`                                                                       | Converts a take PPQ position to project time in seconds. |

Note positions are PPQ offsets inside the take, not seconds in the project. `MIDI_GetPPQPosFromProjTime` converts a time in seconds to PPQ and `MIDI_GetProjTimeFromPPQPos` converts back. MIDI channels run from 0 to 15, so channel 0 is the first channel.

`MIDI_GetNote` returns eight values: `retval, selected, muted, startppqpos, endppqpos, chan, pitch, vel`. Check `retval` before using the rest.

To change several notes, pass `noSort = true` on each call and sort once at the end:

```
reaper.Undo_BeginBlock()
for i = 0, notecnt - 1 do
  local got, _, _, _, _, _, pitch = reaper.MIDI_GetNote(take, i)
  if got then
    reaper.MIDI_SetNote(take, i, nil, nil, nil, nil, nil, pitch + 1, nil, true)
  end
end
reaper.MIDI_Sort(take)
reaper.Undo_EndBlock2(0, "Transpose MIDI notes", -1)
```

## Pitfalls

- `MIDI_CountEvts` returns `0` as its first value on a valid MIDI take with no events. Do not use that value to check the take type; call `TakeIsMIDI` instead.
- `MIDI_GetNote` returns eight values. Capture them in order and check `retval` first.
- Pass `noSort = true` while editing several notes, then call `MIDI_Sort(take)` once when the loop ends.
- Note positions are PPQ relative to the take. Convert seconds with `MIDI_GetPPQPosFromProjTime`.
- Wrap MIDI edits in `Undo_BeginBlock()` and `Undo_EndBlock2`, as the snippet above does.

## Minimal example

```lua
-- examples/guide/midi.lua
-- Lists the notes in the active MIDI take.
local item = reaper.GetSelectedMediaItem(0, 0) or reaper.GetMediaItem(0, 0)
if not item then
  reaper.ShowConsoleMsg("Select a MIDI item first.\n")
  return
end

local take = reaper.GetActiveTake(item)
if not take or not reaper.TakeIsMIDI(take) then
  reaper.ShowConsoleMsg("The active take is not a MIDI take.\n")
  return
end

local _, notecnt, ccevtcnt, textsyxevtcnt = reaper.MIDI_CountEvts(take)
reaper.ShowConsoleMsg(string.format("notes: %d, CC: %d, text/sysex: %d\n", notecnt, ccevtcnt, textsyxevtcnt))

for i = 0, notecnt - 1 do
  local got, selected, muted, startppq, endppq, chan, pitch, vel = reaper.MIDI_GetNote(take, i)
  if got then
    reaper.ShowConsoleMsg(string.format("note %d: pitch %d, chan %d, vel %d, %.1f..%.1f ppq\n", i + 1, pitch, chan, vel, startppq, endppq))
  end
end
```

## See also

Search for these names in `reascripthelp.html`: `TakeIsMIDI`, `MIDI_CountEvts`, `MIDI_GetNote`, `MIDI_SetNote`, `MIDI_InsertNote`, `MIDI_Sort`, `MIDI_GetPPQPosFromProjTime`, `MIDI_GetProjTimeFromPPQPos`.
