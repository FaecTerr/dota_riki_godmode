LinkLuaModifier( "modifier_riki_crowd_passive", "abilities/riki_crowd", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier( "modifier_riki_crowd_enemy", "abilities/riki_crowd", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_riki_crowd_self", "abilities/riki_crowd", LUA_MODIFIER_MOTION_NONE )

riki_crowd = class({})


function riki_crowd:Precache(context)
	PrecacheResource( "model","models/heroes/rikimaru/rikimaru.vmdl", context )
end

function riki_crowd:GetIntrinsicModifierName()
	return "modifier_riki_crowd_passive"
end

function riki_crowd:OnUpgrade()
	local caster = self:GetCaster()
	
	if self:GetLevel() == 1 then
		self:ToggleAbility()
	end
end
--[[
function riki_crowd:OnSpellStart()	
	
	local parent = self:GetCaster()
	
	--self:GetSpecialValueFor("AbilityCastRange")
	
	local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(), 
        parent:GetAbsOrigin(),    
        nil,    
        999999,  
        DOTA_UNIT_TARGET_TEAM_ENEMY,
       	DOTA_UNIT_TARGET_HERO, 
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        true)
		
	    
	for _,enemy in pairs(enemies) do
	    if enemy then
			enemy:AddNewModifier(parent, self, "", { duration = self:GetSpecialValueFor("Duration")})
		end
	end	
end
	--]]

-------------------------------------------------------------------------
--Passive Effect
--------------------------------------------------------------------------------

modifier_riki_crowd_passive = class({})

function modifier_riki_crowd_passive:IsDebuff() return false end
function modifier_riki_crowd_passive:IsHidden() return true end
function modifier_riki_crowd_passive:IsPurgable() return false end
function modifier_riki_crowd_passive:IsPurgeException() return false end
function modifier_riki_crowd_passive:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_crowd_passive:OnCreated()
    self:SetHasCustomTransmitterData(true)
	
	self:StartIntervalThink(0.05)	
end

function modifier_riki_crowd_passive:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if not IsServer() then return end
	if not ability:IsCooldownReady() then return end
	
		local enemies_nearby = FindUnitsInRadius(
        parent:GetTeamNumber(), 
        parent:GetAbsOrigin(),    
        nil,    
        900,  
        DOTA_UNIT_TARGET_TEAM_ENEMY,
       	DOTA_UNIT_TARGET_HERO, 
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        true)
		
		
		--print(#enemies_nearby)
		
		if parent:CanBeSeenByAnyOpposingTeam() and #enemies_nearby > 2 then
			
			local enemies = FindUnitsInRadius(
				parent:GetTeamNumber(), 
				parent:GetAbsOrigin(),    
				nil,    
				999999,  
				DOTA_UNIT_TARGET_TEAM_ENEMY,
				DOTA_UNIT_TARGET_HERO, 
				DOTA_UNIT_TARGET_FLAG_NONE,
				FIND_ANY_ORDER,
				true)
				
				
			for _,enemy in pairs(enemies) do
				if enemy then
					enemy:AddNewModifier(parent, self, "modifier_riki_crowd_enemy", { duration = ability:GetSpecialValueFor("Duration")})
				end
			end	
			
			parent:AddNewModifier(parent, self, "modifier_riki_crowd_self", { duration = ability:GetSpecialValueFor("Duration")})
			
			ability:StartCooldown(ability:GetSpecialValueFor("Cooldown"))
		end
	
end

--------------------------------------------------------------------------------
--Effect Enemies
--------------------------------------------------------------------------------

modifier_riki_crowd_enemy = class({})

function modifier_riki_crowd_enemy:IsDebuff() return false end
function modifier_riki_crowd_enemy:IsHidden() return true end
function modifier_riki_crowd_enemy:IsPurgable() return false end
function modifier_riki_crowd_enemy:IsPurgeException() return false end
function modifier_riki_crowd_enemy:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_crowd_enemy:CheckState()
	local state = 
	{
		[MODIFIER_STATE_PROVIDES_VISION] = false,
		[MODIFIER_STATE_NO_HEALTH_BAR_FOR_OTHER_PLAYERS  ] = true,		
		[MODIFIER_STATE_CANNOT_TARGET_ENEMIES ] = true,
		--[MODIFIER_STATE_PASSIVES_DISABLED  ] = true,
	}
	return state
end

function modifier_riki_crowd_enemy:DeclareFunctions()
	return
	{
		MODIFIER_PROPERTY_MODEL_CHANGE,
		MODIFIER_PROPERTY_VISION_DEGREES_RESTRICTION,
	}
end

function modifier_riki_crowd_enemy:GetModifierModelChange() 
	return "models/heroes/rikimaru/rikimaru.vmdl" 
end

function modifier_riki_crowd_enemy:GetVisionDegreeRestriction() 
	return 120 
end

--------------------------------------------------------------------------------
--Effect Self
--------------------------------------------------------------------------------

modifier_riki_crowd_self = class({})

function modifier_riki_crowd_self:IsDebuff() return false end
function modifier_riki_crowd_self:IsHidden() return true end
function modifier_riki_crowd_self:IsPurgable() return false end
function modifier_riki_crowd_self:IsPurgeException() return false end
function modifier_riki_crowd_self:IsPermanent() return true end
function modifier_riki_crowd_self:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_crowd_self:CheckState()
	local state = 
	{
		[MODIFIER_STATE_PROVIDES_VISION] = false,
		[MODIFIER_STATE_NO_HEALTH_BAR_FOR_OTHER_PLAYERS  ] = true,
		--[MODIFIER_STATE_PASSIVES_DISABLED ] = true,
	}
	return state
end

function modifier_riki_crowd_self:DeclareFunctions()
	return
	{
		MODIFIER_PROPERTY_MODEL_CHANGE,
		MODIFIER_PROPERTY_VISION_DEGREES_RESTRICTION,
	}
end

function modifier_riki_crowd_self:GetVisionDegreeRestriction() 
	return 120 
end

function modifier_riki_crowd_self:GetModifierModelChange() 
	return "models/heroes/rikimaru/rikimaru.vmdl" 
end
