# zm_coldwatch
First custom zombies map created for T6 using the Plutonium Editor (PlutoniumEd).

## Setup
1. Create two workspaces that contain base game assets:
    - `ZM_BASE_ASSETS`, open it using PlutoniumEd, set the game to `T6` and then dump these fastfiles in this exact order:
        1. `code_pre_gfx_zm.ff`
        1. `code_post_gfx_zm.ff`
        1. `common_zm.ff`
        1. `ui_zm.ff`
        1. `patch_ui_zm.ff`
        1. `patch_zm.ff`
    - `ZM_NUKED_DOWNHILL`, open it using PlutoniumEd, set the game to `T6` and then dump these fastfiles in this exact order:
        1. `zm_nuked.ff`
        1. `zm_nuked_patch.ff`
        1. `mp_downhill.ff`
1. Open the `workspace` folder for the map, set the game to `T6` and then import ALL of the assets from `ZM_BASE_ASSETS` and `ZM_NUKED_DOWNHILL` in that exact order.
1. Create a `zone/all` folder in `workspace` and then copy all of your game's `.ipak` files into it. 

Optional:
- Go to Settings, and disable automatic copying of fastfiles to the Plutonium installation directory. You should only do this if you have a different Plutonium installation folder, such as `Plutonium-staging` for test builds.

## Building
1. Open `map_source/zm_coldwatch.map` and then go to the `Build` tab at the bottom and click on the `Compile` task.
1. Open `zone_source/zm_coldwatch.csv` and click the `Build` button.
1. Build the mod by running the `compile.py` script.

## Disclaimer
The map was initially designed by Claude, however after the initial map was created I realized that it might be better to do this by hand, so anything after the initial commit is human made.