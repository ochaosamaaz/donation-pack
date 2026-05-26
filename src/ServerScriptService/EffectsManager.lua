--[[
	DONATION IDR PACK - Effects Manager
	ServerScriptService
	
	New Effect Donation In Player
	Easy Config Donation with Effect or naah
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(script.Parent.DonationConfig)

local EffectsManager = {}

------------------------------------------------------
-- EFFECT DEFINITIONS
------------------------------------------------------
local EffectDefinitions = {
	Sparkle = {
		ParticleProperties = {
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 100)),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.5),
				NumberSequenceKeypoint.new(0.5, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Lifetime = NumberRange.new(0.5, 1.5),
			Rate = 30,
			Speed = NumberRange.new(2, 5),
			SpreadAngle = Vector2.new(180, 180),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			LightEmission = 1,
			Texture = "rbxassetid://6490035152", -- star particle
		},
		LightColor = Color3.fromRGB(255, 255, 100),
		LightRange = 8,
	},
	
	Fire = {
		ParticleProperties = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 50, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 0, 0)),
			}),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(0.5, 1.5),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Lifetime = NumberRange.new(0.3, 1),
			Rate = 50,
			Speed = NumberRange.new(3, 8),
			SpreadAngle = Vector2.new(20, 20),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			}),
			LightEmission = 0.8,
			Texture = "rbxassetid://6490035152",
		},
		LightColor = Color3.fromRGB(255, 100, 0),
		LightRange = 12,
	},
	
	Rainbow = {
		ParticleProperties = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 127, 0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(0.83, Color3.fromRGB(75, 0, 130)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(148, 0, 211)),
			}),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(0.5, 1.2),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Lifetime = NumberRange.new(1, 2),
			Rate = 60,
			Speed = NumberRange.new(2, 6),
			SpreadAngle = Vector2.new(180, 180),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0.8),
			}),
			LightEmission = 1,
			Texture = "rbxassetid://6490035152",
		},
		LightColor = Color3.fromRGB(255, 255, 255),
		LightRange = 15,
	},
	
	Galaxy = {
		ParticleProperties = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 0, 200)),
				ColorSequenceKeypoint.new(0.3, Color3.fromRGB(0, 50, 255)),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(200, 0, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 0, 100)),
			}),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.5),
				NumberSequenceKeypoint.new(0.5, 2),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Lifetime = NumberRange.new(1, 3),
			Rate = 80,
			Speed = NumberRange.new(1, 4),
			SpreadAngle = Vector2.new(360, 360),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-100, 100),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			}),
			LightEmission = 1,
			Texture = "rbxassetid://6490035152",
		},
		LightColor = Color3.fromRGB(150, 0, 255),
		LightRange = 20,
	},
	
	Legendary = {
		ParticleProperties = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 215, 0)),
			}),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 2.5),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Lifetime = NumberRange.new(1.5, 3),
			Rate = 100,
			Speed = NumberRange.new(3, 10),
			SpreadAngle = Vector2.new(360, 360),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-200, 200),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.7, 0.3),
				NumberSequenceKeypoint.new(1, 1),
			}),
			LightEmission = 1,
			Texture = "rbxassetid://6490035152",
		},
		LightColor = Color3.fromRGB(255, 215, 0),
		LightRange = 30,
		ExtraEffects = {"Beam", "Trail"},
	},
}

------------------------------------------------------
-- DETERMINE EFFECT TIER
------------------------------------------------------
function EffectsManager.GetEffectTier(amount)
	for _, tier in ipairs(Config.Effects.Tiers) do
		if amount >= tier.MinAmount and amount <= tier.MaxAmount then
			return tier
		end
	end
	return Config.Effects.Tiers[1] -- fallback to lowest tier
end

------------------------------------------------------
-- TRIGGER EFFECT ON PLAYER
------------------------------------------------------
function EffectsManager.TriggerDonationEffect(donationData, targetPlayer)
	if not Config.Effects.Enabled then return end
	
	local tier = EffectsManager.GetEffectTier(donationData.Amount)
	local effectDef = EffectDefinitions[tier.EffectName]
	
	if not effectDef then
		warn("[DonationPack] Effect not found:", tier.EffectName)
		return
	end
	
	-- Fire to all clients to render effect
	local DonationEvents = ReplicatedStorage:WaitForChild("DonationEvents")
	local OnEffectTrigger = DonationEvents:WaitForChild("OnEffectTrigger")
	
	local effectData = {
		EffectName = tier.EffectName,
		Duration = tier.Duration,
		TargetPlayer = targetPlayer and targetPlayer.Name or nil,
		DonorName = donationData.DonorName,
		Amount = donationData.Amount,
		Platform = donationData.Platform,
	}
	
	OnEffectTrigger:FireAllClients(effectData)
	
	-- Apply server-side particle on character (visible to all)
	if targetPlayer and targetPlayer.Character then
		EffectsManager.ApplyParticleEffect(targetPlayer.Character, effectDef, tier.Duration)
	else
		-- If no specific target, apply to all players
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then
				EffectsManager.ApplyParticleEffect(player.Character, effectDef, tier.Duration)
			end
		end
	end
end

------------------------------------------------------
-- APPLY PARTICLE EFFECT TO CHARACTER
------------------------------------------------------
function EffectsManager.ApplyParticleEffect(character, effectDef, duration)
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end
	
	-- Create attachment for particles
	local attachment = Instance.new("Attachment")
	attachment.Name = "DonationEffect"
	attachment.Parent = humanoidRootPart
	
	-- Create particle emitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "DonationParticle"
	
	-- Apply properties from definition
	for prop, value in pairs(effectDef.ParticleProperties) do
		pcall(function()
			emitter[prop] = value
		end)
	end
	
	emitter.Parent = attachment
	
	-- Create point light
	local light = Instance.new("PointLight")
	light.Name = "DonationLight"
	light.Color = effectDef.LightColor
	light.Range = effectDef.LightRange
	light.Brightness = 2
	light.Parent = humanoidRootPart
	
	-- Clean up after duration
	spawn(function()
		wait(duration)
		
		-- Fade out
		emitter.Enabled = false
		wait(2) -- Let remaining particles die
		
		if attachment and attachment.Parent then
			attachment:Destroy()
		end
		if light and light.Parent then
			light:Destroy()
		end
	end)
end

------------------------------------------------------
-- REMOVE ALL EFFECTS FROM PLAYER
------------------------------------------------------
function EffectsManager.ClearEffects(player)
	if player.Character then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			for _, child in ipairs(hrp:GetChildren()) do
				if child.Name == "DonationEffect" or child.Name == "DonationLight" then
					child:Destroy()
				end
			end
		end
	end
end

return EffectsManager
