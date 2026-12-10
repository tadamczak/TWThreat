# TWThreat v2.0.0-dev.2
Threat Meter for Turtle WoW
Installs independently as `TWThreat`; BootyLib and BootySuite are not required.
<br>
Requirements: in `party` or `raid`, attacking `elite` creatures or `bosses`.
<br>
## Changes

### 2.0.0-dev.2
- Fix startup errors caused by files not loading on the WoW 1.12 client. Fully exit and restart the game after installing this update so it reloads the addon file list. Existing settings are preserved.

### 2.0.0-dev.1
- Keep existing settings, appearance and standalone installation. Extensions that access TWThreat's internal tables must update to its public operations and scalar reads.

### 1.4.0-dev.6
- Show current threat rows after losing and reacquiring a target, including updates received while the window was hidden.
- Stop animations when threat rows are hidden or fullscreen glow is disabled.

### 1.4.0-dev.5
- Stop bar animation when the window is hidden or the bars have settled; threat tracking and target indicators continue.
- Keep settings previews separate from live threat data and show the latest data when the window returns.

### 1.4.0-dev.2
- Fix version-check errors in groups and keep version announcements compatible with older TWThreat clients.

### 1.4.0-dev.1
- Appearance settings: window width/height, background/header/bar textures and colors, text color, bar/header font sizes, class colors and your own bar color.
- Hide Out Of Combat and Hide Out Of Raid / Party control the two threat windows without stopping threat queries or updates.
- Show in Combat follows your combat state, independently of the target's combat state.
- Hide the main window header and reopen settings with `/twt settings`.

### 1.3.0
- Resistant to losing threat display if an addon is interfering with your targeting.
- Click to select TankMode targets directly (no need for target of target) if you have SuperWoW.
- Visually smoother threat bar updates.

### 1.2.3 unofficial balake version
- Queries threat when the target is in combat even if player is not in combat or did not do any threat on the target yet.
- Standarized update speed across specs.
- TANK MODE IS UNTESTED. If you like using that please volunteer to tell me if it's bug-free or not.

### v1.2.3
- Fixes for TW patch 16.0

### v1.2.2
- Bar animation fixes.
- TankName bug fix.
- Configurable aggro warning threshold.

### v1.2.1
- Scale TankMode window with main window.

### v1.2.0
- Threat api v4, older versions don't work anymore.
- [pfUI](https://github.com/shagu/pfUI) integration for target frame glow and threat percentage.
- tankMode is back !
- New threat warning sound.
- New icons for settings/lock/close buttons.


### v1.1.0
- Threat api v3, older versions don't work anymore.
- Summoned creatures show the right threat values.
- Settings for in and out of combat frame opacity.


### v1.0.2
- Revamped settings window with tabs.
- New setting: frame scale.
- Enabled bar animation.
- Disabled Tankmode (still buggy).

### v1.0.1
- Faster way to get guid
- Tankmode window is now movable and stickable to top/bottom/left/right of main window.
- Tankmode window has test data in config mode.
- Better colors for Tankmode targets and current target is highlighted.
- Window title is more stable for healers.
- Removed bar animation (maybe only temporary).
- Clear bars if creature dies, for healers.
- Fix potential bug where Pull Agro At bar was not shown.
- Fix tankthreat bug when tank is not top in threat list.

## Features
- Threat, threat to pull aggro, TPS, % Max, % to pull
- Target glow based on threat for default game target frame
- Target threat percent indicator for default game target frame
- Various options including bar height and font style
- Full Screen Glow on high threat percentage
- Aggro Warning Sound on high threat percentage
- Customizable labels for TPS, Threat, Percent Max
- Tankmode !

## Slashcommands
- `/twtshow`
- `/twt show`
- `/twt hide`
- `/twt toggle`
- `/twt tankmode`
- `/twt settings`

## Settings
![settings](https://imgur.com/xBUdh2C.png)
![settings](https://imgur.com/MNdyp7w.png)
![settings](https://imgur.com/IT9wFXp.png)

### Glow
Shows a colored aura ranging from Green/Yellow/Red on the Default UI's unit frame.<br>
The color of the aura is based on your current threat threshold:<br>
- green - yellow for 0% - 49%<Br>
- yellow - red for 50% - 100%<br>

![glow](https://imgur.com/7rZt20N.png)
<br>

### Full Screen Glow
Red glowing screen edges when your threat is above 80%.<Br>
This feature is disabled in Tank Mode.<br>
<br>

### Aggro Warning Sound
Plays a warning sound when you reach 99% threat.<br>
This feature is disabled in Tank Mode.<br>
<br>

### Percentages
Shows threat percentages on the default target frame.<Br>
![percentages](https://imgur.com/jTlY6Gj.png)
<br>

### Combat Show
Automatically shows the window when you enter combat. Automatic hide rules still apply.<br>
<br>

### Combat Hide
Hide Out Of Combat hides both threat windows while you are out of combat. Threat queries and data updates continue for a supported target fighting your party or raid.<br>
<br>

### Hide Out Of Raid / Party
Hides both threat windows while you are not in a party or raid. This changes visibility only; the addon's existing group and target requirements for threat data still apply. When both hide options are enabled, you must be in combat and in a group for the windows to appear.

### Appearance
Open `/twt settings` and select **Appearance**. **Window** contains width (190–800), height (80–600), background color/opacity/texture, header color/texture/font size and **Hide main header**. This hides the title, buttons and column headings. You can still open settings with `/twt settings`.

**Bars & text** contains your bar color, a shared color for other players or their class colors, bar texture, text color and bar font size. The aggro row retains its warning gradient. Choose the font itself on **Bars**. Large fonts increase the row/header height as needed; the existing limit of eleven threat rows remains.

Texture choices use the included Smooth texture and Blizzard's status-bar texture; the background also offers the original Dialog texture. **Reset appearance** restores style defaults while keeping window dimensions, visibility rules and tracking settings.

Settings temporarily reveal the windows for preview while you are out of combat. Live threat data is preserved when the target is fighting; otherwise sample bars are shown. Closing settings reapplies your visibility rules. All options are saved per character.

### Tank Mode
Shows an additional window with targets that you are currently tanking and the name and threat
percent of the next player in threat list for quick target swap (this mode disables
Full Screen Glow and Aggro Warning Sound).<br><br>
![tankmode](https://imgur.com/3eR28Zp.png)
<br>

### Show Name/TPS/Threat/% Max Label Row
Shows or hides the row above the threat bars.
<br>

### Show TPS Column
Shows or hides the TPS column.
<br>

### Show Threat Column
Shows or hides the Threat column.
<br>

### Show Percent Column
Shows or hides the Percent Max column.
<br>


## Contributors and testers
[Henry](https://armory.turtle-wow.org/#!/character/Henry), [Laughadin](https://armory.turtle-wow.org/#!/character/Laughadin), 
[Faralynn](https://armory.turtle-wow.org/#!/character/Faralynn), [Draxer](https://armory.turtle-wow.org/#!/character/Draxer) <BR><BR>

## Support
If you like my work consider buying me a coffee !<br>
https://ko-fi.com/xerron

[![Donate](https://img.shields.io/badge/Donate-PayPal-green.svg)](https://paypal.me/xerroner)
