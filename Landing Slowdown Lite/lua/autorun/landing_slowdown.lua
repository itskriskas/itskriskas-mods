if SERVER then
    AddCSLuaFile()

    local slowedPlayers = {}

    hook.Add("OnPlayerHitGround", "LandingSlowdown_Start", function(ply, inWater, onFloater, speed)

        if speed < 500 then return end

        slowedPlayers[ply] = {
            startTime = CurTime(),
            duration = 5
        }

        ply:ChatPrint("Landing Slowdown!")

    end)

    hook.Add("SetupMove", "LandingSlowdown_Move", function(ply, mv)

        local data = slowedPlayers[ply]
        if not data then return end

        local progress = (CurTime() - data.startTime) / data.duration

        if progress >= 1 then
            slowedPlayers[ply] = nil
            return
        end

        -- От 35% скорости до 100%
        local multiplier = Lerp(progress, 0.35, 1)

        local vel = mv:GetVelocity()

        vel.x = vel.x * multiplier
        vel.y = vel.y * multiplier

        mv:SetVelocity(vel)

    end)

    hook.Add("PlayerDisconnected", "LandingSlowdown_Cleanup", function(ply)
        slowedPlayers[ply] = nil
    end)

    return
end

print("[Landing Slowdown Lite] Loaded!")