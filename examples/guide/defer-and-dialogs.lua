-- examples/guide/defer-and-dialogs.lua
-- Prints three ticks 0.25 seconds apart with reaper.defer.
local ticks_left = 3
local last = reaper.time_precise()

local function loop()
  local now = reaper.time_precise()
  if now - last >= 0.25 then
    reaper.ShowConsoleMsg(string.format("tick %d\n", 4 - ticks_left))
    last = now
    ticks_left = ticks_left - 1
  end
  if ticks_left > 0 then
    reaper.defer(loop)
  else
    reaper.ShowConsoleMsg("done\n")
  end
end

reaper.ShowConsoleMsg("counting 3 ticks...\n")
reaper.defer(loop)
