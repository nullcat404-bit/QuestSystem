--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

-- // Class Definition
local Item = {}
Item.__index = Item

-- // Types
export type Item = typeof(setmetatable({} :: {
    id: string,
    amount: number,
    object: Instance?,
}, Item))

-- // Constructor
function Item.new(id: string, amount: number?): Item
    local self = setmetatable({} :: any, Item)
    self.id = id
    self.amount = amount or 1
    self.object = nil
    return self
end

-- // Internal Methods
function Item._getTemplate(self: Item): Instance?
    local ItemVisuals = require(ReplicatedStorage.Config.Visuals.ItemVisuals)
    local visualInfo = ItemVisuals.items[self.id]
    if not visualInfo then return nil end

    local modelsFolder = ReplicatedStorage:FindFirstChild("Assets") 
        and ReplicatedStorage.Assets:FindFirstChild("Models") 
        and ReplicatedStorage.Assets.Models:FindFirstChild("DroppedItems")
    return modelsFolder and modelsFolder:FindFirstChild(visualInfo.modelName)
end

-- // Methods
function Item.DropTo(self: Item, rootCFrame: CFrame)
    local template = self:_getTemplate()
    local drop: Instance
    
    if template then
        local rawClone = template:Clone()
        
        for _, desc in ipairs(rawClone:GetDescendants()) do
            if desc:IsA("Script") or desc:IsA("LocalScript") then
                desc:Destroy()
            end
        end
        
        if rawClone:IsA("Tool") then
            drop = Instance.new("Model")
            for _, child in ipairs(rawClone:GetChildren()) do
                child.Parent = drop
            end
            local handle = drop:FindFirstChild("Handle") :: BasePart
            if handle then
                (drop :: Model).PrimaryPart = handle
            end
            rawClone:Destroy()
        else
            drop = rawClone
        end
        
        local randomOffset = CFrame.new(math.random(-8, 8), math.random(3, 7), math.random(-8, -3))
        
        if drop:IsA("Model") then
            if not drop.PrimaryPart then drop.PrimaryPart = drop:FindFirstChildWhichIsA("BasePart") end
            if drop.PrimaryPart then
                drop:PivotTo(rootCFrame * randomOffset)
            end
            for _, desc in ipairs(drop:GetDescendants()) do
                if desc:IsA("BasePart") then desc.Anchored = false desc.CanCollide = true end
            end
        elseif drop:IsA("BasePart") then
            drop.CFrame = rootCFrame * randomOffset
            drop.Anchored = false
            drop.CanCollide = true
        end
    else
        drop = Instance.new("Part")
        local part = drop :: BasePart
        part.Size = Vector3.new(1, 1, 1)
        part.CFrame = rootCFrame * CFrame.new(math.random(-8, 8), 5, math.random(-8, -3))
        part.Anchored = false
        part.CanCollide = true
        part.BrickColor = BrickColor.new("Bright yellow")
    end
    
    drop.Name = self.id
    drop:SetAttribute("ItemId", self.id)
    drop:SetAttribute("Amount", self.amount)
    
    CollectionService:AddTag(drop, "DroppedItem")
    self.object = drop
    drop.Parent = workspace
end

return Item