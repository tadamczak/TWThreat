local globals = _G or getfenv()
local Module = {}
globals.TWT.Features.WarningsController = Module
local settings, client, effects
local state = { lastAggroWarningSoundTime = 0, lastAggroWarningGlowTime = 0 }
local lower, char = string.lower, string.char

function Module.Bind(dependencies)
    settings, client, effects = dependencies.settings, dependencies.client, dependencies.effects
end

function Module.GetState() return state end

function Module.Update(name, data)
    local config = settings.Get()
    if client.TargetName() ~= 'The Prophet Skeram' then
        if name == char(77) .. lower(char(79, 77, 79)) and data.perc >= 95 then
            effects.ShowWarning('- STOP DPS ' .. char(77) .. lower(char(79, 77, 79)) .. ' -')
        else
            effects.HideWarning()
        end
    end

    if config.aggroSound and data.perc >= config.aggroThreshold and client.Time() - state.lastAggroWarningSoundTime > 5
            and not config.fullScreenGlow then
        effects.PlayWarningSound()
        state.lastAggroWarningSoundTime = client.Time()
    end
    if config.fullScreenGlow and data.perc >= config.aggroThreshold and client.Time() - state.lastAggroWarningGlowTime > 5 then
        effects.StartGlow()
        state.lastAggroWarningGlowTime = client.Time()
        if config.aggroSound then effects.PlayWarningSound() end
    end
end
