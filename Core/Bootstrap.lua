local _G = _G or getfenv()
local TWT = {}
_G.TWT = TWT
TWT.Core = {}
TWT.Services = {}
TWT.Features = {}
TWT.Adapters = {}
TWT.hasSuperwow = SUPERWOW_VERSION or SetAutoloot
local __lower = string.lower

TWT.addonVer = GetAddOnMetadata('TWThreat', 'Version')

TWT.threatApi = 'TWTv4=';
TWT.tankModeApi = 'TMTv1=';
TWT.UDTS = 'TWT_UDTSv4';

TWT.showedUpdateNotification = false
TWT.addonName = '|cffabd473TW|cff11cc11 |cffcdfe00Threatmeter'

TWT.prefix = 'TWT'
TWT.channel = 'RAID'

TWT.name = UnitName('player')
local _, cl = UnitClass('player')
TWT.class = __lower(cl)

TWT.lastAggroWarningSoundTime = 0
TWT.lastAggroWarningGlowTime = 0

TWT.AGRO = '-Pull Aggro at-'
TWT.threatsFrames = {}
TWT.barCache = {}
TWT.cachedSort = nil
TWT.lastAppliedFont = nil

TWT.threats = {}

TWT.targetName = ''
TWT.relayTo = {}
TWT.shouldRelay = false
TWT.inCombat = false
TWT.healerMasterTarget = ''

TWT.updateSpeed = 0.5

TWT.targetFrameVisible = false
TWT.PFUItargetFrameVisible = false

TWT.nameLimit = 30
TWT.windowStartWidth = 300
TWT.windowWidth = 300
TWT.minBars = 5
TWT.maxBars = 11

TWT.roles = {}
TWT.spec = {}
TWT.units = {}

TWT.tankModeThreats = {}

TWT.custom = {
    ['The Prophet Skeram'] = 0
}

TWT.withAddon = 0
TWT.addonStatus = {}

TWT.classes = {}
TWT.history = {}
TWT.tankName = ''
TWT.hooks = {}
