--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)

local HUDController = { Name = "HUDController" }

local CoinsLabel: TextLabel

function HUDController.UpdateCoins(self: any, amount: number)
    if CoinsLabel then
        CoinsLabel.Text = tostring(amount)
    end
end

function HUDController.KnitStart(self: any)
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    local questGui = playerGui:WaitForChild("QuestGui", 5) :: ScreenGui
    if questGui then
        local leftHUD = questGui:WaitForChild("LeftHUD", 5)
        local frame = leftHUD and leftHUD:WaitForChild("CoinsFrame", 3)
        if frame then
            CoinsLabel = frame:WaitForChild("CoinsLabel", 3) :: TextLabel
        end
    end
    
    local QuestService = Knit.GetService("QuestService")
    QuestService:GetCoins():andThen(function(coins)
        self:UpdateCoins(coins)
    end)
    
    QuestService.CoinsUpdated:Connect(function(coins)
        self:UpdateCoins(coins)
    end)
end

function HUDController.KnitInit(self: any)
    self._trove = Trove.new()
end

Knit.CreateController(HUDController)
return HUDController