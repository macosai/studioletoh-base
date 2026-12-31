# Deferred scripts and dialogs

Verified on REAPER 7.86 (2026-12-31).

Run a callback on REAPER's loop for a few ticks, and collect input with a dialog.

## Functions

| Function                                                             | What it does                                                   |
| -------------------------------------------------------------------- | -------------------------------------------------------------- |
| `reaper.defer(fn)`                                                   | Schedules `fn` to run on a later loop pass.                    |
| `reaper.time_precise()`                                              | Returns a high-resolution time in seconds for interval checks. |
| `reaper.GetUserInputs(title, num_inputs, captions_csv, retvals_csv)` | Shows a text input dialog and returns `retval, values_csv`.    |
| `reaper.ShowMessageBox(text, title, type)`                           | Shows a message box and returns the button number.             |

`reaper.defer(fn)` queues `fn` for REAPER's main loop. The script keeps running only while `fn` calls `reaper.defer` again; return without calling it and the script ends. Each callback runs on the same script instance, so locals such as `ticks_left` keep their values between calls.

`time_precise()` returns seconds, so subtracting two calls measures the time between callbacks. A deferred script does not create an undo point when it ends; if it changes the project, call `Undo_BeginBlock()` and `Undo_EndBlock2` as usual.

`GetUserInputs` takes a title, a field count, comma-separated captions, and comma-separated defaults. It returns `retval, values_csv`: `retval` is `false` when the user cancels, and the values come back as one comma-separated string.

```
local ok, values_csv = reaper.GetUserInputs("Rename track", 1, "Name", "Track 1")
if ok then
  reaper.ShowConsoleMsg("New name: " .. values_csv .. "\n")
end
```

A message box reports a result or an error:

```
reaper.ShowMessageBox("Done.", "Studio LETOH Base guide", 0)
```

`ShowMessageBox` returns an integer for the button the user pressed. `reaper.MB` is the older name for the same function.

## Pitfalls

- A callback that does not call `reaper.defer` again ends the script. Schedule the next pass on every path that has more work.
- An error inside a deferred callback stops the script, and the error text appears in the console.
- Keep each callback short. A callback that waits or loops holds up REAPER's main loop.
- `GetUserInputs` returns values as one comma-separated string and returns `false` when the user cancels. Check `retval` before parsing.
- Dialogs are modal and block the script until the user closes them. Keep them out of unattended runs and automated checks.

## Minimal example

```lua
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
```

## See also

Search for `time_precise`, `GetUserInputs`, and `ShowMessageBox` in `reascripthelp.html`. The Lua built-in `defer` is listed under the anchor `#lua_defer`.
