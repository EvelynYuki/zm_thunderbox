# zm_coldwatch - Coldwatch Station (T6 zombies, small test map)

Game: T6 (Black Ops II, Plutonium). Map path: map_source/zm_coldwatch.map. Gametype: zstandard (survival), location "coldwatch".
Purpose: a small but finished map that proves the PlutoniumEd -> Plutonium zombies pipeline, built through every pass.
Assets: Nuketown Zombies (zm_nuked: zombies, weapons, perks, box, doors) + Downhill (mp_downhill: snow ground, pines, rocks, lift station, cable car, snowcat, signs).

## 1. Story
Coldwatch is a seismic and weather station on a saddle above an Alpine ski valley, run by a private research foundation.
In the autumn the glaciologists cored something out of the ice under the north cliffs; by mid-winter the night shift had
stopped answering the radio. The last staff tried to evacuate down the cable car: the car stalled halfway out over the
valley and still hangs there, its door open. What lies about: crates of ice cores and sample cases, a tipped snowcat in
the access road, sandbags and plywood nailed over the bunkhouse windows, blood trails in the snow towards the lift
station, an abandoned helicopter landing pad with a torn windsock, emergency flares burnt out on the pad.
A player should feel cut off: wind, snow, a dark valley below with the town's lights far off, nowhere to run but in a loop.

## 2. Setting
French Alps, about 2 400 m, deep midwinter, dusk turning to night (sun low in the south west, cold blue ambient, warm
sodium lamps at the buildings), light steady snowfall and blowing snow, no rain.
Lie of the land: a ridge saddle. The ground rises steeply to rock cliffs and a snow peak on the north; the playable
saddle is a gently uneven shelf (relief about 40 units) with the yard levelled for the helipad; to the south and east it
falls away in a steep slope to the valley 3 000+ units below; to the west the access road climbs up out of a cutting.
The edge of the high place shows the drop and the valley under it.

## 3. The playable area
Small map, about 2 700 x 1 900 units (not square). Outline polygon (x, y), clockwise from the north west:
(-1400, 700) (-700, 980) (200, 1000) (900, 820) (1350, 400) (1300, -380) (700, -900) (-300, -820) (-900, -560) (-1400, -150).
Floor heights: helipad yard 0; bunkhouse floor 16 (on its pad, two steps up); lift platform -48 (a ramp and steps down
from the yard); generator shed floor 8.

Zombies layout (zones replace multiplayer lanes; the "three lanes" are the training loop's three legs):
- **start_zone - Helipad Yard** (outdoor, about 1 000 x 800, centre west, x -900..100, y -500..400). The landing pad
  (painted H, a torn windsock), crates of ice cores, the tipped snowcat at its west road mouth. Players start here.
  Wall-buys: M14 (m14_zm, 500) and Olympia (rottweil72_zm, 500). Mystery box start (start_chest).
- **lodge_zone - Bunkhouse** (indoor, one storey, about 700 x 450, north east of the yard, x 100..800, y 250..700, ceiling 144).
  Two rooms: a mess with tables and a dormitory with bunks, a corridor of lockers. Door from the yard: 750.
  Quick Revive inside, MP5 wall-buy (mp5k_zm, 1000). Its east door leads out to the lift platform (loop leg).
- **lift_zone - Lift Station** (outdoor platform, about 700 x 600, south east, x 300..1250, y -700..150, at -48).
  The set piece: the cable car station (chairlift station building, bull wheel, cable) with the stalled cable car
  hanging over the valley past the edge. Juggernog and Speed Cola here, AK74u wall-buy (ak74u_zm, 1200),
  box location 2 (lift_chest). Joined to the yard by a gate (debris of crates, 1000) and to the bunkhouse by its back
  door (750): yard -> bunkhouse -> lift -> yard is the loop.
- **shed_zone - Generator Shed** (small indoor, about 400 x 320, west, x -1350..-950, y 350..680). Reached from the yard by a
  door (1250). Double Tap, box location 3 (shed_chest), the station's generator (dh_generator). Power is on from the
  start (no switch) for this test map.
Asymmetry: the yard is open and flat, the bunkhouse is tight and indoor, the lift platform is long, lower and edged by the
drop, the shed is a dead-end reward room. The middle of the loop is not on the map's centre line.
Landmarks: the stalled cable car (set piece, seen from the yard and the lift), the radio mast on the north rocks above
the bunkhouse (skyline), the snowcat at the road mouth (west), the helipad H.
Zombie spawning: risers (riser_location) in the snow of every zone, 4 to 8 per zone, away from wall-buys and perks;
the zones are info_volume brushes named for the zone. Path nodes every 128 to 160 over all walkable ground and through doors.
Player spawns: 4 initial_spawn_points on the pad; player_respawn_point per zone.

## 4. The surroundings
- **North**: within 2 000 the slope climbs from the bunkhouse's back wall to snow-covered rock cliffs (cliff wall and
  peak models) 400 to 900 units high, a radio mast with guy wires on a spur; middle distance the snow peak; horizon the
  higher ridges. Boundary: the steep rocks themselves (clip on top), seen past and over.
- **East**: the lift platform ends at the station's railing over the drop; the cable runs out east and down into the
  valley with the stalled car hanging about 600 out; middle distance lift towers on the opposite slope; horizon far
  peaks (vista mountain models). Boundary: railing + clip, trigger_hurt below.
- **South**: the long view that names the place: the slope falls from a snow lip and fence of orange plastic snow fence
  to a pine forest and the ski valley 3 000 below, a village's lights on the valley floor, mountains across it.
  Boundary: the plastic snow fence and drift at the lip, clip, trigger_hurt below.
- **West**: the access road in its cutting, blocked by the tipped snowcat, an avalanche barrier and drifts; pines on the
  road banks; the road bends out of sight downhill. Boundary: the snowcat, drift and rock banks, clip.
- Above: overcast sky, snowfall FX; below: the valley.

## 5. The ground
Terrain with map_terrain: playable shelf of uneven snow (relief 40) on a saddle, yard pad flattened at z 0 (the helipad
slab on it), bunkhouse pad 16, shed pad 8, lift platform pad -48 with a ramp from the yard, the road cutting down to the
west at a 10% grade, north slopes rising to 900, south and east slopes falling 3 000+ to the valley floor, valley floor
broad and gently rolling with the far ridges rising round it, terrain to about 40 000 a side.
Materials: base dh_snow_powder_01, blends dh_snow_powder_02_blend / dh_snow_powder_flat_01_blend over the flats,
dh_snow_footprints_01_blend and dh_snow_packed_ski_marks_01_blend on the trodden paths, gravel_snow on the road,
mtl_dh_rocks_snow_cliff_wall_* rock on the steep north slopes. Made-flat ground: yard pad (0, concrete helipad slab),
bunkhouse pad (16), shed pad (8), lift platform (-48, metal grating dh_metal_grate_snow_01 and concrete).

## 6. The palette
- Ground: dh_snow_powder_01, dh_snow_powder_02_blend, dh_snow_powder_flat_01_blend, dh_snow_footprints_01_blend,
  gravel_snow; rock mtl_dh_rocks_snow_cliff_wall_01..05.
- Walls: metal_wall_ribbed_snow and dh_metal_slat_wall_01_snow outside (the station's prefabricated blue grey sheds),
  wood (dh_wood_teak_trim_snow_01) trims, concrete plinths; inside painted plaster and wood from the Nuketown set.
- Roofs: metal ribbed roofs with snow caps (mlv/dh_cabin_roof_snow), snow_wall_1 on drifts.
- Decals: rus_dec_snow_grunge, dh_snow_edge_scrape_01, dh_snow_clumps_01, blood decals from zm_nuked.
- Props: dh_generator, dh_cable_car, mlv/dh_chairlift_station, dh_gondola_bullwheel, dh_lift_support_*, dh_snow_pile_*,
  mlv/foliage_tree_pine_snow_tall, dh_foliage_tree_snow_covered_2, dh_rocks_snow_*, dh_danger_sign_*, dh_avalanche_sign_*,
  dh_trail_marker_*, dh_light_post, dh_hanging_light_off, dh_wall_light_01, dh_external_heater, dh_barrier,
  dh_bed, mlv/dh_cabin_table_wood, dh_locker_door, dh_backpack_*, mlv/dh_tent_01, snowcat (veh_t6_dlc_snowcat), dh_snowman.
  Zombies set (zm_nuked): perk machines, magic box, wall-buy chalk, zombie doors and debris.
Motif: orange plastic snow fence (dh_snow_plastic_fence) and red trail-marker poles everywhere the station marked a path.
