local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.ThreatScreen = {}
local Module = TWT.Features.ThreatScreen
local __repeat = string.rep
local __strlen = string.len
local __substr = string.sub
local twtdebug = TWT.Diagnostics.Debug

function Module.IsSettingsVisible()
    return _G.TWTMainSettings:IsVisible()
end

function Module.DefaultWindowPoint()
    return {"CENTER", "UIParent", "BOTTOMLEFT", unpack({UIParent:GetCenter()})}
end

function Module.RestoreWindowPoint()
    _G.TWTMain:ClearAllPoints()
    _G.TWTMain:SetPoint(unpack(TWT_CONFIG.windowPoint))
end

function Module.SetWindowAlpha(alpha)
    _G.TWTMain:SetAlpha(alpha)
end

function Module.SetMainVisible(visible)
    if visible then _G.TWTMain:Show() else _G.TWTMain:Hide() end
end

function Module.SetTankVisible(visible)
    if visible then _G.TWTMainTankModeWindow:Show() else _G.TWTMainTankModeWindow:Hide() end
end

function Module.ShowPeerVersions()
    _G.TWTWithAddonList:Show()
end

function Module.StartAnimation()
    TWT.barAnimator:Show()
end

function Module.StopAnimation()
    TWT.barAnimator:Hide()
end

local function layoutColumn(label, width, offset, header, enabled)
    label:ClearAllPoints()
    if header then
        label:SetPoint('TOPRIGHT', _G.TWTMain, 'TOPRIGHT', -offset, -TWT.titleHeight() - 1)
    else
        label:SetPoint('RIGHT', -offset, 0)
    end
    label:SetWidth(width)
    return enabled and (offset + width) or offset
end

function Module.TitleHeight()
    return math.max(20, ((TWT_CONFIG.appearance and TWT_CONFIG.appearance.headerFontSize) or 12) + 4)
end

function Module.TankTitleHeight()
    return math.max(23, TWT.titleHeight())
end

function Module.HeaderHeight()
    if TWT_CONFIG.appearance and TWT_CONFIG.appearance.hideHeader then return 0 end
    return TWT.titleHeight() + (TWT_CONFIG.labelRow and 20 or 0)
end

function Module.ApplyWindowDimensions()
    local minHeight = ((TWT_CONFIG.appearance and TWT_CONFIG.appearance.barFontSize) or 15) + 3
    if TWT_CONFIG.barHeight < minHeight then
        TWT_CONFIG.barHeight = minHeight
        _G['TWTMainSettingsFrameHeightSlider']:SetValue(minHeight)
    end
    local width = TWT_CONFIG.windowWidth or TWT.windowWidth
    local height = TWT_CONFIG.windowHeight or
            (TWT_CONFIG.barHeight * TWT_CONFIG.visibleBars + TWT.headerHeight())
    width = math.max(190, math.min(800, width))
    height = math.max(80, math.min(600, height))
    TWT.windowWidth = width
    TWT_CONFIG.visibleBars = math.max(1, math.min(TWT.maxBars,
            math.floor((height - TWT.headerHeight()) / TWT_CONFIG.barHeight)))
    _G['TWTMain']:SetWidth(width)
    _G['TWTMain']:SetHeight(height)
    _G['TWTMain']:SetMinResize(190, 80)
    _G['TWTMain']:SetMaxResize(800, 600)
    _G['TWTMainTitleBG']:SetHeight(TWT.titleHeight())
    _G['TWTMainTitle']:SetHeight(TWT.titleHeight())
    _G['TWTMainTitle']:SetWidth(width - 64)
    local hidden = TWT_CONFIG.appearance and TWT_CONFIG.appearance.hideHeader
    local headerParts = {'TitleBG', 'Title', 'LockButton', 'SettingsButton', 'CloseButton'}
    for _, suffix in headerParts do
        local part = _G['TWTMain' .. suffix]
        if hidden then part:Hide() else part:Show() end
    end
    for _, suffix in {'NameLabel', 'TPSLabel', 'ThreatLabel', 'PercLabel'} do
        local show = not hidden and TWT_CONFIG.labelRow
        if suffix == 'TPSLabel' then show = show and TWT_CONFIG.colTPS end
        if suffix == 'ThreatLabel' then show = show and TWT_CONFIG.colThreat end
        if suffix == 'PercLabel' then show = show and TWT_CONFIG.colPerc end
        if show then _G['TWTMain' .. suffix]:Show() else _G['TWTMain' .. suffix]:Hide() end
    end
    _G['TWTMainBarsBG']:SetPoint('TOPLEFT', 1, -TWT.headerHeight())
    TWT.layoutLabels()
end

function Module.LayoutLabels(perc, threat, tps, name)
    local count = (TWT_CONFIG.colTPS and 1 or 0) + (TWT_CONFIG.colThreat and 1 or 0)
            + (TWT_CONFIG.colPerc and 1 or 0)
    local available = TWT.windowWidth - TWT_CONFIG.barHeight - 12
    local nameWidth = count > 0 and math.max(50, available * 0.4) or available
    local columnWidth = count > 0 and (available - nameWidth) / count or 0
    local offset = 5
    if not perc then
        perc, threat, tps, name = _G.TWTMainPercLabel, _G.TWTMainThreatLabel,
                _G.TWTMainTPSLabel, _G.TWTMainNameLabel
    end
    local header = name == _G.TWTMainNameLabel
    offset = layoutColumn(perc, columnWidth, offset, header, TWT_CONFIG.colPerc)
    offset = layoutColumn(threat, columnWidth, offset, header, TWT_CONFIG.colThreat)
    layoutColumn(tps, columnWidth, offset, header, TWT_CONFIG.colTPS)
    name:SetWidth(nameWidth)
    if header then name:SetPoint('TOPLEFT', 5, -TWT.titleHeight()) end
end

function Module.SetWindowSize(width, height)
    if type(width) == 'number' and width == width then
        TWT_CONFIG.windowWidth = math.max(190, math.min(800, width))
    end
    if type(height) == 'number' and height == height then
        TWT_CONFIG.windowHeight = math.max(80, math.min(600, height))
    end
    TWT.applyWindowDimensions()
    TWT.updateUI('windowSize')
    if TWT.refreshAppearanceControls then TWT.refreshAppearanceControls() end
end

function Module.HideThreatFrames(force)
    if next(TWT.threats) ~= nil or force then
        for name in next, TWT.threatsFrames do
            TWT.threatsFrames[name]:Hide()
        end
    end
end

function Module.UpdateUI(from)

    --twtdebug('update ui call from [' .. (from or '') .. ']')

    if TWT_CONFIG.debug then
        _G['pps']:SetText('Traffic: ' .. TWT.round((TWT.Diagnostics.totalPackets / (GetTime() - TWT.Diagnostics.timeStart)) * 10) / 10
                .. 'packets/s (' .. TWT.round(TWT.Diagnostics.totalData / (GetTime() - TWT.Diagnostics.timeStart)) .. ' cps)'
                .. TWT.round(TWT.Diagnostics.uiUpdates / (GetTime() - TWT.Diagnostics.timeStart)) .. ' ups ')
        _G['pps']:Show()
    else
        _G['pps']:Hide()
    end

    TWT.Diagnostics.uiUpdates = TWT.Diagnostics.uiUpdates + 1
    TWT.applyVisibility()

    if not TWT.barAnimator:IsVisible() then
        TWT.barAnimator:Show()
    end

    TWT.hideThreatFrames()

    if TWT.inCombat ~= true and not _G['TWTMainSettings']:IsVisible() then
        TWT.updateTargetFrameThreatIndicators(-1)
        return false
    end

    if TWT.targetName == '' then
        return false
    end

    if _G['TWTMainSettings']:IsVisible() and not UnitAffectingCombat('player') then
        TWT.tankName = 'Tenk'
    end

    local index = 0

    -- sort once per update, cache for reuse by updateTargetFrameThreatIndicators
    TWT.sortThreats(TWT.threats)

    -- check if font changed since last apply
    local fontChanged = TWT.lastAppliedFont ~= TWT_CONFIG.font
    if fontChanged then
        TWT.lastAppliedFont = TWT_CONFIG.font
        TWT.lastFontPath = "Interface\\addons\\TWThreat\\fonts\\" .. TWT_CONFIG.font .. ".ttf"
    end

    for name, data in TWT.iterCachedSort(TWT.threats) do

        if data and TWT.threats[TWT.name] and index < TWT_CONFIG.visibleBars then

            index = index + 1
            local bc = TWT.barCache[index]
            local newBar = false
            if not TWT.threatsFrames[index] then
                newBar = true
                TWT.threatsFrames[index] = CreateFrame('Frame', 'TWThreat' .. index, _G["TWTMain"], 'TWThreat')
                local prefix = 'TWThreat' .. index
                bc = {
                    frame = _G[prefix],
                    nameFs = _G[prefix .. 'Name'],
                    tpsFs = _G[prefix .. 'TPS'],
                    threatFs = _G[prefix .. 'Threat'],
                    percFs = _G[prefix .. 'Perc'],
                    bg = _G[prefix .. 'BG'],
                    role = _G[prefix .. 'Role'],
                    agro = _G[prefix .. 'AGRO'],
                }
                TWT.barCache[index] = bc
            end
            if not bc then
                newBar = true
                local prefix = 'TWThreat' .. index
                bc = {
                    frame = _G[prefix],
                    nameFs = _G[prefix .. 'Name'],
                    tpsFs = _G[prefix .. 'TPS'],
                    threatFs = _G[prefix .. 'Threat'],
                    percFs = _G[prefix .. 'Perc'],
                    bg = _G[prefix .. 'BG'],
                    role = _G[prefix .. 'Role'],
                    agro = _G[prefix .. 'AGRO'],
                }
                TWT.barCache[index] = bc
            end

            bc.frame:SetAlpha(TWT_CONFIG.combatAlpha)
            bc.frame:SetWidth(TWT.windowWidth - 2)

            if fontChanged or newBar then
                bc.nameFs:SetFont(TWT.lastFontPath, 15, "OUTLINE")
                bc.tpsFs:SetFont(TWT.lastFontPath, 15, "OUTLINE")
                bc.threatFs:SetFont(TWT.lastFontPath, 15, "OUTLINE")
                bc.percFs:SetFont(TWT.lastFontPath, 15, "OUTLINE")
            end

            bc.frame:SetHeight(TWT_CONFIG.barHeight - 1)
            bc.bg:SetHeight(TWT_CONFIG.barHeight - 2)

            TWT.threatsFrames[index]:ClearAllPoints()
            TWT.threatsFrames[index]:SetPoint("TOPLEFT", _G["TWTMain"], "TOPLEFT", 0,
                    -TWT.headerHeight() +
                            TWT_CONFIG.barHeight - 1 - index * TWT_CONFIG.barHeight)


            -- icons
            bc.agro:Hide()
            bc.role:Show()
            if name ~= TWT.AGRO then

                bc.role:SetWidth(TWT_CONFIG.barHeight - 2)
                bc.role:SetHeight(TWT_CONFIG.barHeight - 2)
                bc.nameFs:SetPoint('LEFT', bc.role, 'RIGHT', 1 + (TWT_CONFIG.barHeight / 15), -1)
                if TWT.roles[name] then
                    bc.role:SetTexture('Interface\\Icons\\' .. TWT.roles[name])
                    bc.role:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                    bc.role:Show()
                else
                    bc.role:SetTexture('Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes')
                    bc.role:SetTexCoord(unpack(TWT.classCoords[data.class]))
                end

            else
                bc.agro:Show()
                bc.role:Hide()
            end


            -- tps
            bc.tpsFs:SetText(data.tps)

            -- labels
            TWT.setBarLabels(bc.percFs, bc.threatFs, bc.tpsFs)
            TWT.layoutLabels(bc.percFs, bc.threatFs, bc.tpsFs, bc.nameFs)

            -- perc
            bc.percFs:SetText(TWT.round(data.perc) .. '%')

            if TWT.name ~= TWT.tankName and name == TWT.AGRO then
                bc.percFs:SetText(100 - TWT.round(TWT.threats[TWT.name].perc) .. '%')
            end

            -- name
            bc.nameFs:SetText(name)

            -- bar width and color
            local color = TWT.classColors[data.class]

            if name == TWT.name then

                TWT.Features.IndicatorsScreen.UpdateWarnings(name, data)

                TWT.updateTitleBarText(TWT.targetName .. ' (' .. TWT.round(data.perc) .. '%)')

                bc.threatFs:SetText(TWT.formatNumber(data.threat))

                if data.perc == 0 then TWT.barAnimator:animateTo(index, empty) else TWT.barAnimator:animateTo(index, data.perc) end

            elseif name == TWT.AGRO then

                TWT.barAnimator:animateTo(index, nil)

                bc.bg:SetWidth(TWT.windowWidth - 2)
                bc.threatFs:SetText('+' .. TWT.formatNumber(data.threat - TWT.threats[TWT.name].threat))

                local colorLimit = 50

                if TWT.threats[TWT.name].perc >= 0 and TWT.threats[TWT.name].perc < colorLimit then
                    bc.bg:SetVertexColor(TWT.threats[TWT.name].perc / colorLimit, 1, 0, 0.9)
                elseif TWT.threats[TWT.name].perc >= colorLimit then
                    bc.bg:SetVertexColor(1, 1 - (TWT.threats[TWT.name].perc - colorLimit) / colorLimit, 0, 0.9)
                end

                if TWT.tankName == TWT.name then
                    bc.bg:SetVertexColor(1, 0, 0, 1)
                    bc.percFs:SetText('')
                end

            else

                TWT.barAnimator:animateTo(index, data.perc)

                bc.threatFs:SetText(TWT.formatNumber(data.threat))
                bc.bg:SetVertexColor(color.r, color.g, color.b, 0.9)
            end

            if data.tank then

                TWT.barAnimator:animateTo(index, 100, true)

            end

            if name == TWT.name then
                bc.bg:SetVertexColor(1, 0.2, 0.2, 1)
                TWT.updateTargetFrameThreatIndicators(data.perc)
            end

            TWT.applyBarAppearance(index, data, name)
            TWT.threatsFrames[index]:Show()

        end

    end

    if TWT_CONFIG.tankMode then

        _G['TMEF1']:Hide()
        _G['TMEF2']:Hide()
        _G['TMEF3']:Hide()
        _G['TMEF4']:Hide()
        _G['TMEF5']:Hide()

        _G['TWTMainTankModeWindow']:SetHeight(0)

        local tmCount = 0
        for _ in next, TWT.tankModeThreats do tmCount = tmCount + 1 end
        if tmCount > 1 then

            local i = 0
            for guid, data in next, TWT.tankModeThreats do

                i = i + 1
                if i > 5 then
                    break
                end
                _G['TWTMainTankModeWindow']:SetHeight(i * 25 + TWT.tankTitleHeight())

                _G['TMEF' .. i .. 'Target']:SetText(data.creature)
                _G['TMEF' .. i .. 'Player']:SetText(TWT.classColors[TWT.getClass(data.name)].c .. data.name)
                _G['TMEF' .. i .. 'Perc']:SetText(TWT.round(data.perc) .. '%')
                _G['TMEF' .. i .. 'TargetButton']:SetID(guid)
                _G['TMEF' .. i]:SetPoint("TOPLEFT", _G["TWTMainTankModeWindow"], "TOPLEFT", 0, -TWT.tankTitleHeight() - (i - 1) * 25)

                _G['TMEF' .. i .. 'RaidTargetIcon']:Hide()

                if data.perc >= 0 and data.perc < 50 then
                    _G['TMEF' .. i .. 'BG']:SetVertexColor(data.perc / 50, 1, 0, 0.5)
                else
                    _G['TMEF' .. i .. 'BG']:SetVertexColor(1, 1 - (data.perc - 50) / 50, 0, 0.5)
                end

                _G['TMEF' .. i]:Show()

            end

        else
            _G['TWTMainTankModeWindow']:Hide()
        end
    else
        _G['TWTMainTankModeWindow']:Hide()
    end
    TWT.applyVisibility()
end

function Module.SetColumnLabels()
    _G['TWTMain']:SetWidth(TWT.windowStartWidth - 70 - 70 - 70)

    TWT.nameLimit = 5

    if TWT_CONFIG.colPerc then
        _G['TWTMainPercLabel']:Show()
        _G['TWTMain']:SetWidth(_G['TWTMain']:GetWidth() + 70)
        TWT.nameLimit = TWT.nameLimit + 8
    else
        _G['TWTMainPercLabel']:Hide()
    end

    if TWT_CONFIG.colThreat then
        _G['TWTMain']:SetWidth(_G['TWTMain']:GetWidth() + 70)
        TWT.nameLimit = TWT.nameLimit + 8

        if TWT_CONFIG.colPerc then
            _G['TWTMainThreatLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70 - 5, -21)
        else
            _G['TWTMainThreatLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10, -21)
        end

        _G['TWTMainThreatLabel']:Show()
    else
        _G['TWTMainThreatLabel']:Hide()
    end

    if TWT_CONFIG.colTPS then
        _G['TWTMain']:SetWidth(_G['TWTMain']:GetWidth() + 70)
        TWT.nameLimit = TWT.nameLimit + 8

        if TWT_CONFIG.colThreat then
            if TWT_CONFIG.colPerc then
                _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70 - 70, -21)
            else
                _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70, -21)
            end
        elseif TWT_CONFIG.colPerc then
            _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70, -21)
        else
            _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], 'TOPRIGHT', -10, -21)
        end

        _G['TWTMainTPSLabel']:Show()
    else
        _G['TWTMainTPSLabel']:Hide()
    end

    if TWT.nameLimit < 14 then
        TWT.nameLimit = 14
    end

    if _G['TWTMain']:GetWidth() < 190 then
        _G['TWTMain']:SetWidth(190)
    end

    TWT.windowWidth = _G['TWTMain']:GetWidth()

    TWT.setMinMaxResize()
end

function Module.SetMinMaxResize()
    TWT.applyWindowDimensions()
end

function Module.SetBarLabels(perc, threat, tps)

    if TWT_CONFIG.colPerc then
        perc:Show()
    else
        perc:Hide()
    end

    if TWT_CONFIG.colThreat then

        if TWT_CONFIG.colPerc then
            threat:SetPoint('RIGHT', -10 - 70 + 4, 0)
        else
            threat:SetPoint('RIGHT', -10 + 4, 0)
        end

        threat:Show()
    else
        threat:Hide()
    end

    if TWT_CONFIG.colTPS then

        if TWT_CONFIG.colThreat then
            if TWT_CONFIG.colPerc then
                tps:SetPoint('RIGHT', -10 - 70 - 70 + 4, 0)
            else
                tps:SetPoint('RIGHT', -10 - 70 + 4, 0)
            end
        elseif TWT_CONFIG.colPerc then
            tps:SetPoint('RIGHT', -10 - 70 + 4, 0)
        else
            tps:SetPoint('RIGHT', -10 + 4, 0)
        end

        tps:Show()
    else
        tps:Hide()
    end

end

function Module.UnitNameForTitle(name, limit)
    limit = limit or TWT.nameLimit
    if __strlen(name) > limit then
        return __substr(name, 1, limit) .. ' '
    end
    return name
end

function Module.TargetRaidIcon(iconIndex)

    for i = 1, GetNumRaidMembers() do
        if TWT.targetRaidSymbolFromUnit("raid" .. i, iconIndex) then
            return true
        end
    end
    for i = 1, GetNumPartyMembers() do
        if TWT.targetRaidSymbolFromUnit("party" .. i, iconIndex) then
            return true
        end
    end
    if TWT.targetRaidSymbolFromUnit("player", iconIndex) then
        return true
    end
    return false
end

function Module.UpdateTitleBarText(text)
    if not text then
        text = TWT.addonName .. ' |cffabd473v' .. TWT.addonVer
    end
    -- Inline colors would override the user's selected text color.
    text = string.gsub(text, '|c%x%x%x%x%x%x%x%x', '')
    text = string.gsub(text, '|r', '')
    _G['TWTMainTitle']:SetText(text)
    if TWT_CONFIG and TWT_CONFIG.appearance then TWT.applyTitleAppearance() end
end

function Module.UpdateWithAddon()

    local rosterList = ''
    local i = 0
    for n, data in next, TWT.addonStatus do
        i = i + 1
        rosterList = rosterList .. TWT.classColors[data['class']].c .. n .. __repeat(' ', 12 - __strlen(n)) .. ' ' .. data['v'] .. ' |cff888888'
        if i < 4 then
            rosterList = rosterList .. '| '
        end
        if i == 4 then
            rosterList = rosterList .. '\n'
            i = 0
        end
    end
    _G['TWTWithAddonListText']:SetText(rosterList)
    _G['TWTWithAddonListTitle']:SetText('Addon Raid Status ' .. TWT.withAddon .. '/' .. GetNumRaidMembers())
end

function Module.CreateAnimator()
    TWT.barAnimator = CreateFrame('Frame')
    TWT.barAnimator:Hide()
    TWT.barAnimator.frames = {}

    function TWT.barAnimator:animateTo(index, perc, instant)
      local frameName = "TWThreat"..index.."BG"
      local bar = _G[frameName]
      if not bar then return end

      if perc == nil then
        -- stop animating this bar
        self.frames[frameName] = nil
        return
      end

      -- compute the absolute target width in pixels
      local maxW = TWT.windowWidth - 2
      local targetW = math.floor(maxW * math.min(perc,100) / 100 + 0.5)

      if instant then
        bar:SetWidth(targetW)
        self.frames[frameName] = nil
      else
        -- store the new target
        self.frames[frameName] = targetW
      end
    end

    TWT.barAnimator:SetScript("OnShow", function()
      this.frames = {}
    end)

    TWT.barAnimator:SetScript("OnUpdate", function()
      -- smoothing factor: how quickly bars chase their target (higher = snappier)
      local SMOOTHING = 6
      local elapsed = arg1

      for frameName, targetW in pairs(this.frames) do
        local bar = _G[frameName]
        if bar then
          local current = bar:GetWidth()
          local diff = targetW - current
          if diff ~= 0 then
            -- move a fraction of the remaining distance
            local step = diff * math.min(1, SMOOTHING * elapsed)
            bar:SetWidth(current + step)
          end
          -- if we're within 1px, snap and clear
          if math.abs(diff) < 1 then
            bar:SetWidth(targetW)
            this.frames[frameName] = nil
          end
        else
          this.frames[frameName] = nil
        end
      end
    end)

    end
