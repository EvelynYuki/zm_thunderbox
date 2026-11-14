// zm_thunderbox - thunderbox Station (T6 zombies usermap)
// Built on JezuzLizard's t6-map-templates usermap framework (maps/mp/maptypes/_zm_usermap).
// Zombies, weapons, perks and the box are Nuketown Zombies' assets.

#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\gametypes_zm\_zm_gametype;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\zombies\_zm_weapons;
#include maps\mp\zombies\_zm_zonemgr;

main()
{
	maps\mp\maptypes\_zm_usermap::setup_zombie_defaults();
	level.raygun2_included = 0; // the Nuketown assets carry no Ray Gun Mark II

	maps\mp\maptypes\_zm_usermap::include_powerups(); // zm/include_powerups.csv
	maps\mp\maptypes\_zm_usermap::include_fx(); // zm/include_fx.csv
	maps\mp\maptypes\_zm_usermap::add_zombie_weapons(); // zm/zm_weapons.csv

	level.enable_magic = getgametypesetting( "magic" );
	level._uses_sticky_grenades = 1;
	maps\mp\_sticky_grenade::init();
	level._melee_weapons = [];

	level.register_offhand_weapons_for_level_defaults_override = ::thunderbox_offhand_weapon_override;
	level._post_zm_overrides_func = ::thunderbox_post_zm_init;
	level.givecustomloadout = ::givecustomloadout;
	onplayerconnect_callback( ::thunderbox_connected );

	// perks the Nuketown assets carry
	level.zombiemode_using_pack_a_punch = 0;
	level.zombiemode_reusing_pack_a_punch = 0;
	level.zombiemode_using_revive_perk = 1;
	level.zombiemode_using_juggernaut_perk = 1;
	level.zombiemode_using_marathon_perk = 0;
	level.zombiemode_using_doubletap_perk = 1;
	level.zombiemode_using_sleightofhand_perk = 1;
	level.zombiemode_using_tombstone_perk = 0;

	level.disable_fx_upgrade_aquired = true;
	level.fx_exclude_tesla_head_light = true;
	level.disable_fx_zmb_tranzit_shield_explo = true;

	// setculldist() sets the far clip plane: any value cuts off the skybox model (tens of thousands of units out)
	// and the valley vista, which drew the sky black. 0 turns culling off, as the stock devgui does.
	level.culldist = 0;
	level.zombie_ai_limit = 24;

	setup_characters();
	thunderbox_setup_zones();
}

givecustomloadout( takeallweapons, alreadyspawned )
{
	self giveweapon( "knife_zm" );
	self give_start_weapon( 1 );
}

setup_characters()
{
	level.precachecustomcharacters = ::precache_team_characters;
	level.givecustomcharacters = ::give_team_characters;
	level.should_use_cia = randomint( 100 ) >= 50;
}

precache_team_characters()
{
	precachemodel( "c_zom_player_cdc_fb" );
	precachemodel( "c_zom_hazmat_viewhands_light" );
	precachemodel( "c_zom_player_cia_fb" );
	precachemodel( "c_zom_suit_viewhands" );
}

give_team_characters()
{
	if ( isdefined( level.hotjoin_player_setup ) && [[ level.hotjoin_player_setup ]]( "c_zom_suit_viewhands" ) )
		return;

	self detachall();
	self set_player_is_female( 0 );

	if ( !isdefined( self.characterindex ) )
	{
		self.characterindex = 1;

		if ( self.team == "axis" )
			self.characterindex = 0;
	}

	if ( self.characterindex == 0 || self.characterindex == 2 )
	{
		self setmodel( "c_zom_player_cia_fb" );
		self setviewmodel( "c_zom_suit_viewhands" );
		self.characterindex = 0;
	}
	else
	{
		self setmodel( "c_zom_player_cdc_fb" );
		self setviewmodel( "c_zom_hazmat_viewhands_light" );
		self.characterindex = 1;
	}

	self.voice = "american";
	self.skeleton = "base";
	self setmovespeedscale( 1 );
	self setsprintduration( 4 );
	self setsprintcooldown( 0 );
}

thunderbox_connected()
{
	if ( getdvarint( "zombie_unlock_all" ) > 0 )
		self.score = 500000;
}

thunderbox_setup_zones()
{
	level.zone_manager_init_func = ::thunderbox_zone_init;
	level.zones = [];

	init_zones = [];
	init_zones[0] = "start_zone";
	maps\mp\maptypes\_zm_usermap::start_zombie_mode( init_zones );
}

thunderbox_zone_init()
{
	add_adjacent_zone( "start_zone", "lodge_zone", "yard_to_lodge" );
	add_adjacent_zone( "lodge_zone", "lift_zone", "lodge_to_lift" );
	add_adjacent_zone( "start_zone", "lift_zone", "yard_to_lift" );
	add_adjacent_zone( "start_zone", "shed_zone", "yard_to_shed" );
}

thunderbox_magicbox_init()
{
	level.chests = [];
	level.chests[level.chests.size] = getstruct( "start_chest", "script_noteworthy" );
	level.chests[level.chests.size] = getstruct( "lift_chest", "script_noteworthy" );
	level.chests[level.chests.size] = getstruct( "shed_chest", "script_noteworthy" );
	maps\mp\zombies\_zm_magicbox::treasure_chest_init( "start_chest" );
}

thunderbox_post_zm_init()
{
	maps\mp\maptypes\_zm_usermap::post_zm_init_overrides();

	level.legacy_cymbal_monkey = 1;
	maps\mp\zombies\_zm_weap_cymbal_monkey::init();
	
	flag_wait( "initial_blackscreen_passed" );
	thunderbox_magicbox_init();
	level thread turn_on_perks();

	// the saddle is at z 0 and the valley floor 3 300 below it
	set_zombie_var( "below_world_check", -1500 );

	if ( getdvarint( "zombie_unlock_all" ) > 0 )
	{
		level.round_number = 15;
		level.first_round = 0;
	}
}

turn_on_perks()
{
	flag_wait( "start_zombie_round_logic" );
	wait 1;

	level notify( "revive_on" );
	wait_network_frame();
	level notify( "doubletap_on" );
	wait_network_frame();
	level notify( "juggernog_on" );
	wait_network_frame();
	level notify( "sleight_on" );
}

thunderbox_offhand_weapon_override()
{
	register_lethal_grenade_for_level( "frag_grenade_zm" );
	level.zombie_lethal_grenade_player_init = "frag_grenade_zm";
	register_lethal_grenade_for_level( "sticky_grenade_zm" );

	register_tactical_grenade_for_level( "cymbal_monkey_zm" );
	level.zombie_tactical_grenade_player_init = undefined;

	register_melee_weapon_for_level( "knife_zm" );
	level.zombie_melee_weapon_player_init = "knife_zm";
	level.zombie_equipment_player_init = undefined;
}
