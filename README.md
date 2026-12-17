# MenuMod 2.1 for Cyberpunk 2077

A cheat menu for Cyberpunk 2077: player, weapon, aimbot, vehicle, visual, economy and progress hacks, time and weather controls, teleport, a gravity gun and a spawn menu. Contributions are welcome.

**New in 2.1:** the Teleport tab (coordinates, waypoint, quest objective, locations) and Melee attack speed.

[Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/11384) · [Releases](https://github.com/nulli3/menu_mod/releases)

## Features

- **Player**: invulnerability, no stun, infinite stamina, oxygen, RAM and hotbar items, max cyberware capacity, NoClip/Fly, no netrunning reveal, invisible to the enemies, never wanted, wanted level
- **Weapons**: infinite ammo / no reload, no spread/recoil, rapid fire, melee attack speed, damage multiplier
- **Aimbot**: aimbot (head or chest; while aiming, on a key or always), aim assist for mouse
- **Vehicles**: infinite ammo and rockets, invulnerable vehicles, instant enter/exit, instant summon, repair, rainbow / custom lights and their brightness, garage
- **Visuals**: Chams, Boxes (ESP with name, health, weapon and distance), Johnny UI, debug views (wireframe, overdraw)
- **Economy**: money, item shop with every item of the game
- **Progress**: level and street cred, attribute, perk and relic points, proficiencies
- **World**: time, freeze time, weather, freeze weather, wind, fog, colours
- **Teleport**: to coordinates, to the map pin, to the tracked quest objective, list of locations (interesting ones and your own)
- **Sandbox**: gravity gun (grab, carry, turn, freeze and throw vehicles, loose objects and spawned props), spawn menu (vehicles, NPCs and props)

## Requirements

- [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107)
- [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511)
- [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380)

## Installation

1. Install the requirements.
2. Download `MenuMod-<version>.zip` from [Releases](https://github.com/nulli3/menu_mod/releases) or from Nexus Mods and extract it into the Cyberpunk 2077 folder.

The menu opens together with the Cyber Engine Tweaks overlay. Every switch of the menu and the spawn menu can be put on a key in the Bindings tab of Cyber Engine Tweaks.

## Building

The mod has four parts:

| Part | Source | In the game folder |
|---|---|---|
| Menu and features (Lua, run by Cyber Engine Tweaks) | `*.lua` | `bin\x64\plugins\cyber_engine_tweaks\mods\menu_mod\` |
| Scripts (redscript) | `scripts\menu_mod.reds` | `r6\scripts\menu_mod\` |
| Native library (C++, a RED4ext plugin) | `native\` | `red4ext\plugins\menu_mod\menu_mod.dll` |
| Materials for Chams | `archive\menu_mod.archive` | `archive\pc\mod\` |

```powershell
.\native\build.ps1   # builds native\bin\menu_mod.dll: needs CMake 3.23+ and Visual Studio with the C++ tools
.\deploy.ps1         # copies the mod into the installed game (-GamePath, or the CYBERPUNK_PATH variable)
.\build.ps1          # packs build\, which has the layout of the game folder, and build.zip
```

The native library is built for one game version, 3.0.88.65183 (patch 2.51) at the moment. After a game patch, change `GIT_TAG` in `native\CMakeLists.txt` to a RED4ext.SDK commit that supports the patch and rebuild.

What depends on the game's own files is generated from the installed game:

- `python archive\build.py` builds `archive\menu_mod.archive` (needs WolvenKit CLI);
- `python data\build_spawn_props.py` builds `data\spawn_props.lua`, the prop list of the spawn menu (needs WolvenKit CLI);
- `python native\signatures.py` documents the game functions the native library uses (address, disassembly and a byte signature of each), and with `--check` finds them again after a game patch (needs capstone).

## Releasing

Pushing a tag `v*` (`v2.0`, for example) runs `.github\workflows\release.yml`, which builds the native library, packs the mod and publishes a release with `MenuMod-2.0.zip`.

## Licence

GPL-3.0, see [LICENSE](LICENSE).
