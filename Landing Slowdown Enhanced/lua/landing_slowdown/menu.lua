hook.Add("PopulateToolMenu", "LandingSlowdown_Menu", function()

    spawnmenu.AddToolMenuOption(
        "Utilities",
        "ItsKriskas",
        "LandingSlowdownEnhanced",
        "Landing Slowdown Enhanced",
        "",
        "",
        function(panel)

            panel:ClearControls()

            ------------------------------------------------
            -- ABOUT
            ------------------------------------------------

            panel:Help("Landing Slowdown Enhanced")
            panel:Help("Version 1.0")
            panel:Help("Made by ItsKriskas")

            panel:ControlHelp(" ")

            ------------------------------------------------
            -- GENERAL
            ------------------------------------------------

            panel:Help("=== General ===")

            panel:CheckBox(
                "Enable Addon",
                "landing_slowdown_enable"
            )

            panel:ControlHelp(" ")

            ------------------------------------------------
            -- MOVEMENT
            ------------------------------------------------

            panel:Help("=== Movement ===")

            panel:CheckBox(
                "Disable Sprint",
                "landing_slowdown_disable_sprint"
            )

            panel:CheckBox(
                "Disable Jump",
                "landing_slowdown_disable_jump"
            )

            panel:NumSlider(
                "Minimum Speed",
                "landing_slowdown_speed",
                0.10,
                1,
                2
            )

            panel:NumSlider(
                "Light Duration",
                "landing_slowdown_light",
                1,
                10,
                0
            )

            panel:NumSlider(
                "Medium Duration",
                "landing_slowdown_medium",
                1,
                10,
                0
            )

            panel:NumSlider(
                "Heavy Duration",
                "landing_slowdown_heavy",
                1,
                10,
                0
            )

            panel:ControlHelp(" ")

            ------------------------------------------------
            -- BLUR
            ------------------------------------------------

            panel:Help("=== Blur ===")

            panel:CheckBox(
                "Enable Blur",
                "landing_blur_enable"
            )

            panel:NumSlider(
                "Blur Strength",
                "landing_blur_strength",
                0.5,
                5,
                1
            )

            panel:NumSlider(
                "Blur Duration",
                "landing_blur_duration",
                0.5,
                5,
                1
            )

            panel:ControlHelp(" ")

            ------------------------------------------------
            -- SOUND
            ------------------------------------------------

            panel:Help("=== Sound ===")

            panel:CheckBox(
                "Enable Landing Sounds",
                "landing_sound_enable"
            )

            panel:ControlHelp(" ")

            ------------------------------------------------
            -- PRESETS
            ------------------------------------------------

            panel:Help("=== Presets ===")

            panel:Button(
                "Lite",
                "landing_slowdown_preset_lite"
            )

            panel:Button(
                "Enhanced",
                "landing_slowdown_preset_enhanced"
            )

            panel:Button(
                "Hardcore",
                "landing_slowdown_preset_hardcore"
            )

            panel:ControlHelp(" ")

            ------------------------------------------------
            -- RESET
            ------------------------------------------------

            panel:Button(
                "Reset to Defaults",
                "landing_slowdown_reset"
            )

        end
    )

end)