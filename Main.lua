wait("0.01")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer

if not UserInputService.TouchEnabled then
	return
end

local targetFPS = 300
local frameTime = 1 / targetFPS

local lastTime = tick()

RunService.Heartbeat:Connect(function()
	local currentTime = tick()
	local delta = currentTime - lastTime
	
	if delta < frameTime then
		local waitTime = frameTime - delta
		if waitTime > 0 then
			task.wait(waitTime)
		end
	end
	
	lastTime = tick()
end)

local function preloadMap()
	local assets = {}
	local character = player.Character or player.CharacterAdded:Wait()
	local rootPart = character:WaitForChild("HumanoidRootPart", 5)
	if not rootPart then return end
	
	for _, obj in ipairs(Workspace:GetDescendants()) do
		local pos = nil
		if obj:IsA("BasePart") then
			pos = obj.Position
		elseif (obj:IsA("Decal") or obj:IsA("Texture")) and obj.Parent and obj.Parent:IsA("BasePart") then
			pos = obj.Parent.Position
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
		if obj:IsA("Decal") or obj:IsA("Texture") then
			obj.Transparency = 0
		end
	end
end

task.defer(showHiddenDecals)

Lighting.Technology = Enum.Technology.Future
Lighting.GlobalShadows = true
Lighting.Brightness = 0.01
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0
Lighting.FogEnd = 100000
Lighting.FogStart = 0

Workspace.StreamingEnabled = true
Workspace.Terrain.WaterWaveSize = 0
Workspace.Terrain.WaterWaveSpeed = 0
Workspace.Terrain.WaterReflectance = 0

for _, v in ipairs(Workspace:GetDescendants()) do
	if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
		v.Enabled = false
	end
end

local function optimizeFPS()
	Stats.GraphicsMode = Enum.GraphicsMode.Automatic
end

task.defer(optimizeFPS)

task.spawn(function()
	while true do
		task.wait(1)
		pcall(function()
			setfpscap(targetFPS)
		end)
	end
end)
