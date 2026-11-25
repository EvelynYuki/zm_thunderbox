#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\gametypes_zm\_zm_gametype;
#include maps\mp\zombies\_zm_utility;
#include maps\mp\zombies\_zm_weapons;
#include maps\mp\zombies\_zm_zonemgr;
#include maps\mp\_zm_b2_sniperexplosive_zm;

main()
{
	replaceFunc( getFunction( "maps/mp/zombies/_zm", "round_think" ), ::thunderbox_round_think );
	replaceFunc( getFunction( "maps/mp/zombies/_zm_weapons", "has_weapon_or_attachments" ), ::thunderbox_has_weapon_or_attachments );

	maps\mp\maptypes\_zm_usermap::setup_zombie_defaults();
	level.raygun2_included = 0;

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
	level.zombiemode_using_pack_a_punch = 1;
	level.zombiemode_reusing_pack_a_punch = 0;
	level.zombiemode_using_revive_perk = 1;
	level.zombiemode_using_juggernaut_perk = 1;
	level.zombiemode_using_marathon_perk = 1;
	level.zombiemode_using_doubletap_perk = 1;
	level.zombiemode_using_sleightofhand_perk = 1;
	level.zombiemode_using_tombstone_perk = 0;

	level.disable_fx_upgrade_aquired = true;
	level.fx_exclude_tesla_head_light = true;
	level.disable_fx_zmb_tranzit_shield_explo = true;

	level.culldist = 0;
	level.zombie_ai_limit = 24;

	setup_characters();
	maps\mp\maptypes\_zm_usermap::start_zombie_mode( "start_zone" );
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
	{
		self.score = 500000;
	}
}

thunderbox_post_zm_init()
{
	SetDvar( "magic_chest_movable", 0 );
	set_zombie_var( "below_world_check", -1500 );

	level.player_out_of_playable_area_monitor = true;
	level.player_too_many_weapons_monitor = true;
	level._use_choke_weapon_hints = true;
	level._use_choke_blockers = true;
	level.calc_closest_player_using_paths = false;
	level.zombie_melee_in_water = true;
	level.put_timed_out_zombies_back_in_queue = true;
	level.use_alternate_poi_positioning = true;

	level.legacy_cymbal_monkey = 1;
	maps\mp\zombies\_zm_weap_cymbal_monkey::init();
	maps\mp\_zm_b2_sniperexplosive_zm::init();
	
	level thread turn_on_perks();

	if ( getdvarint( "zombie_unlock_all" ) > 0 )
	{
		level.round_number = 100;
		level.first_round = 0;
	}

	// speedy gameplay
	level.zombie_move_speed = 75;
	for ( i = 1; i <= 70; i++ )
	{
		timer = level.zombie_vars["zombie_spawn_delay"];

		if ( timer > 0.08 )
		{
			level.zombie_vars["zombie_spawn_delay"] = timer * 0.95;
			continue;
		}

		if ( timer < 0.08 )
		{
			level.zombie_vars["zombie_spawn_delay"] = 0.08;
		}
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
	wait_network_frame();
	level notify( "marathon_on" );
	wait_network_frame();
	level notify( "Pack_A_Punch_on" );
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

thunderbox_has_weapon_or_attachments( weaponname )
{
	if ( self hasweapon( weaponname ) )
		return true;

	weaponname = get_base_name( tolower( weaponname ) );
	weapons = self getweaponslist( 1 );

	foreach ( weapon in weapons )
	{
		if ( get_base_name( tolower( weapon ) ) == weaponname )
			return true;
	}

	return false;
}

thunderbox_round_think( restart )
{
    if ( !isdefined( restart ) )
        restart = 0;

/#
    println( "ZM >> round_think start" );
#/
    level endon( "end_round_think" );

    if ( !( isdefined( restart ) && restart ) )
    {
        if ( isdefined( level.initial_round_wait_func ) )
            [[ level.initial_round_wait_func ]]();

        if ( !( isdefined( level.host_ended_game ) && level.host_ended_game ) )
        {
            players = get_players();

            foreach ( player in players )
            {
                if ( !( isdefined( player.hostmigrationcontrolsfrozen ) && player.hostmigrationcontrolsfrozen ) )
                {
                    player freezecontrols( 0 );
/#
                    println( " Unfreeze controls 8" );
#/
                }

                player maps\mp\zombies\_zm_stats::set_global_stat( "rounds", level.round_number );
            }
        }
    }

    setroundsplayed( level.round_number );

    for (;;)
    {
        maxreward = 50 * level.round_number;

        if ( maxreward > 500 )
            maxreward = 500;

        level.zombie_vars["rebuild_barrier_cap_per_round"] = maxreward;
        level.pro_tips_start_time = gettime();
        level.zombie_last_run_time = gettime();

        if ( isdefined( level.zombie_round_change_custom ) )
            [[ level.zombie_round_change_custom ]]();
        else
        {
            level thread maps\mp\zombies\_zm_audio::change_zombie_music( "round_start" );
            maps\mp\zombies\_zm::round_one_up();
        }

        maps\mp\zombies\_zm_powerups::powerup_round_start();
        players = get_players();
        array_thread( players, maps\mp\zombies\_zm_blockers::rebuild_barrier_reward_reset );

        if ( !( isdefined( level.headshots_only ) && level.headshots_only ) && !restart )
            level thread maps\mp\zombies\_zm::award_grenades_for_survivors();

        bbprint( "zombie_rounds", "round %d player_count %d", level.round_number, players.size );
/#
        println( "ZM >> round_think, round=" + level.round_number + ", player_count=" + players.size );
#/
        level.round_start_time = gettime();

        while ( level.zombie_spawn_locations.size <= 0 )
            wait 0.1;

        level thread [[ level.round_spawn_func ]]();
        level notify( "start_of_round" );
        recordzombieroundstart();
        players = getplayers();

        for ( index = 0; index < players.size; index++ )
        {
            zonename = players[index] get_current_zone();

            if ( isdefined( zonename ) )
                players[index] recordzombiezone( "startingZone", zonename );
        }

        if ( isdefined( level.round_start_custom_func ) )
            [[ level.round_start_custom_func ]]();

        [[ level.round_wait_func ]]();
        level.first_round = 0;
        level notify( "end_of_round" );
        level thread maps\mp\zombies\_zm_audio::change_zombie_music( "round_end" );
        uploadstats();

        if ( isdefined( level.round_end_custom_logic ) )
            [[ level.round_end_custom_logic ]]();

        players = get_players();

        if ( isdefined( level.no_end_game_check ) && level.no_end_game_check )
        {
            level thread maps\mp\zombies\_zm::last_stand_revive();
            level thread maps\mp\zombies\_zm::spectators_respawn();
        }
        else if ( 1 != players.size )
            level thread maps\mp\zombies\_zm::spectators_respawn();

        players = get_players();
        array_thread( players, maps\mp\zombies\_zm_pers_upgrades_system::round_end );

        level.round_number++;

        setroundsplayed( level.round_number );
        matchutctime = getutc();
        players = get_players();

        foreach ( player in players )
        {
            if ( level.curr_gametype_affects_rank && level.round_number > 3 + level.start_round )
                player maps\mp\zombies\_zm_stats::add_client_stat( "weighted_rounds_played", level.round_number );

            player maps\mp\zombies\_zm_stats::set_global_stat( "rounds", level.round_number );
            player maps\mp\zombies\_zm_stats::update_playing_utc_time( matchutctime );
        }

        maps\mp\zombies\_zm::check_quickrevive_for_hotjoin();
        level maps\mp\zombies\_zm::round_over();
        level notify( "between_round_over" );
        restart = 0;
    }
}