# Undo and UI refresh

Verified on REAPER 7.86 (2026-12-31).

Make a script edit undoable and keep the arrange view from redrawing on every step.

## Functions

| Function                                               | What it does                                                                    |
| ------------------------------------------------------ | ------------------------------------------------------------------------------- |
| `reaper.Undo_BeginBlock()`                             | Opens an undo block.                                                            |
| `reaper.Undo_EndBlock(description, extraflags)`        | Closes the block in the active project.                                         |
| `reaper.Undo_EndBlock2(proj, description, extraflags)` | Closes the block in a given project; pass `0` for the active project.           |
| `reaper.PreventUIRefresh(count)`                       | Adds `count` to the UI refresh lock. `1` pauses redraws and `-1` releases them. |
| `reaper.UpdateArrange()`                               | Redraws the arrange view.                                                       |
| `reaper.UpdateTimeline()`                              | Redraws the arrange view and the ruler.                                         |

`Undo_EndBlock2(0, "Rename selected tracks", -1)` names the step in the Undo History. Pass `-1` for `extraflags`.

`PreventUIRefresh` counts locks instead of switching redraws off. Call it with `1` before a batch of edits, then with `-1` once to release the lock, and redraw after it is released.

## Pitfalls

- Return before `Undo_BeginBlock()` when there is nothing to change. A block with no edits adds an empty step to the Undo History.
- `PreventUIRefresh(1)` needs a matching `PreventUIRefresh(-1)`. The documentation warns that an unbalanced count causes major problems.
- Call `UpdateArrange()` after `PreventUIRefresh(-1)`, not while redraws are still paused.
- The description passed to `Undo_EndBlock2` is what the user sees in the Undo History, so describe the edit rather than the script.

## Minimal example

```lua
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
```

## See also

Search for these names in `reascripthelp.html`: `Undo_BeginBlock`, `Undo_EndBlock`, `Undo_EndBlock2`, `PreventUIRefresh`, `UpdateArrange`, `UpdateTimeline`.
