local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.MessageController = Module
local dependencies, notified = nil, false
function Module.Bind(value) dependencies = value end
function Module.IsUpdateNotified() return notified end

function Module.HandleThreatPacket(packet)
    local d = dependencies
    if d.state.previewActive then
        d.state.previewActive = false
        d.target.Refresh()
    end
    d.threat.ApplyThreatPacket(packet)
    d.presentation.UpdateUI()
end

function Module.ReceiveAddonMessage(prefix, message, channel, sender)
    local d = dependencies
    if string.find(message, d.protocol.threatApi, 1, true) then
        d.diagnostics.totalPackets = d.diagnostics.totalPackets + 1
        d.diagnostics.totalData = d.diagnostics.totalData + string.len(message)
        local now = d.client.GetTime()
        local delta = d.state.lastPacketTime and now - d.state.lastPacketTime or 0
        d.state.lastPacketTime = now
        d.diagnostics.Debug('PACKET dt=' .. math.floor(delta * 1000) .. 'ms [' .. string.len(message) .. ']: ' .. message)
        local packet = message
        if string.find(packet, '#') and string.find(packet, d.protocol.tankModeApi) then
            local parts = d.split(packet, '#')
            if parts[1] and parts[2] then
                packet = parts[1]
                d.threat.ApplyTankModePacket(parts[2])
            end
        end
        return Module.HandleThreatPacket(packet)
    end
    if prefix ~= d.protocol.prefix then return end
    if string.sub(message,1,11) == 'TWTVersion:' and sender ~= d.identity.name then
        if not notified then
            local version = d.split(message, ':')[2]
            local score = d.parseVersion(version)
            if not score then return false end
            if score > d.parseVersion(d.identity.version) then
                d.diagnostics.NewVersion(version)
                notified = true
            end
        end
        return true
    end
    if string.sub(message,1,7) == 'TWT_WHO' then
        local _, version = d.parseVersion(d.identity.version)
        d.client.Send('TWT_ME:' .. assert(version,'Invalid TWThreat version metadata'))
        return true
    end
    if string.sub(message,1,15) == 'TWTRoleTexture:' then
        d.threat.SetRole(sender, d.split(message, ':')[2] or '')
        return true
    end
    if string.sub(message,1,7) == 'TWT_ME:' then
        if not d.roster.GetState().addonStatus[sender] then return false end
        local version = d.split(message, ':')[2]
        if not d.parseVersion(version) then return false end
        d.roster.RecordPeerVersion(sender, version)
        d.screen.UpdateWithAddon()
        return true
    end
    return false
end

function Module.QueryWho()
    dependencies.roster.ResetPeerStatus()
    dependencies.diagnostics.Print('Sending who query...')
    dependencies.screen.ShowPeerVersions()
    dependencies.client.Send('TWT_WHO')
end
