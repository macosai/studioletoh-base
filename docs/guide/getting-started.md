# Getting started

Verified on REAPER 7.86 (2026-12-31).

Run a ReaScript and find the function you need in the official API documentation.

## Functions

| Function                      | What it does                                                                          |
| ----------------------------- | ------------------------------------------------------------------------------------- |
| `reaper.get_action_context()` | Returns information about how the script was started, including the script file name. |
| `reaper.ShowConsoleMsg(text)` | Writes text to the ReaScript console. End with `\n` for a new line.                   |
| `reaper.ClearConsole()`       | Clears the console before printing.                                                   |
| `reaper.Master_GetTempo()`    | Returns the current project tempo in BPM.                                             |

## Loading and running a script

1. Open Actions → Show action list.
2. Click New action → Load ReaScript and pick the `.lua` file.
3. Select the script and click Run.

Output appears in the ReaScript console. `reaper.ShowConsoleMsg` writes text as it is, so pass `"\n"` to end a line and `""` to clear the console.

## Reading reascripthelp.html

REAPER generates its API reference as an HTML file. Run the action `ReaScript: Open ReaScript documentation (html)...` to open it. The page starts in the Lua view; the links at the top switch between all, C/C++, EEL2, Lua, and Python.

Search with the browser's find function using the function name. API functions use anchors such as `#Master_GetTempo`, and Lua built-ins use `#lua_defer`. Extensions installed in REAPER add their own entries to the same file, so this guide cites native `reaper.*` functions only.

A Lua line in the documentation puts return values to the left of `=`:

- Values on the left of `=` are return values. Several names mean several return values; for example, `TrackFX_GetParam` returns the value, the minimum, and the maximum.
- String results come back as return values. Many getters return `retval, buf` without taking a buffer argument; others, such as `format_timestr_pos(tpos, buf, modeoverride)`, take one. Check the Lua line for each function.
- `optional` arguments can be left out.
- `ReaProject proj` takes `0` for the active project.

## Pitfalls

- `reaper.*` functions exist only inside REAPER. Running a script with plain `lua` fails on the first `reaper` call.
- `ShowConsoleMsg` does not add a newline for you. Pass `"\n"` at the end of each line.
- `get_action_context()` returns several values. Assign each value you need in order instead of keeping only the first one.
- A Lua error stops the script and prints the error in the console.

## Minimal example

```lua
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
```

## See also

Search for these names in `reascripthelp.html`: `get_action_context`, `ShowConsoleMsg`, `ClearConsole`, `Master_GetTempo`.
