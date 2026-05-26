--[[
	DONATION IDR PACK - Client Script
	StarterPlayerScripts
	
	Handles client-side UI notifications, effects rendering,
	and leaderboard display updates
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for events
local DonationEvents = ReplicatedStorage:WaitForChild("DonationEvents")
local OnDonationReceived = DonationEvents:WaitForChild("OnDonationReceived")
local OnNotification = DonationEvents:WaitForChild("OnNotification")
local OnEffectTrigger = DonationEvents:WaitForChild("OnEffectTrigger")
local OnLeaderboardUpdate = DonationEvents:WaitForChild("OnLeaderboardUpdate")
local OnAdminFeedback = DonationEvents:WaitForChild("OnAdminFeedback")


------------------------------------------------------
-- NOTIFICATION UI
------------------------------------------------------
local function CreateNotificationGui()
	local gui = Instance.new("ScreenGui")
	gui.Name = "DonationNotifications"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui
	
	local container = Instance.new("Frame")
	container.Name = "Container"
	container.Size = UDim2.new(0.3, 0, 0.4, 0)
	container.Position = UDim2.new(0.69, 0, 0.05, 0)
	container.BackgroundTransparency = 1
	container.Parent = gui
	
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = container
	
	return gui, container
end

local notifGui, notifContainer = CreateNotificationGui()

local function ShowNotification(data)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 60)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	frame.BackgroundTransparency = 0.1
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.Parent = notifContainer
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(100, 200, 255)
	stroke.Thickness = 1.5
	stroke.Parent = frame
	
	-- Platform color
	local platformColors = {
		Saweria = Color3.fromRGB(255, 165, 0),
		Socialbuzz = Color3.fromRGB(0, 200, 255),
		BagiBagi = Color3.fromRGB(0, 255, 100),
		Admin = Color3.fromRGB(255, 50, 50),
		Test = Color3.fromRGB(255, 255, 0),
	}
	stroke.Color = platformColors[data.Platform] or Color3.fromRGB(100, 200, 255)
	
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -10, 0, 20)
	title.Position = UDim2.new(0, 10, 0, 5)
	title.BackgroundTransparency = 1
	title.Text = data.Title or "Notification"
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = frame
	
	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.new(1, -10, 0, 30)
	msg.Position = UDim2.new(0, 10, 0, 25)
	msg.BackgroundTransparency = 1
	msg.Text = data.Message or ""
	msg.TextColor3 = Color3.fromRGB(200, 200, 200)
	msg.Font = Enum.Font.Gotham
	msg.TextSize = 12
	msg.TextXAlignment = Enum.TextXAlignment.Left
	msg.TextWrapped = true
	msg.Parent = frame
	
	-- Animate in
	frame.Position = UDim2.new(1, 0, 0, 0)
	local tweenIn = TweenService:Create(frame, TweenInfo.new(0.3), {
		Position = UDim2.new(0, 0, 0, 0)
	})
	tweenIn:Play()
	
	-- Auto remove
	local duration = data.Duration or 5
	spawn(function()
		wait(duration)
		local tweenOut = TweenService:Create(frame, TweenInfo.new(0.3), {
			Position = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
		})
		tweenOut:Play()
		tweenOut.Completed:Wait()
		frame:Destroy()
	end)
end


------------------------------------------------------
-- EVENT HANDLERS
------------------------------------------------------
OnNotification.OnClientEvent:Connect(function(data)
	ShowNotification(data)
end)

OnDonationReceived.OnClientEvent:Connect(function(donationData)
	-- Show donation popup
	ShowNotification({
		Title = string.format("[%s] Donasi Masuk!", donationData.Platform),
		Message = string.format("%s - Rp%s\n%s",
			donationData.DonorName,
			tostring(donationData.Amount),
			donationData.Message or ""
		),
		Duration = 6,
		Platform = donationData.Platform,
	})
end)

OnEffectTrigger.OnClientEvent:Connect(function(effectData)
	-- Client-side effect sound/UI enhancement
	-- The actual particle effects are handled server-side
	if effectData.TargetPlayer == player.Name then
		ShowNotification({
			Title = "Effect Applied!",
			Message = effectData.EffectName .. " effect for " .. effectData.Duration .. "s",
			Duration = 3,
			Platform = effectData.Platform,
		})
	end
end)

OnAdminFeedback.OnClientEvent:Connect(function(message)
	ShowNotification({
		Title = "[ADMIN]",
		Message = message,
		Duration = 5,
		Platform = "Admin",
	})
end)

OnLeaderboardUpdate.OnClientEvent:Connect(function(data)
	-- Update local leaderboard cache for UI
	-- Can be extended with custom leaderboard GUI
end)

print("[DonationPack] Client loaded!")
