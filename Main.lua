wait("0.01")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

if not UserInputService.TouchEnabled then
	return
end

local function preloadMap()
	local assets = {}
	local character = player.Character or player.CharacterAdded:Wait()
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		local pos = nil
		if obj:IsA("BasePart") then
			pos = obj.Position
		elseif obj:IsA("Decal") or obj:IsA("Texture") then
			if obj.Parent and obj.Parent:IsA("BasePart") then
				pos = obj.Parent.Position
			end
		elseif obj:IsA("Model") and obj.PrimaryPart then
			pos = obj.PrimaryPart.Position
		end
		if pos and (pos - rootPart.Position).Magnitude <= 1000 then
			table.insert(assets, obj)
		end
	end
	pcall(function()
		ContentProvider:PreloadAsync(assets)
	end)
end

task.defer(preloadMap)

local function showHiddenDecals()
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Decal") then
			obj.Transparency = 0
		end
	end
end

task.defer(showHiddenDecals)

Lighting.Technology = Enum.Technology.Future
Lighting.GlobalShadows = false
Lighting.Brightness = 0
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0

RunService.Heartbeat:Connect(function()
end)
