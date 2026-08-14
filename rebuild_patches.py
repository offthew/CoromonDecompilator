#!/usr/bin/env python3
"""
rebuild_patches.py — rebuild patched .lu files for Coromon 1.5.4 modloader.

The modloader port patches 2 files inside resource.car (require_core.lu and
require_specific.lu — the game's require lists with a tiny appended bootstrap
hook that loads the modloader). Their .lua sources (edited from the
decompiled game code) live in this folder; this script compiles them with the
bundled Lua 5.1 compiler (tools/luac5.1.exe, Win32 build — the Win64 build
emits size_t=8 and is INCOMPATIBLE with the game's bytecode) and copies the
results to the installer's Install/ folder.

NOTE: the title screen Mods button and mod-screen routing are NOT patched
into the car anymore. They are injected at runtime by the modloader itself
(Resources/mods/modLoader/modApi/uiHooks.lua), so no game screen source
(titleScreen.lu / menuBuilder.lu) is shipped or patched.

Usage:
    python rebuild_patches.py [source_dir] [installer_install_dir]

Defaults:
    source_dir            = patches/          (this folder)
    installer_install_dir = ../CoromodLoaderInstaller/Install/
"""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LUAC = os.path.join(HERE, "tools", "luac5.1.exe")
EXPECTED_HEADER = b"\x1bLuaQ\x00\x01\x04\x04\x04\x08\x00"

# patch sources -> car file names (dots, matching corona-archiver naming)
PATCHES = {
    "classes.require_core.lua": "classes.require_core.lu",
    "classes.require_specific.lua": "classes.require_specific.lu",
}


def main():
    src_dir = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "patches"))
    install_dir = os.path.abspath(
        sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, "..", "CoromodLoaderInstaller", "Install")
    )

    if not os.path.exists(LUAC):
        sys.exit(f"luac5.1.exe not found at {LUAC} — is the toolchain installed?")

    os.makedirs(install_dir, exist_ok=True)
    ok = True
    for src_name, out_name in PATCHES.items():
        src = os.path.join(src_dir, src_name)
        if not os.path.exists(src):
            print(f"SKIP (missing source): {src_name}")
            continue
        tmp = os.path.join(src_dir, out_name)
        subprocess.run([LUAC, "-o", tmp, src], check=True)
        with open(tmp, "rb") as f:
            header = f.read(12)
        if header != EXPECTED_HEADER:
            print(f"FAIL {src_name}: bad header {header.hex()} (wrong luac build?)")
            ok = False
            continue
        dst = os.path.join(install_dir, out_name)
        shutil.copy2(tmp, dst)
        os.remove(tmp)
        print(f"OK {src_name} -> {dst} ({os.path.getsize(dst)} bytes, header verified)")

    print("Done." if ok else "Done with errors.")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
