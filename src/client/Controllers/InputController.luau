--!strict
-- // Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

-- // Packages
local Knit = require(ReplicatedStorage.Packages.Knit)

-- // Controller Definition
local InputController = {
    Name = "InputController",
}

-- // Types
export type InputController = typeof(InputController)

-- // Knit Lifecycle
function InputController.KnitStart(self: InputController)
    local InventoryUIController = Knit.GetController("InventoryUIController")
    
    ContextActionService:BindAction("ToggleInventory", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            InventoryUIController:ToggleInventory()
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.Tab, Enum.KeyCode.Backquote)
end

Knit.CreateController(InputController)
return InputController