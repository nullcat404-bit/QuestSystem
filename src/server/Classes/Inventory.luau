--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local InventoryConfig = require(ReplicatedStorage.Config.Data.InventoryConfig)

local Inventory = {}
Inventory.__index = Inventory

-- // Types
type self = {
    items: {InventoryConfig.UserItem},
    maxSlots: number,
}
export type Inventory = typeof(setmetatable({} :: self, Inventory))

-- // Constructor
function Inventory.new(itemsData: {InventoryConfig.UserItem}?, maxSlots: number): Inventory
    local self = setmetatable({} :: any, Inventory)
    self.items = itemsData or {}
    self.maxSlots = maxSlots
    return self
end

-- // Public Methods
function Inventory.AddItem(self: Inventory, itemId: string, amount: number): boolean
    local staticInfo = InventoryConfig.items[itemId]
    if not staticInfo then return false end
    
    if staticInfo.maxStack > 1 then
        for _, userItem in ipairs(self.items) do
            if userItem.id == itemId and userItem.amount < staticInfo.maxStack then
                local toAdd = math.min(staticInfo.maxStack - userItem.amount, amount)
                userItem.amount += toAdd
                amount -= toAdd
                if amount <= 0 then return true end
            end
        end
    end
    
    while amount > 0 do
        if #self.items >= self.maxSlots then return false end
        local toAdd = math.min(staticInfo.maxStack, amount)
        table.insert(self.items, {
            uuid = HttpService:GenerateGUID(false), 
            id = itemId, 
            amount = toAdd, 
            isEquipped = false
        })
        amount -= toAdd
    end
    
    return true
end

function Inventory.RemoveItem(self: Inventory, uuid: string, amount: number): (boolean, string?)
    for i, item in ipairs(self.items) do
        if item.uuid == uuid then
            if item.amount >= amount then
                item.amount -= amount
                local id = item.id
                if item.amount <= 0 then
                    item.isEquipped = false
                    table.remove(self.items, i)
                end
                return true, id
            end
            return false, nil
        end
    end
    return false, nil
end

function Inventory.ToggleEquip(self: Inventory, uuid: string): boolean
    local targetItem = nil
    for _, item in ipairs(self.items) do
        if item.uuid == uuid then
            targetItem = item
        end
    end
    
    if not targetItem then return false end
    local wasEquipped = targetItem.isEquipped
    
    for _, item in ipairs(self.items) do
        item.isEquipped = false
    end
    
    targetItem.isEquipped = not wasEquipped
    return true
end

return Inventory