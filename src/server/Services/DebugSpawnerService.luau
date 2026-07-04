--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- // Service Definition
local DebugSpawnerService = Knit.CreateService {
    Name = "DebugSpawnerService",
    Client = {},
}

-- // Knit Lifecycle
function DebugSpawnerService:KnitStart()
    local DropService = Knit.GetService("DropService")
    
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(character)
            task.wait(3) 
            print("[DebugSpawnerService] Spawning test items.")
            
            task.wait(0.1); DropService:SpawnItem(player, "ClassicSword", 1)
            task.wait(0.1); DropService:SpawnItem(player, "WoodenSword", 1)
            task.wait(0.1); DropService:SpawnItem(player, "WoodenSword", 1)
            
            for i = 1, 12 do
                task.wait(0.05)
                DropService:SpawnItem(player, "Stick", 1)
            end

            for i = 1, 16 do
                task.wait(0.05)
                DropService:SpawnItem(player, "Apple", 1)
            end
        end)
    end)
end

return DebugSpawnerService