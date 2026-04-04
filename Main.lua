task.wait ("0.002")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

if not UserInputService.TouchEnabled or UserInputService.KeyboardEnabled then
	return
end

Lighting.Technology = Enum.Technology.Future
Lighting.GlobalShadows = false
Lighting.Brightness = 0
Lighting.Ambient = Color3.fromRGB(255, 255, 255)
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0

local function showAllDecals()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Decal") then
			obj.Transparency = 0
		end
	end
end

showAllDecals()

workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("Decal") then
		obj.Transparency = 0
	end
end)

local lastRequestPos = Vector3.new(0, 0, 0)
local lastPreloadTime = 0

local function preloadMapFast()
	local character = player.Character
	if not character then return end
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	
	local currentPos = rootPart.Position
	local distanceMoved = (currentPos - lastRequestPos).Magnitude
	
	if distanceMoved > 80 then
		pcall(function()
			player:RequestStreamAroundAsync(currentPos)
		end)
		lastRequestPos = currentPos
	end
	
	if tick() - lastPreloadTime < 4 then return end
	lastPreloadTime = tick()
	
	local assets = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("MeshPart") then
			local distance = (obj.Position - currentPos).Magnitude
			if distance <= 1000 and #assets < 250 then
				table.insert(assets, obj)
			end
		end
	end
	
	pcall(function()
		ContentProvider:PreloadAsync(assets)
	end)
end

player.CharacterAdded:Connect(preloadMapFast)
if player.Character then
	preloadMapFast()
end

RunService.Heartbeat:Connect(function()
	local character = player.Character
	if character then
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if rootPart then
			local currentPos = rootPart.Position
			if (currentPos - lastRequestPos).Magnitude > 80 then
				pcall(function()
					player:RequestStreamAroundAsync(currentPos)
				end)
				lastRequestPos = currentPos
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.01)
		preloadMapFast()
	end
end)
