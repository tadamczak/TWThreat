local _G = _G or getfenv()
local Module = {}
_G.TWT.Adapters.Client = Module
local dependencies, hooks = nil, {}
local __getn, __parsestring = table.getn, tostring
function Module.Bind(value) dependencies = value end
function Module.GetHooks() return hooks end
function Module.GetSpellTabInfo(index) return (SpellBook_GetTabInfo or GetSpellTabInfo)(index) end
function Module.TargetName() return UnitName('target') end
function Module.GetTargetClassification() return UnitClassification('target') end
function Module.TargetRaidIcon(iconIndex)
    for i=1,GetNumRaidMembers() do if dependencies.targetRaidSymbolFromUnit('raid' .. i,iconIndex) then return true end end
    for i=1,GetNumPartyMembers() do if dependencies.targetRaidSymbolFromUnit('party' .. i,iconIndex) then return true end end
    if dependencies.targetRaidSymbolFromUnit('player',iconIndex) then return true end
    return false
end
function Module.UnitName(unit) return UnitName(unit) end
function Module.UnitClass(unit) return UnitClass(unit) end
function Module.UnitExists(unit) return UnitExists(unit) end
function Module.UnitIsDead(unit) return UnitIsDead(unit) end
function Module.UnitIsPlayer(unit) return UnitIsPlayer(unit) end
function Module.UnitClassification(unit) return UnitClassification(unit) end
function Module.UnitAffectingCombat(unit) return UnitAffectingCombat(unit) end
function Module.GetRaidRosterInfo(index) return GetRaidRosterInfo(index) end
function Module.GetNumRaidMembers() return GetNumRaidMembers() end
function Module.GetNumPartyMembers() return GetNumPartyMembers() end
function Module.GetNumTalentTabs() return GetNumTalentTabs() end
function Module.GetNumTalents(tab) return GetNumTalents(tab) end
function Module.GetTalentInfo(tab, index) return GetTalentInfo(tab, index) end
function Module.TargetUnit(unit) return TargetUnit(unit) end
function Module.AssistByName(name) return AssistByName(name) end
function Module.GetTime() return GetTime() end
function Module.Time() return time() end

function Module.Send(msg)
    SendAddonMessage(dependencies.prefix, msg, dependencies.tracking.channel)
end

function Module.UnitDetailedThreatSituation(limit)
    SendAddonMessage(dependencies.queryPrefix .. (dependencies.settings.Get().tankMode and '_TM' or ''), "limit=" .. limit, dependencies.tracking.channel)
end

function Module.AddInspectMenu(to)
    local found = 0
    for i, j in UnitPopupMenus[to] do
        if j == "TRADE" then
            found = i
        end
    end
    if found ~= 0 then
        UnitPopupMenus[to][__getn(UnitPopupMenus[to]) + 1] = UnitPopupMenus[to][__getn(UnitPopupMenus[to])]
        for i = __getn(UnitPopupMenus[to]) - 1, found, -1 do
            UnitPopupMenus[to][i] = UnitPopupMenus[to][i - 1]
        end
    end
    UnitPopupMenus[to][found] = "INSPECT_TALENTS"
end

function Module.Hooksecurefunc(name, func, append)
    if not _G[name] then
        return
    end

    hooks[__parsestring(func)] = {}
    hooks[__parsestring(func)]["old"] = _G[name]
    hooks[__parsestring(func)]["new"] = func

    if append then
        hooks[__parsestring(func)]["function"] = function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
            hooks[__parsestring(func)]["old"](a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
            hooks[__parsestring(func)]["new"](a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
        end
    else
        hooks[__parsestring(func)]["function"] = function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
            hooks[__parsestring(func)]["new"](a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
            hooks[__parsestring(func)]["old"](a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
        end
    end

    _G[name] = hooks[__parsestring(func)]["function"]
end

function Module.SendMyVersion()
    local _, version = dependencies.parseVersion(dependencies.version)
    local message = 'TWTVersion:' .. assert(version, 'Invalid TWThreat version metadata')
    SendAddonMessage(dependencies.prefix, message, "PARTY")
    SendAddonMessage(dependencies.prefix, message, "GUILD")
    SendAddonMessage(dependencies.prefix, message, "RAID")
    SendAddonMessage(dependencies.prefix, message, "BATTLEGROUND")
end
