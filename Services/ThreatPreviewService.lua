local _G = _G or getfenv()
local TWT = _G.TWT
TWT.Services.ThreatPreviewService = {}
local Module = TWT.Services.ThreatPreviewService

function Module.Apply(state)
    state.tankName = 'Tenk'
    state.targetName = 'Patchwerk TEST'
    state.cachedSort = nil
    state.roles['Tenk'] = 'ability_warrior_defensivestance'
    state.roles['Chad'] = 'spell_holy_auraoflight'
    state.roles[state.name] = 'ability_hunter_pet_turtle'
    state.roles['Olaf'] = 'ability_racial_bearform'
    state.roles['Jimmy'] = 'ability_backstab'
    state.roles['Miranda'] = 'spell_shadow_shadowwordpain'
    state.roles['Karen'] = 'spell_holy_powerinfusion'
    state.roles['Felix'] = 'spell_fire_sealoffire'
    state.roles['Tom'] = 'spell_shadow_shadowbolt'
    state.roles['Bill'] = 'ability_marksmanship'
    state.threats = {
        [state.AGRO] = {
            class = 'agro', threat = 1100, perc = 110, tps = '',
            history = {}, melee = true, tank = false
        },
        ['Tenk'] = {
            class = 'warrior', threat = 1000, perc = 100, tps = 100,
            history = {}, melee = true, tank = true },
        ['Chad'] = {
            class = 'paladin', threat = 990, perc = 99, tps = 99,
            history = {}, melee = true, tank = false },
        [state.name] = {
            class = state.class, threat = 750, perc = 75, tps = 75,
            history = {}, melee = false, tank = false
        },
        ['Olaf'] = {
            class = 'druid', threat = 700, perc = 70, tps = 70,
            history = {}, melee = true, tank = false
        },
        ['Jimmy'] = {
            class = 'rogue', threat = 500, perc = 50, tps = 50,
            history = {}, melee = true, tank = false
        },
        ['Miranda'] = {
            class = 'priest', threat = 450, perc = 45, tps = 45,
            history = {}, melee = false, tank = false
        },
        ['Karen'] = {
            class = 'priest', threat = 400, perc = 40, tps = 40,
            history = {}, melee = true, tank = false
        },
        ['Felix'] = {
            class = 'mage', threat = 350, perc = 35, tps = 35,
            history = {}, melee = false, tank = false
        },
        ['Tom'] = {
            class = 'warlock', threat = 250, perc = 25, tps = 25,
            history = {}, melee = false, tank = false
        },
        ['Bill'] = {
            class = 'hunter', threat = 100, perc = 10, tps = 10,
            history = {}, melee = false, tank = false
        }
    }

    state.tankModeThreats = {
        [1] = {
            creature = 'Infectious Ghoul',
            name = 'Bob',
            perc = 78
        },
        [2] = {
            creature = 'Venom Stalker',
            name = 'Alice',
            perc = 95
        },
        [3] = {
            creature = 'Living Monstrosity',
            name = 'Chad',
            perc = 52
        },
        [4] = {
            creature = 'Deathknight Captain',
            name = 'Olaf',
            perc = 81
        },
        [5] = {
            creature = 'Patchwerk TEST',
            name = 'Jimmy',
            perc = 12
        },
    }

end
