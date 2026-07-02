local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = {
    items = {
        ["Stick"] = {
            category = "Material",
            rarity = "Common",
            maxStack = 99,
        },
        ["WoodenSword"] = {
            category = "Weapon",
            rarity = "Common",
            maxStack = 1,
        },
        ["ClassicSword"] = {
            category = "Weapon",
            rarity = "Rare",
            maxStack = 1,
        },
        ["Hammer"] = {
            category = "Weapon",
            rarity = "Common",
            maxStack = 1,
        },
        ["Apple"] = {
            category = "Consumable",
            rarity = "Common",
            maxStack = 99,
        },
    }
}

-- // Types
export type ItemCategory = "Weapon" | "Material" | "Consumable"
export type ItemRarity = "Common" | "Rare" | "Epic" | "Legendary"

export type ItemData = {
    category: ItemCategory,
    rarity: ItemRarity,
    maxStack: number,
}

export type UserItem = {
    uuid: string,
    id: string,
    amount: number,
    isEquipped: boolean,
}

export type InventoryConfigType = {
    items: { [string]: ItemData },
}

return InventoryConfig :: InventoryConfigType