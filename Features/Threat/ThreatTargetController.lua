local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.TargetController = Module
local dependencies, runtime
function Module.Bind(value) dependencies, runtime = value, value.state end
function Module.Refresh()

    if runtime.previewActive and not dependencies.client.UnitAffectingCombat('player') and dependencies.settingsScreen.IsVisible() == 1 then
        return true
    end

    dependencies.indicators.CheckTargetFrames()

    runtime.channel = (dependencies.client.GetNumRaidMembers() > 0) and 'RAID' or 'PARTY'

    dependencies.indicators.SynchronizeScale()

    if runtime.healerMasterTarget ~= '' then
        return true
    end

    runtime.targetName = ''
    dependencies.presentation.UpdateIndicators(-1)

    if not dependencies.client.UnitExists('target') then
        return false
    end

    if dependencies.client.UnitIsDead('target') then
        return false
    end

    if dependencies.client.UnitIsPlayer('target') then
        return false
    end

    if dependencies.client.UnitClassification('target') ~= 'worldboss' and dependencies.client.UnitClassification('target') ~= 'elite' then
        return false
    end

    if dependencies.client.GetNumRaidMembers() == 0 and dependencies.client.GetNumPartyMembers() == 0 then
        return false
    end

    if not dependencies.client.UnitAffectingCombat('target') then
        return false
    end



    runtime.targetName = dependencies.screen.UnitNameForTitle(dependencies.client.UnitName('target'))

    dependencies.screen.UpdateTitleBarText(runtime.targetName)

    return true
end

function Module.RemoveHealerMasterTarget()
    dependencies.client.Send('TWT_HMT_REM:' .. runtime.healerMasterTarget)
    dependencies.diagnostics.Print('Healer Master Target cleared.')
    runtime.healerMasterTarget, runtime.targetName = '', ''
    dependencies.threat.ResetThreats()
    dependencies.settingsScreen.ResetHealerMasterTarget()
    dependencies.presentation.UpdateUI('removeHealerMasterTarget')
    return true
end
function Module.SelectHealerMasterTarget()
    local client = dependencies.client
    dependencies.roster.GetClasses()
    if not client.UnitExists('target') or not client.UnitIsPlayer('target') or client.UnitName('target') == dependencies.identity.name then
        if runtime.healerMasterTarget == '' then dependencies.diagnostics.Print('Please target a tank.')
        else Module.RemoveHealerMasterTarget() end
        return false
    end
    local name = client.UnitName('target')
    if name == runtime.healerMasterTarget then return Module.RemoveHealerMasterTarget() end
    client.Send('TWT_HMT:' .. name)
    dependencies.diagnostics.HealerTargetRequested(name, dependencies.roster.GetClass(name))
end
function Module.SelectTankTarget(index)
    if runtime.previewActive then
        dependencies.diagnostics.Print('Cannot target tankmode target.')
        return false
    end
    local record = dependencies.threat.GetState().tankModeThreats[tostring(index)]
    if record then
        local unit = dependencies.roster.GetState().units[index]
        if dependencies.identity.hasSuperwow and unit then dependencies.client.TargetUnit(unit)
        else dependencies.client.AssistByName(record.name) end
        return true
    end
    dependencies.diagnostics.Print('Cannot target tankmode target.')
    return false
end
