if SERVER then return end

include("healthspeed/config.lua")

hook.Add("RenderScreenspaceEffects", "HealthSpeed_Effects", function()

    local ply = LocalPlayer()

    if not IsValid(ply) then return end

    local hp = ply:Health()

    if hp <= 30 then

        if HealthSpeed.Config.RedScreen then

            DrawColorModify({
                ["$pp_colour_addr"] = HealthSpeed.Config.VignettePower,
                ["$pp_colour_addg"] = 0,
                ["$pp_colour_addb"] = 0,
                ["$pp_colour_brightness"] = -0.1,
                ["$pp_colour_contrast"] = 1,
                ["$pp_colour_colour"] = 0.7
            })

        end

    end

end)
hook.Add("Think", "HealthSpeed_Limp", function()

    local ply = LocalPlayer()

    if not IsValid(ply) then return end

    local hp = ply:Health()

    if hp <= 30 then

        ply:SetWalkSpeed(80)
        ply:SetRunSpeed(150)

    else

        ply:SetWalkSpeed(200)
        ply:SetRunSpeed(400)

    end

end)