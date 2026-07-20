LandingSlowdown = LandingSlowdown or {}
LandingSlowdown.SlowedPlayers = LandingSlowdown.SlowedPlayers or {}

--------------------------------------------------
-- Замедление движения
--------------------------------------------------

hook.Add("SetupMove", "LandingSlowdown_Move", function(ply, mv)

    if not GetConVar("landing_slowdown_enable"):GetBool() then return end

    local data = LandingSlowdown.SlowedPlayers[ply]
    if not data then return end

    local progress = (CurTime() - data.time) / data.duration

    if progress >= 1 then
        LandingSlowdown.SlowedPlayers[ply] = nil
        return
    end

    local slow = Lerp(
        progress,
        LandingSlowdown.Config.MinSpeedMultiplier,
        1
    )

    local vel = mv:GetVelocity()

    vel.x = vel.x * slow
    vel.y = vel.y * slow

    mv:SetVelocity(vel)

    if GetConVar("landing_slowdown_disable_sprint"):GetBool() then
        mv:SetMaxClientSpeed(200 * slow)
    end

    if GetConVar("landing_slowdown_disable_jump"):GetBool() then
        if mv:KeyDown(IN_JUMP) then
            mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
        end
    end

end)

--------------------------------------------------
-- Получаем сигнал о приземлении от сервера
--------------------------------------------------

if CLIENT then

    net.Receive("LandingSlowdown_Landed", function()

        local speed = net.ReadFloat()

        local cfg = LandingSlowdown.Config

        local duration

        if speed >= cfg.HeavyFallSpeed then
            duration = cfg.HeavyDuration
        elseif speed >= cfg.MediumFallSpeed then
            duration = cfg.MediumDuration
        else
            duration = cfg.LightDuration
        end

        LandingSlowdown.SlowedPlayers[LocalPlayer()] = {
            time = CurTime(),
            duration = duration
        }

    end)

end

--------------------------------------------------
-- Очистка
--------------------------------------------------

hook.Add("PlayerDisconnected", "LandingSlowdown_Clear", function(ply)
    LandingSlowdown.SlowedPlayers[ply] = nil
end)