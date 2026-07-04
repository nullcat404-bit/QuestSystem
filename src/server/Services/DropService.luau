--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- // Classes
local ItemClass = require(ServerScriptService.Classes.Item)

-- // Service Definition
local DropService = {
    Name = "DropService",
    Client = {},
}

-- // Types
export type DropService = typeof(DropService)

-- // Methods
function DropService.SpawnItem(self: DropService, player: Player, itemId: string, amount: number)
    local character = player.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart
    if not rootPart then return end
    
    local item = ItemClass.new(itemId, amount)
    item:DropTo(rootPart.CFrame)
end

-- // Knit Lifecycle
function DropService.KnitStart(self: DropService) end

Knit.CreateService(DropService)

return DropService