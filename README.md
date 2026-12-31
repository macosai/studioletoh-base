# Studio LETOH Base

[![test](https://github.com/macosai/studioletoh-base/actions/workflows/test.yml/badge.svg)](https://github.com/macosai/studioletoh-base/actions/workflows/test.yml) [![release](https://img.shields.io/github/v/release/macosai/studioletoh-base)](https://github.com/macosai/studioletoh-base/releases) ![Lua](https://img.shields.io/badge/Lua-5.1%20%7C%205.4-blue) ![license](https://img.shields.io/badge/license-source--available-lightgrey)

A short guide to REAPER ReaScript development, with runnable examples and a small pure-Lua helper library.

## ReaScript guide

Nine pages, one task each. A page lists the native `reaper.*` functions for the task, the pitfalls worth knowing, and a complete script. Every example was verified on REAPER 7.86 (2026-12-31).

| Task                               | Functions                                                                                                         | Page                                                 | Example                                                       |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------- | ------------------------------------------------------------- |
| Run a script and read the API docs | `get_action_context`, `ShowConsoleMsg`                                                                            | [getting-started](docs/guide/getting-started.md)     | [getting-started.lua](examples/guide/getting-started.lua)     |
| Undo and UI refresh                | `Undo_BeginBlock`, `Undo_EndBlock2`, `PreventUIRefresh`, `UpdateArrange`                                          | [undo-and-ui](docs/guide/undo-and-ui.md)             | [undo-and-ui.lua](examples/guide/undo-and-ui.lua)             |
| Time and position                  | `GetMediaItemInfo_Value`, `TimeMap2_timeToBeats`, `TimeMap2_beatsToTime`, `format_timestr_pos`                    | [time-and-position](docs/guide/time-and-position.md) | [time-and-position.lua](examples/guide/time-and-position.lua) |
| Tracks and colors                  | `CountTracks`, `GetTrack`, `GetSetMediaTrackInfo_String`, `SetMediaTrackInfo_Value`, `ColorToNative`              | [tracks-and-colors](docs/guide/tracks-and-colors.md) | [tracks-and-colors.lua](examples/guide/tracks-and-colors.lua) |
| Items and takes                    | `CountMediaItems`, `GetMediaItem`, `GetActiveTake`, `GetMediaItemTake`, `GetMediaItemInfo_Value`                  | [items-and-takes](docs/guide/items-and-takes.md)     | [items-and-takes.lua](examples/guide/items-and-takes.lua)     |
| Tempo and grid                     | `Master_GetTempo`, `TimeMap_GetTimeSigAtTime`, `GetProjectTimeSignature2`                                         | [tempo-and-grid](docs/guide/tempo-and-grid.md)       | [tempo-and-grid.lua](examples/guide/tempo-and-grid.lua)       |
| FX parameters                      | `TrackFX_GetCount`, `TrackFX_GetFXName`, `TrackFX_GetParam`, `TrackFX_SetParam`, `TrackFX_GetFormattedParamValue` | [fx](docs/guide/fx.md)                               | [fx.lua](examples/guide/fx.lua)                               |
| MIDI notes                         | `MIDI_CountEvts`, `MIDI_GetNote`, `MIDI_SetNote`, `MIDI_InsertNote`                                               | [midi](docs/guide/midi.md)                           | [midi.lua](examples/guide/midi.lua)                           |
| Deferred scripts and dialogs       | `reaper.defer`, `GetUserInputs`, `ShowMessageBox`, `time_precise`                                                 | [defer-and-dialogs](docs/guide/defer-and-dialogs.md) | [defer-and-dialogs.lua](examples/guide/defer-and-dialogs.lua) |

## Reading reascripthelp.html

REAPER generates its API reference as an HTML file, and it is the source this guide cites.

- Run the action `ReaScript: Open ReaScript documentation (html)...` to open it.
- The Lua view opens by default. The links at the top switch between all, C/C++, EEL2, Lua, and Python.
- Search by function name with the browser's find function.
- Extensions add their own entries to the same file. This guide cites native functions only.

## Studio LETOH Base

The rest of the repo is a small Lua library for the parts of ReaScript work that keep coming back: tempo math, dB conversion, RGB/HEX colors, and a simple key=value config text. It has no `reaper.*` calls and no file access, so it runs and tests under plain Lua. The API may change before 1.0.

Copy the `letoh/` folder into your script folder, or keep this repo next to your script, then add the parent folder to `package.path`:

```lua
package.path = "/path/to/studioletoh-base/?.lua;" .. package.path
```

Then require the modules you need:

```lua
local timing = require("letoh.base.timing")
local db = require("letoh.base.db")

local bpm = 120
print(timing.format_ms(timing.ms_per_beat(bpm))) -- 500.0 ms
print(db.format_db(db.round_to_step(-6.05, 0.1))) -- -6.0 dB
```

Modules: `letoh.base.timing`, `letoh.base.db`, `letoh.base.color`, `letoh.base.registry`, `letoh.base.version`.

- [API reference](docs/API.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Compatibility](docs/COMPATIBILITY.md)
- [Release checklist](docs/RELEASE.md)

## Studio LETOH tools

The finished tools are separate products. Their source, installers, and manuals are not in this repository.

![Studio LETOH tools running in REAPER](docs/tools-in-reaper.webp)
_The Studio LETOH tools running in one REAPER session._

- [HueGuide](https://store.letoh.jp/b/hueguide) and [HueGuide Free](https://store.letoh.jp/b/hueguide-free)
- [Palette](https://store.letoh.jp/b/palette)
- [Scribe](https://store.letoh.jp/b/scribe)
- [Gauge](https://store.letoh.jp/b/gauge)
- [RDMetric](https://store.letoh.jp/b/rdmetric)
- [Chisel](https://store.letoh.jp/b/chisel) and [Chisel Free](https://store.letoh.jp/b/chisel-free)

## Requirements

- Lua 5.1 or later for the library. REAPER 6.x and 7.x use Lua 5.4.
- No external Lua modules.
- No REAPER installation for the tests or the pure-Lua example. The guide examples run inside REAPER.

## Examples

`examples/pure_lua.lua` runs without REAPER:

```sh
lua examples/pure_lua.lua
lua5.4 examples/pure_lua.lua
```

`examples/reaper_demo.lua` is a small REAPER script. Load it from the Actions window and run it; it reads the project tempo and prints the results to the console without changing the project.

`examples/guide/` holds the nine scripts used in the guide. Each page shows the complete script, and a test checks that the two copies match.

## Tests

```sh
lua tests/run.lua
lua5.4 tests/run.lua
```

CI runs the same tests on Lua 5.1 and 5.4. It also checks that every Lua file parses and that `letoh/base` has no `reaper.*` calls. The suite keeps each guide page's example identical to its file in `examples/guide/`.

## Design rules

1. `letoh/base` does not call `reaper.*`.
2. `letoh/base` does not read or write files.
3. The modules do not keep global state.
4. The modules do not require each other.
5. Product-specific defaults stay in the product.
6. Tests must run with plain Lua.

These rules are what make the library testable outside REAPER. If a change breaks one of them, it probably belongs in a product adapter instead.

## License

Source-available, not open-source. You can read, run, and modify the code for your own personal use. Resale, sublicensing, and redistribution are not allowed. Commercial use needs a separate written license. The code comes as-is, with no support or warranty.

See [LICENSE.md](LICENSE.md) for the full terms. Product support is separate and comes with a paid product.

## Support

Use [GitHub Issues](https://github.com/macosai/studioletoh-base/issues) for bugs in the base library. For product support, use the contact page on the [Studio LETOH store](https://store.letoh.jp).

If you find a security problem, contact us through the store instead of opening a public issue.

## Contributing

Bug reports and documentation fixes are welcome. Pull requests are not accepted by default. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Versioning

The library uses semantic versioning. `letoh.base.version.api` goes up when the API breaks. See [CHANGELOG.md](CHANGELOG.md).

## Links

Studio LETOH is a sound studio in Japan. We make music, sound design, spatial audio, and data sonification, and we build tools for REAPER.

- Studio: https://letoh.jp
- Profile: https://letoh.jp/profile/
- Services: https://letoh.jp/order/
- Store: https://store.letoh.jp
- Terms: https://store.letoh.jp/legal-disclosure-based-on-japan-s-specified-commercial-transactions-act
- Issues: https://github.com/macosai/studioletoh-base/issues
