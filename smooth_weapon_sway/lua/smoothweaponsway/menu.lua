hook.Add("PopulateToolMenu", "SmoothWeaponSway_Menu", function()


    spawnmenu.AddToolMenuOption(
        "Utilities",
        "ItsKriskas",
        "SmoothWeaponSway",
        "Smooth Weapon Sway",
        "",
        "",
        function(panel)


            panel:ClearControls()



            panel:Help("Smooth Weapon Sway")
            panel:Help("Version 1.0")
            panel:Help("Created by ItsKriskas")



            --------------------------------
            -- GENERAL
            --------------------------------


            panel:Help("=== General ===")


            panel:CheckBox(
                "Enable Weapon Sway",
                "smooth_sway_enable"
            )


            panel:NumSlider(
                "Sway Strength",
                "smooth_sway_strength",
                0,
                10,
                1
            )


            panel:NumSlider(
                "Return Speed",
                "smooth_sway_speed",
                1,
                20,
                0
            )




            --------------------------------
            -- JUMP
            --------------------------------


            panel:ControlHelp(" ")


            panel:Help("=== Jump Movement ===")


            panel:CheckBox(
                "Enable Jump Movement",
                "smooth_sway_jump_enable"
            )


            panel:NumSlider(
                "Jump Strength",
                "smooth_sway_jump_strength",
                0,
                15,
                1
            )


            panel:NumSlider(
                "Landing Strength",
                "smooth_sway_land_strength",
                0,
                15,
                1
            )




            --------------------------------
            -- CROUCH
            --------------------------------


            panel:ControlHelp(" ")


            panel:Help("=== Crouch Movement ===")


            panel:CheckBox(
                "Enable Crouch Movement",
                "smooth_sway_crouch_enable"
            )


            panel:NumSlider(
                "Crouch Strength",
                "smooth_sway_crouch_strength",
                0,
                15,
                1
            )


            panel:NumSlider(
                "Crouch Tilt",
                "smooth_sway_crouch_roll",
                0,
                10,
                1
            )




            --------------------------------
            -- RESET
            --------------------------------


            panel:ControlHelp(" ")


            panel:Help("=== Settings ===")


            panel:Button(
                "Reset Settings",
                "smooth_sway_reset"
            )


        end
    )


end)