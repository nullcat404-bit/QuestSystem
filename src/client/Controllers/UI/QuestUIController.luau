--!strict
-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)

-- // Classes
local QuestCardClass = require(Players.LocalPlayer.PlayerScripts.Classes.QuestCard)

-- // Shared Config
local QuestConfig = require(ReplicatedStorage.Config.Data.QuestConfig)
local QuestVisuals = require(ReplicatedStorage.Config.Visuals.QuestVisuals)

-- // Shared Modules
local SoundUtils = require(ReplicatedStorage.Modules.Utils.SoundUtils)

-- // Controller Definition
local QuestUIController = {
    Name = "QuestUIController",
    _systemTrove = Trove.new(),
    _cardsTrove = Trove.new(),
    _trackerTrove = Trove.new(),
}

type QuestUIController = typeof(QuestUIController)

-- // Attributes
local QuestGui: ScreenGui
local MainFrame: Frame
local ScrollingFrame: ScrollingFrame
local TrackerFrame: Frame
local QuestTemplate: Frame
local TrackerTemplate: Frame
local OpenQuestButton: TextButton

-- // Methods
function QuestUIController.ToggleUI(_self: QuestUIController)
    MainFrame.Visible = not MainFrame.Visible
    SoundUtils.PlaySound("rbxassetid://6895079853", 0.5)
end

function QuestUIController.RenderQuests(self: QuestUIController, questsData: {[string]: QuestCardClass.QuestSnapshot})
    self._cardsTrove:Clean()
    self._trackerTrove:Clean()
    local QuestService = Knit.GetService("QuestService")
    
    for _, qData in pairs(questsData) do
        local card = QuestCardClass.new(QuestTemplate, qData, ScrollingFrame, function(questId)
            QuestService:ClaimReward(questId)
        end)
        self._cardsTrove:Add(card)
        
        if not qData.isClaimed and TrackerFrame and TrackerTemplate then
            local config = QuestConfig.quests[qData.id]
            local visual = QuestVisuals.quests[qData.id]
            
            local trackerRow = TrackerTemplate:Clone()
            trackerRow.Name = qData.id
            trackerRow.Visible = true
            
            local titleLbl = trackerRow:WaitForChild("TitleLabel") :: TextLabel
            local progLbl = trackerRow:WaitForChild("ProgLabel") :: TextLabel
            local rowBtn = trackerRow:WaitForChild("RowButton") :: TextButton
            
            local qTitle = visual and visual.title or qData.id
            titleLbl.Text = qTitle
            
            if qData.isCompleted then
                progLbl.Text = "READY TO CLAIM!"
                progLbl.TextColor3 = Color3.fromRGB(80, 255, 80)
                rowBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
                rowBtn.BackgroundTransparency = 0.6
            else
                progLbl.Text = tostring(qData.progress) .. " / " .. tostring(config.targetAmount)
                progLbl.TextColor3 = Color3.fromRGB(100, 200, 255)
                rowBtn.BackgroundTransparency = 1
            end
            
            self._trackerTrove:Connect(rowBtn.MouseButton1Click, function()
                if qData.isCompleted then
                    SoundUtils.PlaySound("rbxassetid://6895079853", 0.8)
                    QuestService:ClaimReward(qData.id)
                else
                    self:ToggleUI()
                end
            end)
            
            trackerRow.Parent = TrackerFrame
            self._trackerTrove:Add(trackerRow)
        end
    end
end

-- // Knit Lifecycle
function QuestUIController.KnitStart(self: QuestUIController)
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    QuestGui = playerGui:WaitForChild("QuestGui") :: ScreenGui
    MainFrame = QuestGui:WaitForChild("MainFrame") :: Frame
    ScrollingFrame = MainFrame:WaitForChild("ScrollingFrame") :: ScrollingFrame
    OpenQuestButton = QuestGui:WaitForChild("OpenQuestButton") :: TextButton
    
    local leftHUD = QuestGui:WaitForChild("LeftHUD")
    TrackerFrame = leftHUD:WaitForChild("TrackerFrame") :: Frame
    
    local assets = ReplicatedStorage:WaitForChild("Assets")
    local uiAssets = assets:WaitForChild("UI")
    
    QuestTemplate = uiAssets:WaitForChild("QuestTemplate") :: Frame
    TrackerTemplate = uiAssets:WaitForChild("TrackerTemplate") :: Frame
    
    local QuestService = Knit.GetService("QuestService")
    
    self._systemTrove:Connect(OpenQuestButton.MouseButton1Click, function()
        self:ToggleUI()
    end)
    
    QuestService:GetActiveQuests():andThen(function(quests)
        self:RenderQuests(quests)
    end)
    
    QuestService.QuestUpdated:Connect(function(quests)
        self:RenderQuests(quests)
    end)
end

Knit.CreateController(QuestUIController)
return QuestUIController