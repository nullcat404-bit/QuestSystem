--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Trove = require(ReplicatedStorage.Packages.Trove)
local QuestConfig = require(ReplicatedStorage.Config.Data.QuestConfig)
local QuestVisuals = require(ReplicatedStorage.Config.Visuals.QuestVisuals)
local SoundUtils = require(ReplicatedStorage.Modules.Utils.SoundUtils)

local QuestCard = {}
QuestCard.__index = QuestCard

-- Datos de una misión tal como los envía QuestService (Quest.Serialize).
export type QuestSnapshot = {
    id: string,
    progress: number,
    isCompleted: boolean,
    isClaimed: boolean,
}

function QuestCard.new(template: Frame, questData: QuestSnapshot, parent: Instance, claimCallback: (string) -> ())
    local self = setmetatable({
        Instance = template:Clone(),
        QuestData = questData,
        _trove = Trove.new(),
    }, QuestCard)
    
    local config = QuestConfig.quests[questData.id]
    local visual = QuestVisuals.quests[questData.id]
    
    self.Instance.Name = questData.id
    self.Instance.Visible = true
    
    local titleLabel = self.Instance:WaitForChild("TitleLabel") :: TextLabel
    local descLabel = self.Instance:WaitForChild("DescLabel") :: TextLabel
    local progLabel = self.Instance:WaitForChild("ProgLabel") :: TextLabel
    local claimBtn = self.Instance:WaitForChild("ClaimButton") :: TextButton
    
    titleLabel.Text = visual and visual.title or questData.id
    descLabel.Text = visual and visual.description or ""
    progLabel.Text = tostring(questData.progress) .. " / " .. tostring(config.targetAmount)
    
    if questData.isClaimed then
        claimBtn.Text = "CLAIMED"
        claimBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        claimBtn.Active = false
    elseif questData.isCompleted then
        claimBtn.Text = "CLAIM"
        claimBtn.BackgroundColor3 = Color3.fromRGB(50, 205, 50)
        claimBtn.Active = true
        
        self._trove:Connect(claimBtn.MouseButton1Click, function()
            SoundUtils.PlaySound("rbxassetid://6895079853", 0.8)
            claimCallback(questData.id)
        end)
    else
        claimBtn.Text = "IN PROGRESS"
        claimBtn.BackgroundColor3 = Color3.fromRGB(180, 140, 30)
        claimBtn.Active = false
    end
    
    self.Instance.Parent = parent
    self._trove:Add(self.Instance)
    return self
end

export type QuestCard = typeof(QuestCard.new(Instance.new("Frame"), {} :: QuestSnapshot, Instance.new("Frame"), function(_questId: string) end))

function QuestCard.Destroy(self: QuestCard)
    self._trove:Clean()
end

return QuestCard