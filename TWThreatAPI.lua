local globals = _G or getfenv()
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
    parseVersion=TWT.Services.VersionService.Parse,targetRaidSymbolFromUnit=function(unit,index) return TWT.targetRaidSymbolFromUnit(unit,index) end})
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

-- A read-only presentation projection exposes no frames or command entry points.
local displayOwners = {threats=model,tankModeThreats=model,roles=model,tankName=model,name=model,class=model,cachedSort=model,
    targetName=tracking,addonStatus=rosterState,withAddon=rosterState}
local display = setmetatable({}, {__index=function(_,key)
    if key=='targetName' then return getPresentedTargetName() end
    local owner=displayOwners[key]
    if owner==model then owner=getPresentedThreat().GetState() end
    if owner then return owner[key] end
end,
    __newindex=function() error('Presentation cannot write the threat model') end})
local constants = {AGRO=protocol.AGRO,classColors=TWT.classColors,classCoords=TWT.classCoords,windowStartWidth=300,maxBars=11,
    addonName=identity.addonName,addonVer=identity.version}
local displayFormat = {Round=format.Round,FormatNumber=format.FormatNumber,ParseVersion=TWT.Services.VersionService.Parse}
local function applyAppearance() skins.ApplyAppearance(); appearance.RefreshAppearanceControls() end
main.Bind({settings={Get=settings.Get},state=display,constants=constants,format=displayFormat,skins=skins,
    client={GetClass=roster.GetClass,GetRaidCount=client.GetNumRaidMembers,GetTime=client.GetTime,TargetRaidIcon=client.TargetRaidIcon}})
skins.Bind({settings=settings,textures=TWT.AppearanceConstants.Textures,constants=constants,playerName=identity.name,mainScreen=main})
indicators.Bind({settings=settings,state=display,format={Round=format.Round,UnitNameForTitle=main.UnitNameForTitle},client=client})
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

-- Compatibility is confined to this outer facade; providers never call these aliases.
TWT.Runtime = {model=model,tracking=tracking,roster=rosterState,
    controllers={presentation=presentation,target=target,messages=messages,settings=actions,warnings=warnings},
    services={threat=threat,roster=roster}}
TWT.threatService = threat
local legacyOwners = {}
local presentedFields = {threats=true,tankModeThreats=true,roles=true,tankName=true,cachedSort=true}
local function expose(owner, keys) for _,key in keys do legacyOwners[key]=owner end end
expose(model,{'name','class','AGRO','threats','tankModeThreats','history','roles','tankName','cachedSort','shouldRelay','threatApi','tankModeApi'})
expose(tracking,{'targetName','healerMasterTarget','inCombat','channel','updateSpeed','previewActive','autoShowSuppressed','queue_hide','lastPacketTime','eventFrame'})
expose(rosterState,{'classes','relayTo','units','spec','addonStatus','withAddon'})
expose(main.GetViewState(),{'windowWidth','nameLimit','barCache','threatsFrames','lastAppliedFont','lastFontPath','barAnimator'})
expose(indicators.GetViewState(),{'targetFrameVisible','PFUItargetFrameVisible','glowFader'})
expose(warnings.GetState(),{'lastAggroWarningSoundTime','lastAggroWarningGlowTime'})
setmetatable(TWT,{__index=function(_,key)
    if key=='threatQuery' then return tracking.queryFrame end
    if key=='addonVer' then return identity.version end
    if key=='addonName' then return identity.addonName end
    if key=='hasSuperwow' then return identity.hasSuperwow end
    if key=='hooks' then return client.GetHooks() end
    if key=='showedUpdateNotification' then return messages.IsUpdateNotified() end
    if key=='targetName' then return getPresentedTargetName() end
    local owner=legacyOwners[key]; if presentedFields[key] then owner=getPresentedThreat().GetState() end
    if owner then return owner[key] end
    return protocol[key]
end,__newindex=function(t,key,value)
    local owner=legacyOwners[key]; if presentedFields[key] then owner=getPresentedThreat().GetState() end
    if owner then owner[key]=value else rawset(t,key,value) end
end})
TWT.saveWindowPoint = settings.SetWindowCenter
-- Keep the existing Lua/XML entry points while each provider owns its implementation.
TWT.initAppearance = TWT.Core.Settings.InitializeAppearance
TWT.applyTitleAppearance = TWT.Skins.ApplyTitleAppearance
TWT.applyBarAppearance = function(index,data,name) return skins.ApplyBarAppearance(main.GetBar(index),data,name,main.GetViewState().lastFontPath) end
TWT.applyAppearance = applyAppearance
TWT.refreshAppearanceControls = TWT.Features.AppearanceScreen.RefreshAppearanceControls
TWT.buildAppearanceSettings = TWT.Features.AppearanceScreen.BuildAppearanceSettings
TWT.applyVisibility = TWT.Features.VisibilityController.ApplyVisibility
TWT.titleHeight = TWT.Features.ThreatScreen.TitleHeight
TWT.tankTitleHeight = TWT.Features.ThreatScreen.TankTitleHeight
TWT.headerHeight = TWT.Features.ThreatScreen.HeaderHeight
TWT.applyWindowDimensions = actions.ApplyWindowDimensions
TWT.layoutLabels = TWT.Features.ThreatScreen.LayoutLabels
TWT.setWindowSize = actions.SetWindowSize
TWT.hideThreatFrames = TWT.Features.ThreatScreen.HideThreatFrames
TWT.updateUI = presentation.UpdateUI
TWT.setColumnLabels = actions.SetColumnLabels
TWT.setMinMaxResize = actions.ApplyWindowDimensions
TWT.setBarLabels = TWT.Features.ThreatScreen.SetBarLabels
TWT.unitNameForTitle = TWT.Features.ThreatScreen.UnitNameForTitle
TWT.targetRaidIcon = TWT.Features.ThreatScreen.TargetRaidIcon
TWT.updateTitleBarText = TWT.Features.ThreatScreen.UpdateTitleBarText
TWT.updateWithAddon = TWT.Features.ThreatScreen.UpdateWithAddon
TWT.checkTargetFrames = TWT.Features.IndicatorsScreen.CheckTargetFrames
TWT.updateTargetFrameThreatIndicators = presentation.UpdateIndicators
TWT.updateSettingsTabs = TWT.Features.SettingsScreen.UpdateSettingsTabs
TWT.removeHealerMasterTarget = TWT.Features.SettingsScreen.RemoveHealerMasterTarget
TWT.testBars = TWT.Features.PreviewController.TestBars
TWT.getClass = roster.GetClass
TWT.getClasses = roster.GetClasses
TWT.checkRelay = roster.CheckRelay
TWT.targetFromName = roster.TargetFromName
TWT.send = TWT.Adapters.Client.Send
TWT.UnitDetailedThreatSituation = TWT.Adapters.Client.UnitDetailedThreatSituation
TWT.addInspectMenu = TWT.Adapters.Client.AddInspectMenu
TWT.hooksecurefunc = TWT.Adapters.Client.Hooksecurefunc
TWT.sendMyVersion = TWT.Adapters.Client.SendMyVersion
TWT.handleThreatPacket = TWT.Features.MessageController.HandleThreatPacket
TWT.queryWho = TWT.Features.MessageController.QueryWho
TWT.combatStart = TWT.Core.Lifecycle.CombatStart
TWT.combatEnd = TWT.Core.Lifecycle.CombatEnd
TWT.targetChanged = target.Refresh
TWT.init = TWT.Core.Lifecycle.Initialize


TWT.handleTankModePacket = threat.ApplyTankModePacket
TWT.calcAGROPerc = function() return getPresentedThreat().CalculateAggro() end
TWT.calcTPS = function(name) return getPresentedThreat().CalculateTPS(name) end
TWT.sortThreats = function(rows) return getPresentedThreat().SortThreats(rows) end
TWT.iterCachedSort = function(rows) return getPresentedThreat().IterateSorted(rows) end
TWT.ohShitHereWeSortAgain = threat.SortByPercent
TWT.formatNumber = threat.FormatNumber
TWT.tableSize = threat.Count
TWT.round = threat.Round
TWT.pairsByKeys = threat.PairsByKeys
TWT.wipe = threat.Wipe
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
lifecycle.Start()
indicators.CreateAnimator()
main.CreateAnimator()
