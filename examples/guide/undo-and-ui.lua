-- examples/guide/undo-and-ui.lua
-- Renames the selected tracks inside one undo block.
local count = reaper.CountSelectedTracks(0)
if count == 0 then
  reaper.ShowConsoleMsg("Select one or more tracks first.\n")
  return
end

reaper.Undo_BeginBlock()
reaper.PreventUIRefresh(1)

for i = 0, count - 1 do
  local track = reaper.GetSelectedTrack(0, i)
  local _, name = reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "", false)
  reaper.GetSetMediaTrackInfo_String(track, "P_NAME", name .. " (renamed)", true)
end

reaper.PreventUIRefresh(-1)
reaper.UpdateArrange()
reaper.Undo_EndBlock2(0, "Rename selected tracks", -1)

reaper.ShowConsoleMsg("Renamed " .. count .. " track(s). Undo with Ctrl+Z.\n")
