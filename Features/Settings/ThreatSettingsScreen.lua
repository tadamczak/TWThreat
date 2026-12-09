local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.SettingsScreen = {}
local Module = TWT.Features.SettingsScreen
local getSettings, actions, fonts, classColor
local syncingFrameHeight = false

function Module.Bind(dependencies)
    getSettings, actions = dependencies.getSettings, dependencies.actions
    fonts, classColor = dependencies.fonts, dependencies.classColor
end

function Module.IsVisible() return _G.TWTMainSettings:IsVisible() end
function Module.SetVisible(visible)
    if visible then _G.TWTMainSettings:Show() else _G.TWTMainSettings:Hide() end
end
function Module.GetAppearanceParent() return _G.TWTMainSettingsTab4 end
function Module.GetFrameHeight() return _G.TWTMainSettingsFrameHeightSlider:GetValue() end
function Module.SetFrameHeight(value)
    syncingFrameHeight = true
    _G.TWTMainSettingsFrameHeightSlider:SetValue(value)
    syncingFrameHeight = false
end
function Module.SetFrameLevels() return actions.SetFrameLevels() end
function Module.InitializeControls() return actions.InitializeControls() end

function Module.SetTankModeControls(enabled)
    local config = getSettings()
    if enabled then
        _G.TWTMainSettingsFullScreenGlow:SetChecked(config.fullScreenGlow)
        _G.TWTMainSettingsFullScreenGlow:Disable()
        _G.TWTMainSettingsAggroSound:SetChecked(config.fullScreenGlow)
        _G.TWTMainSettingsAggroSound:Disable()
    else
        _G.TWTMainSettingsFullScreenGlow:Enable()
        _G.TWTMainSettingsAggroSound:Enable()
    end
end

function Module.InitializeSliders()
    local config = getSettings()
    -- Layout is committed by the controller after the controls are initialized.
    Module.SetFrameHeight(config.barHeight)
    _G.TWTMainSettingsWindowScaleSlider:SetValue(config.windowScale)
    _G.TWTMainSettingsCombatAlphaSlider:SetValue(config.combatAlpha)
    _G.TWTMainSettingsOOCAlphaSlider:SetValue(config.oocAlpha)
    _G.TWTMainSettingsAggroThresholdSlider:SetValue(config.aggroThreshold)
end

local checkboxNames = {
    glow = 'TargetFrameGlow', glowPFUI = 'TargetFrameGlowPFUI',
    perc = 'PercNumbers', percPFUI = 'PercNumbersPFUI',
    percPFUItop = 'PercNumbersPFUItop', percPFUIbottom = 'PercNumbersPFUIbottom',
    showInCombat = 'ShowInCombat', hideOOC = 'HideOOC', hideOutOfGroup = 'HideOutOfGroup',
    fullScreenGlow = 'FullScreenGlow', aggroSound = 'AggroSound', tankMode = 'TankMode',
    colTPS = 'ColumnsTPS', colThreat = 'ColumnsThreat', colPerc = 'ColumnsPercent', labelRow = 'LabelRow',
}
local checkboxOrder = {'glow', 'glowPFUI', 'perc', 'percPFUI', 'percPFUItop', 'percPFUIbottom',
    'showInCombat', 'hideOOC', 'hideOutOfGroup', 'fullScreenGlow', 'aggroSound', 'tankMode',
    'colTPS', 'colThreat', 'colPerc', 'labelRow'}

function Module.SetChecked(key, value)
    _G['TWTMainSettings' .. checkboxNames[key]]:SetChecked(value)
end
function Module.SetFontLabel(font) _G.TWTMainSettingsFontButton:SetText(font) end
function Module.InitializeCheckboxes()
    local config = getSettings()
    Module.SetFontLabel(config.font)
    for _, key in ipairs(checkboxOrder) do Module.SetChecked(key, config[key]) end
end
function Module.InitializeColors()
    _G.TWTMainSettingsFontButtonNT:SetVertexColor(0.4, 0.4, 0.4)
    _G.TWTMainSettingsTitleBG:SetVertexColor(classColor.r, classColor.g, classColor.b)
end
function Module.InitializeFonts()
    for i, font in fonts do
        local frame = CreateFrame('Button', 'Font_' .. font, _G.TWTMainSettingsFontList, 'TWTFontFrameTemplate')
        frame:SetPoint('TOPLEFT', _G.TWTMainSettingsFontList, 'TOPLEFT', 0, 17 - i * 17)
        frame:SetID(i)
        _G['Font_' .. font .. 'Name']:SetFont('Interface\\addons\\TWThreat\\fonts\\' .. font .. '.ttf', 15)
        _G['Font_' .. font .. 'Name']:SetText(font)
        _G['Font_' .. font .. 'HT']:SetVertexColor(1, 1, 1, 0.5)
        frame:Show()
    end
end

function Module.UpdateSettingsTabs(tab)
    local color = classColor
    _G.TWTMainSettingsTabsUnderline:SetVertexColor(color.r, color.g, color.b)
    for i = 1, 4 do
        _G['TWTMainSettingsTab' .. i]:Hide()
        _G['TWTMainSettingsTab' .. i .. 'ButtonNT']:SetVertexColor(color.r, color.g, color.b, 0.4)
        _G['TWTMainSettingsTab' .. i .. 'ButtonHT']:SetVertexColor(color.r, color.g, color.b, 0.4)
        _G['TWTMainSettingsTab' .. i .. 'ButtonPT']:SetVertexColor(color.r, color.g, color.b, 0.4)
        _G['TWTMainSettingsTab' .. i .. 'ButtonText']:SetTextColor(0.4, 0.4, 0.4)
    end
    _G['TWTMainSettingsTab' .. tab .. 'ButtonNT']:SetVertexColor(color.r, color.g, color.b, 1)
    _G['TWTMainSettingsTab' .. tab .. 'ButtonText']:SetTextColor(1, 1, 1)
    _G['TWTMainSettingsTab' .. tab]:Show()
    if tab == 4 then actions.RefreshAppearanceControls() end
end

function Module.ResetHealerMasterTarget()
    _G.TWTMainSettingsHealerMasterTargetButton:SetText('From Target')
    _G.TWTMainSettingsHealerMasterTargetButtonNT:SetVertexColor(1, 1, 1, 1)
end
function Module.TWTFontButton_OnClick()
    if _G.TWTMainSettingsFontList:IsVisible() then _G.TWTMainSettingsFontList:Hide()
    else _G.TWTMainSettingsFontList:Show() end
end

-- XML callbacks read their own control and forward an intent to the controller.
function Module.FrameHeightSlider_OnValueChanged()
    if not syncingFrameHeight then return actions.SetFrameHeight(Module.GetFrameHeight()) end
end
function Module.WindowScaleSlider_OnValueChanged() return actions.SetWindowScale(_G.TWTMainSettingsWindowScaleSlider:GetValue()) end
function Module.CombatOpacitySlider_OnValueChanged() return actions.SetCombatAlpha(_G.TWTMainSettingsCombatAlphaSlider:GetValue()) end
function Module.OOCombatSlider_OnValueChanged() return actions.SetOOCAlpha(_G.TWTMainSettingsOOCAlphaSlider:GetValue()) end
function Module.AggroThresholdSlider_OnValueChanged() return actions.SetAggroThreshold(_G.TWTMainSettingsAggroThresholdSlider:GetValue()) end
function Module.QueryWho_OnClick() return actions.QueryWho_OnClick() end
function Module.TWTSettingsTab_OnClick(tab) return Module.UpdateSettingsTabs(tab) end
function Module.TWTHealerMasterTarget_OnClick() return actions.TWTHealerMasterTarget_OnClick() end
function Module.RemoveHealerMasterTarget() return actions.RemoveHealerMasterTarget() end
function Module.TWTMainWindow_Resizing() return actions.TWTMainWindow_Resizing() end
function Module.TWTMainMainWindow_Resized() return actions.TWTMainMainWindow_Resized() end
function Module.TWTChangeSetting_OnClick(checked, code) return actions.TWTChangeSetting_OnClick(checked, code) end
function Module.TWTCloseButton_OnClick() return actions.TWTCloseButton_OnClick() end
function Module.TWTTankModeWindowCloseButton_OnClick() return actions.TWTTankModeWindowCloseButton_OnClick() end
function Module.TWTTankModeWindowChangeStick_OnClick(to) return actions.TWTTankModeWindowChangeStick_OnClick(to) end
function Module.TWTSettingsToggle_OnClick() return actions.TWTSettingsToggle_OnClick() end
function Module.TWTFontSelect(id) return actions.TWTFontSelect(id) end
function Module.TWTTargetButton_OnClick(index) return actions.TWTTargetButton_OnClick(index) end
