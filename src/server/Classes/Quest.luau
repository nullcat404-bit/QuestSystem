--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local QuestConfig = require(ReplicatedStorage.Config.Data.QuestConfig)

local Quest = {}
Quest.__index = Quest

type self = {
    id: string,
    progress: number,
    isCompleted: boolean,
    isClaimed: boolean,
}
export type Quest = typeof(setmetatable({} :: self, Quest))

function Quest.new(id: string, savedProgress: number?, savedClaimed: boolean?): Quest
    local self = setmetatable({} :: any, Quest)
    self.id = id
    self.progress = savedProgress or 0
    self.isClaimed = savedClaimed or false
    
    local config = QuestConfig.quests[id]
    self.isCompleted = config and (self.progress >= config.targetAmount) or false
    
    return self
end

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