local globals = _G or getfenv()
local Provider = {}
globals.TWT.Services.ThreatRosterService = Provider
function Provider.Create(identity, dependencies)
    local client = dependencies.client
    local state = {name=identity.name, class=identity.class, classes={}, relayTo={}, spec={}, units={}, addonStatus={}, withAddon=0}
    local service = {}
    local __lower, __getn = string.lower, table.getn
    local twtdebug = dependencies.debug
    function service.GetState() return state end
    function service.BindUnits(units) state.units = units end
    function service.RecordPeerVersion(name, version)
        if not state.addonStatus[name] then return false end
        state.addonStatus[name].version = version
        state.addonStatus[name].status = 'received'
        state.withAddon = state.withAddon + 1
        return true
    end
    function service.UpdateUnit(guid)
        if string.sub(guid,3,3) ~= 'F' then return end
        local lowId = tonumber(string.sub(guid,-4),16)
        if not lowId then return end
        for low, whole in pairs(state.units) do
            if not client.UnitExists(whole) then dependencies.setUnit(low, nil) end
        end
        dependencies.setUnit(lowId, guid)
    end
    function service.GetClass(name)
        return state.classes[name] or 'priest'
    end

    function service.GetClasses()
        if dependencies.getChannel() == 'RAID' then
            for i = 0, client.GetNumRaidMembers() do
                if client.GetRaidRosterInfo(i) then
                    local name = client.GetRaidRosterInfo(i)
                    local _, raidCls = client.UnitClass('raid' .. i)
                    state.classes[name] = __lower(raidCls)
                end
            end
        end
        if dependencies.getChannel() == 'PARTY' then
            if client.GetNumPartyMembers() > 0 then
                for i = 1, client.GetNumPartyMembers() do
                    if client.UnitName('party' .. i) and client.UnitClass('party' .. i) then
                        local name = client.UnitName('party' .. i)
                        local _, raidCls = client.UnitClass('party' .. i)
                        state.classes[name] = __lower(raidCls)
                    end
                end
            end
        end
        twtdebug('classes saved')
        return true
    end

    function service.CheckRelay()

        if client.GetNumRaidMembers() == 0 and client.GetNumPartyMembers() == 0 then
            return false
        end

        if __getn(state.relayTo) == 0 then
            return false
        end

        -- in raid
        if dependencies.getChannel() == 'RAID' and client.GetNumRaidMembers() > 0 then
            for index, name in state.relayTo do
                local found = false
                for i = 0, client.GetNumRaidMembers() do
                    if client.GetRaidRosterInfo(i) and client.UnitName('raid' .. i) == name then
                        found = true
                    end
                end
                if not found then
                    state.relayTo[index] = nil
                    twtdebug(name .. ' removed from relay')
                end
            end
        end
        if dependencies.getChannel() == 'PARTY' and client.GetNumPartyMembers() > 0 then
            for index, name in state.relayTo do
                local found = false
                for i = 1, client.GetNumPartyMembers() do
                    if client.UnitName('party' .. i) == name then
                        found = true
                    end
                end
                if not found then
                    state.relayTo[index] = nil
                    twtdebug(name .. ' removed from relay')
                end
            end
        end

        if __getn(state.relayTo) == 0 then
            return false
        end

        return true
    end

    function service.TargetFromName(name)
        if name == state.name then
            return 'target'
        end
        if dependencies.getChannel() == 'RAID' then
            for i = 0, client.GetNumRaidMembers() do
                if client.GetRaidRosterInfo(i) then
                    local n = client.GetRaidRosterInfo(i)
                    if n == name then
                        return 'raid' .. i
                    end
                end
            end
        end
        if dependencies.getChannel() == 'PARTY' then
            if client.GetNumPartyMembers() > 0 then
                for i = 1, client.GetNumPartyMembers() do
                    if client.UnitName('party' .. i) then
                        if name == client.UnitName('party' .. i) then
                            return 'party' .. i
                        end
                    end
                end
            end
        end

        return 'target'
    end

    function service.GetRoleTexture()
        state.spec = {}
        for t = 1, client.GetNumTalentTabs() do
            state.spec[t] = {
                talents = 0,
                texture = ''
            }
            for i = 1, client.GetNumTalents(t) do
                local _, _, _, _, currRank = client.GetTalentInfo(t, i);
                state.spec[t].talents = state.spec[t].talents + currRank
            end
        end

        local specIndex = 1
        local getTab = client.GetSpellTabInfo
        for i = 2, 4 do
            local name, texture = getTab(i);
            if name and texture then
                state.spec[specIndex].name = name
                texture = dependencies.split(texture, '\\')
                texture = texture[__getn(texture)]
                state.spec[specIndex].texture = texture
                specIndex = specIndex + 1
            end
        end

        local sendTex = state.spec[1].texture
        if state.spec[2].talents > state.spec[1].talents and state.spec[2].talents > state.spec[3].talents then
            sendTex = state.spec[2].texture
        end
        if state.spec[3].talents > state.spec[1].talents and state.spec[3].talents > state.spec[2].talents then
            sendTex = state.spec[3].texture
        end

        if state.class == 'warrior' and __lower(sendTex) == 'ability_rogue_eviscerate' then
            sendTex = 'ability_warrior_savageblow' --ms
        end

        return sendTex
    end

    function service.ResetPeerStatus()
        state.withAddon = 0
        state.addonStatus = {}
        for i = 0, client.GetNumRaidMembers() do
            if client.GetRaidRosterInfo(i) then
                local n, _, _, _, _, _, z = client.GetRaidRosterInfo(i);
                local _, class = client.UnitClass('raid' .. i)

                state.addonStatus[n] = {
                    ['class'] = __lower(class),
                    status = 'unknown'
                }
                if z == 'Offline' then
                    state.addonStatus[n].status = 'offline'
                end
            end
        end
    end

    return service
end
