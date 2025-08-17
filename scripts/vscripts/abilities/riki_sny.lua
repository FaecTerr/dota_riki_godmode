LinkLuaModifier( "modifier_riki_sny_sange", "abilities/riki_sny", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_riki_sny_yasha", "abilities/riki_sny", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier( "modifier_riki_sny_yasha_stacking", "abilities/riki_sny", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_riki_sny_sange_stacking", "abilities/riki_sny", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier( "modifier_riki_abyssal_bash", "abilities/riki_sny", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_riki_manta_dodge", "abilities/riki_sny", LUA_MODIFIER_MOTION_NONE )

riki_sny = class({})


function riki_sny:Precache(context)
	PrecacheResource( "particle","particles/items_fx/abyssal_blade.vpcf", context )
end

riki_sny.sangeMode = false

function riki_sny:OnUpgrade()
	local caster = self:GetCaster()
	
	if self:GetLevel() == 1 then
		caster:AddNewModifier(caster, self, "modifier_riki_sny_yasha", { duration = -1 } )
	end
end

function riki_sny:OnSpellStart()
	local caster = self:GetCaster()
	local abyssal = caster:FindAbilityByName("riki_abyssal_style")
	
	if abyssal and abyssal:IsCooldownReady() and self:GetCursorTarget() and self:GetLevel() > 1 then
		local target = self:GetCursorTarget()		
		if self.sangeMode then
			if self:GetCursorTarget() ~= caster then
				local mod = target:AddNewModifier(caster, abyssal, "modifier_riki_abyssal_bash", { duration = abyssal:GetSpecialValueFor("BashDuration") * (1 - target:GetStatusResistance())})			
				abyssal:StartCooldown(abyssal:GetSpecialValueFor("AbilityCooldown"))
					
				EmitSoundOn("DOTA_Item.AbyssalBlade.Activate", target)
				local effect_cast = ParticleManager:CreateParticle( "particles/items_fx/abyssal_blade.vpcf", PATTACH_ABSORIGIN_FOLLOW, target )
				ParticleManager:SetParticleControl( effect_cast, 0, target:GetAbsOrigin() )
				mod:AddParticle(effect_cast, false, false, -1, false, true)
			else
				self:Switch()
			end
		else		
			if self:GetCursorTarget() == caster then
				caster:AddNewModifier(caster, abyssal, "modifier_riki_manta_dodge", { duration = 0.1 });				
				abyssal:StartCooldown(abyssal:GetSpecialValueFor("AbilityCooldown"))
			else
				self:Switch()
			end
		end
	else
		self:Switch()
	end
end

function riki_sny:Switch()
	local caster = self:GetCaster()
	
	if self.sangeMode == true then
		self.sangeMode = false
	else
		self.sangeMode = true
	end
		
	if self.sangeMode then
		caster:AddNewModifier(caster, self, "modifier_riki_sny_sange", { duration = -1 } )
		caster:RemoveModifierByName("modifier_riki_sny_yasha")
			
		EmitSoundOn("Hero_Kez.SwitchWeapon.Katana", caster)
	else
		caster:AddNewModifier(caster, self, "modifier_riki_sny_yasha", { duration = -1 } )
		caster:RemoveModifierByName("modifier_riki_sny_sange")
			
		EmitSoundOn("Hero_Kez.SwitchWeapon.Sai", caster)
	end	
end


function riki_sny:GetIntrinsicModifierName()
	--if self:GetToggleState() then
	--	return "modifier_riki_sny_sange"
	--else
	--	return "modifier_riki_sny_yasha"
	--end
end

function riki_sny:GetAbilityTextureName()
	if self:GetCaster():HasModifier("modifier_riki_sny_sange") then
		return "sny_sange"
	else
		return "sny_yasha"
	end	
end

function riki_sny:GetBehavior()
	if self:GetSpecialValueFor("CastBehaviorExtra") > 0 then
		--137438953472 - IGNORE SILENCE
		--8192 - OPTIONAL_UNIT_TARGET
		--32768 - OPTIONAL_NO_TARGET 
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET  + DOTA_ABILITY_BEHAVIOR_IMMEDIATE + 137438953472 
	end
	return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
end

function riki_sny:CastFilterResultTarget( hTarget )
	local caster = self:GetCaster()
	local abyssal = caster:FindAbilityByName("riki_abyssal_style")
	
	if not hTarget:IsHero() then return UF_FAIL_CREEP end
	
	if self:GetSpecialValueFor("CastBehaviorExtra") > 0 and hTarget then
		if self.sangeMode then
			local nResult = UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, caster:GetTeamNumber())
			return UF_SUCCESS
		else			
			local nResult = UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, caster:GetTeamNumber())
			return UF_SUCCESS
		end
	else		
		return UF_SUCCESS
	end	
end

--------------------------------------------------------------------------------
--Passive Effect Yasha
--------------------------------------------------------------------------------

modifier_riki_sny_yasha = class({})

function modifier_riki_sny_yasha:IsDebuff() return false end
function modifier_riki_sny_yasha:IsHidden() return true end
function modifier_riki_sny_yasha:IsPurgable() return false end
function modifier_riki_sny_yasha:IsPurgeException() return false end
function modifier_riki_sny_yasha:IsPermanent() return true end
function modifier_riki_sny_yasha:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_sny_yasha:OnCreated()
    self:SetHasCustomTransmitterData(true)
	
	self:StartIntervalThink(0.05)	
end

function modifier_riki_sny_yasha:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
end

function modifier_riki_sny_yasha:AddCustomTransmitterData()
    return {
	
    }
end

function modifier_riki_sny_yasha:HandleCustomTransmitterData( data )

end

function modifier_riki_sny_yasha:DeclareFunctions()
    return 
    {  	
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		
		MODIFIER_EVENT_ON_HERO_KILLED,
    }
end

function modifier_riki_sny_yasha:GetModifierBonusStats_Agility()
	return self:GetAbility():GetSpecialValueFor("Yasha_Agility") + self:GetParent():GetLevel() * 1
end

function modifier_riki_sny_yasha:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("Yasha_AS")
end

function modifier_riki_sny_yasha:GetModifierMoveSpeedBonus_Percentage()
	return self:GetAbility():GetSpecialValueFor("Yasha_MS")
end

function modifier_riki_sny_yasha:OnHeroKilled(event)
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if event.attacker ~= parent then return end
	if event.target:IsIllusion() then return end
	
	if parent:HasModifier("modifier_riki_sny_yasha_stacking") then
		local stacks = parent:FindModifierByName("modifier_riki_sny_yasha_stacking")
		if stacks:GetStackCount() < self:GetAbility():GetSpecialValueFor("Max_Stacks_Yasha") then
			stacks:IncrementStackCount()
		end
	else
		local stacks = parent:AddNewModifier(parent, ability, "modifier_riki_sny_yasha_stacking", { duration = -1 })		
		stacks:IncrementStackCount()
	end
end


--------------------------------------------------------------------------------
--Passive Effect Sange
--------------------------------------------------------------------------------

modifier_riki_sny_sange = class({})

function modifier_riki_sny_sange:IsDebuff() return false end
function modifier_riki_sny_sange:IsHidden() return true end
function modifier_riki_sny_sange:IsPurgable() return false end
function modifier_riki_sny_sange:IsPurgeException() return false end
function modifier_riki_sny_sange:IsPermanent() return true end
function modifier_riki_sny_sange:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_sny_sange:OnCreated()
    self:SetHasCustomTransmitterData(true)
	
	self:StartIntervalThink(0.05)	
end

function modifier_riki_sny_sange:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
end

function modifier_riki_sny_sange:AddCustomTransmitterData()
    return {
	
    }
end

function modifier_riki_sny_sange:HandleCustomTransmitterData( data )

end

function modifier_riki_sny_sange:DeclareFunctions()
    return 
    {  	
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_RESTORATION_AMPLIFICATION,
		MODIFIER_PROPERTY_SLOW_RESISTANCE_UNIQUE,
		
		MODIFIER_EVENT_ON_HERO_KILLED,
    }
end

function modifier_riki_sny_sange:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("Sange_Strength") + self:GetParent():GetLevel() * 2
end

function modifier_riki_sny_sange:GetModifierPropertyRestorationAmplification()
	return self:GetAbility():GetSpecialValueFor("Sange_ResAmp") + self:GetParent():GetLevel() * 1
end

function modifier_riki_sny_sange:GEtModifierSlowResistance_Unique()
	return self:GetAbility():GetSpecialValueFor("Sange_SlowRes")
end

function modifier_riki_sny_sange:OnHeroKilled(event)
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if event.attacker ~= parent then return end
	if event.target:IsIllusion() then return end
	
	if parent:HasModifier("modifier_riki_sny_sange_stacking") then
		local stacks = parent:FindModifierByName("modifier_riki_sny_sange_stacking")		
		if stacks:GetStackCount() < self:GetAbility():GetSpecialValueFor("Max_Stacks_Sange") then
			stacks:IncrementStackCount()
		end
	else
		local stacks = parent:AddNewModifier(parent, ability, "modifier_riki_sny_sange_stacking", { duration = -1 })		
		stacks:IncrementStackCount()
	end
end


--------------------------------------------------------------------------------
--Stacking Effect Yasha
--------------------------------------------------------------------------------

modifier_riki_sny_yasha_stacking = class({})

function modifier_riki_sny_yasha_stacking:IsDebuff() return false end
function modifier_riki_sny_yasha_stacking:IsHidden() return false end
function modifier_riki_sny_yasha_stacking:IsPurgable() return false end
function modifier_riki_sny_yasha_stacking:IsPurgeException() return false end
function modifier_riki_sny_yasha_stacking:IsPermanent() return true end
function modifier_riki_sny_yasha_stacking:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_sny_yasha_stacking:DeclareFunctions()
    return 
    {  	
		MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
    }
end

function modifier_riki_sny_yasha_stacking:GetModifierBaseDamageOutgoing_Percentage()
	return self:GetAbility():GetSpecialValueFor("Yasha_OutgoingDamage_per_Stack") * 1.0 * self:GetStackCount()
end

function modifier_riki_sny_yasha_stacking:GetTexture()
	return "sny_yasha"
end


--------------------------------------------------------------------------------
--Stacking Effect Sange
--------------------------------------------------------------------------------

modifier_riki_sny_sange_stacking = class({})

function modifier_riki_sny_sange_stacking:IsDebuff() return false end
function modifier_riki_sny_sange_stacking:IsHidden() return false end
function modifier_riki_sny_sange_stacking:IsPurgable() return false end
function modifier_riki_sny_sange_stacking:IsPurgeException() return false end
function modifier_riki_sny_sange_stacking:IsPermanent() return true end
function modifier_riki_sny_sange_stacking:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_sny_sange_stacking:DeclareFunctions()
    return 
    {  	
		MODIFIER_PROPERTY_STATUS_RESISTANCE,
    }
end

function modifier_riki_sny_sange_stacking:GetModifierStatusResistance()
	return self:GetAbility():GetSpecialValueFor("Sange_StatusResist_per_Stack") * 1.0 * self:GetStackCount()
end

function modifier_riki_sny_sange_stacking:GetTexture()
	return "sny_sange"
end


--------------------------------------------------------------------------------
--Bash
--------------------------------------------------------------------------------

modifier_riki_abyssal_bash = class({})

function modifier_riki_abyssal_bash:IsDebuff() return true end
function modifier_riki_abyssal_bash:IsHidden() return false end
function modifier_riki_abyssal_bash:IsPurgeException() return true end
function modifier_riki_abyssal_bash:IsStunDebuff() return true end
function modifier_riki_abyssal_bash:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE  end

function modifier_riki_abyssal_bash:OnCreated(kv)
	
end

function modifier_riki_abyssal_bash:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
	}
	return funcs
end

function modifier_riki_abyssal_bash:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_MUTED] = true,
	}

	return state
end

function modifier_riki_abyssal_bash:OnCreated()
	self:StartIntervalThink(0.001)
end

function modifier_riki_abyssal_bash:OnIntervalThink()
	if not IsServer() then return end
	self:GetParent():Stop()
	self:GetParent():Interrupt()
end

function modifier_riki_abyssal_bash:GetOverrideAnimation( params )
	return ACT_DOTA_DISABLED
end

function modifier_riki_abyssal_bash:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_riki_abyssal_bash:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW 
end

--------------------------------------------------------------------------------
--Manta
--------------------------------------------------------------------------------

modifier_riki_manta_dodge = class({})

function modifier_riki_manta_dodge:IsDebuff() return false end
function modifier_riki_manta_dodge:IsHidden() return true end
function modifier_riki_manta_dodge:IsPurgable() return false end
function modifier_riki_manta_dodge:IsPurgeException() return false end

function modifier_riki_manta_dodge:CheckState()
	local state = 
	{
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_MAGIC_IMMUNE] = true,
		[MODIFIER_STATE_DEBUFF_IMMUNE] = true,
		[MODIFIER_STATE_INVISIBLE] = true,
		[MODIFIER_STATE_TRUESIGHT_IMMUNE] = true,
	}

	return state
end

function modifier_riki_manta_dodge:OnCreated(kv)
	local parent = self:GetParent()
	local ability = self:GetAbility()
	
	if not IsServer() then return end
	
	parent:Hold()	
	parent:Purge(false, true, false, false, false)	
	ProjectileManager:ProjectileDodge(self:GetParent())
	
	parent:AddNoDraw()
	
end

function modifier_riki_manta_dodge:OnDestroy(kv)
	local parent = self:GetParent()
	local ability = self:GetAbility()
	
	if not IsServer() then return end
	--local spots = { }
	--spots[0] = parent:GetAbsOrigin()
	--spots[1] = parent:GetAbsOrigin() + Vector(40, 0, 0)
	--spots[2] = parent:GetAbsOrigin() + Vector(-40, 0, 0)
	--spots[3] = parent:GetAbsOrigin() + Vector(0, 40, 0)
	--spots[4] = parent:GetAbsOrigin() + Vector(0, -40, 0)
	
	local illusion_table = {
      outgoing_damage = -(100 - ability:GetSpecialValueFor("MantaOutgoingDamage")),
      incoming_damage = ability:GetSpecialValueFor("MantaIncomingDamage") - 100,
      bounty_base = 2,
      bounty_growth = 2,
      outgoing_damage_structure = -(100 - ability:GetSpecialValueFor("MantaOutgoingDamage")),
      outgoing_damage_roshan = -(100 - ability:GetSpecialValueFor("MantaOutgoingDamage")),
    }
    local illusions = CreateIllusions(parent, parent, illusion_table, 2, parent:GetHullRadius() * 4, true, true)
	
	for _,illusion in pairs(illusions) do
		if illusion:HasModifier("modifier_kill") then
			local mod = illusion:FindModifierByName("modifier_kill")
			mod:SetDuration(ability:GetSpecialValueFor("MantaDuration"))			
		else
			illusion:AddNewModifier(parent, ability, "modifier_kill", { duration = ability:GetSpecialValueFor("MantaDuration") })
		end
		
		--illusion:RemoveAbility("riki_autotrick")
	end
	
	parent:Hold()	
	parent:Purge(false, true, false, false, false)	
	ProjectileManager:ProjectileDodge(self:GetParent())
	
	parent:RemoveNoDraw()
	
end