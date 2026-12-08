local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Core.Lifecycle = {}
local Module = TWT.Core.Lifecycle
local __substr = string.sub
local twtdebug = TWT.Diagnostics.Debug
local has_superwow = TWT.hasSuperwow

function Module.CombatStart(startforced)
    if TWT.inCombat == true and startforced ~= true then
        return
    end
    TWT.inCombat = true
    TWT.updateTargetFrameThreatIndicators(-1, '')
    TWT.Diagnostics.timeStart = GetTime()
    TWT.Diagnostics.totalPackets = 0
    TWT.Diagnostics.totalData = 0

    --twtdebug('wipe threats combatstart')
    --TWT.threats = TWT.wipe(TWT.threats)
    --TWT.tankModeThreats = TWT.wipe(TWT.tankModeThreats)
    TWT.hideThreatFrames(true)
    TWT.shouldRelay = TWT.checkRelay()

    TWT.applyVisibility()
    if GetNumRaidMembers() == 0 and GetNumPartyMembers() == 0 then
        return false
    end

    local sendTex = TWT.Adapters.Client.GetRoleTexture()

    TWT.send('TWTRoleTexture:' .. sendTex)

    TWT.getClasses()

    TWT.updateUI('combatStart')

    TWT.threatQuery:Show()
    TWT.Features.ThreatScreen.StartAnimation()

    TWTTankModeWindowChangeStick_OnClick()

    TWT.Features.ThreatScreen.SetWindowAlpha(TWT_CONFIG.combatAlpha)

    return true
end

function Module.CombatEnd()
    TWT.inCombat = false
    TWT.updateTargetFrameThreatIndicators(-1, '')

    twtdebug('time = ' .. (TWT.round(GetTime() - TWT.Diagnostics.timeStart)) .. 's packets = ' .. TWT.Diagnostics.totalPackets .. ' ' ..
            TWT.Diagnostics.totalPackets / (GetTime() - TWT.Diagnostics.timeStart) .. ' packets/s')

    TWT.Diagnostics.timeStart = GetTime()
    TWT.Diagnostics.totalPackets = 0
    TWT.Diagnostics.totalData = 0

    twtdebug('wipe threats combat end')

    TWT.threatService.Reset()

    if TWT_CONFIG.hideOOC then
        TWT.Features.ThreatScreen.SetMainVisible(false)
    end

    TWT.updateUI('combatEnd')

    TWT.Features.ThreatScreen.StopAnimation()

    if TWT_CONFIG.tankMode then
        TWT.Features.ThreatScreen.SetTankVisible(false)
    end

    TWT.Features.IndicatorsScreen.HideWarning()

    TWT.updateTitleBarText()

    TWT.Features.ThreatScreen.SetWindowAlpha(TWT_CONFIG.oocAlpha)

    TWT.hideThreatFrames(true)

    TWT.applyVisibility()

    return true

end

function Module.TargetChanged()

    if TWT.previewActive and not UnitAffectingCombat('player') and TWT.Features.ThreatScreen.IsSettingsVisible() == 1 then
        return true
    end

    TWT.checkTargetFrames()

    TWT.channel = (GetNumRaidMembers() > 0) and 'RAID' or 'PARTY'

    TWT.Features.IndicatorsScreen.SynchronizeScale()

    if TWT.healerMasterTarget ~= '' then
        return true
    end

    TWT.targetName = ''
    TWT.updateTargetFrameThreatIndicators(-1)

    -- lost target
    if not UnitExists('target') then
        return false
    end

    -- target is dead, dont show anything
    if UnitIsDead('target') then
        return false
    end

    -- dont show anything
    if UnitIsPlayer('target') then
        return false
    end

    -- non interesting target
    if UnitClassification('target') ~= 'worldboss' and UnitClassification('target') ~= 'elite' then
        return false
    end

    -- no raid or party
    if GetNumRaidMembers() == 0 and GetNumPartyMembers() == 0 then
        return false
    end

    -- not in combat
    if not UnitAffectingCombat('target') then
        return false
    end

    -- twtdebug('wipe target changed')
    -- TWT.threats = TWT.wipe(TWT.threats)
    -- TWT.history = TWT.wipe(TWT.history)

    if TWT_CONFIG.skeram then
        -- skeram hax
        --The Prophet Skeram
        --_G['TWTWarning']:Hide()
        --if UnitAffectingCombat('player') then
        --    if UnitName('target') == 'The Prophet Skeram' and TWT.custom['The Prophet Skeram'] ~= 0 then

        --            _G['TWTWarningText']:SetText("|cff00ff00- REAL -");
        --            _G['TWTWarning']:Show()
        --        else
        --            _G['TWTWarningText']:SetText("- CLONE -");
        --            _G['TWTWarning']:Show()
        --        end
        --    end
        --end
    end

    TWT.targetName = TWT.unitNameForTitle(UnitName('target'))

    TWT.updateTitleBarText(TWT.targetName)

    return true
end

function Module.OnEvent()
    if event then
        if event == 'UNIT_MODEL_CHANGED' then
            -- is it a mob?
            if __substr(arg1,3,3) ~= "F" then return end
            -- the server sends only low low part of the id, we use this to fetch full
            local low_id = tonumber(__substr(arg1,-4),16)
            if not low_id then return end
            for low,whole in pairs(TWT.units) do
                if not UnitExists(whole) then
                    TWT.units[low] = nil
                end
            end
            TWT.units[low_id] = arg1
            return
        end
        if event == 'ADDON_LOADED' and arg1 == 'TWThreat' then
            return TWT.init()
        end
        if event == "PLAYER_LOGIN" then
            TWT.Features.ThreatScreen.RestoreWindowPoint()
            TWT.applyVisibility()
            return
        end
        if event == "PARTY_MEMBERS_CHANGED" or event == "RAID_ROSTER_UPDATE" then
            TWT.channel = GetNumRaidMembers() > 0 and 'RAID' or 'PARTY'
            TWT.applyVisibility()
            return TWT.getClasses()
        end
        if event == "PLAYER_ENTERING_WORLD" then
            TWT.sendMyVersion()
            TWT.combatEnd()
            if UnitAffectingCombat('player') then
                TWT.combatStart(true)
            end
            TWT.applyVisibility()
            return true
        end

        if event == 'CHAT_MSG_ADDON' then
            return TWT.Features.ThreatController.ReceiveAddonMessage(arg1, arg2, arg3, arg4)
        end
        if event == "PLAYER_REGEN_DISABLED" then
            TWT.autoShowSuppressed = false
            return TWT.combatStart(true)
        end
        if event == "PLAYER_REGEN_ENABLED" then
            return TWT.combatEnd()
        end
        if event == "PLAYER_TARGET_CHANGED" then

            if not TWT.targetChanged() then
                TWT.queue_hide = GetTime() * 1000
            end

            return true

        end
    end
end

function Module.Initialize()
    TWT.Features.SettingsScreen.SetFrameLevels()
    local defaultPoint
    if not TWT_CONFIG or not TWT_CONFIG.windowPoint then
        defaultPoint = TWT.Features.ThreatScreen.DefaultWindowPoint()
    end
    TWT.Core.Settings.Initialize(defaultPoint)
    TWT.initAppearance()
    TWT.applyVisibility()
    return TWT.Features.SettingsScreen.InitializeControls()
end

function Module.Start()
    TWT.eventFrame = CreateFrame("Frame")
    TWT.eventFrame:RegisterEvent("ADDON_LOADED")
    TWT.eventFrame:RegisterEvent("PLAYER_LOGIN")
    TWT.eventFrame:RegisterEvent("CHAT_MSG_ADDON")
    TWT.eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    TWT.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    TWT.eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
    TWT.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    TWT.eventFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")
    TWT.eventFrame:RegisterEvent("RAID_ROSTER_UPDATE")
    if has_superwow then
        TWT.eventFrame:RegisterEvent("UNIT_MODEL_CHANGED")
    end

    TWT.threatQuery = CreateFrame("Frame")
    TWT.threatQuery:Show()


    TWT.eventFrame:SetScript("OnEvent", Module.OnEvent)
    TWT.threatQuery:SetScript("OnShow", function()
        this.startTime = GetTime()
    end)
    TWT.threatQuery:SetScript("OnHide", function()
    end)
    TWT.threatQuery:SetScript("OnUpdate", function()
        if not this.startTime then this.startTime = GetTime() end
        local plus = TWT.updateSpeed
        local gt = GetTime() * 1000
        local st = (this.startTime + plus) * 1000
        -- check if target swap was long enough to actually do
        if TWT.queue_hide and (gt >= TWT.queue_hide + 100) then
            if not TWT.targetChanged() then
                TWT.hideThreatFrames(true)
            end
            TWT.queue_hide = nil
        end
        -- main work
        if gt >= st then
            this.startTime = GetTime()
            if GetNumRaidMembers() == 0 and GetNumPartyMembers() == 0 then
                return false
            end
            if UnitAffectingCombat('target') then
                if TWT.previewActive then
                    TWT.previewActive = false
                    TWT.targetChanged()
                end
                TWT.combatStart()
                if TWT.targetName == '' then
                    twtdebug('threatQuery target = blank ')
                    -- try to re-get target
                    TWT.targetChanged()
                    return false
                end

                if TWT.healerMasterTarget == '' then
                    TWT.UnitDetailedThreatSituation(math.max(1, TWT_CONFIG.visibleBars - 1))
                end

            end
        end
    end)

end
