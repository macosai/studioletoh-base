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
