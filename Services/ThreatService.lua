local globals = _G or getfenv()
local ThreatService = {}
globals.TWT.Services.ThreatService = ThreatService

local find, sub, strlen = string.find, string.sub, string.len
local parseNumber, pairs, floor = tonumber, pairs, math.floor
local getn, insert, sort = table.getn, table.insert, table.sort

local function clearTable(t)
    for key in pairs(t) do t[key] = nil end
    return t
end

function ThreatService.Split(str, delimiter, reuse)
    local result = reuse or {}
    local n, from = 0, 1
    local delimFrom, delimTo = find(str, delimiter, from, 1, true)
    while delimFrom do
        n = n + 1
        result[n] = sub(str, from, delimFrom - 1)
        from = delimTo + 1
        delimFrom, delimTo = find(str, delimiter, from, true)
    end
    n = n + 1
    result[n] = sub(str, from)
    if reuse then
        local old = n + 1
        while result[old] do
            result[old] = nil
            old = old + 1
        end
    end
    return result
end

function ThreatService.Round(num, numDecimalPlaces)
    local mult = 10 ^ (numDecimalPlaces or 0)
    return floor(num * mult + 0.5) / mult
end

function ThreatService.FormatNumber(n)
    if n < 0 then n = 0 end
    if n < 999 then return ThreatService.Round(n) end
    if n < 999999 then return ThreatService.Round(n / 10) / 100 .. 'K' or 0 end
    return ThreatService.Round(n / 10000) / 100 .. 'M' or 0
end

function ThreatService.Count(t)
    local size = 0
    for _, _ in next, t do size = size + 1 end
    return size
end

function ThreatService.PairsByKeys(t, f)
    local keys = {}
    for key in pairs(t) do insert(keys, key) end
    sort(keys, function(a, b) return a < b end)
    local i = 0
    return function()
        i = i + 1
        if keys[i] == nil then return nil end
        return keys[i], t[keys[i]]
    end
end

function ThreatService.Wipe(src)
    local mt = getmetatable(src) or {}
    if mt.__mode == nil or mt.__mode ~= 'kv' then
        mt.__mode = 'kv'
        src = setmetatable(src, mt)
    end
    return clearTable(src)
end

function ThreatService.Create(state, dependencies)
    local service = {
        FormatNumber = ThreatService.FormatNumber,
        Count = ThreatService.Count,
        Round = ThreatService.Round,
        PairsByKeys = ThreatService.PairsByKeys,
        Wipe = ThreatService.Wipe,
    }
    local sortCache = {}
    function service.GetState() return state end
    function service.SetTankName(name) state.tankName = name end
    function service.SetRole(name, texture) state.roles[name] = texture end
    function service.SetRelay(enabled, targets) state.shouldRelay, state.relayTo = enabled, targets end

    function service.ResetThreats()
        clearTable(state.threats)
        state.cachedSort = nil
    end

    function service.Reset()
        clearTable(state.threats)
        clearTable(state.tankModeThreats)
        clearTable(state.history)
        state.cachedSort = nil
    end

    function service.CalculateTPS(name)
        local data = state.history[name]
        if not data then return 0 end
        local now = dependencies.time()
        for timestamp in next, data do
            if now - timestamp > 10 then data[timestamp] = nil end
        end
        local tps, mean = 0, 0
        for i = 0, 9 do
            local current, previous = data[now - i], data[now - i - 1]
            if current and previous then
                tps = tps + current - previous
                mean = mean + 1
            end
        end
        if mean > 0 and tps > 0 then return service.Round(tps / mean) end
        return 0
    end

    function service.CalculateAggro()
        state.cachedSort = nil
        local tankThreat = 0
        for _, data in next, state.threats do
            if data.tank then
                tankThreat = data.threat
                break
            end
        end
        state.threats[state.AGRO] = {
            class = 'agro',
            threat = 0,
            perc = 100,
            tps = '',
            history = {},
            tank = false,
            melee = false,
        }
        if not state.threats[state.name] then
            dependencies.debug('threats de name is bad')
            return false
        end
        state.threats[state.AGRO].threat = tankThreat * (state.threats[state.name].melee and 1.1 or 1.3)
        if state.threats[state.AGRO].threat == 0 then state.threats[state.AGRO].threat = 1 end
        state.threats[state.AGRO].perc = state.threats[state.name].melee and 110 or 130
    end

    function service.ApplyThreatPacket(packet)
        local playersString = sub(packet, find(packet, state.threatApi) + strlen(state.threatApi), strlen(packet))
        state.cachedSort = nil
        clearTable(state.threats)
        state.tankName = ''

        -- The original parser's late scratch declarations were out of scope here.
        -- Retain fresh split tables until a separately approved optimization.
        local players = ThreatService.Split(playersString, ';')
        for _, data in players do
            local fields = ThreatService.Split(data, ':')
            if fields[1] and fields[2] and fields[3] and fields[4] and fields[5] then
                local player = fields[1]
                local tank = fields[2] == '1'
                local threat = parseNumber(fields[3])
                local percent = parseNumber(fields[4])
                local melee = fields[5] == '1'
                if dependencies.targetName() and not dependencies.targetIsPlayer() and state.shouldRelay then
                    for index, name in state.relayTo do
                        dependencies.debug('relaying to ' .. index .. ' ' .. name)
                    end
                    dependencies.send('TWTRelayV1' ..
                            ':' .. dependencies.targetName() ..
                            ':' .. player ..
                            ':' .. fields[3] ..
                            ':' .. threat ..
                            ':' .. percent ..
                            ':' .. fields[6])
                end
                local timestamp = dependencies.time()
                if state.history[player] then
                    state.history[player][timestamp] = threat
                else
                    state.history[player] = {}
                end
                state.threats[player] = {
                    threat = threat,
                    tank = tank,
                    perc = percent,
                    melee = melee,
                    tps = service.CalculateTPS(player),
                    class = dependencies.getClass(player),
                }
                if tank then state.tankName = player end
            end
        end
        if not state.threats[state.name] then
            -- Numeric flags retain the original zero-threat placeholder behavior.
            state.threats[state.name] = {
                threat = 0,
                tank = 0,
                perc = 0,
                melee = 0,
                tps = 0,
                class = dependencies.playerClass(),
            }
        end
        service.CalculateAggro()
    end

    function service.ApplyTankModePacket(packet)
        local playersString = sub(packet, find(packet, state.tankModeApi) + strlen(state.tankModeApi), strlen(packet))
        clearTable(state.tankModeThreats)
        local players = ThreatService.Split(playersString, ';')
        for _, data in players do
            local fields = ThreatService.Split(data, ':')
            if fields[1] and fields[2] and fields[3] and fields[4] then
                local creature, guid, name = fields[1], fields[2], fields[3]
                local percent = parseNumber(fields[4])
                state.tankModeThreats[guid] = { creature = creature, name = name, perc = percent }
            end
        end
    end

    function service.SortThreats(t)
        local n = 0
        for name, data in pairs(t) do
            n = n + 1
            local entry = sortCache[n]
            if not entry then
                entry = {}
                sortCache[n] = entry
            end
            entry.threat, entry.perc, entry.tps, entry.name = data.threat, data.perc, data.tps, name
        end
        for i = n + 1, getn(sortCache) do sortCache[i] = nil end
        sort(sortCache, function(a, b) return a.perc > b.perc end)
        state.cachedSort = sortCache
        return sortCache
    end

    function service.IterateSorted(t)
        local sorted = state.cachedSort or service.SortThreats(t)
        local i = 0
        return function()
            i = i + 1
            local entry = sorted[i]
            if entry == nil then return nil end
            return entry.name, t[entry.name]
        end
    end

    function service.SortByPercent(t, reverse)
        local sorted = {}
        for name, data in pairs(t) do
            insert(sorted, { threat = data.threat, perc = data.perc, tps = data.tps, name = name })
        end
        if reverse then
            sort(sorted, function(a, b) return a.perc > b.perc end)
        else
            sort(sorted, function(a, b) return a.perc < b.perc end)
        end
        local i = 0
        return function()
            i = i + 1
            if sorted[i] == nil then return nil end
            return sorted[i].name, t[sorted[i].name]
        end
    end

    return service
end
