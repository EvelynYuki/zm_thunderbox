// zm_thunderbox - client script
#include clientscripts\mp\_utility;
#include clientscripts\mp\zombies\_zm_weapons;
#include clientscripts\mp\zombies\_zm_utility;
#include clientscripts\mp\_music;
#include clientscripts\mp\_ambientpackage;

main()
{
	clientscripts\mp\maptypes\_zm_usermap::setup_zombie_defaults();
	level.raygun2_included = 0; // the Nuketown assets carry no Ray Gun Mark II

	clientscripts\mp\maptypes\_zm_usermap::include_weapons(); // zm/zm_weapons.csv
	clientscripts\mp\maptypes\_zm_usermap::include_powerups(); // zm/include_powerups.csv
	clientscripts\mp\maptypes\_zm_usermap::include_fx(); // zm/include_fx.csv

	level.zombiemode_using_pack_a_punch = 1;
	level.zombiemode_reusing_pack_a_punch = 0;
	level.zombiemode_using_revive_perk = 1;
	level.zombiemode_using_juggernaut_perk = 1;
	level.zombiemode_using_marathon_perk = 1;
	level.zombiemode_using_doubletap_perk = 1;
	level.zombiemode_using_sleightofhand_perk = 1;
	level.zombiemode_using_tombstone_perk = 0;

	// cold blue eyes for the station's dead
	level._override_eye_fx = level._effect["blue_eyes"];

	clientscripts\mp\maptypes\_zm_usermap::start_zombie_mode();
	thunderbox_ambience();

	level.legacy_cymbal_monkey = 1;
	clientscripts\mp\zombies\_zm_weap_cymbal_monkey::init();

	thread thunderbox_music();

	waitforclient( 0 );
	println( "*** Client : '" + level.script + "' map running..." );
}

// reverb presets come from zmb_thunderbox.all; the map's "ambient_package" trigger switches the room
thunderbox_ambience()
{
	declareambientroom( "outdoor", 1 );
	setambientroomreverb( "outdoor", "socotra_outdoor", 1, 1 );
	setambientroomcontext( "outdoor", "ringoff_plr", "outdoor" );

	declareambientroom( "thunderbox_room" );
	setambientroomreverb( "thunderbox_room", "socotra_mediumroom", 1, 1 );
	setambientroomcontext( "thunderbox_room", "ringoff_plr", "indoor" );
}

// the zombies round scripts switch to these music states; an undeclared one asserts in _music::updatemusic
thunderbox_music()
{
	declaremusicstate( "WAVE" );
	musicalias( "null", 1 );
	declaremusicstate( "EGG" );
	musicalias( "null", 1 );
	declaremusicstate( "SILENCE" );
	musicalias( "null", 1 );
}
