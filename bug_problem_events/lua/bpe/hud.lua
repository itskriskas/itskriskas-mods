--[[
    Bug Problem Events
    hud.lua — HUD-таймер, прогресс-бар, цветная рамка
]]

if SERVER then return end -- только клиент

BPE = BPE or {}

-- ============================================================
-- Локальное состояние клиента
-- ============================================================
BPE.HUD = {
    timeLeft      = 0,      -- сек до следующего эвента
    maxTime       = 30,     -- максимум для прогресс-бара
    warningActive = false,  -- идёт ли предупреждение (3 сек)
    warningName   = "",     -- название эвента
    warningCat    = "",     -- категория
    barrierActive = false,  -- идёт ли барьер
    barrierTime   = 0,
    eventActive   = false,  -- идёт ли эвент
    eventName     = "",
    eventCat      = "",
    pulseAlpha    = 0,      -- для мигания рамки
}

-- ============================================================
-- Сетевые хуки — приём данных с сервера
-- ============================================================
net.Receive("BPE_SyncTimer", function()
    BPE.HUD.timeLeft = net.ReadFloat()
end)

net.Receive("BPE_Warning", function()
    BPE.HUD.warningActive = true
    BPE.HUD.warningName = net.ReadString()
    BPE.HUD.warningCat = net.ReadString()
    BPE.HUD.pulseAlpha = 255

    -- Отключаем предупреждение через 3 сек
    timer.Simple(BPE.Config.warningTime, function()
        BPE.HUD.warningActive = false
    end)
end)

net.Receive("BPE_EventStart", function()
    BPE.HUD.eventActive = true
    BPE.HUD.eventName = net.ReadString()
    BPE.HUD.eventCat = net.ReadString()
    local dur = net.ReadFloat()
    BPE.HUD.eventDuration = dur
end)

net.Receive("BPE_EventEnd", function()
    BPE.HUD.eventActive = false
    BPE.HUD.eventName = ""
    BPE.HUD.eventCat = ""
end)

net.Receive("BPE_Barrier", function()
    BPE.HUD.barrierActive = true
    BPE.HUD.barrierTime = net.ReadFloat()
end)

net.Receive("BPE_BarrierEnd", function()
    BPE.HUD.barrierActive = false
end)

net.Receive("BPE_Stopped", function()
    BPE.HUD.timeLeft = 0
    BPE.HUD.eventActive = false
    BPE.HUD.barrierActive = false
    BPE.HUD.warningActive = false
end)

-- ============================================================
-- Получить цвет категории
-- ============================================================
local function GetCatColor(cat)
    return BPE.Config.colors[cat] or Color(255, 255, 255)
end

-- ============================================================
-- HUD: таймер + прогресс-бар сверху экрана
-- ============================================================
hook.Add("HUDPaint", "BPE_HUD", function()
    local hud = BPE.HUD
    local scrW, scrH = ScrW(), ScrH()

    -- --- Таймер до эвента ---
    if not hud.eventActive and not hud.barrierActive and hud.timeLeft > 0 then
        local text = "Следующий эвент: " .. math.ceil(hud.timeLeft) .. " сек"

        -- Фон
        surface.SetDrawColor(0, 0, 0, 150)
        surface.DrawRect(scrW / 2 - 120, 20, 240, 50)

        -- Текст
        draw.SimpleText(text, "DermaDefaultBold", scrW / 2, 32,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        -- Прогресс-бар
        local progress = 1 - (hud.timeLeft / hud.maxTime)
        progress = math.Clamp(progress, 0, 1)
        local barW = 220
        local barX = scrW / 2 - barW / 2
        local barY = 52

        -- фон бара
        surface.SetDrawColor(50, 50, 50, 200)
        surface.DrawRect(barX, barY, barW, 8)

        -- заполнение
        surface.SetDrawColor(80, 200, 255, 255)
        surface.DrawRect(barX, barY, barW * progress, 8)
    end

    -- --- Барьер ---
    if hud.barrierActive then
        surface.SetDrawColor(0, 0, 0, 150)
        surface.DrawRect(scrW / 2 - 100, 20, 200, 40)

        draw.SimpleText("🛡 БЕЗОПАСНО", "DermaDefaultBold", scrW / 2, 30,
            Color(80, 255, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- --- Активный эвент ---
    if hud.eventActive then
        local col = GetCatColor(hud.eventCat)
        surface.SetDrawColor(0, 0, 0, 150)
        surface.DrawRect(scrW / 2 - 150, 20, 300, 50)

        draw.SimpleText(hud.eventName, "DermaDefaultBold", scrW / 2, 30,
            col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end)

-- ============================================================
-- Рамка по краям + пульсация (предупреждение / активный хард)
-- ============================================================
hook.Add("HUDPaintBackground", "BPE_BorderFrame", function()
    local hud = BPE.HUD
    local scrW, scrH = ScrW(), ScrH()

    local col, alpha = nil, 0

    -- Приоритет: предупреждение > активный хард-эвент
    if hud.warningActive then
        col = GetCatColor(hud.warningCat)
        alpha = 180
    elseif hud.eventActive and hud.eventCat == "hard" then
        -- Мигание красной рамки во время супер харда
        col = Color(255, 50, 50)
        alpha = 100 + math.abs(math.sin(CurTime() * 4)) * 155
    end

    if col then
        local thickness = 15
        surface.SetDrawColor(col.r, col.g, col.b, alpha)
        -- верх
        surface.DrawRect(0, 0, scrW, thickness)
        -- низ
        surface.DrawRect(0, scrH - thickness, scrW, thickness)
        -- лево
        surface.DrawRect(0, 0, thickness, scrH)
        -- право
        surface.DrawRect(scrW - thickness, 0, thickness, scrH)
    end
end)

-- ============================================================
-- Текст предупреждения по центру (категория + название)
-- ============================================================
hook.Add("HUDPaint", "BPE_WarningText", function()
    local hud = BPE.HUD
    if not hud.warningActive then return end

    local scrW, scrH = ScrW(), ScrH()
    local col = GetCatColor(hud.warningCat)

    -- Заголовок категории
    local catText = ""
    if hud.warningCat == "easy" then catText = "🟢 ЛЁГКИЙ ЭВЕНТ"
    elseif hud.warningCat == "medium" then catText = "🟡 СРЕДНИЙ ЭВЕНТ"
    elseif hud.warningCat == "hard" then catText = "🔴 СУПЕР ХАРД ЭВЕНТ"
    end

    draw.SimpleText(catText, "DermaLarge", scrW / 2, scrH / 2 - 40,
        col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    draw.SimpleText(hud.warningName, "DermaDefaultBold", scrW / 2, scrH / 2 + 10,
        Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)