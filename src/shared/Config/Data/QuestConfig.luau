local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestConfig = {
    quests = {
        ["DefeatGoblins"] = {
            actionType = "KillEnemy",
            targetId = "Zombie",
            targetAmount = 3,
            rewards = { coins = 450 }
        },
        ["GatherApples"] = {
            actionType = "CollectItem",
            targetId = "Apple",
            targetAmount = 5,
            rewards = { coins = 150 }
        },
        ["CollectWood"] = {
            actionType = "CollectItem",
            targetId = "Stick",
            targetAmount = 10,
            rewards = { coins = 300 }
        },
        ["SwordCollector"] = {
            actionType = "CollectItem",
            targetId = "ClassicSword",
            targetAmount = 1,
            rewards = { coins = 500 }
        },
        ["AppleFeast"] = {
            actionType = "CollectItem",
            targetId = "Apple",
            targetAmount = 15,
            rewards = { coins = 600 }
        },
        ["TrainingDay"] = {
            actionType = "CollectItem",
            targetId = "WoodenSword",
            targetAmount = 2,
            rewards = { coins = 250 }
        },
    }
}

export type QuestRewards = {
    coins: number?,
    gems: number?,
}

export type QuestData = {
    actionType: "CollectItem" | "KillEnemy" | "HatchEgg" | "EquipItem",
    targetId: string,
    targetAmount: number,
    rewards: QuestRewards,
}

export type QuestConfigType = {
    quests: { [string]: QuestData },
}

return QuestConfig :: QuestConfigType