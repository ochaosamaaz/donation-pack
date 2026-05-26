--[[
	DONATION IDR PACK - Admin Commands
	ServerScriptService
	
	Full Command Admin Only
	Prefix: ! (configurable in DonationConfig)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Parent.DonationConfig)
local LeaderboardManager = require(script.Parent.LeaderboardManager)
local EffectsManager = require(script.Parent.EffectsManager)
local WebhookHandler = require(script.Parent.WebhookHandler)

local AdminCommands = {}


-- Temporary admins (runtime only)
local TempAdmins = {}

------------------------------------------------------
-- ADMIN CHECK
------------------------------------------------------
function AdminCommands.IsAdmin(player)
	-- Check permanent admins
	for _, adminId in ipairs(Config.Admin.AdminUserIds) do
		if player.UserId == adminId then
			return true
		end
	end
	-- Check temp admins
	return TempAdmins[player.UserId] == true
end

------------------------------------------------------
-- COMMAND PARSER
------------------------------------------------------
function AdminCommands.ParseCommand(message)
	local prefix = Config.Admin.Prefix
	if not message:sub(1, #prefix) == prefix then
		return nil
	end
	
	local content = message:sub(#prefix + 1)
	local args = {}
	for word in content:gmatch("%S+") do
		table.insert(args, word)
	end
	
	local command = args[1] and args[1]:lower() or nil
	table.remove(args, 1)
	
	return command, args
end


------------------------------------------------------
-- COMMAND IMPLEMENTATIONS
------------------------------------------------------
local Commands = {}

-- !reset [alltime|daily]
Commands.reset = function(player, args)
	local target = args[1] or "daily"
	if target == "alltime" then
		LeaderboardManager.ResetAllTime()
		return "All-time leaderboard reset!"
	else
		LeaderboardManager.ResetDaily()
		return "Daily leaderboard reset!"
	end
end

-- !kick [player] [reason]
Commands.kick = function(player, args)
	local targetName = args[1]
	if not targetName then return "Usage: !kick [player] [reason]" end
	
	local targetPlayer = nil
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower():find(targetName:lower()) then
			targetPlayer = p
			break
		end
	end
	
	if targetPlayer then
		local reason = table.concat(args, " ", 2) or "Kicked by admin"
		targetPlayer:Kick(reason)
		return "Kicked " .. targetPlayer.Name
	end
	return "Player not found: " .. targetName
end

-- !announce [message]
Commands.announce = function(player, args)
	local message = table.concat(args, " ")
	if message == "" then return "Usage: !announce [message]" end
	
	local DonationEvents = ReplicatedStorage:WaitForChild("DonationEvents")
	local OnNotification = DonationEvents:WaitForChild("OnNotification")
	
	OnNotification:FireAllClients({
		Title = "ADMIN ANNOUNCEMENT",
		Message = message,
		Duration = 10,
		Platform = "Admin",
	})
	return "Announcement sent!"
end


-- !testdono [name] [amount] [message]
Commands.testdono = function(player, args)
	local name = args[1] or player.Name
	local amount = tonumber(args[2]) or 50000
	local message = table.concat(args, " ", 3) or "Test donation!"
	
	WebhookHandler.SendTestDonation(name, amount, message, "Test")
	return string.format("Test donation sent: %s - Rp%d", name, amount)
end

-- !toggleeffect
Commands.toggleeffect = function(player, args)
	Config.Effects.Enabled = not Config.Effects.Enabled
	local status = Config.Effects.Enabled and "ENABLED" or "DISABLED"
	return "Donation effects: " .. status
end

-- !addadmin [player]
Commands.addadmin = function(player, args)
	local targetName = args[1]
	if not targetName then return "Usage: !addadmin [player]" end
	
	local targetPlayer = nil
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower():find(targetName:lower()) then
			targetPlayer = p
			break
		end
	end
	
	if targetPlayer then
		TempAdmins[targetPlayer.UserId] = true
		return "Added temp admin: " .. targetPlayer.Name
	end
	return "Player not found: " .. targetName
end

-- !removeadmin [player]
Commands.removeadmin = function(player, args)
	local targetName = args[1]
	if not targetName then return "Usage: !removeadmin [player]" end
	
	local targetPlayer = nil
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower():find(targetName:lower()) then
			targetPlayer = p
			break
		end
	end
	
	if targetPlayer then
		TempAdmins[targetPlayer.UserId] = nil
		return "Removed temp admin: " .. targetPlayer.Name
	end
	return "Player not found: " .. targetName
end


-- !serverstatus
Commands.serverstatus = function(player, args)
	local status = string.format(
		"Server: %s | Players: %d/%d | Uptime: %ds | Effects: %s",
		game.JobId:sub(1, 8),
		#Players:GetPlayers(),
		Players.MaxPlayers,
		math.floor(workspace.DistributedGameTime),
		Config.Effects.Enabled and "ON" or "OFF"
	)
	return status
end

-- !shutdown [delay]
Commands.shutdown = function(player, args)
	local delay = tonumber(args[1]) or 10
	
	local DonationEvents = ReplicatedStorage:WaitForChild("DonationEvents")
	local OnNotification = DonationEvents:WaitForChild("OnNotification")
	
	OnNotification:FireAllClients({
		Title = "SERVER SHUTDOWN",
		Message = "Server shutting down in " .. delay .. " seconds...",
		Duration = delay,
		Platform = "Admin",
	})
	
	spawn(function()
		wait(delay)
		-- Teleport all players out or just shutdown
		for _, p in ipairs(Players:GetPlayers()) do
			p:Kick("Server shutting down. Thank you for playing!")
		end
	end)
	
	return "Server shutdown initiated in " .. delay .. "s"
end

------------------------------------------------------
-- CHAT LISTENER
------------------------------------------------------
function AdminCommands.OnPlayerChatted(player, message)
	if not AdminCommands.IsAdmin(player) then return end
	
	local prefix = Config.Admin.Prefix
	if message:sub(1, #prefix) ~= prefix then return end
	
	local command, args = AdminCommands.ParseCommand(message)
	if not command then return end
	
	local handler = Commands[command]
	if handler then
		local success, result = pcall(handler, player, args)
		if success and result then
			-- Send feedback to admin
			local DonationEvents = ReplicatedStorage:WaitForChild("DonationEvents")
			local OnAdminFeedback = DonationEvents:WaitForChild("OnAdminFeedback")
			OnAdminFeedback:FireClient(player, result)
		elseif not success then
			warn("[DonationPack] Command error:", result)
		end
	else
		-- Unknown command
		local DonationEvents = ReplicatedStorage:WaitForChild("DonationEvents")
		local OnAdminFeedback = DonationEvents:WaitForChild("OnAdminFeedback")
		OnAdminFeedback:FireClient(player, "Unknown command: " .. command)
	end
end

-- Connect chat listener for all players
Players.PlayerAdded:Connect(function(player)
	player.Chatted:Connect(function(message)
		AdminCommands.OnPlayerChatted(player, message)
	end)
end)

return AdminCommands
