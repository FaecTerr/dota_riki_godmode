LinkLuaModifier( "modifier_riki_autotrick", "abilities/riki_autotrick", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_riki_autotrick_effect", "abilities/riki_autotrick", LUA_MODIFIER_MOTION_NONE )

riki_autotrick = class({})


function riki_autotrick:Precache(context)
	PrecacheResource( "particle","particles/units/heroes/hero_riki/riki_tricks_cast.vpcf", context )
	PrecacheResource( "particle","particles/units/heroes/hero_riki/riki_tricks_end.vpcf", context )
	PrecacheResource( "particle","particles/units/heroes/hero_riki/riki_tricks_ring.vpcf", context )
	
	PrecacheResource( "particle","particles/status_fx/status_effect_dark_willow_shadow_realm.vpcf", context )
end

function riki_autotrick:GetIntrinsicModifierName()
	return "modifier_riki_autotrick"
end

--------------------------------------------------------------------------------
--Passive Effect
--------------------------------------------------------------------------------

modifier_riki_autotrick = class({})

function modifier_riki_autotrick:IsDebuff() return false end
function modifier_riki_autotrick:IsHidden() return true end
function modifier_riki_autotrick:IsPurgable() return false end
function modifier_riki_autotrick:IsPurgeException() return false end
function modifier_riki_autotrick:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_autotrick:OnCreated()
    self:SetHasCustomTransmitterData(true)
	
	self:StartIntervalThink(0.05)	
end

function modifier_riki_autotrick:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
end

function modifier_riki_autotrick:AddCustomTransmitterData()
    return {
	
    }
end

function modifier_riki_autotrick:HandleCustomTransmitterData( data )

end

function modifier_riki_autotrick:DeclareFunctions()
    return 
    {  	
		MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_riki_autotrick:OnTakeDamage(event)	
	local parent = self:GetParent()
	local ability = self:GetAbility()
	
	if event.unit ~= parent then return end	
	if ability:IsCooldownReady() == false then return end
	if parent:IsIllusion() then return end
	
	local hp = (parent:GetHealth() - event.damage) / parent:GetMaxHealth()
		
	if hp < ability:GetSpecialValueFor("proc_threshold") * 0.01 then
		parent:AddNewModifier(parent, ability, "modifier_riki_autotrick_effect", { duration = ability:GetSpecialValueFor("invul_duration") })
		ability:StartCooldown(self:GetAbility():GetSpecialValueFor("AbilityCooldown"))
		EmitSoundOn("Hero_Riki.TricksOfTheTrade.Cast", parent)
		EmitSoundOn("Hero_Riki.TricksOfTheTrade", parent)
		
		
		local effect_body = ParticleManager:CreateParticle( "particles/units/heroes/hero_riki/riki_tricks_cast.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, parent)
		ParticleManager:SetParticleControlEnt(effect_body, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetOrigin(), true )
		ParticleManager:ReleaseParticleIndex( effect_body )
		
		if ability:GetLevel() == 2 then
			parent:Purge(false, true, false, false, false)
		end
		if ability:GetLevel() == 3 then
			parent:Purge(false, true, false, true, true)
		end
	end	
end

--------------------------------------------------------------------------------
--Passive Effect
--------------------------------------------------------------------------------

modifier_riki_autotrick_effect = class({})

function modifier_riki_autotrick_effect:IsDebuff() return false end
function modifier_riki_autotrick_effect:IsHidden() return false end
function modifier_riki_autotrick_effect:IsPurgable() return false end
function modifier_riki_autotrick_effect:IsPurgeException() return false end
function modifier_riki_autotrick_effect:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_autotrick_effect:OnCreated()
    local parent = self:GetParent()
	
	self:StartIntervalThink(0.5)	
	if IsServer() then 
		self:SetHasCustomTransmitterData(true)
		--self:GetParent():AddNoDraw()
	end
	
	self.effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_riki/riki_tricks_ring.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent )
	ParticleManager:SetParticleControlEnt( self.effect_cast, 0, parent, PATTACH_ABSORIGIN_FOLLOW, nil, parent:GetAbsOrigin(), true )
	ParticleManager:SetParticleControlEnt( self.effect_cast, 1, parent, PATTACH_ABSORIGIN_FOLLOW, nil, parent:GetAbsOrigin(), true )
	ParticleManager:SetParticleControlEnt( self.effect_cast, 2, parent, PATTACH_ABSORIGIN_FOLLOW, nil, parent:GetAbsOrigin(), true )
	self:AddParticle( self.effect_cast, false, false, -1, false,  false )
	
end

function modifier_riki_autotrick_effect:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if not IsServer() then return end
	
	local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(), 
        parent:GetAbsOrigin(),    
        nil,    
        ability:GetSpecialValueFor("AbilityCastRange"),  
        DOTA_UNIT_TARGET_TEAM_ENEMY,
       	DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP + DOTA_UNIT_TARGET_COURIER, 
        DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE,
        FIND_ANY_ORDER,
        true)
		
	local hit = false
	    
	for _,enemy in pairs(enemies) do
	    if enemy and hit == false then
			hit = true
			parent:PerformAttack(enemy, false, true, true, true, false, false, false)
		end
	end	
end

function modifier_riki_autotrick_effect:OnDestroy()
	local parent = self:GetParent()
	
	if IsServer() then 
		--parent:RemoveNoDraw()
	end	
	
	local effect_body = ParticleManager:CreateParticle( "particles/units/heroes/hero_riki/riki_tricks_cast.vpcf", PATTACH_CUSTOMORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(effect_body, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true )
	ParticleManager:ReleaseParticleIndex( effect_body )
end

function modifier_riki_autotrick_effect:AddCustomTransmitterData()
    return {
	
    }
end

function modifier_riki_autotrick_effect:HandleCustomTransmitterData( data )

end

function modifier_riki_autotrick_effect:DeclareFunctions()
    return 
    {  	
		MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_riki_autotrick_effect:OnTakeDamage(event)	
    local lifesteal = self:GetAbility():GetSpecialValueFor("lifesteal") * 0.01
	local parent = self:GetParent()
	local ability = self:GetAbility()
	
	if event.attacker ~= parent then return end		
	parent:HealWithParams(event.damage * lifesteal, parent, true, true, ability, true)
end

function modifier_riki_autotrick_effect:CheckState()
	local state = 
	{
		[MODIFIER_STATE_INVISIBLE] = true,
		[MODIFIER_STATE_TRUESIGHT_IMMUNE] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR_FOR_ENEMIES] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR_FOR_OTHER_PLAYERS  ] = true,		
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_SILENCED] = true,
	}
	return state
end

function modifier_riki_autotrick_effect:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_riki_autotrick_effect:GetStatusEffectName()
	return "particles/status_fx/status_effect_dark_willow_shadow_realm.vpcf"
end

function modifier_riki_autotrick_effect:StatusEffectPriority()
    return 99997
end