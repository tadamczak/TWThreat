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
function Module.RenderWindows(instant)
    local d = dependencies
    local source = d.getThreat()
    local model = source.GetState()
    if d.screen.IsMainVisible() then
        d.screen.HideThreatFrames(true)
        if (d.state.inCombat == true or d.settingsScreen.IsVisible()) and d.getTargetName() ~= '' then
            if not model.cachedSort then source.SortThreats(model.threats) end
            d.screen.UpdateUI(instant)
        else
            d.screen.StopAnimation()
        end
    end
    if d.screen.IsTankVisible() then d.screen.UpdateTankMode() end
end
function Module.UpdateUI(reason)
    local d = dependencies
    local source = d.getThreat()
    local config, model = d.settings.Get(), source.GetState()
    d.screen.UpdateDiagnostics(d.diagnostics)
    d.diagnostics.uiUpdates = d.diagnostics.uiUpdates + 1
    local mainShown = d.visibility.ApplyVisibility(true)
    if d.state.inCombat ~= true and not d.settingsScreen.IsVisible() then
        Module.UpdateIndicators(-1)
        Module.RenderWindows(mainShown)
        return false
    end
    local targetName = d.getTargetName()
    if targetName == '' then Module.RenderWindows(mainShown); return false end
    local sorted = source.SortThreats(model.threats)
    -- Eligibility stays equivalent to the original row loop, independent of executing the renderer.
    local own = model.threats[model.name]
    if own then
        for index, entry in ipairs(sorted) do
            if index > config.visibleBars then break end
            if entry.name == model.name then
                d.warnings.Update(model.name, own)
                d.screen.UpdateTitleBarText(targetName .. ' (' .. d.format.Round(own.perc) .. '%)')
                Module.UpdateIndicators(own.perc)
                break
            end
        end
    end
    Module.RenderWindows(mainShown)
end
