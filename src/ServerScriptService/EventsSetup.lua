--[[
	DONATION IDR PACK - Events Setup Script
	ServerScriptService
	
	Creates all RemoteEvents on server start
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create DonationEvents folder
local folder = Instance.new("Folder")
folder.Name = "DonationEvents"
folder.Parent = ReplicatedStorage

local events = {
	"OnDonationReceived",
	"OnLeaderboardUpdate",
	"OnNotification",
	"OnEffectTrigger",
	"OnAdminFeedback",
	"RequestLeaderboard",
}

for _, eventName in ipairs(events) do
	local event = Instance.new("RemoteEvent")
	event.Name = eventName
	event.Parent = folder
end

local functions = {
	"GetLeaderboardData",
	"GetServerStatus",
}

for _, funcName in ipairs(functions) do
	local func = Instance.new("RemoteFunction")
	func.Name = funcName
	func.Parent = folder
end

print("[DonationPack] Events setup complete!")
