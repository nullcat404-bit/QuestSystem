--!strict
local ServerScriptService = game:GetService("ServerScriptService")
local ItemClass = require(ServerScriptService.Classes.Item)

local EquippableItem = {}
EquippableItem.__index = EquippableItem

-- // Constructor
function EquippableItem.new(id: string, amount: number?)
    local self = setmetatable({
        _item = ItemClass.new(id, amount),
    }, EquippableItem)
    return self
end

export type EquippableItem = typeof(EquippableItem.new(""))

-- // Public Methods
function EquippableItem.EquipTo(self: EquippableItem, character: Model)
    local template = self._item:GetTemplate()
    if not template then return end
    
    local newTool = template:Clone()
    
    if not newTool:IsA("Tool") then
        local toolWrapper = Instance.new("Tool")
        toolWrapper.Name = newTool.Name
        toolWrapper.RequiresHandle = true
        
        local handle: BasePart? = nil
        
        if newTool:IsA("Model") then
            handle = newTool.PrimaryPart or newTool:FindFirstChildWhichIsA("BasePart")
            if handle then 
                handle.Name = "Handle" 
            else
                handle = Instance.new("Part")
                handle.Name = "Handle"
                handle.Transparency = 1
                handle.Parent = toolWrapper
            end
            
            for _, child in ipairs(newTool:GetChildren()) do
                child.Parent = toolWrapper
            end
            
            for _, desc in ipairs(toolWrapper:GetDescendants()) do
                if desc:IsA("BasePart") and desc ~= handle then
                    desc.CanCollide = false
                    desc.Massless = true
                    local weld = Instance.new("WeldConstraint")
                    weld.Part0 = handle
                    weld.Part1 = desc
                    weld.Parent = handle
                end
            end
            newTool:Destroy()
        elseif newTool:IsA("BasePart") then
            handle = newTool
            handle.Name = "Handle"
            handle.Parent = toolWrapper
        end
        
        newTool = toolWrapper
    end
    
    for _, desc in ipairs(newTool:GetDescendants()) do
        if desc:IsA("Script") and desc.Name == "BuildScript" then
            desc:Destroy()
        end
    end
    
    newTool.CanBeDropped = false
    self._item.object = newTool
    newTool.Parent = character
end

return EquippableItem