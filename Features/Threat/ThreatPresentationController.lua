local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.PresentationController = Module
local dependencies
function Module.Bind(value) dependencies = value end
function Module.UpdateIndicators(percent)
    -- Preserve the old reset ordering without allowing one screen to call another.
    dependencies.indicators.PrepareGlowVisibility()
    if percent == -1 then dependencies.screen.UpdateTitleBarText() end
    return dependencies.indicators.UpdateTargetFrameThreatIndicators(percent)
end
function Module.UpdateUI(reason)
    local d = dependencies
    local config, model = d.settings.Get(), d.threat.GetState()
    d.screen.UpdateDiagnostics(d.diagnostics)
    d.diagnostics.uiUpdates = d.diagnostics.uiUpdates + 1
    d.visibility.ApplyVisibility()
    d.screen.StartAnimation()
    d.screen.HideThreatFrames()
    if d.state.inCombat ~= true and not d.settingsScreen.IsVisible() then
        Module.UpdateIndicators(-1)
        return false
    end
    if d.state.targetName == '' then return false end
    -- Keep the legacy settings presentation's tank identity without a view writing model state.
    if d.settingsScreen.IsVisible() and not d.client.UnitAffectingCombat('player') then d.threat.SetTankName('Tenk') end
    local sorted = d.threat.SortThreats(model.threats)
    -- Eligibility stays equivalent to the original row loop, independent of executing the renderer.
    local own = model.threats[model.name]
    if own then
        for index, entry in ipairs(sorted) do
            if index > config.visibleBars then break end
            if entry.name == model.name then
                d.warnings.Update(model.name, own)
                d.screen.UpdateTitleBarText(d.state.targetName .. ' (' .. d.format.Round(own.perc) .. '%)')
                Module.UpdateIndicators(own.perc)
                break
            end
        end
    end
    d.screen.UpdateUI(sorted)
    d.visibility.ApplyVisibility()
end
