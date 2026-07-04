local ItemVisuals = {}

ItemVisuals.rarityColors = {
    Common = Color3.fromRGB(200, 200, 200),
    Rare = Color3.fromRGB(0, 150, 255),
    Epic = Color3.fromRGB(148, 0, 211),
    Legendary = Color3.fromRGB(255, 200, 0),
}

ItemVisuals.items = {
    ["Stick"] = {
        displayName = "Stick",
        description = "Crafting material.",
        modelName = "Stick",
        icon = "", 
    },
    ["WoodenSword"] = {
        displayName = "Wooden Sword",
        description = "Basic weapon.",
        modelName = "WoodenSword",
        icon = "",
    },
    ["ClassicSword"] = {
        displayName = "Classic Sword",
        description = "Rare weapon.",
        modelName = "ClassicSword",
        icon = "",
    },
    ["Hammer"] = {
        displayName = "Hammer",
        description = "Melee weapon.",
        modelName = "Hammer",
        icon = "",
    },
    ["Apple"] = {
        displayName = "Apple",
        description = "Restores health.",
        modelName = "Apple",
        icon = "",
    },
}

return ItemVisuals