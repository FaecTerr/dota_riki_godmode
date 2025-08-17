if P_Cache == nil then
    P_Cache = class({})
end

function P_Cache:Init( context )
	--[[
		Precache things we know we'll use.  Possible file types include (but not limited to):
			PrecacheResource( "model", "*.vmdl", context )
			PrecacheResource( "soundfile", "*.vsndevts", context )
			PrecacheResource( "particle", "*.vpcf", context )
			PrecacheResource( "particle_folder", "particles/folder", context )
	]]
	
	PrecacheItemByNameAsync( "item_tombstone", function( item ) end )
	PrecacheItemByNameAsync( "item_bones", function( item ) end )
	
	local list = 
  	{  		
  		model = 
  		{
  			"models/props_gameplay/lantern/lantern_of_sight.vmdl",	
  			"models/props_structures/radiant_tower001.vmdl",
  			"models/props_structures/outpost.vmdl",
  			"models/development/invisiblebox.vmdl",
  			"models/props_debris/smallprops/smallprops_basket_big.vmdl",
  			"models/props_gameplay/team_portal/team_portal.vmdl",
  			"models/creeps/darkreef/blob/darkreef_blob_01.vmdl",
  			"models/creeps/lane_creeps/creep_good_siege/creep_good_siege_deathsim.vmdl",
  			"maps/journey_assets/props/trees/journey_fountain/journey_fountain.vmdl",
  			"models/props_gameplay/roshans_banner.vmdl"
  		},
  		soundfile = 
  		{ 	
  			"soundevents/game_sounds_heroes/game_sounds_sven.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_void_spirit.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_skeletonking.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_rattletrap.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_kez.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_bounty_hunter.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_slark.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_vengefulspirit.vsndevts",
  			"soundevents/game_sounds_heroes/game_sounds_riki.vsndevts",
  			"soundevents/custom_sounds.vsndevts",
  			"soundevents/game_sounds_creeps.vsndevts",
  			"soundevents/game_sounds_items.vsndevts"
  		},
  		particle = 
        {
        	"particles/generic_gameplay/generic_break.vpcf",
        	"particles/econ/items/clockwerk/clockwerk_2022_cc/clockwerk_2022_cc_rocket_flare.vpcf",
        	"particles/econ/items/treant_protector/treant_ti10_immortal_head/treant_ti10_immortal_overgrowth_root_small.vpcf",
        	"particles/status_fx/status_effect_dark_willow_shadow_realm.vpcf",
        	"particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step.vpcf",
        	"particles/units/heroes/hero_skeletonking/skeletonking_reincarnation.vpcf",
        	"particles/units/heroes/hero_skeletonking/wraith_king_reincarnate.vpcf",
        	"particles/units/heroes/hero_sniper/sniper_shard_concussive_grenade_model.vpcf",
        	"particles/units/heroes/hero_dragon_knight/dragon_knight_shard_fireball.vpcf",
        	"particles/econ/events/compendium_2023/compendium_2023_teleport_core.vpcf",
        	"particles/units/heroes/hero_oracle/oracle_scepter_rain_of_destiny.vpcf",
        	"particles/ui_mouseactions/tower_range_indicator_default.vpcf",
        	"particles/ui_mouseactions/range_finder_aoe.vpcf",
        	"particles/portal_ring.vpcf",
        	"particles/base_static/team_portal_active.vpcf",
        	"particles/items2_fx/teleport_end.vpcf",
        	"particles/generic_gameplay/lasthit_coins.vpcf",
        	"particles/msg_fx/msg_gold.vpcf"		
        	
        },
    	particle_folder = 
    	{
    	
    	}
  	}
  	
  	for k,v in pairs(list) do
    	for z,x in pairs(v) do 
    		PrecacheResource(k, x, context)
    	end
  	end
end