--[[
	DONATION IDR PACK - Remote Events Setup
	Place this in ReplicatedStorage as a Folder named "DonationEvents"
	
	This script creates the required RemoteEvents/RemoteFunctions.
	Run once via ServerScriptService or create manually in Studio.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function Setup()
	local folder = Instance.new("Folder")
	folder.Name = "DonationEvents"
	folder.Parent = ReplicatedStorage
	
	-- Events
	local events = {
		"OnDonationReceived",  -- Server -> All Clients
		"OnLeaderboardUpdate", -- Server -> All Clients
		"OnNotification",      -- Server -> All Clients
		"OnEffectTrigger",     -- Server -> All Clients
		"OnAdminFeedback",     -- Server -> Specific Client
		"RequestLeaderboard",  -- Client -> Server
	}
	
	for _, eventName in ipairs(events) do
		local event = Instance.new("RemoteEvent")
		event.Name = eventName
		event.Parent = folder
	end
	
	-- Functions
	local functions = {
		"GetLeaderboardData",
		"GetServerStatus",
	}
	
	for _, funcName in ipairs(functions) do
		local func = Instance.new("RemoteFunction")
		func.Name = funcName
		func.Parent = folder
	end
	
	return folder
end

return Setup
