LinkLuaModifier( "modifier_riki_killer_sense", "abilities/riki_killer_sense", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_riki_killer_sense_active", "abilities/riki_killer_sense", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_riki_killer_sense_gem", "abilities/riki_killer_sense", LUA_MODIFIER_MOTION_NONE )

riki_killer_sense = class({})


function riki_killer_sense:Precache(context)

end

function riki_killer_sense:GetIntrinsicModifierName()
	return "modifier_riki_killer_sense"
end

function riki_killer_sense:Spawn()
	riki_killer_sense.lastViewPosition = self:GetCaster():GetAbsOrigin()
	-- register custom indicator
	if not IsServer() then
		CustomIndicator:RegisterAbility( self )
		return
	end
end


function riki_killer_sense:CreateCustomIndicator(position, unit, behavior)
	
	local spot = self.lastViewPosition
	local range = self:GetDistance()

	local particle_cast = "particles/range_display.vpcf"
	self.effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_WORLDORIGIN, nil )
	
	ParticleManager:SetParticleControl( self.effect_cast, 0, spot )
	ParticleManager:SetParticleControl( self.effect_cast, 1, Vector(range, range, range) )
	
	local origin = self.lastViewPosition
	self:UpdateCustomIndicator( position, unit, behavior )
end

function riki_killer_sense:UpdateCustomIndicator( position, unit, behavior )
	-- get data
	local spot = self.lastViewPosition
	local range = self:GetDistance()

	ParticleManager:SetParticleControl( self.effect_cast, 0, spot )
	ParticleManager:SetParticleControl( self.effect_cast, 1, Vector(range, range, range) )
	
	--print("A")
end

function riki_killer_sense:DestroyCustomIndicator()
	if self.effect_cast then		
		ParticleManager:DestroyParticle( self.effect_cast, false )
		ParticleManager:ReleaseParticleIndex( self.effect_cast )
	end
end


riki_killer_sense.lastViewPosition = Vector(0, 0, 0)
riki_killer_sense.distance = 0


function riki_killer_sense:OnSpellStart()
	local cursor = self:GetCursorPosition()
	local caster = self:GetCaster()
	
	local start = caster:GetAbsOrigin()
	
	FindClearSpaceForUnit(caster, cursor, false)	
	--self.distance = 0
	
	if caster:HasModifier("modifier_riki_killer_sense") then
		mod = caster:FindModifierByName("modifier_riki_killer_sense") 
		mod:Reset()
	end
	
	EmitSoundOn("DOTA_Item.BlinkDagger.Activate", caster)
	
	local effect_body = ParticleManager:CreateParticle( "particles/items_fx/blink_dagger_start.vpcf", PATTACH_WORLDORIGIN , parent)
	ParticleManager:SetParticleControl(effect_body, 0, start )
	ParticleManager:ReleaseParticleIndex( effect_body )
	
	local effect_body = ParticleManager:CreateParticle( "particles/items_fx/blink_dagger_start.vpcf", PATTACH_WORLDORIGIN , parent)
	ParticleManager:SetParticleControl(effect_body, 0, cursor )
	ParticleManager:ReleaseParticleIndex( effect_body )
	
end

function riki_killer_sense:SetLastViewPoint(location)
	self.lastViewPosition = location
end

function riki_killer_sense:AddDistance(dist)
	self.distance = self.distance + dist
	
	--print(self.distance)
end

function riki_killer_sense:SetDistance(dist)
	self.distance = dist
end

function riki_killer_sense:GetDistance()
	return self.distance
end

function riki_killer_sense:ResetDistance()
	self.distance = 0
end

function riki_killer_sense:CastFilterResultLocation(location)
	local caster = self:GetCaster()
	
	if (location - self.lastViewPosition):Length2D() > self.distance then
		return UF_FAIL_INVALID_LOCATION
	end
		
	return UF_SUCCESS
end


function riki_killer_sense:GetAbilityTextureName()
	if self:GetCaster():HasModifier("modifier_riki_killer_sense_active") then
		return "sense_on"
	else
		return "sense_off"
	end
end

function riki_killer_sense:GetBehavior()
	if self:GetLevel() > 1 and self:GetCaster():HasModifier("modifier_riki_killer_sense_active") then
		return DOTA_ABILITY_BEHAVIOR_POINT
	end
	return DOTA_ABILITY_BEHAVIOR_PASSIVE
end


--------------------------------------------------------------------------------
--Passive Effect
--------------------------------------------------------------------------------

modifier_riki_killer_sense = class({})

function modifier_riki_killer_sense:IsDebuff() return false end
function modifier_riki_killer_sense:IsHidden() return true end
function modifier_riki_killer_sense:IsPurgable() return false end
function modifier_riki_killer_sense:IsPurgeException() return false end

function modifier_riki_killer_sense:OnCreated()
    self:SetHasCustomTransmitterData(true)
	self.distance = 0
	self.point = self:GetParent():GetAbsOrigin()
	self:StartIntervalThink(0.05)	
end

function modifier_riki_killer_sense:Reset()	
	--self.distance = 0
end

function modifier_riki_killer_sense:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
		
	if not IsServer() then 
		ability:SetDistance(self.distance)
		ability:SetLastViewPoint(self.point)
		return 
	end
	
	if parent:CanBeSeenByAnyOpposingTeam() == false then
		--print("invisible")
		self.invisis = 1
		if parent:HasModifier("modifier_riki_killer_sense_active") == false then
			parent:AddNewModifier(parent, ability, "modifier_riki_killer_sense_active", { duration = -1 })
		end
		
		ability:SetLastViewPoint(parent:GetAbsOrigin())
		--self.point = parent:GetAbsOrigin()
		ability:AddDistance(parent:GetIdealSpeed() * 0.05)
	else	
		--print("visible")
		self.invisis = 0
		if parent:HasModifier("modifier_riki_killer_sense_active") == true then
			parent:RemoveModifierByName("modifier_riki_killer_sense_active")
		end
		
		self.point = parent:GetAbsOrigin()
		ability:ResetDistance()
	end
	
	self.distance = ability:GetDistance()
	
	self:SendBuffRefreshToClients()		
end

function modifier_riki_killer_sense:AddCustomTransmitterData()
    return {
		invisis = self.invisis,
		distance = self.distance,
		pointx = self.point.x,		
		pointy = self.point.y,
		pointz = self.point.z
    }
end

function modifier_riki_killer_sense:HandleCustomTransmitterData( data )
	self.invisis = data.invisis
	self.distance = data.distance
	self.point = Vector(data.pointx, data.pointy, data.pointz)
end

function modifier_riki_killer_sense:DeclareFunctions()
    return 
    {  	
	
    }
end


--modifier_truesight
function modifier_riki_killer_sense:IsAura() return true end
function modifier_riki_killer_sense:GetAuraRadius()
    return 600
end

function modifier_riki_killer_sense:GetModifierAura()
    return "modifier_truesight"
end
   
function modifier_riki_killer_sense:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_riki_killer_sense:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

function modifier_riki_killer_sense:GetAuraSearchType()
    return DOTA_UNIT_TARGET_ALL
end

function modifier_riki_killer_sense:GetAuraDuration()
    return 0.1
end


--------------------------------------------------------------------------------
--Invisible
--------------------------------------------------------------------------------
modifier_riki_killer_sense_active = class({})

function modifier_riki_killer_sense_active:IsDebuff() return false end
function modifier_riki_killer_sense_active:IsHidden() return true end

