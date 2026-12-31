-- test_guide_snippets.lua -- guide pages must embed their example file verbatim
-- Pure Lua. No reaper.* dependency.

local info = debug.getinfo(1, "S")
local script_path = info.source:match("^@?(.*)$")
local tests_dir = script_path:match("^(.*)[/\\][^/\\]*$") or "."
local root = tests_dir:match("^(.*)[/\\][^/\\]*$") or "."

local names = {
  "getting-started",
  "undo-and-ui",
  "time-and-position",
  "tracks-and-colors",
  "items-and-takes",
  "tempo-and-grid",
  "fx",
  "midi",
  "defer-and-dialogs",
}

local function read_file(path)
  local f, err = io.open(path, "rb")
  if not f then
    return nil, err
  end
  local data = f:read("*a")
  f:close()
  return data
end

local function normalize(text)
  text = text:gsub("\r\n", "\n"):gsub("\r", "\n")
  text = text:gsub("\n+$", "")
  return text
end

local function lua_blocks(markdown)
  local blocks = {}
  local current = nil
  for line in (normalize(markdown) .. "\n"):gmatch("(.-)\n") do
    if current == nil then
      if line == "```lua" then
        current = {}
      end
    elseif line == "```" then
      table.insert(blocks, table.concat(current, "\n"))
      current = nil
    else
      table.insert(current, line)
    end
  end
  return blocks
end

return function(t)
  for _, name in ipairs(names) do
    t.test("guide snippet matches example: " .. name, function()
      local page, page_err = read_file(root .. "/docs/guide/" .. name .. ".md")
      if not page then
        error("cannot read guide page: " .. tostring(page_err), 0)
      end
      local example, example_err = read_file(root .. "/examples/guide/" .. name .. ".lua")
      if not example then
        error("cannot read example file: " .. tostring(example_err), 0)
      end
      local marker = "-- examples/guide/" .. name .. ".lua"
      local found = nil
      for _, block in ipairs(lua_blocks(page)) do
        if block:match("^([^\n]*)") == marker then
          found = block
        end
      end
      if found == nil then
        error("example block starting with '" .. marker .. "' not found in docs/guide/" .. name .. ".md", 0)
      end
      t.eq(normalize(found), normalize(example), "snippet " .. name)
    end)
  end
end
