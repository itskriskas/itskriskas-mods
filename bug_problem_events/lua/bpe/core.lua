--[[
    Bug Problem Events
    core.lua — цикл, таймеры, выбор эвента, барьер, модификаторы
]]

if CLIENT then return end -- только сервер

BPE = BPE or {}
BPE.Events = BPE.Events or {}

-- ============================================================
-- Регистрация сетевых сообщений
-- ============================================================
util.AddNetworkString("BPE_SyncTimer")
util.AddNetworkString("BPE_Warning")
util.AddNetworkString("BPE_EventStart")
util.AddNetworkString("BPE_EventEnd")
util.AddNetworkString("BPE_Barrier")
util.AddNetworkString("BPE_BarrierEnd")
util.AddNetworkString("BPE_Stopped")
util.AddNetworkString("BPE_OpenMenu")
util.AddNetworkString("BPE_StartFromMenu")
util.AddNetworkString("BPE_BlackoutStart")
util.AddNetworkString("BPE_BlackoutEnd")
util.AddNetworkString("BPE_SyncMods")

-- ============================================================
-- Выбор случайного эвента по шансам категорий
-- ============================================================
function BPE.PickEvent()
    local cfg = BPE.Config
    local modeSet = cfg.modeSettings[cfg.mode] or cfg.modeSettings[2]

    local easyChance = cfg.chances.easy
    local medChance  = cfg.chances.medium
    local hardChance = cfg.chances.hard * (modeSet.hardChanceMod or 1)

    -- === МОДИФИКАТОР: Чистый рандом ===
    if BPE.Mods.pureRandom and not BPE.Mods.onlyHard then
        easyChance, medChance, hardChance = 33.33, 33.33, 33.34
    end

    -- Нормализация
    local total = easyChance + medChance + hardChance
    easyChance = easyChance / total * 100
    medChance  = medChance  / total * 100
    hardChance = hardChance / total * 100

    -- === МОДИФИКАТОР: Только хард (главный приоритет) ===
    local category
    if BPE.Mods.onlyHard then
        category = "hard"
    else
        local roll = math.Rand(0, 100)
        if roll < easyChance then
            category = "easy"
        elseif roll < easyChance + medChance then
            category = "medium"
        else
            category = "hard"
        end
    end

    -- Собираем эвенты выбранной категории
    local pool = {}
    for _, ev in ipairs(BPE.Events) do
        if ev.category == category then
            table.insert(pool, ev)
        end
    end

    if #pool == 0 then return nil end
    return pool[math.random(#pool)]
end

-- ============================================================
-- Запуск конкретного эвента
-- ============================================================
function BPE.RunEvent(ev)
    if not ev then return end

    BPE.State.currentEvent = ev
    BPE.State.lastCategory = ev.category

    -- === МОДИФИКАТОР: x2 Сложность (длительность харда ×1.5) ===
    local duration = ev.duration or 5
    if BPE.Mods.x2Difficulty and ev.category == "hard" then
        duration = math.floor(duration * 1.5)
    end

    net.Start("BPE_EventStart")
        net.WriteString(ev.name)
        net.WriteString(ev.category)
        net.WriteFloat(duration)
    net.Broadcast()

    if ev.OnStart then ev.OnStart() end

    timer.Create("BPE_EventEnd", duration, 1, function()
        if ev.OnEnd then ev.OnEnd() end

        net.Start("BPE_EventEnd")
        net.Broadcast()

        BPE.State.currentEvent = nil

        -- === МОДИФИКАТОР: Без барьера ===
        if ev.category == "hard" and not BPE.Mods.noBarrier then
            BPE.StartBarrier()
        -- === МОДИФИКАТОР: Пауза между ===
        elseif BPE.Mods.pauseBetween and ev.category ~= "hard" then
            BPE.StartPause()
        else
            BPE.StartCountdown()
        end
    end)
end

-- ============================================================
-- Обратный отсчёт до следующего эвента
-- ============================================================
function BPE.StartCountdown()
    if not BPE.State.running then return end
    if BPE.State.inBarrier then return end

    local interval = BPE.Config.interval

    -- === МОДИФИКАТОР: x0.5 Таймер ===
    if BPE.Mods.fastTimer then
        interval = math.max(5, math.floor(interval * 0.5))
    end

    BPE.State.timeLeft = interval

    net.Start("BPE_SyncTimer")
        net.WriteFloat(BPE.State.timeLeft)
    net.Broadcast()

    timer.Create("BPE_Countdown", 1, interval, function()
        BPE.State.timeLeft = BPE.State.timeLeft - 1

        net.Start("BPE_SyncTimer")
            net.WriteFloat(BPE.State.timeLeft)
        net.Broadcast()

        if BPE.State.timeLeft == BPE.Config.warningTime then
            local ev = BPE.PickEvent()
            BPE.State.nextEvent = ev
            if ev then
                net.Start("BPE_Warning")
                    net.WriteString(ev.name)
                    net.WriteString(ev.category)
                net.Broadcast()
            end
        end

        if BPE.State.timeLeft <= 0 then
            timer.Remove("BPE_Countdown")
            local ev = BPE.State.nextEvent or BPE.PickEvent()
            BPE.State.nextEvent = nil
            BPE.RunEvent(ev)
        end
    end)
end

-- ============================================================
-- Барьер после супер харда
-- ============================================================
function BPE.StartBarrier()
    local modeSet = BPE.Config.modeSettings[BPE.Config.mode] or BPE.Config.modeSettings[2]
    local barrierTime = modeSet.barrierTime or BPE.Config.barrierTime

    BPE.State.inBarrier = true

    net.Start("BPE_Barrier")
        net.WriteFloat(barrierTime)
    net.Broadcast()

    timer.Create("BPE_BarrierTimer", barrierTime, 1, function()
        BPE.State.inBarrier = false
        net.Start("BPE_BarrierEnd")
        net.Broadcast()
        BPE.StartCountdown()
    end)
end

-- ============================================================
-- Пауза между эвентами (модификатор)
-- ============================================================
function BPE.StartPause()
    local pauseTime = 5
    BPE.State.inBarrier = true

    net.Start("BPE_Barrier")
        net.WriteFloat(pauseTime)
    net.Broadcast()

    timer.Create("BPE_BarrierTimer", pauseTime, 1, function()
        BPE.State.inBarrier = false
        net.Start("BPE_BarrierEnd")
        net.Broadcast()
        BPE.StartCountdown()
    end)
end

-- ============================================================
-- Старт / стоп цикла
-- ============================================================
function BPE.Start()
    if BPE.State.running then return end
    BPE.State.running = true

    -- === МОДИФИКАТОР: Быстрый старт ===
    if BPE.Mods.fastStart then
        BPE.State.timeLeft = 5
        net.Start("BPE_SyncTimer")
            net.WriteFloat(5)
        net.Broadcast()

        timer.Create("BPE_FastStart", 5, 1, function()
            local ev = BPE.PickEvent()
            BPE.RunEvent(ev)
        end)
    else
        BPE.StartCountdown()
    end

    print("[BPE] Цикл запущен. Интервал: " .. BPE.Config.interval .. " сек")
end

function BPE.Stop()
    BPE.State.running = false
    BPE.State.inBarrier = false
    timer.Remove("BPE_Countdown")
    timer.Remove("BPE_BarrierTimer")
    timer.Remove("BPE_EventEnd")
    timer.Remove("BPE_FastStart")
    net.Start("BPE_Stopped")
    net.Broadcast()
    print("[BPE] Цикл остановлен.")
end

function BPE.Skip()
    if BPE.State.currentEvent then
        timer.Remove("BPE_EventEnd")
        if BPE.State.currentEvent.OnEnd then BPE.State.currentEvent.OnEnd() end
        BPE.State.currentEvent = nil
        net.Start("BPE_EventEnd")
        net.Broadcast()
        BPE.StartCountdown()
    end
end

-- ============================================================
-- Приём старта / применения настроек из меню
-- ============================================================
net.Receive("BPE_StartFromMenu", function(_, ply)
    BPE.Config.mode = net.ReadUInt(4)
    BPE.Config.interval = net.ReadUInt(16)
    BPE.Config.chances.easy = net.ReadUInt(8)
    BPE.Config.chances.medium = net.ReadUInt(8)
    BPE.Config.chances.hard = net.ReadUInt(8)

    BPE.State.modeSelected = true

    if BPE.State.running then
        BPE.Stop()
    end
    BPE.Start()

    print("[BPE] Настройки применены: режим=" .. BPE.Config.mode ..
          " интервал=" .. BPE.Config.interval ..
          " шансы=" .. BPE.Config.chances.easy .. "/" ..
          BPE.Config.chances.medium .. "/" .. BPE.Config.chances.hard)
end)

-- ============================================================
-- Приём модификаторов с клиента
-- ============================================================
net.Receive("BPE_SyncMods", function(_, ply)
    BPE.Mods.fastTimer    = net.ReadBool()
    BPE.Mods.x2Difficulty = net.ReadBool()
    BPE.Mods.onlyHard     = net.ReadBool()
    BPE.Mods.noBarrier    = net.ReadBool()
    BPE.Mods.fastStart    = net.ReadBool()
    BPE.Mods.eternalDark  = net.ReadBool()
    BPE.Mods.pureRandom   = net.ReadBool()
    BPE.Mods.pauseBetween = net.ReadBool()

    print("[BPE] Модификаторы обновлены: " ..
          "fastTimer=" .. tostring(BPE.Mods.fastTimer) ..
          " x2Diff=" .. tostring(BPE.Mods.x2Difficulty) ..
          " onlyHard=" .. tostring(BPE.Mods.onlyHard))
end)

-- ============================================================
-- Автозапуск меню для первого игрока
-- ============================================================
hook.Add("PlayerInitialSpawn", "BPE_ShowMenuToFirst", function(ply)
    timer.Simple(2, function()
        if BPE.State.modeSelected then return end

        local players = player.GetAll()
        if #players > 0 and players[1] == ply then
            net.Start("BPE_OpenMenu")
            net.Send(ply)
        end
    end)
end)

-- ============================================================
-- Консольные команды (серверные)
-- ============================================================
concommand.Add("bpe_start", function(ply)
    if IsValid(ply) and not ply:IsAdmin() then return end
    BPE.Start()
end)

concommand.Add("bpe_stop", function(ply)
    if IsValid(ply) and not ply:IsAdmin() then return end
    BPE.Stop()
end)

concommand.Add("bpe_skip", function(ply)
    if IsValid(ply) and not ply:IsAdmin() then return end
    BPE.Skip()
end)

