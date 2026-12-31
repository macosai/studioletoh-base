# Items and takes

Verified on REAPER 7.86 (2026-12-31).

List the media items in a project and inspect the active take of each one.

## Functions

| Function                                            | What it does                                                        |
| --------------------------------------------------- | ------------------------------------------------------------------- |
| `reaper.CountMediaItems(proj)`                      | Returns the number of media items in a project.                     |
| `reaper.GetMediaItem(proj, itemidx)`                | Returns the item at an index, starting at 0.                        |
| `reaper.CountTakes(item)`                           | Returns the number of takes on an item.                             |
| `reaper.GetActiveTake(item)`                        | Returns the active take, or `nil` for an empty item.                |
| `reaper.GetMediaItemTake(item, takeidx)`            | Returns the take at an index, starting at 0.                        |
| `reaper.GetMediaItemInfo_Value(item, parmname)`     | Reads item fields such as `D_POSITION` and `D_LENGTH`.              |
| `reaper.GetMediaItemTakeInfo_Value(take, parmname)` | Reads take fields such as `D_STARTOFFS`, `D_PLAYRATE`, and `D_VOL`. |
| `reaper.GetMediaItemTake_Source(take)`              | Returns the media source behind a take.                             |
| `reaper.GetMediaSourceType(source)`                 | Returns the source type name, such as `WAV` or `MIDI`.              |

Item and take indexes start at 0. `D_POSITION` and `D_LENGTH` are seconds. On a take, `D_STARTOFFS` is the source offset in seconds, `D_PLAYRATE` is the playback rate, and `D_VOL` is the take volume.

The media source holds the type. In-project MIDI sources have no file name, so read `GetMediaSourceType` instead of looking for a path.

## Pitfalls

- An empty item has no takes and `GetActiveTake` returns `nil`. Check it before reading take fields.
- Item and take indexes start at 0, so the first item sits at index 0.
- Item positions and lengths are seconds, not beats. Convert with `TimeMap2_timeToBeats` if you need beats.
- Read take info only after you know the take exists.

## Minimal example

```lua
-- examples/guide/items-and-takes.lua
-- Lists every media item with its position, length, take count, and source type.
local count = reaper.CountMediaItems(0)
if count == 0 then
  reaper.ShowConsoleMsg("This project has no media items.\n")
  return
end

for i = 0, count - 1 do
  local item = reaper.GetMediaItem(0, i)
  local take = reaper.GetActiveTake(item)
  local pos = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
  local len = reaper.GetMediaItemInfo_Value(item, "D_LENGTH")
  local takes = reaper.CountTakes(item)
  local source_type = "no take"
  if take then
    local source = reaper.GetMediaItemTake_Source(take)
    source_type = reaper.GetMediaSourceType(source)
  end
  reaper.ShowConsoleMsg(string.format("%d: %.2f s + %.2f s, takes: %d, active take: %s\n", i + 1, pos, len, takes, source_type))
end
```

## See also

Search for these names in `reascripthelp.html`: `CountMediaItems`, `GetMediaItem`, `CountTakes`, `GetActiveTake`, `GetMediaItemTake`, `GetMediaItemInfo_Value`, `GetMediaItemTakeInfo_Value`, `GetMediaItemTake_Source`, `GetMediaSourceType`.
