--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

-- // Packages
local Trove = require(ReplicatedStorage.Packages.Trove)

-- // Shared Config
local ItemVisuals = require(ReplicatedStorage.Config.Visuals.ItemVisuals)
local InventoryConfig = require(ReplicatedStorage.Config.Data.InventoryConfig)

-- // Class Definition
local InventorySlot = {}
InventorySlot.__index = InventorySlot

-- // Types
type self = {
    Instance: ImageButton,
    ItemData: InventoryConfig.UserItem,
    _trove: typeof(Trove.new()),
}
export type InventorySlot = typeof(setmetatable({} :: self, InventorySlot))

-- // Internal Methods
local function setupViewportItem(viewportFrame: ViewportFrame, modelTemplate: Instance)
    viewportFrame:ClearAllChildren()
    viewportFrame.Ambient = Color3.fromRGB(220, 220, 220)
    viewportFrame.LightColor = Color3.fromRGB(255, 255, 255)
    viewportFrame.LightDirection = Vector3.new(-1, -1, -1)
    
    local itemClone = modelTemplate:Clone()
    for _, child in ipairs(itemClone:GetDescendants()) do
        if child:IsA("Script") or child:IsA("LocalScript") or child:IsA("BodyMover") then
            child:Destroy()
        elseif child:IsA("BasePart") and child.Transparency >= 1 then
            if not child:FindFirstChildWhichIsA("DataModelMesh") and not child:FindFirstChildWhichIsA("SurfaceAppearance") then
                child:Destroy()
            end
        end
    end
    
    local model = itemClone
    if itemClone:IsA("Tool") then
        model = Instance.new("Model")
        for _, child in ipairs(itemClone:GetChildren()) do
            child.Parent = model
        end
        itemClone:Destroy()
    elseif itemClone:IsA("BasePart") then
        model = Instance.new("Model")
        itemClone.Parent = model
    end
    
    model:PivotTo(CFrame.new(0, 0, 0))
    model.Parent = viewportFrame
    
    local cf, size = model:GetBoundingBox()
    if size.Magnitude == 0 then size = Vector3.new(2, 2, 2) end
    
    local radius = size.Magnitude / 2 
    
    local camera = Instance.new("Camera")
    camera.CameraType = Enum.CameraType.Scriptable
    camera.FieldOfView = 30 
    camera.Parent = viewportFrame
    
    local distance = radius / math.sin(math.rad(camera.FieldOfView / 2))
    local angleDirection = Vector3.new(1, 0.75, 1).Unit
    local cameraPosition = angleDirection * (distance * 0.85) 
    
    camera.CFrame = CFrame.lookAt(cameraPosition, Vector3.zero)
    viewportFrame.CurrentCamera = camera
end

-- // Constructor
function InventorySlot.new(template: ImageButton, itemData: InventoryConfig.UserItem, parent: Instance): InventorySlot
    local self = setmetatable({} :: any, InventorySlot)
    self._trove = Trove.new()
    self.ItemData = itemData
    
    local staticInfo = InventoryConfig.items[itemData.id]
    local visualInfo = ItemVisuals.items[itemData.id]
    
    self.Instance = template:Clone()
    self.Instance.Name = itemData.uuid
    self.Instance.Visible = true
    
    local nameLabel = self.Instance:FindFirstChild("ItemNameLabel") :: TextLabel
    local amountLabel = self.Instance:FindFirstChild("AmountLabel") :: TextLabel
    local equipStroke = self.Instance:FindFirstChild("EquippedStroke") :: UIStroke
    
    if itemData.amount > 1 then
        amountLabel.Text = "x" .. tostring(itemData.amount)
        amountLabel.Visible = true
    else
        amountLabel.Visible = false
    end
    
    if visualInfo.icon and visualInfo.icon ~= "" then
        self.Instance.Image = visualInfo.icon
        self.Instance.ImageTransparency = 0
    else
        self.Instance.Image = "" 
        self.Instance.ImageTransparency = 1 
        
        local vp = Instance.new("ViewportFrame")
        vp.Size = UDim2.fromScale(0.8, 0.7)
        vp.Position = UDim2.fromScale(0.5, 0.45)
        vp.AnchorPoint = Vector2.new(0.5, 0.5)
        vp.BackgroundTransparency = 1
        vp.ZIndex = self.Instance.ZIndex + 1
        vp.Parent = self.Instance
        
        local modelsFolder = ReplicatedStorage:FindFirstChild("Assets") 
            and ReplicatedStorage.Assets:FindFirstChild("Models") 
            and ReplicatedStorage.Assets.Models:FindFirstChild("DroppedItems")
            
        local modelTemplate = modelsFolder and modelsFolder:FindFirstChild(visualInfo.modelName)
        if modelTemplate then
            setupViewportItem(vp, modelTemplate)
        end
    end
    
    nameLabel.Text = visualInfo.displayName
    equipStroke.Enabled = itemData.isEquipped
    self.Instance.BackgroundColor3 = ItemVisuals.rarityColors[staticInfo.rarity] or Color3.fromRGB(50, 50, 50)
    
    self.Instance.Parent = parent
    self._trove:Add(self.Instance)
    
    return self
end

-- // Methods
function InventorySlot.BindClick(self: InventorySlot, actionMenu: Frame, callback: (string) -> ())
    self._trove:Connect(self.Instance.MouseButton1Click, function()
        callback(self.ItemData.uuid)
        actionMenu.Visible = true
        
        local equipButton = actionMenu:WaitForChild("EquipButton") :: TextButton
        local staticInfo = InventoryConfig.items[self.ItemData.id]
        
        if staticInfo and staticInfo.category == "Consumable" then
            equipButton.Text = "Eat"
        else
            equipButton.Text = self.ItemData.isEquipped and "Unequip" or "Equip"
        end
        
        local mousePos = UserInputService:GetMouseLocation()
        local guiInset = GuiService:GetGuiInset()
        actionMenu.Position = UDim2.fromOffset(mousePos.X, mousePos.Y - guiInset.Y)
        actionMenu.AnchorPoint = Vector2.new(0, 0)
    end)
end

function InventorySlot.Destroy(self: InventorySlot)
    self._trove:Clean()
end

return InventorySlot