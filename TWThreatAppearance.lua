local _G = _G or getfenv()
local TWT = _G.TWT
local floor, min, max = math.floor, math.min, math.max

local textures = {
    smooth = { label = 'Smooth', path = 'Interface\\addons\\TWThreat\\images\\textures\\Smooth' },
    status = { label = 'Blizzard', path = 'Interface\\TargetingFrame\\UI-StatusBar' },
    dialog = { label = 'Dialog', path = 'Interface\\DialogFrame\\UI-DialogBox-Background' },
}
local colorDefaults = {
    background = { r = 1, g = 1, b = 1 },
    ownBar = { r = 1, g = 0.2, b = 0.2 },
    bar = { r = 0.45, g = 0.65, b = 0.85 },
    text = { r = 1, g = 1, b = 1 },
}
local controls, pages, pageButtons = {}, {}, {}
local built, syncingControls = false, false
local colorPickerOwner

local function numberInRange(value, fallback, low, high)
    value = tonumber(value)
    if not value or value ~= value then return fallback end
    return max(low, min(high, value))
end

function TWT.initAppearance()
    if type(TWT_CONFIG.appearance) ~= 'table' then TWT_CONFIG.appearance = {} end
    local appearance = TWT_CONFIG.appearance
    for key, fallback in pairs(colorDefaults) do
        if type(appearance[key]) ~= 'table' then appearance[key] = {} end
        local color = appearance[key]
        color.r = numberInRange(color.r, fallback.r, 0, 1)
        color.g = numberInRange(color.g, fallback.g, 0, 1)
        color.b = numberInRange(color.b, fallback.b, 0, 1)
    end
    local fallback = TWT.classColors[TWT.class] or colorDefaults.text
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

local function setTextAppearance(fontString, path, size, color)
    fontString:SetFont(path, size, 'OUTLINE')
    fontString:SetHeight(size + 4)
    fontString:SetTextColor(color.r, color.g, color.b)
end

function TWT.applyTitleAppearance()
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

function TWT.applyBarAppearance(index, data, name)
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

function TWT.refreshAppearanceControls()
    if not built then return end
    syncingControls = true
    local appearance = TWT_CONFIG.appearance
    for key, control in pairs(controls) do
        local value = appearance[key]
        if control.colorSwatch then
            control.colorSwatch:SetVertexColor(value.r, value.g, value.b)
        elseif control.choices then
            control:SetText(textures[value].label .. ' >')
        elseif control.isCheckbox then
            control:SetChecked(value)
        elseif control.isSlider then
            if key == 'windowWidth' then value = _G.TWTMain:GetWidth() end
            if key == 'windowHeight' then value = _G.TWTMain:GetHeight() end
            control:SetValue(value)
            local displayed = floor(value * control.displayMultiplier + 0.5)
            control.valueLabel:SetText(control.labelText .. ': ' .. displayed .. control.suffix)
        end
    end
    syncingControls = false
end

function TWT.applyAppearance()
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

local function refreshAppearance(resize)
    if resize then TWT.applyWindowDimensions() end
    TWT.updateUI('appearance')
    TWT.applyAppearance()
end

local function openColorPicker()
    local key = this.appearanceKey
    local color = TWT_CONFIG.appearance[key]
    local red, green, blue = color.r, color.g, color.b
    ColorPickerFrame:Hide()
    ColorPickerFrame.func, ColorPickerFrame.cancelFunc = nil, nil
    ColorPickerFrame.hasOpacity = false
    ColorPickerFrame.opacityFunc = nil
    ColorPickerFrame.opacity = nil
    ColorPickerFrame.previousValues = { red, green, blue }
    ColorPickerFrame:SetColorRGB(red, green, blue)
    local changed = function()
        color.r, color.g, color.b = ColorPickerFrame:GetColorRGB()
        refreshAppearance()
    end
    local cancelled = function()
        color.r, color.g, color.b = red, green, blue
        refreshAppearance()
    end
    colorPickerOwner = { changed = changed, cancelled = cancelled }
    ColorPickerFrame.func, ColorPickerFrame.cancelFunc = changed, cancelled
    ColorPickerFrame:Show()
end

local function createLabel(parent, text, y)
    local label = parent:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall')
    label:SetPoint('TOPLEFT', parent, 'TOPLEFT', 14, -y)
    label:SetWidth(135)
    label:SetHeight(20)
    label:SetJustifyH('LEFT')
    label:SetText(text)
    return label
end

local function createColor(parent, key, label, y)
    createLabel(parent, label, y)
    local button = CreateFrame('Button', 'TWTAppearance' .. key, parent, 'UIPanelButtonTemplate')
    button:SetWidth(70)
    button:SetHeight(22)
    button:SetPoint('TOPRIGHT', parent, 'TOPRIGHT', -16, -y)
    button:SetText('')
    button.appearanceKey = key
    button.colorSwatch = button:CreateTexture(nil, 'ARTWORK')
    button.colorSwatch:SetTexture(textures.smooth.path)
    button.colorSwatch:SetPoint('TOPLEFT', button, 'TOPLEFT', 6, -5)
    button.colorSwatch:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', -6, 5)
    button:SetScript('OnClick', openColorPicker)
    controls[key] = button
end

local function createSlider(parent, key, label, y, low, high, step, multiplier, suffix)
    local slider = CreateFrame('Slider', 'TWTAppearance' .. key, parent, 'TWTSliderTemplate')
    slider:SetWidth(128)
    slider:SetPoint('TOPRIGHT', parent, 'TOPRIGHT', -14, -y - 2)
    slider:SetMinMaxValues(low, high)
    slider:SetValueStep(step)
    slider.valueLabel = createLabel(parent, label, y)
    slider.labelText, slider.displayMultiplier, slider.suffix = label, multiplier or 1, suffix or ''
    slider.appearanceKey, slider.isSlider = key, true
    slider:SetScript('OnValueChanged', function()
        if syncingControls then return end
        local key = this.appearanceKey
        local value = this:GetValue()
        if key ~= 'backgroundOpacity' then value = floor(value + 0.5) end
        if key == 'windowWidth' then
            TWT.setWindowSize(value, _G.TWTMain:GetHeight())
            return
        elseif key == 'windowHeight' then
            TWT.setWindowSize(_G.TWTMain:GetWidth(), value)
            return
        else
            TWT_CONFIG.appearance[key] = value
        end
        refreshAppearance(key == 'barFontSize' or key == 'headerFontSize')
    end)
    controls[key] = slider
end

local function createCheckbox(parent, key, label, y)
    local checkbox = CreateFrame('CheckButton', 'TWTAppearance' .. key, parent)
    checkbox:SetWidth(20)
    checkbox:SetHeight(20)
    checkbox:SetPoint('TOPLEFT', parent, 'TOPLEFT', 12, -y)
    checkbox:SetNormalTexture('Interface\\Buttons\\UI-CheckBox-Up')
    checkbox:SetPushedTexture('Interface\\Buttons\\UI-CheckBox-Down')
    checkbox:SetHighlightTexture('Interface\\Buttons\\UI-CheckBox-Highlight', 'ADD')
    checkbox:SetCheckedTexture('Interface\\Buttons\\UI-CheckBox-Check')
    local text = createLabel(parent, label, y)
    text:ClearAllPoints()
    text:SetPoint('LEFT', checkbox, 'RIGHT', 4, 0)
    text:SetWidth(240)
    checkbox.appearanceKey, checkbox.isCheckbox = key, true
    checkbox:SetScript('OnClick', function()
        TWT_CONFIG.appearance[this.appearanceKey] = this:GetChecked() and true or false
        refreshAppearance(this.appearanceKey == 'hideHeader')
    end)
    controls[key] = checkbox
end

local function createTextureChoice(parent, key, label, y, choices)
    createLabel(parent, label, y)
    local button = CreateFrame('Button', 'TWTAppearance' .. key, parent, 'UIPanelButtonTemplate')
    button:SetWidth(128)
    button:SetHeight(22)
    button:SetPoint('TOPRIGHT', parent, 'TOPRIGHT', -14, -y)
    button.appearanceKey, button.choices = key, choices
    button:SetScript('OnClick', function()
        local current, nextIndex = TWT_CONFIG.appearance[this.appearanceKey], 1
        for index, key in ipairs(this.choices) do
            if key == current then nextIndex = index + 1 end
        end
        if nextIndex > table.getn(this.choices) then nextIndex = 1 end
        TWT_CONFIG.appearance[this.appearanceKey] = this.choices[nextIndex]
        refreshAppearance()
    end)
    controls[key] = button
end

local function showPage(index)
    for number, page in ipairs(pages) do
        if number == index then
            page:Show()
            pageButtons[number]:Disable()
        else
            page:Hide()
            pageButtons[number]:Enable()
        end
    end
end

function TWT.buildAppearanceSettings()
    if built then return end
    local parent = _G.TWTMainSettingsTab4
    local titles = { 'Window', 'Bars & text' }
    for index = 1, 2 do
        local page = CreateFrame('Frame', 'TWTAppearancePage' .. index, parent)
        page:SetPoint('TOPLEFT', parent, 'TOPLEFT', 0, -38)
        page:SetPoint('BOTTOMRIGHT', parent, 'BOTTOMRIGHT', 0, 38)
        pages[index] = page
        local button = CreateFrame('Button', 'TWTAppearancePageButton' .. index, parent, 'UIPanelButtonTemplate')
        button:SetWidth(132)
        button:SetHeight(22)
        button:SetPoint('TOPLEFT', parent, 'TOPLEFT', 14 + (index - 1) * 140, -8)
        button:SetText(titles[index])
        button:SetID(index)
        button:SetScript('OnClick', function() showPage(this:GetID()) end)
        pageButtons[index] = button
    end
    local window, bars = pages[1], pages[2]
    createSlider(window, 'windowWidth', 'Width', 0, 190, 800, 1)
    createSlider(window, 'windowHeight', 'Height', 32, 80, 600, 1)
    createColor(window, 'background', 'Background color', 64)
    createSlider(window, 'backgroundOpacity', 'Background opacity', 96, 0, 1, 0.05, 100, '%')
    createTextureChoice(window, 'backgroundTexture', 'Background texture', 128, { 'dialog', 'smooth', 'status' })
    createColor(window, 'header', 'Header color', 160)
    createTextureChoice(window, 'headerTexture', 'Header texture', 192, { 'smooth', 'status' })
    createSlider(window, 'headerFontSize', 'Header font size', 224, 8, 24, 1)
    createCheckbox(window, 'hideHeader', 'Hide main header (/twt settings)', 256)
    createColor(bars, 'ownBar', 'Your bar color', 0)
    createColor(bars, 'bar', 'Other bars color', 32)
    createCheckbox(bars, 'classColors', 'Use class colors for other players', 64)
    createTextureChoice(bars, 'barTexture', 'Bar texture', 96, { 'smooth', 'status' })
    createColor(bars, 'text', 'Text color', 128)
    createSlider(bars, 'barFontSize', 'Bar font size', 160, 8, 20, 1)
    local note = createLabel(bars, 'The aggro bar keeps its warning colors.\nChoose the font on the Bars tab.', 205)
    note:SetWidth(270)
    note:SetHeight(40)
    note:SetTextColor(1, 1, 1)
    local reset = CreateFrame('Button', 'TWTAppearanceReset', parent, 'UIPanelButtonTemplate')
    reset:SetWidth(160)
    reset:SetHeight(22)
    reset:SetPoint('BOTTOM', parent, 'BOTTOM', 0, 12)
    reset:SetText('Reset appearance')
    reset:SetScript('OnEnter', function()
        GameTooltip:SetOwner(this, 'ANCHOR_RIGHT')
        GameTooltip:SetText('Reset colors, textures and font sizes.')
        GameTooltip:AddLine('Window size and tracking settings stay unchanged.', 1, 1, 1)
        GameTooltip:Show()
    end)
    reset:SetScript('OnLeave', function() GameTooltip:Hide() end)
    reset:SetScript('OnClick', function()
        -- Only dismiss our own picker; another addon may be using the shared frame.
        if colorPickerOwner and ColorPickerFrame.func == colorPickerOwner.changed then
            ColorPickerFrame:Hide()
            ColorPickerFrame.func, ColorPickerFrame.cancelFunc = nil, nil
            colorPickerOwner = nil
        end
        TWT_CONFIG.appearance = nil
        TWT.initAppearance()
        refreshAppearance(true)
    end)
    built = true
    TWT.refreshAppearanceControls()
    showPage(1)
end
