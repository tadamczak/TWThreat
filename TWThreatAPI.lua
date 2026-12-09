local globals = _G or getfenv()
-- Keep the load-time registry private after publishing the explicit facade below.
local TWT = globals.TWT
local identity = TWT.Identity
local settings, client, diagnostics = TWT.Core.Settings, TWT.Adapters.Client, TWT.Diagnostics
local main, indicators = TWT.Features.ThreatScreen, TWT.Features.IndicatorsScreen
local settingsScreen, appearance, actions = TWT.Features.SettingsScreen, TWT.Features.AppearanceScreen, TWT.Features.SettingsController
local lifecycle, target, messages = TWT.Core.Lifecycle, TWT.Features.TargetController, TWT.Features.MessageController
local presentation, visibility, preview = TWT.Features.PresentationController, TWT.Features.VisibilityController, TWT.Features.PreviewController
local warnings, skins = TWT.Features.WarningsController, TWT.Skins
local format = TWT.Services.ThreatService
local protocol = {threatApi='TWTv4=',tankModeApi='TMTv1=',prefix='TWT',UDTS='TWT_UDTSv4',AGRO='-Pull Aggro at-'}
local tracking = {targetName='',healerMasterTarget='',inCombat=false,channel='RAID',updateSpeed=0.5}
local model = {name=identity.name,class=identity.class,AGRO=protocol.AGRO,threatApi=protocol.threatApi,tankModeApi=protocol.tankModeApi,
    threats={},tankModeThreats={},history={},roles={},tankName='',shouldRelay=false,relayTo={}}
settings.Bind({minBars=5,maxBars=11,classColor=TWT.classColors[identity.class],textures=TWT.AppearanceConstants.Textures,colorDefaults=TWT.AppearanceConstants.Colors})
diagnostics.Bind({settings=settings,color=TWT.classColors[identity.class].c,colors=TWT.classColors,version=identity.version})
client.Bind({prefix=protocol.prefix,queryPrefix=protocol.UDTS,tracking=tracking,settings=settings,version=identity.version,
    parseVersion=TWT.Services.VersionService.Parse})
local roster = TWT.Services.ThreatRosterService.Create(identity,{client=client,getChannel=function() return tracking.channel end,split=format.Split,debug=diagnostics.Debug,setUnit=settings.SetUnit})
local rosterState = roster.GetState()
local threat = format.Create(model,{time=client.Time,getClass=roster.GetClass,
    playerClass=function() return string.lower(client.UnitClass('player')) end,
    targetName=client.TargetName,targetIsPlayer=function() return client.UnitIsPlayer('target') end,send=client.Send,debug=diagnostics.Debug})
-- Preview has its own rows, roles and sort cache; packets always enter `threat`.
local sampleModel = {name=identity.name,class=identity.class,AGRO=protocol.AGRO,
    threats={},tankModeThreats={},history={},roles={},tankName='',targetName='Patchwerk TEST'}
local sample = format.Create(sampleModel,{time=client.Time,debug=diagnostics.Debug})
local function getPresentedThreat() if tracking.previewActive then return sample end; return threat end
local function getPresentedTargetName() if tracking.previewActive then return sampleModel.targetName end; return tracking.targetName end

local reader = TWT.Services.ThreatReadService.Create({getThreat=getPresentedThreat,getRoster=function() return rosterState end})
local constants = {AGRO=protocol.AGRO,classColors=TWT.classColors,classCoords=TWT.classCoords,windowStartWidth=300,maxBars=11,
    addonName=identity.addonName,addonVer=identity.version}
local displayFormat = {Round=format.Round,FormatNumber=format.FormatNumber,ParseVersion=TWT.Services.VersionService.Parse}
local function applyAppearance() skins.ApplyAppearance(); appearance.RefreshAppearanceControls() end
main.Bind({settings={Get=settings.Get},reader=reader,constants=constants,format=displayFormat,skins=skins,
    client={GetClass=roster.GetClass,GetRaidCount=client.GetNumRaidMembers,GetTime=client.GetTime}})
skins.Bind({settings=settings,textures=TWT.AppearanceConstants.Textures,constants=constants,playerName=identity.name,mainScreen=main})
indicators.Bind({settings=settings,reader=reader,format={Round=format.Round,UnitNameForTitle=main.UnitNameForTitle},client=client})
warnings.Bind({settings=settings,client=client,effects=indicators})
settingsScreen.Bind({getSettings=settings.Get,actions=actions,fonts=TWT.fonts,classColor=TWT.classColors[identity.class]})
appearance.Bind({textures=TWT.AppearanceConstants.Textures,getSettings=settings.Get,actions=actions,getWindowSize=main.GetWindowSize,getParent=settingsScreen.GetAppearanceParent})
actions.Bind({settings=settings,screen=settingsScreen,appearance=appearance,main=main,indicators=indicators,
    preview=preview.TestBars,refresh=presentation.UpdateUI,applyVisibility=visibility.ApplyVisibility,applyAppearance=applyAppearance,
    setAutoShowSuppressed=function(value) tracking.autoShowSuppressed=value end,isPlayerInCombat=function() return client.UnitAffectingCombat('player') end,
    print=diagnostics.Print,playWarningSound=indicators.PlayWarningSound,queryWho=messages.QueryWho,
    selectHealerMasterTarget=target.SelectHealerMasterTarget,removeHealerMasterTarget=target.RemoveHealerMasterTarget,selectTankTarget=target.SelectTankTarget,
    fonts=TWT.fonts,addonName=identity.addonName,addonVersion=identity.version})
visibility.Bind({settings=settings,client=client,settingsScreen=settingsScreen,state=tracking,getThreat=getPresentedThreat,screen=main,
    renderWindows=presentation.RenderWindows})
presentation.Bind({settings=settings,getThreat=getPresentedThreat,getTargetName=getPresentedTargetName,state=tracking,screen=main,settingsScreen=settingsScreen,indicators=indicators,
    warnings=warnings,visibility=visibility,client=client,format=format,diagnostics=diagnostics})
target.Bind({state=tracking,client=client,identity=identity,roster=roster,threat=threat,screen=main,settingsScreen=settingsScreen,
    indicators=indicators,presentation=presentation,diagnostics=diagnostics})
messages.Bind({state=tracking,client=client,identity=identity,protocol=protocol,roster=roster,threat=threat,screen=main,
    preview=preview,presentation=presentation,diagnostics=diagnostics,split=format.Split,parseVersion=TWT.Services.VersionService.Parse})
preview.Bind({state=tracking,client=client,sample=sample,applyPreview=TWT.Services.ThreatPreviewService.Apply,target=target,presentation=presentation})
lifecycle.Bind({state=tracking,client=client,roster=roster,threat=threat,screen=main,settings=settings,settingsScreen=settingsScreen,
    settingsController=actions,indicators=indicators,target=target,messages=messages,presentation=presentation,visibility=visibility,preview=preview,
    diagnostics=diagnostics,format=format,hasSuperwow=identity.hasSuperwow})
TWT.Core.Commands.Bind({settings=settings,state=tracking,diagnostics=diagnostics,screen=main,settingsController=actions,
    visibility=visibility,messages=messages,identity=identity})

-- Only owner-routed commands and scalar reads cross the public boundary.
-- Tables, frames, providers and the presentation sort buffer stay private.
local exports = {
    addonName=identity.addonName, addonVer=identity.version, name=identity.name, class=identity.class,
    hasSuperwow=identity.hasSuperwow and true or false,
    AGRO=protocol.AGRO, threatApi=protocol.threatApi, tankModeApi=protocol.tankModeApi,
    prefix=protocol.prefix, UDTS=protocol.UDTS,
}
exports.saveWindowPoint = settings.SetWindowCenter
exports.initAppearance = settings.InitializeAppearance
exports.applyTitleAppearance = skins.ApplyTitleAppearance
exports.applyBarAppearance = function(index,data,name) return skins.ApplyBarAppearance(main.GetBar(index),data,name,main.GetViewState().lastFontPath) end
exports.applyAppearance = applyAppearance
exports.refreshAppearanceControls = appearance.RefreshAppearanceControls
exports.buildAppearanceSettings = appearance.BuildAppearanceSettings
exports.applyVisibility = visibility.ApplyVisibility
exports.titleHeight = main.TitleHeight
exports.tankTitleHeight = main.TankTitleHeight
exports.headerHeight = main.HeaderHeight
exports.applyWindowDimensions = actions.ApplyWindowDimensions
exports.layoutLabels = main.LayoutLabels
exports.setWindowSize = actions.SetWindowSize
exports.hideThreatFrames = main.HideThreatFrames
exports.updateUI = presentation.UpdateUI
exports.setColumnLabels = actions.SetColumnLabels
exports.setMinMaxResize = actions.ApplyWindowDimensions
exports.setBarLabels = main.SetBarLabels
exports.unitNameForTitle = main.UnitNameForTitle
exports.updateTitleBarText = main.UpdateTitleBarText
exports.updateWithAddon = main.UpdateWithAddon
exports.checkTargetFrames = indicators.CheckTargetFrames
exports.updateTargetFrameThreatIndicators = presentation.UpdateIndicators
exports.updateSettingsTabs = settingsScreen.UpdateSettingsTabs
exports.removeHealerMasterTarget = settingsScreen.RemoveHealerMasterTarget
exports.testBars = preview.TestBars
exports.getClass = roster.GetClass
exports.getClasses = roster.GetClasses
exports.checkRelay = roster.CheckRelay
exports.targetFromName = roster.TargetFromName
exports.send = client.Send
exports.UnitDetailedThreatSituation = client.UnitDetailedThreatSituation
exports.addInspectMenu = client.AddInspectMenu
exports.hooksecurefunc = client.Hooksecurefunc
exports.sendMyVersion = client.SendMyVersion
exports.handleThreatPacket = messages.HandleThreatPacket
exports.queryWho = messages.QueryWho
exports.combatStart = lifecycle.CombatStart
exports.combatEnd = lifecycle.CombatEnd
exports.targetChanged = target.Refresh
exports.init = lifecycle.Initialize
exports.handleTankModePacket = threat.ApplyTankModePacket
exports.calcAGROPerc = function() return getPresentedThreat().CalculateAggro() end
exports.calcTPS = function(name) return getPresentedThreat().CalculateTPS(name) end
exports.ohShitHereWeSortAgain = threat.SortByPercent
exports.formatNumber = threat.FormatNumber
exports.tableSize = threat.Count
exports.round = threat.Round
exports.pairsByKeys = threat.PairsByKeys
exports.wipe = threat.Wipe
exports.version = TWT.Services.VersionService.Parse
exports.GetPlayerName = reader.GetPlayerName
exports.GetPlayerClass = reader.GetPlayerClass
exports.GetTankName = reader.GetTankName
exports.GetRole = reader.GetRole
exports.HasThreats = reader.HasThreats
exports.GetPeerCount = reader.GetPeerCount
exports.GetThreat = reader.GetThreat
exports.GetSortedEntry = reader.GetSortedEntry
exports.NextTankMode = reader.NextTankMode
exports.NextPeer = reader.NextPeer

local scalarGetters = {
    targetName=getPresentedTargetName,
    tankName=reader.GetTankName,
    inCombat=function() return tracking.inCombat end,
    healerMasterTarget=function() return tracking.healerMasterTarget end,
    channel=function() return tracking.channel end,
    updateSpeed=function() return tracking.updateSpeed end,
    previewActive=function() return tracking.previewActive end,
    withAddon=reader.GetPeerCount,
    shouldRelay=function() return model.shouldRelay end,
    showedUpdateNotification=messages.IsUpdateNotified,
}
globals.TWT = setmetatable({}, {
    __index=function(_,key)
        local getter = scalarGetters[key]
        if getter then return getter() end
        return exports[key]
    end,
    __newindex=function() error('TWThreat public API is read-only', 2) end,
    __metatable='TWThreat public API',
})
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
lifecycle.Start()
indicators.CreateAnimator()
main.CreateAnimator()
