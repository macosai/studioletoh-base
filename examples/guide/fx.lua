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
