--[[
	DONATION IDR PACK - Webhook Handler
	ServerScriptService
	
	Receives incoming webhooks from donation platforms via HttpService
	Parses and validates data, then forwards to DonationHandler
	
	NOTE: Roblox doesn't support incoming HTTP requests directly.
	This script polls an external middleware/API that queues donations.
	
	You need to set up a simple middleware (included in /web-dashboard/)
	that receives webhooks from Saweria/Socialbuzz/Bagi-Bagi and queues them.
]]

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.DonationConfig)
local DonationHandler = require(script.Parent.DonationHandler)

local WebhookHandler = {}

-- Polling interval (seconds)
local POLL_INTERVAL = 3
local lastPollTime = 0

------------------------------------------------------
-- PLATFORM PARSERS
------------------------------------------------------

-- Parse Saweria webhook data
function WebhookHandler.ParseSaweria(rawData)
	local donations = {}
	
	if rawData and type(rawData) == "table" then
		for _, item in ipairs(rawData) do
			table.insert(donations, {
				DonorName = item.donator_name or item.name or "Anonymous",
				Amount = tonumber(item.amount) or 0,
				Message = item.message or "",
				Platform = "Saweria",
				Timestamp = item.created_at or os.time(),
				TargetPlayer = item.target_player or nil,
			})
		end
	end
	
	return donations
end

-- Parse Socialbuzz webhook data
function WebhookHandler.ParseSocialbuzz(rawData)
	local donations = {}
	
	if rawData and type(rawData) == "table" then
		for _, item in ipairs(rawData) do
			table.insert(donations, {
				DonorName = item.supporter_name or item.name or "Anonymous",
				Amount = tonumber(item.amount_raw) or tonumber(item.amount) or 0,
				Message = item.message or item.note or "",
				Platform = "Socialbuzz",
				Timestamp = item.timestamp or os.time(),
				TargetPlayer = item.target_player or nil,
			})
		end
	end
	
	return donations
end

-- Parse Bagi-Bagi webhook data
function WebhookHandler.ParseBagiBagi(rawData)
	local donations = {}
	
	if rawData and type(rawData) == "table" then
		for _, item in ipairs(rawData) do
			table.insert(donations, {
				DonorName = item.sender_name or item.from or "Anonymous",
				Amount = tonumber(item.amount) or 0,
				Message = item.message or item.text or "",
				Platform = "BagiBagi",
				Timestamp = item.time or os.time(),
				TargetPlayer = item.target_player or nil,
			})
		end
	end
	
	return donations
end

------------------------------------------------------
-- POLLING SYSTEM
------------------------------------------------------

function WebhookHandler.PollDonations()
	local allDonations = {}
	
	-- Poll each enabled platform
	for platformName, platformConfig in pairs(Config.Platforms) do
		if platformConfig.Enabled then
			local success, result = pcall(function()
				-- Request queued donations from middleware
				local url = string.format(
					"%s/api/donations/pending?secret=%s&server_id=%s",
					platformConfig.BaseURL,
					platformConfig.APIKey,
					game.JobId
				)
				
				-- For middleware setup, use the web-dashboard endpoint
				if Config.WebDashboard.Enabled then
					url = string.format(
						"YOUR_MIDDLEWARE_URL/api/poll?platform=%s&secret=%s&server_id=%s",
						platformName:lower(),
						Config.WebDashboard.ServerSecret,
						game.JobId
					)
				end
				
				local response = HttpService:RequestAsync({
					Url = url,
					Method = "GET",
					Headers = {
						["Content-Type"] = "application/json",
						["Authorization"] = "Bearer " .. platformConfig.APIKey,
					},
				})
				
				if response.StatusCode == 200 then
					local data = HttpService:JSONDecode(response.Body)
					return data
				end
				
				return nil
			end)
			
			if success and result then
				local parser = WebhookHandler["Parse" .. platformName]
				if parser then
					local parsed = parser(result.donations or result.data or result)
					for _, donation in ipairs(parsed) do
						table.insert(allDonations, donation)
					end
				end
			elseif not success and Config.General.DebugMode then
				warn("[DonationPack] Poll failed for", platformName, ":", result)
			end
		end
	end
	
	return allDonations
end

function WebhookHandler.ProcessPolledDonations()
	local donations = WebhookHandler.PollDonations()
	
	for _, donationData in ipairs(donations) do
		DonationHandler.ProcessDonation(donationData)
	end
	
	if #donations > 0 and Config.General.DebugMode then
		print("[DonationPack] Processed", #donations, "new donations")
	end
end

------------------------------------------------------
-- TEST DONATION (for admin testing)
------------------------------------------------------
function WebhookHandler.SendTestDonation(donorName, amount, message, platform)
	local testData = {
		DonorName = donorName or "TestUser",
		Amount = amount or 10000,
		Message = message or "This is a test donation!",
		Platform = platform or "Saweria",
		Timestamp = os.time(),
		TargetPlayer = nil,
	}
	
	return DonationHandler.ProcessDonation(testData)
end

------------------------------------------------------
-- MAIN LOOP
------------------------------------------------------
spawn(function()
	while true do
		wait(POLL_INTERVAL)
		
		local success, err = pcall(function()
			WebhookHandler.ProcessPolledDonations()
		end)
		
		if not success and Config.General.DebugMode then
			warn("[DonationPack] Polling error:", err)
		end
	end
end)

-- Send server status to web dashboard periodically
if Config.WebDashboard.Enabled then
	spawn(function()
		while true do
			wait(Config.WebDashboard.StatusUpdateInterval)
			
			pcall(function()
				local statusData = {
					server_id = game.JobId,
					place_id = game.PlaceId,
					players = #Players:GetPlayers(),
					max_players = Players.MaxPlayers,
					uptime = workspace.DistributedGameTime,
					timestamp = os.time(),
				}
				
				HttpService:RequestAsync({
					Url = "YOUR_MIDDLEWARE_URL/api/status/update",
					Method = "POST",
					Headers = {
						["Content-Type"] = "application/json",
						["Authorization"] = "Bearer " .. Config.WebDashboard.ServerSecret,
					},
					Body = HttpService:JSONEncode(statusData),
				})
			end)
		end
	end)
end

return WebhookHandler
