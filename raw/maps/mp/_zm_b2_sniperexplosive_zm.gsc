init()
{
    // registration
    precacheitem( "b2_t5_sniper_explosive_zm" );
    precacheitem( "b2_t5_sniper_explosive_upgraded_zm" );
    precacheitem( "b2_t5_sniper_explosive_bolt_zm" );
    precacheitem( "b2_t5_sniper_explosive_bolt_upgraded_zm" );

    // rumble precache
    precacherumble("b2_r_5cb951aa770fcde6");
    precacherumble("b2_r_76f601bc0c47562f");

    // bolt death
    level._effect["b2_scavenger_bolt_death_mist"] = loadfx( "b2_74fdaf7e_fx/maps/zombie/fx_zmb_coast_jackal_death" );
    level.zombie_weapons["b2_t5_sniper_explosive_zm"].default_attachment = "vzoom";

    // bolt death
    maps\mp\zombies\_zm_spawner::register_zombie_damage_callback( ::b2_scavenger_bolt_damage_response );
    // the damage callbacks only run for hits a zombie survives; a bolt that kills outright needs the death event
    maps\mp\zombies\_zm_spawner::register_zombie_death_event_callback( ::b2_scavenger_bolt_death_event );
    level thread b2_scavenger_bolt_on_player_connect();

    // thermal scope
    setdvar( "cg_infraredUseDefaultMaterial", "1" );
}

b2_scavenger_bolt_is_damage( mod )
{
    if ( !isdefined( mod ) || ( mod != "MOD_GRENADE" && mod != "MOD_GRENADE_SPLASH" ) )
    {
        return 0;
    }

    if ( !isdefined( self.damageweapon ) )
    {
        return 0;
    }

    return self.damageweapon == "b2_t5_sniper_explosive_bolt_zm" || self.damageweapon == "b2_t5_sniper_explosive_bolt_upgraded_zm";
}

b2_scavenger_bolt_damage_response( mod, hit_location, hit_origin, player, amount )
{
    if ( self b2_scavenger_bolt_is_damage( mod ) )
    {
        self.no_powerups = 1;
        self thread b2_scavenger_bolt_mist();
    }

    return 0;
}

b2_scavenger_bolt_death_event()
{
    if ( isdefined( self.b2_bolt_misted ) )
    {
        return;
    }

    if ( self b2_scavenger_bolt_is_damage( self.damagemod ) )
    {
        self.b2_bolt_misted = 1;
        origin = self gettagorigin( "J_SpineLower" );

        if ( !isdefined( origin ) )
        {
            origin = self.origin;
        }

        playfx( level._effect["b2_scavenger_bolt_death_mist"], origin );
    }
}

b2_scavenger_bolt_mist()
{
    self.b2_bolt_misted = 1;
    origin = self gettagorigin( "J_SpineLower" );

    if ( !isdefined( origin ) )
    {
        origin = self.origin;
    }

    playfx( level._effect["b2_scavenger_bolt_death_mist"], origin );

    if ( isdefined( self ) )
    {
        self dodamage( self.health + 1, self.origin );
    }
}

b2_scavenger_bolt_on_player_connect()
{
    for ( ;; )
    {
        level waittill( "connecting", player );
        player thread b2_scavenger_bolt_watch();
    }
}

b2_scavenger_bolt_watch()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "grenade_fire", grenade, weapname );

        if ( isdefined( grenade ) && ( weapname == "b2_t5_sniper_explosive_bolt_zm" || weapname == "b2_t5_sniper_explosive_bolt_upgraded_zm" ) )
        {
            grenade thread b2_scavenger_bolt_audio();
        }
    }
}

b2_scavenger_bolt_audio()
{
    self endon( "death" );
    self playsound( "b2_74fdaf7e_wpn_ubersniper_rampup" );
    wait 2.1;

    if ( isdefined( self ) )
    {
        self playsound( "b2_74fdaf7e_wpn_ubersniper_snapshot" );
    }
}
