--[[
	DONATION IDR PACK - Leaderboard Manager
	ServerScriptService
	
	Auto Update Leaderboard All Time
	Auto Update Top Daily Spender Screen
]]

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(script.Parent.DonationConfig)

local LeaderboardManager = {}

-- DataStores
local AllTimeStore = DataStoreService:GetOrderedDataStore(Config.Leaderboard.AllTimeStore)
local DailyStore = DataStoreService:GetOrderedDataStore(Config.Leaderboard.DailyStore .. "_" .. os.date("%Y%m%d"))

-- Cached leaderboard data
LeaderboardManager.AllTimeCache = {}
LeaderboardManager.DailyCache = {}
LeaderboardManager.LastDailyReset = os.date("%Y%m%d")

------------------------------------------------------
-- ADD DONATION TO LEADERBOARDS
------------------------------------------------------
function LeaderboardManager.AddDonation(donationData)
	local key = donationData.DonorName:gsub("[^%w]", "_") -- sanitize key
	local amount = donationData.Amount
	
	-- Update All-Time leaderboard
	pcall(function()
		AllTimeStore:IncrementAsync(key, amount)
	end)
	
	-- Check if we need to reset daily store (new day)
	local today = os.date("%Y%m%d")
	if today ~= LeaderboardManager.LastDailyReset then
		DailyStore = DataStoreService:GetOrderedDataStore(Config.Leaderboard.DailyStore .. "_" .. today)
		LeaderboardManager.LastDailyReset = today
		LeaderboardManager.DailyCache = {}
	end
	
	-- Update Daily leaderboard
	pcall(function()
		DailyStore:IncrementAsync(key, amount)
	end)
	
	-- Trigger leaderboard update
	LeaderboardManager.UpdateCaches()
end

------------------------------------------------------
-- FETCH LEADERBOARD DATA
------------------------------------------------------
function LeaderboardManager.GetAllTimeTop(count)
	count = count or Config.Leaderboard.MaxDisplayEntries
	local success, pages = pcall(function()
		return AllTimeStore:GetSortedAsync(false, count)
	end)
	
	if success and pages then
		local data = pages:GetCurrentPage()
		local leaderboard = {}
		
		for rank, entry in ipairs(data) do
			table.insert(leaderboard, {
				Rank = rank,
				Name = entry.key:gsub("_", " "),
				Amount = entry.value,
			})
		end
		
		return leaderboard
	end
	
	return {}
end

function LeaderboardManager.GetDailyTop(count)
	count = count or Config.Leaderboard.MaxDisplayEntries
	
	-- Ensure we're using today's store
	local today = os.date("%Y%m%d")
	if today ~= LeaderboardManager.LastDailyReset then
		DailyStore = DataStoreService:GetOrderedDataStore(Config.Leaderboard.DailyStore .. "_" .. today)
		LeaderboardManager.LastDailyReset = today
	end
	
	local success, pages = pcall(function()
		return DailyStore:GetSortedAsync(false, count)
	end)
	
	if success and pages then
		local data = pages:GetCurrentPage()
		local leaderboard = {}
		
		for rank, entry in ipairs(data) do
			table.insert(leaderboard, {
				Rank = rank,
				Name = entry.key:gsub("_", " "),
				Amount = entry.value,
			})
		end
		
		return leaderboard
	end
	
	return {}
end

------------------------------------------------------
-- CACHE MANAGEMENT
------------------------------------------------------
function LeaderboardManager.UpdateCaches()
	LeaderboardManager.AllTimeCache = LeaderboardManager.GetAllTimeTop()
	LeaderboardManager.DailyCache = LeaderboardManager.GetDailyTop()
	
	-- Fire event to update client displays
	local DonationEvents = ReplicatedStorage:FindFirstChild("DonationEvents")
	if DonationEvents then
		local OnLeaderboardUpdate = DonationEvents:FindFirstChild("OnLeaderboardUpdate")
		if OnLeaderboardUpdate then
			OnLeaderboardUpdate:FireAllClients({
				AllTime = LeaderboardManager.AllTimeCache,
				Daily = LeaderboardManager.DailyCache,
			})
		end
	end
end

------------------------------------------------------
-- AUTO-UPDATE LOOP
------------------------------------------------------
spawn(function()
	while true do
		wait(Config.Leaderboard.LeaderboardUpdateInterval)
		
		local success, err = pcall(function()
			LeaderboardManager.UpdateCaches()
		end)
		
		if not success and Config.General.DebugMode then
			warn("[DonationPack] Leaderboard update error:", err)
		end
	end
end)

------------------------------------------------------
-- SURFACE GUI UPDATE (In-Game Screens)
------------------------------------------------------
function LeaderboardManager.UpdateSurfaceGui()
	if not Config.Leaderboard.ShowOnSurfaceGui then return end
	
	-- Find all leaderboard display parts in workspace
	local workspace = game:GetService("Workspace")
	
	-- All-Time Leaderboard Screen
	local allTimeScreen = workspace:FindFirstChild("AllTimeLeaderboard", true)
	if allTimeScreen and allTimeScreen:FindFirstChild("SurfaceGui") then
		local gui = allTimeScreen.SurfaceGui
		local listFrame = gui:FindFirstChild("ListFrame")
		if listFrame then
			-- Clear existing entries
			for _, child in ipairs(listFrame:GetChildren()) do
				if child:IsA("Frame") then
					child:Destroy()
				end
			end
			
			-- Populate with cached data
			for i, entry in ipairs(LeaderboardManager.AllTimeCache) do
				local entryFrame = Instance.new("Frame")
				entryFrame.Name = "Entry_" .. i
				entryFrame.Size = UDim2.new(1, 0, 0, 30)
				entryFrame.Position = UDim2.new(0, 0, 0, (i-1) * 32)
				entryFrame.BackgroundTransparency = 0.5
				entryFrame.BackgroundColor3 = i <= 3 and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(50, 50, 50)
				entryFrame.Parent = listFrame
				
				-- Rank
				local rankLabel = Instance.new("TextLabel")
				rankLabel.Name = "Rank"
				rankLabel.Size = UDim2.new(0.15, 0, 1, 0)
				rankLabel.Text = "#" .. entry.Rank
				rankLabel.TextColor3 = Color3.new(1, 1, 1)
				rankLabel.BackgroundTransparency = 1
				rankLabel.Font = Enum.Font.GothamBold
				rankLabel.TextSize = 14
				rankLabel.Parent = entryFrame
				
				-- Name
				local nameLabel = Instance.new("TextLabel")
				nameLabel.Name = "Name"
				nameLabel.Size = UDim2.new(0.5, 0, 1, 0)
				nameLabel.Position = UDim2.new(0.15, 0, 0, 0)
				nameLabel.Text = entry.Name
				nameLabel.TextColor3 = Color3.new(1, 1, 1)
				nameLabel.BackgroundTransparency = 1
				nameLabel.Font = Enum.Font.Gotham
				nameLabel.TextSize = 12
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.Parent = entryFrame
				
				-- Amount
				local amountLabel = Instance.new("TextLabel")
				amountLabel.Name = "Amount"
				amountLabel.Size = UDim2.new(0.35, 0, 1, 0)
				amountLabel.Position = UDim2.new(0.65, 0, 0, 0)
				amountLabel.Text = "Rp" .. tostring(entry.Amount)
				amountLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
				amountLabel.BackgroundTransparency = 1
				amountLabel.Font = Enum.Font.GothamBold
				amountLabel.TextSize = 12
				amountLabel.TextXAlignment = Enum.TextXAlignment.Right
				amountLabel.Parent = entryFrame
			end
		end
	end
	
	-- Daily Top Spender Screen
	local dailyScreen = workspace:FindFirstChild("DailyLeaderboard", true)
	if dailyScreen and dailyScreen:FindFirstChild("SurfaceGui") then
		local gui = dailyScreen.SurfaceGui
		local listFrame = gui:FindFirstChild("ListFrame")
		if listFrame then
			for _, child in ipairs(listFrame:GetChildren()) do
				if child:IsA("Frame") then
					child:Destroy()
				end
			end
			
			for i, entry in ipairs(LeaderboardManager.DailyCache) do
				local entryFrame = Instance.new("Frame")
				entryFrame.Name = "Entry_" .. i
				entryFrame.Size = UDim2.new(1, 0, 0, 30)
				entryFrame.Position = UDim2.new(0, 0, 0, (i-1) * 32)
				entryFrame.BackgroundTransparency = 0.5
				entryFrame.BackgroundColor3 = i == 1 and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(50, 50, 50)
				entryFrame.Parent = listFrame
				
				local rankLabel = Instance.new("TextLabel")
				rankLabel.Name = "Rank"
				rankLabel.Size = UDim2.new(0.15, 0, 1, 0)
				rankLabel.Text = "#" .. entry.Rank
				rankLabel.TextColor3 = Color3.new(1, 1, 1)
				rankLabel.BackgroundTransparency = 1
				rankLabel.Font = Enum.Font.GothamBold
				rankLabel.TextSize = 14
				rankLabel.Parent = entryFrame
				
				local nameLabel = Instance.new("TextLabel")
				nameLabel.Name = "Name"
				nameLabel.Size = UDim2.new(0.5, 0, 1, 0)
				nameLabel.Position = UDim2.new(0.15, 0, 0, 0)
				nameLabel.Text = entry.Name
				nameLabel.TextColor3 = Color3.new(1, 1, 1)
				nameLabel.BackgroundTransparency = 1
				nameLabel.Font = Enum.Font.Gotham
				nameLabel.TextSize = 12
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.Parent = entryFrame
				
				local amountLabel = Instance.new("TextLabel")
				amountLabel.Name = "Amount"
				amountLabel.Size = UDim2.new(0.35, 0, 1, 0)
				amountLabel.Position = UDim2.new(0.65, 0, 0, 0)
				amountLabel.Text = "Rp" .. tostring(entry.Amount)
				amountLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
				amountLabel.BackgroundTransparency = 1
				amountLabel.Font = Enum.Font.GothamBold
				amountLabel.TextSize = 12
				amountLabel.TextXAlignment = Enum.TextXAlignment.Right
				amountLabel.Parent = entryFrame
			end
		end
	end
end

-- Auto-update surface GUIs
spawn(function()
	wait(5) -- Wait for workspace to load
	while true do
		pcall(function()
			LeaderboardManager.UpdateSurfaceGui()
		end)
		wait(Config.Leaderboard.LeaderboardUpdateInterval)
	end
end)

------------------------------------------------------
-- RESET FUNCTIONS (Admin only)
------------------------------------------------------
function LeaderboardManager.ResetAllTime()
	-- Note: OrderedDataStore doesn't have RemoveAsync for all keys
	-- This creates a new version of the store
	local newStoreName = Config.Leaderboard.AllTimeStore .. "_" .. os.time()
	AllTimeStore = DataStoreService:GetOrderedDataStore(newStoreName)
	LeaderboardManager.AllTimeCache = {}
	LeaderboardManager.UpdateCaches()
	return true
end

function LeaderboardManager.ResetDaily()
	local newStoreName = Config.Leaderboard.DailyStore .. "_reset_" .. os.time()
	DailyStore = DataStoreService:GetOrderedDataStore(newStoreName)
	LeaderboardManager.DailyCache = {}
	LeaderboardManager.UpdateCaches()
	return true
end

return LeaderboardManager
