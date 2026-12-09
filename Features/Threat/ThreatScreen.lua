local _G = _G or getfenv()
local Module = {}
_G.TWT.Features.ThreatScreen = Module
local settings, reader, constants, format, skins, client
local view = { windowWidth = 300, nameLimit = 30, barCache = {}, threatsFrames = {} }
local rowData = {}
local __repeat, __strlen, __substr = string.rep, string.len, string.sub

function Module.Bind(dependencies)
    settings, reader, constants = dependencies.settings, dependencies.reader, dependencies.constants
    format, skins, client = dependencies.format, dependencies.skins, dependencies.client
end

function Module.GetViewState() return view end
function Module.GetWindowWidth() return view.windowWidth end
function Module.GetNameLimit() return view.nameLimit end
function Module.GetBar(index) return view.barCache[index] end
function Module.GetAnimator() return view.barAnimator end
function Module.GetWindowSize() return _G.TWTMain:GetWidth(), _G.TWTMain:GetHeight() end

function Module.SetFrameLevels()
    _G.TWTMain:SetFrameLevel(50)
    local children = { _G.TWTMain:GetChildren() }
    for _, child in pairs(children) do child:SetFrameLevel(51) end
end

function Module.SetLockTexture(locked)
    _G.TWTMainLockButton:SetNormalTexture('Interface\\addons\\TWThreat\\images\\icon_' .. (locked and 'locked' or 'unlocked'))
end

function Module.InitializePresentation()
    local config = settings.Get()
    Module.SetLockTexture(config.lock)
    _G.TWTMain:SetHeight(config.barHeight * config.visibleBars + (config.labelRow and 40 or 20))
    local color = constants.classColors[reader.GetPlayerClass()]
    _G.TWTMainTitleBG:SetVertexColor(color.r, color.g, color.b)
    _G.TWTMainTankModeWindowTitleBG:SetVertexColor(color.r, color.g, color.b)
end

function Module.SetLabelsVisible()
    local config = settings.Get()
    if config.labelRow then
        _G.TWTMainBarsBG:SetPoint('TOPLEFT', 1, -40)
        _G.TWTMainNameLabel:Show()
    else
        _G.TWTMainBarsBG:SetPoint('TOPLEFT', 1, -20)
        _G.TWTMainNameLabel:Hide()
        _G.TWTMainTPSLabel:Hide()
        _G.TWTMainThreatLabel:Hide()
        _G.TWTMainPercLabel:Hide()
    end
end

function Module.SetStickControlsVisible(visible)
    for _, side in {'Top', 'Right', 'Bottom', 'Left'} do
        local button = _G['TWTMainTankModeWindowStick' .. side .. 'Button']
        if visible then button:Show() else button:Hide() end
    end
end

function Module.ApplyTankStick(to)
    local config = settings.Get()
    to = to or config.tankModeStick
    if to == 'Top' then
        _G.TWTMainTankModeWindow:ClearAllPoints()
        _G.TWTMainTankModeWindow:SetPoint('BOTTOMLEFT', _G.TWTMain, 'TOPLEFT', 0, 1)
    elseif to == 'Right' then
        _G.TWTMainTankModeWindow:ClearAllPoints()
        _G.TWTMainTankModeWindow:SetPoint('TOPLEFT', _G.TWTMain, 'TOPRIGHT', 1, 0)
    elseif to == 'Bottom' then
        _G.TWTMainTankModeWindow:ClearAllPoints()
        _G.TWTMainTankModeWindow:SetPoint('TOPLEFT', _G.TWTMain, 'BOTTOMLEFT', 0, -1)
    elseif to == 'Left' then
        _G.TWTMainTankModeWindow:ClearAllPoints()
        _G.TWTMainTankModeWindow:SetPoint('TOPRIGHT', _G.TWTMain, 'TOPLEFT', -1, 0)
    end
end

function Module.SetScalePreservingPosition(scale)
    local x, y = _G.TWTMain:GetLeft(), _G.TWTMain:GetTop()
    local sx, sy = _G.TWTMainTankModeWindow:GetLeft(), _G.TWTMainTankModeWindow:GetTop()
    local s, ss = _G.TWTMain:GetEffectiveScale(), _G.TWTMainTankModeWindow:GetEffectiveScale()
    local posX, posY, sposX, sposY
    if x and y and s then posX, posY = x * s, y * s end
    if sx and sy and ss then sposX, sposY = sx * ss, sy * ss end
    _G.TWTMain:SetScale(scale)
    _G.TWTMainTankModeWindow:SetScale(scale)
    s, ss = _G.TWTMain:GetEffectiveScale(), _G.TWTMainTankModeWindow:GetEffectiveScale()
    posX, posY, sposX, sposY = posX / s, posY / s, sposX / ss, sposY / ss
    _G.TWTMain:ClearAllPoints()
    _G.TWTMainTankModeWindow:ClearAllPoints()
    _G.TWTMain:SetPoint('TOPLEFT', UIParent, 'BOTTOMLEFT', posX, posY)
    _G.TWTMainTankModeWindow:SetPoint('TOPLEFT', UIParent, 'BOTTOMLEFT', sposX, sposY)
end

function Module.BeginResize() _G.TWTMain:SetAlpha(0.4) end

function Module.DefaultWindowPoint()
    return {"CENTER", "UIParent", "BOTTOMLEFT", unpack({UIParent:GetCenter()})}
end

function Module.RestoreWindowPoint()
    local config = settings.Get()
    _G.TWTMain:ClearAllPoints()
    _G.TWTMain:SetPoint(unpack(config.windowPoint))
end

function Module.SetWindowAlpha(alpha)
    _G.TWTMain:SetAlpha(alpha)
end

function Module.SetDebugVisible(visible)
    if visible then _G.pps:Show() else _G.pps:Hide() end
end

function Module.SetMainVisible(visible)
    if visible then _G.TWTMain:Show()
    else _G.TWTMain:Hide(); Module.StopAnimation() end
end
function Module.IsMainVisible() return _G.TWTMain:IsVisible() end
function Module.IsTankVisible() return _G.TWTMainTankModeWindow:IsVisible() end

function Module.SetTankVisible(visible)
    if visible then _G.TWTMainTankModeWindow:Show() else _G.TWTMainTankModeWindow:Hide() end
end

function Module.ShowPeerVersions()
    _G.TWTWithAddonList:Show()
end

function Module.StartAnimation()
    if Module.IsMainVisible() and next(view.barAnimator.frames) then
        view.barAnimator:SetScript('OnUpdate', view.animationUpdate)
        view.barAnimator:Show()
    end
end

function Module.StopAnimation()
    view.barAnimator:Hide()
    view.barAnimator:SetScript('OnUpdate', nil)
    for key in pairs(view.barAnimator.frames) do view.barAnimator.frames[key] = nil end
end

local function layoutColumn(label, width, offset, header, enabled)
    label:ClearAllPoints()
    if header then
        label:SetPoint('TOPRIGHT', _G.TWTMain, 'TOPRIGHT', -offset, -Module.TitleHeight() - 1)
    else
        label:SetPoint('RIGHT', -offset, 0)
    end
    label:SetWidth(width)
    return enabled and (offset + width) or offset
end

function Module.TitleHeight()
    local config = settings.Get()
    return math.max(20, ((config.appearance and config.appearance.headerFontSize) or 12) + 4)
end

function Module.TankTitleHeight()
    return math.max(23, Module.TitleHeight())
end

function Module.HeaderHeight()
    local config = settings.Get()
    if config.appearance and config.appearance.hideHeader then return 0 end
    return Module.TitleHeight() + (config.labelRow and 20 or 0)
end

function Module.ApplyWindowDimensions(width, height)
    local config = settings.Get()
    view.windowWidth = width
    _G['TWTMain']:SetWidth(width)
    _G['TWTMain']:SetHeight(height)
    _G['TWTMain']:SetMinResize(190, 80)
    _G['TWTMain']:SetMaxResize(800, 600)
    _G['TWTMainTitleBG']:SetHeight(Module.TitleHeight())
    _G['TWTMainTitle']:SetHeight(Module.TitleHeight())
    _G['TWTMainTitle']:SetWidth(width - 64)
    local hidden = config.appearance and config.appearance.hideHeader
    local headerParts = {'TitleBG', 'Title', 'LockButton', 'SettingsButton', 'CloseButton'}
    for _, suffix in headerParts do
        local part = _G['TWTMain' .. suffix]
        if hidden then part:Hide() else part:Show() end
    end
    for _, suffix in {'NameLabel', 'TPSLabel', 'ThreatLabel', 'PercLabel'} do
        local show = not hidden and config.labelRow
        if suffix == 'TPSLabel' then show = show and config.colTPS end
        if suffix == 'ThreatLabel' then show = show and config.colThreat end
        if suffix == 'PercLabel' then show = show and config.colPerc end
        if show then _G['TWTMain' .. suffix]:Show() else _G['TWTMain' .. suffix]:Hide() end
    end
    _G['TWTMainBarsBG']:SetPoint('TOPLEFT', 1, -Module.HeaderHeight())
    Module.LayoutLabels()
end

function Module.LayoutLabels(perc, threat, tps, name)
    local config = settings.Get()
    local count = (config.colTPS and 1 or 0) + (config.colThreat and 1 or 0)
            + (config.colPerc and 1 or 0)
    local available = view.windowWidth - config.barHeight - 12
    local nameWidth = count > 0 and math.max(50, available * 0.4) or available
    local columnWidth = count > 0 and (available - nameWidth) / count or 0
    local offset = 5
    if not perc then
        perc, threat, tps, name = _G.TWTMainPercLabel, _G.TWTMainThreatLabel,
                _G.TWTMainTPSLabel, _G.TWTMainNameLabel
    end
    local header = name == _G.TWTMainNameLabel
    offset = layoutColumn(perc, columnWidth, offset, header, config.colPerc)
    offset = layoutColumn(threat, columnWidth, offset, header, config.colThreat)
    layoutColumn(tps, columnWidth, offset, header, config.colTPS)
    name:SetWidth(nameWidth)
    if header then name:SetPoint('TOPLEFT', 5, -Module.TitleHeight()) end
end

function Module.HideThreatFrames(force)
    if reader.HasThreats() or force then
        Module.StopAnimation()
        for name in next, view.threatsFrames do
            view.threatsFrames[name]:Hide()
        end
    end
end

function Module.UpdateDiagnostics(diagnostics)
    local config = settings.Get()
    if config.debug then
        _G.pps:SetText('Traffic: ' .. format.Round((diagnostics.totalPackets / (client.GetTime() - diagnostics.timeStart)) * 10) / 10
                .. 'packets/s (' .. format.Round(diagnostics.totalData / (client.GetTime() - diagnostics.timeStart)) .. ' cps)'
                .. format.Round(diagnostics.uiUpdates / (client.GetTime() - diagnostics.timeStart)) .. ' ups ')
        _G.pps:Show()
    else
        _G.pps:Hide()
    end
end

function Module.UpdateUI(instant)
    local config = settings.Get()
    local index = 0
    local playerName, tankName = reader.GetPlayerName(), reader.GetTankName()
    local hasOwn, ownThreat, ownPercent = reader.GetThreat(playerName)
    Module.StopAnimation()

    -- check if font changed since last apply
    local fontChanged = view.lastAppliedFont ~= config.font
    if fontChanged then
        view.lastAppliedFont = config.font
        view.lastFontPath = "Interface\\addons\\TWThreat\\fonts\\" .. config.font .. ".ttf"
    end

    local sortedIndex = 0
    while true do
        sortedIndex = sortedIndex + 1
        local name = reader.GetSortedEntry(sortedIndex)
        if not name then break end
        local exists, threat, percent, tps, class, tank, melee = reader.GetThreat(name)
        local data = rowData
        data.threat, data.perc, data.tps, data.class, data.tank, data.melee = threat, percent, tps, class, tank, melee

        if exists and hasOwn and index < config.visibleBars then

            index = index + 1
            local bc = view.barCache[index]
            local newBar = false
            if not view.threatsFrames[index] then
                newBar = true
                view.threatsFrames[index] = CreateFrame('Frame', 'TWThreat' .. index, _G["TWTMain"], 'TWThreat')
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
                view.barCache[index] = bc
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
                view.barCache[index] = bc
            end

            bc.frame:SetAlpha(config.combatAlpha)
            bc.frame:SetWidth(view.windowWidth - 2)

            if fontChanged or newBar then
                bc.nameFs:SetFont(view.lastFontPath, 15, "OUTLINE")
                bc.tpsFs:SetFont(view.lastFontPath, 15, "OUTLINE")
                bc.threatFs:SetFont(view.lastFontPath, 15, "OUTLINE")
                bc.percFs:SetFont(view.lastFontPath, 15, "OUTLINE")
            end

            bc.frame:SetHeight(config.barHeight - 1)
            bc.bg:SetHeight(config.barHeight - 2)

            view.threatsFrames[index]:ClearAllPoints()
            view.threatsFrames[index]:SetPoint("TOPLEFT", _G["TWTMain"], "TOPLEFT", 0,
                    -Module.HeaderHeight() +
                            config.barHeight - 1 - index * config.barHeight)


            -- icons
            bc.agro:Hide()
            bc.role:Show()
            if name ~= constants.AGRO then

                bc.role:SetWidth(config.barHeight - 2)
                bc.role:SetHeight(config.barHeight - 2)
                bc.nameFs:SetPoint('LEFT', bc.role, 'RIGHT', 1 + (config.barHeight / 15), -1)
                local role = reader.GetRole(name)
                if role then
                    bc.role:SetTexture('Interface\\Icons\\' .. role)
                    bc.role:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                    bc.role:Show()
                else
                    bc.role:SetTexture('Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes')
                    bc.role:SetTexCoord(unpack(constants.classCoords[data.class]))
                end

            else
                bc.agro:Show()
                bc.role:Hide()
            end


            -- tps
            bc.tpsFs:SetText(data.tps)

            -- labels
            Module.SetBarLabels(bc.percFs, bc.threatFs, bc.tpsFs)
            Module.LayoutLabels(bc.percFs, bc.threatFs, bc.tpsFs, bc.nameFs)

            -- perc
            bc.percFs:SetText(format.Round(data.perc) .. '%')

            if playerName ~= tankName and name == constants.AGRO then
                bc.percFs:SetText(100 - format.Round(ownPercent) .. '%')
            end

            -- name
            bc.nameFs:SetText(name)

            -- bar width and color
            local color = constants.classColors[data.class]

            if name == playerName then
                bc.threatFs:SetText(format.FormatNumber(data.threat))

                if data.perc == 0 then view.barAnimator:animateTo(index, empty) else view.barAnimator:animateTo(index, data.perc, instant) end

            elseif name == constants.AGRO then

                view.barAnimator:animateTo(index, nil)

                bc.bg:SetWidth(view.windowWidth - 2)
                bc.threatFs:SetText('+' .. format.FormatNumber(data.threat - ownThreat))

                local colorLimit = 50

                if ownPercent >= 0 and ownPercent < colorLimit then
                    bc.bg:SetVertexColor(ownPercent / colorLimit, 1, 0, 0.9)
                elseif ownPercent >= colorLimit then
                    bc.bg:SetVertexColor(1, 1 - (ownPercent - colorLimit) / colorLimit, 0, 0.9)
                end

                if tankName == playerName then
                    bc.bg:SetVertexColor(1, 0, 0, 1)
                    bc.percFs:SetText('')
                end

            else

                view.barAnimator:animateTo(index, data.perc, instant)

                bc.threatFs:SetText(format.FormatNumber(data.threat))
                bc.bg:SetVertexColor(color.r, color.g, color.b, 0.9)
            end

            if data.tank then

                view.barAnimator:animateTo(index, 100, true)

            end

            if name == playerName then
                bc.bg:SetVertexColor(1, 0.2, 0.2, 1)
            end

            skins.ApplyBarAppearance(bc, data, name, view.lastFontPath)
            view.threatsFrames[index]:Show()

        end

    end

end

function Module.UpdateTankMode()
    for i = 1, 5 do _G['TMEF' .. i]:Hide() end
    _G['TWTMainTankModeWindow']:SetHeight(0)
    local i = 0
    local guid, creature, name, percent = reader.NextTankMode()
    while guid do
        i = i + 1
        if i > 5 then break end
        _G['TWTMainTankModeWindow']:SetHeight(i * 25 + Module.TankTitleHeight())
        _G['TMEF' .. i .. 'Target']:SetText(creature)
        _G['TMEF' .. i .. 'Player']:SetText(constants.classColors[client.GetClass(name)].c .. name)
        _G['TMEF' .. i .. 'Perc']:SetText(format.Round(percent) .. '%')
        _G['TMEF' .. i .. 'TargetButton']:SetID(guid)
        _G['TMEF' .. i]:SetPoint("TOPLEFT", _G["TWTMainTankModeWindow"], "TOPLEFT", 0, -Module.TankTitleHeight() - (i - 1) * 25)
        _G['TMEF' .. i .. 'RaidTargetIcon']:Hide()
        if percent >= 0 and percent < 50 then
            _G['TMEF' .. i .. 'BG']:SetVertexColor(percent / 50, 1, 0, 0.5)
        else
            _G['TMEF' .. i .. 'BG']:SetVertexColor(1, 1 - (percent - 50) / 50, 0, 0.5)
        end
        _G['TMEF' .. i]:Show()
        guid, creature, name, percent = reader.NextTankMode(guid)
    end
end

function Module.SetColumnLabels()
    local config = settings.Get()
    _G['TWTMain']:SetWidth(constants.windowStartWidth - 70 - 70 - 70)

    view.nameLimit = 5

    if config.colPerc then
        _G['TWTMainPercLabel']:Show()
        _G['TWTMain']:SetWidth(_G['TWTMain']:GetWidth() + 70)
        view.nameLimit = view.nameLimit + 8
    else
        _G['TWTMainPercLabel']:Hide()
    end

    if config.colThreat then
        _G['TWTMain']:SetWidth(_G['TWTMain']:GetWidth() + 70)
        view.nameLimit = view.nameLimit + 8

        if config.colPerc then
            _G['TWTMainThreatLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70 - 5, -21)
        else
            _G['TWTMainThreatLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10, -21)
        end

        _G['TWTMainThreatLabel']:Show()
    else
        _G['TWTMainThreatLabel']:Hide()
    end

    if config.colTPS then
        _G['TWTMain']:SetWidth(_G['TWTMain']:GetWidth() + 70)
        view.nameLimit = view.nameLimit + 8

        if config.colThreat then
            if config.colPerc then
                _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70 - 70, -21)
            else
                _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70, -21)
            end
        elseif config.colPerc then
            _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], -10 - 70, -21)
        else
            _G['TWTMainTPSLabel']:SetPoint('TOPRIGHT', _G['TWTMain'], 'TOPRIGHT', -10, -21)
        end

        _G['TWTMainTPSLabel']:Show()
    else
        _G['TWTMainTPSLabel']:Hide()
    end

    if view.nameLimit < 14 then
        view.nameLimit = 14
    end

    if _G['TWTMain']:GetWidth() < 190 then
        _G['TWTMain']:SetWidth(190)
    end

    view.windowWidth = _G['TWTMain']:GetWidth()

    Module.SetMinMaxResize()
end

function Module.SetMinMaxResize()
    _G.TWTMain:SetMinResize(190, 80)
    _G.TWTMain:SetMaxResize(800, 600)
end

function Module.SetBarLabels(perc, threat, tps)
    local config = settings.Get()

    if config.colPerc then
        perc:Show()
    else
        perc:Hide()
    end

    if config.colThreat then

        if config.colPerc then
            threat:SetPoint('RIGHT', -10 - 70 + 4, 0)
        else
            threat:SetPoint('RIGHT', -10 + 4, 0)
        end

        threat:Show()
    else
        threat:Hide()
    end

    if config.colTPS then

        if config.colThreat then
            if config.colPerc then
                tps:SetPoint('RIGHT', -10 - 70 - 70 + 4, 0)
            else
                tps:SetPoint('RIGHT', -10 - 70 + 4, 0)
            end
        elseif config.colPerc then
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
    limit = limit or view.nameLimit
    if __strlen(name) > limit then
        return __substr(name, 1, limit) .. ' '
    end
    return name
end

function Module.TargetRaidIcon(iconIndex)
    return client.TargetRaidIcon(iconIndex)
end

function Module.UpdateTitleBarText(text)
    local config = settings.Get()
    if not text then
        text = constants.addonName .. ' |cffabd473v' .. constants.addonVer
    end
    -- Inline colors would override the user's selected text color.
    text = string.gsub(text, '|c%x%x%x%x%x%x%x%x', '')
    text = string.gsub(text, '|r', '')
    _G['TWTMainTitle']:SetText(text)
    if settings.Get() and config.appearance then skins.ApplyTitleAppearance() end
end

function Module.UpdateWithAddon()

    local rosterList = ''
    local i = 0
    local n, class, status, version = reader.NextPeer()
    while n do
        i = i + 1
        local versionText = '|cff888888   -   '
        if status == 'offline' then versionText = '|cffff0000offline' end
        if status == 'received' then
            local incomingVersion, currentVersion = format.ParseVersion(version), format.ParseVersion(constants.addonVer)
            local color = ''
            if incomingVersion == currentVersion then color = constants.classColors.hunter.c end
            if incomingVersion < currentVersion then color = '|cffff1111' end
            if incomingVersion + 1 == currentVersion then color = '|cffff8810' end
            versionText = '    ' .. color .. version
        end
        rosterList = rosterList .. constants.classColors[class].c .. n .. __repeat(' ', 12 - __strlen(n)) .. ' ' .. versionText .. ' |cff888888'
        if i < 4 then
            rosterList = rosterList .. '| '
        end
        if i == 4 then
            rosterList = rosterList .. '\n'
            i = 0
        end
        n, class, status, version = reader.NextPeer(n)
    end
    _G['TWTWithAddonListText']:SetText(rosterList)
    _G['TWTWithAddonListTitle']:SetText('Addon Raid Status ' .. reader.GetPeerCount() .. '/' .. client.GetRaidCount())
end

function Module.CreateAnimator()
    view.barAnimator = CreateFrame('Frame')
    view.barAnimator:Hide()
    view.barAnimator.frames = {}

    function view.barAnimator:animateTo(index, perc, instant)
      local frameName = "TWThreat"..index.."BG"
      local bar = _G[frameName]
      if not bar then return end

      if perc == nil then
        -- stop animating this bar
        self.frames[frameName] = nil
        if not next(self.frames) then Module.StopAnimation() end
        return
      end

      -- compute the absolute target width in pixels
      local maxW = view.windowWidth - 2
      local targetW = math.floor(maxW * math.min(perc,100) / 100 + 0.5)

      if instant or not Module.IsMainVisible() or math.abs(bar:GetWidth() - targetW) < 1 then
        bar:SetWidth(targetW)
        self.frames[frameName] = nil
        if not next(self.frames) then Module.StopAnimation() end
      else
        -- store the new target
        self.frames[frameName] = targetW
        Module.StartAnimation()
      end
    end

    view.animationUpdate = function()
      if not Module.IsMainVisible() then Module.StopAnimation(); return end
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
      if not next(this.frames) then Module.StopAnimation() end
    end

    end
