--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)

-- // Classes
local InventoryClass = require(ServerScriptService.Classes.Inventory)
local EquippableItemClass = require(ServerScriptService.Classes.EquippableItem)

-- // Shared Config
local InventoryConfig = require(ReplicatedStorage.Config.Data.InventoryConfig)

-- // Service Definition
local InventoryService = {
    Name = "InventoryService",
    Client = {
        InventoryUpdated = Knit.CreateSignal(),
    },
    ServerItemCollected = Signal.new(),
    _inventories = {} :: {[Player]: InventoryClass.Inventory},
}

-- // Types
export type InventoryService = typeof(InventoryService)
local DataService

-- // Methods
function InventoryService.GetPlayerInventory(self: InventoryService, player: Player): InventoryClass.Inventory?
    if self._inventories[player] then return self._inventories[player] end
    local profile = DataService:GetProfile(player)
    if not profile then return nil end
    
    local maxSlots = profile.Data.maxInventorySlots or profile.Data.MaxInventorySlots or 50
    local invData = profile.Data.inventory or profile.Data.Inventory or {}
    
    invData = {}
    profile.Data.inventory = invData
    
    self._inventories[player] = InventoryClass.new(invData, maxSlots)
    return self._inventories[player]
end

function InventoryService.UpdateCharacterTool(self: InventoryService, player: Player)
    local character = player.Character
    if not character then return end
    
    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack then backpack:ClearAllChildren() end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then child:Destroy() end
    end
    
    local inventory = self:GetPlayerInventory(player)
    if not inventory then return end
    
    local equippedItemId = nil
    for _, item in ipairs(inventory.items) do
        if item.isEquipped then
            equippedItemId = item.id
            break
        end
    end
    
    if equippedItemId then
        local newTool = EquippableItemClass.new(equippedItemId)
        newTool:EquipTo(character)
    end
end

function InventoryService.AddItem(self: InventoryService, player: Player, itemId: string, amount: number): boolean
    local inventory = self:GetPlayerInventory(player)
    if not inventory then return false end
    
    local success = inventory:AddItem(itemId, amount)
    if success then
        self.Client.InventoryUpdated:Fire(player, inventory.items)
        self.ServerItemCollected:Fire(player, itemId, amount)
    end
    return success
end

-- // Client Methods
function InventoryService.Client.GetInventory(_client: typeof(InventoryService.Client), player: Player)
    local inv = InventoryService:GetPlayerInventory(player)
    return inv and inv.items or {}
end

function InventoryService.Client.PickupItem(_client: typeof(InventoryService.Client), player: Player, itemId: string, amount: number)
    assert(typeof(itemId) == "string", "Invalid itemId type")
    assert(typeof(amount) == "number", "Invalid amount type")
    assert(amount > 0 and math.floor(amount) == amount, "Exploit detectado: amount debe ser entero positivo")
    
    return InventoryService:AddItem(player, itemId, amount)
end

function InventoryService.Client.DropItem(_client: typeof(InventoryService.Client), player: Player, uuid: string, amount: number)
    assert(typeof(uuid) == "string", "Invalid uuid type")
    assert(typeof(amount) == "number", "Invalid amount type")
    assert(amount > 0 and math.floor(amount) == amount, "Exploit detectado: amount debe ser entero positivo")
    
    local inventory = InventoryService:GetPlayerInventory(player)
    if not inventory then return false end
    
    local success, itemId = inventory:RemoveItem(uuid, amount)
    if success and itemId then
        InventoryService.Client.InventoryUpdated:Fire(player, inventory.items)
        InventoryService:UpdateCharacterTool(player)
        Knit.GetService("DropService"):SpawnItem(player, itemId, amount)
        return true
    end
    return false
end

function InventoryService.Client.ToggleEquip(_client: typeof(InventoryService.Client), player: Player, uuid: string)
    assert(typeof(uuid) == "string", "Invalid uuid type")
    
    local inventory = InventoryService:GetPlayerInventory(player)
    if not inventory then return false end
    
    local targetItem = nil
    for _, item in ipairs(inventory.items) do
        if item.uuid == uuid then targetItem = item break end
    end
    
    if not targetItem then return false end
    local staticInfo = InventoryConfig.items[targetItem.id]
    
    if staticInfo and staticInfo.category == "Consumable" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 25)
        end
        
        local success = inventory:RemoveItem(uuid, 1)
        if success then
            InventoryService.Client.InventoryUpdated:Fire(player, inventory.items)
            return true
        end
        return false
    end
    
    if inventory:ToggleEquip(uuid) then
        InventoryService.Client.InventoryUpdated:Fire(player, inventory.items)
        InventoryService:UpdateCharacterTool(player)
        return true
    end
    return false
end

-- // Knit Lifecycle
function InventoryService.KnitStart(self: InventoryService)
    DataService = Knit.GetService("DataService")
end

Knit.CreateService(InventoryService)
return InventoryService