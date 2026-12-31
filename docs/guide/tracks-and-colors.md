# Tracks and colors

Verified on REAPER 7.86 (2026-12-31).

List tracks with their names and colors, and set a custom color on the selected track.

## Functions

| Function                                                                          | What it does                                             |
| --------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `reaper.CountTracks(proj)`                                                        | Returns the number of tracks in a project.               |
| `reaper.GetTrack(proj, trackidx)`                                                 | Returns the track at an index. Track indexes start at 0. |
| `reaper.GetSetMediaTrackInfo_String(track, parmname, stringNeedBig, setNewValue)` | Reads or writes string track fields such as `P_NAME`.    |
| `reaper.GetMediaTrackInfo_Value(track, parmname)`                                 | Reads numeric track fields.                              |
| `reaper.SetMediaTrackInfo_Value(track, parmname, newvalue)`                       | Writes numeric track fields, including `I_CUSTOMCOLOR`.  |
| `reaper.GetTrackColor(track)`                                                     | Returns the track color, or `0` when none is set.        |
| `reaper.ColorToNative(r, g, b)`                                                   | Packs red, green, and blue into a native color value.    |
| `reaper.ColorFromNative(color)`                                                   | Splits a native color value into red, green, and blue.   |

Pass `0` as `proj` to use the active project, and `0` as the track index to reach the first track.

`GetSetMediaTrackInfo_String` reads when the last argument is `false` and returns `retval, name`. Write with the new string and `true`.

`I_CUSTOMCOLOR` needs the high bit set, or REAPER stores the value without showing it: `reaper.ColorToNative(0x5B, 0x8D, 0xBE) + 0x1000000`. `GetTrackColor` returns `0` for a track with default color and `0x1000000` for a track set to black.

## Pitfalls

- Without `0x1000000` added to the color, `I_CUSTOMCOLOR` is saved but the track keeps its default color.
- Check `GetTrackColor` for `0` before calling `ColorFromNative`. With no custom color there is nothing to split.
- String getters return two values, `retval` and the string. Capture both.
- Color changes belong in an undo block with `Undo_BeginBlock()` and `Undo_EndBlock2(0, "Set track color", -1)`, and the arrange view needs `UpdateArrange()` to show them.

## Minimal example

```lua
-- examples/guide/tracks-and-colors.lua
-- Lists tracks with their names and colors, then colors the selected track.
local count = reaper.CountTracks(0)
reaper.ShowConsoleMsg(string.format("Tracks: %d\n", count))

for i = 0, count - 1 do
  local track = reaper.GetTrack(0, i)
  local _, name = reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "", false)
  if name == "" then
    name = "(unnamed)"
  end
  local color = reaper.GetTrackColor(track)
  local color_text = "no custom color"
  if color ~= 0 then
    local r, g, b = reaper.ColorFromNative(color)
    color_text = string.format("#%02X%02X%02X", r, g, b)
  end
  reaper.ShowConsoleMsg(string.format("%d: %s (%s)\n", i + 1, name, color_text))
end

local selected = reaper.GetSelectedTrack(0, 0)
if not selected then
  reaper.ShowConsoleMsg("Select a track to set its color.\n")
  return
end

reaper.Undo_BeginBlock()
reaper.SetMediaTrackInfo_Value(selected, "I_CUSTOMCOLOR", reaper.ColorToNative(0x5B, 0x8D, 0xBE) + 0x1000000)
reaper.UpdateArrange()
reaper.Undo_EndBlock2(0, "Set track color", -1)
reaper.ShowConsoleMsg("Set color #5B8DBE on the selected track.\n")
```

## See also

Search for these names in `reascripthelp.html`: `CountTracks`, `GetTrack`, `GetSetMediaTrackInfo_String`, `GetMediaTrackInfo_Value`, `SetMediaTrackInfo_Value`, `GetTrackColor`, `ColorToNative`, `ColorFromNative`.
