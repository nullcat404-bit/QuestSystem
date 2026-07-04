--!strict
-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- // Module Definition
local GUIGenerator = {}

-- // Methods
function GUIGenerator.Init()
    local assetsFolder = ReplicatedStorage:FindFirstChild("Assets") or Instance.new("Folder")
    assetsFolder.Name = "Assets"
    assetsFolder.Parent = ReplicatedStorage

    local uiFolder = assetsFolder:FindFirstChild("UI") or Instance.new("Folder")
    uiFolder.Name = "UI"
    uiFolder.Parent = assetsFolder

    if not uiFolder:FindFirstChild("QuestTemplate") then
        local template = Instance.new("Frame")
        template.Name = "QuestTemplate"
        template.Size = UDim2.new(1, -10, 0, 90)
        template.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        Instance.new("UICorner", template).CornerRadius = UDim.new(0.08, 0)
        template.Parent = uiFolder

        local qTitle = Instance.new("TextLabel", template)
        qTitle.Name = "TitleLabel"
        qTitle.Size = UDim2.new(1, -110, 0, 25)
        qTitle.Position = UDim2.new(0, 10, 0, 5)
        qTitle.BackgroundTransparency = 1
        qTitle.Font = Enum.Font.GothamBold
        qTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        qTitle.TextSize = 16
        qTitle.TextXAlignment = Enum.TextXAlignment.Left

        local qDesc = Instance.new("TextLabel", template)
        qDesc.Name = "DescLabel"
        qDesc.Size = UDim2.new(1, -110, 0, 35)
        qDesc.Position = UDim2.new(0, 10, 0, 28)
        qDesc.BackgroundTransparency = 1
        qDesc.Font = Enum.Font.Gotham
        qDesc.TextColor3 = Color3.fromRGB(180, 180, 180)
        qDesc.TextSize = 12
        qDesc.TextWrapped = true
        qDesc.TextXAlignment = Enum.TextXAlignment.Left

        local qProg = Instance.new("TextLabel", template)
        qProg.Name = "ProgLabel"
        qProg.Size = UDim2.new(1, -110, 0, 20)
        qProg.Position = UDim2.new(0, 10, 0, 65)
        qProg.BackgroundTransparency = 1
        qProg.Font = Enum.Font.GothamMedium
        qProg.TextColor3 = Color3.fromRGB(100, 200, 255)
        qProg.TextSize = 14
        qProg.TextXAlignment = Enum.TextXAlignment.Left

        local claimBtn = Instance.new("TextButton", template)
        claimBtn.Name = "ClaimButton"
        claimBtn.Size = UDim2.new(0, 90, 0, 40)
        claimBtn.Position = UDim2.new(1, -100, 0.5, 0)
        claimBtn.AnchorPoint = Vector2.new(0, 0.5)
        claimBtn.Font = Enum.Font.GothamBold
        claimBtn.TextSize = 12
        claimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        Instance.new("UICorner", claimBtn).CornerRadius = UDim.new(0.2, 0)
    end

    if not uiFolder:FindFirstChild("TrackerTemplate") then
        local trackerTemplate = Instance.new("Frame")
        trackerTemplate.Name = "TrackerTemplate"
        trackerTemplate.Size = UDim2.new(1, 0, 0, 45)
        trackerTemplate.BackgroundTransparency = 1
        trackerTemplate.Parent = uiFolder

        local tTitle = Instance.new("TextLabel", trackerTemplate)
        tTitle.Name = "TitleLabel"
        tTitle.Size = UDim2.new(1, -10, 0, 20)
        tTitle.Position = UDim2.new(0, 5, 0, 0)
        tTitle.BackgroundTransparency = 1
        tTitle.Font = Enum.Font.GothamBold
        tTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        tTitle.TextSize = 14
        tTitle.TextXAlignment = Enum.TextXAlignment.Left

        local tProg = Instance.new("TextLabel", trackerTemplate)
        tProg.Name = "ProgLabel"
        tProg.Size = UDim2.new(1, -10, 0, 20)
        tProg.Position = UDim2.new(0, 5, 0, 20)
        tProg.BackgroundTransparency = 1
        tProg.Font = Enum.Font.GothamMedium
        tProg.TextColor3 = Color3.fromRGB(180, 220, 255)
        tProg.TextSize = 12
        tProg.TextXAlignment = Enum.TextXAlignment.Left

        local tBtn = Instance.new("TextButton", trackerTemplate)
        tBtn.Name = "RowButton"
        tBtn.Size = UDim2.fromScale(1, 1)
        tBtn.BackgroundTransparency = 1
        tBtn.Text = ""
    end

    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    if not playerGui:FindFirstChild("QuestGui") then
        local sg = Instance.new("ScreenGui")
        sg.Name = "QuestGui"
        sg.ResetOnSpawn = false
        sg.Parent = playerGui

        local openBtn = Instance.new("TextButton")
        openBtn.Name = "OpenQuestButton"
        openBtn.Size = UDim2.new(0, 100, 0, 40)
        openBtn.Position = UDim2.new(1, -120, 0, 20)
        openBtn.BackgroundColor3 = Color3.fromRGB(180, 140, 30)
        openBtn.Text = "QUESTS (Q)"
        openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        openBtn.Font = Enum.Font.GothamBold
        openBtn.TextSize = 14
        Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0.2, 0)
        openBtn.Parent = sg

        local mainFrame = Instance.new("Frame")
        mainFrame.Name = "MainFrame"
        mainFrame.Size = UDim2.new(0, 400, 0, 450)
        mainFrame.Position = UDim2.new(0.2, 0, 0.5, 0)
        mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        mainFrame.Visible = false
        Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0.03, 0)
        mainFrame.Parent = sg

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, 0, 0, 50)
        title.BackgroundTransparency = 1
        title.Text = "ACTIVE QUESTS"
        title.TextColor3 = Color3.fromRGB(255, 215, 0)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 20
        title.Parent = mainFrame

        local scroll = Instance.new("ScrollingFrame")
        scroll.Name = "ScrollingFrame"
        scroll.Size = UDim2.new(1, -20, 1, -60)
        scroll.Position = UDim2.new(0, 10, 0, 50)
        scroll.BackgroundTransparency = 1
        scroll.ScrollBarThickness = 6
        local list = Instance.new("UIListLayout", scroll)
        list.Padding = UDim.new(0, 10)
        scroll.Parent = mainFrame

        local leftHUD = Instance.new("Frame")
        leftHUD.Name = "LeftHUD"
        leftHUD.Size = UDim2.new(0, 220, 0, 300)
        leftHUD.Position = UDim2.new(0, 15, 0.3, 0)
        leftHUD.BackgroundTransparency = 1
        leftHUD.Parent = sg

        local coinsFrame = Instance.new("Frame", leftHUD)
        coinsFrame.Name = "CoinsFrame"
        coinsFrame.Size = UDim2.new(1, 0, 0, 40)
        coinsFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
        coinsFrame.BackgroundTransparency = 0.2
        Instance.new("UICorner", coinsFrame).CornerRadius = UDim.new(0.2, 0)

        local coinsLbl = Instance.new("TextLabel", coinsFrame)
        coinsLbl.Name = "CoinsLabel"
        coinsLbl.Size = UDim2.new(1, -15, 1, 0)
        coinsLbl.Position = UDim2.new(0, 15, 0, 0)
        coinsLbl.BackgroundTransparency = 1
        coinsLbl.Font = Enum.Font.GothamBold
        coinsLbl.TextColor3 = Color3.fromRGB(255, 215, 0)
        coinsLbl.TextSize = 18
        coinsLbl.TextXAlignment = Enum.TextXAlignment.Left
        coinsLbl.Text = "0"

        local trackerFrame = Instance.new("Frame", leftHUD)
        trackerFrame.Name = "TrackerFrame"
        trackerFrame.Size = UDim2.new(1, 0, 1, -50)
        trackerFrame.Position = UDim2.new(0, 0, 0, 50)
        trackerFrame.BackgroundTransparency = 1
        local tList = Instance.new("UIListLayout", trackerFrame)
        tList.Padding = UDim.new(0, 8)
    end
end

return GUIGenerator