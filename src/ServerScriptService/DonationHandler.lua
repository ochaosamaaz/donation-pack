--[[
	DONATION IDR PACK - Main Donation Handler
	ServerScriptService
	
	Handles incoming donations from Saweria, Socialbuzz, Bagi-Bagi
	Processes webhooks, updates leaderboards, triggers effects
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Modules
local Config = require(script.Parent.DonationConfig)
local LeaderboardManager = require(script.Parent.LeaderboardManager)
local EffectsManager = require(script.Parent.EffectsManager)

-- RemoteEvents
local DonationEvents = ReplicatedStorage:WaitForChild("DonationEvents")
local OnDonationReceived = DonationEvents:WaitForChild("OnDonationReceived")
local OnLeaderboardUpdate = DonationEvents:WaitForChild("OnLeaderboardUpdate")
local OnNotification = DonationEvents:WaitForChild("OnNotification")

-- DataStores
local PlayerDataStore = DataStoreService:GetDataStore(Config.General.PlayerDataStore)

------------------------------------------------------
-- DONATION PROCESSING
------------------------------------------------------
local DonationHandler = {}

function DonationHandler.ProcessDonation(donationData)
	--[[
		donationData = {
			DonorName = string,
			Amount = number (IDR),
			Message = string,
			Platform = string ("Saweria" | "Socialbuzz" | "BagiBagi"),
			Timestamp = number,
			TargetPlayer = string (Roblox username or UserId, optional),
		}
	]]
	
	if Config.General.DebugMode then
		print("[DonationPack] Processing donation:", HttpService:JSONEncode(donationData))
	end
	
	-- Validate donation data
	if not donationData.DonorName or not donationData.Amount then
		warn("[DonationPack] Invalid donation data received")
		return false
	end
	
	-- Ensure amount is a number
	donationData.Amount = tonumber(donationData.Amount) or 0
	if donationData.Amount <= 0 then
		warn("[DonationPack] Invalid donation amount:", donationData.Amount)
		return false
	end
	
	-- Add timestamp if not present
	if not donationData.Timestamp then
		donationData.Timestamp = os.time()
	end
	
	-- Update leaderboards
	LeaderboardManager.AddDonation(donationData)
	
	-- Find target player in server (if specified)
	local targetPlayer = nil
	if donationData.TargetPlayer then
		targetPlayer = DonationHandler.FindPlayer(donationData.TargetPlayer)
	end
	
	-- Update player leaderstats if they're in server
	if targetPlayer then
		DonationHandler.UpdatePlayerStats(targetPlayer, donationData.Amount)
	end
	
	-- Trigger effects
	if Config.Effects.Enabled then
		EffectsManager.TriggerDonationEffect(donationData, targetPlayer)
	end
	
	-- Notify all clients
	OnDonationReceived:FireAllClients(donationData)
	
	-- Send notification
	if Config.General.ShowDonationNotification then
		local notifData = {
			Title = "Donasi Diterima!",
			Message = string.format("%s mendonasi %s%s", 
				donationData.DonorName,
				Config.General.CurrencyPrefix,
				DonationHandler.FormatNumber(donationData.Amount)
			),
			Duration = Config.General.NotificationDuration,
			Platform = donationData.Platform,
		}
		OnNotification:FireAllClients(notifData)
	end
	
	if Config.General.DebugMode then
		print("[DonationPack] Donation processed successfully!")
	end
	
	return true
end

------------------------------------------------------
-- PLAYER DATA MANAGEMENT
------------------------------------------------------
function DonationHandler.UpdatePlayerStats(player, amount)
	-- Update leaderstats
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local totalStat = leaderstats:FindFirstChild(Config.Leaderstats.StatName_Total)
		if totalStat then
			totalStat.Value = totalStat.Value + amount
		end
		
		local countStat = leaderstats:FindFirstChild(Config.Leaderstats.StatName_Count)
		if countStat then
			countStat.Value = countStat.Value + 1
		end
	end
	
	-- Save to DataStore
	pcall(function()
		PlayerDataStore:UpdateAsync("Player_" .. player.UserId, function(oldData)
			oldData = oldData or {TotalDonated = 0, DonationCount = 0, History = {}}
			oldData.TotalDonated = (oldData.TotalDonated or 0) + amount
			oldData.DonationCount = (oldData.DonationCount or 0) + 1
			
			-- Keep last 50 donations in history
			table.insert(oldData.History, 1, {
				Amount = amount,
				Timestamp = os.time(),
			})
			if #oldData.History > 50 then
				table.remove(oldData.History, #oldData.History)
			end
			
			return oldData
		end)
	end)
end

function DonationHandler.LoadPlayerData(player)
	local success, data = pcall(function()
		return PlayerDataStore:GetAsync("Player_" .. player.UserId)
	end)
	
	if success and data then
		return data
	end
	return {TotalDonated = 0, DonationCount = 0, History = {}}
end

------------------------------------------------------
-- UTILITY FUNCTIONS
------------------------------------------------------
function DonationHandler.FindPlayer(identifier)
	-- Try to find by username
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Name:lower() == tostring(identifier):lower() then
			return player
		end
		if player.DisplayName:lower() == tostring(identifier):lower() then
			return player
		end
	end
	
	-- Try to find by UserId
	local userId = tonumber(identifier)
	if userId then
		for _, player in ipairs(Players:GetPlayers()) do
			if player.UserId == userId then
				return player
			end
		end
	end
	
	return nil
end

function DonationHandler.FormatNumber(number)
	local formatted = tostring(number)
	local k
	while true do
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1.%2')
		if k == 0 then break end
	end
	return formatted
end

------------------------------------------------------
-- PLAYER JOIN/LEAVE HANDLING
------------------------------------------------------
Players.PlayerAdded:Connect(function(player)
	-- Create leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	
	if Config.Leaderstats.ShowTotalDonated then
		local totalStat = Instance.new("IntValue")
		totalStat.Name = Config.Leaderstats.StatName_Total
		totalStat.Parent = leaderstats
	end
	
	if Config.Leaderstats.ShowDonationCount then
		local countStat = Instance.new("IntValue")
		countStat.Name = Config.Leaderstats.StatName_Count
		countStat.Parent = leaderstats
	end
	
	-- Load saved data
	local data = DonationHandler.LoadPlayerData(player)
	
	local totalStat = leaderstats:FindFirstChild(Config.Leaderstats.StatName_Total)
	if totalStat then
		totalStat.Value = data.TotalDonated
	end
	
	local countStat = leaderstats:FindFirstChild(Config.Leaderstats.StatName_Count)
	if countStat then
		countStat.Value = data.DonationCount
	end
	
	if Config.General.DebugMode then
		print("[DonationPack] Player loaded:", player.Name, "Total:", data.TotalDonated)
	end
end)

return DonationHandler
