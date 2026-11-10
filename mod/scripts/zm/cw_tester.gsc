// zm_coldwatch tester tools. Nothing runs unless its dvar is set, so the file can ship in the mod.
//
//   set cw_testers 1      every player and bot: invulnerable, and .ignoreme so zombies never pick them as a target
//   set cw_bots <n>       add n test clients once the level is up
//   set cw_tour 1         move the host through the tour's viewpoints for screenshots
//   set cw_tour_mode cam  "cam" (default): camera API, no viewmodel; "player": setorigin/setplayerangles, frozen
//   set cw_tour_wait <s>  seconds per viewpoint (default 6)
//   set cw_tour_loop 1    start the tour again when it ends
//
// Logs "CW_VIEW <n> <name>" when a viewpoint is in place and "CW_VIEW done" at the end; a screenshot script outside the
// game keys off those lines. Logs "CW_TEST ..." status lines every 10 seconds.
#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\zombies\_zm_utility;

init()
{
	if ( getdvarint( "cw_testers" ) > 0 )
		level thread protect_connecting_players();

	if ( getdvarint( "cw_bots" ) > 0 )
		level thread add_bots( getdvarint( "cw_bots" ) );

	if ( getdvarint( "cw_tour" ) > 0 )
		level thread tour();

	if ( getdvarint( "cw_testers" ) > 0 || getdvarint( "cw_bots" ) > 0 )
		level thread status();
}

// ---- invulnerable, ignored testers ----------------------------------------------------------------------------

protect_connecting_players()
{
	for (;;)
	{
		level waittill( "connected", player );
		player thread protect_player();
	}
}

protect_player()
{
	self endon( "disconnect" );

	// the zombies scripts reset ignoreme (last stand, revive, spawning) and invulnerability on spawn,
	// so keep both applied rather than setting them once
	for (;;)
	{
		if ( isalive( self ) )
		{
			self enableinvulnerability();
			self.ignoreme = 1;
		}

		wait 0.5;
	}
}

add_bots( count )
{
	flag_wait( "initial_blackscreen_passed" );

	for ( added = 0; added < count; )
	{
		bot = addtestclient();

		if ( isdefined( bot ) )
		{
			added++;
			println( "CW_TEST: bot " + added + " added" );
		}

		wait 1;
	}
}

status()
{
	flag_wait( "start_zombie_round_logic" );
	println( "CW_TEST: round logic started, zones=" + level.zones.size + " spawners=" + level.zombie_spawners.size );

	for ( t = 10; ; t += 10 )
	{
		wait 10;
		zombies = getaiarray( level.zombie_team );
		players = get_players();
		ignored = 0;

		foreach ( p in players )
		{
			if ( is_true( p.ignoreme ) )
				ignored++;
		}

		println( "CW_TEST: t=" + t + " round=" + level.round_number + " zombies_alive=" + zombies.size + " players=" + players.size + " ignored=" + ignored );
	}
}

// ---- screenshot tour -----------------------------------------------------------------------------------------------

add_view( name, eye, target )
{
	view = spawnstruct();
	view.name = name;
	view.eye = eye;
	view.angles = vectortoangles( target - eye );
	level.cw_views[level.cw_views.size] = view;
}

define_views()
{
	level.cw_views = [];
	add_view( "yard_from_pad", ( -450, -300, 70 ), ( 100, 450, 60 ) );
	add_view( "yard_to_shed", ( -600, 0, 70 ), ( -1150, 520, 60 ) );
	add_view( "bunkhouse_west_face", ( -250, 420, 70 ), ( 96, 420, 80 ) );
	add_view( "mess", ( 180, 350, 84 ), ( 480, 600, 60 ) );
	add_view( "dormitory", ( 760, 650, 84 ), ( 560, 350, 50 ) );
	add_view( "shed_inside", ( -990, 400, 76 ), ( -1300, 640, 60 ) );
	add_view( "deck_from_gate", ( 300, -260, 20 ), ( 1100, -260, 40 ) );
	add_view( "lift_station", ( 700, -100, 20 ), ( 1150, -400, 60 ) );
	add_view( "cable_cars", ( 1150, -620, 40 ), ( 2100, -950, -500 ) );
	add_view( "valley_south", ( 0, -780, 70 ), ( 0, -6000, -2500 ) );
	add_view( "north_cliffs", ( 0, 950, 70 ), ( 0, 3000, 1500 ) );
	add_view( "west_road", ( -1300, -250, 70 ), ( -3000, -600, -300 ) );
	add_view( "sky_up", ( -450, -90, 70 ), ( -450, 600, 2500 ) );
	add_view( "overview", ( -1600, -1700, 900 ), ( 0, 0, 0 ) );
}

tour_host()
{
	for (;;)
	{
		foreach ( p in get_players() )
		{
			if ( !p istestclient() && isalive( p ) )
				return p;
		}

		wait 0.5;
	}
}

tour()
{
	flag_wait( "start_zombie_round_logic" );
	wait 3;
	define_views();
	mode = getdvar( "cw_tour_mode" );
	hold = getdvarfloat( "cw_tour_wait" );

	if ( hold <= 0 )
		hold = 6;

	host = tour_host();
	host endon( "disconnect" );
	host thread protect_player();
	host freezecontrols( 1 );
	host setclientuivisibilityflag( "hud_visible", 0 );
	host setclientdvar( "cg_draw2D", "0" );
	host setclientdvar( "cg_drawGun", "0" );
	camera = undefined;

	if ( mode != "player" )
	{
		camera = spawn( "script_model", level.cw_views[0].eye );
		camera setmodel( "tag_origin" );
		camera.angles = level.cw_views[0].angles;
		host camerasetposition( camera );
		host camerasetlookat();
		host cameraactivate( 1 );
	}

	for (;;)
	{
		for ( i = 0; i < level.cw_views.size; i++ )
		{
			view = level.cw_views[i];

			if ( isdefined( camera ) )
			{
				camera.origin = view.eye;
				camera.angles = view.angles;
				host camerasetposition( camera );
				host camerasetlookat();
			}
			else
			{
				// setorigin puts the feet there; the eye is 60 above them standing
				host setorigin( view.eye - ( 0, 0, 60 ) );
				host setplayerangles( view.angles );
			}

			wait 1.5; // let streaming and the view settle
			println( "CW_VIEW " + i + " " + view.name );
			wait hold;
		}

		println( "CW_VIEW done" );

		if ( getdvarint( "cw_tour_loop" ) <= 0 )
			break;
	}

	if ( isdefined( camera ) )
	{
		host cameraactivate( 0 );
		camera delete();
	}

	host freezecontrols( 0 );
	host setclientuivisibilityflag( "hud_visible", 1 );
	host setclientdvar( "cg_draw2D", "1" );
	host setclientdvar( "cg_drawGun", "1" );
}
