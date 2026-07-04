--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- // Classes
local EnemyClass = require(ServerScriptService.Classes.Enemy)

-- // Service Definition
local CombatService = Knit.CreateService {
    Name = "CombatService",
    Client = {},
}

-- // Methods
function CombatService:SetupExistingInstance(enemyModel: Instance)
    if not enemyModel:IsA("Model") then return end
    local rawAttr = enemyModel:GetAttribute("EnemyId")
    local enemyId = (typeof(rawAttr) == "string" and rawAttr ~= "") and rawAttr or enemyModel.Name
    
    local enemyWrap = EnemyClass.new(enemyId)
    enemyWrap:BindLifecycle(enemyModel, function(player: Player, killedId: string)
        local QuestService = Knit.GetService("QuestService")
        QuestService.EnemyKilled:Fire(player, killedId)
    end)
end

function CombatService:SpawnEnemy(enemyName: string, spawnCFrame: CFrame)
    local enemy = EnemyClass.new(enemyName, spawnCFrame)
    enemy:Spawn(function(player: Player, killedId: string)
        local QuestService = Knit.GetService("QuestService")
        QuestService.EnemyKilled:Fire(player, killedId)
    end)
end

-- // Knit Lifecycle
function CombatService:KnitStart()
    for _, instance in ipairs(CollectionService:GetTagged("Enemy")) do
        if not instance:GetAttribute("_CombatSetupDone") then
            self:SetupExistingInstance(instance)
        end
    end
    
    CollectionService:GetInstanceAddedSignal("Enemy"):Connect(function(instance)
        if not instance:GetAttribute("_CombatSetupDone") then
            self:SetupExistingInstance(instance)
        end
    end)

    task.spawn(function()
        task.wait(2)
        print("[CombatService] Spawning 3 Zombies for active quests.")
        self:SpawnEnemy("Zombie", CFrame.new(-15, 3, -20))
        self:SpawnEnemy("Zombie", CFrame.new(0, 3, -20))
        self:SpawnEnemy("Zombie", CFrame.new(15, 3, -20))
    end)
end

return CombatService