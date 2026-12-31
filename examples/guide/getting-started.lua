-- examples/guide/getting-started.lua
-- Prints the script path and the project tempo to the ReaScript console.
local _, script_path = reaper.get_action_context()
local label = script_path
if label == nil or label == "" then
  label = "(no script path)"
end

reaper.ClearConsole()
reaper.ShowConsoleMsg("Script: " .. label .. "\n")
reaper.ShowConsoleMsg(string.format("Project tempo: %.2f BPM\n", reaper.Master_GetTempo()))
