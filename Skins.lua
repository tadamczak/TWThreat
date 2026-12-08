local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Skins = {}
local Module = TWT.Skins

local textures = TWT.AppearanceConstants.Textures

local function setTextAppearance(fontString, path, size, color)
    fontString:SetFont(path, size, 'OUTLINE')
    fontString:SetHeight(size + 4)
    fontString:SetTextColor(color.r, color.g, color.b)
end

function Module.ApplyTitleAppearance()
    local appearance = TWT_CONFIG.appearance
    if not appearance then return end
    if TWT.appearanceTitleFont ~= TWT_CONFIG.font or TWT.appearanceTitleSize ~= appearance.headerFontSize then
        local path = 'Interface\\addons\\TWThreat\\fonts\\' .. TWT_CONFIG.font .. '.ttf'
        setTextAppearance(_G.TWTMainTitle, path, appearance.headerFontSize, appearance.text)
        setTextAppearance(_G.TWTMainTankModeWindowTitle, path, appearance.headerFontSize, appearance.text)
        TWT.appearanceTitleFont, TWT.appearanceTitleSize = TWT_CONFIG.font, appearance.headerFontSize
    end
    local color = appearance.text
    _G.TWTMainTitle:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainTankModeWindowTitle:SetTextColor(color.r, color.g, color.b)
end

function Module.ApplyBarAppearance(index, data, name)
    local appearance, bar = TWT_CONFIG.appearance, TWT.barCache[index]
    local color = appearance.text
    local path = TWT.lastFontPath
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
    if name == TWT.AGRO then return end
    if name == TWT.name then
        color = appearance.ownBar
        bar.bg:SetVertexColor(color.r, color.g, color.b, 1)
    else
        color = appearance.classColors and TWT.classColors[data.class] or appearance.bar
        color = color or appearance.bar
        bar.bg:SetVertexColor(color.r, color.g, color.b, 0.9)
    end
end

function Module.ApplyAppearance()
    local appearance = TWT_CONFIG.appearance
    local background = appearance.background
    if TWT.appliedBackgroundTexture ~= appearance.backgroundTexture then
        local backdrop = { bgFile = textures[appearance.backgroundTexture].path, tile = false }
        _G.TWTMain:SetBackdrop(backdrop)
        _G.TWTMainTankModeWindow:SetBackdrop(backdrop)
        TWT.appliedBackgroundTexture = appearance.backgroundTexture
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
    _G.TWTMainTankModeWindowTitleBG:SetHeight(TWT.tankTitleHeight())
    local color = appearance.text
    _G.TWTMainNameLabel:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainTPSLabel:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainThreatLabel:SetTextColor(color.r, color.g, color.b)
    _G.TWTMainPercLabel:SetTextColor(color.r, color.g, color.b)
    TWT.applyTitleAppearance()
    TWT.refreshAppearanceControls()
end
