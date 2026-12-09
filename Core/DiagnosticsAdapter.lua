local _G = _G or getfenv()
local Module = {}
_G.TWT.Diagnostics = Module
local dependencies
function Module.Bind(value) dependencies = value end

function Module.Print(a)
    if a == nil then
        DEFAULT_CHAT_FRAME:AddMessage('[TWT]|cff0070de:' .. GetTime() .. '|cffffffff attempt to print a nil value.')
        return false
    end
    DEFAULT_CHAT_FRAME:AddMessage(dependencies.color .. "[TWT] |cffffffff" .. a)
end
function Module.Debug(a)
    local time = GetTime() + 0.0001
    if not dependencies.settings.Get().debug then
        return false
    end
    if a == nil then
        Module.Print('|cff0070de[TWTDEBUG:' .. time .. ']|cffffffff attempt to print a nil value.')
        return
    end
    if type(a) == 'boolean' then
        if a then
            Module.Print('|cff0070de[TWTDEBUG:' .. time .. ']|cffffffff[true]')
        else
            Module.Print('|cff0070de[TWTDEBUG:' .. time .. ']|cffffffff[false]')
        end
        return true
    end
    Module.Print('|cff0070de[D:' .. time .. ']|cffffffff[' .. a .. ']')
end

Module.timeStart = GetTime()
Module.totalPackets = 0
Module.totalData = 0
Module.uiUpdates = 0

function Module.HealerTargetRequested(name, class)
    Module.Print('Trying to set Healer Master Target to ' .. dependencies.colors[class].c .. name)
end
function Module.NewVersion(version)
    Module.Print('New version available ' .. dependencies.color .. 'v' .. version .. ' |cffffffff(current version ' .. dependencies.colors.paladin.c .. 'v' .. dependencies.version .. '|cffffffff)')
    Module.Print('Update at ' .. dependencies.color .. 'https://github.com/MarcelineVQ/TWThreat')
end
