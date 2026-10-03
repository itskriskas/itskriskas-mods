--[[
    Bug Problem Events
    config.lua — настройки по умолчанию
]]

BPE = BPE or {}

BPE.Config = {
    -- Режим игры: 1 = одиночный, 2 = мультиплеер (2+)
    mode = 1,

    -- Интервал между эвентами (в секундах)
    interval = 30,

    -- Предупреждение перед эвентом (сек)
    warningTime = 3,

    -- Барьер после супер харда (сек)
    barrierTime = 5,

    -- Шансы категорий (в сумме = 100)
    chances = {
        easy   = 60,
        medium = 30,
        hard   = 10,
    },

    -- Настройки под режимы
    modeSettings = {
        [1] = { -- одиночный
            npcMultiplier = 0.5,
            barrierTime   = 10,
            hardChanceMod = 0.5,
        },
        [2] = { -- мультиплеер
            npcMultiplier = 1.0,
            barrierTime   = 5,
            hardChanceMod = 1.0,
        },
    },

    -- Цвета категорий (RGB)
    colors = {
        easy   = Color(80, 220, 100),
        medium = Color(255, 160, 40),
        hard   = Color(255, 50, 50),
    },
}

-- ============================================================
-- Модификаторы (все по умолчанию выключены)
-- ============================================================
BPE.Mods = {
    fastTimer     = false,  -- x0.5 Таймер
    x2Difficulty  = false,  -- x2 Сложность
    onlyHard      = false,  -- Только хард
    noBarrier     = false,  -- Без барьера
    fastStart     = false,  -- Быстрый старт
    eternalDark   = false,  -- Вечная тьма
    pureRandom    = false,  -- Чистый рандом
    pauseBetween  = false,  -- Пауза между эвентами
}

-- Текущее состояние цикла (не трогать вручную)
BPE.State = {
    running      = false,
    modeSelected = false,
    currentEvent = nil,
    timeLeft     = 0,
    inBarrier    = false,
    lastCategory = nil,
}