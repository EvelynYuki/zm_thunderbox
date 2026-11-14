# zm_coldwatch - hand-off notes (2026-11-08, late)

## State
All art passes ran. The map compiles lit, builds, and runs in a VISIBLE Plutonium-oldstable LAN client: it renders with
Downhill's and Nuketown's textures, the Downhill skybox draws, round 1 starts, zombies rise and walk the paths.
Tour screenshots of 14 viewpoints: map_source/zm_coldwatch_tour/ (with the run/tour/capture scripts).

## Fixed
- Client crash 0x00B05BA4 (XModelGetName from CScr_GetWeaponModel): raygun_mark2_zm was in zm/zm_weapons.csv but not in
  the zone. Removed; level.raygun2_included = 0 in both level scripts.
- Black sky and white/untextured Downhill props: the zone had no ipak list, so images streamed from other maps' ipaks
  never loaded. keyvaluepairs/zm_coldwatch.json (zone line keyvaluepairs,zm_coldwatch) now reads zm_nuked, mp, dlc1,
  base, lowmip, code_post_gfx_mp, common_mp, dlczm0. Ipaks are deduplicated: Downhill's images are in mp + dlc1.
  Hash = Com_HashKey (sum c*(i+119), then v^((v^(v>>10))>>10)); ipak_read 114113, ipak_write 132178,
  namespace = hash of the zone name (zm_coldwatch 159067).
- level.culldist = 0 (no far-plane cull; the stock devgui uses 0 to disable).
- Client music assert: WAVE/EGG/SILENCE music states declared in clientscripts/mp/zm_coldwatch.csc.
- Terrain base material, decal lightmaps, MP-only-techset props: as before (palette file, fix_patch_lightmaps.py).

## Tester tools (mods/zm_coldwatch/scripts/zm/cw_tester.gsc, raw, dvar-gated)
cw_testers 1 (invulnerable + .ignoreme kept applied on every player and bot), cw_bots <n>, cw_tour 1 (camera API tour of
14 viewpoints; cw_tour_mode player uses setorigin/setplayerangles), cw_tour_wait <s>, cw_tour_loop 1.
"CW_VIEW <n> <name>" lines drive tour_capture.ps1, which PrintWindow-captures the client into tour\<n>_<name>.png.

## Open problems (next)
1. FIXED black models: mlv/ boulders, cliff wall 01, chalet end table swapped to plain versions; mlv/dh_chalet_dresser
   -> p6_zm_nuked_dresser_02; mlv/dh_tent_01 deleted (no plain version); the five scaled mlv/dh_rocks_snow_cliff_wall_04
   replaced by dh_rocks_snow_cliff_wall_02_bottom at scale 2.5. mlv/foliage_tree_pine_snow_tall stays mlv: the plain
   pine's canopy materials need mc_unlit_alphatest_z9e9w665, which is not in the workspace (dangling techset reference).
   Left: thin black streaks on some distant pine trunks (mlv pine far LOD), two mlv/dh_vending_machine01 (render fine).
2. Steep terrain rock (intro_mountain_snowrockplate1) still stretches in vertical stripes on the north slope.
3. Client script error x4: _zm_weapons::wallbuy_player_connect -> spawn_weapon_model -> useweaponmodel with an undefined
   weapon index.
4. Server script errors in codesetplayerstateclientfield (seen with test clients; stack not yet read).
5. The "Round" HUD text and join messages still show during the tour (cg_draw2D 0 does not hide them all).
6. vision/default_night.vision and lightdef mrt are requested but missing (template_common_zm carries them).

## Pipeline
compile (lit, fast) -> map_build (ff lands in %LOCALAPPDATA%\Plutonium\storage\t6\usermaps\zm_coldwatch) ->
run_client.ps1 copies it into Plutonium-oldstable\storage\t6\mods\zm_coldwatch and starts a visible LAN client
(fs_game mods/zm_coldwatch, zstandard dvars, g_connectpaths 1, cw_testers 1, cw_bots 1, cw_tour 1). Raw scripts are packed
into scriptparsetree/*.json by pack_scripts.py; gametype overrides are loose in the mod folder. Path nodes: 225.
