LinkLuaModifier( "modifier_riki_abissal_style", "abilities/riki_abyssal_style", LUA_MODIFIER_MOTION_NONE )

riki_abyssal_style = class({})


function riki_abyssal_style:Precache(context)
end

function riki_abyssal_style:GetAbilityTextureName()
	if self:GetCaster():HasModifier("modifier_riki_sny_sange") then
		return "abyssal"
	else
		return "manta"
	end	
end