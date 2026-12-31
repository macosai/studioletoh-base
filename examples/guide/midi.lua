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
