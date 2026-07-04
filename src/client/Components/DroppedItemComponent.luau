--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- // Packages
local Component = require(ReplicatedStorage.Packages.Component)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Knit = require(ReplicatedStorage.Packages.Knit)

-- // Shared Config
local InventoryConfig = require(ReplicatedStorage.Config.Data.InventoryConfig)
local ItemVisuals = require(ReplicatedStorage.Config.Visuals.ItemVisuals)

-- // Shared Modules
local SoundUtils = require(ReplicatedStorage.Modules.Utils.SoundUtils)

-- // Component Definition
local DroppedItemComponent = Component.new({
    Tag = "DroppedItem",
    Ancestors = { workspace },
})

-- // Types
type self = {
    Instance: Instance,
    _trove: typeof(Trove.new()),
    ItemId: string,
    Amount: number,
    _debounce: boolean
}
export type DroppedItem = typeof(setmetatable({} :: self, DroppedItemComponent))

-- // Component Lifecycle
function DroppedItemComponent.Construct(self: DroppedItem)
    self._trove = Trove.new()
    self.ItemId = self.Instance:GetAttribute("ItemId") or "Stick"
    self.Amount = self.Instance:GetAttribute("Amount") or 1
    self._debounce = false
end

function DroppedItemComponent.Start(self: DroppedItem)
    local instance = self.Instance

    local partsToConnect = {}
    if instance:IsA("BasePart") then
        table.insert(partsToConnect, instance)
    elseif instance:IsA("Model") then
        for _, desc in ipairs(instance:GetDescendants()) do
            if desc:IsA("BasePart") then table.insert(partsToConnect, desc) end
        end
    end
    
    for _, part in ipairs(partsToConnect) do
        self._trove:Connect(part.Touched, function(otherPart)
            if self._debounce then return end
            
            local player = Players:GetPlayerFromCharacter(otherPart.Parent)
            if player == Players.LocalPlayer then
                self._debounce = true
                local InventoryService = Knit.GetService("InventoryService")
                local NotificationController = Knit.GetController("NotificationController")
                
                InventoryService:PickupItem(self.ItemId, self.Amount):andThen(function(success)
                    if success then
                        local itemInfo = InventoryConfig.items[self.ItemId]
                        local visualInfo = ItemVisuals.items[self.ItemId]
                        
                        local itemName = visualInfo and visualInfo.displayName or self.ItemId
                        local color = (itemInfo and ItemVisuals.rarityColors[itemInfo.rarity]) or Color3.fromRGB(255, 255, 255)
                        
                        NotificationController:ShowNotification("+ " .. tostring(self.Amount) .. " " .. itemName, color)
                        SoundUtils.PlaySound("rbxassetid://6895079853", 0.6) 
                        
                        task.defer(function()
                            if instance and instance.Parent then
                                instance:Destroy()
                            end
                        end)
                    else
                        self._debounce = false
                    end
                end):catch(function()
                    self._debounce = false
                end)
            end
        end)
    end
end

function DroppedItemComponent.Stop(self: DroppedItem)
    self._trove:Clean()
end

return DroppedItemComponent