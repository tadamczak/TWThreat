local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.PreviewController = Module
local dependencies
function Module.Bind(value) dependencies = value end
function Module.TestBars(show)
    if dependencies.client.UnitAffectingCombat('player') then return false end
    if show then
        if dependencies.client.UnitAffectingCombat('target') then return false end
        dependencies.state.previewActive = true
        dependencies.applyPreview(dependencies.threat.GetState())
        dependencies.target.Refresh()
        dependencies.state.targetName = 'Patchwerk TEST'
        dependencies.presentation.UpdateUI('testBars')
    elseif dependencies.state.previewActive then
        dependencies.state.previewActive = false
        dependencies.lifecycle.CombatEnd()
    end
end
