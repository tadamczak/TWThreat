local globals = _G or getfenv()
local Provider = {}
globals.TWT.Services.ThreatReadService = Provider

-- Screens receive values, never the owner's records or mutable sort buffer.
-- Explicit iterators preserve Lua 5.0 next order without per-read copies.
function Provider.Create(dependencies)
    local reader = {}
    local function model() return dependencies.getThreat().GetState() end

    function reader.GetPlayerName() return model().name end
    function reader.GetPlayerClass() return model().class end
    function reader.GetTankName() return model().tankName end
    function reader.GetRole(name) return model().roles[name] end
    function reader.HasThreats() return next(model().threats) ~= nil end
    function reader.GetPeerCount() return dependencies.getRoster().withAddon end

    function reader.GetThreat(name)
        local row = model().threats[name]
        if row then return true, row.threat, row.perc, row.tps, row.class, row.tank, row.melee end
    end

    function reader.GetSortedEntry(index)
        local sorted = model().cachedSort
        local row = sorted and sorted[index]
        if row then return row.name, row.perc, row.threat, row.tps end
    end

    function reader.NextTankMode(previousKey)
        local key, row = next(model().tankModeThreats, previousKey)
        if key then return key, row.creature, row.name, row.perc end
    end

    function reader.NextPeer(previousKey)
        local name, row = next(dependencies.getRoster().addonStatus, previousKey)
        if name then return name, row.class, row.status, row.version end
    end

    return reader
end
