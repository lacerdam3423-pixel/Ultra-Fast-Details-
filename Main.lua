local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserSettings = game:GetService("UserSettings")

local player = Players.LocalPlayer

if not UserInputService.TouchEnabled or UserInputService.KeyboardEnabled then return end

local function forceUltraQuality()
    local gameSettings = UserSettings:GetService("UserGameSettings")
    pcall(function()
        gameSettings.GraphicsMode = Enum.GraphicsMode.Manual
        gameSettings.QualityLevel = 21
    end)
end

local function showAllHiddenDecals()
    pcall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 0
            end
        end
    end)
end

local function preloadMapFast()
    local character = player.Character or player.CharacterAdded:Wait()
    local root = character:WaitForChild("HumanoidRootPart")
    local assets = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("MeshPart") or obj:IsA("SpecialMesh")) then
            local pos = (obj:IsA("BasePart") and obj.Position) or (obj.Parent and obj.Parent:IsA("BasePart") and obj.Parent.Position) or root.Position
            if (pos - root.Position).Magnitude <= 1000 then
                table.insert(assets, obj)
            end
        end
    end
    pcall(function()
        ContentProvider:PreloadAsync(assets)
    end)
end

local function permanentStrongStreaming()
    task.spawn(function()
        while true do
            local character = player.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local root = character.HumanoidRootPart
                pcall(function()
                    player:RequestStreamAroundAsync(root.Position, 1000)
                end)
            end
            task.wait(2)
        end
    end)
end

local function optimizedHeartbeat()
    RunService.Heartbeat:Connect(function()
    end)
end

local function maxQualityLighting()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.Brightness = 0
        Lighting.FogEnd = 100000
    end)
end

pcall(function()
    setfpscap(300)
end)

forceUltraQuality()
showAllHiddenDecals()
maxQualityLighting()
preloadMapFast()
permanentStrongStreaming()
optimizedHeartbeat()

player.CharacterAdded:Connect(function()
    task.wait(0.1)
    preloadMapFast()
    showAllHiddenDecals()
end)
