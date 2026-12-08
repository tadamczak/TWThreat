local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Diagnostics = {}
local Module = TWT.Diagnostics

function Module.Print(a)
    if a == nil then
        DEFAULT_CHAT_FRAME:AddMessage('[TWT]|cff0070de:' .. GetTime() .. '|cffffffff attempt to print a nil value.')
        return false
    end
    DEFAULT_CHAT_FRAME:AddMessage(TWT.classColors[TWT.class].c .. "[TWT] |cffffffff" .. a)
end
function Module.Debug(a)
    local time = GetTime() + 0.0001
    if not TWT_CONFIG.debug then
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
