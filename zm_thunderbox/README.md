## Setup
1. Open the `workspace` folder in the editor, set the game to `T6` and dump all of the fastfiles in this order:
    - `code_pre_gfx_zm.ff`
    - `code_post_gfx_zm.ff`
    - `common_zm.ff`
    - `ui_zm.ff`
    - `patch_ui_zm.ff`
    - `patch_zm.ff`
    - `zm_nuked.ff`
    - `zm_nuked_patch.ff`
    - `zm_transit.ff`
    - `zm_transit_patch.ff`
2. Create a `zone/all` folder in `workspace` and then copy all of your game's `.ipak` files into it.

## Building
1. Open `map_source/zm_thunderbox.map` and then go to the `Build` tab at the bottom and click on the `Compile` task, then `Bake Probes` for lighting.
2. Open `zone_source/zm_thunderbox.csv` and click the `Build` button.
3. Build the map's mod by running the `compile.py` script, then build Zi0's Scavenger mod and merge the two `mod.iwd` together.

## Credits
- Zi0 for porting the Scavenger to T6.