LinkLuaModifier( "modifier_riki_assasinate", "abilities/riki_assassinate", LUA_MODIFIER_MOTION_NONE )

riki_assassinate = class({})


function riki_assassinate:Precache(context)
	
end

function riki_assassinate:GetIntrinsicModifierName()
	--return "modifier_riki_assasinate"
end

function riki_assassinate:OnSpellStart()
	local parent = self:GetCaster()
	parent:AddNewModifier(parent, self,	"modifier_riki_assasinate", { duration = self:GetSpecialValueFor("AbilityDuration") })
end

--------------------------------------------------------------------------------
--Passive Effect
--------------------------------------------------------------------------------

modifier_riki_assasinate = class({})

function modifier_riki_assasinate:IsDebuff() return false end
function modifier_riki_assasinate:IsHidden() return false end
function modifier_riki_assasinate:IsPurgable() return false end
function modifier_riki_assasinate:IsPurgeException() return false end
function modifier_riki_assasinate:GetAttributes()  return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_riki_assasinate:OnCreated()
    self:SetHasCustomTransmitterData(true)
	self.maxattacks = self:GetAbility():GetSpecialValueFor("MaxAttacks")
	self.killsDuringEffect = 0
	self:StartIntervalThink(0.05)	
end

function modifier_riki_assasinate:OnIntervalThink()	
	local ability = self:GetAbility()
	local parent = self:GetParent()
end

function modifier_riki_assasinate:AddCustomTransmitterData()
    return {
	
    }
end

function modifier_riki_assasinate:HandleCustomTransmitterData( data )

end

function modifier_riki_assasinate:DeclareFunctions()
    return 
    {  	
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
		
		MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_riki_assasinate:GetModifierAttackSpeedPercentage()
    return self:GetAbility():GetSpecialValueFor("Negative_AS_PCT") * -1
end

function modifier_riki_assasinate:OnAttackLanded(event)
	local ability = self:GetAbility()
	local parent = self:GetParent()
	
	if event.attacker ~= parent then return end
	if event.target:IsIllusion() then return end
	if event.target:IsBuilding() then return end
	--if not event.target:IsHero() then return end
	
	local vec_a = parent:GetForwardVector():Normalized()
	local vec_b = event.target:GetForwardVector():Normalized()
	--angle between attacker and target
	local angle = vec_a:Dot(vec_b)
	
	--print(angle)
	--Not facing back
	if angle < -0.25 then return end
		
	event.target:Kill(ability, parent)
	
	self.maxattacks = self.maxattacks - 1
	self.killsDuringEffect = self.killsDuringEffect + 1
	if self.maxattacks <= 0 then
		self:Destroy()
	end
end


function modifier_riki_assasinate:OnDestroy()
	--print("Expire")
	if self.killsDuringEffect < 1 and IsServer() then
		self:GetAbility():EndCooldown()
		self:GetAbility():StartCooldown(self:GetAbility():GetSpecialValueFor("Fail"))
	end
end