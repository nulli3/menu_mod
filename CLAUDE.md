# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

MenuMod is a cheat menu for Cyberpunk 2077 (singleplayer). It ships as four parts, each loaded by a different modding framework:

| Part | Source | In the game folder | Loaded by |
|---|---|---|---|
| Menu and features | `*.lua` | `bin\x64\plugins\cyber_engine_tweaks\mods\menu_mod\` | Cyber Engine Tweaks (CET): LuaJIT, ImGui |
| Scripts | `scripts\menu_mod.reds` | `r6\scripts\menu_mod\` | redscript, compiled when the game starts |
| Native library | `native\` (C++20) | `red4ext\plugins\menu_mod\menu_mod.dll` | RED4ext |
| Materials (Chams) | `archive\menu_mod.archive` | `archive\pc\mod\` | the game |

The Lua code is the mod. The other three exist only for what Lua cannot do through CET, and the mod has to work without them: a feature that needs the scripts or the library asks whether they are there (`utils/mod_scripts.lua`, `utils/mod_native.lua`) and says what to install in the menu.

## Commands

```powershell
.\deploy.ps1                       # copy the mod into the installed game (-WhatIf, -GamePath, or CYBERPUNK_PATH)
.\native\build.ps1                 # build native\bin\menu_mod.dll (CMake 3.23+, Visual Studio C++ tools)
.\build.ps1                        # pack build\ (layout of the game folder) and build.zip; needs the dll built
python archive\build.py            # rebuild archive\menu_mod.archive from the installed game (WolvenKit CLI)
python data\build_spawn_props.py   # rebuild data\spawn_props.lua, the prop list of the spawn menu (WolvenKit CLI)
python native\signatures.py        # rewrite native\signatures.md, see "After a game patch" (capstone)
```

There are no tests and no linter, and the game cannot be started from a session: in-game testing is done by the maintainer. After `deploy.ps1`, "Reload all mods" in the CET overlay picks up Lua changes; the scripts, the native library and the archive need a game restart.

Releases: pushing a tag `v*` runs `.github\workflows\release.yml`, which builds the library, packs the mod and publishes a GitHub release with `MenuMod-<version>.zip`. A manual run of the workflow only builds.

## Lua architecture

- Files do not return modules. Each one `require`s what it uses and defines global PascalCase functions (`RegisterFeature`, `GetSettingBool`, `LogDebug`); file-level state is `local`.
- `init.lua` is the entry point. It requires every feature file, and **the order of those lines is the order of the menu** (sections, groups within a section, features within a group). It registers the CET events and tracks whether a save is loaded: features run only inside a session.
- `feature.lua` defines a feature (`NewFeature(id, name)`), `features.lua` is the registry and the lifecycle. A feature file builds one feature and ends with `RegisterFeature("Section", feature)`. Every hook is called through `pcall`; a failing hook is logged once and does not affect other features.
- Hooks: `onInit` (once, at mod load: `Observe`/`Override` go here), `onSessionStart` (every save load, and also when the mods are reloaded mid-session), `onEnable`/`onDisable`, `onUpdate(deltaTime)`, `onDraw` (the feature's controls in the menu), `onScreenDraw` (drawing over the game; draw only, query the game in `onUpdate`), `onShutdown` (mods reloaded or game closing: undo what would not be found again). `onEnable` is called again at every save load while the feature is enabled, because everything done to the game is gone with the previous session.
- `needsEnabling = true` gives a feature a checkbox, a CET hotkey (`toggle_<id>`) and a persisted `<id>.enabled`. Ids must be unique: settings, bindings and the log use them.
- `settings.lua`: flat `key -> value` store in `settings.json` in the mod's folder of the game (`GetSettingBool/Float/String(key, default)`, `SetSetting`). It saves by itself a second after the last change.
- `ui/menu.lua` draws the ImGui menu from the registry; `ui/widgets.lua` and `ui/theme.lua` hold the shared controls and style. `ui/ink.lua` and `ui/ink_screen.lua` build screens out of the game's own UI, hosted in the vendor menu (the spawn menu; the item shop has an older copy of that code).
- `utils/mod_native.lua` is the only place that calls the library's script functions (`Game.MenuMod*`): it wraps each with the availability checks. `utils/native_setting.lua` (`KeepNativeSetting`) is the lifecycle for features that keep a setting on in the library (the World section).
- `utils/item_catalog.lua` and `utils/spawn_catalog.lua` read thousands of TweakDB records a few per update, never in one frame.
- Logging: diagnostics go through `LogDebug(source, message, ...)` (`utils/log.lua`), which writes only while "Debug log" is on in the menu. Only real failures are written unconditionally (`spdlog.error`). CET keeps info lines in memory until the game closes, which is why `LogDebug` writes warnings. The log is `menu_mod.log` in the mod's folder of the game.

LuaJIT constraints: Lua 5.1 syntax plus LuaJIT extensions (`.luarc.json` says 5.4 for the language server only), and a function with more than 60 upvalues does not load, so a module with a lot of state keeps it in tables.

## Native library

- `native/src/Main.cpp` registers global script functions named `MenuMod*`; Lua calls them as `Game.MenuModXxx(...)`. Each part (View, Vehicles, Bodies, Spawning, Placement, DebugView, World) is a `.cpp/.hpp` pair with its own `Register...Functions` and `Find...Functions`, and its header comment explains the game mechanism it relies on.
- Game functions and virtual tables are found by RED4ext address hashes (`constexpr uint32_t k...Hash`), through `Resolve()` and `Hook()` in `Common.cpp`. An unknown hash yields 0, the part reports itself unavailable (`MenuModCan...`), and the Lua side shows that in the menu. Nothing may crash the game because a function was not found.
- Offsets into game objects are constants read from the disassembly of one game build (3.0.88.65183, patch 2.51). The library is built for a single game version: `GIT_TAG` in `native/CMakeLists.txt` pins the RED4ext.SDK commit for it.
- Versions are a handshake. `kNativeVersion` (`Main.cpp`) must be raised together with `neededVersion` in `utils/mod_native.lua` whenever the Lua code needs something new from the library; the same goes for `MenuModScriptsVersion` in the `.reds` and `utils/mod_scripts.lua`.

### After a game patch

1. Change `GIT_TAG` to a RED4ext.SDK commit that supports the patch and rebuild.
2. `python native\signatures.py --check native\signatures.md` looks up the signature of every `k...Hash` in the new build and tells whether each hash still leads to the same code. The document (hash, RVA, disassembly and signature of each function) is written by `python native\signatures.py`: run it again and commit the result once the library works with the new build.
3. Re-verify the hard-coded offsets of any function whose code has changed.
4. Rebuild the generated files (`archive\build.py`, `data\build_spawn_props.py`) if the game's files changed.

## Rules of the repository

- Game files are not kept in the repository. The generators read the installed game, and only their output is committed: `archive\menu_mod.archive`, `data\spawn_props.lua` and `native\signatures.md`. `game_scripts\` (decompiled game scripts, a local reference for how the game's own logic works) may exist locally and must never be committed.
- The requirements are CET, redscript and RED4ext only. Do not add a dependency on another mod (Codeware, for instance, is deliberately not required).
- When scripts and CET do not expose something, look at the native side before building an emulation or a workaround, and remove the superseded path once the replacement is confirmed in the game.
- Menu text is terse: short labels and descriptions, no explanatory or reassuring lines.
- Comments are written in ordinary technical English with the standard terms (raycast, hook, vtable, offset). User-facing text uses British spelling ("Colours").
- The feature list is repeated in `README.md`, `mod_description_nexusmods.txt` (BBCode of the Nexus Mods page) and `readme_nexusmods.txt`: update them when a feature is added, renamed or removed.
