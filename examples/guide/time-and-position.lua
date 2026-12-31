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
