if SERVER then return end


print("[Smooth Weapon Sway] Client Loaded!")


include("smoothweaponsway/shared.lua")
include("smoothweaponsway/config.lua")



--------------------------------
-- GENERAL
--------------------------------

CreateClientConVar(
    "smooth_sway_enable",
    "1",
    true,
    false
)


CreateClientConVar(
    "smooth_sway_strength",
    "2",
    true,
    false
)


CreateClientConVar(
    "smooth_sway_speed",
    "8",
    true,
    false
)



--------------------------------
-- JUMP
--------------------------------

CreateClientConVar(
    "smooth_sway_jump_enable",
    "1",
    true,
    false
)


CreateClientConVar(
    "smooth_sway_jump_strength",
    "6",
    true,
    false
)


CreateClientConVar(
    "smooth_sway_land_strength",
    "4",
    true,
    false
)



--------------------------------
-- CROUCH
--------------------------------

CreateClientConVar(
    "smooth_sway_crouch_enable",
    "1",
    true,
    false
)


CreateClientConVar(
    "smooth_sway_crouch_strength",
    "5",
    true,
    false
)


CreateClientConVar(
    "smooth_sway_crouch_roll",
    "3",
    true,
    false
)



--------------------------------
-- RESET
--------------------------------

concommand.Add(
"smooth_sway_reset",
function()


    RunConsoleCommand(
        "smooth_sway_enable",
        "1"
    )


    RunConsoleCommand(
        "smooth_sway_strength",
        "2"
    )


    RunConsoleCommand(
        "smooth_sway_speed",
        "8"
    )


    RunConsoleCommand(
        "smooth_sway_jump_enable",
        "1"
    )


    RunConsoleCommand(
        "smooth_sway_jump_strength",
        "6"
    )


    RunConsoleCommand(
        "smooth_sway_land_strength",
        "4"
    )


    RunConsoleCommand(
        "smooth_sway_crouch_enable",
        "1"
    )


    RunConsoleCommand(
        "smooth_sway_crouch_strength",
        "5"
    )


    RunConsoleCommand(
        "smooth_sway_crouch_roll",
        "3"
    )


    print("[Smooth Weapon Sway] Reset!")

end)



--------------------------------
-- LOAD
--------------------------------

include("smoothweaponsway/sway.lua")
include("smoothweaponsway/menu.lua")
