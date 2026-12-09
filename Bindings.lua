-- Key binding: Options > Keybindings > Sightseer

local _, ns = ...
local L = ns.L

BINDING_HEADER_SIGHTSEER = "Sightseer"
BINDING_NAME_SIGHTSEER_SHOT = L.BINDING_SHOT

function Sightseer_TakeShot()
    ns.TakeShot()
end
