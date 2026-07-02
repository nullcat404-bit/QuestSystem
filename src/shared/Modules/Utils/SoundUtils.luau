--!strict
local SoundService = game:GetService("SoundService")

local SoundUtils = {}

function SoundUtils.PlaySound(soundId: string, volume: number?)
    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = volume or 0.5
    sound.Parent = SoundService
    sound:Play()
    
    sound.Ended:Connect(function()
        sound:Destroy()
    end)
end

return SoundUtils