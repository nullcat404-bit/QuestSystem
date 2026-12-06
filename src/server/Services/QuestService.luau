--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)

-- // Classes
local QuestClass = require(ServerScriptService.Classes.Quest)

-- // Shared Config
local QuestConfig = require(ReplicatedStorage.Config.Data.QuestConfig)

-- // Service Definition
local QuestService = {
    Name = "QuestService",
    Client = {
        QuestUpdated = Knit.CreateSignal(),
        CoinsUpdated = Knit.CreateSignal(),
    },
    EnemyKilled = Signal.new(),
    _playerQuests = {} :: {[Player]: {[string]: QuestClass.Quest}},
}

-- // Types
export type QuestService = typeof(QuestService)
local DataService

-- // Methods
function QuestService.GetPlayerQuests(self: QuestService, player: Player)
    if self._playerQuests[player] then return self._playerQuests[player] end
    
    local profile = DataService:GetProfile(player)
    if not profile then return nil end
    
    -- // Force session reset for quests on Play
    profile.Data.quests = {}
    self._playerQuests[player] = {}
    
    for questId, _ in pairs(QuestConfig.quests) do
        self._playerQuests[player][questId] = QuestClass.new(questId, 0, false)
    end
    
    self:SavePlayerQuests(player)
    
    task.defer(function()
        self.Client.CoinsUpdated:Fire(player, profile.Data.coins or 0)
    end)
    
    return self._playerQuests[player]
end

function QuestService.SavePlayerQuests(self: QuestService, player: Player)
    local profile = DataService:GetProfile(player)
    local quests = self._playerQuests[player]
    if profile and quests then
        profile.Data.quests = profile.Data.quests or {}
        for id, quest in pairs(quests) do
            profile.Data.quests[id] = {progress = quest.progress, isClaimed = quest.isClaimed}
        end
    end
end

function QuestService.GetSerializedQuests(self: QuestService, player: Player)
    local quests = self:GetPlayerQuests(player)
    if not quests then return {} end
    
    local serialized = {}
    for id, quest in pairs(quests) do
        serialized[id] = quest:Serialize()
    end
    return serialized
end

function QuestService.ProcessAction(self: QuestService, player: Player, actionType: string, targetId: string, amount: number)
    local quests = self:GetPlayerQuests(player)
    if not quests then return end
    
    local updated = false
    for questId, quest in pairs(quests) do
        local config = QuestConfig.quests[questId]
        if config and config.actionType == actionType and config.targetId == targetId then
            if quest:AddProgress(amount) then
                updated = true
            end
        end
    end
    
    if updated then
        self:SavePlayerQuests(player)
        self.Client.QuestUpdated:Fire(player, self:GetSerializedQuests(player))
    end
end

-- // Client Methods
function QuestService.Client.GetActiveQuests(_client: typeof(QuestService.Client), player: Player)
    local elapsed = 0
    while not DataService:GetProfile(player) and player:IsDescendantOf(Players) and elapsed < 10 do
        task.wait(0.1)
        elapsed += 0.1
    end
    return QuestService:GetSerializedQuests(player)
end

function QuestService.Client.GetCoins(_client: typeof(QuestService.Client), player: Player)
    local profile = DataService:GetProfile(player)
    return profile and profile.Data.coins or 0
end

function QuestService.Client.ClaimReward(_client: typeof(QuestService.Client), player: Player, questId: string): boolean
    assert(typeof(questId) == "string", "Invalid questId type")
    
    local quests = QuestService:GetPlayerQuests(player)
    if not quests or not quests[questId] then return false end
    
    local quest = quests[questId]
    if not quest.isCompleted or quest.isClaimed then return false end
    
    local config = QuestConfig.quests[questId]
    quest.isClaimed = true
    QuestService:SavePlayerQuests(player)
    
    local profile = DataService:GetProfile(player)
    if profile and config.rewards.coins then
        profile.Data.coins = (profile.Data.coins or 0) + config.rewards.coins
        QuestService.Client.CoinsUpdated:Fire(player, profile.Data.coins)
    end
    
    QuestService.Client.QuestUpdated:Fire(player, QuestService:GetSerializedQuests(player))
    return true
end

-- // Knit Lifecycle
function QuestService.KnitStart(self: QuestService)
    DataService = Knit.GetService("DataService")
    local InventoryService = Knit.GetService("InventoryService")
    
    InventoryService.ServerItemCollected:Connect(function(player: Player, itemId: string, amount: number)
        self:ProcessAction(player, "CollectItem", itemId, amount)
    end)
    
    self.EnemyKilled:Connect(function(player: Player, enemyId: string)
        self:ProcessAction(player, "KillEnemy", enemyId, 1)
    end)

    local function setupPlayerProfileListener(player: Player)
        task.spawn(function()
            local elapsed = 0
            while not DataService:GetProfile(player) and player:IsDescendantOf(Players) and elapsed < 10 do
                task.wait(0.2)
                elapsed += 0.2
            end
            
            if player:IsDescendantOf(Players) then
                local quests = self:GetPlayerQuests(player)
                if quests then
                    self.Client.QuestUpdated:Fire(player, self:GetSerializedQuests(player))
                end
            end
        end)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        setupPlayerProfileListener(player)
    end
    Players.PlayerAdded:Connect(setupPlayerProfileListener)
    
    Players.PlayerRemoving:Connect(function(player)
        self._playerQuests[player] = nil
    end)
end

Knit.CreateService(QuestService)
return QuestService