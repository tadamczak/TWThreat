local globals = _G or getfenv()
local VersionService = {}
globals.TWT.Services.VersionService = VersionService

function VersionService.Parse(version)
    if type(version) ~= 'string' then return nil end
    local _, _, core, suffix = string.find(version, '^(%d+%.%d+%.%d+)(.*)$')
    if not core then
        _, _, core, suffix = string.find(version, '^(%d+%.%d+)(.*)$')
    end
    if not core or (suffix ~= '' and not string.find(suffix, '^[%-%+][%w%.%-%+]+$')) then
        return nil
    end
    local _, _, major, minor, patch = string.find(core, '^(%d+)%.(%d+)%.(%d+)$')
    -- Keep legacy comparison scores and the exact numeric core sent to old peers.
    if patch then return tonumber(major) * 100 + tonumber(minor) * 10 + tonumber(patch), core end
    _, _, major, minor = string.find(core, '^(%d+)%.(%d+)$')
    return tonumber(major) * 10 + tonumber(minor), core
end
