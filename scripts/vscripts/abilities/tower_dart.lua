LinkLuaModifier( "modifier_tower_dart", "abilities/tower_dart", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tower_dart_sleep", "abilities/tower_dart", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tower_dart_slow", "abilities/tower_dart", LUA_MODIFIER_MOTION_NONE )

tower_dart = class({})


function tower_dart:Precache(context)

end

function tower_dart:GetIntrinsicModifierName()
	return "modifier_tower_dart"	
end

--------------------------------------------------------------------------------
--Passive Effect
--------------------------------------------------------------------------------

modifier_tower_dart = class({})

function modifier_tower_dart:IsDebuff() return false end
function modifier_tower_dart:IsHidden() return true end
function modifier_tower_dart:IsPurgable() return false end
function modifier_tower_dart:IsPurgeException() return false end
function modifier_tower_dart:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_tower_dart:DeclareFunctions()
    return 
    {  	
		MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end


function modifier_tower_dart:OnAttackLanded(event)
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if event.attacker ~= parent then return end	
	if not ability:IsCooldownReady() then return end
	
	ability:StartCooldown(ability:GetSpecialValueFor("AbilityCooldown"))
	event.target:AddNewModifier(parent, ability, "modifier_tower_dart_sleep", { duration = ability:GetSpecialValueFor("SleepDuration") })
end

--------------------------------------------------------------------------------
--Sleep Effect
--------------------------------------------------------------------------------

modifier_tower_dart_sleep = class({})

function modifier_tower_dart_sleep:IsDebuff() return true end
function modifier_tower_dart_sleep:IsHidden() return false end
function modifier_tower_dart_sleep:IsPurgable() return true end
function modifier_tower_dart_sleep:IsPurgeException() return false end
function modifier_tower_dart_sleep:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end


function modifier_tower_dart_sleep:DeclareFunctions()
    return 
    {  	
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
    }
end

function modifier_tower_dart_sleep:CheckState()
	local state = 
	{
		[MODIFIER_STATE_NIGHTMARED ] = true,
		[MODIFIER_STATE_STUNNED ] = true,
	}
	return state
end

function modifier_tower_dart_sleep:GetOverrideAnimation( params )
	return ACT_DOTA_DISABLED
end

function modifier_tower_dart_sleep:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW 
end

function modifier_tower_dart_sleep:GetEffectName()
	return "particles/generic_gameplay/generic_sleep.vpcf"
end

function modifier_tower_dart_sleep:OnTakeDamage(event)
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if event.unit ~= parent then return end	
	
	self.DamageThreshold = self.DamageThreshold - event.damage
	
	if self.DamageThreshold <= 0 then
		self:Destroy()
	end
end

function modifier_tower_dart_sleep:OnCreated()
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	self.parent = parent
	self.ability = ability
	self.caster = self:GetCaster()
	
	self.DamageThreshold = ability:GetSpecialValueFor("WakeUpDamage")
end

function modifier_tower_dart_sleep:OnDestroy()
	local ability = self.ability
	local parent = self.parent
	local caster = self.caster
	
	if not IsServer() then return end
	parent:AddNewModifier(caster, ability, "modifier_tower_dart_slow", { duration = ability:GetSpecialValueFor("SlowDuration") })
	local self_damage_info =  
		{
	                    victim = parent,
	                    attacker = caster,
	                    damage = ability:GetSpecialValueFor("Damage"),
	                    damage_flags = DOTA_DAMAGE_FLAG_NON_LETHAL,
	                    damage_type = DAMAGE_TYPE_MAGICAL,
	                    ability = ability
	    }
	ApplyDamage(self_damage_info)
end

--------------------------------------------------------------------------------
--Sleep Effect
--------------------------------------------------------------------------------

modifier_tower_dart_slow = class({})

function modifier_tower_dart_slow:IsDebuff() return true end
function modifier_tower_dart_slow:IsHidden() return false end
function modifier_tower_dart_slow:IsPurgable() return true end
function modifier_tower_dart_slow:IsPurgeException() return false end
function modifier_tower_dart_slow:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_tower_dart_slow:DeclareFunctions()
    return 
    {  	
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end


function modifier_tower_dart_slow:GetModifierMoveSpeedBonus_Percentage()
	return self:GetAbility():GetSpecialValueFor("Slow") * -1
end
