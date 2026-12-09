local _G = _G or getfenv()
local Module = {}
_G.TWT.Skins = Module
local settings, textures, constants, playerName, mainScreen
local cache = {}
function Module.Bind(dependencies)
    settings, textures, constants = dependencies.settings, dependencies.textures, dependencies.constants
    playerName, mainScreen = dependencies.playerName, dependencies.mainScreen
end
function Module.GetViewState() return cache end

local function setTextAppearance(fontString, path, size, color)
    fontString:SetFont(path, size, 'OUTLINE')
    fontString:SetHeight(size + 4)
    fontString:SetTextColor(color.r, color.g, color.b)
end

function Module.ApplyTitleAppearance()
    local config = settings.Get()
    local appearance = config.appearance
    if not appearance then return end
    if cache.appearanceTitleFont ~= config.font or cache.appearanceTitleSize ~= appearance.headerFontSize then
        local path = 'Interface\\addons\\TWThreat\\fonts\\' .. config.font .. '.ttf'
        setTextAppearance(_G.TWTMainTitle, path, appearance.headerFontSize, appearance.text)
        setTextAppearance(_G.TWTMainTankModeWindowTitle, path, appearance.headerFontSize, appearance.text)
        cache.appearanceTitleFont, cache.appearanceTitleSize = config.font, appearance.headerFontSize
    end
    local color = appearance.text
    _G.TWTMainTitle:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainTankModeWindowTitle:SetTextColor(color.r, color.g, color.b)
end

function Module.ApplyBarAppearance(bar, data, name, path)
    local config = settings.Get()
    local appearance = config.appearance
    local color = appearance.text
    if bar.appearanceFontPath ~= path or bar.appearanceFontSize ~= appearance.barFontSize then
        bar.nameFs:SetFont(path, appearance.barFontSize, 'OUTLINE')
        bar.tpsFs:SetFont(path, appearance.barFontSize, 'OUTLINE')
        bar.threatFs:SetFont(path, appearance.barFontSize, 'OUTLINE')
        bar.percFs:SetFont(path, appearance.barFontSize, 'OUTLINE')
        bar.nameFs:SetHeight(appearance.barFontSize + 4)
        bar.tpsFs:SetHeight(appearance.barFontSize + 4)
        bar.threatFs:SetHeight(appearance.barFontSize + 4)
        bar.percFs:SetHeight(appearance.barFontSize + 4)
        bar.appearanceFontPath, bar.appearanceFontSize = path, appearance.barFontSize
    end
    bar.nameFs:SetText(name)
    bar.nameFs:SetTextColor(color.r, color.g, color.b)
    bar.tpsFs:SetTextColor(color.r, color.g, color.b)
    bar.threatFs:SetTextColor(color.r, color.g, color.b)
    bar.percFs:SetTextColor(color.r, color.g, color.b)
    if bar.appearanceTexture ~= appearance.barTexture then
        bar.bg:SetTexture(textures[appearance.barTexture].path)
        if appearance.barTexture == 'smooth' then
            bar.bg:SetTexCoord(1, 0, 0.1, 1)
        else
            bar.bg:SetTexCoord(0, 1, 0, 1)
        end
        bar.appearanceTexture = appearance.barTexture
    end
    -- The aggro row retains its threat-dependent warning colors.
    if name == constants.AGRO then return end
    if name == playerName then
        color = appearance.ownBar
        bar.bg:SetVertexColor(color.r, color.g, color.b, 1)
    else
        color = appearance.classColors and constants.classColors[data.class] or appearance.bar
        color = color or appearance.bar
        bar.bg:SetVertexColor(color.r, color.g, color.b, 0.9)
    end
end

function Module.ApplyAppearance()
    local config = settings.Get()
    local appearance = config.appearance
    local background = appearance.background
    if cache.appliedBackgroundTexture ~= appearance.backgroundTexture then
        local backdrop = { bgFile = textures[appearance.backgroundTexture].path, tile = false }
        _G.TWTMain:SetBackdrop(backdrop)
        _G.TWTMainTankModeWindow:SetBackdrop(backdrop)
        cache.appliedBackgroundTexture = appearance.backgroundTexture
    end
    -- One background owns opacity; overlapping layers would darken translucent colors.
    _G.TWTMainBarsBG:Hide()
    _G.TWTMain:SetBackdropColor(background.r, background.g, background.b, appearance.backgroundOpacity)
    _G.TWTMainTankModeWindow:SetBackdropColor(background.r, background.g, background.b, appearance.backgroundOpacity)
    local header = appearance.header
    _G.TWTMainTitleBG:SetTexture(textures[appearance.headerTexture].path)
    _G.TWTMainTankModeWindowTitleBG:SetTexture(textures[appearance.headerTexture].path)
    _G.TWTMainTitleBG:SetVertexColor(header.r, header.g, header.b)
    _G.TWTMainTankModeWindowTitleBG:SetVertexColor(header.r, header.g, header.b)
    _G.TWTMainTankModeWindowTitleBG:SetHeight(mainScreen.TankTitleHeight())
    local color = appearance.text
    _G.TWTMainNameLabel:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainTPSLabel:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainThreatLabel:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainPercLabel:SetTextColor(color.r, color.g, color.b)
    Module.ApplyTitleAppearance()
end
