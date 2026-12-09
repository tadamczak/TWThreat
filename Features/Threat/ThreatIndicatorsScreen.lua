local _G = _G or getfenv()
local Module = {}
_G.TWT.Features.IndicatorsScreen = Module
local settings, state, format, client
local view = { targetFrameVisible = false, PFUItargetFrameVisible = false }
function Module.Bind(dependencies)
    settings, state, format, client = dependencies.settings, dependencies.state, dependencies.format, dependencies.client
end
function Module.GetViewState() return view end
function Module.GetTargetVisibility() return view.targetFrameVisible, view.PFUItargetFrameVisible end
function Module.InitializePresentation()
    _G.TWTFullScreenGlowTexture:SetWidth(GetScreenWidth())
    _G.TWTFullScreenGlowTexture:SetHeight(GetScreenHeight())
    _G.TWThreatDisplayTarget:SetScale(UIParent:GetScale())
end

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
        view.targetFrameVisible = true
    else
        view.targetFrameVisible = false
    end

    if _G['pfTarget'] and _G['pfTarget']:IsVisible() ~= nil then
        view.PFUItargetFrameVisible = true
    else
        view.PFUItargetFrameVisible = false
    end
end

function Module.PrepareGlowVisibility()
    local config = settings.Get()
    if config.fullScreenGlow then
        _G['TWTFullScreenGlow']:Show()
    else
        Module.StopGlow()
    end
end

function Module.UpdateTargetFrameThreatIndicators(perc)
    local config = settings.Get()

    if perc == -1 then
        _G['TWThreatDisplayTarget']:Hide()
        _G['TWThreatDisplayTargetPFUI']:Hide()

        -- Main-row visibility is coordinated by the presentation controller.

        return false
    end

    if not config.glow and not config.perc and not view.targetFrameVisible then
        _G['TWThreatDisplayTarget']:Hide()
    end

    if not config.glowPFUI and not config.percPFUI and not view.PFUItargetFrameVisible then
        _G['TWThreatDisplayTargetPFUI']:Hide()
    end

    if not view.targetFrameVisible and not view.PFUItargetFrameVisible then
        return false
    end

    if view.targetFrameVisible then
        _G['TWThreatDisplayTarget']:Show()
    end
    if view.PFUItargetFrameVisible then
        _G['TWThreatDisplayTargetPFUI']:Show()
    end

    perc = format.Round(perc)

    if config.glow then

        local unitClassification = client.GetTargetClassification()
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

    if config.glowPFUI and _G['pfTarget'] then

        if perc >= 0 and perc < 50 then
            _G['TWThreatDisplayTargetPFUIGlow']:SetVertexColor(perc / 50, 1, 0, perc / 50)
        elseif perc >= 50 then
            _G['TWThreatDisplayTargetPFUIGlow']:SetVertexColor(1, 1 - (perc - 50) / 50, 0, 1)
        end

        _G['TWThreatDisplayTargetPFUIGlow']:Show()
    else
        _G['TWThreatDisplayTargetPFUIGlow']:Hide()
    end

    if config.perc then

        if config.tankMode then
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

        local thirdEntry = state.cachedSort and state.cachedSort[3]

        if config.tankMode and thirdEntry then
            local second = ''
            tankModePerc = format.Round(thirdEntry.perc)
            second = format.UnitNameForTitle(thirdEntry.name, 6) .. ' ' .. tankModePerc .. '%'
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

    if config.percPFUI and _G['pfTarget'] then

        local offset = 0
        if config.percPFUIbottom then
            offset = -_G['pfTarget']:GetHeight() - 32 / 2
        end

        if config.tankMode then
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

        local thirdEntry = state.cachedSort and state.cachedSort[3]

        if config.tankMode and thirdEntry then
            local second = ''
            tankModePerc = format.Round(thirdEntry.perc)
            second = format.UnitNameForTitle(thirdEntry.name, 6) .. ' ' .. tankModePerc .. '%'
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

function Module.ShowWarning(text)
    _G.TWTWarningText:SetText(text)
    _G.TWTWarning:Show()
end

function Module.PlayWarningSound()
    PlaySoundFile('Interface\\addons\\TWThreat\\sounds\\warn.ogg')
end

function Module.StopGlow()
    view.glowFader:Hide()
    view.glowFader:SetScript('OnUpdate', nil)
    _G.TWTFullScreenGlow:Hide()
    _G.TWTFullScreenGlow:SetAlpha(0)
end

function Module.StartGlow()
    if settings.Get('fullScreenGlow') then view.glowFader:Show()
    else Module.StopGlow() end
end

function Module.CreateAnimator()
    view.glowFader = CreateFrame('Frame')
    view.glowFader:Hide()

    view.glowFader:SetScript("OnShow", function()
        if not settings.Get('fullScreenGlow') then Module.StopGlow(); return end
        this.startTime = client.GetTime() - 1
        this.dir = 10
        this:SetScript('OnUpdate', view.glowUpdate)
        _G['TWTFullScreenGlow']:SetAlpha(0.01)
        _G['TWTFullScreenGlow']:Show()
    end)
    view.glowFader:SetScript("OnHide", function()
        this.startTime = client.GetTime()
        this:SetScript('OnUpdate', nil)
    end)
    view.glowUpdate = function()
        local plus = 0.04
        local gt = client.GetTime() * 1000
        local st = (this.startTime + plus) * 1000
        if gt >= st then
            this.startTime = client.GetTime()

            if _G['TWTFullScreenGlow']:GetAlpha() >= 0.6 then
                this.dir = -1
            end

            _G['TWTFullScreenGlow']:SetAlpha(_G['TWTFullScreenGlow']:GetAlpha() + 0.03 * this.dir)

            if _G['TWTFullScreenGlow']:GetAlpha() <= 0 then
                Module.StopGlow()
            end


        end
    end

end
