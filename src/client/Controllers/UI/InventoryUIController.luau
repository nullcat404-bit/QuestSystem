--!strict
-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)

-- // Classes
local InventorySlotClass = require(Players.LocalPlayer.PlayerScripts.Classes.InventorySlot)

-- // Shared Config
local InventoryConfig = require(ReplicatedStorage.Config.Data.InventoryConfig)

-- // Shared Modules
local SoundUtils = require(ReplicatedStorage.Modules.Utils.SoundUtils)

-- // Controller Definition
local InventoryUIController = {
    Name = "InventoryUIController",
    _systemTrove = Trove.new(),
    _inventoryTrove = Trove.new(),
}

type InventoryUIController = typeof(InventoryUIController)

-- // Attributes
local InventoryGui: ScreenGui
local MainFrame: Frame
local ScrollingFrame: ScrollingFrame
local ItemTemplate: ImageButton
local OpenInventoryButton: ImageButton
local ActionMenu: Frame

local SelectedUUID: string? = nil

-- // Methods
function InventoryUIController.ToggleInventory(_self: InventoryUIController)
    MainFrame.Visible = not MainFrame.Visible
    if MainFrame.Visible then
        SoundUtils.PlaySound("rbxassetid://6895079853", 0.5) 
    else
        if ActionMenu then ActionMenu.Visible = false end
        SoundUtils.PlaySound("rbxassetid://6895079853", 0.4) 
    end
end

function InventoryUIController.RenderInventory(self: InventoryUIController, inventory: {InventoryConfig.UserItem})
    self._inventoryTrove:Clean()
    
    for _, itemData in ipairs(inventory) do
        local slot = InventorySlotClass.new(ItemTemplate, itemData, ScrollingFrame)
        
        slot:BindClick(ActionMenu, function(uuid)
            SelectedUUID = uuid
            SoundUtils.PlaySound("rbxassetid://6895079853", 0.6)
        end)
        
        self._inventoryTrove:Add(slot)
    end
end

-- // Knit Lifecycle
function InventoryUIController.KnitStart(self: InventoryUIController)
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    InventoryGui = playerGui:WaitForChild("InventoryGui") :: ScreenGui
    MainFrame = InventoryGui:WaitForChild("MainFrame") :: Frame
    ScrollingFrame = MainFrame:WaitForChild("ScrollingFrame") :: ScrollingFrame
    OpenInventoryButton = InventoryGui:WaitForChild("OpenInventoryButton") :: ImageButton
    
    local assets = ReplicatedStorage:WaitForChild("Assets", 5)
    local uiAssets = assets and assets:WaitForChild("UI", 5)
    local temp = uiAssets and uiAssets:WaitForChild("ItemTemplate", 5)
    
    if not temp then
        warn("[InventoryUIController] Missing ItemTemplate inside ReplicatedStorage.Assets.UI.")
        return
    end
    ItemTemplate = temp :: ImageButton
    
    local menu = InventoryGui:FindFirstChild("ActionMenu") or MainFrame:FindFirstChild("ActionMenu")
    if not menu then
        menu = InventoryGui:WaitForChild("ActionMenu", 3) or MainFrame:WaitForChild("ActionMenu", 3)
    end
    
    if not menu then
        warn("[InventoryUIController] Missing ActionMenu inside UI.")
        return
    end
    
    ActionMenu = menu :: Frame
    ActionMenu.Parent = InventoryGui
    ActionMenu.Visible = false

    local InventoryService = Knit.GetService("InventoryService")

    self._systemTrove:Connect(OpenInventoryButton.MouseButton1Click, function()
        self:ToggleInventory()
    end)

    self._systemTrove:Connect(ScrollingFrame.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            ActionMenu.Visible = false
        end
    end)

    local equipButton = ActionMenu:WaitForChild("EquipButton") :: TextButton
    self._systemTrove:Connect(equipButton.MouseButton1Click, function()
        if SelectedUUID then
            InventoryService:ToggleEquip(SelectedUUID)
            ActionMenu.Visible = false
            SoundUtils.PlaySound("rbxassetid://6895079853", 0.8)
        end
    end)

    local dropButton = ActionMenu:WaitForChild("DropButton") :: TextButton
    self._systemTrove:Connect(dropButton.MouseButton1Click, function()
        if SelectedUUID then
            InventoryService:DropItem(SelectedUUID, 1)
            ActionMenu.Visible = false
            SoundUtils.PlaySound("rbxassetid://6895079853", 0.7)
        end
    end)
    
    InventoryService:GetInventory():andThen(function(inv)
        self:RenderInventory(inv)
    end)
    
    InventoryService.InventoryUpdated:Connect(function(inv)
        self:RenderInventory(inv)
    end)
end

Knit.CreateController(InventoryUIController)
return InventoryUIController