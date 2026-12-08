local _G = _G or getfenv()
local TWT = _G.TWT

-- Keep the existing Lua/XML entry points while each provider owns its implementation.
TWT.initAppearance = TWT.Core.Settings.InitializeAppearance
TWT.applyTitleAppearance = TWT.Skins.ApplyTitleAppearance
TWT.applyBarAppearance = TWT.Skins.ApplyBarAppearance
TWT.applyAppearance = TWT.Skins.ApplyAppearance
TWT.refreshAppearanceControls = TWT.Features.AppearanceScreen.RefreshAppearanceControls
TWT.buildAppearanceSettings = TWT.Features.AppearanceScreen.BuildAppearanceSettings
TWT.applyVisibility = TWT.Features.VisibilityController.ApplyVisibility
TWT.titleHeight = TWT.Features.ThreatScreen.TitleHeight
TWT.tankTitleHeight = TWT.Features.ThreatScreen.TankTitleHeight
TWT.headerHeight = TWT.Features.ThreatScreen.HeaderHeight
TWT.applyWindowDimensions = TWT.Features.ThreatScreen.ApplyWindowDimensions
TWT.layoutLabels = TWT.Features.ThreatScreen.LayoutLabels
TWT.setWindowSize = TWT.Features.ThreatScreen.SetWindowSize
TWT.hideThreatFrames = TWT.Features.ThreatScreen.HideThreatFrames
TWT.updateUI = TWT.Features.ThreatScreen.UpdateUI
TWT.setColumnLabels = TWT.Features.ThreatScreen.SetColumnLabels
TWT.setMinMaxResize = TWT.Features.ThreatScreen.SetMinMaxResize
TWT.setBarLabels = TWT.Features.ThreatScreen.SetBarLabels
TWT.unitNameForTitle = TWT.Features.ThreatScreen.UnitNameForTitle
TWT.targetRaidIcon = TWT.Features.ThreatScreen.TargetRaidIcon
TWT.updateTitleBarText = TWT.Features.ThreatScreen.UpdateTitleBarText
TWT.updateWithAddon = TWT.Features.ThreatScreen.UpdateWithAddon
TWT.checkTargetFrames = TWT.Features.IndicatorsScreen.CheckTargetFrames
TWT.updateTargetFrameThreatIndicators = TWT.Features.IndicatorsScreen.UpdateTargetFrameThreatIndicators
TWT.updateSettingsTabs = TWT.Features.SettingsScreen.UpdateSettingsTabs
TWT.removeHealerMasterTarget = TWT.Features.SettingsScreen.RemoveHealerMasterTarget
TWT.testBars = TWT.Features.PreviewController.TestBars
TWT.getClass = TWT.Adapters.Client.GetClass
TWT.getClasses = TWT.Adapters.Client.GetClasses
TWT.checkRelay = TWT.Adapters.Client.CheckRelay
TWT.targetFromName = TWT.Adapters.Client.TargetFromName
TWT.send = TWT.Adapters.Client.Send
TWT.UnitDetailedThreatSituation = TWT.Adapters.Client.UnitDetailedThreatSituation
TWT.addInspectMenu = TWT.Adapters.Client.AddInspectMenu
TWT.hooksecurefunc = TWT.Adapters.Client.Hooksecurefunc
TWT.sendMyVersion = TWT.Adapters.Client.SendMyVersion
TWT.handleThreatPacket = TWT.Features.ThreatController.HandleThreatPacket
TWT.queryWho = TWT.Features.ThreatController.QueryWho
TWT.combatStart = TWT.Core.Lifecycle.CombatStart
TWT.combatEnd = TWT.Core.Lifecycle.CombatEnd
TWT.targetChanged = TWT.Core.Lifecycle.TargetChanged
TWT.init = TWT.Core.Lifecycle.Initialize

TWT.threatService = TWT.Services.ThreatService.Create(TWT, {
    time = time,
    getClass = TWT.getClass,
    playerClass = function() return string.lower(UnitClass("player")) end,
    targetName = function() return UnitName("target") end,
    targetIsPlayer = function() return UnitIsPlayer("target") end,
    send = TWT.send,
    debug = TWT.Diagnostics.Debug,
})
TWT.handleTankModePacket = TWT.threatService.ApplyTankModePacket
TWT.calcAGROPerc = TWT.threatService.CalculateAggro
TWT.calcTPS = TWT.threatService.CalculateTPS
TWT.sortThreats = TWT.threatService.SortThreats
TWT.iterCachedSort = TWT.threatService.IterateSorted
TWT.ohShitHereWeSortAgain = TWT.threatService.SortByPercent
TWT.formatNumber = TWT.threatService.FormatNumber
TWT.tableSize = TWT.threatService.Count
TWT.round = TWT.threatService.Round
TWT.pairsByKeys = TWT.threatService.PairsByKeys
TWT.wipe = TWT.threatService.Wipe
TWT.version = TWT.Services.VersionService.Parse
__explode = TWT.Services.ThreatService.Split

QueryWho_OnClick = TWT.Features.SettingsScreen.QueryWho_OnClick
TWTSettingsTab_OnClick = TWT.Features.SettingsScreen.TWTSettingsTab_OnClick
TWTHealerMasterTarget_OnClick = TWT.Features.SettingsScreen.TWTHealerMasterTarget_OnClick
TWTMainWindow_Resizing = TWT.Features.SettingsScreen.TWTMainWindow_Resizing
TWTMainMainWindow_Resized = TWT.Features.SettingsScreen.TWTMainMainWindow_Resized
FrameHeightSlider_OnValueChanged = TWT.Features.SettingsScreen.FrameHeightSlider_OnValueChanged
WindowScaleSlider_OnValueChanged = TWT.Features.SettingsScreen.WindowScaleSlider_OnValueChanged
CombatOpacitySlider_OnValueChanged = TWT.Features.SettingsScreen.CombatOpacitySlider_OnValueChanged
OOCombatSlider_OnValueChanged = TWT.Features.SettingsScreen.OOCombatSlider_OnValueChanged
AggroThresholdSlider_OnValueChanged = TWT.Features.SettingsScreen.AggroThresholdSlider_OnValueChanged
TWTChangeSetting_OnClick = TWT.Features.SettingsScreen.TWTChangeSetting_OnClick
TWTCloseButton_OnClick = TWT.Features.SettingsScreen.TWTCloseButton_OnClick
TWTTankModeWindowCloseButton_OnClick = TWT.Features.SettingsScreen.TWTTankModeWindowCloseButton_OnClick
TWTTankModeWindowChangeStick_OnClick = TWT.Features.SettingsScreen.TWTTankModeWindowChangeStick_OnClick
TWTSettingsToggle_OnClick = TWT.Features.SettingsScreen.TWTSettingsToggle_OnClick
TWTFontButton_OnClick = TWT.Features.SettingsScreen.TWTFontButton_OnClick
TWTFontSelect = TWT.Features.SettingsScreen.TWTFontSelect
TWTTargetButton_OnClick = TWT.Features.SettingsScreen.TWTTargetButton_OnClick

TWT.Core.Commands.Register()
TWT.Core.Lifecycle.Start()
TWT.Features.IndicatorsScreen.CreateAnimator()
TWT.Features.ThreatScreen.CreateAnimator()
