local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.VisibilityController = Module
local dependencies
function Module.Bind(value) dependencies = value end
function Module.ApplyVisibility(deferRender)
    local config = dependencies.settings.Get()
    if not config then return end
    local inCombat = dependencies.client.UnitAffectingCombat('player')
    local grouped = dependencies.client.GetNumRaidMembers() > 0 or dependencies.client.GetNumPartyMembers() > 0
    local preview = dependencies.settingsScreen.IsVisible() and not inCombat
    local hidden = not preview and ((config.hideOOC and not inCombat) or (config.hideOutOfGroup and not grouped))
    local visible = preview or config.visible or (config.showInCombat and inCombat and not dependencies.state.autoShowSuppressed)
    local mainVisible = visible and not hidden
    local mainShown = mainVisible and not dependencies.screen.IsMainVisible()
    dependencies.screen.SetMainVisible(mainVisible)
    local count = 0
    for _ in next, dependencies.getThreat().GetState().tankModeThreats do count=count+1 end
    local tankVisible = config.tankMode and count>1 and not hidden
    local tankShown = tankVisible and not dependencies.screen.IsTankVisible()
    dependencies.screen.SetTankVisible(tankVisible)
    if not deferRender and (mainShown or tankShown) then dependencies.renderWindows(true) end
    return mainShown, tankShown
end
