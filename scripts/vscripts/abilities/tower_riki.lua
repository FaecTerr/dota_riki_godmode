LinkLuaModifier( "modifier_tower_riki", "abilities/tower_riki", LUA_MODIFIER_MOTION_NONE )

tower_riki = class({})


function tower_riki:Precache(context)

end

function tower_riki:GetIntrinsicModifierName()
	return "modifier_tower_riki"	
end

--------------------------------------------------------------------------------
--Passive Effect
--------------------------------------------------------------------------------

modifier_tower_riki = class({})

function modifier_tower_riki:IsDebuff() return false end
function modifier_tower_riki:IsHidden() return true end
function modifier_tower_riki:IsPurgable() return false end
function modifier_tower_riki:IsPurgeException() return false end
function modifier_tower_riki:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_tower_riki:OnCreated()
    self:SetHasCustomTransmitterData(true)
	
	self:StartIntervalThink(0.05)	
end

function modifier_tower_riki:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
end

function modifier_tower_riki:AddCustomTransmitterData()
    return {
	
    }
end

function modifier_tower_riki:HandleCustomTransmitterData( data )

end

function modifier_tower_riki:DeclareFunctions()
    return 
    {  	
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS, 
		MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_tower_riki:GetModifierMagicalResistanceBonus()
	return self:GetAbility():GetSpecialValueFor("MagicResist")
end


function modifier_tower_riki:OnAttackLanded(event)
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if event.attacker ~= parent then return end
	
	local vec_a = parent:GetForwardVector():Normalized()
	local vec_b = event.target:GetForwardVector():Normalized()
	--angle between attacker and target
	local angle = vec_a:Dot(vec_b)
	
	--print(angle)
	--Not facing back
	if angle < -0.25 then return end
		
	local damageInfo =  {
		                    victim = event.target,
		                    attacker = parent,
		                    damage = event.damage * self:GetAbility():GetSpecialValueFor("BackDamage") * 0.01,
		                    damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
		                    damage_type = DAMAGE_TYPE_PURE,
		                    ability = ability
		        }
	ApplyDamage(damageInfo)
end