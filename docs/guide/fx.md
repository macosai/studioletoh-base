# FX

Verified on REAPER 7.86 (2026-12-31).

List the FX on the selected track and read the first parameters of the first FX.

## Functions

| Function                                                   | What it does                                                    |
| ---------------------------------------------------------- | --------------------------------------------------------------- |
| `reaper.TrackFX_GetCount(track)`                           | Returns the number of FX in the track FX chain.                 |
| `reaper.TrackFX_GetFXName(track, fx)`                      | Returns `retval, name` for the FX at an index.                  |
| `reaper.TrackFX_GetNumParams(track, fx)`                   | Returns the number of parameters on an FX.                      |
| `reaper.TrackFX_GetParam(track, fx, param)`                | Returns the value, minimum, and maximum on the plug-in's scale. |
| `reaper.TrackFX_GetParamNormalized(track, fx, param)`      | Returns the value from 0 to 1.                                  |
| `reaper.TrackFX_SetParam(track, fx, param, val)`           | Sets the value on the plug-in's scale.                          |
| `reaper.TrackFX_SetParamNormalized(track, fx, param, val)` | Sets the value from 0 to 1.                                     |
| `reaper.TrackFX_GetParamName(track, fx, param)`            | Returns `retval, name` for a parameter.                         |
| `reaper.TrackFX_GetFormattedParamValue(track, fx, param)`  | Returns `retval, value` as the text shown in REAPER.            |

FX and parameter indexes start at 0, so FX 0 is the first FX in the chain and parameter 0 is the first slider. `TrackFX_GetParam` returns three values: the current value, the minimum, and the maximum, all on the plug-in's own scale. Normalized values always run from 0 to 1.

`TrackFX_GetFXName`, `TrackFX_GetParamName`, and `TrackFX_GetFormattedParamValue` return `retval` and the string as two values, with no buffer argument. Read the second return value.

Set a parameter inside an undo block so a single Ctrl+Z undoes the change:

```
reaper.Undo_BeginBlock()
reaper.TrackFX_SetParamNormalized(track, 0, 0, 0.5)
reaper.Undo_EndBlock2(0, "Set FX parameter", -1)
```

## Pitfalls

- FX index 0 is the first FX in the chain.
- `TrackFX_GetParam` returns three values. Keep the value, minimum, and maximum in that order.
- `TrackFX_SetParam` takes a value on the plug-in's scale. Use `TrackFX_SetParamNormalized` for a 0 to 1 value.
- A parameter change outside `Undo_BeginBlock()` and `Undo_EndBlock2` cannot be undone in one step.

## Minimal example

```lua
-- examples/guide/fx.lua
-- Lists the FX on the selected track and the first few parameters of the first FX.
local track = reaper.GetSelectedTrack(0, 0)
if not track then
  reaper.ShowConsoleMsg("Select a track first.\n")
  return
end

local fx_count = reaper.TrackFX_GetCount(track)
if fx_count == 0 then
  reaper.ShowConsoleMsg("The selected track has no FX.\n")
  return
end

for fx = 0, fx_count - 1 do
  local _, fx_name = reaper.TrackFX_GetFXName(track, fx)
  reaper.ShowConsoleMsg(string.format("FX %d: %s\n", fx + 1, fx_name))
end

local param_count = reaper.TrackFX_GetNumParams(track, 0)
for p = 0, math.min(4, param_count - 1) do
  local value, minval, maxval = reaper.TrackFX_GetParam(track, 0, p)
  local _, param_name = reaper.TrackFX_GetParamName(track, 0, p)
  local _, formatted = reaper.TrackFX_GetFormattedParamValue(track, 0, p)
  reaper.ShowConsoleMsg(string.format("param %d: %s = %.3f (%.3f..%.3f), formatted: %s\n", p, param_name, value, minval, maxval, formatted))
end
```

## See also

Search for these names in `reascripthelp.html`: `TrackFX_GetCount`, `TrackFX_GetFXName`, `TrackFX_GetNumParams`, `TrackFX_GetParam`, `TrackFX_GetParamNormalized`, `TrackFX_SetParam`, `TrackFX_SetParamNormalized`, `TrackFX_GetFormattedParamValue`, `TrackFX_GetParamName`.
