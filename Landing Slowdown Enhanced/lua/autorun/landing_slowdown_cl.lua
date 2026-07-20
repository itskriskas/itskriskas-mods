if SERVER then return end

print("[Landing Slowdown] Client Loaded!")

include("landing_slowdown/shared.lua")

------------------------------------------------
-- ConVars
------------------------------------------------

CreateClientConVar("landing_slowdown_enable","1",true,false)
CreateClientConVar("landing_slowdown_disable_sprint","0",true,false)
CreateClientConVar("landing_slowdown_disable_jump","0",true,false)
CreateClientConVar("landing_slowdown_speed","0.35",true,false)

CreateClientConVar("landing_slowdown_light","2",true,false)
CreateClientConVar("landing_slowdown_medium","4",true,false)
CreateClientConVar("landing_slowdown_heavy","6",true,false)

CreateClientConVar("landing_blur_enable","1",true,false)
CreateClientConVar("landing_blur_strength","2",true,false)
CreateClientConVar("landing_blur_duration","2",true,false)

CreateClientConVar("landing_sound_enable","1",true,false)

------------------------------------------------
-- Landing Sound (без net)
------------------------------------------------

local wasInAir = false

hook.Add("Think","LandingSlowdown_LocalLandingSound",function()

    if not GetConVar("landing_slowdown_enable"):GetBool() then return end
    if not GetConVar("landing_sound_enable"):GetBool() then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local vel = math.abs(ply:GetVelocity().z)

    if not ply:IsOnGround() then
        if vel > 300 then
            wasInAir = true
        end
        return
    end

    if not wasInAir then return end
    wasInAir = false

    local soundName

    if vel >= 900 then
        soundName = "physics/body/body_medium_impact_hard5.wav"
    elseif vel >= 700 then
        soundName = "physics/body/body_medium_impact_hard2.wav"
    else
        soundName = "physics/body/body_medium_impact_soft2.wav"
    end

    surface.PlaySound(soundName)

end)

------------------------------------------------
-- Presets
------------------------------------------------

concommand.Add("landing_slowdown_preset_lite", function()

    RunConsoleCommand("landing_slowdown_speed","0.7")
    RunConsoleCommand("landing_blur_strength","1")
    RunConsoleCommand("landing_sound_enable","1")

end)

concommand.Add("landing_slowdown_preset_enhanced", function()

    RunConsoleCommand("landing_slowdown_speed","0.35")
    RunConsoleCommand("landing_blur_strength","2")
    RunConsoleCommand("landing_sound_enable","1")

end)

concommand.Add("landing_slowdown_preset_hardcore", function()

    RunConsoleCommand("landing_slowdown_speed","0.15")
    RunConsoleCommand("landing_blur_strength","5")
    RunConsoleCommand("landing_sound_enable","1")

end)

concommand.Add("landing_slowdown_reset", function()

    RunConsoleCommand("landing_slowdown_enable","1")
    RunConsoleCommand("landing_slowdown_disable_sprint","0")
    RunConsoleCommand("landing_slowdown_disable_jump","0")
    RunConsoleCommand("landing_slowdown_speed","0.35")

    RunConsoleCommand("landing_slowdown_light","2")
    RunConsoleCommand("landing_slowdown_medium","4")
    RunConsoleCommand("landing_slowdown_heavy","6")

    RunConsoleCommand("landing_blur_enable","1")
    RunConsoleCommand("landing_blur_strength","2")
    RunConsoleCommand("landing_blur_duration","2")

    RunConsoleCommand("landing_sound_enable","1")

end)

------------------------------------------------
-- Includes
------------------------------------------------

include("landing_slowdown/menu.lua")
include("landing_slowdown/blur.lua")
include("landing_slowdown/viewmodel.lua")