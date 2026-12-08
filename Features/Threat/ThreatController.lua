local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Features.ThreatController = {}
local Module = TWT.Features.ThreatController
local __strlen = string.len
local __find = string.find
local __substr = string.sub
local __floor = math.floor
local twtprint = TWT.Diagnostics.Print
local twtdebug = TWT.Diagnostics.Debug

function Module.ReceiveAddonMessage(prefix, message, channel, sender)
    if __find(message, TWT.threatApi, 1, true) then
        TWT.Diagnostics.totalPackets = TWT.Diagnostics.totalPackets + 1
        TWT.Diagnostics.totalData = TWT.Diagnostics.totalData + __strlen(message)
        local now = GetTime()
        local delta = TWT.lastPacketTime and (now - TWT.lastPacketTime) or 0
        TWT.lastPacketTime = now
        twtdebug('PACKET dt=' .. __floor(delta * 1000) .. 'ms [' .. __strlen(message) .. ']: ' .. message)

        local threatData = message
        if __find(threatData, '#') and __find(threatData, TWT.tankModeApi) then
            local packetEx = __explode(threatData, '#')
            if packetEx[1] and packetEx[2] then
                threatData = packetEx[1]
                TWT.handleTankModePacket(packetEx[2])
            end
        end

        return TWT.handleThreatPacket(threatData)
    end

    if prefix == TWT.prefix then
        if __substr(message, 1, 11) == 'TWTVersion:' and sender ~= TWT.name then
            if not TWT.showedUpdateNotification then
                local verEx = __explode(message, ':')
                local incomingVersion = TWT.version(verEx[2])
                if not incomingVersion then return false end
                if incomingVersion > TWT.version(TWT.addonVer) then
                    twtprint('New version available ' ..
                            TWT.classColors[TWT.class].c .. 'v' .. verEx[2] .. ' |cffffffff(current version ' ..
                            TWT.classColors['paladin'].c .. 'v' .. TWT.addonVer .. '|cffffffff)')
                    twtprint('Update at ' .. TWT.classColors[TWT.class].c .. 'https://github.com/MarcelineVQ/TWThreat')
                    TWT.showedUpdateNotification = true
                end
            end
            return true
        end

        if __substr(message, 1, 7) == 'TWT_WHO' then
            local _, version = TWT.version(TWT.addonVer)
            TWT.send('TWT_ME:' .. assert(version, 'Invalid TWThreat version metadata'))
            return true
        end

        if __substr(message, 1, 15) == 'TWTRoleTexture:' then
            local tex = __explode(message, ':')[2] or ''
            TWT.roles[sender] = tex
            return true
        end

        if __substr(message, 1, 7) == 'TWT_ME:' then

            if TWT.addonStatus[sender] then

                local msg = __explode(message, ':')[2]
                local incomingVersion = TWT.version(msg)
                if not incomingVersion then return false end
                local currentVersion = TWT.version(TWT.addonVer)
                local verColor = ""
                if incomingVersion == currentVersion then
                    verColor = TWT.classColors['hunter'].c
                end
                if incomingVersion < currentVersion then
                    verColor = '|cffff1111'
                end
                if incomingVersion + 1 == currentVersion then
                    verColor = '|cffff8810'
                end

                TWT.addonStatus[sender]['v'] = '    ' .. verColor .. msg
                TWT.withAddon = TWT.withAddon + 1

                TWT.updateWithAddon()

                return true
            end

            return false
        end

        return false

    end
end

function Module.HandleThreatPacket(packet)
    if TWT.previewActive then
        TWT.previewActive = false
        TWT.targetChanged()
    end
    TWT.threatService.ApplyThreatPacket(packet)
    TWT.updateUI()
end

function Module.QueryWho()
    TWT.Adapters.Client.ResetPeerStatus()
    twtprint('Sending who query...')
    TWT.Features.ThreatScreen.ShowPeerVersions()
    TWT.send('TWT_WHO')
end
