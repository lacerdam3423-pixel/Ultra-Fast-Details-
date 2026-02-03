local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local settings = settings()
local Rendering = settings.Rendering

local function updateDetails()
    Rendering.QualityLevel = Enum.QualityLevel.Level21
    Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level21
    Lighting.FogEnd = 1000000
    Lighting.FogStart = 0
    Lighting.Brightness = 10
    Lighting.GlobalShadows = true
    Lighting.EnvironmentDiffuseScale = 1
    Lighting.EnvironmentSpecularScale = 1
end

RunService.Heartbeat:Connect(function()
    task.spawn(function()
        while task.wait(0.1) do
            pcall(updateDetails)
        end
    end)
end)

updateDetails()
