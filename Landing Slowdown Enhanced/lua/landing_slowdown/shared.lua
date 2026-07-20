LandingSlowdown = LandingSlowdown or {}


------------------------------------------------
-- Конфиг нужен всем
------------------------------------------------

include("landing_slowdown/config.lua")


------------------------------------------------
-- Серверная часть
------------------------------------------------

if SERVER then

    include("landing_slowdown/movement.lua")

end


------------------------------------------------
-- Клиентская часть
------------------------------------------------

if CLIENT then

    include("landing_slowdown/menu.lua")
    include("landing_slowdown/viewmodel.lua")
    include("landing_slowdown/blur.lua")

end


print("[Landing Slowdown] Shared loaded!")