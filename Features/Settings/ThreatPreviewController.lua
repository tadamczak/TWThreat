local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.PreviewController = {}
local Module = TWT.Features.PreviewController

function Module.TestBars(show)

    if UnitAffectingCombat('player') then
        return false
    end

    if show then
        if UnitAffectingCombat('target') then return false end
        TWT.previewActive = true
        TWT.Services.ThreatPreviewService.Apply(TWT)

        TWT.targetChanged()

        TWT.targetName = "Patchwerk TEST"

        TWT.updateUI('testBars')
    else
        if TWT.previewActive then
            TWT.previewActive = false
            TWT.combatEnd()
        end
    end
end
