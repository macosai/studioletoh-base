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
