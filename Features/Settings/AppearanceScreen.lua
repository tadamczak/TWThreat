local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.AppearanceScreen = {}
local Module = TWT.Features.AppearanceScreen

local floor = math.floor
local textures = TWT.AppearanceConstants.Textures
local controls, pages, pageButtons = {}, {}, {}
local built, syncingControls = false, false
local colorPickerOwner






function Module.RefreshAppearanceControls()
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

function Module.BuildAppearanceSettings()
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
