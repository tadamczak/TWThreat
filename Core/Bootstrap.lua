local globals = _G or getfenv()
local _, class = UnitClass('player')
globals.TWT = {
    Core={}, Services={}, Features={}, Adapters={},
    Identity={name=UnitName('player'), class=string.lower(class),
        version=GetAddOnMetadata('TWThreat','Version'),
        addonName='|cffabd473TW|cff11cc11 |cffcdfe00Threatmeter',
        hasSuperwow=SUPERWOW_VERSION or SetAutoloot},
}
