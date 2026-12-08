local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.IndicatorsScreen = {}
local Module = TWT.Features.IndicatorsScreen
local __lower = string.lower
local __char = string.char

function Module.SynchronizeScale()
    if UIParent:GetScale() ~= _G.TWThreatDisplayTarget:GetScale() then
        _G.TWThreatDisplayTarget:SetScale(UIParent:GetScale())
    end
end

function Module.HideWarning()
    _G.TWTWarning:Hide()
end

function Module.CheckTargetFrames()
    if _G['TargetFrame']:IsVisible() ~= nil then
        TWT.targetFrameVisible = true
    else
        TWT.targetFrameVisible = false
    end

    if _G['pfTarget'] and _G['pfTarget']:IsVisible() ~= nil then
        TWT.PFUItargetFrameVisible = true
    else
        TWT.PFUItargetFrameVisible = false
    end
end

function Module.UpdateTargetFrameThreatIndicators(perc)

    if TWT_CONFIG.fullScreenGlow then
        _G['TWTFullScreenGlow']:Show()
    else
        _G['TWTFullScreenGlow']:Hide()
    end

    if perc == -1 then
        TWT.updateTitleBarText()
        _G['TWThreatDisplayTarget']:Hide()
        _G['TWThreatDisplayTargetPFUI']:Hide()

        --TWT.hideThreatFrames()

        return false
    end

    if not TWT_CONFIG.glow and not TWT_CONFIG.perc and not TWT.targetFrameVisible then
        _G['TWThreatDisplayTarget']:Hide()
    end

    if not TWT_CONFIG.glowPFUI and not TWT_CONFIG.percPFUI and not TWT.PFUItargetFrameVisible then
        _G['TWThreatDisplayTargetPFUI']:Hide()
    end

    if not TWT.targetFrameVisible and not TWT.PFUItargetFrameVisible then
        return false
    end

    if TWT.targetFrameVisible then
        _G['TWThreatDisplayTarget']:Show()
    end
    if TWT.PFUItargetFrameVisible then
        _G['TWThreatDisplayTargetPFUI']:Show()
    end

    perc = TWT.round(perc)

    if TWT_CONFIG.glow then

        local unitClassification = UnitClassification('target')
        if unitClassification == 'worldboss' then
            unitClassification = 'elite'
        end

        _G['TWThreatDisplayTargetGlow']:SetTexture('Interface\\addons\\TWThreat\\images\\' .. unitClassification)

        if perc >= 0 and perc < 50 then
            _G['TWThreatDisplayTargetGlow']:SetVertexColor(perc / 50, 1, 0, perc / 50)
        elseif perc >= 50 then
            _G['TWThreatDisplayTargetGlow']:SetVertexColor(1, 1 - (perc - 50) / 50, 0, 1)
        end

        _G['TWThreatDisplayTargetGlow']:Show()
    else
        _G['TWThreatDisplayTargetGlow']:Hide()
    end

    if TWT_CONFIG.glowPFUI and _G['pfTarget'] then

        if perc >= 0 and perc < 50 then
            _G['TWThreatDisplayTargetPFUIGlow']:SetVertexColor(perc / 50, 1, 0, perc / 50)
        elseif perc >= 50 then
            _G['TWThreatDisplayTargetPFUIGlow']:SetVertexColor(1, 1 - (perc - 50) / 50, 0, 1)
        end

        _G['TWThreatDisplayTargetPFUIGlow']:Show()
    else
        _G['TWThreatDisplayTargetPFUIGlow']:Hide()
    end

    if TWT_CONFIG.perc then

        if TWT_CONFIG.tankMode then
            _G['TWThreatDisplayTargetNumericBG']:SetPoint('TOPLEFT', 24, -7)
            _G['TWThreatDisplayTargetNumericBG']:SetWidth(79)
            _G['TWThreatDisplayTargetNumericBorder']:SetPoint('TOPLEFT', 20, -3)
            _G['TWThreatDisplayTargetNumericBorder']:SetWidth(128)
            _G['TWThreatDisplayTargetNumericBorder']:SetTexture('Interface\\addons\\TWThreat\\images\\numericthreatborder_wide')
            _G['TWThreatDisplayTargetNumericPerc']:SetPoint('TOPLEFT', -1, 3)
            _G['TWThreatDisplayTargetNumericPerc']:SetWidth(128)
        else
            _G['TWThreatDisplayTargetNumericBG']:SetPoint('TOPLEFT', 44, -7)
            _G['TWThreatDisplayTargetNumericBG']:SetWidth(36)
            _G['TWThreatDisplayTargetNumericBorder']:SetPoint('TOPLEFT', 38, -3)
            _G['TWThreatDisplayTargetNumericBorder']:SetWidth(64)
            _G['TWThreatDisplayTargetNumericBorder']:SetTexture('Interface\\addons\\TWThreat\\images\\numericthreatborder')
            _G['TWThreatDisplayTargetNumericPerc']:SetPoint('TOPLEFT', 31, 3)
            _G['TWThreatDisplayTargetNumericPerc']:SetWidth(64)
        end

        local tankModePerc = 0

        local thirdEntry = TWT.cachedSort and TWT.cachedSort[3]

        if TWT_CONFIG.tankMode and thirdEntry then
            local second = ''
            tankModePerc = TWT.round(thirdEntry.perc)
            second = TWT.unitNameForTitle(thirdEntry.name, 6) .. ' ' .. tankModePerc .. '%'
            if second ~= '' then
                _G['TWThreatDisplayTargetNumericPerc']:SetText(second)
            else
                _G['TWThreatDisplayTargetNumericPerc']:SetText(perc .. '%')
            end
        else
            _G['TWThreatDisplayTargetNumericPerc']:SetText(perc .. '%')
        end

        if tankModePerc ~= 0 then
            perc = tankModePerc
        end

        if perc >= 0 and perc < 50 then
            _G['TWThreatDisplayTargetNumericBG']:SetVertexColor(perc / 50, 1, 0, 1)
        elseif perc >= 50 then
            _G['TWThreatDisplayTargetNumericBG']:SetVertexColor(1, 1 - (perc - 50) / 50, 0)
        end

        _G['TWThreatDisplayTargetNumericPerc']:Show()
        _G['TWThreatDisplayTargetNumericBG']:Show()
        _G['TWThreatDisplayTargetNumericBorder']:Show()
    else
        _G['TWThreatDisplayTargetNumericPerc']:Hide()
        _G['TWThreatDisplayTargetNumericBG']:Hide()
        _G['TWThreatDisplayTargetNumericBorder']:Hide()
    end

    if TWT_CONFIG.percPFUI and _G['pfTarget'] then

        local offset = 0
        if TWT_CONFIG.percPFUIbottom then
            offset = -_G['pfTarget']:GetHeight() - 32 / 2
        end

        if TWT_CONFIG.tankMode then
            _G['TWThreatDisplayTargetPFUINumericBG']:SetPoint('TOPLEFT', 0, 18 + offset)
            _G['TWThreatDisplayTargetPFUINumericBG']:SetWidth(76)
            _G['TWThreatDisplayTargetPFUINumericBorder']:SetPoint('TOPLEFT', -6, 19 + offset)
            _G['TWThreatDisplayTargetPFUINumericBorder']:SetTexture('Interface\\addons\\TWThreat\\images\\numericthreatborder_pfui_wide')
            _G['TWThreatDisplayTargetPFUINumericPerc']:SetPoint('TOPLEFT', -26, 25 + offset)
            _G['TWThreatDisplayTargetPFUINumericPerc']:SetWidth(128)
        else
            _G['TWThreatDisplayTargetPFUINumericBG']:SetPoint('TOPLEFT', 0, 18 + offset)
            _G['TWThreatDisplayTargetPFUINumericBG']:SetWidth(37)
            _G['TWThreatDisplayTargetPFUINumericBorder']:SetPoint('TOPLEFT', -6, 19 + offset)
            _G['TWThreatDisplayTargetPFUINumericBorder']:SetTexture('Interface\\addons\\TWThreat\\images\\numericthreatborder_pfui')
            _G['TWThreatDisplayTargetPFUINumericPerc']:SetPoint('TOPLEFT', -12, 25 + offset)
            _G['TWThreatDisplayTargetPFUINumericPerc']:SetWidth(64)
        end

        local tankModePerc = 0

        local thirdEntry = TWT.cachedSort and TWT.cachedSort[3]

        if TWT_CONFIG.tankMode and thirdEntry then
            local second = ''
            tankModePerc = TWT.round(thirdEntry.perc)
            second = TWT.unitNameForTitle(thirdEntry.name, 6) .. ' ' .. tankModePerc .. '%'
            if second ~= '' then
                _G['TWThreatDisplayTargetPFUINumericPerc']:SetText(second)
            else
                _G['TWThreatDisplayTargetPFUINumericPerc']:SetText(perc .. '%')
            end
        else
            _G['TWThreatDisplayTargetPFUINumericPerc']:SetText(perc .. '%')
        end

        if tankModePerc ~= 0 then
            perc = tankModePerc
        end

        if perc >= 0 and perc < 50 then
            _G['TWThreatDisplayTargetPFUINumericBG']:SetVertexColor(perc / 50, 1, 0, 1)
        elseif perc >= 50 then
            _G['TWThreatDisplayTargetPFUINumericBG']:SetVertexColor(1, 1 - (perc - 50) / 50, 0)
        end

        _G['TWThreatDisplayTargetPFUINumericPerc']:Show()
        _G['TWThreatDisplayTargetPFUINumericBG']:Show()
        _G['TWThreatDisplayTargetPFUINumericBorder']:Show()
    else
        _G['TWThreatDisplayTargetPFUINumericPerc']:Hide()
        _G['TWThreatDisplayTargetPFUINumericBG']:Hide()
        _G['TWThreatDisplayTargetPFUINumericBorder']:Hide()
    end

end

function Module.UpdateWarnings(name, data)
    if UnitName('target') ~= 'The Prophet Skeram' then
        if name == __char(77) .. __lower(__char(79, 77, 79)) and data.perc >= 95 then
            _G['TWTWarningText']:SetText("- STOP DPS " .. __char(77) .. __lower(__char(79, 77, 79)) .. " -");
            _G['TWTWarning']:Show()
        else
            _G['TWTWarning']:Hide()
        end
    end

    if TWT_CONFIG.aggroSound and data.perc >= TWT_CONFIG.aggroThreshold and time() - TWT.lastAggroWarningSoundTime > 5
            and not TWT_CONFIG.fullScreenGlow then
        PlaySoundFile('Interface\\addons\\TWThreat\\sounds\\warn.ogg')
        TWT.lastAggroWarningSoundTime = time()
    end

    if TWT_CONFIG.fullScreenGlow and data.perc >= TWT_CONFIG.aggroThreshold and time() - TWT.lastAggroWarningGlowTime > 5 then
        TWT.glowFader:Show()
        TWT.lastAggroWarningGlowTime = time()
        if TWT_CONFIG.aggroSound then
            PlaySoundFile('Interface\\addons\\TWThreat\\sounds\\warn.ogg')
        end
    end

end

function Module.CreateAnimator()
    TWT.glowFader = CreateFrame('Frame')
    TWT.glowFader:Hide()

    TWT.glowFader:SetScript("OnShow", function()
        this.startTime = GetTime() - 1
        this.dir = 10
        _G['TWTFullScreenGlow']:SetAlpha(0.01)
        _G['TWTFullScreenGlow']:Show()
    end)
    TWT.glowFader:SetScript("OnHide", function()
        this.startTime = GetTime()
    end)
    TWT.glowFader:SetScript("OnUpdate", function()
        local plus = 0.04
        local gt = GetTime() * 1000
        local st = (this.startTime + plus) * 1000
        if gt >= st then
            this.startTime = GetTime()

            if _G['TWTFullScreenGlow']:GetAlpha() >= 0.6 then
                this.dir = -1
            end

            _G['TWTFullScreenGlow']:SetAlpha(_G['TWTFullScreenGlow']:GetAlpha() + 0.03 * this.dir)

            if _G['TWTFullScreenGlow']:GetAlpha() <= 0 then
                TWT.glowFader:Hide()
            end


        end
    end)

end
