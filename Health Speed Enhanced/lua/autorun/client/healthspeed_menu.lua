if SERVER then return end

include("healthspeed/config.lua")
include("healthspeed/settings.lua")


local function OpenHealthSpeedMenu()

    local frame = vgui.Create("DFrame")
    frame:SetSize(400, 450)
    frame:Center()
    frame:SetTitle("Health Speed Enhanced")
    frame:MakePopup()


    -- Сердцебиение
    local heartbeat = vgui.Create("DCheckBoxLabel", frame)
    heartbeat:SetPos(20, 50)
    heartbeat:SetText("Сердцебиение")
    heartbeat:SetValue(HealthSpeed.Config.Heartbeat)
    heartbeat:SizeToContents()

    heartbeat.OnChange = function(_, value)

        HealthSpeed.Config.Heartbeat = value
        HealthSpeed.SaveSettings()

    end


    -- Красный экран
    local redscreen = vgui.Create("DCheckBoxLabel", frame)
    redscreen:SetPos(20, 90)
    redscreen:SetText("Красная виньетка")
    redscreen:SetValue(HealthSpeed.Config.RedScreen)
    redscreen:SizeToContents()

    redscreen.OnChange = function(_, value)

        HealthSpeed.Config.RedScreen = value
        HealthSpeed.SaveSettings()

    end



    -- Тряска камеры
    local camera = vgui.Create("DCheckBoxLabel", frame)
    camera:SetPos(20, 130)
    camera:SetText("Тряска камеры")
    camera:SetValue(HealthSpeed.Config.CameraShake)
    camera:SizeToContents()

    camera.OnChange = function(_, value)

        HealthSpeed.Config.CameraShake = value
        HealthSpeed.SaveSettings()

    end



    -- Хромание
    local limp = vgui.Create("DCheckBoxLabel", frame)
    limp:SetPos(20, 170)
    limp:SetText("Хромание при ранении")
    limp:SetValue(HealthSpeed.Config.Limp or true)
    limp:SizeToContents()

    limp.OnChange = function(_, value)

        HealthSpeed.Config.Limp = value
        HealthSpeed.SaveSettings()

    end



    -- Сила красного эффекта
    local vignette = vgui.Create("DNumSlider", frame)

    vignette:SetPos(20, 220)
    vignette:SetSize(350, 40)
    vignette:SetText("Сила красной виньетки")
    vignette:SetMin(0)
    vignette:SetMax(1)
    vignette:SetDecimals(1)
    vignette:SetValue(HealthSpeed.Config.VignettePower or 0.3)


    vignette.OnValueChanged = function(_, value)

        HealthSpeed.Config.VignettePower = value

    end



    -- Порог здоровья
    local hp = vgui.Create("DNumSlider", frame)

    hp:SetPos(20, 280)
    hp:SetSize(350, 40)
    hp:SetText("Здоровье для эффектов")
    hp:SetMin(1)
    hp:SetMax(100)
    hp:SetDecimals(0)
    hp:SetValue(HealthSpeed.Config.HealthLimit or 30)


    hp.OnValueChanged = function(_, value)

        HealthSpeed.Config.HealthLimit = math.floor(value)

    end



    -- Кнопка сброса
    local reset = vgui.Create("DButton", frame)

    reset:SetPos(20, 350)
    reset:SetSize(350, 40)
    reset:SetText("Сбросить настройки")


    reset.DoClick = function()

        HealthSpeed.Config.Heartbeat = true
        HealthSpeed.Config.RedScreen = true
        HealthSpeed.Config.CameraShake = true
        HealthSpeed.Config.Limp = true
        HealthSpeed.Config.VignettePower = 0.3
        HealthSpeed.Config.HealthLimit = 30

        HealthSpeed.SaveSettings()

        frame:Close()

    end


end



hook.Add("Think", "HealthSpeed_Menu_Key", function()

    if input.IsKeyDown(KEY_F3) then

        if not HealthSpeedMenuOpened then

            HealthSpeedMenuOpened = true
            OpenHealthSpeedMenu()

        end

    else

        HealthSpeedMenuOpened = false

    end

end)