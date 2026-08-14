# Coromon Decompilation Tutorial
**⚠️ Support the game and buy it ⚠️**

**If you need help or want to discuss Coromon modding, feel free to join the [CoroModding Discord.](https://discord.gg/ACAab72bHV)**

This repository provides a script that can be used to decompile Coromon game files. The script works on Windows, Linux, and macOS and requires Python 3.8 or later, Unluac 5.1, Corona Archiver, and Java.

## Prerequisites

- [Python 3.8 or later](https://www.python.org/downloads/)
- [unluac 5.1](https://sourceforge.net/projects/unluac/) (included in the release)
- [Corona Archiver](https://github.com/0BuRner/corona-archiver) (included in the release)
- [Java](https://www.java.com/en/download/)

## Getting Started

1. Download the [latest release](https://github.com/offthew/CoromonDecompilator/releases/tag/v1) and unzip it.
2. Copy `resource.car` located in `SteamPath/steamapps/common/Coromon/Resources` to the `CoromonDecompilator` folder.
3. Run the script using one of the following methods:

   - **Windows**: Double-click `runMeWin.bat`.
   - **Linux/macOS**: Open a terminal, navigate to the `CoromonDecompilation` folder, and run `./runMeLinuxMacOS.sh`.
4. The decompiled files will be located in the `Decompilated` folder.

## Rebuilding patched files (1.5.4-port branch)

The `1.5.4-port` branch adds the **rebuild half** of the workflow: after decompiling and editing the game's Lua, you need to recompile to bytecode and swap the files back into `resource.car`.

The game uses **stock Lua 5.1 bytecode** (`\x1bLuaQ`, little-endian, 4-byte int/size_t, 8-byte number). The bundled compiler is:

- `tools/luac5.1.exe` — Win32 Lua 5.1.5 compiler (LuaBinaries). **Do not use the Win64 build** — it emits `size_t = 8` and the game rejects the bytecode (`04 08 04 08 00` vs the required `04 04 04 08 00`).

To rebuild the CoroModLoader 1.5.4 bootstrap hooks (sources in `patches/`, output to `../CoromodLoaderInstaller/Install/`):

```bat
python rebuild_patches.py
```

Each output `.lu` is header-verified against the game's expected bytecode signature. The script maps:

| patch source (patches/) | car file |
|---|---|
| `classes.require_core.lua` | `classes.require_core.lu` |
| `classes.require_specific.lua` | `classes.require_specific.lu` |

## Clean-room installer (why only 2 files)

The installer patches **only** the two files above — the game's require lists with
a tiny appended bootstrap hook that loads the modloader. Everything else runs
from `Resources/mods/modLoader/` as plain Lua, so **no decompiled game source is
patched or shipped**:

- The title-screen **Mods button** is injected at runtime by the modloader
  (`modApi/uiHooks.lua`, in the [CoroModLoader](https://github.com/offthew/CoroModLoader)
  repo): it wraps `titleScreen.new`, builds a native-looking button with the
  game's own UI builders, and splices it into the title screen's button
  navigation.
- Mod screens are opened through the game's **unmodified** menu system: a
  require mapper routes `classes.interface.screens.modLoader.*` to
  `resources.mods.modLoader.*`, so `menu:showScreen` handles history, back and
  transitions natively.

The old 1.5.4-port patch sources for `titleScreen.lua` / `menuBuilder.lua`
(full copies of decompiled game screens) were **removed from this repo** — they
are not needed anymore and can't be published.

## Credits

- [unluac.jar](https://sourceforge.net/projects/unluac/)
- [Corona Archiver](https://github.com/0BuRner/corona-archiver)
- Special thanks to [Coromon](https://coromon.com) and their [Discord community](https://discord.gg/H2byTXd))
