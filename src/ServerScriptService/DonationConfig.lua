--[[
	DONATION IDR PACK - Configuration Module
	Compatible: Saweria, Socialbuzz, Bagi-Bagi
	
	Easy Config - Just fill in your API keys and customize settings!
]]

local Config = {}

------------------------------------------------------
-- PLATFORM SETTINGS
------------------------------------------------------
Config.Platforms = {
	Saweria = {
		Enabled = true,
		APIKey = "YOUR_SAWERIA_API_KEY_HERE",
		WebhookSecret = "YOUR_SAWERIA_WEBHOOK_SECRET",
		BaseURL = "https://api.saweria.co",
	},
	Socialbuzz = {
		Enabled = true,
		APIKey = "YOUR_SOCIALBUZZ_API_KEY_HERE",
		WebhookSecret = "YOUR_SOCIALBUZZ_WEBHOOK_SECRET",
		BaseURL = "https://api.sociabuzz.com",
	},
	BagiBagi = {
		Enabled = true,
		APIKey = "YOUR_BAGIBAGI_API_KEY_HERE",
		WebhookSecret = "YOUR_BAGIBAGI_WEBHOOK_SECRET",
		BaseURL = "https://api.bfrfragi.com",
	},
}

------------------------------------------------------
-- DONATION EFFECTS SETTINGS
------------------------------------------------------
Config.Effects = {
	Enabled = true, -- Master toggle for all effects
	
	-- Effect per tier (IDR)
	Tiers = {
		{MinAmount = 1000, MaxAmount = 9999, EffectName = "Sparkle", Duration = 5},
		{MinAmount = 10000, MaxAmount = 49999, EffectName = "Fire", Duration = 8},
		{MinAmount = 50000, MaxAmount = 99999, EffectName = "Rainbow", Duration = 12},
		{MinAmount = 100000, MaxAmount = 499999, EffectName = "Galaxy", Duration = 15},
		{MinAmount = 500000, MaxAmount = math.huge, EffectName = "Legendary", Duration = 20},
	},
	
	-- Custom effects toggle per donation
	AllowCustomEffects = true,
}

------------------------------------------------------
-- LEADERBOARD SETTINGS
------------------------------------------------------
Config.Leaderboard = {
	-- DataStore names
	AllTimeStore = "DonationAllTime_v1",
	DailyStore = "DonationDaily_v1",
	
	-- Update intervals (seconds)
	LeaderboardUpdateInterval = 30,
	DailyResetHour = 0, -- Reset at midnight (server time)
	
	-- Display
	MaxDisplayEntries = 10,
	ShowOnSurfaceGui = true,
}

------------------------------------------------------
-- LEADERSTATS SETTINGS
------------------------------------------------------
Config.Leaderstats = {
	ShowTotalDonated = true,
	ShowDonationCount = true,
	StatName_Total = "Donated (IDR)",
	StatName_Count = "Donations",
}

------------------------------------------------------
-- ADMIN SETTINGS
------------------------------------------------------
Config.Admin = {
	-- Admin UserIds (Roblox UserId)
	AdminUserIds = {
		-- Add your UserId here, e.g.: 123456789
	},
	
	-- Admin commands prefix
	Prefix = "!",
	
	-- Commands available
	Commands = {
		"reset",        -- Reset leaderboard
		"kick",         -- Kick player
		"announce",     -- Server announcement
		"testdono",     -- Test donation
		"toggleeffect", -- Toggle effects on/off
		"addadmin",     -- Add temporary admin
		"removeadmin",  -- Remove temporary admin
		"serverstatus", -- Show server status
		"shutdown",     -- Shutdown server
	},
}

------------------------------------------------------
-- WEB DASHBOARD SETTINGS
------------------------------------------------------
Config.WebDashboard = {
	Enabled = true,
	-- Secret key for authentication between Roblox and web page
	ServerSecret = "CHANGE_THIS_TO_A_RANDOM_STRING",
	-- How often to send status updates (seconds)
	StatusUpdateInterval = 10,
}

------------------------------------------------------
-- GENERAL SETTINGS
------------------------------------------------------
Config.General = {
	-- Currency format
	CurrencyPrefix = "Rp",
	CurrencyLocale = "id-ID",
	
	-- Notification settings
	ShowDonationNotification = true,
	NotificationDuration = 5,
	
	-- DataStore
	PlayerDataStore = "DonationPlayerData_v1",
	
	-- Debug mode (extra prints in output)
	DebugMode = false,
}

return Config
