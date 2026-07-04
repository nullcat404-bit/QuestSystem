--!strict
-- // Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- // Controller Definition
local NotificationController = Knit.CreateController { 
    Name = "NotificationController" 
}

-- // Attributes
local NotificationGui: ScreenGui
local Container: Frame

-- // Methods
function NotificationController:ShowNotification(text: string, color: Color3)
    local label = Instance.new("TextLabel")
    label.Text = text
    label.TextColor3 = color
    label.Font = Enum.Font.GothamBold
    label.TextSize = 20
    label.BackgroundTransparency = 1
    label.TextStrokeTransparency = 0.2
    label.Size = UDim2.new(1, 0, 0, 30)
    label.Parent = Container
    
    local tweenInfo = TweenInfo.new(4.0, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tween = TweenService:Create(label, tweenInfo, {
        TextTransparency = 1,
        TextStrokeTransparency = 1
    })
    
    tween:Play()
    tween.Completed:Connect(function()
        label:Destroy()
    end)
end

-- // Knit Lifecycle
function NotificationController:KnitStart()
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    NotificationGui = Instance.new("ScreenGui")
    NotificationGui.Name = "NotificationGui"
    NotificationGui.ResetOnSpawn = false
    NotificationGui.Parent = playerGui
    
    Container = Instance.new("Frame")
    Container.Size = UDim2.new(0, 200, 0, 300)
    Container.Position = UDim2.new(0.85, -100, 0.5, -150)
    Container.BackgroundTransparency = 1
    Container.Parent = NotificationGui
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    listLayout.Padding = UDim.new(0, 5)
    listLayout.Parent = Container
end

return NotificationController