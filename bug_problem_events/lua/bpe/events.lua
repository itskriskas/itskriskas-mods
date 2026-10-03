--[[
    Bug Problem Events
    events.lua — регистрация 5 эвентов v1.0 + модификаторы
]]

if CLIENT then return end -- только сервер

BPE = BPE or {}
BPE.Events = BPE.Events or {}

-- ============================================================
-- 🟢 EASY #1 — Глюк освещения
-- ============================================================
table.insert(BPE.Events, {
    name = "Глюк освещения",
    category = "easy",
    duration = 20,

    OnStart = function()
        -- Выключаем свет
        for _, ent in ipairs(ents.FindByClass("light*")) do
            if IsValid(ent) then ent:Fire("TurnOff", "", 0) end
        end
        for _, ent in ipairs(ents.FindByClass("*light")) do
            if IsValid(ent) then ent:Fire("TurnOff", "", 0) end
        end

        -- Мерцание
        local flicker = 0
        timer.Create("BPE_LightFlicker", 0.5, 40, function()
            flicker = flicker + 1
            for _, ent in ipairs(ents.FindByClass("light*")) do
                if IsValid(ent) then
                    if flicker % 2 == 0 then
                        ent:Fire("TurnOn", "", 0)
                    else
                        ent:Fire("TurnOff", "", 0)
                    end
                end
            end
        end)
    end,

    OnEnd = function()
        timer.Remove("BPE_LightFlicker")

        -- === МОДИФИКАТОР: Вечная тьма ===
        if BPE.Mods.eternalDark then return end

        for _, ent in ipairs(ents.FindByClass("light*")) do
            if IsValid(ent) then ent:Fire("TurnOn", "", 0) end
        end
    end,
})

-- ============================================================
-- 🟢 EASY #2 — Пропавший предмет
-- ============================================================
table.insert(BPE.Events, {
    name = "Пропавший предмет",
    category = "easy",
    duration = 10,

    OnStart = function()
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) then continue end

            local wep = ply:GetActiveWeapon()
            if IsValid(wep) then
                ply.BPE_SavedWeapon = wep:GetClass()
                ply:StripWeapon(ply.BPE_SavedWeapon)
                ply:ChatPrint("⚠ Предмет был временно потерян из-за бага...")
            end
        end
    end,

    OnEnd = function()
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) then continue end
            if ply.BPE_SavedWeapon then
                ply:Give(ply.BPE_SavedWeapon)
                ply.BPE_SavedWeapon = nil
                ply:ChatPrint("✅ Предмет вернулся.")
            end
        end
    end,
})

-- ============================================================
-- 🟡 MEDIUM #3 — Инверсия управления
-- ============================================================
table.insert(BPE.Events, {
    name = "Инверсия управления",
    category = "medium",
    duration = 8,

    OnStart = function()
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then
                ply.BPE_Inverted = true
                ply:ChatPrint("🐛 BUG: INPUT_ERROR")
            end
        end
    end,

    OnEnd = function()
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then
                ply.BPE_Inverted = false
            end
        end
    end,
})

-- Хук инверсии управления
hook.Add("StartCommand", "BPE_InvertControls", function(ply, cmd)
    if not ply.BPE_Inverted then return end

    local forward = cmd:GetForwardMove()
    local side = cmd:GetSideMove()

    cmd:SetForwardMove(-forward)
    cmd:SetSideMove(-side)

    local ang = cmd:GetViewAngles()
    ang.y = ang.y + 180
    ang.p = -ang.p
    cmd:SetViewAngles(ang)
end)

-- ============================================================
-- 🟡 MEDIUM #4 — Чёрная зона
-- ============================================================
table.insert(BPE.Events, {
    name = "Чёрная зона",
    category = "medium",
    duration = 25,

    OnStart = function()
        local players = player.GetAll()
        if #players == 0 then return end

        local ply = players[math.random(#players)]
        local pos = ply:GetPos() + Vector(math.random(-300, 300), math.random(-300, 300), 0)

        BPE.BlackoutPos = pos
        BPE.BlackoutRadius = 500

        net.Start("BPE_BlackoutStart")
            net.WriteVector(pos)
            net.WriteFloat(BPE.BlackoutRadius)
        net.Broadcast()

        timer.Create("BPE_BlackoutCheck", 0.5, 50, function()
            for _, p in ipairs(player.GetAll()) do
                if not IsValid(p) then continue end
                local dist = p:GetPos():DistToSqr(BPE.BlackoutPos)
                if dist < BPE.BlackoutRadius * BPE.BlackoutRadius then
                    p.BPE_InBlackout = true
                else
                    p.BPE_InBlackout = false
                end
            end
        end)
    end,

    OnEnd = function()
        timer.Remove("BPE_BlackoutCheck")
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then
                ply.BPE_InBlackout = false
            end
        end
        net.Start("BPE_BlackoutEnd")
        net.Broadcast()
    end,
})

-- ============================================================
-- 🔴 HARD #5 — Тотальный сбой
-- ============================================================
table.insert(BPE.Events, {
    name = "ТОТАЛЬНЫЙ СБОЙ",
    category = "hard",
    duration = 60,

    OnStart = function()
        local modeSet = BPE.Config.modeSettings[BPE.Config.mode] or BPE.Config.modeSettings[2]
        local multiplier = modeSet.npcMultiplier or 1

        -- === МОДИФИКАТОР: x2 Сложность ===
        if BPE.Mods.x2Difficulty then
            multiplier = multiplier * 2
        end

        -- 1. Гасим свет
        for _, ent in ipairs(ents.FindByClass("light*")) do
            if IsValid(ent) then ent:Fire("TurnOff", "", 0) end
        end

        -- 2. Спавним NPC
        local players = player.GetAll()
        if #players == 0 then return end

        local npcCount = math.max(1, math.floor(5 * multiplier))
        local npcTypes = {"npc_fastzombie", "npc_antlion", "npc_zombie"}

        for i = 1, npcCount do
            local ply = players[math.random(#players)]
            local pos = ply:GetPos() + Vector(math.random(-400, 400), math.random(-400, 400), 50)
            local npc = ents.Create(npcTypes[math.random(#npcTypes)])
            if IsValid(npc) then
                npc:SetPos(pos)
                npc:Spawn()
                npc:SetTarget(ply)
            end
        end

        -- 3. Инверсия управления на 5 сек
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then ply.BPE_Inverted = true end
        end
        timer.Simple(5, function()
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) then ply.BPE_Inverted = false end
            end
        end)

        -- 4. Отключаем HUD на 5 сек
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then ply.BPE_HudOff = true end
        end
        timer.Simple(5, function()
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) then ply.BPE_HudOff = false end
            end
        end)
    end,

    OnEnd = function()
        -- === МОДИФИКАТОР: Вечная тьма ===
        if not BPE.Mods.eternalDark then
            for _, ent in ipairs(ents.FindByClass("light*")) do
                if IsValid(ent) then ent:Fire("TurnOn", "", 0) end
            end
        end

        -- Снимаем флаги
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then
                ply.BPE_Inverted = false
                ply.BPE_HudOff = false
            end
        end
    end,
})

print("[BPE] Зарегистрировано эвентов: " .. #BPE.Events)