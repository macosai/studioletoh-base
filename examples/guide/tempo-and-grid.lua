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
