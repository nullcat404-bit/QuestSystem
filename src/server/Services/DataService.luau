--!strict
-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)

-- // Shared Config
local PlayerDataTemplate = require(ReplicatedStorage.Config.Data.PlayerDataTemplate)

-- // Store Initialization
local GameProfileStore = ProfileStore.New("PlayerData_V2", PlayerDataTemplate)
type PlayerProfile = typeof(assert(GameProfileStore:StartSessionAsync("", {})))

-- // Service Definition
local DataService = Knit.CreateService({
    Name = "DataService",
    Client = {},
    Profiles = {} :: { [Player]: PlayerProfile },
})

export type DataService = typeof(DataService)

-- // Methods
function DataService.GetProfile(self: DataService, player: Player)
    return self.Profiles[player]
end

function DataService.PlayerAdded(self: DataService, player: Player)
    local profile = GameProfileStore:StartSessionAsync("Player_" .. player.UserId)

    if profile ~= nil then
        profile:AddUserId(player.UserId)

        profile.OnSessionEnd:Connect(function()
            self.Profiles[player] = nil
            player:Kick("Session safely terminated. Profile released.")
        end)

        if player:IsDescendantOf(Players) then
            self.Profiles[player] = profile
        else
            profile:EndSession()
        end
    else
        player:Kick("Failed to contact DataStoreService. Please rejoin.")
    end
end

-- // Knit Lifecycle
function DataService.KnitStart(self: DataService)
    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(function()
            self:PlayerAdded(player)
        end)
    end

    Players.PlayerAdded:Connect(function(player)
        self:PlayerAdded(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        local profile = self.Profiles[player]
        if profile then
            profile:EndSession()
        end
    end)
end

return DataService