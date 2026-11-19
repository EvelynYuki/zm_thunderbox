import os
import shutil
import zipfile

MAP_NAME = "zm_thunderbox"
CWD = os.path.dirname(os.path.abspath(__file__))
LOCALAPPDATA = os.environ.get("LOCALAPPDATA") or ""
PLUTO_MODS_DIR = os.path.join(LOCALAPPDATA, "Plutonium-oldstable", "storage", "t6", "mods")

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

    print("Created mod.iwd")

def copy_to_pluto():
    pluto_mod_folder = os.path.join(PLUTO_MODS_DIR, MAP_NAME)

    # remove the old mod folder, then recreate it
    if os.path.exists(pluto_mod_folder):
        shutil.rmtree(pluto_mod_folder)
    os.makedirs(pluto_mod_folder)

    for name in ("mod.iwd", "mod.json"):
        shutil.copyfile(os.path.join(CWD, name), os.path.join(pluto_mod_folder, name))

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