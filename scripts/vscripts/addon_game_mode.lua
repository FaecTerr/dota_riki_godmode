if GameMode == nil then
	_G.GameMode = class({}) 
end


LinkLuaModifier( "modifier_generic_arc", "modifiers/modifier_generic_arc", LUA_MODIFIER_MOTION_BOTH )

require('utils/commands/custom_commands')
require('utils/timers')
require('utility_functions')
require('precache')
require("scripts/vscripts/utils/custom_indicator")


starting_gold = 600
preptime = 90
heroes = { }
regalias = { }

--0sec
time_stage_1 = 9
--10 min
time_stage_2 = 9 + 20
--25 min
time_stage_3 = 9 + 1500

GameMode.MAX_RESPAWN_TIME = 40 
GameMode.HERO_NAME_BOSS = "npc_dota_hero_riki" -- Имя босса который будет
GameMode.BOSS_TEAM = DOTA_TEAM_GOODGUYS
GameMode.CURRENT_STATE = 0

godhero = nil
heroes = { }

GameMode.AbilitiesList = 
{
    -- Пример способности
    {
        ["ability_name"] = "riki_sny",
        ["fast"] = 1,
    },
    {
        ["ability_name"] = "riki_killer_sense",
        ["fast"] = 1,
    },
    {
        ["ability_name"] = "riki_autotrick",
        ["fast"] = 0,
    },
    {
        ["ability_name"] = "riki_assassinate",
        ["fast"] = 1,
    },
    {
        ["ability_name"] = "riki_crowd",
        ["fast"] = 1,
    },
    {
        ["ability_name"] = "riki_abyssal_style",
        ["fast"] = 0,
    },
}

function Precache(context)
	P_Cache:Init(context)
end

-- Create the game mode when we activate
function Activate()
	GameRules.AddonTemplate = GameMode()
	
	GameRules:GetGameModeEntity():SetTowerBackdoorProtectionEnabled(true);
	GameRules:GetGameModeEntity():SetUseDefaultDOTARuneSpawnLogic(true)
	GameRules:GetGameModeEntity():SetDaynightCycleAdvanceRate(1.0)
	GameRules:GetGameModeEntity():SetSelectionGoldPenaltyEnabled(true)
		
	GameRules:GetGameModeEntity():SetFreeCourierModeEnabled( true )		
	GameRules:GetGameModeEntity():SetAllowNeutralItemDrops(true)
	
	GameRules:GetGameModeEntity():DisableClumpingBehaviorByDefault(true)
		
	GameRules:SetTimeOfDay( 0.0 )	
	GameRules:SetHeroRespawnEnabled(true)	
	
	GameRules:SetStartingGold(starting_gold)

	GameRules:SetFirstBloodActive(true)		
		
	GameRules.AddonTemplate:InitGameMode()	
end

function GameMode:InitGameMode()

	GameRules:GetGameModeEntity().GameMode = self
	
	print( "Template addon is loaded." )
	GameRules:GetGameModeEntity():SetThink( "OnThink", self, 1 )
	GameRules:SetCustomGameTeamMaxPlayers(1, 4)
	GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_GOODGUYS , 1)
			
	ListenToGameEvent( "dota_on_hero_finish_spawn", Dynamic_Wrap(GameMode , "OnHeroFinishSpawn" ), self )
	ListenToGameEvent( "entity_killed", Dynamic_Wrap( self, 'OnEntityKilled' ), self )
	--ListenToGameEvent( "entity_killed", Dynamic_Wrap( modifier_item_soul_collector, 'OnKill' ), self )
    ListenToGameEvent("player_chat", Dynamic_Wrap( self, "OnChat" ), self )    
	ListenToGameEvent("game_rules_state_change", Dynamic_Wrap( GameMode, 'OnGameRulesStateChange' ), self )
	
	--CustomGameEventManager:RegisterListener("add_item", Dynamic_Wrap(self, 'OnProvideItem'))	
	--CustomGameEventManager:RegisterListener("SwapHeroAtTable", Dynamic_Wrap(self, 'SwapHero'))
	
	
    --GameRules:GetGameModeEntity():SetExecuteOrderFilter(GameMode.FilterExecuteOrder, self)
	--GameRules:GetGameModeEntity():SetExecuteOrderFilter(Dynamic_Wrap( self, 'GameEventsFilter' ), self)
	--GameRules:GetGameModeEntity():SetRuneSpawnFilter(Dynamic_Wrap( self, 'RuneSpawnFilter' ), self)
end

function GameMode:InitTowers()
	local units = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Vector(-7000, -7000), nil, 16000, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, true)
	for _, unit in pairs(units) do
		if unit:IsTower() then
			--print(unit:GetName())
			local ability = unit:AddAbility("tower_riki")
			ability:UpgradeAbility(true)
			
			if unit:GetLevel() >= 3 then				
				local ability = unit:AddAbility("tower_dart")
				ability:UpgradeAbility(true)
			end
		end
	end	
end

function GameMode:OnGameRulesStateChange()
	local nNewState = GameRules:State_Get()
	if nNewState == DOTA_GAMERULES_STATE_HERO_SELECTION then
		GameMode:BlockHeroPick()
	elseif nNewState == DOTA_GAMERULES_STATE_STRATEGY_TIME then
		
	elseif nNewState == DOTA_GAMERULES_STATE_PRE_GAME then
		self.STAGES_INFORMATION = 0
		
		
	elseif nNewState == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then	
        GameRules:SetTimeOfDay(0.25)
		
		GameMode:InitTowers()
		
		Timers:CreateTimer(0.5, function()
			GameMode:TimerStage()
			GameMode:UpdateAbilitiesInfo()
			return 0.5
		end)
		
        GameMode:NextStage(1)
        GameRules:SetTimeOfDay(0.25)
        if IsInToolsMode() then
            --meepo_stages:NextStage(2)
            --meepo_stages:NextStage(3)
        end		
	end
end

function GameMode:OnChat(data)
    if not GameRules:IsCheatMode() then return end
    if data.text == "-stage" then
        GameMode:NextStage(self.CURRENT_STATE + 1)
    end
end

-- Evaluate the state of the game
function GameMode:OnThink()
	if GameRules:State_Get() == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
		--print("hello")
		--GameRules:BotPopulate()
						
		--print( "Template addon script is running." )
	
	elseif GameRules:State_Get() >= DOTA_GAMERULES_STATE_POST_GAME then
		--
	elseif GameRules:State_Get() >= DOTA_GAMERULES_STATE_STRATEGY_TIME then
		if IsInToolsMode() then
			GameRules:BotPopulate()
		end
	end
end

GameMode.STAGES_INFORMATION = 
{
    [1] = 
    {
        next_stage_time = 10, -- До какой минуты длится этап
        active = true, -- Активный ли он
        changes = 
        {
            {"riki_sny", "riki_sny_preview"},
            {"riki_killer_sense", "riki_killer_sense_preview"},
            {"riki_autotrick", "riki_autotrick_preview"},
        }
    },
    [2] = 
    {
        next_stage_time = 25, -- До какой минуты длится этап
        active = true, -- Активный ли он
        changes = 
        {
            {"riki_autotrick", "riki_autotrick_preview_2"},
            {"riki_killer_sense", "riki_killer_sense_preview_2"},
            {"riki_assassinate", "riki_assassinate_preview"},
        }
    },
    [3] = 
    {
        -- next_stage_time = 30, -- До какой минуты длится этап
        active = false, -- Активный ли он
        changes = 
        {
            {"riki_autotrick", "riki_autotrick_preview_3"},
            {"riki_assassinate", "riki_assassinate_preview_2"},
            {"riki_killer_sense", "riki_killer_sense_preview_3"},
            {"riki_abyssal_style", "riki_abyssal_style_preview"},
            {"riki_sny", "riki_abyssal_blade_sny_preview"},
        }
    },
}

function GameMode:TimerStage()
    if self.CURRENT_STATE == nil or self.CURRENT_STATE == 0 then return end
    local get_stage_info = self.STAGES_INFORMATION[self.CURRENT_STATE]
    if get_stage_info == nil then 
        CustomGameEventManager:Send_ServerToAllClients("step_timer", {} )
        return
    end
    if not get_stage_info.active then return end
    if (math.floor(GameRules:GetDOTATime(false, false) / 60)) >= get_stage_info.next_stage_time then
        GameMode.STAGES_INFORMATION[GameMode.CURRENT_STATE].active = false
        GameMode:NextStage(self.CURRENT_STATE + 1)
    end
    local seconds = get_stage_info.next_stage_time * 60
    CustomGameEventManager:Send_ServerToAllClients("step_timer", {time = seconds - GameRules:GetDOTATime(false, false)} )
end

function GameMode:NextStage(stage)
    Timers:CreateTimer(0.03,function()
        GameMode.CURRENT_STATE = stage
        CustomNetTables:SetTableValue("stage_info", "stage_info", {stage = stage})
        CustomGameEventManager:Send_ServerToAllClients("change_step", {step = GameMode.CURRENT_STATE} )
        local get_stage_info = GameMode.STAGES_INFORMATION[GameMode.CURRENT_STATE]
        if get_stage_info then
            if stage and stage == 1 then
                --MeepoBossMode:InitTowers()
            end
            for number,inf in pairs(get_stage_info.changes) do
                Timers:CreateTimer(1 * number,function()
                    CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = inf[1], text = inf[2]} )
                end)
                if godhero then
                    local ability = godhero:FindAbilityByName(inf[1])
                    if ability then
                        ability:SetLevel(ability:GetLevel() + 1)
                    end
                end
            end
        end
    end)
end

function GameMode:OnHeroFinishSpawn( event )
	--Gameplay	
	local hPlayerHero = EntIndexToHScript( event.heroindex )
	if hPlayerHero ~= nil and hPlayerHero:IsRealHero() then
		
		if IsServer() then
	    	heroes[#heroes+1] = hPlayerHero
	    	
			
		end
		
		local unique = false
		
		if hPlayerHero:GetClassname() == "npc_dota_hero_riki" then
			godhero = hPlayerHero		
			
			local sny = godhero:GetAbilityByIndex(3)
			local autotrick = godhero:GetAbilityByIndex(7)
			local sense = godhero:GetAbilityByIndex(4)
			local assasinate = godhero:GetAbilityByIndex(5)
			local crowd = godhero:GetAbilityByIndex(17)
			
			--[[
			--Stage 1
			Timers:CreateTimer(time_stage_1, function() 
				sny:SetLevel(1)			
				autotrick:SetLevel(1)
				sense:SetLevel(1)	
				CustomNetTables:SetTableValue("stage_info", "stage_info", {stage = 1})	
				CustomGameEventManager:Send_ServerToAllClients("change_step", {step = 1} )
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_sny", text = "riki_sny_preview" } )
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_killer_sense", text = "riki_killer_sense_preview" } )
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_autotrick", text = "riki_autotrick_preview" } )
				self.STAGES_INFORMATION = 1
			end)
			
						
			Timers:CreateTimer(time_stage_2, function() 
				--Upgrade old abilities
				--sny:UpgradeAbility(false)		
				autotrick:UpgradeAbility(false)		
				sense:UpgradeAbility(false)	
				assasinate:SetLevel(1)	
				CustomNetTables:SetTableValue("stage_info", "stage_info", {stage = 2})		
				CustomGameEventManager:Send_ServerToAllClients("change_step", {step = 2} )	
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_autotrick", text = "riki_autotrick_preview_2" } )
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_killer_sense", text = "riki_killer_sense_preview_2" } )
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_assassinate", text = "riki_assassinate_preview" } )
				self.STAGES_INFORMATION = 2	
			end)
			
						
			Timers:CreateTimer(time_stage_3, function() 
				--Upgrade old abilities
				--sny:UpgradeAbility(false)		
				autotrick:UpgradeAbility(false)		
				sense:UpgradeAbility(false)	
				assasinate:UpgradeAbility(false)		
				CustomNetTables:SetTableValue("stage_info", "stage_info", {stage = 3})	
				CustomGameEventManager:Send_ServerToAllClients("change_step", {step = 3} )	
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_autotrick", text = "riki_autotrick_preview_3" } )
				CustomGameEventManager:Send_ServerToAllClients("info_step", {ability_name = "riki_assassinate", text = "riki_assassinate_preview_2" } )
				self.STAGES_INFORMATION = 3						
			end)
			--]]
		end	
	end
end

function GameMode:OnEntityKilled( data )
    local killedUnit = EntIndexToHScript( data.entindex_killed )
    local killerEntity = nil
    if data.entindex_attacker then
        killerEntity = EntIndexToHScript( data.entindex_attacker )  
    end
    
    if killedUnit:IsRealHero() and killedUnit:IsReincarnating() then
        killedUnit.reincarnated = true
    elseif killedUnit:IsRealHero() and not killedUnit:IsReincarnating() then
        killedUnit.reincarnated = false
    end

    if killedUnit == godhero and not killedUnit:IsReincarnating() then
        killedUnit:SetTimeUntilRespawn(min(killedUnit:GetRespawnTime(), GameMode.MAX_RESPAWN_TIME))
    end
end

function GameMode:BlockHeroPick()
    local radiant = 
    {
        "npc_dota_hero_morphling",
        "npc_dota_hero_rubick",
    }
    for iPlayerID=0, PlayerResource:GetPlayerCount()-1 do
        if PlayerResource:GetTeam(iPlayerID) == GameMode.BOSS_TEAM then
            local player = PlayerResource:GetPlayer(iPlayerID)
            if player then
                player:SetSelectedHero(GameMode.HERO_NAME_BOSS)
            end
        else
            for i=1,138 do
                local avial = true
                for _,name in pairs(radiant) do
                    if DOTAGameManager:GetHeroIDByName( name ) == i then
                        avial = false
                    end
                end
                if avial then
                    GameRules:AddHeroToPlayerAvailability(iPlayerID, i )
                end
            end
        end
    end
end

function GameMode:UpdateAbilitiesInfo()
    local find_hero = godhero
    if find_hero and find_hero:IsHero() and find_hero:IsRealHero() then
        for _, inf in ipairs(GameMode.AbilitiesList) do
            if inf["fast"] == 1 then
                local ability_hero = find_hero:FindAbilityByName(inf["ability_name"])
                if ability_hero and ability_hero:GetLevel() > 0 then
                    CustomGameEventManager:Send_ServerToAllClients("add_ability_stage", {ability_name = inf["ability_name"]} )
                end
            else
                local ability_hero = find_hero:FindAbilityByName(inf["ability_name"])
                if ability_hero and ability_hero:GetLevel() > 0 then
                    CustomGameEventManager:Send_ServerToAllClients("add_ability_stage", {ability_name = inf["ability_name"], cooldown = math.floor(ability_hero:GetCooldownTimeRemaining())} )
                end
            end
        end
    end
end