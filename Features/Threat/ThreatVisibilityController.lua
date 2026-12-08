local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.VisibilityController = {}
local Module = TWT.Features.VisibilityController

function Module.ApplyVisibility()
    if not TWT_CONFIG then return end
    local inCombat = UnitAffectingCombat('player')
    local grouped = GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0
    local preview = TWT.Features.ThreatScreen.IsSettingsVisible() and not inCombat
    local hidden = not preview and ((TWT_CONFIG.hideOOC and not inCombat)
            or (TWT_CONFIG.hideOutOfGroup and not grouped))
    local visible = preview or TWT_CONFIG.visible
            or (TWT_CONFIG.showInCombat and inCombat and not TWT.autoShowSuppressed)
    TWT.Features.ThreatScreen.SetMainVisible(visible and not hidden)
    local count = 0
    for _ in next, TWT.tankModeThreats do count = count + 1 end
    TWT.Features.ThreatScreen.SetTankVisible(TWT_CONFIG.tankMode and count > 1 and not hidden)
end
