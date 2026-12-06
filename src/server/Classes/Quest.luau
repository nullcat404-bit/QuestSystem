--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local QuestConfig = require(ReplicatedStorage.Config.Data.QuestConfig)

local Quest = {}
Quest.__index = Quest

function Quest.new(id: string, savedProgress: number?, savedClaimed: boolean?)
    local progress = savedProgress or 0
    local config = QuestConfig.quests[id]
    local self = setmetatable({
        id = id,
        progress = progress,
        isCompleted = if config then progress >= config.targetAmount else false,
        isClaimed = savedClaimed or false,
    }, Quest)
    return self
end

export type Quest = typeof(Quest.new(""))

function Quest.AddProgress(self: Quest, amount: number): boolean
    if self.isCompleted or self.isClaimed then return false end
    
    local config = QuestConfig.quests[self.id]
    if not config then return false end
    
    self.progress += amount
    if self.progress >= config.targetAmount then
        self.progress = config.targetAmount
        self.isCompleted = true
    end
    return true
end

function Quest.Serialize(self: Quest)
    return {
        id = self.id,
        progress = self.progress,
        isCompleted = self.isCompleted,
        isClaimed = self.isClaimed,
    }
end

return Quest