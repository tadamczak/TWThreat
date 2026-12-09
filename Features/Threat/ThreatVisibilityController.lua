local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.VisibilityController = Module
local dependencies
function Module.Bind(value) dependencies = value end
function Module.ApplyVisibility()
    local config = dependencies.settings.Get()
    if not config then return end
    local inCombat = dependencies.client.UnitAffectingCombat('player')
    local grouped = dependencies.client.GetNumRaidMembers() > 0 or dependencies.client.GetNumPartyMembers() > 0
    local preview = dependencies.settingsScreen.IsVisible() and not inCombat
    local hidden = not preview and ((config.hideOOC and not inCombat) or (config.hideOutOfGroup and not grouped))
    local visible = preview or config.visible or (config.showInCombat and inCombat and not dependencies.state.autoShowSuppressed)
    dependencies.screen.SetMainVisible(visible and not hidden)
    local count = 0
    for _ in next, dependencies.threat.GetState().tankModeThreats do count=count+1 end
    dependencies.screen.SetTankVisible(config.tankMode and count>1 and not hidden)
end
