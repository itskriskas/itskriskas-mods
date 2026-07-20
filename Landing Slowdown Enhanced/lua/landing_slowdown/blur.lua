if SERVER then return end

print("[Landing Slowdown] Blur loaded!")


local blurAmount = 0
local blurTarget = 0
local blurEnd = 0


------------------------------------------------
-- Получаем падение
------------------------------------------------

net.Receive("LandingSlowdown_Landed", function()

    if not GetConVar("landing_slowdown_enable"):GetBool() then
        return
    end


    if not GetConVar("landing_blur_enable"):GetBool() then
        return
    end


    local speed = net.ReadFloat()


    local strength =
        GetConVar("landing_blur_strength"):GetFloat()


    local duration =
        GetConVar("landing_blur_duration"):GetFloat()


    blurTarget = strength

    blurEnd = CurTime() + duration


end)



------------------------------------------------
-- Рисуем блюр
------------------------------------------------

hook.Add("RenderScreenspaceEffects", "LandingSlowdown_Blur", function()


    if not GetConVar("landing_slowdown_enable"):GetBool() then

        blurAmount = 0
        blurTarget = 0

        return

    end


    if not GetConVar("landing_blur_enable"):GetBool() then

        blurAmount = 0
        blurTarget = 0

        return

    end



    if CurTime() < blurEnd then

        blurTarget =
            GetConVar("landing_blur_strength"):GetFloat()

    else

        blurTarget = 0

    end



    blurAmount = Lerp(
        FrameTime() * 5,
        blurAmount,
        blurTarget
    )



    if blurAmount <= 0.01 then
        return
    end



    DrawMotionBlur(
        0.1,
        blurAmount / 5,
        0.01
    )


end)