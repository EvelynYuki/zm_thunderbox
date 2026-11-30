import argparse
import os
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
MAP = "zm_thunderbox"
WORKSPACE = os.path.join(HERE, "workspace")
RAW_IWD = os.path.join(HERE, "raw")
MOD = os.path.join(HERE, "mod")

CLI = os.environ.get("THUNDERBOX_PLUTONIUMED_CLI", r"E:\\CoD\\Projects\\T6\\PlutoniumEditor\\PlutoniumEd.Cli.exe")
PLUTONIUM = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Plutonium-oldstable", "storage", "t6")
USERMAP = os.path.join(PLUTONIUM, "usermaps", MAP)
GAME_PATHS = os.path.join(PLUTONIUM, "raw", "maps", "mp", f"{MAP}.d3dbsp.paths")

STEPS = ["compile", "zone", "oat", "mod", "deploy"]

def run(command, cwd):
    print(f"\n> {' '.join(command)}", flush=True)
    started = time.time()
    result = subprocess.run(command, cwd=cwd)
    if result.returncode != 0:
        sys.exit(f"Failed ({result.returncode}): {' '.join(command)}")
    print(f"  done in {time.time() - started:.0f}s", flush=True)

def cli(*args):
    run([CLI, *args], WORKSPACE)   # the workspace is the CLI's search path when it runs from there

def copy_if_changed(source, target):
    if not os.path.exists(source):
        sys.exit(f"Missing: {source}")
    if os.path.exists(target) and os.path.getsize(target) == os.path.getsize(source) \
            and os.path.getmtime(target) >= os.path.getmtime(source):
        print(f"  up to date: {target}")
        return
    os.makedirs(os.path.dirname(target), exist_ok=True)
    shutil.copy2(source, target)
    print(f"  copied {os.path.basename(source)} -> {os.path.dirname(target)}")

def step_compile():
    map_source = os.path.join("map_source", f"{MAP}.map")
    bsp = os.path.join("maps", "mp", f"{MAP}.d3dbsp")
    # compiled over the last compiled map, which is what lets it keep that map's reflection probe bake
    cli("+compilemap", map_source, bsp, "--game", "t6")
    cli("+lightmap", bsp)
    cli("+connectpaths", bsp)

def step_zone():
    cli("+buildzone", MAP, "--game", "t6")

def step_oat(sounds):
    if sounds or not os.path.exists(os.path.join(MOD, "soundbank", "zmb_thunderbox.all.aliases.csv")):
        run([sys.executable, "make_aliases.py"], MOD)
    run([sys.executable, "build.py"], MOD)

def step_mod():
    # the game writes the path nodes' connections when it first loads a map; the mod carries the newest
    if os.path.exists(GAME_PATHS):
        copy_if_changed(GAME_PATHS, os.path.join(RAW_IWD, "maps", "mp", f"{MAP}.d3dbsp.paths"))
    run([sys.executable, "compile.py"], RAW_IWD)

def step_deploy():
    for extension in (".ff", ".ipak"):
        copy_if_changed(os.path.join(WORKSPACE, "zone", MAP + extension), os.path.join(USERMAP, MAP + extension))

def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--skip", action="append", choices=STEPS, default=[], help="a step to leave out")
    parser.add_argument("--sounds", action="store_true", help="rebuild the sound bank's alias list first")
    args = parser.parse_args()

    started = time.time()
    actions = {
        "compile": step_compile,
        "zone": step_zone,
        "oat": lambda: step_oat(args.sounds),
        "mod": step_mod,
        "deploy": step_deploy,
    }
    for step in STEPS:
        if step in args.skip:
            print(f"\n=== {step}: skipped")
            continue
        print(f"\n=== {step}")
        actions[step]()
    print(f"\nBuilt and deployed {MAP} in {time.time() - started:.0f}s.")

if __name__ == "__main__":
    main()