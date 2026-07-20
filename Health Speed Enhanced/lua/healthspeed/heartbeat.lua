if SERVER then return end

include("healthspeed/config.lua")

local heartbeatSound

hook.Add("Think", "HealthSpeed_Heartbeat", function()

    local ply = LocalPlayer()

    if not IsValid(ply) then return end

    local hp = ply:Health()

    if hp <= 30 and HealthSpeed.Config.Heartbeat then

        if not heartbeatSound then
            heartbeatSound = CreateSound(ply, "player/heartbeat1.wav")
            heartbeatSound:Play()
        end

    else

        if heartbeatSound then
            heartbeatSound:Stop()
            heartbeatSound = nil
        end

    end

end)