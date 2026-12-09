local _G = _G or getfenv()
local Module = {}
_G.TWT.Core.Commands = Module
local dependencies, settings, runtime, twtprint, twtdebug
function Module.Bind(value)
 dependencies, settings, runtime = value, value.settings, value.state
 twtprint, twtdebug = value.diagnostics.Print, value.diagnostics.Debug
end
local __substr = string.sub

function Module.Register()
    SLASH_TWT1 = "/twt"
    SlashCmdList["TWT"] = function(cmd)
        if cmd then
            if __substr(cmd, 1, 4) == 'show' then
                settings.Set('visible', true)
                runtime.autoShowSuppressed = false
                dependencies.visibility.ApplyVisibility()
                return true
            end
            if __substr(cmd, 1, 4) == 'hide' then
                settings.Set('visible', false)
                runtime.autoShowSuppressed = true
                dependencies.visibility.ApplyVisibility()
                return true
            end
            if __substr(cmd, 1, 6) == 'toggle' then
                if settings.Get().visible then
                    settings.Set('visible', false)
                    runtime.autoShowSuppressed = true
                else
                    settings.Set('visible', true)
                    runtime.autoShowSuppressed = false
                end
                dependencies.visibility.ApplyVisibility()
                return true
            end
            if __substr(cmd, 1, 8) == 'settings' then
                dependencies.settingsController.TWTSettingsToggle_OnClick()
                return true
            end
            if __substr(cmd, 1, 8) == 'tankmode' then
                if settings.Get().tankMode then
                    twtprint('Tank Mode is already enabled.')
                    return false
                else
                    settings.Set('tankMode', true)
                    twtprint('Tank Mode enabled.')
                end
                return true
            end
            if __substr(cmd, 1, 6) == 'skeram' then
                if settings.Get().skeram then
                    settings.Set('skeram', false)
                    twtprint('Skeram module disabled.')
                    return true
                end
                settings.Set('skeram', true)
                twtprint('Skeram module enabled.')
                return true
            end
            if __substr(cmd, 1, 5) == 'debug' then
                if settings.Get().debug then
                    settings.Set('debug', false)
                    dependencies.screen.SetDebugVisible(false)
                    twtprint('Debugging disabled')
                    return true
                end
                settings.Set('debug', true)
                dependencies.screen.SetDebugVisible(true)
                twtdebug('Debugging enabled')
                return true
            end

            if __substr(cmd, 1, 3) == 'who' then
                dependencies.messages.QueryWho()
                return true
            end

            twtprint(dependencies.identity.addonName .. ' |cffabd473v' .. dependencies.identity.version .. '|cffffffff available commands:')
            twtprint('/twt show - shows the main window (also /twtshow)')
            twtprint('/twt hide - hides the main window')
            twtprint('/twt toggle - show/hide the main window')
            twtprint('/twt settings - open/close settings, including when the header is hidden')
        end
    end

    SLASH_TWTSHOW1 = "/twtshow"
    SlashCmdList["TWTSHOW"] = function(cmd)
        if cmd then
            settings.Set('visible', true)
            runtime.autoShowSuppressed = false
            dependencies.visibility.ApplyVisibility()
        end
    end

    SLASH_TWTDEBUG1 = "/twtdebug"
    SlashCmdList["TWTDEBUG"] = function(cmd)
        if cmd then
            if settings.Get().debug then
                settings.Set('debug', false)
                twtprint('Debugging disabled')
                return true
            end
            settings.Set('debug', true)
            twtdebug('Debugging enabled')
            return true
        end
    end

end
