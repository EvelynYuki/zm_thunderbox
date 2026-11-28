import os
import shutil
import zipfile

MAP_NAME = "zm_thunderbox"
CWD = os.path.dirname(os.path.abspath(__file__))
LOCALAPPDATA = os.environ.get("LOCALAPPDATA") or ""
PLUTO_MODS_DIR = os.path.join(LOCALAPPDATA, "Plutonium-oldstable", "storage", "t6", "mods")

# UI scripts the mod changes: copy a file from dev-resources/t6-lua-scripts/ZM into ui/ or ui_mp/ here, at the same
# path (ui_mp/t6/zombie/selectmapzombie.lua, ...), edit it, and it goes into mod.iwd at that path
LUA_FOLDERS = ["ui", "ui_mp"]

# what oat_mod/build.py makes: mod.ff and the sound banks go beside mod.iwd, and its own mod.iwd (the
# Scavenger's images and the load screen) is merged into ours, since a mod has one of each
OAT_OUT = os.path.join(CWD, "..", "oat_mod", "zone_out", "mod")

IWD_FILES = [
    "maps\\mp\\zm_thunderbox.gsc",
    "clientscripts\\mp\\zm_thunderbox.csc",

    "maps\\mp\\gametypes_zm\\zclassic.gsc",
    "maps\\mp\\gametypes_zm\\zstandard.gsc",

    "maps\\mp\\maptypes\\_zm_usermap_utility.gsc",
    "maps\\mp\\maptypes\\_zm_usermap.gsc",
    "maps\\mp\\teams\\_teamset_cdc.gsc",

    "clientscripts\\mp\\maptypes\\_zm_usermap_utility.csc",
    "clientscripts\\mp\\maptypes\\_zm_usermap.csc",
    "clientscripts\\mp\\_teamset_cdc.csc",

    "clientscripts\\mp\\gametypes\\zclassic.csc",
    "clientscripts\\mp\\gametypes\\zstandard.csc",

    "maps\\mp\\_zm_b2_sniperexplosive_zm.gsc",
    "maps\\mp\\zm_thunderbox.d3dbsp.paths",
]

def create_mod_iwd():
    print("Building mod.iwd")
    iwd_path = os.path.join(CWD, "mod.iwd")

    with zipfile.ZipFile(iwd_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for rel_path in IWD_FILES:
            source_path = os.path.join(CWD, rel_path)

            if not os.path.exists(source_path):
                print(f"Warning: file for mod.iwd not found: \"{source_path}\"")
                continue

            zf.write(source_path, arcname=rel_path)
            print(f"Added \"{rel_path}\"")

        written = {name.replace("\\", "/").lower() for name in zf.namelist()}
        for folder in LUA_FOLDERS:
            for dirpath, _, files in os.walk(os.path.join(CWD, folder)):
                for name in files:
                    if not name.lower().endswith(".lua"):
                        continue
                    rel_path = os.path.relpath(os.path.join(dirpath, name), CWD)
                    zf.write(os.path.join(dirpath, name), arcname=rel_path)
                    written.add(rel_path.replace("\\", "/").lower())
                    print(f"Added \"{rel_path}\"")

        oat_iwd = os.path.join(OAT_OUT, "mod.iwd")
        if os.path.exists(oat_iwd):
            with zipfile.ZipFile(oat_iwd) as oat:
                merged = 0
                for entry in oat.infolist():
                    if entry.filename.replace("\\", "/").lower() in written or entry.is_dir():
                        continue
                    zf.writestr(entry, oat.read(entry))
                    merged += 1
            print(f"Merged {merged} files from oat_mod's mod.iwd")
        else:
            print(f"Warning: oat_mod's mod.iwd not found, run oat_mod/build.py: \"{oat_iwd}\"")

    print("Created mod.iwd")

def copy_to_pluto():
    pluto_mod_folder = os.path.join(PLUTO_MODS_DIR, MAP_NAME)

    # remove the old mod folder, then recreate it
    if os.path.exists(pluto_mod_folder):
        shutil.rmtree(pluto_mod_folder)
    os.makedirs(pluto_mod_folder)

    for name in ("mod.iwd", "mod.json"):
        shutil.copyfile(os.path.join(CWD, name), os.path.join(pluto_mod_folder, name))

    # launch configs: "exec zm_thunderbox" starts Classic with the map's own start location set
    for name in sorted(os.listdir(CWD)):
        if name.endswith(".cfg"):
            shutil.copyfile(os.path.join(CWD, name), os.path.join(pluto_mod_folder, name))
            print(f"Copied \"{name}\"")

    if os.path.isdir(OAT_OUT):
        for name in sorted(os.listdir(OAT_OUT)):
            if name == "mod.ff" or name.endswith((".sabl", ".sabs")):
                shutil.copyfile(os.path.join(OAT_OUT, name), os.path.join(pluto_mod_folder, name))
                print(f"Copied \"{name}\"")

def main():
    print("")
    os.chdir(CWD)

    # we have to put certain files in an iwd, otherwise the map just explodes
    create_mod_iwd()

    # for convenience purposes, copy it to the mods folder automatically
    copy_to_pluto()

    print(f"\nCopied mod files to \"{os.path.join(PLUTO_MODS_DIR, MAP_NAME)}\".")

if __name__ == "__main__":
    main()