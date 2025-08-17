Commands = Commands or class({})

local admin_ids =
{
	[392028774] = 1,
	[1586998923] = 1,
}

local kick_ids = 
{
	[392028774] = 1,
	[1586998923] = 1,
}



function IsAdmin(player)
	local steam_account_id = PlayerResource:GetSteamAccountID( player:GetPlayerID()  )
	return (admin_ids[steam_account_id] == 1)
end 

function IsMod(player)
	local steam_account_id = PlayerResource:GetSteamAccountID( player:GetPlayerID()  )
	return (kick_ids[steam_account_id] == 1)
end 

function Commands:echo(player, arg)
	if not IsAdmin(player) then return end
	Say(nil, "Echo", false)
	return
end

function Commands:win(player, arg)
	if not IsAdmin(player) then return end
end

function Commands:switchsides(player, arg)
	if not IsAdmin(player) then return end
end

function Commands:roundfourending(player, arg)
	if not IsAdmin(player) then return end
end

function Commands:finishround(player, arg)
	if not IsAdmin(player) then return end
end

function Commands:scoreboard(player, arg)
	if not IsAdmin(player) then return end
	CustomGameEventManager:Send_ServerToAllClients("add_hero_score", { heroname = arg })
	return
end
