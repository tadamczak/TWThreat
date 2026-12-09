local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.PreviewController = Module
local dependencies
function Module.Bind(value) dependencies = value end
function Module.Release()
    if not dependencies.state.previewActive then return false end
    dependencies.state.previewActive = false
    dependencies.target.Refresh()
    return true
end
function Module.TestBars(show)
    if dependencies.client.UnitAffectingCombat('player') then return false end
    if show then
        if dependencies.client.UnitAffectingCombat('target') then return false end
        dependencies.state.previewActive = true
        dependencies.applyPreview(dependencies.sample.GetState())
        dependencies.target.Refresh()
        dependencies.presentation.UpdateUI('testBars')
    elseif dependencies.state.previewActive then
        Module.Release()
        dependencies.presentation.UpdateUI('endPreview')
    end
end
