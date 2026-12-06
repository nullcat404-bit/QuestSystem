--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local Knit = require(ReplicatedStorage.Packages.Knit)

local QuestController = {
    Name = "QuestController",
}

type QuestController = typeof(QuestController)

function QuestController.KnitStart(_self: QuestController)
    local QuestUIController = Knit.GetController("QuestUIController")
    ContextActionService:BindAction("ToggleQuests", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            QuestUIController:ToggleUI()
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.Q)
end

Knit.CreateController(QuestController)
return QuestController