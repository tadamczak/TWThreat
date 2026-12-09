local globals = _G or getfenv()
local Module = {}
globals.TWT.Core.Lifecycle = Module
local dependencies, runtime, twtdebug, has_superwow
function Module.Bind(value)
    dependencies, runtime = value, value.state
    twtdebug, has_superwow = value.diagnostics.Debug, value.hasSuperwow
end
function Module.CombatStart(startforced)
    if runtime.inCombat == true and startforced ~= true then
        return
    end
    runtime.inCombat = true
    dependencies.presentation.UpdateIndicators(-1, '')
    dependencies.diagnostics.timeStart = dependencies.client.GetTime()
    dependencies.diagnostics.totalPackets = 0
    dependencies.diagnostics.totalData = 0

    dependencies.screen.HideThreatFrames(true)
    dependencies.threat.SetRelay(dependencies.roster.CheckRelay(), dependencies.roster.GetState().relayTo)

    dependencies.visibility.ApplyVisibility()
    if dependencies.client.GetNumRaidMembers() == 0 and dependencies.client.GetNumPartyMembers() == 0 then
        return false
    end

    local sendTex = dependencies.roster.GetRoleTexture()

    dependencies.client.Send('TWTRoleTexture:' .. sendTex)

    dependencies.roster.GetClasses()

    dependencies.presentation.UpdateUI('combatStart')

    runtime.queryFrame:Show()
    dependencies.screen.StartAnimation()

    dependencies.settingsController.TWTTankModeWindowChangeStick_OnClick()

    dependencies.screen.SetWindowAlpha(dependencies.settings.Get().combatAlpha)

    return true
end

function Module.CombatEnd()
    runtime.inCombat = false
    dependencies.presentation.UpdateIndicators(-1, '')

    twtdebug('time = ' .. (dependencies.format.Round(dependencies.client.GetTime() - dependencies.diagnostics.timeStart)) .. 's packets = ' .. dependencies.diagnostics.totalPackets .. ' ' ..
            dependencies.diagnostics.totalPackets / (dependencies.client.GetTime() - dependencies.diagnostics.timeStart) .. ' packets/s')

    dependencies.diagnostics.timeStart = dependencies.client.GetTime()
    dependencies.diagnostics.totalPackets = 0
    dependencies.diagnostics.totalData = 0

    twtdebug('wipe threats combat end')

    dependencies.threat.Reset()

    if dependencies.settings.Get().hideOOC then
        dependencies.screen.SetMainVisible(false)
    end

    dependencies.presentation.UpdateUI('combatEnd')

    dependencies.screen.StopAnimation()

    if dependencies.settings.Get().tankMode then
        dependencies.screen.SetTankVisible(false)
    end

    dependencies.indicators.HideWarning()

    dependencies.screen.UpdateTitleBarText()

    dependencies.screen.SetWindowAlpha(dependencies.settings.Get().oocAlpha)

    dependencies.screen.HideThreatFrames(true)

    dependencies.visibility.ApplyVisibility()

    return true

end

function Module.OnEvent()
    if event then
        if event == 'UNIT_MODEL_CHANGED' then
            return dependencies.roster.UpdateUnit(arg1)
        end
        if event == 'ADDON_LOADED' and arg1 == 'TWThreat' then
            return Module.Initialize()
        end
        if event == "PLAYER_LOGIN" then
            dependencies.screen.RestoreWindowPoint()
            dependencies.visibility.ApplyVisibility()
            return
        end
        if event == "PARTY_MEMBERS_CHANGED" or event == "RAID_ROSTER_UPDATE" then
            runtime.channel = dependencies.client.GetNumRaidMembers() > 0 and 'RAID' or 'PARTY'
            dependencies.visibility.ApplyVisibility()
            return dependencies.roster.GetClasses()
        end
        if event == "PLAYER_ENTERING_WORLD" then
            dependencies.client.SendMyVersion()
            Module.CombatEnd()
            if dependencies.client.UnitAffectingCombat('player') then
                Module.CombatStart(true)
            end
            dependencies.visibility.ApplyVisibility()
            return true
        end

        if event == 'CHAT_MSG_ADDON' then
            return dependencies.messages.ReceiveAddonMessage(arg1, arg2, arg3, arg4)
        end
        if event == "PLAYER_REGEN_DISABLED" then
            runtime.autoShowSuppressed = false
            return Module.CombatStart(true)
        end
        if event == "PLAYER_REGEN_ENABLED" then
            return Module.CombatEnd()
        end
        if event == "PLAYER_TARGET_CHANGED" then

            if not dependencies.target.Refresh() then
                runtime.queue_hide = dependencies.client.GetTime() * 1000
            end

            return true

        end
    end
end

function Module.Initialize()
    dependencies.settingsController.SetFrameLevels()
    local defaultPoint
    if not dependencies.settings.Get() or not dependencies.settings.Get().windowPoint then
        defaultPoint = dependencies.screen.DefaultWindowPoint()
    end
    dependencies.settings.Initialize(defaultPoint)
    dependencies.roster.BindUnits(dependencies.settings.Get().units)
    dependencies.settings.InitializeAppearance()
    dependencies.visibility.ApplyVisibility()
    return dependencies.settingsController.InitializeControls()
end

function Module.Start()
    runtime.eventFrame = CreateFrame("Frame")
    runtime.eventFrame:RegisterEvent("ADDON_LOADED")
    runtime.eventFrame:RegisterEvent("PLAYER_LOGIN")
    runtime.eventFrame:RegisterEvent("CHAT_MSG_ADDON")
    runtime.eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    runtime.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    runtime.eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
    runtime.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    runtime.eventFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")
    runtime.eventFrame:RegisterEvent("RAID_ROSTER_UPDATE")
    if has_superwow then
        runtime.eventFrame:RegisterEvent("UNIT_MODEL_CHANGED")
    end

    runtime.queryFrame = CreateFrame("Frame")
    runtime.queryFrame:Show()


    runtime.eventFrame:SetScript("OnEvent", Module.OnEvent)
    runtime.queryFrame:SetScript("OnShow", function()
        this.startTime = dependencies.client.GetTime()
    end)
    runtime.queryFrame:SetScript("OnHide", function()
    end)
    runtime.queryFrame:SetScript("OnUpdate", function()
        if not this.startTime then this.startTime = dependencies.client.GetTime() end
        local plus = runtime.updateSpeed
        local gt = dependencies.client.GetTime() * 1000
        local st = (this.startTime + plus) * 1000
        if runtime.queue_hide and (gt >= runtime.queue_hide + 100) then
            if not dependencies.target.Refresh() then
                dependencies.screen.HideThreatFrames(true)
            end
            runtime.queue_hide = nil
        end
        if gt >= st then
            this.startTime = dependencies.client.GetTime()
            if dependencies.client.GetNumRaidMembers() == 0 and dependencies.client.GetNumPartyMembers() == 0 then
                return false
            end
            if dependencies.client.UnitAffectingCombat('target') then
                if runtime.previewActive then
                    runtime.previewActive = false
                    dependencies.target.Refresh()
                end
                Module.CombatStart()
                if runtime.targetName == '' then
                    twtdebug('threatQuery target = blank ')
                    dependencies.target.Refresh()
                    return false
                end

                if runtime.healerMasterTarget == '' then
                    dependencies.client.UnitDetailedThreatSituation(math.max(1, dependencies.settings.Get().visibleBars - 1))
                end

            end
        end
    end)

end
