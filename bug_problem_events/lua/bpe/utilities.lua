--[[
    Bug Problem Events
    utilities.lua — вкладка настроек в меню утилит + модификаторы
]]

if SERVER then return end -- только клиент

BPE = BPE or {}
BPE.Utilities = {}

-- ============================================================
-- Создание вкладки в утилитах
-- ============================================================
hook.Add("PopulateToolMenu", "BPE_UtilitiesMenu", function()
    spawnmenu.AddToolMenuOption(
        "Options",
        "Bug Problem Events",
        "bpe_settings",
        "Настройки",
        "",
        "",
        function(panel)
            BPE.Utilities.BuildPanel(panel)
        end
    )
end)

-- ============================================================
-- Построение панели настроек
-- ============================================================
function BPE.Utilities.BuildPanel(panel)
    panel:ClearControls()

    -- ============================================================
    -- Заголовок
    -- ============================================================
    local title = vgui.Create("DLabel")
    title:SetText("🐛 BUG PROBLEM EVENTS")
    title:SetFont("DermaLarge")
    title:SetTextColor(Color(255, 200, 80))
    title:SizeToContents()
    panel:AddItem(title)

    local desc = vgui.Create("DLabel")
    desc:SetText("Настройки эвентов, таймеров и шансов.")
    desc:SetTextColor(Color(180, 180, 180))
    desc:SizeToContents()
    panel:AddItem(desc)

    panel:Help(" ")

    -- ============================================================
    -- Режим игры
    -- ============================================================
    local modeCombo = vgui.Create("DComboBox")
    modeCombo:SetValue(BPE.Config.mode == 1 and "Одиночный (1 игрок)" or "Мультиплеер (2+)")
    modeCombo:AddChoice("Одиночный (1 игрок)", 1)
    modeCombo:AddChoice("Мультиплеер (2+)", 2)
    modeCombo.OnSelect = function(_, _, _, data)
        BPE.Config.mode = data
    end
    panel:AddItem(modeCombo)
    panel:Help("Режим игры (влияет на сложность и барьер)")

    panel:Help(" ")

    -- ============================================================
    -- Интервал
    -- ============================================================
    local intervalEntry = vgui.Create("DTextEntry")
    intervalEntry:SetValue(tostring(BPE.Config.interval))
    intervalEntry:SetNumeric(true)
    intervalEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val and val >= 5 then
            BPE.Config.interval = val
        end
    end
    panel:AddItem(intervalEntry)
    panel:Help("Интервал между эвентами (сек). Минимум 5.")

    panel:Help(" ")

    -- ============================================================
    -- Шансы категорий
    -- ============================================================
    local chanceHeader = vgui.Create("DLabel")
    chanceHeader:SetText("Шансы категорий (%):")
    chanceHeader:SetFont("DermaDefaultBold")
    chanceHeader:SizeToContents()
    panel:AddItem(chanceHeader)

    local easyEntry = vgui.Create("DTextEntry")
    easyEntry:SetValue(tostring(BPE.Config.chances.easy))
    easyEntry:SetNumeric(true)
    easyEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val then BPE.Config.chances.easy = val end
    end
    panel:AddItem(easyEntry)
    panel:Help("🟢 Лёгкие эвенты")

    local medEntry = vgui.Create("DTextEntry")
    medEntry:SetValue(tostring(BPE.Config.chances.medium))
    medEntry:SetNumeric(true)
    medEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val then BPE.Config.chances.medium = val end
    end
    panel:AddItem(medEntry)
    panel:Help("🟡 Средние эвенты")

    local hardEntry = vgui.Create("DTextEntry")
    hardEntry:SetValue(tostring(BPE.Config.chances.hard))
    hardEntry:SetNumeric(true)
    hardEntry.OnChange = function(self)
        local val = tonumber(self:GetValue())
        if val then BPE.Config.chances.hard = val end
    end
    panel:AddItem(hardEntry)
    panel:Help("🔴 Супер хард эвенты")

    -- Сумма шансов
    local sumLabel = vgui.Create("DLabel")
    sumLabel:SetFont("DermaDefaultBold")
    sumLabel:SetText("Сумма: 100%")
    sumLabel:SizeToContents()
    panel:AddItem(sumLabel)

    timer.Create("BPE_UtilSum", 0.5, 0, function()
        if not IsValid(sumLabel) then
            timer.Remove("BPE_UtilSum")
            return
        end
        local sum = BPE.Config.chances.easy + BPE.Config.chances.medium + BPE.Config.chances.hard
        sumLabel:SetText("Сумма: " .. sum .. "%")
        if sum == 100 then
            sumLabel:SetTextColor(Color(80, 255, 120))
        else
            sumLabel:SetTextColor(Color(255, 80, 80))
        end
        sumLabel:SizeToContents()
    end)

    panel:Help(" ")

    -- ============================================================
    -- МОДИФИКАТОРЫ
    -- ============================================================
    local modHeader = vgui.Create("DLabel")
    modHeader:SetText("🎛️ МОДИФИКАТОРЫ")
    modHeader:SetFont("DermaLarge")
    modHeader:SetTextColor(Color(255, 140, 60))
    modHeader:SizeToContents()
    panel:AddItem(modHeader)

    local modDesc = vgui.Create("DLabel")
    modDesc:SetText("Можно комбинировать. Приоритет: Только хард > Чистый рандом.")
    modDesc:SetTextColor(Color(180, 180, 180))
    modDesc:SizeToContents()
    panel:AddItem(modDesc)

    panel:Help(" ")

    -- Функция для создания чекбокса
    local function AddModCheckbox(key, labelText, helpText)
        local cb = vgui.Create("DCheckBoxLabel")
        cb:SetText(labelText)
        cb:SetValue(BPE.Mods[key] or false)
        cb:SizeToContents()
        cb.OnChange = function(self, val)
            BPE.Mods[key] = val
        end
        panel:AddItem(cb)
        if helpText then panel:Help(helpText) end
        return cb
    end

    AddModCheckbox("fastTimer", "⚡ x0.5 Таймер", "Интервал между эвентами ×0.5 (быстрее)")
    AddModCheckbox("x2Difficulty", "💥 x2 Сложность", "NPC ×2, длительность харда ×1.5")
    AddModCheckbox("onlyHard", "🎯 Только хард", "Только супер хард эвенты (игнорирует шансы)")
    AddModCheckbox("noBarrier", "🛡️ Без барьера", "После супер харда сразу отсчёт")
    AddModCheckbox("fastStart", "🚀 Быстрый старт", "Первый эвент через 5 сек")
    AddModCheckbox("eternalDark", "🌑 Вечная тьма", "Свет не возвращается после эвентов")
    AddModCheckbox("pureRandom", "🔄 Чистый рандом", "Все категории равны (33/33/34)")
    AddModCheckbox("pauseBetween", "⏸️ Пауза между", "После каждого эвента пауза 5 сек")

    panel:Help(" ")

    -- ============================================================
    -- Статус
    -- ============================================================
    local statusHeader = vgui.Create("DLabel")
    statusHeader:SetText("📊 Статус:")
    statusHeader:SetFont("DermaDefaultBold")
    statusHeader:SizeToContents()
    panel:AddItem(statusHeader)

    local statusLabel = vgui.Create("DLabel")
    statusLabel:SetFont("DermaDefault")
    statusLabel:SetText("...")
    statusLabel:SizeToContents()
    panel:AddItem(statusLabel)

    timer.Create("BPE_UtilStatus", 0.5, 0, function()
        if not IsValid(statusLabel) then
            timer.Remove("BPE_UtilStatus")
            return
        end
        local st = BPE.State
        local text = ""
        if not st.running then
            text = "⏸ Остановлено"
            statusLabel:SetTextColor(Color(180, 180, 180))
        elseif st.inBarrier then
            text = "🛡 Барьер / пауза"
            statusLabel:SetTextColor(Color(80, 255, 120))
        elseif st.currentEvent then
            text = "⚠ Активен: " .. st.currentEvent.name
            statusLabel:SetTextColor(BPE.Config.colors[st.currentEvent.category])
        else
            text = "▶ До эвента: " .. math.ceil(st.timeLeft) .. " сек"
            statusLabel:SetTextColor(Color(80, 200, 255))
        end
        statusLabel:SetText(text)
        statusLabel:SizeToContents()
    end)

    panel:Help(" ")

    -- ============================================================
    -- Кнопки
    -- ============================================================
    local applyBtn = vgui.Create("DButton")
    applyBtn:SetText("✅ ПРИМЕНИТЬ")
    applyBtn.DoClick = function()
        local sum = BPE.Config.chances.easy + BPE.Config.chances.medium + BPE.Config.chances.hard
        if sum ~= 100 then
            Derma_Message("Сумма шансов должна быть 100%! Сейчас: " .. sum .. "%", "Ошибка", "OK")
            return
        end

        -- Отправляем настройки
        net.Start("BPE_StartFromMenu")
            net.WriteUInt(BPE.Config.mode, 4)
            net.WriteUInt(BPE.Config.interval, 16)
            net.WriteUInt(BPE.Config.chances.easy, 8)
            net.WriteUInt(BPE.Config.chances.medium, 8)
            net.WriteUInt(BPE.Config.chances.hard, 8)
        net.SendToServer()

        -- Отправляем модификаторы
        net.Start("BPE_SyncMods")
            net.WriteBool(BPE.Mods.fastTimer)
            net.WriteBool(BPE.Mods.x2Difficulty)
            net.WriteBool(BPE.Mods.onlyHard)
            net.WriteBool(BPE.Mods.noBarrier)
            net.WriteBool(BPE.Mods.fastStart)
            net.WriteBool(BPE.Mods.eternalDark)
            net.WriteBool(BPE.Mods.pureRandom)
            net.WriteBool(BPE.Mods.pauseBetween)
        net.SendToServer()
    end
    panel:AddItem(applyBtn)

    local resetBtn = vgui.Create("DButton")
    resetBtn:SetText("↺ СБРОС")
    resetBtn.DoClick = function()
        BPE.Config.mode = 1
        BPE.Config.interval = 30
        BPE.Config.chances.easy = 60
        BPE.Config.chances.medium = 30
        BPE.Config.chances.hard = 10

        BPE.Mods.fastTimer = false
        BPE.Mods.x2Difficulty = false
        BPE.Mods.onlyHard = false
        BPE.Mods.noBarrier = false
        BPE.Mods.fastStart = false
        BPE.Mods.eternalDark = false
        BPE.Mods.pureRandom = false
        BPE.Mods.pauseBetween = false

        modeCombo:SetValue("Одиночный (1 игрок)")
        intervalEntry:SetValue("30")
        easyEntry:SetValue("60")
        medEntry:SetValue("30")
        hardEntry:SetValue("10")

        -- Обновить UI чекбоксы
        for _, pnl in ipairs(panel:GetChildren()) do
            if pnl.SetValue and pnl.SetText then
                local txt = pnl:GetText() or ""
                if txt:find("Таймер") or txt:find("Сложность") or txt:find("хард")
                   or txt:find("барьер") or txt:find("старт") or txt:find("тьма")
                   or txt:find("рандом") or txt:find("Пауза") then
                    pnl:SetValue(false)
                end
            end
        end
    end
    panel:AddItem(resetBtn)

    local stopBtn = vgui.Create("DButton")
    stopBtn:SetText("⏹ ОСТАНОВИТЬ ЦИКЛ")
    stopBtn.DoClick = function()
        RunConsoleCommand("bpe_stop")
    end
    panel:AddItem(stopBtn)
end