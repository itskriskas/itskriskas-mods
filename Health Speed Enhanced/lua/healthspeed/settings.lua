if SERVER then return end

HealthSpeed = HealthSpeed or {}

function HealthSpeed.LoadSettings()

    HealthSpeed.Config.Heartbeat = cookie.GetNumber("hs_heartbeat", 1) == 1
    HealthSpeed.Config.RedScreen = cookie.GetNumber("hs_redscreen", 1) == 1
    HealthSpeed.Config.CameraShake = cookie.GetNumber("hs_camera", 1) == 1

end


function HealthSpeed.SaveSettings()

    cookie.Set(
        "hs_heartbeat",
        HealthSpeed.Config.Heartbeat and 1 or 0
    )

    cookie.Set(
        "hs_redscreen",
        HealthSpeed.Config.RedScreen and 1 or 0
    )

    cookie.Set(
        "hs_camera",
        HealthSpeed.Config.CameraShake and 1 or 0
    )

end