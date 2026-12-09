local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Core.Settings = {}
local Module = TWT.Core.Settings

local floor, min, max = math.floor, math.min, math.max
local textures, colorDefaults, minBars, maxBars, classColor

function Module.Bind(dependencies)
    textures, colorDefaults = dependencies.textures, dependencies.colorDefaults
    minBars, maxBars = dependencies.minBars, dependencies.maxBars
    classColor = dependencies.classColor or colorDefaults.text
end

function Module.SetUnit(id, guid)
    TWT_CONFIG.units[id] = guid
end

local function numberInRange(value, fallback, low, high)
    value = tonumber(value)
    if not value or value ~= value then return fallback end
    return max(low, min(high, value))
end

function Module.Initialize(defaultWindowPoint)
    if not TWT_CONFIG then
        TWT_CONFIG = {
            visible = true,
            colTPS = true,
            colThreat = true,
            colPerc = true,
            labelRow = true,
            units = {}
        }
    end

    TWT_CONFIG.windowPoint = TWT_CONFIG.windowPoint or defaultWindowPoint
    TWT_CONFIG.windowScale = TWT_CONFIG.windowScale or 1
    TWT_CONFIG.glow = TWT_CONFIG.glow or false
    TWT_CONFIG.perc = TWT_CONFIG.perc or false
    TWT_CONFIG.glowPFUI = TWT_CONFIG.glowPFUI or false
    TWT_CONFIG.percPFUI = TWT_CONFIG.percPFUI or false
    TWT_CONFIG.percPFUItop = TWT_CONFIG.percPFUItop or false
    TWT_CONFIG.percPFUIbottom = TWT_CONFIG.percPFUIbottom or false
    TWT_CONFIG.showInCombat = TWT_CONFIG.showInCombat or false
    TWT_CONFIG.hideOOC = TWT_CONFIG.hideOOC or false
    TWT_CONFIG.hideOutOfGroup = TWT_CONFIG.hideOutOfGroup or false
    TWT_CONFIG.font = TWT_CONFIG.font or 'Roboto'
    TWT_CONFIG.barHeight = TWT_CONFIG.barHeight or 20
    -- Resolve the stored row count before deriving an implicit window height.
    TWT_CONFIG.visibleBars = max(1, min(maxBars, floor(TWT_CONFIG.visibleBars or minBars)))
    TWT_CONFIG.fullScreenGlow = TWT_CONFIG.fullScreenGlow or false
    TWT_CONFIG.aggroSound = TWT_CONFIG.aggroSound or false
    TWT_CONFIG.aggroThreshold = TWT_CONFIG.aggroThreshold or 85
    TWT_CONFIG.tankMode = TWT_CONFIG.tankMode or false
    TWT_CONFIG.tankModeStick = TWT_CONFIG.tankModeStick or 'Free' -- Top, Right, Left, Right, Free
    TWT_CONFIG.lock = TWT_CONFIG.lock or false
    TWT_CONFIG.visible = TWT_CONFIG.visible or false
    TWT_CONFIG.colTPS = TWT_CONFIG.colTPS or false
    TWT_CONFIG.colThreat = TWT_CONFIG.colThreat or false
    TWT_CONFIG.colPerc = TWT_CONFIG.colPerc or false
    TWT_CONFIG.labelRow = TWT_CONFIG.labelRow or false
    TWT_CONFIG.skeram = TWT_CONFIG.skeram or false

    TWT_CONFIG.combatAlpha = TWT_CONFIG.combatAlpha or 1
    TWT_CONFIG.oocAlpha = TWT_CONFIG.oocAlpha or 1

    TWT_CONFIG.debug = TWT_CONFIG.debug or false
    TWT_CONFIG.units = TWT_CONFIG.units or {}
    for _, key in {'windowWidth', 'windowHeight'} do
        if type(TWT_CONFIG[key]) ~= 'number' or TWT_CONFIG[key] ~= TWT_CONFIG[key] then
            TWT_CONFIG[key] = nil
        end
    end
end

function Module.InitializeAppearance()
    if type(TWT_CONFIG.appearance) ~= 'table' then TWT_CONFIG.appearance = {} end
    local appearance = TWT_CONFIG.appearance
    for key, fallback in pairs(colorDefaults) do
        if type(appearance[key]) ~= 'table' then appearance[key] = {} end
        local color = appearance[key]
        color.r = numberInRange(color.r, fallback.r, 0, 1)
        color.g = numberInRange(color.g, fallback.g, 0, 1)
        color.b = numberInRange(color.b, fallback.b, 0, 1)
    end
    local fallback = classColor
    if type(appearance.header) ~= 'table' then appearance.header = {} end
    appearance.header.r = numberInRange(appearance.header.r, fallback.r, 0, 1)
    appearance.header.g = numberInRange(appearance.header.g, fallback.g, 0, 1)
    appearance.header.b = numberInRange(appearance.header.b, fallback.b, 0, 1)
    appearance.backgroundOpacity = numberInRange(appearance.backgroundOpacity, 1, 0, 1)
    appearance.barFontSize = floor(numberInRange(appearance.barFontSize, 15, 8, 20) + 0.5)
    appearance.headerFontSize = floor(numberInRange(appearance.headerFontSize, 12, 8, 24) + 0.5)
    if type(appearance.classColors) ~= 'boolean' then appearance.classColors = true end
    if type(appearance.hideHeader) ~= 'boolean' then appearance.hideHeader = false end
    if not textures[appearance.backgroundTexture] then appearance.backgroundTexture = 'dialog' end
    if appearance.headerTexture ~= 'status' then appearance.headerTexture = 'smooth' end
    if appearance.barTexture ~= 'status' then appearance.barTexture = 'smooth' end
end

function Module.Get(key)
    if key then return TWT_CONFIG[key] end
    return TWT_CONFIG
end

function Module.Set(key, value)
    TWT_CONFIG[key] = value
    return value
end

-- Checkbox policies are separate from raw writes: legacy commands intentionally
-- do not apply the checkbox's coupled-option changes.
function Module.ApplyOptionPolicy(key)
    if key == 'tankMode' and TWT_CONFIG.tankMode then
        TWT_CONFIG.fullScreenGlow = false
        TWT_CONFIG.aggroSound = false
    elseif key == 'percPFUItop' then
        TWT_CONFIG.percPFUIbottom = false
    elseif key == 'percPFUIbottom' then
        TWT_CONFIG.percPFUItop = false
    end
end

function Module.SetOption(key, value)
    Module.Set(key, value)
    Module.ApplyOptionPolicy(key)
end

function Module.SetWindowSize(width, height)
    if type(width) == 'number' and width == width then
        TWT_CONFIG.windowWidth = max(190, min(800, width))
    end
    if type(height) == 'number' and height == height then
        TWT_CONFIG.windowHeight = max(80, min(600, height))
    end
end

function Module.SetWindowCenter(x, y)
    TWT_CONFIG.windowPoint[4], TWT_CONFIG.windowPoint[5] = x, y
end

function Module.SetLayout(barHeight, visibleBars)
    if barHeight ~= nil then TWT_CONFIG.barHeight = barHeight end
    if visibleBars ~= nil then TWT_CONFIG.visibleBars = visibleBars end
end

function Module.NormalizeLayout(fallbackWidth, headerHeight, requestedBarHeight)
    local config = TWT_CONFIG
    local minHeight = ((config.appearance and config.appearance.barFontSize) or 15) + 3
    local barHeight = max(requestedBarHeight or config.barHeight, minHeight)
    local width = max(190, min(800, config.windowWidth or fallbackWidth))
    local height = max(80, min(600, config.windowHeight or
            (barHeight * config.visibleBars + headerHeight)))
    local visibleBars = max(1, min(maxBars, floor((height - headerHeight) / barHeight)))
    Module.SetLayout(barHeight, visibleBars)
    return width, height, barHeight
end

function Module.SetAppearance(key, value)
    TWT_CONFIG.appearance[key] = value
end

function Module.SetAppearanceColor(key, red, green, blue)
    local color = TWT_CONFIG.appearance[key]
    color.r, color.g, color.b = red, green, blue
end

function Module.ResetAppearance()
    TWT_CONFIG.appearance = nil
    Module.InitializeAppearance()
end
