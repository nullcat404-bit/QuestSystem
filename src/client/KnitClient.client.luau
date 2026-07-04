-- // Services
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- // Core Initialization
pcall(function()
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

for _, controller in ipairs(script.Parent.Controllers:GetDescendants()) do
    if controller:IsA("ModuleScript") then 
        require(controller) 
    end
end

Knit.Start():andThen(function()
    for _, comp in ipairs(script.Parent.Components:GetDescendants()) do
        if comp:IsA("ModuleScript") then 
            require(comp) 
        end
    end
end):catch(warn)