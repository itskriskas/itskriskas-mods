--[[
    Bug Problem Events
    menu.lua — стартовое DFrame-меню
]]

if SERVER then return end -- только клиент

BPE = BPE or {}
BPE.Menu = {}

-- ============================================================
-- Открыть меню настроек
-- ============================================================
function BPE.Menu.Open()
    if IsValid(BPE.Menu.Frame) then
        BPE.Menu.Frame:Remove()
    end

    local frame = vgui.Create("DFrame")
    BPE.Menu.Frame = frame
    frame:SetSize(420, 480)
    frame:Center()
    frame:SetTitle("🐛 BUG PROBLEM EVENTS")
    frame:SetDraggable(false)
    frame:ShowCloseButton(false)
    frame:MakePopup()

    -- ============================================================
    -- Режим игры
    -- ============================================================
    local modeLabel = vgui.Create("DLabel", frame)
    modeLabel:SetPos(20, 45)
    modeLabel:SetSize(380, 20)
    modeLabel:SetText("Режим игры:")
    modeLabel:SetFont("DermaDefaultBold")

    local modeCombo = vgui.Create("DComboBox", frame)
    modeCombo:SetPos(20, 70)
    modeCombo:SetSize(380, 30)
    modeCombo:SetValue("Одиночный (1 игрок)")
    modeCombo:AddChoice("Одиночный (1 игрок)", 1)
    modeCombo:AddChoice("Мультиплеер (2+)", 2)
    modeCombo.OnSelect = function(_, _, _, data)
        BPE.Config.mode = data
    end

    -- ============================================================
    -- Интервал
    -- ============================================================
    local intervalLabel = vgui.Create("DLabel", frame)
    intervalLabel:SetPos(20, 115)
    intervalLabel:SetSize(380, 20)
    intervalLabel:SetText("Интервал между эвентами (сек):")
    intervalLabel:SetFont("DermaDefaultBold")

    local intervalEntry = vgui.Create("DTextEntry", frame)
    intervalEntry:SetPos(20, 140)
    intervalEntry:SetSize(380, 30)
    intervalEntry:SetValue(tostring(BPE.Config.interval))
    intervalEntry:SetNumeric(true)
    intervalEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val and val > 5 then
            BPE.Config.interval = val
        end
    end

    -- ============================================================
    -- Шансы
    -- ============================================================
    local chanceLabel = vgui.Create("DLabel", frame)
    chanceLabel:SetPos(20, 185)
    chanceLabel:SetSize(380, 20)
    chanceLabel:SetText("Шансы категорий (%):")
    chanceLabel:SetFont("DermaDefaultBold")

    -- Easy
    local easyLabel = vgui.Create("DLabel", frame)
    easyLabel:SetPos(20, 215)
    easyLabel:SetSize(100, 25)
    easyLabel:SetText("🟢 Лёгкий:")
    easyLabel:SetTextColor(BPE.Config.colors.easy)

    local easyEntry = vgui.Create("DTextEntry", frame)
    easyEntry:SetPos(130, 210)
    easyEntry:SetSize(80, 28)
    easyEntry:SetValue(tostring(BPE.Config.chances.easy))
    easyEntry:SetNumeric(true)
    easyEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val then BPE.Config.chances.easy = val end
    end

    -- Medium
    local medLabel = vgui.Create("DLabel", frame)
    medLabel:SetPos(20, 250)
    medLabel:SetSize(100, 25)
    medLabel:SetText("🟡 Средний:")
    medLabel:SetTextColor(BPE.Config.colors.medium)

    local medEntry = vgui.Create("DTextEntry", frame)
    medEntry:SetPos(130, 245)
    medEntry:SetSize(80, 28)
    medEntry:SetValue(tostring(BPE.Config.chances.medium))
    medEntry:SetNumeric(true)
    medEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val then BPE.Config.chances.medium = val end
    end

    -- Hard
    local hardLabel = vgui.Create("DLabel", frame)
    hardLabel:SetPos(20, 285)
    hardLabel:SetSize(100, 25)
    hardLabel:SetText("🔴 Супер хард:")
    hardLabel:SetTextColor(BPE.Config.colors.hard)

    local hardEntry = vgui.Create("DTextEntry", frame)
    hardEntry:SetPos(130, 280)
    hardEntry:SetSize(80, 28)
    hardEntry:SetValue(tostring(BPE.Config.chances.hard))
    hardEntry:SetNumeric(true)
    hardEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val then BPE.Config.chances.hard = val end
    end

    -- Сумма шансов
    local sumLabel = vgui.Create("DLabel", frame)
    sumLabel:SetPos(230, 250)
    sumLabel:SetSize(160, 60)
    sumLabel:SetText("Сумма: 100%")
    sumLabel:SetFont("DermaDefaultBold")

    -- Обновление суммы
    timer.Create("BPE_SumUpdate", 0.3, 0, function()
        if not IsValid(sumLabel) then timer.Remove("BPE_SumUpdate") return end
        local sum = BPE.Config.chances.easy + BPE.Config.chances.medium + BPE.Config.chances.hard
        sumLabel:SetText("Сумма: " .. sum .. "%")
        if sum == 100 then
            sumLabel:SetTextColor(Color(80, 255, 120))
        else
            sumLabel:SetTextColor(Color(255, 80, 80))
        end
    end)

    -- ============================================================
    -- Кнопки
    -- ============================================================
    local startBtn = vgui.Create("DButton", frame)
    startBtn:SetPos(20, 340)
    startBtn:SetSize(380, 45)
    startBtn:SetText("▶ СТАРТ")
    startBtn:SetFont("DermaDefaultBold")
    startBtn.DoClick = function()
        -- Проверка суммы шансов
        local sum = BPE.Config.chances.easy + BPE.Config.chances.medium + BPE.Config.chances.hard
        if sum ~= 100 then
            Derma_Message("Сумма шансов должна быть 100%! Сейчас: " .. sum .. "%", "Ошибка", "OK")
            return
        end

        -- Отправляем настройки на сервер
        net.Start("BPE_StartFromMenu")
            net.WriteUInt(BPE.Config.mode, 4)
            net.WriteUInt(BPE.Config.interval, 16)
            net.WriteUInt(BPE.Config.chances.easy, 8)
            net.WriteUInt(BPE.Config.chances.medium, 8)
            net.WriteUInt(BPE.Config.chances.hard, 8)
        net.SendToServer()

        frame:Remove()
    end

    local resetBtn = vgui.Create("DButton", frame)
    resetBtn:SetPos(20, 395)
    resetBtn:SetSize(380, 35)
    resetBtn:SetText("↺ СБРОС")
    resetBtn.DoClick = function()
        BPE.Config.mode = 1
        BPE.Config.interval = 30
        BPE.Config.chances.easy = 60
        BPE.Config.chances.medium = 30
        BPE.Config.chances.hard = 10

        -- Обновляем UI
        modeCombo:SetValue("Одиночный (1 игрок)")
        intervalEntry:SetValue("30")
        easyEntry:SetValue("60")
        medEntry:SetValue("30")
        hardEntry:SetValue("10")
    end
end

-- ============================================================
-- Приём с сервера — открыть меню
-- ============================================================
net.Receive("BPE_OpenMenu", function()
    BPE.Menu.Open()
end)

-- ============================================================
-- Консольная команда bpe_menu
-- ============================================================
concommand.Add("bpe_menu", function()
    BPE.Menu.Open()
end)