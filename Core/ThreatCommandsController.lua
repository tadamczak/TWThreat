local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Core.Commands = {}
local Module = TWT.Core.Commands
local __substr = string.sub
local twtprint = TWT.Diagnostics.Print
local twtdebug = TWT.Diagnostics.Debug

function Module.Register()
    SLASH_TWT1 = "/twt"
    SlashCmdList["TWT"] = function(cmd)
        if cmd then
            if __substr(cmd, 1, 4) == 'show' then
                TWT_CONFIG.visible = true
                TWT.autoShowSuppressed = false
                TWT.applyVisibility()
                return true
            end
            if __substr(cmd, 1, 4) == 'hide' then
                TWT_CONFIG.visible = false
                TWT.autoShowSuppressed = true
                TWT.applyVisibility()
                return true
            end
            if __substr(cmd, 1, 6) == 'toggle' then
                if TWT_CONFIG.visible then
                    TWT_CONFIG.visible = false
                    TWT.autoShowSuppressed = true
                else
                    TWT_CONFIG.visible = true
                    TWT.autoShowSuppressed = false
                end
                TWT.applyVisibility()
                return true
            end
            if __substr(cmd, 1, 8) == 'settings' then
                TWTSettingsToggle_OnClick()
                return true
            end
            if __substr(cmd, 1, 8) == 'tankmode' then
                if TWT_CONFIG.tankMode then
                    twtprint('Tank Mode is already enabled.')
                    return false
                else
                    TWT_CONFIG.tankMode = true
                    twtprint('Tank Mode enabled.')
                end
                return true
            end
            if __substr(cmd, 1, 6) == 'skeram' then
                if TWT_CONFIG.skeram then
                    TWT_CONFIG.skeram = false
                    twtprint('Skeram module disabled.')
                    return true
                end
                TWT_CONFIG.skeram = true
                twtprint('Skeram module enabled.')
                return true
            end
            if __substr(cmd, 1, 5) == 'debug' then
                if TWT_CONFIG.debug then
                    TWT_CONFIG.debug = false
                    _G['pps']:Hide()
                    twtprint('Debugging disabled')
                    return true
                end
                TWT_CONFIG.debug = true
                _G['pps']:Show()
                twtdebug('Debugging enabled')
                return true
            end

            if __substr(cmd, 1, 3) == 'who' then
                TWT.queryWho()
                return true
            end

            twtprint(TWT.addonName .. ' |cffabd473v' .. TWT.addonVer .. '|cffffffff available commands:')
            twtprint('/twt show - shows the main window (also /twtshow)')
            twtprint('/twt hide - hides the main window')
            twtprint('/twt toggle - show/hide the main window')
            twtprint('/twt settings - open/close settings, including when the header is hidden')
        end
    end

    SLASH_TWTSHOW1 = "/twtshow"
    SlashCmdList["TWTSHOW"] = function(cmd)
        if cmd then
            TWT_CONFIG.visible = true
            TWT.autoShowSuppressed = false
            TWT.applyVisibility()
        end
    end

    SLASH_TWTDEBUG1 = "/twtdebug"
    SlashCmdList["TWTDEBUG"] = function(cmd)
        if cmd then
            if TWT_CONFIG.debug then
                TWT_CONFIG.debug = false
                twtprint('Debugging disabled')
                return true
            end
            TWT_CONFIG.debug = true
            twtdebug('Debugging enabled')
            return true
        end
    end

end
