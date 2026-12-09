local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.SettingsController = {}
local Module = TWT.Features.SettingsController
local dependencies, settings, screen, appearance, main, indicators

function Module.Bind(options)
    dependencies = options
    settings, screen, appearance = options.settings, options.screen, options.appearance
    main, indicators = options.main, options.indicators
end

function Module.SetFrameLevels() main.SetFrameLevels() end

function Module.ApplyWindowDimensions(requestedBarHeight)
    local width, height, barHeight = settings.NormalizeLayout(main.GetWindowWidth(), main.HeaderHeight(), requestedBarHeight)
    screen.SetFrameHeight(barHeight)
    main.ApplyWindowDimensions(width, height)
end

function Module.SetColumnLabels()
    main.SetColumnLabels()
    Module.ApplyWindowDimensions()
end

function Module.InitializeControls()
    if settings.Get('tankMode') then screen.SetTankModeControls(true) end
    main.InitializePresentation()
    indicators.InitializePresentation()
    screen.InitializeSliders()
    screen.InitializeCheckboxes()
    main.SetColumnLabels()
    main.SetLabelsVisible()
    screen.InitializeColors()
    screen.InitializeFonts()
    main.UpdateTitleBarText()
    screen.UpdateSettingsTabs(1)
    indicators.CheckTargetFrames()
    Module.ApplyWindowDimensions(screen.GetFrameHeight())
    appearance.BuildAppearanceSettings()
    dependencies.applyAppearance()
    dependencies.applyVisibility()
    dependencies.print(dependencies.addonName .. ' |cffabd473v' .. dependencies.addonVersion .. '|cffffffff loaded.')
    return true
end

function Module.RefreshAppearanceControls() appearance.RefreshAppearanceControls() end

local function refreshAppearance(resize)
    if resize then Module.ApplyWindowDimensions() end
    dependencies.refresh('appearance')
    dependencies.applyAppearance()
end

function Module.SetWindowSize(width, height)
    settings.SetWindowSize(width, height)
    Module.ApplyWindowDimensions()
    dependencies.refresh('windowSize')
    appearance.RefreshAppearanceControls()
end

function Module.SetAppearance(key, value)
    if key == 'windowWidth' or key == 'windowHeight' then
        local width, height = main.GetWindowSize()
        if key == 'windowWidth' then width = value else height = value end
        Module.SetWindowSize(width, height)
        return
    end
    settings.SetAppearance(key, value)
    refreshAppearance(key == 'barFontSize' or key == 'headerFontSize' or key == 'hideHeader')
end

function Module.SetAppearanceColor(key, red, green, blue)
    settings.SetAppearanceColor(key, red, green, blue)
    refreshAppearance()
end

function Module.ResetAppearance()
    settings.ResetAppearance()
    refreshAppearance(true)
end

function Module.SetFrameHeight(value)
    Module.ApplyWindowDimensions(value)
    dependencies.refresh('FrameHeightSlider_OnValueChanged')
end

function Module.SetWindowScale(value)
    settings.Set('windowScale', value)
    main.SetScalePreservingPosition(value)
    if settings.Get('tankModeStick') ~= 'Free' then
        Module.TWTTankModeWindowChangeStick_OnClick(settings.Get('tankModeStick'))
    end
end

local function updateWindowAlpha()
    main.SetWindowAlpha(dependencies.isPlayerInCombat() and settings.Get('combatAlpha') or settings.Get('oocAlpha'))
end

function Module.SetCombatAlpha(value)
    settings.Set('combatAlpha', value)
    updateWindowAlpha()
end
function Module.SetOOCAlpha(value)
    settings.Set('oocAlpha', value)
    updateWindowAlpha()
end
function Module.SetAggroThreshold(value) settings.Set('aggroThreshold', value) end

function Module.TWTMainWindow_Resizing() main.BeginResize() end
function Module.TWTMainMainWindow_Resized()
    updateWindowAlpha()
    Module.SetWindowSize(main.GetWindowSize())
end

function Module.TWTChangeSetting_OnClick(checked, code)
    if code == 'lock' then
        checked = not settings.Get(code)
        main.SetLockTexture(checked)
    end
    settings.Set(code, checked)
    if code == 'showInCombat' then dependencies.setAutoShowSuppressed(false) end
    if code == 'hideOOC' or code == 'hideOutOfGroup' or code == 'showInCombat' then
        dependencies.applyVisibility()
        return
    end
    if code == 'tankMode' then
        if checked then
            -- Preserve preview before the historical coupled-option update.
            dependencies.preview(true)
            settings.ApplyOptionPolicy(code)
            indicators.PrepareGlowVisibility()
            screen.SetTankModeControls(true)
            main.SetStickControlsVisible(true)
            dependencies.applyVisibility()
        else
            screen.SetTankModeControls(false)
            dependencies.applyVisibility()
        end
    end
    if code == 'aggroSound' and checked and not dependencies.isPlayerInCombat() then
        dependencies.playWarningSound()
    end
    if code == 'fullScreenGlow' then
        if checked and not dependencies.isPlayerInCombat() then indicators.StartGlow() end
        indicators.PrepareGlowVisibility()
    end
    if code == 'percPFUItop' then
        settings.ApplyOptionPolicy(code)
        screen.SetChecked('percPFUIbottom', settings.Get('percPFUIbottom'))
    end
    if code == 'percPFUIbottom' then
        settings.ApplyOptionPolicy(code)
        screen.SetChecked('percPFUItop', settings.Get('percPFUItop'))
    end
    main.SetColumnLabels()
    main.SetLabelsVisible()
    Module.SetFrameHeight(screen.GetFrameHeight())
    dependencies.refresh('TWTChangeSetting_OnClick')
end

function Module.TWTCloseButton_OnClick()
    dependencies.print('Window closed. Type |cff69ccf0/twt show|cffffffff or |cff69ccf0/twtshow|cffffffff to restore it.')
    settings.Set('visible', false)
    dependencies.setAutoShowSuppressed(true)
    dependencies.applyVisibility()
end

function Module.TWTTankModeWindowCloseButton_OnClick()
    dependencies.print('Tank Mode disabled. Type |cff69ccf0/twt tankmode|cffffffff to enable it or go into settings.')
    Module.TWTChangeSetting_OnClick(false, 'tankMode')
    screen.SetChecked('tankMode', false)
end

function Module.TWTTankModeWindowChangeStick_OnClick(to)
    if to then settings.Set('tankModeStick', to) end
    main.ApplyTankStick(settings.Get('tankModeStick'))
end

function Module.TWTSettingsToggle_OnClick()
    if screen.IsVisible() == 1 then
        screen.SetVisible(false)
        dependencies.preview(false)
        main.SetStickControlsVisible(false)
    else
        screen.SetVisible(true)
        if settings.Get('tankMode') then
            Module.TWTTankModeWindowChangeStick_OnClick()
            main.SetStickControlsVisible(true)
        end
        dependencies.preview(true)
    end
    dependencies.applyVisibility()
    dependencies.applyAppearance()
end

function Module.TWTFontSelect(id)
    settings.Set('font', dependencies.fonts[id])
    screen.SetFontLabel(settings.Get('font'))
    dependencies.refresh('TWTFontSelect')
end

function Module.QueryWho_OnClick() return dependencies.queryWho() end
function Module.TWTHealerMasterTarget_OnClick() return dependencies.selectHealerMasterTarget() end
function Module.RemoveHealerMasterTarget() return dependencies.removeHealerMasterTarget() end
function Module.TWTTargetButton_OnClick(index) return dependencies.selectTankTarget(index) end
