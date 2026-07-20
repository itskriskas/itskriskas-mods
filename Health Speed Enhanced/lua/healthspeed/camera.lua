if SERVER then return end

include("healthspeed/config.lua")

hook.Add("CalcView", "HealthSpeed_Camera", function(ply, pos, ang, fov)

    if not HealthSpeed.Config.CameraShake then return end

    local hp = ply:Health()

    if hp <= 30 then

        local view = {}

        view.origin = pos + Vector(
            math.random(-2,2),
            math.random(-2,2),
            math.random(-1,1)
        )

        view.angles = ang
        view.fov = fov

        return view
    end

end)
hook.Add("CalcView", "HealthSpeed_LimpCamera", function(ply, pos, ang, fov)

    if not IsValid(ply) then return end

    if ply:Health() <= 30 then

        local view = {}

        view.origin = pos
        view.angles = ang

        if ply:KeyDown(IN_FORWARD) or ply:KeyDown(IN_BACK) then
            view.angles = view.angles + Angle(
                math.sin(CurTime() * 5) * 1,
                0,
                math.sin(CurTime() * 3) * 2
            )
        end

        view.fov = fov

        return view

    end

end)