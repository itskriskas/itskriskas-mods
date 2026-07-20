if SERVER then return end

HealthSpeed = HealthSpeed or {}


-- Подключение файлов

include("healthspeed/config.lua")
include("healthspeed/settings.lua")
include("healthspeed/camera.lua")
include("healthspeed/effects.lua")
include("healthspeed/heartbeat.lua")


-- Загрузка сохранённых настроек

timer.Simple(1, function()

    if HealthSpeed.LoadSettings then
        HealthSpeed.LoadSettings()
    end

end)



-- Сообщение в чат при входе

hook.Add("InitPostEntity", "HealthSpeed_WelcomeMessage", function()

    timer.Simple(3, function()

        chat.AddText(
            Color(100, 200, 255),
            "[Health Speed Enhanced] ",
            Color(255, 255, 255),
            "Нажмите F3 для настройки мода!"
        )

    end)

end)