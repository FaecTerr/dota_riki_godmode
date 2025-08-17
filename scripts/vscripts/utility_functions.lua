--[[ utility_functions.lua ]]

---------------------------------------------------------------------------
-- Handle messages
---------------------------------------------------------------------------
function BroadcastMessage( sMessage, fDuration )
    local centerMessage = {
        message = sMessage,
        duration = fDuration
    }
    FireGameEvent( "show_center_message", centerMessage )
end

function PrintTable( t, indent )
    --print( "PrintTable( t, indent ): " )

    if type(t) ~= "table" then return end
    
    if indent == nil then
        indent = "   "
    end

    for k,v in pairs( t ) do
        if type( v ) == "table" then
            if ( v ~= t ) then
                print( indent .. tostring( k ) .. ":\n" .. indent .. "{" )
                PrintTable( v, indent .. "  " )
                print( indent .. "}" )
            end
        else
        print( indent .. tostring( k ) .. ":" .. tostring(v) )
        end
    end
end

function PickRandomShuffle( reference_list, bucket )
    if ( #reference_list == 0 ) then
        return nil
    end
    
    if ( #bucket == 0 ) then
        -- ran out of options, refill the bucket from the reference
        for k, v in pairs(reference_list) do
            bucket[k] = v
        end
    end

    -- pick a value from the bucket and remove it
    local pick_index = RandomInt( 1, #bucket )
    local result = bucket[ pick_index ]
    table.remove( bucket, pick_index )
    return result
end

function shallowcopy(orig)
    local orig_type = type(orig)
    local copy
    if orig_type == 'table' then
        copy = {}
        for orig_key, orig_value in pairs(orig) do
            copy[orig_key] = orig_value
        end
    else -- number, string, boolean, etc
        copy = orig
    end
    return copy
end

function ShuffledList( orig_list )
	local list = shallowcopy( orig_list )
	local result = {}
	local count = #list
	for i = 1, count do
		local pick = RandomInt( 1, #list )
		result[ #result + 1 ] = list[ pick ]
		table.remove( list, pick )
	end
	return result
end

function TableCount( t )
	local n = 0
	for _ in pairs( t ) do
		n = n + 1
	end
	return n
end

function TableFindKey( table, val )
	if table == nil then
		print( "nil" )
		return nil
	end

	for k, v in pairs( table ) do
		if v == val then
			return k
		end
	end
	return nil
end

function CountdownTimer()
    nCOUNTDOWNTIMER = nCOUNTDOWNTIMER - 1
    local t = nCOUNTDOWNTIMER
    --print( t )
    local minutes = math.floor(t / 60)
    local seconds = t - (minutes * 60)
    local m10 = math.floor(minutes / 10)
    local m01 = minutes - (m10 * 10)
    local s10 = math.floor(seconds / 10)
    local s01 = seconds - (s10 * 10)
    local broadcast_gametimer = 
        {
            timer_minute_10 = m10,
            timer_minute_01 = m01,
            timer_second_10 = s10,
            timer_second_01 = s01,
        }
    CustomGameEventManager:Send_ServerToAllClients( "countdown", broadcast_gametimer )
    if t <= 120 then
        CustomGameEventManager:Send_ServerToAllClients( "time_remaining", broadcast_gametimer )
    end
end

function SetTimer( cmdName, time )
    print( "Set the timer to: " .. time )
    nCOUNTDOWNTIMER = time
end

function CDOTA_BaseNPC:FindTargets(radius, point, order, more_flags)	
	local search_point = self:GetAbsOrigin()
	local search_order = FIND_CLOSEST
	local search_flags = DOTA_UNIT_TARGET_FLAG_NONE
	
	if point then 
		search_point = point
	end 
	
	if more_flags then
		search_flags = more_flags
	end
	
	if order then 
		search_order = order
	end 
	
	local units = FindUnitsInRadius( self:GetTeamNumber(), search_point, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, search_flags, search_order ,false)
	  
	return units
end 

function CDOTA_Buff:OnRegaliaGained(stolen)	
	
end

--Hero: : CDOTA_BaseNPC_Hero,  gold_amount: number
function PlayGoldBountyEffectForHero(hero, gold_amount) 
    CreateGoldBountyParticle(hero, gold_amount)
    PlayGoldBountySound(hero)
end

--hero: CDOTA_BaseNPC_Hero, gold_amount: number
function CreateGoldBountyParticle(hero, gold_amount) 
    local coins_pid = ParticleManager:CreateParticleForPlayer("particles/generic_gameplay/lasthit_coins.vpcf", PATTACH_OVERHEAD_FOLLOW , hero, hero:GetPlayerOwner())
    ParticleManager:ReleaseParticleIndex(coins_pid)

    local counter_pid = ParticleManager:CreateParticleForPlayer("particles/msg_fx/msg_gold.vpcf", PATTACH_OVERHEAD_FOLLOW, hero, hero:GetPlayerOwner())
    ParticleManager:SetParticleControl(counter_pid, 1, Vector(10, gold_amount, 0))
    ParticleManager:SetParticleControl(counter_pid, 2, Vector(1, 4, 0))
    ParticleManager:SetParticleControl(counter_pid, 3, Vector(212, 175, 55))
    ParticleManager:ReleaseParticleIndex(counter_pid)
end 

--hero: CDOTA_BaseNPC_Hero
function PlayGoldBountySound(hero)
    EmitSoundOnEntityForPlayer("General.Coins", hero, hero:GetPlayerOwnerID())
end

-- Apply a modifier only if it's not from the same source ability otherwise just refresh
function CDOTA_BaseNPC:ApplyNonStackableBuff(caster, ability, mod_name, duration)
	if not ability then return end
	
    local applied_by_this_ability = false
    local ability_name = ability:GetAbilityName()
    local mods = self:FindAllModifiersByName(mod_name)
    for _, mod in pairs(mods) do
		if mod and not mod:IsNull() then
			local mod_ability = mod:GetAbility()
			if mod_ability then
				local mod_ability_name = mod_ability:GetAbilityName()
				if mod_ability_name == ability_name then
					-- if having items with multiple levels and similar name
					applied_by_this_ability = true
					mod:ForceRefresh()
					break
				end
			end
		end
    end
    if not applied_by_this_ability then
		return self:AddNewModifier(caster, ability, mod_name, {duration = duration})
    end
end