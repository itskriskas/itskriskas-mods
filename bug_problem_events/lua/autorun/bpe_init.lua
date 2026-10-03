--[[
    Bug Problem Events
    bpe_init.lua — точка входа, загружает все модули
]]

local files = {
    "bpe/config.lua",
    "bpe/core.lua",
    "bpe/hud.lua",
    "bpe/events.lua",
    "bpe/menu.lua",
    "bpe/utilities.lua",
}

if SERVER then
    for _, f in ipairs(files) do
        AddCSLuaFile(f)
        include(f)
    end
else
    for _, f in ipairs(files) do
        if f ~= "bpe/core.lua" and f ~= "bpe/events.lua" then
            include(f)
        end
    end
end