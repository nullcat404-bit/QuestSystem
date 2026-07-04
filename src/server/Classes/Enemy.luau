--!strict
-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

-- // Class Definition
local Enemy = {}
Enemy.__index = Enemy

-- // Types
type self = {
    id: string,
    model: Model?,
    spawnCFrame: CFrame?,
}
export type Enemy = typeof(setmetatable({} :: self, Enemy))

-- // Constructor
function Enemy.new(id: string, spawnCFrame: CFrame?): Enemy
    local self = setmetatable({} :: any, Enemy)
    self.id = id
    self.model = nil
    self.spawnCFrame = spawnCFrame
    return self
end

-- // Internal Methods
function Enemy._getTemplate(self: Enemy): Model?
    local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
    local modelsFolder = assetsFolder and assetsFolder:FindFirstChild("Models")
    local enemiesFolder = modelsFolder and modelsFolder:FindFirstChild("Enemies")
    local template = enemiesFolder and enemiesFolder:FindFirstChild(self.id)
    if template and template:IsA("Model") then
        return template
    end
    return nil
end

-- // Methods
function Enemy.Spawn(self: Enemy, onKilledCallback: (Player, string) -> ())
    local template = self:_getTemplate()
    if not template then
        warn("[Enemy] Missing 3D enemy model: " .. tostring(self.id))
        return
    end
    
    local clone = template:Clone()
    clone:SetAttribute("EnemyId", self.id)
    
    if not clone.PrimaryPart then
        clone.PrimaryPart = clone:FindFirstChild("HumanoidRootPart") :: BasePart? or clone:FindFirstChildWhichIsA("BasePart")
    end
    
    if self.spawnCFrame then
        clone:PivotTo(self.spawnCFrame)
    end
    
    CollectionService:AddTag(clone, "Enemy")
    self.model = clone
    clone.Parent = workspace
    
    self:BindLifecycle(clone, onKilledCallback)
end

function Enemy.BindLifecycle(self: Enemy, modelInstance: Model, onKilledCallback: (Player, string) -> ())
    if modelInstance:GetAttribute("_CombatSetupDone") then return end
    modelInstance:SetAttribute("_CombatSetupDone", true)
    
    task.spawn(function()
        local humanoid = modelInstance:FindFirstChildOfClass("Humanoid") or modelInstance:WaitForChild("Humanoid", 5)
        if not humanoid or not humanoid:IsA("Humanoid") then return end
        
        local rawAttr = modelInstance:GetAttribute("EnemyId")
        local enemyId = (typeof(rawAttr) == "string" and rawAttr ~= "") and rawAttr or modelInstance.Name
        
        humanoid.Died:Connect(function()
            local tag = humanoid:FindFirstChild("creator") :: ObjectValue?
            local killerPlayer: Player? = nil
            
            if tag and tag.Value and tag.Value:IsA("Player") then
                killerPlayer = tag.Value :: Player
            else
                local rootPart = modelInstance.PrimaryPart or modelInstance:FindFirstChild("HumanoidRootPart") :: BasePart?
                if rootPart then
                    local closestDist = 15
                    for _, player in ipairs(Players:GetPlayers()) do
                        local char = player.Character
                        local charRoot = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                        if charRoot then
                            local dist = (charRoot.Position - rootPart.Position).Magnitude
                            if dist < closestDist then
                                closestDist = dist
                                killerPlayer = player
                            end
                        end
                    end
                end
            end

            if killerPlayer then
                onKilledCallback(killerPlayer, enemyId)
            end

            task.wait(4)
            if modelInstance and modelInstance.Parent then
                modelInstance:Destroy()
            end
            
            if self.spawnCFrame then
                task.wait(3)
                self:Spawn(onKilledCallback)
            end
        end)
    end)
end

return Enemy