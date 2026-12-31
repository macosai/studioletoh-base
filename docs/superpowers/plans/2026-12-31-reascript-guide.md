# ReaScript Guide Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn `studioletoh-base` into a task-oriented ReaScript guide built on `reascripthelp.html`: nine one-screen pages, nine runnable native-API examples, a consistency test, and a reorganized README.

**Architecture:** Guide pages live in `docs/guide/`, and each embeds one complete example that is identical to `examples/guide/<name>.lua`. A pure-Lua test keeps the two copies identical. README becomes the task index; the `letoh.base` library stays untouched below it. Development-time verification runs the examples in a separate REAPER 7.86 instance (harness in the session scratch directory, not shipped).

**Tech Stack:** Markdown, Lua 5.1 (CI also runs 5.4), REAPER 7.86 native ReaScript API, PowerShell 7 on Windows.

**Spec:** `docs/superpowers/specs/2026-12-31-reascript-guide-design.md`

## Global Constraints

- Repo working copy: `C:\Users\macoto\Documents\作ったアプリ\StudioLETOH_Base`, branch `master`, Windows with PowerShell 7. `lua` is Lua 5.1. REAPER is `C:\Program Files\REAPER (x64)\reaper.exe` (7.86).
- All new content is written in English, in the style of the existing repository.
- Guide pages and examples cite native `reaper.*` functions only. No SWS, ReaPack, ReaImGui, or js_ReaScriptAPI functions or dependencies. `reascripthelp.html` is never copied or committed.
- Every guide page fits one screen and uses this layout: `# Title`, `Verified on REAPER 7.86 (2026-12-31).`, a one-sentence task, `## Functions`, `## Pitfalls` (two to four bullets), `## Minimal example` (one ` ```lua ` block), `## See also`.
- Each example's first line is exactly `-- examples/guide/<name>.lua`. The page's example block is verbatim identical to the example file, after normalizing line endings and trailing newlines.
- Examples are safe on any open project: read-only unless the task is a change; changes touch selected tracks or items only, sit inside `Undo_BeginBlock`/`Undo_EndBlock2`, and print a hint and return early when nothing suitable is selected.
- Do not modify `letoh/base/`, existing tests, existing examples, existing `docs/API.md`, `ARCHITECTURE.md`, `COMPATIBILITY.md`, `RELEASE.md`, `LICENSE.md`, or `.github/workflows/test.yml`. Register the new test in `tests/run.lua` only.
- Invoke the `human-writing` skill before drafting any guide page or README text. A separate style review over all new and changed pages is required in Task 13.
- Commits: Conventional Commits, body in Japanese. Do not push.
- Development verification scripts live in the session scratch directory and are never committed.

## Review Focus

1. Empty project (no tracks, items, or selection): every example prints a hint and returns without error. Pinned by the `empty` harness pass in every page task and Task 13.
2. Selected track with no FX, item with no active take, or non-MIDI take: the `fx`, `midi`, and `items-and-takes` examples print a hint or `no take` instead of erroring. Pinned by the `fixture-b` harness pass in Tasks 9, 8, and 7, and Task 13.
3. A guide page code block and its example file drift apart. Pinned by `tests/test_guide_snippets.lua` (Task 1), run in every page task.
4. A cited `reaper.*` name does not exist in native REAPER 7.86, or belongs to an extension. Pinned by the native-name check in Task 13.
5. A README task-index entry or link points to a page or example that does not exist. Pinned by the link check in Tasks 12 and 13.

---

### Task 1: Guide snippet consistency test

**Files:**

- Create: `tests/test_guide_snippets.lua`
- Modify: `tests/run.lua`

**Interfaces:**

- Consumes: existing test-module convention in `tests/run.lua` (module returns `function(t)` and calls `t.test`).
- Produces: the nine guide names list and the marker convention `-- examples/guide/<name>.lua` used by every later task.

- [ ] **Step 1: Create `tests/test_guide_snippets.lua` with this content**

````lua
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
````

- [ ] **Step 2: Register the module in `tests/run.lua`**

Add `"test_guide_snippets"` to the `modules` table, directly after `"test_version"`.

- [ ] **Step 3: Run the test suite and confirm it fails**

Run: `lua tests/run.lua`
Expected: the 75 existing tests pass, nine new `FAIL guide snippet matches example: <name>` lines appear (cannot read guide page), final line `75 passed, 9 failed`, exit code 1.

- [ ] **Step 4: Commit**

```bash
git add tests/test_guide_snippets.lua tests/run.lua
git commit -m "test: check guide pages embed example scripts verbatim"
```

---

### Task 2: Development verification harness (scratch only, not committed)

**Files:**

- Create in the session scratch directory only: `verify/run_in_reaper.ps1`, `verify/verify_lib.lua`, `verify/run_sync.lua`, `verify/run_defer.lua`.

**Interfaces:**

- Produces: a way to run any example in a separate REAPER 7.86 instance with an empty project, fixture A, or fixture B, and read the captured console output. Every later page task uses it.

- [ ] **Step 1: Create the PowerShell runner `verify/run_in_reaper.ps1`**

Parameters: `-Script` (Lua script path), `-Log` (log path), `-TimeoutSec` (default 30). It removes an old log, launches `reaper.exe -newinst -new -nosplash -noactivate "<script>"`, waits until the log file exists, the process exits, or the timeout passes, kills the process if it is still running, prints the log, and exits 0 only when the log exists.

Verified facts this relies on:

- `os.exit()` does not terminate REAPER, and a modified project would prompt on quit, so the runner kills the instance after the log appears.
- `-cfgfile` with a fresh profile blocks on first-run UI and cannot be used unattended. Use the normal profile with `-newinst -new`; the user's open project and saved projects are never touched.

- [ ] **Step 2: Create `verify/verify_lib.lua`**

It provides:

- `capture()`: replaces `reaper.ShowConsoleMsg` with a function that appends to an internal buffer; returns functions `reset()`, `text()`, and `write_log(path, text)`.
- `run_example(repo_root, name, captured)`: calls `dofile(repo_root .. "/examples/guide/" .. name .. ".lua")` in `pcall`, returns `ok, err, output`.
- `log_result(f, label, ok, err, output)`: writes `=== <label> ===`, `ok=<ok> err=<err>`, and the captured output.
- Fixture builders:
  - `fixture_a()`: `reaper.InsertTrackAtIndex(0, false)`; rename track to `Guide Fixture` with `GetSetMediaTrackInfo_String(track, "P_NAME", "Guide Fixture", true)`; `CreateNewMIDIItemInProj(track, 1.0, 3.0, false)`; `MIDI_InsertNote(take, false, false, 0, 240, 0, 60, 96, true)`; `MIDI_Sort(take)`; `SetTrackSelected(track, true)`; `SetMediaItemSelected(item, true)`; `TrackFX_AddByName(track, "ReaEQ", false, -1)`.
  - `fixture_b()`: `reaper.InsertTrackAtIndex(0, false)`; rename track to `No FX Track`; `AddMediaItemToTrack(track)` (empty item, no take); select track and item; no FX added.

- [ ] **Step 3: Create `verify/run_sync.lua` and `verify/run_defer.lua`**

`run_sync.lua` takes the pass name from a single top-level local (`local PASS = "empty"`), patches console capture, builds fixture A or B when requested, runs the eight synchronous examples (hardcoded list, everything except `defer-and-dialogs`) in alphabetical order, and writes `verify/sync_<pass>.txt` with `run_example` results.

`run_defer.lua` patches console capture, runs `examples/guide/defer-and-dialogs.lua`, then uses its own `reaper.defer` loop to wait up to 5 seconds for the captured text to contain `done`, writes `verify/defer.txt`, and stops.

API facts confirmed on this machine (do not contradict them in guide text):

- `InsertTrackAtIndex(idx, false)` creates a bare track with 0 FX; `InsertTrackAtIndex(idx, true)` applies the user's default track chain.
- `CreateNewMIDIItemInProj(track, 1.0, 3.0, false)` creates a 2.0 s item at 1.0 s with a MIDI take.
- `TakeIsMIDI(take)` returns true for that take; `MIDI_CountEvts` returns `retval, notecnt, ccevtcnt, textsyxevtcnt` and its `retval` was 0 on an empty MIDI item, so examples check `TakeIsMIDI`, not `retval`.
- `GetProjectTimeSignature2(0)` returned 130 BPM, 4/4 in the local profile. Never hardcode 120 or 130 in assertions or as universal sample output.
- `reaper.ShowConsoleMsg` can be reassigned from inside a script (capture works).

- [ ] **Step 4: Smoke-test the harness**

Create a trivial scratch script that writes `ok` to a log through `capture()` and run `run_in_reaper.ps1` on it. Expected: log content appears and the REAPER process ends (the runner kills it).

No commit for this task.

---

### Task 3: Guide page `getting-started` and its example

**Files:**

- Create: `examples/guide/getting-started.lua`
- Create: `docs/guide/getting-started.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/getting-started.lua` and `docs/guide/getting-started.md`; used by the README task index in Task 12.

- [ ] **Step 1: Write `examples/guide/getting-started.lua`**

First line `-- examples/guide/getting-started.lua`, then a one-line description. Body (12 to 20 lines):

- `local _, script_path = reaper.get_action_context()`
- `reaper.ClearConsole()`
- `reaper.ShowConsoleMsg("Script: " .. tostring(script_path) .. "\n")`
- `reaper.ShowConsoleMsg(string.format("Project tempo: %.2f BPM\n", reaper.Master_GetTempo()))`

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/getting-started.md`**

Required content:

- Title, `Verified on REAPER 7.86 (2026-12-31).`, one-sentence task.
- Functions: `get_action_context`, `ShowConsoleMsg`, `ClearConsole`, `Master_GetTempo`.
- How to load and run a script: Actions → Show action list → New action → Load ReaScript, then Run. Where the console is and how `ShowConsoleMsg` prints (`\n` for a new line, `""` clears it).
- How to open the official docs: run the action `ReaScript: Open ReaScript documentation (html)...`. The page opens with the Lua view selected; the top links switch between all / C/C++ / EEL2 / Lua / Python. Search by function name. API functions use anchors such as `#Master_GetTempo`; Lua built-ins use `#lua_defer`. Extensions installed in REAPER add their own entries to the same file, so the guide cites only native `reaper.*` names.
- How to read a Lua signature from reascripthelp: return values on the left of `=`, multiple returns (for example `TrackFX_GetParam` returns value, min, max), string-returning functions return `retval, buf` and take no buffer argument in Lua, `optional` arguments can be omitted, and `ReaProject proj` `0` means the active project.
- Pitfalls: `reaper.*` only exists inside REAPER; `ShowConsoleMsg` needs `\n`; `get_action_context()` returns several values, so assign every value you need; a Lua error stops the script and is shown in the console.
- Minimal example: the single lua block with first line `-- examples/guide/getting-started.lua`, identical to the file.
- See also: the function names to search in reascripthelp.html.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: getting-started`; the other eight guide tests still fail (expected until Task 11).

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/getting-started.lua`
Expected: exit 0, no output.

- [ ] **Step 5: Run the example in REAPER 7.86 via the harness**

Run the `empty` pass. Expected output (values depend on the project):

- a line `Script: ` followed by a path or empty
- `Project tempo: <Master_GetTempo value> BPM` (for example `130.00 BPM` locally)
  `ok=true`, no Lua error.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/getting-started.lua docs/guide/getting-started.md
git commit -m "docs(guide): add getting started page and example"
```

---

### Task 4: Guide page `undo-and-ui` and its example

**Files:**

- Create: `examples/guide/undo-and-ui.lua`
- Create: `docs/guide/undo-and-ui.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/undo-and-ui.lua`, `docs/guide/undo-and-ui.md`.

- [ ] **Step 1: Write `examples/guide/undo-and-ui.lua`**

First line `-- examples/guide/undo-and-ui.lua`. Behavior:

- `local count = reaper.CountSelectedTracks(0)`
- If `count == 0`: `reaper.ShowConsoleMsg("Select one or more tracks first.\n")` then `return`.
- `reaper.Undo_BeginBlock()`; `reaper.PreventUIRefresh(1)`.
- Loop `i = 0, count - 1`: `reaper.GetSelectedTrack(0, i)`; read current name with `GetSetMediaTrackInfo_String(track, "P_NAME", "", false)`; write `name .. " (renamed)"` with `GetSetMediaTrackInfo_String(track, "P_NAME", new_name, true)`.
- `reaper.PreventUIRefresh(-1)`; `reaper.UpdateArrange()`; `reaper.Undo_EndBlock2(0, "Rename selected tracks", -1)`.
- `reaper.ShowConsoleMsg("Renamed " .. count .. " track(s). Undo with Ctrl+Z.\n")`.

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/undo-and-ui.md`**

Required content:

- Functions: `Undo_BeginBlock`, `Undo_EndBlock`, `Undo_EndBlock2`, `PreventUIRefresh`, `UpdateArrange` (mention `UpdateTimeline` for ruler changes).
- Explain that undoable edits need the Begin/End pair, that `Undo_EndBlock2(0, "description", -1)` targets the active project, and that `PreventUIRefresh` counts the number of refresh blocks: add 1 then remove 1 with `-1`, and re-enable refresh before redrawing.
- Pitfalls: return before `Undo_BeginBlock` when there is nothing to do, so no empty undo point is created; `PreventUIRefresh(1)` and `PreventUIRefresh(-1)` must be balanced or REAPER misbehaves; call `UpdateArrange()` after `PreventUIRefresh(-1)`; the description passed to `Undo_EndBlock2` appears in the Undo History.
- Minimal example block identical to the example file (first line `-- examples/guide/undo-and-ui.lua`).
- See also list.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: undo-and-ui`; remaining unwritten pages still fail.

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/undo-and-ui.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness in both passes**

`empty` pass expected: `Select one or more tracks first.`
`fixture-a` pass expected: `Renamed 1 track(s). Undo with Ctrl+Z.` and no Lua error; the fixture track name becomes `Guide Fixture (renamed)`.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/undo-and-ui.lua docs/guide/undo-and-ui.md
git commit -m "docs(guide): add undo and UI page and example"
```

---

### Task 5: Guide page `time-and-position` and its example

**Files:**

- Create: `examples/guide/time-and-position.lua`
- Create: `docs/guide/time-and-position.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/time-and-position.lua`, `docs/guide/time-and-position.md`.

- [ ] **Step 1: Write `examples/guide/time-and-position.lua`**

First line `-- examples/guide/time-and-position.lua`. Behavior (read-only):

- `local item = reaper.GetSelectedMediaItem(0, 0) or reaper.GetMediaItem(0, 0)`
- If `not item`: `reaper.ShowConsoleMsg("Add a media item first.\n")` then `return`.
- `local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION")`
- `local beats, measures, cml, fullbeats, cdenom = reaper.TimeMap2_timeToBeats(0, position)`
- `local back = reaper.TimeMap2_beatsToTime(0, fullbeats)`
- Print:
  - `position: %.3f s`
  - `time to beats: %.3f (measure %d, time sig %d/%d)` using beats, measures, cml, cdenom
  - `full beats: %.3f`
  - `beats to time: %.3f s`
  - `format (project): %s` using `reaper.format_timestr_pos(position, "", -1)`
  - `format (seconds): %s` using `reaper.format_timestr_pos(position, "", 3)`

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/time-and-position.md`**

Required content:

- Functions: `GetMediaItemInfo_Value`, `TimeMap2_timeToBeats`, `TimeMap2_beatsToTime`, `format_timestr_pos`, `GetProjectTimeOffset`.
- Explain the three ways REAPER names a position (seconds, beats/QN, time strings); item `D_POSITION`/`D_LENGTH` are seconds; `TimeMap2_timeToBeats(0, t)` returns five values (beats since measure, measure index starting at 0, measure length in beats, full beat count, denominator); `TimeMap2_beatsToTime(0, beats)` converts back; `format_timestr_pos(t, "", mode)` modes: -1 project default, 2 measures.beats, 3 seconds.
- Pitfalls: item positions have no beat field, convert with `TimeMap2_timeToBeats`; capture all five return values or `fullbeats` is nil; measure indexes are 0-based; mode `-1` output depends on the project's time format setting.
- Minimal example block identical to the example file (first line `-- examples/guide/time-and-position.lua`).
- See also list. If sample output is shown, label it as an example at a stated tempo and time signature.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: time-and-position`.

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/time-and-position.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness**

`empty` pass expected: `Add a media item first.`
`fixture-a` pass (1.0 s item, 130 BPM 4/4 locally) expected lines:

- `position: 1.000 s`
- `time to beats: 2.167 (measure 0, time sig 4/4)`
- `full beats: 2.167`
- `beats to time: 1.000 s`
- `format (project): <project format string>`
- `format (seconds): 1.000`
  No Lua error.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/time-and-position.lua docs/guide/time-and-position.md
git commit -m "docs(guide): add time and position page and example"
```

---

### Task 6: Guide page `tracks-and-colors` and its example

**Files:**

- Create: `examples/guide/tracks-and-colors.lua`
- Create: `docs/guide/tracks-and-colors.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/tracks-and-colors.lua`, `docs/guide/tracks-and-colors.md`.

- [ ] **Step 1: Write `examples/guide/tracks-and-colors.lua`**

First line `-- examples/guide/tracks-and-colors.lua`. Behavior:

- `local count = reaper.CountTracks(0)`; print `Tracks: %d`.
- Loop `i = 0, count - 1`: `track = reaper.GetTrack(0, i)`; name via `GetSetMediaTrackInfo_String(track, "P_NAME", "", false)`; show `(unnamed)` when the name is empty; color via `reaper.GetTrackColor(track)`: if `0` show `no custom color`, otherwise `ColorFromNative(color)` and `#%02X%02X%02X`; print `%d: %s (%s)`.
- `local selected = reaper.GetSelectedTrack(0, 0)`; if `not selected`: print `Select a track to set its color.` and `return`.
- Inside `Undo_BeginBlock` / `Undo_EndBlock2(0, "Set track color", -1)`: `SetMediaTrackInfo_Value(selected, "I_CUSTOMCOLOR", reaper.ColorToNative(0x5B, 0x8D, 0xBE) | 0x1000000)`; `UpdateArrange()`.
- Print `Set color #5B8DBE on the selected track.`

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/tracks-and-colors.md`**

Required content:

- Functions: `CountTracks`, `GetTrack`, `GetSetMediaTrackInfo_String`, `SetMediaTrackInfo_Value`, `GetMediaTrackInfo_Value`, `ColorToNative`, `ColorFromNative`, `GetTrackColor`.
- Explain 0-based track indexes and `0` for the active project; `P_NAME` get returns `retval, name` and set takes the new string plus `true`; `I_CUSTOMCOLOR` must be `ColorToNative(r, g, b) | 0x1000000` or the value is stored but not used; `GetTrackColor` returns `0` when no custom color is set and `0x1000000` for black.
- Pitfalls: missing `| 0x1000000`; calling `ColorFromNative(0)` on a track with no custom color (check for `0` first); string setters return two values; wrap the color change in an undo block and call `UpdateArrange()`.
- Minimal example block identical to the example file (first line `-- examples/guide/tracks-and-colors.lua`).
- See also list.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: tracks-and-colors`.

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/tracks-and-colors.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness**

`empty` pass expected: `Tracks: 0` then `Select a track to set its color.`
`fixture-a` pass expected: `Tracks: 1`, `1: Guide Fixture (no custom color)`, `Set color #5B8DBE on the selected track.` with no Lua error.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/tracks-and-colors.lua docs/guide/tracks-and-colors.md
git commit -m "docs(guide): add tracks and colors page and example"
```

---

### Task 7: Guide page `items-and-takes` and its example

**Files:**

- Create: `examples/guide/items-and-takes.lua`
- Create: `docs/guide/items-and-takes.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/items-and-takes.lua`, `docs/guide/items-and-takes.md`.

- [ ] **Step 1: Write `examples/guide/items-and-takes.lua`**

First line `-- examples/guide/items-and-takes.lua`. Behavior (read-only):

- `local count = reaper.CountMediaItems(0)`; if `count == 0`: print `This project has no media items.` and `return`.
- Loop `i = 0, count - 1`: `item = reaper.GetMediaItem(0, i)`; `take = reaper.GetActiveTake(item)`; `pos = GetMediaItemInfo_Value(item, "D_POSITION")`; `len = GetMediaItemInfo_Value(item, "D_LENGTH")`; `takes = reaper.CountTakes(item)`.
- Source type: if `take` then `reaper.GetMediaSourceType(reaper.GetMediaItemTake_Source(take))` else `no take`.
- Print `%d: %.2f s + %.2f s, takes: %d, active take: %s`.

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/items-and-takes.md`**

Required content:

- Functions: `CountMediaItems`, `GetMediaItem`, `CountTakes`, `GetActiveTake`, `GetMediaItemTake`, `GetMediaItemInfo_Value`, `GetMediaItemTakeInfo_Value`, `GetMediaItemTake_Source`, `GetMediaSourceType`.
- Explain 0-based item/take indexes; `D_POSITION`, `D_LENGTH` in seconds; `GetActiveTake` can return nil for an empty item, so check it; `GetMediaItemTakeInfo_Value` fields `D_STARTOFFS`, `D_PLAYRATE`, `D_VOL`; the media source carries the type (in-project MIDI sources have no filename).
- Pitfalls: nil active take; 0-based indexes; positions are seconds; check the take before reading take info.
- Minimal example block identical to the example file (first line `-- examples/guide/items-and-takes.lua`).
- See also list.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: items-and-takes`.

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/items-and-takes.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness**

`empty` pass expected: `This project has no media items.`
`fixture-a` pass expected: `1: 1.00 s + 2.00 s, takes: 1, active take: MIDI`
`fixture-b` pass expected: `1: 0.00 s + 0.00 s, takes: 0, active take: no take`
No Lua error in any pass.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/items-and-takes.lua docs/guide/items-and-takes.md
git commit -m "docs(guide): add items and takes page and example"
```

---

### Task 8: Guide page `tempo-and-grid` and its example

**Files:**

- Create: `examples/guide/tempo-and-grid.lua`
- Create: `docs/guide/tempo-and-grid.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/tempo-and-grid.lua`, `docs/guide/tempo-and-grid.md`.

- [ ] **Step 1: Write `examples/guide/tempo-and-grid.lua`**

First line `-- examples/guide/tempo-and-grid.lua`. Behavior (read-only):

- `local bpm, bpi = reaper.GetProjectTimeSignature2(0)`
- `local cursor = reaper.GetCursorPosition()`
- `local num, denom, tempo = reaper.TimeMap_GetTimeSigAtTime(0, cursor)`
- `local beats, measures, cml, fullbeats = reaper.TimeMap2_timeToBeats(0, cursor)`
- `local master = reaper.Master_GetTempo()`
- Print:
  - `project settings: %.2f BPM, %d beats per measure` (bpm, bpi)
  - `at cursor (%.3f s): %d/%d, %.2f BPM` (cursor, num, denom, tempo)
  - `cursor: measure %d, beat %.3f (full beat %.3f)` (measures, beats, fullbeats)
  - `master tempo: %.2f BPM` (master)

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/tempo-and-grid.md`**

Required content:

- Functions: `GetProjectTimeSignature2`, `TimeMap_GetTimeSigAtTime`, `Master_GetTempo`, plus `GetCursorPosition` and the link to `TimeMap2_timeToBeats`.
- Explain that `GetProjectTimeSignature2` reads the project settings only and ignores tempo envelopes (per its documentation), while `TimeMap_GetTimeSigAtTime(0, time)` returns the effective numerator, denominator, and tempo at a time in seconds; `Master_GetTempo()` takes no project argument and returns the current tempo in BPM.
- One line noting that the pure-Lua `letoh.base.timing` module (documented in `docs/API.md`) covers BPM-to-millisecond math.
- Pitfalls: `GetProjectTimeSignature2` ignores tempo envelopes; `TimeMap_GetTimeSigAtTime` returns three values; `bpi` is the numerator of the project time signature; measure indexes from `TimeMap2_timeToBeats` are 0-based.
- Minimal example block identical to the example file (first line `-- examples/guide/tempo-and-grid.lua`).
- See also list. If sample output is shown, label it with the tempo and time signature it came from.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: tempo-and-grid`.

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/tempo-and-grid.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness**

`empty` pass expected lines (values come from the project):

- `project settings: <bpm> BPM, 4 beats per measure` (130.00 locally)
- `at cursor (0.000 s): 4/4, <tempo> BPM`
- `cursor: measure 0, beat 0.000 (full beat 0.000)`
- `master tempo: <master> BPM`
  No Lua error.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/tempo-and-grid.lua docs/guide/tempo-and-grid.md
git commit -m "docs(guide): add tempo and grid page and example"
```

---

### Task 9: Guide page `fx` and its example

**Files:**

- Create: `examples/guide/fx.lua`
- Create: `docs/guide/fx.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/fx.lua`, `docs/guide/fx.md`.

- [ ] **Step 1: Write `examples/guide/fx.lua`**

First line `-- examples/guide/fx.lua`. Behavior (read-only):

- `local track = reaper.GetSelectedTrack(0, 0)`; if `not track`: print `Select a track first.` and `return`.
- `local fx_count = reaper.TrackFX_GetCount(track)`; if `fx_count == 0`: print `The selected track has no FX.` and `return`.
- Loop `fx = 0, fx_count - 1`: `local _, fx_name = reaper.TrackFX_GetFXName(track, fx)`; print `FX %d: %s` with `fx + 1`.
- For FX 0: `local param_count = reaper.TrackFX_GetNumParams(track, 0)`; loop `p = 0, math.min(4, param_count - 1)`:
  - `local value, minval, maxval = reaper.TrackFX_GetParam(track, 0, p)`
  - `local _, param_name = reaper.TrackFX_GetParamName(track, 0, p)`
  - `local _, formatted = reaper.TrackFX_GetFormattedParamValue(track, 0, p)`
  - print `param %d: %s = %.3f (%.3f..%.3f), formatted: %s`

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/fx.md`**

Required content:

- Functions: `TrackFX_GetCount`, `TrackFX_GetFXName`, `TrackFX_GetNumParams`, `TrackFX_GetParam`, `TrackFX_GetParamNormalized`, `TrackFX_SetParam`, `TrackFX_SetParamNormalized`, `TrackFX_GetFormattedParamValue`, `TrackFX_GetParamName`.
- Explain that FX and parameter indexes are 0-based; `TrackFX_GetParam` returns value, minimum, and maximum (three Lua return values); raw values use the parameter's own units while normalized values are 0 to 1; string getters return `retval, buf` in Lua.
- Show a short inline snippet (not a fenced `lua` block that carries the example marker) for setting a parameter inside an undo block: `TrackFX_SetParamNormalized(track, 0, 0, 0.5)` with `Undo_BeginBlock`/`Undo_EndBlock2`.
- Pitfalls: FX index 0 is the first FX; `TrackFX_GetParam` returns three values; setter values are not normalized unless you use `TrackFX_SetParamNormalized`; wrap parameter changes in an undo block.
- Minimal example block identical to the example file (first line `-- examples/guide/fx.lua`).
- See also list.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: fx`.

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/fx.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness**

`empty` pass expected: `Select a track first.`
`fixture-b` pass expected: `The selected track has no FX.`
`fixture-a` pass expected: at least one `FX 1: ...` line and `param 0: ... formatted: ...` with `ok=true` and no Lua error.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/fx.lua docs/guide/fx.md
git commit -m "docs(guide): add FX page and example"
```

---

### Task 10: Guide page `midi` and its example

**Files:**

- Create: `examples/guide/midi.lua`
- Create: `docs/guide/midi.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2.
- Produces: `examples/guide/midi.lua`, `docs/guide/midi.md`.

- [ ] **Step 1: Write `examples/guide/midi.lua`**

First line `-- examples/guide/midi.lua`. Behavior (read-only):

- `local item = reaper.GetSelectedMediaItem(0, 0) or reaper.GetMediaItem(0, 0)`; if `not item`: print `Select a MIDI item first.` and `return`.
- `local take = reaper.GetActiveTake(item)`; if `not take` or `not reaper.TakeIsMIDI(take)`: print `The active take is not a MIDI take.` and `return`.
- `local _, notecnt, ccevtcnt, textsyxevtcnt = reaper.MIDI_CountEvts(take)`; print `notes: %d, CC: %d, text/sysex: %d`.
- Loop `i = 0, notecnt - 1`: `local got, selected, muted, startppq, endppq, chan, pitch, vel = reaper.MIDI_GetNote(take, i)`; when `got`, print `note %d: pitch %d, chan %d, vel %d, %.1f..%.1f ppq` with `i + 1`, pitch, chan, vel, startppq, endppq.

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/midi.md`**

Required content:

- Functions: `TakeIsMIDI`, `MIDI_CountEvts`, `MIDI_GetNote`, `MIDI_SetNote`, `MIDI_InsertNote`, `MIDI_Sort`, `MIDI_GetPPQPosFromProjTime`, `MIDI_GetProjTimeFromPPQPos`.
- Explain that note positions are PPQ relative to the take, `MIDI_GetNote` returns eight values (`retval, selected, muted, startppqpos, endppqpos, chan, pitch, vel`), channels are 0-based (0 to 15), and `MIDI_SetNote` takes optional fields; pass `nil` for fields you do not change.
- Show a short inline snippet for changing notes in a batch: call `MIDI_SetNote(take, i, nil, nil, nil, nil, nil, pitch + 1, nil, true)` for each note with `noSort = true`, then call `MIDI_Sort(take)` once, wrapped in an undo block.
- Pitfalls: `MIDI_CountEvts` retval is not a reliable MIDI check (use `TakeIsMIDI`); `MIDI_GetNote` returns eight values; set `noSort` when editing several notes and call `MIDI_Sort` when done; convert seconds to PPQ with `MIDI_GetPPQPosFromProjTime`; wrap edits in an undo block.
- Minimal example block identical to the example file (first line `-- examples/guide/midi.lua`).
- See also list.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: midi`.

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/midi.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness**

`empty` pass expected: `Select a MIDI item first.`
`fixture-b` pass expected: `The active take is not a MIDI take.`
`fixture-a` pass expected:

- `notes: 1, CC: 0, text/sysex: 0`
- `note 1: pitch 60, chan 0, vel 96, 0.0..240.0 ppq`
  No Lua error.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/midi.lua docs/guide/midi.md
git commit -m "docs(guide): add MIDI page and example"
```

---

### Task 11: Guide page `defer-and-dialogs` and its example

**Files:**

- Create: `examples/guide/defer-and-dialogs.lua`
- Create: `docs/guide/defer-and-dialogs.md`

**Interfaces:**

- Consumes: marker convention and test from Task 1; harness from Task 2 (`run_defer.lua`).
- Produces: `examples/guide/defer-and-dialogs.lua`, `docs/guide/defer-and-dialogs.md`; the final missing page for Task 1.

- [ ] **Step 1: Write `examples/guide/defer-and-dialogs.lua`**

First line `-- examples/guide/defer-and-dialogs.lua`. Behavior:

- `local ticks_left = 3`; `local last = reaper.time_precise()`.
- `local function loop()`: `local now = reaper.time_precise()`; when `now - last >= 0.25`, print `tick %d` with `4 - ticks_left`, set `last = now`, decrement `ticks_left`.
- If `ticks_left > 0` then `reaper.defer(loop)` else print `done`.
- Print `counting 3 ticks...` and call `reaper.defer(loop)`.
- Do not open a modal dialog in the example file (it would block unattended verification).

- [ ] **Step 2: Invoke the `human-writing` skill, then write `docs/guide/defer-and-dialogs.md`**

Required content:

- Functions: `reaper.defer` (anchor `lua_defer` in reascripthelp.html), `time_precise`, `GetUserInputs`, `ShowMessageBox`.
- Explain that `reaper.defer(fn)` schedules `fn` on REAPER's loop, that the loop continues only while `fn` keeps calling `reaper.defer`, and that `time_precise()` returns seconds for timing checks. No undo point is created automatically when a deferred script ends.
- Show inline snippets (not the example marker block) for a one-shot dialog: `local ok, values_csv = reaper.GetUserInputs("Rename track", 1, "Name", "Track 1")` (returns false on cancel; values come back comma-separated `retval, retvals_csv`) and `reaper.ShowMessageBox("Done.", "Studio LETOH Base guide", 0)` (returns an integer; `reaper.MB` is the older name).
- Pitfalls: a loop that does not call `reaper.defer` again stops; an error inside a deferred function stops the script; a deferred function must return quickly and not block; `GetUserInputs` returns a comma-separated string and `false` when canceled; dialogs are modal, so keep them out of automated verification.
- Minimal example block identical to the example file (first line `-- examples/guide/defer-and-dialogs.lua`).
- See also list.

- [ ] **Step 3: Run the consistency test**

Run: `lua tests/run.lua`
Expected: `ok   guide snippet matches example: defer-and-dialogs`; all nine guide tests now pass (`84 passed, 0 failed`).

- [ ] **Step 4: Syntax check the example**

Run: `luac -p examples/guide/defer-and-dialogs.lua`
Expected: exit 0.

- [ ] **Step 5: Run the example via the harness (`run_defer.lua`)**

Expected captured output in order: `counting 3 ticks...`, `tick 1`, `tick 2`, `tick 3`, `done`; the harness writes its log within 5 seconds and stops.

- [ ] **Step 6: Commit**

```bash
git add examples/guide/defer-and-dialogs.lua docs/guide/defer-and-dialogs.md
git commit -m "docs(guide): add deferred scripts and dialogs page and example"
```

---

### Task 12: README rewrite and CHANGELOG entry

**Files:**

- Modify: `README.md`
- Modify: `CHANGELOG.md`

**Interfaces:**

- Consumes: the nine pages and nine examples from Tasks 3 to 11.
- Produces: README task index used as the repo entry point; changelog entry.

- [ ] **Step 1: Invoke the `human-writing` skill and rewrite `README.md`**

Required order and content:

1. Title, existing badges, one-line description: a short guide to REAPER ReaScript development.
2. `## ReaScript guide`: one short paragraph, then a task index table with columns Task | Functions | Page | Example. Exactly these nine rows, linking to `docs/guide/<name>.md` and `examples/guide/<name>.lua`:
   - Run a script and read the API docs | `get_action_context`, `ShowConsoleMsg` | `getting-started` | `getting-started.lua`
   - Undo and UI refresh | `Undo_BeginBlock`, `Undo_EndBlock2`, `PreventUIRefresh`, `UpdateArrange` | `undo-and-ui` | `undo-and-ui.lua`
   - Time and position | `GetMediaItemInfo_Value`, `TimeMap2_timeToBeats`, `TimeMap2_beatsToTime`, `format_timestr_pos` | `time-and-position` | `time-and-position.lua`
   - Tracks and colors | `CountTracks`, `GetTrack`, `GetSetMediaTrackInfo_String`, `SetMediaTrackInfo_Value`, `ColorToNative` | `tracks-and-colors` | `tracks-and-colors.lua`
   - Items and takes | `CountMediaItems`, `GetMediaItem`, `GetActiveTake`, `GetMediaItemTake`, `GetMediaItemInfo_Value` | `items-and-takes` | `items-and-takes.lua`
   - Tempo and grid | `Master_GetTempo`, `TimeMap_GetTimeSigAtTime`, `GetProjectTimeSignature2` | `tempo-and-grid` | `tempo-and-grid.lua`
   - FX parameters | `TrackFX_GetCount`, `TrackFX_GetFXName`, `TrackFX_GetParam`, `TrackFX_SetParam`, `TrackFX_GetFormattedParamValue` | `fx` | `fx.lua`
   - MIDI notes | `MIDI_CountEvts`, `MIDI_GetNote`, `MIDI_SetNote`, `MIDI_InsertNote` | `midi` | `midi.lua`
   - Deferred scripts and dialogs | `reaper.defer`, `GetUserInputs`, `ShowMessageBox`, `time_precise` | `defer-and-dialogs` | `defer-and-dialogs.lua`
3. `## Reading reascripthelp.html`: four short lines (open with the action `ReaScript: Open ReaScript documentation (html)...`; Lua view opens by default; search by function name; extensions add their own entries, and the guide cites only native functions).
4. `## Studio LETOH Base`: compact section with a one-paragraph description, the existing `package.path` install snippet, a 4 to 6 line usage example, and links to `docs/API.md`, `docs/ARCHITECTURE.md`, `docs/COMPATIBILITY.md`, `docs/RELEASE.md`.
5. `## Studio LETOH tools`: compact list of the existing product links (HueGuide, HueGuide Free, Palette, Scribe, Gauge, RDMetric, Chisel, Chisel Free), no large screenshot section at the top.
6. Keep these existing sections, condensed where possible: Requirements, Examples, Tests, Design rules, License, Support, Contributing, Versioning, Links. Keep the security contact note and the license wording unchanged in meaning.

- [ ] **Step 2: Add the `[Unreleased]` section to `CHANGELOG.md`**

Insert above `## [0.1.0] - 2026-11-04`:

```markdown
## [Unreleased]

### Added

- Task-oriented ReaScript guide in `docs/guide/` with nine pages.
- Nine runnable native-API examples in `examples/guide/`.
- `tests/test_guide_snippets.lua` to keep guide examples and example files identical.
- README restructured around the guide.
```

- [ ] **Step 3: Check every local link in README**

Run a PowerShell check over `README.md` for relative Markdown links (`](path)`) and confirm each target exists; expected: no missing targets. Also confirm the nine `docs/guide/<name>.md` and nine `examples/guide/<name>.lua` files are referenced.

- [ ] **Step 4: Run the test suite**

Run: `lua tests/run.lua`
Expected: `84 passed, 0 failed`, exit 0.

- [ ] **Step 5: Commit**

```bash
git add README.md CHANGELOG.md
git commit -m "docs: put the ReaScript guide at the front of the README"
```

---

### Task 13: Final verification and style review

**Files:**

- No planned repo changes; fix issues in place if any check fails.

- [ ] **Step 1: Run the full test suite**

Run: `lua tests/run.lua`
Expected: final line `84 passed, 0 failed`, exit code 0.

- [ ] **Step 2: Syntax-check every Lua file**

Run (PowerShell):
`Get-ChildItem -LiteralPath letoh,tests,examples -Recurse -Filter *.lua | ForEach-Object { luac -p $_.FullName; if ($LASTEXITCODE -ne 0) { throw "syntax error: $($_.FullName)" } }`
Expected: no output, exit 0.

- [ ] **Step 3: Check cited function names against native REAPER 7.86**

Write a scratch script that:

- collects every `reaper.<Name>` token from `docs/guide/*.md` and `examples/guide/*.lua`;
- extracts defined anchors from `C:\Users\macoto\AppData\Local\Temp\reascripthelp.html` (`<a name="X"><hr></a>`);
- builds the native set by excluding extension prefixes `ImGui_`, `JS_`, `BR_`, `CF_`, `SNM_`, `NF_`, `Blink_`, `MCULive_`, `ReaPack_`, `Llm_`, and normalizing `lua_<name>` to `<name>` (drop `eel_` and `python_` anchors);
- reports any cited name missing from the native set, and any cited name matching an extension prefix.
  Expected: no missing names, no extension-prefixed names. Fix any that appear and rerun the test suite.

- [ ] **Step 4: Run all examples in REAPER 7.86 via the harness**

Run the `empty`, `fixture-a`, and `fixture-b` sync passes and the defer run. Confirm every example matches the expected outputs listed in Tasks 3 to 11 and no example raises a Lua error.

- [ ] **Step 5: Style review with the `human-writing` skill**

Invoke the `human-writing` skill again and review all nine `docs/guide/*.md` pages, `README.md`, the example comment headers, and the new `CHANGELOG.md` entry for unnatural or templated phrasing, inconsistent terms, and claims not supported by the verified behavior. Fix issues in place. If anything changed, rerun Step 1 and commit with a `docs: polish guide wording` message.

- [ ] **Step 6: Confirm the working tree**

Run: `git status --short` and `git log --oneline -15`.
Expected: working tree clean; the commit list shows the design doc commit plus the task commits; scratch files are not in the repo. Report the results, including any failed or skipped check, and do not push.
